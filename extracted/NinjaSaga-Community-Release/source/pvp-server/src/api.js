// Calls to the game server (Laravel) internal API: localhost + shared secret.
import { config } from './config.js';

async function post(path, body) {
  const res = await fetch(config.apiUrl + path, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json', 'X-Internal-Secret': config.secret },
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(8000),
  });
  if (!res.ok) throw new Error(`${path}: HTTP ${res.status}`);
  return res.json();
}

/** The character of a live game session, or null. */
export async function authSession(sessionKey) {
  if (!/^[0-9a-f]{32}$/.test(String(sessionKey || ''))) return null;
  const r = await post('/internal/pvp/auth', { sessionKey });
  return r && r.ok ? r.character : null;
}

/** Battle data of characters: { id: {raw, pet, senjutsu} } */
export async function battleCharacters(ids) {
  const r = await post('/internal/pvp/characters', { ids });
  return r && r.ok ? r.characters : {};
}

/** Record a finished battle (points, win/lose counts). */
export async function recordBattle(result) {
  return post('/internal/pvp/result', result);
}

// ---- Cooperative Hunting (PvE) -------------------------------------------------------------

let questCache = null;

/** { quest: {enemy, level, energy}, ... } from the game server (cached for a minute). */
export async function pveQuests() {
  if (questCache && Date.now() - questCache.at < 60_000) return questCache.data;
  const r = await post('/internal/pve/quests', {});
  questCache = { at: Date.now(), data: r && r.ok ? r : { quests: {}, minLevel: 20, enabled: false } };
  return questCache.data;
}

/** A room starts: energy is taken from everyone. -> {ok, enemy, level} | {ok: false, error} */
export async function pveStart(quest, members) {
  return post('/internal/pve/start', { quest, members });
}

/** A battle ended: rewards and score for those still in it. -> {ok, reward, score} */
export async function pveFinish(body) {
  return post('/internal/pve/finish', body);
}

// ---- In-game chat ------------------------------------------------------------------------

/** /internal/chat/<path>: auth, profile, friends, log, history, friend-request. */
export async function chatApi(path, body) {
  return post('/internal/chat/' + path, body);
}
