<?php

namespace App\Mailing;

use Symfony\Component\Mailer\Transport\Smtp\SmtpTransport;
use Symfony\Component\Mime\Email;

/** Any SMTP relay, with the host and login of mail.mailers.smtp (Site Settings, Email). */
final class SmtpProvider implements Provider
{
    public function send(Email $email): ?string
    {
        $sent = $this->transport()->send($email);

        return $sent?->getMessageId();
    }

    public function check(): string
    {
        $transport = $this->transport();
        if ($transport instanceof SmtpTransport) {
            $transport->start();
            $transport->stop();
        }

        return 'The SMTP server answered.';
    }

    private function transport(): \Symfony\Component\Mailer\Transport\TransportInterface
    {
        return app('mail.manager')->createSymfonyTransport((array) config('mail.mailers.smtp'));
    }
}
