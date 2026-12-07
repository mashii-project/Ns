# Troubleshooting

## Installation

| Symptom | Cause / fix |
|---|---|
| `Please provide a valid cache path` on `composer install` / artisan | `server/storage/framework/{cache/data,sessions,views}` missing. They are included in this package; recreate them if you copied the server without empty folders |
| Artisan commands fail with Redis connection errors | The example `.env` uses Redis. Install Redis, or set `CACHE_STORE=file`, `SESSION_DRIVER=file`, `QUEUE_CONNECTION=sync` |
| Every page redirects to `/install` | No `.env` or no `APP_KEY`, and `storage/app/install/installed.json` missing. Run the wizard or set up `.env` and run `php artisan key:generate` |
| Wizard code unknown | `php artisan install:code` (in `server/`) or `storage/app/install/code.txt` |
| Wizard refuses PHP | It requires PHP ≥ 8.6.0 (`config/install.php`). Laravel 12 does not work on PHP 8.6; this code uses Laravel 13 |
| "Game data missing" in the server check | `server/storage/app/gamedata` must be present (included) |
| "Client build missing" | Build the client: `node tools/client-build/build.mjs --base <url>` |
| Images/uploads 404 | `php artisan storage:link` (`public/storage` must be a real link; a junction on Windows) |
| `events:seed` used old values | Run it after `php artisan optimize`, not before |
| New season numbers look wrong | `GAME_SEASON_START` must be your launch day |

## Game

| Symptom | Cause / fix |
|---|---|
| Game files 403 | The `gj_cdn` cookie is missing/expired or nginx's `CDN_PASS_SECRET` block differs from `.env`. Reload `/play`; check `/etc/nginx/genjutsu-cdn-pass.conf` (or `devenv/cdn-pass.ps1` locally, `-Off` disables it) |
| "Lost connection" right after an action | The server answered with an error. Check `server/storage/logs/` (`game-*.log`) for the call. An AMF call missing from `App\Game\Amf\Registry` is refused and also looks like this |
| Arena/chat do not connect | pvp-server and socket-proxy running? `curl 127.0.0.1:3000/health`, `curl 127.0.0.1:3010/health`. `ALLOWED_ORIGINS` must contain the exact site origin (and the `www` twin). `PVP_INTERNAL_SECRET` must match in `server/.env` and `pvp-server/.env`. `API_URL` must reach Laravel locally |
| The client connects to 127.0.0.1:8080 in production | `GAME_PVP_*` empty and `APP_URL` wrong, or config cache old: fix `APP_URL`, `php artisan optimize` |
| Players see old files after a build | Cloudflare/browser cache on `/cdn/`: never cache `/cdn/` on Cloudflare; versioned paths `/cdn/v/<stamp>/` handle browsers |
| Open games break after a protected build | The seal key changed (`--rekey on` or a missing `client/build/seal.json`). Keep the same `seal.json` between builds |
| Mini games ignore taps | Do not add stage-level click listeners in client patches (3.3 shooting games rely on stage events) |
| Text outlines missing | Ruffle WebGL/canvas lacks `BitmapData.draw`/filters |
| A second tab logs the first one out | One game session per account, by design |

## Services and jobs

| Symptom | Cause / fix |
|---|---|
| Events never start, rewards never paid | The cron line for `schedule:run` is missing, or all jobs are paused on **System status** |
| A job keeps failing | **System status** shows its runs and dead letters; run it by hand: `php artisan auto:run <key> --manual` |
| E-mails not sent | All providers disabled or at their daily limit: admin **Mail** page |
| Discord news not posted | `DISCORD_NEWS_WEBHOOK` empty or wrong; dead letter `social:discord` |
| Slash commands do not answer | Interactions URL must be `https://<site>/discord/interactions`, not challenged by a WAF; `php artisan discord:commands` |
| Payments not delivered | Callback URLs blocked by the WAF, wrong IPN secret, or sandbox mode; see **Payment health** and **Orders** |
| Disconnects for everyone at the same time each day | Host snapshot/backup freezing the disk; move it to a quiet hour |
| Cloudflare Tunnel drops in the evening | Use `protocol: http2` in cloudflared (QUIC timed out on the live host) |

## Tests

| Symptom | Cause / fix |
|---|---|
| `InstallerTest::test_an_installed_server_has_no_wizard` fails with "no such table: game_events" | The test depends on `.env`: with `GJ_SEASON_THEME=auto` the layout reads the event calendar. Set `GJ_SEASON_THEME` to a fixed value (the developers had `christmas`) when running tests |
| `WallOfFameTest` fails | Depends on `GAME_SEASON_START`; it passes with `2026-10-01` |
| `SeasonMusicTest` fails | Needs `client/gj/sounds/season/` next to `server/` (keep the folder layout) |
| AMF test suites changed a player | Run `tools/amf` only against a dedicated test account on a local server |

With those two `.env` values, the full suite passed (436 tests) on a clean copy of this package.
