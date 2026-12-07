// Children's Day / Mother's Day daily battles (ChildrensDay2018.*, MothersDay2016.*) and the
// Children's Day packages.
//   node test-dailyboss.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const testStart = serverNow();
const keys = ['offer.childrens_day', 'mothersday2016'];
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-db"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->whereIn("key", ${JSON.stringify(keys).replace('[', '[').replace(']', ']')})->get())); echo $f;`).trim();
const open = (key, yes) => php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "${key}")->update(["enabled" => 1, "recurrence" => "once",
  "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => ${yes ? 'now()->addDay()' : 'now()->subMinute()'}->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
const win = (enemy) => s.call('ItemDAO.getBossReward', s.hash('x'), enemy, 0, ['token', 0], '1', '1', '[]', '');

try {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Models\Character::find(${id})->forceFill(["level" => 30, "xp" => App\Game\Support\Leveling::xpForLevel(30), "gold" => 10000000])->save();
    App\Game\Support\State::forget(${id}, "dailyboss.offer.childrens_day"); App\Game\Support\State::forget(${id}, "dailyboss.mothersday2016");`);
  open('offer.childrens_day', false);
  check((await s.call('ChildrensDay2018.getSpecialBattleStatus')).status !== 1, "Children's Day closed outside the event");
  open('offer.childrens_day', true);

  // Daily battle: once for free accounts.
  let r = await s.call('ChildrensDay2018.getSpecialBattleStatus');
  check(r.status === 1 && r.result.daily_battle_data === true, "today's battle is ready", JSON.stringify(r));
  r = await s.call('ChildrensDay2018.startBattle');
  check(r.status === 1, 'battle started', r.error || '');
  await sleep(4500);
  const g0 = gold();
  const f0 = count('item1009');
  r = await win('enemy532');
  check(r.status === 1 && r.reward.includes('xp_75000') && r.reward.includes('gold_3000') && r.reward_get.includes('item_1009')
    && gold() === g0 + 3000 && count('item1009') === f0 + 1, 'win: 2,500 xp and 100 gold per level, a Sunflower', JSON.stringify(r));
  check((await s.call('ChildrensDay2018.getSpecialBattleStatus')).result.daily_battle_data === false, 'no battle left today');
  check((await s.call('ChildrensDay2018.startBattle')).status !== 1, 'free accounts battle once a day');
  php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => 2, "emblem_expires_at" => now()->addDay()])->save();`);
  check((await s.call('ChildrensDay2018.getSpecialBattleStatus')).result.daily_battle_data === true, 'emblem: a second battle');
  check((await s.call('ChildrensDay2018.startBattle')).status === 1, 'emblem: second battle started');
  check((await s.call('ChildrensDay2018.startBattle')).status !== 1, 'emblem: twice a day');
  php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => 1, "emblem_expires_at" => null])->save();`);

  // Packages.
  let t0 = tokens();
  r = await s.call('ChildrensDay2018.buySkillPackage', 1);
  check(r.status === 1 && count('skill872') === 1 && tokens() === t0 - 299 && r.update_inventory.add_item_id.includes('skill872'), 'Kinjutsu for 299 tokens', r.error || '');
  check((await s.call('ChildrensDay2018.buySkillPackage', 1)).status !== 1, 'Kinjutsu once');
  const g1 = gold();
  r = await s.call('ChildrensDay2018.buyPackage', 1, s.hash('1'));
  check(r.status === 1 && count('wpn1582') === 1 && gold() === g1 - 3000000 && r.update_inventory.gold === g1 - 3000000, 'Pixel Shuriken for 3,000,000 gold', r.error || '');
  check((await s.call('ChildrensDay2018.buyPackage', 2, s.hash('3'))).status !== 1, 'bad hash refused');

  // Material House prizes while the event runs.
  const forge = (await s.call('CharacterDAO.getExtraData', '', '')).result.gj_forge;
  check(forge.pet210 === '1009:10' && forge.wpn1463 === '1009:5', 'Sunflower recipes', JSON.stringify(forge));

  // Mother's Day.
  open('mothersday2016', true);
  r = await s.call('MothersDay2016.getSpecialBattleStatus');
  check(r.status === 1 && r.result.daily_battle_data === true, "Mother's Day battle ready");
  check((await s.call('MothersDay2016.startBattle')).status === 1, "Mother's Day battle started");
  await sleep(4500);
  const c0 = count('item1007');
  r = await win('enemy531');
  check(r.status === 1 && count('item1007') >= c0 + 1 && r.reward.includes('xp_75000'), 'win: Carnations', JSON.stringify(r));
} finally {
  php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; foreach (json_decode(file_get_contents($f), true) as $row) {
    App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); } @unlink($f); App\Game\Events\Calendar::forget();`);
  dropTestNews('offer.childrens_day', testStart);
  dropTestNews('mothersday2016', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();`);
}
done();
