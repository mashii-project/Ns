<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\Deals;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;

/**
 * Special Deals window (patched client): GjDeals.getDeals(key) and GjDeals.buy(key, deal, hash(deal)).
 */
class DealsService
{
    /** GjDeals.getDeals(key) -> deals [{id, title, items [{id, name, dir, swf, count}], price, limit, bought}], time_left */
    public function list(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $run = Deals::current();
        if (!$run) {
            return ['status' => 1, 'deals' => [], 'time_left' => 0];
        }
        $bought = Deals::bought($user, $run);
        $premium = $user->isPremium();
        $deals = [];
        foreach ($run['deals'] as $i => $d) {
            $deals[] = [
                'id' => $i,
                'title' => $d['title'],
                'items' => array_map(fn ($r) => Deals::itemView($r, $c), $d['items']),
                'price' => $premium ? $d['emblem'] : $d['free'],
                'limit' => $d['limit'],
                'bought' => (int) ($bought[$i] ?? 0),
            ];
        }

        return [
            'status' => 1,
            'deals' => $deals,
            'time_left' => $run['end'] ? max(0, $run['end']->getTimestamp() - time()) : 0,
        ];
    }

    /** GjDeals.buy(key, deal id, hash(deal id)) -> update_inventory (items, token balance) */
    public function buy(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $id = $ctx->int(1, 0, 999);
        if (!$ctx->signed((string) $id, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $run = Deals::current() ?? throw new GameError('These deals are over. Watch the news for the next ones!');
        $deal = $run['deals'][$id] ?? throw new GameError('This deal is not available.');
        $inv = $c->inventory();
        $owned = fn (string $r) => in_array(Inventory::parse(Rewards::splitCount($r)[0])[0] ?? '', ['back', 'accessory', 'set', 'hair', 'skill'], true)
            && $inv->hasClientId(Rewards::splitCount($r)[0]);
        if (count(array_filter($deal['items'], $owned)) === count($deal['items'])) {
            throw new GameError('You already have everything in this deal.');
        }
        $need = Deals::levelNeeded($deal['items']);
        if ($need > (int) $c->level) {
            throw new GameError("Reach level $need to buy this deal.");
        }
        $price = $user->isPremium() ? $deal['emblem'] : $deal['free'];

        $granted = GameDb::transaction(function () use ($c, $user, $run, $id, $deal, $price) {
            State::userUpdate($user->id, Deals::stateKey($run), function ($s) use ($id, $deal) {
                $s = (array) $s;
                if ($deal['limit'] > 0 && (int) ($s[$id] ?? 0) >= $deal['limit']) {
                    throw new GameError('You have already bought this deal.');
                }
                $s[$id] = (int) ($s[$id] ?? 0) + 1;

                return $s;
            }, []);
            Wallet::spend($c, 0, $price, 'deals.' . $id);

            return Rewards::grant($c, $deal['items'], 'deals.' . $id);
        });

        $c->refresh();
        $total = Wallet::tokens($c->user_id);

        return ['status' => 1, 'update_inventory' => [
            'add_item_id' => $granted['add_item_id'],
            'gold' => (int) $c->gold,
            'token' => $total,
            'total_token' => $total,
            'showPopup' => true,
        ]];
    }
}
