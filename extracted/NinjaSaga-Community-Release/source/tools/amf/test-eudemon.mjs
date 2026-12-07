// Eudemon Garden (EudemonGarden.*): rooms, daily battles, token refill, rewards and event stones.
//   node test-eudemon.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const testStart = serverNow();
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-eud"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->first())); echo $f;`).trim();
const restore = () => php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
  App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();`);

try {
  php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 30, "xp" => App\Game\Support\Leveling::xpForLevel(30), "gold" => 0])->save();
    App\Models\User::find(${userId})->forceFill(["tokens" => 1000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Game\Support\State::forget(${id}, "eudemon.used");
    App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->update(["enabled" => 0]); App\Game\Events\Calendar::forget();`);
  let r = await s.call('EudemonGarden.getHuntingStatus');
  const room0 = r.result.room[0];
  check(r.status === 1 && r.result.room.length >= 10 && room0.boss[0] === 'enemy89' && room0.time === 1 && room0.rewards[0].startsWith('item_'), 'rooms listed (free account: 1 battle)', JSON.stringify(room0));

  const start = (room) => s.call('EudemonGarden.startHunting', room, '', s.hash(room + r.result.room[room].boss.join(',')), '', r.result.room[room].boss.join(','));
  const finish = (room, result) => s.call('EudemonGarden.finishHunting', room, [], result, s.hash(String(room) + result), '1', 'x', '[]', '');
  check((await s.call('EudemonGarden.startHunting', 0, '', s.hash('0enemy91'), '', 'enemy91')).status !== 1, 'only the room boss');
  check((await start(14)).status !== 1, 'level too low for the last room');
  check((await start(0)).status === 1, 'battle started');
  await sleep(4500);
  r = await finish(0, 0);
  const goldNow = Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
  // The boss's own materials; a magatama, a Justice Badge or a running event's piece may come on top.
  const mats = JSON.parse(php(String.raw`$e = App\Game\Support\GameData::get("enemies");
    echo json_encode(array_map(fn ($x) => "item_" . $x, array_values(array_filter(explode(",", (string) ($e["enemy89"]["material"] ?? ""))))));`));
  check(r.status === 1 && r.reward.some((x) => x.startsWith('gold_')) && goldNow > 0 && r.reward_get.filter((x) => mats.includes(x)).length === 2
    && r.reward_get.every((x) => x.startsWith('item_')), 'win: gold, xp and 2 materials', JSON.stringify(r));
  r = await s.call('EudemonGarden.getHuntingStatus');
  check(r.result.room[0].time === 0 && r.result.room[1].time === 1, 'battle used for that room only');
  check((await start(0)).status !== 1, 'no battles left today');

  const t0 = tokens();
  r = await s.call('EudemonGarden.buyHuntingTime', 0, s.hash('0'));
  check(r.status === 1 && r.get_times === 1 && tokens() === t0 - 30, 'battles back for 30 tokens', r.error || '');
  check((await s.call('EudemonGarden.buyHuntingTime', 1, s.hash('1'))).status !== 1, 'nothing to refill');

  // Lose: nothing.
  r = await s.call('EudemonGarden.getHuntingStatus');
  await start(0); await sleep(4500);
  r = await finish(0, 1);
  check(r.status === 1 && r.reward.length === 0, 'lost: no reward');

  // Six-Element Gauntlet running: Water Stones too.
  php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->update(["enabled" => 1, "recurrence" => "once",
    "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => now()->addDay()->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
  r = await s.call('EudemonGarden.getHuntingStatus');
  const water0 = count('item1146');
  await start(1); await sleep(4500);
  r = await finish(1, 0);
  check(r.status === 1 && count('item1146') >= water0 + 3 && r.reward_get.filter((x) => x === 'item_1146').length >= 3, 'event running: Water Stones from the garden', JSON.stringify(r.reward_get));
} finally {
  restore();
  dropTestNews('gauntlet', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();`);
}
done();
