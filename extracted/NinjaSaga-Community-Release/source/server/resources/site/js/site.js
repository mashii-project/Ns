/* GENJUTSU — public site behaviour (built and minified by tools/site-build).
   - In-site navigation without page reloads: only the menu and the content are
     swapped, so the game keeps running while the player reads other pages
   - The game (Ruffle) lives in a persistent area: shown on Play, parked off
     screen (still running, same size) everywhere else
   - First-visit loader, ripple on click, server clock, season countdowns
   - Theme toggle, password reveal, copy / confirm buttons, small form helpers
   - Keeps colour-changing extensions (Dark Reader and similar) off the site */

const root = document.documentElement;
const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const pad = (n) => (n < 10 ? '0' : '') + n;
const store = {
  get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
  set(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* storage blocked */ } },
};

/* ---------- timers that belong to the current page ---------- */
const pageTimers = new Set();
function pageInterval(fn, ms) { const id = setInterval(fn, ms); pageTimers.add(() => clearInterval(id)); }
function pageTimeout(fn, ms) { const id = setTimeout(fn, ms); pageTimers.add(() => clearTimeout(id)); }
function clearPageTimers() { pageTimers.forEach((stop) => stop()); pageTimers.clear(); }

/* ---------- loader ---------- */
function finishLoader() {
  if (!root.classList.contains('gj-first')) return;
  const done = () => {
    root.classList.add('gj-ready');
    try { sessionStorage.setItem('gj-seen', '1'); } catch (e) { /* storage blocked */ }
    setTimeout(() => root.classList.remove('gj-first', 'gj-ready'), 900);
  };
  // Let the name finish writing itself, but never hold the page longer than 2.4 s.
  const minShown = 1100;
  const started = performance.now();
  const go = () => setTimeout(done, Math.max(0, minShown - (performance.now() - started)));
  if (document.readyState === 'complete') go();
  else {
    window.addEventListener('load', go, { once: true });
    setTimeout(done, 2400);
  }
}

function burstAt(x, y) {
  if (reduceMotion || (!x && !y)) return;
  const b = document.createElement('div');
  b.className = 'gj-burst';
  b.style.left = x + 'px';
  b.style.top = y + 'px';
  b.innerHTML = '<i></i><i></i><i></i>';
  document.body.appendChild(b);
  setTimeout(() => b.remove(), 1300);
}

/* ==========================================================================
   In-site navigation
   ========================================================================== */
const adminPath = document.body.dataset.admin || '/admin';

