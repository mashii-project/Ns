// Lists every SWF the game data refers to and where (if anywhere) we have it.
//
//   node inventory.mjs            -> prints a summary, writes missing.json
//
// Sources, in priority order: the original 3.3.00810 dump, then the extra sets in
// client/extra/*. Output: tools/assets/missing.json (relative paths still missing).
import { existsSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const data = join(root, 'server', 'storage', 'app', 'gamedata');
const sources = [
  join(root, 'client', 'source', '3.3.00810', 'swf'),
  ...(existsSync(join(root, 'client', 'extra'))
    ? readdirSync(join(root, 'client', 'extra')).map((d) => findSwfRoot(join(root, 'client', 'extra', d))).filter(Boolean)
    : []),
];

function findSwfRoot(dir) {
  // client/extra/<name>/.../swf/<category>/<file>.swf
  const stack = [dir];
  while (stack.length) {
    const d = stack.pop();
    if (existsSync(join(d, 'panels')) && existsSync(join(d, 'items'))) return d;
    for (const e of readdirSync(d, { withFileTypes: true })) if (e.isDirectory() && e.name !== '.git') stack.push(join(d, e.name));
  }
  return null;
}

const json = (n) => JSON.parse(readFileSync(join(data, `${n}.json`), 'utf8'));
const want = new Map(); // rel path -> reason
const add = (rel, why) => { if (!want.has(rel)) want.set(rel, why); };

for (const [id, w] of Object.entries(json('weapons'))) add(`items/${w.swfName}.swf`, id);
for (const [id, b] of Object.entries(json('back_items'))) add(`items/${b.swfName}.swf`, id);
for (const [id, a] of Object.entries(json('accessories'))) add(`items/${a.swfName}.swf`, id);
for (const [g, file] of [[0, 'body_sets_boy'], [1, 'body_sets_girl']]) {
  for (const [id, s] of Object.entries(json(file))) add(`items/${s.swfName}.swf`, id);
}
for (const [id, h] of Object.entries(json('hairs'))) {
  add(`items/hair_${h.swfName}.swf`, id);
}
for (const [id, s] of Object.entries(json('skills'))) add(`skills/${s.swfName}.swf`, id);
for (const [id, s] of Object.entries(json('bloodline_skills'))) if (s.swfName) add(`skills/${s.swfName}.swf`, id);
for (const [id, s] of Object.entries(json('senjutsu_skills'))) if (s.swfName) add(`skills/${s.swfName}.swf`, id);
for (const [id, p] of Object.entries(json('pets'))) add(`pets/${p.swfName}.swf`, id);
for (const [id, e] of Object.entries(json('enemies'))) if (e.swfName) add(`enemies/${e.swfName}.swf`, id);
for (const e of json('enemy_list')) if (e.swfName) add(`enemies/${e.swfName}.swf`, e.name);
for (const [id, m] of Object.entries(json('missions'))) if (m.swfName) add(`mission/${m.swfName}.swf`, id);

const found = { [sources[0]]: 0 };
const missing = [];
for (const [rel, why] of want) {
  const src = sources.find((s) => existsSync(join(s, rel)) && statSync(join(s, rel)).size > 0);
  if (src) found[src] = (found[src] || 0) + 1;
  else missing.push({ rel, why });
}

console.log(`referenced: ${want.size}`);
for (const [s, n] of Object.entries(found)) console.log(`  ${n.toString().padStart(5)}  ${s}`);
const byCat = {};
for (const m of missing) byCat[m.rel.split('/')[0]] = (byCat[m.rel.split('/')[0]] || 0) + 1;
console.log(`missing: ${missing.length}`, byCat);
writeFileSync(join(here, 'missing.json'), JSON.stringify(missing, null, 1));
