// Device fonts the client asks for (DefineFont2/3 without glyphs), across every SWF of a build.
// The play page maps each name to real browser fonts (resources/views/site/play-standalone.blade.php).
//   node list-fonts.mjs [dir] [--where "Font Name"]     default dir: client/build/cdn
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { inflateSync } from 'node:zlib';

const where = process.argv.indexOf('--where') > 0 ? process.argv[process.argv.indexOf('--where') + 1] : null;
const root = (process.argv[2] && !process.argv[2].startsWith('--') ? process.argv[2] : null) || join(dirname(fileURLToPath(import.meta.url)), '..', '..', 'client', 'build', 'cdn');

function* swfs(dir) {
  for (const n of readdirSync(dir)) {
    const p = join(dir, n);
    if (statSync(p).isDirectory()) yield* swfs(p);
    else if (n.toLowerCase().endsWith('.swf')) yield p;
  }
}

function fonts(file) {
  let b = readFileSync(file);
  const sig = b.toString('latin1', 0, 3);
  if (sig === 'CWS') b = Buffer.concat([b.subarray(0, 8), inflateSync(b.subarray(8))]);
  else if (sig !== 'FWS') return [];
  const nbits = b[8] >> 3;
  let pos = 8 + Math.ceil((5 + nbits * 4) / 8) + 4;
  const out = [];
  while (pos + 2 <= b.length) {
    const head = b.readUInt16LE(pos); pos += 2;
    const code = head >> 6;
    let len = head & 0x3f;
    if (len === 0x3f) { len = b.readUInt32LE(pos); pos += 4; }
    if (code === 0) break;
    if (code === 48 || code === 75) {          // DefineFont2 / DefineFont3
      const flags = b[pos + 2];
      const nameLen = b[pos + 4];
      const name = b.toString('latin1', pos + 5, pos + 5 + nameLen).replace(/\0+$/, '');
      const glyphs = b.readUInt16LE(pos + 5 + nameLen);
      if (glyphs === 0) out.push(`${name}${flags & 1 ? ' [b]' : ''}${flags & 2 ? ' [i]' : ''}`);
    }
    pos += len;
  }
  return out;
}

const count = new Map();
for (const f of swfs(root)) {
  try {
    for (const n of new Set(fonts(f))) {
      count.set(n, (count.get(n) || 0) + 1);
      if (where && n.startsWith(where)) console.log(n, '<-', f);
    }
  } catch { /* not a readable swf */ }
}
for (const [n, c] of [...count].sort((x, y) => y[1] - x[1])) console.log(String(c).padStart(5), n);
