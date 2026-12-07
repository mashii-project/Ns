<?php

namespace App\Game\Events;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\MailService;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;

/**
 * Event battles (Halloween 2016 and the like): the event panel starts a battle on a
 * slot (spending energy), the client fights it as a boss battle and asks
 * ItemDAO.getBossReward, which comes here while an event battle is running.
 * Settings: config events.play.<event> (slots, hearts, energy_cost, xp/gold base and per level, bonus,
 * milestones; "drops" = Class::method returning the items of a win instead of the slot reward,
 * "win_items" = [[item, [min, max], chance %], ...]).
 */
final class EventBattles
{
    /** The running occurrence of $event, or a GameError when it is over. */
    public static function occurrence(string $event): array
    {
        return Calendar::current($event) ?? throw new GameError('This event is over. Watch the news for the next one!');
    }

    public static function occurrenceId(array $occ): string
    {
        return $occ['start']->format('Y-m-d');
    }

    /** Slot index whose enemies are exactly "enemyA,enemyB" (the client's enemy string). */
    public static function slotFor(string $event, string $enemies): int
    {
        foreach ((array) (EventSeeder::play($event)['slots'] ?? []) as $i => $slot) {
            if ((string) $slot['enemy'] === $enemies) {
                return $i;
            }
        }
        throw new GameError('This enemy is not part of the event.');
    }

    /** The battle's enemies are the slot's (some panels turn their list round). */
    private static function sameEnemies(array $bosses, string $slot): bool
    {
        $want = explode(',', $slot);
        sort($bosses);
        sort($want);

        return $bosses === $want;
    }

    public static function start(Character $c, User $user, string $event, int $slot): array
    {
        $occ = self::occurrence($event);
        $cfg = EventSeeder::play($event);
        $energy = EventEnergy::spend($c, $user, $event, $cfg, self::occurrenceId($occ), (int) ($cfg['energy_cost'] ?? 1));
        BattleGuard::start($c, 'event', "$event:$slot");

        return $energy;
    }

    /**
     * The damage of a damage battle: the client sends the total (the HP its enemies lost) as
     * "gjdmg:<n>" in the first field of ItemDAO.getBossReward's event array, which the request's
     * signature covers (Battle: hash of "<bosses>|0|<event array>" for a won battle, "<bosses>|1|..."
     * for a lost one, field 3 says which). An unsigned one is worth 0; the total is capped by what
     * the enemies' HP allows at the ninja's level.
     */
    public static function reportedDamage(Context $ctx, array $bosses, int $level): int
    {
        $event = (array) $ctx->arg(4, []);
        $flag = (int) $ctx->arg(3, 1) === 0 ? '0' : '1';
        $signed = hash_equals($ctx->hash((string) $ctx->str(2, 60) . "|$flag|" . implode(',', array_map(fn ($v) => is_scalar($v) ? (string) $v : '', $event))), (string) $ctx->arg(1, ''));
        if (!$signed || !preg_match('/^gjdmg:(\d{1,9})$/', (string) ($event[0] ?? ''), $m)) {
            return 0;
        }

        return min((int) $m[1], self::maxHp($bosses, $level));
    }

    /** The enemies' total HP at the ninja's level (their max_hp formula): the most damage a battle can do. */
    public static function maxHp(array $bosses, int $level): int
    {
        $cap = 0;
        foreach ($bosses as $id) {
            foreach ((array) (\App\Game\Support\GameData::get('enemies')[$id]['max_hp'] ?? []) as $f) {
                $cap += (int) round((float) ($f['x'] ?? 0) + (float) ($f['y'] ?? 0) * $level * $level + (float) ($f['z'] ?? 0) * $level);
            }
        }

        return max(0, $cap);
    }

    /** ItemDAO.getBossReward for a running event battle; null when the battle is not an event one. */
    public static function bossReward(Context $ctx, Character $c, array $bosses, bool $won): ?array
    {
        $live = BattleGuard::peek($c);
        if (!$live || $live['kind'] !== 'event') {
            return null;
        }
        $none = ['status' => 1, 'reward' => [], 'reward_get' => []];
        $ref = BattleGuard::finishAny($c, 'event', $won ? 4.0 : 0.0);
        if ($ref === null || !$won || !\App\Game\Support\BattleAudit::check($ctx, $c, 'event', $ref, 5)) {
            return $none;
        }
        [$event, $slot] = explode(':', $ref) + [1 => '0'];
        $cfg = EventSeeder::play($event);
        $slotCfg = $cfg['slots'][(int) $slot] ?? null;
        if (!$slotCfg || !self::sameEnemies($bosses, (string) $slotCfg['enemy'])) {
            return $none;
        }

        $level = (int) $c->level;
        $xp = (int) $c->rank >= Character::RANK_TUTOR ? 0 : (int) ($cfg['xp_base'] ?? 0) + (int) ($cfg['xp_per_level'] ?? 0) * $level;
        $gold = (int) ($cfg['gold_base'] ?? 0) + (int) ($cfg['gold_per_level'] ?? 0) * $level;
        if (!empty($cfg['gj_damage'])) {
            // a damage battle (Ramadhan): the damage of the ninja's turns, as the client reports it
            $cfg['gj_damage_done'] = self::reportedDamage($ctx, $bosses, $level);
        }
        if (isset($cfg['drops'])) {
            $items = (array) call_user_func($cfg['drops'], $c, $ctx->user(), $cfg, (int) $slot);   // "Class::method" (Kage essences, season events)
        } elseif (isset($cfg['win_items'])) {
            $items = [];
            foreach ((array) $cfg['win_items'] as [$item, [$min, $max], $chance]) {   // [item, [min, max], chance %]
                if (random_int(1, 100) <= (int) $chance) {
                    $items[] = $item . '_' . random_int((int) $min, (int) $max);
                }
            }
        } else {
            $items = [(string) $slotCfg['reward']];
            [$bonus, $chance] = $cfg['bonus'] ?? [null, 0];
            if ($bonus && random_int(1, 100) <= (int) $chance) {
                $items[] = (string) $bonus;
            }
        }

        // the Divine Tree's XP & Gold bonus of battles, and the weekend Double XP
        $xp = \App\Game\Support\MissionRewards::battleXp(\App\Game\Ui\Panels\DivineTree::boost($c, $xp));
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, $gold);
        $occ = Calendar::current($event);
        $winsKey = "event.$event.wins." . ($occ ? self::occurrenceId($occ) : 'ended');
        $got = GameDb::transaction(function () use ($c, $event, $cfg, $xp, $gold, $items, $winsKey) {
            Wallet::addGold($c, $gold, "event.$event.battle");
            Leveling::addXp($c, $xp);
            $got = [];
            $inv = $c->inventory();
            foreach ($items as $item) {
                [$id, $n] = array_pad(explode('_', $item), 2, '1');
                [$cat, $num] = Inventory::parse($id) ?? throw new GameError('Unknown event reward.');
                $inv->add($cat, $num, (int) $n);
                for ($i = 0; $i < (int) $n; $i++) {
                    $got[] = 'item_' . $num;
                }
            }
            Ledger::record($c, "event.$event.reward", 0, 0, $items);
            $wins = State::update($c->id, $winsKey, fn ($w) => (int) $w + 1, 0);
            if ($prize = $cfg['milestones'][$wins] ?? null) {
                MailService::send($c, 'Event reward', "You won $wins event battles. Here is your reward, ninja!", (array) $prize);
            }

            return $got;
        });

        return ['status' => 1, 'reward' => array_merge(['xp_' . $xp, 'gold_' . $gold], $got), 'reward_get' => $got];
    }
}
