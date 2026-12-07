<?php

namespace Tests\Feature;

use App\Filament\Pages\MailStatus;
use App\Filament\Pages\SiteSettings;
use App\Mail\AccountActionMail;
use App\Mail\NewsletterMail;
use App\Mailing\MessageRejected;
use App\Mailing\Newsletter;
use App\Mailing\Providers;
use App\Models\AutomationDeadLetter;
use App\Models\NewsMailing;
use App\Models\NewsPost;
use App\Models\User;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request as HttpRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Outgoing mail through the providers in order (failover, resting, daily limits, refused e-mails,
 * the Brevo, Mailjet, Resend and SendPulse APIs) and news e-mails (sign-up box,
 * settings, right-away and daily mailings, one-click unsubscribe, bounce webhooks, admin pages).
 */
class MailingTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    /** Brevo first, then Mailjet; the other providers off. */
    private function providers(array $brevo = [], array $mailjet = []): void
    {
        config([
            'mail.default' => 'providers',
            'mail.from' => ['address' => 'noreply@genjutsu.test', 'name' => 'Genjutsu'],
            'mailing.providers.brevo' => $brevo + ['enabled' => true, 'order' => 1, 'key' => 'brevo-key', 'daily' => 0],
            'mailing.providers.mailjet' => $mailjet + ['enabled' => true, 'order' => 2, 'key' => 'mj-key', 'secret' => 'mj-secret', 'daily' => 0],
        ]);
        $this->only(['brevo', 'mailjet']);
    }

    /** Every provider but these off. */
    private function only(array $names): void
    {
        foreach (array_keys(Providers::NAMES) as $name) {
            if (!in_array($name, $names, true)) {
                config(["mailing.providers.$name.enabled" => false]);
            }
        }
        config(['mail.default' => 'providers', 'mail.from' => ['address' => 'noreply@genjutsu.test', 'name' => 'Genjutsu']]);
    }

    private static function mailjetOk(): \GuzzleHttp\Promise\PromiseInterface
    {
        return Http::response(['Messages' => [['Status' => 'success', 'To' => [['Email' => 'x@example.com', 'MessageID' => 77]]]]]);
    }

    private function accountMail(User $user): void
    {
        Mail::to($user->email)->send(AccountActionMail::twoFactorOff($user->username, 'https://genjutsu.test/settings'));
    }

    private function news(string $title, array $extra = []): NewsPost
    {
        $post = NewsPost::create(array_merge(['title' => $title, 'server' => 'all', 'summary' => "About $title", 'body' => 'Text', 'published_at' => now()->subMinute()], $extra));
        if (isset($extra['source_key'])) {
            $post->source_key = $extra['source_key'];
            $post->save();
        }

        return $post;
    }

    public function test_mail_goes_to_the_next_provider_and_a_failing_one_rests(): void
    {
        $this->providers();
        Http::fake(['api.brevo.com/*' => Http::response(['message' => 'Service unavailable'], 503), 'api.mailjet.com/*' => self::mailjetOk()]);
        $user = User::factory()->create();

        foreach (range(1, 3) as $i) {
            $this->accountMail($user);
        }
        Http::assertSentCount(6);   // Brevo tried three times, Mailjet sent each
        $this->assertSame(['mailjet'], Providers::chain());   // Brevo rests after three failures in a row
        $this->accountMail($user);
        Http::assertSentCount(7);
        $this->assertSame(4, (int) DB::table('mail_provider_days')->where('provider', 'mailjet')->value('sent'));
        $this->assertSame('resting', Providers::summary('brevo')['state']);

        Http::assertSent(fn (HttpRequest $r) => str_contains($r->url(), 'api.mailjet.com/v3.1/send')
            && $r['Messages'][0]['To'][0]['Email'] === $user->email && $r['Messages'][0]['Subject'] === 'Two-step sign-in was turned off'
            && $r->hasHeader('Authorization') && str_contains($r['Messages'][0]['HTMLPart'], $user->username));
        Http::assertSent(fn (HttpRequest $r) => str_contains($r->url(), 'api.brevo.com/v3/smtp/email') && $r->hasHeader('api-key', 'brevo-key')
            && $r['sender']['email'] === 'noreply@genjutsu.test' && !isset($r['headers']['Received']));

        Providers::wake('brevo');
        $this->assertSame(['brevo', 'mailjet'], Providers::chain());
    }

    public function test_daily_limits_keep_room_for_account_mail_and_refused_mail_is_not_held_against_a_provider(): void
    {
        $this->providers(['daily' => 3], ['enabled' => false]);
        config(['mailing.newsletter.reserve' => 2]);
        $answer = Http::response(['messageId' => '<1@brevo>'], 201);
        Http::fake(function () use (&$answer) {
            return $answer;
        });
        $user = User::factory()->create();

        $this->assertSame(1, Providers::room());   // 3 a day, 2 kept for account e-mails
        Providers::bulk(fn () => $this->accountMail($user));
        $this->assertSame([], Providers::chain(true));
        $this->assertSame(['brevo'], Providers::chain(false));
        $this->accountMail($user);
        $this->accountMail($user);
        $this->assertSame([], Providers::chain(false));   // the limit is used up
        try {
            $this->accountMail($user);
            $this->fail('no provider should send');
        } catch (\Symfony\Component\Mailer\Exception\TransportException $e) {
            $this->assertStringContainsString('daily limit', $e->getMessage());
        }

        // a refused e-mail (bad address) does not make the provider rest
        DB::table('mail_provider_days')->delete();
        $answer = Http::response(['code' => 'invalid_parameter', 'message' => 'email is not valid'], 400);
        foreach (range(1, 4) as $i) {
            try {
                $this->accountMail($user);
            } catch (MessageRejected $e) {
                $this->assertStringContainsString('email is not valid', $e->getMessage());
            }
        }
        $this->assertSame(['brevo'], Providers::chain());
        $this->assertSame(4, (int) DB::table('mail_provider_days')->where('provider', 'brevo')->value('failed'));
    }

    /** A news-like e-mail with the one-click unsubscribe headers. */
    private static function newsEmail(string $to): \Symfony\Component\Mime\Email
    {
        $email = (new \Symfony\Component\Mime\Email())->from(new \Symfony\Component\Mime\Address('noreply@genjutsu.test', 'Genjutsu'))
            ->to($to)->replyTo('support@genjutsu.test')->subject('News')->html('<p>News</p>')->text('News');
        $email->getHeaders()->addTextHeader('List-Unsubscribe', '<https://genjutsu.test/news-mail/off/1/abc>');
        $email->getHeaders()->addTextHeader('List-Unsubscribe-Post', 'List-Unsubscribe=One-Click');

        return $email;
    }

    public function test_resend_sends_through_its_api(): void
    {
        config(['mailing.providers.resend' => ['enabled' => true, 'order' => 1, 'key' => 're_key', 'daily' => 0]]);
        $this->only(['resend']);
        Http::fake([
            'api.resend.com/emails' => Http::response(['id' => 'email_abc123']),
            'api.resend.com/domains' => Http::response(['statusCode' => 401, 'name' => 'restricted_api_key', 'message' => 'This API key is restricted to only send emails.'], 401),
        ]);
        $user = User::factory()->create();

        $this->accountMail($user);
        Http::assertSent(fn (HttpRequest $r) => $r->url() === 'https://api.resend.com/emails' && $r->hasHeader('Authorization', 'Bearer re_key')
            && $r['from'] === 'Genjutsu <noreply@genjutsu.test>' && $r['to'] === [$user->email] && filled($r['html']) && !isset($r['category']));
        $this->assertSame(1, (int) DB::table('mail_provider_days')->where('provider', 'resend')->value('sent'));

        // the unsubscribe headers go along; a sending-only key still counts as working
        Providers::make('resend')->send(self::newsEmail('fan@example.com'));
        Http::assertSent(fn (HttpRequest $r) => $r->url() === 'https://api.resend.com/emails' && ($r['reply_to'] ?? null) === ['support@genjutsu.test']
            && (($r['headers'] ?? [])['List-Unsubscribe'] ?? null) === '<https://genjutsu.test/news-mail/off/1/abc>'
            && (($r['headers'] ?? [])['List-Unsubscribe-Post'] ?? null) === 'List-Unsubscribe=One-Click');
        $this->assertStringContainsString('may only send', Providers::make('resend')->check());
    }

    public function test_sendpulse_signs_in_once_sends_base64_html_and_only_account_e_mails(): void
    {
        $this->providers(['order' => 1], ['enabled' => false]);
        config(['mailing.providers.sendpulse' => ['enabled' => true, 'order' => 2, 'id' => 'sp-id', 'secret' => 'sp-secret', 'daily' => 400]]);
        $tokens = 0;
        $send = fn () => Http::response(['result' => true, 'id' => 'sp-1']);
        Http::fake([
            'api.sendpulse.com/oauth/access_token' => function () use (&$tokens) {
                $tokens++;

                return Http::response(['access_token' => "tok$tokens", 'token_type' => 'Bearer', 'expires_in' => 3600]);
            },
            'api.sendpulse.com/smtp/emails' => function () use (&$send) {
                return $send();
            },
            'api.brevo.com/*' => Http::response(['message' => 'Service unavailable'], 503),
        ]);
        $user = User::factory()->create();

        $this->accountMail($user);
        $this->accountMail($user);
        $this->assertSame(1, $tokens);   // one sign-in for both e-mails
        Http::assertSent(fn (HttpRequest $r) => $r->url() === 'https://api.sendpulse.com/smtp/emails' && $r->hasHeader('Authorization', 'Bearer tok1')
            && $r['email']['from'] === ['name' => 'Genjutsu', 'email' => 'noreply@genjutsu.test'] && $r['email']['to'] === [['email' => $user->email]]
            && str_contains((string) base64_decode($r['email']['html'], true), $user->username));

        // never in the news chain: its API cannot carry the unsubscribe headers
        Providers::wake('brevo');
        $this->assertSame(['brevo', 'sendpulse'], Providers::chain(false));
        $this->assertSame(['brevo'], Providers::chain(true));

        // an expired sign-in is renewed once
        config(['mailing.providers.brevo.enabled' => false]);
        Cache::put('mail:sendpulse:' . substr(hash('sha256', 'sp-id'), 0, 16), 'old', 60);
        $calls = 0;
        $send = function () use (&$calls) {
            return ++$calls === 1 ? Http::response(['message' => 'Unauthorized', 'error_code' => 401], 401) : Http::response(['result' => true, 'id' => 'sp-2']);
        };
        $this->accountMail($user);
        $this->assertSame([2, 2], [$calls, $tokens]);

        // a used-up hourly quota counts against the provider (the e-mail itself was fine)
        $send = fn () => Http::response(['message' => 'Sending quota or bandwidth exceeded', 'error_code' => 422], 422);
        try {
            $this->accountMail($user);
            $this->fail('no provider should send');
        } catch (\Symfony\Component\Mailer\Exception\TransportException $e) {
            $this->assertNotInstanceOf(MessageRejected::class, $e);
            $this->assertStringContainsString('quota', $e->getMessage());
        }
        $this->assertSame(1, (int) DB::table('mail_providers')->where('name', 'sendpulse')->value('fails'));
    }

    public function test_news_goes_out_right_away_or_once_a_day_to_players_who_want_it(): void
    {
        Mail::fake();
        $this->travelTo(now()->setTime(12, 0));
        config(['mailing.newsletter.hour' => 18]);
        $fan = User::factory()->create(['newsletter' => true]);
        User::factory()->create(['newsletter' => false]);
        User::factory()->create(['newsletter' => true, 'mail_bounced_at' => now()]);
        User::factory()->unverified()->create(['newsletter' => true]);

        $this->news('Big update', ['mail' => 'now']);
        $this->news('Quiet post', ['mail' => 'none']);
        $this->news('Old post', ['mail' => 'digest', 'published_at' => now()->subDays(5)]);
        Newsletter::run();
        Mail::assertSent(NewsletterMail::class, 1);
        Mail::assertSent(NewsletterMail::class, fn (NewsletterMail $m) => $m->hasTo($fan->email) && $m->subjectLine === 'Big update'
            && str_contains($m->unsubscribeUrl, '/news-mail/off/' . $fan->id . '/'));
        Newsletter::run();   // finishes the mailing; nothing is sent twice
        Mail::assertSent(NewsletterMail::class, 1);
        $this->assertSame('sent', NewsMailing::first()->status);

        $this->news('Dragon Hunt is back', ['source_key' => 'classic:event:dragon:2026-11-01']);
        $this->news('Patch notes');
        Newsletter::run();
        $this->assertSame(1, NewsMailing::count());   // the daily e-mail waits for 18:00

        $this->travelTo(now()->setTime(18, 5));
        Newsletter::run();
        Newsletter::run();
        $daily = NewsMailing::where('kind', 'digest')->sole();
        $this->assertSame('Patch notes (and 1 more)', $daily->subject);
        $this->assertSame(2, count($daily->post_ids));
        Mail::assertSent(NewsletterMail::class, 2);
        Mail::assertSent(NewsletterMail::class, fn (NewsletterMail $m) => count($m->posts) === 2 && $m->posts[1]['title'] === 'Dragon Hunt is back');
        Newsletter::run();
        $this->assertSame(1, NewsMailing::where('kind', 'digest')->count());   // one a day

        $mail = new NewsletterMail($daily, $daily->posts(), $fan);
        $html = $mail->render();
        $this->assertStringContainsString('Unsubscribe', $html);
        $this->assertStringContainsString($fan->username, $html);
        $headers = $mail->headers()->text;
        $this->assertSame('List-Unsubscribe=One-Click', $headers['List-Unsubscribe-Post']);
        $this->assertSame('<' . Newsletter::unsubscribeUrl($fan) . '>', $headers['List-Unsubscribe']);
    }

    public function test_a_mailing_waits_when_providers_fail_and_pauses_when_every_e_mail_is_refused(): void
    {
        $this->providers([], ['enabled' => false]);
        $users = User::factory()->count(6)->create(['newsletter' => true]);
        $post = $this->news('Season rewards', ['mail' => 'now']);

        $answer = Http::response(['message' => 'down'], 500);
        Http::fake(function () use (&$answer) {
            return $answer;
        });
        Newsletter::run();
        $mailing = NewsMailing::sole();
        $this->assertSame(0, $mailing->sent);
        $this->assertSame(0, $mailing->last_user_id);   // nobody skipped: tried again later
        $this->assertSame(1, $mailing->retries);

        Providers::wake('brevo');
        $answer = Http::response(['message' => 'sender is not valid'], 400);
        Newsletter::run();
        $mailing->refresh();
        $this->assertSame('paused', $mailing->status);
        $this->assertSame(5, $mailing->failed);
        $this->assertSame(1, AutomationDeadLetter::open()->where('module', 'newsletter')->count());

        $answer = Http::response(['messageId' => '<ok@brevo>'], 201);
        $mailing->update(['status' => 'sending']);
        Newsletter::run();
        $this->assertSame(1, $mailing->fresh()->sent);   // the sixth player
        Http::assertSent(fn (HttpRequest $r) => $r['to'][0]['email'] === $users[5]->email
            && $r['headers']['List-Unsubscribe-Post'] === 'List-Unsubscribe=One-Click' && str_starts_with($r['headers']['List-Unsubscribe'], '<http'));
        $this->assertNotNull($post->fresh()->mailed_at);
    }

    public function test_players_turn_news_e_mails_on_and_off_without_signing_in(): void
    {
        Mail::fake();
        $form = ['username' => 'naruto99', 'email' => 'naruto99@example.com', 'password' => 'Ramen1234', 'password_confirmation' => 'Ramen1234', 'terms' => '1'];
        $this->post('/register', $form + ['newsletter' => '1'])->assertSessionHasNoErrors();
        $this->post('/register', array_merge($form, ['username' => 'sasuke99', 'email' => 'sasuke99@example.com']))->assertSessionHasNoErrors();
        $this->assertTrue(User::where('username', 'naruto99')->value('newsletter'));
        $this->assertFalse(User::where('username', 'sasuke99')->value('newsletter'));

        $user = User::where('username', 'naruto99')->first();
        $link = Newsletter::unsubscribeUrl($user);
        $this->get($link)->assertOk()->assertSee('You will not get news e-mails');
        $this->assertFalse($user->fresh()->newsletter);
        $this->post(route('site.newsletter.on', ['user' => $user->id, 'token' => Newsletter::token($user)]))->assertOk()->assertSee('are on again');
        $this->assertTrue($user->fresh()->newsletter);

        // the mail app's one-click POST needs no session or CSRF token
        $this->post($link)->assertOk()->assertSee('Unsubscribed.');
        $this->assertFalse($user->fresh()->newsletter);
        $this->get(str_replace(Newsletter::token($user), str_repeat('a', 40), $link))->assertNotFound();

        $this->actingAs($user->fresh())->post('/settings/news-mail', ['newsletter' => '1'])->assertRedirect();
        $this->assertTrue($user->fresh()->newsletter);
        $this->actingAs($user->fresh())->get('/settings')->assertSee('News E-mails');
        $this->actingAs($user->fresh())->post('/settings/news-mail', [])->assertRedirect();
        $this->assertFalse($user->fresh()->newsletter);
    }

    public function test_provider_webhooks_stop_news_to_addresses_that_bounce_or_complain(): void
    {
        $bounce = User::factory()->create(['newsletter' => true]);
        $spam = User::factory()->create(['newsletter' => true]);
        $mj = User::factory()->create(['newsletter' => true]);

        $this->postJson(Providers::webhookUrl('brevo'), ['event' => 'hard_bounce', 'email' => strtoupper($bounce->email)])->assertOk()->assertJson(['stopped' => 1]);
        $this->postJson(Providers::webhookUrl('brevo'), ['event' => 'spam', 'email' => $spam->email])->assertOk();
        $this->postJson(Providers::webhookUrl('brevo'), ['event' => 'delivered', 'email' => $mj->email])->assertOk()->assertJson(['stopped' => 0]);
        $this->postJson(Providers::webhookUrl('mailjet'), [['event' => 'bounce', 'hard_bounce' => true, 'email' => $mj->email], ['event' => 'open', 'email' => $spam->email]])
            ->assertOk()->assertJson(['stopped' => 1]);
        $this->postJson('/mail/events/brevo/' . str_repeat('0', 32), ['event' => 'hard_bounce', 'email' => $spam->email])->assertNotFound();

        $this->assertNotNull($bounce->fresh()->mail_bounced_at);
        $this->assertFalse($bounce->fresh()->newsletter);
        $this->assertNull($spam->fresh()->mail_bounced_at);
        $this->assertFalse($spam->fresh()->newsletter);
        $this->assertNotNull($mj->fresh()->mail_bounced_at);

        // Resend (permanent bounces only)
        [$re, $reSoft, $reSpam] = User::factory()->count(3)->create(['newsletter' => true])->all();
        $this->postJson(Providers::webhookUrl('resend'), ['type' => 'email.bounced', 'data' => ['to' => [$re->email], 'bounce' => ['type' => 'Permanent', 'subType' => 'General']]])
            ->assertOk()->assertJson(['stopped' => 1]);
        $this->postJson(Providers::webhookUrl('resend'), ['type' => 'email.bounced', 'data' => ['to' => [$reSoft->email], 'bounce' => ['type' => 'Transient']]])
            ->assertOk()->assertJson(['stopped' => 0]);
        $this->postJson(Providers::webhookUrl('resend'), ['type' => 'email.complained', 'data' => ['to' => ['Fan <' . $reSpam->email . '>']]])->assertOk()->assertJson(['stopped' => 1]);
        $this->postJson('/mail/events/sendpulse/' . Providers::webhookToken('sendpulse'), ['event' => 'bounce', 'email' => $reSoft->email])->assertNotFound();

        $this->assertSame([true, false, false], [
            $re->fresh()->mail_bounced_at !== null, $reSoft->fresh()->mail_bounced_at !== null, $reSpam->fresh()->mail_bounced_at !== null,
        ]);
        $this->assertSame([true, false], [$reSoft->fresh()->newsletter, $reSpam->fresh()->newsletter]);
    }

    public function test_admin_mail_page_and_settings(): void
    {
        $this->providers();
        Http::fake(['api.brevo.com/v3/account' => Http::response(['email' => 'owner@example.com', 'plan' => [['type' => 'free', 'credits' => 300]]]),
            'api.brevo.com/*' => Http::response(['messageId' => '<t@brevo>'], 201), 'api.mailjet.com/*' => self::mailjetOk()]);
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        $this->news('Patch notes');

        Livewire::test(MailStatus::class)
            ->assertSee('Brevo')->assertSee('Mailjet')->assertSee(Providers::webhookUrl('mailjet'))
            ->call('checkProvider', 'brevo')->assertNotified('Brevo answered')
            ->call('testProvider', 'mailjet')->assertNotified('Test sent to ' . $admin->email)
            ->callAction('sendWaiting');
        $this->assertSame('manual', NewsMailing::sole()->kind);
        Http::assertSent(fn (HttpRequest $r) => str_contains($r->url(), 'mailjet') && $r['Messages'][0]['To'][0]['Email'] === $admin->email);

        Livewire::test(MailStatus::class)->call('setMailing', NewsMailing::sole()->id, 'paused');
        $this->assertSame('paused', NewsMailing::sole()->status);

        Livewire::test(SiteSettings::class)->assertSee('Mail providers')->assertDontSee('Mailtrap')->assertDontSee('SMTPfast')->assertSee('SendPulse')->assertSee('News e-mails');
        $this->get('/admin/system-status')->assertOk()->assertSee('providers can send');
    }
}