/** Pages that always need a real page load. */
function swappable(url) {
  if (url.origin !== location.origin) return false;
  const p = url.pathname;
  if (p === adminPath || p.startsWith(adminPath + '/')) return false;
  if (/^\/(game|ws-proxy|payments|storage)\//.test(p)) return false;
  if (/\.(apk|exe|zip|dmg|msi|swf|pdf)$/i.test(p)) return false;
  return true;
}

let navSeq = 0;

async function navigate(href, opts = {}) {
  const method = opts.method || 'GET';
  const body = opts.body || null;
  const push = opts.push !== false;
  const form = opts.form || null;
  const target = new URL(href, location.href);
  const seq = ++navSeq;
  root.classList.add('gj-loading');

  let res;
  let html;
  try {
    res = await fetch(target.href, {
      method,
      body,
      credentials: 'same-origin',
      headers: { 'X-GJ-Nav': '1', Accept: 'text/html' },
    });
    html = await res.text();
  } catch (err) {
    // Network problem, or the server sent us to another site (payments).
    if (method === 'GET') location.href = target.href;
    else if (form) HTMLFormElement.prototype.submit.call(form);
    else location.reload();
    return;
  }
  if (seq !== navSeq) return; // a newer click won

  const finalUrl = new URL(res.url || target.href);
  const isHtml = (res.headers.get('content-type') || '').includes('text/html');
  const doc = isHtml ? new DOMParser().parseFromString(html, 'text/html') : null;
  const main = doc && doc.getElementById('main');

  // Not one of our pages, or a page that must load for real (captcha ...).
  if (finalUrl.origin !== location.origin || !main || doc.querySelector('[data-full-reload]')) {
    if (method === 'GET' || res.redirected) location.href = finalUrl.href;
    else { document.open(); document.write(html); document.close(); }
    return;
  }

  // Signed in or out: the page frame itself changes, so load it properly.
  if (!!document.getElementById('gj-game') !== !!doc.getElementById('gj-game')) {
    location.href = finalUrl.href;
    return;
  }

  const hash = method === 'GET' && !res.redirected ? target.hash : '';
  const apply = () => swapPage(doc, main);
  if (document.startViewTransition && !reduceMotion) document.startViewTransition(apply);
  else apply();

  const shown = finalUrl.pathname + finalUrl.search + hash;
  if (push) history.pushState({ gj: 1 }, '', shown);
  else history.replaceState({ gj: 1 }, '', shown);

  revealAfterSwap(hash, method !== 'GET');
  root.classList.remove('gj-loading');
}

function swapPage(doc, main) {
  document.title = doc.title;
  const menu = document.querySelector('.menu');
  const newMenu = doc.querySelector('.menu');
  if (menu && newMenu) menu.innerHTML = newMenu.innerHTML;
  const token = doc.querySelector('meta[name="csrf-token"]');
  const myToken = document.querySelector('meta[name="csrf-token"]');
  if (token && myToken) myToken.content = token.content;

  clearPageTimers();
  const current = document.getElementById('main');
  current.innerHTML = main.innerHTML;
  initPage(current);
}

/** Scroll to the anchor, or to the message a form just produced, or to the top. */
function revealAfterSwap(hash, afterForm) {
  const main = document.getElementById('main');
  let el = null;
  if (hash) { try { el = document.querySelector(decodeURIComponent(hash)); } catch (e) { el = null; } }
  if (!el && afterForm) el = main.querySelector('.err, .alert');
  if (el) {
    el.scrollIntoView({ block: 'center', behavior: reduceMotion ? 'auto' : 'smooth' });
  } else {
    const top = document.querySelector('.menu');
    const y = top ? top.getBoundingClientRect().top + window.scrollY : 0;
    if (window.scrollY > y) window.scrollTo({ top: y, behavior: 'auto' });
  }
  main.focus({ preventScroll: true });
}

function linkWanted(a, e) {
  if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return null;
  if (!a.href || a.target || a.hasAttribute('download') || a.closest('[data-no-pjax]')) return null;
  const url = new URL(a.href, location.href);
  if (!swappable(url)) return null;
  if (url.pathname === location.pathname && url.search === location.search && url.hash) return null; // same page anchor
  return url;
}

function navigation() {
  history.replaceState({ gj: 1 }, '', location.href);

  document.addEventListener('click', (e) => {
    const a = e.target.closest && e.target.closest('a');
    if (!a) return;
    const url = linkWanted(a, e);
    if (!url) {
      if (a.href && !a.target && new URL(a.href, location.href).origin === location.origin && !e.defaultPrevented && e.button === 0) {
        root.classList.add('gj-loading'); // full page load
      }
      return;
    }
    e.preventDefault();
    burstAt(e.clientX, e.clientY);
    navigate(url.href);
  });

  // "Are you sure?" forms run first (capture) so a "no" stops everything.
  document.addEventListener('submit', (e) => {
    const f = e.target;
    if (f.dataset && f.dataset.confirm && !window.confirm(f.dataset.confirm)) {
      e.preventDefault();
      e.stopImmediatePropagation();
    }
  }, true);

  document.addEventListener('submit', (e) => {
    const form = e.target;
    if (e.defaultPrevented || !(form instanceof HTMLFormElement)) return;
    const submitter = e.submitter || null;
    const action = new URL(submitter && submitter.hasAttribute('formaction') ? submitter.formAction : form.action, location.href);
    const method = ((submitter && submitter.getAttribute('formmethod')) || form.getAttribute('method') || 'get').toUpperCase();

    // A form with a captcha (sign-up ...) is sent for real: its page must load for real, and a
    // swapped send would follow the redirect back (using up the error messages) and then reload
    // the page empty, so a mistake looked like "nothing happens".
    if (form.closest('[data-no-pjax]') || form.target || !swappable(action) || form.querySelector('[data-full-reload]')) {
      root.classList.add('gj-loading');
      return; // normal submission
    }
    e.preventDefault();

    let data;
    try { data = new FormData(form, submitter); } catch (err) {
      data = new FormData(form);
      if (submitter && submitter.name) data.append(submitter.name, submitter.value);
    }

    if (method === 'GET') {
      action.search = new URLSearchParams(data).toString();
      navigate(action.href);
    } else {
      navigate(action.href, { method: 'POST', body: data, form });
    }
  });

  window.addEventListener('popstate', () => navigate(location.href, { push: false }));
}

/* ==========================================================================
   Game (Ruffle) — one player for the whole visit
   ========================================================================== */
const game = { player: null, config: null, loading: null, restartedAt: 0 };
const RENDERERS = { webgpu: 'webgpu', wgpu: 'wgpu-webgl', webgl: 'webgl', canvas: 'canvas' };
// The next renderer to try when one cannot draw on this device.
const RENDERER_FALLBACK = { webgpu: 'wgpu', wgpu: 'webgl', webgl: 'canvas' };

/* The renderer of a device that has not picked one. Phones and tablets start on WebGL: Ruffle's
   WGPU over WebGL spends a phone's CPU on every frame (the village: 79 ms a frame, 13 FPS, with a
   4x slower CPU; WebGL 6 ms, measured 2026-11-23), at the price of filters (text outlines and
   glows). WGPU also stops on WebGL with 256 vertex uniforms or fewer. Computers start on WGPU
   (every effect; 6 ms a frame there). The game bar changes it. */
function defaultRenderer() {
  if (!game.defaultRenderer) {
    game.defaultRenderer = touchOnly() ? 'webgl' : 'wgpu';
    if (game.defaultRenderer === 'wgpu') try {
      const gl = document.createElement('canvas').getContext('webgl2');
      if (!gl) {
        game.defaultRenderer = 'webgl';
      } else {
        if (gl.getParameter(gl.MAX_VERTEX_UNIFORM_VECTORS) <= 256) game.defaultRenderer = 'webgl';
        const lose = gl.getExtension('WEBGL_lose_context');
        if (lose) lose.loseContext();
      }
    } catch (e) { /* WGPU then */ }
  }
  return game.defaultRenderer;
}

/* Some devices' graphics limits stop a renderer while Ruffle sets it up (a phone's WebGL with
   256 vertex uniforms makes the WGPU renderer "panic"); the page then showed its loading
   screen for ever. On such a stop the device keeps the next renderer (the bar shows it) and the
   page loads again: after a panic Ruffle opens nothing more in the same page. Any other stop
   takes our loading screen away, so Ruffle's own message shows. */
function watchRufflePanics() {
  if (game.panicWatch) return;
  game.panicWatch = true;
  // the panic's own message names the renderer's code (wgpu, webgl...); the stack does not count
  const seen = (text, message) => {
    const host = document.getElementById('gj-game');
    if (!host || !game.player || !game.config || !/panicked at|RuntimeError: unreachable/i.test(text)) return;
    if (Date.now() - game.restartedAt < 5000) return;   // handled: the page is loading again
    const next = RENDERER_FALLBACK[store.get('gj-renderer') || defaultRenderer()];
    if (next && message && /panicked at/i.test(text) && /wgpu|webgl|webgpu|shader|GL_/i.test(text)) {
      store.set('gj-renderer', next);
    }
    // reloaded only when the choice could be kept (blocked storage would reload for ever)
    if (next && store.get('gj-renderer') === next) {
      game.restartedAt = Date.now();
      document.querySelectorAll('.game-bar [data-renderer]').forEach((b) => b.classList.toggle('is-on', b.dataset.renderer === next));
      setTimeout(() => location.reload(), 300);
    } else {
      host.classList.remove('is-loading');
    }
  };
  const error = console.error;
  console.error = function () {
    try { seen(Array.prototype.map.call(arguments, String).join(' '), true); } catch (e) { /* never in the way */ }
    return error.apply(this, arguments);
  };
  window.addEventListener('error', (e) => seen(String(e.message || '') + ' ' + String((e.error && e.error.stack) || ''), false));
}

function touchOnly() {
  return window.matchMedia && matchMedia('(pointer: coarse)').matches && !matchMedia('(any-pointer: fine)').matches;
}

function loadRuffle(src) {
  if (window.RufflePlayer && window.RufflePlayer.newest) return Promise.resolve();
  if (!game.loading) {
    game.loading = new Promise((resolve, reject) => {
      const s = document.createElement('script');
      s.src = src;
      s.async = true;
      s.onload = () => resolve();
      s.onerror = () => { game.loading = null; reject(new Error('ruffle')); };
      document.head.appendChild(s);
    });
  }
  return game.loading;
}

async function startGame(host, cfg) {
  game.config = cfg;
  watchRufflePanics();
  host.classList.add('is-loading');
  try {
    await loadRuffle(cfg.ruffle);
  } catch (e) {
    host.classList.remove('is-loading');
    host.innerHTML = '<p class="game-error">The game could not be loaded. Check your connection and try again.</p>';
    return;
  }

  // Signed in on the website → the game skips its own login screen.
  let token = '';
  let key = '';   // a protected build's libraries open with it
  if (cfg.tokenUrl) {
    try {
      const meta = document.querySelector('meta[name="csrf-token"]');
      const r = await fetch(cfg.tokenUrl, {
        method: 'POST',
        credentials: 'same-origin',
        headers: { Accept: 'application/json', 'X-CSRF-TOKEN': meta ? meta.content : '' },
      });
      if (r.status === 426) {   // an app below the minimum version (ShellUpdate)
        host.classList.remove('is-loading');
        host.innerHTML = '<p class="game-error">This app is too old to play. <a href="/download">Update it</a>: your account and ninjas stay as they are.</p>';
        return;
      }
      if (r.ok) {
        const got = await r.json();
        token = got.token || '';
        key = got.key || '';
      }
    } catch (e) { /* the game falls back to its login screen */ }
  }
  // The pass for the game's files lasts a day: renewed every hour while the game is open.
  if (cfg.passUrl && !game.passTimer) {
    let last = Date.now();
    const renew = () => {
      if (Date.now() - last < 3600e3) return;
      last = Date.now();
      const meta = document.querySelector('meta[name="csrf-token"]');
      fetch(cfg.passUrl, { method: 'POST', credentials: 'same-origin', headers: { 'X-CSRF-TOKEN': meta ? meta.content : '' } }).catch(() => {});
    };
    game.passTimer = setInterval(renew, 600e3);
    document.addEventListener('visibilitychange', () => { if (!document.hidden) renew(); });
  }
  watchUpdates(host, cfg);
  // A protected build cannot start without its key: say so instead of a loading bar that never moves.
  if (cfg.sealed && !key) {
    host.classList.remove('is-loading');
    host.innerHTML = '<p class="game-error">The game could not be started. Refresh the page and try again.</p>';
    return;
  }

  window.RufflePlayer.config = Object.assign({}, window.RufflePlayer.config, {
    publicPath: new URL(cfg.ruffle.replace(/[^/]*$/, ''), location.href).href,
    polyfills: false,
  });
  const player = window.RufflePlayer.newest().createPlayer();
  player.className = 'game-player';
  host.innerHTML = '';
  host.appendChild(player);
  game.player = player;
  // Our own loading screen stays until the game has data to show.
  const loaded = () => host.classList.remove('is-loading');
  player.addEventListener('loadeddata', loaded, { once: true });
  player.addEventListener('loadedmetadata', () => setTimeout(loaded, 4000), { once: true });

  // A computer that ran the village below 18 FPS twice and kept no renderer of its own starts in
  // Performance mode (WebGL, medium), as the advice bar offered; the game bar still changes it.
  let rKey = store.get('gj-renderer') || defaultRenderer();
  game.rendererChosen = !!store.get('gj-renderer');
  const autoPerf = !game.rendererChosen && rKey === 'wgpu' && Number(store.get('gj-perf-low') || 0) >= 2;
  if (autoPerf) rKey = 'webgl';
  game.rendererKey = rKey;
  // phones and tablets start on medium quality (smoother); the bar changes it
  const quality = store.get('gj-quality') || (touchOnly() || autoPerf ? 'medium' : 'high');
  game.quality = quality;
  const renderer = RENDERERS[rKey] || 'wgpu-webgl';
  const api = player.ruffle ? player.ruffle() : player;

  api.load({
    url: cfg.swf,
    base: cfg.base,
    // lang=en: without it the client starts in its Chinese test mode.
    parameters: Object.assign({ lang: 'en', client_version: cfg.build || '3.3.00810' }, token ? { gj_token: token } : {}, key ? { gj_key: key } : {}),
    // Chat / PvP sockets go through this site's WebSocket tunnel.
    socketProxy: (cfg.socketProxy || []).map((p) => ({
      host: p.host,
      port: p.port,
      proxyUrl: (location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host + p.path,
    })),
    autoplay: 'on',
    unmuteOverlay: 'hidden',
    letterbox: 'on',
    backgroundColor: '#0b0612',
    quality,
    preferredRenderer: renderer,
    allowScriptAccess: true,
    allowNetworking: 'all',
    openUrlMode: 'allow',
    warnOnUnsupportedContent: false,
    showSwfDownload: false,
    contextMenu: 'rightClickOnly',
    splashScreen: false,
    logLevel: cfg.debug ? 'warn' : 'error',
    maxExecutionDuration: 30,
  });
}

// A new client build while the game is open: the live build (/play/version) is not the one this page
// runs, so a bar over the game asks for a refresh. The game keeps running: a battle can end first.
function watchUpdates(host, cfg) {
  if (game.updateTimer || !cfg.swf) return;
  const check = async () => {
    try {
      const r = await fetch('/play/version', { credentials: 'same-origin', cache: 'no-store', headers: { Accept: 'application/json' } });
      if (!r.ok) return;
      const live = (await r.json()).swf;
      if (live && game.config && live !== game.config.swf) showUpdateBar(host);
    } catch (e) { /* offline for a moment: the next check tells */ }
  };
  setTimeout(check, 15e3);
  game.updateTimer = setInterval(check, 300e3);
  document.addEventListener('visibilitychange', () => { if (!document.hidden) check(); });
}

function showUpdateBar(host) {
  if (document.querySelector('.game-update')) return;
  const bar = document.createElement('div');
  bar.className = 'game-update';
  bar.setAttribute('role', 'status');
  bar.innerHTML = '<span>A new game update is ready. Refresh the page to play the newest version.</span>'
    + '<button type="button" class="game-update-go">Refresh</button>';
  bar.querySelector('button').addEventListener('click', () => location.reload());
  (host.parentNode || document.body).insertBefore(bar, host);
}

/* The game reports its frame rate every 30 s (Panel.gjPerf: fps, longest frame in ms, scene). Two
   slow village reports in a row on WGPU, without a renderer the player chose, bring a bar that offers
   Performance mode; the numbers also go to the server for the admin's client performance list. */
const perf = { low: 0, shown: false, sent: 0, rows: [] };

function gpuName() {
  if (perf.gpu !== undefined) return perf.gpu;
  perf.gpu = '';
  try {
    const gl = document.createElement('canvas').getContext('webgl');
    const ext = gl && gl.getExtension('WEBGL_debug_renderer_info');
    perf.gpu = ext ? String(gl.getParameter(ext.UNMASKED_RENDERER_WEBGL)).slice(0, 120) : '';
  } catch (e) { /* no WebGL: nothing to name */ }
  return perf.gpu;
}

window.gjPerf = function (fps, worst, scene) {
  fps = Number(fps) || 0;
  perf.rows.push({ fps, worst: Number(worst) || 0, scene: String(scene || 'other') });
  if (scene === 'village') {
    if (fps > 0 && fps < 18) perf.low++; else if (fps >= 22) perf.low = 0;
    if (perf.low >= 2 && !perf.shown && !game.rendererChosen && game.rendererKey === 'wgpu') {
      perf.shown = true;
      store.set('gj-perf-low', String(Number(store.get('gj-perf-low') || 0) + 1));
      if (!store.get('gj-perf-dismissed')) showPerfBar(document.getElementById('gj-game'));
    }
  }
  // every 5 minutes, what was measured since the last report
  const cfg = game.config;
  if (cfg && cfg.perfUrl && perf.rows.length >= 10) {
    const rows = perf.rows.splice(0);
    const token = document.querySelector('meta[name="csrf-token"]');
    fetch(cfg.perfUrl, {
      method: 'POST',
      credentials: 'same-origin',
      headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': token ? token.content : '' },
      body: JSON.stringify({ rows, renderer: game.rendererKey, quality: game.quality, gpu: gpuName(), touch: touchOnly() }),
    }).catch(() => { /* a lost report is fine */ });
  }
};

function showPerfBar(host) {
  if (!host || document.querySelector('.game-perf')) return;
  const bar = document.createElement('div');
  bar.className = 'game-update game-perf';
  bar.setAttribute('role', 'status');
  bar.innerHTML = '<span>The game runs slowly on this computer. Performance mode (WebGL, medium quality) usually makes it smooth.</span>'
    + '<button type="button" class="game-update-go" data-perf="on">Turn it on</button>'
    + '<button type="button" class="game-update-go" data-perf="off">No thanks</button>';
  bar.addEventListener('click', (e) => {
    const b = e.target.closest && e.target.closest('[data-perf]');
    if (!b) return;
    if (b.dataset.perf === 'on') {
      store.set('gj-renderer', 'webgl');
      store.set('gj-quality', 'medium');
      location.reload();
    } else {
      store.set('gj-perf-dismissed', String(Date.now()));
      bar.remove();
    }
  });
  (host.parentNode || document.body).insertBefore(bar, host);
}

function stopGame(host) {
  if (game.player) { game.player.remove(); game.player = null; }
  host.innerHTML = '';
}

function parkGame(host) {
  if (!host.hasAttribute('data-parked') && game.player) {
    // Keep the exact size, so the game does not re-layout while it is hidden.
    host.style.setProperty('--gw', host.offsetWidth + 'px');
    host.style.setProperty('--gh', host.offsetHeight + 'px');
  }
  host.setAttribute('data-parked', '');
}

function syncGame(scope) {
  const host = document.getElementById('gj-game');
  if (!host) return;
  const slot = scope.querySelector('[data-game-slot]');
  if (!slot) { parkGame(host); return; }


  let cfg = null;
  try { cfg = slot.dataset.gameConfig ? JSON.parse(slot.dataset.gameConfig) : null; } catch (e) { cfg = null; }
  if (!cfg) { parkGame(host); return; }

  host.removeAttribute('data-parked');
  if (!game.player) {
    startGame(host, cfg);
    if (touchOnly() && installedApp()) pagewideGame();   // the home-screen app on a phone: game only
  }
  // Show the game with its settings bar at the bottom of the window and as much of the menu
  // above it as fits (the banner scrolls away), like the page was made around the game.
  requestAnimationFrame(() => {
    const bar = scope.querySelector('.game-bar');
    const top = host.getBoundingClientRect().top + scrollY;
    const bottom = (bar ? bar.getBoundingClientRect().bottom : host.getBoundingClientRect().bottom) + scrollY + 8;
    const y = Math.min(top, Math.max(0, bottom - innerHeight));
    scrollTo({ top: y, behavior: game.player ? 'smooth' : 'auto' });
  });
}

function gameBar(scope) {
  const bar = scope.querySelector('.game-bar');
  if (!bar) return;
  ['quality', 'renderer'].forEach((g) => {
    const saved = store.get('gj-' + g) || (g === 'quality' ? (touchOnly() ? 'medium' : null) : defaultRenderer());
    if (saved && bar.querySelector('[data-' + g + '="' + saved + '"]')) {
      bar.querySelectorAll('[data-' + g + ']').forEach((b) => b.classList.toggle('is-on', b.dataset[g] === saved));
    }
  });
}

/* Full screen game. The game area itself goes full screen (not Ruffle's element), so the
   page's layout rules keep the game's shape; phones also turn to landscape. Where the browser
   has no Fullscreen API (iPhone Safari) the page covers the screen with the game instead, with
   its own close button; an installed app (PWA) on a phone starts that way. */
function exitPagewideGame() {
  root.classList.remove('gj-fullgame');
}

function pagewideGame() {
  root.classList.add('gj-fullgame');
  let x = document.querySelector('.gj-full-exit');
  if (!x) {
    x = document.createElement('button');
    x.type = 'button';
    x.className = 'gj-full-exit';
    x.setAttribute('aria-label', 'Exit full screen');
    x.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18" stroke="currentColor" stroke-width="2.6" stroke-linecap="round"/></svg>';
    x.addEventListener('click', exitPagewideGame);
    document.body.appendChild(x);
  }
}

function gameFullscreen(host) {
  const lock = () => { try { screen.orientation.lock('landscape').catch(() => {}); } catch (e) { /* not supported */ } };
  if (document.fullscreenEnabled && host.requestFullscreen) {
    host.requestFullscreen({ navigationUI: 'hide' }).then(lock, pagewideGame);
  } else if (host.webkitRequestFullscreen && document.webkitFullscreenEnabled) {
    host.webkitRequestFullscreen();
  } else {
    pagewideGame();
  }
}

function installedApp() {
  return window.matchMedia && matchMedia('(display-mode: fullscreen), (display-mode: standalone)').matches;
}

function gameControls() {
  document.addEventListener('click', (e) => {
    const chip = e.target.closest && e.target.closest('.game-bar .chip');
    if (!chip) return;
    const host = document.getElementById('gj-game');
    const bar = chip.closest('.game-bar');
    for (const g of ['quality', 'renderer']) {
      if (chip.dataset[g]) {
        bar.querySelectorAll('[data-' + g + ']').forEach((b) => b.classList.toggle('is-on', b === chip));
        store.set('gj-' + g, chip.dataset[g]);
        const note = document.querySelector('[data-game-note]');
        if (note && game.player) note.hidden = false;
        return;
      }
    }
    if (!host) return;
    if (chip.dataset.gameAction === 'restart' && game.config) {
      stopGame(host);
      const note = document.querySelector('[data-game-note]');
      if (note) note.hidden = true;
      startGame(host, game.config);
    } else if (chip.dataset.gameAction === 'fullscreen' && game.player) {
      gameFullscreen(host);
    }
  });
}

/* ==========================================================================
   Small page helpers
   ========================================================================== */
function serverClock() {
  const els = [...document.querySelectorAll('[data-server-time]')];   // game time (SGT) and UTC
  if (!els.length) return;
  const tick = () => {
    for (const el of els) {
      const d = new Date(Date.now() + parseInt(el.dataset.tzOffset || '0', 10) * 1000);
      const label = el.dataset.tzLabel || '';
      el.textContent = pad(d.getUTCHours()) + ':' + pad(d.getUTCMinutes()) + ':' + pad(d.getUTCSeconds()) + (label ? ' ' + label : '');
    }
  };
  tick();
  setInterval(tick, 1000);
}

function countdowns(scope) {
  const els = scope.querySelectorAll('[data-countdown]');
  if (!els.length) return;
  const render = () => {
    const now = Math.floor(Date.now() / 1000);
    els.forEach((el) => {
      const left = Math.max(0, parseInt(el.dataset.countdown, 10) - now);
      const b = el.querySelectorAll('b');
      if (b.length !== 4) return;
      b[0].textContent = Math.floor(left / 86400);
      b[1].textContent = pad(Math.floor((left % 86400) / 3600));
      b[2].textContent = pad(Math.floor((left % 3600) / 60));
      b[3].textContent = pad(left % 60);
    });
  };
  render();
  pageInterval(render, 1000);
}

/** "5d 3h" / "3h 20m" / "20m" until data-left (unix seconds), data-done once it is there (Event Calendar). */
function timeLeft(scope) {
  const els = scope.querySelectorAll('[data-left]');
  if (!els.length) return;
  const render = () => {
    const now = Math.floor(Date.now() / 1000);
    els.forEach((el) => {
      const s = parseInt(el.dataset.left, 10) - now;
      if (s <= 0) { el.textContent = el.dataset.done || ''; return; }
      const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60);
      el.textContent = d ? `${d}d ${h}h` : h ? `${h}h ${m}m` : `${Math.max(1, m)}m`;
    });
  };
  render();
  pageInterval(render, 30000);
}

function themeToggle() {
  const btn = document.querySelector('[data-theme-toggle]');
  if (!btn) return;
  const label = btn.querySelector('[data-theme-label]');
  const sync = () => { if (label) label.textContent = root.dataset.theme === 'light' ? 'Light' : 'Dark'; };
  sync();
  btn.addEventListener('click', () => {
    root.dataset.theme = root.dataset.theme === 'light' ? 'dark' : 'light';
    store.set('gj-theme', root.dataset.theme);
    sync();
  });
}

/** Menu dropdowns (Leaderboard, Clan): tap or click opens, outside click / Escape / navigation closes. */
function menuDrops() {
  const closeAll = (except) => document.querySelectorAll('.menu [data-drop].open').forEach((d) => {
    if (d === except) return;
    d.classList.remove('open');
    d.querySelector('.drop-btn')?.setAttribute('aria-expanded', 'false');
  });
  document.addEventListener('click', (e) => {
    // v2 phone menu: the menu button opens the drawer; a choice in it closes it
    const tog = e.target.closest('[data-menu-toggle]');
    if (tog) {
      const open = document.documentElement.classList.toggle('menu-open');
      tog.setAttribute('aria-expanded', open ? 'true' : 'false');
      return;
    }
    if (e.target.closest('.menu a, .menu form button')) {
      document.documentElement.classList.remove('menu-open');
      document.querySelector('[data-menu-toggle]')?.setAttribute('aria-expanded', 'false');
    }
    const btn = e.target.closest('.menu [data-drop] > .drop-btn');
    if (btn) {
      const drop = btn.parentElement;
      closeAll(drop);
      const open = drop.classList.toggle('open');
      btn.setAttribute('aria-expanded', open ? 'true' : 'false');
      return;
    }
    closeAll();   // outside click, or a choice was made (the page changes)
  });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeAll(); });
}

