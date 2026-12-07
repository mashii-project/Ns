// Server-drawn windows (GjUi.open / GjUi.act): Events, Welcome Login, Daily Gacha, Giveaway Center.
//   node test-gjui.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Game\Support\Wallet::tokens(${userId});`));
const act = (panel, action, arg, tab = '') => s.call('GjUi.act', panel, action, arg, s.hash(panel + action + arg), tab);
// a new account (Welcome Login window), level 30, 1000 tokens, nothing claimed yet
php(String.raw`App\Models\User::find(${userId})->forceFill(["created_at" => now()->subDay(), "tokens" => 1000, "account_type" => 0, "emblem_expires_at" => null])->save();
  App\Models\Character::find(${id})->forceFill(["level" => 30])->save();
  App\Game\Support\GameDb::table("user_states")->where("user_id", ${userId})->where(fn ($q) => $q->where("key", "welcome")->orWhere("key", "like", "gacha:%"))->delete();
  App\Game\Support\GameDb::table("gj_giveaway_entries")->where("user_id", ${userId})->delete();
  App\Game\Support\GameDb::table("game_events")->whereIn("key", ["gj.gacha", "gj.giveaway"])->update(["enabled" => true]); App\Game\Events\Calendar::forget();`);

await s.call('CharacterDAO.getExtraData', '', '');   // entering the game counts the login day

// --- Events window ---------------------------------------------------------
let r = await s.call('GjUi.open', 'hub', '');
const titles = (r.panel?.cards || []).map((c) => c.title);
check(r.status === 1 && r.panel.title === 'Events', 'the Events window opens', JSON.stringify(r).slice(0, 200));
check(['Welcome Login', 'Daily Gacha', 'Giveaway Center', 'Exotic Packages', 'Jutsu Market'].every((t) => titles.includes(t)), 'it lists Welcome Login, Daily Gacha, Giveaway Center, Exotic Packages and Jutsu Market', titles.join(' | '));
check(r.panel.cards.every((c) => c.button && c.button.action.startsWith('@')), 'every card opens something');
// The players' Events sign opens Ninja Sage's Event Menu (GjUi.events), not these cards: every
// entry there opens something and has a picture (an NS icon, an image or an item icon).
const menu = (await s.call('GjUi.events')).events;
const entries = [...menu.seasonal, ...menu['event:permanent'], ...menu.features];
const blank = entries.filter((e) => !e.open || !(e.icon || e.img || e.item));
check(entries.length > 3 && !blank.length, "every entry of the Event Menu opens something and has a picture", JSON.stringify(blank).slice(0, 400));
check(titles.length > 3, 'running calendar events are in it too', titles.join(' | '));

// --- Welcome Login -----------------------------------------------------------
r = await s.call('GjUi.open', 'welcome', '');
check(r.status === 1 && r.panel.cards.length === 7 && r.panel.cards[0].button.action === 'claim' && r.panel.cards[1].button.action === '', 'day 1 can be claimed, day 2 is locked', JSON.stringify(r.panel?.cards?.slice(0, 2)));
const g0 = Number((await s.reload()).character_gold);
r = await act('welcome', 'claim', '0');
check(r.status === 1 && r.update_inventory.gold === g0 + 20000 && r.panel.cards[0].badge === 'done', 'claiming day 1 gives its gift', JSON.stringify(r.update_inventory));
r = await act('welcome', 'claim', '0');
check(r.status === 0, 'a day is claimed once');
r = await act('welcome', 'claim', '1');
check(r.status === 0, 'tomorrow\'s gift waits for tomorrow');
php(String.raw`App\Game\Support\State::userUpdate(${userId}, "welcome", function ($s) { $s["days"] = array_merge(["2000-01-01", "2000-01-02", "2000-01-03", "2000-01-04", "2000-01-05", "2000-01-06"], $s["days"]); $s["days"] = array_slice($s["days"], 0, 7); return $s; });`);
r = await act('welcome', 'claim', '6');
check(r.status === 1 && r.update_inventory.add_item_id.some((x) => /^set2020[23]$/.test(x)), 'day 7 gives the costume of the ninja\'s gender', JSON.stringify(r.update_inventory?.add_item_id));
r = await act('welcome', 'claim', '0', 'x');
check(r.status === 0, 'a wrong hash or a repeat is refused');
r = await s.call('GjUi.act', 'welcome', 'claim', '2', 'nohash', '');
check(r.status === 0, 'a request without the right hash is refused');

