// In-game chat: Global, Clan and Friends private messages (Panel.gjChat* in the client).
//
// The client opens a second socket.io connection to this server and signs in with
// {event: auth, sessionKey, place: "chat"}. Messages, both ways, are JSON with an "event":
//   client -> server  chat_send {channel: global|clan|pm, to?, text}
//                     chat_open {channel, with?}       history of a channel / a private talk
//                     chat_friends                      the friend list with who is online
//                     chat_add_friend {target}          a friend request (or accepting one)
//   server -> client  chat_hello {me, online, minLevel, maxLength}
//                     chat_msg {id, channel, from: {id, name, level}, to, text, time}
//                     chat_history {channel, with, messages}
//                     chat_friends {friends: [{id, name, level, online}]}
//                     chat_online {count}
//                     chat_notice {text}   chat_delete {id}
// Every message is stored by the game server (moderation, history); staff deletes and mutes
// arrive on /internal/chat/* (index.js).
import { chatApi } from './api.js';

const RATE = { burst: 5, perSeconds: 10, minGapMs: 1200 };
const MAX_HISTORY = 40;

// Masked words (whole words, any case): kept short on purpose; the admin panel has the log.
const BAD = ['fuck', 'fucking', 'shit', 'bitch', 'cunt', 'nigger', 'nigga', 'faggot', 'whore', 'slut',
  'amk', 'aq', 'orospu', 'piç', 'sik', 'siktir', 'yarrak', 'göt', 'ananı', 'pezevenk', 'ibne'];
const BAD_RE = new RegExp(`(^|[^\\p{L}])(${BAD.map((w) => w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|')})(?=$|[^\\p{L}])`, 'giu');

export function cleanText(text, maxLength) {
  let t = String(text ?? '').replace(/[\u0000-\u001f\u007f<>]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, maxLength);
  t = t.replace(BAD_RE, (m, pre, word) => pre + '*'.repeat([...word].length));
  return t;
}

export class ChatHub {
  constructor() {
    this.users = new Map();          // character id (string) -> chat user
    this.global = [];                // recent global messages (also stored by the game server)
    this.minLevel = 3;
    this.maxLength = 150;
    this.loadedGlobal = false;
  }

  get onlineCount() {
    return this.users.size;
  }

  async auth(conn, msg) {
    let r = null;
    try {
      r = await chatApi('auth', { sessionKey: String(msg.sessionKey || '') });
    } catch (e) {
      console.error('[chat] auth api:', e.message);
    }
    if (!r?.ok || conn.closed) {
      conn.send({ event: 'auth', status: 0 });
      return conn.close('chat auth failed');
    }
    const p = r.profile;
    const id = String(p.id);
    const old = this.users.get(id);
    if (old) old.conn.close('chat elsewhere');
    const user = { id, profile: p, friends: new Set((p.friends || []).map(String)), conn, sent: [], lastAt: 0 };
    conn.chatUser = user;
    this.users.set(id, user);
    conn.send({ event: 'auth', status: 1 });
    conn.send({ event: 'chat_hello', me: this.pub(user), online: this.onlineCount, minLevel: this.minLevel, maxLength: this.maxLength });
    this.broadcast({ event: 'chat_online', count: this.onlineCount });
    this.tellFriends(user, true);
  }

  close(conn) {
    const u = conn.chatUser;
    if (!u || this.users.get(u.id) !== u) return;
    this.users.delete(u.id);
    this.broadcast({ event: 'chat_online', count: this.onlineCount });
    this.tellFriends(u, false);
  }

  pub(u) {
    const p = u.profile;
    return { id: p.id, name: p.name, level: p.level, clan: p.clanName || '', staff: !!p.staff, premium: !!p.premium };
  }

  broadcast(msg, filter = null) {
    for (const u of this.users.values()) if (!filter || filter(u)) u.conn.send(msg);
  }

  tellFriends(u, online) {
    for (const f of u.friends) {
      const other = this.users.get(f);
      if (other) other.conn.send({ event: 'chat_friend_online', id: u.profile.id, name: u.profile.name, online });
    }
  }

  async onMessage(conn, msg) {
    const u = conn.chatUser;
    if (!u) return;
    switch (String(msg.event || '')) {
      case 'chat_send': return this.send(u, msg);
      case 'chat_open': return this.open(u, msg);
      case 'chat_friends': return this.friends(u);
      case 'chat_add_friend': return this.addFriend(u, msg);
      case 'chat_online': return u.conn.send({ event: 'chat_online', count: this.onlineCount });
      default: return undefined;
    }
  }

  notice(u, text) {
    u.conn.send({ event: 'chat_notice', text });
  }

  /** Room for one more message (5 per 10 s, 1.2 s apart). */
  allowed(u) {
    const now = Date.now();
    u.sent = u.sent.filter((t) => now - t < RATE.perSeconds * 1000);
    if (u.sent.length >= RATE.burst || now - u.lastAt < RATE.minGapMs) return false;
    u.sent.push(now);
    u.lastAt = now;
    return true;
  }

