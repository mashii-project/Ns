<?php

namespace App\Game\Seasons;

use App\Game\Events\EventAnnouncer;
use App\Game\Seasons\Kinds\Kind;
use App\Game\Services\MailService;
use App\Game\Support\GameDb;
use App\Models\SeasonAppeal;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;
use App\Models\SeasonFinding;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;
use Illuminate\Validation\ValidationException;

/**
 * Season check, for clan, Arena and Cooperative Hunting seasons (Kinds\Kind):
 *  1. freeze: when a season ends its standings are kept (season_entries) and the rules
 *     (Rules\Rule) report points that were not won fairly, with their evidence (season_findings);
 *     a news post tells players a fair check is running and they need to do nothing.
 *  2. for game.season_audit.review_hours every player sees their own report on the website
 *     (Season Check) and can appeal; staff accept or reject appeals and can overturn findings.
 *  3. finalize: the rules run once more (bans made meanwhile count), the final ranking is made
 *     and every reward goes out by in-game mail in one transaction, once.
 * The season jobs (clan_season, pvp_season, pve_season) call run() every hour.
 */
final class Audit
{
    /** The scheduled job of a kind. @return list<string> what happened */
    public static function run(string $kind): array
    {
        $done = array_map(fn (SeasonAudit $a) => "{$a->name}: frozen, rewards after the check", self::freezeDue($kind));
        foreach (SeasonAudit::where('kind', $kind)->where('status', 'checking')->where('review_until', '<=', now())->orderBy('id')->get() as $audit) {
            if (self::finalize($audit)) {
                $done[] = "{$audit->name}: rewards sent";
            }
        }

        return $done;
    }

    /**
     * Freeze every season of $kind that is over and has no check yet; with $upTo only up to that one.
     * Clans call it before a clan starts its new season (ClanSeason::archiveUpTo).
     * @return list<SeasonAudit>
     */
    public static function freezeDue(string $kind, ?string $upTo = null): array
    {
        $k = Kind::for($kind);
        $out = [];
        Cache::lock('season-audit:' . $kind, 300)->block(120, function () use ($k, $upTo, &$out) {
            foreach ($k->due() as $ref => $endedAt) {
                if ($upTo !== null && strnatcmp((string) $ref, $upTo) > 0) {
                    continue;
                }
                $out[] = self::freeze($k, (string) $ref, $endedAt);
            }
        });

        return $out;
    }

    private static function freeze(Kind $k, string $ref, CarbonImmutable $endedAt): SeasonAudit
    {
        $audit = GameDb::transaction(function () use ($k, $ref, $endedAt) {
            $audit = SeasonAudit::create([
                'kind' => $k->key(), 'ref' => $ref, 'name' => $k->name($ref), 'status' => 'checking',
                'ended_at' => $endedAt, 'review_until' => now()->addHours((int) config('game.season_audit.review_hours', 24)),
            ]);
            foreach (array_values($k->standings($ref)) as $i => $row) {
                $entry = SeasonEntry::create([
                    'audit_id' => $audit->id, 'subject_type' => $row['subject_type'], 'subject_id' => $row['subject_id'],
                    'user_id' => $row['user_id'], 'name' => mb_substr($row['name'], 0, 60), 'points' => $row['points'],
                    'frozen_rank' => $i + 1, 'final_rank' => $i + 1, 'data' => $row['data'],
                ]);
                $members = array_map(fn ($m) => ['entry_id' => $entry->id, 'character_id' => $m[0], 'user_id' => $m[1]], $row['members'] ?? []);
                foreach (array_chunk($members, 500) as $chunk) {
                    GameDb::table('season_entry_users')->insert($chunk);
                }
            }
            self::check($audit);
            $k->frozen($audit);

            return $audit;
        });
        $hours = (int) config('game.season_audit.review_hours', 24);
        EventAnnouncer::publish(self::newsKey($audit, 'check'), [
            'title' => "{$audit->name} is over!",
            'summary' => "Well played! A fair check of the season runs for {$hours} hours, then the rewards arrive by in-game mail. You do not need to do anything.",
            'body' => "**{$audit->name}** has ended. Thank you for every battle!\n\n"
                . "- For the next {$hours} hours we run a fair check of the season, so every reward goes to the right ninja. You do not need to do anything and you can keep playing.\n"
                . "- Your own report is on the **[Season Check](/season-check)** page.\n"
                . '- Then the rewards go out by **in-game mail**.',
        ]);

        return $audit;
    }

