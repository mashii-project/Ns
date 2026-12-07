// Phone check of the Play page: portrait hint, landscape, the Fullscreen button (with no
// Fullscreen API, like iPhone Safari: the page-wide mode), the service worker and the manifest.
//   node mobile-check.mjs
import puppeteer from 'puppeteer-core';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, 'out');
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const s = readFileSync(join(here, '..', '..', 'devenv', 'secrets', 'admin-login.txt'), 'utf8');
const admin = { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const UA = 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1';

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true, args: ['--autoplay-policy=no-user-gesture-required', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage();
await page.setUserAgent(UA);
// iPhone Safari has no Fullscreen API for page elements
await page.evaluateOnNewDocument(() => {
  Object.defineProperty(Document.prototype, 'fullscreenEnabled', { get: () => false });
  Object.defineProperty(Document.prototype, 'webkitFullscreenEnabled', { get: () => false });
});
const view = (w, h) => page.setViewport({ width: w, height: h, isMobile: true, hasTouch: true, deviceScaleFactor: 2 });
try {
  await view(390, 844);
  await page.goto(BASE + '/login', { waitUntil: 'networkidle2' });
  await page.type('input[name="username"]', admin.user);
  await page.type('input[name="password"]', admin.pass);
  await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
  for (let i = 0; i < 80 && page.url().includes('/login'); i++) await sleep(250);
  await page.goto(BASE + '/play', { waitUntil: 'domcontentloaded' });
  await sleep(9000);
  await page.screenshot({ path: join(out, 'mobile-portrait.png') });
  const hint = await page.evaluate(() => getComputedStyle(document.querySelector('.game-rotate')).display);
  console.log('portrait: rotate hint', hint);

  await view(844, 390);
  await sleep(1500);
  await page.screenshot({ path: join(out, 'mobile-landscape.png') });
  await page.evaluate(() => document.querySelector('[data-game-action="fullscreen"]').scrollIntoView({ block: 'center' }));
  await page.tap('[data-game-action="fullscreen"]');
  await sleep(1500);
  const full = await page.evaluate(() => {
    const r = document.getElementById('gj-game').getBoundingClientRect();
    return { pagewide: document.documentElement.classList.contains('gj-fullgame'), box: [r.x, r.y, r.width, r.height].map(Math.round), exit: !!document.querySelector('.gj-full-exit') };
  });
  console.log('fullscreen:', JSON.stringify(full));
  await page.screenshot({ path: join(out, 'mobile-full.png') });
  await page.tap('.gj-full-exit');
  await sleep(800);
  console.log('after exit:', await page.evaluate(() => document.documentElement.classList.contains('gj-fullgame')));

  const pwa = await page.evaluate(async () => {
    const reg = await navigator.serviceWorker.getRegistration('/');
    const m = document.querySelector('link[rel="manifest"]');
    const manifest = m ? await (await fetch(m.href)).json() : null;
    return { sw: !!reg, scope: reg && reg.scope, manifest: manifest && manifest.name, icons: manifest && manifest.icons.length };
  });
  console.log('pwa:', JSON.stringify(pwa));
} finally {
  await browser.close();
}
