// Embeds a file into an uncompressed SWF as a ByteArray class, the way Flex [Embed] does:
// DefineBinaryData + a DoABC2 block with `public class <name> extends flash.utils.ByteArray {}`
// + a SymbolClass entry linking the two. `new <name>()` then holds the bytes.
//
//   import { embedBinary } from './swf-embed.mjs';
//   const fws2 = embedBinary(fws, 'gj_ns_items', Buffer.from(json));

const DEFINERS = new Set([2, 6, 7, 10, 11, 13, 14, 20, 21, 22, 32, 33, 34, 35, 36, 37, 39, 46, 48, 60, 62, 73, 75, 83, 84, 87, 88, 90, 91]);

function u30(v) {
  const out = [];
  do {
    let b = v & 0x7f;
    v = Math.floor(v / 128);
    if (v > 0) b |= 0x80;
    out.push(b);
  } while (v > 0);
  return Buffer.from(out);
}

const pool = (entries) => Buffer.concat([u30(entries.length ? entries.length + 1 : 0), ...entries]);
const str = (s) => { const b = Buffer.from(s, 'utf8'); return Buffer.concat([u30(b.length), b]); };

/** ABC for `public class <name> extends <pkg>.<base> {}` (sealed, empty constructor). */
export function abcClass(name, pkg = 'flash.utils', base = 'ByteArray', sealed = true) {
  const strings = ['', pkg, base, name];
  const s = (x) => strings.indexOf(x) + 1;
  const cpool = Buffer.concat([
    pool([]), pool([]), pool([]),
    pool(strings.map(str)),
    pool([Buffer.from([0x16, ...u30(s(''))]), Buffer.from([0x16, ...u30(s(pkg))])]),   // 1 public, 2 base package
    pool([]),
    pool([Buffer.from([0x07, ...u30(2), ...u30(s(base))]), Buffer.from([0x07, ...u30(1), ...u30(s(name))])]),   // 1 base, 2 class
  ]);
  const method = Buffer.from([0, 0, 0, 0]);
  const body = (m, code, maxStack, init) => Buffer.concat([u30(m), u30(maxStack), u30(1), u30(init), u30(init + 1), u30(code.length), code, u30(0), u30(0)]);
  const scriptInit = Buffer.from([0xd0, 0x30, 0x65, 0x00, 0x60, 1, 0x58, 0, 0x68, 2, 0x47]);   // getlex base; newclass 0; initproperty
  const iinit = Buffer.from([0xd0, 0x30, 0xd0, 0x49, 0x00, 0x47]);
  const cinit = Buffer.from([0xd0, 0x30, 0x47]);
  return Buffer.concat([
    Buffer.from([16, 0, 46, 0]), cpool,
    u30(3), method, method, method,           // 0 script init, 1 iinit, 2 cinit
    u30(0),                                   // metadata
    u30(1), Buffer.from([2, 1, sealed ? 0x01 : 0x00, 0, 1, 0]),   // instance: name 2, super 1, sealed or dynamic, no interfaces, iinit 1, no traits
    Buffer.from([2, 0]),                      // class: cinit 2, no traits
    u30(1), Buffer.from([0, 1, 2, 0x04, 1, 0]),   // script: init 0, one class trait (slot 1, class 0)
    u30(3), body(0, scriptInit, 2, 0), body(1, iinit, 1, 1), body(2, cinit, 1, 1),
  ]);
}

function tag(code, data) {
  const head = Buffer.alloc(6);
  head.writeUInt16LE((code << 6) | 0x3f, 0);
  head.writeUInt32LE(data.length, 2);
  return Buffer.concat([head, data]);
}

/** Returns a new FWS buffer with `bytes` embedded as class `name` (inserted before the first frame ends). */
export function embedBinary(fws, name, bytes) {
  const nb = fws[8] >> 3;
  let q = 8 + Math.ceil((5 + nb * 4) / 8) + 4;
  const start = q;
  let maxId = 0, firstFrame = -1;
  while (q + 2 <= fws.length) {
    const h = fws.readUInt16LE(q);
    const code = h >> 6;
    let len = h & 0x3f, hl = 2;
    if (len === 0x3f) { len = fws.readUInt32LE(q + 2); hl = 6; }
    if (DEFINERS.has(code) && len >= 2) maxId = Math.max(maxId, fws.readUInt16LE(q + hl));
    if (code === 1 && firstFrame < 0) firstFrame = q;
    if (code === 0) break;
    q += hl + len;
  }
  if (firstFrame < 0 || start < 0) throw new Error('embedBinary: no frame');
  const id = maxId + 1;
  if (id > 0xffff) throw new Error('embedBinary: no free character id');
  const bin = Buffer.alloc(6); bin.writeUInt16LE(id, 0);
  const abc = abcClass(name);
  const doabc = Buffer.concat([Buffer.from([1, 0, 0, 0]), Buffer.from(name + '\0', 'utf8'), abc]);
  const sc = Buffer.concat([Buffer.from([1, 0, id & 0xff, id >> 8]), Buffer.from(name + '\0', 'utf8')]);
  const added = Buffer.concat([tag(87, Buffer.concat([bin, bytes])), tag(82, doabc), tag(76, sc)]);
  const out = Buffer.concat([fws.subarray(0, firstFrame), added, fws.subarray(firstFrame)]);
  out.writeUInt32LE(out.length, 4);
  return out;
}

