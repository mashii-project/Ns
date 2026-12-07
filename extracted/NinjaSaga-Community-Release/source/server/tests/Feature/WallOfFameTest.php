<?php

namespace Tests\Feature;

use App\Game\Events\Calendar;
use App\Game\Services\DailyStampService;
use App\Game\Support\ClanSeason;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Game\Ui\NsEventMenu;
use App\Game\Ui\Panels;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Wall of Fame (Ninja Sage WallOfFame): the winners of the finished clan seasons; the stamps side button. */
class WallOfFameTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_wall_shows_each_seasons_winning_clan_and_its_master_of_that_season(): void
    {
        $user = User::factory()->create();
        $master = $this->character($user, 'Kagemaru', ['level' => 60]);
        $other = $this->character($user, 'Second', ['level' => 60]);
        $clan = GameDb::table('clans')->insertGetId(['name' => 'Night Owls', 'master_id' => $master->id, 'season' => 1, 'reputation' => 4200, 'created_at' => now(), 'updated_at' => now()]);
        GameDb::table('clans')->insert(['name' => 'Day Larks', 'master_id' => $other->id, 'season' => 1, 'reputation' => 900, 'created_at' => now(), 'updated_at' => now()]);

        $wall = fn () => Panels::get('fame', $master->fresh(), $user->fresh());
        $this->assertSame([], $wall()->view('')['histories']);

        ClanSeason::archiveUpTo(1);
        // the master changes after the season: the wall keeps the one who led it
        GameDb::table('clans')->where('id', $clan)->update(['master_id' => $other->id]);
        $h = $wall()->view('')['histories'];
        $this->assertCount(1, $h);
        $this->assertSame([1, 'Night Owls', 'Kagemaru', $master->id, '4,200'], [$h[0]['season'], $h[0]['clan_name'], $h[0]['master'], $h[0]['master_id'], $h[0]['reputation']]);

        // listed in the Event Menu's Main Features with Ninja Sage's Fame button picture
        $menu = NsEventMenu::data($master->fresh(), $user->fresh());
        $fame = collect($menu['features'] ?? [])->firstWhere('open', 'gjui:fame');
        $this->assertNotNull($fame);
        $this->assertSame('gj/icons/ns_wall_of_fame.png', $fame['img']);
    }

    public function test_the_stamps_side_button_has_its_tooltip_and_new_mark(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Stamper', ['level' => 30]);
        $data = DailyStampService::extraData($c);
        $this->assertSame('Monthly Login Stamps', $data['newDailyLoginStamp2017_iconEn']);
        $this->assertTrue($data['newDailyLoginStamp2017_iconisNew']);

        $now = Calendar::now();
        State::put($c->id, 'stamp.' . $now->format('Y-m'), ['days' => [(int) $now->day], 'claimed' => []]);
        $this->assertFalse(DailyStampService::extraData($c)['newDailyLoginStamp2017_iconisNew']);
    }
}
