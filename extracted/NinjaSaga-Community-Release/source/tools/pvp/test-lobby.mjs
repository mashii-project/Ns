// PvP server stage A: sign-in, lobby chat, online count, quick match pairing, load phases.
//   node test-lobby.mjs        (needs nginx, the game server and pvp-server running)
import { session, check, done, php, ensureFriend } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';

const s = await session();
// Live PvP opens at level 10 (pvp-server config.minLevel); earlier suites may leave a fresh level 1 tester.
php(String.raw`App\Models\Character::find(${s.charId})->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10)])->save();`);
const friendId = ensureFriend(s.charId, 10);
const friendKey = php(String.raw`$f = App\Models\Character::find(${friendId}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();

const a = await PvpClient.connect();
const b = await PvpClient.connect();
let r = await a.auth('0'.repeat(32));
check(r.status === 0, 'bad session key refused');
const a2 = await PvpClient.connect();
r = await a2.auth(s.key);
check(r.status === 1, 'player A signed in');
r = await b.auth(friendKey);
check(r.status === 1, 'player B signed in');

a2.send({ event: 'system_get_user' });
r = await a2.next('system_get_user');
check(r.users >= 2, 'online count includes both', JSON.stringify(r));   // other live players may be online

a2.send({ event: 'room_chat_message', message: Buffer.from('Fake Name: hello arena').toString('base64') });
r = await b.next('room_chat_message');
const text = Buffer.from(r.message, 'base64').toString();
check(text.endsWith(': hello arena') && !text.startsWith('Fake Name'), 'lobby chat reaches B with the real name', text);

// private room from the room list: the Arena joins with the id after "room:"
a2.send({ event: 'join_room', password: '', mode: 1 });
r = await a2.next('join_room');
const roomName = String(r.room_name);
b.send({ event: 'get_room_summary' });
r = await b.next('get_room_summary');
const listed = r.room_array.find((x) => x.room_name === roomName);
check(listed && roomName.startsWith('room:') && r.char_array.some((c) => String(c.char_id) === String(s.charId)), 'the room is listed as room:<id> with its host', JSON.stringify(r).slice(0, 200));
b.send({ event: 'join_room', room_name: roomName.split(':')[1], password: '' });
const [ra, rb] = await Promise.all([a2.next('join_room'), b.next('join_room')]);
check(ra.status === 1 && rb.status === 1 && String(rb.characterId) === String(friendId), 'B joins it from the list');
for (const c of [a2, b]) c.send({ event: 'join_room', room_name: 'lobby' });
await Promise.all([a2.next('join_room'), b.next('join_room')]);

// quick match 1v1
a2.send({ event: 'enqueue', mode: 1, charRank: 1 });
b.send({ event: 'enqueue', mode: 1, charRank: 1 });
const [ja, jb] = await Promise.all([a2.next('battle_msg', 'join'), b.next('battle_msg', 'join')]);
const ids = [...ja.message.ta, ...ja.message.tb].map(String).sort();
check(ids.join() === [String(s.charId), String(friendId)].sort().join(), 'quick match pairs A and B', JSON.stringify(ja.message));
check(JSON.stringify(jb.message) === JSON.stringify(ja.message), 'both get the same teams');

a2.battle({ event: 'info', state: 'init' });
b.battle({ event: 'info', state: 'init' });
await Promise.all([a2.next('battle_msg', 'init'), b.next('battle_msg', 'init')]);
check(true, 'init after both loaded the characters');
a2.battle({ event: 'info', state: 'ready' });
b.battle({ event: 'info', state: 'ready' });
const [sa] = await Promise.all([a2.next('battle_msg', 'start'), b.next('battle_msg', 'start')]);
check(sa.message.bgNum >= 1, 'start with a background', JSON.stringify(sa.message));

b.close();
r = await a2.next('leave_room');
check(String(r.character_id) === String(friendId), 'A is told when B leaves');

a.close(); a2.close();
done();
