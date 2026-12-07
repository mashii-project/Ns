// Learning a jutsu from a friend (VisitFriendPanel2 / UIModule_TrainTimer).
//   node test-visitfriend.mjs
import { session, ensureFriend, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const id = s.charId;
php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 20, "xp" => App\Game\Support\Leveling::xpForLevel(20)])->save();
  App\Models\User::find(App\Models\Character::find(${id})->user_id)->forceFill(["account_type" => 1, "emblem_expires_at" => null])->save();`);
const friendId = ensureFriend(id, 30);

// One plain gold jutsu per element (no dependency).
const picks = JSON.parse(php(String.raw`$out = [];
  foreach (App\Game\Support\GameData::get("skills") as $k => $v) {
    if (empty($v["vendor"]) || (int) ($v["crystal"] ?? 0) > 0 || (int) ($v["upgrade_skill"] ?? 0) > 0 || (int) ($v["depend_skill"] ?? 0) > 0
      || !empty($v["premium"]) || (int) $v["level"] > 20) continue;
    $out[$v["type"]] ??= [$k, max(1, (int) $v["train_time"] * 2)];
  }
  echo json_encode($out);`));
const [skill, hours] = picks.fire;   // the client trains twice the Academy time, at least an hour
const [skill2] = picks.wind;
const [skill3] = picks.water;
const num = (k) => k.slice(5);
const owns = (cid, k) => php(String.raw`echo App\Models\Character::find(${cid})->inventory()->has("skill", ${num(k)}) ? 1 : 0;`).trim() === '1';
const setSkills = (cid, list) => php(String.raw`$c = App\Models\Character::find(${cid}); $inv = $c->inventory();
  foreach (array_keys($inv->all()["skill"]) as $n) $inv->remove("skill", $n);
  foreach ([${list.map(num).join(',')}] as $n) $inv->add("skill", $n);`);
setSkills(id, []);
setSkills(friendId, [skill, skill2, skill3]);
php(String.raw`App\Game\Support\State::forget(${id}, App\Game\Services\VisitFriendService::TRAINING_KEY); App\Game\Support\State::forget(${id}, "academy.training");`);
let r;

r = await s.call('VisitFriendService.getLearningStatus');
check(r.status === 1 && r.result === null, 'nothing in training');
check((await s.call('VisitFriendService.learnSkillFromFriend', id, skill)).status !== 1, 'only from friends');
check((await s.call('VisitFriendService.learnSkillFromFriend', friendId, 'skill1')).status !== 1, 'only jutsu the friend knows');

r = await s.call('VisitFriendService.learnSkillFromFriend', friendId, skill);
check(r.status === 1 && Array.isArray(r.result), 'learning started', r.error || '');
r = await s.call('VisitFriendService.getLearningStatus');
const [target, sk, progress, last, now] = r.result || [];
const remaining = last + hours * 3600 - now;
check(target === friendId && sk === skill && r.hash === s.hash(r.result.join(',')), 'status with a valid hash', JSON.stringify(r.result));
check(progress === 0 && Math.abs(remaining - hours * 3600) <= 2, 'client countdown matches the training time', String(remaining));
check((await s.call('VisitFriendService.learnSkillFromFriend', friendId, skill2)).status !== 1, 'one friend jutsu at a time');
check((await s.call('VisitFriendService.getLearnedSkill')).status !== 1, 'not before the time is over');
check(Array.isArray((await s.call('VisitFriendService.learn', friendId, skill)).result), 'Learn again shows the running training');
check((await s.call('VisitFriendService.learn', friendId, skill2)).status !== 1, 'Learn for another jutsu refused');
r = (await s.call('CharacterDAO.getExtraData', '', '')).result;
check(Array.isArray(r.get_learning_status) && r.get_learning_status[1] === skill, 'login data carries the training');

// A free account with two elements (one of them in training) cannot add a third at the Academy.
setSkills(id, [skill2]);
r = await s.call('CharacterDAO.trainSkill', skill3, 1);
check(r.status !== 1, 'friend training counts for the element limit', r.error || '');
setSkills(id, []);

// Time over: the jutsu is given at once, Practice clears the training.
php(String.raw`$t = App\Game\Support\State::get(${id}, App\Game\Services\VisitFriendService::TRAINING_KEY); $t["end"] = time() - 5;
  App\Game\Support\State::put(${id}, App\Game\Services\VisitFriendService::TRAINING_KEY, $t);`);
r = await s.call('VisitFriendService.getLearningStatus');
check(r.result[2] === 100 && r.result[3] + hours * 3600 - r.result[4] === 0, 'finished: progress 100, countdown 0 (never expired)', JSON.stringify(r.result));
check(owns(id, skill), 'jutsu given when the time is over');
check((await s.call('VisitFriendService.getLearnedSkill')).status === 1, 'Practice');
check((await s.call('VisitFriendService.getLearningStatus')).result === null && owns(id, skill), 'training cleared, jutsu kept');
check((await s.call('VisitFriendService.learnSkillFromFriend', friendId, skill)).status !== 1, 'already known');

// Stop learning.
check((await s.call('VisitFriendService.learnSkillFromFriend', friendId, skill2)).status === 1, 'second jutsu started');
check((await s.call('VisitFriendService.unlearn')).status === 1, 'unlearn');
check((await s.call('VisitFriendService.getLearningStatus')).result === null && !owns(id, skill2), 'stopped without the jutsu');
check((await s.call('VisitFriendService.unlearn')).status !== 1, 'nothing left to stop');
done();
