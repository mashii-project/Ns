// Six-Element Gauntlet (GodSnap.*): the Gauntlet, stones, Aspect jutsu, God's Snap, cooldowns, stone drops.
//   node test-gauntlet.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews, eventMenu } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const owns = (item) => php(String.raw`echo App\Models\Character::find(${id})->inventory()->hasClientId("${item}") ? 1 : 0;`).trim() === '1';
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const give = (item, n) => php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); App\Models\Character::find(${id})->inventory()->add($c, $n, ${n});`);
const setGold = (n) => php(String.raw`App\Models\Character::find(${id})->forceFill(["gold" => ${n}])->save();`);
const emblem = (on) => php(String.raw`App\Models\User::find(${userId})->forceFill(["account_type" => ${on ? 2 : 1}, "emblem_expires_at" => ${on ? 'now()->addDays(5)' : 'null'}])->save();`);
const stones = ['item1144', 'item1145', 'item1146', 'item1147', 'item1148', 'item1150'];

const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-gauntlet"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->first())); echo $f;`).trim();
const open = (yes) => php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "gauntlet")->update(["enabled" => 1, "recurrence" => "once",
  "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => ${yes ? 'now()->addDays(2)' : 'now()->subMinute()'}->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
const restore = () => php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
  App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();`);

const testStart = serverNow();
try {
  php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 60, "xp" => App\Game\Support\Leveling::xpForLevel(60)])->save();
    App\Models\User::find(${userId})->forceFill(["tokens" => 30000, "account_type" => 1, "emblem_expires_at" => null])->save();
    foreach (["gauntlet.gems", "gauntlet.cooldowns", "academy.training"] as $k) App\Game\Support\State::forget(${id}, $k);`);
  let r;

  open(false);
  check((await s.call('GodSnap.buyPackage', 1)).status !== 1, 'closed event refused');
  check(JSON.parse(php(String.raw`echo json_encode(App\Game\Events\EventDrops::roll("hunting"));`)).length === 0, 'no stones outside the event');
  open(true);
  const drop = JSON.parse(php(String.raw`echo json_encode(App\Game\Events\EventDrops::roll("hunting"));`));
  check(drop.length >= 3 && drop.length <= 6 && drop.every((x) => x === 'item1145'), 'Hunting House drops 3-6 Wind Stones', JSON.stringify(drop));

  let t0 = tokens();
  r = await s.call('GodSnap.buyPackage', 1);
  check(r.status === 1 && owns('wpn1596') && tokens() === t0 - 1299 && r.stateInv?.wpn_1596 === '0,0,0,0,0,0', 'Gauntlet for 1,299 tokens', JSON.stringify(r.stateInv));
  check((await s.call('GodSnap.buyPackage', 1)).status !== 1, 'Gauntlet once');
  check((await s.reload()).stateInv?.wpn_1596 === '0,0,0,0,0,0', 'character data carries the stone slots');

  // Implant: 220 stones + gold.
  setGold(1000000);
  check((await s.call('GodSnap.upgradeWeapon', 1)).status !== 1, 'no stones, no implant');
  for (const st of stones) give(st, 800);
  r = await s.call('GodSnap.upgradeWeapon', 1);
  check(r.status === 1 && r.stateInv.wpn_1596 === '1,0,0,0,0,0' && count('item1144') === 580 && gold() === 900000 && r.update_inventory.remove_item_id[0] === 'item1144_220', 'Fire Stone implanted', r.error || '');
  check((await s.call('GodSnap.upgradeWeapon', 1)).status !== 1, 'slot filled once');

  // Aspect jutsu: free accounts train it (8 hours).
  check((await s.call('GodSnap.learnSlotSkill', 2)).status !== 1, 'Aspect needs its stone implanted');
  t0 = tokens();
  r = await s.call('GodSnap.learnSlotSkill', 1);
  check(r.status === 1 && r.result.train.remaining_time === 8 * 3600 && tokens() === t0 - 1799 && count('item1144') === 430 && !owns('skill903'), 'Aspect of Fire in training (free account)', r.error || '');
  r = await s.call('GodSnap.upgradeWeapon', 2);
  check(r.status === 1 && r.stateInv.wpn_1596 === '1,1,0,0,0,0', 'implanting while training is fine');
  check((await s.call('GodSnap.learnSlotSkill', 2)).status !== 1, 'one training at a time');
  php(String.raw`$t = App\Game\Support\State::get(${id}, "academy.training"); $t["end"] = time() - 1; App\Game\Support\State::put(${id}, "academy.training", $t);`);
  await s.call('CharacterDAO.verifyTrainingSkill', 'skill903');
  check(owns('skill903'), 'Aspect of Fire learned when the training ends');

  // Ninja Emblem: instant, 20% less.
  emblem(true);
  setGold(10000000);
  t0 = tokens();
  r = await s.call('GodSnap.buySkillPackage', 1);
  check(r.status === 1 && owns('skill902') && tokens() === t0 - 1899 && r.result.train.remaining_time === 0, 'Unstoppable Rage at once (emblem)', r.error || '');
  check((await s.call('GodSnap.unlockPower', 1)).status !== 1, "God's Snap needs every stone and Aspect");
  for (let slot = 3; slot <= 6; slot++) await s.call('GodSnap.upgradeWeapon', slot);
  for (let slot = 2; slot <= 6; slot++) await s.call('GodSnap.learnSlotSkill', slot);
  check(['skill904', 'skill905', 'skill906', 'skill907', 'skill926'].every(owns), 'all Aspects learned');
  const g0 = gold(); const c0 = count('item1150');
  r = await s.call('GodSnap.unlockPower', 1);
  check(r.status === 1 && owns('skill908') && gold() === g0 - 6000000 && count('item1150') === c0 - 70, "God's Snap unlocked", r.error || '');
  check((await s.reload()).stateInv?.wpn_1596 === '1,1,1,1,1,1', 'Gauntlet at level 6');

  // Daily cooldowns in battle.
  r = await s.call('GodSnap.updateGodSnap', '', true);
  check(r.status === 1 && r.result.GodSnapCountDown > 86000 && r.result.UnstoppableRageCountDown === 0, "God's Snap used: 24 hours", JSON.stringify(r.result));
  php(String.raw`$u = App\Game\Support\State::get(${id}, "gauntlet.cooldowns"); $u["snap"] -= 3600; App\Game\Support\State::put(${id}, "gauntlet.cooldowns", $u);`);
  r = await s.call('GodSnap.updateGodSnap', '', true);
  check(r.result.GodSnapCountDown < 86400 - 3500, 'a second use does not restart the clock');
  r = await s.call('GodSnap.updateGodSnap', '', false);
  check(r.result.UnstoppableRageCountDown > 86000, 'Unstoppable Rage used');
  r = (await s.call('CharacterDAO.getExtraData', '', '')).result;
  check(r.GodSnapCountDown > 0 && r.UnstoppableRageCountDown > 0, 'login data: cooldowns');
  check((await eventMenu(s)).some((e) => e.side?.panel === 'Popup_Gauntlet_menu'), 'the Gauntlet in the Event Menu');
} finally {
  restore();
  dropTestNews('gauntlet', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();`);
}
done();
