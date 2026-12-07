<?php

namespace Tests\Feature;

use App\Game\Support\GameDb;
use App\Models\ActivityPost;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Level-ups and promotions happen inside game transactions (missions, battles...); the Activity
 * feed must still see them, and only once the transaction commits.
 */
class ActivityLevelUpTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_level_up_inside_a_game_transaction_is_posted(): void
    {
        $c = $this->character(User::factory()->create(), 'Climber', ['level' => 4]);

        GameDb::transaction(function () use ($c) {
            $c->forceFill(['level' => 6])->save();      // jumps past level 5
            $c->forceFill(['gold' => 999])->save();     // a later save in the same transaction
        });

        $this->assertSame(['Climber reached level 6!'], ActivityPost::where('character_id', $c->id)->pluck('message')->all());
    }

    public function test_a_level_up_that_is_rolled_back_is_not_posted(): void
    {
        $c = $this->character(User::factory()->create(), 'Faller', ['level' => 9]);

        try {
            GameDb::transaction(function () use ($c) {
                $c->forceFill(['level' => 10])->save();
                throw new \RuntimeException('battle refused');
            });
        } catch (\RuntimeException) {
        }

        $this->assertSame(0, ActivityPost::count());
    }

    public function test_levels_between_milestones_are_not_posted(): void
    {
        $c = $this->character(User::factory()->create(), 'Walker', ['level' => 6]);

        GameDb::transaction(fn () => $c->forceFill(['level' => 7])->save());

        $this->assertSame(0, ActivityPost::count());
    }
}
