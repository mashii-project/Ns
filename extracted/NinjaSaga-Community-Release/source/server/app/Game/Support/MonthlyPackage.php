<?php

namespace App\Game\Support;

use App\Game\Events\Calendar;
use App\Models\Character;
use App\Models\PaymentOrder;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * The monthly packages of the Ninja Association claim popup (popup_4th_claim_code*).
 * Each package has its own popup SWF and AMF method; the popup shows a fixed reward
 * list, so the rewards here match it item for item (male / female sets). Every qualifying
 * purchase is one claim. The buyer chooses the package and how it arrives at the Store checkout
 * (a "pick"): by in-game mail, or claimed in the game, where the map's Package button opens the
 * chosen package's own popup. Claims without a choice (reseller codes, older orders) are chosen
 * on the Store page or used on the month's package in the game. A character gets each package
 * once, ever.
 */
final class MonthlyPackage
{
    /** key => [AMF method, popup SWF, name, male rewards, female rewards] */
    public const PACKAGES = [
        'valentine' => ['claimValentinePackage', 'popup_4th_claim_code', 'Valentine Package',
            ['set1564', 'wpn966', 'hair491', 'back407', 'skill794', 'pet146'], ['set1565', 'wpn966', 'hair492', 'back407', 'skill794', 'pet146']],
        'march' => ['claimMarchPackage', 'popup_4th_claim_code_p2', 'March Package',
            ['set2124', 'wpn1081', 'hair647', 'back778', 'skill614', 'pet141'], ['set2125', 'wpn1081', 'hair648', 'back778', 'skill614', 'pet141']],
        'easter' => ['claimEasterPackage', 'popup_4th_claim_code_p3', 'Easter Package',
            ['set2264', 'wpn1379', 'hair691', 'back623', 'skill916', 'pet131'], ['set2265', 'wpn1379', 'hair692', 'back623', 'skill916', 'pet131']],
        'april' => ['claimAprilPackage', 'popup_4th_claim_code_p4', 'April Package',
            ['set1190', 'wpn819', 'hair331', 'back292', 'skill737', 'pet149'], ['set1191', 'wpn819', 'hair332', 'back292', 'skill737', 'pet149']],
        'may' => ['claimMayPackage', 'popup_4th_claim_code_p5', 'May Package',
            ['set2362', 'wpn1082', 'hair731', 'back668', 'skill815', 'pet86'], ['set2363', 'wpn1082', 'hair732', 'back668', 'skill815', 'pet86']],
        'sakura' => ['claimSakuraPackage', 'popup_4th_claim_code_p6', 'Sakura Package',
            ['set2146', 'wpn1426', 'hair653', 'back491', 'skill5016', 'pet92'], ['set2147', 'wpn1426', 'hair654', 'back491', 'skill5016', 'pet92']],
        'june' => ['claimJunePackage', 'popup_4th_claim_code_p7', 'June Package',
            ['set2122', 'wpn1288', 'hair645', 'back569', 'skill691', 'pet74'], ['set2123', 'wpn1288', 'hair646', 'back569', 'skill691', 'pet74']],
        'august' => ['claimAugustPackage', 'popup_4th_claim_code_p8', 'August Package',
            ['set2248', 'wpn1343', 'hair683', 'back557', 'skill719', 'pet71'], ['set2249', 'wpn1343', 'hair684', 'back557', 'skill719', 'pet71']],
        'soccer' => ['claimSoccerPackage', 'popup_4th_claim_code_p9', 'Soccer Package',
            ['set1774', 'wpn1436', 'hair655', 'back555', 'skill559', 'pet214'], ['set1775', 'wpn1436', 'hair656', 'back555', 'skill559', 'pet214']],
        'july' => ['claimJulyPackage', 'popup_4th_claim_code_p10', 'July Package',
            ['set2188', 'wpn1117', 'hair187', 'back529', 'skill541', 'pet73'], ['set2189', 'wpn1117', 'hair120', 'back529', 'skill541', 'pet73']],
        'patriot' => ['claimPatriotPackage', 'popup_4th_claim_code_p11', 'Patriot Package',
            ['set1430', 'wpn1109', 'hair429', 'back427', 'skill896', 'pet205'], ['set1431', 'wpn1109', 'hair430', 'back427', 'skill896', 'pet205']],
        'magic' => ['claimMagicPackage', 'popup_4th_claim_code_p15', 'Magic Package',
            ['set2424', 'wpn1502', 'hair765', 'back688', 'skill914', 'pet157'], ['set2425', 'wpn1502', 'hair766', 'back688', 'skill914', 'pet157']],
        'september' => ['claimSeptemberPackage', 'popup_4th_claim_code_p16', 'September Package',
            ['set2218', 'wpn1342', 'hair679', 'back606', 'skill703', 'pet68'], ['set2219', 'wpn1342', 'hair680', 'back606', 'skill703', 'pet68']],
        'spooky' => ['claimSpookyPackage', 'popup_4th_claim_code_p17', 'Spooky Package',
            ['set2202', 'wpn1329', 'hair671', 'back601', 'skill721', 'pet67'], ['set2203', 'wpn1329', 'hair672', 'back601', 'skill721', 'pet67']],
    ];

