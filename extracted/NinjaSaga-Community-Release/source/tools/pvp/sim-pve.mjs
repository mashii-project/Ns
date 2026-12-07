// Drives the server's BattleDirector in PvE mode with scripted clients: the test account's
// character and a friend against a multi-part boss, weapon attacks only.
//   node sim-pve.mjs [enemy533] [level 40] [--weak]   (--weak: boss parts start at 1 HP, to see a win)
import { session, ensureFriend } from '../amf/lib.mjs';
import { BattleDirector } from '../../pvp-server/src/battle.js';

const dataDir = new URL('../../server/storage/app/gamedata', import.meta.url).pathname.replace(/^\/([A-Z]:)/, '$1');
const enemy = process.argv[2] || 'enemy533';
const level = Number(process.argv[3] || 40);
const s = await session();
const friendId = ensureFriend(s.charId, Number(s.char.character_level));
const players = [];
for (const id of [s.charId, friendId]) {
  const r = await s.call('CharacterDAO.getPvpCharacter', id);
  players.push({ id: String(id), raw: r.result, pet: r.pet_data });
}

const humans = players.map((p) => p.id);
let finished = null;
let turns = 0;
const queue = [];
const director = new BattleDirector({
  dataDir,
  teams: { a: players, b: [] },
  pve: { enemy, level },
  send: (m) => queue.push(m),
  onFinish: (w) => { finished = w; },
  log: (m) => console.log('  [log]', m),
});
const parts = director.all.filter((e) => e.type === 'enemy');
if (process.argv.includes('--weak')) for (const e of parts) e.char.updateHP(1 - e.char.hp);
console.log('boss parts:', parts.map((e) => `${e.id} ${e.char.getCharacterName().trim()} hp ${e.char.hp}`).join(' | '));
console.log('players:', director.all.filter((e) => e.type === 'player').map((e) => `${e.id} lv ${e.char.getLevel()} hp ${e.char.hp}`).join(' | '));

const all = (state, extra = {}) => { for (const id of humans) director.fromPlayer(id, { event: 'info', state, ...extra }); };
all('start_atb');
for (let guard = 0; guard < 5000 && finished === null; guard++) {
  const m = queue.shift();
  if (!m) break;
  if (m.event === 'info' && m.state === 'start_atb') all('action');
  else if (m.event === 'command' && m.state === 'continue') all('start_atb');
  else if (m.event === 'command' && m.state === 'action') {
    turns++;
    if (m.battleAction) all('action_finish');
    else if (m.charType === 'player') {
      const target = parts.find((e) => !e.char.isDead && e.char.hp > 0);
      director.fromPlayer(m.charId, { event: 'info', state: 'battle_command', charId: m.charId, targetId: target?.id, battleAction: { action: 'weapon_attack' } });
    }
  } else if (m.event === 'command' && m.state === 'battle_action') {
    const a = m.battleAction || {};
    console.log(`turn ${turns}: ${m.charId} ${a.action}${a.skillId ? ' ' + a.skillId : ''} -> ${m.targetId} dmg ${JSON.stringify(a.dmg ?? a.dmgArr ?? '')}`.slice(0, 160));
    all('action_finish');
  }
}
const hp = director.all.filter((e) => e.type !== 'pet').map((e) => `${e.id}:${Math.round(e.char.hp)}`).join(' ');
console.log('finished:', finished === null ? 'NO' : JSON.stringify(finished), '| turns', turns, '| hp', hp);
process.exit(finished === null ? 1 : 0);
