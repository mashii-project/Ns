// Bytecode hooks: insert a few AVM2 instructions at the very start of a method body,
// for classes that cannot be recompiled from source (FFDec rebuilds of the obfuscated
// ninjasaga.Main fail Ruffle's verifier). Code is only ever prepended, so every branch
// inside the original body keeps its relative offset; exception ranges are shifted.
// The called methods live in patched classes (patches/...), compiled earlier.
//
//   import { applyAbcHooks } from './abc-hooks.mjs';
//   const { buffer, applied } = applyAbcHooks(fwsBuffer, hooks);
//
// hook: { class: 'ninjasaga.Main', method: 'shiftPosMapSideBtn', isStatic: true, maxStack: 1,
//         code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSideButtons', 0]] }
// Multinames are written 'package:name' and must already exist in the ABC as QNames.

const TAG_DOABC = 72;
const TAG_DOABC2 = 82;

class Reader {
  constructor(buf, pos = 0) { this.buf = buf; this.pos = pos; }
  u8() { return this.buf[this.pos++]; }
  u16() { const v = this.buf.readUInt16LE(this.pos); this.pos += 2; return v; }
  u32() { const v = this.buf.readUInt32LE(this.pos); this.pos += 4; return v; }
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
  return out;
}

function s24(value) {
  const v = value < 0 ? value + 0x1000000 : value;
  return [v & 0xff, (v >> 8) & 0xff, (v >> 16) & 0xff];
}

