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
    } else if (m.t === 'leave') {
      leave(ws);
    } else if (m.t === 'ping') {
      ws.send(JSON.stringify({ t: 'pong' }));
    }
  });
  ws.on('close', () => leave(ws));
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
