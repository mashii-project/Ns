<?php

namespace App\Http\Controllers\Install;

use App\Http\Controllers\Controller;
use App\Install\DatabaseCheck;
use App\Install\Installer;
use App\Install\InstallState;
use App\Install\Requirements;
use Carbon\CarbonImmutable;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

/**
 * The installer wizard (/install) of a fresh upload: the install code, a server check, then one
 * short page per part of the setup, a summary and the install. The answers stay in the session
 * (encrypted) until the last step writes them (App\Install\Installer).
 */
class InstallController extends Controller
{
    /** step => title, in order */
    public const STEPS = [
        'check' => 'Server check',
        'site' => 'Website',
        'database' => 'Databases',
        'admin' => 'Admin account',
        'services' => 'Game services',
        'mail' => 'E-mail',
        'payments' => 'Payments',
        'security' => 'Sign-up protection',
        'review' => 'Install',
    ];

    public function index(Request $request): View|RedirectResponse
    {
        if (!$request->session()->get('install.unlocked')) {
            return view('install.code');
        }
        foreach (array_keys(self::STEPS) as $step) {
            if ($step === 'review' || !$this->done($request, $step)) {
                return redirect()->route('install.step', $step);
            }
        }

        return redirect()->route('install.step', 'review');
    }

    public function unlock(Request $request): RedirectResponse
    {
        $key = 'install-code:' . $request->ip();
        if (RateLimiter::tooManyAttempts($key, 5)) {
            throw ValidationException::withMessages(['code' => 'Too many tries. Wait ' . RateLimiter::availableIn($key) . ' seconds.']);
        }
        $request->validate(['code' => ['required', 'string', 'max:64']]);
        if (!InstallState::checkCode((string) $request->input('code'))) {
            RateLimiter::hit($key, 60);
            throw ValidationException::withMessages(['code' => 'That is not the install code of this server.']);
        }
        RateLimiter::clear($key);
        $request->session()->regenerate();
        $request->session()->put('install.unlocked', true);

        return redirect()->route('install.index');
    }

    public function show(Request $request, string $step): View|RedirectResponse
    {
        if (($guard = $this->guard($request, $step)) !== null) {
            return $guard;
        }
        $data = (array) $request->session()->get('install.data', []);

        return view('install.step', [
            'step' => $step,
            'steps' => self::STEPS,
            'values' => $data[$step] ?? $this->defaults($request, $step),
            'checks' => $step === 'check' ? Requirements::check() : null,
            'data' => $data,
        ]);
    }

    public function save(Request $request, string $step): RedirectResponse
    {
        if (($guard = $this->guard($request, $step)) !== null) {
            return $guard;
        }
        $values = match ($step) {
            'check' => $this->saveCheck(),
            'site' => $this->saveSite($request),
            'database' => $this->saveDatabase($request),
            'admin' => $request->validate([
                'username' => ['required', 'regex:/^[A-Za-z0-9_]{3,20}$/'],
                'email' => ['required', 'email:rfc', 'max:120'],
                'password' => ['required', 'string', 'min:12', 'max:120', 'confirmed'],
            ], ['username.regex' => '3 to 20 letters, digits or _.', 'password.confirmed' => 'The two passwords are not the same.']),
            'services' => $request->validate([
                'api_url' => ['required', 'url:http,https', 'max:200'],
            ], ['*.url' => 'An address that starts with http:// or https://.']),
            'mail' => $request->validate([
                'from_address' => ['nullable', 'email:rfc', 'max:120'],
                'brevo_key' => ['nullable', 'string', 'max:255'],
                'mailjet_key' => ['nullable', 'string', 'max:255', 'required_with:mailjet_secret'],
                'mailjet_secret' => ['nullable', 'string', 'max:255', 'required_with:mailjet_key'],
                'resend_key' => ['nullable', 'string', 'max:255'],
            ], ['mailjet_key.required_with' => 'Mailjet needs its API key too.', 'mailjet_secret.required_with' => 'Mailjet needs its secret key too.']),
            'payments' => $request->validate([
                'nowpayments_key' => ['nullable', 'string', 'max:255'],
                'nowpayments_ipn' => ['nullable', 'string', 'max:255', 'required_with:nowpayments_key'],
                'card_wallet' => ['nullable', 'regex:/^0x[0-9a-fA-F]{40}$/'],
            ], ['card_wallet.regex' => 'A Polygon wallet address: 0x and 40 characters.', 'nowpayments_ipn.required_with' => 'NOWPayments needs its IPN secret too.']),
            'security' => $request->validate([
                'captcha_provider' => ['required', 'in:turnstile,recaptcha,none'],
                'captcha_site_key' => ['nullable', 'required_unless:captcha_provider,none', 'string', 'max:255'],
                'captcha_secret' => ['nullable', 'required_unless:captcha_provider,none', 'string', 'max:255'],
            ], ['captcha_site_key.required_unless' => 'Enter the captcha\'s site key, or pick None.',
                'captcha_secret.required_unless' => 'Enter the captcha\'s secret key, or pick None.']),
            default => abort(404),
        };
        if ($step === 'admin') {
            unset($values['password_confirmation']);
        }
        $request->session()->put("install.data.$step", $values);

        return redirect()->route('install.index');
    }

