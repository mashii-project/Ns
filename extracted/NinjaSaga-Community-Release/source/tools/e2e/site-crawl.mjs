// Whole-website check for the final verification: every page as a guest, a signed-in player and
// the admin, then the guest and player pages again at phone size. A page fails on an HTTP error,
// Laravel/Filament error text, a script error, a failed same-site request or (phones) sideways
// scrolling. The player pass uses the e2e account (devenv/secrets/e2e-blue.txt), never the
// hand-test account, so nobody's game session is replaced.
//   node site-crawl.mjs [guest|player|admin|phone ...] [--shots]
// Screenshots (with --shots): tools/e2e/out/crawl-<pass>-<page>.png
import puppeteer from 'puppeteer-core';
import { mkdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..', '..');
const out = join(here, 'out');
mkdirSync(out, { recursive: true });
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const PHP = process.env.PHP || 'C:/laragon/bin/php/php-8.6.0-Win32-vs18-x64/php.exe';
const ADMIN = process.env.ADMIN_PATH || 'admin';
const args = process.argv.slice(2);
const shots = args.includes('--shots');
const passes = args.filter((a) => !a.startsWith('--'));
const want = (p) => !passes.length || passes.includes(p);

function login(file) {
  const s = readFileSync(join(root, 'devenv', 'secrets', file), 'utf8');
  return { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
}

/** Ids of real rows, so the edit and detail pages open something. */
function samples() {
  const code = String.raw`require "vendor/autoload.php"; $app = require "bootstrap/app.php";
    $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
    echo json_encode([
      "event" => App\Models\GameEvent::query()->value("id"),
      "news" => App\Models\NewsPost::query()->latest("id")->value("id"),
      "slug" => App\Models\NewsPost::query()->whereNotNull("published_at")->where("published_at", "<=", now())->latest("published_at")->value("slug"),
      "gift" => App\Models\GiftCode::query()->value("id"),
      "ticket" => App\Models\SupportTicket::query()->value("id"),
      "pkg" => App\Models\TokenPackage::query()->where("is_active", true)->value("id"),
      "user" => App\Models\User::query()->value("id"),
      "resellers" => (bool) config("resellers.enabled"),
      "windows" => App\Support\ClientReleases::manifest("windows") !== null,
      "android" => App\Support\ClientReleases::manifest("android") !== null,
    ]);`;
  return JSON.parse(execFileSync(PHP, ['-r', code], { cwd: join(root, 'server'), encoding: 'utf8' }));
}

const ids = samples();
const guestPages = ['/', '/news', `/news/${ids.slug}`, '/download', '/leaderboard/pve', '/leaderboard/pvp', '/clans',
  '/clan-war', '/events', '/giveaways', '/season-check', '/terms', '/login', '/register', '/forgot-password',
  '/api/events/calendar', ['/api/client/version?platform=windows', ids.windows ? 200 : 404],
  ['/api/client/version?platform=android', ids.android ? 200 : 404], ['/api/client/version', 404], '/up',
  ['/store', 'login'], ['/settings', 'login']];
// The e2e player is no reseller: the Reseller Panel stays closed to it either way.
const playerPages = ['/', '/news', '/events', '/season-check', '/download', '/activity', '/store', `/store/buy/${ids.pkg}`, '/redeem',
  '/friends', '/settings', '/support', '/play', ['/resellers', ids.resellers ? 200 : 404], ['/resellers/panel', 404]];
const resources = ['account-bans', 'activity-posts', 'free-token-grants','chat-messages', 'cheat-signals', 'crew-war-seasons', 'crews', 'event-runs',
  'game-events', 'game-events/create', 'gift-codes', 'gift-codes/create', 'item-catalog', 'login-events', 'mail',
  'market-listings', 'news-posts', 'news-posts/create', 'payment-health', 'payment-orders', 'reseller-audit/reseller-audits',
  'reseller-reports', 'reseller-requests', 'resellers', 'season-appeals', 'season-audits', 'season-findings', 'site-settings',
  'support-tickets', 'system-status', 'token-ledger/token-ledgers', 'token-giveaways', 'token-giveaways/create', 'token-packages', 'token-packages/create', 'users', 'users/create',
  `game-events/${ids.event}/edit`, `news-posts/${ids.news}/edit`, `token-packages/${ids.pkg}/edit`, `users/${ids.user}/edit`];
if (ids.gift) resources.push(`gift-codes/${ids.gift}/edit`);
if (ids.ticket) resources.push(`support-tickets/${ids.ticket}`);
const adminPages = [`/${ADMIN}`, ...resources.map((r) => `/${ADMIN}/${r}`)];

const ERROR_TEXT = /Whoops|Internal Server Error|SQLSTATE|Undefined (array key|variable|property)|Call to (a member function|undefined)|must be of type|Server Error|Page Expired/;
const browser = await puppeteer.launch({ executablePath: EDGE, headless: true, defaultViewport: { width: 1400, height: 1000 } });
let failed = 0, checked = 0;

async function run(pass, account, pages, viewport) {
  const ctx = await browser.createBrowserContext();
  const page = await ctx.newPage();
  if (viewport) await page.setViewport(viewport);
  let problems = [];
  page.on('pageerror', (e) => problems.push('script: ' + String(e.message || e).split('\n')[0]));
  // "Failed to load resource" lines repeat what the response check below reports with the address
  // (and a page that should answer 404 logs one for itself).
  page.on('console', (m) => { if (m.type() === 'error' && !/^Failed to load resource/.test(m.text())) problems.push('console: ' + m.text().slice(0, 160)); });
  page.on('response', (r) => {
    const u = r.url();
    if (r.status() >= 400 && r.request().resourceType() !== 'document') problems.push(`request ${r.status()}: ${u.startsWith(BASE) ? u.slice(BASE.length, BASE.length + 100) : u.slice(0, 100)}`);
  });
  page.on('requestfailed', (r) => {
    const f = r.failure()?.errorText || '';
    if (r.url().startsWith(BASE) && !/ERR_ABORTED/.test(f)) problems.push(`request failed: ${r.url().slice(BASE.length, BASE.length + 100)} ${f}`);
  });
  const go = async (path) => {
    let res = null;
    try { res = await page.goto(BASE + path, { waitUntil: 'networkidle2', timeout: 20000 }); }
    catch { res = null; } // pages that keep polling never go idle; their state is read anyway
    return res;
  };
  if (account) {
    await go('/login');
    await page.type('input[name="username"]', account.user);
    await page.type('input[name="password"]', account.pass);
    await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
    for (let i = 0; i < 80 && page.url().includes('/login'); i++) await new Promise((r) => setTimeout(r, 250));
    if (page.url().includes('/login')) { console.log(`FAIL ${pass}: sign-in failed`); failed++; await ctx.close(); return; }
  }
  for (const entry of pages) {
    const [path, expect] = Array.isArray(entry) ? entry : [entry, 200];
    problems = [];
    const res = await go(path);
    await new Promise((r) => setTimeout(r, 600));
    const status = res ? res.status() : 0;
    const info = await page.evaluate((re) => {
      const text = document.body ? document.body.innerText : '';
      const m = new RegExp(re).exec(text);
      const wide = document.documentElement.scrollWidth - window.innerWidth;
      let culprit = '';
      if (wide > 1) {
        for (const el of document.querySelectorAll('body *')) {
          const b = el.getBoundingClientRect();
          if (b.right > window.innerWidth + 1 && b.width > 0 && getComputedStyle(el).position !== 'fixed') {
            culprit = el.tagName.toLowerCase() + (el.className && typeof el.className === 'string' ? '.' + el.className.trim().split(/\s+/).slice(0, 2).join('.') : ''); break;
          }
        }
      }
      return { error: m ? m[0] : '', wide, culprit, url: location.pathname };
    }, ERROR_TEXT.source);
    const issues = [];
    if (typeof expect === 'number' && status !== expect && !(status === 0 && expect === 200)) issues.push(`status ${status} (want ${expect})`);
    if (typeof expect === 'string' && !info.url.includes(expect)) issues.push(`ended on ${info.url} (want ${expect})`);
    if (info.error && status < 400) issues.push(`error text "${info.error}"`);
    if (viewport && info.wide > 1) issues.push(`scrolls sideways by ${info.wide}px (${info.culprit})`);
    issues.push(...new Set(problems));
    checked++;
    if (issues.length) failed++;
    console.log(`${issues.length ? 'FAIL' : 'ok  '} ${pass} ${status} ${path}${issues.length ? '\n     ' + issues.join('\n     ') : ''}`);
    if (shots) {
      const name = path.replace(/[^a-z0-9]+/gi, '-').replace(/^-|-$/g, '') || 'home';
      await page.screenshot({ path: join(out, `crawl-${pass}-${name}.png`) });
    }
  }
  await ctx.close();
}

try {
  const phone = { width: 390, height: 844, isMobile: true, hasTouch: true, deviceScaleFactor: 2 };
  if (want('guest')) await run('guest', null, guestPages);
  if (want('player')) await run('player', login('e2e-blue.txt'), playerPages);
  if (want('admin')) await run('admin', login('admin-login.txt'), adminPages);
  if (want('phone')) {
    await run('phone-guest', null, guestPages.filter((p) => !String(p).startsWith('/api') && p !== '/up'), phone);
    await run('phone-player', login('e2e-blue.txt'), playerPages.filter((p) => !Array.isArray(p)), phone);
  }
} finally {
  await browser.close();
}
console.log(failed ? `\n${failed} of ${checked} page(s) failed` : `\nall ${checked} pages ok`);
process.exit(failed ? 1 : 0);
