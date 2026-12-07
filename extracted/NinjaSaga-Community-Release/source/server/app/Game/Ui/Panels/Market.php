<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Services\MailService;
use App\Game\Services\ShopService;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\MarketCoins;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\Character;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Market: 3.3's player market (the Market building's Trade Item, Trading List, My Transaction and Bank,
 * and the HUD's M bar), whose screens the client no longer has (GjUi "trade"; "market" is the Limited
 * Store). Players sell Clan Tournament gear (S36 to S60 weapons, clothing and back items, the clan season
 * rewards: ClanSeason::gearFor) for Market Coins; the market keeps a fee of each sale (rounded up, so
 * every sale pays it); the Bank turns tokens into Market Coins and back, 1 to 1. A listed item leaves the
 * bag at once and only comes back by a cancel or by mail when it ends unsold (expire(), automation
 * "market"). Every change runs in GjUiService's transaction under row locks. Settings: config game.market
 * (Site Settings, Game: Market).
 */
class Market extends Panel
{
    public const TABLE = 'gj_market_listings';

    public static function cfg(string $key): mixed
    {
        return config('game.market.' . $key);
    }

    /** [lowest, highest] price in Market Coin. */
    public static function priceRange(): array
    {
        $min = max(1, (int) self::cfg('price_min'));

        return [$min, max($min, (int) self::cfg('price_max'))];
    }

    /** What the market keeps of a sale: its share, rounded up (so every sale pays at least 1). */
    public static function fee(int $price): int
    {
        $pct = max(0, min(90, (int) self::cfg('fee_percent')));

        return intdiv($price * $pct + 99, 100);
    }

    private static function data(string $code): ?array
    {
        return match (substr($code, 0, 3)) {
            'wpn' => GameData::weapon($code),
            'set' => GameData::bodySet($code, 0) ?? GameData::bodySet($code, 1),
            'bac' => GameData::backItem($code),
            default => null,
        };
    }

    /** Can this item be sold here (by its name: Clan Tournament S36 to S60 gear)? */
    public static function tradable(string $code): bool
    {
        static $known = [];
        if (!preg_match('/^(wpn|set|back)\d{1,6}$/', $code)) {
            return false;
        }

        return $known[$code] ??= preg_match((string) self::cfg('tradable'), (string) (self::data($code)['name'] ?? '')) === 1;
    }

    public static function name(string $code): string
    {
        return (string) (self::data($code)['name'] ?? $code);
    }

    private static function timeLeft(string $until): string
    {
        $s = max(0, now()->diffInSeconds($until, false));
        $d = intdiv((int) $s, 86400);
        $h = intdiv((int) $s % 86400, 3600);

        return $d > 0 ? "{$d}d {$h}h left" : $h . 'h ' . intdiv((int) $s % 3600, 60) . 'm left';
    }

    /** Accounts banned right now (their items are not on sale while the ban lasts). */
    private static function banned(array $userIds): array
    {
        if ($userIds === []) {
            return [];
        }

        return User::whereIn('id', array_unique($userIds))->whereNotNull('banned_at')
            ->where(fn ($q) => $q->whereNull('banned_until')->orWhere('banned_until', '>', now()))
            ->pluck('id')->map(fn ($id) => (int) $id)->all();
    }

    /** What is on sale now, newest first, without the items of banned sellers. */
    private static function onSale(int $limit): Collection
    {
        $rows = GameDb::table(self::TABLE)->where('status', 'active')->where('expires_at', '>', now())->orderByDesc('id')->limit($limit)->get();
        $banned = self::banned($rows->pluck('seller_user_id')->map(fn ($id) => (int) $id)->all());

        return $banned === [] ? $rows : $rows->reject(fn ($l) => in_array((int) $l->seller_user_id, $banned, true))->values();
    }

    public function title(): string
    {
        return 'Market';
    }

    public function available(): bool
    {
        return (bool) self::cfg('enabled');
    }

