// Finds every copy of the "NINJA SAGA" logo shape in the original client (a 91.3 x 65.7 px
// shape: ninja_saga.swf 97, menu.swf 630, mission scenes, wall-feed pictures...) and writes
// brand/logos.json {swf: [shape ids]}; build.mjs puts the Genjutsu logo in their place.
//   node tools/client-build/brand/find-logos.mjs
import { readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { join, relative, resolve, dirname } from 'node:path';
import { inflateSync } from 'node:zlib';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
// the built client: the original files plus the extra sets that fill its gaps
const source = resolve(here, '..', '..', '..', 'client', 'build', 'cdn', 'swf', '3.3.00810');

function body(buf) {
  const sig = buf.toString('latin1', 0, 3);
  if (sig === 'FWS') return buf.subarray(8);
  if (sig === 'CWS') return inflateSync(buf.subarray(8));
  return null;
}

/** [{code, id, rest}] of the shape tags of a SWF. */
function shapes(file) {
  let b;
  try { b = body(readFileSync(file)); } catch { return []; }
  if (!b) return [];
  const nb = b[0] >> 3;
  let q = Math.ceil((5 + nb * 4) / 8) + 4;
  const out = [];
  while (q + 2 <= b.length) {
    const h = b.readUInt16LE(q); q += 2;
    const code = h >> 6; let len = h & 0x3f;
    if (len === 0x3f) { len = b.readUInt32LE(q); q += 4; }
    if (code === 0) break;
    if ([2, 22, 32, 83].includes(code)) out.push({ code, id: b.readUInt16LE(q), rest: b.subarray(q + 2, q + len) });
    q += len;
  }
  return out;
}

/** Width and height (twips) of a shape's bounds RECT. */
function size(rest) {
  const nb = rest[0] >> 3;
  let bit = 5;
  const read = () => { let v = 0; for (let i = 0; i < nb; i++, bit++) v = v * 2 + ((rest[bit >> 3] >> (7 - (bit & 7))) & 1); return v >= 2 ** (nb - 1) ? v - 2 ** nb : v; };
  const [x0, x1, y0, y1] = [read(), read(), read(), read()];
  return [x1 - x0, y1 - y0];
}

// Every copy is exactly 1826 x 1314 twips (other shapes near that size are other art).
const walk = (d) => readdirSync(d).flatMap((e) => {
  const p = join(d, e);
  return statSync(p).isDirectory() ? walk(p) : (e.endsWith('.swf') ? [p] : []);
});
const found = {};
for (const f of walk(source)) {
  for (const s of shapes(f)) {
    const [w, h] = size(s.rest);
    if (Math.abs(w - 1826) <= 2 && Math.abs(h - 1314) <= 2) {
      const rel = relative(source, f).split(/[\\/]/).join('/');
      (found[rel] ??= []).push(s.id);
    }
  }
}
const sorted = Object.fromEntries(Object.entries(found).sort(([a], [b]) => a.localeCompare(b)));
writeFileSync(join(here, 'logos.json'), JSON.stringify(sorted, null, 1) + '\n');
console.log(`${Object.keys(sorted).length} SWFs, ${Object.values(sorted).flat().length} logos -> brand/logos.json`);