/** Parse the parts of an ABC block the hooks need. */
function parseAbc(abc) {
  const r = new Reader(abc);
  r.u16(); r.u16();
  const ints = r.vu(); for (let i = 1; i < ints; i++) r.vu();
  const uints = r.vu(); for (let i = 1; i < uints; i++) r.vu();
  const doubles = r.vu(); r.pos += Math.max(0, doubles - 1) * 8;
  const strings = [null];
  const nStrings = r.vu();
  for (let i = 1; i < nStrings; i++) {
    const len = r.vu();
    strings.push(abc.toString('utf8', r.pos, r.pos + len));
    r.pos += len;
  }
  const namespaces = [null];
  const nNs = r.vu();
  for (let i = 1; i < nNs; i++) namespaces.push({ kind: r.u8(), name: strings[r.vu()] });
  const nSets = r.vu();
  for (let i = 1; i < nSets; i++) { const n = r.vu(); for (let j = 0; j < n; j++) r.vu(); }
  const multinames = [null];
  const nMn = r.vu();
  for (let i = 1; i < nMn; i++) {
    const kind = r.u8();
    const mn = { kind };
    switch (kind) {
      case 0x07: case 0x0d: mn.ns = namespaces[r.vu()]; mn.name = strings[r.vu()]; break;
      case 0x0f: case 0x10: mn.name = strings[r.vu()]; break;
      case 0x11: case 0x12: break;
      case 0x09: case 0x0e: mn.name = strings[r.vu()]; r.vu(); break;
      case 0x1b: case 0x1c: r.vu(); break;
      case 0x1d: { r.vu(); const n = r.vu(); for (let j = 0; j < n; j++) r.vu(); break; }
      default: throw new Error(`abc-hooks: unknown multiname kind 0x${kind.toString(16)}`);
    }
    multinames.push(mn);
  }

  const nMethods = r.vu();
  const methods = [];
  for (let i = 0; i < nMethods; i++) {
    const params = r.vu();
    r.vu();
    for (let j = 0; j < params; j++) r.vu();
    methods.push({ name: strings[r.vu()] || '' });
    const flags = r.u8();
    if (flags & 0x08) { const n = r.vu(); for (let j = 0; j < n; j++) { r.vu(); r.u8(); } }
    if (flags & 0x80) for (let j = 0; j < params; j++) r.vu();
  }
  const nMeta = r.vu();
  for (let i = 0; i < nMeta; i++) { r.vu(); const n = r.vu(); for (let j = 0; j < 2 * n; j++) r.vu(); }

  const traits = () => {
    const out = [];
    const n = r.vu();
    for (let i = 0; i < n; i++) {
      const name = multinames[r.vu()];
      const kindByte = r.u8();
      const kind = kindByte & 0x0f;
      const t = { name, kind };
      if (kind === 0 || kind === 6) { r.vu(); r.vu(); const v = r.vu(); if (v) r.u8(); }
      else if (kind === 4) { r.vu(); t.classi = r.vu(); }
      else if (kind === 5) { r.vu(); t.method = r.vu(); }
      else if (kind >= 1 && kind <= 3) { r.vu(); t.method = r.vu(); }
      else throw new Error(`abc-hooks: unknown trait kind ${kind}`);
      if (kindByte & 0x40) { const m = r.vu(); for (let j = 0; j < m; j++) r.vu(); }
      out.push(t);
    }
    return out;
  };

  const nClasses = r.vu();
  const instances = [];
  for (let i = 0; i < nClasses; i++) {
    const name = multinames[r.vu()];
    r.vu();
    const flags = r.u8();
    if (flags & 0x08) r.vu();
    const ni = r.vu(); for (let j = 0; j < ni; j++) r.vu();
    const iinit = r.vu();
    instances.push({ name, iinit, traits: traits() });
  }
  const classes = [];
  for (let i = 0; i < nClasses; i++) { const cinit = r.vu(); classes.push({ cinit, traits: traits() }); }
  const scripts = [];
  const nScripts = r.vu();
  for (let i = 0; i < nScripts; i++) { const init = r.vu(); scripts.push({ init, traits: traits() }); }

  const bodies = [];
  const nBodies = r.vu();
  for (let i = 0; i < nBodies; i++) {
    const start = r.pos;
    const b = { start, method: r.vu(), maxStack: r.vu(), localCount: r.vu(), initScope: r.vu(), maxScope: r.vu() };
    const codeLen = r.vu();
    b.code = abc.subarray(r.pos, r.pos + codeLen);
    r.pos += codeLen;
    b.exceptions = [];
    const ne = r.vu();
    for (let j = 0; j < ne; j++) b.exceptions.push([r.vu(), r.vu(), r.vu(), r.vu(), r.vu()]);
    const traitsStart = r.pos;
    traits();
    b.traitsRaw = abc.subarray(traitsStart, r.pos);
    b.end = r.pos;
    bodies.push(b);
  }
  return { multinames, methods, instances, classes, scripts, bodies };
}

function qnameIndex(parsed, ref) {
  const [pkg, name] = ref.split(':');
  const i = parsed.multinames.findIndex((m) => m && m.kind === 0x07 && m.name === name && m.ns && m.ns.kind === 0x16 && m.ns.name === pkg);
  if (i < 0) throw new Error(`abc-hooks: multiname ${ref} not in the ABC`);
  return i;
}

// The multiname a method body itself uses for `this.<name>` (getlocal0, getproperty): a protected or
// private member is reached through a namespace 'package:name' cannot spell, so take the body's own.
function ownPropertyIndex(parsed, body, name) {
  for (let i = 1; i < parsed.multinames.length; i++) {
    const m = parsed.multinames[i];
    if (!m || m.name !== name) continue;
    const seq = Buffer.from([0xd0, 0x66, ...u30(i)]);
    if (body && body.code.indexOf(seq) >= 0) return i;
  }
  throw new Error(`abc-hooks: this.${name} is not read in the hooked method`);
}

