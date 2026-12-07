<?php

namespace App\Support;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/**
 * The app shells' releases (config/downloads.php, Site Settings, Downloads):
 *  - get(): what the Download page offers for a platform (only when it is on and has a file);
 *  - manifest(): what a shell checks (GET /api/client/version), signed with the release key
 *    (RSA SHA-256 over payload()); the shells carry the public key (php artisan client:key);
 *  - shell(): the shell's platform and version from its User-Agent ("GenjutsuShell/windows/1.2.0")
 *    or its cookie gj_shell ("windows/1.2.0": the pages the site's service worker fetches go out
 *    with the system's own User-Agent); one below its platform's minimum version gets the update
 *    page instead of the game.
 */
final class ClientReleases
{
    public const PLATFORMS = ['windows' => 'Windows', 'android' => 'Android'];

    /** Set by the shells at start (plain text: bootstrap/app.php keeps it out of cookie encryption). */
    public const COOKIE = 'gj_shell';

    /** @return array{platform: string, version: string, min_version: string, url: string, sha256: string, size: int, notes: string}|null */
    public static function get(string $platform): ?array
    {
        $c = (array) config("downloads.$platform", []);
        if (!isset(self::PLATFORMS[$platform]) || !($c['enabled'] ?? false) || !self::validVersion((string) ($c['version'] ?? ''))) {
            return null;
        }
        $url = filled($c['file'] ?? null) ? Storage::disk('public')->url((string) $c['file']) : (string) ($c['url'] ?? '');
        if ($url === '') {
            return null;
        }
        $min = (string) ($c['min_version'] ?? '');

        return [
            'platform' => $platform,
            'version' => (string) $c['version'],
            'min_version' => self::validVersion($min) && version_compare($min, (string) $c['version'], '<=') ? $min : '0.0.0',
            'url' => $url,
            'sha256' => strtolower((string) ($c['sha256'] ?? '')),
            'size' => (int) ($c['size'] ?? 0),
            'notes' => (string) ($c['notes'] ?? ''),
        ];
    }

    /** The signed answer for a shell, or null when the platform is off. */
    public static function manifest(string $platform): ?array
    {
        $release = self::get($platform);
        if ($release === null) {
            return null;
        }

        return $release + ['signature' => self::sign(self::payload($release))];
    }

    /** What the signature covers: platform, version, min_version, url and sha256, one per line. */
    public static function payload(array $release): string
    {
        return implode("\n", [$release['platform'], $release['version'], $release['min_version'], $release['url'], $release['sha256']]);
    }

    public static function sign(string $data): string
    {
        $key = openssl_pkey_get_private((string) file_get_contents(self::ensureKey()));
        openssl_sign($data, $signature, $key, OPENSSL_ALGO_SHA256);

        return base64_encode($signature);
    }

    public static function verify(string $data, string $signature): bool
    {
        return openssl_verify($data, base64_decode($signature, true) ?: '', self::publicKeyPem(), OPENSSL_ALGO_SHA256) === 1;
    }

    /** Makes the release key once (RSA 2048, kept out of git); returns its path. */
    public static function ensureKey(): string
    {
        $path = (string) config('downloads.key');
        if (!is_file($path)) {
            @mkdir(dirname($path), 0700, true);
            // PHP on Windows makes keys only with an openssl.cnf (the one in its extras folder)
            $options = ['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA];
            $cnf = dirname(PHP_BINARY) . '/extras/ssl/openssl.cnf';
            if (PHP_OS_FAMILY === 'Windows' && !getenv('OPENSSL_CONF') && is_file($cnf)) {
                $options['config'] = $cnf;
            }
            $key = openssl_pkey_new($options);
            if ($key === false || !openssl_pkey_export($key, $pem, null, $options)) {
                throw new \RuntimeException('OpenSSL could not make the release key: ' . (openssl_error_string() ?: 'no reason given'));
            }
            file_put_contents($path, $pem);
            @chmod($path, 0600);
        }

        return $path;
    }

    public static function publicKeyPem(): string
    {
        $details = openssl_pkey_get_details(openssl_pkey_get_private((string) file_get_contents(self::ensureKey())));

        return (string) $details['key'];
    }

    /** The public key for the Windows launcher (.NET RSAKeyValue XML). */
    public static function publicKeyXml(): string
    {
        $rsa = openssl_pkey_get_details(openssl_pkey_get_private((string) file_get_contents(self::ensureKey())))['rsa'];

        return '<RSAKeyValue><Modulus>' . base64_encode($rsa['n']) . '</Modulus><Exponent>' . base64_encode($rsa['e']) . '</Exponent></RSAKeyValue>';
    }

    /** The public key for the Android app (X.509 SubjectPublicKeyInfo, base64 DER). */
    public static function publicKeyDer(): string
    {
        return preg_replace('/-----[^-]+-----|\s+/', '', self::publicKeyPem());
    }

    /** @return array{platform: string, version: string}|null the app shell a request comes from (null: a browser) */
    public static function shell(Request $request): ?array
    {
        if (preg_match('#GenjutsuShell/(windows|android)/(\d+\.\d+\.\d+)#', (string) $request->userAgent(), $m)
            || preg_match('#^(windows|android)/(\d+\.\d+\.\d+)$#', (string) $request->cookie(self::COOKIE, ''), $m)) {
            return ['platform' => $m[1], 'version' => $m[2]];
        }

        return null;
    }

    /** The Download link is worth showing: an app is offered, or the iPhone steps to an Apple visitor (never inside an app). */
    public static function offered(Request $request): bool
    {
        if (self::shell($request) !== null) {
            return false;
        }

        return self::get('windows') !== null || self::get('android') !== null
            || ((bool) config('downloads.ios.enabled') && Device::isApple($request));
    }

    /** The release a shell must update to (it is below the minimum version), or null. */
    public static function required(Request $request): ?array
    {
        $shell = self::shell($request);
        $release = $shell ? self::get($shell['platform']) : null;

        return $release !== null && version_compare($shell['version'], $release['min_version'], '<') ? $release : null;
    }

    /** After an upload: the file's SHA-256 and size (Site Settings saves them). @return array{sha256: string, size: int} */
    public static function fingerprint(string $file): array
    {
        $path = $file !== '' ? Storage::disk('public')->path($file) : '';

        return is_file($path) ? ['sha256' => hash_file('sha256', $path), 'size' => (int) filesize($path)] : ['sha256' => '', 'size' => 0];
    }

    public static function validVersion(string $version): bool
    {
        return (bool) preg_match('/^\d{1,4}\.\d{1,4}\.\d{1,4}$/', $version);
    }

    /** "12.4 MB" */
    public static function size(int $bytes): string
    {
        return $bytes >= 1048576 ? round($bytes / 1048576, 1) . ' MB' : max(1, (int) round($bytes / 1024)) . ' KB';
    }
}
