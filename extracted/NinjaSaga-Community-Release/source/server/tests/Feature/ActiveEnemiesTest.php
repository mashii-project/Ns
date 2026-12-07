<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Events\Calendar;
use App\Game\Services\CharacterDAO;
use App\Game\Support\ActiveEnemies;
use App\Game\Support\GameDb;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * extraData.activeEnemy: the 3.3 client reads it unchecked in the tooltip of every item with an
 * "extra effect" (without it those tooltips threw and their icons stayed away).
 */
class ActiveEnemiesTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_list_is_always_sent_and_follows_the_running_events(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Beast Hunter', ['level' => 40]);
        $extra = function () use ($user, $c) {
            $ctx = new Context('CharacterDAO.getExtraData', ['key', '', ''], '127.0.0.1');
            $ctx->user = $user->fresh();
            $ctx->character = $c->fresh();

            return app(CharacterDAO::class)->getExtraData($ctx)['result'];
        };

        // the Azure Dragon Blade names the Azure Dragon (enemy514)
        $this->assertContains('enemy514', ActiveEnemies::named());

        // no event: the list is there and empty of event beasts
        Calendar::forget();
        $list = $extra()['activeEnemy'];
        $this->assertIsArray($list);
        $this->assertTrue(array_is_list($list));
        $this->assertNotContains('enemy514', $list);

        // the Easter event fights the four beasts and the Kirin: they are active while it runs
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_easter', 'name' => 'Easter', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $list = $extra()['activeEnemy'];
        foreach (['enemy514', 'enemy515', 'enemy516', 'enemy517', 'enemy518'] as $id) {
            $this->assertContains($id, $list);
        }
        $this->assertNotContains('enemy560', $list);   // the Rainbow Kirin is in no running event
        $this->assertSame([], array_diff($list, ActiveEnemies::named()));
    }
}
