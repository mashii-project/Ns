<?php

namespace App\Mailing;

use Symfony\Component\Mailer\Exception\TransportException;
use Symfony\Component\Mime\Email;

/** Mailjet Send API v3.1 (api.mailjet.com, API key and secret key as basic auth). */
final class MailjetProvider implements Provider
{
    private const URL = 'https://api.mailjet.com';

    public function send(Email $email): ?string
    {
        Message::plain($email);
        $from = Message::sender($email);
        $replyTo = $email->getReplyTo()[0] ?? null;
        $message = array_filter([
            'From' => array_filter(['Email' => $from->getAddress(), 'Name' => $from->getName()], 'strlen'),
            'To' => Message::people($email->getTo(), 'Email', 'Name'),
            'Cc' => Message::people($email->getCc(), 'Email', 'Name'),
            'Bcc' => Message::people($email->getBcc(), 'Email', 'Name'),
            'ReplyTo' => $replyTo ? array_filter(['Email' => $replyTo->getAddress(), 'Name' => $replyTo->getName()], 'strlen') : null,
            'Subject' => (string) $email->getSubject(),
            'TextPart' => $email->getTextBody(),
            'HTMLPart' => $email->getHtmlBody(),
            'Headers' => Message::headers($email),
        ], fn ($v) => $v !== null && $v !== [] && $v !== '');

        $response = $this->client()->post(self::URL . '/v3.1/send', ['Messages' => [$message]]);
        $result = (array) $response->json('Messages.0', []);
        Message::check($response, 'Mailjet');
        if (($result['Status'] ?? '') !== 'success') {
            throw new MessageRejected('Mailjet: ' . ($result['Errors'][0]['ErrorMessage'] ?? 'the e-mail was not accepted'));
        }

        return isset($result['To'][0]['MessageID']) ? (string) $result['To'][0]['MessageID'] : null;
    }

    public function check(): string
    {
        $response = $this->client()->get(self::URL . '/v3/REST/user');
        if (!$response->successful()) {
            throw new TransportException('Mailjet: HTTP ' . $response->status() . ' ' . $response->json('ErrorMessage', ''));
        }

        return 'The keys work.';
    }

    private function client(): \Illuminate\Http\Client\PendingRequest
    {
        return Message::http()->withBasicAuth((string) config('mailing.providers.mailjet.key'), (string) config('mailing.providers.mailjet.secret'));
    }
}
