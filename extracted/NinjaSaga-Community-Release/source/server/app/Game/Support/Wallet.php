<?php

namespace App\Game\Support;

use App\Game\Amf\GameError;
use App\Models\Character;
use App\Support\FreeTokens;
use Illuminate\Support\Facades\DB;

/**
 * Gold (per character, game database) and tokens (per account, website database).
 * Every debit is one conditional UPDATE, so a balance never goes negative and two
 * parallel requests cannot spend the same money twice. Token changes are written
 * to the website token ledger.
 *
 * Free Tokens (App\Support\FreeTokens) are a promo balance: they pay only in the game's own shops,
 * for things the buyer's own ninja keeps or uses (FREE_OK), and are taken before tokens there, in the
 * same transaction. Everything else takes tokens only. tokens() is both together: the figure the
 * game client works with. paid() is the tokens alone.
 */
final class Wallet
{
    /**
     * Never Free Tokens, whatever FREE_OK says: here value leaves the account (the Market Bank makes
     * tradable Market Coin, donations fill a clan's or crew's purse) or becomes gold or crystals that
     * can be passed on.
     */
    public const PAID_ONLY = ['market.bank', 'clan.donate', 'crew.donate', 'token_to_gold', 'convert_crystal'];

    /**
     * What Free Tokens can pay (patterns, * = anything): goods and services of the game's shops for
     * the buyer's own ninja. A reason that is not listed takes tokens only, so a new feature stays
     * closed until someone decides it is safe. Left out on purpose:
     *  - games of chance that can pay tokens back (scratch cards, the gachas, the soccer guess, the
     *    Divine Tree): Free Tokens would come out as tokens that never end and can go to the Bank;
     *  - everything of clans and crews: the crew war's spending feeds the token pool its top crews
     *    share, and a clan or crew is other accounts' gain;
     *  - the PAID_ONLY reasons above.
     * Gear that could be sold in the Market is marked when Free Tokens paid for it (boughtFree()).
     */
    public const FREE_OK = [
        // shops and bag
        'shop.*', 'inventory.*', 'blacksmith.*', 'contest.*', 'exotic.*', 'deals.*', 'merchant.*',
        'package.*', 'chunin.package', '*.package', 'market.refresh', 'market.skill*',
        // jutsu, talents, training
        'academy.*', 'talent.*', 'senjutsu.ss', '*.jutsu', 'reset.skill.all', 'gear.reset_ap', 'class.change.*',
        // looks and names
        'style.*', 'rename.*',
        // pets and hired ninjas
        'petshop.*', 'pet.evolve.*', 'pet.skill', 'tailpet.*', 'pet_villa.*', 'pet_combination.boost',
        'npc.hire.*', 'recruit.friend',
        // energy, tickets and help in the ninja's own battles
        'battle.revive', 'battle.seal_reel', 'pve.energy', 'pvp.ticket', 'eudemon.refill.*', 'slevel.ramen',
        '*.refill', 'dragon.easy', 'dragon.buy.*', 'event.*', 'fathersday2015.*',
    ];

    /** Characters whose purchase in this request was paid with Free Tokens (in part or whole). */
    private static array $freePaid = [];

    /** True when Free Tokens cannot pay for this. */
    public static function paidOnly(string $reason): bool
    {
        return in_array($reason, self::PAID_ONLY, true) || !\Illuminate\Support\Str::is(self::FREE_OK, $reason);
    }

    /**
     * Did Free Tokens pay for something of this character in this request? What it then receives is
     * a Free Token purchase: Inventory marks gear the Market trades, so it can never be sold there.
     */
    public static function boughtFree(int $characterId): bool
    {
        return isset(self::$freePaid[$characterId]);
    }

    /** A new request starts (the AMF gateway; tests). */
    public static function forgetRequest(): void
    {
        self::$freePaid = [];
    }

    /** Take gold and/or tokens; throws GameError (and changes nothing) when either is short. */
    public static function spend(Character $c, int $gold, int $tokens, string $reason): void
    {
        $gold = max(0, $gold);
        $tokens = max(0, $tokens);
        $userId = (int) $c->user_id;
        $takes = [];
        $paid = 0;
        if ($tokens > 0) {
            // Free Tokens first, the rest from tokens; a short balance rolls both back
            [$takes, $paid] = DB::transaction(function () use ($userId, $tokens, $reason) {
                $takes = self::paidOnly($reason) ? [] : FreeTokens::take($userId, $tokens, $reason);
                $paid = $tokens - array_sum($takes);
                if ($paid > 0) {
                    $ok = DB::table('users')->where('id', $userId)->where('tokens', '>=', $paid)->decrement('tokens', $paid);
                    if ($ok !== 1) {
                        throw new GameError(self::paidOnly($reason) && FreeTokens::balance($userId) > 0
                            ? 'Not enough tokens. Free Tokens cannot be used for this.' : 'Not enough tokens.');
                    }
                    self::ledger($userId, -$paid, $reason);
                }

                return [$takes, $paid];
            });
        }
        if ($takes) {
            self::$freePaid[(int) $c->id] = true;
        }
        if ($gold > 0) {
            $ok = GameDb::table('characters')->where('id', $c->id)->where('gold', '>=', $gold)->decrement('gold', $gold);
            if ($ok !== 1) {
                if ($paid > 0) { // give the tokens back
                    DB::table('users')->where('id', $userId)->increment('tokens', $paid);
                    self::ledger($userId, $paid, $reason . ' refund');
                }
                FreeTokens::giveBack($userId, $takes, $reason);
                throw new GameError('Not enough gold.');
            }
        }
        if ($gold > 0 || $tokens > 0) {
            Ledger::record($c, $reason, -$gold, -$tokens, $takes ? ['free_tokens-' . array_sum($takes)] : []);
        }
        $c->refresh();
    }

    public static function addGold(Character $c, int $gold, string $reason): void
    {
        if ($gold <= 0) {
            return;
        }
        GameDb::table('characters')->where('id', $c->id)->increment('gold', $gold);
        Ledger::record($c, $reason, $gold, 0);
        $c->refresh();
    }

    /** $note: what the ledger's note keeps instead of the reason (the reason column holds 30 characters). */
    public static function addTokens(int $userId, int $tokens, string $reason, ?string $note = null): void
    {
        if ($tokens <= 0) {
            return;
        }
        DB::table('users')->where('id', $userId)->increment('tokens', $tokens);
        self::ledger($userId, $tokens, $reason, $note);
    }

    /** What the account can spend on a purchase: tokens and Free Tokens together (the client's token figure). */
    public static function tokens(int $userId): int
    {
        return self::paid($userId) + (FreeTokens::enabled() ? FreeTokens::balance($userId) : 0);
    }

    /** The tokens alone (bought or earned; they never end). */
    public static function paid(int $userId): int
    {
        return (int) DB::table('users')->where('id', $userId)->value('tokens');
    }

    private static function ledger(int $userId, int $delta, string $reason, ?string $note = null): void
    {
        DB::table('token_ledger')->insert([
            'user_id' => $userId,
            'delta' => $delta,
            'balance_after' => self::paid($userId),
            'reason' => mb_substr('game:' . $reason, 0, 30),
            'note' => mb_substr($note ?? $reason, 0, 255),
            'created_at' => now(),
        ]);
    }
}
