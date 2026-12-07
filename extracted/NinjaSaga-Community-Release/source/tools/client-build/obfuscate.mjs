// Release protection, part 2: the code of a protected build says less about itself.
//
// In every ActionScript block of a SWF:
//   - private members (methods, variables, file-private classes) lose their names: nothing outside
//     their own class can name them, so a new name changes nothing for the game;
//   - the names kept only for debugging go: method names, parameter names, source file names,
//     line numbers (the debug instructions become "nop", byte for byte, so no jump moves).
// Public, protected and internal names stay: other files, the stage and the server name them.
//
// A private name stays as it is whenever the code could reach it through a text:
//   - the same text is pushed as a string, is a default value or sits in metadata;
//   - a late-bound reference (obj.name on an untyped obj) uses the same name;
//   - a pushed text is the start or the end of it ("btn" + n).
// Code is read along its jumps (junk bytes put after a jump to mislead a reader are never run);
// a method that cannot be read that way counts every byte that could be a string push.
//
//   import { obfuscate } from './obfuscate.mjs';
//   const { buffer, stats } = obfuscate(fwsBuffer);
//   node obfuscate.mjs <in.swf> <out.swf>        (prints what changed)
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { inflateSync, deflateSync } from 'node:zlib';

const TAG_DOABC = 72;
const TAG_DOABC2 = 82;
const NS_PRIVATE = 0x05;

class Reader {
  constructor(buf, pos = 0) { this.buf = buf; this.pos = pos; }
  u8() { if (this.pos >= this.buf.length) throw new RangeError('past the end'); return this.buf[this.pos++]; }
  u16() { const v = this.buf.readUInt16LE(this.pos); this.pos += 2; return v; }
  u32() { const v = this.buf.readUInt32LE(this.pos); this.pos += 4; return v; }
  s24() { const v = this.buf.readIntLE(this.pos, 3); this.pos += 3; return v; }
  vu() {
    let result = 0, shift = 0;
    for (let i = 0; i < 5; i++) {
      const b = this.u8();
      result += (b & 0x7f) * 2 ** shift;
      if (!(b & 0x80)) break;
      shift += 7;
    }
    return result;
  }
}

function u30(value) {
  const out = [];
  do {
    let b = value & 0x7f;
    value = Math.floor(value / 128);
    if (value > 0) b |= 0x80;
    out.push(b);
  } while (value > 0);
  return Buffer.from(out);
}

// AVM2 instructions: operands (u = u30, b = u8, s = s24, L = lookupswitch); '' = none.
const OPS = new Map();
for (const o of [0x01, 0x02, 0x03, 0x07, 0x09, 0x1c, 0x1d, 0x1e, 0x1f, 0x20, 0x21, 0x23, 0x26, 0x27, 0x28, 0x29, 0x2a, 0x2b, 0x30,
  0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x3b, 0x3c, 0x3d, 0x3e, 0x47, 0x48, 0x50, 0x51, 0x52, 0x57, 0x64,
  0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x81, 0x82, 0x83, 0x84, 0x85, 0x87, 0x88, 0x89,
  0x90, 0x91, 0x93, 0x95, 0x96, 0x97, 0xb3, 0xb4, 0xf3]) OPS.set(o, '');
for (let o = 0xa0; o <= 0xb1; o++) OPS.set(o, '');
for (let o = 0xc0; o <= 0xc1; o++) OPS.set(o, '');
for (let o = 0xc4; o <= 0xc7; o++) OPS.set(o, '');
for (let o = 0xd0; o <= 0xd7; o++) OPS.set(o, '');
for (const o of [0x04, 0x05, 0x06, 0x08, 0x25, 0x2c, 0x2d, 0x2e, 0x2f, 0x31, 0x40, 0x41, 0x42, 0x49, 0x53, 0x55, 0x56,
  0x58, 0x59, 0x5a, 0x5d, 0x5e, 0x5f, 0x60, 0x61, 0x62, 0x63, 0x66, 0x68, 0x6a, 0x6c, 0x6d, 0x6e, 0x6f,
  0x80, 0x86, 0x92, 0x94, 0xb2, 0xc2, 0xc3, 0xf0, 0xf1, 0xf2]) OPS.set(o, 'u');