    /** Runs the rules again (staff decisions stay) and ranks the entries. */
    public static function check(SeasonAudit $audit): void
    {
        $entries = SeasonEntry::where('audit_id', $audit->id)->get()->keyBy('id');
        $overturned = SeasonFinding::where('audit_id', $audit->id)->where('status', 'overturned')->get()
            ->mapWithKeys(fn ($f) => [$f->entry_id . ':' . $f->rule => true]);
        SeasonFinding::where('audit_id', $audit->id)->where('status', 'active')->delete();
        foreach (Kind::for($audit->kind)->rules() as $rule) {
            foreach ($rule::scan($audit, $entries) as $f) {
                if ((int) $f['points'] <= 0 && (int) ($f['weight'] ?? $rule::WEIGHT) === 0 || isset($overturned[$f['entry_id'] . ':' . $rule::KEY])) {
                    continue;
                }
                SeasonFinding::create(['audit_id' => $audit->id, 'entry_id' => $f['entry_id'], 'rule' => $rule::KEY,
                    'weight' => (int) ($f['weight'] ?? $rule::WEIGHT), 'points' => (int) $f['points'], 'evidence' => $f['evidence'], 'status' => 'active']);
            }
        }
        self::rank($audit);
    }

    /** Final points and ranks from the active findings; banned or disqualified entries leave the standings. */
    public static function rank(SeasonAudit $audit): void
    {
        $limit = (int) config('game.season_audit.disqualify_weight', 3);
        $findings = SeasonFinding::where('audit_id', $audit->id)->where('status', 'active')->get()->groupBy('entry_id');
        $entries = SeasonEntry::where('audit_id', $audit->id)->get();
        foreach ($entries as $e) {
            $f = $findings[$e->id] ?? collect();
            $e->deducted = min((int) $e->points, (int) $f->sum('points'));
            $e->excluded = (int) $f->sum('weight') >= $limit;
        }
        $rank = 0;
        $ordered = $entries->sort(fn ($a, $b) => [$a->excluded, -$a->finalPoints(), $a->frozen_rank] <=> [$b->excluded, -$b->finalPoints(), $b->frozen_rank]);
        foreach ($ordered as $e) {
            $e->final_rank = $e->excluded ? null : ++$rank;
            $e->save();
        }
        $audit->summary = [
            'entries' => $entries->count(),
            'cases' => $findings->count(),
            'removed' => (int) $entries->sum('deducted'),
            'excluded' => $entries->where('excluded', true)->count(),
            'appeals' => SeasonAppeal::where('audit_id', $audit->id)->count(),
        ];
        $audit->save();
    }

    /** After the check: the final ranking and every reward by mail, in one transaction and only once. */
    public static function finalize(SeasonAudit $audit): bool
    {
        if ($audit->status !== 'checking') {
            return false;
        }
        self::check($audit);
        $k = Kind::for($audit->kind);
        $paid = GameDb::transaction(function () use ($audit, $k) {
            if (!SeasonAudit::where('id', $audit->id)->where('status', 'checking')->update(['status' => 'paid', 'paid_at' => now()])) {
                return false;   // paid by another run
            }
            $audit->refresh();
            foreach (SeasonEntry::where('audit_id', $audit->id)->whereNotNull('final_rank')->orderBy('final_rank')->get() as $e) {
                self::reward($k, $audit, $e);
            }
            $k->paid($audit);

            return true;
        });
        if ($paid) {
            EventAnnouncer::publish(self::newsKey($audit, 'paid'), [
                'title' => "{$audit->name} rewards are in your mailbox",
                'summary' => 'The fair check is done and every reward has been sent by in-game mail.',
                'body' => "The rewards of **{$audit->name}** have been sent. Open your in-game **mail** to claim them.\n\n"
                    . 'The final standings, what the check found and why the rewards went as they did are on the **[Season Check](/season-check)** page.',
            ]);
        }

        return $paid;
    }

    /** Mails an entry the rewards of its final rank. */
    private static function reward(Kind $k, SeasonAudit $audit, SeasonEntry $e): void
    {
        $rewards = $k->rewards($audit, $e);
        $e->rewards = $rewards;
        if ($rewards) {
            foreach ($k->recipients($audit, $e) as $characterId => [$title, $body]) {
                MailService::send((int) $characterId, $title, $body . ' Your season report is on the Season Check page of the website.', $rewards, $k->sender());
                \App\Social\Discord::dmCharacter((int) $characterId, "🏆 **$title**: your season reward is in your Genjutsu in-game mail. Congratulations!");
            }
            $e->rewarded_at = now();
        }
        $e->save();
    }

    // ---- appeals and staff decisions ----------------------------------------------------------

    /** A player appeals the findings of their entry (once, while appeals are open). */
    public static function appeal(SeasonEntry $entry, User $user, string $message): SeasonAppeal
    {
        $audit = $entry->audit;
        $fail = fn (string $why) => throw ValidationException::withMessages(['message' => $why]);
        if (!self::belongsTo($entry, $user)) {
            $fail('This report is not yours.');
        }
        if (!$audit->appealsOpen()) {
            $fail('Appeals for this season are closed.');
        }
        if (!$entry->findings()->where('status', 'active')->exists()) {
            $fail('There is nothing to appeal in this report.');
        }
        if (SeasonAppeal::where('entry_id', $entry->id)->where('user_id', $user->id)->exists()) {
            $fail('You have already appealed this report.');
        }
        $appeal = SeasonAppeal::create(['audit_id' => $audit->id, 'entry_id' => $entry->id, 'user_id' => $user->id,
            'message' => mb_substr(trim($message), 0, 1000), 'status' => 'open']);
        $audit->summary = ['appeals' => SeasonAppeal::where('audit_id', $audit->id)->count()] + (array) $audit->summary;
        $audit->save();

        return $appeal;
    }

