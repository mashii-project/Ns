// Level-up gifts and Ninja Emblem daily gifts.
//   node test-gifts.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const setUser = (fields) => php(String.raw`App\Models\User::where("username", "${user}")->first()->forceFill(${fields})->save();`);
const tokens = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result.totalToken;
php(String.raw`App\Models\User::where("username", "${user}")->first()->id;`);
php(String.raw`$u = App\Models\User::where("username", "${user}")->first(); App\Game\Support\GameDb::table("user_states")->where("user_id", $u->id)->delete();`);
let r, c;

// --- level-up gifts --------------------------------------------------------
r = await s.call('SpecialReward.getLvUpReward');
check(r.status === 1 && r.result.haslvupreward === false, 'no gift at level 1');
php(String.raw`App\Models\Character::find(${s.charId})->forceFill(["level" => 4, "xp" => App\Game\Support\Leveling::xpForLevel(4)])->save();`);
r = await s.call('SpecialReward.getLvUpReward');
check(r.result.haslvupreward === true && r.result.lvuprewardtype === 2, 'level 2 gift pending first');
const g0 = Number((await s.reload()).character_gold);
r = await s.call('SpecialReward.claimLvUpReward');
c = await s.reload();
check(r.status === 1 && Number(c.character_gold) === g0 + 500, 'level 2 gift: 500 gold');
await s.call('SpecialReward.claimLvUpReward');
c = await s.reload();
check(String(c.character_skill).split(',').includes('3'), 'level 3 gift: skill3');
await s.call('SpecialReward.claimLvUpReward');
c = await s.reload();
check(String(c.character_weapon).split(',').includes('3'), 'level 4 gift: wpn3');
r = await s.call('SpecialReward.claimLvUpReward');
check(r.status === 0, 'nothing beyond the current level');

// --- emblem daily ----------------------------------------------------------
r = await s.call('SpecialReward.premiumDailyToken');
check(r.status === 0, 'free accounts get no emblem tokens');
setUser(String.raw`["account_type" => 2, "emblem_expires_at" => now()->addDay()]`);
let x = (await s.call('CharacterDAO.getExtraData', '', '')).result;
check(x.premium_daily_token === true && x.premium_claim_skill_set === true, 'emblem gifts offered');
const t0 = await tokens();
r = await s.call('SpecialReward.premiumDailyToken');
check(r.status === 1 && (await tokens()) === t0 + 10, 'emblem daily: 10 tokens');
r = await s.call('SpecialReward.premiumDailyToken');
check(r.status === 0, 'once per day');
r = await s.call('SpecialReward.premiumClaimSkillSet');
c = await s.reload();
check(r.status === 1 && String(c.character_ninja_essence).split(',').includes('503'), 'emblem skill scroll (one per account)');
x = (await s.call('CharacterDAO.getExtraData', '', '')).result;
check(x.premium_daily_token === false && x.premium_claim_skill_set === false, 'gifts marked as taken');
setUser(String.raw`["account_type" => 1, "emblem_expires_at" => null]`);

// --- daily scratch ---------------------------------------------------------
php(String.raw`App\Models\Character::find(${s.charId})->forceFill(["level" => 30, "xp" => App\Game\Support\Leveling::xpForLevel(30), "rank" => 2])->save();
  App\Game\Support\State::put(${s.charId}, "scratch", ["date" => now(config("genjutsu.game_timezone"))->toDateString(), "earned" => 1, "free" => 1]);`);
r = await s.call('RouletteService.getScratchCardData');
check(r.status === 1 && r.dailyRoulette_remainTime === 1, 'one free scratch card');
r = await s.call('RouletteService.scratchCardAtfer20Level', 'free', 2, '');
check(r.status === 1 && r.signature === s.hash(String(r.reward_type) + String(r.reward_amount)), 'free scratch (signed reward)', `${r.reward_type} ${r.reward_amount}`);
r = await s.call('RouletteService.scratchCardAtfer20Level', 'free', 1, '');
check(r.status === 0, 'no second free card');
const t1 = await tokens();
r = await s.call('RouletteService.scratchCardAtfer20Level', 'token', 3, '');
const t2 = await tokens();
check(r.status === 1 && t2 === t1 - 5 + (r.reward_type === 'TOKEN' ? r.reward_amount : 0), 'token scratch costs 5 tokens', `${r.reward_type} ${r.reward_amount}`);
r = await s.call('RouletteService.randomAddScatchCard');
check(r.status === 1 && typeof r.bango === 'boolean', 'random card after a battle (bango flag)');

done();
