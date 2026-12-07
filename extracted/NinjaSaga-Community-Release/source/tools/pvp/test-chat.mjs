// In-game chat on pvp-server: Global, Clan, Friends PM, friend requests from the chat,
// the word filter, the rate limit, mutes and staff deletes (App\Game\Chat\Chat, src/chat.js).
//   node test-chat.mjs        (needs nginx, the game server and pvp-server running)
import { session, check, done, php } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';

const s = await session();
const me = String(s.charId);
const sessionFor = (id) => php(String.raw`$c = App\Models\Character::find(${id}); $u = App\Models\User::find($c->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $c->id])->save(); echo $g->session_key;`).trim();
// a stranger (not a friend) and a friend, each on another account
const others = JSON.parse(php(String.raw`$mine = App\Models\Character::find(${me});
  $pick = App\Models\Character::where("user_id", "!=", $mine->user_id)->whereNull("deleted_at")->orderBy("id")->limit(2)->pluck("id");
  echo json_encode($pick);`));
const [friendId, strangerId] = others.map(String);
php(String.raw`foreach ([${me}, ${friendId}, ${strangerId}] as $id) App\Models\Character::find($id)->forceFill(["level" => max(10, App\Models\Character::find($id)->level)])->save();
  App\Models\CharacterFriend::whereIn("character_id", [${me}, ${friendId}, ${strangerId}])->whereIn("friend_id", [${me}, ${friendId}, ${strangerId}])->delete();
  App\Models\FriendRequest::whereIn("from_character_id", [${me}, ${friendId}, ${strangerId}])->whereIn("to_character_id", [${me}, ${friendId}, ${strangerId}])->delete();
  App\Models\CharacterFriend::create(["character_id" => ${me}, "friend_id" => ${friendId}]); App\Models\CharacterFriend::create(["character_id" => ${friendId}, "friend_id" => ${me}]);
  App\Models\User::whereIn("id", App\Models\Character::whereIn("id", [${me}, ${friendId}, ${strangerId}])->pluck("user_id"))->update(["chat_muted_until" => null]);`);
