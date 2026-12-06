// Durable key/value store on Cloud Firestore (free Spark plan) over REST. No local file.
// Config: FIREBASE_SA (service-account JSON, Render env only). Test: FS_BASE points at a mock, no auth.
const crypto = require('crypto');
const PROJECT = process.env.FIREBASE_PROJECT || 'slide-runner';
const FS_BASE = process.env.FS_BASE || 'https://firestore.googleapis.com';
let SA = null;
try { if (process.env.FIREBASE_SA) SA = JSON.parse(process.env.FIREBASE_SA); } catch (e) {}
const ROOT = '/v1/projects/' + PROJECT + '/databases/(default)/documents';
const configured = () => !!(SA || process.env.FS_BASE);
let tok = { v: '', exp: 0 };
async function token() {
  if (!SA) return '';
  if (tok.v && Date.now() < tok.exp - 60000) return tok.v;
  const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
  const now = Math.floor(Date.now() / 1000);
  const head = b64({ alg: 'RS256', typ: 'JWT' });
  const claim = b64({ iss: SA.client_email, scope: 'https://www.googleapis.com/auth/datastore', aud: 'https://oauth2.googleapis.com/token', iat: now, exp: now + 3600 });
  const sig = crypto.sign('RSA-SHA256', Buffer.from(head + '.' + claim), SA.private_key).toString('base64url');
  const r = await fetch('https://oauth2.googleapis.com/token', { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=' + head + '.' + claim + '.' + sig });
  const j = await r.json();
  if (!j.access_token) throw new Error('auth_failed');
  tok = { v: j.access_token, exp: Date.now() + (j.expires_in || 3600) * 1000 };
  return tok.v;
}
async function call(method, path, body) {
  const t = await token();
  const r = await fetch(FS_BASE + path, { method, headers: Object.assign({ 'Content-Type': 'application/json' }, t ? { Authorization: 'Bearer ' + t } : {}), body: body ? JSON.stringify(body) : undefined });
  const j = await r.json().catch(() => ({}));
  return { status: r.status, j };
}
const enc = (o) => { const f = {}; for (const [k, v] of Object.entries(o)) f[k] = typeof v === 'boolean' ? { booleanValue: v } : typeof v === 'number' ? { integerValue: String(Math.round(v)) } : { stringValue: String(v) }; return f; };
const dec = (d) => { const o = {}; for (const [k, v] of Object.entries(d.fields || {})) o[k] = 'integerValue' in v ? Number(v.integerValue) : 'booleanValue' in v ? v.booleanValue : v.stringValue; return o; };
const docName = (col, id) => 'projects/' + PROJECT + '/databases/(default)/documents/' + col + '/' + id;
async function get(col, id) {
  const r = await call('GET', ROOT + '/' + col + '/' + id);
  if (r.status === 404) return null;
  if (r.status !== 200) throw new Error('get_' + r.status);
  return { data: dec(r.j), ver: r.j.updateTime };
}
// create only if absent. returns false if it already exists.
async function create(col, id, data) {
  const r = await call('POST', ROOT + ':commit', { writes: [{ update: { name: docName(col, id), fields: enc(data) }, currentDocument: { exists: false } }] });
  if (r.status === 200) return true;
  if (r.status === 409 || r.status === 400 && /ALREADY_EXISTS/.test(JSON.stringify(r.j))) return false;
  if (/ALREADY_EXISTS/.test(JSON.stringify(r.j))) return false;
  throw new Error('create_' + r.status);
}
// update only if unchanged since ver (optimistic lock). returns false if someone else changed it.
async function update(col, id, data, ver) {
  const r = await call('POST', ROOT + ':commit', { writes: [{ update: { name: docName(col, id), fields: enc(data) }, currentDocument: { updateTime: ver } }] });
  if (r.status === 200) return true;
  if (r.status === 409 || r.status === 400 || r.status === 404) return false;
  throw new Error('update_' + r.status);
}
async function del(col, id) { await call('POST', ROOT + ':commit', { writes: [{ delete: docName(col, id) }] }); }
async function list(col) {
  const out = []; let pt = '';
  for (let i = 0; i < 10; i++) {
    const r = await call('GET', ROOT + '/' + col + '?pageSize=300' + (pt ? '&pageToken=' + encodeURIComponent(pt) : ''));
    if (r.status !== 200) throw new Error('list_' + r.status);
    for (const d of r.j.documents || []) out.push({ data: dec(d), ver: d.updateTime });
    pt = r.j.nextPageToken || ''; if (!pt) break;
  }
  return out;
}
module.exports = { configured, get, create, update, del, list };
