// Talents (bloodlines), sage modes and the reset ritual.
//   node test-talents.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const set = (fields) => php(String.raw`App\Models\Character::find(${id})->forceFill(${fields})->save();`);
const give = (cat, num, qty) => php(String.raw`App\Models\Character::find(${id})->inventory()->add("${cat}", ${num}, ${qty});`);
const count = (cat, num) => Number(php(String.raw`echo App\Models\Character::find(${id})->inventory()->count("${cat}", ${num});`));
const extra = async () => (await s.call('CharacterDAO.getExtraData', '', '')).result;
const tp = async () => Number((await s.reload()).character_bloodline);
php(String.raw`App\Models\User::where("username", "${user}")->update(["tokens" => 5000, "account_type" => 1, "emblem_expires_at" => null]);`);
let r;

// --- talent shop -------------------------------------------------------------
set(String.raw`["level" => 39, "xp" => App\Game\Support\Leveling::xpForLevel(39), "rank" => 2, "gold" => 5000000]`);
const discover = (n) => s.call('BloodlineService.discoverBloodline', String(n), '1', s.hash(s.key + n));
r = await discover(3);
check(r.status !== 1, 'talents need Jounin rank');
set(String.raw`["rank" => 4]`);
r = await discover(3);
check(r.status !== 1, 'extreme talent needs level 40');
set(String.raw`["level" => 40, "xp" => App\Game\Support\Leveling::xpForLevel(40)]`);
const g0 = Number((await s.reload()).character_gold);
r = await discover(3);
check(r.status === 1, 'Dark Eye learned');
check(Number((await s.reload()).character_gold) === g0 - 500000 && (await tp()) === 20, '500000 gold, +20 TP');
check((await extra()).bloodline.some((t) => String(t.bloodline_id) === '3'), 'talent listed in extraData');
check((await discover(3)).status !== 1, 'cannot learn it twice');
check((await discover(4)).status !== 1, 'only one extreme talent');
check((await discover(1)).status !== 1, 'emblem talent refused for a free account');
check((await discover(5)).status !== 1, 'secret talent needs level 50');
check((await s.call('BloodlineService.discoverBloodline', '5', '1', 'bad')).status !== 1, 'unsigned request refused');
set(String.raw`["level" => 50, "xp" => App\Game\Support\Leveling::xpForLevel(50)]`);
check((await discover(5)).status === 1, 'first secret talent at 50');
check((await discover(6)).status !== 1, 'second secret talent needs level 60');

// --- talent skills -------------------------------------------------------------
const up = (bl, skill, lv) => s.call('BloodlineService.skillUpdate', String(id), String(bl), String(skill), String(lv), '1',
  s.hash(s.key + id + bl + skill + lv));
check((await up(3, 1004, 1)).status !== 1, 'skill locked until the one before is level 5');
check((await up(3, 1027, 2)).status !== 1, 'levels go one at a time');
check((await up(3, 1013, 1)).status !== 1, 'skill of another talent refused');
r = await up(3, 1027, 1);
check(r.status === 1 && r.remain_bp === 35, 'level 1 costs 5 TP (two talents gave 40)', JSON.stringify(r));
r = await s.call('BloodlineService.convertBP', String(s.char.account_id ?? ''), String(id), '400', '1', 'x');
check(r.status !== 1, 'TP boost needs a signed request');
const uid = Number(php(String.raw`echo App\Models\Character::find(${id})->user_id;`));
r = await s.call('BloodlineService.convertBP', String(uid), String(id), '400', '1', s.hash(s.key + uid + id + '400'));
check(r.status === 1 && (await tp()) === 35 + 250, '400 tokens -> 250 TP');
for (let lv = 2; lv <= 5; lv++) await up(3, 1027, lv);
check((await tp()) === 285 - (10 + 25 + 50 + 100), 'TP per level 10, 25, 50, 100');
r = await up(3, 1004, 1);
check(r.status === 1, 'next skill opens at level 5');
check((await extra()).bloodline.filter((t) => String(t.bloodline_id) === '3').every((t) => t.skill_id !== ''), 'placeholder replaced by the skills');
set(String.raw`["bloodline" => 0]`);
check((await up(3, 1004, 2)).status !== 1, 'not enough TP refused');

