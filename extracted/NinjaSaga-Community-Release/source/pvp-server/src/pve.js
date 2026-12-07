// Cooperative Hunting (PvE): rooms of up to three ninjas against a multi-part boss
// (Panel_PVE_2016). Same socket messages as the private PvP rooms, with these differences:
//   - created with {quest}: quest % 10 is the difficulty; the boss comes from the game server
//   - team A is the party (host first), team B the boss as "ene_<number>"
//   - the host starts with {event: ready, data: {}} once the others pressed Ready
//     (alone or with one friend is fine); the game server takes everyone's energy first
//   - the battle: src/battle.js in pve mode; the rewards come with battle_finish
import { pveFinish, pveQuests, pveStart, battleCharacters } from './api.js';
import { BattleDirector } from './battle.js';
import { config } from './config.js';
import { Match } from './match.js';

const PARTY = 3;

export class PveRoom {
  constructor(hub, id, host, password, quest, boss) {
    this.hub = hub;
    this.kind = 'pve';
    this.id = id;
    this.name = 'room:' + id;
    this.host = host;
    this.password = password;
    this.quest = quest;
    this.boss = boss;                       // {enemy: 'enemy533', level: 40}
    this.mode = PARTY;
    this.ta = [host.id, '', ''];
    this.tb = ['ene_' + boss.enemy.replace('enemy', '')];
    this.ready = new Set();
    this.starting = false;
    host.room = this;
  }

  members() {
    return [...this.hub.players.values()].filter((p) => p.room === this);
  }

  summary() {
    // the room list looks up every listed member: only the taken places
    return { room_type: PARTY, ta: this.ta.filter(Boolean), tb: this.tb, room_name: String(this.id), has_password: this.password ? 1 : 0, quest: this.quest };
  }

  broadcast(msg) {
    for (const p of this.members()) p.conn.send(msg);
  }

  joinMessage(p) {
    return { event: 'join_room', room_name: this.name, status: 1, characterId: p.id, character_array: this.members().map((m) => m.id),
      ta: this.ta, tb: this.tb, creator: this.host.id, roomType: PARTY, quest: this.quest };
  }

  add(p) {
    p.room = this;
    const slot = this.ta.indexOf('');
    if (slot >= 0) this.ta[slot] = p.id;
    this.broadcast(this.joinMessage(p));
  }

  full() {
    return this.members().length >= PARTY;
  }

  leave(p, why) {
    if (p.room !== this) return;
    p.room = null;
    this.ta = this.ta.map((id) => (id === p.id ? '' : id));
    this.ready.delete(p.id);
    this.broadcast({ event: 'leave_room', character_id: p.id, why });
    if (p === this.host || !this.members().length) {
      for (const m of this.members()) { m.room = null; m.conn.send({ event: 'leave_room', character_id: this.host.id }); }
      this.hub.rooms.delete(this.id);
    }
  }

  /** A system line in the room chat (the panel shows room_chat_message). */
  notice(p, text) {
    p.conn.send({ event: 'room_chat_message', room: this.name, message: Buffer.from(`<System> ${text}`, 'utf8').toString('base64') });
  }

  onMessage(p, event, msg) {
    switch (event) {
      case 'kick_user': {
        if (p !== this.host) return;
        const target = this.members().find((m) => m.id === String(msg.character_id));
        if (target && target !== p) { this.broadcast({ event: 'kick_user', character_id: target.id }); this.leave(target, 'kicked'); }
        return;
      }
      case 'ready':
        if (p === this.host && !msg.character_id) return this.start(p);
        this.ready.add(p.id);
        this.broadcast({ event: 'ready', character_array: [...this.ready] });
        return;
      case 'cancel_ready':
        this.ready.delete(p.id);
        this.broadcast({ event: 'cancel_ready', character_array: [...this.ready] });
        return;
      default:
        return;   // updateTeam / start_set_team: the party is fixed in PvE
    }
  }

