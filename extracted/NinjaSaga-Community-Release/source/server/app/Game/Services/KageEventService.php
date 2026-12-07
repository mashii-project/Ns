<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Events\EventEnergy;
use App\Game\Events\KageEvent;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;

/**
 * Anni9th.* — the Nine Kage event (KageEvent): following a Kage, its missions, the Kage
 * battle and the Kage Skill Package.
 */
class KageEventService
{
    /** Anni9th.kageMissionStatus(key) -> kage, mission[], learned_kaga[], completed */
    public function kageMissionStatus(Context $ctx): array
    {
        return ['status' => 1] + KageEvent::status($ctx->character());
    }

    /** Anni9th.selectKageMission(key, 1-5) — follow a Kage (ticket order of the menu). */
    public function selectKageMission(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(KageEvent::EVENT);
        $prefix = KageEvent::byTicket($ctx->int(1, 1, 5));
        $s = GameDb::transaction(function () use ($c, $prefix) {
            $s = KageEvent::state($c);
            if ($s['kage'] !== null) {
                throw new GameError('You are already following a Kage.');
            }
            if (in_array($prefix, $s['learned'], true)) {
                throw new GameError('You have already learned from this Kage.');
            }
            $s['kage'] = $prefix;
            KageEvent::save($c, $s);

            return $s;
        });

        return ['status' => 1] + KageEvent::status($c, $s);
    }

    /** Anni9th.claimKageMissionReward(key, missionId) — essences for the mission's reward. */
    public function claimKageMissionReward(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(KageEvent::EVENT);
        $id = $ctx->str(1, 10, '/^[a-z]{1,2}\d{1,2}$/');
        [$s, $granted, $removed] = GameDb::transaction(function () use ($c, $id) {
            $s = KageEvent::state($c);
            if ($s['kage'] === null) {
                throw new GameError('Choose a Kage to follow first.');
            }
            $stem = KageEvent::stem($s['kage']);
            $i = (int) substr($id, strlen($stem)) - 1;
            $tree = KageEvent::cfg()['tree'];
            if (!str_starts_with($id, $stem) || $id !== $stem . ($i + 1) || !isset($tree[$i])) {
                throw new GameError('This is not a mission of your Kage.');
            }
            $claimed = $s['claimed'][$s['kage']] ?? [];
            if (in_array($i, $claimed, true)) {
                throw new GameError('You have already claimed this reward.');
            }
            if (array_diff((array) $tree[$i][2], $claimed)) {
                throw new GameError('Finish the missions before this one first.');
            }
            $removed = KageEvent::take($c, KageEvent::needs($s['kage'], $i));
            $granted = Rewards::grant($c, [KageEvent::reward($c, $s['kage'], $i)], 'event.kage9th.mission.' . $id);
            $claimed[] = $i;
            $s['claimed'][$s['kage']] = $claimed;
            if (KageEvent::completed($s) && !in_array($s['kage'], $s['learned'], true)) {
                $s['learned'][] = $s['kage'];
            }
            KageEvent::save($c, $s);

            return [$s, $granted, $removed];
        });

        $block = Rewards::updateBlock($c, $granted);
        $block['remove_item_id'] = $removed;

        return ['status' => 1, 'update_inventory' => $block] + KageEvent::status($c, $s);
    }

