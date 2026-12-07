<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Mailing\Newsletter;
use Illuminate\Http\Response;
use Illuminate\View\View;

/**
 * The unsubscribe link of news e-mails (App\Mailing\Newsletter::unsubscribeUrl): works without
 * signing in. Opening it turns news e-mails off at once; mail apps do the same with a POST
 * (List-Unsubscribe-Post, no session or CSRF: bootstrap/app.php).
 */
class NewsletterController extends Controller
{
    public function off(int $user, string $token): View
    {
        $account = Newsletter::fromLink($user, $token) ?? abort(404);
        Newsletter::set($account, false);

        return view('site.newsletter', ['account' => $account, 'token' => $token, 'on' => false]);
    }

    /** One-click unsubscribe from the mail app (RFC 8058). */
    public function oneClick(int $user, string $token): Response
    {
        $account = Newsletter::fromLink($user, $token) ?? abort(404);
        Newsletter::set($account, false);

        return response('Unsubscribed.', 200, ['Content-Type' => 'text/plain; charset=utf-8']);
    }

    /** "Turn them back on" on the page of the link. */
    public function on(int $user, string $token): View
    {
        $account = Newsletter::fromLink($user, $token) ?? abort(404);
        if ($account->mail_bounced_at === null) {
            Newsletter::set($account, true);
        }

        return view('site.newsletter', ['account' => $account, 'token' => $token, 'on' => $account->mail_bounced_at === null]);
    }
}
