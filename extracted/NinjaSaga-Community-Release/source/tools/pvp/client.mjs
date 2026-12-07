// A test client that talks to pvp-server exactly like the Flash client does:
// socket.io 0.9 handshake over HTTP, then web-socket-js framing (masked frames)
// on a raw TCP socket, then "4:::"/"5:::" packets.
//
//   const c = await PvpClient.connect({ base: 'http://127.0.0.1:8080', tcp: { host: '127.0.0.1', port: 3000 } });
//   await c.auth(sessionKey); c.send({ event: 'system_get_user' }); await c.next('system_get_user');
import net from 'node:net';
import { randomBytes } from 'node:crypto';

export class PvpClient {
  static async connect({ base = 'http://127.0.0.1:8080', tcp = { host: '127.0.0.1', port: 3000 } } = {}) {
    const res = await fetch(`${base}/socket.io/1/?time=${Date.now()}`, { method: 'POST' });
    const sid = (await res.text()).split(':')[0];
    const c = new PvpClient();
    await c.open(tcp, sid);
    return c;
  }

  constructor() {
    this.inbox = [];
    this.waiters = [];
    this.buf = Buffer.alloc(0);
    this.upgraded = false;
    this.closed = false;
  }

  open(tcp, sid) {
    return new Promise((resolve, reject) => {
      this.sock = net.connect(tcp.port, tcp.host, () => {
        const key = randomBytes(16).toString('base64');
        this.sock.write(`GET /socket.io/1/flashsocket/${sid} HTTP/1.1\r\nHost: ${tcp.host}:${tcp.port}\r\nUpgrade: websocket\r\n`
          + `Connection: Upgrade\r\nSec-WebSocket-Key: ${key}\r\nOrigin: http://localhost\r\nSec-WebSocket-Version: 13\r\nCookie: \r\n`
          + 'Sec-WebSocket-Protocol: null\r\n\r\n');
      });
      this.sock.on('data', (d) => {
        this.buf = Buffer.concat([this.buf, d]);
        if (!this.upgraded) {
          const end = this.buf.indexOf('\r\n\r\n');
          if (end < 0) return;
          const head = this.buf.subarray(0, end).toString();
          this.buf = this.buf.subarray(end + 4);
          if (!/^HTTP\/1\.1 101 /.test(head)) return reject(new Error('handshake: ' + head.split('\r\n')[0]));
          if (/sec-websocket-protocol/i.test(head)) return reject(new Error('server sent Sec-WebSocket-Protocol'));
          this.upgraded = true;
          resolve();
        }
        this.readFrames();
      });
      this.sock.on('error', reject);
      this.sock.on('close', () => { this.closed = true; });
    });
  }

  readFrames() {
    for (;;) {
      if (this.buf.length < 2) return;
      let len = this.buf[1] & 0x7f, pos = 2;
      if (len === 126) { if (this.buf.length < 4) return; len = this.buf.readUInt16BE(2); pos = 4; }
      else if (len === 127) { if (this.buf.length < 10) return; len = Number(this.buf.readBigUInt64BE(2)); pos = 10; }
      if (this.buf.length < pos + len) return;
      const text = this.buf.subarray(pos, pos + len).toString('utf8');
      this.buf = this.buf.subarray(pos + len);
      if (text.startsWith('4:::')) this.deliver(JSON.parse(text.slice(4)));
    }
  }

  deliver(msg) {
    const i = this.waiters.findIndex((w) => w.match(msg));
    if (i >= 0) { const [w] = this.waiters.splice(i, 1); clearTimeout(w.timer); w.resolve(msg); } else this.inbox.push(msg);
  }

  /** Next message whose event (and optional battle state) matches. */
  next(event, state = null, ms = 5000) {
    const match = (m) => m.event === event && (state === null || m.message?.state === state);
    const i = this.inbox.findIndex(match);
    if (i >= 0) return Promise.resolve(this.inbox.splice(i, 1)[0]);
    return new Promise((resolve, reject) => {
      const w = { match, resolve, timer: setTimeout(() => { this.waiters.splice(this.waiters.indexOf(w), 1); reject(new Error(`timeout waiting for ${event}${state ? ' ' + state : ''}`)); }, ms) };
      this.waiters.push(w);
    });
  }

  frame(text) {
    const payload = Buffer.from(text, 'utf8');
    const mask = randomBytes(4);
    const n = payload.length;
    const head = n < 126 ? Buffer.from([0x81, 0x80 | n]) : Buffer.from([0x81, 0x80 | 126, n >> 8, n & 255]);
    const body = Buffer.alloc(n);
    for (let i = 0; i < n; i++) body[i] = payload[i] ^ mask[i & 3];
    this.sock.write(Buffer.concat([head, mask, body]));
  }

  emit(name, args) { this.frame('5:::' + JSON.stringify({ name, args })); }
  send(obj) { this.frame('4:::' + JSON.stringify(obj)); }
  battle(message) { this.send({ event: 'battle_msg', message }); }

  async auth(sessionKey, place = undefined) {
    this.emit('auth', place ? { sessionKey, place } : { sessionKey });
    return this.next('auth');
  }

  close() { this.sock.destroy(); }
}
