// Emits JavaScript for parsed AS3 classes.
//
// Every generated module exports define(R): it defines its classes on the registry R
// (R.ClassName) so a fresh, isolated copy of the engine can be built per battle.
// Unqualified member names become this.x / Class.x, other classes R.X, AS3 typed
// assignments keep AS3 semantics (int truncation, Boolean/String coercion).
import { readParams } from './parser.mjs';

const GLOBALS = new Set([
  'Math', 'Number', 'String', 'Boolean', 'Object', 'Array', 'Error', 'Date', 'JSON', 'RegExp', 'isNaN', 'isFinite',
  'parseInt', 'parseFloat', 'NaN', 'Infinity', 'undefined', 'null', 'true', 'false', 'this', 'super', 'escape', 'unescape',
  'encodeURIComponent', 'decodeURIComponent', 'encodeURI', 'decodeURI', 'arguments', 'Function',
]);
const KEYWORDS = new Set([
  'if', 'else', 'for', 'while', 'do', 'switch', 'case', 'default', 'break', 'continue', 'return', 'new', 'delete', 'typeof',
  'instanceof', 'in', 'var', 'const', 'let', 'function', 'try', 'catch', 'finally', 'throw', 'void', 'each', 'with',
]);
const RUNTIME_FUNCS = { trace: 'R.trace', getTimer: 'R.getTimer', getQualifiedClassName: 'R.getQualifiedClassName', setTimeout: 'R.setTimeout', clearTimeout: 'R.clearTimeout', getDefinitionByName: 'R.getDefinitionByName' };

/** Default value of an uninitialized AS3 variable of this type. */
function defaultFor(type) {
  switch (type) {
    case 'int': case 'uint': return '0';
    case 'Number': return 'NaN';
    case 'Boolean': return 'false';
    case '*': return 'undefined';
    default: return 'null';
  }
}

/** Expression wrapper that gives the AS3 coercion to a value assigned to this type. */
function coerce(type, js) {
  switch (type) {
    case 'int': return `R.$int(${js})`;
    case 'uint': return `R.$uint(${js})`;
    case 'Number': return `R.$num(${js})`;
    case 'Boolean': return `R.$bool(${js})`;
    case 'String': return `R.$str(${js})`;
    default: return js;
  }
}
const COERCED = new Set(['int', 'uint', 'Number', 'Boolean', 'String']);

export class Emitter {
  /** classes: Map name -> { name, extends, members, file } for every class known to the port. */
  constructor(classes, { known = new Set(), warn = () => {} } = {}) {
    this.classes = classes;
    this.known = known;          // extra class names provided by the runtime (R.X)
    this.warn = warn;
  }

  chain(name) {
    const out = [];
    let c = this.classes.get(name);
    while (c) { out.push(c); c = c.extends ? this.classes.get(c.extends) : null; }
    return out;
  }

  /** member lookup along the inheritance chain: { owner, member } */
  findMember(className, id, wantStatic) {
    for (const c of this.chain(className)) {
      const m = c.members.find((x) => x.name === id && !!x.static === wantStatic && !x.ctor);
      if (m) return { owner: c.name, member: m };
    }
    return null;
  }

  isClassName(id) {
    return this.classes.has(id) || this.known.has(id);
  }

  emitClass(cls) {
    const out = [];
    const base = cls.extends ? (this.isClassName(cls.extends) ? `R.${cls.extends}` : `R.native(${JSON.stringify(cls.extends)})`) : null;
    out.push(`  class ${cls.name}${base ? ` extends ${base}` : ''} {`);
    const statics = [];
    for (const m of cls.members) {
      if (m.kind === 'var' || m.kind === 'const') {
        const init = m.init ? coerce(m.type, this.expr(m.init, { cls: cls.name, isStatic: m.static, locals: new Map() })) : defaultFor(m.type);
        if (m.static) statics.push(`    R.${cls.name}.${m.name} = ${init};`);
        else out.push(`    ${m.name} = ${init};`);
      }
    }
    const ctor = cls.members.find((m) => m.ctor);
    if (ctor) out.push(this.emitFunction(cls, ctor, '    constructor'));
    else if (base) out.push('    constructor(...a) { super(...a); }');
    for (const m of cls.members) {
      if (m.kind !== 'function' || m.ctor) continue;
      const head = `    ${m.static ? 'static ' : ''}${m.accessor ? m.accessor + ' ' : ''}${m.name}`;
      out.push(this.emitFunction(cls, m, head));
    }
    out.push('  }');
    out.push(`  R.${cls.name} = ${cls.name};`);
    return { code: out.join('\n'), statics };
  }

