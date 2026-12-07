<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Talents;
use App\Game\Support\Wallet;
use App\Models\Character;
use Illuminate\Support\Facades\DB;

/**
 * Talent shop and talent trees (BloodlineShop, BloodlineProfile), BloodlineService.*.
 *
 * Rules from the client: talents need Jounin rank; one extreme talent (level 40+);
 * secret talents at level 50 and 60, two at most; emblem-only talents need an emblem.
 * A skill goes up one level at a time for Talents::TP_BY_LEVEL[level] TP and opens
 * once every skill it depends on is level 5.
 */
class TalentService
{
    public const MIN_RANK = Character::RANK_JOUNIN;
    public const EXTREME_LEVEL = 40;
    public const SECRET_LEVELS = [50, 60];
    /** Boost TP: tokens => TP (BloodlineProfile packageTokenArr / packageBPArr). */
    public const TP_PACKAGES = [20 => 10, 100 => 55, 200 => 120, 400 => 250];
    public const PILL_GROUP = 9;

    /** BloodlineService.discoverBloodline(key, bloodlineId, seq, hash(key + bloodlineId)) */
    public function discoverBloodline(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->int(1, 1, 99);
        $this->checkHash($ctx, $ctx->sessionKey() . $id, 3);
        $talent = GameData::get('bloodlines')['bloodline' . $id] ?? throw new GameError('Unknown talent.');
        $type = (int) $talent['type'];
        $gold = (int) $talent['gold'];
        $tokens = (int) $talent['token'];
        if ($gold <= 0 && $tokens <= 0) {
            throw new GameError('This talent is not sold.');
        }
        if ((int) $c->rank < self::MIN_RANK) {
            throw new GameError('Talents open at Jounin rank.');
        }
        if (!empty($talent['premium']) && !$ctx->user()->isPremium()) {
            throw new GameError('This talent needs a Ninja Emblem.');
        }

        GameDb::transaction(function () use ($c, $id, $type, $gold, $tokens) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $owned = Talents::owned($c);
            if (in_array($id, $owned, true)) {
                throw new GameError('You already have this talent.');
            }
            $ofType = count(array_filter($owned, fn ($t) => Talents::type($t) === $type));
            if ($type === Talents::EXTREME) {
                if ($ofType > 0) {
                    throw new GameError('You can only have one extreme talent.');
                }
                if ((int) $c->level < self::EXTREME_LEVEL) {
                    throw new GameError('Extreme talents open at level ' . self::EXTREME_LEVEL . '.');
                }
            } else {
                if ($ofType >= count(self::SECRET_LEVELS)) {
                    throw new GameError('You can only have two secret talents.');
                }
                if ((int) $c->level < self::SECRET_LEVELS[$ofType]) {
                    throw new GameError('This secret talent opens at level ' . self::SECRET_LEVELS[$ofType] . '.');
                }
            }
            Wallet::spend($c, $gold, $tokens, 'talent.bloodline' . $id);
            $list = Talents::all($c);
            $list[] = ['bloodline_id' => (string) $id, 'skill_id' => '', 'level' => ''];
            Talents::put($c, $list);
            $this->addTp($c, Talents::DISCOVER_TP);
        });

