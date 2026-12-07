// Ninja Emblem extras: daily level-up (old type), XP bonus (new type), switching types,
// Secret Scroll of Wisdom.
//   node test-emblem.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const setUser = (f) => php(String.raw`App\Models\User::where("username", "${user}")->first()->forceFill(${f})->save();`);
const set = (f) => php(String.raw`App\Models\Character::find(${id})->forceFill(${f})->save();`);
const extra = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result;
php(String.raw`$u = App\Models\User::where("username", "${user}")->first(); App\Game\Support\GameDb::table("user_states")->where("user_id", $u->id)->delete();`);
setUser(String.raw`["account_type" => 1, "emblem_expires_at" => null]`);
set(String.raw`["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "rank" => 2]`);
let r, x;

r = await s.call('CharacterDAO.claimLevelUp', 'claim', s.hash('claim'));
check(r.status !== 1, 'free accounts get no daily level-up');
setUser(String.raw`["account_type" => 2, "emblem_expires_at" => now()->addDays(30)]`);
x = await extra();
check(x.emblem_type === 1 && x.premium_claim_level === true && x.emblem_xp_bonus_claim === false, 'old emblem by default, level-up offered');
r = await s.call('CharacterDAO.claimLevelUp', 'claim', s.hash('claim'));
let c = await s.reload();
check(r.status === 1 && Number(c.character_level) === 11 && r.xp_reward > 0, 'instant level-up: 10 -> 11', String(r.xp_reward));
check((await s.call('CharacterDAO.claimLevelUp', 'claim', s.hash('claim'))).status !== 1, 'once per day');
check((await extra()).premium_claim_level === false, 'shown as taken');

// --- types ---------------------------------------------------------------------
check((await s.call('CharacterDAO.claimEmblemType2XpBonus')).status !== 1, 'XP bonus needs the new emblem');
r = await s.call('CharacterDAO.upgradeEmblemType');
check(r.status === 1 && r.days_left === 0 && (await extra()).emblem_type === 2, 'switched to the new emblem');
r = await s.call('CharacterDAO.downgradeEmblemType');
check(r.status === 1 && r.days_left === 3 && (await extra()).emblem_type === 2, 'back to the old one only after 3 days');
check((await s.call('CharacterDAO.claimLevelUp', 'claim', s.hash('claim'))).status !== 1, 'no level-up on the new emblem');

r = await s.call('CharacterDAO.claimEmblemType2XpBonus');
x = await extra();
check(r.status === 1 && x.emblem_xp_bonus_times === 30 && x.emblem_xp_bonus_claim === false, '30 boosted missions');
check((await s.call('CharacterDAO.claimEmblemType2XpBonus')).status !== 1, 'XP bonus once per day');

// a mission uses one boost and may pay up to +30% xp
const mission = JSON.parse(php(String.raw`echo json_encode(App\Game\Support\GameData::mission("msn2"));`));
const startR = await s.call('CharacterService.startMission', 'msn2', '');
await sleep(4300);
const xp0 = Number((await s.reload()).character_xp);
const claim = Math.floor(mission.xp * 1.3);
r = await s.call('CharacterService.updateCharacter', id, 0, claim, mission.gold, [], 0, 0, 'msn2', '', '1', 0, '', 1, startR.startBattleId, '[]', '');
c = await s.reload();
check(r.status === 1 && r.reduce_xp_bonus_time === true, 'mission tells the client one boost is used');
check(Number(c.character_xp) - xp0 === claim, 'boosted xp paid', `${Number(c.character_xp) - xp0} / ${claim}`);
check((await extra()).emblem_xp_bonus_times === 29, '29 boosts left');

// --- Secret Scroll of Wisdom ---------------------------------------------------------
check((await s.call('SpecialReward.premiumClaimSkillSet')).status === 1, 'scroll claimed');
check((await s.call('SpecialReward.premiumClaimSkillSet')).status !== 1, 'scroll is a one-time gift per account');
r = await s.call('CharacterDAO.learnFullSkillSet', 'item503', 'fire', s.hash('item503'));
c = await s.reload();
const skills = String(c.character_skills ?? '').split(',');
check(r.status === 1 && r.learn_skill_id.length > 30 && r.learn_skill_id.includes(10), 'every fire jutsu learned', String(r.learn_skill_id.length));
check((await s.call('CharacterDAO.learnFullSkillSet', 'item503', 'fire', s.hash('item503'))).status !== 1, 'scroll used up');
void skills;
// leave the account as the other suites expect it (free, no emblem state)
setUser(String.raw`["account_type" => 1, "emblem_expires_at" => null]`);
php(String.raw`$u = App\Models\User::where("username", "${user}")->first(); App\Game\Support\GameDb::table("user_states")->where("user_id", $u->id)->delete();`);
done();
