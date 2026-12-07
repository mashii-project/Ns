<?php

namespace App\Support;

use App\Mail\AccountActionMail;
use App\Models\SupportMessage;
use App\Models\SupportTicket;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;

/** Creating tickets and adding replies, shared by the website and the admin panel. */
class SupportDesk
{
    public static function open(User $user, string $category, string $subject, string $body): SupportTicket
    {
        return DB::transaction(function () use ($user, $category, $subject, $body) {
            $ticket = SupportTicket::create([
                'user_id' => $user->id,
                'category' => $category,
                'subject' => $subject,
                'status' => SupportTicket::STATUS_OPEN,
            ]);
            $ticket->forceFill(['last_reply_at' => now()])->save();
            SupportMessage::create(['support_ticket_id' => $ticket->id, 'user_id' => $user->id, 'is_staff' => false, 'body' => $body]);

            return $ticket;
        });
    }

    /** A reply from the player re-opens the ticket for staff. */
    public static function playerReply(SupportTicket $ticket, User $user, string $body): void
    {
        DB::transaction(function () use ($ticket, $user, $body) {
            SupportMessage::create(['support_ticket_id' => $ticket->id, 'user_id' => $user->id, 'is_staff' => false, 'body' => $body]);
            $ticket->forceFill(['status' => SupportTicket::STATUS_OPEN, 'last_reply_at' => now(), 'closed_at' => null])->save();
        });
    }

    /** A staff reply marks the ticket answered (or closes it) and e-mails the player. */
    public static function staffReply(SupportTicket $ticket, User $staff, string $body, bool $close = false): void
    {
        DB::transaction(function () use ($ticket, $staff, $body, $close) {
            SupportMessage::create(['support_ticket_id' => $ticket->id, 'user_id' => $staff->id, 'is_staff' => true, 'body' => $body]);
            $ticket->forceFill([
                'status' => $close ? SupportTicket::STATUS_CLOSED : SupportTicket::STATUS_ANSWERED,
                'last_reply_at' => now(),
                'closed_at' => $close ? now() : null,
                'assigned_to' => $ticket->assigned_to ?? $staff->id,
            ])->save();
        });

        $player = $ticket->user;
        if (!$player?->email) {
            return;
        }

        try {
            Mail::to($player->email)->send(new AccountActionMail(
                'Genjutsu Support: reply to your ticket #' . $ticket->id,
                $player->username,
                'Our team replied to your support ticket "' . $ticket->subject . '".',
                'Read the reply',
                route('site.support') . '#ticket-' . $ticket->id,
                'You can answer from the Support page in your player panel.',
            ));
        } catch (\Throwable $e) {
            Log::warning('Support reply mail failed: ' . $e->getMessage(), ['ticket' => $ticket->id]);
        }
    }

    public static function close(SupportTicket $ticket): void
    {
        $ticket->forceFill(['status' => SupportTicket::STATUS_CLOSED, 'closed_at' => now()])->save();
    }

    public static function reopen(SupportTicket $ticket): void
    {
        $ticket->forceFill(['status' => SupportTicket::STATUS_OPEN, 'closed_at' => null])->save();
    }
}
