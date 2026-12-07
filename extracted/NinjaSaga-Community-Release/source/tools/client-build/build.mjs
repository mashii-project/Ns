// Builds the Genjutsu game CDN from the original Ninja Saga 3.3.00810 client.
//
//   node build.mjs --base http://127.0.0.1:8080
//   node build.mjs --base https://genjutsu.cc
//   node build.mjs --base https://genjutsu.cc --protect on     (the release: sealed core, protect.mjs)
//
// Output: client/build/cdn/swf/3.3.00810/...  (served by nginx at <base>/cdn/)
//   1. every asset is taken from client/source first, then from the extra sets in
//      client/extra/* (only for files the original dump lacks); files are hard-linked
//   2. the three code SWFs get their server addresses rewritten to --base, so the
//      client talks only to our own server (no third-party hosts)
//   3. --protect on: the code loses its private and debug names (obfuscate.mjs), then the code,
//      network and data libraries and every panel are sealed for --base's host (protect.mjs);
//      their key is kept in client/build/seal.json, which is never served (--rekey on: a new key)
// The source folders are never modified.
import { inflateSync, deflateSync } from 'node:zlib';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { copyFileSync, existsSync, linkSync, mkdirSync, readdirSync, readFileSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { replaceStrings, listStrings } from './swf-strings.mjs';
import { applyAbcHooks, brokenMethodRefs, outOfRangeRefs } from './abc-hooks.mjs';
import { obfuscate } from './obfuscate.mjs';
import { movePlaced } from './swf-place.mjs';
import { amf3, embedBinary } from './swf-embed.mjs';
import { addPetIcon } from './pet-icons.mjs';
import { seal, open, newKey } from './protect.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const BUILD = '3.3.00810';
const FFDEC = process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe';
// stageHeight: the game shows 960 x <stageHeight> of the original 960 x 780 stage; the friends
// strip below it opens from the in-game Friends button (Panel.gjFriends).
// links off: real copies instead of hard links (the release package must not share files with the sources)
const args = { base: 'http://127.0.0.1:8080', out: join(root, 'client', 'build', 'cdn'), stageHeight: '565', protect: 'off', rekey: 'off', links: 'on' };
for (let i = 2; i < process.argv.length; i += 2) {
  const k = process.argv[i].replace(/^--/, '');
  if (!(k in args)) throw new Error(`Unknown option --${k}`);
  args[k] = process.argv[i + 1];
}
const base = args.base.replace(/\/+$/, '');
if (!/^https?:\/\/[a-z0-9.-]+(:\d+)?$/i.test(base)) throw new Error(`--base must look like https://genjutsu.cc (got ${args.base})`);
if (!['on', 'off'].includes(args.protect)) throw new Error('--protect must be on or off');

// ---------------------------------------------------------------------------
// 1. Asset sources, highest priority first. Each root contains swf/<category>/...
const sourceRoots = [join(root, 'client', 'source', BUILD)];
const extraOrder = ['ninjasaga-cc', 'shenjai47']; // direct CDN fetches beat third-party mirrors
const extraDir = join(root, 'client', 'extra');
for (const name of extraOrder) {
  const r = findAssetRoot(join(extraDir, name));
  if (r) sourceRoots.push(r);
}
// Items ported from Ninja Sage (tools/ninjasage/port_items.py): their own file names, never a clash.
const nsPort = join(root, 'client', 'ns-port');
if (existsSync(join(nsPort, 'swf'))) sourceRoots.push(nsPort);
// The icon libraries of the ported jutsu follow the jutsu SWFs there (a jutsu left out of them
// has no icon anywhere in the game), so they are made again on every build.
if (existsSync(join(nsPort, 'swf', 'skills'))) {
  const icons = spawnSync(process.env.PYTHON || 'python', [join(root, 'tools', 'ninjasage', 'skill_icons.py')], { encoding: 'utf8' });
  if (icons.status !== 0) throw new Error('skill_icons.py failed: ' + (icons.stderr || icons.error));
  console.log('icons   ' + icons.stdout.trim());
}
const nsItemsFile = join(nsPort, 'data', 'items.json');
const nsItems = amf3(withoutStaffGear(existsSync(nsItemsFile) ? JSON.parse(readFileSync(nsItemsFile, 'utf8')) : {}));

// Staff, test and developer gear (the server's GameData::STAFF_ONLY list: Dev's Weapon, Heavenly
// Punishment, the developers' own sets...) is left out of the client's data: no screen can show it.
function withoutStaffGear(items) {
  const src = readFileSync(join(root, 'server', 'app', 'Game', 'Support', 'GameData.php'), 'utf8');
  const block = src.match(/const STAFF_ONLY = \[([\s\S]*?)\];/);
  if (!block) throw new Error('GameData::STAFF_ONLY not found');
  const sections = { weapon: [['weapon', 'wpn']], skill: [['skill', 'skill']], back: [['back_item', 'back']], accessory: [['accessory', 'acsy']],
    set: [['body_set_boy', 'set'], ['body_set_girl', 'set']], hair: [['hair', 'hair']], pet: [['pet', 'pet']] };
  let dropped = 0;
  for (const [, cat, id] of block[1].matchAll(/'([a-z]+):(\d+)'/g)) {
    for (const [section, prefix] of sections[cat] || []) {
      if (items[section] && items[section][prefix + id]) {
        delete items[section][prefix + id];
        dropped++;
      }
    }
  }
  console.log(`ns items: ${dropped} staff entries left out`);
  // 3.3's Style Shop lists shop hair styles and owned ones of rarity 5 only: ported reward hair styles
  // (rarity 6: gacha, events, packages) become rarity 5, so a ninja who won one can wear it there.
  let hairs = 0;
  for (const h of Object.values(items.hair || {})) {
    if (Number(h.rarity) === 6) {
      h.rarity = 5;
      hairs++;
    }
  }
  console.log(`ns items: ${hairs} reward hair styles shown in the Style Shop once owned`);
  return items;
}

function findAssetRoot(dir) {
  if (!existsSync(dir)) return null;
  const stack = [dir];
  while (stack.length) {
    const d = stack.pop();
    // An asset root holds swf/<category>/... (e.g. swf/library, swf/panels).
    if (['library', 'panels', 'items'].some((c) => existsSync(join(d, 'swf', c)))) return d;
    for (const e of readdirSync(d, { withFileTypes: true })) if (e.isDirectory() && e.name !== '.git') stack.push(join(d, e.name));
  }
  return null;
}

function* walk(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, e.name);
    if (e.isDirectory()) yield* walk(p);
    else yield p;
  }
}

