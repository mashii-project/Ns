// Players, lobby chat, quick match / tournament queues and private rooms.
import { authSession } from './api.js';
import { config } from './config.js';
import { Match } from './match.js';
import { createPveRoom } from './pve.js';
import { ChatHub } from './chat.js';

export class Hub {
  constructor() {
    this.players = new Map();     // character id (string) -> Player
    this.queues = { quick: [], tournament: [] };
    this.rooms = new Map();       // room id (number) -> Room
    this.matches = new Set();
    this.nextRoom = 100001;
    this.chatHub = new ChatHub();      // the in-game chat: its own connections (place "chat")
    setInterval(() => this.matchQueues(), 2000).unref();
  }

  attach(conn) {
    conn.on('message', (msg) => this.onMessage(conn, msg).catch((e) => {
      console.error(`[pvp] ${conn.player?.id ?? '-'} ${msg?.event}: ${e.stack || e}`);
    }));
    conn.on('close', (reason) => {
      try {
        if (conn.chatUser) return this.chatHub.close(conn);
        this.onClose(conn, reason);
      } catch (e) {
        console.error(`[pvp] ${conn.player?.id ?? '-'} close: ${e.stack || e}`);
      }
    });
  }

  get onlineCount() {
    return this.players.size;
  }

  async onMessage(conn, msg) {
    const event = String(msg?.event || '');
    if (conn.chatUser) return this.chatHub.onMessage(conn, msg);
    if (!conn.player) {
      if (event !== 'auth') return;
      if (msg.place === 'chat') return this.chatHub.auth(conn, msg);
      return this.auth(conn, msg);
    }
    const p = conn.player;
    switch (event) {
      case 'auth': return conn.send({ event: 'auth', status: 1 });
      case 'system_get_user': return conn.send({ event: 'system_get_user', users: this.onlineCount });
      case 'room_chat_message': return this.chat(p, msg.message);
      case 'get_room_summary': return conn.send(this.roomSummary(p));
      case 'enqueue': return p.place === 'pve' ? undefined : this.enqueue(p, 'quick', msg.mode);
      case 'enqueueTournament': return p.place === 'pve' ? undefined : this.enqueue(p, 'tournament', msg.mode);
      case 'dequeue': return this.dequeue(p, 'quick');
      case 'dequeueTournament': return this.dequeue(p, 'tournament');
      case 'battle_msg': return p.match?.fromPlayer(p, msg.message);
      case 'join_room': return this.joinRoom(p, msg);
      case 'ready':
      case 'cancel_ready':
      case 'kick_user':
      case 'start_set_team':
      case 'updateTeam':
        return p.room?.onMessage(p, event, msg);
      default:
        return undefined;
    }
  }

  async auth(conn, msg) {
    let ch = null;
    try {
      ch = await authSession(msg.sessionKey);
    } catch (e) {
      console.error('[pvp] auth api:', e.message);
    }
    if (!ch || conn.closed) {
      conn.send({ event: 'auth', status: 0 });
      return conn.close('auth failed');
    }
    const id = String(ch.id);
    const old = this.players.get(id);
    if (old) old.conn.close('signed in elsewhere');
    const place = msg.place === 'pve' ? 'pve' : 'pvp';   // Cooperative Hunting or the Arena (patched Socket.login)
    const player = { id, place, sessionKey: String(msg.sessionKey), name: ch.name, level: ch.level, rank: ch.rank, gender: ch.gender, premium: ch.premium, skills: ch.skills, conn, queue: null, room: null, match: null, chat: [] };
    conn.player = player;
    this.players.set(id, player);
    conn.send({ event: 'auth', status: 1 });
    this.broadcastLobby({ event: 'online_count', count: this.onlineCount });
    console.log(`[pvp] + ${id} ${ch.name} (lv ${ch.level}), online ${this.onlineCount}`);
  }

  onClose(conn, reason) {
    const p = conn.player;
    if (!p || this.players.get(p.id) !== p) return;
    this.players.delete(p.id);
    if (p.queue) this.dequeue(p, p.queue.type);
    p.room?.leave(p, 'disconnect');
    p.match?.disconnect(p);
    this.broadcastLobby({ event: 'online_count', count: this.onlineCount });
    console.log(`[pvp] - ${p.id} (${reason}), online ${this.onlineCount}`);
  }

  // ---- lobby -------------------------------------------------------------

  lobbyPlayers(place = null) {
    return [...this.players.values()].filter((p) => !p.room && !p.match && (!place || p.place === place));
  }

  broadcastLobby(msg, place = null) {
    for (const p of this.lobbyPlayers(place)) p.conn.send(msg);
  }

  /** room_chat_message: base64 "Name: text". The name is replaced by the real one. */
  chat(p, message) {
    const now = Date.now();
    p.chat = p.chat.filter((t) => now - t < 60_000);
    if (p.chat.length >= config.maxChatPerMinute) return;
    p.chat.push(now);
    let text = Buffer.from(String(message || '').slice(0, 1024), 'base64').toString('utf8');
    const colon = text.indexOf(': ');
    text = (colon >= 0 ? text.slice(colon + 2) : text).replace(/[\r\n\t]/g, ' ').trim().slice(0, 120);
    if (!text) return;
    const out = Buffer.from(`${p.name}: ${text}`, 'utf8').toString('base64');
    if (p.room) return p.room.broadcast({ event: 'room_chat_message', room: p.room.name, message: out });
    if (p.match) return p.match.broadcast({ event: 'room_chat_message', room: 'battle', message: out });
    return this.broadcastLobby({ event: 'room_chat_message', room: 'lobby', message: out }, p.place);
  }