  emitFunction(cls, fn, head) {
    const ctx = { cls: cls.name, isStatic: !!fn.static, locals: new Map(), ret: fn.ret, isCtor: !!fn.ctor };
    for (const p of fn.params) ctx.locals.set(p.name, p.type);
    const body = fn.body || [];
    this.hoistVars(body, ctx.locals);
    const params = fn.params.map((p) => (p.rest ? `...${p.name}` : p.name + (p.def ? ` = ${this.expr(p.def, ctx)}` : ''))).join(', ');
    const pre = [];
    for (const p of fn.params) if (!p.rest && COERCED.has(p.type)) pre.push(`${p.name} = ${coerce(p.type, p.name)};`);
    let js = this.block(body, ctx);
    if (fn.ctor) js = this.fixSuper(js, cls);
    return `${head}(${params}) {${pre.length ? ' ' + pre.join(' ') : ''}\n${js}\n    }`;
  }

  /** JS needs super() before `this`; AS3 decompilations call it last. */
  fixSuper(js, cls) {
    const m = /(^|[;{}\s])super\(([^;]*)\);/.exec(js);
    if (!cls.extends) return m ? js.replace(m[0], m[1]) : js;
    if (!m) return `super();\n${js}`;
    return `super(${m[2]});\n` + js.replace(m[0], m[1]);
  }

  /** Every `var` in a function body (not nested functions) with its type. */
  hoistVars(toks, locals) {
    let depthFn = 0;
    const fnStarts = [];
    for (let i = 0; i < toks.length; i++) {
      const t = toks[i];
      if (t.t === 'id' && t.v === 'function') {
        // skip nested function entirely: find its body braces
        let j = i + 1;
        while (j < toks.length && !(toks[j].t === 'op' && toks[j].v === '{')) j++;
        let d = 0;
        for (; j < toks.length; j++) {
          if (toks[j].t === 'op' && toks[j].v === '{') d++;
          else if (toks[j].t === 'op' && toks[j].v === '}' && --d === 0) break;
        }
        i = j;
        continue;
      }
      if (t.t === 'id' && (t.v === 'var' || t.v === 'const') && depthFn === 0) {
        let j = i + 1;
        for (;;) {
          const name = toks[j]?.v;
          let type = '*';
          j++;
          if (toks[j]?.v === ':') { type = toks[j + 1].v; j += 2; while (toks[j]?.v === '.') { type += '.' + toks[j + 1].v; j += 2; } }
          if (name && !locals.has(name)) locals.set(name, type);
          // skip initializer to next depth-0 comma
          let d = 0;
          while (j < toks.length) {
            const v = toks[j].t === 'op' ? toks[j].v : null;
            if (v === '(' || v === '[' || v === '{') d++;
            else if (v === ')' || v === ']' || v === '}') { if (d === 0) break; d--; }
            else if (d === 0 && (v === ';' || v === ',')) break;
            else if (d === 0 && toks[j].t === 'id' && toks[j].v === 'in') break;
            j++;
          }
          if (toks[j]?.v === ',') { j++; if (toks[j]?.t === 'id' && toks[j + 1]?.v !== '(') continue; }
          break;
        }
        void fnStarts;
      }
    }
  }

  block(toks, ctx) {
    return this.rewrite(toks, ctx, 0, toks.length).join('');
  }

  expr(toks, ctx) {
    return this.rewrite(toks, ctx, 0, toks.length).join('');
  }

  /** Index after the end of an expression starting at i (stops at ; , or an unmatched closer). */
  exprEnd(toks, i, end) {
    let d = 0, tern = 0;
    for (let j = i; j < end; j++) {
      const t = toks[j];
      if (t.t !== 'op') continue;
      if (t.v === '(' || t.v === '[' || t.v === '{') d++;
      else if (t.v === ')' || t.v === ']' || t.v === '}') { if (d === 0) return j; d--; }
      else if (d === 0 && (t.v === ';' || t.v === ',')) return j;
      else if (d === 0 && t.v === '?') tern++;
      else if (d === 0 && t.v === ':') { if (tern === 0) return j; tern--; }
    }
    return end;
  }

