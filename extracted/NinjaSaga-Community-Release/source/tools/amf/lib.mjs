// Shared helpers for AMF test scripts: a logged-in game session as the test player.
import { createHash, randomBytes } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';
import { encodeRequest, decodeResponse } from './call.mjs';

export const PHP = process.env.PHP || 'C:/laragon/bin/php/php-8.6.0-Win32-vs18-x64/php.exe';
export const SERVER = join(dirname(fileURLToPath(import.meta.url)), '..', '..', 'server');

/** Run PHP inside the booted Laravel app (test setup only). */
export function php(code) {
  const boot = String.raw`require "vendor/autoload.php"; $app = require "bootstrap/app.php";
    $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); `;
  return execFileSync(PHP, ['-r', boot + code], { cwd: SERVER, encoding: 'utf8' });
}

const here = dirname(fileURLToPath(import.meta.url));
export const SALT = 'Vmn34aAciYK00Hen26nT01';
export const URL_ = process.env.GJ_AMF || 'http://127.0.0.1:8080/amf/';

/** The account the automated suites play on. It is their own: a `fresh` session deletes its
 *  characters, so it must never be the account people test with by hand (test-player.txt; a
 *  run on it once deleted the Lv82 test ninja). Created on first use, password in secrets. */
export function testAccount() {
  const file = join(here, '..', '..', 'devenv', 'secrets', 'amf-player.txt');
  if (!existsSync(file)) {
    const pass = randomBytes(18).toString('base64url');
    php(String.raw`$u = App\Models\User::firstOrNew(["username" => "amf_tester"]);
      $u->fill(["name" => "AMF Tester", "email" => "amf_tester@genjutsu.test", "password" => "${pass}"]);
      $u->forceFill(["email_verified_at" => now(), "tokens" => 5000])->save();`);
    writeFileSync(file, `username: amf_tester\npassword: ${pass}\n`);
  }
  const s = readFileSync(file, 'utf8');
  return { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
}

/** The suites finish battles at once and send wrong checksums on purpose, so the anti-cheat would
 *  ban their account in the middle of a run. It is off while a suite runs and back on its exit. */
let antiCheatPaused = false;
export function pauseAntiCheat() {
  if (antiCheatPaused) return;
  antiCheatPaused = true;
  const before = php(String.raw`echo json_encode(App\Support\Settings::has("anticheat.enabled") ? App\Support\Settings::get("anticheat.enabled") : null);`).trim();
  php(String.raw`App\Support\Settings::save(["anticheat.enabled" => false]);`);
  process.on('exit', () => {
    php(String.raw`App\Support\Settings::save(["anticheat.enabled" => ${before === 'null' ? 'null' : before}]);`);
  });
}

export async function call(target, args) {
  const res = await fetch(URL_, { method: 'POST', headers: { 'Content-Type': 'application/x-amf' }, body: encodeRequest(target, args) });
  return decodeResponse(Buffer.from(await res.arrayBuffer())).bodies[0].data;
}

/** Login + pick (or create) the first character. Returns { key, hash(), call(target, ...args) }.
 *  fresh: delete the test account's characters first, so every run starts the same. */
export async function session({ fresh = false } = {}) {
  pauseAntiCheat();
  const { user, pass } = testAccount();
  if (fresh) {
    php(String.raw`$u = App\Models\User::where("username", "${user}")->first();
      App\Models\Character::withTrashed()->where("user_id", $u->id)->get()->each->forceDelete();
      $u->forceFill(["tokens" => 5000])->save();`);
  }
  const login = await call('SystemService.login', [user, pass, 'test']);
  if (login.status !== 1) throw new Error('login failed: ' + login.error);
  const key = login.result[3];
  let list = await call('CharacterDAO.getCharactersList', [key]);
  let id = list.result?.[0]?.[0];
  if (!id) id = (await call('CharacterDAO.createCharacter', [key, 'Tester' + Math.floor(Math.random() * 1e4), 0, 0, 0, '01_0', '01_0'])).character_id;
  const char = (await call('CharacterDAO.getCharacterById', [key, id])).result;
  await call('SystemData.get', [key, false]);
  const extra = (await call('CharacterDAO.getExtraData', [key, '', ''])).result;
  return {
    key, char, extra, charId: id,
    hash: (s) => createHash('sha1').update(s + SALT + key, 'latin1').digest('hex').substr(parseInt(key[1], 16), 12),
    call: (target, ...args) => call(target, [key, ...args]),
    reload: async () => (await call('CharacterDAO.getCharacterById', [key, id])).result,
  };
}

/** A second (non-login) test character made a friend of `charId`; returns its id. */
export function ensureFriend(charId, level = 10) {
  return Number(php(String.raw`$u = App\Models\User::where("username", "tester_friend")->first();
    if (!$u) { $u = new App\Models\User(["name" => "Friend", "username" => "tester_friend", "email" => "friend@genjutsu.test", "password" => Illuminate\Support\Str::password(24)]);
      $u->forceFill(["email_verified_at" => now()])->save(); }
    $f = App\Models\Character::where("user_id", $u->id)->first();
    if (!$f) { $f = new App\Models\Character(); $f->forceFill(["user_id" => $u->id, "name" => "TestFriend", "gender" => 0, "rank" => 1, "hair" => "01_0", "face" => "01_0",
      "equipped_weapon" => 1, "equipped_body_set" => 1, "equipped_skills" => "", "inv_slots" => []])->save(); }
    $f->forceFill(["level" => ${level}, "xp" => App\Game\Support\Leveling::xpForLevel(${level})])->save();
    foreach ([[${charId}, $f->id], [$f->id, ${charId}]] as [$a, $b]) App\Models\CharacterFriend::firstOrCreate(["character_id" => $a, "friend_id" => $b]);
    echo $f->id;`).trim());
}

let failures = 0;
export function check(ok, what, detail = '') {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}${detail ? '  ' + detail : ''}`);
  if (!ok) failures++;
}
export function done() {
  console.log(failures ? `\n${failures} check(s) failed` : '\nall checks passed');
  process.exit(failures ? 1 : 0);
}

/** Every entry of the game's Event Menu (Ninja Sage's "Events" sign, GjUi.events): seasonal
 *  events, main events and features in one list. A game panel the calendar runs is an entry with
 *  side: {panel, popup, cls, pay, ends}. */
export async function eventMenu(s) {
  const r = await s.call('GjUi.events');
  return Object.values(r.events || {}).flat();
}

/** A game session for any character (its account need not have a password): { key, hash(), call() }. */
export function sessionFor(characterId) {
  pauseAntiCheat();
  const key = php(String.raw`$f = App\Models\Character::find(${characterId}); $u = App\Models\User::find($f->user_id);
    $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();
  return {
    key, charId: characterId,
    hash: (s) => createHash('sha1').update(s + SALT + key, 'latin1').digest('hex').substr(parseInt(key[1], 16), 12),
    call: (target, ...args) => call(target, [key, ...args]),
  };
}

