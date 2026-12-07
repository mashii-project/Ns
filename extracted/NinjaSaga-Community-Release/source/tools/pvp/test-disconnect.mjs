// A player drops in the middle of a battle: the server stays up, the other player wins
// and the result is recorded with the leaver.
//   node test-disconnect.mjs
import { session, check, done, php, ensureFriend } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';

const s = await session();
const me = String(s.charId);
const friendId = String(ensureFriend(s.charId, 10));
const friendKey = php(String.raw`$f = App\Models\Character::find(${friendId}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();
php(String.raw`foreach ([${me}, ${friendId}] as $id) App\Models\Character::find($id)->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "rank" => 1])->save();`);
const before = JSON.parse(php(String.raw`echo json_encode(App\Game\Support\GameDb::table("character_pvp")->where("character_id", ${friendId})->value("disconnect") ?? 0);`));

const A = await PvpClient.connect();
const B = await PvpClient.connect();
await A.auth(s.key);
await B.auth(friendKey);
A.send({ event: 'enqueue', mode: 1, charRank: 1 });
B.send({ event: 'enqueue', mode: 1, charRank: 1 });
await Promise.all([A.next('battle_msg', 'join'), B.next('battle_msg', 'join')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'init' });
await Promise.all([A.next('battle_msg', 'init'), B.next('battle_msg', 'init')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'ready' });
await Promise.all([A.next('battle_msg', 'start', 15000), B.next('battle_msg', 'start', 15000)]);
for (const [c, id] of [[A, me], [B, friendId]]) c.battle({ event: 'info', state: 'start_atb', charId: id });
await A.next('battle_msg', 'start_atb', 8000);
check(true, 'battle running');

B.close();   // the opponent's connection drops mid-battle
const finish = await A.next('battle_msg', 'battle_finish', 15000).catch(() => null);
check(finish && finish.message.winnerIDs.length === 1 && finish.message.winnerIDs[0] === me, 'the player who stayed wins', JSON.stringify(finish?.message));
const health = await fetch('http://127.0.0.1:3000/health').then((r) => r.json()).catch(() => null);
check(health && health.ok, 'pvp-server still up', JSON.stringify(health));
await new Promise((r) => setTimeout(r, 1500));
const after = JSON.parse(php(String.raw`echo json_encode(App\Game\Support\GameDb::table("character_pvp")->where("character_id", ${friendId})->value("disconnect") ?? 0);`));
check(after === before + 1, 'leaver recorded as disconnected', `${before} -> ${after}`);
A.close();
done();
