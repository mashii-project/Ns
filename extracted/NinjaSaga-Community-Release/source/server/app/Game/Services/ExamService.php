<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Senjutsu;
use App\Game\Support\State;
use App\Models\Character;

/**
 * Rank exams. Every exam stage is an ordinary mission (startMission / updateCharacter);
 * this class adds the rules around them:
 *
 *  Chunin  msn55-59   (Genin, lv 20)    -> Chunin + promotion package by mail
 *  Jounin  msn132-136 (Chunin, lv 40)   -> Jounin + promotion package by mail
 *  Special Jounin (Jounin, lv 60): easy msn226-238 -> Special Jounin; hard msn200-212,
 *          playable for 14 days after starting it -> Tensai Special Jounin + Kinjutsu + suit.
 *          Both ask for a class (character_control 1-5) once.
 *  Ninja Tutor (Special Jounin, lv 80): easy msn247-258 -> Ninja Tutor; hard msn259-270
 *          after starting a 30-day countdown: within 30 days -> Senior Ninja Tutor.
 *          Graduating ends the exam for good and opens Senjutsu.
 */
class ExamService
{
    public const CHUNIN_FINAL = 59;
    public const JOUNIN = [132, 133, 134, 135, 136];
    public const SJ_HARD = [200, 205, 202, 206, 203, 207, 204, 208, 201, 209, 210, 211, 212];
    public const SJ_EASY = [226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238];
    public const NT_HARD = [266, 259, 267, 260, 268, 261, 270, 262, 269, 263, 264, 265];
    public const NT_EASY = [250, 252, 249, 253, 248, 254, 247, 255, 251, 256, 257, 258];
    public const SJ_DAYS = 14;
    public const NT_DAYS = 30;
    public const CLASS_SKILLS = [2002, 2004, 2001, 2003, 2000];   // ExamPanel.CLASS_SKILL_ARR by class 1-5

    /**
     * Promotion packages, as Ninja Sage gives them (promoteToChunin / promoteToJounin): mailed the
     * first time a character reaches the rank. Every character gets the items once; the Tokens come
     * once per account, so extra characters do not farm them.
     */
    public const PROMOTION = [
        'chunin' => [
            'rank' => 'Chunin',
            'items' => ['set20300', 'wpn20794', 'skill109'],
            'names' => ['Chunin Costume', 'Chunin Nunchaku', 'Kinjutsu: Spirit Touch'],
            'tokens' => 200,
        ],
        'jounin' => [
            'rank' => 'Jounin',
            'items' => ['skill176', 'item904_5', 'item905_5', 'item906_5', 'item907_5', 'item908_5'],
            'names' => ['Kinjutsu: Serene Mind', '5 of each Magatama (Dark, Green, Blue, Purple, Yellow)'],
            'tokens' => 200,
        ],
    ];

    /**
     * Mails a promotion package ('chunin' / 'jounin'). $late: the character got the rank before the
     * packages existed. False when this character had it already.
     */
    public static function promotionRewards(Character $c, string $exam, bool $late = false): bool
    {
        $p = self::PROMOTION[$exam];
        $marker = "exam.$exam.reward";
        if (GameDb::table('game_ledger')->where('character_id', $c->id)->where('action', $marker)->exists()) {
            return false;
        }
        $rewards = array_map(fn ($r) => GameData::forGender($r, (int) $c->gender) ?? $r, $p['items']);
        $names = $p['names'];
        $tokens = !GameDb::table('game_ledger')->where('user_id', $c->user_id)->where('action', "exam.$exam.tokens")->exists();
        if ($tokens) {
            $rewards[] = 'token' . $p['tokens'];
            $names[] = $p['tokens'] . ' Tokens';
            Ledger::record($c, "exam.$exam.tokens", 0, 0, ['token' . $p['tokens']]);
        }
        $list = count($names) > 1 ? implode(', ', array_slice($names, 0, -1)) . ' and ' . end($names) : $names[0];
        $body = ($late
            ? "You became a {$p['rank']} before promotion packages were added, so here is yours: $list."
            : "Congratulations on becoming a {$p['rank']}! Your promotion package: $list.")
            . ($tokens ? '' : " The {$p['tokens']} Tokens come once per account and another ninja of yours already got them.");
        Ledger::record($c, $marker, 0, 0, $rewards);
        MailService::send($c, "{$p['rank']} promotion", $body, $rewards);

        return true;
    }

    // ---- Special Jounin -------------------------------------------------

    /** CharacterService.startSJExam(key) — open hard mode (14 days) -> sje_end_date */
    public function startSJExam(Context $ctx): array
    {
        $c = $ctx->character();
        self::require($c, Character::RANK_JOUNIN, 60);
        if (State::get($c->id, 'sj.started') === null) {
            State::put($c->id, 'sj.started', time());
        }

        return ['status' => 1, 'sje_end_date' => self::sjDaysLeft($c)];
    }