    private function open(): bool
    {
        return (int) $this->c->level >= (int) self::cfg('min_level');
    }

    public function view(string $tab): array
    {
        self::expire();
        if ($tab === 'screen') {
            return ['ns' => $this->screen()];   // the client's Market screen (3.3's Shop art)
        }
        $tab = in_array($tab, ['list', 'sell', 'mine', 'bank'], true) ? $tab : 'list';
        $coins = MarketCoins::balance((int) $this->user->id);
        $tokens = Wallet::paid((int) $this->user->id);   // what the Bank can take (Free Tokens stay out of it)
        $view = [
            'title' => 'Market',
            'stats' => number_format($coins) . ' Market Coin · ' . number_format($tokens) . ' Tokens',
            'tabs' => [['id' => 'list', 'label' => 'Trading List'], ['id' => 'sell', 'label' => 'Trade Item'],
                ['id' => 'mine', 'label' => 'My Transaction'], ['id' => 'bank', 'label' => 'Bank']],
            'tab' => $tab,
            'cols' => 4,
        ];
        if (!$this->open()) {
            return $view + ['info' => 'The Market opens at level ' . (int) self::cfg('min_level') . '.', 'cards' => []];
        }

        return $view + match ($tab) {
            'list' => ['info' => 'Clan Tournament gear other ninjas sell, paid with Market Coin.', 'cards' => $this->listCards()],
            'sell' => ['info' => 'Sell your Clan Tournament gear (S36 to S60). The market keeps ' . (int) self::cfg('fee_percent') . '% of each sale.', 'cards' => $this->sellCards()],
            'mine' => ['info' => 'Your items on sale and your last sales. Unsold items come back by mail after ' . (int) self::cfg('days') . ' days.', 'cards' => $this->mineCards()],
            'bank' => ['info' => 'Turn tokens into Market Coin and back: 1 token = 1 Market Coin.', 'cards' => $this->bankCards($coins, $tokens)],
        };
    }

    /** What the Market screen shows: everything on sale, what this ninja can sell, their own sales. */
    private function screen(): array
    {
        [$min, $max] = self::priceRange();
        $out = [
            'open' => $this->open(), 'min_level' => (int) self::cfg('min_level'),
            'coins' => MarketCoins::balance((int) $this->user->id), 'tokens' => Wallet::paid((int) $this->user->id),
            'fee' => (int) self::cfg('fee_percent'), 'days' => (int) self::cfg('days'),
            'price_min' => $min, 'price_max' => $max, 'bank_max' => (int) self::cfg('bank_max'),
            'listings' => [], 'items' => [], 'mine' => [],
        ];
        if (!$this->open()) {
            return $out;
        }
        foreach (self::onSale(300) as $l) {
            $out['listings'][] = $this->entry($l->item) + ['id' => (int) $l->id, 'price' => (int) $l->price, 'seller' => (string) $l->seller_name,
                'left' => self::timeLeft($l->expires_at), 'mine' => (int) $l->seller_user_id === (int) $this->user->id];
        }
        foreach ($this->sellable() as [$code, $qty, $free]) {
            $out['items'][] = $this->entry($code) + ['qty' => $qty, 'free' => $free, 'suggest' => $this->lastPrice($code)];
        }
        foreach ($this->mine() as $l) {
            $out['mine'][] = $this->entry($l->item) + ['id' => (int) $l->id, 'price' => (int) $l->price, 'status' => (string) $l->status,
                'buyer' => (string) ($l->buyer_name ?? ''), 'net' => (int) $l->price - (int) $l->fee,
                'left' => $l->status === 'active' ? self::timeLeft($l->expires_at) : ''];
        }

        return $out;
    }

