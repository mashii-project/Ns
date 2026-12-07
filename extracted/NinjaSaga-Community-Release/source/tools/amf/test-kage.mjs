// Nine Kage event (Anni9th.*): follow a Kage, its 14 missions, the Kage battle and the skill package.
//   node test-kage.mjs
import { session, check, done, php, testAccount, serverNow, dropTestNews, eventMenu } from './lib.mjs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const gold = () => Number(php(String.raw`echo App\Models\Character::find(${id})->gold;`));
const owns = (item) => php(String.raw`echo App\Models\Character::find(${id})->inventory()->hasClientId("${item}") ? 1 : 0;`).trim() === '1';
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const essences = ['item1126', 'item1127', 'item1128', 'item1129', 'item1130'];
const give = (item, n) => php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); App\Models\Character::find(${id})->inventory()->add($c, $n, ${n});`);

const backup = php(String.raw`$f = tempnam(sys_get_temp_dir(), "gj-kage"); file_put_contents($f, json_encode(App\Game\Support\GameDb::table("game_events")->where("key", "kage9th")->first())); echo $f;`).trim();
const open = (yes) => php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "kage9th")->update(["enabled" => 1, "recurrence" => "once",
  "starts_at" => now()->subHour()->toDateTimeString(), "ends_at" => ${yes ? 'now()->addDays(2)' : 'now()->subMinute()'}->toDateTimeString()]); App\Game\Events\Calendar::forget();`);
const restore = () => php(String.raw`$f = "${backup.replaceAll('\\', '/')}"; $row = json_decode(file_get_contents($f), true);
  App\Game\Support\GameDb::table("game_events")->where("id", $row["id"])->update(array_diff_key($row, ["id" => 1])); @unlink($f); App\Game\Events\Calendar::forget();`);

