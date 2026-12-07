// Which Ninja Sage items does the 3.3 game not have yet? Compares the Ninja Sage item list
// (library.json of the old Ninja Sage server) with our 3.3 game data by category and name,
// then by the art file (same swf = same picture in both games).
//   node tools/ninjasage/diff-items.mjs  ->  tools/ninjasage/out/new-items.json + a summary
import { existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const NS_DATA = process.env.NS_DATA || 'C:/Genjutsu/sources/ninja-sage/game_data/56';
const NS_ITEMS = process.env.NS_ITEMS || 'C:/Genjutsu/sources/ninja-sage/client/items';
const OURS = join(root, 'server', 'storage', 'app', 'gamedata');
const OUR_ITEMS = join(root, 'client', 'build', 'cdn', 'swf', '3.3.00810', 'swf', 'items');
const out = join(here, 'out');
mkdirSync(out, { recursive: true });

const read = (f) => JSON.parse(readFileSync(f, 'utf8'));
const list = (j) => (Array.isArray(j) ? j : Object.values(j));
const norm = (s) => String(s || '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();

// our 3.3 data, by Ninja Sage category
const ours = {
  wpn: list(read(join(OURS, 'weapons.json'))),
  back: list(read(join(OURS, 'back_items.json'))),
  accessory: list(read(join(OURS, 'accessories.json'))),
  set: [...list(read(join(OURS, 'body_sets_boy.json'))), ...list(read(join(OURS, 'body_sets_girl.json')))],
  hair: list(read(join(OURS, 'hairs.json'))),
  item: list(read(join(OURS, 'items.json'))),
};
const ourNames = Object.fromEntries(Object.entries(ours).map(([k, a]) => [k, new Set(a.map((x) => norm(x.name)))]));

// art fingerprints of our item SWFs (same file = same item)
const hashes = new Set();
const hashOf = (f) => createHash('sha1').update(readFileSync(f)).digest('hex');
const ourFiles = { wpn: 'wpn', back: 'back', accessory: 'acsy', set: 'set', hair: 'hair' };
for (const [cat, prefix] of Object.entries(ourFiles)) {
  for (const x of ours[cat]) {
    const sw = String(x.swfName || '');
    for (const f of [sw + '.swf', `${prefix}_${sw}.swf`, `${sw}_0.swf`, `${prefix}_${sw}_0.swf`]) {
      const p = join(OUR_ITEMS, f);
      if (existsSync(p)) { hashes.add(hashOf(p)); break; }
    }
  }
}

const ns = list(read(join(NS_DATA, 'library.json')));
const nsFile = (x) => {
  const id = String(x.id);
  for (const f of [id + '.swf', id + '_0.swf']) {
    const p = join(NS_ITEMS, f);
    if (existsSync(p)) return p;
  }
  return null;
};

const result = { new: {}, sameName: {}, sameArt: {}, noArt: {} };
for (const x of ns) {
  const cat = x.type === 'essential' ? 'item' : x.type;
  if (!ourNames[cat]) continue;
  const bucket = (k) => ((result[k][cat] ??= []).push({ id: x.id, name: x.name }), true);
  if (ourNames[cat].has(norm(x.name))) { bucket('sameName'); continue; }
  const f = cat === 'item' ? null : nsFile(x);
  if (cat !== 'item' && !f) { bucket('noArt'); continue; }
  if (f && hashes.has(hashOf(f))) { bucket('sameArt'); continue; }
  bucket('new');
  const full = result.new[cat][result.new[cat].length - 1];
  Object.assign(full, x, f ? { file: f.split(/[\\/]/).pop(), bytes: statSync(f).size } : {});
}
writeFileSync(join(out, 'new-items.json'), JSON.stringify(result.new, null, 1));
const count = (k) => Object.fromEntries(Object.entries(result[k]).map(([c, a]) => [c, a.length]));
console.log('Ninja Sage items:', ns.length);
console.log('already in 3.3 (same name):', JSON.stringify(count('sameName')));
console.log('already in 3.3 (same art):', JSON.stringify(count('sameArt')));
console.log('no art file in the Ninja Sage client:', JSON.stringify(count('noArt')));
console.log('NEW for 3.3:', JSON.stringify(count('new')));