    /** CharacterDAO.watchSJENotice(key) — the player saw "hard mode has ended". */
    public function watchSJENotice(Context $ctx): array
    {
        State::put($ctx->character()->id, 'sj.notice', 1);

        return ['status' => 1];
    }

    /**
     * CharacterDAO.SJClassSelect(key, class 1-5, or 0 when a class is set already)
     * Easy done -> Special Jounin; hard done -> Tensai Special Jounin + skill345 + suit.
     */
    public function SJClassSelect(Context $ctx): array
    {
        $c = $ctx->character();
        $class = $ctx->int(1, 0, 5);
        $hard = self::allDone($c, self::SJ_HARD);
        if (!$hard && !self::allDone($c, self::SJ_EASY)) {
            throw new GameError('Finish the Special Jounin exam first.');
        }
        if ((int) $c->control === 0 && $class === 0) {
            throw new GameError('Choose a class.');
        }

        GameDb::transaction(function () use ($c, $class, $hard) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $fill = [];
            if ((int) $c->control === 0) {
                $fill['control'] = $class;
            }
            if ($hard && (int) $c->rank < Character::RANK_TENSAI_SPECIAL_JOUNIN) {
                $fill['rank'] = Character::RANK_TENSAI_SPECIAL_JOUNIN;
                $c->inventory()->add('skill', 345);
                $c->inventory()->add('set', (int) $c->gender === 0 ? 1090 : 1091);
            } elseif ((int) $c->rank < Character::RANK_SPECIAL_JOUNIN) {
                $fill['rank'] = Character::RANK_SPECIAL_JOUNIN;
            }
            if ($fill) {
                $c->forceFill($fill)->save();
                Ledger::record($c, 'exam.special_jounin', 0, 0, [$hard ? 'tensai' : 'normal']);
            }
        });

