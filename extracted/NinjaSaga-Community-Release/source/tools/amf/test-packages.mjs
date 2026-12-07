// Monthly packages (SpecialReward.claim<Name>Package) and the map side bar buttons.
//   node test-packages.mjs
import { session, sessionFor, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const cur = JSON.parse(php(String.raw`echo json_encode(App\Game\Support\MonthlyPackage::current());`));
const method = (key) => JSON.parse(php(String.raw`echo json_encode(App\Game\Support\MonthlyPackage::PACKAGES["${key}"][0]);`));
const other = cur.key === 'valentine' ? 'march' : 'valentine';
php(String.raw`App\Game\Support\GameDb::table("monthly_package_claims")->where("user_id", ${userId})->delete();
  App\Game\Support\GameDb::table("monthly_package_picks")->where("user_id", ${userId})->delete();
  App\Models\PaymentOrder::where("user_id", ${userId})->where("public_id", "like", "GJ-TESTPKG%")->delete();`);
let r;

// --- side bar ------------------------------------------------------------------------
r = await s.call('CharacterDAO.getExtraData', '', '');
const side = r.result.gj_side;
check(side && side.PackageBtn && side.PackageBtn.panel === cur.panel && side.PackageBtn.popup === true && !side.PackageBtn.gjui, 'Package button opens this month\'s own popup', JSON.stringify(side?.PackageBtn));
check(!side.TrialEmblemBtn && !side.sakura2020Btn && !side.Easter2018Btn, 'buttons without a working panel stay hidden');

// --- claims --------------------------------------------------------------------------
r = await s.call('SpecialReward.' + method(cur.key));
check(r.status === 1 && r.message === 'You do not have a claim for this package.', 'no purchase: the popup opens the store', r.message);
// a calendar event offering only this month's package: another one is refused
const ev = Number(php(String.raw`echo App\Game\Support\GameDb::table("game_events")->insertGetId(["key" => "monthly_package", "name" => "Test offer", "recurrence" => "weekly",
  "rule" => json_encode(["days" => [0, 1, 2, 3, 4, 5, 6]]), "params" => json_encode(["package" => "${cur.key}", "packages" => ["${cur.key}"]]), "enabled" => true,
  "created_at" => now(), "updated_at" => now()]); App\Game\Events\Calendar::forget();`));
r = await s.call('SpecialReward.' + method(other));
php(String.raw`App\Game\Support\GameDb::table("game_events")->where("id", ${ev})->delete(); App\Game\Events\Calendar::forget();`);
check(r.status === 1 && /not on offer/.test(r.message) && !r.update_inventory, 'a package not on offer is refused', r.message);

// As the popup says: each purchase of a Ninja Emblem or an 18,800+ token package is one claim.
const order = (tokens, emblem = false) => php(String.raw`App\Models\PaymentOrder::forceCreate(["public_id" => "GJ-TESTPKG" . random_int(100, 999), "user_id" => ${userId},
  "method" => "nowpayments", "status" => "completed", "package_name" => "Test", "price_cents" => 625, "currency" => "usd", "tokens" => ${tokens},
  "grants_emblem" => ${emblem ? 'true' : 'false'}, "credited_at" => now()]);`);
order(7800);
r = await s.call('SpecialReward.' + method(cur.key));
check(r.message === 'You do not have a claim for this package.', 'a 7,800 token package gives no claim');
order(18800);
r = await s.call('SpecialReward.' + method(cur.key));
check(r.status === 1 && /added to your inventory/.test(r.message) && r.update_inventory?.add_item_id?.length === 6, 'package claimed after an 18,800 token purchase', JSON.stringify(r));
const owned = (charId, gender, key = cur.key) => {
  const rewards = JSON.parse(php(String.raw`echo json_encode(App\Game\Support\MonthlyPackage::rewards("${key}", ${gender}));`));
  return JSON.parse(php(String.raw`$inv = App\Models\Character::find(${charId})->inventory(); $out = [];
    foreach (json_decode('${JSON.stringify(rewards)}') as $r) { if (str_starts_with($r, "pet")) { $out[] = App\Models\CharacterPet::where("character_id", ${charId})->where("pet_id", (int) substr($r, 3))->exists(); continue; }
    [$c, $n] = App\Game\Support\Inventory::parse($r); $out[] = $inv->has($c, $n); } echo json_encode($out);`));
};
const gender = Number(php(String.raw`echo App\Models\Character::find(${id})->gender;`));
check(owned(id, gender).every(Boolean), 'all six rewards owned (set, weapon, hair, back item, skill, pet)');
r = await s.call('SpecialReward.' + method(cur.key));
check(/already claimed/.test(r.message) && !r.update_inventory, 'a character gets each package once');
r = await s.call('SpecialReward.' + method(other));
check(r.message === 'You do not have a claim for this package.', 'the claim is used: no second package on it');
r = await s.call('CharacterDAO.getExtraData', '', '');
check(r.result.gj_side.PackageBtn.isNew === false, '"new" mark gone after the claim');

// A second character of the same account needs a second purchase.
const altId = Number(php(String.raw`$f = App\Models\Character::where("user_id", ${userId})->where("name", "PkgAlt")->first();
  if (!$f) { $f = new App\Models\Character(); $f->forceFill(["user_id" => ${userId}, "name" => "PkgAlt", "gender" => 1, "rank" => 2, "hair" => "01_1", "face" => "01_1",
    "equipped_weapon" => 1, "equipped_body_set" => 1, "equipped_skills" => "", "inv_slots" => [], "level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10)])->save(); }
  App\Game\Support\GameDb::table("monthly_package_claims")->where("character_id", $f->id)->delete(); echo $f->id;`));
const alt = sessionFor(altId);
r = await alt.call('SpecialReward.' + method(other));
check(r.message === 'You do not have a claim for this package.', 'the claim was used by the first character');
order(0, true);
r = await alt.call('SpecialReward.' + method(other));
check(r.status === 1 && /added to your inventory/.test(r.message), 'an emblem purchase lets the second character choose another package');
check(owned(altId, 1, other).every(Boolean), 'female set for the female character');

// --- chosen at the Store checkout: claimed in the game, or mailed --------------------
const [third, fourth] = ['easter', 'april', 'may', 'june'].filter((k) => k !== cur.key && k !== other);
const panelOf = (key) => JSON.parse(php(String.raw`echo json_encode(App\Game\Support\MonthlyPackage::PACKAGES["${key}"][1]);`));
const choose = (key, delivery, charId) => php(String.raw`echo App\Game\Support\MonthlyPackage::choose(App\Models\User::find(${userId}), "${key}", "${delivery}", ${charId ? `App\\Models\\Character::find(${charId})` : 'null'});`).trim();
order(18800);
const s2 = sessionFor(id);   // (one session per account: the second character's sign-in ended the first one)
check(choose(third, 'game') === 'waiting', 'a package chosen for the game waits there');
r = await s2.call('CharacterDAO.getExtraData', '', '');
check(r.result.gj_side.PackageBtn.panel === panelOf(third) && r.result.gj_side.PackageBtn.isNew === true, 'the Package button opens the chosen package\'s popup', JSON.stringify(r.result.gj_side.PackageBtn));
r = await s2.call('SpecialReward.' + method(fourth));
check(/Your claim is for the/.test(r.message) && !r.update_inventory, 'another package is refused: the claim is for the chosen one', r.message);
r = await s2.call('SpecialReward.' + method(third));
check(r.status === 1 && /added to your inventory/.test(r.message), 'the chosen package is claimed from its popup', r.message);
r = await s2.call('CharacterDAO.getExtraData', '', '');
check(r.result.gj_side.PackageBtn.panel === cur.panel && r.result.gj_side.PackageBtn.isNew === false, 'the button goes back to the month\'s package');
order(18800);
const mailsBefore = Number(php(String.raw`echo App\Models\CharacterMail::where("character_id", ${altId})->where("title", "like", "Your % Package")->count();`));
check(choose(fourth, 'mail', altId) === 'mailed', 'a package chosen for mail is sent');
const sent = JSON.parse(php(String.raw`echo json_encode(App\Models\CharacterMail::where("character_id", ${altId})->where("title", "like", "Your % Package")->latest("id")->first()?->only(["type", "rewards"]));`));
check(sent && Number(sent.type) === 9 && sent.rewards.length === 6 && Number(php(String.raw`echo App\Models\CharacterMail::where("character_id", ${altId})->where("title", "like", "Your % Package")->count();`)) === mailsBefore + 1, 'the mail carries the six rewards', JSON.stringify(sent));
r = await sessionFor(altId).call('SpecialReward.' + method(fourth));
check(/already claimed/.test(r.message), 'a mailed package cannot be claimed again in the game', r.message);
php(String.raw`App\Models\CharacterMail::where("character_id", ${altId})->where("title", "like", "Your % Package")->delete();
  App\Game\Support\GameDb::table("monthly_package_picks")->where("user_id", ${userId})->delete();`);

php(String.raw`App\Models\PaymentOrder::where("user_id", ${userId})->where("public_id", "like", "GJ-TESTPKG%")->delete();`);
done();
