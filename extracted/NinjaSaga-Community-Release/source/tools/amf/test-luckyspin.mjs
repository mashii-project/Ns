// Daily Lucky Spin (RouletteService.luckySpin, extraData lucky_spin_*).
//   node test-luckyspin.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const extra = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result;
const setState = (daysAgo, day, used) => php(String.raw`App\Game\Support\State::userPut(${userId}, "lucky_spin",
  ["date" => now(config("genjutsu.game_timezone"))->subDays(${daysAgo})->toDateString(), "day" => ${day}, "used" => ${used}]);`);
const mult = [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 6];
const slots = ['token_5', 'itemrock', 'token_100', 'gold_500', 'token_7', 'gold_2000', 'token_1', 'gold_10000', 'token_3', 'gold_5000'];

try {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 100, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Models\Character::find(${id})->forceFill(["gold" => 0])->save();
    App\Game\Support\GameDb::table("user_states")->where(["user_id" => ${userId}, "key" => "lucky_spin"])->delete();`);

  let x = await extra();
  check(x.lucky_spin_show_wheel === 1 && x.lucky_spin_remaining_spin === 1 && x.lucky_spin_consecutive_day === 1
    && JSON.stringify(x.lucky_spin_multiplier) === JSON.stringify(mult), 'first day: one free spin', JSON.stringify(Object.fromEntries(Object.entries(x).filter(([k]) => k.startsWith('lucky')))));

  // Yesterday was day 4: today is day 5 (x2).
  setState(1, 4, 1);
  x = await extra();
  check(x.lucky_spin_consecutive_day === 5 && x.lucky_spin_remaining_spin === 1, 'consecutive login: day 5, spins renewed');
  const t0 = tokens();
  const g0 = gold();
  let r = await s.call('RouletteService.luckySpin');
  const [type, amount] = String(r.reward?.[0]).split('_');
  check(r.status === 1 && r.remaining_spin === 0 && r.update_inventory?.total_token === t0, 'spun once', JSON.stringify(r));
  if (type === 'item') {
    check(['1144', '1145', '1146', '1147', '1148', '1150'].includes(amount), 'Gauntlet stone');
  } else {
    check(slots.includes(`${type}_${Number(amount) / 2}`), 'prize on the wheel, doubled on day 5', r.reward[0]);
    check(type === 'token' ? tokens() === t0 + Number(amount) : gold() === g0 + Number(amount), 'prize given');
  }
  check((await s.call('RouletteService.luckySpin')).status !== 1, 'free accounts spin once a day');

  // Missed a day: the bonus starts again; emblem holders spin twice.
  setState(2, 9, 1);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => 2, "emblem_expires_at" => now()->addDay()])->save();`);
  x = await extra();
  check(x.lucky_spin_consecutive_day === 1 && x.lucky_spin_remaining_spin === 2, 'missed a day: day 1; emblem: 2 spins');
  check((await s.call('RouletteService.luckySpin')).remaining_spin === 1, 'emblem: one more');
  check((await s.call('RouletteService.luckySpin')).remaining_spin === 0, 'emblem: second spin');
  check((await s.call('RouletteService.luckySpin')).status !== 1, 'emblem: twice a day');
  check((await extra()).lucky_spin_remaining_spin === 0, 'no spins left today');

  // Day 15+ keeps the x6 bonus; the wheel stays a fair table (no stones outside the Gauntlet event).
  setState(1, 30, 0);
  x = await extra();
  check(x.lucky_spin_consecutive_day === 31, 'day 31');
  const counts = JSON.parse(php(String.raw`$m = new ReflectionMethod(App\Game\Services\LuckySpinService::class, "roll");
    $n = []; for ($i = 0; $i < 4000; $i++) { $p = $m->invoke(null, config("game.lucky_spin")); $n[$p] = ($n[$p] ?? 0) + 1; } echo json_encode($n);`));
  // (stones are on the wheel only while the Six-Element Gauntlet runs)
  const gauntlet = php(String.raw`echo App\Game\Events\Calendar::active(App\Game\Events\Gauntlet::EVENT) ? "y" : "n";`).trim() === 'y';
  check(Object.keys(counts).every((k) => slots.includes(k)) && ((counts.itemrock ?? 0) > 0) === gauntlet, 'rolls only wheel slots', JSON.stringify(counts));
  check((counts.gold_500 ?? 0) > (counts.token_5 ?? 0) && (counts.token_100 ?? 0) < 20, 'jackpot is rare', JSON.stringify(counts));
} finally {
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Game\Support\GameDb::table("user_states")->where(["user_id" => ${userId}, "key" => "lucky_spin"])->delete();`);
}
done();
