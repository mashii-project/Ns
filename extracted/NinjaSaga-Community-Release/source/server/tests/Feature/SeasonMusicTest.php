<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Services\CharacterDAO;
use App\Game\Services\CharacterExtraService;
use App\Models\User;
use App\Support\SeasonMusic;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Seasonal music: Halloween and Christmas themes by date, the player's own pick, saved options. */
class SeasonMusicTest extends TestCase
{
    use RefreshDatabase;

    private function at(string $date): CarbonImmutable
    {
        return CarbonImmutable::parse($date . ' 12:00', (string) config('genjutsu.game_timezone'));
    }

    public function test_the_season_follows_the_date(): void
    {
        config(['genjutsu.music.force' => '']);
        $this->assertSame('halloween', SeasonMusic::current($this->at('2027-10-20'))['key']);
        $this->assertSame('christmas', SeasonMusic::current($this->at('2027-12-25'))['key']);
        $jan = SeasonMusic::current($this->at('2028-01-03'));
        $this->assertSame('christmas', $jan['key']);
        $this->assertSame('2027-12-01', $jan['start']->toDateString());   // the season began last year
        $this->assertNull(SeasonMusic::current($this->at('2028-02-10')));
        $this->assertNull(SeasonMusic::current($this->at('2027-11-22')));
    }

    public function test_every_season_track_exists(): void
    {
        foreach ((array) config('genjutsu.music.seasons') as $key => $s) {
            foreach (array_merge([$s['village']], (array) $s['battle']) as $file) {
                $this->assertFileExists(base_path('../client/gj/sounds/season/' . $file), "$key: $file");
            }
        }
    }

    public function test_the_seasons_theme_is_the_pick_until_the_player_chooses(): void
    {
        config(['genjutsu.music.force' => '']);
        $dec = $this->at('2027-12-10');
        // chose a track in summer: the season's theme now
        $this->assertSame(SeasonMusic::SEASON_INDEX, SeasonMusic::options(['music' => 1, 'at' => $this->at('2027-07-01')->getTimestamp()], $dec)['music_index']);
        // chose a track during the season: that one
        $this->assertSame(2, SeasonMusic::options(['music' => 2, 'at' => $this->at('2027-12-05')->getTimestamp()], $dec)['music_index']);
        // the season is over: its theme falls back to the first
        $this->assertSame(0, SeasonMusic::options(['music' => SeasonMusic::SEASON_INDEX, 'at' => 1], $this->at('2028-02-01'))['music_index']);
        $o = SeasonMusic::options(['music' => 0, 'music_volume' => 0.4, 'sound_volume' => 0, 'at' => 1], $this->at('2028-03-01'));
        $this->assertSame(0.4, $o['music_volume']);
        $this->assertSame(0, $o['sfx']);
    }

    public function test_extra_data_carries_the_season_and_the_saved_options(): void
    {
        config(['genjutsu.music.force' => 'christmas']);
        $user = User::factory()->create();
        $c = $this->character($user, 'Snowy', ['level' => 30]);

        $save = new Context('OptionData.setOption', ['key', 1, 0.5, 0], '127.0.0.1');
        $save->user = $user;
        $save->character = $c;
        app(CharacterExtraService::class)->setOption($save);

        $ctx = new Context('CharacterDAO.getExtraData', ['key', '', ''], '127.0.0.1');
        $ctx->user = $user->fresh();
        $ctx->character = $c->fresh();
        $extra = app(CharacterDAO::class)->getExtraData($ctx)['result'];

        $this->assertSame('christmas', $extra['gj_music']['season']);
        $this->assertSame('gj/sounds/season/christmas-village.mp3', $extra['gj_music']['village']);
        $this->assertSame('gj/sounds/season/christmas-battle.mp3', $extra['gj_music']['battle']);
        // picked during the (forced) season: the player's own track, volume and effects
        $this->assertSame(['music_index' => 1, 'music_volume' => 0.5, 'sfx' => 0], $extra['option_data']);
    }
}
