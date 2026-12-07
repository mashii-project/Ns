<?php

namespace App\Game\Crew;

use App\Game\Amf\GameError;
use App\Game\Services\ClanManagementService;
use App\Game\Services\MailService;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Wallet;
use App\Models\Character;
use Carbon\CarbonImmutable;

/**
 * Crews (docs/ninja-sage-port/CREW.md): creating, joining (requests and invitations), the members
 * (master, one elder, members), donations into the crew's gold and tokens, its buildings and
 * member slots, renaming, the announcement and history, and each ninja's crew war state (stamina,
 * merit). Every change runs inside GjUiService's transaction; rows that change are locked.
 * Member stats (damage, boss kills, merit earned, donations) count for the current season only.
 */
final class Crews
{
    public const CREWS = 'gj_crews';

    public const MEMBERS = 'gj_crew_members';

    public const CHARS = 'gj_crew_chars';

    public const REQUESTS = 'gj_crew_requests';

    public const HISTORY = 'gj_crew_history';

    /** Phase 2 roles, as Ninja Sage's screens draw them (status frame 1 defender, 2 attacker). */
    public const DEFENDER = 1;

    public const ATTACKER = 2;

    public static function cfg(string $key): mixed
    {
        return config('game.crew.' . $key);
    }

    /** gamedata ns/crew.json (tools/ninjasage/port_crew.py). */
    public static function data(): array
    {
        static $data = null;

        return $data ??= (array) json_decode((string) @file_get_contents(GameData::dir() . '/ns/crew.json'), true);
    }

    // ---- reading -------------------------------------------------------------------------

    public static function member(int $characterId, bool $lock = false): ?object
    {
        $q = GameDb::table(self::MEMBERS)->where('character_id', $characterId);

        return ($lock ? $q->lockForUpdate() : $q)->first();
    }

    public static function crew(int $crewId, bool $lock = false): ?object
    {
        $q = GameDb::table(self::CREWS)->where('id', $crewId);

        return ($lock ? $q->lockForUpdate() : $q)->first();
    }

    public static function crewOf(Character $c): ?object
    {
        $m = self::member((int) $c->id);

        return $m ? self::crew((int) $m->crew_id) : null;
    }

    public static function count(int $crewId): int
    {
        return GameDb::table(self::MEMBERS)->where('crew_id', $crewId)->count();
    }

    /** A building's level-based amount (Kushi Dango, Tea House, Bath House, Training Centre). */
    public static function building(?object $crew, string $key): int
    {
        $b = self::data()['buildings'][$key] ?? null;

        return $crew && $b ? (int) ($b['amount'][(int) $crew->{$key}] ?? 0) : 0;
    }

    /** Ninja Sage's crew object (player/crew): what CrewVillage, CrewHall and CrewBattle read. */
    public static function crewData(object $crew): array
    {
        $names = Character::whereIn('id', array_filter([(int) $crew->master_id, (int) ($crew->elder_id ?? 0)]))->pluck('name', 'id');

        return [
            'id' => (int) $crew->id, 'name' => (string) $crew->name,
            'master_id' => (int) $crew->master_id, 'elder_id' => (int) ($crew->elder_id ?? 0),
            'master_name' => (string) ($names[$crew->master_id] ?? ''), 'elder_name' => (string) ($names[$crew->elder_id ?? 0] ?? ''),
            'members' => self::count((int) $crew->id), 'max_members' => (int) $crew->max_members,
            'golds' => (int) $crew->golds, 'tokens' => (int) $crew->tokens,
            'kushi_dango' => (int) $crew->kushi_dango, 'tea_house' => (int) $crew->tea_house,
            'bath_house' => (int) $crew->bath_house, 'training_centre' => (int) $crew->training_centre,
            'announcement' => (string) ($crew->announcement ?? ''),
        ];
    }

    /** Season stats of a member row (zeros when the row's stats belong to an older season). */
    public static function stats(object $m): array
    {
        $now = (int) $m->season === CrewSeason::number();

        return [
            'damage' => $now ? (int) $m->damage : 0, 'boss_kill' => $now ? (int) $m->boss_kill : 0,
            'merit_earned' => $now ? (int) $m->merit_earned : 0, 'gold_donated' => $now ? (int) $m->gold_donated : 0,
            'token_donated' => $now ? (int) $m->token_donated : 0,
        ];
    }

