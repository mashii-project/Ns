// Release protection, part 1: the sealed core.
//
// The code SWFs of a protected build (the code, network and data libraries) are not served as
// SWFs: build.mjs seals them with a key made for that build, and the shell (ninja_saga.swf:
// Central.gjOpen, the patched BulkLoader ImageItem) opens them in memory and starts them with
// Loader.loadBytes. The key is in no served file: the website hands it to a signed-in player's
// game session, wrapped with that session's one-time sign-in token (App\Support\WebClient), and
// the key of a file is also made from the host the game runs on, so a copy of the files on
// another host opens nothing.
//
// Client code can never be made impossible to take, only costly: whoever signs in, reads the
// shell's bytecode and repeats this file's arithmetic gets the libraries.
//
//   node protect.mjs open <sealed file> <key hex> <rel path> <host> <out file>   (to look at one)
import { randomBytes } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

export const MAGIC = Buffer.from('GJS1', 'latin1');
const WRAP = [0x47454e4a, 0x55545355, 0x4b455931, 0x00000001];

const rotl = (x, k) => ((x << k) | (x >>> (32 - k))) >>> 0;

/** The next 32-bit word of the stream (xoshiro128**); moves the state on. */
export function next(s) {
  const r = Math.imul(rotl(Math.imul(s[1], 5) >>> 0, 7), 9) >>> 0;
  const t = (s[1] << 9) >>> 0;
  s[2] = (s[2] ^ s[0]) >>> 0;
  s[3] = (s[3] ^ s[1]) >>> 0;
  s[1] = (s[1] ^ s[2]) >>> 0;
  s[0] = (s[0] ^ s[3]) >>> 0;
  s[2] = (s[2] ^ t) >>> 0;
  s[3] = rotl(s[3], 11);
  return r;
}

/** The stream state made from four key words and a text (ASCII). */
export function mix(words, text) {
  const s = [words[0] ^ 0x9e3779b9, words[1] ^ 0x85ebca6b, words[2] ^ 0xc2b2ae35, words[3] ^ 0x27d4eb2f].map((x) => x >>> 0);
  for (let i = 0; i < text.length; i++) {
    const j = i & 3;
    const x = rotl((s[j] ^ text.charCodeAt(i)) >>> 0, 5);
    s[j] = (Math.imul(x, 9) + 0x7f4a7c15 + s[(j + 1) & 3]) >>> 0;
  }
  if (!(s[0] | s[1] | s[2] | s[3])) s[0] = 1;
  for (let i = 0; i < 12; i++) next(s);
  return s;
}

export const toWords = (hex) => [0, 8, 16, 24].map((i) => parseInt(hex.slice(i, i + 8), 16) >>> 0);
export const toHex = (words) => words.map((w) => (w >>> 0).toString(16).padStart(8, '0')).join('');
export const newKey = () => toHex([0, 4, 8, 12].map((i) => randomBytes(16).readUInt32BE(i)));

/** The stream over a buffer (the same call seals and opens). */
function stream(buf, state) {
  const out = Buffer.from(buf);
  const whole = out.length & ~3;
  for (let i = 0; i < whole; i += 4) out.writeUInt32LE((out.readUInt32LE(i) ^ next(state)) >>> 0, i);
  if (out.length > whole) {
    const r = next(state);
    for (let i = whole; i < out.length; i++) out[i] ^= (r >>> (8 * (i - whole))) & 255;
  }
  return out;
}

/** A file of the build sealed for its path and host. */
export function seal(swf, keyHex, rel, host) {
  if (!['CWS', 'FWS'].includes(swf.toString('latin1', 0, 3))) throw new Error(`${rel}: not a SWF`);
  return Buffer.concat([MAGIC, stream(swf, mix(toWords(keyHex), rel.toLowerCase() + '|' + host.toLowerCase()))]);
}

export function open(sealed, keyHex, rel, host) {
  if (!sealed.subarray(0, 4).equals(MAGIC)) throw new Error(`${rel}: not sealed`);
  const swf = stream(sealed.subarray(4), mix(toWords(keyHex), rel.toLowerCase() + '|' + host.toLowerCase()));
  if (!['CWS', 'FWS'].includes(swf.toString('latin1', 0, 3))) throw new Error(`${rel}: wrong key, path or host`);
  return swf;
}

export const isSealed = (buf) => buf.length >= 4 && buf.subarray(0, 4).equals(MAGIC);

/** The build key as a signed-in session gets it: wrapped with its one-time sign-in token. */
export function wrap(keyHex, token) {
  const s = mix(WRAP, token);
  return toHex(toWords(keyHex).map((w) => (w ^ next(s)) >>> 0));
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [cmd, file, key, rel, host, out] = process.argv.slice(2);
  if (cmd !== 'open' || !out) throw new Error('usage: node protect.mjs open <sealed file> <key hex> <rel path> <host> <out file>');
  writeFileSync(out, open(readFileSync(file), key, rel, host));
  console.log('opened -> ' + out);
}
