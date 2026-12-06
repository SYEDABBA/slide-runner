// Manual UPI top-up: player pays the owner's own UPI ID, enters the UTR, owner approves. OFF unless configured.
const store = require('./store');
const crypto = require('crypto');
const UPI = process.env.UPI_ID || '';
const NAME = process.env.UPI_NAME || 'Slide Runner';
const ADMIN = process.env.ADMIN_KEY || '';
const PACKS = {
  mini: { id: 'mini', name: 'Mini', dia: 80, inr: 19 },
  super: { id: 'super', name: 'Super', dia: 300, inr: 49 },
  royal: { id: 'royal', name: 'Royal', dia: 980, inr: 149 },
};
// Orders/UTRs live in Firestore (durable). Never goes live without a configured store (no local-file fallback).
const live = () => process.env.TOPUP_ENABLED === '1' && UPI && ADMIN && store.configured();
const clean = (s, n) => String(s || '').replace(/[^A-Za-z0-9_-]/g, '').slice(0, n);
function send(res, code, o) { res.writeHead(code, { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' }); res.end(JSON.stringify(o)); }
function body(req) {
  return new Promise((ok) => {
    let b = '';
    req.on('data', (c) => { b += c; if (b.length > 4096) req.destroy(); });
    req.on('end', () => { try { ok(JSON.parse(b || '{}')); } catch (e) { ok({}); } });
    req.on('error', () => ok({}));
  });
}
function isAdmin(req) {
  const k = Buffer.from(String(req.headers['x-admin-key'] || ''));
  const a = Buffer.from(ADMIN);
  return a.length > 0 && k.length === a.length && crypto.timingSafeEqual(k, a);
}
const ADMIN_PAGE = '<!doctype html><meta name=viewport content="width=device-width,initial-scale=1"><body style="font-family:sans-serif;padding:16px"><h3>Slide Runner top-ups</h3><input id=k type=password placeholder="admin key"> <button onclick="go()">Load</button><div id=o></div><script>' +
  'async function api(p,b){const r=await fetch(p,{method:"POST",headers:{"x-admin-key":document.getElementById("k").value,"Content-Type":"application/json"},body:JSON.stringify(b||{})});return r.json();}' +
  'async function go(){const j=await api("/topup/admin/list");const o=document.getElementById("o");if(!j.ok){o.textContent="Wrong key";return;}o.innerHTML=j.orders.length?"":"No orders waiting.";j.orders.forEach(x=>{const d=document.createElement("div");d.style="border:1px solid #888;margin:8px 0;padding:8px";d.textContent=x.id+" | Rs "+x.inr+" | "+x.dia+" dia | UTR "+x.utr+" | "+x.status+" ";["approve","reject"].forEach(a=>{const b=document.createElement("button");b.textContent=a;b.onclick=async()=>{await api("/topup/admin/"+a,{order_id:x.id});go();};d.appendChild(b);});o.appendChild(d);});}' +
  '</script>';
async function route(req, res, u) {
  const p = u.pathname;
  const now = Date.now();
  if (p === '/topup/config') return send(res, 200, { enabled: !!live(), manual: true, packs: Object.values(PACKS) });
  if (p === '/topup/done') { res.writeHead(200, { 'Content-Type': 'text/html' }); return res.end('Done. Go back to Slide Runner.'); }
  if (p === '/topup/admin') { res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' }); return res.end(ADMIN_PAGE); }
  if (!live()) return send(res, 503, { ok: false, error: 'topup_off' });
  if (p === '/topup/create' && req.method === 'POST') {
    const m = await body(req);
    const pk = PACKS[String(m.pack || '')];
    const uid = clean(m.uid, 40);
    if (!pk || uid.length < 4) return send(res, 400, { ok: false, error: 'bad_request' });
    const all = await store.list('orders');
    const open = all.filter((x) => x.data.uid === uid && (x.data.status === 'created' || x.data.status === 'submitted' && true) && now - x.data.created < 48 * 3600e3);
    if (open.length >= 3 || all.length > 5000) return send(res, 429, { ok: false, error: 'too_many' });
    const id = 'M' + crypto.randomBytes(5).toString('hex').toUpperCase();
    const ok = await store.create('orders', id, { id, uid, pack: pk.id, inr: pk.inr, dia: pk.dia, status: 'created', utr: '', created: now, claimed: false });
    if (!ok) return send(res, 500, { ok: false, error: 'retry' });
    const link = 'upi://pay?pa=' + encodeURIComponent(UPI) + '&pn=' + encodeURIComponent(NAME) + '&am=' + pk.inr + '.00&cu=INR&tn=' + id;
    return send(res, 200, { ok: true, manual: true, order_id: id, upi_id: UPI, amount: pk.inr, upi_link: link });
  }
  if (p === '/topup/submit' && req.method === 'POST') {
    const m = await body(req);
    const r = await store.get('orders', clean(m.order_id, 20));
    const utr = String(m.utr || '').replace(/\s/g, '');
    if (!r) return send(res, 404, { ok: false, error: 'no_order' });
    if (!/^\d{12}$/.test(utr)) return send(res, 400, { ok: false, error: 'bad_utr' });
    if (r.data.status !== 'created') return send(res, 409, { ok: false, error: 'already_submitted' });
    if (!(await store.create('utrs', utr, { order: r.data.id }))) return send(res, 409, { ok: false, error: 'utr_used' });
    const o = Object.assign({}, r.data, { utr, status: 'submitted' });
    if (!(await store.update('orders', o.id, o, r.ver))) { await store.del('utrs', utr); return send(res, 409, { ok: false, error: 'already_submitted' }); }
    return send(res, 200, { ok: true });
  }
  if (p === '/topup/claim' || p === '/topup/status') {
    const r = await store.get('orders', clean(u.searchParams.get('order_id'), 20));
    if (!r) return send(res, 404, { ok: false });
    const o = r.data;
    if (o.status !== 'approved') return send(res, 200, { ok: true, paid: false, status: o.status });
    if (o.claimed) return send(res, 200, { ok: true, paid: true, dia: 0, already: true });
    if (p === '/topup/claim') {
      // optimistic lock: only one concurrent claim wins, so credit happens once
      if (!(await store.update('orders', o.id, Object.assign({}, o, { claimed: true }), r.ver))) return send(res, 200, { ok: true, paid: true, dia: 0, already: true });
    }
    return send(res, 200, { ok: true, paid: true, dia: o.dia, already: false });
  }
  if (p.startsWith('/topup/admin/') && req.method === 'POST') {
    if (!isAdmin(req)) return send(res, 401, { ok: false });
    if (p === '/topup/admin/list') {
      const all = await store.list('orders');
      return send(res, 200, { ok: true, orders: all.map((x) => x.data).filter((o) => o.status === 'submitted').map((o) => ({ id: o.id, inr: o.inr, dia: o.dia, utr: o.utr, status: o.status })) });
    }
    const m = await body(req);
    const r = await store.get('orders', clean(m.order_id, 20));
    if (!r || r.data.status !== 'submitted') return send(res, 404, { ok: false });
    const o = Object.assign({}, r.data);
    if (p === '/topup/admin/approve') o.status = 'approved';
    else if (p === '/topup/admin/reject') o.status = 'rejected';
    else return send(res, 404, { ok: false });
    if (!(await store.update('orders', o.id, o, r.ver))) return send(res, 409, { ok: false });
    if (o.status === 'rejected') await store.del('utrs', r.data.utr);
    return send(res, 200, { ok: true });
  }
  return send(res, 404, { ok: false });
}
module.exports = {
  handle(req, res, u) {
    route(req, res, u).catch(() => { try { send(res, 500, { ok: false }); } catch (e) {} });
    return true;
  },
};
