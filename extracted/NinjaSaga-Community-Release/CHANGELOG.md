# Changelog

Dates are commit dates from the project's history (2026). There were no version numbers; the
Community Release is the final state. Earlier work (4 – 27 October 2026, the first repository) is
summarised in one line because its commits are not part of the main history.

## Community Release — 2026-12-06
- Final source release. Development ended. Secrets, player data and private documents removed;
  documentation written for self-hosting. No game fixes were made for the release.
- Packaging only: empty `server/storage/framework` folders added; local absolute paths replaced by
  `C:/Genjutsu`; real player names in tests replaced.

## 30 November
- Seasonal Pass (Winter/Spring/Summer/Autumn, 50 tiers, Free/Emblem/Emblem+), Emblem+ in the Store.
- Seasonal looks from the Event Calendar: Christmas Village (snow, roof snow, lights) and Halloween
  Village, announced on the website when they start.
- Website design v2 ("Village Board") behind `SITE_DESIGN=v2`.
- Exam mini games no longer disconnect on token purchases; mini game taps work again.
- Taijutsu tooltips show the HP cost; battle audit false alarms fixed (exam stages, recruited friends).
- Discord news ping `@everyone` (toggle).

## 29 November
- Bug Bounty (one-time Token rewards, Bug Hunters page) and the Weekly Update tool.
- Invite friends: 2,500 Tokens each at level 20 after a 24-hour check; welcome e-mail.
- Gacha prices follow Ninja Sage's ratios; NPC hire never disconnects.
- Admin panel: delete/restore follow staff roles.

## 21 – 23 November
- Game maintenance switch; staff/developer gear blocked everywhere.
- Battle audit of every won PvE battle (signed flow log), enforced from 23 November.
- PHP 8.6 with Laravel 13.43, Filament 4.17, Livewire 3, PHPUnit 12.
- Phones start Ruffle on WebGL; security headers; unattended server updates.
- Resellers became a gift card shop; Giveaway Center mystery cards; weekly Discord Emblem giveaway;
  rank exam promotion packages; seasonal music; Material Markets.
- News to Discord and Facebook in full; personal Discord DMs.
- Free Tokens (second currency) introduced 14 November and retired 21 November.

## 16 November — live launch
- Deploy templates: Cloudflare Tunnel, nginx on 127.0.0.1, backups every 6 hours.
- Facebook Page through the RSS feed (Graph API posting removed).
- Live fixes: crypto expiry time zone, cacheable coin logos, starter packages at install, Arena/chat
  address from `APP_URL`.

## 12 – 15 November
- Release protection: sealed client core and panels, stripped debug names, signed `/cdn` cookie.
- Install wizard; release package script; Windows launcher and Android app shells with signed updates.
- Free 7-day Ninja Emblem trial; Senjutsu fixes; community kit for Discord/Facebook.
- Final verification before launch (318 server tests, AMF + PvP suites, 109 site pages).

## 7 – 11 November
- Player Market; free HTTP mail providers.
- Crew (Ninja Sage): crews, buildings, castle war, seasons, shop, mini game; Ninja Sage enemy AI.
- Encyclopedia, Redeem Ticket, Arena Statistic, Arena Preset, anniversary extras; asset audit, icons.

## 1 – 2 November
- Payments overhaul: card gateways with failover, own crypto page, health screen; store promotions
  capped at 15%; resellers; profile photos.
- Automation framework (logged, retried jobs, dead letters, watchdog, System status).
- Event state machine and Event Calendar; season audits with appeals; anti-cheat signals and graded bans.
- Account security (sign-in log, alerts, authenticator reset, bot guards, inactive accounts).
- Mail providers with failover and news e-mails; Discord news, bot, linking, roles.
- Pet Villa, Pet Combination, Blacksmith on Ninja Sage screens.

## 27 – 31 October
- Main history begins (checkpoint of ~11,000 files): Ninja Sage seasonal events (Monster Hunter,
  Divine Tree, Easter, Anniversary, World Master Games, Ramadhan), Ninja Sage packages and shops.

## 4 – 27 October (first repository)
- Analysis of an existing Ninja Saga private server code base (one backdoor and six critical holes
  found), new Laravel server around an AMF allow-list, the Ninja Sage content port begins.