for (const o of [0x32, 0x43, 0x44, 0x45, 0x46, 0x4a, 0x4c, 0x4e, 0x4f]) OPS.set(o, 'uu');
for (let o = 0x0c; o <= 0x1a; o++) OPS.set(o, 's');
OPS.set(0x24, 'b'); OPS.set(0x65, 'b'); OPS.set(0x1b, 'L'); OPS.set(0xef, 'bubu');
const STRING_OPS = new Set([0x2c, 0x06]);        // pushstring, dxns
const DEBUG_OPS = new Set([0xef, 0xf0, 0xf1]);   // debug, debugline, debugfile

/**
 * The instructions a method can run, read along its jumps: { strings: [index], debug: [[from, to]] },
 * or null when some reachable byte is no instruction (the method is then judged byte by byte).
 */
function reachable(code, exceptions) {
  const seen = new Uint8Array(code.length);
  const work = [0, ...exceptions.map((e) => e[2])];
  const strings = [];
  const debug = [];
  const r = new Reader(code);
  try {
    while (work.length) {
      let pc = work.pop();
      for (;;) {
        if (pc < 0 || pc >= code.length) return null;
        if (seen[pc]) break;
        seen[pc] = 1;
        r.pos = pc;
        const op = r.u8();
        const f = OPS.get(op);
        if (f === undefined) return null;
        if (f === 'L') {
          work.push(pc + r.s24());
          const n = r.vu();
          for (let i = 0; i <= n; i++) work.push(pc + r.s24());
          break;
        }
        if (f === 's') {
          const target = r.pos + 3 + code.readIntLE(r.pos, 3);
          r.pos += 3;
          work.push(target);
          if (op === 0x10) break;   // jump
          pc = r.pos;
          continue;
        }
        if (op === 0xef) {          // debug: type, name, register, extra
          r.u8(); strings.push(-r.vu() - 1); r.u8(); r.vu();
        } else if (op === 0xf1) {
          strings.push(-r.vu() - 1);
        } else if (STRING_OPS.has(op)) {
          strings.push(r.vu());
        } else {
          for (const ch of f) { if (ch === 'u') r.vu(); else r.pos += 1; }
        }
        if (DEBUG_OPS.has(op)) debug.push([pc, r.pos]);
        if (r.pos > code.length) return null;
        if (op === 0x47 || op === 0x48 || op === 0x03) break;   // returnvoid, returnvalue, throw
        pc = r.pos;
      }
    }
  } catch { return null; }
  // a debug instruction is removed only when no other instruction starts inside it
  return { strings, debug: debug.filter(([from, to]) => !seen.subarray(from + 1, to).includes(1)) };
}

