<?php

namespace App\Http\Controllers\Payments;

use App\Http\Controllers\Controller;
use App\Payments\NowPayments;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Log;

/** Receives payment notifications from NOWPayments. */
class NowPaymentsIpnController extends Controller
{
    public function __invoke(Request $request): Response
    {
        $raw = (string) $request->getContent();

        if (strlen($raw) > 20000 || !NowPayments::validSignature($raw, $request->header('x-nowpayments-sig'))) {
            Log::warning('NOWPayments IPN refused: bad signature', ['ip' => $request->ip()]);
            return response('invalid signature', 403);
        }

        $data = json_decode($raw, true);
        $result = NowPayments::handleNotification($data);
        Log::info('NOWPayments IPN', ['order' => $data['order_id'] ?? null, 'status' => $data['payment_status'] ?? null, 'result' => $result]);

        return response('ok', 200);
    }
}