  /** The rooms of the player's place (Arena rooms or Cooperative Hunting rooms). */
  roomSummary(p = null) {
    const kind = p?.place === 'pve' ? 'pve' : 'pvp';
    const rooms = [...this.rooms.values()].filter((r) => (r.kind || 'pvp') === kind);
    const chars = new Map();
    for (const r of rooms) for (const p of r.members()) chars.set(p.id, p);
    return {
      event: 'get_room_summary',
      pktver: 1,
      room_array: rooms.map((r) => r.summary()),
      char_array: [...chars.values()].map((p) => ({
        char_id: p.id, source: '', source_id: p.id, char_name: p.name, char_level: p.level,
        char_skills: p.skills || '', element1: 0, element2: 0, element3: 0,
      })),
      char_count: chars.size,
      char_loaded: true,
    };
  }

  // ---- queues --------------------------------------------------------------

  async enqueue(p, type, mode) {
    mode = Math.min(3, Math.max(1, Number(mode) || 1));
    if (p.match || p.room) return;
    // fresh level (matching) and tickets (a tournament match takes one)
    let ch = null;
    try {
      ch = await authSession(p.sessionKey);
    } catch (e) {
      console.error('[pvp] enqueue api:', e.message);
    }
    if (!ch || p.conn.closed) return p.conn.close('session ended');
    Object.assign(p, { level: ch.level, rank: ch.rank, skills: ch.skills, premium: ch.premium });
    if (ch.level < config.minLevel) return;
    if (type === 'tournament' && !(ch.tickets > 0)) return;
    if (p.match || p.room) return;
    if (p.queue) this.dequeue(p, p.queue.type);
    p.queue = { type, mode, since: Date.now() };
    this.queues[type].push(p);
    this.matchQueues();
  }

  dequeue(p, type) {
    this.queues[type] = this.queues[type].filter((q) => q !== p);
    p.queue = null;
  }

  /** Level window of a waiting player: ±5, then ±10 after a minute, then ±15. */
  window(p, now) {
    const steps = config.matchWindow;
    return steps[Math.min(steps.length - 1, Math.floor((now - p.queue.since) / config.matchWidenMs))];
  }

  matchQueues() {
    const now = Date.now();
    for (const type of Object.keys(this.queues)) {
      for (const mode of [1, 2, 3]) {
        let waiting = this.queues[type].filter((p) => p.queue?.mode === mode && !p.match);
        waiting.sort((a, b) => a.queue.since - b.queue.since);
        const need = mode * 2;
        while (waiting.length >= need) {
          const first = waiting[0];
          const group = [first];
          for (const q of waiting.slice(1)) {
            if (group.length >= need) break;
            const ok = group.every((g) => Math.abs(g.level - q.level) <= Math.min(this.window(g, now), this.window(q, now)));
            if (ok) group.push(q);
          }
          if (group.length < need) {
            waiting = waiting.slice(1);   // nobody fits the oldest yet; try the next one
            continue;
          }
          for (const g of group) this.dequeue(g, type);
          waiting = waiting.filter((w) => !group.includes(w));
          this.startMatch(type, mode, group);
        }
      }
    }
  }

  /** Split a group into two teams with close level sums (highest levels alternate). */
  startMatch(type, mode, group) {
    const sorted = [...group].sort((a, b) => b.level - a.level);
    const ta = [], tb = [];
    let sa = 0, sb = 0;
    for (const p of sorted) {
      if ((ta.length < mode && sa <= sb) || tb.length >= mode) { ta.push(p); sa += p.level; } else { tb.push(p); sb += p.level; }
    }
    const match = new Match(this, type, mode, ta, tb);
    this.matches.add(match);
    match.start();
  }

  endMatch(match) {
    this.matches.delete(match);
  }

  // ---- private rooms (Stage A: create / join / leave) -----------------------

