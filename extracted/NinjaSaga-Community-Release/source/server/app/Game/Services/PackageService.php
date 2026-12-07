<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\PackageShop;

/**
 * Limited offer packages (config/packages.php): the clothing and kinjutsu packages of the
 * offer menus, and the Mysterious Merchant (limited_package_store_2018).
 */
class PackageService
{
    /** Every package call of config packages.buy: (key[, option[, hash(option)]]). */
    public function buy(Context $ctx): array
    {
        $c = $ctx->character();
        $def = PackageShop::definition($ctx->target) ?? throw new GameError('This package is not available.');
        if (!PackageShop::open((string) $def['offer'])) {
            throw new GameError('This offer is over. Watch the news for the next one!');
        }
        $choice = (int) $ctx->arg(1, 0);
        if (!empty($def['hash']) && !$ctx->signed((string) $choice, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $option = $def['options'][$choice] ?? throw new GameError('This package is not available.');

        return ['status' => 1] + PackageShop::purchase($c, $ctx->user(), $option, 'package.' . $ctx->target . '.' . $choice);
    }

    /** SkillPackageLimit.getPackageStatus(key) -> package_type (9 = closed), package_data [{id, cost "emblem_free"}], time_limit */
    public function merchantStatus(Context $ctx): array
    {
        $ctx->character();
        $stock = PackageShop::merchant();
        if (!$stock) {
            return ['status' => 1, 'result' => ['package_type' => 9, 'package_data' => null, 'time_limit' => 0]];
        }

        return ['status' => 1, 'result' => [
            'package_type' => $stock['type'],
            'package_data' => array_map(fn ($i) => ['id' => substr($i['skill'], 5), 'cost' => (int) $i['emblem'] . '_' . (int) $i['free']], $stock['items']),
            'time_limit' => $stock['end'] ? max(0, $stock['end']->getTimestamp() - time()) : 0,
        ]];
    }

    /**
     * SkillPackageLimit.buySkillLimit / buyLimitPackage(key, skillNumber) — the client takes
     * the cost off the shown balance itself, so the reply carries no token total.
     */
    public function merchantBuy(Context $ctx): array
    {
        $c = $ctx->character();
        $stock = PackageShop::merchant() ?? throw new GameError('The Mysterious Merchant has left. Watch the news for his return!');
        $id = 'skill' . $ctx->int(1, 1, 99999);
        $ids = array_column($stock['items'], 'skill');
        $pos = array_search($id, $ids, true);
        if ($pos === false) {
            throw new GameError('Legendary Skill Package have been refresh, please reload the page.');
        }
        $option = ['items' => [$id], 'tokens' => [(int) $stock['items'][$pos]['free'], (int) $stock['items'][$pos]['emblem']]];
        if ($stock['type'] === 3) {
            foreach (array_slice($ids, $pos + 1) as $later) {
                if ($c->inventory()->hasClientId($later)) {
                    throw new GameError('You already have this.');
                }
            }
            if ($pos > 0) {
                $option['requires'] = $option['replaces'] = [$ids[$pos - 1]];
            }
        }

        return ['status' => 1] + PackageShop::purchase($c, $ctx->user(), $option, 'merchant.' . $id, false);
    }
}
