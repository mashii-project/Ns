/*
 * Genjutsu game bridge: the page functions the 3.3 client calls through
 * ExternalInterface (Main.callJS passes its arguments as ONE array) and the
 * postMessage actions of some panels. Used by the site layout and /play/full.
 *
 *   <script src="/js/game-bridge.js" data-friends=".." data-requests=".." data-store=".."
 *           data-store-buy=".." data-clans=".." data-invite=".." data-register=".." data-discord=".."></script>
 */
(() => {
  if (window.GenjutsuBridge) return;
  const cfg = Object.assign({}, document.currentScript ? document.currentScript.dataset : {});
  const csrf = () => (document.querySelector('meta[name="csrf-token"]') || {}).content || '';
  const args = (a) => (a.length === 1 && Array.isArray(a[0]) ? a[0] : Array.from(a));
  // Inside the website (site.js) the page changes in place and the game keeps running in the
  // background; on the full-window game page (/play/full) a new tab opens.
  const open = (url) => {
    if (!url) return;
    const outside = new URL(url, location.href).origin !== location.origin;   // the Discord invite, say
    if (!outside && typeof window.GenjutsuNavigate === 'function') window.GenjutsuNavigate(url);
    else window.open(url, '_blank', 'noopener');
  };

  // --- friend picker (SNS.sendRequestNotify -> requestListShowDialog) ----------------------
  const css = `
  .gjb-back{position:fixed;inset:0;z-index:2147483000;background:rgba(6,3,12,.72);display:flex;align-items:center;justify-content:center;padding:16px}
  .gjb{width:min(420px,100%);max-height:min(560px,100%);display:flex;flex-direction:column;background:#160c26;color:#eadff9;border:1px solid #6b3fb3;border-radius:10px;box-shadow:0 18px 50px rgba(0,0,0,.6);font:14px/1.45 system-ui,-apple-system,"Segoe UI",sans-serif}
  .gjb h2{margin:0;padding:14px 16px 4px;font-size:17px;color:#fff}
  .gjb p{margin:0;padding:0 16px 10px;color:#c9b8e8}
  .gjb-list{overflow:auto;margin:0 16px;border:1px solid #3a2560;border-radius:8px;background:#0f0819;min-height:60px}
  .gjb-row{display:flex;align-items:center;gap:10px;padding:8px 10px;border-bottom:1px solid #24163d;cursor:pointer}
  .gjb-row:last-child{border-bottom:0}
  .gjb-row input{width:18px;height:18px;accent-color:#9b5cf6}
  .gjb-lv{margin-left:auto;color:#a48fcb;font-size:12px}
  .gjb-empty{padding:16px;color:#a48fcb;text-align:center}
  .gjb-bar{display:flex;gap:8px;align-items:center;padding:12px 16px 16px}
  .gjb-bar label{display:flex;align-items:center;gap:6px;color:#c9b8e8;font-size:13px;margin-right:auto;cursor:pointer}
  .gjb button{font:inherit;border-radius:7px;padding:8px 14px;border:1px solid #6b3fb3;background:#24163d;color:#eadff9;cursor:pointer}
  .gjb button.gjb-send{background:#7c3aed;border-color:#9b5cf6;color:#fff;font-weight:600}
  .gjb button:disabled{opacity:.5;cursor:default}
  .gjb button:focus-visible,.gjb-row:focus-within{outline:2px solid #c4a5ff;outline-offset:2px}
  .gjb-msg{padding:0 16px;min-height:20px;font-size:13px;color:#ffd27a}`;
  let styled = false;

  async function pickFriends(message, title, type, data) {
    if (!cfg.friends || !cfg.requests) return;
    if (!styled) { const s = document.createElement('style'); s.textContent = css; document.head.appendChild(s); styled = true; }
    const back = document.createElement('div');
    back.className = 'gjb-back';
    back.innerHTML = `<div class="gjb" role="dialog" aria-modal="true" aria-labelledby="gjb-t">
      <h2 id="gjb-t"></h2><p class="gjb-m"></p>
      <div class="gjb-list" role="group" aria-label="Friends"><div class="gjb-empty">Loading friends…</div></div>
      <div class="gjb-msg" role="status" aria-live="polite"></div>
      <div class="gjb-bar"><label><input type="checkbox" class="gjb-all"> All friends</label>
        <button type="button" class="gjb-cancel">Cancel</button><button type="button" class="gjb-send" disabled>Send</button></div></div>`;
    back.querySelector('#gjb-t').textContent = title || 'Ask your friends';
    back.querySelector('.gjb-m').textContent = message || '';
    document.body.appendChild(back);
    const list = back.querySelector('.gjb-list');
    const send = back.querySelector('.gjb-send');
    const all = back.querySelector('.gjb-all');
    const msg = back.querySelector('.gjb-msg');
    const close = () => { back.remove(); document.removeEventListener('keydown', onKey, true); };
    const onKey = (e) => { if (e.key === 'Escape') { e.stopPropagation(); close(); } };
    document.addEventListener('keydown', onKey, true);
    back.addEventListener('click', (e) => { if (e.target === back) close(); });
    back.querySelector('.gjb-cancel').addEventListener('click', close);
    const boxes = () => Array.from(list.querySelectorAll('input[type=checkbox]'));
    const refresh = () => { const n = boxes().filter((b) => b.checked).length; send.disabled = n === 0; send.textContent = n ? `Send (${n})` : 'Send'; };
    all.addEventListener('change', () => { boxes().forEach((b) => { b.checked = all.checked; }); refresh(); });

    try {
      const r = await fetch(cfg.friends, { credentials: 'same-origin', headers: { Accept: 'application/json' } });
      const friends = r.ok ? (await r.json()).friends : [];
      list.innerHTML = '';
      if (!friends.length) {
        list.innerHTML = '<div class="gjb-empty">No friends yet. Add friends on the website (Friends page) or in the game.</div>';
      }
      for (const f of friends) {
        const row = document.createElement('label');
        row.className = 'gjb-row';
        row.innerHTML = '<input type="checkbox"><span class="gjb-n"></span><span class="gjb-lv"></span>';
        row.querySelector('input').value = f.id;
        row.querySelector('.gjb-n').textContent = f.name;
        row.querySelector('.gjb-lv').textContent = 'Lv ' + f.level;
        row.querySelector('input').addEventListener('change', refresh);
        list.appendChild(row);
      }
      (boxes()[0] || back.querySelector('.gjb-cancel')).focus();
    } catch (e) {
      list.innerHTML = '<div class="gjb-empty">Could not load your friends. Try again.</div>';
    }

    send.addEventListener('click', async () => {
      const ids = boxes().filter((b) => b.checked).map((b) => Number(b.value));
      send.disabled = true;
      msg.textContent = 'Sending…';
      try {
        const r = await fetch(cfg.requests, {
          method: 'POST', credentials: 'same-origin',
          headers: { 'Content-Type': 'application/json', Accept: 'application/json', 'X-CSRF-TOKEN': csrf() },
          body: JSON.stringify({ type, data: data == null ? '' : String(data), friends: ids }),
        });
        const body = await r.json().catch(() => ({}));
        if (!r.ok) { msg.textContent = body.message || 'Could not send. Try again.'; send.disabled = false; return; }
        msg.textContent = body.sent ? `Sent to ${body.sent} friend${body.sent === 1 ? '' : 's'}!` : 'Already sent to these friends today.';
        setTimeout(close, 1200);
      } catch (e) {
        msg.textContent = 'Could not send. Try again.';
        send.disabled = false;
      }
    });
  }

  // --- ExternalInterface functions ---------------------------------------------------------
  const noop = () => undefined;
  const fns = {
    requestListShowDialog: (...a) => { const [m, t, type, data] = args(a); pickFriends(m, t, type, data); },
    PopupPurchase: () => open(cfg.store),
    // a package of the Store a game screen shows (Chunin Packages, the package sale): its checkout
    PopupPurchasePackage: (...a) => {
      const id = parseInt(args(a)[0], 10);
      open(id > 0 && cfg.storeBuy ? cfg.storeBuy.replace('/buy/0', '/buy/' + id) : cfg.store);
    },
    PopupPurchaseTrialEmblem: () => open(cfg.store),
    starterPackage: () => open(cfg.store),
    showInviteDialog: () => open(cfg.invite),
    PopupRegistration: () => open(cfg.register),
    // the Discord side button: linking and the daily reward in Settings
    OpenDiscord: () => open(cfg.discord),
    refreshNS: () => window.location.reload(),
  };
  for (const name of ['eventTracking', 'validateDomain', 'publishFeed', 'publishActivity', 'newPublishFeed', 'showFeed', 'showRankupFeed',
    'feedDailyTask', 'sendRequest', 'requestShowDialog', 'confirmRequest', 'deleteRequest', 'deleteRequestByRequestId', 'sizeChangeCallback',
    'openFanBox', 'closeFanBox', 'infoPlayTracking', 'checkWhatPermissions', 'requestPermission', 'loadingPageUpdate', 'connectSocketIoServer']) {
    fns[name] = noop;
  }
  for (const [name, fn] of Object.entries(fns)) {
    if (typeof window[name] !== 'function') window[name] = fn;
  }

  // --- postMessage actions (ClanPanel "Clan List", package popups "get tokens") ------------------
  const screens = { show_clans: cfg.clans, show_store: cfg.store };
  window.addEventListener('message', (e) => {
    if (e.source !== window || !e.data || typeof e.data !== 'object') return;
    if (Object.hasOwn(screens, e.data.action)) open(screens[e.data.action]);
  });

  window.GenjutsuBridge = { pickFriends };
})();
