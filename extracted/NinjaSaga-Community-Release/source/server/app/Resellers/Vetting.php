<?php

namespace App\Resellers;

use App\Models\Character;
use App\Models\PaymentOrder;
use App\Models\Reseller;
use App\Models\User;
use App\Models\UserTrace;

/**
 * The automatic pre-check of a reseller application (0-100): account age, play, purchases,
 * a clean record and how many other accounts share the network. Low scores are turned down,
 * high ones approved, the rest wait for staff (config resellers.auto_*).
 */
final class Vetting
{
    /** @return array{score: int, notes: array<string, string>} */
    public static function score(User $user): array
    {
        $notes = [];
        $points = 0;

        $days = (int) $user->created_at?->diffInDays(now());
        $p = $days >= 180 ? 30 : ($days >= 60 ? 18 : ($days >= 14 ? 6 : 0));
        $points += $p;
        $notes['Account age'] = "$days days (+$p)";

        $level = (int) Character::where('user_id', $user->id)->max('level');
        $p = $level >= 60 ? 20 : ($level >= 30 ? 12 : ($level >= 10 ? 5 : 0));
        $points += $p;
        $notes['Highest ninja'] = "level $level (+$p)";

        $orders = PaymentOrder::where('user_id', $user->id)->where('status', PaymentOrder::STATUS_COMPLETED)->where('kind', 'store');
        $count = (clone $orders)->count();
        $spent = (int) (clone $orders)->sum('price_cents');
        $p = ($count >= 3 ? 20 : ($count >= 1 ? 12 : 0)) + ($spent >= 5000 ? 5 : 0);
        $points += $p;
        $notes['Purchases'] = "$count, " . number_format($spent / 100, 2) . " USD (+$p)";

        $p = $user->ban_reason === null && $user->banned_at === null ? 10 : 0;
        $points += $p;
        $notes['Record'] = ($p ? 'never banned' : 'banned before') . " (+$p)";

        $p = $user->email_verified_at !== null ? 5 : 0;
        $points += $p;
        $notes['E-mail'] = ($p ? 'verified' : 'not verified') . " (+$p)";

        $ips = UserTrace::where('user_id', $user->id)->pluck('ip')->push($user->registration_ip)->filter()->unique()->all();
        $others = $ips === [] ? 0 : UserTrace::whereIn('ip', $ips)->where('user_id', '!=', $user->id)->distinct()->count('user_id');
        $p = $others === 0 ? 10 : ($others <= 2 ? 5 : ($others >= 5 ? -10 : 0));
        $points += $p;
        $notes['Shared network'] = "$others other account(s) ($p)";

        $p = Reseller::where('user_id', $user->id)->where('status', Reseller::BANNED)->exists() ? -50 : 0;
        if ($p) {
            $points += $p;
            $notes['Banned as reseller'] = "($p)";
        }

        return ['score' => max(0, min(100, $points)), 'notes' => $notes];
    }

    /** What happens to a fresh application with this score. */
    public static function decision(int $score): string
    {
        return match (true) {
            $score < (int) config('resellers.auto_reject_below', 30) => Reseller::REJECTED,
            $score >= (int) config('resellers.auto_approve_from', 70) => Reseller::APPROVED,
            default => Reseller::PENDING,
        };
    }
}
