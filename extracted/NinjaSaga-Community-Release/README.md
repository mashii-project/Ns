# Ninja Saga Community Release (Genjutsu server)

A complete private server for the **Ninja Saga 3.3.00810** Flash client, played in the browser with
**Ruffle**, with a large part of **Ninja Sage**'s later content ported into the 3.3 client. It ran publicly
as *Genjutsu* from 16 November 2026 until the project ended in early December 2026.

This is the final state of the project, released **free of charge** to the community. The original team is
not developing it any more and does not offer support, hosting or a client.

## What is included

| Part | Folder | Summary |
|---|---|---|
| Web + game server | `source/server/` | Laravel 13 / PHP 8.6: website, store, player panel, Filament admin panel, AMF game API (~300 calls), install wizard, 21 automation jobs |
| Arena / Hunting / chat | `source/pvp-server/` | Node.js socket.io 0.9 server with a battle engine generated from the client's own battle code |
| Socket tunnel | `source/socket-proxy/` | WebSocket → TCP bridge so Ruffle can reach the Arena server |
| Game client inputs | `source/client/` | Original 3.3 client files, extra 3.3-era files, converted Ninja Sage content, the server's own screens |
| Decompiled and Ninja Sage sources | `source/sources/` | Inputs of the transpiler and the port scripts |
| Game data | `source/server/storage/app/gamedata/` | Generated game data, ready to use |
| Tools | `source/tools/` | Client build + AS3 patches + protection, Ninja Sage port, battle transpiler, release packager, deploy templates (nginx, systemd, cron, backups, Cloudflare Tunnel), test drivers |
| Dev environment | `source/devenv/` | Windows start/stop scripts, nginx/MySQL configs, Ruffle |
| Documentation | `docs/` | See below |
| Examples | `examples/` | Empty SQL schemas of both databases, a tested local `.env` |

Not included: any `.env` or secret, the production database or any player data, logs, the live server's
signing/seal keys, and a pre-built client (you build it; see INSTALLATION).

## Highlights
- **Game:** most 3.3 systems on the server side; ~1,500 costumes, ~1,000 hair styles, 660 weapons,
  490 jutsu, 53 pets, 133 enemies and 30+ panels ported from Ninja Sage (Crew war, Market, Seasonal Pass,
  Jutsu Market, Pet Villa, Encyclopedia, gachas, …). Live Arena, Cooperative Hunting and chat.
- **Event Calendar** that runs events, sales, seasons and seasonal village looks by itself, with news posts.
- **Seasons with audits:** frozen standings, a 24-hour public check with appeals, then rewards by mail.
- **Admin panel:** 31 resources and 5 pages: news, events, gift codes, orders, ledgers, bans, cheat
  signals, season audits, bug bounties, weekly updates, resellers, Site Settings, System status.
- **Automation:** every scheduled job logged, retried, dead-lettered and watched by a watchdog; one cron line.
- **Payments:** crypto (NOWPayments, own payment page) and cards/wallets through two gateways with
  automatic failover; exactly-once delivery with a ledger; gift-card reseller shop.
- **E-mail:** four HTTP mail providers with failover and daily limits; news e-mails with one-click
  unsubscribe.
- **Discord:** news channel, bot slash commands, account linking with roles and daily rewards, automatic
  Token/Emblem giveaways; Facebook Page via RSS.
- **Security:** AMF allow-list, signed battle-log audit, anti-cheat with graded bans, signed game-file
  access, optional sealed client, 2FA, Cloudflare Tunnel deployment.

## Documentation
| Document | Contents |
|---|---|
| [docs/INSTALLATION.md](docs/INSTALLATION.md) | Requirements, client build, Linux server, Windows dev PC, tests |
| [docs/CONFIGURATION.md](docs/CONFIGURATION.md) | Every `.env` variable and config file |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Components, protocols, ports, build pipeline, design decisions |
| [docs/FEATURES.md](docs/FEATURES.md) | All systems that exist in the code |
| [docs/AUTOMATIONS.md](docs/AUTOMATIONS.md) | Scheduled jobs and server automation |
| [docs/ADMIN_PANEL.md](docs/ADMIN_PANEL.md) | Admin panel pages and Site Settings |
| [docs/DATABASE.md](docs/DATABASE.md) | Both databases and their tables |
| [docs/PAYMENT_INTEGRATIONS.md](docs/PAYMENT_INTEGRATIONS.md) | Payment flows |
| [docs/EMAIL_AND_NOTIFICATIONS.md](docs/EMAIL_AND_NOTIFICATIONS.md) | Mail and notifications |
| [docs/DISCORD_AND_COMMUNITY.md](docs/DISCORD_AND_COMMUNITY.md) | Discord, Facebook, giveaways, community tools |
| [docs/SECURITY.md](docs/SECURITY.md) | Security mechanisms and a go-live checklist |
| [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md) | Open bug reports (not fixed) |
| [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Common problems |
| [CHANGELOG.md](CHANGELOG.md) | Development history |
| [MANIFEST.md](MANIFEST.md) | What is in the package; `SHA256SUMS.txt` for integrity |

## Quick start (overview)
1. Install PHP 8.6, Composer, MySQL 8.4, nginx, Node LTS, Python 3 + Pillow, FFDec.
2. Build the client: `node source/tools/client-build/build.mjs --base <your url> --links off`.
3. Server: `composer install`, create two databases, run the install wizard (`/install`, code from
   `php artisan install:code`) or configure `.env` by hand and `php artisan migrate && php artisan events:seed`.
4. Start pvp-server and socket-proxy, add the cron line, configure nginx.

Full steps: [docs/INSTALLATION.md](docs/INSTALLATION.md).

## Project status
- Development has **ended**. The known issues listed in `docs/KNOWN_ISSUES.md` are **not fixed**.
- Performance under Ruffle is weaker than the original Flash Player; players reported lag.
- There is no native PC or mobile client and none is planned. The Windows and Android apps in
  `tools/app-shells/` only wrap the website.
- What was tested for this release is listed at the top of `docs/INSTALLATION.md`.

## Names
The code, texts and service names use the server name **Genjutsu** and the domain `genjutsu.cc`. Change
them for your own server (see CONFIGURATION §5). Ninja Saga and Ninja Sage belong to their respective
owners; this project is not affiliated with them.

## Credits
Built on Laravel, Filament, Livewire, SabreAMF, Ruffle, flag-icons, esbuild, Puppeteer, `ws`, `dotenv`,
FFDec (build tool) and the work of the Ninja Saga private server and archive communities whose files are
part of `source/client/extra/` and `source/sources/`.

## Contributing
There is no official repository or maintainer. Fork it, run your own server, fix the known issues, and
share your improvements with the community.
