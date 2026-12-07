# Configuration

There are three layers, from lowest to highest priority:

1. **`server/config/*.php`**: defaults, mostly read from environment variables.
2. **`.env` files**: `server/.env`, `pvp-server/.env`, `socket-proxy/.env`. The install wizard writes all
   three. Start from the `.env.example` next to each. Never commit or share a real `.env`.
3. **Site Settings** in the admin panel (`site_settings` table): overrides many config values at runtime
   (mail keys, payments, Discord, captcha, game switches). See [ADMIN_PANEL.md](ADMIN_PANEL.md).

On a server with cached config (`php artisan optimize`), run `php artisan optimize` again after any `.env`
change.

## 1. `server/.env`

### Application
| Variable | Meaning |
|---|---|
| `APP_NAME`, `APP_ENV`, `APP_KEY`, `APP_DEBUG`, `APP_URL` | Standard Laravel. `APP_URL` is also used for the Arena/chat address when `GAME_PVP_*` are empty. Keep `APP_DEBUG=false` in production |
| `SITE_DOMAIN` | Canonical domain (default `genjutsu.cc`; **change it**). `www.` is redirected to it |
| `SITE_DESIGN` | `v1` or `v2` website design |
| `ADMIN_PATH` | Admin panel path |
| `ADMIN_EMAIL`, `ADMIN_USERNAME`, `ADMIN_PASSWORD` | Used by `AdminUserSeeder` only |
| `CLOUDFLARE_PROXY` | `true` when behind Cloudflare: trust its client-IP header |
| `MEDIA_URL` | Optional separate host for uploaded media (empty = `/storage`) |

