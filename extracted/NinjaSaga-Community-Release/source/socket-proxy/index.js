// WebSocket → TCP tunnel for the browser game client.
//
// Ruffle has no raw sockets: when the game opens a flash.net.Socket, Ruffle
// connects to this tunnel over WebSocket instead (its `socketProxy` setting)
// and the bytes are passed through to the real chat or PvP server.
// Only the two configured targets can be reached, and only from our own site.
'use strict';

require('dotenv').config({ path: require('path').join(__dirname, '.env') });
const http = require('http');
const net = require('net');
const { WebSocketServer } = require('ws');

const PORT = Number(process.env.SOCKET_PROXY_PORT || 3010);
const HOST = process.env.SOCKET_PROXY_HOST || '127.0.0.1';
const ALLOWED_ORIGINS = (process.env.ALLOWED_ORIGINS || 'http://127.0.0.1:8080,http://localhost:8080')
  .split(',').map((s) => s.trim().replace(/\/+$/, '')).filter(Boolean);
const MAX_PER_IP = Number(process.env.MAX_CONNECTIONS_PER_IP || 6);
const MAX_TOTAL = Number(process.env.MAX_CONNECTIONS || 5000);
const IDLE_MS = Number(process.env.IDLE_TIMEOUT_MS || 10 * 60 * 1000);
const MAX_BUFFER = 1024 * 1024; // pause the TCP side when the browser falls this far behind

// path → target server
const TARGETS = {
  '/ws-proxy/chat': { host: process.env.CHAT_HOST || '127.0.0.1', port: Number(process.env.CHAT_PORT || 3002) },
  '/ws-proxy/pvp': { host: process.env.PVP_HOST || '127.0.0.1', port: Number(process.env.PVP_PORT || 3000) },
};

const perIp = new Map();
let total = 0;

function clientIp(req) {
  // Behind Nginx (and Cloudflare in production) the real address is forwarded.
  const cf = req.headers['cf-connecting-ip'];
  const fwd = (req.headers['x-forwarded-for'] || '').split(',')[0].trim();
  return String(cf || fwd || req.socket.remoteAddress || 'unknown');
}

const server = http.createServer((req, res) => {
  res.writeHead(req.url === '/health' ? 200 : 404, { 'content-type': 'text/plain' });
  res.end(req.url === '/health' ? 'ok' : 'not found');
});

const wss = new WebSocketServer({ noServer: true, maxPayload: 256 * 1024, perMessageDeflate: false });

server.on('upgrade', (req, socket, head) => {
  const path = (req.url || '').split('?')[0];
  const target = TARGETS[path];
  const origin = String(req.headers.origin || '').replace(/\/+$/, '');
  const ip = clientIp(req);

  const refuse = (code, why) => {
    socket.write(`HTTP/1.1 ${code} ${why}\r\nConnection: close\r\n\r\n`);
    socket.destroy();
  };

  if (!target) return refuse(404, 'Not Found');
  if (!ALLOWED_ORIGINS.includes(origin)) return refuse(403, 'Forbidden');
  if (total >= MAX_TOTAL || (perIp.get(ip) || 0) >= MAX_PER_IP) return refuse(429, 'Too Many Requests');

  wss.handleUpgrade(req, socket, head, (ws) => tunnel(ws, target, ip));
});

function tunnel(ws, target, ip) {
  total++;
  perIp.set(ip, (perIp.get(ip) || 0) + 1);

  const tcp = net.connect(target.port, target.host);
  tcp.setNoDelay(true);
  let closed = false;
  let idle;

  const touch = () => {
    clearTimeout(idle);
    idle = setTimeout(() => close(), IDLE_MS);
  };

  const close = () => {
    if (closed) return;
    closed = true;
    clearTimeout(idle);
    total--;
    const n = (perIp.get(ip) || 1) - 1;
    if (n <= 0) perIp.delete(ip); else perIp.set(ip, n);
    try { ws.close(); } catch { /* already closed */ }
    tcp.destroy();
  };

  // Bytes from the game (browser) go to the server before the TCP side is up too.
  const pending = [];
  let connected = false;

  tcp.on('connect', () => {
    connected = true;
    for (const chunk of pending) tcp.write(chunk);
    pending.length = 0;
  });

  ws.on('message', (data, isBinary) => {
    touch();
    const chunk = isBinary ? data : Buffer.from(String(data));
    if (connected) tcp.write(chunk); else pending.push(chunk);
  });

  tcp.on('data', (chunk) => {
    touch();
    ws.send(chunk, { binary: true });
    if (ws.bufferedAmount > MAX_BUFFER) {
      tcp.pause();
      const resume = setInterval(() => {
        if (closed) return clearInterval(resume);
        if (ws.bufferedAmount < MAX_BUFFER / 2) { clearInterval(resume); tcp.resume(); }
      }, 50);
    }
  });

  ws.on('close', close);
  ws.on('error', close);
  tcp.on('close', close);
  tcp.on('error', close);
  touch();
}

server.listen(PORT, HOST, () => {
  console.log(`[socket-proxy] listening on ${HOST}:${PORT}; origins: ${ALLOWED_ORIGINS.join(', ')}`);
});
