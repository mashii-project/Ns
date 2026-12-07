<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\PaymentOrder;
use App\Models\Reseller;
use App\Models\ResellerAudit;
use App\Models\ResellerCode;
use App\Models\ResellerDiscountCode;
use App\Payments\CardMethods;
use App\Payments\CardPayments;
use App\Payments\CryptoCoins;
use App\Payments\NowPayments;
use App\Payments\PaymentRefused;
use App\Resellers\CodeVault;
use App\Resellers\Countries;
use App\Resellers\Stock;
use App\Resellers\Vetting;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

/**
 * Becoming a reseller (rules and application) and the Reseller Panel: buy gift cards with a cart,
 * see the cards and which are redeemed, and the public profile buyers see in the Store.
 */
class ResellerController extends Controller
{
    private function own(Request $request): ?Reseller
    {
        return Reseller::where('user_id', $request->user()->id)->first();
    }

    private function approved(Request $request): Reseller
    {
        $reseller = $this->own($request);
        abort_unless($reseller?->isApproved(), 404);

        return $reseller;
    }

    public function index(Request $request): View
    {
        $reseller = $this->own($request);
        $reapply = $reseller?->status === Reseller::REJECTED && $reseller->reviewed_at?->lt(now()->subDays((int) config('resellers.reapply_days', 30)));

        return view('site.resellers.index', [
            'reseller' => $reseller,
            'canApply' => $reseller === null || $reapply,
            'countries' => Countries::all(),
            'tiers' => Stock::tiers(),
            'maxDiscount' => (int) config('resellers.max_discount', 30),
        ]);
    }

    public function apply(Request $request): RedirectResponse
    {
        $user = $request->user();
        $existing = $this->own($request);
        $reapply = $existing?->status === Reseller::REJECTED && $existing->reviewed_at?->lt(now()->subDays((int) config('resellers.reapply_days', 30)));
        abort_unless($existing === null || $reapply, 404);

        $data = $request->validate([
            'display_name' => ['required', 'string', 'min:3', 'max:40', 'regex:/^[\pL\pN ._-]+$/u'],
            'countries' => ['required', 'array', 'min:1', 'max:10'],
            'countries.*' => ['string', Rule::in(array_keys(Countries::all()))],
            'contact' => ['required', 'string', 'min:5', 'max:500'],
            'public_contact' => ['required', 'string', 'min:5', 'max:500'],
            'payment_info' => ['required', 'string', 'min:3', 'max:1000'],
            'plan' => ['required', 'string', 'min:30', 'max:1000'],
            'about' => ['nullable', 'string', 'max:500'],
            'rules' => ['accepted'],
        ], [
            'rules.accepted' => 'Please read and accept the reseller rules.',
            'plan.min' => 'Tell us a little more about how you will sell (at least 30 characters).',
        ], ['public_contact' => 'contact for buyers', 'payment_info' => 'payment methods']);

        $check = Vetting::score($user);
        $status = $user->isBanned() ? Reseller::REJECTED : Vetting::decision($check['score']);
        $reseller = $existing ?? new Reseller(['user_id' => $user->id]);
        $reseller->fill([
            'status' => $status,
            'display_name' => trim($data['display_name']),
            'countries' => array_values(array_unique($data['countries'])),
            'contact' => trim($data['contact']),
            'public_contact' => trim($data['public_contact']),
            'payment_info' => trim($data['payment_info']),
            'plan' => trim($data['plan']),
            'about' => filled($data['about'] ?? null) ? trim($data['about']) : null,
            'score' => $check['score'],
            'score_notes' => $check['notes'],
        ]);
        $reseller->forceFill([
            'reviewed_at' => $status === Reseller::PENDING ? null : now(),
            'approved_at' => $status === Reseller::APPROVED ? now() : null,
            'staff_note' => $status === Reseller::PENDING ? null : 'Decided automatically (score ' . $check['score'] . ').',
        ])->save();
        ResellerAudit::log('applied', ['reseller_id' => $reseller->id], ['score' => $check['score'], 'status' => $status]);

        return redirect()->route('site.resellers')->with('status', match ($status) {
            Reseller::APPROVED => 'Welcome aboard! Your Reseller Panel is open.',
            Reseller::PENDING => 'Thank you! Staff will review your application soon.',
            default => self::autoRejected(),
        });
    }

    /** What an applicant reads when the automatic check turned the application down. */
    public static function autoRejected(): string
    {
        return 'Your application was declined automatically by our system. If you want a person to review it, join our Discord and message an admin.';
    }