### Databases
| Variable | Meaning |
|---|---|
| `DB_CONNECTION`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` | Site/accounts database |
| `DB_CLASSIC_DATABASE` (+ optional `DB_CLASSIC_HOST/PORT/USERNAME/PASSWORD/DRIVER`) | Game database, default `genjutsu_classic`; other values fall back to the `DB_*` ones |
| `SESSION_*`, `CACHE_STORE`, `QUEUE_CONNECTION`, `REDIS_*` | Standard Laravel; Redis is recommended, not required |

### Game
| Variable | Default | Meaning |
|---|---|---|
| `GAME_TIMEZONE` | `Asia/Kuala_Lumpur` | Game day, resets, seasons and calendar |
| `GAME_SEASON_START` | — | Launch day; seasons are counted from it (the wizard asks for it) |
| `GAME_START_GOLD` | 300 | Gold for a new ninja |
| `GAME_NEWS` | `Welcome to Genjutsu!` | In-game news line |
| `GAME_CLIENT_BUILD` | `3.3.00810` | Client folder name |
| `GAME_PVP_ENABLED`, `GAME_PVP_HOST`, `GAME_PVP_PORT`, `GAME_PVP_SECURE` | from `APP_URL` | Address the client uses for Arena/chat |
| `GAME_CHAT_ENABLED`, `GAME_CHAT_SERVER_URL` | `true`, `http://127.0.0.1:3000` | Chat inside pvp-server |
| `PVP_INTERNAL_SECRET` | — | Shared secret for the internal API; must equal the one in `pvp-server/.env` |
| `CDN_PASS_SECRET` | — | Secret for the signed `/cdn` cookie; nginx needs the same value (the wizard's last page prints the nginx block) |
| `SERVER_CLASSIC_ENABLED`, `SERVER_SAGE_ENABLED` | `true`, `false` | Game worlds; the second one was never used |
| `GJ_SEASON_THEME`, `GJ_SEASON_SCAN`, `GJ_MUSIC_SEASON` | `auto`, `false`, empty | Seasonal look and music override |

### Security and sign-up
| Variable | Default | Meaning |
|---|---|---|
| `CAPTCHA_PROVIDER`, `CAPTCHA_SITE_KEY`, `CAPTCHA_SECRET` | `turnstile` | `turnstile`, `recaptcha` or `none` |
| `SIGNUP_PER_IP_DAY/MONTH`, `SIGNUP_PER_DEVICE_DAY/TOTAL` | 3 / 8 / 2 / 5 | Sign-up limits |
| `ANTICHEAT_ENABLED`, `ANTICHEAT_BAN_SCORE` | `true`, 9 | Anti-cheat and the 24 h score that bans |
| `ANTICHEAT_BATTLE_AUDIT` | `enforce` | `enforce` or `observe` (tests use observe) |
| `BATTLE_MIN_SECONDS`, `BATTLE_MAX_PER_HOUR` | 4, 180 | Bot-like play limits |
| `ACCOUNTS_INACTIVE_DAYS`, `ACCOUNTS_KEEP_PAYERS` | 90, `true` | Inactive account removal |

### Community, rewards
`REFERRAL_*` (invite rewards: level 20, 2,500 tokens, 24 h hold, 5% commission), `EMBLEM_TRIAL_*`,
`STORE_FIRST_BONUS_PERCENT`, `ACTIVITY_*`, `GIVEAWAYS_*` (channel id, ping, auto, emblem),
`SOCIAL_DISCORD`, `SOCIAL_FACEBOOK`, `SOCIAL_GROUP` (header links), `FREE_TOKENS_*` (legacy).

### Mail — see [EMAIL_AND_NOTIFICATIONS.md](EMAIL_AND_NOTIFICATIONS.md)
`MAIL_*` (standard Laravel, `MAIL_FROM_ADDRESS`), `BREVO_ENABLED/API_KEY`, `MAILJET_ENABLED/API_KEY/SECRET_KEY`,
`RESEND_ENABLED/API_KEY`, `SENDPULSE_ENABLED/CLIENT_ID/CLIENT_SECRET`, `MAIL_SMTP_PROVIDER`.

### Payments — see [PAYMENT_INTEGRATIONS.md](PAYMENT_INTEGRATIONS.md)
`PAYMENTS_CURRENCY`, `NOWPAYMENTS_ENABLED/API_KEY/IPN_SECRET/SANDBOX`, `CARD_PAYMENTS_ENABLED`,
`PAYGATE_ENABLED/WALLET`, `CARD2CRYPTO_ENABLED/WALLET`, `CARD_DAILY_LIMIT`, `CARD_MIN_LEVEL`,
`RESELLERS_ENABLED`.

### Discord — see [DISCORD_AND_COMMUNITY.md](DISCORD_AND_COMMUNITY.md)
`DISCORD_NEWS_WEBHOOK`, `DISCORD_NEWS_EVERYONE`, `DISCORD_APP_ID`, `DISCORD_PUBLIC_KEY`, `DISCORD_BOT_TOKEN`,
`DISCORD_CLIENT_SECRET`, `DISCORD_GUILD_ID`, `DISCORD_LINKED_ROLE`, `DISCORD_EMBLEM_ROLE`.

### Watchdog
`PVP_HEALTH_URL`, `WS_PROXY_HEALTH_URL`, `BACKUP_MAX_HOURS` (8).

## 2. `pvp-server/.env`
| Variable | Example | Meaning |
|---|---|---|
| `PVP_HOST`, `PVP_PORT` | `127.0.0.1`, `3000` | Listen address |
| `API_URL` | `http://127.0.0.1:8080` | Laravel base URL for the internal API (local nginx, not the public address) |
| `PVP_INTERNAL_SECRET` | — | Same value as in `server/.env` |
| `GAME_DATA_DIR` | `../server/storage/app/gamedata` | Game data for the battle engine |

## 3. `socket-proxy/.env`
| Variable | Example | Meaning |
|---|---|---|
| `SOCKET_PROXY_HOST`, `SOCKET_PROXY_PORT` | `127.0.0.1`, `3010` | Listen address |
| `ALLOWED_ORIGINS` | `https://example.com,https://www.example.com` | Browser origins allowed to open the socket (include the `www` twin) |
| `PVP_HOST`, `PVP_PORT` | `127.0.0.1`, `3000` | pvp-server TCP address |
| `CHAT_HOST`, `CHAT_PORT` | — | Leftover; chat runs inside pvp-server |
| `MAX_CONNECTIONS`, `MAX_CONNECTIONS_PER_IP`, `IDLE_TIMEOUT_MS` | — | Limits |

## 4. Main config files (`server/config/`)
| File | Contents |
|---|---|
| `genjutsu.php` | Site, store, invites, giveaways, anti-cheat, music/theme, game worlds, client paths |
| `game.php` | 3.3 game rules: PvE, Eudemon rooms, seasons, scratch cards, PvP address |
| `events.php` | Default event calendar (~1,250 lines), written to the DB by `events:seed` |
| `gjui.php` | Prices of the GjUi panels (gacha, markets, shops) |
| `pass.php` | Seasonal Pass tiers and rewards |
| `packages.php` | Store and in-game packages |
| `payments.php`, `mailing.php`, `social.php`, `resellers.php`, `bounty.php`, `downloads.php` | Integrations |
| `automation.php` | Watchdog and kill switch |
| `cloudflare.php` | Cloudflare IP ranges for the real-IP header |
| `install.php` | Wizard requirements: PHP ≥ 8.6.0, MySQL ≥ 8.0, required extensions |

## 5. Hard-coded values you will want to change
- `genjutsu.cc` is the default of `SITE_DOMAIN`, the example `APP_URL`, `ALLOWED_ORIGINS`, the nginx and
  cloudflared templates in `tools/release/deploy/`, and the default `--base` of
  `tools/release/build.mjs`. Replace them with your domain.
- `devenv/mysql.ini`, `devenv/nginx/nginx.conf` and some `tools/ninjasage/*.py` defaults use the folder
  `C:/Genjutsu`. Put the project there, or edit those paths (the Python tools also read `NS_DATA` etc.).
- `devenv/start.ps1` expects PHP at `C:\laragon\bin\php\php-8.6.0-Win32-vs18-x64` (variable `$php`).
- Tools look for FFDec at `C:/Program Files (x86)/FFDec/ffdec-cli.exe` (override with `FFDEC`) and Python
  as `python` (override with `PYTHON`).
- The in-game and website texts use the name "Genjutsu"; rename in `lang.mjs`, the views and `APP_NAME`.
