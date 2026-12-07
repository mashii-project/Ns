// Checks the class patches FFDec compiled into the built client: every method of a patch must come
// out with the name, parameters and return type it has in the source. FFDec's compiler can give the
// method at one position another method's body without reporting anything (an ArgumentError when
// the game calls it); a never-called placeholder (gjNsPad*) put at that position takes it instead.
// build.mjs runs this last.
//
//   node verify-patches.mjs [code_library] [hunting_house2 ...]   (default: every patched SWF)
import { spawnSync } from 'node:child_process';
import { existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { inflateSync } from 'node:zlib';
import { brokenMethodRefs } from './abc-hooks.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const FFDEC = process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe';
// build.mjs checks its new build before it goes live (GJ_BUILT); run alone, the live one
const BUILT = process.env.GJ_BUILT || join(root, 'client', 'build', 'cdn', 'swf', '3.3.00810');
const PATCHES = join(here, 'patches');

function walk(dir) {
  return readdirSync(dir).flatMap((f) => (statSync(join(dir, f)).isDirectory() ? walk(join(dir, f)) : [join(dir, f)]));
}

/** name -> "(param types):return" of every method (comments and default values left out). */
function signatures(src) {
  const out = new Map();
  const text = src.replace(/\/\/[^\n]*/g, '');
  const re = /function\s+(?:(get|set)\s+)?(\w+)\s*\(([^)]*)\)\s*:\s*([\w.*<>]+)/g;
  let m;
  while ((m = re.exec(text))) {
    const params = m[3].split(',').map((p) => p.trim()).filter(Boolean)
      .map((p) => (p.startsWith('...') ? '...' : (p.replace(/\s*=.*$/, '').split(':').slice(1).join(':').trim() || '*')));
    out.set((m[1] ? m[1] + ' ' : '') + m[2], `(${params.join(',')}):${m[4]}`);
  }
  return out;
}

const builtFiles = walk(BUILT).filter((f) => f.endsWith('.swf'));
const swfs = process.argv.slice(2).length ? process.argv.slice(2) : readdirSync(PATCHES).filter((d) => statSync(join(PATCHES, d)).isDirectory());
let bad = 0;
for (const swf of swfs) {
  const file = builtFiles.find((f) => f.replace(/\\/g, '/').endsWith('/' + swf + '.swf'));
  if (!file) { console.log(`MISSING ${swf}.swf in the build`); bad++; continue; }
  // a protected build's libraries are sealed after build.mjs has checked them (protect.mjs)
  if (readFileSync(file).toString('latin1', 0, 4) === 'GJS1') { console.log(`ok   ${swf}: sealed, checked by the build before sealing`); continue; }
  const dir = join(PATCHES, swf);
  const classes = walk(dir).filter((f) => f.endsWith('.as')).map((f) => relative(dir, f).replace(/\.as$/, '').split(/[\\/]/).join('.'));
  const tmp = mkdtempSync(join(tmpdir(), 'gj-verify-'));
  spawnSync(FFDEC, ['-selectclass', classes.join(','), '-export', 'script', tmp, file], { encoding: 'utf8', maxBuffer: 1 << 28 });
  for (const cls of classes) {
    const built = join(tmp, 'scripts', ...cls.split('.')) + '.as';
    if (!existsSync(built)) { console.log(`MISSING ${swf}: ${cls}`); bad++; continue; }
    const want = signatures(readFileSync(join(dir, ...cls.split('.')) + '.as', 'utf8'));
    const got = signatures(readFileSync(built, 'utf8'));
    const problems = [];
    for (const [name, sig] of want) {
      if (/^gj(Ns)?Pad/.test(name)) continue;   // the placeholders that take the faulty position
      if (!got.has(name)) problems.push(`${name} missing`);
      else if (got.get(name) !== sig) problems.push(`${name} ${sig} -> built ${got.get(name)}`);
    }
    console.log(`${problems.length ? 'FAIL' : 'ok  '} ${swf}: ${cls} (${want.size} methods)`);
    for (const p of problems) console.log('     ' + p);
    bad += problems.length;
  }
  rmSync(tmp, { recursive: true, force: true });
  // two methods sharing one body (the same signature passes the check above: get sp / get petCP)
  let data = readFileSync(file);
  if (data.toString('latin1', 0, 3) === 'CWS') data = Buffer.concat([Buffer.from('FWS', 'latin1'), data.subarray(3, 8), inflateSync(data.subarray(8))]);
  for (const d of brokenMethodRefs(data, classes)) {
    if (d.kind === 'trait' && /^gj(Ns)?Pad/.test(d.name)) continue;
    console.log(`FAIL ${swf}: ${d.cls} ${d.kind} ${d.name} runs ${d.method}`);
    bad++;
  }
}
process.exit(bad ? 1 : 0);