// --- Daily Gacha -------------------------------------------------------------
r = await s.call('GjUi.open', 'gacha', 'prizes');
const prizes = r.panel?.cards || [];
check(r.status === 1 && prizes.filter((c) => c.badge === 'grand').length === 3 && prizes.some((c) => c.items[0].code.startsWith('pet')) && prizes.length >= 10,
  'this week\'s prizes: 3 grand (a costume, a jutsu, a pet), rare and common ones', prizes.map((c) => c.title).join(' | '));
check(r.panel.actions.map((a) => a.arg).join(',') === 'free,1,3,6', 'a free spin today, then Ninja Sage\'s x1, x3 and x6', JSON.stringify(r.panel.actions));
let t0 = tokens();
r = await act('gacha', 'spin', 'free', 'prizes');
const wonTokens = (ids) => (ids || []).filter((x) => /^token\d+$/.test(x)).reduce((a, x) => a + Number(x.slice(5)), 0);
check(r.status === 1 && r.update_inventory.add_item_id.length >= 1 && tokens() === t0 + wonTokens(r.update_inventory.add_item_id),
  'the free spin gives a prize and costs nothing', JSON.stringify(r.update_inventory?.add_item_id));
r = await act('gacha', 'spin', 'free');
check(r.status === 0, 'one free spin a day for a free account');
t0 = tokens();
r = await act('gacha', 'spin', '1');
const t1 = tokens();
check(r.status === 1 && t1 <= t0 - 60 + 30 && r.panel.stats === 'Spins this week: 2', 'Spin x1 costs 60 tokens', `${t0} -> ${t1} ${r.panel?.stats}`);
t0 = tokens();
r = await act('gacha', 'spin', '6');
check(r.status === 1 && tokens() === t0 - 300 + wonTokens(r.update_inventory.add_item_id) && r.panel.stats === 'Spins this week: 8', 'Spin x6 costs 300 tokens and counts six spins', `${r.panel?.stats} ${JSON.stringify(r.update_inventory?.add_item_id)}`);
t0 = tokens();
r = await act('gacha', 'spin', '3');
check(r.status === 1 && tokens() === t0 - 120 + wonTokens(r.update_inventory.add_item_id) && r.panel.stats === 'Spins this week: 11', 'Spin x3 costs 120 tokens', r.panel?.stats);
r = await act('gacha', 'bonus', '10', 'bonus');
check(r.status === 1 && r.panel.tab === 'bonus' && r.panel.cards[0].badge === 'done', 'the 10-spin bonus is claimed', JSON.stringify(r.panel?.cards?.[0]));
r = await act('gacha', 'bonus', '30');
check(r.status === 0, 'the 30-spin bonus needs 30 spins');
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 10])->save();`);
const spinsBefore = (await s.call('GjUi.open', 'gacha', '')).panel.stats;
r = await act('gacha', 'spin', '6');
const spinsAfter = (await s.call('GjUi.open', 'gacha', '')).panel.stats;
check(r.status === 0 && spinsBefore === spinsAfter, 'without tokens nothing is spun or counted', `${spinsBefore} / ${spinsAfter}`);
r = await s.call('GjUi.open', 'gacha', 'history');
check(r.status === 1 && Array.isArray(r.panel.cards), 'the Lucky Ninjas list opens');

// --- a seasonal gacha (Halloween: Oct 1 - Nov 7, on by the calendar) ----------------
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 1000])->save(); App\Game\Support\GameDb::table("user_states")->where("user_id", ${userId})->where("key", "like", "gacha_halloween:%")->delete();
  App\Game\Support\GameDb::table("game_events")->where("key", "gj.gacha_halloween")->update(["enabled" => true, "recurrence" => "once", "starts_at" => now()->subDay(), "ends_at" => now()->addDays(3)]); App\Game\Events\Calendar::forget();`);
