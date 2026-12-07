// Sage training (SSTraining.*): 5 Sage Stamps open five sage missions, each won once.
//   node test-sstraining.mjs
import { session, check, done, php } from './lib.mjs';

const s = await session({ fresh: true });
const id = s.charId;
const count = (item) => Number(php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("${item}"); echo App\Models\Character::find(${id})->inventory()->count($c, $n);`));
const field = (f) => Number(php(String.raw`echo App\Models\Character::find(${id})->${f};`));
php(String.raw`App\Models\Character::find(${id})->forceFill(["level" => 80, "xp" => App\Game\Support\Leveling::xpForLevel(80), "gold" => 0, "senjutsu_spirit" => 0])->save();
  App\Game\Support\State::forget(${id}, "sstraining");`);
const finish = (m, result) => s.call('SSTraining.finishSSMission', m, [], result, s.hash(m + result));

let r = await s.call('SSTraining.getMissionStatus');
check(r.status === 1 && r.result.status === 1 && r.result.mission.length === 5, 'closed, five sage missions', JSON.stringify(r.result));
check((await s.call('SSTraining.refreshMission')).status !== 1, 'needs 5 Sage Stamps');
php(String.raw`[$c, $n] = App\Game\Support\Inventory::parse("item825"); App\Models\Character::find(${id})->inventory()->add($c, $n, 6);`);
r = await s.call('SSTraining.refreshMission');
check(r.status === 1 && r.result.status === 0 && r.result.mission.every((m) => m.status === 0) && count('item825') === 1, 'opened with 5 stamps', r.error || '');
check((await s.call('SSTraining.refreshMission')).status !== 1, 'already open');

r = await finish('msn279', 0);
check(r.status === 1 && r.update_inventory && field('senjutsu_spirit') === 30 && field('gold') === 10000, 'win: Senjutsu Spirit, gold and xp', JSON.stringify(r.update_inventory));
r = await finish('msn279', 0);
check(r.status === 1 && field('senjutsu_spirit') === 30, 'each mission once');
check((await finish('msn280', 1)).update_inventory !== undefined && field('senjutsu_spirit') === 30, 'lost: nothing (reply still has update_inventory)');
check((await s.call('SSTraining.finishSSMission', 'msn1', [], 0, s.hash('msn10'))).status !== 1, 'only sage missions');
for (const m of ['msn280', 'msn281', 'msn282', 'msn283']) await finish(m, 0);
r = await s.call('SSTraining.getMissionStatus');
check(field('senjutsu_spirit') === 150 && r.result.status === 1, 'all five won: closed again', JSON.stringify(r.result));
done();