  /** Start index of the postfix expression ending at index j (for `x is T`). */
  exprStartBack(toks, j) {
    let i = j;
    for (;;) {
      const t = toks[i];
      if (!t) return i + 1;
      if (t.t === 'op' && (t.v === ')' || t.v === ']')) {
        const open = t.v === ')' ? '(' : '[';
        let d = 0;
        for (; i >= 0; i--) {
          if (toks[i].t === 'op' && toks[i].v === t.v) d++;
          else if (toks[i].t === 'op' && toks[i].v === open && --d === 0) break;
        }
        i--;
        if (toks[i] && toks[i].t === 'id' && !KEYWORDS.has(toks[i].v)) { i--; }
      } else if (t.t === 'id' || t.t === 'num' || t.t === 'str') {
        i--;
      } else return i + 1;
      if (toks[i] && toks[i].t === 'op' && toks[i].v === '.') { i--; continue; }
      if (toks[i] && toks[i].t === 'op' && (toks[i].v === '(' || toks[i].v === '[')) return i + 1;
      return i + 1;
    }
  }

  typeOfTarget(toks, i, ctx) {
    // simple identifier target
    const t = toks[i];
    if (t.t === 'id' && !(toks[i - 1]?.t === 'op' && toks[i - 1].v === '.')) {
      if (ctx.locals.has(t.v)) return { type: ctx.locals.get(t.v), len: 1 };
      const m = this.findMember(ctx.cls, t.v, false) || this.findMember(ctx.cls, t.v, true);
      if (m && m.member.kind !== 'function') return { type: m.member.type, len: 1 };
    }
    // this.member
    if (t.t === 'id' && t.v === 'this' && toks[i + 1]?.v === '.' && toks[i + 2]?.t === 'id') {
      const m = this.findMember(ctx.cls, toks[i + 2].v, false);
      if (m && m.member.kind !== 'function') return { type: m.member.type, len: 3 };
    }
    return null;
  }