    /** Adds to a member's season stats (resets them first when the season changed). */
    public static function addStats(int $characterId, array $add): void
    {
        $season = CrewSeason::number();
        $m = self::member($characterId, true);
        if (!$m) {
            return;
        }
        $base = (int) $m->season === $season ? self::stats($m) : array_fill_keys(['damage', 'boss_kill', 'merit_earned', 'gold_donated', 'token_donated'], 0);
        $row = ['season' => $season, 'updated_at' => now()];
        foreach ($base as $k => $v) {
            $row[$k] = $v + max(0, (int) ($add[$k] ?? 0));
        }
        GameDb::table(self::MEMBERS)->where('id', $m->id)->update($row);
    }

    // ---- a ninja's crew war state: stamina and merit -------------------------------------

    /** The ninja's state with stamina regenerated (every 30 minutes: regen + Training Centre). */
    public static function char(Character $c, bool $lock = false): object
    {
        GameDb::table(self::CHARS)->insertOrIgnore(['character_id' => $c->id, 'stamina' => (int) self::cfg('stamina.max'),
            'max_stamina' => (int) self::cfg('stamina.max'), 'stamina_at' => now(), 'created_at' => now(), 'updated_at' => now()]);
        $q = GameDb::table(self::CHARS)->where('character_id', $c->id);
        $row = ($lock ? $q->lockForUpdate() : $q)->first();
        $at = $row->stamina_at ? CarbonImmutable::parse($row->stamina_at) : CarbonImmutable::now();
        $ticks = intdiv(max(0, (int) $at->diffInSeconds(now(), false)), 1800);
        if ($ticks > 0) {
            $gain = $ticks * ((int) self::cfg('stamina.regen') + self::building(self::crewOf($c), 'training_centre'));
            $row->stamina = min((int) $row->max_stamina, (int) $row->stamina + $gain);
            $row->stamina_at = $at->addSeconds($ticks * 1800)->toDateTimeString();
            GameDb::table(self::CHARS)->where('character_id', $c->id)->update(['stamina' => $row->stamina, 'stamina_at' => $row->stamina_at, 'updated_at' => now()]);
        }

        return $row;
    }

    /** Ninja Sage's char object: stamina, max_stamina, merit, role, role_limit_at (text, "" when free). */
    public static function charData(Character $c): array
    {
        $row = self::char($c);
        $m = self::member((int) $c->id);
        $limit = $row->role_limit_at && now()->lessThan($row->role_limit_at) ? self::wait(CarbonImmutable::parse($row->role_limit_at)) : '';

        return ['stamina' => (int) $row->stamina, 'max_stamina' => (int) $row->max_stamina, 'merit' => (int) $row->merit,
            'role' => (int) ($m->role ?? self::ATTACKER), 'role_limit_at' => $limit];
    }

    /** "1h 20m" until $at. */
    public static function wait(CarbonImmutable $at): string
    {
        $s = max(0, (int) now()->diffInSeconds($at, false));

        return $s >= 3600 ? intdiv($s, 3600) . 'h ' . intdiv($s % 3600, 60) . 'm' : max(1, intdiv($s, 60)) . 'm';
    }

    public static function useStamina(Character $c, int $n): int
    {
        $row = self::char($c, true);
        if ((int) $row->stamina < $n) {
            throw GameError::reply(['status' => 0, 'error' => 'Stamina is not enough.', 'code' => 402]);   // the screen opens the stamina box
        }
        GameDb::table(self::CHARS)->where('character_id', $c->id)->update(['stamina' => (int) $row->stamina - $n, 'updated_at' => now()]);

        return (int) $row->stamina - $n;
    }

    public static function addMerit(Character $c, int $n): void
    {
        if ($n > 0) {
            self::char($c, true);
            GameDb::table(self::CHARS)->where('character_id', $c->id)->increment('merit', $n, ['updated_at' => now()]);
        }
    }

