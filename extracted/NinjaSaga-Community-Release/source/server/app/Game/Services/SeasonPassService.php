<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Pass\SeasonPass;
use App\Game\Support\Rewards;

/**
 * The Seasonal Pass screen of the client (Panel.gjPass*): SeasonPass.get / claim / claimAll (Emblem+ is a
 * Store package: StorePackages "pass.plus.<season>").
 * Every reply carries the pass again ('pass' => SeasonPass::view) so the screen redraws from it.
 */
class SeasonPassService
{
    /** SeasonPass.get(key) */
    public function get(Context $ctx): array
    {
        return ['status' => 1, 'pass' => SeasonPass::view($ctx->character(), $ctx->user())];
    }

    /** SeasonPass.claim(key, track, tier, hash(track + tier)) */
    public function claim(Context $ctx): array
    {
        $c = $ctx->character();
        $track = $ctx->str(1, 8, '/^(free|emblem|plus)$/');
        $tier = $ctx->int(2, 1, (int) config('pass.tiers'));
        if (!$ctx->signed($track . $tier, (string) $ctx->arg(3, ''))) {
            throw new GameError('Invalid request.');
        }
        $granted = SeasonPass::claim($c, $ctx->user(), $track, $tier);

        return $this->reply($ctx, $granted);
    }

    /** SeasonPass.claimAll(key, hash("all")) */
    public function claimAll(Context $ctx): array
    {
        $c = $ctx->character();
        if (!$ctx->signed('all', (string) $ctx->arg(1, ''))) {
            throw new GameError('Invalid request.');
        }
        [$granted, $n] = SeasonPass::claimAll($c, $ctx->user());
        if ($n === 0) {
            throw new GameError('There is nothing to claim yet.');
        }

        return $this->reply($ctx, $granted);
    }

    private function reply(Context $ctx, array $granted): array
    {
        $c = $ctx->character();

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted) + ['showPopup' => false],
            'granted' => $granted, 'pass' => SeasonPass::view($c->fresh(), $ctx->user())];
    }
}