  /** Rewrites tokens [from, to) into JS source pieces. */
  rewrite(toks, ctx, from, to) {
    const out = [];
    const sp = (s) => out.push(s);
    for (let i = from; i < to; i++) {
      const t = toks[i];
      const prev = toks[i - 1];
      const afterDot = prev && prev.t === 'op' && prev.v === '.';

      // typed assignment: target (= | op=) expr
      if (!afterDot && t.t === 'id') {
        const tgt = this.typeOfTarget(toks, i, ctx);
        if (tgt && COERCED.has(tgt.type) && i + tgt.len < to) {
          const opTok = toks[i + tgt.len];
          if (opTok && opTok.t === 'op' && /^([+\-*/%&|^]|<<|>>|>>>)?=$/.test(opTok.v) && opTok.v !== '==') {
            const target = this.rewrite(toks, ctx, i, i + tgt.len).join('');
            const rhsStart = i + tgt.len + 1;
            const rhsEnd = this.exprEnd(toks, rhsStart, to);
            const rhs = this.rewrite(toks, ctx, rhsStart, rhsEnd).join('');
            const value = opTok.v === '=' ? rhs : `${target} ${opTok.v.slice(0, -1)} (${rhs})`;
            sp(`${target} = ${coerce(tgt.type, value)}`);
            i = rhsEnd - 1;
            continue;
          }
        }
      }

      if (t.t === 'id') {
        // var declarations
        if ((t.v === 'var' || t.v === 'const') && !afterDot) {
          sp('var ');
          let j = i + 1;
          const parts = [];
          for (;;) {
            const name = toks[j].v; j++;
            let type = '*';
            if (toks[j]?.v === ':') { type = toks[j + 1].v; j += 2; while (toks[j]?.v === '.' || toks[j]?.v === '.<') { if (toks[j].v === '.<') { j += 3; } else { type += '.' + toks[j + 1].v; j += 2; } } }
            if (toks[j]?.v === '=') {
              const e = this.exprEnd(toks, j + 1, to);
              parts.push(`${name} = ${coerce(type, this.rewrite(toks, ctx, j + 1, e).join(''))}`);
              j = e;
            } else if (toks[j]?.t === 'id' && toks[j].v === 'in') {
              parts.push(name);
            } else {
              parts.push(`${name} = ${defaultFor(type)}`);
            }
            if (toks[j]?.v === ',' && toks[j + 1]?.t === 'id' && toks[j + 2]?.v !== '(' ) { j++; continue; }
            break;
          }
          sp(parts.join(', '));
          i = j - 1;
          continue;
        }
        // for each (x in y) -> for (x of R.$each(y))
        if (t.v === 'for' && toks[i + 1]?.v === 'each') {
          const open = i + 2;           // '('
          let d = 0, close = open;
          for (; close < to; close++) {
            if (toks[close].v === '(') d++;
            else if (toks[close].v === ')' && --d === 0) break;
          }
          let inIdx = open + 1;
          while (!(toks[inIdx].t === 'id' && toks[inIdx].v === 'in')) inIdx++;
          let left = toks.slice(open + 1, inIdx);
          if (left[0].v === 'var') left = [left[1]];
          sp(`for (${left[0].v} of R.$each(${this.rewrite(toks, ctx, inIdx + 1, close).join('')}))`);
          i = close;
          continue;
        }
        // catch (e:Error)
        if (t.v === 'catch' && toks[i + 1]?.v === '(' && toks[i + 3]?.v === ':') {
          ctx.locals.set(toks[i + 2].v, '*');
          sp(`catch (${toks[i + 2].v})`);
          i += 5; // catch ( e : Type )
          while (toks[i] && toks[i].v !== ')') i++;
          continue;
        }
        // nested function expression / declaration
        if (t.v === 'function') {
          let j = i + 1;
          let name = '';
          if (toks[j].t === 'id') { name = toks[j].v; j++; }
          j++; // (
          let d = 1; const ps = j;
          for (; j < to; j++) { if (toks[j].v === '(') d++; else if (toks[j].v === ')' && --d === 0) break; }
          const params = readParams(toks.slice(ps, j));
          j++;
          let ret = '*';
          if (toks[j]?.v === ':') { ret = toks[j + 1].v; j += 2; }
          // body
          const bs = j + 1; d = 1; j = bs;
          for (; j < to; j++) { if (toks[j].v === '{') d++; else if (toks[j].v === '}' && --d === 0) break; }
          const inner = { cls: ctx.cls, isStatic: ctx.isStatic, locals: new Map(ctx.locals), ret };
          for (const p of params) inner.locals.set(p.name, p.type);
          const body = toks.slice(bs, j);
          this.hoistVars(body, inner.locals);
          const ps2 = params.map((p) => (p.rest ? `...${p.name}` : p.name + (p.def ? ` = ${this.expr(p.def, inner)}` : ''))).join(', ');
          sp(`function ${name}(${ps2}) {${this.block(body, inner)}}`);
          i = j;
          continue;
        }
        // x as Type  -> x
        if (t.v === 'as' && !afterDot && toks[i + 1]?.t === 'id') { i += 1; while (toks[i + 1]?.v === '.') i += 2; continue; }
        // x is Type -> R.$is(x, Type)
        if (t.v === 'is' && !afterDot && toks[i + 1]?.t === 'id') {
          // left operand already emitted: re-emit it wrapped
          const start = this.exprStartBack(toks, i - 1);
          const left = this.rewrite(toks, ctx, start, i).join('');
          // remove the pieces emitted for the left operand
          let removed = '';
          while (out.length && removed.length < left.length) removed = out.pop() + removed;
          if (removed !== left) { out.push(removed); this.warn(`is: could not rewrite near line ${t.line}`); }
          const typeName = toks[i + 1].v;
          sp(`R.$is(${left}, ${this.typeRef(typeName)})`);
          i += 1;
          continue;
        }
        // Vector.<T>
        if (t.v === 'Vector' && toks[i + 1]?.v === '.<') {
          let j = i + 2, d = 1;
          for (; j < to; j++) { if (toks[j].v === '.<' || toks[j].v === '<') d++; else if (toks[j].v === '>' && --d === 0) break; else if (toks[j].v === '>>') { d -= 2; if (d <= 0) break; } }
          sp('Array');
          i = j;
          continue;
        }
        if (afterDot) { sp(t.v); continue; }
        // fully qualified names: com.adobe.serialization.json.JSON.parse -> JSON.parse
        if ((t.v === 'com' || t.v === 'flash' || t.v === 'ninjasaga' || t.v === 'de') && toks[i + 1]?.v === '.' && !ctx.locals.has(t.v)) {
          let j = i;
          while (toks[j + 1]?.v === '.' && toks[j + 2]?.t === 'id' && /^[a-z]/.test(toks[j + 2].v) && toks[j + 3]?.v === '.') j += 2;
          const last = toks[j + 2]?.v;
          if (toks[j + 1]?.v === '.' && last && /^[A-Z]/.test(last)) {
            sp(GLOBALS.has(last) ? last : this.typeRef(last));
            i = j + 2;
            continue;
          }
        }
        // object literal key: { key: ... } / , key: ...
        if (toks[i + 1]?.v === ':' && prev && prev.t === 'op' && (prev.v === '{' || prev.v === ',')) { sp(t.v); continue; }
        if (KEYWORDS.has(t.v)) { sp(t.v === 'each' ? '' : t.v); continue; }
        // casts: int(x), uint(x), Class(x)
        const nextIsCall = toks[i + 1]?.v === '(';
        const prevIsNew = prev && prev.t === 'id' && prev.v === 'new';
        if (nextIsCall && !prevIsNew) {
          if (t.v === 'int') { sp('R.$int'); continue; }
          if (t.v === 'uint') { sp('R.$uint'); continue; }
          if (this.isClassName(t.v) && !ctx.locals.has(t.v)) { sp('R.$cast'); continue; }   // Class(x) -> x
        }
        if (t.v === 'int' && !nextIsCall) { sp('R.$intT'); continue; }
        if (t.v === 'uint' && !nextIsCall) { sp('R.$uintT'); continue; }
        if (ctx.locals.has(t.v)) { sp(t.v); continue; }
        if (GLOBALS.has(t.v)) { sp(t.v); continue; }
        // members
        const inst = !ctx.isStatic ? this.findMember(ctx.cls, t.v, false) : null;
        if (inst) { sp(`this.${t.v}`); continue; }
        const st = this.findMember(ctx.cls, t.v, true);
        if (st) { sp(`R.${st.owner}.${t.v}`); continue; }
        if (this.isClassName(t.v)) { sp(this.typeRef(t.v)); continue; }
        if (RUNTIME_FUNCS[t.v]) { sp(RUNTIME_FUNCS[t.v]); continue; }
        this.warn(`unresolved identifier ${t.v} in ${ctx.cls} line ${t.line}`);
        sp(/^[A-Z]/.test(t.v) ? `R.${t.v}` : `R.$g.${t.v}`);   // runtime classes (R.X) / unknown globals
        continue;
      }

      // tokens
      if (t.t === 'op') {
        if (t.v === '.<') { sp('.'); continue; }
        if (t.v === '::') { sp('.'); continue; }
        if (t.v === ';' || t.v === '{' || t.v === '}') { sp(t.v + '\n'); continue; }
        sp(t.v === ',' ? ', ' : ` ${t.v} `.replace(/^ ([.()[\]]) $/, '$1'));
        continue;
      }
      if (t.t === 'num' || t.t === 'str' || t.t === 're') { sp(t.v); continue; }
      sp(t.v);
    }
    // keep keyword spacing safe
    return out.map((s, k) => (k > 0 && /^[A-Za-z_$0-9]/.test(s) && /[A-Za-z_$0-9]$/.test(out[k - 1]) ? ' ' + s : s));
  }

  typeRef(name) {
    if (this.isClassName(name)) return `R.${name}`;
    if (['Object', 'Array', 'String', 'Number', 'Boolean', 'Function', 'Error', 'Date', 'RegExp'].includes(name)) return name;
    if (name === 'int') return 'R.$intT';
    if (name === 'uint') return 'R.$uintT';
    return `R.native(${JSON.stringify(name)})`;
  }
}
