// Pet SWFs without an "icon" class (old 3.3 pets from the extra sets: Suzu, Leiko, Easa, Tomaru,
// Inokuchi, Yamaru, Yajiro, Hiragi, Ponpoco, Dorimaru, Yobi). 3.3 draws a pet's icon from its own
// file (Item.getPetIcon / Pet.getPetIcon ask for the class "icon"), so these pets showed an empty
// box in reward windows, the Encyclopedia and the pet lists. The build gives them one, the way
// 3.3's own pet icons are made: a 100 x 100 box at (-50, -100) masking the pet's picture. The
// picture is the file's own icon art when it is saved under another name (Yobi: "Icon_mc"),
// else its StaticFullBody fitted into the box.
//
//   import { addPetIcon } from './pet-icons.mjs';
//   const out = addPetIcon(fwsBuffer);   // null when the file has an "icon" already

const BOX = { x: -50, y: -100, w: 100, h: 100 };   // pixels
const FIT = 0.92;                                   // of the box the picture fills

// ---------------------------------------------------------------------------- reading
function readTags(b, start, end) {
  const out = [];
  let pos = start;
  while (pos + 2 <= end) {
    const h = b.readUInt16LE(pos);
    const at = pos;
    pos += 2;
    const code = h >> 6;
    let len = h & 0x3f;
    if (len === 0x3f) { len = b.readUInt32LE(pos); pos += 4; }
    out.push({ code, at, pos, len, end: pos + len });
    pos += len;
    if (code === 0) break;
  }
  return out;
}

class BitReader {
  constructor(b, p) { this.b = b; this.p = p * 8; }
  u(n) { let v = 0; for (let i = 0; i < n; i++, this.p++) v = v * 2 + ((this.b[this.p >> 3] >> (7 - (this.p & 7))) & 1); return v; }
  s(n) { const v = this.u(n); return n && v >= 2 ** (n - 1) ? v - 2 ** n : v; }
}
function readRect(b, p) {
  const r = new BitReader(b, p);
  const n = r.u(5);
  const x0 = r.s(n), x1 = r.s(n), y0 = r.s(n), y1 = r.s(n);
  return { x0: x0 / 20, x1: x1 / 20, y0: y0 / 20, y1: y1 / 20 };
}
function readMatrix(b, p) {
  const r = new BitReader(b, p);
  const m = { a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0 };
  if (r.u(1)) { const n = r.u(5); m.a = r.s(n) / 65536; m.d = r.s(n) / 65536; }
  if (r.u(1)) { const n = r.u(5); m.b = r.s(n) / 65536; m.c = r.s(n) / 65536; }
  const n = r.u(5);
  m.tx = r.s(n) / 20;
  m.ty = r.s(n) / 20;
  return m;
}

const SHAPES = new Set([2, 22, 32, 83, 46, 84, 11, 33, 37]);   // a bounds RECT right after the id
/** the bounds of a character's first frame (pixels), or null */
function bounds(b, defs, id, seen = new Set()) {
  const t = defs.get(id);
  if (!t || seen.has(id)) return null;
  if (SHAPES.has(t.code)) return readRect(b, t.pos + 2);
  if (t.code !== 39) return null;
  seen.add(id);
  let box = null;
  for (const c of readTags(b, t.pos + 4, t.end)) {
    if (c.code === 1 || c.code === 0) break;
    if (c.code !== 26 && c.code !== 70) continue;
    let p = c.pos;
    const flags = b[p++];
    const flags2 = c.code === 70 ? b[p++] : 0;
    p += 2;                                                         // depth
    if (c.code === 70 && (flags2 & 0x08)) p = b.indexOf(0, p) + 1;  // class name
    if (!(flags & 0x02)) continue;                                  // a move of something placed before
    const ch = b.readUInt16LE(p); p += 2;
    const m = flags & 0x04 ? readMatrix(b, p) : { a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0 };
    const cb = bounds(b, defs, ch, seen);
    if (!cb) continue;
    for (const [x, y] of [[cb.x0, cb.y0], [cb.x1, cb.y0], [cb.x0, cb.y1], [cb.x1, cb.y1]]) {
      const X = m.a * x + m.c * y + m.tx, Y = m.b * x + m.d * y + m.ty;
      box = box ? { x0: Math.min(box.x0, X), y0: Math.min(box.y0, Y), x1: Math.max(box.x1, X), y1: Math.max(box.y1, Y) } : { x0: X, y0: Y, x1: X, y1: Y };
    }
  }
  seen.delete(id);
  return box;
}