function assemble(parsed, code, body) {
  const out = [];
  for (const [op, a, b] of code) {
    switch (op) {
      case 'getlex': out.push(0x60, ...u30(qnameIndex(parsed, a))); break;
      case 'getownproperty': out.push(0x66, ...u30(ownPropertyIndex(parsed, body, a))); break;
      case 'getlocal0': out.push(0xd0); break;
      case 'getlocal1': out.push(0xd1); break;
      case 'getlocal2': out.push(0xd2); break;
      case 'callproperty': out.push(0x46, ...u30(qnameIndex(parsed, a)), ...u30(b)); break;
      case 'callpropvoid': out.push(0x4f, ...u30(qnameIndex(parsed, a)), ...u30(b)); break;
      case 'iffalse': out.push(0x12, ...s24(a)); break;
      case 'iftrue': out.push(0x11, ...s24(a)); break;
      case 'pop': out.push(0x29); break;
      case 'returnvoid': out.push(0x47); break;
      case 'pushtrue': out.push(0x26); break;
      case 'returnvalue': out.push(0x48); break;
      default: throw new Error(`abc-hooks: opcode ${op} not supported`);
    }
  }
  return Buffer.from(out);
}

function hookAbc(abc, hooks, applied) {
  const parsed = parseAbc(abc);
  const edits = [];
  for (const h of hooks) {
    const [pkg, cls] = [h.class.slice(0, h.class.lastIndexOf('.')), h.class.slice(h.class.lastIndexOf('.') + 1)];
    const ci = parsed.instances.findIndex((ins) => ins.name && ins.name.name === cls && ins.name.ns && ins.name.ns.name === pkg);
    if (ci < 0) continue;
    const traitList = h.isStatic ? parsed.classes[ci].traits : parsed.instances[ci].traits;
    const t = traitList.filter((tr) => tr.kind === 1 && tr.name && tr.name.name === h.method);
    if (t.length !== 1) throw new Error(`abc-hooks: ${h.class}.${h.method} found ${t.length} times`);
    const body = parsed.bodies.find((b) => b.method === t[0].method);
    if (!body) throw new Error(`abc-hooks: ${h.class}.${h.method} has no body`);
    const ins = assemble(parsed, h.code, body);
    const code = Buffer.concat([ins, body.code]);
    const bytes = [
      ...u30(body.method), ...u30(Math.max(body.maxStack, h.maxStack || 1)), ...u30(body.localCount),
      ...u30(body.initScope), ...u30(body.maxScope), ...u30(code.length),
    ];
    const exc = [...u30(body.exceptions.length)];
    for (const [from, to, target, type, name] of body.exceptions) {
      exc.push(...u30(from + ins.length), ...u30(to + ins.length), ...u30(target + ins.length), ...u30(type), ...u30(name));
    }
    edits.push({ start: body.start, end: body.end, data: Buffer.concat([Buffer.from(bytes), code, Buffer.from(exc), body.traitsRaw]) });
    applied.push(`${h.class}.${h.method}`);
  }
  if (!edits.length) return null;
  edits.sort((a, b) => a.start - b.start);
  const parts = [];
  let pos = 0;
  for (const e of edits) { parts.push(abc.subarray(pos, e.start), e.data); pos = e.end; }
  parts.push(abc.subarray(pos));
  return Buffer.concat(parts);
}

/**
 * Methods that share one method index (FFDec's compiler bug: the method at some positions loses
 * its body and points at the next one). Returns [{ cls: 'pkg.Name', traits: [{ name, isStatic }] }],
 * traits in declaration order; the first one is the method that lost its body.
 * @param {Buffer} swf uncompressed (FWS)
 */
