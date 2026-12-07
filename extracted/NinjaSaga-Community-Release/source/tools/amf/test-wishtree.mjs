// Wishing Tree (WishingTree.claimWishingTreeReward), Ninja Association token exchange
// (CharacterDAO.convertCrystal) and Genzu's Chronicles chapters (GenzusEvent.getStoryStatus).
//   node test-wishtree.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const extra = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result;
const testStart = serverNow();
const keys = ['wishing_tree', 'genzu_chronicles'];
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-wt"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->whereIn("key", ${JSON.stringify(keys)})->get())); echo $f;`).trim();
const open = (key, yes, startHoursAgo = 1, endHours = 24) => php(String.raw`$q = App\Game\Support\GameDb::table("game_events")->where("key", "${key}");
  $row = ["enabled" => 1, "recurrence" => "once", "starts_at" => now()->subHours(${startHoursAgo})->toDateTimeString(), "ends_at" => ${yes ? `now()->addHours(${endHours})` : 'now()->subMinute()'}->toDateTimeString()];
  if ($q->exists()) { $q->update($row); } else { App\Game\Support\GameDb::table("game_events")->insert($row + ["key" => "${key}", "name" => "${key}", "rule" => "{}", "params" => "{}", "created_at" => now(), "updated_at" => now()]); }
  App\Game\Events\Calendar::forget();`);

try {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 1000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Models\Character::find(${id})->forceFill(["level" => 20, "xp" => App\Game\Support\Leveling::xpForLevel(20), "gold" => 0])->save();
    App\Game\Support\GameDb::table("user_states")->where(["user_id" => ${userId}, "key" => "wishing_tree"])->delete();`);

  // --- Wishing Tree ----------------------------------------------------------------------------
  open('wishing_tree', false);
  check((await extra()).wishing_tree_time === 0, 'no wishes while the tree is not out');
  check((await s.call('WishingTree.claimWishingTreeReward')).status !== 1, 'closed outside the event');
  open('wishing_tree', true);
  check((await extra()).wishing_tree_time === 1, 'free accounts: one wish a day');
  let r = await s.call('WishingTree.claimWishingTreeReward');
  check(r.status === 1 && r.update_inventory?.add_item_id?.length === 1, 'a wish gives one prize', JSON.stringify(r.update_inventory?.add_item_id));
  check((await s.call('WishingTree.claimWishingTreeReward')).status !== 1, 'once a day');
  php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => 2, "emblem_expires_at" => now()->addDay()])->save();`);
  check((await extra()).wishing_tree_time === 1, 'emblem: a second wish');
  check((await s.call('WishingTree.claimWishingTreeReward')).status === 1, 'emblem: second wish');
  check((await extra()).wishing_tree_time === 0, 'no wishes left');
  const prizes = JSON.parse(php(String.raw`$m = new ReflectionMethod(App\Game\Services\WishingTreeService::class, "roll"); $c = App\Models\Character::find(${id});
    $n = []; for ($i = 0; $i < 3000; $i++) { $p = $m->invoke(null, $c, App\Game\Events\EventSeeder::play("wishing_tree")["prizes"]); $n[$p] = ($n[$p] ?? 0) + 1; } echo json_encode($n);`));
  check((prizes.gold_8000 ?? 0) > (prizes.token_5 ?? 0) && (prizes.wpn1215 ?? 0) < 20 && Object.keys(prizes).every((p) => !p.includes('L*')), 'prizes by weight, gold scales with level', JSON.stringify(prizes));
  const tp0 = Number(php(String.raw`echo App\Models\Character::find(${id})->bloodline;`));
  php(String.raw`App\Game\Support\Rewards::grant(App\Models\Character::find(${id}), ["tp_5"], "test");`);
  check(Number(php(String.raw`echo App\Models\Character::find(${id})->bloodline;`)) === tp0 + 5, 'TP prizes add talent points');

  // --- Ninja Association: 20 gold a token ---------------------------------------------------
  const t0 = tokens();
  const g0 = gold();
  r = await s.call('CharacterDAO.convertCrystal', 50, s.hash('50'), 1);
  check(r.status === 1 && tokens() === t0 - 50 && gold() === g0 + 1000, '50 tokens -> 1,000 gold', r.error || '');
  check((await s.call('CharacterDAO.convertCrystal', 50, s.hash('51'), 1)).status !== 1, 'bad hash refused');
  check((await s.call('CharacterDAO.convertCrystal', 999999, s.hash('999999'), 1)).status !== 1, 'not more than you have');

  // --- Genzu's Chronicles: a chapter a quarter of the run -----------------------------------
  open('genzu_chronicles', true, 24 * 30, 24 * 26);   // 30 of 56 days: chapter 3
  r = await s.call('GenzusEvent.getStoryStatus');
  check(r.status === 1 && r.story_status === 3 && r.reward_status === 0, 'chapter 3 after 30 of 56 days', JSON.stringify(r));
} finally {
  php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $rows = json_decode(file_get_contents($f), true); $keep = array_column($rows, "key");
    foreach ($rows as $row) { App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); }
    App\Game\Support\GameDb::table("game_events")->whereIn("key", ${JSON.stringify(keys)})->whereNotIn("key", $keep)->delete(); @unlink($f); App\Game\Events\Calendar::forget();`);
  dropTestNews('wishing_tree', testStart);
  dropTestNews('genzu_chronicles', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();`);
}
done();
