<?php

/*
 * Payment providers. Values can be overridden in the admin panel
 * (Settings → Site Settings → Payments); .env values are the fallback.
 * Players never see the providers' names: crypto is paid on our own page,
 * cards and wallets on the hosted page of the method they picked.
 */
return [

    'currency' => (string) env('PAYMENTS_CURRENCY', 'usd'),

    // Crypto: every coin of the NOWPayments account, paid on our own page.
    'nowpayments' => [
        'enabled'    => (bool) env('NOWPAYMENTS_ENABLED', false),
        'api_key'    => (string) env('NOWPAYMENTS_API_KEY', ''),
        'ipn_secret' => (string) env('NOWPAYMENTS_IPN_SECRET', ''),
        'sandbox'    => (bool) env('NOWPAYMENTS_SANDBOX', true),
    ],

    // Cards and wallets (PayPal, Apple Pay, Google Pay...) through the gateways below.
    'card' => [
        'enabled'          => (bool) env('CARD_PAYMENTS_ENABLED', false),
        'paused'           => false,  // admin: card methods off for a while, players see the notice
        'notice'           => '',     // admin: text of that notice (a default text is used when empty)
        'disabled_methods' => [],     // admin: methods switched off (App\Payments\CardMethods keys)
        'min_level'        => (int) env('CARD_MIN_LEVEL', 0),     // highest ninja level an account needs (0 = no limit)
        'daily_limit'      => (int) env('CARD_DAILY_LIMIT', 3),   // card orders per account per day (0 = no limit)
        'min_paid_percent' => 60,     // share of the price that must arrive after the provider's fees
        'timeout'          => 5,      // seconds before the next gateway is tried
    ],

    // Card gateways, tried in this order. No account needed: payouts go in USDC (Polygon) to the wallet.
    'gateways' => [
        'paygate' => [
            'label'    => 'PayGate.to',
            'enabled'  => (bool) env('PAYGATE_ENABLED', true),
            'wallet'   => (string) env('PAYGATE_WALLET', ''),
            'api'      => 'https://api.paygate.to',
            'checkout' => 'https://checkout.paygate.to',
            'status'   => 'https://api.paygate.to',
        ],
        'card2crypto' => [
            'label'    => 'Card2Crypto',
            'enabled'  => (bool) env('CARD2CRYPTO_ENABLED', true),
            'wallet'   => (string) env('CARD2CRYPTO_WALLET', ''),
            'api'      => 'https://api.card2crypto.org',
            'checkout' => 'https://pay.card2crypto.org',
            'status'   => 'https://card2crypto.org',
        ],
    ],

];