give('essence', 513, 1);
r = await s.call('BloodlineService.useTalentPill', 'item513', s.hash('item513'));
check(r.status === 1 && (await tp()) === 5 && count('essence', 513) === 0, 'Mini Talent Pill: +5 TP');
check((await s.call('BloodlineService.useTalentPill', 'item500', s.hash('item500'))).status !== 1, 'other items are not pills');

// --- resets --------------------------------------------------------------------
const reset = (type, sub) => s.call('CharacterManagement.resetSkillTalent', type, sub, s.hash(type + sub));
check((await reset('EXTREME', '3')).status !== 1, 'reset needs Ninja Seal Gan');
give('essence', 505, 3);
r = await reset('EXTREME', '3');
check(r.status === 1 && count('essence', 505) === 0, 'extreme talent reset for 3 Gan (free account)');
check(!(await extra()).bloodline.some((t) => String(t.bloodline_id) === '3'), 'talent and its skills removed');
check((await discover(4)).status === 1, 'a new extreme talent can be learned after reset');

give('skill', 10, 1);   // a fire jutsu (skill10) equipped
set(String.raw`["equipped_skills" => "10"]`);
give('essence', 505, 5);
const fire = 'fire';
r = await reset('SKILL', fire);
const c = await s.reload();
check(r.status === 1 && count('skill', 10) === 0 && !String(c.character_equipped_skills).split(',').includes('10'), 'element reset removes and unequips its jutsu');

// --- sage modes ----------------------------------------------------------------
set(String.raw`["rank" => 8, "level" => 60, "xp" => App\Game\Support\Leveling::xpForLevel(60), "gold" => 3000000, "senjutsu_spirit" => 0]`);
php(String.raw`App\Game\Support\Senjutsu::setSystem(${id}, 0);`);
const sage = (m) => s.call('SenjutsuService.discoverSenjutsu', String(m), '1', s.hash(s.key + m));
check((await sage(2)).status !== 1, 'sage system must be open');
php(String.raw`App\Game\Support\Senjutsu::setSystem(${id}, 1);`);
r = await sage(2);
check(r.status === 1 && r.senjutsu_system_id === 2 && (await extra()).senjutsu_system === 2, 'Toad mode learned for 2,000,000 gold');
check((await sage(3)).status !== 1, 'one sage mode at a time');
const sup = (skill) => s.call('SenjutsuService.skillUpdate', String(skill), '1', s.hash(s.key + id + skill));
check((await sup(3001)).status !== 1, 'SS needed');
r = await s.call('SenjutsuService.convertSS', '200', '1', s.hash(s.key + uid + id + '200'));
check(r.status === 1 && r.final_sen_spirit === 120, '200 tokens -> 120 SS');
check((await sup(3101)).status !== 1, 'snake skill refused in toad mode');
check((await sup(3002)).status !== 1, 'tree order kept');
set(String.raw`["senjutsu_spirit" => 1000]`);
for (let i = 0; i < 5; i++) await sup(3001);
check(Number((await s.reload()).senjutsu_spirit) === 1000 - (5 + 10 + 25 + 50 + 100), 'SS per level 5, 10, 25, 50, 100', String((await s.reload()).senjutsu_spirit));
check((await sup(3002)).status === 1, 'next sage skill opens');
give('essence', 505, 6);
r = await s.call('CharacterManagement.resetSkillSenjutsu');
const x = await extra();
check(r.status === 1 && x.senjutsu_system === 1 && !x.senjutsu.some((v) => Number(v.skill_id) >= 3001 && Number(v.skill_id) <= 3010), 'sage mode reset for 6 Gan');

// --- old reset panel -------------------------------------------------------------
give('skill', 10, 1);
const t0 = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("tokens");`));
r = await s.call('CharacterDAO.resetSkill', fire);
const t1 = Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("tokens");`));
check(r.status === 1 && count('skill', 10) === 0 && t1 === t0 - 1000, 'old Reset Jutsu: all ninjutsu for 1000 tokens');
done();
