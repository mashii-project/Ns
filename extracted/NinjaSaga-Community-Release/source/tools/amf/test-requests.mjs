// Request Inbox: asking friends for items, sending gifts, collecting them (daily caps).
//   node test-requests.mjs
import { session, sessionFor, ensureFriend, extraCharacter, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const me = s.charId;
const friendId = ensureFriend(me);
const F = sessionFor(friendId);
const stranger = extraCharacter('tester_stranger', 'Stranger');
php(String.raw`App\Game\Support\GameDb::table("game_requests")->whereIn("receiver_id", [${me}, ${friendId}])->orWhereIn("sender_id", [${me}, ${friendId}])->delete();
  App\Game\Support\State::forget(${me}, "requests.claimed." . App\Game\Support\GameRequests::day());
  App\Game\Support\State::forget(${friendId}, "requests.claimed." . App\Game\Support\GameRequests::day());
  App\Game\Support\GameDb::table("game_events")->where("key", "halloween2016")->update(["enabled" => true, "rule" => json_encode(["from" => "01-01", "to" => "12-31"])]);
  App\Game\Events\Calendar::forget();`);
const send = (from, type, data, to) => php(String.raw`try { echo App\Game\Support\GameRequests::send(App\Models\Character::find(${from}), "${type}", "${data}", [${to.join(',')}]); }
  catch (App\Game\Amf\GameError $e) { echo "ERR " . $e->getMessage(); }`).trim();
const count = (id, cat, item) => Number(php(String.raw`echo App\Models\Character::find(${id})->inventory()->count("${cat}", ${item});`));
let r;

// --- asking for an item (Halloween Trick or Treat) ----------------------------------
check(send(me, 'request_item', 'item_1026', [friendId]) === '1', 'ask a friend for a Gold Pumpkin Treat');
check(send(me, 'request_item', 'item_1026', [friendId]) === '0', 'once per friend, type and day');
check(send(me, 'request_item', 'item_1026', [stranger]).startsWith('ERR'), 'only friends can be asked');
check(send(me, 'request_item', 'item_9999', [friendId]).startsWith('ERR'), 'only listed items can be asked for');
check(send(me, 'easter_bunny', '', [friendId]).startsWith('ERR'), 'unknown request types refused');

r = await F.call('FacebookService.getRequestList', '');
const ask = r.requests?.find((q) => q.friend_uid === String(me));
check(r.status === 1 && ask?.controller === 'ask' && ask.request_type === 'request_item' && ask.item_id === 'item_1026', 'friend sees the request', JSON.stringify(ask));
r = await F.call('RequestIndexService.acceptGift', ask, 'TestFriend', 'en');
check(r.status === 1 && r.reward === '', 'friend sends it (free)');
r = await s.call('FacebookService.getRequestList', '');
const gift = r.requests?.find((q) => q.friend_uid === String(friendId) && q.controller === 'confirm');
check(gift?.item_id === 'item_1026', 'the treat waits in my inbox', JSON.stringify(r.requests));
const gold0 = count(me, 'material', 1026);
r = await s.call('RequestIndexService.acceptGift', gift, 'Tester', 'en');
check(r.status === 1 && r.reward === 'item_1026' && count(me, 'material', 1026) === gold0 + 1, 'treat collected');
check((await s.call('RequestIndexService.acceptGift', gift, 'Tester', 'en')).status !== 1, 'a request is collected once');

// --- battle hearts from friends --------------------------------------------------------
await s.call('HalloweenEvent2016.startBattle', 'enemy534', s.hash('enemy534'));
const h0 = (await s.call('HalloweenEvent2016.getBattleStatus')).result.remain_heart;
check(send(me, 'battle_heart', '', [friendId]) === '1', 'ask for a Battle Heart');
r = await F.call('FacebookService.getRequestList', '');
await F.call('RequestIndexService.acceptGift', r.requests.find((q) => q.request_type === 'battle_heart'), 'TestFriend', 'en');
r = await s.call('FacebookService.getRequestList', '');
await s.call('RequestIndexService.acceptGift', r.requests.find((q) => q.request_type === 'battle_heart'), 'Tester', 'en');
check((await s.call('HalloweenEvent2016.getBattleStatus')).result.remain_heart === h0 + 1, 'a heart from a friend', String(h0));

// --- daily gifts --------------------------------------------------------------------------------
r = await s.call('CharacterDAO.getExtraData', '', '');
check(Array.isArray(r.result.dailygift_gift_list) && r.result.dailygift_gift_list.includes('3'), 'gift choices sent to the client');
check((await F.call('FriendReward.getDailygiftStatus')).status === 1, 'gift popup opens');
check((await F.call('GiftService.createGiftRecord', 'daily_gift_bag', 24)).status !== 1, 'token/gold gifts cannot be chosen');
r = await F.call('GiftService.createGiftRecord', 'daily_gift_bag', 3);
check(r.status === 1 && r.record_id, 'gift chosen');
check(send(friendId, 'daily_gift_bag', 'nope', [me]).startsWith('ERR'), 'gift needs its record');
check(send(friendId, 'daily_gift_bag', r.record_id, [me]) === '1', 'gift sent');
check(send(friendId, 'daily_gift_bag', r.record_id, [me]).startsWith('ERR'), 'a gift record is used once');
r = await s.call('FacebookService.getRequestList', '');
const bag = r.requests.find((q) => q.request_type === 'daily_gift_bag');
check(bag?.controller === 'confirm' && bag.gift_type === '3', 'gift waiting', JSON.stringify(bag));
const kari0 = count(me, 'material', 635);
r = await s.call('RequestIndexService.acceptGiftAll', '', 'battle_heart,request_item,daily_gift_bag', 'Tester', 'en');
check(r.status === 1 && r.rewards === 'item_635' && count(me, 'material', 635) === kari0 + 1 && r.request.length === 0, 'collect all: Crystal of Kari', JSON.stringify(r));

// --- ignoring and the daily cap ----------------------------------------------------------------
send(friendId, 'request_item', 'item_635', [me]);
r = await s.call('FacebookService.getRequestList', '');
check(r.requests.length === 1, 'a new ask arrived');
r = await s.call('RequestIndexService.ignoreGift', r.requests[0], 'Tester', 'en');
check(r.status === 1 && (await s.call('FacebookService.getRequestList', '')).requests.length === 0, 'ignored request gone');
php(String.raw`App\Game\Support\State::put(${me}, "requests.claimed." . App\Game\Support\GameRequests::day(), ["request_item" => 20]);
  App\Game\Support\GameDb::table("game_requests")->insert(["sender_id" => ${friendId}, "receiver_id" => ${me}, "type" => "request_item", "data" => "item635",
    "controller" => "confirm", "day" => "2000-01-01", "created_at" => now(), "expires_at" => now()->addDay()]);`);
r = await s.call('FacebookService.getRequestList', '');
check(r.remain.request_item === 0, 'remain shows the daily cap');
check((await s.call('RequestIndexService.acceptGift', r.requests[0], 'Tester', 'en')).status !== 1, 'daily cap reached: no more today');
r = await s.call('RequestIndexService.ignoreGiftAll', '', 'request_item', 'Tester', 'en');
check(r.status === 1 && r.request.length === 0, 'ignore all');

php(String.raw`App\Game\Support\GameDb::table("game_events")->where("key", "halloween2016")->update(["rule" => json_encode(config("events.halloween2016.rule"))]); App\Game\Events\Calendar::forget();`);
done();
