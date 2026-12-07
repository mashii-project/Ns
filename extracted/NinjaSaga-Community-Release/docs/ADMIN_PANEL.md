# Admin panel

The admin panel is built with **Filament 4** (`server/app/Filament/`). It lives at `/<ADMIN_PATH>`;
the install wizard asks for this path and refuses obvious ones (`admin`, `login`, `install`, …).
The first super-admin is created by the wizard (or `php artisan db:seed --class=AdminUserSeeder`,
which uses `ADMIN_EMAIL` / `ADMIN_USERNAME` / `ADMIN_PASSWORD` or prints a generated password once).

## 1. Staff roles
`App\Models\User` roles, lowest to highest: `player`, `support`, `moderator`, `admin`, `superadmin`.
Support and above can open the panel. Each resource sets the role needed to view, edit and delete
(`App\Filament\Concerns\StaffResource` / `StaffPage`). By default edit needs `admin` and delete needs
`superadmin`. Filament 4 only checks model policies for Delete/Restore/Replicate/Reorder, so these
actions are forced through the same staff roles (fixed in commit `fa558f0`).

Staff accounts are never auto-banned by the anti-cheat; they are only flagged.

## 2. Navigation

### Website
| Page | What you can do |
|---|---|
| News | Write, schedule and publish news posts; choose "share" (Discord + RSS) and "right away" e-mail |
| Activity feed | Moderate the public activity feed |
| Bug bounties | Record reports, set severity and reward, pay once (Token mail + Discord DM), public Bug Hunters list |
| Weekly updates | Compose the weekly news post (with the week's bug hunters), give the gift to active players |
| Giveaways | Discord Token / Ninja Emblem giveaways: schedule, see entries and winners |
| Invite rewards | Invite reward rows and their fair-play state |
| Support tickets | Answer players' tickets |

### Classic server (3.3)
| Page | What you can do |
|---|---|
| Event calendar | Every event, sale, season, seasonal look and pass with dates, state and news text |
| Event history | Runs of events and their state transitions |
| Gift codes | Create redeemable codes with items/currency, limits and dates |
| Market | Player Market listings |
| Crews, Crew seasons | Crew system state and seasons |
| Season checks, Season findings, Season appeals | The 24-hour season audit: frozen standings, rule findings with evidence, player appeals, payout |
| Chat log | In-game chat messages (delete/refresh are pushed to the pvp-server) |
| Item Catalog | Search every item (3.3 + ported) with its icon, data and staff-only flag |

### Payments
| Page | What you can do |
|---|---|
| Orders | Every store order, its provider, status and delivery |
| Store packages | Token packages, Emblem, Emblem+, monthly packages, prices and bonuses |
| Token ledger | Every token movement with its reason (purchases, rewards, repairs, refunds) |
| Free Tokens | Legacy grants of the retired Free Token system |
| Payment health | Live status, timings and failures of each payment provider |

### Resellers
Resellers, Requests (applications with the automatic vetting score), Discount codes, Reports, Audit log.

### Security
| Page | What you can do |
|---|---|
| Bans | Timed and permanent bans, appeals |
| Cheat signals | Weighted anti-cheat signals per account |
| Sign-ins | Sign-in history with network and device |

### Users
Accounts with their ninjas. Actions: **Give tokens** (written to the ledger), **Ban / Unban**,
**Chat mute / unmute**, linked accounts (same network/device).

### Settings
| Page | What you can do |
|---|---|
| Site Settings | All runtime settings (below) |
| System status | Every automation job, its last runs, failures and dead letters; service health; backup age; **Pause all jobs / pause one job** (kill switch) |
| Mail | Mail providers, per-day counts and failures |
| Client performance | FPS reports from players' browsers |

## 3. Site Settings (pages editable without a deploy)
`App\Filament\Pages\SiteSettings` stores values in the `site_settings` table and overrides `config/*.php`
at runtime. Tabs and sections:

- **Email:** sender address/name, reply-to, mail providers (keys, order, daily limits), news e-mails.
- **Captcha:** bot protection on registration and password reset (Turnstile, reCAPTCHA or none),
  accounts per network.
- **Payments:** NOWPayments (crypto) keys; cards and wallets: PayGate.to (tried first), Card2Crypto
  (fallback), payout wallet.
- **Resellers:** gift card shop rules and checks.
- **Community:** links in the website header, sharing news, Discord (app, bot, guild, roles,
  @everyone ping on news), Token giveaways.
- **Downloads:** the Windows launcher and Android app files, iPhone/iPad note.
- **Game:** game day and anti-bot limits, seasonal theme (by date / off / always), Market, Crew war,
  free Ninja Emblem trial, welcome gift, invite friends, activity feed.
- (The automation kill switch is on the System status page, not here.)

After changing `.env` (not Site Settings) on a server with cached config, run `php artisan optimize`.