/** Clicks handled once for the whole site (they keep working after content swaps). */
function delegatedHelpers() {
  document.addEventListener('click', async (e) => {
    const pw = e.target.closest && e.target.closest('[data-toggle-pw]');
    if (pw) {
      const input = document.getElementById(pw.dataset.togglePw);
      if (input) {
        const show = input.type === 'password';
        input.type = show ? 'text' : 'password';
        pw.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
      }
      return;
    }
    const copy = e.target.closest && e.target.closest('[data-copy]');
    if (copy) {
      const label = copy.textContent;
      try {
        await navigator.clipboard.writeText(copy.dataset.copy);
        copy.textContent = 'Copied!';
      } catch (err) {
        copy.textContent = 'Select and copy it by hand';
      }
      setTimeout(() => { copy.textContent = label; }, 2200);
    }
  });

  // Select menus that apply as soon as they change (season / character pickers).
  document.addEventListener('change', (e) => {
    const sel = e.target;
    if (sel.tagName !== 'SELECT') return;
    const form = sel.closest('form[data-autosubmit]');
    if (form) { form.requestSubmit ? form.requestSubmit() : form.submit(); return; }
  });

  // Checkout: the coin list shows while Crypto is picked.
  document.addEventListener('change', (e) => {
    if (e.target.name === 'pay' && e.target.closest('form[data-checkout]')) syncCheckout(e.target.closest('form'));
    const pick = e.target.closest('[data-pkg-pick]');
    if (pick) syncPackagePick(pick);
  });
}

