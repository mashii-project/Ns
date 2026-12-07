<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\State;

/**
 * Monthly login stamps (Panel_New_Daily_Login, NewDailyRewardStamp2017.*).
 * Every day the player opens the panel stamps that day of the month; six rewards
 * unlock at set numbers of stamped days. Runs by itself every month. The reward
 * table comes from the event calendar ("daily_stamp" params) or config/game.php.
 */
class DailyStampService
{
    /** NewDailyRewardStamp2017.getStatus(key, lang) */
    public function getStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $now = Calendar::now();
        $table = self::table();
        $state = $this->stamp($c->id, $now);

        $daysInMonth = $now->daysInMonth;
        $loginDay = [];
        for ($d = 1; $d <= 31; $d++) {
            $loginDay[] = $d > $daysInMonth ? '2' : (in_array($d, $state['days'], true) ? '1' : '0');
        }
        $stamped = count($state['days']);
        $claim = [];
        foreach ($table['days'] as $i => $need) {
            $claim[] = in_array($i, $state['claimed'], true) ? '2' : ($stamped >= $need ? '1' : '0');
        }

        return [
            'status' => 1,
            'loginDay' => $loginDay,
            'rewardDay' => array_map('intval', $table['days']),
            'item_list' => array_map(fn ($r) => [$r], $table['rewards']),
            'claimReward' => $claim,
            // Three text blocks of the panel (titleTxt, titleTxt2, titleTxt3).
            'txt' => [
                'desc1' => (string) ($table['title'] ?? 'Monthly Login Stamps'),
                'desc2' => (string) ($table['text'] ?? 'Log in every day this month to collect stamps and rewards!'),
                'desc3' => 'Stamps reset at the start of every month.',
            ],
            // "Server Time" clock of the panel: it counts up from this and shows hours:minutes.
            'now_time' => (int) $now->copy()->startOfDay()->diffInSeconds($now, true),
            'part2' => false,
        ];
    }

    /** NewDailyRewardStamp2017.claimReward(key, index) */
    public function claimReward(Context $ctx): array
    {
        $c = $ctx->character();
        $index = $ctx->int(1, 0, 5);
        $table = self::table();
        $now = Calendar::now();
        $key = 'stamp.' . $now->format('Y-m');

        $ok = GameDb::transaction(function () use ($c, $key, $index, $table) {
            $state = State::get($c->id, $key, ['days' => [], 'claimed' => []]);
            $need = (int) ($table['days'][$index] ?? PHP_INT_MAX);
            if (in_array($index, $state['claimed'], true) || count($state['days']) < $need) {
                return false;
            }
            $state['claimed'][] = $index;
            State::put($c->id, $key, $state);

            return true;
        });
        if (!$ok) {
            throw new GameError('This reward is not available.');
        }
        $granted = Rewards::grant($c, [$table['rewards'][$index]], 'daily_stamp.' . $index);

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted)];
    }

    /** Stamp today and return this month's state. */
    private function stamp(int $characterId, $now): array
    {
        return State::update($characterId, 'stamp.' . $now->format('Y-m'), function ($s) use ($now) {
            $s = is_array($s) ? $s : ['days' => [], 'claimed' => []];
            $day = (int) $now->day;
            if (!in_array($day, $s['days'], true)) {
                $s['days'][] = $day;
            }

            return $s;
        }, ['days' => [], 'claimed' => []]);
    }

    /**
     * The side bar button (Main.updateMapSideBtn, newDailyLoginStamp2017_icon): its tooltip and its
     * "New!" mark, shown until today's stamp is collected.
     */
    public static function extraData(\App\Models\Character $c): array
    {
        $now = Calendar::now();
        $state = State::get($c->id, 'stamp.' . $now->format('Y-m'), ['days' => [], 'claimed' => []]);
        $title = (string) (self::table()['title'] ?? 'Monthly Login Stamps');

        return [
            'newDailyLoginStamp2017_iconEn' => $title,
            'newDailyLoginStamp2017_iconZh' => $title,
            'newDailyLoginStamp2017_iconisNew' => !in_array((int) $now->day, (array) ($state['days'] ?? []), true),
        ];
    }

    /** { days: [6 ints], rewards: [6 reward ids], text } */
    public static function table(): array
    {
        $event = Calendar::current('daily_stamp');
        $t = $event['params'] ?? [];
        $default = config('game.daily_stamp');
        $days = $t['days'] ?? $default['days'];
        $rewards = $t['rewards'] ?? $default['rewards'];
        if (count($days) !== 6 || count($rewards) !== 6) {
            [$days, $rewards] = [$default['days'], $default['rewards']];
        }

        return ['days' => $days, 'rewards' => $rewards, 'title' => $t['title'] ?? null, 'text' => $t['text'] ?? $default['text'] ?? null];
    }
}