    /** Staff answer an appeal; accepting it overturns the entry's findings. */
    public static function decide(SeasonAppeal $appeal, bool $accept, string $reply, ?int $staffId): void
    {
        $appeal->update(['status' => $accept ? 'accepted' : 'rejected', 'reply' => mb_substr(trim($reply), 0, 1000),
            'decided_by' => $staffId, 'decided_at' => now()]);
        if ($accept) {
            foreach ($appeal->entry->findings()->where('status', 'active')->get() as $f) {
                self::overturn($f, 'Appeal accepted', $staffId, false);
            }
            self::afterChange($appeal->entry->fresh());
        }
    }

    /** Staff overturn a finding: its points count again. */
    public static function overturn(SeasonFinding $finding, string $note, ?int $staffId, bool $recount = true): void
    {
        $finding->update(['status' => 'overturned', 'note' => mb_substr($note, 0, 255), 'decided_by' => $staffId, 'decided_at' => now()]);
        if ($recount) {
            self::afterChange($finding->entry->fresh());
        }
    }

    /**
     * Findings changed. While the check runs the ranking is made again. After the rewards went
     * out nobody loses theirs: this entry gets the rewards of the rank it should have had.
     */
    private static function afterChange(SeasonEntry $entry): void
    {
        $audit = $entry->audit;
        if ($audit->status === 'checking') {
            self::rank($audit);

            return;
        }
        $k = Kind::for($audit->kind);
        $active = $entry->findings()->where('status', 'active')->get();
        $entry->deducted = min((int) $entry->points, (int) $active->sum('points'));
        $entry->excluded = (int) $active->sum('weight') >= (int) config('game.season_audit.disqualify_weight', 3);
        if (!$entry->excluded) {
            $entry->final_rank = 1 + SeasonEntry::where('audit_id', $audit->id)->where('id', '!=', $entry->id)->whereNotNull('final_rank')
                ->whereRaw('points - deducted > ?', [$entry->finalPoints()])->count();
        }
        $before = (array) $entry->rewards;
        $entry->save();
        $now = $entry->excluded ? [] : $k->rewards($audit, $entry);
        if ($now && $now !== $before) {
            GameDb::transaction(fn () => self::reward($k, $audit, $entry));
        }
    }

    // ---- reports --------------------------------------------------------------------------------

    /** Is this entry the user's (their character, or a clan they won reputation for)? */
    public static function belongsTo(SeasonEntry $entry, User $user): bool
    {
        return (int) $entry->user_id === (int) $user->id && $entry->subject_type === 'character'
            || GameDb::table('season_entry_users')->where('entry_id', $entry->id)->where('user_id', $user->id)->exists();
    }

    /** The user's entries in these checks, with findings and appeals. @return Collection<int, SeasonEntry> */
    public static function entriesOf(User $user, Collection $audits): Collection
    {
        $clanEntries = GameDb::table('season_entry_users')->where('user_id', $user->id)->pluck('entry_id');

        return SeasonEntry::whereIn('audit_id', $audits->pluck('id'))
            ->where(fn ($q) => $q->where(fn ($q) => $q->where('subject_type', 'character')->where('user_id', $user->id))->orWhereIn('id', $clanEntries))
            ->with(['findings' => fn ($q) => $q->orderBy('id'), 'appeals' => fn ($q) => $q->where('user_id', $user->id)])
            ->orderBy('frozen_rank')->get();
    }

    /** "500 tokens, 2,000,000 gold, 3 items" for a reward list. */
    public static function rewardText(array $rewards): string
    {
        $sum = ['token' => 0, 'gold' => 0];
        $items = 0;
        foreach ($rewards as $r) {
            if (preg_match('/^(token|gold)_?(\d+)$/', (string) $r, $m)) {
                $sum[$m[1]] += (int) $m[2];
            } else {
                $items++;
            }
        }

        return implode(', ', array_filter([
            $sum['token'] ? number_format($sum['token']) . ' tokens' : null,
            $sum['gold'] ? number_format($sum['gold']) . ' gold' : null,
            $items ? $items . ($items === 1 ? ' item' : ' items') : null,
        ]));
    }

    /** What a rule is called in a report. */
    public static function ruleTitle(string $key): string
    {
        foreach (Kind::ALL as $class) {
            foreach ((new $class())->rules() as $rule) {
                if ($rule::KEY === $key) {
                    return $rule::title();
                }
            }
        }

        return $key;
    }

    public static function newsKey(SeasonAudit $audit, string $step): string
    {
        return EventAnnouncer::SERVER . ":season:{$audit->kind}:{$audit->ref}:{$step}";
    }
}
