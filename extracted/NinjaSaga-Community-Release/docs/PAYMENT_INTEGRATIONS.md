# Payment integrations

No keys, wallets or account data are included. Everything below is off until you configure it
(`NOWPAYMENTS_ENABLED=false`, `CARD_PAYMENTS_ENABLED=false`, `RESELLERS_ENABLED=false` by default).
Code: `server/app/Payments/`, `server/app/Resellers/`, settings: `config/payments.php` + Site Settings › Payments.

## 1. Order life cycle
1. The player picks a package in the Store (`token_packages`) and a method. An order row is created in
   `payment_orders` with the price, discount (store promotions are capped at 15% in total) and status.
2. The player pays on the provider's page (card) or on our own crypto page.
3. The provider calls back. The order is checked against the provider's **own API** before delivery.
4. `Fulfillment` delivers **exactly once**: tokens, Ninja Emblem, bonus items (by in-game mail); every
   delivery is a `token_ledger` row. Invite commission (5%) is paid from here.
5. Unpaid orders can be cancelled by the player; `payments:sweep` expires old card orders and fetches
   late crypto notices.

## 2. Crypto: NOWPayments (`NowPayments.php`, `CryptoCoins.php`)
- Our own payment page (amount, address, QR code, countdown, live status); the player never leaves the
  site and never sees the provider's branding.
- Coins: every coin enabled in the NOWPayments account; their logos are copied once, checked (no
  scripts, no external links) and served from `/store/coins/{code}.svg` (cookie-less, cacheable).
- Notifications: `POST /payments/nowpayments/ipn`, HMAC-signed with `NOWPAYMENTS_IPN_SECRET`; tokens are
  delivered only for a `finished` payment confirmed by NOWPayments' API.
- `NOWPAYMENTS_SANDBOX=true` by default.
- Crypto expiry is computed in the application's time zone (fixed in `a0a989b`).

## 3. Cards and wallets: PayGate.to → Card2Crypto (`CardGateway.php`, `CardPayments.php`)
- Both gateways use the same API on different hosts. No merchant account: payouts go in **USDC on
  Polygon** to a wallet set in the admin panel (`PAYGATE_WALLET` / `CARD2CRYPTO_WALLET`, or one wallet
  in the wizard).
- The order goes to the first gateway that answers; a gateway that fails or is slow "rests" for a minute
  and checkout goes to the next one without the player noticing.
- The player is sent to the hosted page of the method they chose (card, PayPal, Apple Pay, Google Pay…;
  the list comes from the gateway).
- Callback `GET /payments/card/{gateway}/callback` is verified (`PayGateSignature`, RSA public key in
  `server/resources/payments/paygate_callback_public_v1.pem`) and the order is delivered only for a
  settled payment of at least the price minus provider fees.
- Limits: `CARD_DAILY_LIMIT` (3 card orders a day), `CARD_MIN_LEVEL`. Site Settings can pause card
  payments with a notice.
- Every gateway call is timed and stored (`payment_health`) for the **Payment health** admin page;
  `payments:health` checks every provider every 5 minutes.

## 4. Gift card (reseller) shop (`app/Resellers/`)
- Players apply to become resellers; `Vetting` scores the application 0–100 (account age, play,
  purchases, clean record, shared networks): low scores are refused, high approved, the rest wait for staff.
- Approved resellers buy code stock in a cart without a minimum, with a discount by cards sold; staff
  discount codes add an extra percent; the total discount is capped at 40%. Stock can be paid by crypto
  or card.
- Codes are stored encrypted (`CodeVault`: AES-256-GCM with a key derived from `APP_KEY`, keyed hash
  for lookup) and only opened at delivery. Reseller chat, reports and an audit log are in the admin panel.
- **Note:** rotating `APP_KEY` makes stored reseller codes unreadable.

## 5. Removed integrations
Rewarble and the earlier BTCPay plan were removed/never shipped; there is no PayPal/Stripe merchant
integration of our own (wallets go through the card gateways).

## 6. Testing
`server/tests/Feature/CardPaymentsTest.php` signs callbacks with a throwaway test key in
`server/tests/Fixtures/` (not a real gateway key). Do not point a test server at real providers with
real money; use `NOWPAYMENTS_SANDBOX=true`.
