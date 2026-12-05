// Slide Runner multiplayer relay: rooms, state sync, chat. Free-tier friendly.
const http = require('http');
const { WebSocketServer } = require('ws');

const PORT = process.env.PORT || 3000;
const rooms = new Map(); // code -> Map(id -> {ws,name,skin})
let nextId = 1;

const server = http.createServer((req, res) => {
  if (require('./topup').handle(req, res)) return;
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('slide-runner relay ok\n');
});

const wss = new WebSocketServer({ server, maxPayload: 16 * 1024 });

function roomOf(ws) { return rooms.get(ws._room); }
function broadcast(code, msg, exceptId) {
  const room = rooms.get(code);
  if (!room) return;
  const s = JSON.stringify(msg);
  for (const [id, p] of room) {
    if (id !== exceptId && p.ws.readyState === 1) p.ws.send(s);
  }
}
function leave(ws) {
  const room = roomOf(ws);
  if (!room) return;
  room.delete(ws._id);
  broadcast(ws._room, { t: 'peer_leave', id: ws._id });
  if (room.size === 0) rooms.delete(ws._room);
  ws._room = null;
}

// ---- real-player race matchmaking (no bots). key '' = public queue, else a room code.
const queues = new Map(); // key -> [{ws,name,skin,at}]
const races = new Map(); // rid -> Map(pid -> ws)
let nextRace = 1;
function qRemove(ws) {
  for (const [k, q] of queues) {
    const i = q.findIndex((e) => e.ws === ws);
    if (i >= 0) q.splice(i, 1);
    if (q.length === 0) queues.delete(k);
  }
}
function raceLeave(ws) {
  const r = races.get(ws._race);
  if (!r) return;
  r.delete(ws._pid);
  for (const [, w] of r) if (w.readyState === 1) w.send(JSON.stringify({ t: 'rleft', id: ws._pid }));
  if (r.size === 0) races.delete(ws._race);
  ws._race = null;
}
function tryMatch() {
  const now = Date.now();
  for (const [k, q] of queues) {
    for (let i = q.length - 1; i >= 0; i--) if (q[i].ws.readyState !== 1) q.splice(i, 1);
    if (q.length >= 2 && (q.length >= 4 || now - q[1].at >= 6000)) {
      const grp = q.splice(0, 4);
      const rid = nextRace++;
      const room = new Map();
      races.set(rid, room);
      const players = grp.map((e, i) => ({ id: i + 1, name: e.name, skin: e.skin }));
      grp.forEach((e, i) => { e.ws._race = rid; e.ws._pid = i + 1; room.set(i + 1, e.ws); });
      grp.forEach((e, i) => e.ws.send(JSON.stringify({ t: 'race_start', you: i + 1, players })));
    }
    if (q.length === 0) queues.delete(k);
  }
}
setInterval(tryMatch, 1000);
setInterval(() => {
  let queued = 0;
  for (const q of queues.values()) queued += q.length;
  const msg = JSON.stringify({ t: 'online', n: wss.clients.size, q: queued });
  for (const ws of wss.clients) if (ws.readyState === 1) ws.send(msg);
}, 3000);

wss.on('connection', (ws) => {
  ws._id = 0; ws._room = null; ws._alive = true;
  ws.on('pong', () => { ws._alive = true; });
  ws.on('message', (data) => {
    let m;
    try { m = JSON.parse(data); } catch { return; }
    if (typeof m !== 'object' || m === null) return;
    if (m.t === 'join') {
      let code = String(m.room || '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6);
      if (code.length < 3) code = Math.random().toString(36).slice(2, 6).toUpperCase();
      let room = rooms.get(code);
      if (!room) { room = new Map(); rooms.set(code, room); }
      if (room.size >= 8) { ws.send(JSON.stringify({ t: 'full' })); return; }
      leave(ws);
      ws._id = nextId++;
      ws._room = code;
      const name = String(m.name || 'Player').slice(0, 16);
      const skin = Math.max(0, Math.min(31, m.skin | 0));
      room.set(ws._id, { ws, name, skin });
      const peers = [];
      for (const [id, p] of room) if (id !== ws._id) peers.push({ id, name: p.name, skin: p.skin });
      ws.send(JSON.stringify({ t: 'joined', id: ws._id, room: code, peers }));
      broadcast(code, { t: 'peer_join', peer: { id: ws._id, name, skin } }, ws._id);
    } else if (m.t === 'state' && ws._room) {
      broadcast(ws._room, {
        t: 'peer_state', id: ws._id,
        pos: Array.isArray(m.pos) ? m.pos.slice(0, 3).map(Number) : [0, 0, 0],
        yaw: Number(m.yaw) || 0,
        anim: String(m.anim || '').slice(0, 12),
        emote: Math.max(0, Math.min(9, m.emote | 0))
      }, ws._id);
    } else if (m.t === 'chat' && ws._room) {
      const room = roomOf(ws);
      const p = room && room.get(ws._id);
      const msg = String(m.msg || '').slice(0, 120);
      if (msg) broadcast(ws._room, { t: 'chat', id: ws._id, name: p ? p.name : '?', msg });
    } else if (m.t === 'queue') {
      qRemove(ws);
      const key = String(m.key || '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6);
      const name = String(m.name || 'Player').slice(0, 16);
      const skin = Math.max(0, Math.min(31, m.skin | 0));
      if (!queues.has(key)) queues.set(key, []);
      queues.get(key).push({ ws, name, skin, at: Date.now() });
      ws.send(JSON.stringify({ t: 'online', n: wss.clients.size, q: queues.get(key).length }));
    } else if (m.t === 'unqueue') {
      qRemove(ws);
    } else if (m.t === 'rpos' && ws._race) {
      const r = races.get(ws._race);
      const d = Math.max(0, Math.min(5000, Number(m.d) || 0));
      const u = Math.max(-8, Math.min(8, Number(m.u) || 0));
      if (r) for (const [pid, w] of r) if (pid !== ws._pid && w.readyState === 1) w.send(JSON.stringify({ t: 'rpos', id: ws._pid, d, u }));
    } else if (m.t === 'leave') {
      leave(ws);
    } else if (m.t === 'ping') {
      ws.send(JSON.stringify({ t: 'pong' }));
    }
  });
  ws.on('close', () => { qRemove(ws); raceLeave(ws); leave(ws); });
  ws.on('error', () => {});
});

// liveness: drop dead sockets every 30s
setInterval(() => {
  for (const ws of wss.clients) {
    if (!ws._alive) { ws.terminate(); continue; }
    ws._alive = false;
    ws.ping();
  }
}, 30000);

server.listen(PORT, () => console.log('slide-runner relay listening on ' + PORT));
