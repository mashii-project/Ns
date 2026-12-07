// One PvP battle between two teams.
//
// Flow (battle_msg messages, see network_library ninjasaga.net.Client):
//   server -> all : info join {ta, tb}        clients load every character (CharacterDAO.getPvpCharacter)
//   all -> server : info init                 (Main.loadDBCompleted)
//   server -> all : info init                 clients build the battle (Main.initPvPBattle)
//   all -> server : info ready                (Main.loadBattleCompelete)
//   server -> all : info start {bgNum}        clients enter the battle screen
//   ... turns: src/battle.js (the ported engine decides every result) ...
//   server -> all : command battle_finish {winnerIDs}
//
// Rematch (quick match / tournament): for REMATCH_MS after the finish each player may
// send info ready (Battle.onOkBtn); the others see info ready {userId}. When everyone
// agreed, a new match with the same teams starts straight at info start. Anyone going
// back to the lobby or dropping ends the offer.
import { authSession, battleCharacters, recordBattle } from './api.js';
import { BattleDirector } from './battle.js';
import { config } from './config.js';
import { randomUUID } from 'node:crypto';

const LOAD_TIMEOUT_MS = 90_000;
const REMATCH_MS = 32_000;      // Battle.REMATCH_TIME_LIMIT is 31 s on the client
const BACKGROUNDS = 6;      // background1..6 of the build's battle backgrounds (build.mjs: arena_bg)

let nextMatch = 1;

export class Match {
  constructor(hub, type, mode, ta, tb, rematch = false) {
    this.hub = hub;
    this.id = nextMatch++;
    this.type = type;          // quick | tournament | private
    this.mode = mode;
    this.ta = ta;
    this.tb = tb;
    this.players = [...ta, ...tb];
    this.phase = 'join';
    this.done = new Set();     // players that finished the current phase
    this.over = false;
    this.startedAt = Date.now();
    this.left = new Set();
    this.key = randomUUID();   // records the match once, even across restarts
    this.rematch = rematch;    // clients are already on the battle screen
  }

  ids(team) {
    return team.map((p) => p.id);
  }

  broadcast(msg, except = null) {
    for (const p of this.players) if (p !== except && p.match === this) p.conn.send(msg);
  }

  battle(message, except = null) {
    this.broadcast({ event: 'battle_msg', message }, except);
  }

  start() {
    for (const p of this.players) p.match = this;
    console.log(`[pvp] match ${this.id} ${this.type} ${this.mode}v${this.mode}${this.rematch ? ' (rematch)' : ''}: ${this.ids(this.ta)} vs ${this.ids(this.tb)}`);
    this.engineReady = this.buildEngine();
    if (this.rematch) {
      this.engineReady.then((ok) => {
        if (!ok || this.over) return;
        this.phase = 'battle';
        this.battle({ event: 'info', state: 'start', bgNum: 1 + Math.floor(Math.random() * BACKGROUNDS) });
      });
      return;
    }
    this.battle({ event: 'info', state: 'join', ta: this.ids(this.ta), tb: this.ids(this.tb) });
    this.timer = setTimeout(() => this.loadTimeout(), LOAD_TIMEOUT_MS);
  }

  async buildEngine() {
    try {
      const chars = await battleCharacters(this.ids(this.players));
      const team = (list) => list.map((p) => ({ id: p.id, ...(chars[p.id] || {}) }));
      if (this.players.some((p) => !chars[p.id])) throw new Error('missing character data');
      this.director = new BattleDirector({
        dataDir: config.dataDir,
        teams: { a: team(this.ta), b: team(this.tb) },
        send: (message) => this.battle(message),
        onFinish: (winners) => this.finish(winners),
        log: (m) => console.log(`[pvp] match ${this.id}: ${m}`),
      });
      return true;
    } catch (e) {
      console.error(`[pvp] match ${this.id} engine: ${e.stack || e}`);
      this.abort();
      return false;
    }
  }

