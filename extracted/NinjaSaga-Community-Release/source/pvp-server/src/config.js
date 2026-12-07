// Settings from pvp-server/.env (KEY=value lines) with environment overrides.
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const file = join(dirname(fileURLToPath(import.meta.url)), '..', '.env');
const env = {};
if (existsSync(file)) {
  for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
    const m = /^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/.exec(line);
    if (m) env[m[1]] = m[2];
  }
}
const get = (k, d) => process.env[k] ?? env[k] ?? d;

export const config = {
  host: get('PVP_HOST', '127.0.0.1'),
  port: Number(get('PVP_PORT', 3000)),
  apiUrl: get('API_URL', 'http://127.0.0.1:8080').replace(/\/+$/, ''),
  secret: get('PVP_INTERNAL_SECRET', ''),
  // Game data JSON the battle engine reads (tools/gamedata/extract.mjs output).
  dataDir: get('GAME_DATA_DIR', join(dirname(fileURLToPath(import.meta.url)), '..', '..', 'server', 'storage', 'app', 'gamedata')),
  // Quick match level window: ±5, widened by 5 every minute up to ±15.
  matchWindow: [5, 10, 15],
  matchWidenMs: 60_000,
  maxChatPerMinute: 30,
  // Live PvP opens at level 10 (the village Arena menu locks it below that).
  minLevel: 10,
};