const secret = php(String.raw`echo config("game.pvp.internal_secret");`).trim();
const internal = (action, body) => fetch(`http://127.0.0.1:3000/internal/chat/${action}`, {
  method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Internal-Secret': secret }, body: JSON.stringify(body) });

const clients = [];
async function chatClient(key) {
  const c = await PvpClient.connect();
  clients.push(c);
  c.send({ event: 'auth', sessionKey: key, place: 'chat' });
  const a = await c.next('auth');
  const hello = a.status === 1 ? await c.next('chat_hello') : null;
  return { c, a, hello };
}
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
// forget what already arrived of these events (each check waits for a fresh one)
const drain = (events) => { for (const c of clients) c.inbox = c.inbox.filter((m) => !events.includes(m.event)); };

try {
  const A = await chatClient(s.key);
  check(A.a.status === 1 && A.hello.me.id === Number(me) && A.hello.maxLength === 150, 'signed in to the chat', JSON.stringify(A.hello));
  const bad = await chatClient('0'.repeat(32));
  check(bad.a.status === 0, 'a bad session key is refused');
  const F = await chatClient(sessionFor(friendId));
  const X = await chatClient(sessionFor(strangerId));
  check(F.a.status === 1 && X.a.status === 1, 'friend and stranger signed in');
  drain(['chat_online']);
  A.c.send({ event: 'chat_online' });
  const online = await A.c.next('chat_online');
  check(online.count >= 3, 'online count', JSON.stringify(online));

  // global: everyone sees it, the word filter masks
  A.c.send({ event: 'chat_send', channel: 'global', text: 'hello <b>ninjas</b> you shit' });
  const [ga, gx] = await Promise.all([A.c.next('chat_msg'), X.c.next('chat_msg')]);
  check(ga.text === gx.text && ga.text === 'hello b ninjas /b you ****' && ga.from.id === Number(me) && ga.id > 0, 'global message for all, filtered', ga.text);
  check(php(String.raw`echo App\Game\Support\GameDb::table("chat_messages")->where("id", ${ga.id})->value("text");`).trim() === ga.text, 'stored for moderation');

  // too fast
  A.c.send({ event: 'chat_send', channel: 'global', text: 'again' });
  const fast = await A.c.next('chat_notice');
  check(/too fast/.test(fast.text), 'rate limit', fast.text);

  // history of global
  X.c.send({ event: 'chat_open', channel: 'global' });
  const hist = await X.c.next('chat_history');
  check(hist.messages.some((m) => m.id === ga.id), 'global history');

  // private message: friends only
  await wait(1300);
  drain(['chat_msg']);
  A.c.send({ event: 'chat_send', channel: 'pm', to: Number(friendId), text: 'psst' });
  const [pa, pf] = await Promise.all([A.c.next('chat_msg'), F.c.next('chat_msg')]);
  check(pa.channel === 'pm' && pf.text === 'psst' && pf.to === Number(friendId), 'PM reaches the friend');
  const strangerGot = await X.c.next('chat_msg', null, 800).then(() => true, () => false);
  check(!strangerGot, 'nobody else sees a PM');
  await wait(1300);
  A.c.send({ event: 'chat_send', channel: 'pm', to: Number(strangerId), text: 'hi' });
  check(/only message your friends/.test((await A.c.next('chat_notice')).text), 'no PM to a non-friend');
  F.c.send({ event: 'chat_open', channel: 'pm', with: Number(me) });
  const ph = await F.c.next('chat_history');
  check(ph.channel === 'pm' && ph.messages.some((m) => m.text === 'psst'), 'PM history');

  // friends list with online flags
  A.c.send({ event: 'chat_friends' });
  const fl = await A.c.next('chat_friends');
  check(fl.friends.length === 1 && fl.friends[0].id === Number(friendId) && fl.friends[0].online === true, 'friend list, online', JSON.stringify(fl));

  // add a friend from the chat; the other side accepts with its own "+"
  await wait(1300);
  A.c.send({ event: 'chat_add_friend', target: Number(strangerId) });
  const sent = await A.c.next('chat_notice');
  const req = await X.c.next('chat_friend_request');
  check(/request sent/i.test(sent.text) && req.from.id === Number(me), 'friend request from the chat', sent.text);
  X.c.send({ event: 'chat_add_friend', target: Number(me) });
  const acc = await X.c.next('chat_notice');
  const told = await A.c.next('chat_notice');
  check(/now friends/i.test(acc.text) && /accepted/.test(told.text), 'accepted from the chat', acc.text + ' / ' + told.text);
  await wait(1300);
  drain(['chat_msg']);
  X.c.send({ event: 'chat_send', channel: 'pm', to: Number(me), text: 'thanks' });
  check((await A.c.next('chat_msg')).text === 'thanks', 'new friends can PM at once');

  // staff: mute (applies at once) and delete
  php(String.raw`$u = App\Models\Character::find(${strangerId})->user; $u->forceFill(["chat_muted_until" => now()->addHour()])->save();`);
  await internal('refresh', { characterId: Number(strangerId) });
  await wait(1500);
  X.c.send({ event: 'chat_send', channel: 'global', text: 'can you hear me' });
  check(/muted/.test((await X.c.next('chat_notice')).text), 'a muted player cannot write');
  await internal('delete', { id: ga.id });
  const del = await F.c.next('chat_delete');
  check(del.id === ga.id, 'a deleted message is taken off every chat');

  // clan chat needs a clan
  await wait(1300);
  drain(['chat_msg', 'chat_notice']);
  F.c.send({ event: 'chat_send', channel: 'clan', text: 'clan?' });
  const clanNote = await Promise.race([F.c.next('chat_notice', null, 2000).catch(() => null), F.c.next('chat_msg', null, 2000).catch(() => null)]);
  check(clanNote !== null, 'clan chat answers (a notice without a clan, the message with one)', JSON.stringify(clanNote));
} finally {
  for (const c of clients) c.close();
  php(String.raw`App\Models\User::whereIn("id", App\Models\Character::whereIn("id", [${me}, ${friendId}, ${strangerId}])->pluck("user_id"))->update(["chat_muted_until" => null]);
    App\Models\CharacterFriend::whereIn("character_id", [${me}, ${strangerId}])->whereIn("friend_id", [${me}, ${strangerId}])->delete();`);
}
done();