    /** player/stamina/refill: +50 stamina for a Golden Stamina Roll, else for tokens. */
    public static function refill(Character $c): array
    {
        $row = self::char($c, true);
        if ((int) $row->stamina >= (int) $row->max_stamina) {
            return ['currency_type' => 0, 'currency_used' => 0, 'currency_remaining' => 0, 'restored_stamina' => 0];
        }
        $add = min((int) self::cfg('stamina.refill'), (int) $row->max_stamina - (int) $row->stamina);
        $roll = (string) self::cfg('roll');
        [$cat, $id] = \App\Game\Support\Inventory::parse($roll) ?? ['', 0];
        $inv = $c->inventory();
        if ($cat !== '' && $inv->count($cat, $id) > 0) {
            $inv->remove($cat, $id);
            $type = 2;
            $used = 1;
            $left = $inv->count($cat, $id);
        } else {
            $price = (int) self::cfg('stamina.refill_tokens');
            Wallet::spend($c, 0, $price, 'crew.stamina');
            Pool::spent($price);
            $type = 1;
            $used = $price;
            $left = Wallet::tokens((int) $c->user_id);
        }
        GameDb::table(self::CHARS)->where('character_id', $c->id)->update(['stamina' => (int) $row->stamina + $add, 'updated_at' => now()]);

        return ['currency_type' => $type, 'currency_used' => $used, 'currency_remaining' => $left, 'restored_stamina' => $add];
    }

    /** player/stamina/upgrade-max: +50 max stamina for 500 tokens, up to 200. */
    public static function upgradeMaxStamina(Character $c): int
    {
        $row = self::char($c, true);
        $top = (int) self::cfg('stamina.top');
        if ((int) $row->max_stamina >= $top) {
            throw new GameError("Your max stamina is already $top.");
        }
        $price = (int) self::cfg('stamina.upgrade_tokens');
        Wallet::spend($c, 0, $price, 'crew.max_stamina');
        Pool::spent($price);
        $max = min($top, (int) $row->max_stamina + (int) self::cfg('stamina.upgrade'));
        GameDb::table(self::CHARS)->where('character_id', $c->id)->update(['max_stamina' => $max, 'updated_at' => now()]);

        return $max;
    }

    // ---- crews: create, join, leave ----------------------------------------------------------

    private static function canJoin(Character $c): void
    {
        if ((int) $c->level < (int) self::cfg('min_level')) {
            throw new GameError('You have to be Lv' . (int) self::cfg('min_level') . ' or above.');
        }
        if (self::member((int) $c->id)) {
            throw new GameError('You are already in a crew.');
        }
        $left = self::char($c)->left_at;
        if ($left && now()->lessThan(CarbonImmutable::parse($left)->addHours((int) self::cfg('rejoin_hours')))) {
            throw new GameError('You left a crew not long ago. You can join again in ' . self::wait(CarbonImmutable::parse($left)->addHours((int) self::cfg('rejoin_hours'))) . '.');
        }
    }

    public static function cleanName(string $raw): string
    {
        $name = ClanManagementService::cleanName($raw, 16);
        if ($name === null || mb_strlen($name) < 3) {
            throw new GameError('A crew name has 3 to 16 letters or digits.');
        }

        return $name;
    }

    public static function create(Character $c, string $rawName): int
    {
        self::canJoin($c);
        $name = self::cleanName($rawName);
        if (GameDb::table(self::CREWS)->where('name', $name)->exists()) {
            throw new GameError('This crew name is taken.');
        }
        Wallet::spend($c, 0, (int) self::cfg('create_tokens'), 'crew.create');
        $id = (int) GameDb::table(self::CREWS)->insertGetId(['name' => $name, 'master_id' => $c->id, 'max_members' => (int) self::cfg('members.start'),
            'created_at' => now(), 'updated_at' => now()]);
        self::addMember($id, $c);
        self::history($id, "{$c->name} created the crew.");
        Ledger::record($c, 'crew.create', 0, -(int) self::cfg('create_tokens'), ['crew' . $id]);

        return $id;
    }

