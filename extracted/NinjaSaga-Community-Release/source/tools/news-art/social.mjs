// Renders the community pictures (Discord server, Facebook Page and group) in the news covers' look:
//   docs/community/images/discord/...    server icon, banner, invite background, channel headers
//   docs/community/images/facebook/...   Page profile picture and cover, group cover
//   node tools/news-art/social.mjs [name ...]
// Needs Edge (puppeteer-core from tools/e2e), the art of art.py and internet for the Baloo 2 font.
// The setup steps that use them: docs/community/KURULUM.md.
import { createRequire } from 'node:module';
import { copyFileSync, mkdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const puppeteer = createRequire(join(root, 'tools', 'e2e', 'package.json'))('puppeteer-core');
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const out = join(root, 'docs', 'community', 'images');
const only = process.argv.slice(2);
copyFileSync(join(root, 'client', 'gj', 'brand', 'logo.png'), join(here, 'logo.png'));

// Facebook shows a cover 1640 x 856 cut to 1640 x 624 on computers and 1522 x 856 on phones: what
// matters stays inside x 70..1570, y 125..730 (the "safe" numbers below keep to that).
const covers = {
  'facebook/page-cover': [1640, 856, 1, {
    layout: 'left', bg: 'bg_village', tint: 'linear-gradient(120deg, rgba(120,40,200,.55), rgba(240,60,120,.25))',
    heroes: [{ art: 'kage_b', h: 0.9, cx: 0.66, by: 1.06, glow: 0.5, gy: 0.52 }, { art: 'kage_a', h: 0.86, cx: 0.84, by: 1.06, back: true }],
    logo: { w: 0.27 }, text: { x: 0.06, w: 0.44, size: 88 },
    sub: 'Classic ninja battles with clans,|events and a live Arena.|Free to play on PC and phones.', url: 'genjutsu.cc',
  }],
  'facebook/group-cover': [1640, 856, 1, {
    layout: 'left', bg: 'bg_torii', tint: 'linear-gradient(120deg, rgba(110,40,200,.5), rgba(255,120,60,.2))',
    heroes: [{ art: 'rabbit_samurai', h: 0.74, cx: 0.66, by: 0.9, glow: 0.46 }, { art: 'striker_wolf', h: 0.62, cx: 0.84, by: 0.88 },
      { art: 'skeleton_ninja', h: 0.66, cx: 0.53, by: 0.86, back: true }],
    logo: { w: 0.22 }, kicker: 'Community', title: 'Genjutsu Players', text: { x: 0.06, w: 0.42, size: 84 },
    sub: 'Clans, teams, trades and help.|Giveaways run on our Discord.',
  }],
  'discord/server-banner': [960, 540, 2, {
    layout: 'center', bg: 'bg_festival_night', tint: 'linear-gradient(180deg, rgba(120,40,200,.4), rgba(240,60,120,.25))',
    heroes: [{ art: 'kage_b', h: 0.7, cx: 0.17, by: 1.02 }, { art: 'kage_a', h: 0.68, cx: 0.84, by: 1.02, flip: true }],
    logo: { w: 0.5 }, text: { x: 0.5, w: 0.62, size: 34 }, sub: 'Official community',
  }],
  'discord/invite-background': [1920, 1080, 1, {
    layout: 'splash', bg: 'bg_festival_night', tint: 'linear-gradient(180deg, rgba(120,40,200,.45), rgba(240,60,120,.2))',
    // (Discord puts the invite card in the middle: the figures keep to the sides)
    heroes: [{ art: 'kage_b', h: 0.84, cx: 0.13, by: 1.04, glow: 0.4, gy: 0.55 }, { art: 'fox_nine', h: 0.48, cx: 0.84, by: 0.92, flip: true, glow: 0.38, gy: 0.6 },
      { art: 'kage_a', h: 0.78, cx: 0.25, by: 1.04, back: true }],
    logo: { x: 0.5, y: 0.05, w: 0.2 },
  }],
};

// the promo pictures (docs/community/PROMO.md): the free 7-day Ninja Emblem first, with the game's own
// Emblem and stopwatch from its trial popup (art.py: emblem, stopwatch)
const promo = {
  kicker: "Don't miss it", title: 'Free 7-Day|Ninja Emblem', url: 'genjutsu.cc',
  bg: 'bg_sunburst', tint: 'linear-gradient(120deg, rgba(110,30,200,.75), rgba(240,60,140,.35))',
  accent: '#e2366a', rim: 'rgba(255,200,90,.65)', glow: 'rgba(255,190,70,.5)',
};
Object.assign(covers, {
  'promo/promo-1200x630': [1200, 630, 1.5, { ...promo, layout: 'left',
    heroes: [{ art: 'emblem', h: 0.62, cx: 0.73, by: 0.86, glow: 0.52, gy: 0.52 }, { art: 'stopwatch', h: 0.3, cx: 0.87, by: 0.44 },
      { art: 'kage_b', h: 1.0, cx: 0.92, by: 1.12, back: true }],
    logo: { w: 0.26 }, text: { x: 0.05, w: 0.52, size: 78 },
    sub: 'Every new account gets it free.|Plus 2500 Free Tokens for the shops.' }],
  'promo/promo-1920x1080': [1920, 1080, 1, { ...promo, layout: 'left',
    heroes: [{ art: 'emblem', h: 0.56, cx: 0.7, by: 0.8, glow: 0.48, gy: 0.52 }, { art: 'stopwatch', h: 0.27, cx: 0.82, by: 0.42 },
      { art: 'kage_b', h: 0.98, cx: 0.9, by: 1.1, back: true }],
    logo: { w: 0.24 }, text: { x: 0.06, w: 0.5, size: 118 },
    sub: 'Every new account gets it free.|Plus 2500 Free Tokens for the shops.' }],
  'promo/promo-1080x1080': [1080, 1080, 1, { ...promo, layout: 'center',
    heroes: [{ art: 'emblem', h: 0.27, cx: 0.48, by: 0.77, glow: 0.24, gy: 0.64 }, { art: 'stopwatch', h: 0.13, cx: 0.6, by: 0.6 }],
    logo: { w: 0.4 }, text: { x: 0.5, w: 0.9, y: 0.035, size: 92 }, foot: { x: 0.5, w: 0.9, bottom: 0.045, size: 96 },
    sub: 'Every new account gets it free.|Plus 2500 Free Tokens for the shops.' }],
});

// channel headers, 1200 x 300: [file, kicker, title, background, art...]
const headers = [
  ['welcome', 'Start here', 'Welcome to Genjutsu', 'bg_village', [{ art: 'kage_b', h: 1.1, cx: 0.74, by: 1.18 }, { art: 'kage_a', h: 1.02, cx: 0.9, by: 1.18, back: true }]],
  ['rules', 'Read first', 'Server Rules', 'bg_kage_hall', [{ art: 'kage_a', h: 1.12, cx: 0.8, by: 1.2 }]],
  ['news', 'Official', 'News and Updates', 'bg_dojo', [{ art: 'tengu_goblin', h: 1.0, cx: 0.8, by: 1.12 }]],
  ['events', 'Live now', 'Events', 'bg_festival_night', [{ art: 'vermilion_bird', h: 0.95, cx: 0.86, by: 0.98 }, { art: 'azure_dragon', h: 0.85, cx: 0.68, by: 0.95, back: true }]],
  ['giveaways', 'Every week', 'Free Token Giveaways', 'bg_sunburst', [], [{ x: 0.82, y: 0.52, d: 0.62, label: 'F' }, { x: 0.71, y: 0.62, d: 0.4, label: 'F' }]],
  ['support', 'Need help?', 'Support', 'bg_village', [{ art: 'striker_wolf', h: 0.95, cx: 0.82, by: 1.05 }]],
  ['clans', 'Find a team', 'Clan Recruitment', 'bg_torii', [{ art: 'rabbit_samurai', h: 1.0, cx: 0.74, by: 1.1 }, { art: 'skeleton_ninja', h: 0.92, cx: 0.9, by: 1.08, back: true }]],
  ['arena', 'PvP', 'Arena', 'bg_arena', [{ art: 'kage_b', h: 1.1, cx: 0.72, by: 1.18 }, { art: 'boss_begal', h: 1.0, cx: 0.9, by: 1.12, flip: true, back: true }]],
  ['general', 'Chat', 'General', 'bg_sakura', [{ art: 'fox_nine', h: 0.85, cx: 0.8, by: 0.98 }]],
  ['bug-reports', 'Found a bug?', 'Bug Reports', 'bg_dojo', [{ art: 'iron_ninja', h: 0.8, cx: 0.82, by: 0.98 }]],
];
for (const [name, kicker, title, bg, heroes, coins] of headers) {
  covers['discord/headers/' + name] = [1200, 300, 1.5, {
    layout: 'left', bg, kicker, title, heroes: heroes.map((o, i) => ({ glow: i === 0 ? 0.9 : 0, gy: 0.55, ...o })), coins,
    text: { x: 0.05, w: 0.6, size: 72 }, tint: 'linear-gradient(120deg, rgba(110,40,200,.45), rgba(240,60,120,.18))',
    accent: name === 'giveaways' ? '#1fa463' : undefined,
  }];
}

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true });
try {
  // the server icon and the Page picture: the website's moon and kunai (tools/site-build/pwa/icon.html),
  // inside the round crop both use
  for (const name of ['discord/server-icon', 'facebook/profile-picture']) {
    if (only.length && !only.includes(name)) continue;
    const p = await browser.newPage();
    await p.setViewport({ width: 512, height: 512, deviceScaleFactor: 2 });
    await p.goto(pathToFileURL(join(root, 'tools', 'site-build', 'pwa', 'icon.html')).href + '?pad=1', { waitUntil: 'load' });
    mkdirSync(dirname(join(out, name)), { recursive: true });
    await (await p.$('#icon')).screenshot({ path: join(out, name + '.png') });
    await p.close();
    console.log(name + '.png');
  }
  const page = await browser.newPage();
  await page.goto(pathToFileURL(join(here, 'social.html')).href, { waitUntil: 'networkidle0' });
  for (const [name, [W, H, scale, spec]] of Object.entries(covers)) {
    if (only.length && !only.includes(name)) continue;
    await page.setViewport({ width: W, height: H, deviceScaleFactor: scale });
    await page.evaluate((s, w, h) => window.draw(s, w, h), spec, W, H);
    mkdirSync(dirname(join(out, name)), { recursive: true });
    await (await page.$('#stage')).screenshot({ path: join(out, name + '.jpg'), type: 'jpeg', quality: 90 });
    console.log(name + '.jpg');
  }
} finally {
  await browser.close();
}
