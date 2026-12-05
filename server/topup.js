// Slide Runner top-up (Cashfree). OFF unless TOPUP_ENABLED=1 and keys are set in the host environment.
const fs = require('fs');
const ENABLED = process.env.TOPUP_ENABLED === '1';
const APP = process.env.CASHFREE_APP_ID || '';
const SECRET = process.env.CASHFREE_SECRET || '';
const PROD = process.env.CASHFREE_ENV === 'production';
const API = PROD ? 'https://api.cashfree.com/pg' : 'https://sandbox.cashfree.com/pg';
const SELF = process.env.PUBLIC_URL || 'https://slide-runner-relay.onrender.com';
// Server-side price list. The app can never set a price.
const PACKS = {
  mini: { id: 'mini', name: 'Mini', dia: 80, inr: 19 },
  super: { id: 'super', name: 'Super', dia: 300, inr: 49 },
  royal: { id: 'royal', name: 'Royal', dia: 980, inr: 149 },
};
const FILE = '/tmp/topup_claimed.json';
let claimed = new Set();
try { claimed = new Set(JSON.parse(fs.readFileSync(FILE, 'utf8'))); } catch (e) {}
function saveClaimed() { try { fs.writeFileSync(FILE, JSON.stringify([...claimed])); } catch (e) {} }
const RZP = process.env.TOPUP_PROVIDER === 'razorpay';
const RZP_ID = process.env.RAZORPAY_KEY_ID || '';
const RZP_SECRET = process.env.RAZORPAY_KEY_SECRET || '';
async function rz(path, method, body) {
  const r = await fetch('https://api.razorpay.com/v1' + path, {
    method,
    headers: { Authorization: 'Basic ' + Buffer.from(RZP_ID + ':' + RZP_SECRET).toString('base64'), 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  let j = {};
  try { j = await r.json(); } catch (e) {}
  return { code: r.status, j };
}
const IM = process.env.TOPUP_PROVIDER === 'instamojo';
const IM_ID = process.env.INSTAMOJO_CLIENT_ID || '';
const IM_SECRET = process.env.INSTAMOJO_CLIENT_SECRET || '';
const IM_BASE = process.env.INSTAMOJO_ENV === 'production' ? 'https://api.instamojo.com' : 'https://test.instamojo.com';
let imTok = { t: '', exp: 0 };
async function imToken() {
  if (imTok.t && Date.now() < imTok.exp) return imTok.t;
  const r = await fetch(IM_BASE + '/oauth2/token/', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'client_credentials', client_id: IM_ID, client_secret: IM_SECRET }).toString(),
  });
  let j = {};
  try { j = await r.json(); } catch (e) {}
  if (!j.access_token) return '';
  imTok = { t: j.access_token, exp: Date.now() + Math.max(60, (Number(j.expires_in) || 600) - 60) * 1000 };
  return imTok.t;
}
async function im(path, method, form) {
  const tok = await imToken();
  if (!tok) return { code: 401, j: {} };
  const r = await fetch(IM_BASE + path, {
    method,
    headers: { Authorization: 'Bearer ' + tok, 'Content-Type': 'application/x-www-form-urlencoded' },
    body: form ? new URLSearchParams(form).toString() : undefined,
  });
  let j = {};
  try { j = await r.json(); } catch (e) {}
  return { code: r.status, j };
}
const live = () => ENABLED && (IM ? IM_ID && IM_SECRET : RZP ? RZP_ID && RZP_SECRET : APP && SECRET);

