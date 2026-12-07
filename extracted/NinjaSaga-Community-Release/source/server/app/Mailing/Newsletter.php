<?php

namespace App\Mailing;

use App\Automation\Automation;
use App\Mail\NewsletterMail;
use App\Models\NewsMailing;
use App\Models\NewsPost;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;

/**
 * News e-mails to players who turned them on (sign-up box, Settings; off with one click):
 *  - a post set to "right away" gets its own e-mail as soon as it is published;
 *  - the other posts of the day (automatic ones too, unless turned off) go out together in one
 *    e-mail at mailing.newsletter.hour;
 *  - the job "newsletter" sends mailing.newsletter.batch e-mails a minute within the providers'
 *    daily limits, in user id order, so a run that stops never sends anyone the same e-mail twice;
 *  - addresses that bounce or report spam (provider webhooks, Cloudflare's answer) are taken off.
 */
final class Newsletter
{
    /** E-mails every provider refused in a row before a mailing is paused for staff to look at. */
    private const REFUSED_IN_A_ROW = 5;

    /** Who gets news e-mails: turned on, a verified address that did not bounce, not banned. */
    public static function subscribers(): Builder
    {
        return User::where('newsletter', true)->whereNotNull('email_verified_at')->whereNull('mail_bounced_at')->whereNull('banned_at');
    }

    public static function set(User $user, bool $on): void
    {
        if ((bool) $user->newsletter !== $on) {
            $user->forceFill(['newsletter' => $on, 'newsletter_at' => $on ? now() : null])->saveQuietly();
        }
    }

    /** The secret part of a player's unsubscribe link (a new e-mail address makes a new one). */
    public static function token(User $user): string
    {
        return substr(hash_hmac('sha256', 'newsletter|' . $user->id . '|' . mb_strtolower((string) $user->email), (string) config('app.key')), 0, 40);
    }

    public static function unsubscribeUrl(User $user): string
    {
        return route('site.newsletter.off', ['user' => $user->id, 'token' => self::token($user)]);
    }

    /** The user of an unsubscribe link, or null when the link is not right. */
    public static function fromLink(int $userId, string $token): ?User
    {
        $user = User::find($userId);

        return $user !== null && hash_equals(self::token($user), $token) ? $user : null;
    }

    /** An address bounced (bounced = true) or its owner reported spam or unsubscribed at the provider. */
    public static function stop(string $email, bool $bounced): int
    {
        $users = User::where('email', mb_strtolower(trim($email)))->get();
        foreach ($users as $user) {
            $user->forceFill(['newsletter' => false] + ($bounced ? ['mail_bounced_at' => now()] : []))->saveQuietly();
        }
        if ($users->isNotEmpty()) {
            Log::info('news e-mails stopped for an address', ['users' => $users->pluck('id')->all(), 'bounced' => $bounced]);
        }

        return $users->count();
    }

    /** The job: makes the mailings that are due, then sends the next batch. @return list<string> */
    public static function run(): array
    {
        if (!config('mailing.newsletter.enabled', true)) {
            return ['news e-mails are off'];
        }

        return array_merge(self::plan(), self::sendBatch());
    }

    /** Right-away posts get their own mailing; the others wait for the daily one. @return list<string> */
    public static function plan(): array
    {
        $done = [];
        foreach (NewsPost::published()->whereNull('mailed_at')->where('mail', 'now')->orderBy('published_at')->get() as $post) {
            $m = self::create('post', [$post]);
            $done[] = "mailing {$m->id} made for \"{$post->title}\"";
        }

        $today = now()->toDateString();
        if (now()->hour >= (int) config('mailing.newsletter.hour', 18) && !NewsMailing::where('kind', 'digest')->whereDate('day', $today)->exists()) {
            $posts = self::waiting()->get();
            if ($posts->isNotEmpty()) {
                $m = self::create('digest', $posts->all(), $today);
                $done[] = "daily mailing {$m->id} made with {$posts->count()} post(s)";
            }
        }

        return $done;
    }

