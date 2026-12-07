// Rank exams: Jounin, Special Jounin (14-day hard mode), Ninja Tutor (30-day countdown).
//   node test-exams.mjs
import { session, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const wait = (ms) => new Promise((ok) => setTimeout(ok, ms));
const setChar = (level, rank) => php(String.raw`App\Models\Character::find(${s.charId})->forceFill(["level" => ${level}, "xp" => App\Game\Support\Leveling::xpForLevel(${level}), "rank" => ${rank}])->save();`);
const won = (ids) => php(String.raw`foreach ([${ids.join(',')}] as $m) App\Game\Support\GameDb::table("character_missions")->updateOrInsert(["character_id" => ${s.charId}, "mission_id" => $m], ["success" => 1, "fail" => 0, "last_time" => time()]);`);
const finish = (msn, battleId) => s.call('CharacterService.updateCharacter', s.charId, 0, 0, 0, [], 0, 0, msn, '', '1', 0, '', 1, battleId, '[]', '');
let r, c;

// --- Jounin ----------------------------------------------------------------
setChar(40, 1);
r = await s.call('CharacterService.startMission', 'msn132', '');
check(r.status === 0, 'Genin cannot take the Jounin exam');
setChar(40, 2);
won([132, 133, 134, 135]);
r = await s.call('CharacterService.startMission', 'msn136', '');
await wait(4200);
r = await finish('msn136', r.startBattleId);
c = await s.reload();
check(r.status === 1 && Number(c.character_rank) === 4, 'Jounin exam final -> Jounin', JSON.stringify(r).slice(0, 120));

// --- Special Jounin ------------------------------------------------------
setChar(60, 4);
let x = (await s.call('CharacterDAO.getExtraData', '', '')).result;
check(x.sje_end_date === -1, 'hard mode not started (-1)');
r = await s.call('CharacterService.startMission', 'msn200', '');
check(r.status === 0, 'hard mode missions locked before starting it');
r = await s.call('CharacterService.startSJExam');
check(r.status === 1 && r.sje_end_date === 14, 'start hard mode: 14 days', JSON.stringify(r));
r = await s.call('CharacterService.startMission', 'msn200', '');
check(r.status === 1, 'hard mode mission playable');
r = await s.call('CharacterDAO.SJClassSelect', 3);
check(r.status === 0, 'class select before finishing refused');
won([226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238]);
r = await s.call('CharacterDAO.SJClassSelect', 0);
check(r.status === 0, 'a class must be chosen the first time');
r = await s.call('CharacterDAO.SJClassSelect', 3);
c = await s.reload();
check(r.status === 1 && Number(c.character_rank) === 6 && Number(c.character_control) === 3, 'easy done -> Special Jounin, class 3');
won([200, 205, 202, 206, 203, 207, 204, 208, 201, 209, 210, 211, 212]);
r = await s.call('CharacterDAO.SJClassSelect', 0);
c = await s.reload();
check(r.status === 1 && Number(c.character_rank) === 7 && String(c.character_skill).split(',').includes('345') && String(c.character_body_set).split(',').includes('1090'),
  'hard done -> Tensai Special Jounin + Kinjutsu + suit');

// --- Ninja Tutor ---------------------------------------------------------
setChar(80, 7);
r = await s.call('CharacterService.startMission', 'msn266', '');
check(r.status === 0, 'tutor hard mode needs the countdown');
r = await s.call('CharacterService.startNTExam');
x = (await s.call('CharacterDAO.getExtraData', '', '')).result;
check(r.status === 1 && x.se_end_date === 30 && x.se_end_date_notice === 1, 'countdown started: 30 days');
r = await s.call('CharacterDAO.NTExamNotice');
check(r.status === 1 && r.exam_status === '0' && r.time_left > 29 * 86400, 'exam status in progress');
won([266, 259, 267, 260, 268, 261, 270, 262, 269, 263, 264, 265]);
php(String.raw`App\Game\Services\ExamService::missionWon(App\Models\Character::find(${s.charId}), 265);`);
r = await s.call('CharacterDAO.NTExamNotice');
check(r.exam_status === '2', 'hard finished within 30 days');
r = await s.call('CharacterDAO.NTClassSelect');
c = await s.reload();
x = (await s.call('CharacterDAO.getExtraData', '', '')).result;
check(r.status === 1 && r.character_reward === 3 && Number(c.character_rank) === 9, 'graduate -> Senior Ninja Tutor', JSON.stringify(r));
check(x.senjutsu_system === 1 && x.senjutsu.some((q) => q.skill_id === 3000) && x.senjutsu.some((q) => q.skill_id === 3500), 'Senjutsu opened (3000, 3500)');
check(String(c.character_weapon).split(',').includes('988') && String(c.character_back_item).split(',').includes('430'), 'tutor weapon and back item');
r = await s.call('CharacterDAO.NTClassSelect');
check(r.status === 0, 'graduation only once');
r = await s.call('CharacterDAO.equipCharacter', s.charId, 'set1', 'wpn1', ['senjutsu_skill3000', 'skill2001'], '', '');
check(r.status === 1, 'equip owned senjutsu + class skill');
r = await s.call('CharacterDAO.equipCharacter', s.charId, 'set1', 'wpn1', ['senjutsu_skill3001'], '', '');
check(r.status === 0, 'cannot equip a senjutsu you do not have');

done();
