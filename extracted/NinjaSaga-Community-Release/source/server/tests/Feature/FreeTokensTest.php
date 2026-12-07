<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Services\MailService;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Models\CharacterMail;
use App\Models\User;
use App\Support\FreeTokens;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Free Tokens: grants that end, spent before tokens and from the grant that ends first, never where
 * value leaves the account, and a welcome gift once per account and device.
 */
class FreeTokensTest extends TestCase
{
    use RefreshDatabase;

    private function player(int $tokens = 0, array $extra = []): array
    {
        $user = User::factory()->create(['account_type' => User::TYPE_FREE]);
        $user->forceFill(['tokens' => $tokens] + $extra)->save();
        $c = $this->character($user, 'Free' . random_int(1000, 9999), ['level' => 20, 'gold' => 1000]);

        return [$user, $c];
    }

    public function test_free_tokens_are_spent_first_and_from_the_grant_that_ends_first(): void
    {
        [$user, $c] = $this->player(1000);
        $late = FreeTokens::grant($user->id, 300, now()->addDays(7), 'admin');
        $soon = FreeTokens::grant($user->id, 200, now()->addDay(), 'admin');
        $this->assertSame(1500, Wallet::tokens($user->id));
        $this->assertSame(1000, Wallet::paid($user->id));

        Wallet::spend($c, 0, 250, 'shop.wpn1');
        $this->assertSame(0, (int) DB::table('free_token_grants')->where('id', $soon)->value('remaining'));
        $this->assertSame(250, (int) DB::table('free_token_grants')->where('id', $late)->value('remaining'));
        $this->assertSame(1000, Wallet::paid($user->id));

        Wallet::spend($c, 0, 400, 'shop.wpn1');   // 250 free + 150 tokens
        $this->assertSame(0, FreeTokens::balance($user->id));
        $this->assertSame(850, Wallet::paid($user->id));
        // the token ledger (spending rewards count it) holds the tokens only
        $this->assertSame(-150, (int) DB::table('token_ledger')->where('user_id', $user->id)->sum('delta'));
        $this->assertSame(0, (int) DB::table('free_token_ledger')->where('user_id', $user->id)->sum('delta'));
    }

    public function test_a_short_balance_takes_nothing(): void
    {
        [$user, $c] = $this->player(100);
        FreeTokens::grant($user->id, 300, now()->addDays(7), 'admin');
        try {
            Wallet::spend($c, 0, 500, 'shop.wpn1');
            $this->fail('spent more than there is');
        } catch (GameError $e) {
            $this->assertSame('Not enough tokens.', $e->getMessage());
        }
        $this->assertSame(300, FreeTokens::balance($user->id));
        $this->assertSame(100, Wallet::paid($user->id));

        // not enough gold: the Free Tokens and the tokens come back to where they were
        try {
            Wallet::spend($c, 5000, 350, 'shop.wpn1');
            $this->fail('spent gold that is not there');
        } catch (GameError $e) {
            $this->assertSame('Not enough gold.', $e->getMessage());
        }
        $this->assertSame(300, FreeTokens::balance($user->id));
        $this->assertSame(100, Wallet::paid($user->id));
    }

    public function test_free_tokens_never_pay_where_value_leaves_the_account(): void
    {
        [$user, $c] = $this->player(50);
        FreeTokens::grant($user->id, 2500, now()->addDays(7), 'admin');
        foreach (Wallet::PAID_ONLY as $reason) {
            try {
                Wallet::spend($c, 0, 100, $reason);
                $this->fail($reason . ' took Free Tokens');
            } catch (GameError $e) {
                $this->assertStringContainsString('Free Tokens cannot be used', $e->getMessage());
            }
        }
        Wallet::spend($c, 0, 50, 'market.bank');   // the tokens themselves still can
        $this->assertSame(2500, FreeTokens::balance($user->id));
        $this->assertSame(0, Wallet::paid($user->id));
    }

    public function test_free_tokens_pay_only_in_the_games_shops(): void
    {
        [$user, $c] = $this->player(0);
        FreeTokens::grant($user->id, 5000, now()->addDays(7), 'admin');
        // goods and services for the buyer's own ninja
        foreach (['shop.wpn12', 'academy.skill101', 'petshop.pet5', 'style.hair.4', 'package.x.1', 'gj.ev_easter.package',
            'gj.ev_easter.jutsu', 'market.skill300', 'market.refresh', 'rename.character', 'pvp.ticket', 'event.kage9th.energy'] as $reason) {
            $this->assertFalse(Wallet::paidOnly($reason), $reason);
            Wallet::spend($c, 0, 10, $reason);
        }
        $this->assertSame(5000 - 120, FreeTokens::balance($user->id));
        // games of chance that can pay tokens back, clans and crews (the crew war feeds a token pool), and
        // anything nobody listed: tokens only
        foreach (['scratch', 'scratch.low', 'gacha.spin1', 'gacha_dragon.draw1', 'soccer.guess', 'divine.water', 'clan.create',
            'clan.stamina', 'crew.stamina', 'crew.minigame', 'crew.recover', 'some.new.feature'] as $reason) {
            $this->assertTrue(Wallet::paidOnly($reason), $reason);
            try {
                Wallet::spend($c, 0, 10, $reason);
                $this->fail($reason . ' took Free Tokens');
            } catch (GameError $e) {
                $this->assertStringContainsString('Free Tokens cannot be used', $e->getMessage());
            }
        }
        $this->assertSame(5000 - 120, FreeTokens::balance($user->id));
    }