r = await s.call('GjUi.open', 'gacha_halloween', '');
const grand = (r.panel?.cards || []).filter((c) => c.badge === 'grand');
check(r.status === 1 && r.panel.title === 'Halloween Gacha' && grand.length === 3 && r.panel.actions.map((a) => a.arg).join(',') === '1,3,6', 'Halloween Gacha: three grand prizes, no free spin', grand.map((c) => c.title).join(' | ') + ' ' + JSON.stringify(r.panel?.actions?.map((a) => a.arg)));
check(grand.some((c) => /halloween|pumpkin|witch|ghost|zombie|vampire|dracula|skeleton|spooky|haunt|werewolf|reaper|undead/i.test(c.title)), 'its prizes follow the theme');
check(r.panel.ends > 0 && r.panel.ends <= 3 * 86400, 'it ends with its season', String(r.panel.ends));
r = await act('gacha_halloween', 'spin', '1');
check(r.status === 1 && r.panel.stats === 'Spins this week: 1', 'a seasonal spin counts on its own', r.panel?.stats);
check((await s.call('GjUi.open', 'hub', '')).panel.cards.some((c) => c.title === 'Halloween Gacha'), 'the Events window lists it while it runs');
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gj.gacha_halloween")->update(["recurrence" => "yearly", "starts_at" => null, "ends_at" => null]); App\Game\Events\Calendar::forget();`);

// --- Mission Spin: every 3 missions won today give a spin ------------------------------
php(String.raw`App\Game\Support\GameDb::table("character_states")->where("character_id", ${id})->where("key", "like", "mspin:%")->delete();`);
r = await s.call('GjUi.open', 'spin', '');
check(r.status === 1 && r.panel.cards.length === 6 && r.panel.actions[0].action === '' && /Win 3 more missions/.test(r.panel.actions[0].label), 'no spin before winning missions; the wheel has Ninja Sage\'s 6 prizes', `${r.panel?.cards?.length} ${r.panel?.actions?.[0]?.label}`);
r = await act('spin', 'spin', '');
check(r.status === 0, 'spinning without a spin is refused');
php(String.raw`$c = App\Models\Character::find(${id}); foreach (range(1, 4) as $i) App\Game\Ui\Panels\MissionSpin::missionWon($c);`);
r = await s.call('GjUi.open', 'spin', '');
check(r.panel.actions[0].label === 'Spin (1)', 'four missions won: one spin', r.panel.actions[0].label);
r = await act('spin', 'spin', '');
check(r.status === 1 && r.update_inventory.add_item_id.length === 1 && r.panel.stats === 'Spins today: 1 / 5', 'the spin gives one prize', JSON.stringify(r.update_inventory?.add_item_id));
r = await act('spin', 'spin', '');
check(r.status === 0, 'one spin per three missions');

// --- Giveaway Center -----------------------------------------------------------
r = await s.call('GjUi.open', 'giveaway', '');
check(r.status === 1 && r.panel.cards.length === 3 && r.panel.cards.every((c) => c.button.action === 'join'), 'three raffles this week, all open at level 30', JSON.stringify(r.panel?.cards?.map((c) => c.title)));
r = await act('giveaway', 'join', '0');
check(r.status === 1 && r.message && r.panel.cards[0].badge === 'done', 'joining a raffle', r.message);
r = await act('giveaway', 'join', '0');
check(r.status === 0, 'one entry per account');
php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 6])->save();`);
r = await act('giveaway', 'join', '1');
check(r.status === 0, 'a raffle has its own level');
// the week ends: the draw picks the winner (only entrant) and mails the prize, once
const week = Number(php(String.raw`echo App\Game\Ui\Panels\Giveaway::week();`));
php(String.raw`$g = App\Game\Support\GameDb::table("gj_giveaway_draws"); $g->where("period", ${week} - 1000)->delete();
  App\Game\Support\GameDb::table("gj_giveaway_entries")->where(["user_id" => ${userId}, "period" => ${week}])->update(["period" => ${week} - 1000]);`);
const drawn = Number(php(String.raw`echo App\Game\Ui\Panels\Giveaway::draw();`));
const mail = php(String.raw`echo App\Models\CharacterMail::where("character_id", ${id})->where("title", "You won the giveaway!")->latest("id")->value("rewards") ? "yes" : "no";`).trim();
check(drawn >= 1 && mail === 'yes', 'the finished raffle is drawn and the winner gets the prize by mail', `${drawn} ${mail}`);
check(Number(php(String.raw`echo App\Game\Ui\Panels\Giveaway::draw();`)) === 0, 'a raffle is drawn once');
// The Winners tab lists the latest draws (real weeks come before this test's old one), so the
// test draw's own row is read; the tab itself must open.
const winners = php(String.raw`echo App\Game\Support\GameDb::table("gj_giveaway_draws")->where("period", ${week} - 1000)->pluck("winners")->implode(" ");`);
r = await s.call('GjUi.open', 'giveaway', 'winners');
check(r.status === 1 && Array.isArray(r.panel.cards) && winners.includes(s.char.character_name), 'the draw keeps the winner for the Winners list', winners.slice(0, 160));
php(String.raw`App\Game\Support\GameDb::table("gj_giveaway_draws")->where("period", ${week} - 1000)->delete(); App\Game\Support\GameDb::table("gj_giveaway_entries")->where("period", ${week} - 1000)->delete();`);

// --- Exotic Packages -----------------------------------------------------------------
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save(); App\Models\Character::find(${id})->forceFill(["level" => 30])->save();
  App\Game\Support\GameDb::table("user_states")->where("user_id", ${userId})->where("key", "like", "exotic:%")->delete();
  App\Game\Support\GameDb::table("character_states")->where("character_id", ${id})->where("key", "like", "market:%")->delete();`);
