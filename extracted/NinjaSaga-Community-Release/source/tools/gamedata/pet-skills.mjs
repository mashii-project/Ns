// Reads every pet SWF and writes the level each pet skill needs:
//   server/storage/app/gamedata/pet_skills.json  { "<pet data id>": [lv0, lv1, ...] }
// The levels live only in the pet SWFs (skillData.push({... "level": N ...})).
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync, existsSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const pets = join(root, 'client', 'build', 'cdn', 'swf', '3.3.00810', 'swf', 'pets');
const out = join(root, 'server', 'storage', 'app', 'gamedata', 'pet_skills.json');
const FFDEC = process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe';

const result = existsSync(out) ? JSON.parse(readFileSync(out, 'utf8')) : {};
for (const f of readdirSync(pets).filter((f) => f.endsWith('.swf'))) {
  const dir = mkdtempSync(join(tmpdir(), 'gj-pet-'));
  try {
    spawnSync(FFDEC, ['-export', 'script', dir, join(pets, f)], { encoding: 'utf8' });
    const scripts = join(dir, 'scripts');
    if (!existsSync(scripts)) continue;
    for (const s of readdirSync(scripts).filter((s) => s.endsWith('.as'))) {
      const src = readFileSync(join(scripts, s), 'utf8');
      const id = /this\.petDataId = (\d+);/.exec(src);
      if (!id) continue;
      const levels = [...src.matchAll(/skillData\.push\(\{[^}]*?"level":(\d+)/gs)].map((m) => Number(m[1]));
      if (levels.length) result[id[1]] = levels;
    }
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}
writeFileSync(out, JSON.stringify(result));
console.log(`pet skill tables: ${Object.keys(result).length}`);