// The game is served from `live` all the time: the build is made in `dest` beside it and goes
// live in one step at the end, complete and verified. (Emptied and filled again in place, the
// folder served the original, unpatched client for minutes while a build ran.)
const live = join(args.out, 'swf', BUILD);
const dest = live + '.next';
rmSync(dest, { recursive: true, force: true });
mkdirSync(dest, { recursive: true });
const taken = new Map();
for (const src of sourceRoots) {
  let n = 0;
  for (const file of walk(join(src, 'swf'))) {
    if (!file.endsWith('.swf') || statSync(file).size === 0) continue;
    const rel = 'swf/' + relative(join(src, 'swf'), file).replaceAll('\\', '/');
    if (taken.has(rel)) continue;
    taken.set(rel, src);
    const to = join(dest, rel);
    mkdirSync(dirname(to), { recursive: true });
    if (args.links === 'off') copyFileSync(file, to);
    else try { linkSync(file, to); } catch { copyFileSync(file, to); }
    n++;
  }
  console.log(`assets  ${String(n).padStart(5)} from ${relative(root, src) || '.'}`);
}

// Genjutsu's own client assets (client/gj: UI sounds and the like), served as <build>/gj/...
const gjAssets = join(root, 'client', 'gj');
if (existsSync(gjAssets)) {
  let n = 0;
  for (const file of walk(gjAssets)) {
    const to = join(dest, 'gj', relative(gjAssets, file));
    mkdirSync(dirname(to), { recursive: true });
    copyFileSync(file, to);
    n++;
  }
  console.log(`assets  ${String(n).padStart(5)} from client/gj`);
}

// Popups whose class and art live in the shell (ninja_saga.swf): Main.loadPopupPanel still loads
// swf/panels/<name>.swf first and then takes the class from the application domain, which finds
// the shell's. No archive has these files, so an empty AS3 movie stands in (sealed like any panel).
//   popup_trial_emblem: TrialEmblemPanel, the free Ninja Emblem trial (patches/ninja_saga)
function emptySwf() {
  const tag = (code, body = Buffer.alloc(0)) => {
    const head = Buffer.alloc(2);
    head.writeUInt16LE((code << 6) | body.length, 0);
    return Buffer.concat([head, body]);
  };
  const body = Buffer.concat([
    Buffer.from([0x00]),                   // stage: an empty rectangle (Nbits 0)
    Buffer.from([0x00, 0x18, 0x01, 0x00]), // 24 fps, 1 frame
    tag(69, Buffer.from([0x08, 0, 0, 0])), // FileAttributes: ActionScript 3
    tag(1), tag(0),                        // ShowFrame, End
  ]);
  const head = Buffer.alloc(8);
  head.write('FWS', 0, 'latin1');
  head[3] = 10;
  head.writeUInt32LE(8 + body.length, 4);
  return Buffer.concat([head, body]);
}
for (const name of ['popup_trial_emblem']) {
  const rel = `swf/panels/${name}.swf`;
  if (taken.has(rel)) continue;
  const to = join(dest, rel);
  mkdirSync(dirname(to), { recursive: true });
  writeFileSync(to, emptySwf());
  taken.set(rel, 'shell');
  console.log(`assets  ${rel}: a stand-in, its class is in the shell`);
}

