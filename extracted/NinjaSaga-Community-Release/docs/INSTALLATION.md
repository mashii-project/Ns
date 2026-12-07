# Installation

Two paths are described: **A. a Linux production server** (what the live server used) and
**B. a Windows development PC** (what the developers used). Both need the game client to be **built**
first (section C), because the package ships the client *inputs*, not a ready build.

Paths below are relative to `source/`. Settings: [CONFIGURATION.md](CONFIGURATION.md).
Problems: [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## What was tested for this release
In a separate copy of this package (not on the old live server), on Windows with PHP 8.6.0 and MySQL 8.4.11:
`composer install`, all 65 migrations on two empty databases, `php artisan events:seed`, the admin seeder,
the full PHPUnit suite (436 tests passing), and starting pvp-server and socket-proxy (health checks and the
socket.io handshake answered). **Not** run during this release: the client build, the web install wizard
in a browser, the Linux deploy steps and a real game session. Those steps are written from the scripts and
templates in this package and from how the live server was set up.

## Requirements

| Software | Version used | Needed for |
|---|---|---|
| PHP | 8.6.0 (installer requires ≥ 8.6.0; `composer.json` says ^8.5) | server |
| PHP extensions | pdo_mysql, mbstring, openssl, sodium, curl, fileinfo, gd, intl, zip, bcmath, ctype, tokenizer, xml, dom (redis recommended) | server |
| Composer | 2.x | PHP dependencies (Laravel 13, Filament 4) |
| MySQL | 8.4 LTS (installer requires ≥ 8.0) | two databases |
| nginx | 1.30 (nginx.org build on Linux, needed for `http2 on`; needs the `secure_link` module) | web server, `/cdn` protection |
| Node.js | LTS (ES modules, `node:` imports) | pvp-server, socket-proxy, all `.mjs` tools |
| Python | 3.x with Pillow (`PIL`); numpy and scipy for some art tools | client build helpers, Ninja Sage port tools |
| FFDec (JPEXS Free Flash Decompiler) | CLI `ffdec-cli` | client build (AS3 patching) |
| Redis | optional | sessions/cache/queue (the example `.env` uses it) |
| Ruffle | included: `devenv/runtime/ruffle` (0.7.0 nightly 2026-10-03) | the Flash player in the browser |

## C. Build the game client (both paths)

1. Install Node, Python (+ `pip install pillow numpy scipy`) and FFDec. Set `FFDEC` if it is not at
   `C:/Program Files (x86)/FFDec/ffdec-cli.exe`, and `PYTHON` if `python` is not on the PATH.
2. From `source/`:
   ```
   node tools/client-build/build.mjs --base http://127.0.0.1:8080 --links off
   ```
   Use your public URL for a server (`--base https://example.com`). Add `--protect on` for the sealed
   build (the key goes to `client/build/seal.json`; keep it for later builds, or players with an open game
   cannot open the new files). The output is `client/build/cdn/` with `build.json`.
3. The battle engine in `pvp-server/engine/gen/` is already generated. Regenerate it only if you change
   `tools/client-build/patches/code_library/ninjasaga/battle/BattleProcessor.as`:
   `node tools/battle-port/transpile.mjs`.
4. Game data is included (`server/storage/app/gamedata`). To regenerate it: `node tools/gamedata/extract.mjs`
   and the `tools/ninjasage/port_*.py` scripts (they read `sources/`).

## A. Linux production server (Ubuntu LTS)

This is the order used for the live server; the detailed original checklist is
`tools/release/deploy/INSTALL.md`.

1. **Build a server folder** on your PC:
   `node tools/release/build.mjs --base https://example.com --out <folder>`
   It runs on Windows (it looks for Laragon's PHP and `C:/laragon/bin/composer/composer.phar`; override with
   `PHP` and `COMPOSER_PHAR`), runs `composer install --no-dev`, builds the client (protected), copies Ruffle, pvp-server,
   socket-proxy and `deploy/` (nginx, systemd, cron, backup, cloudflared templates), and optionally the
   app shells (`--apps 1.0.0`).
2. **Base system:** updates, swap, SSH key-only, `ufw` allowing only SSH (the live server had no public
   web port; Cloudflare Tunnel reached nginx on 127.0.0.1).
3. **Software:** PHP 8.6 + FPM and the extensions above, MySQL 8.4 bound to 127.0.0.1, nginx from
   nginx.org (`user www-data;`), Node LTS, cron. Optional unattended upgrades:
   `deploy/52genjutsu-unattended`, `deploy/apt-daily-upgrade.timer.override.conf`.
4. **Upload** the folder to `/var/www/genjutsu` and `chown -R www-data:www-data /var/www/genjutsu`.
5. **TLS:** the live server used a Cloudflare Origin CA certificate at `/etc/ssl/genjutsu/origin.{pem,key}`.
   Any certificate works; edit the paths in the nginx template.
6. **nginx:** `deploy/nginx-genjutsu.conf` → `/etc/nginx/conf.d/genjutsu.conf`, `cloudflare-realip.conf` →
   `/etc/nginx/conf.d/`; replace `genjutsu.cc` with your domain; check the PHP-FPM socket path; create an
   empty `/etc/nginx/genjutsu-cdn-pass.conf`; `nginx -t && systemctl restart nginx`.
7. **Databases:** create two empty databases (e.g. `genjutsu`, `genjutsu_classic`, utf8mb4) and a user
   with rights on both. (Reference schemas: `examples/sql/`; the wizard creates the tables itself.)
8. **Install wizard:** open `http://<server>/install` (through an SSH tunnel if the server has no public
   port: `ssh -L 8091:127.0.0.1:80 <server>` → `http://127.0.0.1:8091/install`). The first request writes
   a starting `.env`. Get the unlock code with `php artisan install:code` in `server/`. Steps: Server check →
   Website (name, URL, admin path, Cloudflare, launch day) → Databases → Admin account → Game services →
   E-mail → Payments → Sign-up protection → Install. The install step writes the three `.env` files, runs the
   migrations, seeds the event calendar and store packages, creates the super-admin, links storage and
   runs `php artisan optimize`.
9. **CDN pass:** paste the block from the wizard's last page into `/etc/nginx/genjutsu-cdn-pass.conf`
   (`chmod 600`), reload nginx.
10. **Services:** `deploy/genjutsu-pvp.service`, `deploy/genjutsu-socket-proxy.service` →
    `/etc/systemd/system/`, `systemctl daemon-reload`, `systemctl enable --now` both.
11. **Scheduler:** `crontab -u www-data -e` with the line in `deploy/crontab.txt`.
12. **Backups (recommended):** read-only MySQL user, `deploy/genjutsu-backup` → `/usr/local/sbin/`,
    `deploy/genjutsu-backup.{service,timer}`; see `tools/release/deploy/INSTALL.md` step 9.
13. **Cloudflare (optional):** Tunnel with `deploy/cloudflared-config.yml`, SSL Full (strict), WAF rules,
    and **no caching of `/cdn/`**. See [SECURITY.md](SECURITY.md).
14. **Discord, mail, payments:** fill them in Site Settings when you want them.

## B. Windows development PC

1. Put the package's `source/` folder at **`C:\Genjutsu`** (the dev configs use that path), or edit
   `devenv/mysql.ini` and `devenv/nginx/nginx.conf`.
2. Install PHP 8.6 at `C:\laragon\bin\php\php-8.6.0-Win32-vs18-x64` or change `$php` in
   `devenv/start.ps1`. Enable the extensions listed above in its `php.ini`.
3. Download into `devenv/runtime/` (not included): MySQL 8.4.11 (`mysql-8.4.11-winx64`), nginx 1.30.5
   (`nginx-1.30.5`), Mailpit (`mailpit/mailpit.exe`). Ruffle is already in `devenv/runtime/ruffle`.
4. Initialise MySQL once:
   `devenv\runtime\mysql-8.4.11-winx64\bin\mysqld --initialize-insecure --basedir=... --datadir=C:\Genjutsu\devenv\mysql-data`
   then start it (step 7) and create the databases and a user (port 3307).
5. Composer: put `composer.phar` in `devenv/bin/` (the `composer.cmd` wrapper calls it), then in `server/`:
   `composer install`.
6. Configure `server/.env` from `server/.env.example` (or use `examples/env/server.local.env.example`):
   DB port 3307, `APP_URL=http://127.0.0.1:8080`, a random `PVP_INTERNAL_SECRET` and `CDN_PASS_SECRET`.
   Without Redis set `CACHE_STORE=file`, `SESSION_DRIVER=file`, `QUEUE_CONNECTION=sync`.
   `php artisan key:generate`, `php artisan migrate`, `php artisan events:seed`,
   `php artisan db:seed --class=AdminUserSeeder` (prints the admin password once),
   `php artisan storage:link`. A copy whose `.env` has an `APP_KEY` is not sent to the wizard
   (`App\Install\InstallState::fresh()`); alternatively start with no `.env` and use the wizard.
7. `pvp-server/.env` and `socket-proxy/.env` from their `.env.example` (same `PVP_INTERNAL_SECRET`;
   `ALLOWED_ORIGINS=http://127.0.0.1:8080`); `npm install` in `socket-proxy/`.
8. Build the client (section C) with `--base http://127.0.0.1:8080`.
9. `powershell -File devenv\start.ps1` starts MySQL, Mailpit, php-cgi ×4, the CDN pass, nginx, the
   scheduler, pvp-server and socket-proxy. Site: http://127.0.0.1:8080, game: `/play/full`, admin:
   `/<ADMIN_PATH>`, mail: http://127.0.0.1:8026. Stop with `devenv\stop.ps1`.

## Tests
- `cd server && php vendor/bin/phpunit` (SQLite in memory). See TROUBLESHOOTING for the two tests that
  depend on `.env`.
- `node tools/amf/test-all.mjs`, `node tools/amf/coverage.mjs`: against a running local server with a
  dedicated test account (they reset it; never run them on a real player's account).
- `node tools/e2e/site-crawl.mjs`, `node tools/e2e/run.mjs <scenario.json>` (headless Edge, `npm install`
  in `tools/e2e`).
