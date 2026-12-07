<?php

namespace App\Resellers;

use Locale;
use NumberFormatter;

/**
 * Countries resellers can sell in: name, local currency and flag (public/img/flags, the
 * flag-icons set, MIT). Names and currencies come from PHP's intl data.
 */
final class Countries
{
    private const CODES = 'AD AE AF AG AI AL AM AO AR AT AU AW AZ BA BB BD BE BF BG BH BI BJ BM BN BO BR BS BT BW BY BZ CA CD CF CG CH CI CL CM CN CO CR CU CV CY CZ DE DJ DK DM DO DZ EC EE EG ER ES ET FI FJ FM FR GA GB GD GE GH GM GN GQ GR GT GW GY HK HN HR HT HU ID IE IL IN IQ IR IS IT JM JO JP KE KG KH KI KM KN KR KW KZ LA LB LC LI LK LR LS LT LU LV LY MA MC MD ME MG MH MK ML MM MN MO MR MT MU MV MW MX MY MZ NA NE NG NI NL NO NP NR NZ OM PA PE PG PH PK PL PS PT PW PY QA RO RS RU RW SA SB SC SD SE SG SI SK SL SM SN SO SR SS ST SV SY SZ TD TG TH TJ TL TM TN TO TR TT TV TW TZ UA UG US UY UZ VA VC VE VN VU WS XK YE ZA ZM ZW';

    /** @return array<string, string> code => name, by name */
    public static function all(): array
    {
        static $list = null;
        if ($list === null) {
            $list = [];
            foreach (explode(' ', self::CODES) as $code) {
                $list[$code] = self::name($code);
            }
            asort($list);
        }

        return $list;
    }

    public static function valid(?string $code): bool
    {
        return is_string($code) && strlen($code) === 2 && str_contains(' ' . self::CODES . ' ', ' ' . strtoupper($code) . ' ');
    }

    public static function name(string $code): string
    {
        $name = class_exists(Locale::class) ? Locale::getDisplayRegion('-' . strtoupper($code), 'en') : '';

        return $name !== '' && $name !== strtoupper($code) ? $name : strtoupper($code);
    }

    /** The country's currency ("TRY" for TR), US dollars when unknown. */
    public static function currency(string $code): string
    {
        if (!class_exists(NumberFormatter::class)) {
            return 'USD';
        }
        $currency = (new NumberFormatter('en_' . strtoupper($code), NumberFormatter::CURRENCY))->getTextAttribute(NumberFormatter::CURRENCY_CODE);

        return is_string($currency) && preg_match('/^[A-Z]{3}$/', $currency) && $currency !== 'XXX' ? $currency : 'USD';
    }

    public static function flag(string $code): string
    {
        return asset('img/flags/' . strtolower($code) . '.svg');
    }
}
