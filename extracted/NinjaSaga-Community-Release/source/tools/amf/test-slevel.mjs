// S-grade missions (SLevelMission.*): energy, ramen, stages in order, rewards, event stones.
//   node test-slevel.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const testStart = serverNow();
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-sl"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->first())); echo $f;`).trim();
const restore = () => php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
  App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();`);
const start = (m) => s.call('SLevelMission.startMission', m, s.hash(m));
const finish = (m, result, items = []) => s.call('SLevelMission.finishMission', m, items, result, s.hash(m + result + items.join(',')));

try {
  php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 82, "xp" => App\Game\Support\Leveling::xpForLevel(82), "gold" => 0])->save();
    App\Models\User::find(${userId})->forceFill(["tokens" => 1000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Game\Support\State::forget(${id}, "slevel.cleared"); App\Game\Support\State::forget(${id}, "event.slevel.energy");
    App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->update(["enabled" => 0]); App\Game\Events\Calendar::forget();`);
  let r = await s.call('SLevelMission.getBattleStatus');
  check(r.status === 1 && r.remain_energy === 75 && r.result.chapter_status === 1 && r.result.mission_status === 0, 'energy 75, chapter 1 at stage 1', JSON.stringify(r));
  check((await start('msn275')).status !== 1, 'stages in order');
  check((await start('msn278')).status !== 1, 'level too low for stage 5');
  check((await s.call('SLevelMission.startMission', 'msn274', s.hash('x'))).status !== 1, 'bad hash refused');
  check((await start('msn274')).status === 1, 'stage 1 started');
  await sleep(8500);
  r = await finish('msn274', 0);
  const add = r.update_inventory?.add_item_id || [];
  check(r.status === 1 && add[1] === 'xp82700' && add[2] === 'gold5000' && r.reward_list.length > 0, 'win: prize, 82,700 xp and 5,000 gold', JSON.stringify(add));
  r = await s.call('SLevelMission.getBattleStatus');
  check(r.remain_energy === 65 && r.result.mission_status === 1 && r.energy_refill_remain > 500, 'stage 1 cleared, 10 energy used', JSON.stringify(r));

  // Lost: energy used, no clear, no prize.
  await start('msn275'); await sleep(1000);
  r = await finish('msn275', 1);
  check(r.status === 1 && !(r.update_inventory.add_item_id || []).length, 'lost: nothing');
  check((await s.call('SLevelMission.getBattleStatus')).result.mission_status === 1, 'stage 2 still to clear');

  // Ramen.
  check((await s.call('SLevelMission.useRamen', 1, s.hash('1'))).status !== 1, 'no ramen in the bag');
  let t0 = tokens();
  r = await s.call('SLevelMission.buyBigRamen', 2, s.hash('2'));
  check(r.status === 1 && tokens() === t0 - 60 && count('item900') === 2, '2 Advanced Ramen for 60 tokens');
  r = await s.call('SLevelMission.useRamen', 1, s.hash('1'));
  check(r.status === 1 && (await s.call('SLevelMission.getBattleStatus')).remain_energy === 75 && count('item900') === 1, 'Advanced Ramen: full energy');
  check((await s.call('SLevelMission.useRamen', 1, s.hash('1'))).status !== 1, 'full energy: ramen kept');

  // Six-Element Gauntlet running: Earth / Chakra Stones too.
  php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->update(["enabled" => 1, "recurrence" => "once",
    "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => now()->addDay()->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
  const st0 = count('item1148') + count('item1150');
  await start('msn275'); await sleep(8500);
  r = await finish('msn275', 0);
  check(r.status === 1 && count('item1148') + count('item1150') >= st0 + 3, 'event running: Earth / Chakra Stones', JSON.stringify(r.update_inventory.add_item_id));
  check((await s.call('SLevelMission.getChapterStatus')).result.mission_status === 2, 'stage 2 cleared');
} finally {
  restore();
  dropTestNews('gauntlet', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();`);
}
done();
