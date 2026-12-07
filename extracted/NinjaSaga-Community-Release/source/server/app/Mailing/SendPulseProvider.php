<?php

namespace App\Mailing;

use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Cache;
use Symfony\Component\Mailer\Exception\TransportException;
use Symfony\Component\Mime\Email;

/**
 * SendPulse SMTP service API (api.sendpulse.com/smtp/emails). Signs in with the API ID and secret
 * (an access token for an hour, kept in the cache). Its API takes no headers of our own, so it cannot
 * carry the one-click unsubscribe of news e-mails: it only sends account e-mails (Providers::ACCOUNT_ONLY).
 */
final class SendPulseProvider implements Provider
{
    private const URL = 'https://api.sendpulse.com';

    public function send(Email $email): ?string
    {
        Message::plain($email);
        $from = Message::sender($email);
        $replyTo = $email->getReplyTo()[0] ?? null;
        $mail = array_filter([
            'html' => $email->getHtmlBody() !== null ? base64_encode((string) $email->getHtmlBody()) : null,   // SendPulse wants it in Base64
            'text' => $email->getTextBody(),
            'subject' => (string) $email->getSubject(),
            'from' => ['name' => $from->getName() !== '' ? $from->getName() : (string) config('mail.from.name', 'Genjutsu'), 'email' => $from->getAddress()],
            'to' => Message::people($email->getTo(), 'email', 'name'),
            'cc' => Message::people($email->getCc(), 'email', 'name'),
            'bcc' => Message::people($email->getBcc(), 'email', 'name'),
            'reply_to' => $replyTo ? array_filter(['email' => $replyTo->getAddress(), 'name' => $replyTo->getName()], 'strlen') : null,
        ], fn ($v) => $v !== null && $v !== [] && $v !== '');

        $response = $this->call('post', '/smtp/emails', ['email' => $mail]);
        self::fail($response);
        if ($response->json('result') !== true) {
            throw new TransportException('SendPulse: the e-mail was not accepted');
        }

        return $response->json('id');
    }

    public function check(): string
    {
        $response = $this->call('get', '/smtp/senders');
        self::fail($response);

        return 'The keys work (' . count((array) $response->json()) . ' sender address(es)).';
    }

    /** A request with the access token; an expired token is fetched again once. */
    private function call(string $method, string $path, array $data = []): Response
    {
        $response = Message::http()->withToken($this->token())->{$method}(self::URL . $path, $data);
        if ($response->status() === 401) {
            Cache::forget($this->cacheKey());
            $response = Message::http()->withToken($this->token())->{$method}(self::URL . $path, $data);
        }

        return $response;
    }

    private function token(): string
    {
        $cached = Cache::get($this->cacheKey());
        if (is_string($cached) && $cached !== '') {
            return $cached;
        }
        $response = Message::http()->post(self::URL . '/oauth/access_token', [
            'grant_type' => 'client_credentials',
            'client_id' => (string) config('mailing.providers.sendpulse.id'),
            'client_secret' => (string) config('mailing.providers.sendpulse.secret'),
        ]);
        $token = (string) $response->json('access_token', '');
        if (!$response->successful() || $token === '') {
            throw new TransportException('SendPulse: HTTP ' . $response->status() . ' ' . ($response->json('message') ?? $response->json('error_description') ?? 'the API ID or secret is wrong'));
        }
        Cache::put($this->cacheKey(), $token, now()->addSeconds(max(60, (int) $response->json('expires_in', 3600) - 120)));

        return $token;
    }

    private function cacheKey(): string
    {
        return 'mail:sendpulse:' . substr(hash('sha256', (string) config('mailing.providers.sendpulse.id')), 0, 16);
    }

    /** A used-up quota (50 an hour on the free plan) is the provider failing, not this e-mail. */
    private static function fail(Response $response): void
    {
        $why = (string) ($response->json('message') ?? '');
        if ($response->status() === 422 && preg_match('/quota|limit|bandwidth|exceeded/i', $why)) {
            throw new TransportException('SendPulse: HTTP 422 ' . $why);
        }
        Message::check($response, 'SendPulse');
    }
}