    public const NO_CLAIM = 'You do not have a claim for this package.';   // the popup opens the store on this

    /** Popup class of every package SWF. */
    public const POPUP_CLASS = 'ninjasaga.linkage.Anni4_ClaimCode';

    public const DELIVERY_GAME = 'game';   // claimed in the game with the Package button
    public const DELIVERY_MAIL = 'mail';   // sent by in-game mail

    /**
     * The featured package now: ['key', 'name', 'panel', 'start', 'end'] (game time zone).
     * A running "monthly_package" event wins over the month's default: its params.package,
     * else the first of its params.packages.
     */
    public static function current(?CarbonImmutable $at = null): array
    {
        $at ??= Calendar::now();
        $event = Calendar::current('monthly_package', $at);
        $key = (string) ($event['params']['package'] ?? '');
        $list = self::valid($event['params']['packages'] ?? []);
        if ($event && (isset(self::PACKAGES[$key]) || $list)) {
            $key = isset(self::PACKAGES[$key]) ? $key : $list[0];
            $start = $event['start'];
            $end = $event['end'] ?? $at->endOfMonth()->addSecond();
        } else {
            $key = (string) (config('game.monthly_package.months')[$at->month] ?? 'valentine');
            $start = $at->startOfMonth();
            $end = $start->addMonth();
        }

        return ['key' => $key, 'name' => self::PACKAGES[$key][2], 'panel' => self::PACKAGES[$key][1], 'start' => $start, 'end' => $end];
    }

    /**
     * Keys a buyer may choose from now, the featured one first: the running event's
     * params.packages, else config choices ('all', or N = the featured one and the next
     * N-1 of the months order).
     */
    public static function offered(?CarbonImmutable $at = null): array
    {
        $at ??= Calendar::now();
        $featured = self::current($at)['key'];
        $keys = self::valid(Calendar::current('monthly_package', $at)['params']['packages'] ?? []);
        if (!$keys) {
            $months = (array) config('game.monthly_package.months');
            $order = [];
            for ($i = 0; $i < 12; $i++) {
                $order[] = (string) ($months[($at->month - 1 + $i) % 12 + 1] ?? '');
            }
            $keys = self::valid([$featured, ...$order, ...array_keys(self::PACKAGES)]);
            $choices = config('game.monthly_package.choices', 'all');
            if (is_numeric($choices)) {
                $keys = array_slice($keys, 0, max(1, (int) $choices));
            }
        }

        return array_values(array_unique([$featured, ...$keys]));
    }

