# Automations

All background work runs from **one cron line** that calls Laravel's scheduler every minute:

```
* * * * * cd /var/www/genjutsu/server && php artisan schedule:run >> /dev/null 2>&1
```

(`tools/release/deploy/crontab.txt`, user `www-data`). On a development PC use `php artisan schedule:work`
(`devenv/start.ps1` starts it).

## 1. The framework (`server/app/Automation/`)
- Every job is a **module** in `Modules::ALL` (key, label, cron, artisan command, description).
  `routes/console.php` schedules each as `auto:run <key>` in the background.
- `Automation` runs the command, writes a row to `automation_runs` (start, end, result, output),
  retries a failed run up to 3 times, then writes a **dead letter** (`automation_dead_letters`) that
  staff can see and clear.
- **Kill switch:** all jobs, or one job, can be paused from the admin **System status** page without a deploy.
- **Watchdog** (`auto:watchdog`, every minute): checks that every job ran when it should have,
  reruns a late one, checks pvp-server and socket-proxy health URLs and the age of the last backup
  (`BACKUP_MAX_HOURS`).
- Admin page **System status** shows every module, its last runs, failures and dead letters.
- `php artisan auto:run <key> --manual` runs one job by hand.

## 2. The jobs

| Key | Schedule | Command | What it does |
|---|---|---|---|
| `watchdog` | every minute | `auto:watchdog` | Checks every job and game service; reruns a late job |
| `events_state` | every 5 min | `events:tick` | Moves events and seasons scheduled → active → closing → ended → rewarded; warns when season rewards are late |
| `events_announce` | every 5 min | `events:announce` | Posts news when an event or sale starts |
| `referrals` | every 10 min | `referrals:pay` | Pays invite rewards for friends who reached the level |
| `giveaway` | every 5 min | `giveaway:draw` | Draws finished in-game giveaways and mails the prizes |
| `activity_pvp` | every 5 min | `activity:pvp` | Posts new Arena wins to the activity feed |
| `clan_season` | hourly :00 | `clan:season` | Freezes and checks finished clan seasons; mails rewards after the check |
| `pve_season` | hourly :05 | `pve:season` | Same for Cooperative Hunting seasons |
| `pvp_season` | hourly :10 | `pvp:season` | Same for Arena League seasons |
| `anticheat` | hourly :20 | `anticheat:scan` | Flags bot-like play, ends expired timed bans, removes old records |
| `social` | every minute | `social:run` | Shares new news posts on the Discord news channel (retries after 1 and 5 min) |
| `discord_roles` | hourly :15 | `discord:roles` | Gives/takes the emblem role for linked players |
| `newsletter` | every minute | `newsletter:run` | News e-mails: "right away" posts at once, the rest as one daily digest |
| `inactive_accounts` | 04:30 daily | `accounts:inactive` | Warns, then removes accounts unused for months |
| `payments_health` | every 5 min | `payments:health` | Checks payment providers, refreshes coin/method lists |
| `payments_sweep` | every 10 min | `payments:sweep` | Fetches late crypto notices, expires unpaid card orders |
| `market` | every 10 min | `market:expire` | Returns unsold Market items to sellers by mail |
| `crew` | every 10 min | `crew:tick` | Hands out castles when Crew war phase 2 starts, pays the season |
| `emblem_trial` | hourly :25 | `emblem:trials` | Mails players whose free Emblem trial ended |
| `free_tokens` | hourly :35 | `freetokens:expire` | Legacy Free Tokens expiry (the Free Token system itself was retired) |
| `giveaways` | every minute | `giveaways:run` | Weekly Discord Token / Emblem giveaways: schedule, open, draw, deliver, announce |
| `weekly_gift` | every minute | `weekly:gifts` | Gives the Weekly Update gift to active players in batches |

Times are in the game time zone (`GAME_TIMEZONE`, default `Asia/Kuala_Lumpur`, UTC+8).

## 3. Manual commands (`routes/console.php`)

| Command | Purpose |
|---|---|
| `install:code [--new]` | Shows (or renews) the install wizard's unlock code |
| `game:maintenance on\|off [--message=] [--allow=*]` | Closes/opens the game, website stays up |
| `events:seed` | Writes `config/events.php` into the event calendar. Run it **after** `php artisan optimize`, otherwise it reads the old cached config |
| `client:key` | Creates the app shells' release key once and prints its public halves |
| `weekly:gifts --dry-run [--update=]` | Counts who would get the weekly gift |
| `anticheat:audit [--days=7] [--json]` | Lists impossible account states (`CheatAudit`) |
| `discord:commands` | Registers the bot's slash commands with Discord |
| `referrals:pay` | Pays invite rewards now |

## 4. Server-level automation (Linux templates in `tools/release/deploy/`)
- **Backups:** `genjutsu-backup` script + systemd timer every 6 hours: dumps both databases with a
  read-only MySQL user, plus `.env` files, private keys and uploads, into `/var/backups/genjutsu`, kept
  14 days. The watchdog warns when the last backup is too old.
- **Unattended upgrades:** `52genjutsu-unattended` + `apt-daily-upgrade.timer.override.conf`: updates at
  04:40 UTC, a reboot at 05:00 UTC when one is required.
- **systemd services:** `genjutsu-pvp.service`, `genjutsu-socket-proxy.service` (restart on failure).
- **Cloudflare Tunnel:** `cloudflared-config.yml` (`protocol: http2`; QUIC timed out every evening on the
  live host).

## 5. Lessons
- If a host's own snapshot backup freezes the file system (OVH did, at 18:05 UTC), every player is
  disconnected for a while; move it to the quietest hour.
- `events:seed` before `optimize` silently uses old settings.
