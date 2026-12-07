# Security

## 1. Before you go live — checklist
- [ ] Generate your own secrets: `APP_KEY`, `PVP_INTERNAL_SECRET`, `CDN_PASS_SECRET`, database passwords.
      Nothing in this package is a working secret (`.env` files are not included).
- [ ] `APP_DEBUG=false`, `APP_ENV=production`.
- [ ] Choose a non-obvious `ADMIN_PATH`; give staff the lowest role they need.
- [ ] MySQL, pvp-server (3000) and socket-proxy (3010) listen on 127.0.0.1 only.
- [ ] The internal API (`/internal/*`) must only be reachable from localhost (it is, by middleware and the
      shared secret; keep nginx from exposing other vhosts).
- [ ] `ALLOWED_ORIGINS` lists only your own site.
- [ ] Captcha configured (Turnstile or reCAPTCHA) for sign-up and password reset.
- [ ] Backups running and tested (restore once).
- [ ] If you build a sealed client, keep `client/build/seal.json` private and stable.
- [ ] Create your own app-shell release key (`php artisan client:key`) and Android signing key if you
      ship the apps; never share them.

## 2. Server hardening used on the live server
- SSH key-only, no root login; `ufw` with only SSH open.
- No public web port: Cloudflare Tunnel to nginx on 127.0.0.1; the server IP is in no DNS record.
- Cloudflare: SSL Full (strict) with an Origin CA certificate; WAF custom rules (machine callbacks and the
  RSS feed allowed; challenge for hosting ASNs; interactive challenge for staff paths and Tor);
  rate limit; Turnstile. Payment callbacks and Discord interactions must not be challenged.
- nginx: HSTS, `X-Frame-Options SAMEORIGIN`, CSP `frame-ancestors 'self'`; denies dotfiles and
  `.py/.sh/.bak/.sql/.log/.env/.md`.
- Unattended security updates (04:40 UTC) with automatic reboot when required (05:00 UTC).
- Backups every 6 hours with a read-only MySQL user, 14 days kept.

## 3. Application security
- **AMF allow-list** (`App\Game\Amf\Registry`): only listed calls run, each with an access level
  (public / session / character). Payload, body and per-IP rate limits; per-account lock against double
  spending.
- **Signed requests and battle audit:** the client signs sensitive calls; every won PvE battle carries a
  signed flow log checked by `BattleAudit` (gear, owned jutsu, damage cap, speed). Mode `enforce`
  rejects only what a normal client cannot send; `observe` only records. Missing logs pay nothing but do
  not count toward a ban.
- **Anti-cheat** (`App\Support\AntiCheat`): weighted signals; a 24 h score ≥ `ANTICHEAT_BAN_SCORE` (9)
  gives graded bans (24 h, 7 days, permanent) with an appeal link. Staff are flagged, never auto-banned.
  `php artisan anticheat:audit` lists impossible account states.
- **Staff/developer items** can never be given, owned or equipped (`GameData::block()`).
- **Accounts:** sign-in log, new-browser e-mail, authenticator 2FA, honeypot, sign-up limits per IP and
  device, disposable e-mail domain list, removal of long-inactive accounts.
- **Admin panel:** role levels; delete/restore actions follow staff roles.
- **Game files:** `/cdn` needs a signed 24 h cookie; optional sealed client (encrypted code libraries,
  stripped debug names, per-host key) — this raises the effort to copy or modify the client, it does not
  make it impossible.
- **Payments:** IPN HMAC (NOWPayments) and RSA-signed callbacks (card gateways); orders are re-checked with
  the provider's API and delivered once.
- **Reseller codes** encrypted at rest (AES-256-GCM).
- **Discord interactions** verified with Ed25519.

## 4. History
The project started from an existing open-source Ninja Saga private server. An audit at the start
(October 2026) found one backdoor and six critical vulnerabilities in that code base; the server was
rewritten around the allow-list instead. Details of exploits that were fixed later are intentionally not
described.

## 5. Things to know
- The 3.3 client shows every server error as "lost connection"; error messages do not reach players.
- A new seal key (`--rekey on`) breaks open games until they reload.
- Rotating `APP_KEY` invalidates sessions and stored reseller codes.
- The test fixture `server/tests/Fixtures/paygate_test_private.pem` is a throwaway key for tests only.

## 6. Reporting problems
This release is not maintained by the original team. Report security problems to whoever runs the server
you are playing on.