/** A throwaway test character on its own account (created once, reused). */
export function extraCharacter(username, name, level = 10) {
  return Number(php(String.raw`$u = App\Models\User::where("username", "${username}")->first();
    if (!$u) { $u = new App\Models\User(["name" => "${name}", "username" => "${username}", "email" => "${username}@genjutsu.test", "password" => Illuminate\Support\Str::password(24)]);
      $u->forceFill(["email_verified_at" => now()])->save(); }
    $f = App\Models\Character::where("user_id", $u->id)->first();
    if (!$f) { $f = new App\Models\Character(); $f->forceFill(["user_id" => $u->id, "name" => "${name}", "gender" => 0, "rank" => 2, "hair" => "01_0", "face" => "01_0",
      "equipped_weapon" => 1, "equipped_body_set" => 1, "equipped_skills" => "", "inv_slots" => []])->save(); }
    $f->forceFill(["level" => ${level}, "xp" => App\Game\Support\Leveling::xpForLevel(${level})])->save();
    echo $f->id;`).trim());
}

/** Server time now, for dropTestNews. */
export function serverNow() {
  return php(String.raw`echo now()->toDateTimeString();`).trim();
}

/** News the scheduler may have published for an event a test opened (source key classic:event:<key>:...) — removed again. */
export function dropTestNews(keyLike, since) {
  php(String.raw`App\Models\NewsPost::where("source_key", "like", "classic:event:${keyLike}:%")->where("created_at", ">=", "${since}")->delete();`);
}
