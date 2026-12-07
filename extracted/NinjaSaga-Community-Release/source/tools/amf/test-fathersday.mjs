// Odin's Trial (FathersDay2015.*): free keys, key battles, Holy Light, Event Shop, Little Sleipnir.
//   node test-fathersday.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const has = (item) => count(item) > 0;
const testStart = serverNow();
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-fd"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "fathersday2015")->first())); echo $f;`).trim();
const open = (yes) => php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "fathersday2015")->update(["enabled" => 1, "recurrence" => "once",
  "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => ${yes ? 'now()->addDay()' : 'now()->subMinute()'}->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
const buy = (method, n, hash) => s.call(`FathersDay2015.${method}`, n, hash ?? s.hash(String(n)));
const win = () => s.call('ItemDAO.getBossReward', s.hash('x'), 'enemy401,enemy402,enemy400', 0, ['token', 0], '1', '1', '[]', '');

try {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 20000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Models\Character::find(${id})->forceFill(["level" => 60, "xp" => App\Game\Support\Leveling::xpForLevel(60), "gold" => 6000000])->save();
    App\Game\Support\State::forget(${id}, "fathersday2015.free_keys");`);
  open(false);
  check((await s.call('FathersDay2015.getBattleStatus')).status !== 1, 'closed outside the event');
  open(true);

  // Free keys once a day.
  let r = await s.call('FathersDay2015.getBattleStatus');
  check(r.status === 1 && r.result.is_free === 0 && r.update_inventory?.add_item_id?.includes('item877_2') && count('item877') === 2, "today's 2 free Shrine Keys", JSON.stringify(r));
  r = await s.call('FathersDay2015.getBattleStatus');
  check(r.status === 1 && !r.update_inventory && count('item877') === 2, 'free keys once a day');

  // Keys for tokens.
  let t0 = tokens();
  r = await buy('buyShrineKey', 3);
  check(r.status === 1 && count('item877') === 5 && tokens() === t0 - 30 && r.update_inventory.total_token === t0 - 30, '3 keys for 30 tokens', r.error || '');
  check((await buy('buyShrineKey', 11)).status !== 1, 'up to 10 keys at once');
  check((await buy('buyShrineKey', 2, s.hash('3'))).status !== 1, 'bad hash refused');

  // Key battle: one key, the win through ItemDAO.getBossReward.
  r = await s.call('FathersDay2015.startBattle');
  check(r.status === 1 && count('item877') === 4, 'a battle takes a key', r.error || '');
  await sleep(4500);
  const g0 = gold();
  const f0 = count('item879');
  r = await win();
  check(r.status === 1 && r.reward.includes('xp_10650') && r.reward.includes('gold_8400') && r.reward_get.includes('item_879')
    && gold() === g0 + 8400 && count('item879') >= f0 + 2, 'win: xp, gold, Gungnir Fragments', JSON.stringify(r));
  r = await win();
  check(r.status === 1 && r.reward.length === 0, 'no reward without a battle');
  php(String.raw`[$k, $n] = App\Game\Support\Inventory::parse("item877"); App\Models\Character::find(${id})->inventory()->remove($k, $n, 4);`);
  check((await s.call('FathersDay2015.startBattle')).status !== 1, 'no key, no battle');

  // Holy Light for tokens, up to 25 held.
  t0 = tokens();
  check((await buy('buyMotherMaterial', 26)).status !== 1, 'Holy Light: 25 at most');
  r = await buy('buyMotherMaterial', 25);
  check(r.status === 1 && count('item878') === 25 && tokens() === t0 - 2500, '25 Holy Light for 2,500 tokens', r.error || '');
  check((await buy('buyMotherMaterial', 1)).status !== 1, 'Holy Light: full');

  // Ultimate Reward.
  check((await s.call('FathersDay2015.claimSecretReward')).status !== 1, 'Little Sleipnir needs 25 Holy Thunder');
  php(String.raw`[$k, $n] = App\Game\Support\Inventory::parse("item880"); App\Models\Character::find(${id})->inventory()->add($k, $n, 25);`);
  const thunder0 = count('item880');
  r = await s.call('FathersDay2015.claimSecretReward');
  const sleipnir = Number(php(String.raw`echo App\Models\CharacterPet::where("character_id", ${id})->where("pet_id", 145)->count();`));
  check(r.status === 1 && sleipnir === 1 && count('item878') === 0 && count('item880') === thunder0 - 25
    && JSON.stringify(r.update_inventory.remove_item_id) === '["item878_25","item880_25"]', 'Little Sleipnir claimed', r.error || JSON.stringify(r.update_inventory));

  // Event Shop.
  t0 = tokens();
  r = await s.call('FathersDay2015.claimPackage', 1);
  check(r.status === 1 && has('skill568') && tokens() === t0 - 1999, 'Divine Wrath for 1,999 tokens', r.error || '');
  check((await s.call('FathersDay2015.claimPackage', 1)).status !== 1, 'owned once');
  const g1 = gold();
  r = await s.call('FathersDay2015.claimPackage', 2);
  check(r.status === 1 && has('skill569') && gold() === g1 - 5000000, 'Thunder Fall for 5,000,000 gold', r.error || '');
  php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => 2, "emblem_expires_at" => now()->addDay()])->save();`);
  check((await s.call('FathersDay2015.getBattleStatus')).result.is_free === 1, "Odin's Armor free for emblem users");
  t0 = tokens();
  r = await s.call('FathersDay2015.claimPackage', 3);
  check(r.status === 1 && (has('set1938') || has('set1939')) && tokens() === t0, "Odin's Armor free with the emblem", r.error || '');

  // Material Market recipes while the event runs.
  const forge = (await s.call('CharacterDAO.getExtraData', '', '')).result.gj_forge;
  check(forge.wpn1162 === '879:60' && forge.back431 === '879:30', 'Material Market recipes', JSON.stringify(forge));
} finally {
  php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
    App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();`);
  dropTestNews('fathersday2015', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Models\CharacterPet::where("character_id", ${id})->delete();`);
}
done();
