<?php

namespace App\Game\Support;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\EventEnergy;
use App\Game\Events\EventSeeder;
use App\Models\Character;
use App\Models\CharacterFriend;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * Friend requests (Request Inbox). Panels "ask friends" for an item through the page
 * (SNS.sendRequestNotify -> friend picker -> PlayController::sendRequests):
 *   ask      the friend sees "[name] needs [item]"; accepting sends it (free) as a confirm
 *   confirm  the item waits for its receiver; collecting it grants it (daily cap per type)
 * Gifts (daily_gift_bag) are sent as confirms straight away.
 */
final class GameRequests
{
    public const KEEP_DAYS = 7;
    public const CLAIMS_PER_DAY = 20;   // confirms a ninja collects per type and game day
    public const MAX_FRIENDS = 50;      // friends one request can go to

    /** Items "request_item" may ask for, and the event they need (null = always). */
    private const REQUEST_ITEMS = ['item1026' => 'halloween2016', 'item899' => null, 'item635' => null];

    /** Gift list of popup_sendGift (findRewardList): gift id => reward. 0 = secret gift. */
    public const GIFTS = [
        1 => 'item549', 2 => 'gold500', 3 => 'item635', 4 => 'item500', 5 => 'item513', 10 => 'item509',
        11 => 'item64', 12 => 'item66', 13 => 'item41', 14 => 'item45',
        20 => 'token1', 21 => 'token5', 22 => 'gold100', 23 => 'gold500', 24 => 'gold1000', 25 => 'item41', 26 => 'item45',
    ];
    /** Gifts a sender may choose (the free daily ones); the rest only come from the secret gift. */
    public const SENDABLE = [0, 1, 2, 3, 4, 5, 10, 11, 12, 13, 14];
    private const SECRET = ['gold500' => 30, 'item41' => 20, 'item45' => 20, 'item509' => 15, 'item635' => 10, 'token5' => 4, 'token1' => 1];

    /** Validate and normalise what a new request asks for: [type, data, controller]. */
    public static function normalise(string $type, string $data): array
    {
        $data = str_replace('_', '', trim($data));   // "item_1026" -> "item1026"
        switch ($type) {
            case 'request_item':
                if (!array_key_exists($data, self::REQUEST_ITEMS)) {
                    throw new GameError('You cannot ask for this item.');
                }
                if (($event = self::REQUEST_ITEMS[$data]) && !Calendar::active($event)) {
                    throw new GameError('This event is over.');
                }
                return [$type, $data, 'ask'];
            case 'request_material':
                $p = Inventory::parse($data);
                if (!$p || $p[0] !== 'material' || !GameData::item($data) || in_array((int) $p[1], [1026, 1027], true)) {
                    throw new GameError('You cannot ask for this material.');
                }
                return [$type, $data, 'ask'];
            case 'forge_house':
            case 'reduce_train':
                return [$type, '', 'ask'];
            case 'battle_heart':
                if (!self::heartEvent()) {
                    throw new GameError('There is no event battle right now.');
                }
                return [$type, '', 'ask'];
            case 'daily_gift_bag':
                return [$type, $data, 'confirm'];
        }
        throw new GameError('This request is not available.');
    }

    /**
     * Send a request from $from to friends. Returns how many friends got it.
     * daily_gift_bag: $data is the gift record made by GiftService.createGiftRecord.
     */
    public static function send(Character $from, string $type, string $data, array $friendIds): int
    {
        [$type, $data, $controller] = self::normalise($type, $data);
        if ($type === 'daily_gift_bag') {
            $gift = State::get($from->id, 'gift.record');
            if (!is_array($gift) || (string) ($gift['id'] ?? '') !== $data || ($gift['used'] ?? false)) {
                throw new GameError('Choose a gift first.');
            }
            $data = (string) $gift['gift'];
        }
        $friends = CharacterFriend::where('character_id', $from->id)
            ->whereIn('friend_id', array_slice(array_map('intval', $friendIds), 0, self::MAX_FRIENDS))->pluck('friend_id')->all();
        if (!$friends) {
            throw new GameError('Choose at least one friend.');
        }
        $day = self::day();
        $rows = array_map(fn ($id) => [
            'sender_id' => $from->id, 'receiver_id' => (int) $id, 'type' => $type, 'data' => $data,
            'controller' => $controller, 'day' => $day, 'created_at' => now(), 'expires_at' => now()->addDays(self::KEEP_DAYS),
        ], $friends);
        $sent = GameDb::table('game_requests')->insertOrIgnore($rows);   // once per friend, type and day
        if ($type === 'daily_gift_bag') {
            State::put($from->id, 'gift.record', ['used' => true] + (array) State::get($from->id, 'gift.record'));
        }

        return $sent;
    }

