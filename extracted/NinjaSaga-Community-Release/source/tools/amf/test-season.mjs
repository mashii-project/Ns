// Season events of the Events window (App\Game\Ui\Panels\SeasonEvent): battles for Event Points,
// prizes for points earned, the event shop, hearts.
//   node test-season.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Game\Support\Wallet::tokens(${userId});`));
const wait = (ms) => new Promise((ok) => setTimeout(ok, ms));
const act = (action, arg, tab = '') => s.call('GjUi.act', 'ev_halloween', action, arg, s.hash('ev_halloween' + action + arg), tab);
// the Halloween run on now, a level 30 free account with tokens, nothing earned yet
const saved = php(String.raw`echo json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "gj.ev_halloween")->first(["recurrence", "rule", "starts_at", "ends_at", "enabled"]));`).trim();
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gj.ev_halloween")->update(["enabled" => true, "recurrence" => "once", "starts_at" => now()->subDay(), "ends_at" => now()->addDays(5)]);
  App\Game\Events\Calendar::forget();
  App\Models\User::find(${userId})->forceFill(["tokens" => 2000, "account_type" => 0, "emblem_expires_at" => null])->save();
  App\Models\Character::find(${id})->forceFill(["level" => 30])->save();
  App\Game\Support\GameDb::table("character_states")->where("character_id", ${id})->where(fn ($q) => $q->where("key", "like", "season.gj.ev_halloween.%")->orWhere("key", "like", "event.gj.ev_halloween.%"))->delete();`);

let r = await s.call('GjUi.open', 'hub', '');
check(r.status === 1 && r.panel.cards.some((c) => c.title === 'Night of the Pumpkin King'), 'the running season event is in the Events window', r.panel?.cards?.map((c) => c.title).join(' | '));

r = await s.call('GjUi.open', 'ev_halloween', 'battle');
const slots = r.panel?.cards || [];
const boss = slots.length - 1;
check(r.status === 1 && slots.length >= 3 && slots.every((c) => /^enemy\d+$/.test(c.items[0].code)) && /· Easy$/.test(slots[0].text) && /· Boss$/.test(slots[boss].text) && slots[boss].badge === 'grand', 'easy and hard battles, the boss last', slots.map((c) => c.title + ' (' + c.text + ')').join(' | '));
check(/Points: 0 · Hearts: 5\/5/.test(r.panel.stats), 'no points yet, hearts full', r.panel.stats);
check(r.panel.actions.length === 0, 'no refill while the hearts are full');

// a battle: the server starts it, the client fights it, ItemDAO.getBossReward pays it
// (the last boss opens after the others were beaten often enough, as in Ninja Sage)
r = await act('fight', String(boss));
check(r.status === 0 && /Defeat the other bosses \d+ times/.test(r.error), 'the last boss is locked at first', r.error);
r = await act('fight', '0');
const enemies = r.battle?.enemies || [];
check(r.status === 1 && enemies.length >= 1 && Number.isInteger(r.battle.bg), 'Fight starts a battle with the first boss', JSON.stringify(r.battle));
await wait(4200);
const g0 = Number((await s.reload()).character_gold);
r = await s.call('ItemDAO.getBossReward', '', enemies.join(','), 0, [], '', '', '[]', '');
check(r.status === 1 && r.reward.some((x) => x.startsWith('gold_')) && Number((await s.reload()).character_gold) > g0, 'the win pays gold and xp', JSON.stringify(r));
r = await s.call('GjUi.open', 'ev_halloween', 'battle');
check(/Points: 10 · Hearts: 4\/5/.test(r.panel.stats), 'the easy battle gives 10 points, a heart was used', r.panel.stats);
check(r.panel.actions[0]?.action === 'refill', 'a refill is offered now');

// hearts: spent to zero, then a refill for tokens
php(String.raw`App\Game\Support\State::update(${id}, "event.gj.ev_halloween.energy", function ($s) { $s["n"] = 0; $s["t"] = time(); return $s; });`);
r = await act('fight', '0');
check(r.status === 0, 'no hearts, no battle', r.error);
const t0 = tokens();
r = await act('refill', '');
check(r.status === 1 && tokens() === t0 - 30 && /Hearts: 5\/5/.test(r.panel.stats), 'Refill Hearts costs 30 tokens', r.panel?.stats);

// prizes for points earned, the shop
php(String.raw`App\Game\Support\State::update(${id}, "season.gj.ev_halloween." . App\Game\Events\EventBattles::occurrenceId(App\Game\Events\Calendar::current("gj.ev_halloween")), function ($s) { $s["points"] = 700; $s["total"] = 735; return $s; });`);
r = await s.call('GjUi.open', 'ev_halloween', 'rewards');
const tiers = r.panel?.cards || [];
check(tiers.length === 6 && tiers.filter((c) => c.button.action === 'claim').length === 3, 'with 735 points three prizes can be claimed', tiers.map((c) => c.title + ':' + c.button.label).join(' | '));
r = await act('claim', '300', 'rewards');
check(r.status === 1 && r.update_inventory.add_item_id.some((x) => x.startsWith('wpn')) && r.panel.cards[1].badge === 'done', 'the 300-point prize is a themed weapon', JSON.stringify(r.update_inventory?.add_item_id));
r = await act('claim', '300');
check(r.status === 0, 'a prize is claimed once');
r = await act('claim', '1000');
check(r.status === 0, 'a prize needs its points');
r = await s.call('GjUi.open', 'ev_halloween', 'shop');
const shop = r.panel?.cards || [];
check(shop.length === 5 && shop[0].button.action === 'buy', 'the shop sells five things', shop.map((c) => c.title + ' ' + c.text).join(' | '));
r = await act('buy', '0', 'shop');
check(r.status === 1 && /Points: 350 ·/.test(r.panel.stats) && r.panel.cards[0].button.label === 'Owned', 'buying spends the points', r.panel?.stats);
r = await act('buy', '1');
check(r.status === 1 && /Points: 100 ·/.test(r.panel.stats), 'a second purchase', r.error || r.panel?.stats);
r = await act('buy', '1');
check(r.status === 0, 'a shop item is owned once');
r = await act('buy', '2');
check(r.status === 0, 'not enough points for the 450-point sword', r.error);

// event jutsu for tokens
r = await s.call('GjUi.open', 'ev_halloween', 'jutsu');
const jutsu = r.panel?.cards || [];
// Ninja Sage's event training (ns events.json), else themed jutsu at the configured price
const price = Number(/^Learn · (\d+) Tokens$/.exec(jutsu[0]?.button?.label || '')?.[1]);
check(r.status === 1 && jutsu.length >= 1 && jutsu.every((c) => /^skill\d+$/.test(c.items[0].code)) && price > 0, 'the event jutsu tab sells themed jutsu', jutsu.map((c) => c.title + ' ' + c.button?.label).join(' | '));
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => ${price + 100}])->save();`);
const t1 = tokens();
r = await act('learn', '0', 'jutsu');
check(r.status === 1 && tokens() === t1 - price && r.update_inventory.add_item_id.includes(jutsu[0].items[0].code) && r.panel.cards[0].button.label === 'Learned', `learning one costs its ${price} tokens`, `${t1} -> ${tokens()} ${r.error || ''}`);
r = await act('learn', '0');
check(r.status === 0, 'a jutsu is learned once');

// over: the window closes
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gj.ev_halloween")->update(["ends_at" => now()->subMinute()]); App\Game\Events\Calendar::forget();`);
r = await s.call('GjUi.open', 'ev_halloween', '');
check(r.status === 0, 'when the event is over the window does not open');

const o = JSON.parse(saved);
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gj.ev_halloween")->update(["recurrence" => "${o.recurrence}", "starts_at" => ${o.starts_at ? `"${o.starts_at}"` : 'null'}, "ends_at" => ${o.ends_at ? `"${o.ends_at}"` : 'null'}, "enabled" => ${o.enabled ? 'true' : 'false'}]); App\Game\Events\Calendar::forget();`);
done();
