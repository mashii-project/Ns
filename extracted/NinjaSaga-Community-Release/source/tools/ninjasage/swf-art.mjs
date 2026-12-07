// Art fingerprints of a SWF: hashes of its shape and bitmap tag bodies without the character id,
// so the same drawing gives the same hash in both games whatever ids the files use.
import { readFileSync } from 'node:fs';
import { inflateSync } from 'node:zlib';
import { createHash } from 'node:crypto';

function body(buf) {
  const sig = buf.toString('latin1', 0, 3);
  if (sig === 'FWS') return buf.subarray(8);
  if (sig === 'CWS') return inflateSync(buf.subarray(8));
  if (sig === 'ZWS') return null;   // LZMA: not used by item files
  return null;
}

const ART = new Set([2, 22, 32, 83, 6, 20, 21, 35, 36, 90]);   // DefineShape1-4, DefineBits*, DefineBitsLossless*

/** Set of art hashes (shapes and pictures) of a SWF file. */
export function artPrints(file) {
  let b;
  try { b = body(readFileSync(file)); } catch { return new Set(); }
  if (!b) return new Set();
  const nb = b[0] >> 3;
  let q = Math.ceil((5 + nb * 4) / 8) + 4;
  const prints = new Set();
  while (q + 2 <= b.length) {
    const h = b.readUInt16LE(q); q += 2;
    const code = h >> 6; let len = h & 0x3f;
    if (len === 0x3f) { len = b.readUInt32LE(q); q += 4; }
    if (code === 0) break;
    if (ART.has(code) && len > 40) {
      // shapes: skip id + bounds RECT (bounds can differ by a twip); pictures: skip id
      let start = q + 2;
      if (code === 2 || code === 22 || code === 32 || code === 83) {
        const rb = b[start] >> 3;
        start += Math.ceil((5 + rb * 4) / 8);
      }
      prints.add(createHash('sha1').update(b.subarray(start, q + len)).digest('hex').slice(0, 16));
    }
    q += len;
  }
  return prints;
}

/** Share of a's prints that b also has (0..1). */
export function overlap(a, b) {
  if (!a.size) return 0;
  let n = 0;
  for (const x of a) if (b.has(x)) n++;
  return n / a.size;
}