// ---------------------------------------------------------------------------- writing
class BitWriter {
  constructor() { this.bits = []; }
  u(v, n) { for (let i = n - 1; i >= 0; i--) this.bits.push(Math.floor(v / 2 ** i) % 2); }
  s(v, n) { this.u(v < 0 ? v + 2 ** n : v, n); }
  bytes() {
    const b = [...this.bits];
    while (b.length % 8) b.push(0);
    const out = Buffer.alloc(b.length / 8);
    for (let i = 0; i < b.length; i++) if (b[i]) out[i >> 3] |= 0x80 >> (i & 7);
    return out;
  }
}
const nbits = (...vals) => Math.max(Math.max(...vals.map((v) => Math.abs(v))).toString(2).length + 1, 2);
function tag(code, data) {
  if (data.length < 0x3f) return Buffer.concat([u16((code << 6) | data.length), data]);
  const h = Buffer.alloc(6);
  h.writeUInt16LE((code << 6) | 0x3f, 0);
  h.writeUInt32LE(data.length, 2);
  return Buffer.concat([h, data]);
}
function u16(v) { const b = Buffer.alloc(2); b.writeUInt16LE(v); return b; }
function rectBytes(x0, x1, y0, y1) {
  const w = new BitWriter();
  const n = nbits(x0, x1, y0, y1);
  w.u(n, 5);
  for (const v of [x0, x1, y0, y1]) w.s(v, n);
  return w.bytes();
}
function matrixBytes(scale, tx, ty) {
  const w = new BitWriter();
  const s = Math.round(scale * 65536);
  w.u(1, 1);
  const ns = nbits(s);
  w.u(ns, 5); w.s(s, ns); w.s(s, ns);
  w.u(0, 1);
  const X = Math.round(tx * 20), Y = Math.round(ty * 20);
  const nt = nbits(X, Y);
  w.u(nt, 5); w.s(X, nt); w.s(Y, nt);
  return w.bytes();
}
/** DefineShape: the icon box, one solid fill (a mask: its colour never shows) */
function boxShape(id) {
  const x = BOX.x * 20, y = BOX.y * 20, w = BOX.w * 20, h = BOX.h * 20;
  const head = Buffer.concat([u16(id), rectBytes(x, x + w, y, y + h), Buffer.from([1, 0x00, 0xff, 0xff, 0xff, 0])]);
  const s = new BitWriter();
  s.u(1, 4); s.u(0, 4);                       // fill bits, line bits
  s.u(0, 1); s.u(0b00101, 5);                 // style change: fill style 1, move to
  const nm = nbits(x, y);
  s.u(nm, 5); s.s(x, nm); s.s(y, nm);
  s.u(1, 1);                                  // fill style 1 = 1
  for (const [dx, dy] of [[w, 0], [0, h], [-w, 0], [0, -h]]) {
    const n = nbits(dx, dy);
    s.u(1, 1); s.u(1, 1); s.u(n - 2, 4); s.u(1, 1); s.s(dx, n); s.s(dy, n);
  }
  s.u(0, 6);                                  // end
  return tag(2, Buffer.concat([head, s.bytes()]));
}
function place(depth, ch, { clip = 0, matrix = null } = {}) {
  const flags = 0x02 | (matrix ? 0x04 : 0) | (clip ? 0x40 : 0);
  return tag(26, Buffer.concat([Buffer.from([flags]), u16(depth), u16(ch), matrix || Buffer.alloc(0), clip ? u16(clip) : Buffer.alloc(0)]));
}