        return ['status' => 1];
    }

    /**
     * BloodlineService.skillUpdate(key, charId, bloodlineId, skillId, newLevel, seq,
     * hash(key + charId + bloodlineId + skillId + newLevel)) -> remain_bp
     */
    public function skillUpdate(Context $ctx): array
    {
        $c = $ctx->character();
        $blId = $ctx->int(2, 1, 99);
        $skillId = $ctx->int(3, 1, 99999);
        $newLevel = $ctx->int(4, 1, Talents::MAX_SKILL_LEVEL);
        $this->checkHash($ctx, $ctx->sessionKey() . $ctx->arg(1) . $ctx->arg(2) . $ctx->arg(3) . $ctx->arg(4), 6);
        if ((int) $ctx->arg(1) !== (int) $c->id) {
            throw new GameError('Invalid request.');
        }
        $skill = Talents::skill($skillId);
        if (!$skill || (int) $skill['bloodline_id'] !== $blId) {
            throw new GameError('Unknown talent skill.');
        }

        $remain = GameDb::transaction(function () use ($c, $blId, $skillId, $newLevel, $skill) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            if (!in_array($blId, Talents::owned($c), true)) {
                throw new GameError('You do not have this talent.');
            }
            $list = Talents::all($c);
            $current = Talents::level($list, $skillId);
            if ($newLevel !== $current + 1) {
                throw new GameError('Invalid level.');
            }
            foreach (array_filter(explode(',', (string) $skill['dependency']), 'strlen') as $dep) {
                if (Talents::level($list, (int) $dep) < Talents::MAX_SKILL_LEVEL / 2) {
                    throw new GameError('Raise the skills before it to level 5 first.');
                }
            }
            $cost = Talents::TP_BY_LEVEL[$current];
            $ok = GameDb::table('characters')->where('id', $c->id)->where('bloodline', '>=', $cost)->decrement('bloodline', $cost);
            if ($ok !== 1) {
                throw new GameError('Not enough TP.');
            }
            $next = [];
            $found = false;
            foreach ($list as $t) {
                if ((string) $t['skill_id'] === (string) $skillId) {
                    $t['level'] = $newLevel;
                    $found = true;
                }
                // the "talent learned" placeholder goes once the talent has a skill
                if ($t['skill_id'] === '' && (int) $t['bloodline_id'] === $blId) {
                    continue;
                }
                $next[] = $t;
            }
            if (!$found) {
                $next[] = ['bloodline_id' => (string) $blId, 'skill_id' => (string) $skillId, 'level' => $newLevel];
            }
            Talents::put($c, $next);
            Ledger::record($c, 'talent.skill' . $skillId, 0, 0, ['level_' . $newLevel, 'tp_-' . $cost]);

            return (int) GameDb::table('characters')->where('id', $c->id)->value('bloodline');
        });

        return ['status' => 1, 'remain_bp' => $remain];
    }

    /** BloodlineService.convertBP(key, accountId, charId, tokens, seq, hash(key + accountId + charId + tokens)) */
    public function convertBP(Context $ctx): array
    {
        $c = $ctx->character();
        $tokens = $ctx->int(3, 1, 100000);
        $this->checkHash($ctx, $ctx->sessionKey() . $ctx->arg(1) . $ctx->arg(2) . $ctx->arg(3), 5);
        if ((int) $ctx->arg(1) !== (int) $c->user_id || (int) $ctx->arg(2) !== (int) $c->id) {
            throw new GameError('Invalid request.');
        }
        $tp = self::TP_PACKAGES[$tokens] ?? throw new GameError('Unknown package.');
        GameDb::transaction(function () use ($c, $tokens, $tp) {
            Wallet::spend($c, 0, $tokens, 'talent.tp');
            $this->addTp($c, $tp);
        });

        return ['status' => 1, 'remain_bp' => (int) $c->fresh()->bloodline];
    }

    /** BloodlineService.useTalentPill(key, itemId, hash(itemId)) — essence pills give their amount in TP. */
    public function useTalentPill(Context $ctx): array
    {
        $c = $ctx->character();
        $itemId = $ctx->str(1, 20, '/^item\d+$/');
        $this->checkHash($ctx, $itemId, 2);
        $item = GameData::item($itemId);
        if (!$item || (int) $item['group_id'] !== self::PILL_GROUP || (int) $item['amount'] <= 0) {
            throw new GameError('This item is not a talent pill.');
        }
        if ((int) $c->level < self::EXTREME_LEVEL || (int) $c->rank < self::MIN_RANK) {
            throw new GameError('Talent pills are for Jounin of level 40 or more.');
        }
        $num = (int) substr($itemId, 4);
        GameDb::transaction(function () use ($c, $num, $item, $itemId) {
            $c->inventory()->remove('essence', $num);
            $this->addTp($c, (int) $item['amount']);
            Ledger::record($c, 'talent.pill', 0, 0, [$itemId . '_-1']);
        });

        return ['status' => 1];
    }

    private function addTp(Character $c, int $tp): void
    {
        GameDb::table('characters')->where('id', $c->id)->update(['bloodline' => DB::raw('LEAST(65535, bloodline + ' . max(0, $tp) . ')')]);
    }

    private function checkHash(Context $ctx, string $data, int $arg): void
    {
        if (!$ctx->signed($data, (string) $ctx->arg($arg))) {
            throw new GameError('Invalid request.');
        }
    }
}
