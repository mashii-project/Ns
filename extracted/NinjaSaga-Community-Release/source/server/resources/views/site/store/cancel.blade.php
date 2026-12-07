{{-- The cancel button of an order nothing has been paid for yet (StoreController::cancel). --}}
@if($order->canBeCancelled())
    <form class="order-cancel" method="post" action="{{ route('site.store.order.cancel', $order->public_id) }}" data-confirm="Cancel order {{ $order->public_id }}? Nothing has been paid for it yet." data-no-pjax>
        @csrf
        <button class="{{ $class ?? 'linkish' }}" type="submit">{{ $label ?? 'Cancel' }}</button>
    </form>
@endif
