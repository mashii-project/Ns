<?php

namespace Tests\Feature;

use Tests\TestCase;

/** Daily Scratch: an XP% card may not make levels cheap (2026-11-23: a level cost about 70 tokens). */
class ScratchCardTest extends TestCase
{
    /** Average percent of a level that one card of the table gives. */
    private function xpPerCard(array $table): float
    {
        $weights = array_sum(array_column($table, 2));
        $xp = 0;
        foreach ($table as [$type, $amount, $weight]) {
            if ($type === 'XP%') {
                $xp += $amount * $weight;
            }
        }

        return $xp / $weights;
    }

    public function test_a_level_costs_hundreds_of_tokens_of_cards(): void
    {
        $cfg = config('game.scratch');
        $cardsPerLevel = 100 / $this->xpPerCard($cfg['token']);
        $this->assertGreaterThan(500, $cardsPerLevel * $cfg['token_price']);   // tokens a level costs
        $this->assertLessThanOrEqual(1.0, $this->xpPerCard($cfg['free']));    // a free card: at most 1% of a level
    }
}