r = await s.call('GjUi.open', 'exotic', '');
const pack = r.panel?.cards?.[0];
check(r.status === 1 && r.panel.cards.length === 10 && r.panel.cards.every((c) => c.key && c.items.length >= 2 && /^Buy · \d+ Tokens$/.test(c.button.label)),
  'Ninja Sage\'s ten theme sets, 2-5 pieces each', JSON.stringify(r.panel?.cards?.map((c) => c.title)));
t0 = tokens();
r = await act('exotic', 'buy', pack.key);
check(r.status === 1 && tokens() === t0 - pack.price && r.update_inventory.add_item_id.length === pack.items.length && r.panel.cards[0].button.label === 'Owned',
  'buying a set gives every piece for its price', `${t0} -> ${tokens()} ${JSON.stringify(r.update_inventory?.add_item_id)}`);
r = await act('exotic', 'buy', pack.key);
check(r.status === 0, 'a set is bought once');

// --- Jutsu Market --------------------------------------------------------------------
r = await s.call('GjUi.open', 'market', '');
const offers = (r.panel?.cards || []).map((c) => c.items[0].code);
check(r.status === 1 && offers.length === 3 && r.panel.actions[0].label === 'New Jutsu · Free', 'three jutsu for this ninja today, one free refresh', JSON.stringify(r.panel?.cards?.map((c) => c.title + ' ' + c.text)));
const skillPrice = Number(r.panel.cards[0].button.label.match(/\d+/)[0]);
t0 = tokens();
r = await act('market', 'buy', offers[0]);
check(r.status === 1 && r.update_inventory.add_item_id.includes(offers[0]) && tokens() === t0 - skillPrice && r.panel.cards[0].button.label === 'Learned', 'buying teaches the jutsu', `${offers[0]} ${t0} -> ${tokens()}`);
r = await act('market', 'buy', 'skill99999');
check(r.status === 0, 'only jutsu on offer can be bought');
t0 = tokens();
r = await act('market', 'refresh', '');
const offers2 = (r.panel?.cards || []).map((c) => c.items[0].code);
check(r.status === 1 && tokens() === t0 && offers2.length === 3 && !offers2.some((x) => offers.includes(x)) && /^New Jutsu · \d+ Tokens$/.test(r.panel.actions[0].label), 'the free refresh brings three new jutsu', offers2.join(','));
r = await act('market', 'refresh', '');
check(r.status === 1 && tokens() === t0 - 50, 'the next refresh costs 50 tokens', String(tokens()));

// --- switched off in the calendar = closed -----------------------------------------
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gj.gacha")->update(["enabled" => false]); App\Game\Events\Calendar::forget();`);
r = await s.call('GjUi.open', 'gacha', '');
const hub = await s.call('GjUi.open', 'hub', '');
check(r.status === 0 && !hub.panel.cards.some((c) => c.title === 'Daily Gacha'), 'switching the event off closes the window and its card');
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gj.gacha")->update(["enabled" => true]); App\Game\Events\Calendar::forget();`);
r = await s.call('GjUi.open', 'nothing', '');
check(r.status === 0, 'an unknown window is refused');
done();
