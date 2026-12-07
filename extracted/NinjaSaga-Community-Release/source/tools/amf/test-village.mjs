// Mission Room party, Style Shop, daily task, inventory upgrades, token -> gold.
//   node test-village.mjs
import { session, check, done, php, ensureFriend } from './lib.mjs';

const s = await session({ fresh: true });
const tokens = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result.totalToken;
const setChar = (fields) => php(String.raw`App\Models\Character::whereKey(${s.charId})->first()->forceFill(${fields})->save();`);
let c, r;

// --- hire an NPC ---------------------------------------------------------
setChar(String.raw`["level" => 20, "xp" => App\Game\Support\Leveling::xpForLevel(20)]`);
let t0 = await tokens();
r = await s.call('CharacterDAO.recruitNpc', 1, t0);
c = await s.reload();
check(r.status === 1 && r.signature === s.hash(String(1 + 1 + t0)), 'hire Ryuma (signed reply)', JSON.stringify(r));
check(c.character_npc === '1' && (await tokens()) === t0 - 20, 'NPC in party, 20 tokens paid', `${c.character_npc} ${t0}`);
r = await s.call('CharacterDAO.recruitNpc', 1, t0);
check(r.status === 0, 'cannot hire the same NPC twice');
r = await s.call('CharacterDAO.recruitNpc', 8, t0);
check(r.status === 0, 'level 80 NPC refused at level 20');

// --- profile -------------------------------------------------------------
r = await s.call('CharacterDAO.getCharacterProfileById', s.charId, true);
check(r.status === 1 && Number(r.result.character_id) === s.charId && 'pet_data' in r, 'own profile with pet_data');
r = await s.call('CharacterDAO.getCharacterProfileById', 999999999, true);
check(r.status === 0, 'unknown profile refused');

// --- friends: recruit & challenge ----------------------------------------
r = await s.call('FacebookService.payToRecruit', s.charId);
check(r.status === 0, 'cannot recruit someone who is not a friend');
const friend = ensureFriend(s.charId, 10);
r = await s.call('FacebookService.getRecruitRecord', `'${friend}','${s.charId}'`);
check(r.status === 1 && r.result.length === 1 && r.result[0].character_id === friend, 'recruit list shows the friend (not yourself)');
let g = Number((await s.reload()).character_gold);
r = await s.call('FacebookService.payToRecruit', friend);
c = await s.reload();
check(r.status === 1 && !r.failreason && Number(c.character_gold) === g - Math.ceil(1 / 11 * 5 * Math.pow(20, 1.68363)), 'recruit a lower-level friend for gold', `${g} -> ${c.character_gold}`);
r = await s.call('FacebookService.payToRecruit', friend);
check(r.status === 1 && r.failreason, 'free account: friend rests until tomorrow');

// challenge: start (profile without 3rd arg), fight, finish with the client's reward
g = Number((await s.reload()).character_gold);
r = await s.call('CharacterDAO.getCharacterProfileById', friend);
r = await s.call('CharacterService.updateCharacter', s.charId, 20, 50, 100, [], 0, 0, null, '', '1', 0, '', 1, '', '[]', '');
c = await s.reload();
check(r.status === 1 && Number(c.character_gold) === g, 'instant challenge finish pays nothing');
r = await s.call('CharacterDAO.getCharacterProfileById', friend);
await new Promise((ok) => setTimeout(ok, 4200));
await s.call('FacebookService.saveChallengeRecord', String(friend), friend, 'win');
r = await s.call('CharacterService.updateCharacter', s.charId, 20, 50, 5000, [], 0, 0, null, '', '1', 0, '', 1, '', '[]', '');
c = await s.reload();
check(r.status === 1 && Number(c.character_gold) === g + 100, 'challenge win pays level*10 gold (claim capped)', `${g} -> ${c.character_gold}`);
r = await s.call('CharacterDAO.getCharacterProfileById', friend);
await new Promise((ok) => setTimeout(ok, 4200));
r = await s.call('CharacterService.updateCharacter', s.charId, 20, 50, 100, [], 0, 0, null, '', '1', 0, '', 1, '', '[]', '');
check(Number((await s.reload()).character_gold) === g + 100, 'free account: one paid challenge per friend per day');
r = await s.call('FacebookService.getChallengeRecord', `'${friend}'`);
check(r.result?.[0]?.challenge_last_time > 0, 'challenge cooldown shown in the list');

