<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

/**
 * Branded account e-mail with one action button (verify e-mail, reset password). The welcome adds a
 * list under the intro and several buttons.
 */
class AccountActionMail extends Mailable
{
    use Queueable, SerializesModels;

    /**
     * @param  list<string>  $points  lines of a list under the intro, $pointsTitle above them
     * @param  list<array{0: string, 1: string}>  $buttons  [label, url] each, instead of the one button (no copy-the-link line)
     */
    public function __construct(
        public string $subjectLine,
        public string $username,
        public string $intro,
        public string $button,
        public string $url,
        public string $note,
        public array $points = [],
        public string $pointsTitle = '',
        public array $buttons = [],
        public bool $greeting = true,
    ) {
    }

    /**
     * The welcome after the first e-mail verification (AuthController::verify): the free ways to get
     * Tokens that are switched on now, then Join Discord (only with an invite link) and Play now.
     * $welcomeTokens: the account's welcome gift (FreeTokens::welcomeOffer, 0 = none).
     */
    public static function welcome(string $username, string $playUrl, string $discordUrl = '', int $welcomeTokens = 0): self
    {
        $n = fn (int $v) => number_format($v);
        $every = fn (int $days) => match ($days) { 1 => 'every day', 7 => 'every week', default => "every $days days" };
        $points = [];

        // App\Giveaways\TokenGiveaways: the automatic Token giveaway and the weekly Ninja Emblem one
        if (config('genjutsu.giveaways.enabled', true)) {
            $prizes = [];
            if (config('genjutsu.giveaways.auto.enabled', true)) {
                $low = max(1, (int) config('genjutsu.giveaways.auto.prize_min', 500));
                $high = max($low, (int) config('genjutsu.giveaways.auto.prize', 2500));
                $prizes[] = ($low === $high ? $n($high) : $n($low) . ' to ' . $n($high)) . ' Tokens '
                    . $every(max(1, min(14, (int) config('genjutsu.giveaways.auto.every_days', 3))));
            }
            if (config('genjutsu.giveaways.emblem.enabled', false)) {
                $days = max(1, min(90, (int) config('genjutsu.giveaways.emblem.days', 7)));
                $often = max(1, min(14, (int) config('genjutsu.giveaways.emblem.every_days', 7)));
                $prizes[] = $often === 7 ? "a weekly $days-day Ninja Emblem giveaway" : "a $days-day Ninja Emblem giveaway " . $every($often);
            }
            if ($prizes) {
                $points[] = 'Discord giveaways: ' . implode(', plus ', $prizes) . '. Join our Discord and link your game account to enter.';
            }
        }

        // App\Social\DiscordLinks: the link reward (once) and the daily reward, both by game mail
        $link = filled(config('social.discord.link_reward'));
        $daily = filled(config('social.discord.daily_reward'));
        if ($link || $daily) {
            $points[] = 'Make your ninja, then link your game account to Discord in your website Settings: '
                . ($link ? 'a reward in your game mail right away' : '') . ($link && $daily ? ', then ' : '')
                . ($daily ? 'a daily reward to claim while you stay linked' : '') . '.';
        }

        if (\App\Support\EmblemTrial::enabled()) {
            $points[] = 'The free ' . \App\Support\EmblemTrial::days() . '-day Ninja Emblem trial: take it when the game offers it'
                . ($welcomeTokens > 0 ? ', and your welcome gift of ' . $n($welcomeTokens) . ' Tokens comes with it.' : '.');
        } elseif ($welcomeTokens > 0) {
            $points[] = 'Your welcome gift of ' . $n($welcomeTokens) . ' Tokens, the first time you enter the game.';
        }

        if (($tokens = \App\Support\Referrals::rewardTokens()) > 0) {
            $points[] = 'Invite friends with your link on the Friends page: when a friend reaches level '
                . \App\Support\Referrals::requiredLevel() . ', you both get ' . $n($tokens) . ' Tokens.';
        }

        return new self(
            'Welcome to Genjutsu, ' . $username . '!',
            $username,
            'Welcome to Genjutsu, ' . $username . '! Your account is ready.',
            'Play now',
            $playUrl,
            '',
            points: $points,
            pointsTitle: $points ? 'Free ways to get Tokens and rewards:' : '',
            buttons: array_values(array_filter([$discordUrl !== '' ? ['Join Discord', $discordUrl] : null, ['Play now', $playUrl]])),
            greeting: false,
        );
    }

    public static function verifyEmail(string $username, string $url): self
    {
        return new self(
            'Verify your Genjutsu e-mail',
            $username,
            'Thanks for registering! Please verify your email address to activate your account.',
            'Verify Email Address',
            $url,
            'This link will expire in <b>24 hours</b>. If you did not create an account, you can safely ignore this email.',
        );
    }

    public static function resetPassword(string $username, string $url, int $minutes): self
    {
        return new self(
            'Reset your Genjutsu password',
            $username,
            'We received a request to reset the password of your Genjutsu account.',
            'Reset Password',
            $url,
            'This link will expire in <b>' . $minutes . ' minutes</b>. If you did not ask for a new password, ignore this email; your password stays the same.',
        );
    }

    public static function newSignIn(string $username, string $browser, string $ip, string $when, string $url): self
    {
        return new self(
            'New sign-in to your Genjutsu account',
            $username,
            "Your account was signed in from a browser it was not used on before: {$browser}, IP {$ip}, {$when}.",
            'Check My Account',
            $url,
            'If this was you, there is nothing to do. If it was not, change your password now and turn on two-step sign-in in your settings.',
        );
    }

    public static function passwordChanged(string $username, string $ip, string $url): self
    {
        return new self(
            'Your Genjutsu password was changed',
            $username,
            "The password of your account was just changed (IP {$ip}). You were signed out of the game everywhere.",
            'Reset My Password',
            $url,
            'If you did this, there is nothing to do. If you did not, reset your password right away and contact support.',
        );
    }

    public static function twoFactorOff(string $username, string $url): self
    {
        return new self(
            'Two-step sign-in was turned off',
            $username,
            'Two-step sign-in (authenticator) was turned off on your Genjutsu account. Signing in now needs only your password.',
            'Open My Settings',
            $url,
            'If you did not do this, change your password and turn two-step sign-in on again.',
        );
    }

    public static function inactiveWarning(string $username, string $date, string $url): self
    {
        return new self(
            'Your Genjutsu account will be removed',
            $username,
            "Your account has not been used for a long time. Accounts nobody uses are removed with their ninjas and items: yours on {$date}.",
            'Log In to Keep It',
            $url,
            'Signing in once on the website or in the game keeps your account.',
        );
    }

    public function envelope(): Envelope
    {
        return new Envelope(subject: $this->subjectLine);
    }

    public function content(): Content
    {
        return new Content(view: 'emails.action');
    }
}