/**
 * The free package picker: the ninja select shows for mail delivery, and a package the chosen
 * ninja has (mail) or every ninja has (claimed in the game) cannot be picked.
 */
function syncPackagePick(box) {
  const way = box.querySelector('input[name="monthly_delivery"]:checked');
  const mail = !!way && way.value === 'mail';
  const to = box.querySelector('[data-pkg-to]');
  if (to) to.hidden = !mail && !to.hasAttribute('data-always');
  const select = box.querySelector('select[name="character_id"]');
  const option = select && select.options[select.selectedIndex];
  const owned = (mail ? (option && option.dataset.owned) || '' : box.dataset.ownedAll || '').split(',');
  box.querySelectorAll('.pkg').forEach((card) => {
    const off = owned.indexOf(card.dataset.pkg) !== -1;
    card.classList.toggle('is-off', off);
    card.querySelector('input').disabled = off;
    const note = card.querySelector('.pkg-owned');
    if (note) note.hidden = !off;
  });
  const picked = box.querySelector('input[name="monthly_package"]:checked');
  if (!picked || picked.disabled) {
    const first = box.querySelector('input[name="monthly_package"]:not(:disabled)');
    if (first) first.checked = true;
  }
}

function syncCheckout(form) {
  const picked = form.querySelector('input[name="pay"]:checked');
  const scope = form.closest('section') || form;
  scope.querySelectorAll('[data-method-panel]').forEach((p) => { p.hidden = !picked || p.dataset.methodPanel !== picked.value; });
  scope.querySelectorAll('[data-not-for]').forEach((el) => { el.hidden = !!picked && el.dataset.notFor === picked.value; });
}