    public function panel(Request $request): View
    {
        $reseller = $this->approved($request);
        $packages = Stock::packages();
        $held = ResellerCode::where('reseller_id', $reseller->id)->where('status', ResellerCode::STOCK)
            ->selectRaw('token_package_id, count(*) as n')->groupBy('token_package_id')->pluck('n', 'token_package_id');
        $sold = ResellerCode::where('reseller_id', $reseller->id)->where('status', ResellerCode::SOLD)
            ->selectRaw('token_package_id, count(*) as n')->groupBy('token_package_id')->pluck('n', 'token_package_id');
        $tab = $request->query('cards') === 'sold' ? 'sold' : 'unused';
        $cards = ResellerCode::where('reseller_id', $reseller->id)
            ->where('status', $tab === 'sold' ? ResellerCode::SOLD : ResellerCode::STOCK)
            ->with('package:id,name')->latest('id')->paginate(50, ['*'], 'page')->withQueryString();

        return view('site.resellers.panel', [
            'reseller' => $reseller,
            'packages' => $packages,
            'held' => $held,
            'sold' => $sold,
            'limit' => Stock::limit($reseller),
            'heldTotal' => (int) $held->sum(),
            'discount' => Stock::discount($reseller),
            'next' => Stock::nextTier($reseller),
            'coins' => NowPayments::enabled() ? CryptoCoins::all() : [],
            'cards' => CardMethods::enabled() && CardPayments::notice() === null
                ? CardMethods::forCheckout((int) $packages->min('price_cents'), $this->country($request)) : [],
            'orders' => PaymentOrder::where('user_id', $reseller->user_id)->where('kind', 'reseller')->latest()->limit(10)->get(),
            'giftCards' => $cards,
            'tab' => $tab,
            'countries' => Countries::all(),
        ]);
    }

    /** A card's code, for its reseller only (each reveal is in the audit log). */
    public function reveal(Request $request, int $card): \Illuminate\Http\JsonResponse
    {
        $reseller = $this->approved($request);
        $code = ResellerCode::where('id', $card)->where('reseller_id', $reseller->id)->whereIn('status', [ResellerCode::STOCK, ResellerCode::SOLD])->firstOrFail();
        if (!RateLimiter::attempt('reseller-reveal:' . $reseller->id, 300, fn () => true, 3600)) {
            abort(429, 'Too many cards opened. Please try again later.');
        }
        $plain = CodeVault::open($code->code_enc);
        ResellerAudit::log('card_shown', ['reseller_id' => $reseller->id, 'code_id' => $code->id]);

        return response()->json(['code' => substr($plain, 0, 8) . '-' . substr($plain, 8)])->header('Cache-Control', 'no-store');
    }

    /** Every unused card of the reseller as a text file (one "package: code" a line). */
    public function export(Request $request): \Symfony\Component\HttpFoundation\Response
    {
        $reseller = $this->approved($request);
        $lines = [];
        foreach (ResellerCode::where('reseller_id', $reseller->id)->where('status', ResellerCode::STOCK)->with('package:id,name')->orderBy('id')->cursor() as $code) {
            $plain = CodeVault::open($code->code_enc);
            $lines[] = ($code->package?->name ?? 'Gift card') . ': ' . substr($plain, 0, 8) . '-' . substr($plain, 8);
        }
        ResellerAudit::log('cards_exported', ['reseller_id' => $reseller->id], ['cards' => count($lines)]);

        return response(implode("\r\n", $lines) . "\r\n", 200, [
            'Content-Type' => 'text/plain; charset=utf-8',
            'Content-Disposition' => 'attachment; filename="genjutsu-gift-cards-' . now()->format('Y-m-d') . '.txt"',
            'Cache-Control' => 'no-store',
        ]);
    }

    public function profile(Request $request): RedirectResponse
    {
        $reseller = $this->approved($request);
        $data = $request->validate([
            'display_name' => ['required', 'string', 'min:3', 'max:40', 'regex:/^[\pL\pN ._-]+$/u'],
            'about' => ['nullable', 'string', 'max:500'],
            'public_contact' => ['required', 'string', 'min:5', 'max:500'],
            'payment_info' => ['required', 'string', 'min:3', 'max:1000'],
            'countries' => ['required', 'array', 'min:1', 'max:10'],
            'countries.*' => ['string', Rule::in(array_keys(Countries::all()))],
        ], [], ['public_contact' => 'contact for buyers', 'payment_info' => 'payment methods']);

        $reseller->fill([
            'display_name' => trim($data['display_name']),
            'about' => filled($data['about'] ?? null) ? trim($data['about']) : null,
            'public_contact' => trim($data['public_contact']),
            'payment_info' => trim($data['payment_info']),
            'countries' => array_values(array_unique($data['countries'])),
        ])->save();
        ResellerAudit::log('profile_changed', ['reseller_id' => $reseller->id]);

        return redirect()->route('site.resellers.panel')->with('status', 'Profile saved.')->withFragment('profile');
    }

