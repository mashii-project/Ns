/* Genjutsu service worker (PWA): installable app, fast repeat visits, an offline page.
   - Pages: network first (always fresh; the offline page when there is no connection)
   - Site assets with a hash in their name, fonts and icons: cache first
   - Ruffle: stale-while-revalidate (its wasm files are hashed, ruffle.js is not)
   - Never cached: the game data and calls (AMF, sockets, game files, tokens), the admin
     panel, payments and anything that is not a GET. */
const VERSION = 'gj-v1';
const OFFLINE = '/offline.html';
const PRECACHE = [OFFLINE, '/img/app/icon-192.png', '/img/genjutsu-mark.svg'];

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(VERSION).then((c) => c.addAll(PRECACHE)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (e) => {
  e.waitUntil(caches.keys()
    .then((keys) => Promise.all(keys.filter((k) => k !== VERSION).map((k) => caches.delete(k))))
    .then(() => self.clients.claim()));
});

const NEVER = /^\/(amf|cdn|game|socket\.io|ws-proxy|internal|payments|admin|livewire|play\/(token|friends|requests)|api|logout|login|register)\b/;

async function cacheFirst(req) {
  const hit = await caches.match(req);
  if (hit) return hit;
  const res = await fetch(req);
  if (res.ok && res.type === 'basic') (await caches.open(VERSION)).put(req, res.clone());
  return res;
}

async function staleWhileRevalidate(req) {
  const cache = await caches.open(VERSION);
  const hit = await cache.match(req);
  const fresh = fetch(req).then((res) => { if (res.ok) cache.put(req, res.clone()); return res; }).catch(() => hit);
  return hit || fresh;
}

self.addEventListener('fetch', (e) => {
  const req = e.request;
  const url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== location.origin || NEVER.test(url.pathname)) return;

  if (req.mode === 'navigate') {
    e.respondWith(fetch(req).catch(() => caches.match(OFFLINE)));
    return;
  }
  if (url.pathname.startsWith('/ruffle/')) {
    e.respondWith(staleWhileRevalidate(req));
    return;
  }
  if (/^\/(assets|fonts|img)\//.test(url.pathname)) e.respondWith(cacheFirst(req));
});