export function methodDuplicates(swf) {
  if (swf.toString('latin1', 0, 3) !== 'FWS') throw new Error('abc-hooks: expected an uncompressed SWF');
  const nbits = swf[8] >> 3;
  const r = new Reader(swf, 8 + Math.ceil((5 + nbits * 4) / 8) + 4);
  const out = [];
  while (r.pos < swf.length) {
    const cl = r.u16();
    const code = cl >> 6;
    let len = cl & 0x3f;
    if (len === 0x3f) len = r.u32();
    const body = swf.subarray(r.pos, r.pos + len);
    r.pos += len;
    if (code === TAG_DOABC2 || code === TAG_DOABC) {
      let prefix = 0;
      if (code === TAG_DOABC2) { let p = 4; while (body[p] !== 0) p++; prefix = p + 1; }
      const parsed = parseAbc(body.subarray(prefix));
      const refs = new Map();
      parsed.instances.forEach((ins, ci) => {
        const cls = ins.name ? (ins.name.ns && ins.name.ns.name ? ins.name.ns.name + '.' : '') + ins.name.name : '?';
        for (const [isStatic, list] of [[false, ins.traits], [true, parsed.classes[ci].traits]]) {
          for (const t of list) {
            if (t.method === undefined) continue;
            if (!refs.has(t.method)) refs.set(t.method, { cls, traits: [] });
            refs.get(t.method).traits.push({ name: t.name ? t.name.name : '?', isStatic });
          }
        }
      });
      for (const d of refs.values()) if (d.traits.length > 1) out.push(d);
    }
    if (code === 0) break;
  }
  return out;
}

// AVM2 operands, to find newfunction in method bodies: u = u30, b = u8, s = s24, L = lookupswitch
const OPERANDS = {};
for (const o of [0x04, 0x05, 0x06, 0x08, 0x22, 0x25, 0x2c, 0x2d, 0x2e, 0x2f, 0x31, 0x40, 0x41, 0x42, 0x49, 0x53, 0x55, 0x56,
  0x58, 0x59, 0x5a, 0x5b, 0x5c, 0x5d, 0x5e, 0x5f, 0x60, 0x61, 0x62, 0x63, 0x66, 0x67, 0x68, 0x6a, 0x6c, 0x6d, 0x6e, 0x6f,
  0x80, 0x86, 0x92, 0x94, 0xb2, 0xc2, 0xc3, 0xf0, 0xf1, 0xf2]) OPERANDS[o] = 'u';
for (const o of [0x32, 0x43, 0x44, 0x45, 0x46, 0x4a, 0x4c, 0x4e, 0x4f]) OPERANDS[o] = 'uu';
for (let o = 0x0c; o <= 0x1a; o++) OPERANDS[o] = 's';
OPERANDS[0x24] = 'b'; OPERANDS[0x65] = 'b'; OPERANDS[0x1b] = 'L'; OPERANDS[0xef] = 'bubu';

function newfunctions(code) {
  const out = [];
  const r = new Reader(code);
  while (r.pos < code.length) {
    const op = r.u8();
    const f = OPERANDS[op];
    if (!f) continue;
    if (f === 'L') { r.pos += 3; const n = r.vu(); r.pos += 3 * (n + 1); continue; }
    for (const ch of f) {
      if (ch === 'u') { const v = r.vu(); if (op === 0x40) out.push(v); }
      else if (ch === 'b') r.pos += 1;
      else r.pos += 3;
    }
  }
  return out;
}

/**
 * References to methods that FFDec compiled wrong in the given classes. Its compiler drops the
 * method at some positions and points whoever owned it (a method, a getter, a class or script
 * initializer, an inner function) at the next method. FFDec names every method it writes
 * ("pkg:Class/name", "pkg:Class/name/get"), so a reference is wrong when it reaches a method that
 * belongs to someone else. Returns [{ cls, kind: 'trait' | 'iinit' | 'cinit' | 'script' | 'closure',
 * name (trait, or the method holding a closure), isStatic }].
 * @param {Buffer} swf uncompressed (FWS)
 * @param {string[]} patched class names ('pkg.Name')
 */