/** One ABC block: { abc, stats } (the same buffer when nothing changed). */
function obfuscateAbc(input, stats, taken) {
  const abc = Buffer.from(input);   // debug instructions are overwritten in this copy
  const r = new Reader(abc);
  r.u16(); r.u16();
  let n = r.vu(); for (let i = 1; i < n; i++) r.vu();
  n = r.vu(); for (let i = 1; i < n; i++) r.vu();
  n = r.vu(); r.pos += Math.max(0, n - 1) * 8;

  const strStart = r.pos;
  const nStrings = r.vu();
  const strings = [null];
  for (let i = 1; i < nStrings; i++) { const len = r.vu(); strings.push(abc.subarray(r.pos, r.pos + len)); r.pos += len; }
  const strEnd = r.pos;
  // how each string is used: 1 private name, 2 debug-only name, 4 reachable through a text or
  // another reference (keeps the name), 8 named elsewhere too (public names, namespaces),
  // 16 a text the code holds (pushed, or a default value)
  const use = new Uint8Array(Math.max(nStrings, 1));
  const mark = (i, bit) => { if (i > 0 && i < nStrings) use[i] |= bit; };

  const nsKind = [0];
  n = r.vu();
  for (let i = 1; i < n; i++) { nsKind.push(r.u8()); mark(r.vu(), 8); }
  n = r.vu();
  for (let i = 1; i < n; i++) { const c = r.vu(); for (let j = 0; j < c; j++) r.vu(); }

  const mnStart = r.pos;
  const nMn = r.vu();
  const multinames = [null];   // { raw } or { kind, ns, name } for QNames
  for (let i = 1; i < nMn; i++) {
    const at = r.pos;
    const kind = r.u8();
    let q = null;
    switch (kind) {
      case 0x07: case 0x0d: { const ns = r.vu(); const name = r.vu(); q = { kind, ns, name }; mark(name, nsKind[ns] === NS_PRIVATE ? 1 : 8); break; }
      case 0x0f: case 0x10: mark(r.vu(), 4); break;
      case 0x11: case 0x12: break;
      case 0x09: case 0x0e: mark(r.vu(), 4); r.vu(); break;
      case 0x1b: case 0x1c: r.vu(); break;
      case 0x1d: { r.vu(); const c = r.vu(); for (let j = 0; j < c; j++) r.vu(); break; }
      default: throw new Error(`obfuscate: unknown multiname kind 0x${kind.toString(16)}`);
    }
    multinames.push(q || { raw: abc.subarray(at, r.pos) });
  }
  const mnEnd = r.pos;

  n = r.vu();
  for (let i = 0; i < n; i++) {
    const params = r.vu();
    r.vu();
    for (let j = 0; j < params; j++) r.vu();
    mark(r.vu(), 2);
    const flags = r.u8();
    if (flags & 0x08) { const c = r.vu(); for (let j = 0; j < c; j++) { const v = r.vu(); if (r.u8() === 0x01) mark(v, 20); } }
    if (flags & 0x80) for (let j = 0; j < params; j++) mark(r.vu(), 2);
  }
  n = r.vu();
  for (let i = 0; i < n; i++) { mark(r.vu(), 4); const c = r.vu(); for (let j = 0; j < 2 * c; j++) mark(r.vu(), 4); }

  const traits = () => {
    const c = r.vu();
    for (let i = 0; i < c; i++) {
      r.vu();
      const kindByte = r.u8();
      const kind = kindByte & 0x0f;
      if (kind === 0 || kind === 6) { r.vu(); r.vu(); const v = r.vu(); if (v && r.u8() === 0x01) mark(v, 20); }
      else if (kind >= 1 && kind <= 5) { r.vu(); r.vu(); }
      else throw new Error(`obfuscate: unknown trait kind ${kind}`);
      if (kindByte & 0x40) { const m = r.vu(); for (let j = 0; j < m; j++) r.vu(); }
    }
  };
  const nClasses = r.vu();
  for (let i = 0; i < nClasses; i++) {
    r.vu(); r.vu();
    const flags = r.u8();
    if (flags & 0x08) r.vu();
    const c = r.vu(); for (let j = 0; j < c; j++) r.vu();
    r.vu();
    traits();
  }
  for (let i = 0; i < nClasses; i++) { r.vu(); traits(); }
  n = r.vu();
  for (let i = 0; i < n; i++) { r.vu(); traits(); }

  n = r.vu();
  for (let i = 0; i < n; i++) {
    r.vu(); r.vu(); r.vu(); r.vu(); r.vu();
    const len = r.vu();
    const codeAt = r.pos;
    const code = abc.subarray(codeAt, codeAt + len);
    r.pos += len;
    const exceptions = [];
    const ne = r.vu();
    for (let j = 0; j < ne; j++) exceptions.push([r.vu(), r.vu(), r.vu(), r.vu(), r.vu()]);
    traits();
    const flow = reachable(code, exceptions);
    if (flow) {
      for (const s of flow.strings) { if (s < 0) mark(-s - 1, 2); else mark(s, 20); }
      for (const [from, to] of flow.debug) { code.fill(0x02, from, to); stats.debug++; }
    } else {
      stats.unread++;
      const b = new Reader(code);
      for (let p = 0; p < code.length - 1; p++) {
        if (!STRING_OPS.has(code[p]) && code[p] !== 0xf1) continue;
        b.pos = p + 1;
        try { mark(b.vu(), 20); } catch { /* the end of the code */ }
      }
    }
  }
  if (r.pos !== abc.length) throw new Error('obfuscate: the ABC block was not read to its end');

  // texts the code pushes: a private name that starts or ends with one may be built from it
  const text = strings.map((s) => (s ? s.toString('utf8') : ''));
  const pushed = new Set();
  const all = new Set(text);
  for (let i = 1; i < nStrings; i++) if ((use[i] & 16) && text[i].length >= 3) pushed.add(text[i]);
  const built = (s) => {
    for (let k = 3; k < s.length; k++) if (pushed.has(s.slice(0, k)) || pushed.has(s.slice(s.length - k))) return true;
    return false;
  };
  const fresh = () => {
    for (;;) {
      const name = '-' + (taken.n++).toString(36);   // no identifier: nothing in the game can spell it
      if (!all.has(name)) return name;
    }
  };

  const out = strings.slice();
  const moved = new Map();   // string index -> the index of its private copy
  for (let i = 1; i < nStrings; i++) {
    const u = use[i];
    if (!u || (u & 4) || text[i] === '') continue;
    if (u & 1) {
      if (built(text[i])) { stats.kept++; continue; }
      const name = Buffer.from(fresh(), 'utf8');
      if (u & 8) { moved.set(i, out.length); out.push(name); } else out[i] = name;
      stats.renamed++;
    } else if (u === 2) {
      out[i] = Buffer.alloc(0);
      stats.cleared++;
    }
  }
  for (let i = 1; i < nStrings; i++) if ((use[i] & 1) && (use[i] & 4)) stats.kept++;

  const parts = [abc.subarray(0, strStart), u30(out.length)];
  for (let i = 1; i < out.length; i++) parts.push(u30(out[i].length), out[i]);
  parts.push(abc.subarray(strEnd, mnStart), u30(nMn));
  for (let i = 1; i < nMn; i++) {
    const m = multinames[i];
    if (m.raw) { parts.push(m.raw); continue; }
    const name = nsKind[m.ns] === NS_PRIVATE && moved.has(m.name) ? moved.get(m.name) : m.name;
    parts.push(Buffer.from([m.kind]), u30(m.ns), u30(name));
  }
  parts.push(abc.subarray(mnEnd));
  return Buffer.concat(parts);
}