/** Checkout coin list: popular coins first, the rest on "Show all" or a search. */
function coinPicker(scope) {
  scope.querySelectorAll('[data-coin-pick]').forEach((box) => {
    const grid = box.querySelector('[data-coin-grid]');
    const search = box.querySelector('[data-coin-search]');
    const more = box.querySelector('[data-coin-more]');
    const filter = () => {
      const q = search ? search.value.trim().toLowerCase() : '';
      grid.classList.toggle('show-all', q !== '' || grid.dataset.all === '1');
      grid.querySelectorAll('[data-coin]').forEach((c) => { c.hidden = q !== '' && !c.dataset.coin.includes(q); });
      if (more) more.hidden = q !== '' || grid.dataset.all === '1';
    };
    if (search) search.addEventListener('input', filter);
    if (more) more.addEventListener('click', () => { grid.dataset.all = '1'; filter(); });
  });
}

/** Crypto payment screen: price lock countdown, and the order page reloads when its status changes. */
function payWatch(scope) {
  const timer = scope.querySelector('[data-expires]');
  if (timer) {
    const end = parseInt(timer.dataset.expires, 10);
    const out = timer.querySelector('b');
    const tick = () => {
      const left = Math.max(0, end - Math.floor(Date.now() / 1000));
      out.textContent = `${Math.floor(left / 60)}:${pad(left % 60)}`;
      timer.classList.toggle('is-low', left < 120);
      if (left === 0) scope.querySelectorAll('[data-when-expired]').forEach((el) => { el.hidden = false; });
    };
    tick();
    pageInterval(tick, 1000);
  }

  const watch = scope.querySelector('[data-pay-watch]');
  if (!watch) return;
  let busy = false;
  pageInterval(async () => {
    if (busy || document.visibilityState !== 'visible') return;
    busy = true;
    try {
      const res = await fetch(watch.dataset.payWatch, { headers: { Accept: 'application/json' }, credentials: 'same-origin' });
      const data = res.ok ? await res.json() : null;
      if (data && data.status && data.status !== watch.dataset.status) navigate(location.href, { push: false });
    } catch (err) {
      // offline for a moment: the next tick asks again
    }
    busy = false;
  }, 8000);
}

