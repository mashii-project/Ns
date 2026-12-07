// Runs a 1v1 battle in the ported engine with two real characters (raw data from
// the game server), both using weapon attacks, and prints each turn.
//   node sim.mjs
import { session, php, ensureFriend } from '../amf/lib.mjs';
import { createEngine } from '../../pvp-server/engine/runtime.js';

const dataDir = new URL('../../server/storage/app/gamedata', import.meta.url).pathname.replace(/^\/([A-Z]:)/, '$1');
const s = await session();
const friendId = ensureFriend(s.charId, Number(s.char.character_level));
const rawA = (await s.call('CharacterDAO.getPvpCharacter', s.charId)).result;
const rawB = (await s.call('CharacterDAO.getPvpCharacter', friendId)).result;

const logs = [];
const R = createEngine({ dataDir, log: (m) => logs.push(m) });
const main = R.Main;
const dp = R.DataParser.getInstance();
main.dataParser = dp;
main.rankup = () => {};

// battle context as the client's Battle class would hold it, seen from A
let defender = null;
const battle = {
  TYPE_LOCAL: 0, TYPE_NETWORK: 1, type: 1, subType: 'normal', bossId: '',
  enemyArr: [], partyArr: [], petArr: [], characterArr: [],
  seal_enemy: false, use_seal_enemy: false, spy_enemy: false, holdTargetIsMember: null, battleRoundCounter: 0,
  battleDamageLog: [], specialHpData: null, isPartyControllable: false, syncCoolDownObj: {},
  getDefender: () => defender, setDefender: (d) => { defender = d; }, getAttacker: () => null,
  getCharacterById: (id) => battle.characterArr.find((c) => c.getCharacterId() == id),
  getPetMasterById: () => null, updateSPButton() {}, disableSPButton() {}, getShowChaos: () => false, reverseShowChaosChecking() {},
  getCharacterHolder: () => null, getBattleBackground: () => null, selectTarget() {},
};
R.Battle = battle;
R.Central.battle = battle;

function makeChar(raw) {
  raw.character_hash = 'srv';
  raw.character_pre_hash = 'srv';
  const db = dp.parseRawCharacter(raw, true);
  if (!db) throw new Error('parseRawCharacter failed: ' + logs.join(' | '));
  const c = new R.PvPCharacter(db);
  c.type = c.TYPE_CHARACTER;        // humans are processed as characters (BattleProcessor.processCommand)
  c.restoreOriginalStatus();
  return c;
}
const A = makeChar(rawA);
const B = makeChar(rawB);
main.mainChar = A;
defender = B;
battle.enemyArr = [B];
battle.characterArr = [A, B];
console.log('A', A.getCharacterName(), 'lv', A.getLevel(), 'hp', A.hp, '/', A.maxHP, 'cp', A.cp, 'agi', A.agility);
console.log('B', B.getCharacterName(), 'lv', B.getLevel(), 'hp', B.hp, '/', B.maxHP, 'cp', B.cp, 'agi', B.agility);


for (const c of [A, B]) { c.resetBattleData(); c.SetBloodlinePassiveSkill?.(); c.SetSenjutsuPassiveSkill?.(); }

const P = R.BattleProcessor.getInstance();
P.init();
let turn = 0;
while (!A.isDead && !B.isDead && turn < 40) {
  const attacker = turn % 2 === 0 ? A : B;
  const target = attacker === A ? B : A;
  P.characterTurn('player', attacker.getCharacterId());
  const roundObj = P.nextRound();
  const auto = P.setupAction();
  P.setDefenderById(target.getCharacterId());
  let action = auto;
  if (!auto) {
    P.processCommand({ action: 'weapon_attack' });
    action = P.getAttacker().getBattleAction();
  }
  console.log(`turn ${turn} ${attacker.getCharacterName()} ->`, JSON.stringify(action).slice(0, 220), '| hp A', A.hp, 'B', B.hp);
  void roundObj;
  turn++;
}
console.log('winner:', A.isDead ? 'B' : B.isDead ? 'A' : 'none');
if (logs.length) console.log('logs:', logs.slice(0, 15));
process.exit(0);
