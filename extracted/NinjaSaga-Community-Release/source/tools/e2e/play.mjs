// Interactive play: the browser of run.mjs stays open and takes steps over HTTP, so a session can
// look at a shot, decide and click again.   node play.mjs   then   POST http://127.0.0.1:8799  body: [[step...], ...]
// Same steps as run.mjs, plus ["log", n] (the last n console lines in the reply) and ["quit"].
// Plays the game client in headless Edge (Ruffle) and records what happens.
//
//   node run.mjs <scenario.json | inline JSON steps> [--keep]
//
// Steps (stage coordinates, the game is 960x780 and fills the viewport 1:1):
//   ["wait", ms]            ["shot", "name"]          ["click", x, y]          ["move", x, y] (hover)
//   ["type", "text"]        ["key", "Enter"]          ["waitLog", "regex", ms]
//   ["login"]               log in on the website with the local test account
//   ["play", renderer, log, quality]  open /play/full and wait for the client to start
//   ["cpu", rate]           a phone-like CPU (4 mid-range, 6 low-end, 1 off)
//   ["fps", "label", ms]    frame times while the game runs (written to the log as FPS lines)
//   ["profile", "label", ms, n]  CPU profile (out/<label>.cpuprofile) and the n busiest functions
// LOG_AMF=1 writes the service name of every AMF call to the log (AMF lines).
// Every village panel + a won mission: bash verify/run-all.sh (results in out/vv-results.txt).
// Phone smoothness: LOGIN_FILE=e2e-blue.txt node run.mjs scen-fps.json (village + battle, 4x slower CPU;
// 2026-11-23: WebGL 6 ms a frame in the village, WGPU over WebGL 79 ms; the game runs at 24 FPS).
//   ["gameLogin"]           type the test account into the in-game login form
//   ["clickSel", "css"]     click a website element
//   ["goto", "/path"]       open a website page          ["size", w, h]   ["shotFull", "name"] (whole page)
// Output: tools/e2e/out/<shot>.png and out/console.log (Ruffle + trace output).
import puppeteer from 'puppeteer-core';
import { mkdirSync, readFileSync, writeFileSync, appendFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, 'out');
mkdirSync(out, { recursive: true });
const BASE = process.env.GJ_BASE || 'http://127.0.0.1:8080';
const EDGE = process.env.EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
// LOGIN_FILE=e2e-blue.txt plays another local test account
const secrets = readFileSync(join(here, '..', '..', 'devenv', 'secrets', process.env.LOGIN_FILE || 'test-player.txt'), 'utf8');
const USER = /username: (\S+)/.exec(secrets)[1];
const PASS = /password: (\S+)/.exec(secrets)[1];

const logFile = join(out, 'console.log');
writeFileSync(logFile, '');
const logs = [];

