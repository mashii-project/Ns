// Builds the ported battle engine and prints a few constants (sanity check).
import { createEngine } from '../../pvp-server/engine/runtime.js';
const logs = [];
const dataDir = new URL('../../server/storage/app/gamedata', import.meta.url).pathname.replace(/^\/([A-Z]:)/, '$1');
const t0 = performance.now();
const R = createEngine({ dataDir, log: (m) => logs.push(m) });
console.log('engine built in', Math.round(performance.now() - t0), 'ms; classes:', Object.keys(R).filter((k) => /^[A-Z]/.test(k)).length);
console.log('BattleData.EFFECT_STUN =', R.BattleData.EFFECT_STUN, '| Data.DEFAULT_WEAPON =', R.Data.DEFAULT_WEAPON);
const t1 = performance.now();
for (let i = 0; i < 5; i++) createEngine({ dataDir });
console.log('5 more engines in', Math.round(performance.now() - t1), 'ms');
if (logs.length) console.log(logs.slice(0, 10));
