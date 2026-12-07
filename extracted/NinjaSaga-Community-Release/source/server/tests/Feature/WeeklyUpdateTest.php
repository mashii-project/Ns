<?php

namespace Tests\Feature;

use App\Automation\Automation;
use App\Automation\Modules;
use App\Filament\Resources\WeeklyUpdates\Pages\CreateWeeklyUpdate;
use App\Filament\Resources\WeeklyUpdates\Pages\EditWeeklyUpdate;
use App\Filament\Resources\WeeklyUpdates\Pages\ListWeeklyUpdates;
use App\Filament\Resources\WeeklyUpdates\WeeklyUpdateResource;
use App\Mailing\Newsletter;
use App\Models\BugBounty;
use App\Models\CharacterMail;
use App\Models\NewsPost;
use App\Models\User;
use App\Models\UserTrace;
use App\Models\WeeklyUpdate;
use App\Models\WeeklyUpdateGift;
use App\Support\BugBounties;
use App\Support\WeeklyGifts;
use App\Support\WeeklyUpdates;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * The Weekly Update: publishing makes one news post with the bug hunters and starts the gift; the gift
 * reaches active real players once per device group, in batches that resume and never give twice;
 * the dry run writes nothing; the owner previews and publishes in the admin.
 */
class WeeklyUpdateTest extends TestCase
{
    use RefreshDatabase;