    public function run(Request $request): View|RedirectResponse
    {
        if (!$request->session()->get('install.unlocked')) {
            return redirect()->route('install.index');
        }
        $data = (array) $request->session()->get('install.data', []);
        foreach (array_keys(self::STEPS) as $step) {
            if ($step !== 'review' && !isset($data[$step])) {
                return redirect()->route('install.step', $step);
            }
        }
        if (!Requirements::passed(Requirements::check())) {
            return redirect()->route('install.step', 'check');
        }

        $result = (new Installer($data))->run();
        if ($result['ok']) {
            $request->session()->forget('install');
        }

        return view('install.done', $result + ['data' => $data]);
    }

    /** The code first, then the steps in order. */
    private function guard(Request $request, string $step): ?RedirectResponse
    {
        if (!isset(self::STEPS[$step])) {
            abort(404);
        }
        if (!$request->session()->get('install.unlocked')) {
            return redirect()->route('install.index');
        }
        foreach (array_keys(self::STEPS) as $before) {
            if ($before === $step) {
                return null;
            }
            if (!$this->done($request, $before)) {
                return redirect()->route('install.step', $before);
            }
        }

        return null;
    }

    private function done(Request $request, string $step): bool
    {
        return $request->session()->has("install.data.$step");
    }

    private function saveCheck(): array
    {
        if (!Requirements::passed(Requirements::check())) {
            throw ValidationException::withMessages(['check' => 'Fix the red rows first, then check again.']);
        }

        return ['passed_at' => now()->toIso8601String()];
    }

    private function saveSite(Request $request): array
    {
        // Season 1 of the clan, crew, Arena and Hunting seasons starts on this day (game.seasons.start)
        $today = CarbonImmutable::now((string) config('genjutsu.game_timezone'))->startOfDay();
        $v = $request->validate([
            'name' => ['required', 'string', 'max:40'],
            'url' => ['required', 'url:http,https', 'max:120'],
            'admin_path' => ['required', 'regex:/^[a-z0-9-]{4,40}$/', 'not_in:install,admin,login,register,play,api,amf,cdn,internal'],
            'cloudflare' => ['nullable', 'boolean'],
            'season_start' => ['required', 'date_format:Y-m-d', 'after_or_equal:' . $today->subDays(30)->toDateString(),
                'before_or_equal:' . $today->addDays(90)->toDateString()],
        ], ['url.url' => 'An address that starts with http:// or https://.', 'admin_path.regex' => '4 to 40 small letters, digits or -.',
            'admin_path.not_in' => 'Pick a path nobody guesses.', 'season_start.*' => 'Pick a day from 30 days ago to 90 days ahead.']);
        $v['url'] = rtrim($v['url'], '/');
        $v['cloudflare'] = (bool) ($v['cloudflare'] ?? false);

        return $v;
    }

    private function saveDatabase(Request $request): array
    {
        $v = $request->validate([
            'host' => ['required', 'string', 'max:255'],
            'port' => ['required', 'integer', 'between:1,65535'],
            'username' => ['required', 'string', 'max:64'],
            'password' => ['nullable', 'string', 'max:255'],
            'site_db' => ['required', 'regex:/^[A-Za-z0-9_]{1,64}$/'],
            'game_db' => ['required', 'regex:/^[A-Za-z0-9_]{1,64}$/', 'different:site_db'],
            'use_redis' => ['nullable', 'boolean'],
            'redis_host' => ['nullable', 'required_if:use_redis,1', 'string', 'max:255'],
            'redis_port' => ['nullable', 'required_if:use_redis,1', 'integer', 'between:1,65535'],
            'redis_password' => ['nullable', 'string', 'max:255'],
        ], ['site_db.regex' => 'Letters, digits and _ only.', 'game_db.regex' => 'Letters, digits and _ only.',
            'game_db.different' => 'Use another database than the website\'s.', 'redis_host.required_if' => 'Needed when Redis is on.',
            'redis_port.required_if' => 'Needed when Redis is on.']);

        if ($error = DatabaseCheck::mysql($v)) {
            throw ValidationException::withMessages(['host' => $error]);
        }
        $v['redis'] = null;
        if (!empty($v['use_redis'])) {
            if ($error = DatabaseCheck::redis($v)) {
                throw ValidationException::withMessages(['redis_host' => $error]);
            }
            $v['redis'] = ['host' => $v['redis_host'], 'port' => (int) $v['redis_port'], 'password' => (string) ($v['redis_password'] ?? '')];
        }

        return $v;
    }

    private function defaults(Request $request, string $step): array
    {
        $base = $request->getSchemeAndHttpHost();
        $host = $request->getHost();

        return match ($step) {
            'site' => ['name' => 'Genjutsu', 'url' => $base, 'admin_path' => 'staff-' . Str::lower(Str::random(8)), 'cloudflare' => true,
                'season_start' => CarbonImmutable::now((string) config('genjutsu.game_timezone'))->toDateString()],
            'database' => ['host' => '127.0.0.1', 'port' => 3306, 'username' => 'genjutsu', 'site_db' => 'genjutsu', 'game_db' => 'genjutsu_classic',
                'use_redis' => extension_loaded('redis'), 'redis_host' => '127.0.0.1', 'redis_port' => 6379],
            'services' => ['api_url' => 'http://127.0.0.1'],
            'mail' => ['from_address' => 'noreply@' . $host],
            'security' => ['captcha_provider' => 'turnstile'],
            default => [],
        };
    }
}
