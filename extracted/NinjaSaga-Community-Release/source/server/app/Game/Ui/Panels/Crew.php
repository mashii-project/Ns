<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Crew\Castles;
use App\Game\Crew\Crews;
use App\Game\Crew\CrewSeason;
use App\Game\Crew\MiniGame;
use App\Game\Crew\Pool;
use App\Game\Crew\SeasonEnd;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;

/**
 * Crew: Ninja Sage's crew screens (CrewCreate, CrewVillage, CrewHall, CrewBattle, CrewMiniGame,
 * CrewShop) on 3.3's Crew building (GjUi "crew"). Views and actions are Ninja Sage's crew calls
 * (id.ninjasage.Crew); the rules live in App\Game\Crew (docs/ninja-sage-port/CREW.md).
 * Views: ns (everything a screen opens with), crews[search], requests, members, history, castles,
 * castle<id>, ranks<id>, defenders<id>, attackers, last (the Phase 1 battle just fought), recovery<id>,
 * previous, standings, shop, minigame.
 */
class Crew extends Panel
{
    public function title(): string
    {
        return 'Crew';
    }

    public function available(): bool
    {
        return (bool) Crews::cfg('enabled');
    }

    private function open(): bool
    {
        return (int) $this->c->level >= (int) Crews::cfg('min_level');
    }

    private function myCrew(): ?object
    {
        return Crews::crewOf($this->c);
    }

    public function view(string $tab): array
    {
        if (!$this->open()) {
            return ['ns' => ['open' => false, 'min_level' => (int) Crews::cfg('min_level')]];
        }
        $crew = $this->myCrew();
        $ns = match (true) {
            $tab === '' || $tab === 'ns' => $this->state($crew),
            str_starts_with($tab, 'crews') => ['crews' => Crews::available($this->c, substr($tab, 5))],
            $tab === 'requests' => ['requests' => $crew ? Crews::requests((int) $crew->id) : []],
            $tab === 'members' => ['members' => $crew ? Crews::members((int) $crew->id) : []],
            $tab === 'history' => ['histories' => $crew ? Crews::historyText((int) $crew->id) : ''],
            $tab === 'castles' => ['castles' => Castles::list(), 'a' => $this->notice()],
            (bool) preg_match('/^castle(\d{1,9})$/', $tab, $m) => ['castles' => Castles::list((int) $m[1])],
            (bool) preg_match('/^ranks(\d{1,9})$/', $tab, $m) => ['ranks' => Castles::ranks((int) $m[1])],
            (bool) preg_match('/^defenders(\d{1,9})$/', $tab, $m) => ['defenders' => Castles::defenders($this->c, (int) $m[1])],
            $tab === 'attackers' => ['members' => Castles::attackers($this->c)],
            $tab === 'last' => ['last' => Castles::lastFight($this->c)],
            $tab === 'standings' => ['standings' => $this->standings()],
            (bool) preg_match('/^recovery(\d{1,9})$/', $tab, $m) => Castles::recovery($this->c, (int) $m[1]),
            $tab === 'previous' => ['previous' => SeasonEnd::previous()],
            $tab === 'shop' => $this->shop(),
            $tab === 'minigame' => MiniGame::state($this->c),
            default => throw new GameError('Invalid request.'),
        };

        return ['ns' => $ns];
    }

    /** What every crew screen opens with (Ninja Sage: season, player/crew, GameData "crew"). */
    private function state(?object $crew): array
    {
        $s = CrewSeason::now();
        $data = Crews::data();
        $invites = GameDb::table(Crews::REQUESTS)->where(['character_id' => $this->c->id, 'kind' => 'invite'])->count();

        return [
            'open' => true, 'crew_open' => CrewSeason::open(), 'season' => $s['number'], 'phase' => $s['phase'], 'phase_name' => CrewSeason::label($s['phase']),
            'timestamp' => $s['left'], 'me' => (int) $this->c->id,
            'crew' => $crew ? Crews::crewData($crew) : null, 'char' => Crews::charData($this->c),
            'tokens' => Wallet::tokens((int) $this->user->id), 'gold' => (int) $this->c->gold,
            'rolls' => $this->count((string) Crews::cfg('roll')), 'gourds' => $this->count((string) Crews::cfg('gourd')),
            'pool' => Pool::grown(), 'pool_base' => Pool::base(), 'invites' => $invites,
            'data' => ['buildings' => $data['buildings'], 'castles' => $data['castles'], 'token_pool' => $data['token_pool'],
                'rewards' => $this->genders($data['rewards']), 'minigame_rewards' => $data['minigame_rewards'],
                'boss_levels' => array_map('intval', (array) ($data['bosses'][0]['levels'] ?? [0, 5]))],
            'prices' => ['create' => (int) Crews::cfg('create_tokens'), 'rename' => (int) Crews::cfg('rename_tokens'),
                'refill' => (int) Crews::cfg('stamina.refill_tokens'), 'refill_amount' => (int) Crews::cfg('stamina.refill'),
                'upgrade' => (int) Crews::cfg('stamina.upgrade_tokens'), 'upgrade_amount' => (int) Crews::cfg('stamina.upgrade'),
                'max_stamina' => (int) Crews::cfg('stamina.top'), 'stamina_cost' => (int) Crews::cfg('stamina.cost'),
                'regen' => (int) Crews::cfg('stamina.regen') + Crews::building($crew, 'training_centre'),
                'members_top' => (int) Crews::cfg('members.top'), 'members_step' => (int) Crews::cfg('members.step'),
                'members_token' => (int) Crews::cfg('members.token_each'), 'recover' => Crews::cfg('recover')],
        ];
    }