/* Android download page: highlight the 64-bit or 32-bit APK when the browser
   reports the CPU bitness (Chrome on Android exposes it through Client Hints). */
/** Pages that wait for something (order status) check again by themselves. */
function autoRefresh(scope) {
  const el = scope.querySelector('[data-refresh]');
  if (!el) return;
  const secs = Math.max(10, parseInt(el.dataset.refresh, 10) || 20);
  const again = () => {
    if (document.visibilityState === 'visible') navigate(location.href, { push: false });
    else pageTimeout(again, secs * 1000);
  };
  pageTimeout(again, secs * 1000);
}

/* ---------- colour-changing extensions ----------
   The <meta name="darkreader-lock"> tag already asks Dark Reader to stay off.
   This removes styles such extensions inject anyway, so the site keeps its theme. */
function guardTheme() {
  const isForeign = (n) => n.nodeType === 1 && (
    (n.classList && [...n.classList].some((c) => c.startsWith('darkreader'))) ||
    (n.id && /^(dark-?reader|nighteye|darkmode|midnight-lizard)/i.test(n.id))
  );
  const clean = () => {
    document.querySelectorAll('style.darkreader, link.darkreader, [class*="darkreader--"], #dark-reader-style').forEach((n) => n.remove());
    for (const attr of [...root.attributes]) {
      if (attr.name.startsWith('data-darkreader')) root.removeAttribute(attr.name);
    }
  };
  clean();
  const observer = new MutationObserver((list) => {
    let dirty = false;
    for (const m of list) {
      if (m.type === 'attributes') dirty = dirty || m.attributeName.startsWith('data-darkreader');
      else m.addedNodes.forEach((n) => { if (isForeign(n)) dirty = true; });
    }
    if (dirty) clean();
  });
  // Extensions inject into <head> or directly under <html>, and tag <html>.
  observer.observe(root, { childList: true, attributes: true });
  if (document.head) observer.observe(document.head, { childList: true });
}

