<?php

namespace Tests\Feature;

use App\Game\Support\ClientHash;
use App\Game\Support\GameDb;
use App\Mail\AccountActionMail;
use App\Models\ActivityPost;
use App\Models\Character;
use App\Models\CharacterFriend;
use App\Models\FriendRequest;
use App\Models\SupportTicket;
use App\Models\User;
use App\Support\ActivityFeed;
use App\Support\SupportDesk;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class PlayerPanelTest extends TestCase
{
    use RefreshDatabase;

    private function ninja(string $name, array $stats = [], ?User $user = null): Character
    {
        return $this->character($user ?? User::factory()->create(), $name, $stats);
    }

    // ---------------------------------------------------------------- support

    public function test_player_opens_ticket_and_staff_reply_sends_mail(): void
    {
        Mail::fake();
        $user = User::factory()->create();
        $this->actingAs($user);

        $this->get('/support')->assertOk()->assertSee('Submit Ticket');
        $this->post('/support', ['category' => 'bug', 'subject' => 'Battle freeze', 'message' => 'The game froze after the boss fight.'])->assertRedirect();

        $ticket = SupportTicket::firstOrFail();
        $this->assertSame(SupportTicket::STATUS_OPEN, $ticket->status);

        $staff = User::factory()->create();
        $staff->forceFill(['role' => User::ROLE_SUPPORT])->save();
        SupportDesk::staffReply($ticket, $staff, 'Thanks, fixed in the next update.');
        $this->assertSame(SupportTicket::STATUS_ANSWERED, $ticket->fresh()->status);
        Mail::assertSent(AccountActionMail::class, fn ($m) => $m->hasTo($user->email));

        $this->post("/support/{$ticket->id}/reply", ['message' => 'Thank you!'])->assertRedirect();
        $this->assertSame(SupportTicket::STATUS_OPEN, $ticket->fresh()->status);
        $this->get('/support')->assertSee('Genjutsu Staff')->assertSee('fixed in the next update');
    }

    public function test_players_cannot_touch_other_tickets_and_open_tickets_are_limited(): void
    {
        $owner = User::factory()->create();
        $ticket = SupportDesk::open($owner, 'other', 'Hello there', 'Some long enough message.');

        $this->actingAs(User::factory()->create());
        $this->post("/support/{$ticket->id}/reply", ['message' => 'hijack'])->assertNotFound();
        $this->post("/support/{$ticket->id}/close")->assertNotFound();

        $this->actingAs($owner);
        SupportDesk::open($owner, 'other', 'Second one', 'Some long enough message.');
        SupportDesk::open($owner, 'other', 'Third one', 'Some long enough message.');
        $this->post('/support', ['category' => 'bug', 'subject' => 'Fourth', 'message' => 'Too many open tickets now.'])->assertSessionHasErrors('subject');
    }

    // ---------------------------------------------------------------- friends

    public function test_friend_request_and_accept_from_the_website(): void
    {
        $alice = $this->ninja('Alice', ['level' => 30]);
        $bob = $this->ninja('Bobby', ['level' => 32]);

        $this->actingAs($alice->user)->get('/friends')->assertOk()->assertSee('Bobby');
        $this->post('/friends/add', ['char' => $alice->id, 'target' => $bob->id])->assertSessionHas('status');
        $this->assertTrue(FriendRequest::where('to_character_id', $bob->id)->where('from_character_id', $alice->id)->exists());

        $this->actingAs($bob->user)->get('/friends?tab=requests')->assertSee('Alice');
        $this->post('/friends/accept', ['char' => $bob->id, 'target' => $alice->id])->assertSessionHas('status');
        $this->assertSame(2, CharacterFriend::count());

        $this->post('/friends/remove', ['char' => $bob->id, 'target' => $alice->id]);
        $this->assertSame(0, CharacterFriend::count());
    }

    public function test_cannot_act_for_someone_elses_character_or_add_own_alt(): void
    {
        $mine = $this->ninja('Mine');
        $alt = $this->ninja('MyAlt', [], $mine->user);
        $theirs = $this->ninja('Theirs');

        $this->actingAs($mine->user);
        $this->post('/friends/add', ['char' => $theirs->id, 'target' => $mine->id])->assertNotFound();
        $this->post('/friends/add', ['char' => $mine->id, 'target' => $alt->id])->assertSessionHas('error');
        $this->assertSame(0, FriendRequest::count());
    }

    // invites: tests/Feature/ReferralRewardTest.php

    // ----------------------------------------------------------- secure code

    public function test_secure_code_replaces_password_for_deleting_characters(): void
    {
        $user = User::factory()->create(['username' => 'Deleter', 'password' => 'Account123']);
        $this->actingAs($user);

        $this->post('/settings/secure-code', ['current_password' => 'Account123', 'secure_code' => 'Account123', 'secure_code_confirmation' => 'Account123'])
            ->assertSessionHasErrors('secure_code', null, 'securecode');
        $this->post('/settings/secure-code', ['current_password' => 'Account123', 'secure_code' => 'Kunai77', 'secure_code_confirmation' => 'Kunai77'])
            ->assertSessionHas('ok_securecode');

        // The game proves the code with its session hash (ConfirmationDoc password popup).
        $key = str_repeat('c', 32);
        $user = $user->fresh();
        $this->assertNotSame('Kunai77', $user->getRawOriginal('secure_code'), 'stored encrypted');
        $this->assertFalse($user->secureCodeMatches($key, ClientHash::make($key, 'Account123')));
        $this->assertTrue($user->secureCodeMatches($key, ClientHash::make($key, 'Kunai77')));
    }

    // -------------------------------------------------------------- activity

    public function test_game_events_create_activity_posts(): void
    {
        config(['genjutsu.activity.enabled' => true]);
        $char = $this->ninja('Rock', ['level' => 9]);

        $char->forceFill(['level' => 10])->save();
        $this->assertDatabaseHas('activity_posts', ['character_id' => $char->id, 'type' => 'level', 'message' => 'Rock reached level 10!'], 'classic');

        $char->forceFill(['level' => 11])->save(); // not a milestone
        $this->assertSame(1, ActivityPost::count());

        $char->forceFill(['rank' => Character::RANK_CHUNIN])->save();
        $this->assertDatabaseHas('activity_posts', ['type' => 'level', 'message' => 'Rock has been promoted to Chunin!'], 'classic');
    }

    public function test_claiming_activity_rewards(): void
    {
        config(['genjutsu.activity.claim_reward' => 'gold_500', 'genjutsu.activity.daily_claims' => 2]);
        $poster = $this->ninja('Poster');
        $post = ActivityFeed::post($poster, 'battle', 'Poster won!');
        $this->assertNotNull($post);

        $fan = $this->ninja('Fan', ['gold' => 0]);
        $this->actingAs($fan->user)->get('/activity')->assertOk()->assertSee('Poster won!')->assertSee('Claim 500 Gold');

        $this->post("/activity/{$post->id}/claim", ['char' => $fan->id])->assertSessionHas('status');
        $this->assertSame(500, (int) $fan->fresh()->gold);
        $this->post("/activity/{$post->id}/claim", ['char' => $fan->id])->assertSessionHas('error');
        $this->assertSame(500, (int) $fan->fresh()->gold);

        // Own posts cannot be claimed.
        $this->actingAs($poster->user)->post("/activity/{$post->id}/claim", ['char' => $poster->id])->assertSessionHas('error');

        // Daily limit.
        Cache::flush();
        $p2 = ActivityFeed::post($this->ninja('A'), 'skill', 'A learned something');
        $p3 = ActivityFeed::post($this->ninja('B'), 'skill', 'B learned something');
        $this->actingAs($fan->user);
        $this->post("/activity/{$p2->id}/claim", ['char' => $fan->id])->assertSessionHas('status');
        $this->post("/activity/{$p3->id}/claim", ['char' => $fan->id])->assertSessionHas('error');
        $this->assertSame(1000, (int) $fan->fresh()->gold);
    }

    public function test_pvp_wins_are_imported_without_old_history(): void
    {
        config(['genjutsu.activity.enabled' => true]);
        $a = $this->ninja('Winner');
        $b = $this->ninja('Loser');
        $battle = fn (string $key) => GameDb::table('pvp_battles')->insert([
            'match_key' => $key, 'type' => 'quick', 'mode' => 1, 'team_a' => json_encode([$a->id]), 'team_b' => json_encode([$b->id]),
            'winners' => json_encode([$a->id]), 'rated' => true, 'season' => 1, 'created_at' => now(),
        ]);
        $battle('old');

        $this->assertSame(0, ActivityFeed::importPvpWins()); // first run only sets the starting point

        $battle('new');
        $this->assertSame(1, ActivityFeed::importPvpWins());
        $this->assertTrue(ActivityPost::where('character_id', $a->id)->where('type', 'battle')
            ->where('message', 'Winner defeated Loser in an Arena battle!')->exists());
        $this->assertSame(0, ActivityFeed::importPvpWins());
    }

    public function test_player_panel_pages_render(): void
    {
        $char = $this->ninja('Viewer', ['level' => 15]);
        $this->actingAs($char->user);
        foreach (['/activity', '/activity?type=level', '/friends', '/friends?tab=friends', '/friends?tab=requests', '/friends?q=Vie', '/settings', '/support', '/store'] as $url) {
            $this->get($url)->assertOk();
        }
    }
}