  /** A battle_msg from a player. */
  fromPlayer(p, message) {
    if (!message || typeof message !== 'object' || message.event !== 'info') return undefined;
    const state = String(message.state || '');
    if (this.phase === 'ended') return state === 'ready' ? this.wantRematch(p) : undefined;
    if (this.over) return undefined;
    if (state === 'init' && this.phase === 'join') {
      return this.arrive(p, () => { this.phase = 'init'; this.battle({ event: 'info', state: 'init' }); });
    }
    if (state === 'ready' && this.phase === 'init') {
      return this.arrive(p, async () => {
        if (!(await this.engineReady)) return;
        this.phase = 'battle';
        clearTimeout(this.timer);
        this.battle({ event: 'info', state: 'start', bgNum: 1 + Math.floor(Math.random() * BACKGROUNDS) });
      });
    }
    if (this.phase === 'battle') this.director?.fromPlayer(p.id, message);
    return undefined;
  }

  /** Everyone has to reach a phase before it moves on. */
  arrive(p, next) {
    this.done.add(p.id);
    if (this.players.every((q) => this.done.has(q.id) || this.left.has(q.id))) {
      this.done.clear();
      next();
    }
  }

  loadTimeout() {
    if (this.phase === 'battle' || this.over) return;
    for (const p of this.players.filter((q) => !this.done.has(q.id))) this.disconnect(p);
  }

  /** A player left or dropped. Before the battle the match is called off; during it they lose. */
  disconnect(p) {
    if (this.phase === 'ended') return this.leaveEnded(p);
    if (this.over || this.left.has(p.id)) return;
    this.left.add(p.id);
    this.broadcast({ event: 'leave_room', character_id: p.id }, p);
    if (p.match === this) p.match = null;
    if (this.phase !== 'battle' || !this.director) {
      this.battle({ event: 'info', state: 'disconnect', charId: p.id }, p);
      return this.abort(p);
    }
    this.director.drop(p.id);
    return undefined;
  }

  abort(leaver = null) {
    if (this.over) return;
    this.over = true;
    clearTimeout(this.timer);
    for (const q of this.players) if (q.match === this) q.match = null;
    this.hub.endMatch(this);
    console.log(`[pvp] match ${this.id} called off${leaver ? ', left ' + leaver.id : ''}`);
  }

  finish(winnerIds) {
    if (this.over) return;
    this.over = true;
    clearTimeout(this.timer);
    console.log(`[pvp] match ${this.id} over: winners ${winnerIds?.join(',') || '-'}`);
    if (winnerIds && (this.type === 'quick' || this.type === 'tournament') && this.left.size === 0) {
      // players stay on this match while the rematch offer is open
      this.phase = 'ended';
      this.ready = new Set();
      this.timer = setTimeout(() => this.release(), REMATCH_MS);
    } else {
      this.release();
    }
    if (winnerIds) {
      recordBattle({
        matchKey: this.key, type: this.type, mode: this.mode,
        teams: { a: this.ids(this.ta), b: this.ids(this.tb) }, winners: winnerIds, left: [...this.left],
        seconds: Math.round((Date.now() - this.startedAt) / 1000),
      }).catch((e) => console.error(`[pvp] match ${this.id} record: ${e.message}`));
    }
  }

  /** The match lets its players go (back to the lobby or a new match). */
  release() {
    clearTimeout(this.timer);
    this.phase = 'released';
    for (const q of this.players) if (q.match === this) q.match = null;
    this.hub.endMatch(this);
  }

  wantRematch(p) {
    if (this.ready.has(p.id) || p.match !== this) return;
    this.ready.add(p.id);
    this.battle({ event: 'info', state: 'ready', userId: Number(p.id) }, p);
    if (this.players.every((q) => this.ready.has(q.id) && q.match === this)) this.startRematch();
  }

  /** Someone went back to the lobby or dropped: no rematch. */
  leaveEnded(p) {
    if (p.match !== this) return;
    p.match = null;
    this.broadcast({ event: 'leave_room', character_id: p.id }, p);
    if (!this.players.some((q) => q.match === this)) this.release();
  }

  async startRematch() {
    clearTimeout(this.timer);
    const players = this.players;
    this.release();
    if (this.type === 'tournament') {   // a tournament match takes a ticket each time
      const ok = await Promise.all(players.map((q) => authSession(q.sessionKey).then((ch) => ch && ch.tickets > 0, () => false)));
      if (!ok.every(Boolean)) {
        for (const q of players) q.conn.send({ event: 'leave_room', character_id: players.find((x, i) => !ok[i]).id });
        return;
      }
    }
    if (players.some((q) => q.match || q.conn.closed)) return;
    const next = new Match(this.hub, this.type, this.mode, this.ta, this.tb, true);
    this.hub.matches.add(next);
    next.start();
  }
}
