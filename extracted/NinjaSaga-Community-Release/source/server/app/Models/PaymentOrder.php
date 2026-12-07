<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A Store purchase. The package (price, tokens, items) is copied onto the
 * order when it is created, so later package edits never change it.
 * Crypto goes through NOWPayments on our own payment page; cards and wallets
 * (PayPal, Apple Pay...) through a card gateway (App\Payments\CardPayments).
 */
class PaymentOrder extends Model
{
    use UsesWebsiteDatabase;

    public const METHOD_CRYPTO = 'nowpayments';
    public const METHOD_CARD = 'card';

    public const STATUS_PENDING = 'pending';       // waiting for the player to pay
    public const STATUS_CONFIRMING = 'confirming'; // payment seen, not final yet
    public const STATUS_PARTIAL = 'partial';       // paid less than the price
    public const STATUS_COMPLETED = 'completed';   // delivered
    public const STATUS_REJECTED = 'rejected';
    public const STATUS_EXPIRED = 'expired';
    public const STATUS_FAILED = 'failed';
    public const STATUS_REFUNDED = 'refunded';
    public const STATUS_CANCELLED = 'cancelled';   // called off by the player before paying

    public const OPEN_STATUSES = [self::STATUS_PENDING, self::STATUS_CONFIRMING, self::STATUS_PARTIAL];

    protected $fillable = [
        'public_id', 'user_id', 'server', 'token_package_id', 'character_id', 'method', 'provider', 'pay_method', 'status',
        'package_name', 'price_cents', 'list_price_cents', 'currency', 'tokens', 'bonus_tokens', 'promotion', 'grants_emblem', 'bonus_rewards',
        'monthly_package', 'monthly_delivery',
        'provider_invoice_id', 'provider_payment_id', 'provider_ref', 'provider_txid', 'invoice_url', 'provider_status',
        'pay_currency', 'pay_address', 'pay_amount', 'pay_network', 'pay_extra_id', 'expires_at', 'actually_paid', 'provider_payload',
        'staff_note', 'player_note', 'ip', 'country',
    ];

    protected $hidden = ['provider_payload', 'provider_ref', 'invoice_url'];

    protected function casts(): array
    {
        return [
            'grants_emblem' => 'boolean',
            'bonus_rewards' => 'array',
            'provider_payload' => 'array',
            'expires_at' => 'datetime',
            'reviewed_at' => 'datetime',
            'credited_at' => 'datetime',
        ];
    }