    private static function addMember(int $crewId, Character $c): void
    {
        GameDb::table(self::MEMBERS)->insert(['crew_id' => $crewId, 'character_id' => $c->id, 'user_id' => $c->user_id, 'role' => self::ATTACKER,
            'season' => CrewSeason::number(), 'joined_at' => now(), 'created_at' => now(), 'updated_at' => now()]);
        GameDb::table(self::REQUESTS)->where('character_id', $c->id)->delete();
    }

    /** player/request/{crew}: a join request; an invitation from that crew lets the ninja in at once. */
    public static function request(Character $c, int $crewId): string
    {
        self::canJoin($c);
        $crew = self::crew($crewId, true) ?? throw new GameError('This crew does not exist.');
        if (self::count($crewId) >= (int) $crew->max_members) {
            throw new GameError('This crew is full.');
        }
        $invite = GameDb::table(self::REQUESTS)->where(['crew_id' => $crewId, 'character_id' => $c->id, 'kind' => 'invite'])->exists();
        if ($invite) {
            self::addMember($crewId, $c);
            self::history($crewId, "{$c->name} joined the crew.");

            return "You joined {$crew->name}!";
        }
        if (GameDb::table(self::REQUESTS)->where(['crew_id' => $crewId, 'character_id' => $c->id])->exists()) {
            return 'You already asked to join this crew. Wait for its master or elder.';
        }
        if (GameDb::table(self::REQUESTS)->where(['character_id' => $c->id, 'kind' => 'request'])->count() >= (int) self::cfg('requests')) {
            throw new GameError('You have too many requests open. Wait for an answer first.');
        }
        GameDb::table(self::REQUESTS)->insert(['crew_id' => $crewId, 'character_id' => $c->id, 'kind' => 'request', 'created_at' => now()]);

        return 'Your request was sent to ' . $crew->name . '.';
    }

    /** The officers: the master and the elder. */
    public static function officer(Character $c, bool $masterOnly = false): object
    {
        $m = self::member((int) $c->id) ?? throw new GameError('You are not in a crew.');
        $crew = self::crew((int) $m->crew_id, true);
        $isMaster = (int) $crew->master_id === (int) $c->id;
        if (!$isMaster && ($masterOnly || (int) ($crew->elder_id ?? 0) !== (int) $c->id)) {
            throw new GameError($masterOnly ? 'Only the crew master can do this.' : 'Only the crew master or elder can do this.');
        }

        return $crew;
    }

    public static function accept(Character $by, int $charId): string
    {
        $crew = self::officer($by);
        $req = GameDb::table(self::REQUESTS)->where(['crew_id' => $crew->id, 'character_id' => $charId, 'kind' => 'request'])->first()
            ?? throw new GameError('This request is gone.');
        $who = Character::find($charId);
        if (!$who || self::member($charId)) {
            GameDb::table(self::REQUESTS)->where('id', $req->id)->delete();
            throw new GameError('This ninja joined another crew.');
        }
        if (self::count((int) $crew->id) >= (int) $crew->max_members) {
            throw new GameError('Your crew is full. Add member slots in Crew Management.');
        }
        self::addMember((int) $crew->id, $who);
        self::history((int) $crew->id, "{$who->name} joined the crew.");
        MailService::send($who, 'Crew: welcome', "You are now a member of {$crew->name}. Open the Crew building to fight with your crew!", []);

        return "{$who->name} joined the crew.";
    }

    public static function reject(Character $by, ?int $charId): int
    {
        $crew = self::officer($by);
        $q = GameDb::table(self::REQUESTS)->where(['crew_id' => $crew->id, 'kind' => 'request']);

        return $charId === null ? $q->delete() : $q->where('character_id', $charId)->delete();
    }

    /** request/{char}/invite: the ninja can join at once from the Crew building. */
    public static function invite(Character $by, int $charId): string
    {
        $crew = self::officer($by);
        $who = Character::find($charId) ?? throw new GameError('There is no ninja with this ID.');
        if ((int) $who->level < (int) self::cfg('min_level')) {
            throw new GameError("{$who->name} is below Lv" . (int) self::cfg('min_level') . '.');
        }
        if (self::member($charId)) {
            throw new GameError("{$who->name} is already in a crew.");
        }
        GameDb::table(self::REQUESTS)->updateOrInsert(['crew_id' => $crew->id, 'character_id' => $charId], ['kind' => 'invite', 'created_at' => now()]);
        MailService::send($who, 'Crew: invitation', "{$by->name} invites you to the crew {$crew->name} (ID {$crew->id}). Open the Crew building and join it from the crew list.", []);

        return "{$who->name} is invited.";
    }

