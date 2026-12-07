// PvP server stage B: a full 1v1 quick-match battle decided by the server engine.
// Two emulated clients answer the turn protocol like the Flash client (weapon attacks).
//   node test-battle.mjs
import { session, check, done, php, ensureFriend } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';

const s = await session();
const friendId = String(ensureFriend(s.charId, Number(s.char.character_level)));
const friendKey = php(String.raw`$f = App\Models\Character::find(${friendId}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();
const me = String(s.charId);
// level 10: the lowest Live PvP level, keeps the fight short
php(String.raw`foreach ([${s.charId}, ${friendId}] as $id) App\Models\Character::find($id)->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "rank" => 1])->save();`);
// both bring a pet (pets act on their own turns; their ids never match a character id)
const petIds = JSON.parse(php(String.raw`$out = [];
  foreach ([${s.charId}, ${friendId}] as $id) { App\Models\CharacterPet::where("character_id", $id)->update(["equipped" => false]);
    $p = App\Models\CharacterPet::create(["character_id" => $id, "pet_id" => 1, "name" => "Keiko", "level" => 10, "skills" => "0,1", "equipped" => true]); $out[] = $p->id; }
  echo json_encode($out);`).trim());
check(petIds.every((id) => id > 100000000), 'pet ids are apart from character ids', petIds.join(','));

const A = await PvpClient.connect();
const B = await PvpClient.connect();
await A.auth(s.key);
await B.auth(friendKey);
const clients = { [me]: A, [friendId]: B, [petIds[0]]: A, [petIds[1]]: B };

A.send({ event: 'enqueue', mode: 1, charRank: 1 });
B.send({ event: 'enqueue', mode: 1, charRank: 1 });
await Promise.all([A.next('battle_msg', 'join'), B.next('battle_msg', 'join')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'init' });
await Promise.all([A.next('battle_msg', 'init'), B.next('battle_msg', 'init')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'ready' });
await Promise.all([A.next('battle_msg', 'start', 15000), B.next('battle_msg', 'start', 15000)]);
check(true, 'battle started');

// both clients play: every message both get; the turn owner answers commands
const states = (m) => m.message?.state;
let finish = null, turns = 0, sawRound = false, damage = 0, petTurns = 0;
for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb', charId: c === A ? me : friendId });
for (let guard = 0; guard < 2000 && !finish; guard++) {
  const [ma, mb] = await Promise.all([A.next('battle_msg', null, 8000), B.next('battle_msg', null, 8000)]);
  if (JSON.stringify(ma.message) !== JSON.stringify(mb.message)) { check(false, 'both clients get the same battle message', states(ma) + ' / ' + states(mb)); break; }
  const m = ma.message;
  switch (m.state) {
    case 'start_atb':
      for (const c of [A, B]) c.battle({ event: 'info', state: 'action', charId: c === A ? me : friendId });
      break;
    case 'action':
      turns++;
      if (m.charType === 'pet') petTurns++;
      if (m.roundObj) sawRound = true;
      if (!m.battleAction) {
        const owner = clients[m.charId];
        const target = clients[m.charId] === A ? friendId : me;
        owner.battle({ event: 'info', state: 'battle_command', charId: m.charId, targetId: target, battleAction: { action: 'weapon_attack' } });
      } else {
        for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish', charId: c === A ? me : friendId, char_dead: false });
      }
      break;
    case 'battle_action':
      damage += Math.abs(Number(m.battleAction?.dmg) || 0);
      for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish', charId: c === A ? me : friendId, char_dead: false });
      break;
    case 'continue':
      for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb', charId: c === A ? me : friendId });
      break;
    case 'battle_finish':
      finish = m;
      break;
    default:
  }
}
check(sawRound, 'turns come with a round object (buffs, cooldowns)');
check(petTurns > 0, 'pets take turns', `${petTurns} pet turns`);
check(damage > 0, 'weapon attacks deal damage', `total ${damage} over ${turns} turns`);
check(finish && finish.winnerIDs?.length === 1, 'battle finishes with one winner', JSON.stringify(finish));
A.close(); B.close();
php(String.raw`App\Models\CharacterPet::whereIn("id", [${petIds.join(',')}])->delete();`);
done();
