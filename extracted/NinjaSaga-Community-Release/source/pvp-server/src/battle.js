// Server-side battle: runs the client's own battle engine (ported, engine/gen) and
// drives the turn protocol the network-mode client expects.
//
// Turn loop (as the client's local BattleController, but every human client must report):
//   all start_atb   -> info start_atb {duration, atbArr}       ATB bars move
//   all action      -> characters at 600 queue up
//   per queued char -> command action {charId, charType, roundObj, battleAction}
//                      AI/pet: battleAction is resolved here; human: the owner sends
//                      battle_command -> command battle_action {resolved action}
//   all action_finish -> extra turn / next queued / command continue / battle_finish
import { createEngine } from '../engine/runtime.js';

const COMMAND_TIMEOUT_MS = 35_000;
const PET_COMMAND_TIMEOUT_MS = 8_000;   // the owner's client answers a pet turn by itself
const FINISH_TIMEOUT_MS = 25_000;
const ATB_FULL = 600;
const COMMANDS = new Set(['weapon_attack', 'skill', 'item', 'charge', 'pass', 'dodge', 'senjutsu', 'bloodline', 'class_skill', 'run', 'special']);

export class BattleDirector {
  /**
   * teams: { a: [{id, raw, pet}], b: [...] }; send(message) broadcasts a battle_msg;
   * onFinish(winnerIds) ends the match.
   */
  /**
   * pve: { enemy: 'enemy533', level: 40 } - team b is that boss (each part an enemy, run by
   * its own AI); players fight without pets, as the PvE client shows them. With pve the
   * battle_finish message is left to onFinish (the rewards come first).
   */
  constructor({ dataDir, teams, send, onFinish, log = () => {}, pve = null }) {
    this.send = send;
    this.onFinish = onFinish;
    this.log = log;
    this.pve = pve;
    this.humans = (pve ? teams.a : [...teams.a, ...teams.b]).map((p) => String(p.id));
    this.connected = new Set(this.humans);
    this.queue = [];
    this.busy = false;
    this.waiting = null;          // { kind: 'command'|'finish', charId, owner, got: Set }
    this.atbGot = new Set();
    this.actionGot = new Set();
    this.over = false;
    this.build(dataDir, teams);
  }

  build(dataDir, teams) {
    const R = this.R = createEngine({ dataDir, log: (m) => this.log(m) });
    const main = R.Main;
    const dp = R.DataParser.getInstance();
    main.dataParser = dp;
    main.rankup = () => {};
    const self = this;
    let defender = null;
    const battle = this.battle = {
      TYPE_LOCAL: 0, TYPE_NETWORK: 1, type: 1, subType: 'normal', bossId: '',
      enemyArr: [], partyArr: [], petArr: [],
      seal_enemy: false, use_seal_enemy: false, spy_enemy: false, holdTargetIsMember: null, battleRoundCounter: 0,
      battleDamageLog: [], specialHpData: null, isPartyControllable: false, syncCoolDownObj: {},
      getDefender: () => defender, setDefender: (d) => { defender = d; }, getAttacker: () => R.BattleProcessor.getInstance().getAttacker(),
      getCharacterById: (id) => self.all.find((e) => String(e.id) === String(id))?.char ?? null,
      getPetMasterById: (id) => self.all.find((e) => e.type === 'pet' && String(e.id) === String(id))?.owner?.char ?? null,
      updateSPButton() {}, disableSPButton() {}, getShowChaos: () => false, reverseShowChaosChecking() {},
      getCharacterHolder: () => null, getBattleBackground: () => null, selectTarget() {},
    };
    R.Battle = battle;
    R.Central.battle = battle;
    R.GF.getAsset = (swf, cls) => (typeof R[cls] === 'function' ? new R[cls]() : null);
    R.Central.client = { getInstance: () => ({ updateCharacterAgility: (id, agi) => self.setAgility(id, agi), sendData() {} }) };

    const make = (p, hostile) => {
      const raw = { ...p.raw, character_hash: 'srv', character_pre_hash: 'srv', senjutsu: p.senjutsu ?? [] };
      const db = dp.parseRawCharacter(raw, true);
      if (!db) throw new Error(`character ${p.id} could not be built`);
      const c = new R.PvPCharacter(db);
      c.type = c.TYPE_CHARACTER;
      if (!main.mainChar) main.mainChar = c;   // pets read the main character while they load
      if (hostile) c.side = R.BattleData.SIDE_HOSTILE;
      if (p.pet && !this.pve) {
        c.initPet(dp.parsePetData(p.pet), p.pet.swfName, p.pet.clsName);
        if (c.pet) { c.pet.loadedSwf = {}; if (hostile) c.pet.side = R.BattleData.SIDE_HOSTILE; }
      }
      c.restoreOriginalStatus();
      return c;
    };
    this.all = [];
    const add = (p, team) => {
      const char = make(p, team === 'b');
      const entry = { id: String(p.id), type: 'player', team, char, agility: char.agility, atbPos: 0 };
      this.all.push(entry);
      if (char.pet) this.all.push({ id: String(char.pet.getCharacterId()), type: 'pet', team, char: char.pet, owner: entry, agility: char.pet.agility, atbPos: 0 });
    };
    for (const p of teams.a) add(p, 'a');
    if (this.pve) this.addBoss(main, this.pve);
    else for (const p of teams.b) add(p, 'b');

    // The engine sees the battle from team A's first player (as the client sees it from its own).
    const players = this.all.filter((e) => e.type === 'player');
    main.mainChar = players[0].char;
    battle.partyArr = players.filter((e) => e.team === 'a' && e !== players[0]).map((e) => e.char);
    battle.enemyArr = this.all.filter((e) => e.team === 'b' && e.type !== 'pet').map((e) => e.char);
    battle.petArr = this.all.filter((e) => e.type === 'pet').map((e) => e.char);
    defender = battle.enemyArr[0];
    for (const e of this.all) {
      e.char.resetBattleData?.();
    }
    for (const e of players) { e.char.SetBloodlinePassiveSkill?.(); e.char.SetSenjutsuPassiveSkill?.(); }
    this.P = R.BattleProcessor.getInstance();
    this.P.init();
  }

