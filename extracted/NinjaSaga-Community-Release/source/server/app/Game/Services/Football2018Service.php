<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\SoccerFever;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;

/**
 * Football2018.* — the Soccer Fever panel (SoccerFever_2018): guesses of the champion and
 * runner-up for tokens, the guess history and the prize claim (App\Game\Events\SoccerFever).
 * The panel takes the price off its token display itself; the claim reply adds the prizes.
 */
class Football2018Service
{
    /** Football2018.getFootballData(key) -> price, available_country, selected_combination, winner_1/2, event_end, hash, claim */
    public function getFootballData(Context $ctx): array
    {
        $c = $ctx->character();
        $s = self::status();
        $combos = array_map(fn ($card) => $card[0] . ',' . $card[1], SoccerFever::cards($c, $s)['cards']);
        $end = $s['open'] ? 0 : 1;
        $out = ['status' => 1, 'price' => $s['price'], 'available_country' => $s['teams'], 'selected_combination' => $combos, 'event_end' => $end];
        $hash = implode(',', $s['teams']) . $s['price'] . implode(',', $combos);
        if ($s['result']) {
            [$out['winner_1'], $out['winner_2']] = $s['result'];
            $hash .= $s['result'][0] . $s['result'][1];
        }
        $out['hash'] = $ctx->hash($hash . $end);
        $out['claim'] = SoccerFever::tier($c, $s);
        $out['date_text'] = $s['start']->format('j M') . ' - ' . $s['end']->subSecond()->format('j M');   // the panel's date line
        $out['vote_periods'] = $s['periods'];   // the panel's guess cost list   // read by the patched panel (extraData.football_2018_claim is only sent at login)

        return $out;
    }

    /** Football2018.buyFootballCard(key, champion, runnerUp, price, hash(champion . runnerUp . price)) */
    public function buyFootballCard(Context $ctx): array
    {
        $c = $ctx->character();
        $c1 = $ctx->int(1, 1, 99);
        $c2 = $ctx->int(2, 1, 99);
        $price = $ctx->int(3, 0, 100000);
        if (!$ctx->signed($c1 . $c2 . $price, (string) $ctx->arg(4, ''))) {
            throw new GameError('Invalid request.');
        }
        $s = self::status();
        if (!$s['open']) {
            throw new GameError('Guessing has ended. The results come out soon!');
        }
        if ($c1 === $c2 || !in_array($c1, $s['teams'], true) || !in_array($c2, $s['teams'], true)) {
            throw new GameError('This team is out of the cup.');
        }
        if ($price !== $s['price']) {
            throw new GameError('The price of a guess has changed. Please open Soccer Fever again.');
        }

        GameDb::transaction(function () use ($c, $c1, $c2, $s) {
            $mine = SoccerFever::cards($c, $s);
            foreach ($mine['cards'] as $card) {
                if ((int) $card[0] === $c1 && (int) $card[1] === $c2) {
                    throw new GameError('This combination is already selected, please pick another combination.');
                }
            }
            Wallet::spend($c, 0, $s['price'], 'soccer.guess');
            $mine['cards'][] = [$c1, $c2, $s['price'], now(config('genjutsu.game_timezone'))->format('Y-m-d H:i')];
            SoccerFever::putCards($c, $mine);
        });

        return ['status' => 1];
    }

    /** Football2018.getFootballCardHistory(key) -> card_data [{ID, COST, DATE, COUNTRY_1ST, COUNTRY_2ND, CLAIMED}] */
    public function getFootballCardHistory(Context $ctx): array
    {
        $c = $ctx->character();
        $mine = SoccerFever::cards($c, self::status());
        $rows = [];
        foreach ($mine['cards'] as $i => [$c1, $c2, $cost, $date]) {
            $rows[] = [
                'ID' => (string) ($i + 1), 'COST' => (string) $cost, 'DATE' => (string) $date,
                'COUNTRY_1ST' => (string) $c1, 'COUNTRY_2ND' => (string) $c2, 'CLAIMED' => empty($mine['claimed']) ? '0' : '1',
            ];
        }

        return ['status' => 1, 'card_data' => $rows];
    }

    /** Football2018.claimCard(key): the prize of the best guess, once. */
    public function claimCard(Context $ctx): array
    {
        $c = $ctx->character();
        $s = self::status();
        $granted = GameDb::transaction(function () use ($c, $s) {
            $tier = SoccerFever::tier($c, $s);
            if ($tier === 0) {
                throw new GameError($s['result'] ? 'You have no prize to claim.' : 'The results are not out yet.');
            }
            $prizes = array_map(fn ($r) => str_contains($r, '|') ? explode('|', $r)[(int) $c->gender === 1 ? 1 : 0] : $r,
                (array) SoccerFever::cfg()['prizes'][$tier]);
            $mine = SoccerFever::cards($c, $s);
            $mine['claimed'] = true;
            SoccerFever::putCards($c, $mine);

            return Rewards::grant($c, $prizes, 'soccer.prize' . $tier);
        });

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted) + ['showPopup' => false]];
    }

    private static function status(): array
    {
        return SoccerFever::status() ?? throw new GameError('Soccer Fever is not running right now. Watch the news!');
    }
}
