<?php

namespace App\Http\Controllers\Payments;

use App\Http\Controllers\Controller;
use App\Payments\CardPayments;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Log;

/** Receives "paid" calls from the card gateways (see CardPayments::handleCallback). */
class CardCallbackController extends Controller
{
    public function __invoke(Request $request, string $gateway): Response
    {
        [$status, $body] = CardPayments::handleCallback($gateway, $request);
        Log::info('Card payment callback', ['gateway' => $gateway, 'order' => $request->query('order'), 'result' => $body, 'http' => $status]);

        return response($body, $status)->header('Content-Type', 'text/plain');
    }
}