    /** Buy gift cards: a cart of packages (any number), paid with crypto or card. */
    public function stock(Request $request): RedirectResponse
    {
        $reseller = $this->approved($request);
        $data = $request->validate([
            'qty' => ['required', 'array'],
            'qty.*' => ['nullable', 'integer', 'min:0', 'max:1000'],
            'pay' => ['required', 'string', 'max:40'],
            'discount_code' => ['nullable', 'string', 'max:40'],
        ], ['qty.required' => 'Add at least one gift card to your cart.']);

        $lines = Stock::cart((array) $data['qty']);
        $count = array_sum(array_map(fn ($l) => $l[1], $lines));
        if ($count < 1) {
            throw ValidationException::withMessages(['qty' => 'Add at least one gift card to your cart.']);
        }
        $room = Stock::limit($reseller) - Stock::held($reseller);
        if ($count > $room) {
            throw ValidationException::withMessages(['qty' => $room > 0
                ? "You can hold $room more unsold cards right now. Your limit grows with your sales."
                : 'You hold as many unsold cards as you can. Sell some first; your limit grows with your sales.']);
        }

        $code = null;
        if (filled($data['discount_code'] ?? null)) {
            if (!RateLimiter::attempt('reseller-code:' . $reseller->id, 10, fn () => true, 3600)) {
                throw ValidationException::withMessages(['discount_code' => 'Too many tries. Please try again later.']);
            }
            $code = ResellerDiscountCode::where('code', ResellerDiscountCode::normalize($data['discount_code']))->first();
            if ($refusal = $code ? $code->refusal($reseller) : 'This discount code is not valid.') {
                throw ValidationException::withMessages(['discount_code' => $refusal]);
            }
        }
        [, $total] = Stock::totals($reseller, $lines, $code ? (int) $code->percent : 0);

        $pay = (string) $data['pay'];
        $coin = $cardMethod = null;
        $country = $this->country($request);
        if (str_starts_with($pay, 'card:')) {
            $cardMethod = substr($pay, 5);
            $cards = CardMethods::enabled() && CardPayments::notice() === null ? CardMethods::forCheckout($total, $country) : [];
            if (!isset($cards[$cardMethod])) {
                throw ValidationException::withMessages(['pay' => CardPayments::notice() ?? 'Choose a payment method.']);
            }
            if (!$cards[$cardMethod]['ok']) {
                throw ValidationException::withMessages(['pay' => $cards[$cardMethod]['label'] . ' works for totals from ' . \App\Models\TokenPackage::money($cards[$cardMethod]['min_cents']) . ' ' . strtoupper((string) config('payments.currency')) . '.']);
            }
            if ($refusal = CardPayments::refusal($request->user())) {
                throw ValidationException::withMessages(['pay' => $refusal]);
            }
        } else {
            $coin = strtolower(substr($pay, 7));
            if (!str_starts_with($pay, 'crypto:') || !NowPayments::enabled() || !isset(CryptoCoins::all()[$coin])) {
                throw ValidationException::withMessages(['pay' => 'Choose how you want to pay.']);
            }
        }
        if (PaymentOrder::where('user_id', $reseller->user_id)->where('kind', 'reseller')->where('status', PaymentOrder::STATUS_PENDING)->count() >= 2) {
            throw ValidationException::withMessages(['qty' => 'Pay or cancel your open orders first.']);
        }
        if (!RateLimiter::attempt('reseller-stock:' . $reseller->id, 6, fn () => true, 3600)) {
            throw ValidationException::withMessages(['qty' => 'Too many orders in a short time. Please try again later.']);
        }

        $method = $cardMethod ? PaymentOrder::METHOD_CARD : PaymentOrder::METHOD_CRYPTO;
        $order = Stock::order($reseller, $lines, $request->ip(), $method, $cardMethod, $code, $country);
        ResellerAudit::log('stock_ordered', ['reseller_id' => $reseller->id], ['order' => $order->public_id, 'cards' => $count,
            'lines' => array_map(fn ($l) => $l[0]->name . ' x' . $l[1], $lines), 'method' => $cardMethod ?? $coin, 'code' => $code?->code]);

        if ($cardMethod) {
            try {
                return redirect()->away(CardPayments::start($order, (string) $request->user()->email));
            } catch (\Throwable $e) {
                Log::error('Reseller card payment failed: ' . $e->getMessage(), ['order' => $order->public_id]);
                $order->forceFill(['status' => PaymentOrder::STATUS_FAILED, 'staff_note' => 'No card gateway answered.'])->save();
                throw ValidationException::withMessages(['pay' => 'Card payments are not available right now. Nothing was charged. Please try again in a few minutes, or pay with crypto.']);
            }
        }

        try {
            NowPayments::createPayment($order, $coin);
        } catch (PaymentRefused $e) {
            $order->forceFill(['status' => PaymentOrder::STATUS_FAILED, 'staff_note' => $e->getMessage()])->save();
            throw ValidationException::withMessages(['pay' => $e->getMessage()]);
        } catch (\Throwable $e) {
            Log::error('Reseller crypto payment failed: ' . $e->getMessage(), ['order' => $order->public_id]);
            $order->forceFill(['status' => PaymentOrder::STATUS_FAILED, 'staff_note' => 'The crypto payment could not be created.'])->save();
            throw ValidationException::withMessages(['pay' => 'Crypto payments are not available right now. Please try again in a few minutes.']);
        }

        return redirect()->route('site.store.order', $order->public_id);
    }

    private function country(Request $request): ?string
    {
        $country = strtoupper((string) $request->header('CF-IPCountry'));

        return preg_match('/^[A-Z]{2}$/', $country) && !in_array($country, ['XX', 'T1'], true) ? $country : null;
    }
}