  joinRoom(p, msg) {
    if (msg.place) p.place = msg.place === 'pve' ? 'pve' : 'pvp';
    if (msg.room_name === 'lobby') {
      p.room?.leave(p, 'lobby');
      if (p.match?.phase === 'ended') p.match.leaveEnded(p);   // no rematch
      return p.conn.send({ event: 'join_room', room_name: 'lobby', status: 1, characterId: p.id, character_array: [p.id], ta: [], tb: [], creator: '', roomType: 0 });
    }
    if (p.match) return undefined;
    if (p.level < config.minLevel) return p.conn.send({ event: 'join_room', status: 0 });
    if ((msg.room_name === undefined || msg.room_name === null || msg.room_name === '') && (p.place === 'pve' || Number(msg.quest) > 0)) {
      p.place = 'pve';
      return createPveRoom(this, p, msg);
    }
    if (msg.room_name === undefined || msg.room_name === null || msg.room_name === '') {
      if (p.queue) this.dequeue(p, p.queue.type);
      p.room?.leave(p, 'new room');
      const room = new Room(this, this.nextRoom++, p, String(msg.password || '').slice(0, 8), Math.min(3, Math.max(1, Number(msg.mode) || 1)));
      this.rooms.set(room.id, room);
      return p.conn.send({ event: 'join_room', room_name: room.name, character_array: [p.id], status: 1, characterId: p.id,
        ta: room.ta, tb: room.tb, creator: p.id, roomType: room.mode });
    }
    const room = this.rooms.get(Number(String(msg.room_name).replace('room:', '')));
    if (!room || (room.kind || 'pvp') !== (p.place === 'pve' ? 'pve' : 'pvp')) return p.conn.send({ event: 'join_room', status: 0 });
    if (room.password && room.password !== String(msg.password || '')) return p.conn.send({ event: 'join_room', status: 2 });
    if (room.kind === 'pve' ? room.full() : room.members().length >= room.mode * 2) return p.conn.send({ event: 'join_room', status: 3 });
    p.room?.leave(p, 'other room');
    if (p.queue) this.dequeue(p, p.queue.type);
    return room.add(p);
  }
}

class Room {
  constructor(hub, id, host, password, mode) {
    this.hub = hub;
    this.id = id;
    this.name = 'room:' + id;
    this.host = host;
    this.password = password;
    this.mode = mode;
    this.ta = [host.id, '', ''].slice(0, mode);
    this.tb = ['', '', ''].slice(0, mode);
    this.ready = new Set();
    host.room = this;
  }

  members() {
    return [...this.hub.players.values()].filter((p) => p.room === this);
  }

  summary() {
    return { room_type: this.mode, ta: this.ta, tb: this.tb, room_name: this.name, has_password: this.password ? 1 : 0, quest: 0 };
  }

  broadcast(msg) {
    for (const p of this.members()) p.conn.send(msg);
  }

  add(p) {
    p.room = this;
    const slot = this.tb.indexOf('') >= 0 ? ['tb', this.tb.indexOf('')] : ['ta', this.ta.indexOf('')];
    if (slot[1] >= 0) this[slot[0]][slot[1]] = p.id;
    this.broadcast({ event: 'join_room', room_name: this.name, status: 1, characterId: p.id,
      character_array: this.members().map((m) => m.id), ta: this.ta, tb: this.tb, creator: this.host.id, roomType: this.mode });
  }

  leave(p, why) {
    if (p.room !== this) return;
    p.room = null;
    this.ta = this.ta.map((id) => (id === p.id ? '' : id));
    this.tb = this.tb.map((id) => (id === p.id ? '' : id));
    this.ready.delete(p.id);
    this.broadcast({ event: 'leave_room', character_id: p.id, why });
    if (p === this.host || !this.members().length) {
      for (const m of this.members()) { m.room = null; m.conn.send({ event: 'leave_room', character_id: this.host.id }); }
      this.hub.rooms.delete(this.id);
    }
  }

  onMessage(p, event, msg) {
    switch (event) {
      case 'kick_user': {
        if (p !== this.host) return;
        const target = this.members().find((m) => m.id === String(msg.character_id));
        if (target && target !== p) { this.broadcast({ event: 'kick_user', character_id: target.id }); this.leave(target, 'kicked'); }
        return;
      }
      case 'start_set_team':
        if (p === this.host) this.broadcast({ event: 'start_set_team' });
        return;
      case 'updateTeam': {
        if (p !== this.host) return;
        const ids = new Set(this.members().map((m) => m.id));
        const clean = (arr) => (Array.isArray(arr) ? arr : []).slice(0, this.mode).map((x) => (ids.has(String(x)) ? String(x) : ''));
        this.ta = clean(msg.ta); this.tb = clean(msg.tb);
        this.broadcast({ event: 'updateTeam', ta: this.ta, tb: this.tb });
        return;
      }
      case 'ready':
        this.ready.add(p.id);
        this.broadcast({ event: 'ready', character_array: [...this.ready] });
        if (p === this.host && msg.ta && msg.tb) this.tryStart();
        return;
      case 'cancel_ready':
        this.ready.delete(p.id);
        this.broadcast({ event: 'cancel_ready', character_array: [...this.ready] });
        return;
      default:
    }
  }

  tryStart() {
    const ta = this.ta.filter(Boolean), tb = this.tb.filter(Boolean);
    if (ta.length !== this.mode || tb.length !== this.mode) return;
    const byId = new Map(this.members().map((m) => [m.id, m]));
    if (![...ta, ...tb].every((id) => byId.has(id) && (this.ready.has(id) || id === this.host.id))) return;
    const players = [...ta, ...tb].map((id) => byId.get(id));
    for (const m of players) m.room = null;
    this.hub.rooms.delete(this.id);
    const match = new Match(this.hub, 'private', this.mode, ta.map((id) => byId.get(id)), tb.map((id) => byId.get(id)));
    this.hub.matches.add(match);
    match.start();
  }
}