/**
 * AMF3 bytes of a JSON-like value (what ByteArray.readObject() reads). Old SWF versions have no
 * JSON class in Ruffle or Flash Player, but every version can read AMF3.
 */
export function amf3(value) {
  const parts = [];
  const strings = new Map();
  const u29 = (v) => {
    if (v < 0x80) return [v];
    if (v < 0x4000) return [((v >> 7) & 0x7f) | 0x80, v & 0x7f];
    if (v < 0x200000) return [((v >> 14) & 0x7f) | 0x80, ((v >> 7) & 0x7f) | 0x80, v & 0x7f];
    if (v < 0x40000000) return [((v >> 22) & 0x7f) | 0x80, ((v >> 15) & 0x7f) | 0x80, ((v >> 8) & 0x7f) | 0x80, v & 0xff];
    throw new Error('amf3: value too large');
  };
  const push = (bytes) => parts.push(Buffer.from(bytes));
  const str = (s) => {
    if (s === '') return push([0x01]);
    if (strings.has(s)) return push(u29(strings.get(s) << 1));
    strings.set(s, strings.size);
    const b = Buffer.from(s, 'utf8');
    push(u29((b.length << 1) | 1));
    parts.push(b);
  };
  const write = (v) => {
    if (v === null || v === undefined) return push([0x01]);
    if (v === false) return push([0x02]);
    if (v === true) return push([0x03]);
    if (typeof v === 'number') {
      if (Number.isInteger(v) && v >= -0x10000000 && v <= 0x0fffffff) return push([0x04, ...u29(v & 0x1fffffff)]);
      const b = Buffer.alloc(9); b[0] = 0x05; b.writeDoubleBE(v, 1); return parts.push(b);
    }
    if (typeof v === 'string') { push([0x06]); return str(v); }
    if (Array.isArray(v)) {
      push([0x09, ...u29((v.length << 1) | 1), 0x01]);
      return v.forEach(write);
    }
    push([0x0a, 0x0b, 0x01]);            // anonymous dynamic object, inline traits, no sealed members
    for (const [k, x] of Object.entries(v)) { str(k); write(x); }
    return push([0x01]);
  };
  write(value);
  return Buffer.concat(parts);
}

/**
 * Returns a new FWS buffer where the symbol of class `from` is also linked as class `name`
 * (a dynamic MovieClip subclass), for files that name a part differently than the game asks.
 */
export function aliasClass(fws, from, name) {
  const nb = fws[8] >> 3;
  let q = 8 + Math.ceil((5 + nb * 4) / 8) + 4;
  let id = -1, firstFrame = -1;
  while (q + 2 <= fws.length) {
    const h = fws.readUInt16LE(q);
    const code = h >> 6;
    let len = h & 0x3f, hl = 2;
    if (len === 0x3f) { len = fws.readUInt32LE(q + 2); hl = 6; }
    if (code === 76) {
      const d = fws.subarray(q + hl, q + hl + len);
      let p = 2;
      for (let n = d.readUInt16LE(0); n > 0; n--) {
        const cid = d.readUInt16LE(p);
        const end = d.indexOf(0, p + 2);
        if (d.toString('utf8', p + 2, end) === from) id = cid;
        p = end + 1;
      }
    }
    if (code === 1 && firstFrame < 0) firstFrame = q;
    if (code === 0) break;
    q += hl + len;
  }
  if (id < 0) throw new Error(`aliasClass: no class ${from}`);
  const doabc = Buffer.concat([Buffer.from([1, 0, 0, 0]), Buffer.from(name + '\0', 'utf8'), abcClass(name, 'flash.display', 'MovieClip', false)]);
  const sc = Buffer.concat([Buffer.from([1, 0, id & 0xff, id >> 8]), Buffer.from(name + '\0', 'utf8')]);
  const at = firstFrame >= 0 ? firstFrame : q;
  const out = Buffer.concat([fws.subarray(0, at), tag(82, doabc), tag(76, sc), fws.subarray(at)]);
  out.writeUInt32LE(out.length, 4);
  return out;
}
