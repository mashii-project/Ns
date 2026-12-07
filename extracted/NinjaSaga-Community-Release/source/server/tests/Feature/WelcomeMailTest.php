<?php

namespace Tests\Feature;

use App\Mail\AccountActionMail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/** The welcome e-mail (AccountActionMail::welcome): once, right after the first e-mail verification. */
class WelcomeMailTest extends TestCase
{
    use RefreshDatabase;

    private function welcomes()
    {
        return Mail::sent(AccountActionMail::class, fn (AccountActionMail $m) => str_starts_with($m->subjectLine, 'Welcome to Genjutsu'));
    }

    public function test_the_welcome_mail_is_sent_once_on_the_first_verification(): void
    {
        Mail::fake();
        config(['genjutsu.social.discord' => 'https://discord.gg/genjutsu']);
        $this->post('/register', [
            'username' => 'Kakashi_01', 'email' => 'kakashi@example.com', 'password' => 'Sharingan99', 'password_confirmation' => 'Sharingan99', 'terms' => '1',
        ])->assertRedirect(route('site.verify.notice'));
        $verify = null;
        Mail::assertSent(AccountActionMail::class, function (AccountActionMail $m) use (&$verify) {
            $verify = str_contains($m->url, '/verify-email/') ? $m->url : $verify;

            return true;
        });
        $this->assertNotNull($verify);
        $this->assertCount(0, $this->welcomes(), 'no welcome before the e-mail is verified');

        $this->get($verify)->assertRedirect(route('site.login'));
        $this->get($verify)->assertRedirect(route('site.login'));   // the link opened again
        $this->assertNotNull(User::where('username', 'Kakashi_01')->value('email_verified_at'));
        $this->assertCount(1, $this->welcomes());

        /** @var AccountActionMail $mail */
        $mail = $this->welcomes()->first();
        $this->assertTrue($mail->hasTo('kakashi@example.com'));
        $this->assertSame('Welcome to Genjutsu, Kakashi_01! Your account is ready.', $mail->intro);
        $this->assertSame([['Join Discord', 'https://discord.gg/genjutsu'], ['Play now', route('site.play')]], $mail->buttons);
        $this->assertSame([
            'Discord giveaways: 500 to 2,500 Tokens every 3 days, plus a weekly 7-day Ninja Emblem giveaway. Join our Discord and link your game account to enter.',
            'Make your ninja, then link your game account to Discord in your website Settings: a reward in your game mail right away, then a daily reward to claim while you stay linked.',
            'The free 7-day Ninja Emblem trial: take it when the game offers it, and your welcome gift of 2,500 Tokens comes with it.',
            'Invite friends with your link on the Friends page: when a friend reaches level 20, you both get 2,500 Tokens.',
        ], $mail->points);

        $html = $mail->render();
        foreach (['Welcome to Genjutsu, Kakashi_01!', 'Free ways to get Tokens and rewards:', 'Join Discord', 'Play now', 'https://discord.gg/genjutsu'] as $text) {
            $this->assertStringContainsString($text, $html);
        }
        $this->assertStringNotContainsString('Free Tokens', $html);
        $this->assertStringNotContainsString("If the button doesn't work", $html);
        foreach ($mail->points as $line) {
            $this->assertStringNotContainsString('—', $line);
            $this->assertStringNotContainsString('--', $line);
        }
    }

    public function test_the_texts_follow_the_settings_and_need_a_discord_link_for_its_button(): void
    {
        config(['genjutsu.social.discord' => '', 'genjutsu.giveaways.emblem.enabled' => false, 'genjutsu.giveaways.auto.prize_min' => 1000,
            'social.discord.link_reward' => '', 'genjutsu.emblem_trial.enabled' => false, 'genjutsu.referral.reward_tokens' => 0]);

        $mail = AccountActionMail::welcome('Neji', 'https://genjutsu.test/play', (string) config('genjutsu.social.discord'));
        $this->assertSame([['Play now', 'https://genjutsu.test/play']], $mail->buttons);
        $this->assertSame([
            'Discord giveaways: 1,000 to 2,500 Tokens every 3 days. Join our Discord and link your game account to enter.',
            'Make your ninja, then link your game account to Discord in your website Settings: a daily reward to claim while you stay linked.',
        ], $mail->points);

        // the other account mails keep their one button and the link to copy
        $verify = AccountActionMail::verifyEmail('Neji', 'https://genjutsu.test/verify-email/1/abc')->render();
        $this->assertStringContainsString('Hi <b style="color:#ffffff;">Neji</b>', $verify);
        $this->assertStringContainsString("If the button doesn't work", $verify);
    }
}