    /** Known package keys of a list, in order, once each. */
    private static function valid(mixed $keys): array
    {
        return array_values(array_unique(array_filter(array_map('strval', (array) $keys), fn ($k) => isset(self::PACKAGES[$k]))));
    }

    /**
     * Claims the account bought inside the period: every delivered store purchase of a
     * Ninja Emblem or of a package with at least min_tokens tokens counts once, and so does
     * every such reseller code the account redeemed.
     */
    public static function claimsBought(User $user, CarbonImmutable $start, CarbonImmutable $end): int
    {
        $tz = config('app.timezone');
        $from = $start->setTimezone($tz)->format('Y-m-d H:i:s');
        $to = $end->setTimezone($tz)->format('Y-m-d H:i:s');
        $qualifies = fn ($q) => $q->where('grants_emblem', true)->orWhere('tokens', '>=', (int) config('game.monthly_package.min_tokens'));

        return PaymentOrder::where('user_id', $user->id)
            ->where('status', PaymentOrder::STATUS_COMPLETED)
            ->where('credited_at', '>=', $from)
            ->where('credited_at', '<', $to)
            ->where($qualifies)
            ->count()
            + \App\Models\ResellerCode::where('buyer_id', $user->id)
                ->where('redeemed_at', '>=', $from)
                ->where('redeemed_at', '<', $to)
                ->whereHas('package', $qualifies)   // the card's own package (a cart has several)
                ->count();
    }

    /** Claims of the account already used on its characters in the period, any package. */
    public static function claimsUsed(User $user, CarbonImmutable $start): int
    {
        return GameDb::table('monthly_package_claims')
            ->where(['user_id' => $user->id, 'period' => $start->format('Y-m-d')])->count();
    }

    /** Unused claims of the account in the period of $now (a current() result). */
    public static function claimsLeft(User $user, ?array $now = null): int
    {
        $now ??= self::current();

        return max(0, self::claimsBought($user, $now['start'], $now['end']) - self::claimsUsed($user, $now['start']));
    }

    /** A character gets each package once, ever. */
    public static function claimedBy(Character $c, string $key): bool
    {
        return GameDb::table('monthly_package_claims')->where(['character_id' => $c->id, 'package' => $key])->exists();
    }

    /** Keys of the packages the character has. */
    public static function claimedKeys(Character $c): array
    {
        return GameDb::table('monthly_package_claims')->where('character_id', $c->id)->pluck('package')->all();
    }

    /** Does a purchase with these tokens (or a Ninja Emblem) give a claim? */
    public static function qualifies(int $tokens, bool $emblem): bool
    {
        return $emblem || $tokens >= (int) config('game.monthly_package.min_tokens');
    }

    /** The account's chosen packages that still wait to be claimed in the game, oldest first. */
    public static function pending(User $user): \Illuminate\Support\Collection
    {
        return GameDb::table('monthly_package_picks')->where('user_id', $user->id)->whereNull('claim_id')->orderBy('id')->get();
    }

    /** Claims of the period of $now (a current() result) the buyer has not chosen a package for. */
    public static function unassigned(User $user, ?array $now = null): int
    {
        $now ??= self::current();
        $waiting = GameDb::table('monthly_package_picks')
            ->where(['user_id' => $user->id, 'period' => $now['start']->format('Y-m-d')])->whereNull('claim_id')->count();

        return max(0, self::claimsLeft($user, $now) - $waiting);
    }

    /**
     * The package the map's Package button opens for this ninja: the oldest chosen package
     * it does not have yet, else the month's package.
     */
    public static function openFor(Character $c, User $user): string
    {
        $owned = self::claimedKeys($c);
        foreach (self::pending($user) as $pick) {
            if (isset(self::PACKAGES[$pick->package]) && !in_array($pick->package, $owned, true)) {
                return $pick->package;
            }
        }

        return self::current()['key'];
    }

