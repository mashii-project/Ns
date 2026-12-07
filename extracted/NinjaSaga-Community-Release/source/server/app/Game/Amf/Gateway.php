<?php

namespace App\Game\Amf;

use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\GameSession;
use Illuminate\Contracts\Cache\LockTimeoutException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;
use SabreAMF_Const;
use SabreAMF_InputStream;
use SabreAMF_Message;
use SabreAMF_OutputStream;

/**
 * AMF gateway of the Ninja Saga 3.3 client (NetConnection -> POST /amf/).
 *
 * Only the calls listed in Registry exist; everything else is refused and logged.
 * Calls of one account run one at a time (no double-spend races), and every
 * authenticated call must carry a live session key as its first argument.
 */
class Gateway extends Controller
{
    private const MAX_PAYLOAD_BYTES = 262144;
    private const MAX_BODIES = 10;
    private const IP_CALLS_PER_MINUTE = 900;
    private const LOCK_SECONDS = 20;
    private const LOCK_WAIT_SECONDS = 10;

    public function __invoke(Request $request)
    {
        $raw = $request->getContent();
        if ($raw === '') {
            return response('Genjutsu AMF gateway', 200)->header('Content-Type', 'text/plain');
        }
        if (strlen($raw) > self::MAX_PAYLOAD_BYTES) {
            return response('Payload too large', 413);
        }

        try {
            $message = new SabreAMF_Message();
            $message->deserialize(new SabreAMF_InputStream($raw));
        } catch (\Throwable $e) {
            Log::channel('game')->notice('AMF decode failed', ['ip' => $request->ip(), 'error' => $e->getMessage()]);
            return response('Invalid AMF data', 400);
        }

        $bodies = $message->getBodies();
        if (config('app.debug')) {
            Log::channel('game')->debug('amf raw', ['head' => bin2hex(substr($raw, 0, 160))]);
        }
        if (count($bodies) > self::MAX_BODIES) {
            return response('Too many calls', 413);
        }

        $reply = new SabreAMF_Message();
        $amf3 = $message->getEncoding() === SabreAMF_Const::AMF3;
        // AMF3 callers get an AMF3 reply (packet version 3, values wrapped by SabreAMF).
        $reply->setEncoding($amf3 ? SabreAMF_Const::AMF3 : SabreAMF_Const::AMF0);

        foreach ($bodies as $body) {
            $target = is_string($body['target'] ?? null) ? $body['target'] : '';
            $args = $body['data'] ?? [];
            if ($args instanceof \stdClass) {
                $args = (array) $args;
            }
            $args = is_array($args) ? array_values($args) : [$args];

            $started = microtime(true);
            $result = $this->call(new Context($target, $args, $request->ip()));
            Log::channel('game')->debug('amf', [
                'call' => mb_substr($target, 0, 80),
                'ms' => (int) round((microtime(true) - $started) * 1000),
                'status' => is_array($result) ? ($result['status'] ?? null) : null,
            ]);

            $reply->addBody([
                'target' => ($body['response'] ?? '/1') . '/onResult',
                'response' => 'null',
                'data' => self::toAmf($result),
            ]);
        }

        $out = new SabreAMF_OutputStream();
        $reply->serialize($out);

        return response($out->getRawData())->header('Content-Type', 'application/x-amf');
    }

