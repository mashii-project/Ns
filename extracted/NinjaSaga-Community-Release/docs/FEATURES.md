# Features

Everything listed here exists in the code of this release and ran on the live server (genjutsu.cc,
16 November – early December 2026) unless marked otherwise. Problems that are known are in
[KNOWN_ISSUES.md](KNOWN_ISSUES.md); "exists" does not mean "bug-free".

## 1. Game (Ninja Saga 3.3 client)

### 1.1 Core 3.3 systems (server-side implementations)
Implemented as AMF services in `server/app/Game/Services/` (one class per client service):

- Accounts and characters: login, character creation (`CharacterDAO`), several ninjas per account
  (extra slots with the Ninja Emblem), reset, profile, visit friend, friends and requests.
- Missions (S-level missions, mission room), daily missions, daily tasks, daily stamp, daily rewards,
  daily boss, academy, stat training, SS training, talents, senjutsu (sage mode), tailed-beast pets.
- Gear, style shop (hair/costumes), shop, forge, pets (incl. pet XP share), mail box, gift codes,
  achievements, scratch cards, lucky spin, wishing tree, monthly package, special deals/rewards.
- Rank exams (Chunin, Jounin, Special Jounin, Ninja Tutor) including the exam mini games.
- Clans: clan management, clan buildings, clan war, clan seasons.
- Hunting House, Eudemon Garden, Kage events, Halloween / Father's Day 2015 / Football 2018 and other
  3.3 event services.
- NPC recruit (party), invites, telemetry.