    private static function removeMember(object $crew, int $charId, string $line): void
    {
        GameDb::table(self::MEMBERS)->where('character_id', $charId)->delete();
        if ((int) ($crew->elder_id ?? 0) === $charId) {
            GameDb::table(self::CREWS)->where('id', $crew->id)->update(['elder_id' => null, 'updated_at' => now()]);
        }
        GameDb::table(self::CHARS)->where('character_id', $charId)->update(['left_at' => now(), 'updated_at' => now()]);
        self::history((int) $crew->id, $line);
    }

    public static function kick(Character $by, int $charId): string
    {
        $crew = self::officer($by);
        $target = self::member($charId);
        if (!$target || (int) $target->crew_id !== (int) $crew->id) {
            throw new GameError('This ninja is not in your crew.');
        }
        if ($charId === (int) $crew->master_id || $charId === (int) $by->id) {
            throw new GameError('You cannot kick this member.');
        }
        if ((int) $crew->master_id !== (int) $by->id && $charId === (int) ($crew->elder_id ?? 0)) {
            throw new GameError('Only the crew master can kick the elder.');
        }
        $who = Character::find($charId);
        self::char($who ?? $by);   // the row exists for left_at
        self::removeMember($crew, $charId, ($who->name ?? 'A member') . " was kicked by {$by->name}.");
        if ($who) {
            MailService::send($who, 'Crew: removed', "You were removed from the crew {$crew->name}.", []);
        }

        return ($who->name ?? 'The member') . ' was kicked.';
    }

    public static function promoteElder(Character $by, int $charId): string
    {
        $crew = self::officer($by, true);
        $target = self::member($charId);
        if (!$target || (int) $target->crew_id !== (int) $crew->id || $charId === (int) $by->id) {
            throw new GameError('Choose another member of your crew.');
        }
        GameDb::table(self::CREWS)->where('id', $crew->id)->update(['elder_id' => $charId, 'updated_at' => now()]);
        $name = (string) (Character::find($charId)->name ?? 'A member');
        self::history((int) $crew->id, "$name is the new elder.");

        return "$name is the new elder.";
    }

    public static function switchMaster(Character $by, int $charId): string
    {
        $crew = self::officer($by, true);
        $target = self::member($charId);
        if (!$target || (int) $target->crew_id !== (int) $crew->id || $charId === (int) $by->id) {
            throw new GameError('Choose another member of your crew.');
        }
        GameDb::table(self::CREWS)->where('id', $crew->id)->update(['master_id' => $charId,
            'elder_id' => (int) ($crew->elder_id ?? 0) === $charId ? null : $crew->elder_id, 'updated_at' => now()]);
        $name = (string) (Character::find($charId)->name ?? 'A member');
        self::history((int) $crew->id, "$name is the new crew master.");

        return "$name is the new crew master.";
    }

    /**
     * player/quit: a member leaves; the master's quit disbands the crew (Ninja Sage: "Type DISBAND"):
     * every member is out (only the master waits to join again), its castles are free.
     */
    public static function quit(Character $c): string
    {
        $m = self::member((int) $c->id, true) ?? throw new GameError('You are not in a crew.');
        $crew = self::crew((int) $m->crew_id, true);
        self::char($c);
        if ((int) $crew->master_id !== (int) $c->id) {
            self::removeMember($crew, (int) $c->id, "{$c->name} left the crew.");

            return "You left {$crew->name}.";
        }
        foreach (GameDb::table(self::MEMBERS)->where('crew_id', $crew->id)->where('character_id', '!=', $c->id)->pluck('character_id') as $id) {
            MailService::send((int) $id, 'Crew: disbanded', "{$c->name} disbanded the crew {$crew->name}. You can join or create another crew at the Crew building.", []);
        }
        GameDb::table(self::MEMBERS)->where('crew_id', $crew->id)->delete();
        GameDb::table(self::CHARS)->where('character_id', $c->id)->update(['left_at' => now(), 'updated_at' => now()]);
        GameDb::table(self::REQUESTS)->where('crew_id', $crew->id)->delete();
        GameDb::table(Castles::TABLE)->where('owner_crew_id', $crew->id)->update(['owner_crew_id' => null, 'updated_at' => now()]);
        GameDb::table(self::CREWS)->where('id', $crew->id)->delete();
        Ledger::record($c, 'crew.disband', 0, 0, ['crew' . $crew->id]);

        return "The crew {$crew->name} is disbanded.";
    }