function send(res, code, obj) {
  res.writeHead(code, { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' });
  res.end(JSON.stringify(obj));
}
function html(res, body) {
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end('<!doctype html><meta name=viewport content="width=device-width,initial-scale=1"><body style="font-family:sans-serif;text-align:center;padding:24px">' + body);
}
function readBody(req) {
  return new Promise((ok) => {
    let b = '';
    req.on('data', (c) => { b += c; if (b.length > 4096) req.destroy(); });
    req.on('end', () => { try { ok(JSON.parse(b || '{}')); } catch (e) { ok({}); } });
    req.on('error', () => ok({}));
  });
}
async function cf(path, method, body) {
  const r = await fetch(API + path, {
    method,
    headers: { 'x-client-id': APP, 'x-client-secret': SECRET, 'x-api-version': '2023-08-01', 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  let j = {};
  try { j = await r.json(); } catch (e) {}
  return { code: r.status, j };
}
function cleanId(s, n) { return String(s || '').replace(/[^A-Za-z0-9_-]/g, '').slice(0, n); }

async function route(req, res, u) {
  const p = u.pathname;
  if (p === '/topup/config') return send(res, 200, { enabled: !!live(), packs: Object.values(PACKS) });
  if (p === '/topup/done') return html(res, '<h2>Payment page closed</h2><p>Go back to Slide Runner and tap "I have paid - check my payment".</p>');
  if (!live()) return send(res, 503, { ok: false, error: 'topup_off' });
  if (RZP && p === '/topup/pay') {
    const oid = cleanId(u.searchParams.get('oid'), 60);
    return html(res, '<p>Opening secure payment...</p><script src="https://checkout.razorpay.com/v1/checkout.js"></script><script>var o=new Razorpay({key:' + JSON.stringify(RZP_ID) + ',order_id:' + JSON.stringify(oid) + ',name:"Slide Runner",handler:function(){location.href="/topup/done";},modal:{ondismiss:function(){location.href="/topup/done";}}});o.open();</script>');
  }
  if (p === '/topup/pay') {
    const sid = String(u.searchParams.get('sid') || '').replace(/[^A-Za-z0-9_-]/g, '');
    return html(res, '<p>Opening secure payment...</p><script src="https://sdk.cashfree.com/js/v3/cashfree.js"></script><script>Cashfree({mode:"' + (PROD ? 'production' : 'sandbox') + '"}).checkout({paymentSessionId:"' + sid + '",redirectTarget:"_self"});</script>');
  }
  if (p === '/topup/create' && req.method === 'POST') {
    const m = await readBody(req);
    const pk = PACKS[String(m.pack || '')];
    const uid = cleanId(m.uid, 40);
    if (!pk || uid.length < 4) return send(res, 400, { ok: false, error: 'bad_request' });
    if (IM) {
      const rr = await im('/v2/payment_requests/', 'POST', {
        amount: String(pk.inr), purpose: 'SR_' + pk.id + '_' + Math.random().toString(36).slice(2, 8),
        redirect_url: SELF + '/topup/done', send_email: 'false', send_sms: 'false', allow_repeated_payments: 'false',
      });
      if (rr.code >= 300 || !rr.j.id || !rr.j.longurl) return send(res, 502, { ok: false, error: 'gateway' });
      return send(res, 200, { ok: true, order_id: rr.j.id, pay_url: rr.j.longurl });
    }
    if (RZP) {
      const rr = await rz('/orders', 'POST', { amount: pk.inr * 100, currency: 'INR', receipt: 'SR' + Date.now(), notes: { pack: pk.id, uid } });
      if (rr.code >= 300 || !rr.j.id) return send(res, 502, { ok: false, error: 'gateway' });
      return send(res, 200, { ok: true, order_id: rr.j.id, pay_url: SELF + '/topup/pay?oid=' + encodeURIComponent(rr.j.id) });
    }
    const oid = 'SR_' + Date.now() + '_' + Math.random().toString(36).slice(2, 8);
    const r = await cf('/orders', 'POST', {
      order_id: oid, order_amount: pk.inr, order_currency: 'INR', order_note: pk.id,
      customer_details: { customer_id: uid, customer_phone: '9999999999' },
      order_meta: { return_url: SELF + '/topup/done?order_id={order_id}' },
    });
    if (r.code >= 300 || !r.j.payment_session_id) return send(res, 502, { ok: false, error: 'gateway' });
    return send(res, 200, { ok: true, order_id: oid, pay_url: SELF + '/topup/pay?sid=' + encodeURIComponent(r.j.payment_session_id) });
  }
  if ((p === '/topup/status' || p === '/topup/claim')) {
    const oid = cleanId(u.searchParams.get('order_id'), 60);
    if (!oid) return send(res, 400, { ok: false });
    if (IM) {
      const q = await im('/v2/payment_requests/' + oid + '/', 'GET');
      if (q.code !== 200) return send(res, 404, { ok: false });
      const mp = /^SR_([a-z]+)_/.exec(String(q.j.purpose || ''));
      const mk = mp && PACKS[mp[1]];
      const credited = Array.isArray(q.j.payments) && q.j.payments.some((x) => String(x.status) === 'Credit' && Number(x.amount) === (mk ? mk.inr : -1));
      if (!(mk && credited && Number(q.j.amount) === mk.inr)) return send(res, 200, { ok: true, paid: false, status: q.j.status || '' });
      if (claimed.has(oid)) return send(res, 200, { ok: true, paid: true, dia: 0, already: true });
      if (p === '/topup/claim') { claimed.add(oid); saveClaimed(); }
      return send(res, 200, { ok: true, paid: true, dia: mk.dia, already: false });
    }
    if (RZP) {
      const q = await rz('/orders/' + oid, 'GET');
      if (q.code !== 200) return send(res, 404, { ok: false });
      const kp = PACKS[String((q.j.notes || {}).pack || '')];
      const pd = q.j.status === 'paid' && kp && Number(q.j.amount_paid) === kp.inr * 100;
      if (!pd) return send(res, 200, { ok: true, paid: false, status: q.j.status || '' });
      if (claimed.has(oid)) return send(res, 200, { ok: true, paid: true, dia: 0, already: true });
      if (p === '/topup/claim') { claimed.add(oid); saveClaimed(); }
      return send(res, 200, { ok: true, paid: true, dia: kp.dia, already: false });
    }
    const r = await cf('/orders/' + oid, 'GET');
    if (r.code !== 200) return send(res, 404, { ok: false });
    const pk = PACKS[String(r.j.order_note || '')];
    const paid = r.j.order_status === 'PAID' && pk && Number(r.j.order_amount) === pk.inr;
    if (!paid) return send(res, 200, { ok: true, paid: false, status: r.j.order_status || '' });
    if (claimed.has(oid)) return send(res, 200, { ok: true, paid: true, dia: 0, already: true });
    if (p === '/topup/claim') { claimed.add(oid); saveClaimed(); }
    return send(res, 200, { ok: true, paid: true, dia: pk.dia, already: false });
  }
  return send(res, 404, { ok: false });
}
module.exports = {
  handle(req, res) {
    let u;
    try { u = new URL(req.url, 'http://x'); } catch (e) { return false; }
    if (!u.pathname.startsWith('/topup/')) return false;
    if (process.env.TOPUP_PROVIDER === 'manual') return require('./topup_manual').handle(req, res, u);
    route(req, res, u).catch(() => { try { send(res, 500, { ok: false }); } catch (e) {} });
    return true;
  },
};