### 1.2 Ported from Ninja Sage
Content and screens that 3.3 never had, converted into the 3.3 client (`client/ns-port/`, inventory in
`docs/ninja-sage-port/INVENTORY.md`): about 1,500 costumes, 1,000 hair styles, 660 weapons, 490 jutsu,
53 pets, 133 enemies (with Ninja Sage's enemy AI), plus these panels (`server/app/Game/Ui/Panels/`):

Arena League, Arena Preset, Arena Statistic, Blacksmith, Chunin Packages, Contest Shop, **Crew**
(crews, members, buildings, stamina, castle war, season rewards, crew shop, mini game), Daily Gacha,
Divine Tree, Dragon Gacha, Dragon Hunt, Encyclopedia, Event Hub, Event Packages, Exotic Packages,
Fukubukuro, Giveaway Center, Justice Badge, Jutsu Market, **Market** (player-to-player listings),
Mission Spin, Monster Hunter, NS Packages, Pet Combination, Pet Villa, Redeem Ticket, Season Event,
**Seasonal Pass** (50 tiers, Free / Ninja Emblem / Emblem+ rows), Token Spending milestones,
Wall of Fame, Welcome Login.

Rule used throughout: ported features use Ninja Sage's own screens and the client's left-side event
icons, not newly drawn windows.

### 1.3 Live multiplayer (pvp-server)
- **Arena** (live PvP) from level 10, quick match with a widening level window, Arena seasons
  (League) with rewards.
- **Cooperative Hunting** (PvE together) with seasons and leaderboards.
- **In-game chat** and friend messages.
- Server-side battle engine generated from the client's own battle code.

### 1.4 Events and seasons
- **Event Calendar** (`game_events` table, seeded from `config/events.php`): events, sales and seasons
  move through scheduled → active → closing → ended → rewarded automatically, each with an optional
  news post when it starts. Calendar API at `/api/events/calendar`, page `/events`.
- Seasonal looks driven by the calendar: **Christmas Village** (snow, roof snow, lights, music;
  1 December – 6 January) and **Halloween Village** (1 October – 7 November).
- Seasonal music with an in-game Music button.
- **Season audits** for PvE, PvP and clan seasons: standings are frozen, checked against weighted rules
  for 24 hours with a public report and appeals, then the top 30 are paid by in-game mail.
- Weekend Double XP.

### 1.5 Game administration tools
- Maintenance switch: `php artisan game:maintenance on|off [--message=] [--allow=<user id>]` closes the
  game with a notice while the website stays open; listed staff can still play.
- Client update notice: open games ask for a refresh after a new client build.
- FPS/performance reports from players (`POST /play/perf`, admin "Client performance" list).

## 2. Website (`server/resources/views/site/`)
- Home, News (with RSS feed), Events calendar, PvE and PvP leaderboards, Clans, Clan War, Giveaways,
  Season check (audit reports), Bug Bounty / Bug Hunters page, Download page, Terms, Discord link.
- Player panel: account settings, two-factor sign-in (authenticator), sign-in history, news e-mail
  setting, Discord linking and daily reward, invite link, support tickets.
- Two designs: v1 and **v2 "Village Board"** (`SITE_DESIGN=v2`): single header bar, account menu,
  phone drawer.
- Game pages: `/play` (in the site) and `/play/full` (full window); phones start Ruffle on WebGL.
- PWA manifest, service worker and offline page; sitemap and robots.txt.

## 3. Webshop (Store)
- Token packages, Ninja Emblem, Emblem+, monthly packages with an item choice, first top-up bonus,
  sales; total promotion capped at 15%.
- Checkout with crypto (own payment page) or cards/wallets through hosted gateways with failover, see
  [PAYMENT_INTEGRATIONS.md](PAYMENT_INTEGRATIONS.md). Players can cancel unpaid orders.
- **Gift card (reseller) shop:** approved resellers buy code stock in bulk at tiered discounts, codes
  are stored encrypted, staff discount codes (total discount capped at 40%), reseller chat and reports.
- Delivery is exactly once and always written to the token ledger.

## 4. Community and retention
- Invite friends: 2,500 Tokens to both players when the invited ninja reaches level 20 (after a 24-hour
  fair-play check) and 5% of the tokens the invited player buys.
- Free 7-day Ninja Emblem trial offered by the game's own trial popup.
- Welcome gift, welcome e-mail.
- Discord bot, account linking, roles, daily reward, Token and Ninja Emblem giveaways
  ([DISCORD_AND_COMMUNITY.md](DISCORD_AND_COMMUNITY.md)).
- News to Discord in full and to a Facebook Page through the RSS feed.
- **Bug Bounty**: confirmed reports pay a one-time Token reward (3,000 – 10,000), public Bug Hunters list.
- **Weekly Update** tool: writes the weekly news post, lists the week's bug hunters and gives a gift to
  active players in batches.
- Activity feed (level-ups, promotions, Arena wins).

## 5. Admin panel
Filament panel with 31 resources and 5 pages; see [ADMIN_PANEL.md](ADMIN_PANEL.md).

## 6. Automation
21 scheduled jobs run through one logged, retried, watched framework; see [AUTOMATIONS.md](AUTOMATIONS.md).

## 7. Security
Anti-cheat signals and graded bans, signed battle-log audit, AMF allow-list, rate limits, CDN pass,
optional sealed client, 2FA, Cloudflare Tunnel setup; see [SECURITY.md](SECURITY.md).

## 8. Apps
- Windows launcher and Android app (`tools/app-shells/`): thin shells that open the website, with
  signed update checks (`/api/client/version`). They are wrappers, **not** native game clients.
- No native PC or mobile game client exists or is planned in this project.

## 9. Installer
A web install wizard (`/install`, unlocked with a code from `php artisan install:code`): server check,
website, databases, admin account, game services, e-mail, payments, sign-up protection, install. It
writes all three `.env` files, runs migrations, seeds the calendar and store, creates the super-admin.

## 10. Tests and test tools
- `server/tests/`: PHPUnit feature/unit tests (SQLite in memory).
- `tools/amf/`: AMF test suites and a coverage check against a running server.
- `tools/e2e/`: browser tests driving Ruffle in headless Edge (Puppeteer), site crawler.
- `tools/pvp/`: Arena and Hunting test clients.