    /** Posts waiting for the daily e-mail (published in the last 3 days). */
    public static function waiting(): Builder
    {
        return NewsPost::published()->whereNull('mailed_at')->where('mail', 'digest')
            ->where('published_at', '>=', now()->subDays(3))
            ->when(!config('mailing.newsletter.auto_posts', true), fn ($q) => $q->whereNull('source_key'))
            ->orderByDesc('is_pinned')->orderByDesc('published_at')->orderByDesc('id');
    }

    /**
     * A mailing of these posts to everyone who wants news e-mails; the posts count as mailed.
     * @param list<NewsPost> $posts
     */
    public static function create(string $kind, array $posts, ?string $day = null, ?int $by = null): NewsMailing
    {
        return DB::transaction(function () use ($kind, $posts, $day, $by) {
            $first = $posts[0];
            $more = count($posts) - 1;
            $mailing = NewsMailing::create([
                'kind' => $kind,
                'day' => $day,
                'subject' => mb_substr($first->title, 0, 150) . ($more > 0 ? " (and $more more)" : ''),
                'post_ids' => array_map(fn (NewsPost $p) => $p->id, $posts),
                'status' => 'sending',
                'recipients' => self::subscribers()->count(),
                'created_by' => $by,
            ]);
            NewsPost::whereIn('id', $mailing->post_ids)->update(['mailed_at' => now()]);

            return $mailing;
        });
    }

    /** Sends the next e-mails of the oldest mailing still going. @return list<string> */
    public static function sendBatch(): array
    {
        $mailing = NewsMailing::where('status', 'sending')->orderBy('id')->first();
        if ($mailing === null) {
            return [];
        }
        $posts = $mailing->posts();
        if ($posts->isEmpty()) {
            $mailing->update(['status' => 'cancelled', 'last_error' => 'Its posts were removed.', 'finished_at' => now()]);

            return ["mailing {$mailing->id} cancelled: its posts were removed"];
        }

        $limit = max(1, (int) config('mailing.newsletter.batch', 100));
        if (config('mail.default') === 'providers') {
            $room = Providers::room();
            if (Providers::chain(true) === [] || $room === 0) {
                return ["mailing {$mailing->id} waits: no provider can send news e-mails now"];
            }
            $limit = $room === null ? $limit : min($limit, $room);
        }

        $users = self::subscribers()->where('id', '>', $mailing->last_user_id)->orderBy('id')->limit($limit)->get();
        if ($users->isEmpty()) {
            $mailing->update(['status' => 'sent', 'finished_at' => now(), 'last_error' => null]);

            return ["mailing {$mailing->id} finished: {$mailing->sent} sent, {$mailing->failed} failed"];
        }

        $sent = 0;
        $refused = 0;
        foreach ($users as $user) {
            try {
                Providers::bulk(fn () => Mail::to($user->email)->send(new NewsletterMail($mailing, $posts, $user)));
                $mailing->forceFill(['sent' => $mailing->sent + 1, 'last_user_id' => $user->id, 'retries' => 0])->save();
                $sent++;
                $refused = 0;
            } catch (MessageRejected $e) {
                // this address was refused everywhere: skip it
                $mailing->forceFill(['failed' => $mailing->failed + 1, 'last_user_id' => $user->id, 'retries' => 0, 'last_error' => mb_substr($e->getMessage(), 0, 255)])->save();
                if (++$refused >= self::REFUSED_IN_A_ROW) {
                    $mailing->update(['status' => 'paused']);
                    Automation::deadLetter('newsletter', 'News e-mails paused: every provider refused ' . self::REFUSED_IN_A_ROW . ' e-mails in a row. Check the providers (Settings, Mail), then resume. ' . $e->getMessage(), 1);
                    break;
                }
            } catch (\Throwable $e) {
                // the providers failed: this player is tried again next minute
                $mailing->forceFill(['retries' => min(255, $mailing->retries + 1), 'last_error' => mb_substr($e->getMessage(), 0, 255)])->save();
                break;
            }
        }

        return ["mailing {$mailing->id}: $sent sent" . ($mailing->status === 'paused' ? ', paused' : '')];
    }
}