    // ---- staff (admin panel: Classic server > Crews) ---------------------------------------

    /** A new name given by staff (an offensive one, say): no cost, no cooldown; the members read why. */
    public static function staffRename(int $crewId, string $raw, string $reason = ''): string
    {
        return GameDb::transaction(function () use ($crewId, $raw, $reason) {
            $crew = self::crew($crewId, true) ?? throw new GameError('This crew does not exist.');
            $name = self::cleanName($raw);
            if (GameDb::table(self::CREWS)->where('name', $name)->where('id', '!=', $crew->id)->exists()) {
                throw new GameError('This crew name is taken.');
            }
            GameDb::table(self::CREWS)->where('id', $crew->id)->update(['name' => $name, 'updated_at' => now()]);
            self::history((int) $crew->id, "The game staff renamed the crew to $name." . ($reason !== '' ? " Reason: $reason" : ''));

            return $name;
        });
    }

    /** A crew closed by staff: every member gets a mail with the reason; the crew's funds are gone. */
    public static function staffDisband(int $crewId, string $reason = ''): int
    {
        return GameDb::transaction(function () use ($crewId, $reason) {
            $crew = self::crew($crewId, true) ?? throw new GameError('This crew does not exist.');
            $ids = GameDb::table(self::MEMBERS)->where('crew_id', $crew->id)->pluck('character_id')->map(fn ($id) => (int) $id)->all();
            foreach ($ids as $id) {
                MailService::send($id, 'Crew: closed by the game staff', "The game staff closed the crew {$crew->name}."
                    . ($reason !== '' ? " Reason: $reason" : '') . ' You can join or create another crew at the Crew building.', []);
            }
            GameDb::table(self::MEMBERS)->where('crew_id', $crew->id)->delete();
            GameDb::table(self::REQUESTS)->where('crew_id', $crew->id)->delete();
            GameDb::table(Castles::TABLE)->where('owner_crew_id', $crew->id)->update(['owner_crew_id' => null, 'updated_at' => now()]);
            GameDb::table(self::CREWS)->where('id', $crew->id)->delete();

            return count($ids);
        });
    }

    // ---- crew management -------------------------------------------------------------------

    public static function rename(Character $by, string $raw): string
    {
        $crew = self::officer($by, true);
        $name = self::cleanName($raw);
        $days = (int) self::cfg('rename_days');
        if ($crew->renamed_at && now()->lessThan(CarbonImmutable::parse($crew->renamed_at)->addDays($days))) {
            throw new GameError("A crew can be renamed once in $days days.");
        }
        if (now()->greaterThan(CrewSeason::now()['end']->subDays(7))) {
            throw new GameError('Renaming is closed the last 7 days of a season.');
        }
        if (GameDb::table(self::CREWS)->where('name', $name)->where('id', '!=', $crew->id)->exists()) {
            throw new GameError('This crew name is taken.');
        }
        $price = (int) self::cfg('rename_tokens');
        if ((int) $crew->tokens < $price) {
            throw new GameError("Renaming costs $price crew tokens. Members can donate tokens in the Crew Hall.");
        }
        GameDb::table(self::CREWS)->where('id', $crew->id)->update(['name' => $name, 'tokens' => (int) $crew->tokens - $price, 'renamed_at' => now(), 'updated_at' => now()]);
        self::history((int) $crew->id, "{$by->name} renamed the crew to $name.");

        return "The crew is now called $name.";
    }

