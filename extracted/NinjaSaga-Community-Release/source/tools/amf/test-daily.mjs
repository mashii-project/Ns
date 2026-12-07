// Daily Login line (GiftService.confirmDailyItemReward) and the level 20- Daily Scratch (RouletteService.scratchCard).
//   node test-daily.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const extra = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result;
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 100, "account_type" => 1, "emblem_expires_at" => null])->save();
  App\Models\Character::find(${id})->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "gold" => 0])->save();
  App\Game\Support\State::forget(${id}, "daily_login"); App\Game\Support\State::forget(${id}, "scratch");`);

// --- Daily Login line ------------------------------------------------------------------------
let r = (await extra()).DailyReward;
check(r.allow_to_claim === true && r.claimed_times === 0 && r.items.length === 5 && r.items[0].item_type === 'GOLD', 'day 1 ready', JSON.stringify(r));
r = await s.call('GiftService.confirmDailyItemReward');
check(r.status === 1 && gold() === 20000, 'day 1: 20,000 gold');
check((await s.call('GiftService.confirmDailyItemReward')).status !== 1, 'once a day');
r = (await extra()).DailyReward;
check(r.allow_to_claim === false && r.claimed_times === 1, 'claimed today');
const setLast = (days, streak) => php(String.raw`App\Game\Support\State::put(${id}, "daily_login", ["last" => now(config("genjutsu.game_timezone"))->subDays(${days})->toDateString(), "streak" => ${streak}]);`);
setLast(1, 4);
r = (await extra()).DailyReward;
check(r.allow_to_claim && r.claimed_times === 4, 'next day: day 5 of the line');
const t0 = tokens();
r = await s.call('GiftService.confirmDailyItemReward');
check(r.status === 1 && tokens() === t0 + 10, 'day 5: 10 tokens');
setLast(1, 5);
check((await extra()).DailyReward.claimed_times === 0, 'line complete: starts again');
setLast(3, 3);
check((await extra()).DailyReward.claimed_times === 0, 'missed a day: starts again');

// --- Daily Scratch of new ninjas (level 20 and below) --------------------------------------------
check((await extra()).free_roulette_times === 3, '3 free cards a day');
r = await s.call('RouletteService.scratchCard', 'free', 1, s.hash('free'));
check(r.status === 1 && r.signature === s.hash(r.reward_type + r.reward_amount), 'free card scratched', JSON.stringify(r));
check((await extra()).free_roulette_times === 2, '2 free cards left');
check((await s.call('RouletteService.scratchCard', 'free', 1, s.hash('token'))).status !== 1, 'bad hash refused');
const t1 = tokens();
r = await s.call('RouletteService.scratchCard', 'token', 2, s.hash('token'));
check(r.status === 1 && tokens() - (r.reward_type === 'TOKEN' ? r.reward_amount : 0) === t1 - 5, 'token card for 5 tokens', JSON.stringify(r));
await s.call('RouletteService.scratchCard', 'free', 1, s.hash('free'));
await s.call('RouletteService.scratchCard', 'free', 1, s.hash('free'));
check((await s.call('RouletteService.scratchCard', 'free', 1, s.hash('free'))).status !== 1, 'no free cards left');
php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 25, "xp" => App\Game\Support\Leveling::xpForLevel(25)])->save();`);
check((await s.call('RouletteService.scratchCard', 'token', 1, s.hash('token'))).status !== 1, 'level 21+: the other Daily Scratch');
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save();`);
done();
