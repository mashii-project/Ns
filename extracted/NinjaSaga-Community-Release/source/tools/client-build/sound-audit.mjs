// Sound audit: counts the sound tags of every SWF in the build and in the original CDN dump,
// and lists files whose sounds went missing in the build (or that never had any).
//   node sound-audit.mjs [--all]
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, relative, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { inflateSync } from 'node:zlib';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..', '..');
const BUILD = join(root, 'client', 'build', 'cdn', 'swf', '3.3.00810');
const ORIG = join(root, '..', 'ns-static-bwhcb6a5289.netdna-ssl.com', 'swf', '3.3.00810');

const TAGS = { 14: 'define', 15: 'start', 89: 'start', 17: 'button', 18: 'stream', 45: 'stream', 19: 'stream' };

function body(buf) {
  const sig = buf.toString('latin1', 0, 3);
  if (sig === 'FWS') return buf.subarray(8);
  if (sig === 'CWS') return inflateSync(buf.subarray(8));
  return null; // ZWS (lzma) not used by this client
}

function count(file) {
  let b;
  try { b = body(readFileSync(file)); } catch { return null; }
  if (!b) return null;
  const nbits = b[0] >> 3;
  let p = Math.ceil((5 + nbits * 4) / 8) + 4; // RECT + frame rate + frame count
  const out = { define: 0, start: 0, button: 0, stream: 0 };
  const walk = (start, end) => {
    let q = start;
    while (q + 2 <= end) {
      const h = b.readUInt16LE(q); q += 2;
      const code = h >> 6; let len = h & 0x3f;
      if (len === 0x3f) { len = b.readUInt32LE(q); q += 4; }
      if (code === 0) break;
      if (TAGS[code]) out[TAGS[code]]++;
      if (code === 39) walk(q + 4, q + len); // DefineSprite: its own tags
      q += len;
    }
  };
  walk(p, b.length);
  return out;
}

function* swfs(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const f = join(dir, e.name);
    if (e.isDirectory()) yield* swfs(f);
    else if (e.name.endsWith('.swf')) yield f;
  }
}

const all = process.argv.includes('--all');
let lost = 0, files = 0, withOrig = 0;
const silent = [];
for (const f of swfs(BUILD)) {
  const rel = relative(BUILD, f).replaceAll('\\', '/');
  const built = count(f);
  const origFile = [join(ORIG, rel)].find(existsSync);
  if (origFile) withOrig++;
  const orig = origFile ? count(origFile) : null;
  files++;
  if (!built) continue;
  const sum = (c) => c ? c.define + c.start + c.button + c.stream : 0;
  if (orig && sum(built) < sum(orig)) {
    lost++;
    console.log(`LOST  ${rel}  build ${JSON.stringify(built)}  original ${JSON.stringify(orig)}`);
  } else if (all && sum(built) === 0 && /panels|library/.test(rel)) {
    silent.push(rel);
  }
}
if (all) console.log(`\nno sound tags (${silent.length}):\n` + silent.join('\n'));
console.log(`\n${files} files checked (${withOrig} with an original), ${lost} lost sounds in the build`);