// HEADFUL=1: a real window, placed off screen (WebGPU's canvas stops a headless browser's frames and input)
const headful = process.env.HEADFUL === '1';
const browser = await puppeteer.launch({
  executablePath: EDGE,
  headless: !headful,
  defaultViewport: { width: 960, height: 780 },
  args: ['--no-first-run', '--autoplay-policy=no-user-gesture-required', '--disable-background-timer-throttling',
    '--disable-renderer-backgrounding', '--disable-backgrounding-occluded-windows', '--enable-unsafe-swiftshader',
    ...(headful ? ['--window-position=-2400,0', '--window-size=980,900'] : [])],
});
const page = await browser.newPage();
// MOBILE=1: a touch phone (Android Chrome user agent, touch events), as players on phones have it
if (process.env.MOBILE === '1') {
  await page.emulate({ viewport: { width: 960, height: 780, isMobile: true, hasTouch: true, deviceScaleFactor: 1 },
    userAgent: 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36' });
}
page.on('console', (m) => {
  const t = m.text().replace(/%c/g, '').replace(/ (color|background|font-style):[^;]*;?/g, '').trim();
  if (/Unknown device font/.test(t)) return;
  logs.push(t);
  appendFileSync(logFile, t + '\n');
});
page.on('pageerror', (e) => appendFileSync(logFile, 'PAGEERROR ' + e.message + '\n'));
// pages the game opens (Store, Friends, Discord through the page bridge)
page.on('popup', (p) => appendFileSync(logFile, 'POPUP ' + (p ? p.url() : '?') + '\n'));
// LOG_AMF=1: the service names of every AMF call the game sends (AMF lines in the log)
if (process.env.LOG_AMF === '1') {
  page.on('request', async (r) => {
    if (!/\/amf\/?(\?|$)/.test(r.url()) || r.method() !== 'POST') return;
    let body = r.postData();
    if (body === undefined && r.hasPostData && r.hasPostData()) body = await r.fetchPostData().catch(() => '');
    const names = String(body || '').match(/[A-Z][A-Za-z0-9]{2,}\.[a-z][A-Za-z0-9_]{2,}/g) || ['?'];
    appendFileSync(logFile, `AMF ${[...new Set(names)].join(' ')}\n`);
  });
}
page.on('response', (r) => {
  if (r.status() >= 400) appendFileSync(logFile, `HTTP ${r.status()} ${r.url()}\n`);
  // music and sounds the game fetches (seasonal tracks, UI sounds)
  else if (process.env.LOG_SWF === '1' && /\.swf(\?|$)/.test(r.url())) appendFileSync(logFile, `SWF ${r.url().split('?')[0].split('/3.3.00810/').pop()}
`);
  else if (/\.mp3(\?|$)/.test(r.url())) appendFileSync(logFile, `MP3 ${r.status()} ${r.url().split('?')[0].split('/').slice(-2).join('/')}\n`);
});

let game = null;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function runSteps(steps) {
 const reply = [];
 for (const [cmd, ...a] of steps) {
  const t0 = Date.now();
  switch (cmd) {
    case 'wait': await sleep(a[0]); break;
    case 'login':
      await page.goto(BASE + '/login', { waitUntil: 'networkidle2' });
      await page.type('input[name="username"]', USER);
      await page.type('input[name="password"]', PASS);
      // Wait for the bot check (Turnstile test keys pass automatically) to fill its token.
      for (let i = 0; i < 60; i++) {
        const ok = await page.evaluate(() => { const f = document.querySelector('[name="cf-turnstile-response"],[name="g-recaptcha-response"]'); return !f || f.value.length > 0; });
        if (ok) break;
        await sleep(250);
      }
      await page.evaluate(() => document.querySelector('form button[type="submit"]').closest('form').requestSubmit());
      // The site may submit through its own script; wait until the session cookie works.
      for (let i = 0; i < 80 && page.url().includes('/login'); i++) await sleep(250);
      appendFileSync(logFile, `-- after login: ${page.url()}\n`);
      break;
    case 'play':
      // ["play", renderer = webgl, log = info, quality = high]
      await page.goto(BASE + '/play/full?renderer=' + (a[0] || 'webgl') + '&log=' + (a[1] || 'info') + (a[2] ? '&quality=' + a[2] : ''), { waitUntil: 'domcontentloaded' });
      game = await page.waitForSelector('ruffle-player', { timeout: 30000 });
      break;
    case 'cpu': {
      // ["cpu", rate]: a phone-like CPU (4 = a mid-range phone, 6 = a low-end one, 1 = off)
      const cdp = await page.createCDPSession();
      await cdp.send('Emulation.setCPUThrottlingRate', { rate: a[0] });
      break;
    }
    case 'fps': {
      // ["fps", label, ms]: frame times of the page while the game runs (frames, fps, median and
      // 95th percentile frame time, the worst frame, tasks over 50 ms)
      const r = await page.evaluate((ms) => new Promise((done) => {
        const d = [];
        let last = performance.now();
        const end = last + ms;
        let long = 0;
        let obs = null;
        try { obs = new PerformanceObserver((l) => { long += l.getEntries().length; }); obs.observe({ type: 'longtask' }); } catch (e) { /* no long task timing */ }
        const tick = (t) => {
          d.push(t - last);
          last = t;
          if (t < end) { requestAnimationFrame(tick); return; }
          if (obs) obs.disconnect();
          d.sort((x, y) => x - y);
          const q = (p) => Math.round(d[Math.min(d.length - 1, Math.floor(d.length * p))]);
          done({ frames: d.length, fps: Math.round(d.length * 10000 / ms) / 10, p50: q(0.5), p95: q(0.95), worst: Math.round(d[d.length - 1]), long });
        };
        requestAnimationFrame(tick);
      }), a[1] || 10000);
      appendFileSync(logFile, `FPS ${a[0]} ${JSON.stringify(r)}\n`);
      console.log('FPS', a[0], JSON.stringify(r));
      break;
    }
    case 'profile': {
      // ["profile", "label", ms]: a CPU profile of the page (out/<label>.cpuprofile) and the
      // functions with the most time of their own, printed as PROFILE lines
      const cdp = await page.createCDPSession();
      await cdp.send('Profiler.enable');
      await cdp.send('Profiler.setSamplingInterval', { interval: 200 });
      await cdp.send('Profiler.start');
      await sleep(a[1] || 5000);
      const { profile } = await cdp.send('Profiler.stop');
      writeFileSync(join(out, a[0] + '.cpuprofile'), JSON.stringify(profile));
      const self = new Map();
      const byId = new Map(profile.nodes.map((n) => [n.id, n]));
      const dt = profile.timeDeltas || [];
      let total = 0;
      (profile.samples || []).forEach((id, i) => {
        const n = byId.get(id);
        const f = n.callFrame;
        const key = (f.functionName || '(anonymous)') + ' ' + (f.url || '').split('/').pop() + (f.url ? ':' + f.lineNumber : '');
        const t = dt[i] || 0;
        total += t;
        self.set(key, (self.get(key) || 0) + t);
      });
      const top = [...self.entries()].sort((x, y) => y[1] - x[1]).slice(0, a[2] || 30);
      for (const [k, t] of top) {
        const line = `PROFILE ${a[0]} ${(t / 1000).toFixed(0).padStart(6)} ms ${((100 * t) / Math.max(1, total)).toFixed(1).padStart(5)}% ${k}`;
        appendFileSync(logFile, line + '\n');
        console.log(line);
      }
      break;
    }
    case 'shot': await page.screenshot({ path: join(out, a[0] + '.png') }); break;
    case 'shotFull': await page.screenshot({ path: join(out, a[0] + '.png'), fullPage: true }); break;
    case 'goto': await page.goto(BASE + a[0], { waitUntil: 'networkidle2' }); appendFileSync(logFile, `-- goto ${a[0]}: ${page.url()}
`); break;
    case 'clickSel': await page.click(a[0]); break;   // a website element by CSS selector
    case 'size': await page.setViewport({ width: a[0], height: a[1] }); break;
    case 'move': await page.mouse.move(a[0] - 6, a[1] - 4); await sleep(80); await page.mouse.move(a[0], a[1], { steps: 5 }); await sleep(300); break;
    case 'click':
      // Ruffle reacts to real pointer movement: hover first, then press and release.
      await page.mouse.move(a[0] - 5, a[1] - 5); await sleep(80);
      await page.mouse.move(a[0], a[1], { steps: 4 }); await sleep(120);
      await page.mouse.down(); await sleep(70); await page.mouse.up(); await sleep(300);
      break;
    case 'tap': await page.touchscreen.tap(a[0], a[1]); await sleep(300); break;   // a finger tap (MOBILE=1)
    case 'type': await page.keyboard.type(String(a[0]), { delay: 30 }); break;
    case 'key': await page.keyboard.press(a[0]); break;
    case 'gameLogin':
      await page.mouse.click(508, 290); await sleep(300);
      await page.keyboard.type(USER, { delay: 30 });
      await page.mouse.click(508, 366); await sleep(300);
      await page.keyboard.type(PASS, { delay: 30 });
      await page.mouse.click(729, 428); await sleep(300);
      break;
    case 'waitLog': {
      const re = new RegExp(a[0]);
      const until = Date.now() + (a[1] || 60000);
      while (Date.now() < until && !logs.some((l) => re.test(l))) await sleep(250);
      appendFileSync(logFile, `-- waitLog /${a[0]}/ ${logs.some((l) => re.test(l)) ? 'matched' : 'TIMEOUT'} after ${Date.now() - t0}ms\n`);
      break;
    }
    case 'log': reply.push(...logs.slice(-a[0])); break;
    case 'quit': await browser.close(); process.exit(0);
    default: throw new Error('Unknown step ' + cmd);
  }
}
 return reply;
}

import { createServer } from 'node:http';
createServer((req, res) => {
  let body = '';
  req.on('data', (c) => { body += c; });
  req.on('end', async () => {
    try { res.end(JSON.stringify(await runSteps(JSON.parse(body || '[]')))); }
    catch (e) { res.statusCode = 500; res.end(String(e && e.stack || e)); }
  });
}).listen(8799, '127.0.0.1', () => console.log('play.mjs ready on 8799'));