const testStart = serverNow();
try {
  php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 40, "xp" => App\Game\Support\Leveling::xpForLevel(40), "gold" => 0])->save();
    App\Models\User::find(${userId})->forceFill(["tokens" => 20000, "account_type" => 1, "emblem_expires_at" => null])->save();
    App\Game\Support\State::forget(${id}, "kage9th.progress"); App\Game\Support\State::forget(${id}, "event.kage9th.energy");`);
  let r;

  open(false);
  check((await s.call('Anni9th.selectKageMission', 3)).status !== 1, 'closed event refused');
  open(true);
  r = await s.call('Anni9th.kageMissionStatus');
  check(r.status === 1 && r.kage === null && r.mission.length === 0 && r.learned_kaga.length === 0, 'no Kage followed yet');
  check((await s.call('Anni9th.claimKageMissionReward', 'f1')).status !== 1, 'no claim before following');

  r = await s.call('Anni9th.selectKageMission', 3);
  check(r.status === 1 && r.kage === 'f1' && r.mission.length === 14, 'following the Hokage', r.error || '');
  const m0 = r.mission[0];
  check(m0.mission_id === 'f1' && m0.claim_status === 1 && m0.target.item_1126 === 10 && m0.reward[0] === 'gold_100000', 'first mission open', JSON.stringify(m0));
  check(r.mission[1].claim_status === 0 && r.mission[13].mission_id === 'f14', 'later missions locked');
  check((await s.call('Anni9th.selectKageMission', 1)).status !== 1, 'one Kage at a time');

  check((await s.call('Anni9th.claimKageMissionReward', 'f1')).status !== 1, 'not enough essences');
  give('item1126', 10);
  r = await s.call('Anni9th.claimKageMissionReward', 'f1');
  check(r.status === 1 && gold() === 100000 && count('item1126') === 0 && r.update_inventory.remove_item_id[0] === 'item1126_10', 'mission 1: 10 Fire essences for 100,000 gold', r.error || '');
  check(r.mission[0].claim_status === 2 && r.mission[1].claim_status === 1 && r.mission[2].claim_status === 1, 'next missions open');
  check((await s.call('Anni9th.claimKageMissionReward', 'f1')).status !== 1, 'claimed once');
  for (const e of essences) give(e, 3000);
  check((await s.call('Anni9th.claimKageMissionReward', 'f4')).status !== 1, 'missions in order');
  check((await s.call('Anni9th.claimKageMissionReward', 'e2')).status !== 1, 'only missions of the followed Kage');

  for (let i = 2; i <= 14; i++) {
    r = await s.call('Anni9th.claimKageMissionReward', 'f' + i);
    if (r.status !== 1) { check(false, 'mission f' + i, r.error); break; }
  }
  check(owns('skill888') && owns('skill889') && owns('wpn1602') && owns('set2572'), 'kinjutsu, Kage weapon and uniform earned');
  check(r.completed === true && r.learned_kaga.includes('f1'), 'Hokage learned');
  r = await s.call('Anni9th.kageMissionStatus');
  check(r.kage === 'f1' && r.completed === true, 'status says completed (the panel opens the skill package)');

  // Kage Skill Package: the advanced kinjutsu for tokens and 100 of each essence (one Kage learned).
  let t0 = tokens(); const fire0 = count('item1126');
  check((await s.call('Anni9th.upgradeKageSkillPackacge', 1)).status !== 1, 'only for a learned Kage');
  r = await s.call('Anni9th.upgradeKageSkillPackacge', 3);
  check(r.status === 1 && owns('skill913') && tokens() === t0 - 4499 && count('item1126') === fire0 - 100, 'advanced kinjutsu learned', r.error || '');
  check((await s.call('Anni9th.upgradeKageSkillPackacge', 3)).status !== 1, 'learned once');

  // Follow the next Kage: 500 tokens and 200 of each essence.
  t0 = tokens();
  r = await s.call('Anni9th.changeKageMission');
  check(r.status === 1 && r.kage === null && tokens() === t0 - 500 && r.learned_kaga.includes('f1'), 'ready for another Kage', r.error || '');
  check((await s.call('Anni9th.selectKageMission', 3)).status !== 1, 'a learned Kage cannot be followed again');
  r = await s.call('Anni9th.selectKageMission', 1);
  check(r.status === 1 && r.kage === 'e1' && r.mission[0].mission_id === 'e1' && r.mission[0].target.item_1127 === 10, 'following the Tsuchikage');
  check((await s.call('Anni9th.changeKageMission')).status !== 1, 'no change before finishing');

  // Kage battle: 10 energy, essences of the followed Kage.
  r = await s.call('Anni9th.getBattleStatus');
  check(r.status === 1 && r.result.energy === 50 && r.result.max_energy === 50 && r.result.refill_interval === 360, 'energy 50/50', JSON.stringify(r.result));
  check((await s.call('Anni9th.startBattle', 'enemy571', s.hash('x'))).status !== 1, 'bad hash refused');
  check((await s.call('Anni9th.buyBattleEnergy')).status !== 1, 'full energy cannot be bought');
  r = await s.call('Anni9th.startBattle', 'enemy571', s.hash('enemy571'));
  check(r.status === 1 && (await s.call('Anni9th.getBattleStatus')).result.energy === 40, 'battle costs 10 energy', r.error || '');
  await sleep(4500);
  const earth0 = count('item1127');
  r = await s.call('ItemDAO.getBossReward', s.hash('x'), 'enemy571', 0, ['token', 0], '1', '1', '[]', '');
  check(r.status === 1 && r.reward.includes('xp_12000') && r.reward.includes('gold_2000') && r.reward_get.filter((x) => x === 'item_1127').length >= 3
    && count('item1127') >= earth0 + 3, 'win: xp, gold, Earth essences', JSON.stringify(r));
  t0 = tokens();
  r = await s.call('Anni9th.buyBattleEnergy');
  check(r.status === 1 && tokens() === t0 - 100 && (await s.call('Anni9th.getBattleStatus')).result.energy === 50, 'energy refilled for 100 tokens');
  for (let i = 0; i < 5; i++) await s.call('Anni9th.startBattle', 'enemy571', s.hash('enemy571'));
  check((await s.call('Anni9th.startBattle', 'enemy571', s.hash('enemy571'))).status !== 1, 'no energy, no battle');
  check((await eventMenu(s)).some((e) => e.side?.panel === 'kage_menu'), 'Nine Kage in the Event Menu');
} finally {
  restore();
  dropTestNews('kage9th', testStart);
  php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();`);
}
done();
