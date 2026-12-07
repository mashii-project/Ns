<?php

namespace App\Payments;

use App\Models\PaymentHealth;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;

/**
 * The coins players can pay with: every coin switched on in the NOWPayments account, with
 * its real logo. Logos are copied to our server once (checked: no scripts, no outside
 * links) and served from our own address, so the payment page never shows NOWPayments.
 */
final class CryptoCoins
{
    /** Shown first, in this order. */
    private const POPULAR = ['usdttrc20', 'btc', 'eth', 'usdterc20', 'usdtbsc', 'usdc', 'usdcmatic', 'ltc', 'trx', 'bnbbsc', 'sol', 'ton', 'doge', 'xrp', 'usdtsol', 'usdtmatic', 'usdtton', 'bch', 'matic', 'ada', 'dash', 'xmr'];

    /** Network codes as players know them. */
    private const NETWORKS = [
        'btc' => 'Bitcoin', 'eth' => 'Ethereum', 'trx' => 'Tron', 'bsc' => 'BNB Chain', 'matic' => 'Polygon',
        'sol' => 'Solana', 'ton' => 'TON', 'arbitrum' => 'Arbitrum', 'arb' => 'Arbitrum', 'op' => 'Optimism', 'optimism' => 'Optimism',
        'base' => 'Base', 'avaxc' => 'Avalanche C', 'avax' => 'Avalanche', 'ltc' => 'Litecoin', 'doge' => 'Dogecoin', 'xrp' => 'XRP Ledger',
        'bch' => 'Bitcoin Cash', 'ada' => 'Cardano', 'dash' => 'Dash', 'xmr' => 'Monero', 'algo' => 'Algorand', 'celo' => 'Celo',
        'near' => 'NEAR', 'xlm' => 'Stellar', 'dot' => 'Polkadot', 'atom' => 'Cosmos', 'kcc' => 'KuCoin Chain', 'zksync' => 'zkSync',
    ];

    /** Network endings of coin codes ("usdttrc20" is USDT on Tron). */
    private const SUFFIXES = ['trc20', 'erc20', 'bep20', 'bsc', 'matic', 'polygon', 'sol', 'arb', 'arbitrum', 'op', 'base', 'ton', 'algo', 'celo', 'avaxc', 'kcc', 'zksync', 'mainnet', 'near', 'xlm'];

    private const CACHE = 'crypto-coins';

    /**
     * code => [name, ticker, network (null when the coin is its own chain), extra_id (needs a memo),
     * logo (its path at NOWPayments)], popular coins first. Kept 6 hours; the last good list
     * while NOWPayments does not answer.
     *
     * @return array<string, array{name: string, ticker: string, network: ?string, extra_id: bool, logo: ?string}>
     */
    public static function all(): array
    {
        if (!NowPayments::enabled()) {
            return [];
        }
        $list = Cache::get(self::CACHE);
        if (is_array($list)) {
            return $list;
        }
        // While NOWPayments does not answer, pages use the last list instead of waiting each time.
        $last = (array) Cache::get(self::CACHE . ':last', []);

        return Cache::has(self::CACHE . ':wait') ? $last : (self::refresh() ?? $last);
    }

    public static function get(?string $code): ?array
    {
        return $code ? (self::all()[strtolower($code)] ?? null) : null;
    }

    /** "USDT" for usdttrc20: from the coin list, else from the code. */
    public static function ticker(string $code): string
    {
        $code = strtolower($code);

        return self::get($code)['ticker'] ?? self::tickerOf($code);
    }