// ---------------------------------------------------------------------------
// 2. Code SWFs: rewrite server addresses.
// The game's files are fetched under a stamp of this build (nginx /cdn/v/<stamp>/ = /cdn/): browsers keep
// each file for good and a new build (a new stamp) makes them fetch it again. The server reads the stamp
// from build.json (App\Support\WebClient).
const STAMP = createHash('sha1').update(String(Date.now()) + Math.random()).digest('hex').slice(0, 10);
const cdnRoot = `${base}/cdn/v/${STAMP}/`;
const map = new Map([
  ['https://app.ninjasaga.com/amf_live1/', `${base}/amf/`],
  ['https://app.ninjasaga.com/crossdomain.xml', `${base}/crossdomain.xml`],
  // The loader only runs when its own URL starts with one of STATIC_SERVERS.
  ['https://ns-static-bwhcb6a5289.netdna-ssl.com/', cdnRoot],
  ['http://ns-static-bwhcb6a5289.netdna-ssl.com/', cdnRoot],
  // Links the game opens in a new tab.
  ['http://apps.facebook.com/ninjasaga/fb_buy_token.php', `${base}/store`],
  ['http://apps.facebook.com/ninjasaga_es/fb_buy_token.php', `${base}/store`],
  ['http://apps.facebook.com/ninjasaga_zh/fb_buy_token.php', `${base}/store`],
  ['http://apps.facebook.com/ninjasaga/earn-token.php', `${base}/store`],
  ['http://apps.facebook.com/ninjasaga/', `${base}/`],
  ['http://www.ninjasaga.com/', `${base}/`],
  ['http://apps.facebook.com/ninjasaga/support_form/', `${base}/support`],
  ['http://apps.facebook.com/ninjasaga/invite_friends.php', `${base}/friends`],
  ['https://www.facebook.com/pages/Ninja-Saga/315390295169855', `${base}/news`],
  ['http://www.ninjasaga.com/ninja-emblem/', `${base}/store`],
  ['http://www.ninjasaga.com/ninja-emblem/comparsion.php', `${base}/store`],
  ['http://www.ninjasaga.com/earn-token/', `${base}/store`],
  ['app.ninjasaga.com', new URL(base).hostname],
  ['registration.html', `${base}/register`],
  ['html/forgot_password.html', `${base}/forgot-password`],
  // Help links in panels taken from the ninjasaga.cc build.
  ['http://www.ninjasaga.cc/game-info/*', `${base}/game-info/`],
  ['http://www.ninjasaga.cc/', `${base}/`],
  // The connection error box: "Refresh the page" (ErrorDisplay.onClickRefresh) reloads the game
  // page, "Clear Cache" (ErrorData) opens support; the game's FAQ links go to support too.
  ['http://www.ninjasaga.com', `${base}/play`],
  ["<br>Sorry, you have lost connection to the server. You may resolve it by [<a href='http://ninjasaga.com/support/troubleshooting.php?section=get_error_2000' target='_blank'><font color='#00FFFF'><u>Clear Cache</u></font></a>].",
    `<br>Sorry, you have lost connection to the server. You may resolve it by [<a href='${base}/support' target='_blank'><font color='#00FFFF'><u>Clear Cache</u></font></a>].`],
  ['http://www.ninjasaga.com/event_lucky_draw/?lang=en', `${base}/news`],
  ['http://www.ninjasaga.com/event_lucky_draw/?lang=zh', `${base}/news`],
  ['http://payment.ninjasaga.com/payment.php?id=', `${base}/store?`],
  ['http://www.ninjasaga.com/myspace/earn-token.php?uid=', `${base}/store?`],
  ['http://www.ninjasaga.com/support/clan_join_faq.php', `${base}/support`],
  ['http://www.ninjasaga.com/support/pet_faq.php', `${base}/support`],
  ['http://www.ninjasaga.com/support/account_faq.php', `${base}/support`],
  ['http://www.ninjasaga.com/support/learn_skill_faq.php', `${base}/support`],
  ['<br>Your game client version is out of date. Please refresh this web page to reload the latest version of Ninja Saga game.',
    '<br>Your game client version is out of date. Please refresh this web page to load the latest version of the game.'],
  // the Arena's bottom line (language 1733) still spoke of 3.3's PvP beta test
  ["Players' PvP play records and versus data will be reset when the open beta trial is over.",
    "Each Arena season pays its league rewards by mail after the season check."],
  // the Halloween story (data library StoryDataEN, Panel.gjStory)
  ['Master Yudai, are you willing to battle with those mosters, in order to retake precious candies for children?',
    'Master Yudai, are you willing to battle those monsters to take back the precious candies for the children?'],
  // Halloween_battle_2016's Hints (language 2037): its battles give Silver Pumpkin Treats
  ['Energy (Battle Heart)\n\nFree users and Emblem users get 5 hearts or 8 hearts respectively during daily battle. Whenever users play event battle, they should follow requirements for progress. Number of hearts will be deducted according to requirements. After that, time will start counting and heart will be refilled again along the time. Also, you can request your friends for hearts or use tokens to obtain.\n\nBattle and Materials\n\nTo beat enemies can obtain material "Blue Candy". You can select one enemy to battle and get materials from it.',
    'Energy (Battle Heart)\n\nFree users get 5 hearts and Emblem users get 8. Every event battle costs hearts, and a spent heart refills over time. You can also ask your friends for hearts or get more with tokens.\n\nBattle and Materials\n\nDefeat any of the enemies to get Silver Pumpkin Treats, then trade them in the Material Market for the Halloween prizes.'],
  // network battles (Arena, Cooperative Hunting) take their background from swf/panels/arena_bg.swf
  // (Battle.syncBackground: class "background<n>"), a file no archive of the client has; the
  // Hunting House's battle backgrounds (background1 to 6) stand in. pvp-server sends 1 to 6.
  ['swf/panels/arena_bg.swf', 'swf/panels/hunting_house2.swf'],
  // the Invite Friends shop (language): when an invited friend reaches the invite level, both get the
  // invite Tokens and the inviter a Friendship Kunai (config genjutsu.referral, App\Support\Referrals)
  ['Receive a "Friendship Kunai" when your friend accepts your invitation to install Ninja Saga for the 1st time.',
    'When a friend you invited reaches level 20, you both get 2,500 Tokens and you get a "Friendship Kunai".'],
  // event panel titles a mirror dated 2026 (shenjai47 build); the events come back every year
  ["Valentine's Day 2026", "Valentine's Day"],
  ['Easter 2026', 'Easter'],
  ["Father's Day 2026", "Father's Day"],
  ['2026 Father’s Day Package', 'Father’s Day Package'],
  ['Children’s Day 2026', 'Children’s Day'],
]);

const codeSwfs = ['ninja_saga.swf', 'swf/library/code_library.swf', 'swf/library/network_library.swf', 'swf/library/client_library.swf'];
const manifest = { build: BUILD, base, stamp: STAMP, generated: new Date().toISOString(), patched: {}, classes: {} };

// Class patches: patches/<swf name>/<package path>/<Class>.as replaces that class
// (AS3 source compiled by FFDec). Every changed line is marked "GENJUTSU".
const patchRoot = join(here, 'patches');
const tmpDir = join(args.out, '.tmp');
mkdirSync(tmpDir, { recursive: true });
function classPatches(swfRel) {
  const dir = join(patchRoot, swfRel.split('/').pop().replace(/\.swf$/, ''));
  if (!existsSync(dir)) return [];
  return [...walk(dir)].filter((f) => f.endsWith('.as')).map((f) => ({
    file: f,
    cls: relative(dir, f).replace(/\.as$/, '').split(/[\\/]/).join('.'),
  }));
}
// Build-time values written into patch sources: /*GENJUTSU:PANELS*/ = every panel SWF name.
const panelNames = [...taken.keys()].filter((k) => k.startsWith('swf/panels/') && k.endsWith('.swf'))
  .map((k) => k.slice('swf/panels/'.length, -4)).filter((n) => /^[A-Za-z0-9_]+$/.test(n)).sort();
