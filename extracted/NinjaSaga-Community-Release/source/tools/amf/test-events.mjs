// Event calendar: Halloween 2016 battles, hearts, rewards and the event Material House recipes.
//   node test-events.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews, eventMenu } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const testStart = serverNow();
const { user } = testAccount();
const id = s.charId;
php(String.raw`App\Models\User::where("username", "${user}")->update(["tokens" => 500, "account_type" => 1, "emblem_expires_at" => null]);
  App\Models\Character::find(${id})->forceFill(["level" => 20, "xp" => App\Game\Support\Leveling::xpForLevel(20)])->save();
  App\Game\Support\GameDb::table("game_events")->where("key", "halloween2016")->update(["enabled" => true, "recurrence" => "yearly", "rule" => json_encode(["from" => "01-01", "to" => "12-31"])]);
  App\Game\Events\Calendar::forget();`);
const tokens = () => Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("tokens");`));
const count = (item) => Number(php(String.raw`echo App\Models\Character::find(${id})->inventory()->count("material", ${item});`));
let r;

// --- side bar and recipes ------------------------------------------------------
r = await s.call('CharacterDAO.getExtraData', '', '');
check(r.result.gj_side.event2017_icon?.nsmenu === true, 'the Events sign opens the Event Menu', JSON.stringify(r.result.gj_side.event2017_icon));
let menu = await eventMenu(s);
check(menu.some((e) => e.side?.panel === 'Halloween_2016'), 'the Event Menu opens the Halloween panel', JSON.stringify(menu.map((e) => e.name)));
check(r.result.gj_forge?.pet194 === '1026:25,1027:120', 'Halloween recipes sent to the client');

// --- hearts and battles --------------------------------------------------------------
r = await s.call('HalloweenEvent2016.getBattleStatus');
check(r.status === 1 && r.result.remain_heart === 5 && r.result.heart_refill_remain === 0 && r.reward_list.length === 5, 'free account: 5 full hearts', JSON.stringify(r));
check((await s.call('HalloweenEvent2016.startBattle', 'enemy999', s.hash('enemy999'))).status !== 1, 'unknown enemy refused');
check((await s.call('HalloweenEvent2016.startBattle', 'enemy534', s.hash('x'))).status !== 1, 'bad hash refused');
r = await s.call('HalloweenEvent2016.startBattle', 'enemy534', s.hash('enemy534'));
check(r.status === 1, 'battle started');
r = await s.call('HalloweenEvent2016.getBattleStatus');
check(r.result.remain_heart === 4 && r.result.heart_refill_remain > 3500, 'one heart used, refill clock running', JSON.stringify(r.result));
const silver0 = count(1027);
const reward = (boss, won = true) => s.call('ItemDAO.getBossReward', s.hash('x'), boss, won ? 0 : 1, ['token', 0], '1', '1', '[]', '');
r = await reward('enemy534');
check(r.status === 1 && r.reward.length === 0, 'too fast: no reward');
await s.call('HalloweenEvent2016.startBattle', 'enemy537', s.hash('enemy537'));
await sleep(4500);
r = await reward('enemy534');
check(r.status === 1 && r.reward.length === 0, 'another enemy than started: no reward');
await s.call('HalloweenEvent2016.startBattle', 'enemy537', s.hash('enemy537'));
await sleep(4500);
r = await reward('enemy537');
check(r.status === 1 && r.reward.includes('xp_6000') && r.reward.includes('gold_6000') && r.reward_get.filter((x) => x === 'item_1027').length === 2, 'win: 300 x level xp/gold, 2 Silver Pumpkin Treats', JSON.stringify(r));
check(count(1027) === silver0 + 2, 'treats in the material bag');

// The client logs boss battles of level 5-10 characters (CharacterDAO.startHunting / finishHunting).
check((await s.call('CharacterDAO.startHunting', [[534, 10]], '12345', s.hash('53410' + '12345'))).status === 1, 'boss battle start log accepted');
check((await s.call('CharacterDAO.finishHunting', [[534, 10]], '12346', s.hash('53410' + '12346'))).status === 1, 'boss battle finish log accepted');

// Use the hearts up, then refill them with tokens.
for (let i = 0; i < 5; i++) await s.call('HalloweenEvent2016.startBattle', 'enemy538', s.hash('enemy538'));
r = await s.call('HalloweenEvent2016.startBattle', 'enemy538', s.hash('enemy538'));
check(r.status !== 1, 'no hearts left, no battle');
const t0 = tokens();
r = await s.call('HalloweenEvent2016.buyBattleHeart', 3, s.hash('3'));
check(r.status === 1 && tokens() === t0 - 30, 'hearts refilled for 30 tokens');
r = await s.call('HalloweenEvent2016.getBattleStatus');
check(r.result.remain_heart === 5, 'hearts full again');
check((await s.call('HalloweenEvent2016.buyBattleHeart', 3, s.hash('3'))).status !== 1, 'cannot buy while full');

// 50th win: the prize-list skill arrives by mail.
php(String.raw`$o = App\Game\Events\Calendar::current("halloween2016"); App\Game\Support\State::put(${id}, "event.halloween2016.wins." . $o["start"]->format("Y-m-d"), 49);`);
await s.call('HalloweenEvent2016.startBattle', 'enemy534', s.hash('enemy534'));
await sleep(4500);
await reward('enemy534');
check(php(String.raw`echo App\Models\CharacterMail::where("character_id", ${id})->whereJsonContains("rewards", "skill723")->exists() ? "yes" : "no";`).trim() === 'yes', '50 wins: Kinjutsu skill mailed');

// --- forging a Halloween prize ----------------------------------------------------------
php(String.raw`$i = App\Models\Character::find(${id})->inventory(); $i->add("material", 1026, 30); $i->add("material", 1027, 200);`);
const g0 = count(1026), s0 = count(1027);
r = await s.call('ItemDAO.forgeObject', 'pet194', 'en');
check(r.status === 1 && r.player_pet, 'Pumpkin Raider forged', JSON.stringify(r).slice(0, 200));
check(count(1026) === g0 - 25 && count(1027) === s0 - 120, 'treats used up by the recipe');

// --- after the event ---------------------------------------------------------------------
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "halloween2016")->update(["enabled" => false]); App\Game\Events\Calendar::forget();`);
check((await s.call('HalloweenEvent2016.getBattleStatus')).status !== 1, 'event over: panel closed');
r = await s.call('ItemDAO.forgeObject', 'wpn1340', 'en');
check(r.status !== 1, 'event over: no Halloween forging');
r = await s.call('CharacterDAO.getExtraData', '', '');
menu = await eventMenu(s);
check(!menu.some((e) => e.side?.panel === 'Halloween_2016') && !r.result.gj_forge?.pet194, 'event over: menu entry and recipes gone');

// Back to the default schedule (config/events.php).
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "halloween2016")->update(["enabled" => true, "rule" => json_encode(config("events.halloween2016.rule"))]); App\Game\Events\Calendar::forget();`);
dropTestNews('halloween2016', testStart);
done();
