// Lists the SWFs the build takes from client/extra/* (files the original 3.3 dump lacks).
//   node list-extras.mjs [--out file]
import { readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
function* walk(d) {
  for (const e of readdirSync(d, { withFileTypes: true })) {
    const p = join(d, e.name);
    if (e.isDirectory()) yield* walk(p);
    else yield p;
  }
}
const rel = (base, f) => relative(base, f).split(/[\\/]/).join('/');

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
    if (i > 0) extras.push({ rel: k, file: f });
  }
});
const cats = {};
for (const e of extras) cats[e.rel.split('/')[0]] = (cats[e.rel.split('/')[0]] || 0) + 1;
console.log(cats);
const i = process.argv.indexOf('--out');
if (i > 0) writeFileSync(process.argv[i + 1], extras.map((e) => `${e.rel}\t${e.file}`).join('\n'));
