// Prints the client's English texts (LanguageEN data[N]) — handy when a panel shows langArr[i].
//   node lang.mjs <N> [from] [to]        node lang.mjs --find "some text"
// Reads the decompiled x_en LanguageEN.as (LANG_SRC overrides the path).
import { readFileSync } from 'node:fs';

const src = process.env.LANG_SRC
  || new URL('../../sources/decompiled/ns33/x_en/scripts/LanguageEN.as', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1');
const text = readFileSync(src, 'utf8');

/** data[N] = "..." or [ "...", ... ] -> string or string[] */
function entry(n) {
  const start = text.indexOf(`data[${n}] = `);
  if (start < 0) return null;
  let i = start + `data[${n}] = `.length;
  const out = [];
  const isArray = text[i] === '[';
  if (isArray) i++;
  for (;;) {
    while (/[\s,]/.test(text[i])) i++;
    if (text[i] === ']' || text[i] === ';') break;
    if (text[i] !== '"') break;
    let s = '';
    i++;
    while (text[i] !== '"') {
      if (text[i] === '\\') { s += text[i + 1] === 'n' ? '\n' : text[i + 1]; i += 2; } else s += text[i++];
    }
    i++;
    out.push(s);
    if (!isArray) break;
  }
  return isArray ? out : out[0];
}

const a = process.argv.slice(2);
if (a[0] === '--find') {
  const re = new RegExp(a[1], 'i');
  for (const m of text.matchAll(/data\[(\d+)\] = /g)) {
    const e = entry(m[1]);
    const list = Array.isArray(e) ? e : [e];
    list.forEach((s, j) => { if (s && re.test(s)) console.log(`${m[1]}${Array.isArray(e) ? `[${j}]` : ''}: ${s.slice(0, 200)}`); });
  }
} else {
  const e = entry(a[0]);
  if (Array.isArray(e)) {
    const from = Number(a[1] ?? 0), to = Number(a[2] ?? e.length - 1);
    for (let j = from; j <= to && j < e.length; j++) console.log(`[${j}] ${e[j]}`);
  } else console.log(e);
}
