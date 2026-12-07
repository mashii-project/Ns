// One game client connection: socket.io 0.9 packets over the client's WebSocket.
//
// Packets are "type:id:endpoint:data". The client sends
//   5:::{"name":"auth","args":{...}}   (emit)
//   4:::{...json with "event"...}      (send)
//   2::                                (heartbeat)
// and reads "4:::{json}" messages (Socket.onMessage switches on data.event).
import { EventEmitter } from 'node:events';
import { FrameParser, encodeText, encodeControl } from './wsframe.js';

const HEARTBEAT_MS = 25_000;
const IDLE_MS = 120_000;
const MAX_MSG = 64 * 1024;

/** JSON with every non-ASCII character escaped: the client un-escapes what it reads (unescape()). */
export function jsonAscii(value) {
  return JSON.stringify(value).replace(/[\u007f-￿%]/g, (c) => '\\u' + c.charCodeAt(0).toString(16).padStart(4, '0'));
}

let nextId = 1;

export class Connection extends EventEmitter {
  constructor(socket, ip) {
    super();
    this.id = nextId++;
    this.socket = socket;
    this.ip = ip;
    this.parser = new FrameParser();
    this.closed = false;
    this.player = null;          // set by the hub after auth
    this.lastSeen = Date.now();
    socket.setNoDelay(true);
    socket.on('data', (chunk) => this.onData(chunk));
    socket.on('close', () => this.close('socket closed'));
    socket.on('end', () => this.close('client ended'));   // upgraded http sockets are half-open
    socket.on('error', () => this.close('socket error'));
    this.heartbeat = setInterval(() => {
      if (Date.now() - this.lastSeen > IDLE_MS) return this.close('idle');
      this.raw('2::');
    }, HEARTBEAT_MS);
    this.raw('1::');
  }

  onData(chunk) {
    this.lastSeen = Date.now();
    let frames;
    try {
      frames = this.parser.push(chunk);
    } catch (e) {
      return this.close('bad frame: ' + e.message);
    }
    for (const f of frames) {
      if (f.opcode === 0x1) this.onPacket(f.text);
      else if (f.opcode === 0x8) return this.close('client close');
      else if (f.opcode === 0x9) this.write(encodeControl(0xA, f.payload));
    }
  }

  onPacket(text) {
    if (text.length > MAX_MSG) return this.close('message too large');
    const type = text[0];
    let i = -1;
    for (let n = 0; n < 3; n++) { i = text.indexOf(':', i + 1); if (i < 0) break; }
    const data = i < 0 ? '' : text.slice(i + 1);
    try {
      switch (type) {
        case '0': return this.close('client disconnect');
        case '2': return undefined;     // heartbeat
        case '4': return this.emit('message', JSON.parse(data));
        case '5': {
          const ev = JSON.parse(data);
          return this.emit('message', Object.assign({ event: String(ev.name || '') }, typeof ev.args === 'object' && ev.args && !Array.isArray(ev.args) ? ev.args : { args: ev.args }));
        }
        default: return undefined;
      }
    } catch {
      return this.close('bad packet');
    }
  }

  /** Send a message object to the client ({event: ..., ...}). */
  send(obj) {
    this.raw('4:::' + jsonAscii(obj));
  }

  raw(packet) {
    this.write(encodeText(packet));
  }

  write(buf) {
    if (this.closed) return;
    try { this.socket.write(buf); } catch { this.close('write failed'); }
  }

  close(reason = '') {
    if (this.closed) return;
    this.closed = true;
    clearInterval(this.heartbeat);
    try { this.socket.write(encodeText('0::')); } catch { /* gone */ }
    try { this.socket.end(); } catch { /* gone */ }
    setTimeout(() => this.socket.destroy(), 1000).unref();
    this.emit('close', reason);
  }
}
