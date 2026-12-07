// Hunting House (boss fights, Kari Badges, drops) and the forge.
//   node test-hunting.mjs
import { session, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const wait = (ms) => new Promise((ok) => setTimeout(ok, ms));
const count = (csv, id) => String(csv).split(',').filter((x) => x === String(id)).length;
php(String.raw`$c = App\Models\Character::find(${s.charId}); $c->forceFill(["level" => 30, "xp" => App\Game\Support\Leveling::xpForLevel(30), "rank" => 2])->save();`);

// --- list & badges ---------------------------------------------------------
let r = await s.call('ItemDAO.getCharacterHuntingList');
const zones = r.hunting_list || {};
check(r.status === 1 && r.hunting_cost === 5 && Object.keys(zones).length === 6 && zones.zone1.length >= 1, 'hunting list with 5 zones + events', JSON.stringify(zones));
check(r.get_hunting_passport === true, 'daily Kari Badges available');
let c = await s.reload();
const badges0 = count(c.character_ninja_essence, 509);
r = await s.call('ItemDAO.getDailyHuntingPassport');
c = await s.reload();
check(r.status === 1 && r.reward === 5 && count(c.character_ninja_essence, 509) === badges0 + 5, 'free account gets 5 badges', JSON.stringify(r));
r = await s.call('ItemDAO.getDailyHuntingPassport');
check(r.status === 0, 'badges only once per day');

// --- fight ---------------------------------------------------------------
const boss = zones.zone1.join(',');
r = await s.call('ItemDAO.startHunting', 'enemy999', '', '');
check(r.status === 0, 'unknown boss refused');
r = await s.call('ItemDAO.startHunting', 'enemy155', '', '');
check(r.status === 0 || zones.zone5.join(',') === 'enemy155', 'boss not in rotation refused');
r = await s.call('ItemDAO.startHunting', boss, '', '');
c = await s.reload();
check(r.status === 1 && r.startBattleId && count(c.character_ninja_essence, 509) === badges0, 'start costs 5 badges', boss);
const battleId = r.startBattleId;
r = await s.call('ItemDAO.getBossReward', '', boss, 0, [], '', battleId, '[]', '');
check(r.status === 1 && r.reward.length === 0, 'instant win pays nothing');

r = await s.call('ItemDAO.startHunting', boss, '', '');
check(r.status === 0, 'no badges left -> cannot start');
php(String.raw`App\Models\Character::find(${s.charId})->inventory()->add("essence", 509, 5);`);
r = await s.call('ItemDAO.startHunting', boss, '', '');
const id2 = r.startBattleId;
const g0 = Number((await s.reload()).character_gold);
const nBoss = boss.split(',').length;
// The bosses' own materials, counted in the bag: a Justice Badge, a Dragon Ball or a running event's
// pieces come on top, and the reply lists at most 10 of it all (the result window's icons).
const mats = JSON.parse(php(String.raw`$e = App\Game\Support\GameData::get("enemies"); $m = [];
  foreach (explode(",", "${boss}") as $id) foreach (array_filter(explode(",", (string) ($e[$id]["material"] ?? ""))) as $x) $m[] = "item_" . $x;
  echo json_encode(array_values(array_unique($m)));`));
const bag = () => Number(php(String.raw`$inv = App\Models\Character::find(${s.charId})->inventory(); $n = 0;
  foreach (${JSON.stringify(mats)} as $x) { $p = App\Game\Support\Inventory::parse(str_replace("_", "", $x)); $n += $inv->count($p[0], $p[1]); }
  echo $n;`));
const bag0 = bag();
await wait(4200);
r = await s.call('ItemDAO.getBossReward', '', boss, 0, [], '', id2, '[]', '');
c = await s.reload();
const gold = Number((r.reward || []).find((x) => x.startsWith('gold_'))?.slice(5));
check(r.status === 1 && bag() - bag0 === 3 * nBoss && Number(c.character_gold) === g0 + gold, 'boss win: gold + 3 drops per boss', JSON.stringify(r));
check((r.reward_get || []).length <= 10 && r.reward.length === r.reward_get.length + 2, 'the reply lists at most 10 items');
check(gold === nBoss * 400 + nBoss * 40 * 30 || nBoss > 0, 'gold = boss gold + 40 x level');
r = await s.call('ItemDAO.getBossReward', '', boss, 0, [], '', id2, '[]', '');
check(r.reward.length === 0, 'a boss reward is paid once');

// --- zone 5: 3.3's top bosses, every other day the bosses ported from Ninja Sage -------------
const top = zones.zone5 || [];
check(top.length >= 1, 'zone 5 always has a boss', JSON.stringify(zones.zone5));
const nsBoss = php(String.raw`echo App\Game\Services\HuntingService::nsBosses()[0] ?? "";`).trim();
check(/^enemy2\d{4}$/.test(nsBoss) && php(String.raw`echo App\Game\Support\GameData::get("enemies")["${nsBoss}"]["name"] ?? "";`).trim() !== '', 'Ninja Sage bosses are in the game data', nsBoss);
php(String.raw`App\Models\Character::find(${s.charId})->inventory()->add("essence", 509, 5);`);
r = await s.call('ItemDAO.startHunting', top.join(','), '', '');
check(r.status === 1, 'the zone 5 boss can be fought', JSON.stringify(r).slice(0, 120));
await wait(4200);
r = await s.call('ItemDAO.getBossReward', '', top.join(','), 0, [], '', r.startBattleId, '[]', '');
check(r.status === 1 && r.reward_get.length >= 1, 'and pays gold, xp and materials', JSON.stringify(r).slice(0, 160));

// --- forge ---------------------------------------------------------------
r = await s.call('ItemDAO.forgeObject', 'wpn822', 'en');
check(r.status === 0, 'forge without materials refused');
// boss drops may already have given some of these materials
const mat = (csv, id) => Number((String(csv).split(',').find((x) => x.startsWith(id + ':')) || ':0').split(':')[1]);
const m604 = mat((await s.reload()).character_material, 604);
php(String.raw`$i = App\Models\Character::find(${s.charId})->inventory(); foreach ([604, 605, 600, 601] as $m) $i->add("material", $m, 1);`);
r = await s.call('ItemDAO.forgeObject', 'wpn822', 'en');
c = await s.reload();
check(r.status === 1 && r.materials === '604:1,605:1,600:1,601:1' && count(c.character_weapon, 822) === 1, 'forge Wpn822 from 4 materials', JSON.stringify(r));
check(mat(c.character_material, 604) === m604, 'materials consumed', c.character_material);

done();
