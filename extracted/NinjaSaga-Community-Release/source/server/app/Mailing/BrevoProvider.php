<?php

namespace App\Mailing;

use Symfony\Component\Mailer\Exception\TransportException;
use Symfony\Component\Mime\Email;

/** Brevo transactional e-mail API (api.brevo.com/v3, header api-key). */
final class BrevoProvider implements Provider
{
    private const URL = 'https://api.brevo.com/v3';

    public function send(Email $email): ?string
    {
        Message::plain($email);
        $from = Message::sender($email);
        $replyTo = $email->getReplyTo()[0] ?? null;
        $payload = array_filter([
            'sender' => array_filter(['email' => $from->getAddress(), 'name' => $from->getName()], 'strlen'),
            'to' => Message::people($email->getTo(), 'email', 'name'),
            'cc' => Message::people($email->getCc(), 'email', 'name'),
            'bcc' => Message::people($email->getBcc(), 'email', 'name'),
            'replyTo' => $replyTo ? array_filter(['email' => $replyTo->getAddress(), 'name' => $replyTo->getName()], 'strlen') : null,
            'subject' => (string) $email->getSubject(),
            'htmlContent' => $email->getHtmlBody(),
            'textContent' => $email->getTextBody(),
            'headers' => Message::headers($email),
        ], fn ($v) => $v !== null && $v !== [] && $v !== '');

        $response = Message::http()->withHeaders(['api-key' => (string) config('mailing.providers.brevo.key')])->post(self::URL . '/smtp/email', $payload);
        Message::check($response, 'Brevo');

        return $response->json('messageId');
    }

    public function check(): string
    {
        $response = Message::http()->withHeaders(['api-key' => (string) config('mailing.providers.brevo.key')])->get(self::URL . '/account');
        if (!$response->successful()) {
            throw new TransportException('Brevo: HTTP ' . $response->status() . ' ' . $response->json('message', ''));
        }
        $plan = collect((array) $response->json('plan', []))->first();

        return 'The key works' . (is_array($plan) && isset($plan['type']) ? " (plan {$plan['type']}" . (isset($plan['credits']) ? ", {$plan['credits']} credits" : '') . ')' : '') . '.';
    }
}
