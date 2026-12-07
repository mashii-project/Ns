<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Social\Discord;
use App\Social\DiscordLinks;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

/**
 * Linking a game account to Discord (Settings, "Discord"): sign in with Discord, which adds the
 * player to the server and mails the link reward; the daily reward; unlinking. /discord is the
 * address of the game's Discord button.
 */
class DiscordController extends Controller
{
    private const STATE = 'discord.state';

    /** The game's Discord button: linking when it is set up, else the server invite. */
    public function go(): RedirectResponse
    {
        if (Discord::linkReady()) {
            return redirect()->to(route('site.settings') . '#discord');
        }
        $invite = (string) config('genjutsu.social.discord');

        return $invite !== '' ? redirect()->away($invite) : redirect()->route('site.home');
    }

    public function link(Request $request): RedirectResponse
    {
        abort_unless(Discord::linkReady(), 404);
        $state = Str::random(40);
        $request->session()->put(self::STATE, $state);

        return redirect()->away(Discord::authorizeUrl($state));
    }

    public function callback(Request $request): RedirectResponse
    {
        abort_unless(Discord::linkReady(), 404);
        $state = (string) $request->session()->pull(self::STATE, '');
        if ($state === '' || !hash_equals($state, (string) $request->query('state', ''))) {
            return $this->back()->withErrors(['discord' => 'The Discord sign-in expired. Please try again.']);
        }
        if ($request->filled('error') || !$request->filled('code')) {
            return $this->back()->withErrors(['discord' => 'Discord was not linked.']);
        }

        try {
            $token = Discord::token((string) $request->query('code'));
            $me = Discord::me($token);
        } catch (\Throwable $e) {
            report($e);

            return $this->back()->withErrors(['discord' => 'Discord did not answer. Please try again in a moment.']);
        }

        $result = DiscordLinks::link($request->user(), $me, $token);
        if ($result === 'taken') {
            return $this->back()->withErrors(['discord' => 'This Discord account is linked to another Genjutsu account.']);
        }

        return $this->back()->with('ok_discord', 'Discord linked as ' . $me['name'] . '.' . match ($result) {
            'sent' => ' Your reward is in your game mail.',
            'no_ninja' => ' Make a ninja in the game to get the reward: link again after that.',
            default => '',
        });
    }

    public function daily(Request $request): RedirectResponse
    {
        $text = match (DiscordLinks::daily($request->user())) {
            'sent' => ['ok', 'Your daily reward is in your game mail.'],
            'already' => ['ok', 'You already got today\'s reward. Come back tomorrow!'],
            'not_member' => ['err', 'Join the Genjutsu Discord server first, then try again.'],
            'no_ninja' => ['err', 'Make a ninja in the game first.'],
            'not_linked' => ['err', 'Link your Discord account first.'],
            'none' => ['err', 'There is no daily reward right now.'],
            default => ['err', 'Discord did not answer. Please try again in a moment.'],
        };

        return $text[0] === 'ok' ? $this->back()->with('ok_discord', $text[1]) : $this->back()->withErrors(['discord' => $text[1]]);
    }

    public function unlink(Request $request): RedirectResponse
    {
        DiscordLinks::unlink($request->user());

        return $this->back()->with('ok_discord', 'Discord unlinked.');
    }

    private function back(): RedirectResponse
    {
        return redirect()->to(route('site.settings') . '#discord');
    }
}
