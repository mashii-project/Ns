// Ninja Sage jutsu in a live PvP battle (server engine): a skill with two effects applies both.
// skill25048 (Ninja Sage skill_5048): reduce 5% max HP + 20% bleeding for 2 turns (gj_effects);
// skill20369 (skill_369): reduce 15% max HP + the user gains 15% damage for 5 turns (self buff).
// The effects run with Ninja Sage's rules (BattleProcessor.gjNs*; tools/pvp/test-ns-engine.mjs).
//   node test-ns-skills.mjs
import { session, check, done, php, ensureFriend } from '../amf/lib.mjs';
import { PvpClient } from './client.mjs';

const SKILL = 'skill25048';
const SELF_SKILL = 'skill20369';
const s = await session();
const friendId = String(ensureFriend(s.charId, Number(s.char.character_level)));
const friendKey = php(String.raw`$f = App\Models\Character::find(${friendId}); $u = App\Models\User::find($f->user_id);
  $g = App\Models\GameSession::open($u, "127.0.0.1"); $g->forceFill(["character_id" => $f->id])->save(); echo $g->session_key;`).trim();
const me = String(s.charId);
const saved = php(String.raw`echo App\Models\Character::find(${s.charId})->equipped_skills;`).trim();
php(String.raw`foreach ([${s.charId}, ${friendId}] as $id) { $c = App\Models\Character::find($id); $c->forceFill(["level" => 10, "xp" => App\Game\Support\Leveling::xpForLevel(10), "rank" => 1])->save();
  App\Models\CharacterPet::where("character_id", $id)->update(["equipped" => false]); }
  $c = App\Models\Character::find(${s.charId}); $c->inventory()->add("skill", 25048); $c->inventory()->add("skill", 20369); $c->forceFill(["equipped_skills" => "25048,20369"])->save();`);
check(php(String.raw`echo json_encode(App\Game\Support\GameData::skill("${SKILL}")["gj_effects"] ?? null);`).includes('bleeding'), 'the skill carries its second effect');

const A = await PvpClient.connect();
const B = await PvpClient.connect();
await A.auth(s.key);
await B.auth(friendKey);
A.send({ event: 'enqueue', mode: 1, charRank: 1 });
B.send({ event: 'enqueue', mode: 1, charRank: 1 });
await Promise.all([A.next('battle_msg', 'join'), B.next('battle_msg', 'join')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'init' });
await Promise.all([A.next('battle_msg', 'init'), B.next('battle_msg', 'init')]);
for (const c of [A, B]) c.battle({ event: 'info', state: 'ready' });
await Promise.all([A.next('battle_msg', 'start', 15000), B.next('battle_msg', 'start', 15000)]);

let used = false, usedSelf = false, skillAction = null, selfAction = null, after = [], afterSelf = [];
for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb', charId: c === A ? me : friendId });
for (let guard = 0; guard < 600 && afterSelf.length < 6; guard++) {
  const [ma] = await Promise.all([A.next('battle_msg', null, 8000), B.next('battle_msg', null, 8000)]);
  const m = ma.message;
  if (used) after.push(m);
  if (usedSelf) afterSelf.push(m);
  if (m.battleAction?.skillId === SKILL) skillAction = m.battleAction;
  if (m.battleAction?.skillId === SELF_SKILL) selfAction = m.battleAction;
  switch (m.state) {
    case 'start_atb':
      for (const c of [A, B]) c.battle({ event: 'info', state: 'action', charId: c === A ? me : friendId });
      break;
    case 'action':
      if (!m.battleAction) {
        const mine = m.charId === me;
        let action = { action: 'weapon_attack' };
        if (mine && !used) { action = { action: 'skill', skillId: SKILL }; used = true; }
        else if (mine && !usedSelf) { action = { action: 'skill', skillId: SELF_SKILL }; usedSelf = true; }
        (mine ? A : B).battle({ event: 'info', state: 'battle_command', charId: m.charId, targetId: mine ? friendId : me, battleAction: action });
      } else {
        for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish', charId: c === A ? me : friendId, char_dead: false });
      }
      break;
    case 'battle_action':
      for (const c of [A, B]) c.battle({ event: 'info', state: 'action_finish', charId: c === A ? me : friendId, char_dead: false });
      break;
    case 'continue':
      for (const c of [A, B]) c.battle({ event: 'info', state: 'start_atb', charId: c === A ? me : friendId });
      break;
    default:
  }
  if (m.state === 'battle_finish') break;
}
const seen = JSON.stringify(after);
if (process.env.DEBUG) console.log(seen.slice(0, 3000));
check(skillAction !== null, 'the Ninja Sage skill was used', skillAction ? `dmg ${skillAction.dmg}` : '');
// Ninja Sage effects land after the hit (BattleProcessor.gjNs*): the hit carries their words and,
// for network clients, the debuff to mirror ("+d|ns_bleeding|...")
const hitWords = JSON.stringify((skillAction?.dmgArr || []).map((e) => e.gjNs || []));
check(/\+d\|ns_bleeding\|/.test(hitWords) || /Debuff Resisted|Resisted/.test(hitWords), 'its second effect (bleeding) lands on the target', hitWords);
check(selfAction !== null, 'the self-buff skill was used', selfAction ? `dmg ${selfAction.dmg}` : '');
check(/\+b\|ns_power_up\|/.test(JSON.stringify(selfAction?.gjNs || [])), 'its user gains the damage buff (Strengthen)', JSON.stringify(selfAction?.gjNs));
A.close(); B.close();
php(String.raw`App\Models\Character::find(${s.charId})->forceFill(["equipped_skills" => "${saved}"])->save();`);
done();
