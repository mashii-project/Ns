# Discord and community systems

Code: `server/app/Social/`, `server/app/Giveaways/`, settings: `config/social.php` + Site Settings › Community.
No tokens, webhooks or IDs are included; everything is off until configured.

## 1. News to Discord (`Social.php`, `DiscordNews.php`)
- Job `social` (every minute) shares each published news post marked "share" (automatic event posts too)
  to the news channel through `DISCORD_NEWS_WEBHOOK`, once per post (`social_shares`).
- Full post text as an embed; optional `@everyone` ping (`DISCORD_NEWS_EVERYONE`, Site Settings toggle).
- Retries after 1 and 5 minutes; Discord "slow down" answers wait without using a try; the third failure
  becomes a dead letter `social:discord`.

## 2. Facebook Page
The direct Graph API integration was removed (Meta only shows posts of a reviewed app to everyone).
The Page is fed by **Zapier** reading `/news/rss.xml`. The Cloudflare WAF rule must let the RSS feed
through for machines.

## 3. Discord bot (`Discord.php`, `DiscordCommands.php`)
- Discord application with a bot (`DISCORD_APP_ID`, `DISCORD_PUBLIC_KEY`, `DISCORD_BOT_TOKEN`).
- Slash commands arrive at `POST /discord/interactions`, verified with Ed25519 (`DISCORD_PUBLIC_KEY`).
  Register them with `php artisan discord:commands`.
- Commands: `/status`, `/top`, `/events`, `/giveaway` (answered in the channel), `/link`, `/daily`,
  `/support` (answered privately). Times use Discord timestamps (each user's own time zone).

## 4. Account linking and roles (`DiscordLinks.php`)
- OAuth2 (`identify` + `guilds.join`, `DISCORD_CLIENT_SECRET`) from `/discord/link` → `/discord/callback`.
- Linking adds the player to the server (`DISCORD_GUILD_ID`) with the linked role (`DISCORD_LINKED_ROLE`)
  and, while their Ninja Emblem runs, the emblem role (`DISCORD_EMBLEM_ROLE`); pays a one-time link reward
  to their strongest ninja.
- Daily reward while linked and on the server (website button or `/daily`).
- Rewards are unique per game account and per Discord account (`discord_rewards`).
- Job `discord_roles` (hourly) adds/removes the emblem role.
- The in-game Discord button only appears once linking is configured.

## 5. Giveaways (`app/Giveaways/`)
- Job `giveaways` (every minute): a weekly automatic giveaway series; when due the bot posts a message
  with a **Join** button and a news post announces it; the entry count updates live; at the end the draw
  runs once in a locked transaction, prizes are mailed in game (Tokens, or a 7-day Ninja Emblem for the
  Emblem giveaway), and the bot names the winners.
- Staff-only draw rules exclude banned accounts, broken/changed Discord links, recent winners (and their
  device group), and keep only one entry per device group.
- Settings: `GIVEAWAYS_ENABLED`, `GIVEAWAYS_AUTO`, `GIVEAWAYS_EMBLEM`, `GIVEAWAYS_CHANNEL_ID`, `GIVEAWAYS_PING`.
- In-game Giveaway Center (separate): "?" mystery cards picked for each winner's level, drawn by job
  `giveaway`.

## 6. Other community features
- **Bug Bounty** (`/bug-bounty`, admin "Bug bounties", `config/bounty.php`): staff confirm a report and pay
  a one-time Token reward; a public Bug Hunters list.
- **Weekly Update** (admin "Weekly updates"): drafts the weekly post with the week's bug hunters, then
  `weekly_gift` gives the gift to active players in batches.
- **Invite friends**, **activity feed**, **leaderboards**, **season reports with appeals**.

## 7. Server setup guide
The original Discord/Facebook setup steps (channel list, roles, Community settings, Zapier) were written for
the live server in Turkish and are not part of this package; the settings above are what the code needs.
