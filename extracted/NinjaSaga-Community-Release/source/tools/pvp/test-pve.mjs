// Cooperative Hunting (PvE): AMF panel calls, rooms on pvp-server, a battle against the boss
// decided by the server engine, rewards/score, ranking, Reward Upgrade and energy.
//   node test-pve.mjs        (needs nginx, the game server and pvp-server running)
import { session, check, done, php, ensureFriend, testAccount } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';

const s = await session();
const me = String(s.charId);
const friendId = String(ensureFriend(s.charId, 20));
const { user } = testAccount();
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const count = (id, item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const energy = (id) => Number(php(String.raw`$c = App\Models\Character::find(${id}); echo App\Game\Pve\Pve::energy($c, $c->user->isPremium())["energy"];`));
const friendKey = php(String.raw`$f = App\Models\Character::find(${friendId}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();
const season = php(String.raw`echo App\Game\Pve\Pve::season();`).trim();
php(String.raw`foreach ([${me}, ${friendId}] as $id) { App\Models\Character::find($id)->forceFill(["level" => 20, "xp" => App\Game\Support\Leveling::xpForLevel(20), "rank" => 1])->save();
    App\Game\Support\State::forget($id, "pve.energy"); }
  App\Models\User::find(${userId})->forceFill(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null])->save();
  App\Game\Support\GameDb::table("pve_scores")->whereIn("character_id", [${me}, ${friendId}])->delete();`);

const clients = [];
try {
  // ---- panel data ------------------------------------------------------------------------
  let r = await s.call('SystemData.getPvEServerInit', 'en');
  check(r.status === 1 && r.pve_status === 1 && r.pvp_server.length === 1 && r.quest_list.length === 5, 'server list and five bosses', JSON.stringify(r).slice(0, 200));
  const cerberus = r.quest_list[1];
  check(cerberus.display_boss[0] === 'enemy533' && cerberus.quest_obj.map((q) => q.quest).join() === '20,21,22,23'
    && cerberus.quest_obj[1].energy.join() === '15,8', 'Cerberus: quests 20-23, energy [create, join]', JSON.stringify(cerberus.quest_obj[1]));
  check(r.character_energy === 50 && r.remain_time === 0, 'full energy (50 for free accounts)');

  // ---- rooms -------------------------------------------------------------------------------
  const A = await PvpClient.connect();
  const B = await PvpClient.connect();

  clients.push(A, B);
  check((await A.auth(s.key, 'pve')).status === 1 && (await B.auth(friendKey, 'pve')).status === 1, 'both signed in to Cooperative Hunting');
  A.send({ event: 'join_room', password: '', mode: 3, quest: 21 });
  r = await A.next('join_room');
  check(r.status === 1 && r.creator === me && r.quest === 21 && r.tb[0] === 'ene_533' && r.ta[0] === me, 'room for quest 21 (Cerberus, level 40)', JSON.stringify(r));
  const room = String(r.room_name).replace('room:', '');

  B.send({ event: 'get_room_summary' });
  r = await B.next('get_room_summary');
  check(r.room_array.some((x) => String(x.room_name) === room && x.quest === 21 && x.ta.join() === me)
    && r.char_array.some((c) => String(c.char_id) === me), 'the room is listed with its quest and members');

  B.send({ event: 'join_room', room_name: room, password: '' });
  const [ja, jb] = await Promise.all([A.next('join_room'), B.next('join_room')]);
  check(ja.characterId === friendId && jb.ta.join() === [me, friendId, ''].join() && jb.quest === 21, 'B joins the party', JSON.stringify(jb));

  A.send({ event: 'ready', data: {} });
  r = await A.next('room_chat_message');
  check(Buffer.from(r.message, 'base64').toString().includes('Ready'), 'the host waits for B to be ready');
  B.send({ event: 'ready', character_id: friendId });
  r = await A.next('ready');
  check(r.character_array.includes(friendId), 'B is ready');
  A.send({ event: 'ready', data: {} });
  const [sa, sb] = await Promise.all([A.next('battle_msg', 'join', 10000), B.next('battle_msg', 'join', 10000)]);
  check(sa.message.ta.join() === [me, friendId].join() && sa.message.tb.join() === 'ene_533', 'battle: the party against Cerberus', JSON.stringify(sa.message));
  check(energy(me) === 35 && energy(friendId) === 42, 'energy: host 15, member 8');
  void sb;

  for (const c of [A, B]) c.battle({ event: 'info', state: 'init' });
  await Promise.all([A.next('battle_msg', 'init'), B.next('battle_msg', 'init')]);
  for (const c of [A, B]) c.battle({ event: 'info', state: 'ready' });
  await Promise.all([A.next('battle_msg', 'start', 15000), B.next('battle_msg', 'start', 15000)]);
  check(true, 'battle started');

  // the clients play weapon attacks; the boss parts act on their own (server AI)
  const owner = { [me]: A, [friendId]: B };
  const parts = ['5331', '5330', '5332'];
  let finish = null, enemyTurns = 0, enemySync = false, damageToPlayers = 0;
  for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb' });
  for (let guard = 0; guard < 3000 && !finish; guard++) {
    const [ma] = await Promise.all([A.next('battle_msg', null, 10000), B.next('battle_msg', null, 10000)]);
    const m = ma.message;
    if (m.state === 'start_atb') for (const c of [A, B]) c.battle({ event: 'info', state: 'action' });
    else if (m.state === 'continue') for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb' });
    else if (m.state === 'action') {
      if (m.charType === 'enemy') {
        enemyTurns++;
        if ((m.syncData || []).some((x) => x.type === 4)) enemySync = true;
      }
      if (m.battleAction) for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish' });
      else if (m.charType === 'player') owner[m.charId].battle({ event: 'info', state: 'battle_command', charId: m.charId, targetId: parts[0], battleAction: { action: 'weapon_attack' } });
    } else if (m.state === 'battle_action') {
      if (parts.includes(String(m.charId))) damageToPlayers += Math.abs(Number(m.battleAction?.dmg) || 0);
      for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish' });
    } else if (m.state === 'battle_finish') finish = m;
  }
  check(enemyTurns > 0 && damageToPlayers > 0, 'the boss parts act and hit the party', `${enemyTurns} enemy turns, ${damageToPlayers} damage`);
  check(enemySync, 'boss HP is synced to the clients (type 4)');
  check(finish && Array.isArray(finish.winnerIDs) && finish.winnerIDs.length === 0 && JSON.stringify(finish.reward) === '{}',
    'level 20 ninjas lose to a level 40 Cerberus: no reward', JSON.stringify(finish));

  // ---- rewards (a won battle, as pvp-server reports it) -------------------------------------
  const g0 = Number(php(String.raw`echo App\Models\Character::find(${me})->gold;`));
  const m0 = ['item1028', 'item1029', 'item1030'].reduce((a, i) => a + count(me, i), 0);
  const won = JSON.parse(php(String.raw`echo json_encode(App\Game\Pve\Pve::finish("test-${Date.now()}", 21, [${me}, ${friendId}], [${me}], true));`));
  const mine = won.reward[me] || [];
  check(mine[0] === 'xp10000' && mine[1] === 'gold6000' && mine.length >= 4 && !won.reward[friendId], 'won: xp, gold and Cerberus materials for those who stayed', JSON.stringify(won));
  check(Number(php(String.raw`echo App\Models\Character::find(${me})->gold;`)) === g0 + 6000
    && ['item1028', 'item1029', 'item1030'].reduce((a, i) => a + count(me, i), 0) === m0 + mine.length - 2, 'rewards given');
  check(won.score[me] === 20, 'host score 20');

  r = await s.call('PVEService.getRankingList');
  check(r.latest_ranking_data.ranking_list[0]?.character_id === Number(me) && r.latest_ranking_data.player_own_ranking === 1 && r.latest_ranking_data.player_score === 20
    && r.reward_list[0].ranking === '1' && r.reward_list[0].reward_list[0] === 'token500', 'season ranking', JSON.stringify(r).slice(0, 240));
  void season;

  // ---- Reward Upgrade -----------------------------------------------------------------------
  php(String.raw`$i = App\Models\Character::find(${me})->inventory(); foreach (["item1028" => 15, "item1029" => 15, "item1030" => 3] as $k => $n) { [$c, $num] = App\Game\Support\Inventory::parse($k); $i->add($c, $num, $n); }
    App\Models\Character::find(${me})->forceFill(["gold" => 1000000])->save();`);
  r = await s.call('PVEService.getForgeHouseStatus');
  const dagger = r.result.reward_list.find((x) => x.target === 'wpn_1352:1');
  check(dagger && dagger.material.join() === 'item_1028:5,item_1029:5' && r.result.character_material.some((x) => x.startsWith('item_1028:')), 'Reward Upgrade list and materials', JSON.stringify(dagger));
  r = await s.call('PVEService.claimPVEForgeHouseReward', 'wpn_1352:1');
  check(r.status === 1 && count(me, 'wpn1352') === 1 && r.update_inventory.add_item_id.includes('wpn1352'), 'Cerberus Dagger made', r.error || '');
  r = await s.call('PVEService.claimPVEForgeHouseReward', 'wpn_1353:1');
  check(r.status === 1 && count(me, 'wpn1353') === 1 && count(me, 'wpn1352') === 0, 'upgraded to the Blood Dagger (base given up)', r.error || '');
  check((await s.call('PVEService.claimPVEForgeHouseReward', 'wpn_1355:1')).status !== 1, 'no upgrade without the base weapon');

  // ---- energy ---------------------------------------------------------------------------------
  const t0 = tokens();
  r = await s.call('PVEService.buyEnergy');
  check(r.status === 1 && tokens() === t0 - 70 && energy(me) === 50, 'full energy for 70 tokens');
  check((await s.call('PVEService.buyEnergy')).status !== 1, 'not when full');
  php(String.raw`App\Game\Support\State::put(${me}, "pve.energy", ["e" => 5, "at" => time() - 3700]);`);
  r = await s.call('SystemData.getPvEServerInit', 'en');
  check(r.character_energy === 15 && r.remain_time > 3400, 'energy refills 10 an hour', JSON.stringify([r.character_energy, r.remain_time]));
} finally {
  for (const c of clients) c.close();
  php(String.raw`$i = App\Models\Character::find(${me})->inventory(); foreach (["weapon" => [1352, 1353]] as $k => $ids) foreach ($ids as $n) while ($i->has($k, $n)) $i->remove($k, $n);
    App\Game\Support\GameDb::table("pve_scores")->whereIn("character_id", [${me}, ${friendId}])->delete();
    App\Models\User::find(${userId})->forceFill(["tokens" => 5000])->save();
    foreach ([${me}, ${friendId}] as $id) App\Game\Support\State::forget($id, "pve.energy");`);
}
done();
