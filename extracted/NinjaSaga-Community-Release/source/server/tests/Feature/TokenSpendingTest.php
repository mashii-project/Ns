<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\NsEventMenu;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\TokenSpending;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Token Spending (Ninja Sage's IndependenceSpending): tokens spent in the game during the event
 * unlock 13 milestones, each claimed once per account and run.
 */
class TokenSpendingTest extends TestCase
{
    use RefreshDatabase;

    private function runIndependence(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_independence', 'name' => 'Independence Festival', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
    }

    public function test_spent_tokens_unlock_milestones_claimed_once_per_account(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => 1000])->save();
        $hero = $this->character($user, 'Hero', ['level' => 20]);
        $alt = $this->character($user, 'Alt', ['level' => 5]);

        $this->assertNull(TokenSpending::event());
        $this->assertFalse(Panels::get('spending', $hero, $user)->available());

        $this->runIndependence();
        $ev = TokenSpending::event();
        $this->assertSame('ev_independence', $ev['key']);
        $this->assertCount(13, $ev['milestones']);
        $this->assertSame([10, 50000], [$ev['milestones'][0]['req'], $ev['milestones'][12]['req']]);

        // Spending before the event does not count; spending in the game during it does.
        DB::table('token_ledger')->insert(['user_id' => $user->id, 'delta' => -500, 'balance_after' => 500, 'reason' => 'game:old', 'note' => 'old', 'created_at' => $ev['start']->subDay()->setTimezone(config('app.timezone'))]);
        Wallet::spend($hero, 0, 70, 'test.shop');
        Wallet::spend($alt, 0, 50, 'test.shop');
        Wallet::addTokens($user->id, 999, 'test.reward');   // tokens gained are not "spent" back
        $this->assertSame(120, TokenSpending::spent($user->id, $ev['start'], $ev['end']));

        $view = Panels::get('spending', $hero, $user)->view('ns')['ns'];
        $this->assertSame(120, $view['spent']);
        $this->assertSame([true, true, true, true, false], array_column(array_slice($view['rows'], 0, 5), 'ready'));
        $this->assertSame('item500_25', $view['rows'][3]['items'][0]['code'] . (($view['rows'][3]['items'][0]['n'] ?? 1) > 1 ? '_' . $view['rows'][3]['items'][0]['n'] : ''));

        $panel = Panels::get('spending', $hero, $user);
        $granted = $panel->act('claim', '100');
        $this->assertNotEmpty($granted['granted']);
        $this->assertSame(1, DB::table('spending_claims')->where('user_id', $user->id)->count());

        // The same account cannot take it again, not even on another ninja.
        foreach ([$hero, $alt] as $c) {
            try {
                Panels::get('spending', $c, $user)->act('claim', '100');
                $this->fail('A milestone was claimed twice.');
            } catch (GameError $e) {
                $this->assertStringContainsString('already claimed', $e->getMessage());
            }
        }
        $this->expectException(GameError::class);
        Panels::get('spending', $alt, $user)->act('claim', '250');   // not reached yet
    }

    public function test_refunded_tokens_do_not_count_and_the_event_menu_lists_it(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => 100])->save();
        $hero = $this->character($user, 'Hero', ['level' => 20, 'gold' => 0]);
        $this->runIndependence();
        $ev = TokenSpending::event();

        try {
            Wallet::spend($hero, 50, 30, 'test.both');   // tokens taken, then given back: no gold
        } catch (GameError) {
        }
        $this->assertSame(100, (int) $user->fresh()->tokens);
        $this->assertSame(0, TokenSpending::spent($user->id, $ev['start'], $ev['end']));

        $menu = NsEventMenu::data($hero, $user);
        $entry = collect($menu['event:permanent'])->firstWhere('open', 'gjui:spending');
        $this->assertNotNull($entry);
        $this->assertSame('Token Spending', $entry['name']);
        $this->assertSame('skill22284', $entry['item']);   // the grand prize as its icon
    }
}