// ABC for `public dynamic class icon extends flash.display.MovieClip {}` (as tools/ninjasage/swf_convert.py)
function u30(v) { const out = []; do { let b = v & 0x7f; v = Math.floor(v / 128); if (v) b |= 0x80; out.push(b); } while (v); return Buffer.from(out); }
function abcForIcon() {
  const strings = ['', 'flash.display', 'MovieClip', 'icon'];
  const str = (s) => Buffer.concat([u30(Buffer.byteLength(s)), Buffer.from(s)]);
  const pool = (entries) => Buffer.concat([u30(entries.length ? entries.length + 1 : 0), ...entries]);
  const cpool = Buffer.concat([
    pool([]), pool([]), pool([]),
    pool(strings.map(str)),
    pool([Buffer.from([0x16, 1]), Buffer.from([0x16, 2])]),          // public "", package flash.display
    pool([]),
    pool([Buffer.from([0x07, 2, 3]), Buffer.from([0x07, 1, 4])]),     // flash.display:MovieClip, :icon
  ]);
  const method = Buffer.from([0, 0, 0, 0]);
  const init = Buffer.from([0xd0, 0x30, 0x65, 0x00, 0x60, 1, 0x58, 0, 0x68, 2, 0x47]);
  const iinit = Buffer.from([0xd0, 0x30, 0xd0, 0x49, 0x00, 0x47]);
  const cinit = Buffer.from([0xd0, 0x30, 0x47]);
  const body = (m, stack, locals, scope0, scope1, code) => Buffer.concat([u30(m), u30(stack), u30(locals), u30(scope0), u30(scope1), u30(code.length), code, u30(0), u30(0)]);
  return Buffer.concat([
    Buffer.from([16, 0, 46, 0]), cpool,
    u30(3), method, method, method,                                  // script init, iinit, cinit
    u30(0),                                                          // metadata
    u30(1), Buffer.from([2, 1, 0x00, 0, 1, 0]),                      // instance: name, super, dynamic, no interfaces, iinit 1, no traits
    Buffer.from([2, 0]),                                             // class: cinit 2, no traits
    u30(1), Buffer.from([0, 1, 2, 0x04, 1, 0]),                      // script: init 0, one class trait
    u30(3), body(0, 2, 1, 0, 1, init), body(1, 1, 1, 1, 2, iinit), body(2, 1, 1, 1, 2, cinit),
  ]);
}

// ---------------------------------------------------------------------------- the step
/** FWS bytes with an "icon" added, plus how it was made; null when the file has one or cannot get one. */
export function addPetIcon(fws) {
  const b = fws.subarray(8);
  const start = Math.ceil((5 + 4 * (b[0] >> 3)) / 8) + 4;
  const top = readTags(b, start, b.length);
  const defs = new Map();
  const linked = new Map();
  let maxId = 0;
  for (const t of top) {
    if ([2, 22, 32, 83, 46, 84, 11, 33, 37, 39, 6, 21, 35, 20, 36, 90, 7, 34, 10, 48, 75, 14, 87].includes(t.code) && t.len >= 2) {
      const id = b.readUInt16LE(t.pos);
      defs.set(id, t);
      maxId = Math.max(maxId, id);
    }
    if (t.code === 76) {
      let p = t.pos;
      const n = b.readUInt16LE(p); p += 2;
      for (let i = 0; i < n; i++) { const id = b.readUInt16LE(p); p += 2; const e = b.indexOf(0, p); linked.set(b.toString('utf8', p, e), id); p = e + 1; }
    }
  }
  if (linked.has('icon')) return null;
  const firstFrame = top.find((t) => t.code === 1);
  if (!firstFrame) return null;
  const maskId = maxId + 1, iconId = maxId + 2;
  let parts, how;
  if (linked.has('Icon_mc')) {
    parts = [place(1, linked.get('Icon_mc'))];
    how = 'its Icon_mc';
  } else {
    const body = linked.get('StaticFullBody');
    if (body == null || defs.get(body).at > firstFrame.at) return null;
    const bb = bounds(b, defs, body);
    if (!bb || bb.x1 <= bb.x0 || bb.y1 <= bb.y0) return null;
    const w = bb.x1 - bb.x0, h = bb.y1 - bb.y0;
    const s = Math.min((BOX.w * FIT) / w, (BOX.h * FIT) / h);
    const tx = BOX.x + (BOX.w - w * s) / 2 - bb.x0 * s;
    const ty = BOX.y + (BOX.h - h * s) / 2 - bb.y0 * s;
    parts = [place(1, maskId, { clip: 2 }), place(2, body, { matrix: matrixBytes(s, tx, ty) })];
    how = `StaticFullBody x${s.toFixed(2)}`;
  }
  const sprite = tag(39, Buffer.concat([u16(iconId), u16(1), ...parts, tag(1, Buffer.alloc(0)), tag(0, Buffer.alloc(0))]));
  const abc = tag(82, Buffer.concat([Buffer.from([1, 0, 0, 0]), Buffer.from('gjicon\0'), abcForIcon()]));
  const symbol = tag(76, Buffer.concat([u16(1), u16(iconId), Buffer.from('icon\0')]));
  const added = Buffer.concat([how === 'its Icon_mc' ? Buffer.alloc(0) : boxShape(maskId), sprite, abc, symbol]);
  const out = Buffer.concat([fws.subarray(0, 8), b.subarray(0, firstFrame.at), added, b.subarray(firstFrame.at)]);
  out.writeUInt32LE(out.length, 4);
  return { buffer: out, how };
}
