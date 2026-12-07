// Website + admin smoke test: signs in as the local admin (devenv/secrets/admin-login.txt),
// opens every listed page, fails on HTTP errors or Laravel/Filament error pages, saves screenshots.
//   node site-smoke.mjs [path ...]        default: the pages below (paths may omit the leading /)
// Output: tools/e2e/out/site-<name>.png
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
const ADMIN = process.env.ADMIN_PATH || 'admin';

const pages = process.argv.slice(2).length ? process.argv.slice(2).map((p) => '/' + p.replace(/^\/+/, '')) : [
  '/news', '/news?server=classic', '/store', '/clans', '/leaderboard/pvp',
  `/${ADMIN}`, `/${ADMIN}/game-events`, `/${ADMIN}/game-events/create`, `/${ADMIN}/news-posts`, `/${ADMIN}/news-posts/create`,
];

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true, defaultViewport: { width: 1400, height: 1000 } });
const page = await browser.newPage();
let failed = 0;
try {
  await page.goto(BASE + '/login', { waitUntil: 'networkidle2' });
  await page.type('input[name="username"]', admin.user);
  await page.type('input[name="password"]', admin.pass);
  await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
  for (let i = 0; i < 80 && page.url().includes('/login'); i++) await new Promise((r) => setTimeout(r, 250));
  if (page.url().includes('/login')) throw new Error('admin sign-in failed');

  for (const path of pages) {
    const res = await page.goto(BASE + path, { waitUntil: 'networkidle2' });
    const status = res ? res.status() : 0;
    const bad = await page.evaluate(() => /Whoops|Internal Server Error|Exception|SQLSTATE|Undefined (array key|variable)/.test(document.body.innerText));
    const ok = status < 400 && !bad;
    if (!ok) failed++;
    await new Promise((r) => setTimeout(r, 2500)); // the site's intro animation
    const name = path.replace(/[^a-z0-9]+/gi, '-').replace(/^-|-$/g, '') || 'home';
    await page.screenshot({ path: join(out, `site-${name}.png`) });
    console.log(`${ok ? 'ok  ' : 'FAIL'} ${status} ${path}`);
  }
} finally {
  await browser.close();
}
console.log(failed ? `\n${failed} page(s) failed` : '\nall pages ok');
process.exit(failed ? 1 : 0);