/**
 * @param {Buffer} swf uncompressed (FWS)
 * @returns {{ buffer: Buffer, stats: { blocks, renamed, kept, cleared, debug, unread } }}
 *   renamed: private names changed; kept: private names left (reachable through a text);
 *   cleared: debug-only names emptied; debug: debug instructions removed; unread: methods judged
 *   byte by byte
 */
export function obfuscate(swf) {
  if (swf.toString('latin1', 0, 3) !== 'FWS') throw new Error('obfuscate: expected an uncompressed SWF');
  const nbits = swf[8] >> 3;
  const tagsStart = 8 + Math.ceil((5 + nbits * 4) / 8) + 4;
  const out = [swf.subarray(0, tagsStart)];
  const r = new Reader(swf, tagsStart);
  const stats = { blocks: 0, renamed: 0, kept: 0, cleared: 0, debug: 0, unread: 0 };
  const taken = { n: 0 };
  while (r.pos < swf.length) {
    const start = r.pos;
    const cl = r.u16();
    const code = cl >> 6;
    let len = cl & 0x3f;
    if (len === 0x3f) len = r.u32();
    const body = swf.subarray(r.pos, r.pos + len);
    r.pos += len;
    if (code === TAG_DOABC2 || code === TAG_DOABC) {
      let prefix = 0;
      if (code === TAG_DOABC2) { let p = 4; while (body[p] !== 0) p++; prefix = p + 1; }
      const abc = obfuscateAbc(body.subarray(prefix), stats, taken);
      stats.blocks++;
      const nb = Buffer.concat([body.subarray(0, prefix), abc]);
      const head = Buffer.alloc(6);
      head.writeUInt16LE((code << 6) | 0x3f, 0);
      head.writeUInt32LE(nb.length, 2);
      out.push(head, nb);
      continue;
    }
    out.push(swf.subarray(start, r.pos));
    if (code === 0) break;
  }
  if (r.pos < swf.length) out.push(swf.subarray(r.pos));
  const buffer = Buffer.concat(out);
  buffer.writeUInt32LE(buffer.length, 4);
  return { buffer, stats };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [file, to] = process.argv.slice(2);
  if (!file || !to) throw new Error('usage: node obfuscate.mjs <in.swf> <out.swf>');
  let swf = readFileSync(file);
  const packed = swf.toString('latin1', 0, 3) === 'CWS';
  if (packed) swf = Buffer.concat([Buffer.from('FWS', 'latin1'), swf.subarray(3, 8), inflateSync(swf.subarray(8))]);
  const { buffer, stats } = obfuscate(swf);
  const head = Buffer.from(buffer.subarray(0, 8));
  if (packed) head.write('CWS', 0, 'latin1');
  writeFileSync(to, packed ? Buffer.concat([head, deflateSync(buffer.subarray(8), { level: 9 })]) : buffer);
  console.log(JSON.stringify(stats));
}
