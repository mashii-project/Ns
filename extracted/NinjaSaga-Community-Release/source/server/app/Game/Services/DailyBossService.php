<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Events\EventSeeder;
use App\Game\Support\BattleGuard;
use App\Game\Support\State;

/**
 * Daily special battles of an event (Children's Day Sunflower Monster, Mother's Day Blossom
 * Spirit): getSpecialBattleStatus tells the panel whether today's battle is left, startBattle
 * (server-only, called by the patched panels) counts it and opens the battle; the win comes
 * back through ItemDAO.getBossReward (EventBattles). Settings: config events.play.<event>
 * ('daily' [free, emblem], gold/xp per level, 'win_items').
 */
class DailyBossService
{
    /** Service name => event key. */
    private const EVENTS = [
        'ChildrensDay2018' => 'offer.childrens_day',
        'MothersDay2016' => 'mothersday2016',
    ];

    /** <Service>.getSpecialBattleStatus(key) -> result.daily_battle_data (a battle is left today) */
    public function getSpecialBattleStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $event = self::event($ctx);
        EventBattles::occurrence($event);

        return ['status' => 1, 'result' => ['daily_battle_data' => self::left($c->id, $event, $ctx->user()->isPremium()) > 0]];
    }

    /** <Service>.startBattle(key) — server-only: one of today's battles. */
    public function startBattle(Context $ctx): array
    {
        $c = $ctx->character();
        $event = self::event($ctx);
        $level = (int) (EventBattles::occurrence($event)['params']['level'] ?? 1);
        if ((int) $c->level < $level) {
            throw new GameError("This battle is for ninjas of level $level and above.");
        }
        $limit = self::limit($event, $ctx->user()->isPremium());
        $today = self::today();
        State::update($c->id, self::key($event), function ($s) use ($today, $limit) {
            $used = ($s['date'] ?? null) === $today ? (int) $s['used'] : 0;
            if ($used >= $limit) {
                throw new GameError($limit > 1 ? 'No battles left today. Come back tomorrow!' : 'No battles left today. Ninja Emblem users can battle twice a day!');
            }

            return ['date' => $today, 'used' => $used + 1];
        });
        BattleGuard::start($c, 'event', "$event:0");

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    private static function event(Context $ctx): string
    {
        return self::EVENTS[explode('.', $ctx->target)[0]] ?? throw new GameError('Unknown event.');
    }

    private static function key(string $event): string
    {
        return "dailyboss.$event";
    }

    private static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }

    private static function limit(string $event, bool $premium): int
    {
        return (int) ((array) (EventSeeder::play($event)['daily'] ?? [1, 2]))[$premium ? 1 : 0];
    }

    private static function left(int $characterId, string $event, bool $premium): int
    {
        $s = (array) State::get($characterId, self::key($event), []);
        $used = ($s['date'] ?? null) === self::today() ? (int) $s['used'] : 0;

        return max(0, self::limit($event, $premium) - $used);
    }
}
