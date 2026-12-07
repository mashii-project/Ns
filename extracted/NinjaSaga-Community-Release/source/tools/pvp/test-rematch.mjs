// Rematch after a quick match: both agree -> a second battle starts at once; going back
// to the lobby ends the offer for the other player.
//   node test-rematch.mjs
import { session, check, done, php, ensureFriend } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';
import { playBattle } from './play.mjs';

const s = await session();
const me = String(s.charId);
const foe = String(ensureFriend(s.charId, 10));
const foeKey = php(String.raw`$f = App\Models\Character::find(${foe}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();
php(String.raw`foreach ([${me}, ${foe}] as $id) App\Models\Character::find($id)->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "rank" => 1])->save();
  App\Models\CharacterPet::whereIn("character_id", [${me}, ${foe}])->update(["equipped" => false]);`);
const battles = () => Number(php(String.raw`echo App\Game\Support\GameDb::table("pvp_battles")->count();`));

const A = await PvpClient.connect();
const B = await PvpClient.connect();
await A.auth(s.key);
await B.auth(foeKey);
const clients = { [me]: A, [foe]: B };
A.send({ event: 'enqueue', mode: 1, charRank: 1 });
B.send({ event: 'enqueue', mode: 1, charRank: 1 });
await Promise.all([A.next('battle_msg', 'join'), B.next('battle_msg', 'join')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'init' });
await Promise.all([A.next('battle_msg', 'init'), B.next('battle_msg', 'init')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'ready' });
await Promise.all([A.next('battle_msg', 'start', 15000), B.next('battle_msg', 'start', 15000)]);
const n0 = battles();
let r = await playBattle(A, B, clients, me, foe);
check(r.finish?.winnerIDs?.length === 1, 'first battle finished', JSON.stringify(r.finish));

// both press "yes"
A.battle({ event: 'info', state: 'reset' });
A.battle({ event: 'info', state: 'ready' });
const told = await B.next('battle_msg', 'ready', 5000).catch(() => null);
check(told && told.message.userId === Number(me), 'the other player sees the rematch request');
B.battle({ event: 'info', state: 'reset' });
B.battle({ event: 'info', state: 'ready' });
const toldA = await A.next('battle_msg', 'ready', 5000).catch(() => null);
check(toldA && toldA.message.userId === Number(foe), 'and the first one sees the answer');
const [sa, sb] = await Promise.all([A.next('battle_msg', 'start', 15000).catch(() => null), B.next('battle_msg', 'start', 15000).catch(() => null)]);
check(sa && sb && sa.message.bgNum === sb.message.bgNum, 'rematch starts for both');
r = await playBattle(A, B, clients, me, foe);
check(r.finish?.winnerIDs?.length === 1, 'rematch battle finished');
await new Promise((res) => setTimeout(res, 1500));
check(battles() === n0 + 2, 'both battles recorded');

// one goes back to the lobby: the offer ends
B.send({ event: 'join_room', room_name: 'lobby' });
const left = await A.next('leave_room', null, 5000).catch(() => null);
check(left && String(left.character_id) === foe, 'leaving ends the rematch offer');
A.battle({ event: 'info', state: 'ready' });
const again = await A.next('battle_msg', 'start', 3000).then(() => true, () => false);
check(!again, 'no rematch without the other player');
A.close(); B.close();
done();