  /**
   * The PvE boss as every client builds it (net.Client "join" + BattleDoc): a multi-part enemy
   * becomes one enemy per part, part k using description/hp/cp index (1, 0, 2, ...), id = enemy
   * number + that index. The parts read Main.getEnemy()/intiedLimbNum/pveCurrEnemyLevel.
   */
  addBoss(main, { enemy, level }) {
    const R = this.R;
    const data = main.ENEMY_DATA.find(enemy);
    if (!data) throw new Error(`unknown enemy ${enemy}`);
    const part = (k) => (k === 0 ? 1 : k === 1 ? 0 : k);
    const list = [];
    if (data.limb > 1) {
      const names = String(data.description).split(',');
      for (let k = 0; k < data.limb; k++) {
        const i = part(k);
        list.push({ ...data, name: names[i], level, max_hp: [data.max_hp[i]], max_cp: [data.max_cp[i]] });
      }
    } else {
      list.push(data);
    }
    main.PvpPlayerPost = 'PVE';
    main.PvpPlayerPlace = 'PVE';
    main.pveCurrEnemyLevel = level;
    main.intiedLimbNum = 0;
    main.getEnemy = () => list;
    list.forEach((d, k) => {
      const id = enemy.replace('enemy', '') + (data.limb > 1 ? part(k) : k);
      const char = new R.Enemy({ ...d, PvEID: id });
      char.side = R.BattleData.SIDE_HOSTILE;
      this.all.push({ id: String(id), type: 'enemy', team: 'b', char, agility: char.agility, atbPos: 0 });
    });
  }

  setAgility(id, agi) {
    const e = this.all.find((x) => x.id === String(id));
    if (e) e.agility = Number(agi) || e.agility;
  }

  // ---- messages from clients (battle_msg with event "info") -------------------------

  fromPlayer(playerId, msg) {
    if (this.over) return;
    try {
      switch (msg.state) {
        case 'start_atb': return this.onStartAtb(playerId);
        case 'action': return this.onAtbDone(playerId);
        case 'battle_command': return this.onCommand(playerId, msg);
        case 'action_finish': return this.onActionFinish(playerId, msg);
        default: return undefined;   // battle_win/lose/reset: the server decides
      }
    } catch (e) {
      this.log(`battle error: ${e.stack || e}`);
      return this.fail();
    }
  }

  /** Runs a step; an engine error ends this battle (no result) instead of the server. */
  guard(fn) {
    if (this.over) return;
    try {
      fn();
    } catch (e) {
      this.log(`battle error: ${e.stack || e}`);
      this.fail();
    }
  }

  /** A player left: the battle goes on for the rest; their turns pass automatically. */
  drop(playerId) {
    this.guard(() => this.dropNow(playerId));
  }

  dropNow(playerId) {
    this.connected.delete(String(playerId));
    const e = this.all.find((x) => x.id === String(playerId) && x.type === 'player');
    if (e && !e.char.isDead) {
      e.char.updateData(this.R.DBCharacterData.HP, 0);   // hp is read-only; the data field holds it
      e.char.isDead = true;
    }
    this.recheck();
  }

  everyone(got) {
    return [...this.connected].every((id) => got.has(id));
  }