    private int $ip = 0;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        Http::fake();   // nothing reaches Discord
        Mail::fake();   // nothing reaches a mail provider
    }

    /** A player: seen 'seen' days ago, made 'age' days ago, with a ninja unless 'ninja' is false. */
    private function player(string $name, array $o = []): User
    {
        $user = User::factory()->create(['username' => 'acct' . strtolower($name), 'email' => strtolower($name) . '@mail.test']);
        $user->forceFill([
            'role' => $o['role'] ?? User::ROLE_PLAYER,
            'last_seen_at' => now()->subDays($o['seen'] ?? 1),
            'created_at' => now()->subDays($o['age'] ?? 30),
        ])->saveQuietly();
        if ($o['ninja'] ?? true) {
            $this->character($user, $name, ['level' => $o['level'] ?? 20]);
        }

        return $user;
    }

    /** The account used this browser (a user_traces device mark), last $days days ago. */
    private function browser(User $user, string $mark, int $days = 1): void
    {
        UserTrace::create(['user_id' => $user->id, 'ip' => '10.0.0.' . (++$this->ip), 'device' => md5($mark),
            'first_seen_at' => now()->subDays(200), 'last_seen_at' => now()->subDays($days)]);
    }

    private function draft(array $attrs = []): WeeklyUpdate
    {
        return WeeklyUpdate::create($attrs + ['number' => WeeklyUpdates::nextNumber(), 'title' => 'Bug fixes',
            'lines' => ['Fixed the pet turn in boss battles'], 'gift_tokens' => 1000]);
    }

    private function owner(): User
    {
        $owner = User::factory()->create(['username' => 'owner']);
        $owner->forceFill(['role' => User::ROLE_SUPERADMIN, 'last_seen_at' => now()])->save();

        return $owner;
    }

    private function bounty(User $user, string $title, string $severity, int $tokens): BugBounty
    {
        return BugBounty::create(['user_id' => $user->id, 'title' => $title, 'severity' => $severity, 'tokens' => $tokens]);
    }

    /** Runs the job until the gift is done. */
    private function giveAll(WeeklyUpdate $u): void
    {
        for ($i = 0; $i < 50 && $u->fresh()->gift_state === 'running'; $i++) {
            $this->artisan('weekly:gifts')->assertSuccessful();
        }
        $this->assertSame('done', $u->fresh()->gift_state);
    }

    public function test_publishing_makes_one_news_post_with_the_bug_hunters(): void
    {
        $aiko = $this->player('Aiko');
        $bren = $this->player('Bren');
        $b1 = $this->bounty($aiko, 'Pet turn freezes the battle', 'major', 8000);
        $b2 = $this->bounty($bren, 'Text outlines vanish on WebGL', 'minor', 3000);
        $b3 = $this->bounty($aiko, 'Store shows a wrong price', 'medium', 5000);
        $pending = $this->bounty($bren, 'Support jutsu stuns allies', 'major', 8000);
        foreach ([$b1, $b2, $b3] as $b) {
            $this->assertTrue(BugBounties::pay($b));
        }
        $u = $this->draft(['number' => 1, 'title' => 'Pets and the store', 'gift_tokens' => 1000,
            'lines' => ['fixed the pet turn in boss battles', '- The Store shows the right price.', '  ']]);
        WeeklyUpdates::attach($u, [$b1->id, $b2->id, $b3->id, $pending->id]);
        $owner = $this->owner();

        $post = WeeklyUpdates::publish($u, $owner->id);

        $this->assertSame('Weekly Update #1: Pets and the store', $post->title);
        $this->assertSame(implode("\n\n", [
            "**What changed**\n\n- Fixed the pet turn in boss battles.\n- The Store shows the right price.",
            "**Bug hunters this week**\n\n- **Aiko**: 13,000 Tokens\n- **Bren**: 3,000 Tokens",
            'Found a bug? Report it and earn up to 10,000 Tokens: [Bug Bounty](' . route('site.bounty') . ')',
            'Every active ninja gets 1,000 Tokens as a thank you.',
        ]), $post->body);
        foreach ([$post->title, $post->summary, $post->body, $post->plainText(), $post->discordText()] as $text) {
            $this->assertDoesNotMatchRegularExpression(WeeklyUpdates::DASH, $text);
        }
        $this->assertSame([true, 'digest', 'all', $owner->id, false, null], [$post->share, $post->mail, $post->server, $post->author_id, $post->is_pinned, $post->source_key]);
        $this->assertTrue($post->isPublished());

        $u->refresh();
        $this->assertSame([$post->id, 'running', 0, $owner->id], [$u->news_post_id, $u->gift_state, $u->gift_cursor, $u->published_by]);
        $this->assertNotNull($u->published_at);
        $this->assertSame($u->id, $b1->fresh()->weekly_update_id);
        $this->assertNull($pending->fresh()->weekly_update_id);          // moves on to the next update
        $this->assertSame([$pending->id], WeeklyUpdates::thisWeek());   // and the next one starts with it

        // a second publish (a double click) makes no second post
        try {
            WeeklyUpdates::publish($u->id, $owner->id);
            $this->fail('published twice');
        } catch (\RuntimeException $e) {
            $this->assertStringContainsString('published already', $e->getMessage());
        }
        $this->assertSame(1, NewsPost::count());

        // on the news page and in the daily news e-mail; what it names stays
        $this->get(route('site.news.show', $post->slug))->assertOk()->assertSee('Bug hunters this week')->assertSee('13,000 Tokens');
        $this->assertTrue(Newsletter::waiting()->whereKey($post->id)->exists());
        WeeklyUpdates::attach($u, []);
        $this->assertSame($u->id, $b1->fresh()->weekly_update_id);
        Mail::assertNothingSent();
        Http::assertNothingSent();
    }

    public function test_an_update_that_is_not_ready_is_not_published(): void
    {
        $u = $this->draft(['title' => 'Snow — and more', 'lines' => ['  '], 'gift_tokens' => 3000]);
        try {
            WeeklyUpdates::publish($u);
            $this->fail('published');
        } catch (\RuntimeException $e) {
            $this->assertStringContainsString('at least one change line', $e->getMessage());
            $this->assertStringContainsString('between 500 and 2,500 Tokens', $e->getMessage());
            $this->assertStringContainsString('without a dash sentence', $e->getMessage());
        }
        $this->assertSame(0, NewsPost::count());
        $this->assertSame([null, 'none'], [$u->fresh()->published_at, $u->fresh()->gift_state]);
        $this->artisan('weekly:gifts')->expectsOutput('Nothing to do.')->assertSuccessful();
    }

    public function test_the_gift_goes_to_active_real_players_once_per_device_group(): void
    {
        $active = $this->player('Active');
        $strong = $this->character($active, 'ActiveMain', ['level' => 50]);
        $veteran = $this->player('Veteran', ['seen' => 13]);   // seen 13 days before: still active
        $this->player('Banned')->forceFill(['banned_at' => now()->subDay()])->saveQuietly();
        $served = $this->player('Served');
        $served->forceFill(['banned_at' => now()->subDays(8), 'banned_until' => now()->subDay()])->saveQuietly();   // the ban is over
        $this->player('Support', ['role' => User::ROLE_SUPPORT]);
        $this->player('Admin', ['role' => User::ROLE_ADMIN]);
        $this->player('Away', ['seen' => 15]);
        $this->player('NoNinja', ['ninja' => false]);

        // one device group, also through a second browser: only its most recently seen account
        $main = $this->player('Main', ['seen' => 2]);
        $alt = $this->player('Alt', ['seen' => 0]);
        $third = $this->player('Third', ['seen' => 1]);
        $this->browser($main, 'pc');
        $this->browser($alt, 'pc');
        $this->browser($alt, 'phone');
        $this->browser($third, 'phone');
        // a staff account on a player's browser does not take the player's gift
        $sharer = $this->player('Sharer', ['seen' => 3]);
        $mod = $this->player('Moderator', ['role' => User::ROLE_MODERATOR, 'seen' => 0]);
        $this->browser($sharer, 'laptop');
        $this->browser($mod, 'laptop');
        // a browser mark older than bounty.gift.device_days links nothing
        $loner = $this->player('Loner', ['seen' => 1]);
        $this->browser($loner, 'pc', 120);

        $u = $this->draft(['gift_tokens' => 1500]);
        WeeklyUpdates::publish($u, $this->owner()->id);
        $this->travel(5)->minutes();
        $this->player('Late', ['age' => 0, 'seen' => 0]);   // made after the update was published

        $this->giveAll($u);

        $winners = [$active->id, $veteran->id, $served->id, $alt->id, $sharer->id, $loner->id];
        sort($winners);
        $this->assertSame($winners, WeeklyUpdateGift::where('weekly_update_id', $u->id)->orderBy('user_id')->pluck('user_id')->map(fn ($id) => (int) $id)->all());
        foreach (User::all() as $user) {
            $this->assertSame(in_array($user->id, $winners, true) ? 1500 : 0, (int) $user->tokens, $user->username);
        }
        $ledger = DB::table('token_ledger')->where('user_id', $active->id)->sole();
        $this->assertSame([1500, 'game:weekly_gift', 'Weekly Update #' . $u->number . ' gift'], [(int) $ledger->delta, $ledger->reason, $ledger->note]);
        $this->assertSame(count($winners), DB::table('token_ledger')->count());

        // the notice mail goes to the strongest ninja
        $mail = CharacterMail::where('character_id', $strong->id)->sole();
        $this->assertSame('Weekly Update gift', $mail->title);
        $this->assertStringContainsString('Weekly Update gift: 1,500 Tokens are on your account', $mail->body);
        $this->assertNull($mail->rewards);
        $this->assertSame(count($winners), CharacterMail::count());
        $this->assertSame($strong->id, (int) WeeklyUpdateGift::where('user_id', $active->id)->value('character_id'));
        $this->assertNotNull($u->fresh()->gift_done_at);
    }

    public function test_batches_resume_after_a_stop_and_nothing_is_given_twice(): void
    {
        config(['bounty.gift.batch' => 2]);
        $players = [];
        foreach (['Aki', 'Bo', 'Cy', 'Dee', 'Eli'] as $name) {
            $players[] = $this->player($name);
        }
        $u = $this->draft(['gift_tokens' => 500]);
        WeeklyUpdates::publish($u, $this->owner()->id);

        $this->artisan('weekly:gifts')->expectsOutputToContain('2 gift(s) given, 2 account(s) looked at')->assertSuccessful();
        $u->refresh();
        $this->assertSame(['running', $players[1]->id], [$u->gift_state, $u->gift_cursor]);

        // a run that stopped before it saved its cursor: the same accounts come again, nothing twice
        WeeklyUpdate::whereKey($u->id)->update(['gift_cursor' => 0]);
        $this->artisan('weekly:gifts')->expectsOutputToContain('0 gift(s) given')->assertSuccessful();
        $this->giveAll($u);
        $this->assertSame(5, WeeklyUpdateGift::where('weekly_update_id', $u->id)->count());

        // everything again from the start: still one gift each
        WeeklyUpdate::whereKey($u->id)->update(['gift_state' => 'running', 'gift_cursor' => 0]);
        $this->giveAll($u);
        $this->artisan('weekly:gifts')->expectsOutput('Nothing to do.')->assertSuccessful();
        $this->assertSame(['given' => 0, 'looked' => 0, 'done' => true], WeeklyGifts::batch($u->fresh()));
        $this->assertSame(5, WeeklyUpdateGift::where('weekly_update_id', $u->id)->count());
        foreach ($players as $p) {
            $this->assertSame(500, (int) $p->fresh()->tokens);
            $this->assertSame(1, DB::table('token_ledger')->where('user_id', $p->id)->count());
            $this->assertSame(1, CharacterMail::where('character_id', $p->characters()->value('id'))->count());
        }

        // the job runs through the automation runner like the others
        $this->assertSame('weekly:gifts', Modules::get('weekly_gift')['command']);
        $this->assertSame('* * * * *', Modules::get('weekly_gift')['cron']);
        $this->assertStringStartsWith('ok', Automation::run('weekly_gift'));
    }

    public function test_a_dry_run_counts_and_writes_nothing(): void
    {
        $this->player('Aoi');
        $ben = $this->player('Ben', ['seen' => 2]);
        $cid = $this->player('Cid', ['seen' => 1]);
        $this->browser($ben, 'tablet');
        $this->browser($cid, 'tablet');
        $this->player('Dax')->forceFill(['banned_at' => now()])->saveQuietly();
        $u = $this->draft(['gift_tokens' => 2000]);

        $snapshot = fn (): array => [
            User::orderBy('id')->pluck('tokens', 'id')->all(),
            DB::table('token_ledger')->count(),
            DB::table('weekly_update_gifts')->count(),
            CharacterMail::count(),
            NewsPost::count(),
            DB::table('weekly_updates')->orderBy('id')->get()->map(fn ($r) => (array) $r)->all(),
        ];
        $before = $snapshot();
        $this->artisan('weekly:gifts', ['--dry-run' => true, '--update' => $u->id])
            ->expectsOutput('Dry run, nothing written. Weekly Update #1: 2 account(s) would get 2,000 Tokens each, 4,000 Tokens in all; 0 got it already.')
            ->assertSuccessful();
        $this->assertSame(['accounts' => 2, 'tokens' => 4000, 'each' => 2000, 'given' => 0], WeeklyGifts::preview($u));
        $this->assertEquals($before, $snapshot());

        // published: the dry run counts what is left, and still writes nothing
        WeeklyUpdates::publish($u, $this->owner()->id);
        $before = $snapshot();
        $this->artisan('weekly:gifts', ['--dry-run' => true])->expectsOutputToContain('2 account(s) would get 2,000 Tokens each')->assertSuccessful();
        $this->assertEquals($before, $snapshot());
        $this->giveAll($u);
        $this->assertSame([$cid->id], WeeklyUpdateGift::whereIn('user_id', [$ben->id, $cid->id])->pluck('user_id')->map(fn ($id) => (int) $id)->all());
        $this->artisan('weekly:gifts', ['--dry-run' => true, '--update' => $u->id])
            ->expectsOutputToContain('0 account(s) would get 2,000 Tokens each, 0 Tokens in all; 2 got it already.')->assertSuccessful();

        $this->artisan('weekly:gifts', ['--dry-run' => true, '--update' => 'abc'])->assertFailed();
        $this->artisan('weekly:gifts', ['--dry-run' => true, '--update' => 999])->assertFailed();
    }

    public function test_the_owner_previews_and_publishes_in_the_admin(): void
    {
        $this->player('Aoi');
        $this->player('Ben');
        $paid = $this->bounty($this->player('Aiko'), 'Pet turn freezes the battle', 'major', 8000);
        BugBounties::pay($paid);
        $owner = $this->owner();
        $this->actingAs($owner);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        $this->get(WeeklyUpdateResource::getUrl('index'))->assertOk()->assertSee('Weekly updates');
        $this->get(WeeklyUpdateResource::getUrl('create'))->assertOk()->assertSee('Add a line');

        // the gift stays within 500 and 2,500
        Livewire::test(CreateWeeklyUpdate::class)
            ->fillForm(['title' => 'Winter is near', 'lines' => [['line' => 'Snow in the village']], 'gift_tokens' => 2600])
            ->call('create')
            ->assertHasFormErrors(['gift_tokens']);
        Livewire::test(CreateWeeklyUpdate::class)
            ->assertSchemaStateSet(['number' => 1, 'gift_tokens' => 1000, 'bounty_ids' => [$paid->id]])
            ->fillForm(['title' => 'Winter is near', 'lines' => [['line' => 'Snow in the village'], ['line' => 'Faster loading']], 'gift_tokens' => 2000])
            ->call('create')
            ->assertHasNoFormErrors();
        $u = WeeklyUpdate::sole();
        $this->assertSame([1, ['Snow in the village', 'Faster loading'], 2000, $owner->id], [$u->number, $u->lines, $u->gift_tokens, $u->created_by]);
        $this->assertSame($u->id, $paid->fresh()->weekly_update_id);
        $this->get(WeeklyUpdateResource::getUrl('edit', ['record' => $u]))->assertOk()->assertSee('Winter is near')->assertSee('Publish');

        // Preview: the news text; on the edit page the form as it is now, saved or not
        Livewire::test(ListWeeklyUpdates::class)
            ->mountAction(TestAction::make('preview')->table($u))
            ->assertMountedActionModalSee(['Weekly Update #1: Winter is near', 'Snow in the village.', 'Bug hunters this week', 'Aiko', 'Every active ninja gets 2,000 Tokens as a thank you.']);
        Livewire::test(EditWeeklyUpdate::class, ['record' => $u->getRouteKey()])
            ->fillForm(['title' => 'Winter is here'])
            ->mountAction('preview')
            ->assertMountedActionModalSee('Weekly Update #1: Winter is here');
        $this->assertSame('Winter is near', $u->fresh()->title);

        // only the owner publishes
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin);
        Livewire::test(ListWeeklyUpdates::class)
            ->assertActionVisible(TestAction::make('preview')->table($u))
            ->assertActionHidden(TestAction::make('publish')->table($u));

        // the dialog says how far the gift reaches (Aoi, Ben, Aiko; staff never)
        $this->actingAs($owner);
        Livewire::test(ListWeeklyUpdates::class)
            ->mountAction(TestAction::make('publish')->table($u))
            ->assertMountedActionModalSee('3 accounts get 2,000 Tokens each (6,000 Tokens in all)')
            ->callMountedAction()
            ->assertHasNoActionErrors();
        $this->assertNotNull($u->fresh()->published_at);
        $this->assertSame('Weekly Update #1: Winter is near', NewsPost::sole()->title);
        $this->assertSame(0, WeeklyUpdateGift::count());   // the job gives it, not the click

        // published: not edited, removed or published again
        Livewire::test(ListWeeklyUpdates::class)
            ->assertActionHidden(TestAction::make('publish')->table($u->fresh()))
            ->assertActionHidden(TestAction::make('edit')->table($u->fresh()))
            ->assertActionHidden(TestAction::make('delete')->table($u->fresh()))
            ->assertActionVisible(TestAction::make('openNews')->table($u->fresh()));
        $this->assertFalse($u->fresh()->delete());
        $this->get(WeeklyUpdateResource::getUrl('edit', ['record' => $u]))->assertForbidden();
        $this->giveAll($u);
        $this->assertSame(3, WeeklyUpdateGift::count());

        // a draft can be removed; its bounties are free for the next update again
        $next = $this->draft(['title' => 'Next week']);
        $late = $this->bounty($this->player('Kai'), 'Chat button shows in missions', 'minor', 3000);
        WeeklyUpdates::attach($next, [$late->id]);
        $this->assertSame($next->id, $late->fresh()->weekly_update_id);
        Livewire::test(ListWeeklyUpdates::class)->callAction(TestAction::make('delete')->table($next))->assertHasNoActionErrors();
        $this->assertNull(WeeklyUpdate::find($next->id));
        $this->assertNull($late->fresh()->weekly_update_id);
    }
}