    /** The phase rewards in the ninja's own version of clothing. */
    private function genders(array $rewards): array
    {
        return array_map(fn ($list) => array_map(fn ($id) => preg_match('/^(set|hair)\d+$/', $id) ? (GameData::forGender($id, (int) $this->c->gender) ?? $id) : $id, (array) $list), $rewards);
    }

    private function count(string $code): int
    {
        $p = Inventory::parse($code);

        return $p ? $this->c->inventory()->count($p[0], $p[1]) : 0;
    }

    /** The battle screen's notice line (Ninja Sage "a"): the phase and its time left. */
    private function notice(): string
    {
        $s = CrewSeason::now();

        return match ($s['phase']) {
            CrewSeason::PREPARATION => 'Phase 1 starts in ' . self::timeLeft($s['left']) . '. Gather your crew!',
            1 => 'Phase 1: fight the castle foes! ' . self::timeLeft($s['left']) . ' left.',
            2 => 'Phase 2: take the castles! ' . self::timeLeft($s['left']) . ' left.',
            default => 'The season is over. Rewards are on their way.',
        };
    }

    private static function timeLeft(int $s): string
    {
        return $s >= 86400 ? intdiv($s, 86400) . 'd ' . intdiv($s % 86400, 3600) . 'h' : intdiv($s, 3600) . 'h ' . intdiv($s % 3600, 60) . 'm';
    }

    /** The season's top 10 crews (the village's leaderboard button). */
    private function standings(): array
    {
        $out = [];
        foreach (array_slice(\App\Game\Crew\Ranking::scores(), 0, 10, true) as $id => $s) {
            $out[] = ['rank' => count($out) + 1, 'id' => (int) $id, 'name' => (string) (Crews::crew((int) $id)->name ?? '?'),
                'castles' => (int) $s['castles'], 'merit' => (int) $s['merit']];
        }

        return $out;
    }

    /** Crew Shop: Ninja Sage's crew items and 3.3's own, for merit. */
    private function shop(): array
    {
        $items = [];
        foreach ((array) Crews::data()['shop'] as $i => $s) {
            $look = preg_match('/^(set|hair)\d+$/', $s['item']) ? (GameData::forGender($s['item'], (int) $this->c->gender) ?? $s['item']) : $s['item'];
            [$cat, $num] = Inventory::parse($look) ?? ['', 0];
            $d = GameData::weapon($look) ?? GameData::backItem($look) ?? GameData::hair($look) ?? GameData::accessory($look)
                ?? GameData::item($look) ?? GameData::bodySet($look, (int) $this->c->gender) ?? [];
            $items[] = ['i' => $i, 'item' => $look, 'merit' => (int) $s['merit'], 'cat' => $cat, 'name' => (string) ($d['name'] ?? $look),
                'level' => max(1, (int) ($d['level'] ?? 1)), 'owned' => $cat !== '' ? $this->c->inventory()->count($cat, $num) : 0];
        }

        return ['merit' => (int) Crews::char($this->c)->merit, 'items' => $items];
    }

