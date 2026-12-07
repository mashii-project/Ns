// Compatibility audit for SWFs taken from client/extra/* (newer or modded builds).
// They run on top of the original 3.3 code library, so any static member they use
// that the 3.3 classes do not define (Main.foo, Central.main.foo, Battle.bar, ...)
// throws at runtime. Also lists hard-coded http(s) URLs.
//
//   node audit-extras.mjs [--keep]      -> docs/protocol/extras-audit.md
import { spawnSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const FFDEC = process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe';
const SKIP = new Set(['items']);   // item SWFs are artwork

function* walk(d) {
  for (const e of readdirSync(d, { withFileTypes: true })) {
    const p = join(d, e.name);
    if (e.isDirectory()) yield* walk(p);
    else yield p;
  }
}
const rel = (base, f) => relative(base, f).split(/[\\/]/).join('/');

// 1. Which SWFs come from the extra sets
const roots = [
  join(root, 'client/source/3.3.00810/swf'),
  join(root, 'client/extra/ninjasaga-cc/swf'),
  join(root, 'client/extra/shenjai47/web/cdn/swf/latest/swf'),
];
const seen = new Set();
const extras = [];
roots.forEach((r, i) => {
  for (const f of walk(r)) {
    if (!f.endsWith('.swf')) continue;
    const k = rel(r, f);
    if (seen.has(k)) continue;
    seen.add(k);
    if (i > 0 && !SKIP.has(k.split('/')[0])) extras.push({ rel: k, file: f, from: basename(dirname(r)) === 'latest' ? 'shenjai47' : 'ninjasaga-cc' });
  }
});

// 2. Decompile the 3.3 code SWFs (reference) and the extras in one FFDec run each
const tmp = mkdtempSync(join(tmpdir(), 'gj-audit-'));
const inBase = join(tmp, 'base'), inExtra = join(tmp, 'extra'), out = join(tmp, 'out');
mkdirSync(inBase, { recursive: true });
mkdirSync(inExtra, { recursive: true });
for (const f of ['swf/library/code_library.swf', 'swf/library/network_library.swf', 'swf/library/client_library.swf']) {
  copyFileSync(join(roots[0], f.slice(4)), join(inBase, basename(f)));
}
copyFileSync(join(root, 'client/source/3.3.00810/ninja_saga.swf'), join(inBase, 'ninja_saga.swf'));
const nameOf = new Map();
for (const e of extras) {
  const n = e.rel.replaceAll('/', '__');
  nameOf.set(n, e);
  copyFileSync(e.file, join(inExtra, n));
}
for (const [inp, o] of [[inBase, join(out, 'base')], [inExtra, join(out, 'extra')]]) {
  const r = spawnSync(FFDEC, ['-export', 'script', o, inp], { encoding: 'utf8', maxBuffer: 1 << 28 });
  if (r.status !== 0) throw new Error('FFDec failed: ' + r.stderr);
}

// 3. Members defined by the 3.3 classes, by simple class name
const defined = new Map();   // Class -> Set(member)
const memberRe = /(?:function\s+(?:get\s+|set\s+)?|(?:var|const)\s+)([A-Za-z_$][\w$]*)/g;
for (const swfDir of readdirSync(join(out, 'base'))) {
  const scripts = join(out, 'base', swfDir, 'scripts');
  if (!existsSync(scripts)) continue;
  for (const f of walk(scripts)) {
    if (!f.endsWith('.as')) continue;
    const cls = basename(f, '.as');
    const set = defined.get(cls) ?? new Set();
    for (const m of readFileSync(f, 'utf8').matchAll(memberRe)) set.add(m[1]);
    defined.set(cls, set);
  }
}
// Inherited members the code commonly uses through these classes
const flash = ['prototype', 'constructor', 'toString', 'length', 'call', 'apply', 'getInstance'];

// 4. Static references in the extras
const alias = { 'Central.main': 'Main', 'Central.battle': 'Battle', 'Central.mission': 'Mission', 'Central.panel': 'Panel' };
const refRe = /\b(Central\.(?:main|battle|mission|panel)|Main|Battle|Mission|Data|Formula|Account|GF|BattleData|DBCharacterData|InventoryData|Timeline|ButtonData|TitleData|AppData|NPCData|SkillData|TokenData|MissionData|Out)\.([A-Za-z_$][\w$]*)(\s*\()?/g;
const urlRe = /https?:\/\/[^\s"'<>)]+/g;
const report = [];
for (const swfDir of readdirSync(join(out, 'extra')).sort()) {
  const e = nameOf.get(swfDir);
  const scripts = join(out, 'extra', swfDir, 'scripts');
  if (!e || !existsSync(scripts)) continue;
  const missing = new Map(), reads = new Map(), urls = new Set();
  for (const f of walk(scripts)) {
    if (!f.endsWith('.as')) continue;
    const src = readFileSync(f, 'utf8');
    for (const m of src.matchAll(refRe)) {
      const cls = alias[m[1]] ?? m[1];
      const set = defined.get(cls);
      if (!set || set.has(m[2]) || flash.includes(m[2])) continue;
      const k = `${cls}.${m[2]}`;
      const into = m[3] ? missing : reads;
      into.set(k, (into.get(k) ?? 0) + 1);
    }
    for (const u of src.match(urlRe) ?? []) urls.add(u);
  }
  for (const k of missing.keys()) reads.delete(k);
  if (missing.size || reads.size || urls.size) report.push({ ...e, missing: [...missing.keys()].sort(), reads: [...reads.keys()].sort(), urls: [...urls].sort() });
}

const lines = ['# Extra SWF audit', '', `Generated ${new Date().toISOString()} by tools/client-build/audit-extras.mjs.`,
  `${extras.length} SWFs come from client/extra (items skipped). Listed: those using members the 3.3 classes lack, or hard-coded URLs.`, ''];
for (const r of report) {
  lines.push(`## ${r.rel}  (${r.from})`);
  if (r.missing.length) lines.push('', '**Calls missing in 3.3 (break):** ' + r.missing.map((m) => '`' + m + '`').join(', '));
  if (r.reads.length) lines.push('', 'Reads not set by 3.3 (undefined): ' + r.reads.map((m) => '`' + m + '`').join(', '));
  if (r.urls.length) lines.push('', 'URLs: ' + r.urls.map((u) => '`' + u + '`').join(', '));
  lines.push('');
}
writeFileSync(join(root, 'docs/protocol/extras-audit.md'), lines.join('\n'));
console.log(`${report.filter((r) => r.missing.length).length} SWFs call members missing in 3.3; ${report.filter((r) => r.urls.length).length} contain URLs`);
for (const r of report.filter((r) => r.missing.length)) console.log(`  ${r.rel}: ${r.missing.join(', ')}`);
if (!process.argv.includes('--keep')) rmSync(tmp, { recursive: true, force: true });
else console.log('kept', tmp);
