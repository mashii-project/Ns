<?php

namespace Tests\Feature;

use App\Game\Services\ExamService;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Chunin and Jounin promotions mail Ninja Sage's promotion packages; the Tokens come once per account. */
class ExamPromotionTest extends TestCase
{
    use RefreshDatabase;

    public function test_passing_the_chunin_exam_mails_the_chunin_package(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Genin', ['level' => 20]);
        $before = Wallet::paid($user->id);

        ExamService::missionWon($c, ExamService::CHUNIN_FINAL);

        $this->assertSame(Character::RANK_CHUNIN, (int) $c->fresh()->rank);
        $mail = CharacterMail::where('character_id', $c->id)->sole();
        $this->assertSame('Chunin promotion', $mail->title);
        $this->assertSame(['set20300', 'wpn20794', 'skill109', 'token200'], $mail->rewards);
        $this->assertStringContainsString('Chunin Costume, Chunin Nunchaku, Kinjutsu: Spirit Touch and 200 Tokens', $mail->body);

        Rewards::grant($c, $mail->rewards, 'mail.' . $mail->id);
        $inv = $c->inventory();
        $this->assertTrue($inv->has('set', 20300));
        $this->assertTrue($inv->has('weapon', 20794));
        $this->assertTrue($inv->has('skill', 109));
        $this->assertSame($before + 200, Wallet::paid($user->id));
    }

    public function test_a_second_ninja_gets_the_items_but_not_the_tokens_again(): void
    {
        $user = User::factory()->create();
        ExamService::missionWon($this->character($user, 'First', ['level' => 20]), ExamService::CHUNIN_FINAL);
        $girl = $this->character($user, 'Second', ['level' => 20]);
        $girl->forceFill(['gender' => 1])->save();

        ExamService::missionWon($girl, ExamService::CHUNIN_FINAL);

        $mail = CharacterMail::where('character_id', $girl->id)->sole();
        $this->assertSame(['set20301', 'wpn20794', 'skill109'], $mail->rewards);   // her own costume, no Tokens
        $this->assertStringContainsString('once per account', $mail->body);
    }

    public function test_passing_the_jounin_exam_mails_the_jounin_package(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Chunin', ['level' => 40]);
        $c->forceFill(['rank' => Character::RANK_CHUNIN])->save();   // the helper's own rank 1 wins over its stats

        ExamService::missionWon($c, 136);

        $this->assertSame(Character::RANK_JOUNIN, (int) $c->fresh()->rank);
        $mail = CharacterMail::where('character_id', $c->id)->sole();
        $this->assertSame('Jounin promotion', $mail->title);
        $this->assertSame(['skill176', 'item904_5', 'item905_5', 'item906_5', 'item907_5', 'item908_5', 'token200'], $mail->rewards);

        Rewards::grant($c, $mail->rewards, 'mail.' . $mail->id);
        $this->assertTrue($c->inventory()->has('skill', 176));
        $this->assertSame(5, $c->inventory()->count('material', 906));
    }

    public function test_the_package_comes_once_and_replays_give_nothing(): void
    {
        $c = $this->character(User::factory()->create(), 'Once', ['level' => 20]);
        ExamService::missionWon($c, ExamService::CHUNIN_FINAL);
        ExamService::missionWon($c->fresh(), ExamService::CHUNIN_FINAL);   // a Chunin replaying the final

        $this->assertFalse(ExamService::promotionRewards($c, 'chunin', true));
        $this->assertSame(1, CharacterMail::where('character_id', $c->id)->count());
    }

    public function test_a_late_package_says_why_it_came(): void
    {
        $c = $this->character(User::factory()->create(), 'Veteran', ['level' => 45]);
        $c->forceFill(['rank' => Character::RANK_JOUNIN])->save();

        $this->assertTrue(ExamService::promotionRewards($c, 'chunin', true));
        $this->assertTrue(ExamService::promotionRewards($c, 'jounin', true));

        $bodies = CharacterMail::where('character_id', $c->id)->orderBy('id')->pluck('body')->all();
        $this->assertStringStartsWith('You became a Chunin before promotion packages were added', $bodies[0]);
        $this->assertStringStartsWith('You became a Jounin before promotion packages were added', $bodies[1]);
        foreach ($bodies as $body) {
            $this->assertStringNotContainsString('--', $body);
            $this->assertStringNotContainsString('—', $body);
        }
    }
}
