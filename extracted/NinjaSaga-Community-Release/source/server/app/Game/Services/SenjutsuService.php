<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Senjutsu;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Sage modes (Panel_2014_Sage_Profile, Panel_2015_Sage_Shop / _Profile), SenjutsuService.*.
 *
 * A Ninja Tutor who opened the sage system picks the Toad or the Snake mode for
 * 2,000,000 gold, then raises its ten skills one level at a time with Senjutsu
 * Spirit (SS); a skill opens once the skills before it are level 5.
 */
class SenjutsuService
{
    public const MIN_RANK = Character::RANK_TUTOR;
    public const MODE_GOLD = 2000000;
    public const MAX_LEVEL = 10;
    /** SS to raise a skill from level N to N+1 (SagaProfile2015.spbylvArr). */
    public const SS_BY_LEVEL = [5, 10, 25, 50, 100, 200, 300, 450, 600, 800];
    /** Boost SS: tokens => SS (SagaProfile2015 tokenValue / ssValue). */
    public const SS_PACKAGES = [20 => 10, 100 => 55, 200 => 120, 400 => 250];
    /** Skill trees: skill => skills that must be level 5 first (SagaProfile2015 skillTreeToad / skillTreeSnake). */
    public const TREES = [
        Senjutsu::TOAD => [
            3001 => [], 3002 => [3001], 3003 => [3001], 3004 => [3002], 3005 => [3002], 3006 => [3003],
            3007 => [3003], 3008 => [3004, 3005], 3009 => [3006, 3007], 3010 => [3008, 3009],
        ],
        Senjutsu::SNAKE => [
            3101 => [], 3102 => [], 3103 => [3101, 3102], 3104 => [3103], 3105 => [3103], 3106 => [3104],
            3107 => [3105], 3108 => [3104, 3105], 3109 => [3108], 3110 => [3109],
        ],
    ];

    /** SenjutsuService.discoverSenjutsu(key, 2|3, seq, hash(key + mode)) -> senjutsu_system_id */
    public function discoverSenjutsu(Context $ctx): array
    {
        $c = $ctx->character();
        $mode = $ctx->int(1, Senjutsu::TOAD, Senjutsu::SNAKE);
        $this->checkHash($ctx, $ctx->sessionKey() . $ctx->arg(1), 3);
        if ((int) $c->rank < self::MIN_RANK) {
            throw new GameError('Sage modes open at Ninja Tutor rank.');
        }
        GameDb::transaction(function () use ($c, $mode) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $system = Senjutsu::system($c);
            if ($system < Senjutsu::NONE) {
                throw new GameError('The sage system is not open yet.');
            }
            if ($system > Senjutsu::NONE) {
                throw new GameError('You already follow a sage mode. Reset it first.');
            }
            Wallet::spend($c, self::MODE_GOLD, 0, 'senjutsu.mode' . $mode);
            Senjutsu::setSystem($c, $mode);
        });

        return ['status' => 1, 'senjutsu_system_id' => $mode];
    }

    /** SenjutsuService.skillUpdate(key, skillId, seq, hash(key + charId + skillId)) — the client takes the SS off itself. */
    public function skillUpdate(Context $ctx): array
    {
        $c = $ctx->character();
        $skillId = $ctx->int(1, 3000, 3999);
        $this->checkHash($ctx, $ctx->sessionKey() . $c->id . $ctx->arg(1), 3);

        GameDb::transaction(function () use ($c, $skillId) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $mode = Senjutsu::system($c);
            $tree = self::TREES[$mode] ?? throw new GameError('Choose a sage mode first.');
            if (!array_key_exists($skillId, $tree)) {
                throw new GameError('This skill is not in your sage mode.');
            }
            $list = Senjutsu::all($c);
            $current = Senjutsu::level($list, $skillId);
            if ($current >= self::MAX_LEVEL) {
                throw new GameError('This skill is at its highest level.');
            }
            foreach ($tree[$skillId] as $need) {
                if (Senjutsu::level($list, $need) < self::MAX_LEVEL / 2) {
                    throw new GameError('Raise the skills before it to level 5 first.');
                }
            }
            $cost = self::SS_BY_LEVEL[$current];
            $ok = GameDb::table('characters')->where('id', $c->id)->where('senjutsu_spirit', '>=', $cost)->decrement('senjutsu_spirit', $cost);
            if ($ok !== 1) {
                throw new GameError('Not enough SS.');
            }
            $found = false;
            foreach ($list as &$s) {
                if ((int) $s['skill_id'] === $skillId) {
                    $s['level'] = $current + 1;
                    $found = true;
                }
            }
            unset($s);
            if (!$found) {
                $list[] = ['senjutsu_id' => $mode, 'skill_id' => $skillId, 'level' => 1];
            }
            Senjutsu::put($c, $list);
            Ledger::record($c, 'senjutsu.skill' . $skillId, 0, 0, ['level_' . ($current + 1), 'ss_-' . $cost]);
        });

        return ['status' => 1];
    }

    /** SenjutsuService.convertSS(key, tokens, seq, hash(key + accountId + charId + tokens)) -> final_sen_spirit */
    public function convertSS(Context $ctx): array
    {
        $c = $ctx->character();
        $tokens = $ctx->int(1, 1, 100000);
        $this->checkHash($ctx, $ctx->sessionKey() . $c->user_id . $c->id . $ctx->arg(1), 3);
        $ss = self::SS_PACKAGES[$tokens] ?? throw new GameError('Unknown package.');
        GameDb::transaction(function () use ($c, $tokens, $ss) {
            Wallet::spend($c, 0, $tokens, 'senjutsu.ss');
            GameDb::table('characters')->where('id', $c->id)->increment('senjutsu_spirit', $ss);
        });

        return ['status' => 1, 'final_sen_spirit' => (int) $c->fresh()->senjutsu_spirit];
    }

    private function checkHash(Context $ctx, string $data, int $arg): void
    {
        if (!$ctx->signed($data, (string) $ctx->arg($arg))) {
            throw new GameError('Invalid request.');
        }
    }
}