    /** Anni9th.changeKageMission(key) — after finishing a Kage, follow another one (tokens + essences). */
    public function changeKageMission(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(KageEvent::EVENT);
        $s = GameDb::transaction(function () use ($c) {
            $s = KageEvent::state($c);
            if (!KageEvent::completed($s)) {
                throw new GameError('Finish the missions of your Kage first.');
            }
            $cost = KageEvent::cfg()['switch'][count($s['learned'])] ?? null;
            if ($cost === null) {
                throw new GameError('You cannot follow another Kage.');
            }
            Wallet::spend($c, 0, (int) $cost[0], 'event.kage9th.change');
            KageEvent::take($c, KageEvent::allEssences((int) $cost[1]));
            $s['kage'] = null;
            KageEvent::save($c, $s);

            return $s;
        });

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, ['add_item_id' => [], 'pets' => [], 'xp' => 0])] + KageEvent::status($c, $s);
    }

    /** Anni9th.upgradeKageSkillPackacge(key, 1-5) — the Kage's advanced kinjutsu for tokens (and essences). */
    public function upgradeKageSkillPackacge(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(KageEvent::EVENT);
        $prefix = KageEvent::byTicket($ctx->int(1, 1, 5));
        $k = KageEvent::kages()[$prefix];
        $user = $ctx->user();
        $granted = GameDb::transaction(function () use ($c, $user, $prefix, $k) {
            $s = KageEvent::state($c);
            $inv = $c->inventory();
            if (!in_array($prefix, $s['learned'], true) || !$inv->hasClientId((string) $k['skills'][1])) {
                throw new GameError('Finish the missions of this Kage first.');
            }
            if ($inv->hasClientId((string) $k['advanced'])) {
                throw new GameError('You already know this kinjutsu.');
            }
            $essences = (array) KageEvent::cfg()['advanced_essences'];
            $need = (int) ($essences[min(count($s['learned']), count($essences) - 1)] ?? 0);
            Wallet::spend($c, 0, (int) $k['price'][$user->isPremium() ? 1 : 0], 'event.kage9th.advanced.' . $prefix);
            $removed = KageEvent::take($c, KageEvent::allEssences($need));

            return Rewards::grant($c, [(string) $k['advanced']], 'event.kage9th.advanced.' . $prefix) + ['removed' => $removed];
        });
        $block = Rewards::updateBlock($c, $granted);
        $block['remove_item_id'] = $granted['removed'];

        return ['status' => 1, 'update_inventory' => $block];
    }

    /** Anni9th.getBattleStatus(key) -> result {energy, max_energy, refill_interval, refill_remain} */
    public function getBattleStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $occ = EventBattles::occurrence(KageEvent::EVENT);
        $cfg = KageEvent::cfg();
        $e = EventEnergy::status($c, $ctx->user(), KageEvent::EVENT, $cfg, EventBattles::occurrenceId($occ));

        return [
            'status' => 1,
            'result' => ['energy' => $e['n'], 'max_energy' => $e['max'], 'refill_interval' => (int) $cfg['refill_seconds'], 'refill_remain' => $e['refill']],
            'z9f' => '',
        ];
    }

    /** Anni9th.buyBattleEnergy(key) — energy back to full for tokens. */
    public function buyBattleEnergy(Context $ctx): array
    {
        $c = $ctx->character();
        $occ = EventBattles::occurrence(KageEvent::EVENT);
        $cfg = KageEvent::cfg();
        $occId = EventBattles::occurrenceId($occ);
        $e = EventEnergy::status($c, $ctx->user(), KageEvent::EVENT, $cfg, $occId);
        if ($e['n'] >= $e['max']) {
            throw new GameError('Your energy is already full.');
        }
        Wallet::spend($c, 0, (int) $cfg['refill_tokens'], 'event.kage9th.energy');
        EventEnergy::fill($c, $ctx->user(), KageEvent::EVENT, $cfg, $occId);

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, ['add_item_id' => [], 'pets' => [], 'xp' => 0])];
    }

    /** Anni9th.startBattle(key, "enemy571", hash) — 10 energy; the boss battle follows. */
    public function startBattle(Context $ctx): array
    {
        $c = $ctx->character();
        $enemies = $ctx->str(1, 60);
        if (!$ctx->signed($enemies, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $slot = EventBattles::slotFor(KageEvent::EVENT, $enemies);
        EventBattles::start($c, $ctx->user(), KageEvent::EVENT, $slot);

        return ['status' => 1, 'z9f' => ''];
    }
}
