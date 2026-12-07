// Screenshots of the Play page while the game loads, as the signed-in local admin.
//   node play-frames.mjs [width] [height] [name]
// Output: out/frames-<name>-<seconds>.png at 1, 3, 6, 10, 16 and 25 s after opening /play.
import puppeteer from 'puppeteer-core';
import { mkdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, 'out');
mkdirSync(out, { recursive: true });
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const s = readFileSync(join(here, '..', '..', 'devenv', 'secrets', 'admin-login.txt'), 'utf8');
const admin = { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
const [width = '1920', height = '1080', name = 'desk'] = process.argv.slice(2);
const mobile = process.env.MOBILE === '1';

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true,
  defaultViewport: { width: +width, height: +height, isMobile: mobile, hasTouch: mobile, deviceScaleFactor: mobile ? 2 : 1 },
  args: ['--autoplay-policy=no-user-gesture-required', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage();
if (mobile) await page.setUserAgent('Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0 Mobile Safari/537.36');
try {
  await page.goto(BASE + '/login', { waitUntil: 'networkidle2' });
  await page.type('input[name="username"]', admin.user);
  await page.type('input[name="password"]', admin.pass);
  await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
  for (let i = 0; i < 80 && page.url().includes('/login'); i++) await new Promise((r) => setTimeout(r, 250));
  if (process.env.NOCACHE === '1') await page.setCacheEnabled(false);   // a first visit
  if (process.env.THROTTLE) {   // KB/s, like a player's connection
    const cdp = await page.createCDPSession();
    await cdp.send('Network.emulateNetworkConditions', { offline: false, latency: 60, downloadThroughput: +process.env.THROTTLE * 1024, uploadThroughput: 256 * 1024 });
  }
  const t0 = Date.now();
  await page.goto(BASE + '/play' + (process.env.PLAY_QUERY || ''), { waitUntil: 'domcontentloaded' });
  for (const sec of (process.env.FRAMES || '1,3,6,10,16,25').split(',').map(Number)) {
    const wait = t0 + sec * 1000 - Date.now();
    if (wait > 0) await new Promise((r) => setTimeout(r, wait));
    await page.screenshot({ path: join(out, `frames-${name}-${sec}.png`) });
  }
  const box = await page.evaluate(() => {
    const h = document.getElementById('gj-game');
    const r = h ? h.getBoundingClientRect() : null;
    const p = document.querySelector('.page').getBoundingClientRect();
    return { game: r && [Math.round(r.x), Math.round(r.y), Math.round(r.width), Math.round(r.height)], page: [Math.round(p.x), Math.round(p.width)], scrollY: Math.round(scrollY) };
  });
  console.log(name, JSON.stringify(box));
} finally {
  await browser.close();
}