/* ---------- device mark ----------
   A hash of what this browser draws and reports (canvas, WebGL, audio, screen...) plus a random
   token kept in this browser, stored in the "gj_dev" cookie. The server compares accounts with
   it to spot a reseller's side accounts. */
async function deviceMark() {
  try {
    if (/(?:^|;\s*)gj_dev=[a-f0-9]{64}/.test(document.cookie) || !window.crypto || !crypto.subtle) return;
    let token = store.get('gj-dev-token');
    if (!token) {
      token = [...crypto.getRandomValues(new Uint8Array(16))].map((b) => b.toString(16).padStart(2, '0')).join('');
      store.set('gj-dev-token', token);
    }
    const parts = [token, navigator.userAgent, navigator.language, (navigator.languages || []).join(','),
      `${screen.width}x${screen.height}x${screen.colorDepth}`, Intl.DateTimeFormat().resolvedOptions().timeZone,
      navigator.hardwareConcurrency || 0, navigator.platform || ''];
    const canvas = document.createElement('canvas');
    canvas.width = 240; canvas.height = 60;
    const g = canvas.getContext('2d');
    if (g) {
      g.textBaseline = 'top'; g.font = '16px Arial';
      g.fillStyle = '#f60'; g.fillRect(100, 1, 62, 20);
      g.fillStyle = '#069'; g.fillText('Genjutsu ✓ 忍', 2, 15);
      g.fillStyle = 'rgba(102,204,0,.7)'; g.fillText('Genjutsu ✓ 忍', 4, 17);
      parts.push(canvas.toDataURL());
    }
    try {
      const gl = document.createElement('canvas').getContext('webgl');
      const info = gl && gl.getExtension('WEBGL_debug_renderer_info');
      if (info) parts.push(gl.getParameter(info.UNMASKED_VENDOR_WEBGL), gl.getParameter(info.UNMASKED_RENDERER_WEBGL));
    } catch (err) { /* no WebGL */ }
    try {
      const Ctx = window.OfflineAudioContext || window.webkitOfflineAudioContext;
      const ac = new Ctx(1, 5000, 44100);
      const osc = ac.createOscillator();
      const comp = ac.createDynamicsCompressor();
      osc.type = 'triangle'; osc.frequency.value = 10000;
      osc.connect(comp); comp.connect(ac.destination); osc.start(0);
      const data = (await ac.startRendering()).getChannelData(0);
      let sum = 0;
      for (let i = 4500; i < 5000; i++) sum += Math.abs(data[i]);
      parts.push(sum.toFixed(6));
    } catch (err) { /* no audio */ }
    const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(parts.join('|')));
    const hex = [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, '0')).join('');
    document.cookie = `gj_dev=${hex}; path=/; max-age=31536000; SameSite=Lax${location.protocol === 'https:' ? '; Secure' : ''}`;
  } catch (err) {
    // no mark: the IP address still counts
  }
}

