<?php

namespace App\Http\Controllers\Site;

use App\Game\Support\GameDb;
use App\Game\Support\MonthlyPackage;
use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\PaymentOrder;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\CardMethods;
use App\Payments\CardPayments;
use App\Payments\CryptoCoins;
use App\Payments\NowPayments;
use App\Payments\PaymentRefused;
use App\Support\GameServers;
use App\Support\StoreOffers;
use chillerlan\QRCode\Common\EccLevel;
use chillerlan\QRCode\Output\QROutputInterface;
use chillerlan\QRCode\QRCode;
use chillerlan\QRCode\QROptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class StoreController extends Controller
{
    private const ORDERS_PER_HOUR = 10;
    private const MAX_OPEN_CRYPTO = 5;
    private const MAX_OPEN_CARD = 3;

    /** Which kinds of payment are switched on. @return array{crypto: bool, card: bool} */
    private function methods(): array
    {
        return ['crypto' => NowPayments::enabled(), 'card' => CardMethods::enabled()];
    }

    /** The player's country as Cloudflare reports it; null locally or when unknown. */
    private function country(Request $request): ?string
    {
        $country = strtoupper((string) $request->header('CF-IPCountry'));

        return preg_match('/^[A-Z]{2}$/', $country) && !in_array($country, ['XX', 'T1'], true) ? $country : null;
    }

    public function index(Request $request): View
    {
        $user = $request->user();
        $server = GameServers::resolve($request);
        $packages = TokenPackage::forSale()->forServer($server)->get();

        return view('site.store.index', [
            'user' => $user,
            'server' => $server,
            'servers' => GameServers::enabled(),
            'emblems' => $packages->where('grants_emblem', true),
            'passes' => $packages->filter(fn (TokenPackage $p) => str_starts_with((string) $p->code, 'pass.plus.')),
            'tokens' => $packages->where('grants_emblem', false)->reject(fn (TokenPackage $p) => str_starts_with((string) $p->code, 'pass.plus.')),
            'quotes' => $packages->mapWithKeys(fn (TokenPackage $p) => [$p->id => StoreOffers::quote($p, $user, $server)]),
            'sale' => StoreOffers::sale($server),
            'firstBonus' => StoreOffers::firstBonus($user),
            'monthly' => $server === 'classic' ? MonthlyPackage::current() : null,
            'monthlyTokens' => (int) config('game.monthly_package.min_tokens'),
            // free packages of the account: bought claims without a choice yet, and chosen ones waiting in the game
            'monthlyToChoose' => $server === 'classic' ? MonthlyPackage::unassigned($user) : 0,
            'monthlyWaiting' => $server === 'classic' ? MonthlyPackage::pending($user)->map(fn ($p) => MonthlyPackage::PACKAGES[$p->package][2] ?? null)->filter()->values()->all() : [],
            'monthlyArt' => $server === 'classic' ? array_values(array_filter(array_slice(MonthlyPackage::offered(), 0, 8), fn ($k) => is_file(public_path("img/packages/$k.webp")))) : [],
            'methods' => $this->methods(),
            'orders' => PaymentOrder::where('user_id', $user->id)->latest()->limit(10)->get(),
        ]);
    }

    public function checkout(Request $request, TokenPackage $package): View|RedirectResponse
    {
        abort_unless($package->onSale(), 404);
        $server = GameServers::resolve($request);
        abort_unless(in_array($package->server, ['all', $server], true), 404);

        $user = $request->user();
        if ($this->hasEmblemAlready($user, $package, $server)) {
            return redirect()->route('site.store', ['server' => $server])->withErrors(['store' => 'Your account already has the Ninja Emblem.']);
        }
        if (($refusal = $this->passPlusRefusal($user, $package)) !== null) {
            return redirect()->route('site.store', ['server' => $server])->withErrors(['store' => $refusal]);
        }

        $quote = StoreOffers::quote($package, $user, $server);
        $methods = $this->methods();
        $cardNotice = $methods['card'] ? CardPayments::notice() : null;
        $cardsOpen = $methods['card'] && $cardNotice === null;

        return view('site.store.checkout', [
            'package' => $package,
            'server' => $server,
            'serverInfo' => GameServers::get($server),
            'quote' => $quote,
            'coins' => $methods['crypto'] ? CryptoCoins::all() : [],
            // Methods the price reaches first; the others show what they start from.
            'cards' => $cardsOpen ? collect(CardMethods::forCheckout((int) $quote['price_cents'], $this->country($request)))->sortBy(fn (array $m) => $m['ok'] ? 0 : 1)->all() : [],
            'cardNotice' => $cardNotice,
            'cardRefusal' => $cardsOpen ? CardPayments::refusal($user) : null,
            'offers' => $server === 'classic' ? \App\Resellers\Offers::forPackage($package, $this->country($request), $user) : collect(),
            'characters' => $server === 'classic' ? Character::where('user_id', $user->id)->orderBy('id')->get(['id', 'name', 'level']) : collect(),
            // the free monthly package this purchase gives: chosen here, before the payment method
            'picker' => $server === 'classic' && MonthlyPackage::qualifies((int) $quote['tokens'], (bool) $package->grants_emblem) ? $this->picker($user) : null,
        ]);
    }

    /**
     * What the package picker shows: the offered packages (the month's one first) and the
     * buyer's ninjas with the packages each has already.
     */
    private function picker(User $user): array
    {
        $featured = MonthlyPackage::current()['key'];
        $characters = Character::where('user_id', $user->id)->orderBy('id')->get(['id', 'name', 'level']);
        $owned = GameDb::table('monthly_package_claims')->whereIn('character_id', $characters->pluck('id'))->get(['character_id', 'package'])
            ->groupBy('character_id')->map(fn ($rows) => $rows->pluck('package')->all());
        // packages every ninja of the account has: nothing left to claim them on
        $ownedAll = $characters->isEmpty() ? [] : array_keys(MonthlyPackage::PACKAGES);
        foreach ($characters as $c) {
            $ownedAll = array_intersect($ownedAll, $owned[$c->id] ?? []);
        }

        return [
            'packages' => array_map(fn ($k) => [
                'key' => $k,
                'name' => preg_replace('/ Package$/', '', MonthlyPackage::PACKAGES[$k][2]),
                'featured' => $k === $featured,
                'art' => is_file(public_path("img/packages/$k.webp")),
            ], MonthlyPackage::offered()),
            'characters' => $characters,
            'owned' => $owned,
            'ownedAll' => array_values($ownedAll),
        ];
    }

    /**
     * The buyer's choice of the free package and how it arrives.
     *
     * @return array{string, string} package key, delivery
     */
    private function packageChoice(array $data, User $user, ?int $characterId): array
    {
        $key = (string) ($data['monthly_package'] ?? '');
        if (!in_array($key, MonthlyPackage::offered(), true)) {
            throw ValidationException::withMessages(['monthly_package' => 'Choose your free package.']);
        }
        $name = MonthlyPackage::PACKAGES[$key][2];
        if (($data['monthly_delivery'] ?? '') === MonthlyPackage::DELIVERY_MAIL) {
            $to = $characterId ? Character::find($characterId) : null;
            if (!$to) {
                throw ValidationException::withMessages(['character_id' => 'Choose the ninja the package is mailed to.']);
            }
            if (MonthlyPackage::claimedBy($to, $key)) {
                throw ValidationException::withMessages(['monthly_package' => "{$to->name} already has the $name. Choose another package or another ninja."]);
            }

            return [$key, MonthlyPackage::DELIVERY_MAIL];
        }
        if (in_array($key, $this->picker($user)['ownedAll'], true)) {
            throw ValidationException::withMessages(['monthly_package' => "Every ninja of yours already has the $name. Choose another package."]);
        }

        return [$key, MonthlyPackage::DELIVERY_GAME];
    }

    /** Choose the package of a bought claim that has no choice yet (reseller codes, older orders). */
    public function package(Request $request): View|RedirectResponse
    {
        $user = $request->user();
        $count = MonthlyPackage::unassigned($user);
        if ($count <= 0) {
            return redirect()->route('site.store');
        }

        return view('site.store.package', ['picker' => $this->picker($user), 'count' => $count]);
    }

    public function choosePackage(Request $request): RedirectResponse
    {
        $user = $request->user();
        $data = $request->validate([
            'monthly_package' => ['required', 'string', 'max:20'],
            'monthly_delivery' => ['nullable', Rule::in([MonthlyPackage::DELIVERY_GAME, MonthlyPackage::DELIVERY_MAIL])],
            'character_id' => ['nullable', 'integer'],
        ], ['monthly_package.required' => 'Choose your free package.']);
        $characterId = empty($data['character_id']) ? null : Character::where('id', $data['character_id'])->where('user_id', $user->id)->value('id');
        [$key, $delivery] = $this->packageChoice($data, $user, $characterId);

        $result = MonthlyPackage::choose($user, $key, $delivery, $characterId ? Character::find($characterId) : null);
        $name = MonthlyPackage::PACKAGES[$key][2];
        $back = redirect()->route('site.store');

        return match ($result) {
            'mailed' => $back->with('status', "Your $name is in the in-game mail of your ninja."),
            'waiting' => $back->with('status', "Your $name waits in the game: open the Package button in the left menu."),
            default => $back->withErrors(['store' => 'You have no free package to choose right now.']),
        };
    }

    public function purchase(Request $request, TokenPackage $package): RedirectResponse
    {
        abort_unless($package->onSale(), 404);
        $user = $request->user();

        $data = $request->validate([
            'server' => ['required', Rule::in(array_keys(GameServers::enabled()))],
            'pay' => ['required', 'string', 'max:40'],
            'coin' => ['nullable', 'string', 'max:20'],
            'character_id' => ['nullable', 'integer'],
            'monthly_package' => ['nullable', 'string', 'max:20'],
            'monthly_delivery' => ['nullable', Rule::in([MonthlyPackage::DELIVERY_GAME, MonthlyPackage::DELIVERY_MAIL])],
            'agree' => ['accepted'],
        ], [
            'pay.required' => 'Choose a payment method.',
            'agree.accepted' => 'Please confirm you have read the terms.',
        ]);

        $server = $data['server'];
        abort_unless(in_array($package->server, ['all', $server], true), 404);
        if ($this->hasEmblemAlready($user, $package, $server)) {
            throw ValidationException::withMessages(['pay' => 'Your account already has the Ninja Emblem.']);
        }
        if (($refusal = $this->passPlusRefusal($user, $package)) !== null) {
            throw ValidationException::withMessages(['pay' => $refusal]);
        }

        $characterId = null;
        if (!empty($data['character_id']) && $server === 'classic') {
            $characterId = Character::where('id', $data['character_id'])->where('user_id', $user->id)->value('id');
            if (!$characterId) {
                throw ValidationException::withMessages(['character_id' => 'Choose one of your own characters.']);
            }
        }

        // The deal shown on the page (sale, first top-up bonus) is fixed into the order now.
        $quote = StoreOffers::quote($package, $user, $server);
        // the free monthly package of this purchase, and how it arrives
        // (a request without the choice leaves the claim open: it is chosen later on the Store page)
        [$monthly, $delivery] = $server === 'classic' && filled($data['monthly_package'] ?? null)
            && MonthlyPackage::qualifies((int) $quote['tokens'], (bool) $package->grants_emblem)
            ? $this->packageChoice($data, $user, $characterId)
            : [null, null];
        $country = $this->country($request);
        [$method, $cardMethod, $coin] = $this->choice($data, $user, (int) $quote['price_cents'], $country);

        $limitKey = 'store-orders:' . $user->id;
        if (RateLimiter::tooManyAttempts($limitKey, self::ORDERS_PER_HOUR)) {
            throw ValidationException::withMessages(['pay' => 'Too many orders in a short time. Please try again later.']);
        }
        $open = PaymentOrder::where('user_id', $user->id)->where('method', $method)->where('status', PaymentOrder::STATUS_PENDING)->count();
        if ($open >= ($method === PaymentOrder::METHOD_CARD ? self::MAX_OPEN_CARD : self::MAX_OPEN_CRYPTO)) {
            throw ValidationException::withMessages(['pay' => 'You have several unpaid orders. Finish or cancel one of them in Your Orders on the Store page.']);
        }
        RateLimiter::hit($limitKey, 3600);

        $order = PaymentOrder::fromPackage($package, $user, $server, $quote, $method, $characterId, $request->ip());
        $order->pay_method = $cardMethod;
        $order->country = $country;
        $order->monthly_package = $monthly;
        $order->monthly_delivery = $delivery;
        $order->save();

        if ($method === PaymentOrder::METHOD_CARD) {
            try {
                return redirect()->away(CardPayments::start($order, (string) $user->email));
            } catch (\Throwable $e) {
                Log::error('Card checkout failed: ' . $e->getMessage(), ['order' => $order->public_id]);
                $order->forceFill(['status' => PaymentOrder::STATUS_FAILED, 'staff_note' => 'No card gateway answered.'])->save();

                return back()->withInput()->withErrors(['pay' => 'Card payments are not available right now. Nothing was charged. Please try again in a few minutes, or pay with crypto.']);
            }
        }

        try {
            NowPayments::createPayment($order, $coin);
        } catch (PaymentRefused $e) {
            $order->delete();   // never reached a payment

            return back()->withInput()->withErrors(['coin' => $e->getMessage()]);
        } catch (\Throwable $e) {
            Log::error('Crypto payment failed: ' . $e->getMessage(), ['order' => $order->public_id]);
            $order->forceFill(['status' => PaymentOrder::STATUS_FAILED, 'staff_note' => 'The crypto payment could not be created.'])->save();

            return back()->withInput()->withErrors(['pay' => 'Crypto payments are not available right now. Nothing was charged. Please try again in a few minutes.']);
        }

        return redirect()->route('site.store.order', $order->public_id);
    }

    /**
     * What the player picked: "crypto" with a coin, or "card:<method>" of the methods the
     * checkout offered them (their country, the price's minimum, the card limits).
     *
     * @return array{string, ?string, ?string} order method, card method, coin
     */
    private function choice(array $data, User $user, int $priceCents, ?string $country): array
    {
        $pay = (string) $data['pay'];
        if ($pay === 'crypto') {
            $coins = NowPayments::enabled() ? CryptoCoins::all() : [];
            if ($coins === []) {
                throw ValidationException::withMessages(['pay' => 'Crypto payments are not available right now.']);
            }
            $coin = strtolower((string) ($data['coin'] ?? ''));
            if (!isset($coins[$coin])) {
                throw ValidationException::withMessages(['coin' => 'Choose the coin you want to pay with.']);
            }

            return [PaymentOrder::METHOD_CRYPTO, null, $coin];
        }

        $notice = CardMethods::enabled() ? CardPayments::notice() : null;
        $cards = CardMethods::enabled() && $notice === null ? CardMethods::forCheckout($priceCents, $country) : [];
        $key = str_starts_with($pay, 'card:') ? substr($pay, 5) : '';
        if (!isset($cards[$key])) {
            throw ValidationException::withMessages(['pay' => $notice ?? 'Choose a payment method.']);
        }
        if (!$cards[$key]['ok']) {
            throw ValidationException::withMessages(['pay' => $cards[$key]['label'] . ' works for prices from ' . TokenPackage::money($cards[$key]['min_cents']) . ' ' . strtoupper((string) config('payments.currency')) . '.']);
        }
        if ($refusal = CardPayments::refusal($user)) {
            throw ValidationException::withMessages(['pay' => $refusal]);
        }

        return [PaymentOrder::METHOD_CARD, $key, null];
    }

    /** Emblem-only package while the account already has the emblem for good (classic server); the free trial may buy it. */
    private function hasEmblemAlready(User $user, TokenPackage $package, string $server): bool
    {
        return $server === 'classic' && $package->grants_emblem && $user->hasLastingEmblem() && (int) $package->tokens === 0;
    }

    /** Emblem+ of the Seasonal Pass: for accounts with a Ninja Emblem for good, once per pass. */
    private function passPlusRefusal(User $user, TokenPackage $package): ?string
    {
        if (!str_starts_with((string) $package->code, 'pass.plus.')) {
            return null;
        }
        if (!$user->hasLastingEmblem()) {
            return 'Emblem+ is for Ninja Emblem players: get your Ninja Emblem first.';
        }
        if (\App\Game\Pass\SeasonPass::hasPlus((int) $user->id)) {
            return 'You have Emblem+ for this pass already.';
        }

        return null;
    }

    private function ownOrder(Request $request, string $publicId): PaymentOrder
    {
        return PaymentOrder::where('public_id', $publicId)->where('user_id', $request->user()->id)->firstOrFail();
    }

    /** The order, and for crypto our payment screen: amount, address, QR code, countdown. */
    public function order(Request $request, string $publicId): View
    {
        $order = $this->ownOrder($request, $publicId);
        $paying = $order->isCrypto() && $order->status === PaymentOrder::STATUS_PENDING && filled($order->pay_address);

        return view('site.store.order', [
            'order' => $order,
            'coin' => $order->isCrypto() && $order->pay_currency ? CryptoCoins::get($order->pay_currency) : null,
            'paying' => $paying,
            'qr' => $paying ? $this->qr((string) $order->pay_address) : null,
            'coins' => $this->canSwitchCoin($order) ? CryptoCoins::all() : [],
        ]);
    }

    /** The payment page asks every few seconds; an open crypto order is checked with NOWPayments. */
    public function status(Request $request, string $publicId): JsonResponse
    {
        $order = $this->ownOrder($request, $publicId);
        if ($order->isCrypto() && $order->isOpen()) {
            NowPayments::sync($order);
            $order->refresh();
        }

        return response()->json(['status' => $order->status, 'label' => $order->statusLabel()]);
    }

    /** The player calls off an unpaid order (PaymentOrder::canBeCancelled). */
    public function cancel(Request $request, string $publicId): RedirectResponse
    {
        $order = $this->ownOrder($request, $publicId);
        // a crypto payment already on its way shows up here first
        if ($order->isCrypto() && $order->canBeCancelled()) {
            try {
                NowPayments::sync($order);
            } catch (\Throwable $e) {
                Log::warning('Order check before cancelling failed: ' . $e->getMessage(), ['order' => $order->public_id]);
            }
        }

        $done = DB::transaction(function () use ($order) {
            $locked = PaymentOrder::whereKey($order->id)->lockForUpdate()->first();
            if (!$locked || !$locked->canBeCancelled()) {
                return false;
            }
            $locked->forceFill([
                'status' => PaymentOrder::STATUS_CANCELLED,
                'staff_note' => trim($locked->staff_note . ' Cancelled by the player ' . now()->format('d M Y H:i') . '.'),
            ])->save();

            return true;
        });

        $back = redirect()->route('site.store.order', $order->public_id);

        return $done
            ? $back->with('status', 'Order cancelled.')
            : $back->withErrors(['store' => 'This order can no longer be cancelled. If you paid for it, it will be delivered.']);
    }

    /** Another coin (or a new price lock after the countdown ran out) while nothing has arrived. */
    public function switchCoin(Request $request, string $publicId): RedirectResponse
    {
        $order = $this->ownOrder($request, $publicId);
        abort_unless($this->canSwitchCoin($order), 404);

        $coin = strtolower((string) $request->validate(['coin' => ['required', 'string', 'max:20']])['coin']);
        if (!isset(CryptoCoins::all()[$coin])) {
            throw ValidationException::withMessages(['coin' => 'Choose the coin you want to pay with.']);
        }
        $key = 'store-coin:' . $order->id;
        if (RateLimiter::tooManyAttempts($key, 10)) {
            throw ValidationException::withMessages(['coin' => 'Too many changes in a short time. Please try again later.']);
        }
        RateLimiter::hit($key, 3600);

        try {
            NowPayments::createPayment($order, $coin);
        } catch (PaymentRefused $e) {
            return back()->withErrors(['coin' => $e->getMessage()]);
        } catch (\Throwable $e) {
            Log::error('Crypto payment failed: ' . $e->getMessage(), ['order' => $order->public_id]);

            return back()->withErrors(['coin' => 'Crypto payments are not available right now. Please try again in a few minutes.']);
        }

        return redirect()->route('site.store.order', $order->public_id);
    }

    /** A crypto order from the last day with nothing received can start a new payment. */
    private function canSwitchCoin(PaymentOrder $order): bool
    {
        return $order->isCrypto() && $order->credited_at === null && NowPayments::enabled()
            && in_array($order->status, [PaymentOrder::STATUS_PENDING, PaymentOrder::STATUS_EXPIRED, PaymentOrder::STATUS_FAILED], true)
            && (float) $order->actually_paid <= 0
            && $order->created_at->gt(now()->subDay());
    }

    /** A coin's logo from our own address (checked copy, see CryptoCoins::logo). */
    public function coinLogo(string $code): Response
    {
        $svg = CryptoCoins::logo($code);

        return response($svg, 200, [
            'Content-Type' => 'image/svg+xml',
            'Content-Security-Policy' => "default-src 'none'; style-src 'unsafe-inline'; img-src data:; sandbox",
            'X-Content-Type-Options' => 'nosniff',
            // our copy for a week (Cloudflare keeps it too); the ticker badge only until the real logo is copied
            'Cache-Control' => CryptoCoins::hasLogo($code) ? 'public, max-age=604800' : 'public, max-age=600',
        ]);
    }

    private function qr(string $text): string
    {
        return (new QRCode(new QROptions([
            'outputType' => QROutputInterface::MARKUP_SVG,
            'outputBase64' => true,
            'eccLevel' => EccLevel::M,
        ])))->render($text);
    }
}