    private function call(Context $ctx): mixed
    {
        $route = Registry::find($ctx->target);
        if ($route === null) {
            Log::channel('game')->warning('AMF call not implemented', ['call' => mb_substr($ctx->target, 0, 80), 'ip' => $ctx->ip, 'argc' => count($ctx->args)]);
            return ['status' => 0, 'error' => 'This feature is not available yet.'];
        }
        [$class, $method, $auth] = $route;
        \App\Game\Support\Wallet::forgetRequest();

        if ($limited = $this->rateLimit($ctx)) {
            return $limited;
        }

        try {
            if ($auth !== Registry::PUBLIC) {
                $this->authenticate($ctx, $auth);
                if (\App\Support\GameMaintenance::blocks($ctx->user?->id)) {
                    $ctx->session?->delete();

                    return ['status' => 0, 'error' => \App\Support\GameMaintenance::message()];
                }
            }

            if ($ctx->user === null) {
                return app($class)->{$method}($ctx);
            }

            // One call at a time per account.
            $lock = Cache::lock('amf-account:' . $ctx->user->id, self::LOCK_SECONDS);
            try {
                $lock->block(self::LOCK_WAIT_SECONDS);
            } catch (LockTimeoutException) {
                return ['status' => 0, 'error' => 'Server is busy, please try again.'];
            }
            try {
                return self::withFreeTokens($ctx, app($class)->{$method}($ctx));
            } finally {
                $lock->release();
            }
        } catch (GameError $e) {
            return $e->toPayload();
        } catch (\Throwable $e) {
            Log::channel('game')->error('AMF service error', [
                'call' => $ctx->target,
                'user' => $ctx->user?->id,
                'char' => $ctx->character?->id,
                'error' => $e->getMessage(),
                'at' => $e->getFile() . ':' . $e->getLine(),
            ]);
            return ['status' => 0, 'error' => config('app.debug') ? $ctx->target . ': ' . $e->getMessage() : 'Something went wrong. Please try again.'];
        }
    }

    /**
     * Every reply that changes the HUD's balances (update_inventory) also carries the Free Token
     * part of the token figure, so the client's two bars always add up. Most 3.3 purchases answer
     * without update_inventory (the client takes the price off its own token figure), so a reply
     * of a request that changed the Free Tokens carries them as free_token_now: without it the HUD
     * showed the purchase coming off the tokens and the Free Tokens untouched.
     */
    private static function withFreeTokens(Context $ctx, mixed $result): mixed
    {
        if ($ctx->user === null) {
            return $result;
        }
        $id = (int) $ctx->user->id;
        $changed = !empty(\App\Support\FreeTokens::$changed[$id]);
        unset(\App\Support\FreeTokens::$changed[$id]);
        if (is_array($result) && isset($result['update_inventory']) && is_array($result['update_inventory'])) {
            $result['update_inventory'] += \App\Support\FreeTokens::fields($id);
        } elseif ($changed && is_array($result) && !array_is_list($result)) {
            $result['free_token_now'] = \App\Support\FreeTokens::fields($id);
        }

        return $result;
    }

    private function authenticate(Context $ctx, string $auth): void
    {
        $key = $ctx->args[0] ?? null;
        $session = is_string($key) ? GameSession::findValid($key) : null;
        if ($session === null) {
            // "1001"-style codes make the client show its "session expired, log in again" screen.
            throw GameError::reply(['status' => 0, 'error' => '1001']);
        }
        $user = $session->user;
        if ($user === null || $user->isBanned()) {
            $session->delete();
            throw GameError::reply(['status' => 0, 'error' => '1001']);
        }
        $session->touchActivity();
        $ctx->session = $session;
        $ctx->user = $user;

        if ($session->character_id !== null) {
            $character = Character::where('id', $session->character_id)->where('user_id', $user->id)->first();
            $ctx->character = $character;
        }
        if ($auth === Registry::CHARACTER && $ctx->character === null) {
            throw GameError::reply(['status' => 0, 'error' => '1001']);
        }
    }

    private function rateLimit(Context $ctx): ?array
    {
        $key = 'amf-ip:' . $ctx->ip;
        if (RateLimiter::tooManyAttempts($key, self::IP_CALLS_PER_MINUTE)) {
            return ['status' => 0, 'error' => 'Too many requests. Please slow down.'];
        }
        RateLimiter::hit($key, 60);

        return null;
    }

    /** PHP arrays -> AMF3: lists stay arrays, everything keyed becomes an object. */
    public static function toAmf(mixed $v): mixed
    {
        if (is_array($v)) {
            if (array_is_list($v)) {
                return array_map([self::class, 'toAmf'], $v);
            }
            $o = new \stdClass();
            foreach ($v as $k => $x) {
                $o->{$k} = self::toAmf($x);
            }
            return $o;
        }
        if ($v instanceof \stdClass) {
            return self::toAmf((array) $v);
        }

        return $v;
    }
}
