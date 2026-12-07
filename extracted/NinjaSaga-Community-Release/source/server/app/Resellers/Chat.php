<?php

namespace App\Resellers;

use App\Models\ResellerAudit;
use App\Models\ResellerMessage;
use App\Models\ResellerRequest;
use App\Models\User;

/**
 * A request's chat. Everything stays on the site: links to messengers, phone numbers and
 * "add me on..." are refused with a warning, and repeated tries ban the account
 * (resellers.offsite_strikes). Payment details have their own place (the reseller's payment info).
 */
final class Chat
{
    private const OFF_SITE = [
        '/(discord(app)?\s*\.\s*(gg|com|me)|discord|t\.me\/|telegram|whats\s*app|wa\.me|instagram|\binsta\b|snapchat|wechat|\bline\s*id|signal\s*app|facebook\.com|fb\.me|messenger|tiktok|skype|viber)/i',
        '/\b(dm|pm|text|call|whatsapp)\s*me\b/i',
        '/\b(add|contact|find|reach)\s+me\s+(on|at|via)\b/i',
        '/\d(?:[\s().\/-]*\d){8,}/',   // 9 or more digits in a row: phone numbers
    ];

    public static function offSite(string $body): bool
    {
        foreach (self::OFF_SITE as $pattern) {
            if (preg_match($pattern, $body)) {
                return true;
            }
        }

        return false;
    }

    /**
     * Posts a message as buyer, reseller or staff.
     *
     * @return string|null why it was not sent
     */
    public static function post(ResellerRequest $request, User $sender, string $role, string $body): ?string
    {
        $body = trim((string) preg_replace('/\s+/u', ' ', $body));
        if ($body === '') {
            return 'Write a message first.';
        }

        if ($role !== 'staff' && self::offSite($body)) {
            ResellerAudit::log('offsite_attempt', ['reseller_id' => $request->reseller_id, 'request_id' => $request->id], ['body' => mb_substr($body, 0, 300)]);
            $tries = ResellerAudit::where('event', 'offsite_attempt')->where('actor_id', $sender->id)->where('created_at', '>=', now()->subDays(30))->count();
            $limit = (int) config('resellers.offsite_strikes', 3);
            if ($limit > 0 && $tries >= $limit) {
                $sender->ban('Moved a reseller chat off the site.');
                Requests::system($request, 'An account was banned for trying to move this chat off the site.');

                return 'Your account was banned for moving the chat off the site.';
            }

            return 'Keep the chat on this site: links, phone numbers and other apps are not allowed (payment details go in the reseller\'s payment info). '
                . ($limit > 0 ? ($limit - $tries) . ' warning(s) left before a ban.' : '');
        }

        ResellerMessage::create(['request_id' => $request->id, 'sender_id' => $sender->id, 'role' => $role, 'body' => mb_substr($body, 0, 1000)]);
        $request->touch();

        return null;
    }
}
