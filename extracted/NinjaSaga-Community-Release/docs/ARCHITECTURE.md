# Architecture

This document describes how the pieces of the server fit together. File paths are relative to `source/`.
For setup see [INSTALLATION.md](INSTALLATION.md); for settings see [CONFIGURATION.md](CONFIGURATION.md).

The project is called **Genjutsu** in the code (namespaces, service names, config keys). It is a private
server for the **Ninja Saga 3.3.00810** Flash client, played in the browser through **Ruffle** (a Flash
emulator), with a large amount of later content ported from **Ninja Sage**.

## 1. Components

| Component | Folder | Language / framework | Role |
|---|---|---|---|
| Web + game server | `server/` | PHP 8.6, Laravel 13, Filament 4, Livewire 3, SabreAMF (bundled in `app/ThirdParty`) | Website, player panel, store, admin panel, the AMF game API, internal API for the Node services, scheduler jobs, install wizard |
| Arena / Hunting / chat server | `pvp-server/` | Node.js (ES modules, no npm dependencies) | Live PvP (Arena), Cooperative Hunting (PvE), in-game chat; speaks socket.io 0.9 like the original client expects; server-side battle engine |
| Socket tunnel | `socket-proxy/` | Node.js (`ws`, `dotenv`) | Ruffle has no raw TCP sockets, so the browser opens a WebSocket that this proxy forwards to the pvp-server's TCP port |
| Game client inputs | `client/` | Flash SWF + art | `client/source/` (original 3.3 client), `client/extra/` (extra 3.3-era files), `client/ns-port/` (converted Ninja Sage content), `client/gj/` (the server's own screens, icons, sounds, branding) |
| Reference inputs | `sources/` | AS3 (decompiled), JSON, SWF | `sources/decompiled/` (decompiled 3.3 and Ninja Sage scripts used by the transpiler and port tools), `sources/ninja-sage/` (Ninja Sage client files and game data used by the port scripts) |
| Tools | `tools/` | Node (`.mjs`), Python, PowerShell | Client build and protection, Ninja Sage port, battle engine transpiler, game data extraction, site asset build, release packaging, deploy templates, test drivers |
| Local dev environment | `devenv/` | PowerShell + nginx/MySQL/Mailpit/Ruffle | Starts everything on a Windows PC |

## 2. Request flow

```
Browser (site + Ruffle)
   │  HTTPS
   ▼
Cloudflare (proxy, WAF, Turnstile)  ──Tunnel──►  nginx 127.0.0.1:80/443
                                                   │
         ┌─────────────────────────────────────────┼───────────────────────────────┐
         │                                         │                               │
  PHP-FPM (Laravel)                        /cdn/  static game files       /socket.io/1/  and  /ws-proxy/*
  site, /amf, /admin, /internal/*          (signed cookie checked         │
         │                                  by nginx secure_link)         ▼
         ▼                                                         pvp-server :3000  ◄── socket-proxy :3010
  MySQL: site DB + game ("classic") DB                                    │
         ▲                                                                │
         └────────────── internal HTTP API (X-Internal-Secret) ◄──────────┘
```

### 2.1 Game client → server (AMF over HTTP)
- The client's `NetConnection` posts to `POST /amf` (`routes/web.php` → `App\Game\Amf\Gateway`).
  Messages are decoded by SabreAMF.
- `App\Game\Amf\Registry` is an allow-list (~300 service calls). Each entry has an access level:
  `public` (login, telemetry), `session` (first argument is the 32-char session key) or `character`
  (session + selected character). Calls that are not listed are refused and logged.
- Gateway limits: 256 KB payload, at most 10 bodies per request, 900 calls/min per IP, and a per-account
  lock (20 s) so two requests cannot spend the same balance at once.
- Request signatures from the client are checked (`Context::signed`). Won PvE battles carry a signed flow
  log (`battleFlowLog`) checked by `App\Game\Support\BattleAudit` (see [SECURITY.md](SECURITY.md)).
- **Important 3.3 behaviour:** the client shows *any* error reply (status 0) as "lost connection" and
  locks the game. A missing Registry entry or a thrown `GameError` therefore looks like a disconnect to
  the player. Several entries in [KNOWN_ISSUES.md](KNOWN_ISSUES.md) are likely this pattern.
- Most screen logic for new panels is in "GjUi" panels: `GjUiService` + `App\Game\Ui\Panels\*`
  (JutsuMarket, Market, Crew, SeasonPassPanel, Giveaway, DailyGacha, Blacksmith, …), prices in
  `config/gjui.php`.

### 2.2 Arena, Cooperative Hunting and chat (socket.io 0.9)
1. Handshake: `POST /socket.io/1/` → nginx → `pvp-server:3000`.
2. Socket: Ruffle's `socketProxy` setting opens `wss://<site>/ws-proxy/pvp` → nginx → `socket-proxy:3010`
   → TCP `127.0.0.1:3000`. The browser's `Origin` must be in `ALLOWED_ORIGINS`.
3. `App\Game\Services\PvpService::address()` gives the client host/port/https, taken from `APP_URL`
   when `GAME_PVP_*` are empty.
4. Chat runs inside pvp-server (`hub.chatHub`). `CHAT_HOST/CHAT_PORT` in `socket-proxy/.env.example`
   are a leftover; no separate chat process exists.
5. pvp-server → Laravel internal API (localhost only, header `X-Internal-Secret` = `PVP_INTERNAL_SECRET`):
   `/internal/pvp/{auth,result,characters}`, `/internal/pve/{quests,start,finish}`,
   `/internal/chat/{auth,profile,friends,log,history,friend-request}`.
6. Laravel → pvp-server: `/internal/chat/{delete,refresh}`. Health: `GET :3000/health`, `GET :3010/health`.
7. Rules (`pvp-server/src/config.js`): live PvP from level 10, quick-match level window ±5/10/15,
   8 connections per IP (pvp), 6 (proxy).
8. **Battle engine:** `pvp-server/engine/gen/*.js` is generated from the client's AS3 battle code by
   `tools/battle-port/transpile.mjs`. If `BattleProcessor.as` changes in the client patches, regenerate
   the engine. Game data path: `GAME_DATA_DIR` (default `server/storage/app/gamedata`).

### 2.3 Game files (`/cdn`) and client protection
- `/cdn/` is served by nginx from `client/build/cdn/`. Access needs a short-lived signed cookie `gj_cdn`
  (`App\Support\CdnPass`, 24 h, issued with `/play/token`, renewed with `POST /play/pass`). nginx checks
  it with `secure_link_md5` and `CDN_PASS_SECRET`; direct document navigation to a file gets 403.
- Cache: art/sound folders `private, max-age=604800`; code SWFs `no-cache`; `/cdn/v/<stamp>/...` is
  `immutable`. Cloudflare must not cache `/cdn/`.
- **Sealed client (optional):** `tools/client-build/build.mjs --protect on` encrypts the code/network/
  data libraries and every panel SWF for the build's host (`protect.mjs`, magic `GJS1`). The key is
  written to `client/build/seal.json` (never served) and handed to the page wrapped in a one-time token
  (`POST /play/token`, `App\Support\ClientSeal`). `obfuscate.mjs` strips private/debug names.
  Without `--protect on` the client is built unsealed (simplest for development).
- Update notice: `GET /play/version` is polled by the site every 5 minutes; open games show a refresh bar.

### 2.4 Website routes (`routes/site.php`)
`/`, `/news`, `/news/{slug}`, `/news/rss.xml`, `/events`, `/api/events/calendar`, `/leaderboard/{pve,pvp}`,
`/clans`, `/clan-war`, `/giveaways`, `/season-check`, `/bug-bounty`, `/download`, `/api/client/version`,
`/sitemap.xml`, `/robots.txt`, `/terms`, `/discord`; game pages `/play`, `/play/full`, `/play/{server}`;
payment callbacks `POST /payments/nowpayments/ipn`, `GET /payments/card/{gateway}/callback`;
mail `/news-mail/off/{user}/{token}` (one-click unsubscribe), `POST /mail/events/{provider}/{token}`
(bounce webhooks); Discord `POST /discord/interactions`, `/discord/link`, `/discord/callback`,
`/discord/daily`; health `/up`; install wizard `/install` (only while not installed); admin at `ADMIN_PATH`.

### 2.5 Ports

| Service | Local dev (Windows) | Production template |
|---|---|---|
| nginx | `127.0.0.1:8080` | `127.0.0.1:80/443` (no public port; Cloudflare Tunnel) |
| PHP | php-cgi pool `127.0.0.1:9101-9104` | php8.6-fpm socket |
| MySQL | `127.0.0.1:3307` | `127.0.0.1:3306` |
| pvp-server | `127.0.0.1:3000` | `127.0.0.1:3000` (systemd `genjutsu-pvp`) |
| socket-proxy | `127.0.0.1:3010` | `127.0.0.1:3010` (systemd `genjutsu-socket-proxy`) |
| Mailpit | SMTP `1026`, UI `8026` | not used (HTTP mail APIs) |

## 3. Data
- Two MySQL databases (`config/database.php`): `mysql` = site/accounts DB, `classic` = game DB
  (`DB_CLASSIC_DATABASE`, default `genjutsu_classic`). See [DATABASE.md](DATABASE.md).
- **Game data** (`server/storage/app/gamedata`, ~24 MB) is generated from the client and Ninja Sage data by
  `tools/gamedata/extract.mjs` and `tools/ninjasage/port_*.py`. A ready copy is included in this package.
- `config/events.php` holds the default event calendar; `php artisan events:seed` writes it to the DB.
- Every token/gold movement writes a ledger row (`token_ledger`, `game_ledger`).

## 4. Client build pipeline
`node tools/client-build/build.mjs --base <site url> [--protect on] [--rekey on] [--links off]`

1. Reads SWFs by priority: `client/source/3.3.00810`, `client/extra/{ninjasaga-cc,shenjai47}`,
   `client/ns-port`; server screens from `client/gj/`.
2. Applies AS3 patches from `tools/client-build/patches/<swf>/...` with FFDec (`-replace`). The central
   file is `patches/code_library/ninjasaga/Panel.as` (`gj*` helper functions). Hook points:
   `abc-hooks.mjs`; text replacement: `lang.mjs`, `swf-strings.mjs`.
3. Writes `client/build/cdn/` + `build.json` (stamp). The build is done next to the live folder and
   swapped in with two renames.
4. By default the build hard-links unchanged files to `client/source`; use `--links off` for a copy you
   will move to another machine.

Site CSS/JS: `node tools/site-build/build.mjs` (esbuild) → `server/public/assets/<name>.<hash>.{js,css}`.

Release folder for a server: `node tools/release/build.mjs [--base <url>] [--out <folder>]` builds
server (no dev packages), client, Ruffle, pvp-server, socket-proxy and `deploy/` into one folder.

## 5. Ninja Sage port
Content that exists in Ninja Sage but not in 3.3 (costumes, hair, weapons, jutsu, pets, enemies, events and
screens) was converted into the 3.3 client. ID rule: Ninja Sage number + 20000. The inventory is in
`docs/ninja-sage-port/INVENTORY.md`, the Crew system design in `docs/ninja-sage-port/CREW.md`.
Port scripts: `tools/ninjasage/` (Python + Node), conversion output: `client/ns-port/`.

## 6. Why it is built this way (main decisions)
- **Ruffle in the browser instead of a Flash projector:** no plugin installs, works on phones; the
  cost is Ruffle's missing features (`BitmapData.draw`, some filters) and weaker performance.
- **Server-side battle engine transpiled from the client** instead of a hand-written one: Arena results
  match the client's own rules exactly.
- **AMF allow-list + signed battle logs:** the original private server code this project started from
  had a backdoor and several critical holes; every call is now explicit.
- **Two databases:** site/accounts/payments are separate from game state, so a second game world was
  possible (`config/genjutsu.php` `servers`, disabled).
- **Cloudflare Tunnel, no public web port:** the server's IP is not in DNS.
- **HTTP mail APIs with failover** instead of SMTP: hosting providers often block SMTP ports.
- **Card payments through a gateway with automatic failover** to a second provider when the first is
  slow or down.
