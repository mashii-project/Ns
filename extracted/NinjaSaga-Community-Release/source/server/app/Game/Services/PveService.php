<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Pve\Pve;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;

/**
 * Cooperative Hunting panel (Panel_PVE_2016): server list + quests (SystemData.getPvEServerInit),
 * energy refill, season ranking and the Reward Upgrade (forge house). Rooms and battles run on
 * pvp-server (App\Game\Pve\Pve, Internal\PveController).
 */
class PveService
{
    /** SystemData.getPvEServerInit(key, lang) -> pvp_server, quest_list, character_energy, remain_time, pve_status */
    public function init(Context $ctx): array
    {
        $c = $ctx->character();
        $energy = Pve::energy($c, $ctx->user()->isPremium());
        $servers = PvpService::serverList();

        return [
            'status' => 1,
            'pve_status' => !empty(Pve::cfg()['enabled']) && $servers ? 1 : 0,
            'pvp_server' => $servers,
            'server_select' => false,
            'handoff_token' => '',
            'handoff_nonce' => '',
            'quest_list' => Pve::questList(),
            'character_energy' => $energy['energy'],
            'remain_time' => $energy['remain'],
        ];
    }

    /** PVEService.buyEnergy(key): full energy for refill_tokens tokens */
    public function buyEnergy(Context $ctx): array
    {
        $c = $ctx->character();
        $premium = $ctx->user()->isPremium();
        if (Pve::energy($c, $premium)['energy'] >= Pve::maxEnergy($premium)) {
            throw new GameError('Your energy is already full.');
        }
        GameDb::transaction(function () use ($c, $premium) {
            Wallet::spend($c, 0, (int) Pve::cfg()['refill_tokens'], 'pve.energy');
            Pve::refillEnergy($c, $premium);
        });
        $tokens = Wallet::tokens($c->user_id);

        return ['status' => 1, 'update_inventory' => ['token' => $tokens, 'total_token' => $tokens]];
    }

    /** PVEService.getRankingList(key) -> latest_ranking_data, past_ranking_data, reward_list, season_date */
    public function getRankingList(Context $ctx): array
    {
        $c = $ctx->character();
        $now = now(config('genjutsu.game_timezone'));

        return [
            'status' => 1,
            'latest_ranking_data' => Pve::ranking(Pve::season($now), (int) $c->id),
            'past_ranking_data' => Pve::ranking(Pve::season($now->copy()->startOfMonth()->subMonth()), (int) $c->id),
            'reward_list' => Pve::seasonRewardList(),
            'season_date' => $now->copy()->startOfMonth()->format('j M') . ' - ' . $now->copy()->endOfMonth()->format('j M Y'),
        ];
    }

    /** PVEService.getForgeHouseStatus(key) -> result: reward_list, character_material, is_new */
    public function getForgeHouseStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $list = array_map(fn ($r) => [
            'target' => Pve::clientId($r['target']) . ':1',
            'base' => $r['base'] ? Pve::clientId($r['base']) . ':1' : null,
            'material' => array_map(fn ($item, $n) => Pve::clientId($item) . ':' . $n, array_keys($r['material']), $r['material']),
            'gold' => (int) $r['gold'],
        ], Pve::forge($c));

        return ['status' => 1, 'result' => ['reward_list' => $list, 'character_material' => Pve::materials($c), 'is_new' => []]];
    }

    /** PVEService.claimPVEForgeHouseReward(key, "wpn_1245:1") -> result.character_material (+ update_inventory) */
    public function claimPVEForgeHouseReward(Context $ctx): array
    {
        $c = $ctx->character();
        $target = str_replace('_', '', explode(':', $ctx->str(1, 40))[0]);
        $recipe = collect(Pve::forge($c))->firstWhere('target', $target) ?? throw new GameError('This reward cannot be upgraded here.');
        $granted = GameDb::transaction(function () use ($c, $recipe) {
            $inv = $c->inventory();
            [$cat, $num] = Inventory::parse($recipe['target']) ?? throw new GameError('Unknown reward.');
            if (in_array($cat, ['skill', 'set', 'hair'], true) && $inv->has($cat, $num)) {
                throw new GameError('You exchange that already!');
            }
            if ($recipe['base']) {
                [$bc, $bn] = Inventory::parse($recipe['base']);
                if (!$inv->has($bc, $bn)) {
                    throw new GameError('You need the item to upgrade first.');
                }
            }
            foreach ($recipe['material'] as $item => $n) {
                [$mc, $mn] = Inventory::parse($item);
                if (!$inv->has($mc, $mn, (int) $n)) {
                    throw new GameError('Not enough materials.');
                }
            }
            Wallet::spend($c, (int) $recipe['gold'], 0, 'pve.forge.' . $recipe['target']);
            foreach ($recipe['material'] as $item => $n) {
                [$mc, $mn] = Inventory::parse($item);
                $inv->remove($mc, $mn, (int) $n);
            }
            if ($recipe['base']) {
                [$bc, $bn] = Inventory::parse($recipe['base']);
                $inv->remove($bc, $bn);
                if ($bc === 'weapon' && (int) $c->equipped_weapon === $bn) {
                    $c->forceFill(['equipped_weapon' => $num])->save();   // the upgraded weapon stays in hand
                }
            }

            return Rewards::grant($c, [$recipe['target']], 'pve.forge');
        });
        $block = Rewards::updateBlock($c, $granted);
        $block['remove_item_id'] = array_merge($recipe['base'] ? [$recipe['base']] : [],
            array_map(fn ($item, $n) => $item . '_' . $n, array_keys($recipe['material']), $recipe['material']));
        $block['showPopup'] = true;

        return ['status' => 1, 'result' => ['character_material' => Pve::materials($c)], 'update_inventory' => $block];
    }
}