  async start(host) {
    if (this.starting) return;
    const members = this.members();
    const others = members.filter((m) => m !== this.host);
    if (others.some((m) => !this.ready.has(m.id))) return this.notice(host, 'Everyone must press Ready first.');
    this.starting = true;
    const party = [this.host, ...others];
    let r = null;
    try {
      r = await pveStart(this.quest, party.map((m) => Number(m.id)));
    } catch (e) {
      console.error('[pve] start api:', e.message);
    }
    this.starting = false;
    if (!r || !r.ok) {
      this.ready.clear();
      this.broadcast({ event: 'cancel_ready', character_array: [] });
      return this.notice(host, r?.error || 'The battle could not start. Please try again.');
    }
    if (party.some((m) => m.room !== this || m.match || m.conn.closed)) return undefined;
    for (const m of party) m.room = null;
    this.hub.rooms.delete(this.id);
    const match = new PveMatch(this.hub, this.quest, { enemy: r.enemy, level: Number(r.level) }, party);
    this.hub.matches.add(match);
    match.start();
    return undefined;
  }
}

/** Creates a room for {quest} or explains why not (join_room status 0 = failed). */
export async function createPveRoom(hub, p, msg) {
  const { quests, minLevel, enabled } = await pveQuests();
  const quest = Number(msg.quest);
  const q = quests[String(quest)];
  if (!enabled || !q || p.level < minLevel) return p.conn.send({ event: 'join_room', status: 0 });
  if (p.queue) hub.dequeue(p, p.queue.type);
  p.room?.leave(p, 'new room');
  const room = new PveRoom(hub, hub.nextRoom++, p, String(msg.password || '').slice(0, 8), quest, { enemy: q.enemy, level: q.level });
  hub.rooms.set(room.id, room);
  return p.conn.send(room.joinMessage(p));
}

class PveMatch extends Match {
  constructor(hub, quest, boss, party) {
    super(hub, 'pve', PARTY, party, []);
    this.quest = quest;
    this.boss = boss;
  }

  start() {
    for (const p of this.players) p.match = this;
    console.log(`[pve] match ${this.id} quest ${this.quest} (${this.boss.enemy} lv ${this.boss.level}): ${this.ids(this.ta)}`);
    this.engineReady = this.buildEngine();
    this.battle({ event: 'info', state: 'join', ta: this.ids(this.ta), tb: ['ene_' + this.boss.enemy.replace('enemy', '')] });
    this.timer = setTimeout(() => this.loadTimeout(), 90_000);
  }

  async buildEngine() {
    try {
      const chars = await battleCharacters(this.ids(this.players));
      if (this.players.some((p) => !chars[p.id])) throw new Error('missing character data');
      this.director = new BattleDirector({
        dataDir: config.dataDir,
        teams: { a: this.ta.map((p) => ({ id: p.id, ...chars[p.id] })), b: [] },
        pve: this.boss,
        send: (message) => this.battle(message),
        onFinish: (winners) => this.finish(winners),
        log: (m) => console.log(`[pve] match ${this.id}: ${m}`),
      });
      return true;
    } catch (e) {
      console.error(`[pve] match ${this.id} engine: ${e.stack || e}`);
      this.abort();
      return false;
    }
  }

  async finish(winnerIds) {
    if (this.over) return;
    this.over = true;
    clearTimeout(this.timer);
    const won = Array.isArray(winnerIds) && winnerIds.length > 0;
    console.log(`[pve] match ${this.id} over: ${winnerIds === null ? 'error' : won ? 'won' : 'lost'}`);
    let r = null;
    if (winnerIds !== null) {
      try {
        r = await pveFinish({
          matchKey: this.key, quest: this.quest, won,
          members: this.ids(this.ta).map(Number),
          stayed: this.ta.filter((p) => !this.left.has(p.id)).map((p) => Number(p.id)),
        });
      } catch (e) {
        console.error(`[pve] match ${this.id} finish api: ${e.message}`);
      }
      this.battle({ event: 'command', state: 'battle_finish', winnerIDs: winnerIds, reward: r?.reward ?? {}, score: r?.score ?? {} });
    }
    this.release();
  }
}