  recheck() {
    if (this.over) return;
    if (this.checkWinner()) return;
    if (this.waiting?.kind === 'finish' && this.everyone(this.waiting.got)) this.afterAction();
    else if (this.waiting?.kind === 'command' && !this.connected.has(this.waiting.owner)) this.autoPass();
    else if (!this.waiting && this.atbGot.size && this.everyone(this.atbGot)) this.startAtb();
    else if (!this.waiting && this.actionGot.size && this.everyone(this.actionGot)) this.queueActors();
  }

  onStartAtb(playerId) {
    if (this.waiting || this.busy) return;
    this.atbGot.add(playerId);
    if (this.everyone(this.atbGot)) this.startAtb();
  }

  /** BattleController "start_atb": move every bar until the first reaches 600. */
  startAtb() {
    this.atbGot.clear();
    const alive = this.all.filter((e) => !e.char.isDead);
    let duration = 0;
    for (const e of alive) {
      const speed = 300 * 48 / (48 - e.agility / 10);
      const t = (ATB_FULL - e.atbPos) / speed;
      if (duration === 0 || duration > t) duration = t;
    }
    const atbArr = [];
    for (const e of alive) {
      const speed = 300 * 48 / (48 - e.agility / 10);
      e.atbPos = Math.min(ATB_FULL, Math.ceil(e.atbPos + speed * duration));
      atbArr.push({ charId: e.id, moveTo: e.atbPos });
    }
    this.send({ event: 'info', state: 'start_atb', duration, atbArr });
  }

  onAtbDone(playerId) {
    if (this.waiting || this.busy) return;
    this.actionGot.add(playerId);
    if (this.everyone(this.actionGot)) this.queueActors();
  }

  queueActors() {
    this.actionGot.clear();
    for (const e of this.all) {
      if (!e.char.isDead && e.atbPos >= ATB_FULL) {
        e.atbPos = 0;
        this.queue.push(e);
      }
    }
    if (!this.busy) this.nextAction();
  }

  nextAction() {
    this.busy = true;
    while (this.queue.length) {
      const e = this.queue.shift();
      if (e.char.isDead) continue;
      this.P.characterTurn(e.type, e.type === 'pet' ? Number(e.id) : Number(e.id));
      if (this.P.skipBattleTurn) { this.P.skipBattleTurn = false; continue; }
      const roundObj = this.P.nextRound();
      const action = this.P.setupAction();
      if (action) action.targetId = this.P.getDefender()?.getCharacterId();
      const msg = { event: 'command', state: 'action', charId: e.id, charType: e.type, roundObj, battleAction: action ?? null };
      if (e.type === 'player') msg.syncCooldown = this.cooldowns(e.char);
      if (e.type === 'player' || (this.pve && e.type === 'enemy')) msg.syncData = this.syncData();
      this.current = e;
      this.send(msg);
      if (action && !action.debuffOverride) {
        this.awaitFinish(e);
      } else {
        const owner = e.type === 'pet' ? e.owner.id : e.type === 'enemy' ? null : e.id;   // nobody commands an enemy
        this.waiting = { kind: 'command', charId: e.id, owner, got: new Set() };
        this.timer = setTimeout(() => this.guard(() => this.autoPass()), e.type === 'pet' ? PET_COMMAND_TIMEOUT_MS : COMMAND_TIMEOUT_MS);
        if (!this.connected.has(owner)) this.autoPass();
      }
      return;
    }
    this.busy = false;
    this.current = null;
    this.send({ event: 'command', state: 'continue' });
  }

  /** Every player's HP/CP/SP as the server has them (Battle.syncHpCpCommandAction applies these). */
  syncData() {
    return this.all.filter((x) => x.type === 'player' || x.type === 'enemy').map((x) => ({
      type: x.type === 'enemy' ? 4 : 1, ID: Number(x.id), HP: Math.max(0, Math.round(x.char.hp)), CP: Math.max(0, Math.round(x.char.cp)), SP: Math.max(0, Math.round(x.char.sp ?? 0)),
    }));
  }

  cooldowns(char) {
    const out = {};
    for (const s of char.getSkillListArr?.() ?? []) {
      const cd = char.getBattleSkillCooldown?.(s);
      if (cd) out[s] = cd;
    }
    return out;
  }

  onCommand(playerId, msg) {
    const w = this.waiting;
    if (!w || w.kind !== 'command' || w.owner !== playerId || String(msg.charId) !== w.charId) return;
    clearTimeout(this.timer);
    // A pet's move is the pet's own AI, run here; the owner's message only says it is time.
    this.resolve(this.current.type === 'pet' ? {} : this.sanitize(msg.battleAction), msg.targetId);
  }