// --- Style Shop ----------------------------------------------------------
r = await s.call('SystemData.getHairData', 'en');
check(r.status === 1 && r.hair_data.length > 500, 'hair data list', r.hair_data?.length);
r = await s.call('CharacterManagement.getInvHair');
check(r.status === 1 && r.inv_hair.length >= 1, 'starting hair owned', JSON.stringify(r.inv_hair));
const hair = 'hair3';   // boy style 02_0, 200 tokens
t0 = await tokens();
r = await s.call('CharacterManagement.changeHair', '1', s.hash(hair), hair);
check(r.status === 0, 'cannot wear an unbought style (free account)');
r = await s.call('CharacterManagement.buyHair', '1', s.hash(hair), hair);
c = await s.reload();
check(r.status === 1 && (await tokens()) === t0 - 200 && String(c.character_inv_hair).split(',').includes('3'), 'buy hair3 for 200 tokens', `${c.character_hair}`);
r = await s.call('CharacterManagement.buyHair', '1', s.hash(hair), hair);
check(r.status === 0, 'cannot buy the same style twice');
r = await s.call('CharacterManagement.buyHair', '1', 'bad', 'hair5');
check(r.status === 0, 'bad request signature refused');
t0 = await tokens();
r = await s.call('CharacterDAO.changeAppearance', s.charId, c.character_hair, 3, 4);
c = await s.reload();
check(r.status === 1 && Number(c.character_hair_color) === 3 && (await tokens()) === t0 - 300, 'recolour for 300 tokens (free account)');

// --- daily task ----------------------------------------------------------
php(String.raw`App\Models\Character::whereKey(${s.charId})->update(["daily_task" => null]);`);
c = await s.reload();
check(c.daily && c.daily.amount === 0 && ['XP Gained', 'Friends Recruited', 'Mission Completed'].includes(c.daily.type), "server gives today's task on load", JSON.stringify(c.daily));
const first = JSON.stringify(c.daily);
c = await s.reload();
check(JSON.stringify(c.daily) === first, 'same task all day (no re-roll by logging in again)');
r = await s.call('CharacterDAO.updateDailyTask', s.charId, { total: 2, amount: 0, completeTime: 0, type: 'Challenge Done' }, '', '1');
c = await s.reload();
check(r.status === 1 && JSON.stringify(c.daily) === first, 'a task rolled by the client is ignored');
// a known task for the reward checks
php(String.raw`App\Models\Character::whereKey(${s.charId})->update(["daily_task" => json_encode(["type" => "Mission Completed", "total" => 4, "amount" => 0, "completeTime" => 0, "date" => now(config("genjutsu.game_timezone"))->toDateString()])]);`);
c = await s.reload();
check(c.daily && c.daily.total === 4 && c.daily.amount === 0, 'daily task stored (4 missions)', JSON.stringify(c.daily));
await s.call('CharacterDAO.updateDailyTask', s.charId, { total: 4, amount: 4, completeTime: 0, type: 'Mission Completed' }, '', '1');
r = await s.call('CharacterService.completeDailyTask', 0, 0, '', '1');
check(r.status === 0, 'client cannot claim progress it did not make');
php(String.raw`$c = App\Models\Character::find(${s.charId}); for ($i = 0; $i < 4; $i++) App\Game\Services\DailyTaskService::progress($c, "Mission Completed");`);
const g0 = Number((await s.reload()).character_gold), x0 = Number((await s.reload()).character_xp);
r = await s.call('CharacterService.completeDailyTask', 0, 0, '', '1');
c = await s.reload();
const paid = r.dt_reward?.type === 'gold' ? Number(c.character_gold) - g0 : Number(c.character_xp) - x0;
check(r.status === 1 && paid === r.dt_reward.amount && c.daily.completeTime > 0, 'daily reward paid once', JSON.stringify(r.dt_reward));
r = await s.call('CharacterService.completeDailyTask', 0, 0, '', '1');
check(r.status === 0, 'daily reward cannot be claimed twice');
r = await s.call('FriendReward.getFriendReward', '3', '', '', '', '', '1');
check(r.status === 1 && r.hash_str === s.hash('100'), 'empty share reward is signed');

// --- inventory upgrades & token -> gold ----------------------------------
t0 = await tokens();
r = await s.call('CharacterDAO.upgradeInvSlot', 'weapon', 2);
c = await s.reload();
check(r.status === 1 && c.character_inv_slots.weapon === 2 && (await tokens()) === t0 - 200, 'weapon bag +2 upgrades for 200 tokens');
r = await s.call('CharacterDAO.upgradeInvSlot', 'weapon', 9);
check(r.status === 0, 'free accounts stop at 10 upgrades');
t0 = await tokens();
const g1 = Number((await s.reload()).character_gold);
r = await s.call('CharacterService.exchangeTokenToGold', 2);
check(r.status === 1 && r.update_inventory.gold === g1 + 17000 && r.update_inventory.token === t0 - 250, 'exchange 250 tokens -> 17000 gold');

// --- rank up -------------------------------------------------------------
r = await s.call('CharacterDAO.rankup');
c = await s.reload();
check(r.status === 1 && Number(c.character_rank) === 1, 'no rank up before the Chunin exam');
php(String.raw`App\Game\Support\GameDb::table("character_missions")->insert(["character_id" => ${s.charId}, "mission_id" => 59, "success" => 1, "fail" => 0, "last_time" => time()]);`);
r = await s.call('CharacterDAO.rankup');
c = await s.reload();
check(Number(c.character_rank) === 2, 'Chunin after the final exam');

done();
