<?php

namespace App\Game\Seasons\Kinds;

use App\Models\SeasonAudit;
use App\Models\SeasonEntry;

/**
 * One kind of season for the season check (App\Game\Seasons\Audit): which seasons are over, their
 * standings when they ended, the rules that check them, and the rewards of a final rank.
 */
abstract class Kind
{
    public const ALL = ['clan' => ClanKind::class, 'pvp' => ArenaKind::class, 'pve' => HuntingKind::class];

    public static function for(string $key): self
    {
        $class = self::ALL[$key] ?? throw new \InvalidArgumentException("Unknown season kind $key");

        return new $class();
    }

    abstract public function key(): string;

    /** "Clan Season 2", "Arena League Season 1", "Cooperative Hunting November 2026" */
    abstract public function name(string $ref): string;

    /** What its points are called: reputation, points. */
    abstract public function unit(): string;

    /** Mail sender name. */
    abstract public function sender(): string;

    /** When season $ref started. */
    abstract public function startedAt(string $ref): \Carbon\CarbonImmutable;

    /** Seasons that are over and not frozen yet: ref => when it ended, oldest first. */
    abstract public function due(): array;

    /**
     * The standings when the season ended, best first.
     * @return list<array{subject_type: string, subject_id: int, user_id: ?int, name: string, points: int, data: array, members?: list<array{0: int, 1: int}>}>
     */
    abstract public function standings(string $ref): array;

    /** @return list<class-string<\App\Game\Seasons\Rules\Rule>> */
    abstract public function rules(): array;

    /** Rewards of an entry at its final rank (empty: none). */
    abstract public function rewards(SeasonAudit $audit, SeasonEntry $entry): array;

    /** Who gets those rewards: character id => [mail title, mail text]. */
    abstract public function recipients(SeasonAudit $audit, SeasonEntry $entry): array;

    /** After the freeze, and again after the payout: the kind's own result tables (game and site read them). */
    public function frozen(SeasonAudit $audit): void
    {
    }

    public function paid(SeasonAudit $audit): void
    {
    }
}
