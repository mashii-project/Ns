// Genjutsu PvP server for the classic Ninja Saga 3.3 Arena.
//
// The client speaks socket.io 0.9: an HTTP handshake (POST /socket.io/1/, proxied by
// Nginx) and then a WebSocket on a raw socket (ws://host:port/socket.io/1/flashsocket/<sid>)
// that Ruffle tunnels through socket-proxy to this TCP port. Both arrive here as HTTP.
import { createServer } from 'node:http';
import { randomBytes } from 'node:crypto';
import { config } from './src/config.js';
import { Connection } from './src/connection.js';
import { handshakeResponse } from './src/wsframe.js';
import { Hub } from './src/hub.js';

const HANDSHAKE_TTL_MS = 60_000;
const MAX_CONN_PER_IP = 8;
const hub = new Hub();
const handshakes = new Map();   // sid -> expiry
const perIp = new Map();

function clientIp(req) {
  const fwd = String(req.headers['x-forwarded-for'] || '').split(',')[0].trim();
  return fwd || req.socket.remoteAddress || 'unknown';
}

// Moderation from the game server (same machine + the shared secret): a chat message removed,
// a player's chat profile changed (muted, clan, friends).
function internalChat(req, res, action) {
  const local = ['127.0.0.1', '::1', '::ffff:127.0.0.1'].includes(req.socket.remoteAddress);
  if (req.method !== 'POST' || !local || !config.secret || req.headers['x-internal-secret'] !== config.secret) {
    res.writeHead(404); return res.end();
  }
  let body = '';
  req.on('data', (c) => { body += c; if (body.length > 10000) req.destroy(); });
  req.on('end', () => {
    let data = {};
    try { data = JSON.parse(body || '{}'); } catch { /* empty */ }
    if (action === 'delete') hub.chatHub.remove(Number(data.id) || 0);
    else if (action === 'refresh') hub.chatHub.refresh(Number(data.characterId) || 0);
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end('{"ok":true}');
  });
  return undefined;
}

const server = createServer((req, res) => {
  const url = new URL(req.url, 'http://x');
  const chatAction = /^\/internal\/chat\/(delete|refresh)$/.exec(url.pathname);
  if (chatAction) return internalChat(req, res, chatAction[1]);
  if (url.pathname === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({ ok: true, online: hub.onlineCount, matches: hub.matches.size, chat: hub.chatHub.onlineCount }));
  }
  // socket.io 0.9 handshake: "sid:heartbeat:close:transports"
  if (/^\/socket\.io\/1\/?$/.test(url.pathname)) {
    const sid = randomBytes(12).toString('hex');
    handshakes.set(sid, Date.now() + HANDSHAKE_TTL_MS);
    res.writeHead(200, { 'Content-Type': 'text/plain', 'Cache-Control': 'no-store' });
    return res.end(`${sid}:60:60:flashsocket,websocket`);
  }
  res.writeHead(404, { 'Content-Type': 'text/plain' });
  return res.end('not found');
});

server.on('upgrade', (req, socket, head) => {
  const m = /^\/socket\.io\/1\/(?:flashsocket|websocket)\/([0-9a-f]{24})/.exec(req.url || '');
  const ip = clientIp(req);
  const sid = m?.[1];
  const valid = sid && (handshakes.get(sid) ?? 0) > Date.now();
  if (!valid || !req.headers['sec-websocket-key'] || (perIp.get(ip) || 0) >= MAX_CONN_PER_IP) {
    socket.end('HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n');
    return;
  }
  handshakes.delete(sid);
  socket.write(handshakeResponse(req.headers['sec-websocket-key']));
  perIp.set(ip, (perIp.get(ip) || 0) + 1);
  const conn = new Connection(socket, ip);
  conn.on('close', () => {
    const n = (perIp.get(ip) || 1) - 1;
    if (n <= 0) perIp.delete(ip); else perIp.set(ip, n);
  });
  hub.attach(conn);
  if (head?.length) conn.onData(head);
});

setInterval(() => {
  const now = Date.now();
  for (const [sid, exp] of handshakes) if (exp < now) handshakes.delete(sid);
}, 30_000).unref();

// A bug in one match must not take every player offline: log it and keep serving.
process.on('uncaughtException', (e) => console.error(`[pvp] uncaught: ${e.stack || e}`));
process.on('unhandledRejection', (e) => console.error(`[pvp] unhandled rejection: ${e?.stack || e}`));

server.listen(config.port, config.host, () => {
  console.log(`[pvp] listening on ${config.host}:${config.port}, game api ${config.apiUrl}`);
  if (!config.secret) console.warn('[pvp] PVP_INTERNAL_SECRET is empty: players cannot sign in');
});
