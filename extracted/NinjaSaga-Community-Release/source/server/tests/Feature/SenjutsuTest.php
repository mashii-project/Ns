<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Services\CharacterDAO;
use App\Game\Services\SenjutsuService;
use App\Game\Support\ClientHash;
use App\Game\Support\GameData;
use App\Game\Support\Senjutsu;
use App\Models\Character;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Sage modes: every Ninja Tutor has the sage system with the two common sage skills (the
 * graduation gives them; a Tutor whose rank came another way gets them at login), learns the Toad
 * or the Snake mode for gold and raises its skills with Senjutsu Spirit.
 */
class SenjutsuTest extends TestCase
{
    use RefreshDatabase;

    private function ctx(User $user, Character $c, array|\Closure $args, string $target): Context
    {
        $session = GameSession::open($user, '10.0.0.7');
        $ctx = new Context($target, $args instanceof \Closure ? $args((string) $session->session_key) : $args, '10.0.0.7');
        $ctx->session = $session;
        $ctx->user = $user->fresh();
        $ctx->character = $c->fresh();

        return $ctx;
    }

    private function extra(User $user, Character $c): array
    {
        return app(CharacterDAO::class)->getExtraData($this->ctx($user, $c, ['key', '', ''], 'CharacterDAO.getExtraData'))['result'];
    }

    /** TestCase::character() keeps its own rank (Genin), so the rank is set afterwards. */
    private function ninja(User $user, string $name, int $rank, array $stats = []): Character
    {
        $c = $this->character($user, $name, ['level' => 82] + $stats);
        $c->forceFill(['rank' => $rank])->save();

        return $c;
    }

    private function skillIds(Character $c): array
    {
        $ids = array_map(fn ($s) => (int) $s['skill_id'], Senjutsu::all($c));
        sort($ids);

        return $ids;
    }

    public function test_a_tutor_without_the_graduation_gets_the_sage_system_at_login(): void
    {
        $user = User::factory()->create();
        $tutor = $this->ninja($user, 'SageTutor', Character::RANK_TUTOR);
        $this->assertSame(0, Senjutsu::system($tutor));

        $extra = $this->extra($user, $tutor);
        $this->assertSame(Senjutsu::NONE, $extra['senjutsu_system']);
        $sent = array_map(fn ($s) => (int) $s['skill_id'], $extra['senjutsu']);
        sort($sent);
        $this->assertSame([3000, 3500], $sent);   // the same login already lists them
        $this->assertSame([3000, 3500], $this->skillIds($tutor));
        $this->assertSame([3000, 3500], $tutor->fresh()->equippedSkillIds());   // 3.3's starting kit, equipped

        // once only: a second login changes nothing
        $this->extra($user, $tutor);
        $this->assertSame([3000, 3500], $this->skillIds($tutor));

        // below Tutor the system stays closed
        $jounin = $this->ninja($user, 'SageJounin', Character::RANK_SPECIAL_JOUNIN);
        $extra = $this->extra($user, $jounin);
        $this->assertSame(0, $extra['senjutsu_system']);
        $this->assertSame([], $extra['senjutsu']);
    }

