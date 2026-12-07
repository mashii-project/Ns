<?php

namespace Tests;

use App\Models\Character;
use App\Models\User;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    /** RefreshDatabase rolls back the website and the classic game database (both in memory). */
    protected array $connectionsToTransact = [null, 'classic'];

    protected function setUp(): void
    {
        parent::setUp();
        // forms posted by tests have no fill time (AccountSecurity::checkGuard; its own test turns it on)
        config(['genjutsu.form_guard' => false]);
    }

    /** A classic-server character with the columns character creation fills in. */
    protected function character(User $user, string $name, array $stats = []): Character
    {
        $c = new Character();
        $c->forceFill([
            'user_id' => $user->id, 'name' => $name, 'gender' => 0, 'rank' => 1, 'hair' => '01_0', 'face' => '01_0',
            'equipped_weapon' => 1, 'equipped_body_set' => 1, 'equipped_skills' => '', 'inv_slots' => [],
        ] + $stats)->save();

        return $c;
    }
}
