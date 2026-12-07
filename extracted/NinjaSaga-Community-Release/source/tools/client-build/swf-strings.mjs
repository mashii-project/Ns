// Exact-match string replacement in the ActionScript 3 constant pools of an
// uncompressed (FWS) SWF. Only whole strings are replaced, so code is never
// recompiled and nothing else in the file changes.
//
//   import { replaceStrings } from './swf-strings.mjs';
//   const { buffer, counts } = replaceStrings(fwsBuffer, new Map([['old', 'new']]));

const TAG_DOABC = 72;
const TAG_DOABC2 = 82;

class Reader {
  constructor(buf, pos = 0) { this.buf = buf; this.pos = pos; }
  u8() { return this.buf[this.pos++]; }
  u16() { const v = this.buf.readUInt16LE(this.pos); this.pos += 2; return v; }
  u32() { const v = this.buf.readUInt32LE(this.pos); this.pos += 4; return v; }
  // u30 / u32 / s32 variable-length encoding (1-5 bytes, 7 bits each)
  vu() {
    let result = 0, shift = 0, b;
    for (let i = 0; i < 5; i++) {
      b = this.u8();
      result += (b & 0x7f) * 2 ** shift;
      if (!(b & 0x80)) break;
      shift += 7;
    }
    return result;
  }
  skipVu() { for (let i = 0; i < 5; i++) { if (!(this.u8() & 0x80)) return; } }
}

function encodeU30(value) {
  const out = [];
  do {
    let b = value & 0x7f;
    value = Math.floor(value / 128);
    if (value > 0) b |= 0x80;
    out.push(b);
  } while (value > 0);
  return Buffer.from(out);
}

/** Keys ending in "*" are prefix rules: "http://a/*" -> "http://b/" rewrites "http://a/x" to "http://b/x". */
const prefixCache = new WeakMap();
function prefixes(map) {
  if (!(map instanceof Map)) return [];
  if (!prefixCache.has(map)) {
    prefixCache.set(map, [...map].filter(([k]) => k.endsWith('*')).map(([k, v]) => [k.slice(0, -1), v])
      .sort((a, b) => b[0].length - a[0].length));
  }
  return prefixCache.get(map);
}

/** Rewrite the string pool of one ABC block. Returns { abc, changed }. */
function patchAbc(abc, map, counts) {
  const r = new Reader(abc);
  r.u16(); r.u16(); // minor, major version

  const intCount = r.vu();
  for (let i = 1; i < intCount; i++) r.skipVu();
  const uintCount = r.vu();
  for (let i = 1; i < uintCount; i++) r.skipVu();
  const doubleCount = r.vu();
  r.pos += Math.max(0, doubleCount - 1) * 8;

  const poolStart = r.pos;
  const stringCount = r.vu();
  const strings = [];
  let changed = false;
  for (let i = 1; i < stringCount; i++) {
    const len = r.vu();
    const raw = abc.subarray(r.pos, r.pos + len);
    r.pos += len;
    const s = raw.toString('utf8');
    const prefix = map.has(s) ? null : prefixes(map).find(([p]) => s.startsWith(p));
    if (map.has(s)) {
      strings.push(Buffer.from(map.get(s), 'utf8'));
      counts.set(s, (counts.get(s) || 0) + 1);
      changed = true;
    } else if (prefix) {
      strings.push(Buffer.from(prefix[1] + s.slice(prefix[0].length), 'utf8'));
      counts.set(prefix[0] + '*', (counts.get(prefix[0] + '*') || 0) + 1);
      changed = true;
    } else {
      strings.push(raw);
    }
  }
  const poolEnd = r.pos;
  if (!changed) return { abc, changed: false };

  const parts = [abc.subarray(0, poolStart), encodeU30(stringCount)];
  for (const s of strings) parts.push(encodeU30(s.length), s);
  parts.push(abc.subarray(poolEnd));
  return { abc: Buffer.concat(parts), changed: true };
}

function tagHeader(code, length) {
  const h = Buffer.alloc(6);
  h.writeUInt16LE((code << 6) | 0x3f, 0);
  h.writeUInt32LE(length, 2);
  return h;
}

/**
 * @param {Buffer} swf  uncompressed SWF (starts with "FWS")
 * @param {Map<string,string>} map  exact old string -> new string
 */
export function replaceStrings(swf, map) {
  if (swf.toString('latin1', 0, 3) !== 'FWS') {
    throw new Error('Expected an uncompressed SWF (FWS). Decompress it first.');
  }

  // Header: signature(3) version(1) length(4), then a bit-packed RECT, frame rate, frame count.
  const nbits = swf[8] >> 3;
  const rectBytes = Math.ceil((5 + nbits * 4) / 8);
  const tagsStart = 8 + rectBytes + 4;

  const counts = new Map();
  const out = [swf.subarray(0, tagsStart)];
  const r = new Reader(swf, tagsStart);

  while (r.pos < swf.length) {
    const start = r.pos;
    const codeAndLen = r.u16();
    const code = codeAndLen >> 6;
    let len = codeAndLen & 0x3f;
    if (len === 0x3f) len = r.u32();
    const bodyStart = r.pos;
    const body = swf.subarray(bodyStart, bodyStart + len);
    r.pos = bodyStart + len;

    if (code === TAG_DOABC2 || code === TAG_DOABC) {
      let prefixLen = 0;
      if (code === TAG_DOABC2) {
        // u32 flags + null-terminated name
        let p = 4;
        while (body[p] !== 0) p++;
        prefixLen = p + 1;
      }
      const { abc, changed } = patchAbc(body.subarray(prefixLen), map, counts);
      if (changed) {
        const newBody = Buffer.concat([body.subarray(0, prefixLen), abc]);
        out.push(tagHeader(code, newBody.length), newBody);
        continue;
      }
    }

    out.push(swf.subarray(start, r.pos));
    if (code === 0) break; // End tag
  }
  if (r.pos < swf.length) out.push(swf.subarray(r.pos));

  const result = Buffer.concat(out);
  result.writeUInt32LE(result.length, 4);
  return { buffer: result, counts };
}

/** Every constant-pool string in the SWF (for checks and tests). */
export function listStrings(swf) {
  const seen = new Set();
  const probe = new Map();
  // Reuse the parser with a map that never matches, collecting strings on the way.
  const handler = { has: (s) => { seen.add(s); return false; }, get: () => undefined };
  replaceStrings(swf, handler);
  probe.clear();
  return seen;
}
