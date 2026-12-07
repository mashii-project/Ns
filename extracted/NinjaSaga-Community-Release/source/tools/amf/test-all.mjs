// Runs every AMF and PvP test suite against the running local servers.
// The browser tests (tools/e2e) use their own accounts, so they can run alongside.
//   node test-all.mjs
import { spawnSync } from 'node:child_process';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
// AMF suites, then the live PvP ones (pvp-server must be running).
const suites = ['flow.mjs', 'test-economy.mjs', 'test-village.mjs', 'test-hunting.mjs', 'test-exams.mjs', 'test-gifts.mjs', 'test-talents.mjs', 'test-misc.mjs', 'test-emblem.mjs', 'test-clan.mjs', 'test-packages.mjs', 'test-events.mjs', 'test-requests.mjs', 'test-extras.mjs', 'test-visitfriend.mjs', 'test-offers.mjs', 'test-kage.mjs', 'test-gauntlet.mjs', 'test-eudemon.mjs', 'test-slevel.mjs', 'test-sstraining.mjs', 'test-daily.mjs', 'test-tailpet.mjs', 'test-luckyspin.mjs', 'test-soccer.mjs', 'test-fathersday.mjs', 'test-dailyboss.mjs', 'test-giftcode.mjs', 'test-wishtree.mjs',
  '../pvp/test-lobby.mjs', '../pvp/test-arena.mjs', '../pvp/test-battle.mjs', '../pvp/test-disconnect.mjs', '../pvp/test-pve.mjs', '../pvp/test-rematch.mjs', '../pvp/test-chat.mjs', '../pvp/test-ns-skills.mjs', '../pvp/test-ns-engine.mjs', 'test-deals.mjs', 'test-gjui.mjs', 'test-season.mjs', 'test-league.mjs'];
let failed = 0;
for (const s of suites) {
  const r = spawnSync(process.execPath, [s.split('/').pop()], { cwd: join(here, dirname(s)), encoding: 'utf8' });
  const fails = (r.stdout.match(/^FAIL.*$/gm) || []);
  console.log(`${r.status === 0 ? 'ok  ' : 'FAIL'} ${s}${fails.length ? '\n  ' + fails.join('\n  ') : ''}${r.status !== 0 && !fails.length ? '\n  ' + (r.stderr || r.stdout).trim().split('\n').slice(-3).join('\n  ') : ''}`);
  if (r.status !== 0) failed++;
}
console.log(failed ? `\n${failed} suite(s) failed` : '\nall suites passed');
process.exit(failed ? 1 : 0);