    /**
     * The tradable gear in this ninja's bag: [code, how many, how many can be sold]. A worn piece stays,
     * and so do pieces with a time limit (a listing would make them permanent).
     */
    private function sellable(): array
    {
        $timed = GameDb::table('character_items')->where('character_id', $this->c->id)->whereNotNull('expires_at')
            ->get(['category', 'item_id'])->map(fn ($r) => $r->category . ':' . $r->item_id)->all();
        $bound = $this->c->inventory()->bound();   // bought with Free Tokens: never for sale
        $out = [];
        foreach (['weapon' => 'wpn', 'set' => 'set', 'back' => 'back'] as $category => $prefix) {
            foreach ($this->c->inventory()->all()[$category] as $id => $qty) {
                $code = $prefix . $id;
                if ($qty < 1 || !self::tradable($code)) {
                    continue;
                }
                $kept = max((int) ($bound[$category . ':' . $id] ?? 0), ShopService::isEquipped($this->c, $category, (int) $id) ? 1 : 0);
                $free = in_array($category . ':' . $id, $timed, true) ? 0 : (int) $qty - $kept;
                $out[] = [$code, (int) $qty, max(0, $free)];
            }
        }

        return $out;
    }

    private function mine(): Collection
    {
        return GameDb::table(self::TABLE)->where('seller_character_id', $this->c->id)
            ->orderByRaw("CASE WHEN status = 'active' THEN 0 ELSE 1 END")->orderByDesc('id')->limit(24)->get();
    }

    /** An item as the screen draws it: this ninja's version of clothing (icon, preview), its tab and level. */
    private function entry(string $code): array
    {
        $look = substr($code, 0, 3) === 'set' ? (GameData::forGender($code, (int) $this->c->gender) ?? $code) : $code;

        return [
            'item' => $code, 'look' => $look,
            'cat' => match (substr($code, 0, 3)) { 'wpn' => 'weapon', 'set' => 'set', default => 'back' },
            'name' => self::name($code), 'level' => (int) (self::data($code)['level'] ?? 1),
            'premium' => (bool) (self::data($code)['premium'] ?? false),
        ];
    }

    private function listCards(): array
    {
        $cards = [];
        foreach (self::onSale(160) as $l) {
            $name = self::name($l->item);
            $cards[] = $this->card([$l->item], $name, number_format($l->price) . " Market Coin\n" . $l->seller_name . ' · ' . self::timeLeft($l->expires_at),
                (int) $l->seller_user_id === (int) $this->user->id
                    ? $this->button('Yours')
                    : $this->button('Buy', 'buy', (string) $l->id, 'Buy ' . $name . ' for ' . number_format($l->price) . ' Market Coin?'));
        }

        return $cards ?: [$this->card([], 'Nothing on sale yet', 'Sell your Clan Tournament gear in Trade Item.')];
    }

    private function sellCards(): array
    {
        [$min, $max] = self::priceRange();
        $cards = [];
        foreach ($this->sellable() as [$code, $qty, $free]) {
            $name = self::name($code);
            $cards[] = $this->card([$code], $name, 'You have ' . $qty . ($free < $qty ? ' (' . ($qty - $free) . ' worn, with a time limit or bought with Free Tokens)' : ''),
                $free > 0
                    ? $this->askButton('Sell', 'sell', $code, "Price for $name in Market Coin ($min to " . number_format($max) . ')', $min, $max, $this->lastPrice($code))
                    : $this->button('Worn'));
        }

        return $cards ?: [$this->card([], 'Nothing to sell', 'Clan Tournament gear from the clan seasons (S36 to S60) can be sold here.')];
    }

    private function mineCards(): array
    {
        $cards = [];
        foreach ($this->mine() as $l) {
            $name = self::name($l->item);
            [$text, $button] = match ($l->status) {
                'active' => [number_format($l->price) . " Market Coin\n" . self::timeLeft($l->expires_at), $this->button('Cancel', 'cancel', (string) $l->id, "Take $name off the market?")],
                'sold' => ['Sold to ' . $l->buyer_name . ' for ' . number_format($l->price) . ".\nYou got " . number_format($l->price - $l->fee) . '.', null],
                'expired' => ["Ended unsold.\nSent back to your mail.", null],
                'removed' => ["Taken off by the staff.\nSent back to your mail.", null],
                default => ['Taken off the market.', null],
            };
            $cards[] = $this->card([$l->item], $name, $text, $button, $l->status === 'active' ? 'new' : '');
        }

        return $cards ?: [$this->card([], 'Nothing yet', 'Items you put on sale show here.')];
    }

