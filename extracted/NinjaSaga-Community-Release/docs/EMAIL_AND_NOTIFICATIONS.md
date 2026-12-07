# E-mail and notifications

Code: `server/app/Mailing/`, `server/app/Mail/`, settings: `config/mailing.php` + Site Settings › Email.

## 1. Mail providers with failover (`Providers.php`, `ProviderTransport.php`)
Laravel's mailer `providers` sends through outside HTTP APIs, tried in order:

| Provider | Class | Variables |
|---|---|---|
| Brevo | `BrevoProvider` | `BREVO_ENABLED`, `BREVO_API_KEY` |
| Mailjet | `MailjetProvider` | `MAILJET_ENABLED`, `MAILJET_API_KEY`, `MAILJET_SECRET_KEY` |
| Resend | `ResendProvider` | `RESEND_ENABLED`, `RESEND_API_KEY` |
| SendPulse | `SendPulseProvider` | `SENDPULSE_ENABLED`, `SENDPULSE_CLIENT_ID`, `SENDPULSE_CLIENT_SECRET` |
| SMTP relay | `SmtpProvider` | `MAIL_SMTP_PROVIDER` + standard `MAIL_*` |

- A provider that fails `mailing.breaker.failures` times in a row rests for `breaker.minutes`.
- A provider that reached its daily (free plan) limit is skipped until the next day; news e-mails leave a
  reserve for account e-mails.
- Sends and failures are counted per day (`mail_provider_days`) → admin page **Mail**.
- HTTP APIs were chosen because hosts often block SMTP and because the server's IP then never appears in
  e-mail headers. Mailtrap, SMTPfast and Cloudflare Email were tried and removed.
- Local development: Mailpit (SMTP `127.0.0.1:1026`, UI `http://127.0.0.1:8026`).

## 2. Account e-mails
Verification, password reset (also via authenticator), sign-in from a new browser, welcome e-mail after
the first verification, inactive-account warnings, notices about Emblem trials.

## 3. News e-mails (`Newsletter.php`)
- Players opt in (sign-up box or Settings) and opt out with one click
  (`/news-mail/off/{user}/{token}`, RFC 8058 List-Unsubscribe).
- A post marked "right away" is e-mailed as soon as it is published; the rest of the day's posts go out
  as one digest at `mailing.newsletter.hour`.
- Sent in batches per minute in user-id order, so an interrupted run never e-mails anyone twice.
- Bounces and spam reports from provider webhooks (`POST /mail/events/{provider}/{token}`) remove the
  address.

## 4. Other notification channels
- **In-game mail** (character mailbox): rewards, refunds, season payouts, Market returns, bug bounty
  rewards, gifts.
- **Discord DMs** to linked players (`Discord::dmUser/dmCharacter`, at most 10 an hour per player):
  wins, rewards, refunds.
- **Discord news channel** and **Facebook Page via RSS** — see
  [DISCORD_AND_COMMUNITY.md](DISCORD_AND_COMMUNITY.md).
- **Website**: news posts, the client update bar on open game pages, the activity feed.
