<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Crew\Crews;
use App\Game\Services\InviteService;
use App\Game\Services\PetService;
use App\Game\Services\TailPetService;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Ui\Panel;
use App\Models\CharacterPet;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * Redeem Ticket (Ninja Sage RedeemTicket, opened from its Recharge screen; Event Menu > Main Features
 * here): token purchases give tickets (every config game.redeem_ticket.per_tokens tokens bought in
 * the Store, App\Payments\Fulfillment, counted per account); a ticket buys one of the rewards
 * (amounts a ticket in config game.redeem_ticket.rewards). The pet is the Tailed Beast of the week
 * (3.3's nine Bijuu in turn, one ticket); a Dragon Ball package is one colour's seven balls, two each.
 */
class RedeemTicket extends Panel
{
    /** Ninja Sage's five Dragon Ball colours (RedeemTicket.dragonBall / dragonBallTier): the package
     * icon and the first of its seven balls, all 3.3 items. */
    public const DRAGON_BALLS = [[819, 775], [820, 782], [821, 789], [822, 796], [823, 803]];

    /** The items of Ninja Sage's rewards: Onigiri = 3.3's clan Stamina Roll; the crew battle gourd and
     * roll are 3.3's; Moyai Coins are the Daily Gacha's. */
    public const ITEMS = ['onigiri' => 'item824', 'vitality_gourd' => 'item939', 'golden_stamina_roll' => 'item941', 'moyai' => DailyGacha::MOYAI];

    /** The pet popup's words for 3.3's nine Bijuu (their 3.3 data has none or only the name): Ninja
     * Sage's own pet descriptions (game_data pet.json, pet_ichibi ... pet_kyubi), grammar mended. */
    public const PET_TEXTS = [
        146 => 'The legendary gentle rabbit with a blue crystal at the end of its tail that it launches as a spearhead. It uses Lightning Release ninjutsu.',
        141 => 'Nibi is a little purple cat engulfed with flames around its neck. It controls dark energy to attack enemies and to protect its master.',
        131 => 'Sanbi is a turtle with a crab-like shell. It uses Water ninjutsu to attack the target and to defend its master.',
        86 => 'Yobi is a bird with four feathery dark tails. It uses dark chakra and attacks with the eyes on its tails.',
        74 => 'Gobi is a dog with five white tails with black ends. It masters all five basic elements.',
        73 => 'The legendary six-tailed yellow spiky squirrel. It uses Wind and Lightning Release ninjutsu.',
        71 => 'The legendary seven-tailed ferret, a master of Earth Release combos.',
        68 => 'The legendary eight-tailed purple snake with a head on each tail. It uses Lightning Release ninjutsu.',
        65 => 'The legendary nine-tailed demon fox, a master of Fire Release and the Gedo Cannon.',
    ];

    public function title(): string
    {
        return 'Redeem Ticket';
    }

    public function hubCard(): ?array
    {
        return $this->card([], $this->title(), 'Every ' . number_format(self::perTokens()) . ' tokens you buy give a ticket for a reward of your choice.',
            $this->button('Open', '@open', $this->key));
    }

    public static function perTokens(): int
    {
        return max(1, (int) config('game.redeem_ticket.per_tokens', 5000));
    }

    /** The tickets $tokens bought add (Fulfillment, inside its transaction, the user row locked). */
    public static function earn(User $user, int $tokens): int
    {
        $progress = (int) $user->redeem_progress + max(0, $tokens);
        $new = intdiv($progress, self::perTokens());
        $user->redeem_progress = $progress % self::perTokens();
        $user->redeem_tickets = (int) $user->redeem_tickets + $new;

        return $new;
    }

    /** The tickets of a reseller's code (bought with money too): the tokens among its rewards. */
    public static function earnFromCode(int $userId, array $rewards): void
    {
        $tokens = 0;
        foreach ($rewards as $r) {
            if (preg_match('/^tokens?_?(\d{1,9})$/', (string) $r, $m)) {
                $tokens += (int) $m[1];
            }
        }
        if ($tokens <= 0) {
            return;
        }
        \Illuminate\Support\Facades\DB::transaction(function () use ($userId, $tokens) {
            $user = User::whereKey($userId)->lockForUpdate()->first();
            if ($user) {
                self::earn($user, $tokens);
                $user->save();
            }
        });
    }

    /** The Tailed Beast of the week: 3.3's nine Bijuu in turn, a new one every Monday (game time). */
    public static function weekPet(?CarbonImmutable $now = null): int
    {
        $pets = array_values(TailPetService::SLOTS);
        $week = intdiv(self::weekStart($now)->getTimestamp() + 3 * 86400, 604800);

        return $pets[$week % count($pets)];
    }

    private static function weekStart(?CarbonImmutable $now = null): CarbonImmutable
    {
        return ($now ?? CarbonImmutable::now(config('genjutsu.game_timezone')))->startOfWeek(CarbonImmutable::MONDAY);
    }

    /** "2d 5h" until the next pet. */
    private static function petLeft(): string
    {
        $s = max(60, (int) CarbonImmutable::now(config('genjutsu.game_timezone'))->diffInSeconds(self::weekStart()->addWeek(), false));

        return $s >= 86400 ? intdiv($s, 86400) . 'd ' . intdiv($s % 86400, 3600) . 'h' : intdiv($s, 3600) . 'h ' . intdiv($s % 3600, 60) . 'm';
    }

    private function tickets(bool $lock = false): int
    {
        $q = User::whereKey($this->user->id);

        return (int) ($lock ? $q->lockForUpdate() : $q)->value('redeem_tickets');
    }

    public function view(string $tab): array
    {
        $pet = 'pet' . self::weekPet();
        $data = GameData::pet($pet) ?? [];
        $exchanges = [];
        foreach ((array) config('game.redeem_ticket.rewards') as $code => $qty) {
            $row = ['code' => (string) $code, 'qty' => (int) $qty, 'cost' => $code === 'dragon_ball' ? (int) config('game.redeem_ticket.dragon_ball_cost', 2) : 1];
            if ($code === 'pet') {
                $row += ['pet' => $pet, 'swf' => (string) ($data['swfName'] ?? ''), 'cls' => (string) ($data['clsName'] ?? ''),
                    'name' => (string) ($data['name'] ?? ''), 'description' => self::PET_TEXTS[self::weekPet()] ?? (string) ($data['description'] ?? ''),
                    'expiry' => self::petLeft(),
                    'owned' => CharacterPet::where('character_id', $this->c->id)->where('pet_id', (int) substr($pet, 3))->exists()];
            }
            $exchanges[] = $row;
        }
        $ns = [
            'tickets' => $this->tickets(),
            'progress' => (int) User::whereKey($this->user->id)->value('redeem_progress'),
            'per_tokens' => self::perTokens(),
            'exchanges' => $exchanges,
            'dragon_balls' => array_map(fn ($d) => ['icon' => 'item' . $d[0], 'balls' => array_map(fn ($i) => 'item' . ($d[1] + $i) . '_2', range(0, 6))], self::DRAGON_BALLS),
        ];

        return $tab === 'ns' ? ['ns' => $ns] : ['info' => 'Token purchases give Redeem Tickets.', 'cards' => [], 'actions' => []];
    }

    /** exchange "tokens-3" (three tickets of tokens), "pet-1", "dragon_ball-1-2" (the third colour). */
    public function act(string $action, string $arg): array
    {
        $rewards = (array) config('game.redeem_ticket.rewards');
        [$code, $amount, $colour] = explode('-', $arg) + ['', '1', ''];
        if ($action !== 'exchange' || !isset($rewards[$code]) || !ctype_digit($amount)) {
            throw new GameError('Invalid request.');
        }
        $amount = in_array($code, ['pet', 'dragon_ball'], true) ? 1 : max(1, min(999, (int) $amount));
        $cost = $code === 'dragon_ball' ? (int) config('game.redeem_ticket.dragon_ball_cost', 2) * $amount : $amount;
        $have = $this->tickets(true);
        if ($have < $cost) {
            throw new GameError($have < 1 ? 'You have no Redeem Ticket. Every ' . number_format(self::perTokens()) . ' tokens you buy give one.' : "You need $cost Redeem Tickets.");
        }
        $n = (int) $rewards[$code] * $amount;
        $grant = [];
        $message = number_format($n) . ' ' . self::label($code) . ' obtained!';
        switch ($code) {
            case 'tokens':
            case 'gold':
            case 'tp':
                $grant[] = $code . '_' . $n;
                break;
            case 'ss':
                $grant[] = 'sp_' . $n;
                break;
            case 'prestige':
            case 'pvp_coin':
                GameDb::table('characters')->where('id', $this->c->id)->increment($code === 'prestige' ? 'prestige' : 'pvp_point', $n);
                break;
            case 'merit':
                Crews::addMerit($this->c, $n);
                break;
            case 'friendship_kunai':
                State::userUpdate((int) $this->user->id, InviteService::KUNAI, fn ($k) => (int) $k + $n, 0);
                break;
            case 'pet':
                $pet = self::weekPet();
                if (CharacterPet::where('character_id', $this->c->id)->where('pet_id', $pet)->exists()) {
                    throw new GameError('You already have this pet. A new Tailed Beast comes every Monday.');
                }
                PetService::checkSlots($this->c);
                $grant[] = 'pet' . $pet;
                $message = (GameData::pet('pet' . $pet)['name'] ?? 'The pet') . ' joined you!';
                break;
            case 'dragon_ball':
                if (!ctype_digit((string) $colour) || !isset(self::DRAGON_BALLS[(int) $colour])) {
                    throw new GameError('Please choose a Dragon Ball colour.');
                }
                foreach (range(0, 6) as $i) {
                    $grant[] = 'item' . (self::DRAGON_BALLS[(int) $colour][1] + $i) . '_2';
                }
                $message = 'Dragon Ball package obtained!';
                break;
            default:
                $grant[] = self::ITEMS[$code] . '_' . $n;
        }
        User::whereKey($this->user->id)->update(['redeem_tickets' => $have - $cost]);
        $granted = Rewards::grant($this->c, $grant, 'redeem_ticket.' . $code);
        if ($grant === []) {
            Ledger::record($this->c, 'redeem_ticket.' . $code, 0, 0, [$code . '_' . $n]);
        }

        return ['granted' => $granted, 'message' => $message];
    }

    /** The words of a reward (the screen's card names). */
    public static function label(string $code): string
    {
        return match ($code) {
            'tokens' => 'Tokens', 'gold' => 'Gold', 'tp' => 'TP', 'ss' => 'SS', 'prestige' => 'Prestige', 'merit' => 'Merit',
            'friendship_kunai' => 'Friendship Kunai', 'pvp_coin' => 'PvP Points', 'moyai' => 'Moyai Coins', 'onigiri' => 'Stamina Rolls',
            'vitality_gourd' => 'Vitality Gourds', 'golden_stamina_roll' => 'Golden Stamina Rolls', 'dragon_ball' => 'Dragon Ball packages',
            default => 'Tailed Beast pet',
        };
    }
}