    private function bankCards(int $coins, int $tokens): array
    {
        $max = (int) self::cfg('bank_max');

        return [
            $this->card(['token1'], 'Tokens to Market Coin', 'You have ' . number_format($tokens) . ' tokens.',
                $tokens > 0
                    ? $this->askButton('Convert', 'tocoin', '', 'How many tokens to turn into Market Coin?', 1, min($tokens, $max), min($tokens, 100))
                    : $this->button('Get Tokens', '@pay')),
            $this->card(['MCoin'], 'Market Coin to Tokens', 'You have ' . number_format($coins) . ' Market Coin.',
                $coins > 0
                    ? $this->askButton('Convert', 'totoken', '', 'How many Market Coin to turn into tokens?', 1, min($coins, $max), min($coins, $max))
                    : $this->button('No Market Coin')),
        ];
    }

    /** The last price this item sold for, as the price box's first value. */
    private function lastPrice(string $code): int
    {
        [$min, $max] = self::priceRange();
        $last = (int) (GameDb::table(self::TABLE)->where('item', $code)->where('status', 'sold')->orderByDesc('id')->value('price') ?? 100);

        return max($min, min($max, $last));
    }

    public function act(string $action, string $arg): array
    {
        if (!$this->open()) {
            throw new GameError('The Market opens at level ' . (int) self::cfg('min_level') . '.');
        }

        return match ($action) {
            'sell' => $this->sell($arg),
            'buy' => $this->buy(self::id($arg)),
            'cancel' => $this->cancel(self::id($arg)),
            'tocoin' => $this->toCoin(self::id($arg)),
            'totoken' => $this->toToken(self::id($arg)),
            default => throw new GameError('Invalid request.'),
        };
    }

    /** A whole positive number from the client, or nothing at all. */
    private static function id(string $arg): int
    {
        if (!preg_match('/^[1-9]\d{0,8}$/', $arg)) {
            throw new GameError('Invalid request.');
        }

        return (int) $arg;
    }