    /** "New!" on the Package button: a package this ninja can claim right now. */
    public static function waiting(Character $c, User $user): bool
    {
        $owned = self::claimedKeys($c);
        foreach (self::pending($user) as $pick) {
            if (!in_array($pick->package, $owned, true)) {
                return true;
            }
        }
        $now = self::current();

        return !in_array($now['key'], $owned, true) && self::unassigned($user, $now) > 0;
    }

    /** The pick of a Store order, or null. */
    public static function pickOfOrder(int $orderId): ?object
    {
        return GameDb::table('monthly_package_picks')->where('payment_order_id', $orderId)->first();
    }

    /**
     * Records the buyer's choice for one bought claim and, for mail, sends the package to $to.
     * $orderId: the delivered Store order the claim comes from (one pick per order); null = one
     * of the account's claims without a choice. Returns 'mailed', 'waiting' (to be claimed in the
     * game; also when the mail could not be sent: no such ninja, or it has the package), or null
     * when there is nothing to choose for or the package is not offered.
     */
    public static function choose(User $user, string $key, string $delivery, ?Character $to = null, ?int $orderId = null): ?string
    {
        $now = self::current();
        if (!in_array($key, self::offered(), true)) {
            return null;
        }
        $mail = $delivery === self::DELIVERY_MAIL && $to !== null && (int) $to->user_id === (int) $user->id;
        $period = $now['start']->format('Y-m-d');

        try {
            return GameDb::transaction(function () use ($user, $key, $now, $period, $mail, $to, $orderId) {
                // the account's claims and picks under a lock, in the order the in-game claim takes them
                GameDb::table('monthly_package_claims')->where('user_id', $user->id)->lockForUpdate()->get(['id']);
                $picks = GameDb::table('monthly_package_picks')->where('user_id', $user->id)->lockForUpdate()->get(['id', 'payment_order_id']);
                if ($orderId !== null ? $picks->contains('payment_order_id', $orderId) : self::unassigned($user, $now) <= 0) {
                    return null;
                }
                $pick = ['user_id' => $user->id, 'period' => $period, 'package' => $key,
                    'delivery' => $mail ? self::DELIVERY_MAIL : self::DELIVERY_GAME, 'payment_order_id' => $orderId, 'created_at' => now()];
                if (!$mail || self::claimedBy($to, $key)) {
                    GameDb::table('monthly_package_picks')->insert($pick);

                    return 'waiting';
                }
                $claim = GameDb::table('monthly_package_claims')->insertGetId([
                    'user_id' => $user->id, 'character_id' => $to->id, 'package' => $key, 'period' => $period, 'created_at' => now(),
                ]);
                GameDb::table('monthly_package_picks')->insert($pick + ['claim_id' => $claim, 'mailed_to' => $to->id]);
                $name = self::PACKAGES[$key][2];
                \App\Models\CharacterMail::create([
                    'character_id' => $to->id,
                    'title' => 'Your ' . $name,
                    'sender' => 'Genjutsu Store',
                    'body' => "Thank you for your purchase! Your $name is here: outfit, hairstyle, weapon, back item, skill and pet. Claim it below.",
                    'rewards' => self::rewards($key, (int) $to->gender),
                ]);

                return 'mailed';
            });
        } catch (\Illuminate\Database\UniqueConstraintViolationException) {
            // the ninja got this package a moment ago: the choice waits in the game instead
            return $mail ? self::choose($user, $key, self::DELIVERY_GAME, null, $orderId) : null;
        }
    }

    public static function rewards(string $key, int $gender): array
    {
        return self::PACKAGES[$key][$gender === 0 ? 3 : 4];   // the popup: CHAR_GENDER == 0 shows the first set
    }

    /** Key of the package an AMF method claims, or null. */
    public static function byMethod(string $method): ?string
    {
        foreach (self::PACKAGES as $key => $p) {
            if ($p[0] === $method) {
                return $key;
            }
        }

        return null;
    }
}