export function brokenMethodRefs(swf, patched) {
  if (swf.toString('latin1', 0, 3) !== 'FWS') throw new Error('abc-hooks: expected an uncompressed SWF');
  const nbits = swf[8] >> 3;
  const r = new Reader(swf, 8 + Math.ceil((5 + nbits * 4) / 8) + 4);
  const out = [];
  while (r.pos < swf.length) {
    const cl = r.u16();
    const code = cl >> 6;
    let len = cl & 0x3f;
    if (len === 0x3f) len = r.u32();
    const body = swf.subarray(r.pos, r.pos + len);
    r.pos += len;
    if (code === TAG_DOABC2 || code === TAG_DOABC) {
      let prefix = 0;
      if (code === TAG_DOABC2) { let p = 4; while (body[p] !== 0) p++; prefix = p + 1; }
      const a = parseAbc(body.subarray(prefix));
      const fq = (mn) => (mn ? (mn.ns && mn.ns.name ? mn.ns.name + '.' : '') + mn.name : '?');
      // classes sharing a file (script) with a patched class are compiled with it: checked too,
      // reported under the patched class (its file holds them)
      const fileOf = new Map();
      for (const s of a.scripts) {
        const names = s.traits.filter((t) => t.kind === 4).map((t) => fq(a.instances[t.classi].name));
        const main = names.find((c) => patched.includes(c));
        if (main) for (const c of names) fileOf.set(c, main);
      }
      const refs = [];   // { m, cls, kind, name, isStatic }
      a.instances.forEach((ins, ci) => {
        const cls = fileOf.get(fq(ins.name)) || fq(ins.name);
        refs.push({ m: ins.iinit, cls, kind: 'iinit', name: ins.name.name });
        refs.push({ m: a.classes[ci].cinit, cls, kind: 'cinit', name: ins.name.name });
        for (const [isStatic, list] of [[false, ins.traits], [true, a.classes[ci].traits]]) {
          for (const t of list) if (t.method !== undefined) refs.push({ m: t.method, cls, kind: 'trait', name: t.name ? t.name.name : '?', isStatic });
        }
      });
      for (const s of a.scripts) {
        const cls = s.traits.filter((t) => t.kind === 4).map((t) => fq(a.instances[t.classi].name)).find((c) => patched.includes(c)) || '';
        refs.push({ m: s.init, cls, kind: 'script', name: '' });
      }
      // inner functions of the patched classes' methods
      const owner = new Map();
      for (const x of refs) if (x.kind === 'trait' && patched.includes(x.cls)) owner.set(x.m, x);
      for (const b of a.bodies) {
        const o = owner.get(b.method);
        if (!o) continue;
        try {
          for (const m of newfunctions(b.code)) refs.push({ m, cls: o.cls, kind: 'closure', name: o.name, isStatic: o.isStatic });
        } catch { /* not decodable: skip */ }
      }
      const byMethod = new Map();
      for (const x of refs) { if (!byMethod.has(x.m)) byMethod.set(x.m, []); byMethod.get(x.m).push(x); }
      const fits = (x, name) => {
        const seg = name.split('/');
        if (x.kind === 'trait') return seg[seg.length - 1] === x.name || (['get', 'set'].includes(seg[seg.length - 1]) && seg[seg.length - 2] === x.name);
        if (x.kind === 'iinit') return name === '' || seg[seg.length - 1] === x.name;
        return true;
      };
      // A method has one owner. One reached by two references: the one it is named for keeps it,
      // the other lost its own (both when the method has no name to tell).
      for (const [m, list] of byMethod) {
        const checked = list.filter((x) => patched.includes(x.cls));
        if (!checked.length) continue;
        // past the end of the table: FFDec dropped the file's last method
        // (m: the method it reaches, so the build can take the first faulty position first)
        if (m >= a.methods.length) {
          for (const x of checked) out.push({ cls: x.cls, kind: x.kind, name: x.name, isStatic: !!x.isStatic, method: `#${m} (past the end)`, m });
          continue;
        }
        const name = (a.methods[m] || {}).name || '';
        const owners = list.filter((x) => name !== '' && (x.kind === 'trait' || x.kind === 'iinit') && fits(x, name));
        for (const x of checked) {
          if (list.length > 1 ? !owners.includes(x) || owners.length > 1 : !fits(x, name)) {
            out.push({ cls: x.cls, kind: x.kind, name: x.name, isStatic: !!x.isStatic, method: name || `#${m}`, m });
          }
        }
      }
    }
    if (code === 0) break;
  }
  return out;
}

