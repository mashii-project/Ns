// Two accounts only the browser tests use (the AMF tests reset the usual test player,
// which would log a running browser session out). Each gets one character made the
// normal way (CharacterDAO.createCharacter); passwords live in devenv/secrets.
//   node accounts.mjs [level]          default level 10 (Live PvP opens there)
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { randomBytes } from 'node:crypto';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { php, call } from '../amf/lib.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const level = Number(process.argv[2] || 10);
export const PLAYERS = [
  { user: 'e2e_red', file: 'e2e-red.txt', name: 'E2ERed' },
  { user: 'e2e_blue', file: 'e2e-blue.txt', name: 'E2EBlue' },
];

export function account(p) {
  const f = join(here, '..', '..', 'devenv', 'secrets', p.file);
  if (!existsSync(f)) {
    writeFileSync(f, `Browser test player (tools/e2e)\nusername: ${p.user}\npassword: ${randomBytes(12).toString('base64url')}\n`);
  }
  const s = readFileSync(f, 'utf8');
  return { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1], file: f };
}

async function ensure(p) {
  const a = account(p);
  php(String.raw`preg_match("/password: (\S+)/", file_get_contents(${JSON.stringify(a.file)}), $m);
    $u = App\Models\User::firstOrNew(["username" => "${a.user}"]);
    if (!$u->exists) { $u->forceFill(["name" => "${p.name}", "email" => "${a.user}@genjutsu.test", "email_verified_at" => now()]); }
    $u->forceFill(["password" => Illuminate\Support\Facades\Hash::make($m[1])])->save();`);
  const login = await call('SystemService.login', [a.user, a.pass, 'test']);
  if (login.status !== 1) throw new Error(`${a.user}: login failed ${login.error}`);
  const key = login.result[3];
  const list = await call('CharacterDAO.getCharactersList', [key]);
  let id = list.result?.[0]?.[0];
  if (!id) id = (await call('CharacterDAO.createCharacter', [key, p.name, 0, 0, 0, '01_0', '01_0'])).character_id;
  if (!id) throw new Error(`${a.user}: no character`);
  php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => ${level}, "xp" => App\Game\Support\Leveling::xpForLevel(${level})])->save();`);
  return Number(id);
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const ids = [];
  for (const p of PLAYERS) ids.push(await ensure(p));
  php(String.raw`foreach ([[${ids[0]}, ${ids[1]}], [${ids[1]}, ${ids[0]}]] as [$a, $b]) App\Models\CharacterFriend::firstOrCreate(["character_id" => $a, "friend_id" => $b]);`);
  console.log(`ready: ${PLAYERS.map((p, i) => `${p.name}#${ids[i]}`).join(', ')} at level ${level}`);
}
