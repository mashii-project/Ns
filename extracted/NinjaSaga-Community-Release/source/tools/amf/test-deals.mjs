// Special Deals (offer.deals event, client's own window): side button, list, buy, limits.
//   node test-deals.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
// a run of the event with two test deals (restored afterwards)
const saved = php(String.raw`echo App\Game\Support\GameDb::table("game_events")->where("key", "offer.deals")->value("params");`).trim();
php(String.raw`$p = ["button" => "limitOfferBtn", "tip" => "Special Deals", "level" => 1, "deals" => [
    ["title" => "Archmage", "items" => ["set24802", "hair24722"], "free" => 100, "emblem" => 80, "limit" => 1],
    ["title" => "Stones", "items" => ["item1_2"], "free" => 10, "emblem" => 8, "limit" => 2]]];
  App\Game\Support\GameDb::table("game_events")->where("key", "offer.deals")->update(["params" => json_encode($p), "enabled" => true,
    "recurrence" => "once", "starts_at" => now()->subDay(), "ends_at" => now()->addDay()]);
  App\Game\Events\Calendar::forget();
  App\Game\Support\GameDb::table("character_items")->where("character_id", ${id})->whereIn("category", ["set", "hair"])->whereIn("item_id", [24802, 24803, 24722, 24723])->delete();
  App\Models\User::find(${userId})->forceFill(["tokens" => 1000])->save();`);
php(String.raw`App\Game\Support\GameDb::table("user_states")->where("user_id", ${userId})->where("key", "like", "deals:%")->delete();`);

let r = await s.call('CharacterDAO.getExtraData', '', '');
check(r.result.gj_side?.limitOfferBtn?.deals === true, 'the side button opens the Special Deals window', JSON.stringify(r.result.gj_side?.limitOfferBtn));

r = await s.call('GjDeals.getDeals');
check(r.status === 1 && r.deals.length === 2 && r.time_left > 0, 'two deals are on, with the time left', JSON.stringify(r).slice(0, 200));
const arch = r.deals[0];
check(arch.items.length === 2 && arch.items[0].dir === 'items' && /^set_2\d{4}_[01]$/.test(arch.items[0].swf), 'items come with name and icon file', JSON.stringify(arch.items[0]));
check(arch.price === 100 && arch.limit === 1 && arch.bought === 0, 'price for a free account, limit, nothing bought yet');

r = await s.call('GjDeals.buy', 0, 'nohash');
check(r.status === 0, 'a request without the right hash is refused');

r = await s.call('GjDeals.buy', 0, s.hash('0'));
check(r.status === 1 && r.update_inventory.add_item_id.length === 2 && r.update_inventory.token === 900, 'buying spends the tokens and gives the items', JSON.stringify(r.update_inventory));
const gender = Number(s.char.character_gender);
check(r.update_inventory.add_item_id.includes(gender === 0 ? 'set24802' : 'set24803'), 'the costume is the version of this ninja\'s gender', r.update_inventory.add_item_id.join(','));

r = await s.call('GjDeals.buy', 0, s.hash('0'));
check(r.status === 0, 'a once-per-account deal cannot be bought twice', r.error);

r = await s.call('GjDeals.buy', 1, s.hash('1'));
const r2 = await s.call('GjDeals.buy', 1, s.hash('1'));
const r3 = await s.call('GjDeals.buy', 1, s.hash('1'));
check(r.status === 1 && r2.status === 1 && r3.status === 0, 'a deal with limit 2 sells twice', `${r.status}${r2.status}${r3.status}`);

r = await s.call('GjDeals.getDeals');
check(r.deals[0].bought === 1 && r.deals[1].bought === 2, 'the list shows what was bought');

r = await s.call('GjDeals.buy', 7, s.hash('7'));
check(r.status === 0, 'an unknown deal is refused');

// with nothing set in the admin panel the deals make themselves (a new set every week)
php(String.raw`$p = ["button" => "limitOfferBtn", "tip" => "Special Deals", "level" => 1];
  App\Game\Support\GameDb::table("game_events")->where("key", "offer.deals")->update(["params" => json_encode($p)]); App\Game\Events\Calendar::forget();`);
r = await s.call('GjDeals.getDeals');
check(r.status === 1 && r.deals.length >= 5 && r.deals.every((d) => d.price > 0 && d.items.length >= 1), "with no deals set, this week's deals are generated", r.deals.map((d) => d.title).join(' | '));
check(!r.deals.some((d) => /clan|shadow war|crew/i.test(d.title)), 'season and clan rewards are never on sale');

// restore
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "offer.deals")->update(["params" => ${JSON.stringify(saved)}, "recurrence" => "weekly", "starts_at" => null, "ends_at" => null]);
  App\Game\Events\Calendar::forget();`);
done();