  /** Commands from the client, back in the shape the engine reads (Socket.sendData strips them). */
  sanitize(cmd) {
    const a = cmd && typeof cmd === 'object' ? cmd : {};
    const action = COMMANDS.has(a.action) ? a.action : 'pass';
    const out = { action };
    if (action === 'skill' || action === 'class_skill') out.skillId = String(a.skillId ?? '');
    if (action === 'senjutsu') { out.skillId = String(a.skillId ?? ''); out.SENSKILLID = out.skillId; }
    if (action === 'bloodline') { out.skillId = String(a.skillId ?? ''); out.BLSKILLID = out.skillId; }
    if (action === 'item') out.item = String(a.item ?? '');
    if (action === 'skill' && !this.canUseSkill(this.current.char, out.skillId)) return { action: 'pass' };
    return out;
  }

  /** The skill must be equipped and ready (the client only offers those). */
  canUseSkill(char, skillId) {
    const id = String(skillId).startsWith('skill') ? String(skillId) : 'skill' + skillId;
    const list = char.getSkillListArr?.() ?? [];
    if (!list.includes(id)) return false;
    return !(char.getBattleSkillCooldown?.(id) > 0);
  }

  resolve(command, targetId) {
    const e = this.current;
    this.waiting = null;
    const target = this.all.find((x) => x.id === String(targetId) && !x.char.isDead && x.team !== e.team)
      ?? this.all.find((x) => !x.char.isDead && x.team !== e.team);
    if (target) {
      this.battle.setDefender(target.char);
      this.P.setDefenderById(Number(target.id));
    }
    if (e.type === 'enemy') this.aimAtAlive();
    try {
      this.P.processCommand(command);
    } catch (err) {
      if (e.type !== 'pet' && e.type !== 'enemy') throw err;
      this.log(`${e.type} ${e.id} AI: ${err.message}`);   // a broken AI passes instead of ending the battle
      e.char.setBattleAction({ action: 'pass' });
    }
    const resolved = this.P.getAttacker().getBattleAction();
    this.send({ event: 'command', state: 'battle_action', charId: e.id, targetId: this.P.getDefender()?.getCharacterId(), battleAction: resolved, time: 0 });
    this.awaitFinish(e);
  }

  /** The boss AI targets "the main character" and "the party": the players still standing. */
  aimAtAlive() {
    const alive = this.all.filter((x) => x.type === 'player' && x.team === 'a' && !x.char.isDead && x.char.hp > 0).map((x) => x.char);
    if (!alive.length) return;
    this.R.Main.mainChar = alive[0];
    this.battle.partyArr = alive.slice(1);
  }

  /** No command in time (or the owner left): a player passes, a pet or enemy still acts. */
  autoPass() {
    if (this.waiting?.kind !== 'command') return;
    this.resolve(this.current?.type === 'pet' || this.current?.type === 'enemy' ? {} : { action: 'pass' }, null);
  }

  awaitFinish(e) {
    this.waiting = { kind: 'finish', charId: e.id, got: new Set() };
    clearTimeout(this.timer);
    this.timer = setTimeout(() => this.guard(() => this.afterAction()), FINISH_TIMEOUT_MS);
  }

  onActionFinish(playerId) {
    const w = this.waiting;
    if (!w || w.kind !== 'finish') return;
    w.got.add(playerId);
    if (this.everyone(w.got)) this.afterAction();
  }

  afterAction() {
    clearTimeout(this.timer);
    this.waiting = null;
    if (this.checkWinner()) return;
    if (this.current && this.P.checkExtraTurn()) {
      const e = this.current;
      this.send({ event: 'command', state: 'battle_action', charId: e.id, targetId: this.P.getDefender()?.getCharacterId(), battleAction: this.P.getAttacker().getBattleAction(), time: 0 });
      return this.awaitFinish(e);
    }
    this.nextAction();
  }

  /** Server HP decides: a team with every player dead loses. */
  checkWinner() {
    const fighter = (e) => e.type === 'player' || e.type === 'enemy';
    const alive = (team) => this.all.some((e) => fighter(e) && e.team === team && !e.char.isDead && e.char.hp > 0);
    const a = alive('a'), b = alive('b');
    if (a && b) return false;
    const winners = a ? 'a' : b ? 'b' : null;
    const ids = winners ? this.all.filter((e) => e.type === 'player' && e.team === winners).map((e) => e.id) : [];
    this.finish(ids);
    return true;
  }

  finish(winnerIds) {
    if (this.over) return;
    this.over = true;
    clearTimeout(this.timer);
    if (!this.pve) this.send({ event: 'command', state: 'battle_finish', winnerIDs: winnerIds });
    this.onFinish(winnerIds);
  }

  fail() {
    if (this.over) return;
    this.over = true;
    clearTimeout(this.timer);
    this.send({ event: 'info', state: 'disconnect' });
    this.onFinish(null);
  }
}
