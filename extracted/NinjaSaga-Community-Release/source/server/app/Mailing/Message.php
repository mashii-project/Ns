<?php

namespace App\Mailing;

use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;
use Symfony\Component\Mailer\Exception\TransportException;
use Symfony\Component\Mime\Address;
use Symfony\Component\Mime\Email;

/** What the API providers need from an e-mail, and how their answers are read. */
final class Message
{
    /** Headers the providers pass on as they are: one-click unsubscribe and X- headers. */
    private const PASS = ['list-unsubscribe', 'list-unsubscribe-post', 'list-id'];

    public static function sender(Email $email): Address
    {
        $from = $email->getFrom()[0] ?? null;
        if ($from === null) {
            throw new MessageRejected('The e-mail has no sender.');
        }

        return $from;
    }

    /** @param list<Address> $addresses @return list<array<string, string>> */
    public static function people(array $addresses, string $emailKey, string $nameKey): array
    {
        return array_map(fn (Address $a) => array_filter([$emailKey => $a->getAddress(), $nameKey => $a->getName()], 'strlen'), $addresses);
    }

    /** @return array<string, string> */
    public static function headers(Email $email): array
    {
        $out = [];
        foreach ($email->getHeaders()->all() as $header) {
            $name = $header->getName();
            if (in_array(strtolower($name), self::PASS, true) || preg_match('/^X-[A-Za-z0-9_-]+$/', $name)) {
                $out[$name] = $header->getBodyAsString();
            }
        }

        return $out;
    }

    /** Nothing but text and HTML goes through the APIs. */
    public static function plain(Email $email): void
    {
        if ($email->getAttachments() !== []) {
            throw new MessageRejected('E-mails with attachments go through SMTP only.');
        }
    }

    /** An HTTP client for a provider's API. */
    public static function http(): \Illuminate\Http\Client\PendingRequest
    {
        return Http::acceptJson()->asJson()->timeout(max(2, (int) config('mailing.timeout', 8)))->connectTimeout(4);
    }

    /**
     * A failed answer: 400, 413 and 422 refuse the message (MessageRejected); anything else
     * (401/403 keys, 404 wrong account, 429 limits, 5xx) is the provider failing.
     */
    public static function check(Response $response, string $who, ?string $reason = null): void
    {
        if ($response->successful()) {
            return;
        }
        $why = mb_substr($who . ': HTTP ' . $response->status() . ' ' . ($reason ?? self::reason($response)), 0, 250);
        if (in_array($response->status(), [400, 413, 422], true)) {
            throw new MessageRejected($why);
        }

        throw new TransportException($why);
    }

    private static function reason(Response $response): string
    {
        $json = (array) ($response->json() ?? []);
        $errors = $json['errors'] ?? null;
        $list = is_array($errors) && array_is_list($errors) && $errors !== [] && is_string($errors[0]) ? implode('; ', $errors) : null;   // a list of messages
        $text = $json['message'] ?? $json['ErrorMessage'] ?? $list ?? $json['errors'][0]['message'] ?? $json['Messages'][0]['Errors'][0]['ErrorMessage']
            ?? (is_string($json['error'] ?? null) ? $json['error'] : null) ?? $response->body();

        return trim(preg_replace('/\s+/', ' ', (string) $text));
    }
}