    private function sell(string $arg): array
    {
        if (!preg_match('/^((?:wpn|set|back)\d{1,6})-([1-9]\d{0,5})$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        [$code, $price] = [$m[1], (int) $m[2]];
        [$min, $max] = self::priceRange();
        if ($price < $min || $price > $max) {
            throw new GameError("Choose a price from $min to " . number_format($max) . ' Market Coin.');
        }
        if (!self::tradable($code)) {
            throw new GameError('Only Clan Tournament gear (S36 to S60) can be sold in the Market.');
        }
        [$category, $id] = Inventory::parse($code) ?? throw new GameError('Invalid request.');
        $row = GameDb::table('character_items')->where(['character_id' => $this->c->id, 'category' => $category, 'item_id' => $id])
            ->lockForUpdate()->first(['quantity', 'expires_at', 'bound']);
        if (!$row || (int) $row->quantity < 1 || ($row->expires_at !== null && now()->greaterThanOrEqualTo($row->expires_at))) {
            throw new GameError('You do not have this item.');
        }
        if ((int) $row->quantity - (int) $row->bound < 1) {
            throw new GameError('Items bought with Free Tokens stay with your account. They cannot be sold in the Market.');
        }
        if ($row->expires_at !== null) {
            throw new GameError('Items with a time limit cannot be sold in the Market.');
        }
        if ((int) $row->quantity < 2 && ShopService::isEquipped($this->c, $category, $id)) {
            throw new GameError('Take it off before you sell it.');
        }
        $limit = (int) self::cfg('max_listings');
        if (GameDb::table(self::TABLE)->where('seller_character_id', $this->c->id)->where('status', 'active')->lockForUpdate()->count() >= $limit) {
            throw new GameError("You already have $limit items on sale. Wait until one sells or take one off.");
        }
        // the item leaves the bag before it is listed: it is in one place only
        $this->c->inventory()->remove($category, $id);
        GameDb::table(self::TABLE)->insert([
            'seller_user_id' => $this->user->id, 'seller_character_id' => $this->c->id, 'seller_name' => (string) $this->c->name,
            'item' => $code, 'price' => $price, 'status' => 'active', 'expires_at' => now()->addDays(max(1, (int) self::cfg('days'))),
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Ledger::record($this->c, 'market.sell', 0, 0, [$code . '@' . $price]);

        return ['spent' => true, 'removed' => [$code], 'message' => self::name($code) . ' is on sale for ' . number_format($price) . ' Market Coin.'];
    }

    private function buy(int $id): array
    {
        $l = GameDb::table(self::TABLE)->where('id', $id)->lockForUpdate()->first();
        if (!$l || $l->status !== 'active' || now()->greaterThanOrEqualTo($l->expires_at) || self::banned([(int) $l->seller_user_id]) !== []) {
            throw new GameError('This item is no longer on sale.');
        }
        if ((int) $l->seller_user_id === (int) $this->user->id) {
            throw new GameError('You cannot buy your own item.');
        }
        if (self::cfg('block_shared_device') && self::sharedDevice((int) $l->seller_user_id, (int) $this->user->id)) {
            throw new GameError('Trades between accounts played on the same device are not allowed.');
        }
        // clothing comes in the buyer's version; gear is owned once (weapons stack)
        $code = substr($l->item, 0, 3) === 'set' ? (GameData::forGender($l->item, (int) $this->c->gender) ?? $l->item) : $l->item;
        [$category, $num] = Inventory::parse($code) ?? throw new GameError('This item is no longer on sale.');
        if ($category !== 'weapon' && $this->c->inventory()->has($category, $num)) {
            throw new GameError('You already own this.');
        }
        ShopService::checkSpace($this->c, $category, 1);
        $name = self::name($l->item);
        $price = (int) $l->price;
        $fee = min($price, self::fee($price));

        // both balances locked in one order: two players buying from each other at once cannot deadlock
        MarketCoins::lock([(int) $this->user->id, (int) $l->seller_user_id]);
        MarketCoins::change((int) $this->user->id, -$price, 'market.buy', $this->c);
        $seller = Character::find((int) $l->seller_character_id);
        MarketCoins::change((int) $l->seller_user_id, $price - $fee, 'market.sold', $seller);
        GameDb::table(self::TABLE)->where('id', $id)->where('status', 'active')->update([
            'status' => 'sold', 'buyer_character_id' => $this->c->id, 'buyer_name' => (string) $this->c->name,
            'fee' => $fee, 'closed_at' => now(), 'updated_at' => now(),
        ]);
        $granted = Rewards::grant($this->c, [$code], 'market.buy');
        if ($seller) {
            MailService::send($seller, 'Market: item sold', "Your $name sold to {$this->c->name} for " . number_format($price) . ' Market Coin. You got '
                . number_format($price - $fee) . ' after the market fee.', []);
        }

        return ['granted' => $granted, 'mcoin' => true, 'message' => "You bought $name."];
    }

    private function cancel(int $id): array
    {
        $l = GameDb::table(self::TABLE)->where('id', $id)->lockForUpdate()->first();
        if (!$l || (int) $l->seller_character_id !== (int) $this->c->id || $l->status !== 'active') {
            throw new GameError('This item is no longer on sale.');
        }
        [$category] = Inventory::parse($l->item) ?? throw new GameError('Invalid request.');
        ShopService::checkSpace($this->c, $category, 1);
        GameDb::table(self::TABLE)->where('id', $id)->update(['status' => 'cancelled', 'closed_at' => now(), 'updated_at' => now()]);

        return ['granted' => Rewards::grant($this->c, [$l->item], 'market.cancel'), 'message' => self::name($l->item) . ' is back in your bag.'];
    }

    private function bankAmount(int $n, int $have): int
    {
        if ($n < 1 || $n > (int) self::cfg('bank_max')) {
            throw new GameError('Choose an amount from 1 to ' . number_format((int) self::cfg('bank_max')) . '.');
        }
        if ($n > $have) {
            throw new GameError('You do not have that many.');
        }

        return $n;
    }

    private function toCoin(int $n): array
    {
        $n = $this->bankAmount($n, Wallet::paid((int) $this->user->id));   // tokens only: Free Tokens stay out of the Bank
        // the coins inside this transaction first: when the tokens cannot be taken, they roll back
        MarketCoins::change((int) $this->user->id, $n, 'market.bank', $this->c);
        Wallet::spend($this->c, 0, $n, 'market.bank');

        return ['spent' => true, 'mcoin' => true, 'message' => 'You got ' . number_format($n) . ' Market Coin.'];
    }

    private function toToken(int $n): array
    {
        $n = $this->bankAmount($n, MarketCoins::balance((int) $this->user->id));
        MarketCoins::change((int) $this->user->id, -$n, 'market.bank', $this->c);
        Wallet::addTokens((int) $this->user->id, $n, 'market.bank');   // last: nothing after it can fail

        return ['spent' => true, 'mcoin' => true, 'message' => 'You got ' . number_format($n) . ' tokens.'];
    }

    /** Two accounts that signed in on the same device (the browser mark) in the last 30 days. */
    private static function sharedDevice(int $a, int $b): bool
    {
        $shared = DB::table('login_events')->whereIn('user_id', [$a, $b])->where('result', 'ok')->whereNotNull('device')
            ->where('created_at', '>=', now()->subDays(30))->select('device')->groupBy('device')->havingRaw('COUNT(DISTINCT user_id) > 1')->exists();
        if ($shared) {
            return true;
        }
        $devices = DB::table('users')->whereIn('id', [$a, $b])->pluck('registration_device')->filter()->values()->all();

        return count($devices) === 2 && $devices[0] === $devices[1];
    }

    /** Unsold items come back by mail (automation "market", and on every look at the Market). */
    public static function expire(int $limit = 100): int
    {
        $n = 0;
        foreach (GameDb::table(self::TABLE)->where('status', 'active')->where('expires_at', '<=', now())->orderBy('id')->limit($limit)->pluck('id') as $id) {
            $n += self::close((int) $id, 'expired', 'Market: back from the market',
                fn ($l) => 'Nobody bought your ' . self::name($l->item) . ' in ' . (int) self::cfg('days') . ' days. Here it is back.') ? 1 : 0;
        }

        return $n;
    }

    /** Staff take an item off the market (admin Market page); it goes back to the seller by mail. */
    public static function takeOff(int $id, string $reason = ''): bool
    {
        return self::close($id, 'removed', 'Market: item taken off',
            fn ($l) => 'Your ' . self::name($l->item) . ' was taken off the market by the staff' . ($reason !== '' ? ': ' . $reason : '.') . ' Here it is back.');
    }

    /** Ends a listing that is still on sale and mails its item back to the seller. */
    private static function close(int $id, string $status, string $title, \Closure $body): bool
    {
        return GameDb::transaction(function () use ($id, $status, $title, $body) {
            $l = GameDb::table(self::TABLE)->where('id', $id)->lockForUpdate()->first();
            if (!$l || $l->status !== 'active') {
                return false;
            }
            GameDb::table(self::TABLE)->where('id', $id)->update(['status' => $status, 'closed_at' => now(), 'updated_at' => now()]);
            MailService::send((int) $l->seller_character_id, $title, $body($l), [$l->item]);

            return true;
        });
    }
}
