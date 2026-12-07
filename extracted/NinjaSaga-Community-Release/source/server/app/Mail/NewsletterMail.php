<?php

namespace App\Mail;

use App\Mailing\Newsletter;
use App\Models\NewsMailing;
use App\Models\NewsPost;
use App\Models\User;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Mail\Mailables\Headers;
use Illuminate\Support\Collection;

/**
 * A news e-mail (App\Mailing\Newsletter): the posts with their covers, and a one-click unsubscribe
 * link in the e-mail and in its List-Unsubscribe headers (RFC 8058).
 */
class NewsletterMail extends Mailable
{
    public string $subjectLine;

    public string $username;

    /** @var list<array{title: string, url: string, image: string, excerpt: string}> */
    public array $posts;

    public int $more;

    public string $unsubscribeUrl;

    public string $settingsUrl;

    public string $newsUrl;

    /** @param Collection<int, NewsPost> $posts */
    public function __construct(NewsMailing $mailing, Collection $posts, User $user)
    {
        $max = max(1, (int) config('mailing.newsletter.max_posts', 6));
        $this->subjectLine = $mailing->subject;
        $this->username = (string) $user->username;
        $this->posts = $posts->take($max)->map(fn (NewsPost $p) => [
            'title' => $p->title,
            'url' => route('site.news.show', $p->slug),
            'image' => $p->imageUrl(),
            'excerpt' => $p->excerpt(220),
        ])->values()->all();
        $this->more = max(0, $posts->count() - $max);
        $this->unsubscribeUrl = Newsletter::unsubscribeUrl($user);
        $this->settingsUrl = route('site.settings') . '#news-mail';
        $this->newsUrl = route('site.news');
    }

    public function envelope(): Envelope
    {
        return new Envelope(subject: $this->subjectLine);
    }

    public function headers(): Headers
    {
        return new Headers(text: [
            'List-Unsubscribe' => '<' . $this->unsubscribeUrl . '>',
            'List-Unsubscribe-Post' => 'List-Unsubscribe=One-Click',
        ]);
    }

    public function content(): Content
    {
        return new Content(view: 'emails.newsletter', text: 'emails.newsletter-text');
    }
}
