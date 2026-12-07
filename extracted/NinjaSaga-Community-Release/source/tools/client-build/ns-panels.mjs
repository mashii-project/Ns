// Ninja Sage's screen art (sources/ninja-sage/client/swfpanels/<Name>.swf, LZMA-compressed) as
// zlib SWFs in client/gj/ns, where the client loads them (Panel.gjNsScreenOpen), and the battle
// backgrounds of its missions (client/mission/mission_<n>.swf, root clip "BattleBG") in
// client/gj/ns/bg (Panel.gjUiBattle "nsbg"). Run after adding a Ninja Sage screen to the client;
// build.mjs copies client/gj as it is.
//
//   node ns-panels.mjs [Name | mission_<n> ...]      (default: every screen in SCREENS and BGS)
import { spawnSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { deflateSync } from 'node:zlib';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const FFDEC = process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe';
const SRC = join(root, 'sources', 'ninja-sage', 'client', 'swfpanels');
const OUT = join(root, 'client', 'gj', 'ns');
const MISSIONS = join(root, 'sources', 'ninja-sage', 'client', 'mission');

// the Ninja Sage screens the client uses
const SCREENS = ['SpecialDeals', 'EventMenu', 'WelcomeLogin', 'ExoticPackage', 'SpiritOfOrientSet', 'NecromancerSet', 'TearsOfKingdomSet', 'AncientRuinsSet',
  'MechbuserSet', 'FireBeastSet', 'NightingaleSet', 'MonolithSet', 'HanyaoniSet', 'DesertDwellerSet', 'SpinMission',
  'DailyGacha', 'HalloweenGacha', 'ChristmasGacha', 'GiveawayCenter', 'LimitedStore', 'PvpLeaderboard', 'ArenaLeague',
  'HalloweenMenu', 'ChristmasMenu', 'ConfrontingDeathMenu', 'FeastOfGratitudeMenu', 'PhantomKyunokiMenu', 'HalloweenTraining',
  'DragonHunt', 'DragonHuntDetail', 'DragonHuntReward', 'DragonGacha', 'JusticeBadge', 'MonsterHunter', 'DivineTree',
  'ContestShop', 'ChuninPackages', 'ElementalArsPackage', 'PetCombination',
  // the Crew building (docs/ninja-sage-port/CREW.md)
  'CrewCreate', 'CrewVillage', 'CrewHall', 'CrewBattle', 'CrewMiniGame',
  // the Encyclopedia's Effects screen (its other five screens are cut from NinjaSage.swf: core_panels.py)
  'EncyclopediaEffect',
  // the Recharge screen's ticket exchange
  'RedeemTicket',
  // the Arena village's Profile (our Arena's statistics) and Preset (saved gear sets)
  'ArenaStatistic', 'ArenaPreset'];
// the mission battle backgrounds the client uses: Monster Hunter's and the season events' bosses'
// (tools/ninjasage/port_events.py -> gamedata ns/events.json "bg") and the Encyclopedia practice
// battle's (tools/ninjasage/port_encyclopedia.py -> gamedata ns/encyclopedia.json "background")
const EVENTS = join(root, 'server', 'storage', 'app', 'gamedata', 'ns', 'events.json');
const ENCY = join(root, 'server', 'storage', 'app', 'gamedata', 'ns', 'encyclopedia.json');
const BGS = [...new Set(['mission_1024', 'mission_1037', ...(existsSync(EVENTS)
  ? Object.values(JSON.parse(readFileSync(EVENTS, 'utf8'))).flatMap((e) => (e.bosses || []).flatMap((b) => String(b.bg || '').split(','))).filter((bg) => /^mission_\d+$/.test(bg || ''))
  : []), ...(existsSync(ENCY) ? JSON.parse(readFileSync(ENCY, 'utf8')).background : [])])];

// bitmap ids of "NINJA SAGE" logos in a screen
const LOGOS = { HalloweenMenu: [76], RedeemTicket: [10] };
// static texts that get our words (ns-texts.py; only characters the screen's font has):
// the Shadow War league table shows the Arena's leagues (config game.pvp.league.leagues)
const TEXTS = {
  ArenaLeague: { 6: 'PvP Leagues', 614: '0-100', 616: '101-250', 618: '251-500', 620: '501-1000',
    622: '1001-1500', 624: '1501-2000', 626: '2001-3000', 628: '3001+' },
  // a castle goes to the crew with the most damage on it (CREW.md), so the ranking shows damage
  CrewBattle: { 536: 'Damage' },
  // Shadow War attacks and defences are our Arena's Quick Matches and Tournaments
  // (App\Game\Ui\Panels\ArenaStatistic); the main screen's win rate fields are made wider for the
  // longer words ({ text, width }: the field's width in pixels of the art)
  ArenaStatistic: { 65: 'ARENA PROFILE STATISTIC', 75: { text: 'Win Rate Tournament', width: 420 },
    736: { text: 'Win Rate Tournament', width: 420 }, 81: { text: 'Win Rate Quick Match', width: 420 },
    738: { text: 'Win Rate Quick Match', width: 420 }, 797: '*Season stats are kept from Season 1',
    801: 'QUICK MATCH PERFORMANCE', 825: 'QUICK MATCH PERFORMANCE', 802: 'Quick Matches', 827: 'Quick Matches',
    804: 'Quick Match Wins', 829: 'Quick Match Wins', 806: 'Win Rate Quick Match', 831: 'Quick Match Win Rate',
    808: 'TOURNAMENT PERFORMANCE', 833: 'TOURNAMENT PERFORMANCE', 809: 'Tournaments', 835: 'Tournaments',
    811: 'Tournament Wins', 837: 'Tournament Wins', 813: 'Win Rate Tournament', 839: 'Tournament Win Rate',
    862: 'Seasons Played' },
  // Ninja Sage's Edit opens its editors; ours keeps the gear, jutsu and pet on now (App\Game\Ui\Panels\ArenaPreset)
  ArenaPreset: { 25: 'Save', 29: 'Save', 31: 'Save', 33: 'Save' },
};
const BRAND_LOGO = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..', 'client', 'gj', 'brand', 'logo-512x226.png');

const names = process.argv.slice(2).length ? process.argv.slice(2) : [...SCREENS, ...BGS];
const tmp = mkdtempSync(join(tmpdir(), 'gj-ns-'));
mkdirSync(join(OUT, 'bg'), { recursive: true });
let bad = 0;
for (const name of names) {
  const bg = /^mission_\d+$/.test(name);
  const src = bg ? join(MISSIONS, name + '.swf') : join(SRC, name + '.swf');
  if (!existsSync(src)) { console.log(`MISSING ${src}`); bad++; continue; }
  const fws = join(tmp, name + '.swf');
  // some sources are not compressed at all (FWS): FFDec's -decompress refuses those
  if (readFileSync(src).toString('latin1', 0, 3) === 'FWS') {
    copyFileSync(src, fws);
  } else {
    const r = spawnSync(FFDEC, ['-decompress', src, fws], { encoding: 'utf8' });
    if (r.status !== 0 || !existsSync(fws)) { console.log(`FAILED ${name}: ${r.stdout}${r.stderr}`); bad++; continue; }
  }
  // the "NINJA SAGE" logo pictures some screens carry become Genjutsu's (brand/compose.py)
  for (const id of LOGOS[name] || []) {
    const rep = spawnSync(FFDEC, ['-replace', fws, fws, String(id), BRAND_LOGO], { encoding: 'utf8' });
    if (rep.status !== 0) { console.log(`FAILED ${name}: logo ${id}: ${rep.stdout}${rep.stderr}`); bad++; }
  }
  if (TEXTS[name]) {
    const out = fws.replace(/\.swf$/, '-texts.swf');
    const t = spawnSync('python', [join(here, 'ns-texts.py'), fws, out, JSON.stringify(TEXTS[name])], { encoding: 'utf8' });
    if (t.status !== 0 || !existsSync(out)) { console.log(`FAILED ${name}: texts: ${t.stdout}${t.stderr}`); bad++; continue; }
    renameSync(out, fws);
  }
  const buf = readFileSync(fws);
  if (buf.toString('latin1', 0, 3) !== 'FWS') { console.log(`FAILED ${name}: not FWS after decompress`); bad++; continue; }
  const head = Buffer.from(buf.subarray(0, 8));
  head.write('CWS', 0, 'latin1');
  writeFileSync(join(OUT, bg ? 'bg' : '', name + '.swf'), Buffer.concat([head, deflateSync(buf.subarray(8), { level: 9 })]));
  console.log(`ok   ${name}`);
}
rmSync(tmp, { recursive: true, force: true });
process.exit(bad ? 1 : 0);