    public static function announce(Character $by, string $raw): string
    {
        $crew = self::officer($by);
        $text = trim(mb_substr(strip_tags(str_replace("\0", '', $raw)), 0, 300));
        GameDb::table(self::CREWS)->where('id', $crew->id)->update(['announcement' => $text === '' ? null : $text, 'updated_at' => now()]);

        return $text;
    }

    /** player/donate/{n}/golds|tokens into the crew. Returns the player's gold and tokens left. */
    public static function donate(Character $c, string $what, int $n): array
    {
        $m = self::member((int) $c->id, true) ?? throw new GameError('You are not in a crew.');
        $max = (int) self::cfg('donate_max.' . ($what === 'gold' ? 'gold' : 'tokens'));
        if ($n < 1 || $n > $max) {
            throw new GameError('Choose an amount from 1 to ' . number_format($max) . '.');
        }
        $crew = self::crew((int) $m->crew_id, true);
        if ($what === 'gold') {
            Wallet::spend($c, $n, 0, 'crew.donate');
            GameDb::table(self::CREWS)->where('id', $crew->id)->increment('golds', $n, ['updated_at' => now()]);
            self::addStats((int) $c->id, ['gold_donated' => $n]);
        } else {
            Wallet::spend($c, 0, $n, 'crew.donate');
            GameDb::table(self::CREWS)->where('id', $crew->id)->increment('tokens', $n, ['updated_at' => now()]);
            self::addStats((int) $c->id, ['token_donated' => $n]);
        }
        self::history((int) $crew->id, "{$c->name} donated " . number_format($n) . ($what === 'gold' ? ' gold.' : ' tokens.'));
        $c->refresh();

        return ['g' => (int) $c->gold, 't' => Wallet::tokens((int) $c->user_id)];
    }

    /** upgrade/building/{crew_*}: levels 1 and 2 for crew gold, level 3 for crew tokens (Ninja Sage's prices). */
    public static function upgrade(Character $by, string $upgradeId): string
    {
        $crew = self::officer($by);
        $key = preg_replace('/^crew_/', '', $upgradeId);
        $b = self::data()['buildings'][$key] ?? throw new GameError('Invalid request.');
        $level = (int) $crew->{$key};
        if ($level >= count($b['price']) - 1) {
            throw new GameError("{$b['name']} is at its highest level.");
        }
        $price = (int) $b['price'][$level + 1];
        $field = $level + 1 >= 3 ? 'tokens' : 'golds';
        if ((int) $crew->{$field} < $price) {
            throw new GameError("The crew needs " . number_format($price) . ($field === 'tokens' ? ' crew tokens.' : ' crew gold.'));
        }
        GameDb::table(self::CREWS)->where('id', $crew->id)->update([$field => (int) $crew->{$field} - $price, $key => $level + 1, 'updated_at' => now()]);
        self::history((int) $crew->id, "{$by->name} upgraded {$b['name']} to level " . ($level + 1) . '.');

        return "{$b['name']} is now level " . ($level + 1) . '.';
    }

    /** upgrade/max-members: +10 slots up to 40 for (new max x 10) crew tokens. */
    public static function addSlots(Character $by): int
    {
        $crew = self::officer($by);
        $cfg = (array) self::cfg('members');
        $new = min((int) $cfg['top'], (int) $crew->max_members + (int) $cfg['step']);
        if ($new <= (int) $crew->max_members) {
            throw new GameError('Your crew has the most member slots already.');
        }
        $price = $new * (int) $cfg['token_each'];
        if ((int) $crew->tokens < $price) {
            throw new GameError("The crew needs $price crew tokens.");
        }
        GameDb::table(self::CREWS)->where('id', $crew->id)->update(['max_members' => $new, 'tokens' => (int) $crew->tokens - $price, 'updated_at' => now()]);
        self::history((int) $crew->id, "{$by->name} raised the member slots to $new.");

        return $new;
    }

    public static function history(int $crewId, string $text): void
    {
        GameDb::table(self::HISTORY)->insert(['crew_id' => $crewId, 'text' => mb_substr($text, 0, 255), 'created_at' => now()]);
    }