/**
 * References past the end of the method or class tables (FFDec writes them when it drops the
 * last method of the file; Flash and FFDec then refuse the whole ABC):
 * [{ where: 'trait' | 'iinit' | 'cinit' | 'script' | 'body' | 'closure' | 'class', index, size, owner }].
 * @param {Buffer} swf uncompressed (FWS)
 */
export function outOfRangeRefs(swf) {
  if (swf.toString('latin1', 0, 3) !== 'FWS') throw new Error('abc-hooks: expected an uncompressed SWF');
  const nbits = swf[8] >> 3;
  const r = new Reader(swf, 8 + Math.ceil((5 + nbits * 4) / 8) + 4);
  const out = [];
  while (r.pos < swf.length) {
    const cl = r.u16();
    const code = cl >> 6;
    let len = cl & 0x3f;
    if (len === 0x3f) len = r.u32();
    const body = swf.subarray(r.pos, r.pos + len);
    r.pos += len;
    if (code === TAG_DOABC2 || code === TAG_DOABC) {
      let prefix = 0;
      if (code === TAG_DOABC2) { let p = 4; while (body[p] !== 0) p++; prefix = p + 1; }
      const a = parseAbc(body.subarray(prefix));
      const n = a.methods.length;
      const check = (where, index, owner) => { if (index >= n) out.push({ where, index, size: n, owner }); };
      a.instances.forEach((ins, ci) => {
        const owner = ins.name ? ins.name.name : '?';
        check('iinit', ins.iinit, owner);
        check('cinit', a.classes[ci].cinit, owner);
        for (const t of [...ins.traits, ...a.classes[ci].traits]) if (t.method !== undefined) check('trait', t.method, owner + '.' + (t.name ? t.name.name : '?'));
      });
      for (const s of a.scripts) {
        check('script', s.init, '');
        for (const t of s.traits) if (t.kind === 4 && t.classi >= a.instances.length) out.push({ where: 'class', index: t.classi, size: a.instances.length, owner: '' });
      }
      for (const b of a.bodies) {
        check('body', b.method, (a.methods[b.method] || {}).name || '');
        try { for (const m of newfunctions(b.code)) check('closure', m, (a.methods[b.method] || {}).name || ''); } catch { /* not decodable */ }
      }
    }
    if (code === 0) break;
  }
  return out;
}

/** @param {Buffer} swf uncompressed (FWS) */
export function applyAbcHooks(swf, hooks) {
  if (swf.toString('latin1', 0, 3) !== 'FWS') throw new Error('abc-hooks: expected an uncompressed SWF');
  const nbits = swf[8] >> 3;
  const tagsStart = 8 + Math.ceil((5 + nbits * 4) / 8) + 4;
  const out = [swf.subarray(0, tagsStart)];
  const r = new Reader(swf, tagsStart);
  const applied = [];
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
      const abc = hookAbc(body.subarray(prefix), hooks, applied);
      if (abc) {
        const nb = Buffer.concat([body.subarray(0, prefix), abc]);
        const head = Buffer.alloc(6);
        head.writeUInt16LE((code << 6) | 0x3f, 0);
        head.writeUInt32LE(nb.length, 2);
        out.push(head, nb);
        continue;
      }
    }
    out.push(swf.subarray(start, r.pos));
    if (code === 0) break;
  }
  if (r.pos < swf.length) out.push(swf.subarray(r.pos));
  const buffer = Buffer.concat(out);
  buffer.writeUInt32LE(buffer.length, 4);
  const missing = hooks.filter((h) => !applied.includes(`${h.class}.${h.method}`));
  if (missing.length) throw new Error(`abc-hooks: not applied: ${missing.map((h) => h.class + '.' + h.method).join(', ')}`);
  return { buffer, applied };
}
