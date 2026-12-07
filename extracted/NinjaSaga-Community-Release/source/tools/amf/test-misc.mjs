// Personal training, battle revive, friendship box, fan check.
//   node test-misc.mjs
import { session, check, done, php, testAccount } from './lib.mjs';

const s = await session({ fresh: true });
const { user } = testAccount();
const id = s.charId;
const set = (fields) => php(String.raw`App\Models\Character::find(${id})->forceFill(${fields})->save();`);
const tokens = () => Number(php(String.raw`echo App\Models\User::where("username", "${user}")->value("tokens");`));
php(String.raw`App\Models\User::where("username", "${user}")->update(["tokens" => 500, "account_type" => 1, "emblem_expires_at" => null]);`);
let r;

// --- personal training ---------------------------------------------------------
r = await s.call('CharacterDAO.verify_hp_cp_ap');
check(r.status === 1 && r.learning.hp_lv === 0 && r.learning.status === 0, 'nothing trained yet');
check((await s.call('CharacterDAO.train_hp_cp_ap', 'hp')).status !== 1, 'training opens at level 9');
set(String.raw`["level" => 9, "xp" => App\Game\Support\Leveling::xpForLevel(9), "gold" => 1000]`);
r = await s.call('CharacterDAO.train_hp_cp_ap', 'hp');
check(r.status === 1 && Number((await s.reload()).character_gold) === 975, 'HP training level 1: 25 gold');
r = await s.call('CharacterDAO.verify_hp_cp_ap');
check(r.learning.status === 3 && r.learning.remaining_time > 100 && r.learning.remaining_time <= 120, 'HP training running (2 minutes)', JSON.stringify(r.learning));
check((await s.call('CharacterDAO.train_hp_cp_ap', 'cp')).status !== 1, 'one training at a time');
php(String.raw`$t = App\Game\Support\State::get(${id}, "training.stats"); $t["end"] = time() - 1; App\Game\Support\State::put(${id}, "training.stats", $t);`);
r = await s.call('CharacterDAO.verify_hp_cp_ap');
check(r.learning.hp_lv === 1 && r.learning.status === 0, 'finished training raises the level');
check((await s.call('CharacterDAO.train_hp_cp_ap', 'xx')).status !== 1, 'unknown stat refused');

// --- revive ----------------------------------------------------------------------
check((await s.call('CharacterService.reviveBattleCharacter')).status !== 1, 'no revive outside a battle');
php(String.raw`App\Game\Support\BattleGuard::start(App\Models\Character::find(${id}), "mission", "msn1");`);
const t0 = tokens();
r = await s.call('CharacterService.reviveBattleCharacter');
check(r.status === 1 && tokens() === t0 - 50 && r.update_inventory?.token === t0 - 50, 'revive in battle: 50 tokens, display updated');

// --- friendship box ----------------------------------------------------------------
php(String.raw`App\Models\Character::find(${id})->inventory()->add("essence", 1143, 1);`);
const before = await s.reload();
r = await s.call('CharacterService.useFriendshipBox', 'item1143', s.hash('item1143'));
check(r.status === 1 && typeof r.reward === 'string', 'friendship box opened', r.reward);
check(Number(php(String.raw`echo App\Models\Character::find(${id})->inventory()->count("essence", 1143);`)) === 0, 'box used up');
check((await s.call('CharacterService.useFriendshipBox', 'item1143', s.hash('item1143'))).status !== 1, 'no box, no reward');
check((await s.call('CharacterService.useFriendshipBox', 'item44', s.hash('item44'))).status !== 1, 'other items are not boxes');
void before;

r = await s.call('CharacterService.checkFacebookFan', 'en');
check(r.status === 1 && r.result.is_fan === true, 'fan check answers');
done();
