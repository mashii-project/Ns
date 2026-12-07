<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Services\CharacterDAO;
use App\Game\Support\GameData;
use App\Models\Character;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * A new ninja's name reaches the server only after the tutorial battle and 3.3 shows a refusal as
 * a connection error, so createCharacter mends the name instead of refusing it.
 */
class CharacterNameTest extends TestCase
{
    use RefreshDatabase;

    public function test_odd_names_are_mended(): void
    {
        $this->assertSame('Zero69', CharacterDAO::mendName("  \u{2605}Zero69!! ", 'fallback'));
        $this->assertSame('Zero', CharacterDAO::mendName("Ze\x08ro\r", 'fallback'));
        $this->assertSame('Kagan Sasuke', CharacterDAO::mendName('Kagan   Sasuke', 'fallback'));
        $this->assertSame('babay', CharacterDAO::mendName('Bo', 'babay'));
        $this->assertSame('babay', CharacterDAO::mendName('', 'babay'));
        $this->assertSame(20, mb_strlen(CharacterDAO::mendName(str_repeat('Long', 10), 'x')));
        $this->assertSame('Çağrı', CharacterDAO::mendName('Çağrı', 'x'));
    }

    public function test_a_taken_or_reserved_name_gets_digits(): void
    {
        $this->character(User::factory()->create(), 'Taken1');

        $this->assertMatchesRegularExpression('/^Taken1\d{4}$/', CharacterDAO::mendName('Taken1', 'x'));
        $this->assertMatchesRegularExpression('/^Admin\d{4}$/', CharacterDAO::mendName('Admin', 'x'));
    }

    public function test_create_character_never_refuses_the_typed_name(): void
    {
        $user = User::factory()->create(['account_type' => User::TYPE_FREE]);
        $session = GameSession::open($user, '10.0.0.5');
        $hair = substr((string) GameData::get('hair_lists')['create'][0][0], 5);
        $ctx = new Context('CharacterDAO.createCharacter', [(string) $session->session_key, '@@', 0, 1, 1, $hair, '1_0'], '10.0.0.5');
        $ctx->session = $session;
        $ctx->user = $user;

        $result = (new CharacterDAO())->createCharacter($ctx);

        $this->assertSame(1, $result['status']);
        $this->assertSame($user->username, Character::find($result['character_id'])->name);
    }
}
