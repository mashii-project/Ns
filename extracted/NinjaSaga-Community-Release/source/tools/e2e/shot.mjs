// Screenshot of one page as the signed-in local admin (LOGIN_FILE=test-player.txt: the test player), at a chosen window size.
//   node shot.mjs <path> [width] [height] [waitMs] [name]
// Output: tools/e2e/out/shot-<name>.png (name defaults to the path)
import puppeteer from 'puppeteer-core';
import { mkdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, 'out');
mkdirSync(out, { recursive: true });
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const s = readFileSync(join(here, '..', '..', 'devenv', 'secrets', process.env.LOGIN_FILE || 'admin-login.txt'), 'utf8');
const admin = { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
const [path = '/', width = '1920', height = '1080', wait = '3000', name] = process.argv.slice(2);

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true, defaultViewport: { width: +width, height: +height },
  args: ['--autoplay-policy=no-user-gesture-required', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage();
try {
  await page.goto(BASE + '/login', { waitUntil: 'networkidle2' });
  await page.type('input[name="username"]', admin.user);
  await page.type('input[name="password"]', admin.pass);
  await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
  for (let i = 0; i < 80 && page.url().includes('/login'); i++) await new Promise((r) => setTimeout(r, 250));
  await page.goto(BASE + '/' + path.replace(/^\/+/, ''), { waitUntil: 'networkidle2' });
  await new Promise((r) => setTimeout(r, +wait));
  const file = join(out, `shot-${(name || path).replace(/[^a-z0-9]+/gi, '-').replace(/^-|-$/g, '') || 'home'}.png`);
  // FULL=1: the whole page from the top (not just the window)
  await page.screenshot({ path: file, fullPage: process.env.FULL === '1' });
  const box = await page.evaluate(() => {
    const h = document.getElementById('gj-game');
    if (!h) return null;
    const r = h.getBoundingClientRect();
    return { x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height), scrollY: Math.round(scrollY) };
  });
  console.log(file, box ? JSON.stringify(box) : '');
} finally {
  await browser.close();
}
