# Manifest

Package: **NinjaSaga-Community-Release**, prepared 2026-12-06 from the final state of the project's main
branch (last commit `e172e8a`, 2026-11-30) plus files that were kept outside version control.
About 41,900 files, ~2.1 GB uncompressed. Every file's SHA-256 is in `SHA256SUMS.txt`
(check with `sha256sum -c SHA256SUMS.txt` from this folder).

## Top level
| Path | Contents |
|---|---|
| `README.md`, `README_TR.md` | Project overview (English, Turkish) |
| `CHANGELOG.md` | Development history |
| `MANIFEST.md` | This file |
| `SHA256SUMS.txt` | SHA-256 of every file in the package |
| `docs/` | 13 documents: installation, configuration, architecture, features, automations, admin panel, database, payments, e-mail, Discord, security, known issues, troubleshooting |
| `examples/sql/` | Empty schemas of both databases, generated from a fresh migration |
| `examples/env/` | `.env` for a local server without Redis, as used in the release test (no secrets) |

## `source/` (original folder layout; tools expect these relative paths)
| Path | Files | Size | Contents |
|---|---|---|---|
| `server/` | ~1,300 | 62 MB | Laravel app, migrations, tests, public assets, game data (`storage/app/gamedata`, `storage/app/private/game_data`), `.env.example` |
| `pvp-server/` | ~300 | 2 MB | Arena/Hunting/chat server, generated battle engine (`engine/gen`), `.env.example` |
| `socket-proxy/` | 4 | 18 KB | WebSocket → TCP tunnel, `.env.example` |
| `client/source/` | ~4,700 | 468 MB | Original Ninja Saga 3.3.00810 client files |
| `client/extra/` | ~8,000 | 628 MB | Extra 3.3-era client files collected from other archives |
| `client/ns-port/` | ~9,600 | 251 MB | Ninja Sage content converted for the 3.3 client |
| `client/gj/` | 444 | 74 MB | The server's own screens, icons, sounds, branding |
| `sources/decompiled/` | ~9,500 | 84 MB | Decompiled 3.3 and Ninja Sage scripts (transpiler / port input) |
| `sources/ninja-sage/` | ~7,500 | 466 MB | Ninja Sage client files and game data (port input) |
| `tools/` | ~390 | 56 MB | Client build + AS3 patches + protection, Ninja Sage port, battle transpiler, game data extraction, site build, release packager, `release/deploy/` templates, app shells, test tools |
| `devenv/` | 20 | 30 MB | Windows dev scripts, nginx/MySQL configs, Ruffle (`runtime/ruffle`) |
| `docs/` | 7 | — | Protocol lists (client calls/services), Ninja Sage port inventory, Crew design, product notes |

## Deliberately not included
| Item | Reason |
|---|---|
| `.env` files, `devenv/secrets/` | Real passwords, keys, tokens |
| Production and local databases, binlogs, logs | Player data and personal data |
| `client/build/` and `client/build/seal.json` | Generated output; the live seal key is private. Build your own |
| App release key (`client-release.pem`), Android signing key | Private signing keys; create your own |
| `devenv/runtime/` MySQL, nginx, Mailpit binaries | Large, downloadable separately (versions in INSTALLATION) |
| `server/vendor/`, `node_modules/` | Installed by Composer / npm |
| Internal planning notes, news drafts, community setup guide, research notes | Contain player names and operational details |
| `.git` history | Not part of the release |
| The original private server code base the project started from | Not part of this project; used only as a reference |

## Changes made only in this package (not in the original project)
- Empty `server/storage/framework/{cache,sessions,views,testing}` and `storage/logs` folders with
  `.gitignore` (without them a clean copy does not start).
- Absolute paths of the developer's PC replaced with `C:/Genjutsu`.
- Real player names in test files and one code comment replaced with invented names.
- A nested `.git` folder inside `client/extra/` and decompiler log files removed.