  async send(u, msg) {
    const channel = String(msg.channel || '');
    const p = u.profile;
    if (!['global', 'clan', 'pm'].includes(channel)) return undefined;
    if (p.mutedUntil && p.mutedUntil * 1000 > Date.now()) {
      return this.notice(u, 'You are muted in the chat until ' + new Date(p.mutedUntil * 1000).toISOString().slice(0, 16).replace('T', ' ') + ' UTC.');
    }
    const text = cleanText(msg.text, this.maxLength);
    if (!text) return undefined;
    if (channel === 'global' && p.level < this.minLevel && !p.staff) return this.notice(u, `Global chat opens at level ${this.minLevel}.`);
    if (channel === 'clan' && !p.clanId) return this.notice(u, 'You are not in a clan.');
    let to = 0;
    if (channel === 'pm') {
      to = Number(msg.to) || 0;
      if (!u.friends.has(String(to))) return this.notice(u, 'You can only message your friends.');
    }
    if (!this.allowed(u)) return this.notice(u, 'You are sending messages too fast.');

    const out = { event: 'chat_msg', id: 0, channel, from: this.pub(u), to, text, time: Math.floor(Date.now() / 1000) };
    try {
      const r = await chatApi('log', { messages: [{ channel, from: p.id, to, clanId: p.clanId, text }] });
      out.id = r?.ids?.[0] || 0;
    } catch (e) {
      console.error('[chat] log api:', e.message);
    }
    if (channel === 'global') {
      this.global.push(out);
      if (this.global.length > MAX_HISTORY) this.global.shift();
      this.broadcast(out);
    } else if (channel === 'clan') {
      this.broadcast(out, (x) => x.profile.clanId === p.clanId);
    } else {
      u.conn.send(out);
      const other = this.users.get(String(to));
      if (other && other.friends.has(u.id)) other.conn.send(out);
    }
    return undefined;
  }

  async open(u, msg) {
    const channel = String(msg.channel || '');
    const p = u.profile;
    if (channel === 'global') {
      if (!this.loadedGlobal) await this.loadGlobal();
      return u.conn.send({ event: 'chat_history', channel, with: 0, messages: this.global.slice(-30) });
    }
    if (channel === 'clan') {
      if (!p.clanId) return u.conn.send({ event: 'chat_history', channel, with: 0, messages: [] });
      return this.history(u, channel, p.clanId, 0, 0);
    }
    if (channel === 'pm') {
      const other = Number(msg.with) || 0;
      if (!u.friends.has(String(other))) return undefined;
      return this.history(u, channel, p.id, other, other);
    }
    return undefined;
  }

  async history(u, channel, a, b, withId) {
    try {
      const r = await chatApi('history', { channel, a, b });
      u.conn.send({ event: 'chat_history', channel, with: withId, messages: (r?.messages || []).map((m) => ({ event: 'chat_msg', ...m })) });
    } catch (e) {
      console.error('[chat] history api:', e.message);
    }
  }

  async loadGlobal() {
    this.loadedGlobal = true;
    try {
      const r = await chatApi('history', { channel: 'global', a: 0, b: 0 });
      const older = (r?.messages || []).map((m) => ({ event: 'chat_msg', ...m }));
      const known = new Set(this.global.map((m) => m.id));
      this.global = [...older.filter((m) => !known.has(m.id)), ...this.global].slice(-MAX_HISTORY);
    } catch (e) {
      this.loadedGlobal = false;
      console.error('[chat] global history api:', e.message);
    }
  }

  async friends(u) {
    try {
      const r = await chatApi('friends', { characterId: u.profile.id });
      const list = (r?.friends || []).map((f) => ({ ...f, online: this.users.has(String(f.id)) }));
      u.friends = new Set(list.map((f) => String(f.id)));
      list.sort((x, y) => (y.online - x.online) || (y.level - x.level));
      u.conn.send({ event: 'chat_friends', friends: list });
    } catch (e) {
      console.error('[chat] friends api:', e.message);
    }
  }

  async addFriend(u, msg) {
    const target = Number(msg.target) || 0;
    if (!target || String(target) === u.id) return undefined;
    if (!this.allowed(u)) return this.notice(u, 'Please wait a moment.');
    try {
      const r = await chatApi('friend-request', { from: u.profile.id, to: target });
      this.notice(u, r?.message || 'Friend request failed.');
      const other = this.users.get(String(target));
      if (r?.ok && r.accepted) {
        u.friends.add(String(target));
        if (other) {
          other.friends.add(u.id);
          this.notice(other, `${u.profile.name} accepted your friend request.`);
          this.friends(other);
        }
        this.friends(u);
      } else if (r?.ok && other) {
        other.conn.send({ event: 'chat_friend_request', from: this.pub(u) });
      }
    } catch (e) {
      console.error('[chat] friend api:', e.message);
      this.notice(u, 'Friend request failed.');
    }
    return undefined;
  }

  // ---- moderation (from the game server, /internal/chat/*) --------------------------------

  remove(id) {
    this.global = this.global.filter((m) => m.id !== id);
    this.broadcast({ event: 'chat_delete', id });
  }

  async refresh(characterId) {
    const u = this.users.get(String(characterId));
    if (!u) return;
    try {
      const r = await chatApi('profile', { characterId: Number(characterId) });
      if (r?.ok) {
        u.profile = r.profile;
        u.friends = new Set((r.profile.friends || []).map(String));
      } else {
        u.conn.close('chat closed by staff');
      }
    } catch (e) {
      console.error('[chat] profile api:', e.message);
    }
  }
}