// /*GENJUTSU:SEALED*/ = the files of a protected build the shell opens in memory (Central.gjOpen):
// the libraries that hold the game's code and data, and every panel (an entry ending in "/" is a
// folder: all its SWFs). Empty without --protect on.
const sealedRels = args.protect !== 'on' ? [] : [...codeSwfs.filter((r) => r !== 'ninja_saga.swf'),
  ...[...taken.keys()].filter((k) => k.startsWith('swf/language/data_library_')).sort(),
  'swf/panels/'];
function templated(file) {
  const src = readFileSync(file, 'utf8');
  if (!src.includes('/*GENJUTSU:')) return file;
  const out = join(tmpDir, 'tpl_' + relative(patchRoot, file).replace(/[\\/]/g, '_'));
  writeFileSync(out, src.replace('/*GENJUTSU:PANELS*/', panelNames.map((n) => JSON.stringify(n)).join(','))
    .replace('/*GENJUTSU:SEALED*/', sealedRels.map((n) => JSON.stringify(n)).join(',')));
  return out;
}
// Pictures replacing Ninja Saga art (client/gj/brand, made by brand/render.mjs + brand/compose.py):
// character id -> file. A shape takes the picture stretched into its own bounds.
const brandDir = join(root, 'client', 'gj', 'brand');
const replacements = {
  'ninja_saga.swf': {
    19: 'loading.jpg',        // first loading screen (logo, store badges, phones)
    // the loading screen between scenes (Preloader "old_mc"): the logo fills in as it loads
    32: 'loading-logo-dim.png',   // the dark logo
    35: 'loading-logo.png',       // the logo the progress mask reveals
    // a second copy of that logo (sprite 1929, in 1930 > 1933 > 2438), shown when a load ends
    1928: 'loading-logo.png',
  },
};
// The same logo baked into pictures (wall-feed pictures, event scenes, exam panels, the Grade S
// map's stage picture...): brand/scan_bitmap_logos.py finds them, brand/bitmap_logos.py paints
// the Genjutsu logo over each (brand/bitmap-logos.json, pictures in client/gj/brand/baked).
for (const e of JSON.parse(readFileSync(join(here, 'brand', 'bitmap-logos.json'), 'utf8'))) {
  if (!e.file) throw new Error(`brand/bitmap-logos.json: ${e.swf} bitmap ${e.bitmap} has no picture yet (run brand/bitmap_logos.py)`);
  (replacements[e.swf] ??= {})[e.bitmap] ??= e.file;   // never over a picture named above
}
// Every "NINJA SAGA" logo (brand/find-logos.mjs: loading, login, character select, the map
// corner, mission scenes, wall-feed pictures...) shows the Genjutsu logo.
for (const [rel, ids] of Object.entries(JSON.parse(readFileSync(join(here, 'brand', 'logos.json'), 'utf8')))) {
  for (const id of ids) (replacements[rel] ??= {})[id] = 'logo-92x66.png';
}
// The village music without its half minute of silence (music-fix.py).
(replacements['swf/library/library.swf'] ??= {})[5] = '../sounds/main-music.mp3';

function applyClassPatches(swfRel, inFile) {
  const patches = classPatches(swfRel).map((p) => ({ ...p, file: templated(p.file) }));
  const pictures = Object.entries(replacements[swfRel] || {}).map(([id, f]) => ({ cls: id, file: join(brandDir, f) }));
  for (const p of pictures) if (!existsSync(p.file)) throw new Error(`missing brand picture ${p.file} (run brand/render.mjs and brand/compose.py)`);
  if (!patches.length && !pictures.length) return inFile;
  const outFile = join(tmpDir, swfRel.replaceAll('/', '_'));
  const argsFile = join(tmpDir, swfRel.replaceAll('/', '_') + '.args');
  // FFDec's compiler drops the body of the method at some positions (that method then runs the
  // next one, without any error). The build finds it (two methods sharing one body) and puts a
  // never-called placeholder (gjPadAuto*) in front of that method in a copy of the patch, so the
  // placeholder takes the faulty position; then compiles again.
  // One placeholder a round, for the first faulty position (the lowest method reached): a
  // placeholder moves every method after it on by one, so placeholders put in for later positions
  // in the same round landed beside them and the build never settled (2026-11-09, 12 rounds of
  // about seven each). Taken first to last, each round settles one position for good.
  const padDir = join(tmpDir, 'pads', swfRel.replaceAll('/', '_'));
  let pads = 0;
  for (let round = 0; ; round++) {
    writeFileSync(argsFile, [...patches, ...pictures].flatMap((p) => [p.cls, p.file]).join('\n') + '\n');
    rmSync(outFile, { force: true });
    const r = spawnSync(FFDEC, ['-replace', inFile, outFile, argsFile], { encoding: 'utf8' });
    const out = `${r.stdout}\n${r.stderr}`;
    if (r.status !== 0 || !existsSync(outFile) || /(^|\s)(error|exception)/i.test(out.replace(/EXPERIMENTAL/g, ''))) {
      throw new Error(`Class patch failed for ${swfRel}:\n${out}`);
    }
    const lost = brokenMethodRefs(toFws(readFileSync(outFile)), patches.map((p) => p.cls))
      .filter((d) => !(d.kind === 'trait' && /^gj(Ns)?Pad/.test(d.name)))
      .sort((x, y) => x.m - y.m);
    if (!lost.length) break;
    if (round >= 60) throw new Error(`FFDec keeps dropping methods in ${swfRel}: ${lost.map((d) => `${d.cls} ${d.kind} ${d.name}`).join(', ')}`);
    const done = new Set();
    for (const d of lost.slice(0, 1)) {
      // A method, or the method holding an inner function: the placeholder goes in front of it.
      // A class or script initializer stays where it is whatever its class holds, so the
      // placeholder goes in the class compiled before it (in front of that file's last method):
      // everything after moves on by one until a placeholder takes the faulty position.
      // A class initializer (iinit / cinit) comes after its class's methods: the placeholder goes
      // in front of the constructor, as the class's last method.
      const where = d.kind === 'trait' || d.kind === 'closure' ? d.name : '';
      const ctor = d.kind === 'iinit' || d.kind === 'cinit' ? d.name : '';
      if (done.has(d.cls + ' ' + where + ' ' + ctor)) continue;
      done.add(d.cls + ' ' + where + ' ' + ctor);
      const own = patches.findIndex((x) => x.cls === d.cls);
      const p = where || ctor || own <= 0 ? patches[own] : patches[own - 1];
      const src = readFileSync(p.file, 'utf8');
      const nl = src.includes('\r\n') ? '\r\n' : '\n';
      const mods = '(?:(?:public|private|protected|internal|override|final)\\s+)*';
      let m = null;
      if (where) {
        m = new RegExp(`^([ \\t]*)${mods}${d.isStatic ? `static\\s+${mods}` : '(?!static)'}function\\s+(?:get\\s+|set\\s+)?${where}\\s*\\(`, 'm').exec(src);
      } else if (ctor) {
        m = new RegExp(`^([ \\t]*)${mods}function\\s+${ctor}\\s*\\(`, 'm').exec(src);
      } else {
        const all = [...src.matchAll(/^([ \t]*)(?:(?:public|private|protected|internal|override|final|static)\s+)*function\s/gm)];
        m = own <= 0 ? all[0] : all[all.length - 1];
      }
      if (!m) throw new Error(`FFDec dropped ${d.cls} ${d.kind} ${where}, and no place was found for a placeholder`);
      const at = m.index;
      const pad = `${m[1]}private ${d.isStatic && where ? 'static ' : ''}function gjPadAuto${++pads}() : void${nl}${m[1]}{${nl}${m[1]}}${nl}${nl}`;
      mkdirSync(padDir, { recursive: true });
      const copy = join(padDir, p.cls + '.as');
      writeFileSync(copy, src.slice(0, at) + pad + src.slice(at));
      p.file = copy;
      console.log(`placeholder ${swfRel}: ${where ? 'before ' + d.cls + '.' + where : ctor ? 'before the constructor of ' + ctor + ' (' + p.cls + ')' : (p.cls === d.cls ? 'at the top of ' : 'at the end of ') + p.cls} (${d.cls} ${d.kind} ran ${d.method})`);
    }
  }
  manifest.classes[swfRel] = patches.map((p) => p.cls);
  console.log(`classes ${swfRel}: ${patches.map((p) => p.cls).join(', ')}${pictures.length ? ` + pictures ${pictures.map((p) => p.cls).join(', ')}` : ''}`);
  return outFile;
}

