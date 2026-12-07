// ActionScript 3 tokenizer for FFDec-decompiled sources (JavaScript-like syntax).
// Tokens: { t: 'id'|'num'|'str'|'re'|'op'|'ws'|'nl'|'com', v, line }

const OPS = [
  '>>>=', '===', '!==', '>>>', '<<=', '>>=', '...',
  '==', '!=', '<=', '>=', '&&', '||', '++', '--', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<', '>>', '::', '.<',
  '{', '}', '(', ')', '[', ']', ';', ',', '<', '>', '+', '-', '*', '/', '%', '&', '|', '^', '!', '~', '?', ':', '=', '.', '@',
];

const ID_START = /[A-Za-z_$À-￿]/;
const ID_PART = /[A-Za-z0-9_$À-￿]/;

/** Can a regex literal start here (after this previous significant token)? */
function regexAllowed(prev) {
  if (!prev) return true;
  if (prev.t === 'num' || prev.t === 'str' || prev.t === 're') return false;
  if (prev.t === 'id') return ['return', 'typeof', 'case', 'in', 'of', 'new', 'delete', 'void', 'throw', 'else', 'do'].includes(prev.v);
  if (prev.t === 'op') return ![')', ']', '}', '++', '--'].includes(prev.v);
  return true;
}

export function tokenize(src) {
  const out = [];
  let i = 0, line = 1;
  let prevSig = null;
  const push = (t, v) => {
    const tok = { t, v, line };
    out.push(tok);
    if (t !== 'ws' && t !== 'nl' && t !== 'com') prevSig = tok;
    return tok;
  };
  while (i < src.length) {
    const c = src[i];
    if (c === '\n') { push('nl', '\n'); line++; i++; continue; }
    if (c === ' ' || c === '\t' || c === '\r') {
      let j = i;
      while (j < src.length && (src[j] === ' ' || src[j] === '\t' || src[j] === '\r')) j++;
      push('ws', src.slice(i, j)); i = j; continue;
    }
    if (c === '/' && src[i + 1] === '/') {
      let j = i; while (j < src.length && src[j] !== '\n') j++;
      push('com', src.slice(i, j)); i = j; continue;
    }
    if (c === '/' && src[i + 1] === '*') {
      const j = src.indexOf('*/', i + 2) + 2;
      const v = src.slice(i, j);
      push('com', v); line += (v.match(/\n/g) || []).length; i = j; continue;
    }
    if (c === '"' || c === "'") {
      let j = i + 1;
      while (j < src.length && src[j] !== c) { if (src[j] === '\\') j++; j++; }
      push('str', src.slice(i, j + 1)); i = j + 1; continue;
    }
    if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(src[i + 1] || ''))) {
      const m = /^(0x[0-9a-fA-F]+|[0-9]*\.?[0-9]+(e[+-]?[0-9]+)?)/i.exec(src.slice(i));
      push('num', m[0]); i += m[0].length; continue;
    }
    if (ID_START.test(c)) {
      let j = i + 1; while (j < src.length && ID_PART.test(src[j])) j++;
      push('id', src.slice(i, j)); i = j; continue;
    }
    if (c === '/' && regexAllowed(prevSig)) {
      let j = i + 1, inClass = false;
      while (j < src.length) {
        if (src[j] === '\\') { j += 2; continue; }
        if (src[j] === '[') inClass = true; else if (src[j] === ']') inClass = false;
        else if (src[j] === '/' && !inClass) break;
        j++;
      }
      j++;
      while (j < src.length && /[a-z]/i.test(src[j])) j++;
      push('re', src.slice(i, j)); i = j; continue;
    }
    const op = OPS.find((o) => src.startsWith(o, i));
    if (!op) throw new Error(`tokenize: unexpected ${JSON.stringify(c)} at line ${line}`);
    push('op', op); i += op.length;
  }
  return out;
}

export const isSig = (tok) => tok && tok.t !== 'ws' && tok.t !== 'nl' && tok.t !== 'com';