    /** The crew's last lines, newest first, as Ninja Sage shows them ("<br />" between lines). */
    public static function historyText(int $crewId): string
    {
        $tz = config('genjutsu.game_timezone');

        return GameDb::table(self::HISTORY)->where('crew_id', $crewId)->orderByDesc('id')->limit(50)->get()
            ->map(fn ($h) => CarbonImmutable::parse($h->created_at)->setTimezone($tz)->format('d M H:i') . ' ' . e($h->text))->implode('<br />');
    }

    // ---- lists -----------------------------------------------------------------------------

    /** Members for the Crew Hall (season stats). */
    public static function members(int $crewId): array
    {
        $rows = GameDb::table(self::MEMBERS)->where('crew_id', $crewId)->get();
        $chars = Character::whereIn('id', $rows->pluck('character_id'))->get()->keyBy('id');
        $stamina = GameDb::table(self::CHARS)->whereIn('character_id', $rows->pluck('character_id'))->pluck('stamina', 'character_id');
        $crew = self::crew($crewId);
        $out = [];
        foreach ($rows as $m) {
            $c = $chars[$m->character_id] ?? null;
            $role = (int) $crew->master_id === (int) $m->character_id ? 1 : ((int) ($crew->elder_id ?? 0) === (int) $m->character_id ? 2 : 3);
            $out[] = ['char_id' => (int) $m->character_id, 'name' => (string) ($c->name ?? '?'), 'level' => (int) ($c->level ?? 1),
                'role' => $role, 'battle_role' => (int) $m->role, 'stamina' => (int) ($stamina[$m->character_id] ?? self::cfg('stamina.max'))] + self::stats($m);
        }
        usort($out, fn ($a, $b) => [$a['role'], -$a['damage']] <=> [$b['role'], -$b['damage']]);

        return $out;
    }

    public static function requests(int $crewId): array
    {
        $rows = GameDb::table(self::REQUESTS)->where(['crew_id' => $crewId, 'kind' => 'request'])->orderBy('id')->get();
        $chars = Character::whereIn('id', $rows->pluck('character_id'))->get()->keyBy('id');

        return $rows->filter(fn ($r) => isset($chars[$r->character_id]))->map(fn ($r) => ['char_id' => (int) $r->character_id,
            'name' => (string) $chars[$r->character_id]->name, 'level' => (int) $chars[$r->character_id]->level])->values()->all();
    }

    /** request/available: crews with room (and those that invited the ninja first), with their season ranking. */
    public static function available(Character $c, string $search = ''): array
    {
        $q = GameDb::table(self::CREWS);
        if ($search !== '') {
            ctype_digit($search) ? $q->where('id', (int) $search) : $q->where('name', 'like', '%' . str_replace(['%', '_'], ['\%', '\_'], $search) . '%');
        }
        $crews = $q->orderBy('id')->limit(200)->get();
        $counts = GameDb::table(self::MEMBERS)->selectRaw('crew_id, COUNT(*) n')->whereIn('crew_id', $crews->pluck('id'))->groupBy('crew_id')->pluck('n', 'crew_id');
        $invites = GameDb::table(self::REQUESTS)->where(['character_id' => $c->id, 'kind' => 'invite'])->pluck('crew_id')->map(fn ($id) => (int) $id)->all();
        $ranks = Ranking::ranks();
        $out = [];
        foreach ($crews as $crew) {
            $n = (int) ($counts[$crew->id] ?? 0);
            $invited = in_array((int) $crew->id, $invites, true);
            if ($search === '' && $n >= (int) $crew->max_members && !$invited) {
                continue;
            }
            $out[] = ['id' => (int) $crew->id, 'name' => (string) $crew->name, 'members' => $n, 'max_members' => (int) $crew->max_members,
                'ranking' => $ranks[(int) $crew->id] ?? '-', 'invited' => $invited];
        }
        usort($out, fn ($a, $b) => [!$a['invited'], is_int($a['ranking']) ? $a['ranking'] : PHP_INT_MAX, $a['id']]
            <=> [!$b['invited'], is_int($b['ranking']) ? $b['ranking'] : PHP_INT_MAX, $b['id']]);

        return array_slice($out, 0, 60);
    }
}
