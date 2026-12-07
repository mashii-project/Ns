# Product

<!-- impeccable:product-schema 1 -->

> Written from the owner's brief in chat (2026-10-03/04). The owner asked to proceed without a
> further interview; items marked *(inferred)* are assumptions to confirm later.

## Platform

web

## Stack

Laravel 12 (Blade + Livewire 3, already bundled with Filament 4) served by Nginx + PHP-FPM, MySQL,
Redis in production. No front-end build step is required for the public site *(delegated:
hand-written CSS and small vanilla/Alpine-style scripts keep the site independent of a Node build)*.

## Users

- **Players** of a Ninja Saga / Ninja Sage style turn-based ninja RPG: returning fans of the
  original Flash-era game and its successors, mostly playing on PC browsers, the desktop client
  and Android phones (old 32-bit and new 64-bit devices). They come to the site to register,
  download or play, top up, check rankings, claim activity rewards and get support.
- **Staff** (support, moderators, admins): run the server from the Filament admin panel. An admin
  who signs in on the website must reach the admin panel directly from the same account.

## Product Purpose

genjutsu.cc is a community PvP private server. The website is the front door and the player's
account hub: it explains the server, gets people into the game (web via Ruffle, desktop client,
Android APKs), shows live competitive standings, and handles the account, store and support.
Success: visitors register and start playing within minutes; players return for seasons, rankings
and events; payments are trustworthy.

## Positioning

A PvP-focused server with seasonal competition (PvP ladder, PvE/co-op seasons, clan wars, crew
castles) on a hardened, cheat-resistant backend. *(inferred)* The owner wants quality equal to or
better than ninjazenshin.online while looking clearly different from it.

## Operating Context

- Server time is shown in the game time zone (GAME_TIMEZONE, currently UTC+8) because seasons,
  daily resets and events are scheduled on it.
- Seasons and rounds with countdowns: PvE/co-op season rounds, PvP seasons, clan seasons, clan war
  results archive.
- Payments: NOWPayments (crypto, automatic via IPN) and Rewarble gift-card codes approved manually
  by staff in the admin panel. Store sells tokens, Ninja Emblem (premium membership) and limited
  packages.
- Activity feed of player achievements with small claimable rewards (daily claim limit).
- Friends and invite links that reward referrals; support tickets with staff replies.

## Capabilities and Constraints

- Game data lives in the existing Laravel app (characters, clans, crews, PvP stats, seasons).
- Accounts are created on the website only (captcha + e-mail verification); in-game registration
  is disabled for security.
- Staff roles: player, support, moderator, admin, superadmin; the admin panel requires 2FA.
- Languages: English first, Turkish second *(inferred)*.
- Undecided: final domain/hosting (local testing first, then OVH VDS), logo and key art (to be
  designed), prices of store packages, reseller program.

## Brand Commitments

- Name: **Genjutsu** (genjutsu.cc). Theme: illusion techniques. Owner's binding direction: a dark
  theme in black with purple (or black with red), original, not a copy of Ninja Zenshin.
- Disclaimer required on every page: not affiliated with Emagist, Ninja Saga or Ninja Sage.

## Evidence on Hand

- Real game data in the database (items, skills, pets, missions, clans, seasons) and real game
  art inside the client SWFs.
- No logo, key art, screenshots, testimonials, player counts or press exist yet. Do not invent
  player numbers, reviews or prices; use clearly marked placeholders.

## Product Principles

1. Get a visitor into the game fast: register, download or play is never more than one step away.
2. Competition is the heartbeat: seasons, ranks and countdowns are always visible and live.
3. Trust before money: transparent store, clear payment states, visible support.
4. Every player-facing number comes from the server, never from the page.

## Accessibility & Inclusion

Readable on low-end Android phones and old PCs; works without WebGL for the site itself; keyboard
and screen-reader friendly forms.
