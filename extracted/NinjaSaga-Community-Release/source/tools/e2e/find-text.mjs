// Signs in as the local admin, opens every main page (site + admin panel) and prints the
// visible text lines containing a pattern (default: an IP address or "localhost").
//   node find-text.mjs ["regex"]
import puppeteer from 'puppeteer-core';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const s = readFileSync(join(here, '..', '..', 'devenv', 'secrets', 'admin-login.txt'), 'utf8');
const admin = { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
const re = new RegExp(process.argv[2] || '\\b\\d{1,3}(\\.\\d{1,3}){3}\\b|localhost', 'i');

const pages = ['', 'news', 'play', 'store', 'friends', 'settings', 'support', 'activity', 'download', 'redeem',
  'rankings/pvp', 'rankings/pve', 'clans', 'terms', 'admin', 'admin/users', 'admin/site-settings', 'admin/game-events',
  'admin/news-posts', 'admin/payment-orders', 'admin/token-packages', 'admin/gift-codes', 'admin/chat-messages', 'admin/support-tickets'];

const browser = await puppeteer.launch({ executablePath: EDGE, headless: true, defaultViewport: { width: 1400, height: 900 } });
const page = await browser.newPage();
try {
  await page.goto(BASE + '/login', { waitUntil: 'networkidle2' });
  await page.type('input[name="username"]', admin.user);
  await page.type('input[name="password"]', admin.pass);
  await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
  for (let i = 0; i < 80 && page.url().includes('/login'); i++) await new Promise((r) => setTimeout(r, 250));
  for (const p of pages) {
    const res = await page.goto(BASE + '/' + p, { waitUntil: 'networkidle2' }).catch(() => null);
    const text = await page.evaluate(() => document.body.innerText).catch(() => '');
    const hits = text.split('\n').filter((l) => re.test(l)).slice(0, 8);
    console.log(`/${p} [${res?.status() ?? '-'}] ${hits.length ? '\n   ' + hits.join('\n   ') : 'ok'}`);
  }
} finally {
  await browser.close();
}
