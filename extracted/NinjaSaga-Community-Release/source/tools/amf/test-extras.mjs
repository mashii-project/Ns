// Smaller calls: Special Jounin class change, Seal Reel, damage reports, options, the
// Invite Friends shop (Friendship Kunai) and the Halloween request check.
//   node test-extras.mjs
import { session, ensureFriend, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const userId = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("id");`));
php(String.raw`App\Models\User::where("username", "${user}")->update(["tokens" => 3000, "account_type" => 1, "emblem_expires_at" => null]);`);
const tokens = () => Number(php(String.raw`echo App\Models\User::find(${userId})->tokens;`));
const charField = (f) => php(String.raw`echo App\Models\Character::find(${id})->${f};`).trim();
let r;

// --- Special Jounin class change ------------------------------------------------------
check((await s.call('CharacterDAO.SJClassChange', 2)).status !== 1, 'only Special Jounin with a class');
php(String.raw`App\Models\Character::find(${id})->forceFill(["rank" => 6, "control" => 1, "level" => 60, "xp" => App\Game\Support\Leveling::xpForLevel(60)])->save();`);
check((await s.call('CharacterDAO.SJClassChange', 1)).status !== 1, 'same class refused');
r = await s.call('CharacterDAO.SJClassChange', 3);
check(r.status === 1 && charField('control') === '3' && tokens() === 1000, 'class changed for 2,000 tokens (free account)', String(tokens()));
check((await s.call('CharacterDAO.SJClassChange', 4)).status !== 1, 'not enough tokens');

// --- Seal Reel in special-HP battles -----------------------------------------------------
php(String.raw`App\Models\User::find(${userId})->forceFill(["tokens" => 500])->save();`);
check((await s.call('CharacterDAO.payMinigame', 774)).status !== 1, 'no Seal Reel outside a battle');
php(String.raw`App\Game\Support\BattleGuard::start(App\Models\Character::find(${id}), "event", "test:0");`);
check((await s.call('CharacterDAO.payMinigame', 775)).status !== 1, 'only the Seal Reel');
r = await s.call('CharacterDAO.payMinigame', 774);
check(r.status === 1 && tokens() === 480, 'Seal Reel bought for 20 tokens');
php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("item774"); App\Models\Character::find(${id})->inventory()->add($c, $n, 1);`);
const reels = () => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("item774"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const before = reels();
r = await s.call('EasterFestival.sendBattleEvent', '774', s.hash(s.key + ',774'));
check(r.status === 1 && reels() === before - 1, 'Seal Reel from the bag used', `${before} -> ${reels()}`);

// --- reports, notices, options ---------------------------------------------------------------
r = await s.call('CharacterDAO.makeBattleBetter', 3, 'msn1', 99999, String(id), 'enemy1', 500, s.hash('3' + 'msn1' + '99999' + String(id) + 'enemy1' + '500'));
check(r.status === 1 && php(String.raw`echo App\Game\Support\State::get(${id}, "anticheat.damage_reports", 0);`).trim() === '1', 'damage report logged');
check((await s.call('CharacterDAO.AccRegTutNoticeRead')).status === 1, 'notice read');
r = await s.call('OptionData.setOption', 2, 0.5, 0.8);
check(r.status === 1 && JSON.parse(php(String.raw`echo json_encode(App\Game\Support\State::get(${id}, "options"));`)).music === 2, 'options saved');
check((await s.call('CharacterManagement.recoverCharacter', id)).status === 1, 'recover answers');
check((await s.call('ReportService.pvpTimeLog', 'responsetime', 120)).status === 1, 'pvp time log accepted');

// --- Invite Friends shop ---------------------------------------------------------------------------
php(String.raw`App\Game\Support\State::userPut(${userId}, App\Game\Services\InviteService::KUNAI, 0);`);
r = await s.call('FacebookService.getInviteRecord');
check(r.status === 1 && r.friendship_kunai === 0 && r.reward_list.length === 5 && r.reward_list[0].rewardId === 'back_811', 'invite shop listed', JSON.stringify(r.reward_list[0]));
check((await s.call('FacebookService.claimInviteReward', s.hash('back_811'), 'back_811', 'en')).status !== 1, 'no kunai, no reward');
php(String.raw`App\Game\Services\InviteService::addKunai(${userId}, 12);`);
check((await s.call('FacebookService.claimInviteReward', s.hash('back_999'), 'back_999', 'en')).status !== 1, 'only shop rewards');
r = await s.call('FacebookService.claimInviteReward', s.hash('back_811'), 'back_811', 'en');
check(r.status === 1 && php(String.raw`echo App\Models\Character::find(${id})->inventory()->has("back", 811) ? 1 : 0;`).trim() === '1', 'Eternal Bond for 10 kunai');
check((await s.call('FacebookService.getInviteRecord')).friendship_kunai === 2, '2 kunai left');
check((await s.call('FacebookService.claimInviteReward', s.hash('skill_438'), 'skill_438', 'en')).status !== 1, 'skill needs 5 kunai');
const t0 = tokens();
r = await s.call('FacebookService.claimInviteReward', s.hash('token_100'), 'token_100', 'en');
check(r.status === 1 && tokens() === t0 + 100, '100 tokens for 1 kunai');

// --- Halloween request check (Visit Friend) ----------------------------------------------------------
const friendId = ensureFriend(id, 10);
php(String.raw`App\Game\Support\GameDb::table("game_requests")->where("sender_id", ${id})->delete();`);
r = await s.call('Halloween.checkRequestSent', friendId, s.hash(String(friendId)));
check(r.status === 1 && r.aldready_sent === false, 'not asked yet');
php(String.raw`App\Game\Support\GameDb::table("game_requests")->insert(["sender_id" => ${id}, "receiver_id" => ${friendId}, "type" => "request_item", "data" => "item635",
  "controller" => "ask", "day" => App\Game\Support\GameRequests::day(), "created_at" => now(), "expires_at" => now()->addDay()]);`);
check((await s.call('Halloween.checkRequestSent', friendId, s.hash(String(friendId)))).aldready_sent === true, 'asked today');
check((await s.call('InviteToken.getTokenClaimStatus')).result.remain === 20, 'Easter asks left');
done();