    public static function newPublicId(): string
    {
        // No 0/O/1/I so players can read it out to support.
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        do {
            $id = 'GJ-';
            for ($i = 0; $i < 10; $i++) {
                $id .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
        } while (static::where('public_id', $id)->exists());

        return $id;
    }

    /**
     * A new order for a package on one game server, at the price and with the tokens of
     * $quote (StoreOffers::quote: sale discount, sale or first top-up bonus).
     */
    public static function fromPackage(TokenPackage $package, User $user, string $server, array $quote, string $method, ?int $characterId, ?string $ip): self
    {
        return new self([
            'public_id' => self::newPublicId(),
            'user_id' => $user->id,
            'server' => $server,
            'token_package_id' => $package->id,
            'character_id' => $characterId,
            'method' => $method,
            'status' => self::STATUS_PENDING,
            'package_name' => $package->name,
            'price_cents' => (int) $quote['price_cents'],
            'list_price_cents' => $quote['list_price_cents'],
            'currency' => strtolower((string) config('payments.currency', 'usd')),
            'tokens' => (int) $quote['tokens'],
            'bonus_tokens' => (int) $quote['bonus_tokens'],
            'promotion' => $quote['promotion'] ? mb_substr((string) $quote['promotion'], 0, 120) : null,
            'grants_emblem' => (bool) $package->grants_emblem,
            'bonus_rewards' => $package->bonus_rewards,
            'ip' => $ip,
        ]);
    }

    public function scopeOpen(Builder $query): Builder
    {
        return $query->whereIn('status', self::OPEN_STATUSES);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function package(): BelongsTo
    {
        return $this->belongsTo(TokenPackage::class, 'token_package_id');
    }

    public function character(): BelongsTo
    {
        return $this->belongsTo(Character::class);
    }

    public function reviewer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reviewed_by');
    }

    public function isOpen(): bool
    {
        return in_array($this->status, self::OPEN_STATUSES, true);
    }

    public function isCompleted(): bool
    {
        return $this->status === self::STATUS_COMPLETED;
    }

    /**
     * The player may call off an order while nothing of a payment has been seen. A payment
     * that still arrives afterwards is delivered all the same (the gateways' callbacks).
     */
    public function canBeCancelled(): bool
    {
        return $this->status === self::STATUS_PENDING && $this->credited_at === null && (float) $this->actually_paid <= 0;
    }

    public function isCrypto(): bool
    {
        return $this->method === self::METHOD_CRYPTO;
    }

    public function isCard(): bool
    {
        return $this->method === self::METHOD_CARD;
    }

    public function price(): string
    {
        return TokenPackage::money((int) $this->price_cents) . ' ' . strtoupper($this->currency);
    }

    public function methodLabel(): string
    {
        return match ($this->method) {
            self::METHOD_CRYPTO => 'Crypto' . ($this->pay_currency ? ' (' . \App\Payments\CryptoCoins::ticker($this->pay_currency) . ')' : ''),
            self::METHOD_CARD => \App\Payments\CardMethods::label((string) $this->pay_method) ?? 'Card',
            default => 'Gift card',   // orders from before 2026-11
        };
    }

    /** "Order GJ-ABC... - UserID: 482": what a provider is told, so a disputed payment can be traced. */
    public function description(): string
    {
        return 'Order ' . $this->public_id . ' - UserID: ' . $this->user_id;
    }

    public function statusLabel(): string
    {
        return match ($this->status) {
            self::STATUS_PENDING => 'Waiting for payment',
            self::STATUS_CONFIRMING => 'Confirming payment',
            self::STATUS_PARTIAL => 'Partially paid',
            self::STATUS_COMPLETED => 'Delivered',
            self::STATUS_REJECTED => 'Rejected',
            self::STATUS_EXPIRED => 'Expired',
            self::STATUS_FAILED => 'Failed',
            self::STATUS_REFUNDED => 'Refunded',
            self::STATUS_CANCELLED => 'Cancelled',
            default => ucfirst($this->status),
        };
    }

    /** Name of the free monthly package chosen at checkout, or null. */
    public function monthlyPackageName(): ?string
    {
        return \App\Game\Support\MonthlyPackage::PACKAGES[(string) $this->monthly_package][2] ?? null;
    }

    /**
     * Where the chosen free package is: "Sent to the in-game mail of X", "Waiting in the game..."
     * (null without a choice).
     */
    public function monthlyPackageState(): ?string
    {
        if (!$this->monthlyPackageName()) {
            return null;
        }
        $mail = $this->monthly_delivery === \App\Game\Support\MonthlyPackage::DELIVERY_MAIL;
        $pick = $this->isCompleted() ? \App\Game\Support\MonthlyPackage::pickOfOrder((int) $this->id) : null;
        if (!$pick) {
            return $this->isCompleted()
                ? 'Choose it on the Store page'
                : ($mail ? 'Sent by in-game mail once the order is paid' : 'Claimed in the game once the order is paid');
        }
        if ($pick->mailed_to) {
            return 'Sent to the in-game mail of ' . (Character::withTrashed()->find($pick->mailed_to)?->name ?? 'your ninja');
        }

        return $pick->claim_id ? 'Claimed in the game' : 'Waiting in the game: open the Package button in the left menu';
    }

    /** What the player receives, e.g. "7,800 tokens + Ninja Emblem + bonus items". */
    /** The Store's Emblem+ of the Seasonal Pass (StorePackages "pass.plus.<season>"). */
    public function isPassPlus(): bool
    {
        return $this->token_package_id !== null
            && str_starts_with((string) TokenPackage::whereKey($this->token_package_id)->value('code'), 'pass.plus.');
    }

    public function contents(): string
    {
        $parts = [];
        if ($this->tokens > 0) {
            $parts[] = number_format($this->tokens) . ' tokens';
        }
        if ($this->grants_emblem) {
            $parts[] = 'Ninja Emblem';
        }
        if ($this->isPassPlus()) {
            $parts[] = 'Emblem+ of the Seasonal Pass';
        }
        if (!empty($this->bonus_rewards)) {
            $parts[] = 'bonus items';
        }
        if ($name = $this->monthlyPackageName()) {
            $parts[] = 'free ' . $name;
        }

        return implode(' + ', $parts) ?: $this->package_name;
    }
}
