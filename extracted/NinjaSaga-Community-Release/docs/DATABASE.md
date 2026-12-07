# Database

MySQL 8 (8.4 LTS used), utf8mb4 / `utf8mb4_unicode_ci`. **No player data and no production dump is
included.** The tables are created by Laravel migrations (`server/database/migrations/`, 65 files).

## 1. Two databases
| Connection | Default name | Holds |
|---|---|---|
| `mysql` (default) | `genjutsu` | Accounts, website, store, payments, mail, Discord, automation, security |
| `classic` | `genjutsu_classic` (`DB_CLASSIC_DATABASE`) | Game state of the 3.3 world |

Migrations that belong to the game DB declare `protected $connection = 'classic'`. `php artisan migrate`
creates both sets. Reference schemas generated from a fresh migration for this release:
`examples/sql/schema_genjutsu.sql` (50 tables) and `examples/sql/schema_genjutsu_classic.sql` (58 tables).
Use migrations to install; the SQL files are for reading.

## 2. Setup
```sql
CREATE DATABASE genjutsu CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE genjutsu_classic CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'genjutsu'@'localhost' IDENTIFIED BY '<strong password>';
GRANT ALL PRIVILEGES ON genjutsu.* TO 'genjutsu'@'localhost';
GRANT ALL PRIVILEGES ON genjutsu_classic.* TO 'genjutsu'@'localhost';
```
Then `php artisan migrate --force` and `php artisan events:seed` (event calendar + store packages), or let
the install wizard do it. The application stores times in the game time zone (`GAME_TIMEZONE`, UTC+8 by
default).

## 3. Site database (`genjutsu`)
| Area | Tables |
|---|---|
| Accounts | `users`, `password_reset_tokens`, `sessions`, `login_events`, `user_traces` |
| Website | `site_settings`, `news_posts`, `news_mailings`, `support_tickets`, `support_messages`, `social_shares`, `bug_bounties`, `weekly_updates`, `weekly_update_gifts`, `client_perf` |
| Store and money | `token_packages`, `payment_orders`, `payment_health`, `token_ledger`, `spending_claims`, `referral_rewards`, `free_token_grants`, `free_token_ledger` (legacy) |
| Resellers | `resellers`, `reseller_requests`, `reseller_reviews`, `reseller_prices`, `reseller_purchases`, `reseller_codes` (encrypted), `reseller_discount_codes`, `reseller_messages`, `reseller_reports`, `reseller_audit` |
| Discord | `discord_links`, `discord_rewards`, `token_giveaways`, `token_giveaway_entries`, `token_giveaway_winners` |
| Mail | `mail_providers`, `mail_provider_days` |
| Security | `account_bans`, `cheat_signals` |
| Automation | `automation_runs`, `automation_dead_letters` |
| Laravel | `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`, `migrations` |

## 4. Game database (`genjutsu_classic`)
| Area | Tables |
|---|---|
| Sessions and characters | `game_sessions`, `characters`, `character_items`, `character_missions`, `character_pets`, `character_states`, `character_mails`, `character_friends`, `character_presets`, `user_states`, `friend_requests`, `game_requests` |
| Money and history | `game_ledger`, `gift_codes`, `gift_code_claims`, `monthly_package_claims`, `monthly_package_picks` |
| Events | `game_events` (calendar), `event_runs`, `event_transitions`, `season_pass` |
| PvP / PvE | `character_pvp`, `pvp_battles`, `pvp_seasons`, `pvp_season_results`, `pve_battles`, `pve_scores`, `pve_seasons` |
| Clans | `clans`, `clan_members`, `clan_requests`, `clan_battles`, `clan_history`, `clan_season_results` |
| Season audits | `season_audits`, `season_entries`, `season_entry_users`, `season_findings`, `season_appeals` |
| Ported systems | `gj_crews`, `gj_crew_members`, `gj_crew_chars`, `gj_crew_castles`, `gj_crew_battles`, `gj_crew_damage`, `gj_crew_history`, `gj_crew_requests`, `gj_crew_seasons`, `gj_market_listings`, `gj_pet_villa`, `gj_feed`, `gj_giveaway_draws`, `gj_giveaway_entries` |
| Community | `activity_posts`, `activity_claims`, `chat_messages` |
| Anti-cheat | `battle_finishes`, `battle_audits` |

## 5. Rules the code relies on
- Every Token or Gold change writes a ledger row with a reason (`token_ledger`, `game_ledger`). Manual
  repairs used reasons such as `repair.*` and `refund.*`.
- One game session per account: a second login drops the first tab.
- `reseller_codes` are encrypted with a key derived from `APP_KEY`; keep `APP_KEY` with your backups.

## 6. Game data (files, not tables)
`server/storage/app/gamedata/` (~24 MB, included) holds items, skills, enemies, pets, missions etc. as read
by the server and the battle engine; `server/public/game_data/` and `server/storage/app/private/game_data/`
hold client-side and private copies. See ARCHITECTURE §3.

## 7. Tests
PHPUnit uses SQLite in memory for both connections (`server/phpunit.xml`).