// Bytecode hooks (abc-hooks.mjs) into classes FFDec cannot rebuild: a call prepended to a
// method, the logic itself in a patched class. Applied after the class patches.
const abcHooks = {
  'swf/library/code_library.swf': [
    // Ninja Sage items join the data library before the item tables are built.
    { class: 'ninjasaga.DataParser', method: 'parseSystemData', isStatic: false, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjMergeItems', 0]] },
    // Event/package side buttons follow the server event calendar (Panel.gjSideButtons / gjSideClick).
    { class: 'ninjasaga.Main', method: 'shiftPosMapSideBtn', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSideButtons', 0]] },
    { class: 'ninjasaga.Main', method: 'clickMapSideBtn', isStatic: true, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['callproperty', ':gjSideClick', 1], ['iffalse', 1], ['returnvoid']] },
    // The left icon bar: bigger icons, four at a time (Panel.gjLeftLayout / gjLeftUp / gjLeftDown).
    { class: 'ninjasaga.Main', method: 'setIconPost', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjLeftLayout', 0], ['returnvoid']] },
    { class: 'ninjasaga.Main', method: 'leftIconUp', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjLeftUp', 0], ['returnvoid']] },
    { class: 'ninjasaga.Main', method: 'leftIconDown', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjLeftDown', 0], ['returnvoid']] },
    // The Invite Friends panel's "Invite": the website's Friends page with the invite link (Panel.gjInvite).
    { class: 'ninjasaga.Main', method: 'showInviteFriend', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjInvite', 0], ['returnvoid']] },
    // The village music: the running season's theme when that is the player's pick (Panel.gjUpdateMusic).
    { class: 'ninjasaga.Main', method: 'updateMusic', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjUpdateMusic', 0], ['returnvoid']] },
    // Token "+", "Get more", "Get Emblem" and the earn-token link open the website Store (Panel.gjPay).
    { class: 'ninjasaga.Main', method: 'gotoPaymentGateway', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjPay', 0], ['returnvoid']] },
    { class: 'ninjasaga.Main', method: 'buyCrystal', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjPay', 0], ['returnvoid']] },
    // Sounds the 3.3 client never had (Panel.gjSnd*, client/gj/sounds).
    // (as the result shows; Main.battleLose: a mission lost, there is no result screen)
    { class: 'ninjasaga.Battle', method: 'showBattleWin', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndWin', 0]] },
    { class: 'ninjasaga.Battle', method: 'showPvPBattleWin', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndWin', 0]] },
    { class: 'ninjasaga.Battle', method: 'showPvPBattleLose', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndLose', 0]] },
    { class: 'ninjasaga.Main', method: 'battleLose', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndMissionLost', 0]] },
    { class: 'ninjasaga.Main', method: 'showLevelUp', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndLevelUp', 0]] },
    { class: 'ninjasaga.Main', method: 'showMissionComplete', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndReward', 0]] },
    { class: 'ninjasaga.Main', method: 'showRewardAlert', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjSndReward', 0]] },
    { class: 'ninjasaga.Achievement', method: 'validateResponse', isStatic: false, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['callpropvoid', ':gjSndAchievement', 1]] },
    // Free Tokens: their own HUD bar, and the T bar without them (Panel.gjHudFree / gjFreeReply).
    { class: 'ninjasaga.Main', method: 'updateMenu', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjHudFree', 0]] },
    { class: 'ninjasaga.Main', method: 'validateAmfResponse', isStatic: true, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['callpropvoid', ':gjFreeReply', 1]] },
    // Ninja Sage battle effects: their words (and the network mirror) when a hit lands, an action
    // starts and a turn starts (Panel.gjNsShow / gjNsAction / gjNsRound; BattleProcessor.gjNs*).
    { class: 'ninjasaga.Battle', method: 'processDamage', isStatic: true, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['callpropvoid', ':gjNsShow', 1]] },
    { class: 'ninjasaga.Battle', method: 'callBattleAction', isStatic: true, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['callpropvoid', ':gjNsAction', 1]] },
    { class: 'ninjasaga.base.CharacterBattle', method: 'nextRound', isStatic: false, maxStack: 3,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal0'], ['getlocal1'], ['callpropvoid', ':gjNsRound', 2]] },
    // The map side bar waits while Character.updateXP is between the xp and the level (Panel.gjLevelPending).
    { class: 'ninjasaga.Main', method: 'updateMapSideBtn', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callproperty', ':gjLevelPending', 0], ['iffalse', 1], ['returnvoid']] },
    // The error screen ("connection lost"): its code and origin go to the game log (Panel.gjErrorReport).
    { class: 'ninjasaga.Main', method: 'onError', isStatic: true, maxStack: 3,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['getlocal2'], ['callpropvoid', ':gjErrorReport', 2]] },
    // Dodge (Kawarimi, BattleProcessor): no Dodge in the turn right after one (Panel.gjDodgeBlocked).
    { class: 'ninjasaga.Battle', method: 'onDodge', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callproperty', ':gjDodgeBlocked', 0], ['iffalse', 1], ['returnvoid']] },
    { class: 'ninjasaga.Battle', method: 'initBattle', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjBattleInit', 0]] },
    // A damage battle (Ramadhan, Ninja Sage's 7 player turns) ends as a win once its turns are over
    // (Panel.gjTurnsOver; the local battle then sends "battle_win").
    { class: 'ninjasaga.Battle', method: 'isBattleWin', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callproperty', ':gjTurnsOver', 0], ['iffalse', 2], ['pushtrue'], ['returnvalue']] },
    // The server calendar's XP events (weekend Double XP) on the mission result (Panel.gjDoubleXp).
    { class: 'ninjasaga.Mission', method: 'completeMission', isStatic: true, maxStack: 1,
      code: [['getlex', 'ninjasaga:Panel'], ['callpropvoid', ':gjDoubleXp', 0]] },
    // Some ported Ninja Sage pet clips (Kinton, Kon, Demi Deer, Shadow Hand, Za Earth, Kuntilani) have
    // no hitAreaMc: getHitArea threw on the pet's melee turn and the battle stood still (a player
    // report). Panel.gjEnsureHitArea gives any action clip without one an invisible box of its size.
    { class: 'ninjasaga.base.CharacterDisplay', method: 'getHitArea', isStatic: false, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal0'], ['getownproperty', 'actionBase'], ['callpropvoid', ':gjEnsureHitArea', 1]] },
    // Footsteps while the player's ninja runs over a mission map (Panel.gjWalkSteps).
    { class: 'ninjasaga.Character', method: 'walkTo', isStatic: false, maxStack: 2,
      code: [['getlex', 'ninjasaga:Panel'], ['getlocal0'], ['callpropvoid', ':gjWalkSteps', 1]] },
    // Footsteps when a ninja runs in for a close attack.
    ...[['ninjasaga.base.CharacterDisplay', 'playAttack'], ['ninjasaga.base.CharacterDisplay', 'playBattleAction'],
      ['ninjasaga.base.CharacterDisplay', 'playSenjutsu'], ['ninjasaga.base.CharacterDisplay', 'playBloodline'],
      ['ninjasaga.Character', 'playSkill'], ['ninjasaga.Character', 'playClassSkill']].map(([cls, method]) => (
      { class: cls, method, isStatic: false, maxStack: 3,
        code: [['getlex', 'ninjasaga:Panel'], ['getlocal1'], ['getlocal2'], ['callpropvoid', ':gjActionSteps', 2]] })),
  ],
};

for (const rel of codeSwfs) {
  const srcFile = applyClassPatches(rel, join(sourceRoots[0], rel));
  let swf = toFws(readFileSync(srcFile));
  if (rel === 'ninja_saga.swf') {
    const h = Number(args.stageHeight);
    if (!(h >= 400 && h <= 780)) throw new Error('--stageHeight must be 400-780');
    setStageSize(swf, 960, h);
    // Loading screen between scenes (Preloader sprite 47, frame "old_mc"): it was laid out for a
    // taller stage, so the text sat below the bottom edge and the tips were off screen. Logo
    // centred, text and tips under it inside the stage.
    const top = Math.round((h - 440) / 2);
    swf = movePlaced(swf, 47, [
      { frame: 9, depth: 2, x: 253.6, y: top - 32 },        // loadingIcon (logo 396 x 286)
      { frame: 9, depth: 4, x: 252.85, y: top + 280 },      // statusTxt
      { frame: 9, depth: 5, x: 437.45, y: top + 310 },      // percentTxt
      { frame: 9, depth: 6, x: 497.45, y: top + 310 },      // percentIcon
      { frame: 9, depth: 7, x: 234.95, y: top + 355 },      // loadingTipsMc
    ]);
  }
  if (abcHooks[rel]) {
    const hooked = applyAbcHooks(swf, abcHooks[rel]);
    swf = hooked.buffer;
    console.log(`hooks ${rel}: ${hooked.applied.join(', ')}`);
  }
  const { buffer, counts } = replaceStrings(swf, map);
  // Ninja Sage item data, merged into the data library by Panel.gjMergeItems.
  const out = toCws(rel === 'swf/library/code_library.swf' ? embedBinary(buffer, 'gj_ns_items', nsItems) : buffer);
  const to = join(dest, rel);
  rmSync(to, { force: true }); // drop the hard link before writing
  writeFileSync(to, out);
  manifest.patched[rel] = { replaced: Object.fromEntries(counts), sha1: createHash('sha1').update(out).digest('hex') };
  console.log(`patched ${rel}: ${[...counts.values()].reduce((a, b) => a + b, 0)} strings`);
}

// Class patches for other SWFs (panels from newer builds): patches/<swf basename>/...
for (const dir of readdirSync(patchRoot, { withFileTypes: true })) {
  if (!dir.isDirectory() || codeSwfs.some((c) => c.split('/').pop() === dir.name + '.swf')) continue;
  const rel = [...taken.keys()].find((k) => k.split('/').pop() === dir.name + '.swf');
  if (!rel) throw new Error(`patches/${dir.name}: no ${dir.name}.swf in the build`);
  const file = join(dest, rel);
  const out = applyClassPatches(rel, file);
  const bytes = readFileSync(out);
  rmSync(file, { force: true });   // drop the hard link before writing
  writeFileSync(file, bytes);
}

// Brand pictures in SWFs without class patches (menus, missions, wall-feed pictures...). FFDec
// takes a few seconds per file, so results are cached by source + pictures.
const brandCache = join(args.out, '.cache-brand');
mkdirSync(brandCache, { recursive: true });
let branded = 0;
for (const [rel, pics] of Object.entries(replacements)) {
  const base = rel.split('/').pop().replace(/\.swf$/, '');
  if (codeSwfs.includes(rel) || existsSync(join(patchRoot, base))) continue;
  const file = join(dest, rel);
  if (!existsSync(file)) continue;
  const hash = createHash('sha1').update(readFileSync(file));
  for (const [id, pic] of Object.entries(pics)) hash.update(id + ':').update(readFileSync(join(brandDir, pic)));
  const cached = join(brandCache, hash.digest('hex') + '.swf');
  if (!existsSync(cached)) copyFileSync(applyClassPatches(rel, file), cached);
  const bytes = readFileSync(cached);
  rmSync(file, { force: true });   // drop the hard link before writing
  writeFileSync(file, bytes);
  branded++;
}
console.log(`branded ${branded} SWFs (Genjutsu logo / pictures)`);

// Pets whose file has no "icon" (old 3.3 pets of the extra sets: an empty box wherever the game
// shows a pet's icon) get one: pet-icons.mjs.
let petIcons = 0;
for (const rel of taken.keys()) {
  if (!rel.startsWith('swf/pets/')) continue;
  const file = join(dest, rel);
  const added = addPetIcon(toFws(readFileSync(file)));
  if (!added) continue;
  rmSync(file, { force: true });   // drop the hard link before writing
  writeFileSync(file, toCws(added.buffer));
  petIcons++;
}
console.log(`icons   ${petIcons} pets given an icon`);

// Items whose picture is not in their icon library (kept only in library.swf, or there under
// another class name: an empty box wherever the game shows the item) get it there: item_icons.py.
{
  const r = spawnSync(process.env.PYTHON || 'python', [join(here, 'item_icons.py'), dest], { encoding: 'utf8' });
  if (r.status !== 0) throw new Error('item_icons.py failed: ' + (r.stderr || r.error));
  console.log('icons   ' + r.stdout.trim());
}

// Every text of the language files that names Ninja Saga names the game instead (the Talent screen,
// invite rewards, event item names...): collected from the files themselves; a sentence written out
// in the map above keeps its own wording.
for (const rel of taken.keys()) {
  if (!rel.startsWith('swf/language/')) continue;
  for (const s of listStrings(toFws(readFileSync(join(dest, rel))))) {
    if (s.includes('Ninja Saga') && !map.has(s)) map.set(s, s.replaceAll('Ninja Saga', 'Genjutsu'));
  }
}

// Panels, missions, libraries and language files: the same rewrites (store, support, help pages,
// texts). Only SWFs that contain one of the strings are rewritten (and lose their hard link).
let linked = 0;
for (const rel of taken.keys()) {
  if (codeSwfs.includes(rel) || !/^swf\/(panels|mission|library|language)\//.test(rel)) continue;
  const file = join(dest, rel);
  const swf = toFws(readFileSync(file));
  const text = swf.toString('latin1');
  if (![...map.keys()].some((k) => text.includes(k.replace(/\*$/, '')))) continue;
  const { buffer, counts } = replaceStrings(swf, map);
  if (!counts.size) continue;
  rmSync(file, { force: true });
  writeFileSync(file, toCws(buffer));
  manifest.patched[rel] = { replaced: Object.fromEntries(counts) };
  linked++;
}
console.log(`patched ${linked} panel/mission/library SWFs (links)`);

// Safety check: no original Ninja Saga server host may remain in the code SWFs.
const forbidden = /app\.ninjasaga\.com|amf_live1/;
for (const rel of codeSwfs) {
  const left = [...listStrings(toFws(readFileSync(join(dest, rel))))].filter((s) => forbidden.test(s));
  if (left.length) throw new Error(`${rel} still contains: ${left.join(', ')}`);
}

rmSync(tmpDir, { recursive: true, force: true });

// FFDec's compiler can give a patched method another method's body without reporting it: every
// patched class is decompiled again and compared with its source (verify-patches.mjs), before
// the build goes live.
if (!process.env.GJ_SKIP_VERIFY) {
  const v = spawnSync(process.execPath, [join(here, 'verify-patches.mjs')], { encoding: 'utf8', env: { ...process.env, GJ_BUILT: dest } });
  process.stdout.write(v.stdout.split(/\r?\n/).filter((l) => l && !l.startsWith('ok ')).map((l) => l + '\n').join(''));
  if (v.status !== 0) throw new Error('verify-patches: a patched method was compiled wrong (see above); put a gjNsPad placeholder at its position. The game still runs the previous build.');
  console.log('verified the patched classes');
}

// A protected build's code says less about itself (obfuscate.mjs): the shell, the libraries,
// every SWF with a class patch and Genjutsu's own screens lose their private and debug names.
if (args.protect === 'on') {
  const ours = [...codeSwfs,
    ...readdirSync(patchRoot, { withFileTypes: true }).filter((d) => d.isDirectory())
      .map((d) => [...taken.keys()].find((k) => k.split('/').pop() === d.name + '.swf')).filter((rel) => rel && !codeSwfs.includes(rel)),
    ...(existsSync(join(dest, 'gj')) ? [...walk(join(dest, 'gj'))].filter((f) => f.endsWith('.swf')).map((f) => relative(dest, f).replaceAll('\\', '/')) : [])];
  const total = { files: 0, renamed: 0, kept: 0, cleared: 0, debug: 0 };
  for (const rel of ours) {
    const file = join(dest, rel);
    const plain = toFws(readFileSync(file));
    const { buffer, stats } = obfuscate(plain);
    if (!stats.blocks) continue;
    // every block is read again and must hold the references it held (3.3's own scrambled
    // methods already show some that lead nowhere): a broken block stops the build
    if (JSON.stringify(outOfRangeRefs(buffer)) !== JSON.stringify(outOfRangeRefs(plain))) throw new Error(`${rel}: obfuscation broke the file`);
    const out = toCws(buffer);
    rmSync(file, { force: true });   // drop the hard link before writing
    writeFileSync(file, out);
    if (manifest.patched[rel]?.sha1) manifest.patched[rel].sha1 = createHash('sha1').update(out).digest('hex');
    total.files++;
    for (const k of ['renamed', 'kept', 'cleared', 'debug']) total[k] += stats[k];
  }
  manifest.obfuscated = total;
  console.log(`obfuscated ${total.files} SWFs: ${total.renamed} private names renamed (${total.kept} kept), ${total.cleared} debug names and ${total.debug} debug instructions removed`);
}

// The sealed core (protect.mjs), last: everything above reads the libraries as SWFs.
const sealFile = join(args.out, '..', 'seal.json');
const sealHost = new URL(base).host;
// The key stays the same from build to build (a file that did not change keeps its bytes, and a
// copy a browser still holds keeps opening); --rekey on makes a new one.
let sealKey = null;
if (sealedRels.length) {
  let old = null;
  try { old = JSON.parse(readFileSync(sealFile, 'utf8')); } catch { /* no key yet */ }
  sealKey = args.rekey !== 'on' && old && old.host === sealHost && /^[0-9a-f]{32}$/.test(old.key || '') ? old.key : newKey();
}
const sealedFiles = sealedRels.flatMap((e) => (e.endsWith('/') ? [...taken.keys()].filter((k) => k.startsWith(e) && k.endsWith('.swf')).sort() : [e]));
for (const rel of sealedFiles) {
  const file = join(dest, rel);
  const swf = readFileSync(file);
  const sealed = seal(swf, sealKey, rel, sealHost);
  if (!open(sealed, sealKey, rel, sealHost).equals(swf)) throw new Error(`${rel}: the sealed file does not open again`);
  rmSync(file, { force: true });   // drop the hard link before writing
  writeFileSync(file, sealed);
}
if (sealedRels.length) {
  manifest.sealed = sealedRels;
  console.log(`sealed  ${sealedFiles.length} files (libraries and panels) for ${sealHost}`);
}

goLive(dest, live);
// The key stays beside the served folder, never in it; the website gives it to signed-in game
// sessions only while it belongs to the build that is live (App\Support\ClientSeal).
if (sealKey) writeFileSync(sealFile, JSON.stringify({ build: manifest.generated, host: sealHost, key: sealKey, files: sealedRels }, null, 2));
else rmSync(sealFile, { force: true });
writeFileSync(join(args.out, 'build.json'), JSON.stringify(manifest, null, 2));
writeFileSync(join(args.out, 'crossdomain.xml'), '<?xml version="1.0"?>\n<cross-domain-policy>\n  <allow-access-from domain="' + new URL(base).hostname + '" />\n</cross-domain-policy>\n');
console.log(`done -> ${relative(root, live)} (${taken.size} files)`);

// ---------------------------------------------------------------------------
/** The finished build takes the served folder's place: two renames, the old one put back on a failure. */
function goLive(next, served) {
  const old = served + '.old';
  rmSync(old, { recursive: true, force: true });
  // a file nginx is sending right now holds its folder for a moment
  const retry = (fn) => {
    for (let i = 0; ; i++) {
      try { return fn(); } catch (e) {
        if (i >= 50 || !['EPERM', 'EBUSY', 'EACCES'].includes(e.code)) throw e;
        Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 200);
      }
    }
  };
  if (existsSync(served)) retry(() => renameSync(served, old));
  try {
    retry(() => renameSync(next, served));
  } catch (e) {
    if (existsSync(old)) renameSync(old, served);
    throw e;
  }
  rmSync(old, { recursive: true, force: true });
}

// ---------------------------------------------------------------------------
/** Rewrites the frame size (RECT after the 8-byte header) of an uncompressed SWF in place. */
function setStageSize(fws, width, height) {
  const nbits = fws[8] >> 3;
  const fields = [0, width * 20, 0, height * 20];
  if (fields.some((v) => v >= 2 ** (nbits - 1))) throw new Error('stage size does not fit the SWF header');
  let bit = 5;
  for (const v of fields) {
    for (let i = nbits - 1; i >= 0; i--, bit++) {
      const byte = 8 + (bit >> 3), mask = 0x80 >> (bit & 7);
      if ((v >> i) & 1) fws[byte] |= mask; else fws[byte] &= ~mask;
    }
  }
  return fws;
}

function toFws(buf) {
  const sig = buf.toString('latin1', 0, 3);
  if (sig === 'FWS') return buf;
  if (sig !== 'CWS') throw new Error(`Unsupported SWF compression ${sig}`);
  const body = inflateSync(buf.subarray(8));
  const out = Buffer.concat([Buffer.from('FWS', 'latin1'), buf.subarray(3, 8), body]);
  out.writeUInt32LE(out.length, 4);
  return out;
}

function toCws(fws) {
  const head = Buffer.from(fws.subarray(0, 8));
  head.write('CWS', 0, 'latin1');
  head.writeUInt32LE(fws.length, 4);
  return Buffer.concat([head, deflateSync(fws.subarray(8), { level: 9 })]);
}