    /** Reads the account's coins and their details from NOWPayments. Null when it does not answer. */
    public static function refresh(): ?array
    {
        $started = microtime(true);
        try {
            $selected = NowPayments::http(false)->timeout(8)->get('merchant/coins');
            $full = NowPayments::http(false)->timeout(8)->get('full-currencies');
        } catch (\Throwable $e) {
            PaymentHealth::note('nowpayments', false, (int) round((microtime(true) - $started) * 1000), 'coins: ' . $e->getMessage());
            Cache::put(self::CACHE . ':wait', true, 120);

            return null;
        }
        if (!$full->successful() || !is_array($full->json('currencies'))) {
            PaymentHealth::note('nowpayments', false, (int) round((microtime(true) - $started) * 1000), 'coins: HTTP ' . $full->status());
            Cache::put(self::CACHE . ':wait', true, 120);

            return null;
        }
        PaymentHealth::note('nowpayments', true, (int) round((microtime(true) - $started) * 1000));

        // The account's switched-on coins; every enabled coin when the account lists none.
        $on = array_map(fn ($c) => strtolower((string) $c), (array) $selected->json('selectedCurrencies'));
        $list = [];
        foreach ($full->json('currencies') as $c) {
            $code = strtolower((string) ($c['code'] ?? ''));
            if (!preg_match('/^[a-z0-9]{2,20}$/', $code) || (($c['enable'] ?? true) === false) || ($on !== [] && !in_array($code, $on, true))) {
                continue;
            }
            $network = strtolower((string) ($c['network'] ?? ''));
            $ticker = self::tickerOf($code);
            $list[$code] = [
                'name' => mb_substr(trim((string) ($c['name'] ?? '')) ?: strtoupper($ticker), 0, 40),
                'ticker' => strtoupper($ticker),
                'network' => $network !== '' && $network !== $code && $network !== $ticker ? (self::NETWORKS[$network] ?? strtoupper($network)) : null,
                'extra_id' => (bool) ($c['extra_id_exists'] ?? false),
                'logo' => is_string($c['logo_url'] ?? null) && str_starts_with($c['logo_url'], '/') ? $c['logo_url'] : null,
            ];
        }

        uksort($list, function (string $a, string $b) {
            $pa = array_search($a, self::POPULAR, true);
            $pb = array_search($b, self::POPULAR, true);

            return [$pa === false ? 999 : $pa, $a] <=> [$pb === false ? 999 : $pb, $b];
        });

        if ($list !== []) {
            Cache::put(self::CACHE, $list, 6 * 3600);
            Cache::put(self::CACHE . ':last', $list, 30 * 86400);
        }

        return $list;
    }

    private static function tickerOf(string $code): string
    {
        foreach (self::SUFFIXES as $suffix) {
            if (str_ends_with($code, $suffix) && strlen($code) - strlen($suffix) >= 2) {
                return substr($code, 0, -strlen($suffix));
            }
        }

        return $code;
    }

    /**
     * The coin's logo as SVG: our checked copy, fetched from NOWPayments the first time.
     * A plain badge with the ticker when there is none.
     */
    public static function logo(string $code): string
    {
        $code = strtolower($code);
        $path = "coins/$code.svg";
        $disk = Storage::disk('local');
        if ($disk->exists($path)) {
            return (string) $disk->get($path);
        }

        $coin = self::get($code);
        $svg = null;
        if ($coin !== null && !Cache::has("coin-logo-miss:$code")) {
            try {
                $response = Http::timeout(8)->get('https://nowpayments.io' . ($coin['logo'] ?? "/images/coins/$code.svg"));
                $svg = $response->successful() ? self::clean((string) $response->body()) : null;
            } catch (\Throwable) {
                $svg = null;
            }
            if ($svg !== null) {
                $disk->put($path, $svg);
            } else {
                Cache::put("coin-logo-miss:$code", true, 3600);
            }
        }

        return $svg ?? self::badge($coin['ticker'] ?? strtoupper(self::tickerOf($code)));
    }

    /** True once our checked copy of the coin's logo is kept (logo() makes it). */
    public static function hasLogo(string $code): bool
    {
        return Storage::disk('local')->exists('coins/' . strtolower($code) . '.svg');
    }

    /** An outside SVG is kept only without scripts, event handlers or links to other places. */
    public static function clean(string $svg): ?string
    {
        $svg = trim($svg);
        if (strlen($svg) > 200_000 || !preg_match('/^(<\?xml[^>]*>\s*)?<svg[\s>]/i', $svg)) {
            return null;
        }
        if (preg_match('/<\s*(script|foreignObject|iframe|object|embed|handler|animate|set)\b|\bon[a-z]+\s*=|javascript:|<!ENTITY|<!DOCTYPE/i', $svg)) {
            return null;
        }
        // Links may only point inside the file or carry an embedded picture.
        if (preg_match_all('/\bhref\s*=\s*["\']([^"\']*)["\']/i', $svg, $m)) {
            foreach ($m[1] as $href) {
                if (!str_starts_with($href, '#') && !preg_match('#^data:image/(png|jpe?g|gif|webp);base64,#i', $href)) {
                    return null;
                }
            }
        }
        if (preg_match('/url\(\s*["\']?(?!#)/i', $svg)) {
            return null;
        }

        return $svg;
    }

    private static function badge(string $ticker): string
    {
        $t = e(mb_substr($ticker, 0, 4));
        $size = mb_strlen($t) > 3 ? 13 : 16;

        return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><circle cx="24" cy="24" r="23" fill="#2a1a3d" stroke="#8a5cc4" stroke-width="2"/>'
            . '<text x="24" y="29.5" text-anchor="middle" font-family="Arial,sans-serif" font-weight="700" font-size="' . $size . '" fill="#e9dcff">' . $t . '</text></svg>';
    }
}