        return ['status' => 1];
    }

    // ---- Ninja Tutor ----------------------------------------------------

    /** CharacterService.startNTExam(key) — start the 30-day countdown for hard mode. */
    public function startNTExam(Context $ctx): array
    {
        $c = $ctx->character();
        self::require($c, Character::RANK_SPECIAL_JOUNIN, 80);
        self::notGraduated($c);
        if (State::get($c->id, 'nt.started') === null) {
            State::put($c->id, 'nt.started', time());
        }

        return ['status' => 1];
    }

    /** CharacterDAO.NTExamNotice(key) -> time_left (s), earliest_time_start/finish, exam_status "0"/"1"/"2" */
    public function NTExamNotice(Context $ctx): array
    {
        $c = $ctx->character();
        $started = State::get($c->id, 'nt.started');
        $finished = State::get($c->id, 'nt.hard_done');

        return [
            'status' => 1,
            'time_left' => $started === null ? -1 : max(0, (int) $started + self::NT_DAYS * 86400 - time()),
            'earliest_time_start' => $started === null ? '' : date('Y-m-d H:i', (int) $started),
            'earliest_time_finish' => $finished === null ? '' : date('Y-m-d H:i', (int) $finished),
            'exam_status' => (string) self::ntTier($c, false),
        ];
    }

    /** Lvl80Exam.markRewardListRead(key) */
    public function markRewardListRead(Context $ctx): array
    {
        State::put($ctx->character()->id, 'nt.list_read', 1);

        return ['status' => 1];
    }

    /**
     * CharacterDAO.NTClassSelect(key) — graduate -> character_reward 1 easy / 2 hard / 3 hard within 30 days.
     * Rewards follow SenninExamPanel.rewardList; everyone also gets Senjutsu (skill 3000).
     */
    public function NTClassSelect(Context $ctx): array
    {
        $c = $ctx->character();
        self::notGraduated($c);
        $tier = self::ntTier($c, true);
        if ($tier === 0) {
            throw new GameError('Finish the Ninja Tutor exam first.');
        }

        GameDb::transaction(function () use ($c, $tier) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            State::put($c->id, 'nt.graduated', $tier);
            $inv = $c->inventory();
            $inv->add('back', 430);
            if ($tier >= 2) {
                $inv->add('weapon', 988);
                $sets = (int) $c->gender === 0 ? [1786, 1788] : [1787, 1789];
                $inv->add('set', $sets[$tier === 3 ? 1 : 0]);
            }
            Senjutsu::grantTutor($c);
            $rank = $tier === 3 ? Character::RANK_SENIOR_TUTOR : Character::RANK_TUTOR;
            if ((int) $c->rank < $rank) {
                $c->forceFill(['rank' => $rank])->save();
            }
            Ledger::record($c, 'exam.ninja_tutor', 0, 0, ['tier' . $tier]);
        });

        return ['status' => 1, 'character_reward' => $tier];
    }

    // ---- hooks used by missions and extraData ----------------------------

    /** startMission: exam stages need the right rank and an open exam window. */
    public static function checkMission(Character $c, int $missionId): void
    {
        if (in_array($missionId, self::JOUNIN, true) && (int) $c->rank < Character::RANK_CHUNIN) {
            throw new GameError('Only Chunin can take the Jounin exam.');
        }
        if (in_array($missionId, self::SJ_EASY, true) || in_array($missionId, self::SJ_HARD, true)) {
            self::require($c, Character::RANK_JOUNIN, 60);
            if (in_array($missionId, self::SJ_HARD, true) && self::sjDaysLeft($c) <= 0) {
                throw new GameError('Hard mode is not open.');
            }
        }
        if (in_array($missionId, self::NT_EASY, true) || in_array($missionId, self::NT_HARD, true)) {
            self::require($c, Character::RANK_SPECIAL_JOUNIN, 80);
            self::notGraduated($c);
            if (in_array($missionId, self::NT_HARD, true) && State::get($c->id, 'nt.started') === null) {
                throw new GameError('Start the 30-day countdown first.');
            }
        }
    }

    /** updateCharacter (mission won): rank-ups that the exam missions grant by themselves. */
    public static function missionWon(Character $c, int $missionId): void
    {
        if ($missionId === self::CHUNIN_FINAL && (int) $c->rank === Character::RANK_GENIN) {
            $c->forceFill(['rank' => Character::RANK_CHUNIN])->save();
            self::promotionRewards($c, 'chunin');
        }
        if ($missionId === 136 && in_array((int) $c->rank, [Character::RANK_CHUNIN, Character::RANK_TENSAI_CHUNIN], true)) {
            $c->forceFill(['rank' => Character::RANK_JOUNIN])->save();   // JouninCertificate: normal Jounin
            self::promotionRewards($c, 'jounin');
        }
        if (in_array($missionId, self::NT_HARD, true) && State::get($c->id, 'nt.hard_done') === null && self::allDone($c, self::NT_HARD)) {
            State::put($c->id, 'nt.hard_done', time());
        }
    }

    /** Exam fields of CharacterDAO.getExtraData. */
    public static function extraData(Character $c): array
    {
        $ntStarted = State::get($c->id, 'nt.started');
        Senjutsu::ensureTutor($c);

        return [
            'sje_end_date' => self::sjDaysLeft($c),
            'sje_end_date_notice' => (int) State::get($c->id, 'sj.notice', 0),
            'se_day_count_open' => 1,
            'se_end_date' => $ntStarted === null ? -1 : max(0, (int) ceil(((int) $ntStarted + self::NT_DAYS * 86400 - time()) / 86400)),
            'se_end_date_notice' => $ntStarted === null ? 0 : 1,
            'level_80_exam_reward_list_read' => (int) State::get($c->id, 'nt.list_read', 0),
            'senjutsu' => Senjutsu::all($c),
            'senjutsu_system' => Senjutsu::system($c),
        ];
    }

    /** The class skill the character's Special Jounin class gives (0 = none). */
    public static function classSkill(Character $c): int
    {
        return self::CLASS_SKILLS[(int) $c->control - 1] ?? 0;
    }

    /** Special Jounin exam stages ("msn207") lend the class jutsu for their fight, class or not. */
    public static function lendsClassSkills(string $missionId): bool
    {
        if (!preg_match('/^msn(\d+)$/', $missionId, $m)) {
            return false;
        }

        return in_array((int) $m[1], self::SJ_HARD, true) || in_array((int) $m[1], self::SJ_EASY, true);
    }

    // ---------------------------------------------------------------------

    /** -1 hard mode not started, >0 days left, 0 over. */
    private static function sjDaysLeft(Character $c): int
    {
        $started = State::get($c->id, 'sj.started');
        if ($started === null) {
            return -1;
        }

        return max(0, (int) ceil(((int) $started + self::SJ_DAYS * 86400 - time()) / 86400));
    }

    /** 0 hard not finished (or only easy when $withEasy), 1 easy, 2 hard over 30 days, 3 hard within 30 days. */
    private static function ntTier(Character $c, bool $withEasy): int
    {
        $started = State::get($c->id, 'nt.started');
        $done = State::get($c->id, 'nt.hard_done');
        if ($started !== null && $done !== null) {
            $tier = (int) $done - (int) $started <= self::NT_DAYS * 86400 ? 3 : 2;

            return $withEasy ? $tier : $tier - 1;   // exam_status: "1" over 30 days, "2" within
        }

        return $withEasy && self::allDone($c, self::NT_EASY) ? 1 : 0;
    }

    private static function allDone(Character $c, array $missions): bool
    {
        return GameDb::table('character_missions')->where('character_id', $c->id)->whereIn('mission_id', $missions)
            ->where('success', '>', 0)->count() === count($missions);
    }

    private static function require(Character $c, int $rank, int $level): void
    {
        if ((int) $c->rank < $rank || (int) $c->level < $level) {
            throw new GameError('Your rank or level is too low for this exam.');
        }
    }

    private static function notGraduated(Character $c): void
    {
        if (State::get($c->id, 'nt.graduated') !== null) {
            throw new GameError('You have already graduated from the Ninja Tutor exam.');
        }
    }
}
