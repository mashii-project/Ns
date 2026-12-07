<?php

namespace Tests\Feature;

use App\Models\ClientPerf;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** POST /play/perf: the Play page's frame-rate reports (site.js gjPerf, Admin > Client performance). */
class ClientPerfTest extends TestCase
{
    use RefreshDatabase;

    private function report(array $rows, array $extra = []): array
    {
        return $extra + ['rows' => $rows, 'renderer' => 'wgpu', 'quality' => 'high', 'gpu' => 'ANGLE (Test GPU)', 'touch' => false];
    }

    public function test_a_report_keeps_one_row_per_scene(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user)->postJson('/play/perf', $this->report([
            ['fps' => 14.5, 'worst' => 310, 'scene' => 'village'],
            ['fps' => 15.5, 'worst' => 120, 'scene' => 'village'],
            ['fps' => 30, 'worst' => 80, 'scene' => 'battle'],
        ]))->assertNoContent();

        $village = ClientPerf::where('scene', 'village')->first();
        $this->assertSame(2, ClientPerf::count());
        $this->assertSame($user->id, $village->user_id);
        $this->assertSame(15.0, $village->fps);
        $this->assertSame(310, $village->worst_ms);
        $this->assertSame('wgpu', $village->renderer);
        $this->assertSame('ANGLE (Test GPU)', $village->gpu);
    }

    public function test_bad_reports_and_guests_are_refused(): void
    {
        $this->postJson('/play/perf', $this->report([['fps' => 20, 'worst' => 50, 'scene' => 'village']]))->assertUnauthorized();

        $user = User::factory()->create();
        $this->actingAs($user)->postJson('/play/perf', $this->report([['fps' => 20, 'worst' => 50, 'scene' => 'arena']]))->assertUnprocessable();
        $this->actingAs($user)->postJson('/play/perf', $this->report([['fps' => -1, 'worst' => 50, 'scene' => 'village']]))->assertUnprocessable();
        $this->actingAs($user)->postJson('/play/perf', $this->report([['fps' => 20, 'worst' => 50, 'scene' => 'village']], ['renderer' => 'flash']))->assertUnprocessable();
        $this->assertSame(0, ClientPerf::count());
    }

    public function test_a_player_sends_three_reports_in_five_minutes_at_most(): void
    {
        $user = User::factory()->create();
        $row = [['fps' => 25, 'worst' => 40, 'scene' => 'other']];
        for ($i = 0; $i < 3; $i++) {
            $this->actingAs($user)->postJson('/play/perf', $this->report($row))->assertNoContent();
        }
        $this->actingAs($user)->postJson('/play/perf', $this->report($row))->assertStatus(429);
        $this->assertSame(3, ClientPerf::count());
    }
}