    public function test_sage_mode_stays_equipped(): void
    {
        // the battle bar reads Sage Mode from the equipped list whenever a sage jutsu is equipped
        // (BattleActionBar.initButtons); the equip screen hides it, so the server keeps it there
        $user = User::factory()->create();
        $c = $this->ninja($user, 'SageKeep', Character::RANK_TUTOR);
        $this->extra($user, $c);
        $c->forceFill(['equipped_skills' => '3500'])->save();   // as an older save left it

        $raw = app(CharacterDAO::class)->getCharacterById($this->ctx($user, $c, ['key', $c->id], 'CharacterDAO.getCharacterById'))['result'];
        $this->assertSame([3500, 3000], $c->fresh()->equippedSkillIds());
        $this->assertStringContainsString('3000', (string) $raw['character_equipped_skills']);   // the same answer has it

        // a save that leaves it out keeps it
        $equip = fn (array $skills) => app(\App\Game\Services\GearService::class)->equipCharacter(
            $this->ctx($user, $c, ['key', $c->id, '', '', $skills, '', ''], 'CharacterDAO.equipCharacter'));
        $this->assertSame(['status' => 1], $equip(['senjutsu_skill3500']));
        $this->assertSame([3500, 3000], $c->fresh()->equippedSkillIds());
        $this->assertSame(['status' => 1], $equip([]));
        $this->assertSame([3000], $c->fresh()->equippedSkillIds());

        // a ninja without the sage system gets nothing
        $genin = $this->ninja($user, 'NoSage', Character::RANK_GENIN);
        $this->assertSame(['status' => 1], app(\App\Game\Services\GearService::class)->equipCharacter(
            $this->ctx($user, $genin, ['key', $genin->id, '', '', [], '', ''], 'CharacterDAO.equipCharacter')));
        $this->assertSame([], $genin->fresh()->equippedSkillIds());
    }

    public function test_every_jutsu_of_both_trees_has_its_data(): void
    {
        // the Upgrade screen (Panel_2015_Sage_Profile) reads all ten jutsu of a tree and stopped on
        // the three our 3.3 data library lacked (tools/gamedata/port_senjutsu.py adds them)
        $data = GameData::get('senjutsu_skills');
        foreach (SenjutsuService::TREES as $tree) {
            foreach (array_keys($tree) as $id) {
                $s = $data['senjutsu_skill' . $id] ?? null;
                $this->assertNotNull($s, "senjutsu_skill$id has no data");
                $this->assertCount(SenjutsuService::MAX_LEVEL, $s['effect'], "senjutsu_skill$id levels");
                $this->assertSame('skill_' . $id, $s['swf_name']);
                $this->assertArrayNotHasKey('development', $s);   // the client stops on it (error 106)
            }
        }
    }

    public function test_a_tutor_learns_a_sage_mode_and_raises_its_skills(): void
    {
        $user = User::factory()->create();
        $c = $this->ninja($user, 'SageToad', Character::RANK_TUTOR, ['gold' => 2500000, 'senjutsu_spirit' => 20]);
        $this->extra($user, $c);
        $service = new SenjutsuService();

        $mode = $service->discoverSenjutsu($this->ctx($user, $c, fn ($k) => [$k, Senjutsu::TOAD, 1, ClientHash::make($k, $k . Senjutsu::TOAD)], 'SenjutsuService.discoverSenjutsu'));
        $this->assertSame(['status' => 1, 'senjutsu_system_id' => Senjutsu::TOAD], $mode);
        $this->assertSame(500000, (int) $c->fresh()->gold);
        $this->assertSame(Senjutsu::TOAD, Senjutsu::system($c));

        // one mode only
        try {
            $service->discoverSenjutsu($this->ctx($user, $c, fn ($k) => [$k, Senjutsu::SNAKE, 2, ClientHash::make($k, $k . Senjutsu::SNAKE)], 'SenjutsuService.discoverSenjutsu'));
            $this->fail('a second mode was learned');
        } catch (GameError) {
        }

        // the first Toad skill: 5 SS for level 1, then 10 SS for level 2
        $up = fn (int $skill, int $seq) => $service->skillUpdate($this->ctx($user, $c, fn ($k) => [$k, $skill, $seq, ClientHash::make($k, $k . $c->id . $skill)], 'SenjutsuService.skillUpdate'));
        $this->assertSame(['status' => 1], $up(3001, 3));
        $this->assertSame(['status' => 1], $up(3001, 4));
        $this->assertSame(2, Senjutsu::level(Senjutsu::all($c), 3001));
        $this->assertSame(5, (int) $c->fresh()->senjutsu_spirit);

        // the next skill needs the one before it at level 5; Snake skills are not in this mode
        foreach ([3002, 3101] as $skill) {
            try {
                $up($skill, 5);
                $this->fail("skill $skill was raised");
            } catch (GameError) {
            }
        }
        $this->assertSame([3000, 3001, 3500], $this->skillIds($c));
    }
}