    /** Open requests of a character, in the client's request format. */
    public static function inbox(Character $c, array $types = []): array
    {
        $rows = GameDb::table('game_requests')->where('receiver_id', $c->id)->where('expires_at', '>', now())
            ->when($types, fn ($q) => $q->whereIn('type', $types))->orderBy('id')->limit(200)->get();
        $names = Character::whereIn('id', $rows->pluck('sender_id')->unique())->pluck('name', 'id');

        return $rows->map(fn ($r) => [
            'request_id' => (int) $r->id,
            'friend_uid' => (string) $r->sender_id,
            'friend_account_id' => (string) $r->sender_id,
            'friend_name' => (string) ($names[$r->sender_id] ?? ''),
            'controller' => (string) $r->controller,
            'request_type' => (string) $r->type,
            'item_id' => $r->type === 'request_item' || $r->type === 'request_material' ? self::clientItem((string) $r->data) : '',
            'gift_type' => $r->type === 'daily_gift_bag' ? (string) $r->data : '',
        ])->values()->all();
    }

    /** Collects left today per type ("remain"). */
    public static function remain(Character $c): array
    {
        $used = (array) State::get($c->id, 'requests.claimed.' . self::day(), []);
        $out = [];
        foreach (['battle_heart', 'request_item', 'request_material', 'forge_house', 'reduce_train', 'daily_gift_bag', 'request_item_halloween2016', 'request_item_7th', 'easter_token_gift'] as $t) {
            $out[$t] = max(0, self::CLAIMS_PER_DAY - (int) ($used[$t] ?? 0));
        }

        return $out;
    }

    /**
     * Accept one request. ask -> a confirm goes back to the friend (nothing for you);
     * confirm -> you get the item. Returns the reward ids shown by the inbox ("item_1026").
     */
    public static function accept(Character $c, User $user, int $requestId): array
    {
        return GameDb::transaction(function () use ($c, $user, $requestId) {
            $r = GameDb::table('game_requests')->where(['id' => $requestId, 'receiver_id' => $c->id])
                ->where('expires_at', '>', now())->lockForUpdate()->first() ?? throw new GameError('This request is gone.');
            GameDb::table('game_requests')->where('id', $r->id)->delete();
            if ($r->controller === 'ask') {
                GameDb::table('game_requests')->insertOrIgnore([[
                    'sender_id' => $c->id, 'receiver_id' => $r->sender_id, 'type' => $r->type, 'data' => $r->data,
                    'controller' => 'confirm', 'day' => self::day(), 'created_at' => now(), 'expires_at' => now()->addDays(self::KEEP_DAYS),
                ]]);

                return [];
            }
            State::update($c->id, 'requests.claimed.' . self::day(), function ($u) use ($r) {
                $u = (array) $u;
                if ((int) ($u[$r->type] ?? 0) >= self::CLAIMS_PER_DAY) {
                    throw new GameError('You collected enough of these today. Come back tomorrow!');
                }
                $u[$r->type] = (int) ($u[$r->type] ?? 0) + 1;

                return $u;
            }, []);

            return self::grant($c, $user, (string) $r->type, (string) $r->data);
        });
    }

    public static function ignore(Character $c, array $requestIds): void
    {
        GameDb::table('game_requests')->where('receiver_id', $c->id)->whereIn('id', $requestIds)->delete();
    }

    public static function day(): string
    {
        return Calendar::now()->format('Y-m-d');
    }

    // ---------------------------------------------------------------------

    /** What a collected confirm gives; returns the inbox reward list. */
    private static function grant(Character $c, User $user, string $type, string $data): array
    {
        $reward = match ($type) {
            'request_item', 'request_material' => $data,
            'forge_house' => 'item635',
            'reduce_train' => 'item500',
            'daily_gift_bag' => self::giftReward((int) $data),
            'battle_heart' => null,
            default => throw new GameError('This request is not available.'),
        };
        if ($type === 'battle_heart') {
            if ($event = self::heartEvent()) {
                $occ = Calendar::current($event);
                EventEnergy::add($c, $user, $event, EventSeeder::play($event), $occ['start']->format('Y-m-d'), 1);
            }

            return [];
        }
        Rewards::grant($c, [$reward], 'request.' . $type);

        return [self::clientItem($reward)];
    }

    private static function giftReward(int $gift): string
    {
        if ($gift === 0) {
            $roll = random_int(1, array_sum(self::SECRET));
            foreach (self::SECRET as $reward => $weight) {
                if (($roll -= $weight) <= 0) {
                    return $reward;
                }
            }
        }

        return self::GIFTS[$gift] ?? 'gold100';
    }

    /** "item1026" -> "item_1026", "gold500" -> "gold_500" (inbox / reward popup format) */
    private static function clientItem(string $id): string
    {
        return preg_replace('/^([a-z]+)(\d+)$/', '$1_$2', $id);
    }

    /** A running event whose battles use hearts. */
    private static function heartEvent(): ?string
    {
        foreach (array_keys(Calendar::running()) as $key) {
            if (isset(EventSeeder::play($key)['hearts'])) {
                return $key;
            }
        }

        return null;
    }
}