    public function act(string $action, string $arg): array
    {
        if (!$this->open()) {
            throw new GameError('You have to be Lv' . (int) Crews::cfg('min_level') . ' or above to enter.');
        }
        if (!CrewSeason::open() && !in_array($action, ['quit'], true)) {
            throw new GameError('The results are being calculated. Stay tuned for the next season!');
        }
        $n = fn () => preg_match('/^[1-9]\d{0,9}$/', $arg) ? (int) $arg : throw new GameError('Invalid request.');

        return match ($action) {
            'request' => ['message' => Crews::request($this->c, $n())],
            'accept' => ['message' => Crews::accept($this->c, $n())],
            'reject' => ['message' => Crews::reject($this->c, $n()) . ' request(s) rejected.'],
            'rejectall' => ['message' => Crews::reject($this->c, null) . ' request(s) rejected.'],
            'invite' => ['message' => Crews::invite($this->c, $n())],
            'kick' => ['message' => Crews::kick($this->c, $n())],
            'elder' => ['message' => Crews::promoteElder($this->c, $n())],
            'master' => ['message' => Crews::switchMaster($this->c, $n())],
            'quit' => ['message' => Crews::quit($this->c)],
            'donategold' => ['spent' => true, 'client' => Crews::donate($this->c, 'gold', $n())],
            'donatetoken' => ['spent' => true, 'client' => Crews::donate($this->c, 'tokens', $n())],
            'upgrade' => ['message' => Crews::upgrade($this->c, preg_match('/^crew_[a-z_]{4,20}$/', $arg) ? $arg : throw new GameError('Invalid request.'))],
            'slots' => ['message' => 'Member slots: ' . Crews::addSlots($this->c) . '.'],
            'refill' => $this->refill(),
            'maxstamina' => ['spent' => true, 'message' => 'Your max stamina is now ' . Crews::upgradeMaxStamina($this->c) . '.'],
            'fight' => ['battle' => Castles::fight($this->c, $n())],
            'attack' => ['client' => Castles::attack($this->c, $n())],
            'role' => ['message' => Castles::switchRole($this->c) === Crews::DEFENDER ? 'You defend your crew\'s castles now.' : 'You attack castles now.'],
            'recover' => $this->recover($arg),
            'buy' => $this->buy($arg),
            'mgstart' => ['client' => MiniGame::start($this->c)],
            'mgfinish' => MiniGame::finish($this->c, $arg),
            'mgbuy' => ['spent' => true, 'client' => MiniGame::buy($this->c, $arg === '2' ? '2' : '1')],
            default => throw new GameError('Invalid request.'),
        };
    }

    /** Free text: the crew's name (create, rename) and announcement (GjUi.say). */
    public function say(string $action, string $text): array
    {
        if (!$this->open()) {
            throw new GameError('You have to be Lv' . (int) Crews::cfg('min_level') . ' or above to enter.');
        }
        if (!CrewSeason::open()) {
            throw new GameError('The results are being calculated. Stay tuned for the next season!');
        }

        return match ($action) {
            'create' => ['spent' => true, 'message' => 'Your crew is ready! (ID ' . Crews::create($this->c, $text) . ')'],
            'rename' => ['message' => Crews::rename($this->c, $text)],
            'announce' => ['client' => ['announcement' => Crews::announce($this->c, $text)], 'message' => 'Announcement saved.'],
            default => throw new GameError('Invalid request.'),
        };
    }

    private function refill(): array
    {
        $r = Crews::refill($this->c);

        return ['spent' => $r['currency_type'] === 1, 'client' => ['data' => $r],
            'message' => match ($r['currency_type']) {
                2 => "+{$r['restored_stamina']} stamina for a Golden Stamina Roll.",
                1 => "+{$r['restored_stamina']} stamina for {$r['currency_used']} tokens.",
                default => 'Stamina is full.',
            }];
    }

    /** "<castle>-<1 free | 2 gourd | 3 tokens>" */
    private function recover(string $arg): array
    {
        if (!preg_match('/^([1-9]\d{0,9})-([123])$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        $r = Castles::recover($this->c, (int) $m[1], (int) $m[2]);

        return ['spent' => (int) $m[2] === 3, 'client' => $r, 'message' => "The wall got +{$r['a']} life."];
    }

    /** Crew Shop: "<index>-<quantity>" for merit. */
    private function buy(string $arg): array
    {
        if (!preg_match('/^(\d{1,3})-([1-9]\d?)$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        $s = ((array) Crews::data()['shop'])[(int) $m[1]] ?? throw new GameError('This item is not sold here.');
        $qty = (int) $m[2];
        $code = preg_match('/^(set|hair)\d+$/', $s['item']) ? (GameData::forGender($s['item'], (int) $this->c->gender) ?? $s['item']) : $s['item'];
        [$cat, $num] = Inventory::parse($code) ?? throw new GameError('This item is not sold here.');
        if (!in_array($cat, ['item', 'material', 'currency', 'essence', 'weapon'], true)) {
            $qty = 1;
            if ($this->c->inventory()->has($cat, $num)) {
                throw new GameError('You already own this.');
            }
        }
        $cap = ['item939' => 50, 'item941' => 30][$code] ?? 0;   // 3.3's "Item Maximum"
        if ($cap > 0 && $this->c->inventory()->count($cat, $num) + $qty > $cap) {
            throw new GameError("You can hold at most $cap of these.");
        }
        $price = (int) $s['merit'] * $qty;
        $row = Crews::char($this->c, true);
        if ((int) $row->merit < $price) {
            throw new GameError('Not enough merit. Earn merit in crew battles.');
        }
        GameDb::table(Crews::CHARS)->where('character_id', $this->c->id)->update(['merit' => (int) $row->merit - $price, 'updated_at' => now()]);
        Ledger::record($this->c, 'crew.shop', 0, 0, [$code . 'x' . $qty . '@' . $price]);
        $granted = Rewards::grant($this->c, [$qty > 1 ? $code . '_' . $qty : $code], 'crew.shop');

        return ['granted' => $granted, 'client' => ['merit' => (int) $row->merit - $price]];
    }
}
