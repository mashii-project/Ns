<?php

namespace App\Mailing;

use Symfony\Component\Mailer\Exception\TransportException;
use Symfony\Component\Mime\Address;
use Symfony\Component\Mime\Email;

/**
 * Resend's e-mail API (api.resend.com/emails, API key as Bearer).
 */
final class ResendProvider implements Provider
{
    private const URLS = ['resend' => 'https://api.resend.com'];

    private const LABELS = ['resend' => 'Resend'];

    public function __construct(private readonly string $name = 'resend')
    {
    }

    public function send(Email $email): ?string
    {
        Message::plain($email);
        $payload = array_filter([
            'from' => self::address(Message::sender($email)),
            'to' => self::addresses($email->getTo()),
            'cc' => self::addresses($email->getCc()),
            'bcc' => self::addresses($email->getBcc()),
            'reply_to' => self::addresses($email->getReplyTo()),
            'subject' => (string) $email->getSubject(),
            'html' => $email->getHtmlBody(),
            'text' => $email->getTextBody(),
            'headers' => Message::headers($email),
        ],
            fn ($v) => $v !== null && $v !== [] && $v !== '');

        $response = $this->client()->post($this->url('/emails'), $payload);
        Message::check($response, $this->label());

        return $response->json('id');
    }

    public function check(): string
    {
        $response = $this->client()->get($this->url('/domains'));
        if ($response->successful()) {
            return 'The key works (' . count((array) $response->json('data', [])) . ' domain(s)).';
        }
        if ($response->status() === 401 && $response->json('name') === 'restricted_api_key') {
            return 'The key works (it may only send, so the domains cannot be listed).';
        }

        throw new TransportException($this->label() . ': HTTP ' . $response->status() . ' ' . ($response->json('message') ?? $response->json('error') ?? ''));
    }

    private function client(): \Illuminate\Http\Client\PendingRequest
    {
        return Message::http()->withToken((string) config("mailing.providers.{$this->name}.key"));
    }

    private function url(string $path): string
    {
        return (self::URLS[$this->name] ?? self::URLS['resend']) . $path;
    }

    private function label(): string
    {
        return self::LABELS[$this->name] ?? 'Resend';
    }

    /** "Name <address>", the form both APIs take. */
    private static function address(Address $a): string
    {
        $name = trim(str_replace(['"', '<', '>', "\r", "\n"], '', $a->getName()));

        return $name !== '' ? "$name <{$a->getAddress()}>" : $a->getAddress();
    }

    /** @param list<Address> $list @return list<string> */
    private static function addresses(array $list): array
    {
        return array_map(fn (Address $a) => $a->getAddress(), $list);
    }
}
