// Structural parser for decompiled AS3 class files: package, imports, classes,
// members (vars, consts, functions, accessors). Function bodies stay token lists.
import { tokenize, isSig } from './tokenizer.mjs';

const MODIFIERS = new Set(['public', 'private', 'protected', 'internal', 'static', 'override', 'final', 'native', 'dynamic', 'virtual']);

class Cursor {
  constructor(toks) { this.toks = toks; this.i = 0; }
  peek(o = 0) { return this.toks[this.i + o]; }
  next() { return this.toks[this.i++]; }
  eof() { return this.i >= this.toks.length; }
  is(v, o = 0) { const t = this.peek(o); return t && (t.t === 'op' || t.t === 'id') && t.v === v; }
  expect(v) {
    const t = this.next();
    if (!t || t.v !== v) throw new Error(`expected ${v} got ${t ? t.v : 'EOF'} at line ${t?.line}`);
    return t;
  }
  /** Tokens up to (not including) the matching close of an already-consumed open. */
  balanced(open, close) {
    const start = this.i;
    let depth = 1;
    while (!this.eof()) {
      const t = this.next();
      if (t.t === 'op' && t.v === open) depth++;
      else if (t.t === 'op' && t.v === close && --depth === 0) return this.toks.slice(start, this.i - 1);
    }
    throw new Error(`unbalanced ${open}`);
  }
  /** Tokens until a depth-0 terminator (not consumed). */
  until(stops) {
    const start = this.i;
    let depth = 0;
    while (!this.eof()) {
      const t = this.peek();
      if (t.t === 'op') {
        if (depth === 0 && stops.includes(t.v)) break;
        if (t.v === '(' || t.v === '[' || t.v === '{') depth++;
        else if (t.v === ')' || t.v === ']' || t.v === '}') depth--;
      }
      this.next();
    }
    return this.toks.slice(start, this.i);
  }
}

/** Type annotation after ':' — Identifier(.Identifier)*, '*', 'void', Vector.<T>. */
function readType(c) {
  if (c.is('*')) { c.next(); return '*'; }
  let s = c.next().v;
  while (c.is('.') || c.is('.<')) {
    if (c.is('.<')) { c.next(); s += '.<' + readType(c); c.expect('>'); s += '>'; } else { c.next(); s += '.' + c.next().v; }
  }
  return s;
}

export function readParams(toks) {
  const c = new Cursor(toks);
  const params = [];
  while (!c.eof()) {
    let rest = false;
    if (c.is('...')) { c.next(); rest = true; }
    const name = c.next().v;
    let type = '*', def = null;
    if (c.is(':')) { c.next(); type = readType(c); }
    if (c.is('=')) { c.next(); def = c.until([',']); }
    params.push({ name, type, def, rest });
    if (c.is(',')) c.next();
  }
  return params;
}

function parseMembers(toks, className) {
  const c = new Cursor(toks);
  const members = [];
  while (!c.eof()) {
    if (c.is(';')) { c.next(); continue; }
    if (c.is('[')) { c.next(); c.balanced('[', ']'); continue; }   // metadata [Embed(...)]
    const mods = new Set();
    while (!c.eof() && c.peek().t === 'id' && MODIFIERS.has(c.peek().v)) mods.add(c.next().v);
    const kw = c.next();
    if (!kw) break;
    if (kw.v === 'var' || kw.v === 'const') {
      // var a:T = x, b:T;
      for (;;) {
        const name = c.next().v;
        let type = '*', init = null;
        if (c.is(':')) { c.next(); type = readType(c); }
        if (c.is('=')) { c.next(); init = c.until([',', ';']); }
        members.push({ kind: kw.v, static: mods.has('static'), name, type, init });
        if (c.is(',')) { c.next(); continue; }
        break;
      }
      if (c.is(';')) c.next();
      continue;
    }
    if (kw.v === 'function') {
      let accessor = null;
      if ((c.is('get') || c.is('set')) && c.peek(1)?.t === 'id') accessor = c.next().v;
      const name = c.next().v;
      c.expect('(');
      const params = readParams(c.balanced('(', ')'));
      let ret = '*';
      if (c.is(':')) { c.next(); ret = readType(c); }
      let body = null;
      if (c.is('{')) { c.next(); body = c.balanced('{', '}'); } else if (c.is(';')) c.next();
      members.push({ kind: 'function', static: mods.has('static'), accessor, name, params, ret, body, ctor: name === className && !accessor, override: mods.has('override') });
      continue;
    }
    if (kw.v === 'namespace' || kw.v === 'use') { c.until([';']); c.next(); continue; }
    throw new Error(`class ${className}: unexpected ${kw.v} at line ${kw.line}`);
  }
  return members;
}

function parseClass(c, isInternal) {
  const mods = new Set();
  while (c.peek().t === 'id' && MODIFIERS.has(c.peek().v)) mods.add(c.next().v);
  const kw = c.next();
  if (kw.v !== 'class' && kw.v !== 'interface') throw new Error(`expected class at line ${kw.line}, got ${kw.v}`);
  const name = c.next().v;
  let ext = null; const impl = [];
  if (c.is('extends')) { c.next(); ext = readType(c); }
  if (c.is('implements')) { c.next(); impl.push(readType(c)); while (c.is(',')) { c.next(); impl.push(readType(c)); } }
  c.expect('{');
  const body = c.balanced('{', '}');
  return { name, extends: ext ? ext.split('.').pop() : null, interface: kw.v === 'interface', internal: isInternal, members: kw.v === 'interface' ? [] : parseMembers(body, name) };
}

export function parseFile(src) {
  const toks = tokenize(src).filter(isSig);
  const c = new Cursor(toks);
  const file = { pkg: '', imports: [], classes: [] };
  const readImport = () => { c.next(); let s = ''; while (!c.is(';')) s += c.next().v; c.next(); file.imports.push(s); };
  while (!c.eof()) {
    if (c.is('package')) {
      c.next();
      let pkg = '';
      while (!c.is('{')) pkg += c.next().v;
      file.pkg = pkg;
      c.next();
      const inner = new Cursor(c.balanced('{', '}'));
      while (!inner.eof()) {
        if (inner.is('import')) { inner.next(); let s = ''; while (!inner.is(';')) s += inner.next().v; inner.next(); file.imports.push(s); continue; }
        if (inner.is('[')) { inner.next(); inner.balanced('[', ']'); continue; }
        if (inner.is(';')) { inner.next(); continue; }
        file.classes.push(parseClass(inner, false));
      }
      continue;
    }
    if (c.is('import')) { readImport(); continue; }
    if (c.is(';')) { c.next(); continue; }
    if (c.is('[')) { c.next(); c.balanced('[', ']'); continue; }
    file.classes.push(parseClass(c, true));
  }
  return file;
}

export { Cursor };
