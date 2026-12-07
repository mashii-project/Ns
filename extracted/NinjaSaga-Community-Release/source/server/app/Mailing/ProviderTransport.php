<?php

namespace App\Mailing;

use Symfony\Component\Mailer\Exception\TransportException;
use Symfony\Component\Mailer\SentMessage;
use Symfony\Component\Mailer\Transport\AbstractTransport;
use Symfony\Component\Mime\MessageConverter;

/**
 * The mailer "providers" (mail.default once a provider is set up in Site Settings): tries the
 * providers of Providers::chain() in order until one sends. Fails with MessageRejected when every
 * provider refused this e-mail, with TransportException when they failed.
 */
final class ProviderTransport extends AbstractTransport
{
    protected function doSend(SentMessage $message): void
    {
        $email = MessageConverter::toEmail($message->getOriginalMessage());
        $chain = Providers::chain();
        if ($chain === []) {
            throw new TransportException(Providers::configured() === []
                ? 'No mail provider is set up (Site Settings, Email).'
                : 'Every mail provider is resting after errors or used its daily limit.');
        }

        $errors = [];
        $failed = false;
        foreach ($chain as $name) {
            try {
                $id = Providers::make($name)->send($email);
                Providers::sent($name);
                if (filled($id)) {
                    $message->setMessageId((string) $id);
                }

                return;
            } catch (MessageRejected $e) {
                Providers::rejected($name, $e->getMessage());
                $errors[] = $e->getMessage();
            } catch (\Throwable $e) {
                Providers::failed($name, $e->getMessage());
                $errors[] = $e->getMessage();
                $failed = true;
            }
        }

        $why = implode(' | ', $errors);
        throw $failed ? new TransportException('No mail provider could send: ' . $why) : new MessageRejected('Every mail provider refused this e-mail: ' . $why);
    }

    public function __toString(): string
    {
        return 'providers';
    }
}
