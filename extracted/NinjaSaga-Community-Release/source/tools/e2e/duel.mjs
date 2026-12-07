// Two game clients side by side (headless Edge + Ruffle), for live PvP checks.
// Players "a" and "b" are E2ERed and E2EBlue (node accounts.mjs creates them; devenv/secrets).
//
//   node duel.mjs                       start both, log in, wait in the village; then serve
//   GET http://127.0.0.1:9333/<a|b|ab>/<step>?args=<json array>
//       steps as in run.mjs: click x y | shot name | type text | key k | wait ms | waitLog re ms
//       plus: logs (?grep=re&n=40)  quit
// Output: tools/e2e/out/duel-<a|b>-<shot>.png, out/duel-<a|b>.log
import puppeteer from 'puppeteer-core';
import http from 'node:http';
import { mkdirSync, readFileSync, writeFileSync, appendFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, 'out');
mkdirSync(out, { recursive: true });
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const secret = (f) => {
  const s = readFileSync(join(here, '..', '..', 'devenv', 'secrets', f), 'utf8');
  return { user: /username: (\S+)/.exec(s)[1], pass: /password: (\S+)/.exec(s)[1] };
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
// The page letterboxes the 960 x STAGE_H stage into the window; steps use stage coordinates.
const SCALE = Number(process.env.SCALE || 1.5);
const STAGE_H = Number(process.env.STAGE_H || 565);   // client-build --stageHeight
const W = Math.round(960 * SCALE), H = Math.round(STAGE_H * SCALE);
const px = (x, y) => [Math.round(x * SCALE), Math.round(y * SCALE)];

class Player {
  constructor(name, account) {
    this.name = name;
    this.account = account;
    this.logs = [];
    this.fonts = new Set();
    this.logFile = join(out, `duel-${name}.log`);
    writeFileSync(this.logFile, '');
  }

  async start() {
    this.browser = await puppeteer.launch({
      executablePath: EDGE,
      headless: true,
      defaultViewport: { width: W, height: H },
      args: ['--no-first-run', '--autoplay-policy=no-user-gesture-required', '--disable-background-timer-throttling',
        '--disable-renderer-backgrounding', '--disable-backgrounding-occluded-windows', '--enable-unsafe-swiftshader'],
    });
    this.page = await this.browser.newPage();
    this.page.on('console', (m) => {
      const t = m.text().replace(/%c/g, '').replace(/ (color|background|font-style):[^;]*;?/g, '').trim();
      if (/Unknown device font/.test(t)) { if (this.fonts.has(t)) return; this.fonts.add(t); }
      this.log(t);
    });
    this.page.on('pageerror', (e) => this.log('PAGEERROR ' + e.message));
    this.page.on('response', (r) => { if (r.status() >= 400) this.log(`HTTP ${r.status()} ${r.url()}`); });
  }

  log(t) {
    this.logs.push(t);
    appendFileSync(this.logFile, t + '\n');
  }

  async step(cmd, a = []) {
    const p = this.page;
    switch (cmd) {
      case 'wait': return sleep(a[0]);
      case 'shot': await p.screenshot({ path: join(out, `duel-${this.name}-${a[0]}.png`) }); return `out/duel-${this.name}-${a[0]}.png`;
      case 'click': {
        const [x, y] = px(a[0], a[1]);
        await p.mouse.move(x - 5, y - 5); await sleep(80);
        await p.mouse.move(x, y, { steps: 4 }); await sleep(120);
        await p.mouse.down(); await sleep(70); await p.mouse.up(); await sleep(300);
        return undefined;
      }
      case 'type': return p.keyboard.type(String(a[0]), { delay: 30 });
      case 'key': return p.keyboard.press(a[0]);
      case 'waitLog': {
        const re = new RegExp(a[0]);
        const from = a[2] ? this.logs.length : 0;
        const until = Date.now() + (a[1] || 60000);
        while (Date.now() < until && !this.logs.slice(from).some((l) => re.test(l))) await sleep(250);
        const ok = this.logs.slice(from).some((l) => re.test(l));
        this.log(`-- waitLog /${a[0]}/ ${ok ? 'matched' : 'TIMEOUT'}`);
        return ok;
      }
      case 'login': {
        await p.goto(BASE + '/login', { waitUntil: 'networkidle2' });
        await p.type('input[name="username"]', this.account.user);
        await p.type('input[name="password"]', this.account.pass);
        for (let i = 0; i < 60; i++) {
          const ok = await p.evaluate(() => { const f = document.querySelector('[name="cf-turnstile-response"],[name="g-recaptcha-response"]'); return !f || f.value.length > 0; });
          if (ok) break;
          await sleep(250);
        }
        await p.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
        for (let i = 0; i < 80 && p.url().includes('/login'); i++) await sleep(250);
        return p.url();
      }
      case 'play':
        await p.setCacheEnabled(false); // always the freshly built client
        await p.goto(BASE + '/play/full?renderer=webgl&log=info', { waitUntil: 'domcontentloaded' });
        await p.waitForSelector('ruffle-player', { timeout: 30000 });
        return undefined;
      case 'gameLogin':
        await p.mouse.click(...px(508, 290)); await sleep(300);
        await p.keyboard.type(this.account.user, { delay: 30 });
        await p.mouse.click(...px(508, 366)); await sleep(300);
        await p.keyboard.type(this.account.pass, { delay: 30 });
        await p.mouse.click(...px(729, 428)); await sleep(300);
        return undefined;
      case 'enter': return this.enter();
      case 'logs': {
        const re = a[0] ? new RegExp(a[0]) : null;
        return this.logs.filter((l) => !re || re.test(l)).slice(-(a[1] || 40));
      }
      default: throw new Error('unknown step ' + cmd);
    }
  }

  /** Website login, client start, in-game login, character, village. */
  async enter() {
    const s = (c, ...a) => this.step(c, a);
    await s('login');
    await s('play');   // signed in on the website: the client skips its login form (gj_token)
    await s('waitLog', 'DataLibraryEN', 90000);
    await s('wait', 4000);
    await s('click', 447, 195);
    await s('wait', 1500);
    await s('click', 821, 471);
    await s('waitLog', 'NewDailyLogin2017|visibleMenuButton', 40000);
    await s('wait', 8000);
    await s('shot', 'village');
  }
}

// Dedicated accounts (node accounts.mjs): the AMF tests never touch them.
const players = { a: new Player('a', secret('e2e-red.txt')), b: new Player('b', secret('e2e-blue.txt')) };
await Promise.all(Object.values(players).map((p) => p.start()));
await Promise.all(Object.values(players).map((p) => p.enter().catch((e) => p.log('ENTER FAILED ' + e.message))));
console.log('both players in the village; control on http://127.0.0.1:9333');

http.createServer(async (req, res) => {
  const url = new URL(req.url, 'http://x');
  const [, who, step] = url.pathname.split('/');
  try {
    if (step === 'quit') {
      res.end('bye');
      await Promise.all(Object.values(players).map((p) => p.browser.close()));
      process.exit(0);
    }
    const args = url.searchParams.get('args') ? JSON.parse(url.searchParams.get('args')) : [];
    const targets = [...who].map((w) => players[w]).filter(Boolean);
    const result = await Promise.all(targets.map((p) => p.step(step, args)));
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify(result));
  } catch (e) {
    res.statusCode = 500;
    res.end(String(e.stack || e));
  }
}).listen(9333, '127.0.0.1');
