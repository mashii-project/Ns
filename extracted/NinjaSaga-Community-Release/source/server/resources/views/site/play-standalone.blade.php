<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="csrf-token" content="{{ csrf_token() }}">
<meta name="robots" content="noindex">
<title>Genjutsu</title>
<style>
  :root { color-scheme: dark; }
  html, body { margin: 0; height: 100%; background: #0b0612; overflow: hidden; }
  #game { position: fixed; inset: 0; }
  #game ruffle-player, #game ruffle-object { width: 100%; height: 100%; display: block; }
  .msg { color: #cbb8f0; font: 14px/1.5 system-ui, sans-serif; text-align: center; padding-top: 40vh; }
  /* a new client build: the bar over the game (the game keeps running) */
  #gj-update { position: fixed; top: 0; left: 50%; transform: translateX(-50%); z-index: 10; display: flex; gap: 12px; align-items: center;
    padding: 8px 14px; border: 1px solid #8b5cf6; border-top: 0; border-radius: 0 0 8px 8px; background: rgba(28, 16, 48, .95);
    color: #e9e1ff; font: 14px/1.4 system-ui, sans-serif; }
  #gj-update button { padding: 5px 14px; border: 0; border-radius: 4px; background: #8b5cf6; color: #fff; font-weight: 700; cursor: pointer; }
</style>
</head>
<body>
<div id="game">@unless($client)<p class="msg">The game client is not built yet.</p>@endunless</div>
@if($client)
<script src="{{ $client['ruffle'] }}"></script>
<script src="/js/game-fonts.js?v={{ @filemtime(public_path('js/game-fonts.js')) }}"></script>
@include('site.partials.game-bridge')
<script>
(async () => {
  const cfg = @json($client);
  const fonts = window.GenjutsuFonts.ready();
  let token = '', key = '';
  try {
    const r = await fetch(cfg.tokenUrl, { method: 'POST', credentials: 'same-origin',
      headers: { Accept: 'application/json', 'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]').content } });
    if (r.status === 426) {   // an app below the minimum version (ShellUpdate)
      document.getElementById('game').innerHTML = '<p class="msg">This app is too old to play. <a href="/download">Update it</a>: your account and ninjas stay as they are.</p>';
      return;
    }
    if (r.ok) ({ token = '', key = '' } = await r.json());
  } catch (e) {}
  // The pass for the game's files lasts a day: renewed every hour while the game is open.
  if (cfg.passUrl) {
    let last = Date.now();
    const renew = () => {
      if (Date.now() - last < 3600e3) return;
      last = Date.now();
      fetch(cfg.passUrl, { method: 'POST', credentials: 'same-origin',
        headers: { 'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]').content } }).catch(() => {});
    };
    setInterval(renew, 600e3);
    document.addEventListener('visibilitychange', () => { if (!document.hidden) renew(); });
  }
  // A protected build cannot start without its key.
  if (cfg.sealed && !key) {
    document.getElementById('game').innerHTML = '<p class="msg">The game could not be started. Refresh the page and try again.</p>';
    return;
  }
  await fonts;
  const q = new URLSearchParams(location.search);
  // WGPU stops on WebGL with 256 vertex uniforms or fewer (many phones): those start on WebGL. A
  // renderer that still stops Ruffle while it sets up gets the page opened again on the next one
  // (site.js does the same).
  // phones and tablets start on WebGL and medium quality (site.js defaultRenderer says why)
  const touch = !!(window.matchMedia && matchMedia('(pointer: coarse)').matches && !matchMedia('(any-pointer: fine)').matches);
  let renderer = q.get('renderer') || (touch ? 'webgl' : undefined);
  if (!renderer) {
    try {
      const gl = document.createElement('canvas').getContext('webgl2');
      if (!gl || gl.getParameter(gl.MAX_VERTEX_UNIFORM_VECTORS) <= 256) renderer = 'webgl';
      const lose = gl && gl.getExtension('WEBGL_lose_context');
      if (lose) lose.loseContext();
    } catch (e) {}
  }
  const nextRenderer = { webgpu: 'wgpu-webgl', 'wgpu-webgl': 'webgl', webgl: 'canvas' };
  const consoleError = console.error;
  console.error = function () {
    try {
      const text = Array.prototype.map.call(arguments, String).join(' ');
      const next = nextRenderer[renderer || 'wgpu-webgl'];
      if (next && !window.gjRendererRetry && /panicked at/i.test(text) && /wgpu|webgl|webgpu|shader|GL_/i.test(text)) {
        window.gjRendererRetry = true;
        q.set('renderer', next);
        setTimeout(() => location.replace(location.pathname + '?' + q.toString()), 300);
      }
    } catch (e) {}
    return consoleError.apply(this, arguments);
  };
  window.RufflePlayer.config = { publicPath: new URL(cfg.ruffle.replace(/[^/]*$/, ''), location.href).href, polyfills: false };
  const player = window.RufflePlayer.newest().createPlayer();
  document.getElementById('game').appendChild(player);
  const params = { lang: 'en', client_version: cfg.build };
  if (token) params.gj_token = token;
  if (key) params.gj_key = key;   // a protected build's libraries open with it
  player.ruffle().load({
    url: cfg.swf, base: cfg.base, parameters: params, autoplay: 'on', unmuteOverlay: 'hidden',
    socketProxy: (cfg.socketProxy || []).map((p) => ({ host: p.host, port: p.port,
      proxyUrl: (location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host + p.path })),
    letterbox: 'on', backgroundColor: '#0b0612', quality: q.get('quality') || (touch ? 'medium' : 'high'), allowScriptAccess: true,
    preferredRenderer: renderer,
    // Device text (Arial, Verdana, Tahoma...) drawn with the browser's own fonts, as Flash did.
    deviceFontRenderer: q.get('fonts') === 'embedded' ? 'embedded' : 'canvas',
    allowNetworking: 'all', openUrlMode: 'allow', warnOnUnsupportedContent: false, showSwfDownload: false,
    contextMenu: 'rightClickOnly', splashScreen: false, maxExecutionDuration: 30,
    logLevel: cfg.debug && ['error', 'warn', 'info', 'debug', 'trace'].includes(q.get('log')) ? q.get('log') : 'error',
  });
  // A new client build while the game is open (/play/version is not what this page runs): a bar asks for a refresh.
  const checkUpdate = async () => {
    try {
      const r = await fetch('/play/version', { credentials: 'same-origin', cache: 'no-store', headers: { Accept: 'application/json' } });
      const live = r.ok ? (await r.json()).swf : null;
      if (!live || live === cfg.swf || document.getElementById('gj-update')) return;
      const bar = document.createElement('div');
      bar.id = 'gj-update';
      bar.setAttribute('role', 'status');
      bar.innerHTML = '<span>A new game update is ready. Refresh the page to play the newest version.</span><button type="button">Refresh</button>';
      bar.querySelector('button').addEventListener('click', () => location.reload());
      document.body.appendChild(bar);
    } catch (e) { /* offline for a moment: the next check tells */ }
  };
  setTimeout(checkUpdate, 15e3);
  setInterval(checkUpdate, 300e3);
  document.addEventListener('visibilitychange', () => { if (!document.hidden) checkUpdate(); });
})();
</script>
@endif
</body>
</html>
