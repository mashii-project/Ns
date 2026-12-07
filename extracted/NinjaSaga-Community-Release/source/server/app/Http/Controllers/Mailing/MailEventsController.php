<?php

namespace App\Http\Controllers\Mailing;

use App\Http\Controllers\Controller;
use App\Mailing\Newsletter;
use App\Mailing\Providers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Bounce and complaint reports from the providers' webhooks (Brevo, Mailjet, Resend: each gets
 * the address shown on the admin Mail page; the secret part of it is
 * Providers::webhookToken). A hard bounce takes the address off news e-mails and marks it; a spam
 * report or unsubscribe at the provider only turns news e-mails off. Soft bounces change nothing.
 */
class MailEventsController extends Controller
{
    public function __invoke(Request $request, string $provider, string $token): JsonResponse
    {
        abort_unless(in_array($provider, Providers::WEBHOOKS, true) && hash_equals(Providers::webhookToken($provider), $token), 404);

        $body = (array) $request->json()->all();
        $events = array_is_list($body) ? $body : [$body];
        $stopped = 0;
        foreach ($events as $event) {
            if (!is_array($event)) {
                continue;
            }
            $found = match ($provider) {
                'brevo' => [self::brevo($event)],
                'mailjet' => [self::mailjet($event)],
                default => self::resend($event),
            };
            foreach ($found as [$email, $what]) {
                if ($what !== null && filter_var($email, FILTER_VALIDATE_EMAIL)) {
                    $stopped += Newsletter::stop($email, $what === 'bounce');
                }
            }
        }

        return response()->json(['ok' => true, 'stopped' => $stopped]);
    }

    /** @return array{0: string, 1: ?string} the address and bounce / stop / null */
    private static function brevo(array $e): array
    {
        $what = match (strtolower((string) ($e['event'] ?? ''))) {
            'hard_bounce', 'invalid_email', 'blocked' => 'bounce',
            'spam', 'unsubscribed' => 'stop',
            default => null,
        };

        return [(string) ($e['email'] ?? ''), $what];
    }

    /** @return array{0: string, 1: ?string} */
    private static function mailjet(array $e): array
    {
        $event = strtolower((string) ($e['event'] ?? ''));
        $what = match (true) {
            $event === 'bounce' && filter_var($e['hard_bounce'] ?? false, FILTER_VALIDATE_BOOLEAN) => 'bounce',
            $event === 'blocked' && ($e['error_related_to'] ?? '') === 'recipient' => 'bounce',
            in_array($event, ['spam', 'unsub'], true) => 'stop',
            default => null,
        };

        return [(string) ($e['email'] ?? ''), $what];
    }

    /**
     * Resend: {"type": "email.bounced" | "email.complained" | "email.unsubscribed", "data": {"to", bounce}}.
     * Only a permanent bounce marks the address.
     * @return list<array{0: string, 1: ?string}>
     */
    private static function resend(array $e): array
    {
        $data = (array) ($e['data'] ?? []);
        $bounceType = strtolower((string) ($data['bounce']['type'] ?? $data['bounce_type'] ?? ''));
        $what = match (strtolower((string) ($e['type'] ?? ''))) {
            'email.bounced' => $bounceType === 'permanent' ? 'bounce' : null,
            'email.complained', 'email.unsubscribed' => 'stop',
            default => null,
        };
        $to = $data['to'] ?? [];

        return array_map(fn ($address) => [is_string($address) ? self::bare($address) : '', $what], is_array($to) ? array_values($to) : [$to]);
    }

    /** "Name <a@b.c>" -> "a@b.c" */
    private static function bare(string $address): string
    {
        return preg_match('/<([^>]+)>/', $address, $m) ? trim($m[1]) : trim($address);
    }
}
