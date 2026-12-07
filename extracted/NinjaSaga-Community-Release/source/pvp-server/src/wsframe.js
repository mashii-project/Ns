// Minimal RFC 6455 server side for an already-upgraded socket.
// The game client (web-socket-js inside the Flash client) sends masked text frames;
// we answer with unmasked text frames. Only what that client uses is supported.
import { createHash } from 'node:crypto';

const GUID = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';
export const MAX_FRAME = 256 * 1024;

export function acceptKey(key) {
  return createHash('sha1').update(String(key) + GUID).digest('base64');
}

/** The 101 reply. No Sec-WebSocket-Protocol: the client asks for [null] and only accepts a missing header. */
export function handshakeResponse(key) {
  return 'HTTP/1.1 101 Switching Protocols\r\n'
    + 'Upgrade: websocket\r\n'
    + 'Connection: Upgrade\r\n'
    + `Sec-WebSocket-Accept: ${acceptKey(key)}\r\n\r\n`;
}

export function encodeText(text) {
  const payload = Buffer.from(text, 'utf8');
  const n = payload.length;
  let head;
  if (n < 126) {
    head = Buffer.from([0x81, n]);
  } else if (n < 65536) {
    head = Buffer.alloc(4);
    head[0] = 0x81; head[1] = 126; head.writeUInt16BE(n, 2);
  } else {
    head = Buffer.alloc(10);
    head[0] = 0x81; head[1] = 127; head.writeBigUInt64BE(BigInt(n), 2);
  }
  return Buffer.concat([head, payload]);
}

export function encodeControl(opcode, payload = Buffer.alloc(0)) {
  return Buffer.concat([Buffer.from([0x80 | opcode, payload.length]), payload]);
}

/**
 * Incremental parser. push(chunk) returns the complete frames:
 * [{ opcode, text|payload }]. Throws on protocol errors (caller closes).
 */
export class FrameParser {
  constructor() {
    this.buf = Buffer.alloc(0);
    this.fragments = [];
  }

  push(chunk) {
    this.buf = this.buf.length ? Buffer.concat([this.buf, chunk]) : chunk;
    const out = [];
    for (;;) {
      if (this.buf.length < 2) break;
      const b0 = this.buf[0], b1 = this.buf[1];
      const fin = (b0 & 0x80) !== 0;
      const opcode = b0 & 0x0f;
      const masked = (b1 & 0x80) !== 0;
      let len = b1 & 0x7f;
      let pos = 2;
      if (len === 126) {
        if (this.buf.length < 4) break;
        len = this.buf.readUInt16BE(2); pos = 4;
      } else if (len === 127) {
        if (this.buf.length < 10) break;
        const big = this.buf.readBigUInt64BE(2);
        if (big > BigInt(MAX_FRAME)) throw new Error('frame too large');
        len = Number(big); pos = 10;
      }
      if (len > MAX_FRAME) throw new Error('frame too large');
      if (!masked) throw new Error('client frames must be masked');
      if (this.buf.length < pos + 4 + len) break;
      const mask = this.buf.subarray(pos, pos + 4);
      const payload = Buffer.alloc(len);
      for (let i = 0; i < len; i++) payload[i] = this.buf[pos + 4 + i] ^ mask[i & 3];
      this.buf = this.buf.subarray(pos + 4 + len);

      if (opcode === 0x0 || opcode === 0x1 || opcode === 0x2) {
        this.fragments.push(payload);
        if (fin) {
          const whole = Buffer.concat(this.fragments);
          this.fragments = [];
          if (whole.length > MAX_FRAME) throw new Error('message too large');
          out.push({ opcode: 0x1, text: whole.toString('utf8') });
        }
      } else {
        out.push({ opcode, payload });
      }
    }
    return out;
  }
}
