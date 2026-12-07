// Moves objects placed on a sprite's timeline: rewrites the translation of the PlaceObject2/3
// tags of (frame, depth) inside DefineSprite <id>, keeping scale and rotation. Works on an
// uncompressed SWF (FWS) and returns a new one.
//
//   import { movePlaced } from './swf-place.mjs';
//   fws = movePlaced(fws, 47, [{ frame: 9, depth: 4, x: 261.85, y: 378 }]);

class BitReader {
  constructor(buf, byte) { this.b = buf; this.p = byte * 8; }
  u(n) { let v = 0; for (let i = 0; i < n; i++, this.p++) v = v * 2 + ((this.b[this.p >> 3] >> (7 - (this.p & 7))) & 1); return v; }
  s(n) { const v = this.u(n); return n && v >= 2 ** (n - 1) ? v - 2 ** n : v; }
  byte() { return Math.ceil(this.p / 8); }
}

class BitWriter {
  constructor() { this.bits = []; }
  u(v, n) { for (let i = n - 1; i >= 0; i--) this.bits.push(Math.floor(v / 2 ** i) % 2); }
  s(v, n) { this.u(v < 0 ? v + 2 ** n : v, n); }
  bytes() {
    const out = Buffer.alloc(Math.ceil(this.bits.length / 8));
    this.bits.forEach((b, i) => { if (b) out[i >> 3] |= 0x80 >> (i & 7); });
    return out;
  }
}

const nbits = (...vals) => Math.max(1, ...vals.map((v) => (v < 0 ? (-v - 1).toString(2).length : v.toString(2).length) + 1));

/** MATRIX at byte i -> { scale, rotate, end } (scale/rotate as [a, b] raw values or null). */
function readMatrix(buf, i) {
  const r = new BitReader(buf, i);
  let scale = null, rotate = null;
  if (r.u(1)) { const n = r.u(5); scale = [r.s(n), r.s(n)]; }
  if (r.u(1)) { const n = r.u(5); rotate = [r.s(n), r.s(n)]; }
  const n = r.u(5);
  r.s(n); r.s(n);
  return { scale, rotate, end: r.byte() };
}

function writeMatrix({ scale, rotate }, tx, ty) {
  const w = new BitWriter();
  for (const pair of [scale, rotate]) {
    w.u(pair ? 1 : 0, 1);
    if (pair) { const n = nbits(...pair); w.u(n, 5); w.s(pair[0], n); w.s(pair[1], n); }
  }
  const n = tx === 0 && ty === 0 ? 0 : nbits(tx, ty);
  w.u(n, 5);
  if (n) { w.s(tx, n); w.s(ty, n); }
  return w.bytes();
}

function tagHeader(code, len) {
  if (len < 0x3f) { const h = Buffer.alloc(2); h.writeUInt16LE((code << 6) | len); return h; }
  const h = Buffer.alloc(6); h.writeUInt16LE((code << 6) | 0x3f); h.writeUInt32LE(len, 2); return h;
}

/** [{code, data, start, end}] of the tags in buf[from..to). */
function readTags(buf, from, to) {
  const out = [];
  let q = from;
  while (q + 2 <= to) {
    const start = q;
    const h = buf.readUInt16LE(q); q += 2;
    const code = h >> 6; let len = h & 0x3f;
    if (len === 0x3f) { len = buf.readUInt32LE(q); q += 4; }
    out.push({ code, data: buf.subarray(q, q + len), start, end: q + len });
    q += len;
    if (code === 0) break;
  }
  return out;
}

function movePlace(code, data, x, y) {
  const flags = data[0];
  if (!(flags & 0x04)) throw new Error('placement without a matrix');
  let i = code === 26 ? 3 : 4;                                  // flags (+ flags2), depth
  if (code === 70 && data[1] & 0x08) i = data.indexOf(0, i) + 1;   // class name
  if (flags & 0x02) i += 2;                                     // character id
  const m = readMatrix(data, i);
  return Buffer.concat([data.subarray(0, i), writeMatrix(m, Math.round(x * 20), Math.round(y * 20)), data.subarray(m.end)]);
}

export function movePlaced(fws, spriteId, moves) {
  if (fws.toString('latin1', 0, 3) !== 'FWS') throw new Error('movePlaced needs an uncompressed SWF');
  const nb = fws[8] >> 3;
  const first = 8 + Math.ceil((5 + nb * 4) / 8) + 4;
  const top = readTags(fws, first, fws.length);
  const sprite = top.find((t) => t.code === 39 && t.data.readUInt16LE(0) === spriteId);
  if (!sprite) throw new Error(`no sprite ${spriteId}`);
  const inner = readTags(sprite.data, 4, sprite.data.length);
  let frame = 0;
  const done = new Set();
  const parts = [sprite.data.subarray(0, 4)];
  for (const t of inner) {
    let data = t.data;
    if (t.code === 26 || t.code === 70) {
      const depth = data.readUInt16LE(t.code === 26 ? 1 : 2);
      const mv = moves.find((m) => m.frame === frame && m.depth === depth);
      if (mv && data[0] & 0x04) { data = movePlace(t.code, data, mv.x, mv.y); done.add(mv); }
    }
    parts.push(tagHeader(t.code, data.length), data);
    if (t.code === 1) frame++;
  }
  const missing = moves.filter((m) => !done.has(m));
  if (missing.length) throw new Error(`sprite ${spriteId}: no placement for ${JSON.stringify(missing)}`);
  const spriteData = Buffer.concat(parts);
  // DefineSprite always uses the long header (its length is rarely < 63 and players accept it)
  const spriteTag = Buffer.concat([tagHeader(39, spriteData.length), spriteData]);
  const out = Buffer.concat([fws.subarray(0, sprite.start), spriteTag, fws.subarray(sprite.end)]);
  out.writeUInt32LE(out.length, 4);
  return out;
}