    public function test_gear_bought_with_free_tokens_cannot_be_sold_in_the_market(): void
    {
        [$user, $c] = $this->player(1000);
        $c->forceFill(['level' => 30])->save();
        $sell = fn (string $arg) => GameDb::transaction(fn () => Panels::get('trade', $c->fresh(), $user->fresh())->act('sell', $arg));

        // bought with tokens: free to sell
        Wallet::forgetRequest();
        Wallet::spend($c, 0, 100, 'blacksmith.wpn921');
        $c->inventory()->add('weapon', 921);
        $this->assertSame(0, (int) GameDb::table('character_items')->where(['character_id' => $c->id, 'item_id' => 921])->value('bound'));

        // a second one paid (in part) with Free Tokens in a later request: that one stays with the account
        Wallet::forgetRequest();
        FreeTokens::grant($user->id, 50, now()->addDays(7), 'admin');
        Wallet::spend($c, 0, 100, 'blacksmith.wpn921');
        $this->assertTrue(Wallet::boughtFree((int) $c->id));
        $c->inventory()->add('weapon', 921);
        $c->inventory()->add('weapon', 1);   // not Market gear: nothing to mark
        $this->assertSame(1, (int) GameDb::table('character_items')->where(['character_id' => $c->id, 'item_id' => 921])->value('bound'));
        $this->assertSame(0, (int) GameDb::table('character_items')->where(['character_id' => $c->id, 'item_id' => 1])->value('bound'));
        $this->assertSame(['weapon:921' => 1], $c->fresh()->inventory()->bound());

        Wallet::forgetRequest();
        $sell('wpn921-300');   // the one bought with tokens
        try {
            $sell('wpn921-300');
            $this->fail('sold gear bought with Free Tokens');
        } catch (GameError $e) {
            $this->assertStringContainsString('bought with Free Tokens', $e->getMessage());
        }
        $this->assertSame(1, (int) GameDb::table('character_items')->where(['character_id' => $c->id, 'item_id' => 921])->value('quantity'));
    }

    public function test_a_plain_mail_is_a_notice_without_an_accept_button(): void
    {
        [$user, $c] = $this->player();
        FreeTokens::mail($user->id, 'Hello', 'A notice.');
        $notice = CharacterMail::where('character_id', $c->id)->latest('id')->first();
        $this->assertSame(CharacterMail::TYPE_NOTICE, (int) $notice->type);
        $this->assertSame(0, MailService::forClient($notice)['type']);

        $rewards = MailService::send($c, 'Gift', 'Take it.', ['gold_100']);
        $this->assertSame(CharacterMail::TYPE_REWARDS, MailService::forClient($rewards->fresh())['type']);

        // only a real invite (it names its clan) keeps the invite type
        $invite = CharacterMail::create(['character_id' => $c->id, 'type' => CharacterMail::TYPE_CLAN_INVITE, 'title' => 'Clan Invitation', 'meta' => ['clan_id' => 3]]);
        $this->assertSame(1, MailService::forClient($invite->fresh())['type']);
        $stray = CharacterMail::create(['character_id' => $c->id, 'type' => CharacterMail::TYPE_CLAN_INVITE, 'title' => 'Not an invite']);
        $this->assertSame(0, MailService::forClient($stray->fresh())['type']);
    }

    public function test_grants_end_and_can_be_taken_back(): void
    {
        [$user, $c] = $this->player();
        $a = FreeTokens::grant($user->id, 500, now()->addHours(2), 'admin');
        $b = FreeTokens::grant($user->id, 100, now()->addDays(3), 'admin');
        $this->assertNotNull(FreeTokens::grant($user->id, 100, now()->addDays(3), 'giveaway', '7'));
        $this->assertNull(FreeTokens::grant($user->id, 100, now()->addDays(3), 'giveaway', '7'), 'the same prize is given once');

        $this->travel(3)->hours();
        $this->assertSame(200, FreeTokens::balance($user->id));   // before the job ran: ended grants are out already
        $this->assertSame(1, FreeTokens::expire());
        $this->assertSame('expired', DB::table('free_token_grants')->where('id', $a)->value('closed_as'));
        $this->assertSame(500, (int) DB::table('free_token_grants')->where('id', $a)->value('closed_left'));
        $this->assertSame(100, FreeTokens::revoke($b, 1));
        $this->assertSame(100, FreeTokens::balance($user->id));
        try {
            Wallet::spend($c, 0, 150, 'shop.wpn1');
            $this->fail('spent ended Free Tokens');
        } catch (GameError) {
            $this->assertSame(100, FreeTokens::balance($user->id));
        }
    }

    public function test_the_welcome_gift_comes_once_per_account_and_device(): void
    {
        [$user] = $this->player(0, ['registration_device' => 'dev-a', 'registration_ip' => '10.1.1.1']);
        $this->assertSame(2500, FreeTokens::welcomeOffer($user));
        $this->assertSame(2500, FreeTokens::welcome($user));
        $this->assertSame(0, FreeTokens::welcome($user->fresh()));
        $this->assertSame(2500, (int) $user->fresh()->tokens);   // real tokens since 2026-11-22
        $this->assertSame(0, FreeTokens::balance($user->id));

        [$twin] = $this->player(0, ['registration_device' => 'dev-a', 'registration_ip' => '10.2.2.2']);
        $this->assertSame(0, FreeTokens::welcomeOffer($twin));
        $this->assertSame(0, FreeTokens::welcome($twin));
        $this->assertSame(0, (int) $twin->fresh()->tokens);
        $this->assertNotNull($twin->fresh()->free_tokens_welcome_at);   // decided: never asked again

        [$other] = $this->player(0, ['registration_device' => 'dev-b', 'registration_ip' => '10.3.3.3']);
        $this->assertSame(2500, FreeTokens::welcome($other));
    }
}
