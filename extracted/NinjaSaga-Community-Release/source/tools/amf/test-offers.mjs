// Limited offer packages (config/packages.php) and the Mysterious Merchant.
//   node test-offers.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews, eventMenu } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const setTokens = (n) => php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => ${n}, "account_type" => 1, "emblem_expires_at" => null])->save();`);
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const owns = (item) => php(String.raw`echo App\Models\Character::find(${id})->inventory()->hasClientId("${item}") ? 1 : 0;`).trim() === '1';
const take = (...items) => php(String.raw`foreach (${JSON.stringify(items)} as $i) { [$c, $n] = App\Game\Support\Inventory::parse($i);
  App\Game\Support\GameDb::table("character_items")->where(["character_id" => ${id}, "category" => $c, "item_id" => $n])->delete(); }`);

// Offers run from the calendar; open/close them for the test and put the rows back afterwards.
const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-offers"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "like", "offer.%")->get())); echo $f;`).trim();
const setOffer = (key, open, params = null) => php(String.raw`$q = App\Game\Support\GameDb::table("game_events")->where("key", "offer.${key}");
  $q->update(array_filter(["recurrence" => "once", "enabled" => 1, "starts_at" => now()->subHour()->toDateTimeString(),
    "ends_at" => ${open ? 'now()->addDays(2)->toDateTimeString()' : 'now()->subMinute()->toDateTimeString()'},
    "params" => ${params ? `base64_decode("${Buffer.from(JSON.stringify(params)).toString('base64')}")` : 'null'}], fn ($v) => $v !== null));
  App\Game\Events\Calendar::forget();`);
const restore = () => php(String.raw`$f = "${backup.replaceAll('\\', '/')}";
  foreach (json_decode(file_get_contents($f), true) as $row) {
    App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1]));
  } @unlink($f); App\Game\Events\Calendar::forget();`);

const testStart = serverNow();
try {
  setTokens(10000);
  take('set2654', 'hair834', 'skill368', 'skill369', 'skill700', 'skill701', 'wpn1465', 'set2364', 'skill378', 'skill379');
  php(String.raw`App\Models\Character::find(${id})->forceFill(["gold" => 1000000])->save();`);
  let r;

  // --- Battle Soul ---------------------------------------------------------------------
  setOffer('battle_soul', false);
  check((await s.call('LimitedPackage201904.buyPackage', 1)).status !== 1, 'closed offer refused');
  setOffer('battle_soul', true);
  r = await s.call('LimitedPackage201904.buyPackage', 1);
  check(r.status === 1 && tokens() === 10000 - 299 && owns('set2654') && owns('hair834'), 'Iron Ninja clothing for 299 tokens', r.error || '');
  check(r.update_inventory?.add_item_id?.includes('set2654') && r.update_inventory.token === tokens(), 'reply adds the items and the token total');
  check((await s.call('LimitedPackage201904.buyPackage', 1)).status !== 1, 'bought once');
  check((await s.call('LimitedPackage201904.buyPackage', 2)).status !== 1, 'unknown option refused');
  check((await s.call('LimitedPackage201904.upgradeSkillPackacge')).status !== 1, 'upgrade needs the first jutsu');
  let t0 = tokens();
  r = await s.call('LimitedPackage201904.buySkillPackage', 1);
  check(r.status === 1 && owns('skill368') && tokens() === t0 - 1499 && !r.update_inventory.add_item_id, 'Phantom Impulse for 1,499 (the panel adds it)', r.error || '');
  php(String.raw`App\Models\Character::find(${id})->forceFill(["equipped_skills" => "368"])->save();`);
  t0 = tokens();
  r = await s.call('LimitedPackage201904.upgradeSkillPackacge');
  check(r.status === 1 && owns('skill369') && !owns('skill368') && tokens() === t0 - 1499, 'upgrade replaces the old jutsu', r.error || '');
  check(php(String.raw`echo App\Models\Character::find(${id})->equipped_skills;`).trim() === '369', 'equipped jutsu upgraded too');

  // --- Iron Patriot: emblem prices, gold, direct upgrade ---------------------------------------------
  setOffer('iron_patriot', true);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => 2, "emblem_expires_at" => now()->addDays(5)])->save();`);
  t0 = tokens();
  r = await s.call('LimitedPackage201904.buySkillPackage2', 1);
  check(r.status === 1 && tokens() === t0 - 1499 && owns('skill700'), 'Ninja Emblem price', String(t0 - tokens()));
  r = await s.call('LimitedPackage201904.upgradeSkillPackacge2');
  check(r.status === 1 && owns('skill701') && !owns('skill700') && r.update_inventory.remove_item_id?.[0] === 'skill700', 'reply removes the replaced jutsu');
  check((await s.call('IronMan2016.buyPackage', 1)).status === 1 && owns('set2170') && php(String.raw`echo App\Models\Character::find(${id})->gold;`).trim() === '0', 'Iron Patriot set for 1,000,000 gold');
  take('set2170', 'hair661');
  check((await s.call('IronMan2016.buyPackage', 1)).status !== 1, 'not enough gold');

  // --- Father's Day: signed options -------------------------------------------------------------------
  setOffer('fathers_day', true);
  check((await s.call('FathersDayPackage2017.buyPackage', 1, s.hash('2'))).status !== 1, 'wrong signature refused');
  r = await s.call('FathersDayPackage2017.buyPackage', 1, s.hash('1'));
  check(r.status === 1 && owns('wpn1465'), 'weapon option bought', r.error || '');

  // --- Mysterious Merchant ----------------------------------------------------------------------------
  setOffer('merchant', false);
  r = await s.call('SkillPackageLimit.getPackageStatus');
  check(r.result.package_type === 9 && r.result.package_data === null, 'merchant away');
  setOffer('merchant', true, { button: 'MysteriousMerchant_icon', panel: 'limited_package_store_2018', popup: true, cls: 'ninjasaga.linkage.LimitSkill2018',
    stock: [{ items: [{ skill: 'skill378', free: 1500, emblem: 1200 }, { skill: 'skill379', free: 1000, emblem: 800 }] }] });
  r = await s.call('SkillPackageLimit.getPackageStatus');
  check(r.result.package_type === 3 && r.result.package_data[0].id === '378' && r.result.package_data[0].cost === '1200_1500'
    && r.result.time_limit > 86400, 'merchant stock and countdown', JSON.stringify(r.result));
  check((await s.call('SkillPackageLimit.buySkillLimit', '379')).status !== 1, 'upgrade line in order');
  check((await s.call('SkillPackageLimit.buySkillLimit', '702')).status !== 1, 'only the current stock');
  t0 = tokens();
  r = await s.call('SkillPackageLimit.buySkillLimit', '378');
  check(r.status === 1 && r.cost === 1200 && tokens() === t0 - 1200 && owns('skill378') && r.update_inventory.token === undefined && r.update_inventory.total_token === tokens(), 'merchant jutsu (panel takes the cost off itself)', r.error || '');
  r = await s.call('SkillPackageLimit.buySkillLimit', '379');
  check(r.status === 1 && owns('skill379') && !owns('skill378'), 'merchant upgrade replaces the step before');
  check((await s.call('SkillPackageLimit.buySkillLimit', '378')).status !== 1, 'lower step refused once upgraded');
  check((await eventMenu(s)).some((e) => e.side?.cls === 'ninjasaga.linkage.LimitSkill2018'), 'the merchant in the Event Menu');
} finally {
  restore();
  dropTestNews('offer.%', testStart);
  setTokens(5000);   // free account again for the next suites
}
done();