/** Reseller request chat: new lines every few seconds, and sending without a page reload. */
function resellerChat(scope) {
  const box = scope.querySelector('[data-chat]');
  if (!box) return;
  const log = box.querySelector('[data-chat-log]');
  const form = box.querySelector('[data-chat-send]');
  const warn = box.querySelector('[data-chat-warn]');
  const down = () => { log.scrollTop = log.scrollHeight; };
  down();
  let busy = false;
  const pull = async () => {
    if (busy) return;
    busy = true;
    try {
      const res = await fetch(`${box.dataset.chat}?after=${log.dataset.last || 0}`, { headers: { Accept: 'application/json' }, credentials: 'same-origin' });
      const data = res.ok ? await res.json() : null;
      if (data && data.html && data.html.trim()) {
        log.insertAdjacentHTML('beforeend', data.html);
        log.dataset.last = data.last;
        down();
      }
      if (data && data.status && data.status !== box.dataset.chatStatus) navigate(location.href, { push: false });
    } catch (err) {
      // offline for a moment: the next tick asks again
    }
    busy = false;
  };
  pageInterval(() => { if (document.visibilityState === 'visible') pull(); }, 5000);
  if (form) {
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      const input = form.querySelector('input[name="body"]');
      if (!input.value.trim()) return;
      const button = form.querySelector('button');
      button.disabled = true;
      try {
        const res = await fetch(form.action, { method: 'POST', headers: { Accept: 'application/json' }, body: new FormData(form), credentials: 'same-origin' });
        const data = await res.json().catch(() => ({}));
        if (res.ok && data.ok) {
          input.value = '';
          warn.hidden = true;
          await pull();
        } else {
          warn.textContent = data.error || data.message || 'The message could not be sent.';
          warn.hidden = false;
        }
      } catch (err) {
        warn.textContent = 'The message could not be sent. Check your connection.';
        warn.hidden = false;
      }
      button.disabled = false;
    });
  }
}

/** Reseller Panel: the price of a stock order while it is filled in. */
/* Reseller Panel: the gift card cart (+/- per package, the total with the reseller's discount) */
function stockCalc(scope) {
  const form = scope.querySelector('[data-rs-cart]');
  if (form) {
    const off = parseInt(form.dataset.off || '0', 10);
    const room = parseInt(form.dataset.room || '0', 10);
    const cur = form.dataset.currency || '';
    const out = form.querySelector('[data-rs-sum]');
    const inputs = Array.prototype.slice.call(form.querySelectorAll('input[data-cents]'));
    const money = (c) => (c / 100).toFixed(2) + ' ' + cur;
    const calc = () => {
      let count = 0;
      let list = 0;
      inputs.forEach((i) => {
        const q = Math.max(0, parseInt(i.value, 10) || 0);
        count += q;
        list += q * parseInt(i.dataset.cents || '0', 10);
        i.closest('.rs-pack').classList.toggle('is-on', q > 0);
      });
      const pay = Math.round(list * (100 - off) / 100);
      if (count < 1) {
        out.textContent = 'Your cart is empty.';
      } else {
        out.innerHTML = '';
        const line = document.createElement('span');
        line.textContent = count + (count === 1 ? ' card · ' : ' cards · ') + money(list) + (off > 0 ? ' · ' + off + '% off' : '');
        const total = document.createElement('b');
        total.textContent = 'You pay ' + money(pay);
        out.appendChild(line);
        out.appendChild(total);
        if (count > room) {
          const warn = document.createElement('em');
          warn.textContent = 'You can hold ' + room + ' more unsold cards right now.';
          out.appendChild(warn);
        }
      }
    };
    form.addEventListener('click', (e) => {
      const b = e.target.closest('[data-step]');
      if (!b) return;
      const i = b.parentNode.querySelector('input');
      i.value = Math.max(0, Math.min(room, (parseInt(i.value, 10) || 0) + parseInt(b.dataset.step, 10)));
      calc();
    });
    form.addEventListener('input', calc);
    calc();
  }
  // a card's code: shown on request (each reveal is logged), then copied with one tap
  scope.querySelectorAll('[data-rs-code]').forEach((box) => {
    const show = box.querySelector('[data-rs-show]');
    const copy = box.querySelector('[data-rs-copy]');
    const code = box.querySelector('code');
    show.addEventListener('click', () => {
      show.disabled = true;
      fetch(box.dataset.rsCode, { headers: { Accept: 'application/json' }, credentials: 'same-origin' })
        .then((r) => (r.ok ? r.json() : Promise.reject(r)))
        .then((d) => { code.textContent = d.code; show.hidden = true; copy.hidden = false; })
        .catch(() => { show.disabled = false; show.textContent = 'Try again'; });
    });
    copy.addEventListener('click', () => {
      const done = () => { copy.textContent = 'Copied'; setTimeout(() => { copy.textContent = 'Copy'; }, 1500); };
      if (navigator.clipboard) navigator.clipboard.writeText(code.textContent).then(done, () => {});
      else {
        const r = document.createRange(); r.selectNodeContents(code);
        const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
        try { document.execCommand('copy'); done(); } catch (e) { /* the code stays selected */ }
      }
    });
  });
}

/* ---------- everything that depends on the page content ---------- */
function initPage(scope) {
  countdowns(scope);
  timeLeft(scope);
  autoRefresh(scope);
  scope.querySelectorAll('form[data-autosubmit]').forEach((f) => f.classList.add('js-auto'));
  scope.querySelectorAll('form[data-checkout]').forEach(syncCheckout);
  scope.querySelectorAll('[data-pkg-pick]').forEach(syncPackagePick);
  coinPicker(scope);
  payWatch(scope);
  resellerChat(scope);
  stockCalc(scope);
  gameBar(scope);
  syncGame(scope);
}

guardTheme();
document.addEventListener('DOMContentLoaded', () => {
  deviceMark();
  // The admin panel shows the site's top and menu; its own pages are not swapped in place.
  if (document.body.classList.contains('fi-body')) {
    serverClock();
    menuDrops();
    return;
  }
  finishLoader();
  serverClock();
  themeToggle();
  menuDrops();
  delegatedHelpers();
  gameControls();
  navigation();
  window.GenjutsuNavigate = (url) => navigate(url);   // game bridge: Store, clans... without stopping the game
  initPage(document.getElementById('main') || document.body);
  window.addEventListener('pageshow', (e) => { if (e.persisted) root.classList.remove('gj-loading'); });
  // installable app (PWA); only on https (or this machine while developing)
  if ('serviceWorker' in navigator && (location.protocol === 'https:' || /^(127\.0\.0\.1|localhost)$/.test(location.hostname))) {
    navigator.serviceWorker.register('/sw.js', { scope: '/' }).catch(() => {});
  }
});
