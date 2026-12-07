<?php

namespace App\Support;

use App\Game\Services\PvpService;

/**
 * Settings for the browser game client (Ruffle) on the Play page.
 * The client CDN is built by tools/client-build and served under /cdn/.
 */
class WebClient
{
    public const BUILD = '3.3.00810';

    /** build.json written by the client build, or null when there is no build. */
    public static function build(): ?array
    {
        $file = (string) config('genjutsu.client.build_file', base_path('../client/build/cdn/build.json'));
        if (!is_file($file)) {
            return null;
        }
        $info = json_decode((string) file_get_contents($file), true);

        return is_array($info) ? $info : null;
    }

    /**
     * The build's stamp (tools/client-build writes it to build.json and bakes /cdn/v/<stamp>/ into the
     * client as its file root), "" for an older build without one (files then come from /cdn/).
     */
    public static function stamp(array $build): string
    {
        $stamp = (string) ($build['stamp'] ?? '');

        return preg_match('/^[a-z0-9]{8,16}$/', $stamp) && config('genjutsu.client.stamped_cdn', true) ? $stamp : '';
    }

    /** Everything the Play page needs to start Ruffle. */
    public static function config(): ?array
    {
        $build = self::build();
        if (!$build) {
            return null;
        }
        $sha = (string) ($build['patched']['ninja_saga.swf']['sha1'] ?? '');
        // Every file under a stamp of this build (nginx /cdn/v/<stamp>/): browsers keep the files for
        // good and fetch them again only after a new build. Without a stamp every file is checked with
        // the server each time it loads (a round trip to the server per file).
        $stamp = self::stamp($build);
        $root = ($stamp !== '' ? '/cdn/v/' . $stamp : '/cdn') . '/swf/' . self::BUILD . '/';
        $sockets = PvpService::address();

        return [
            // ?v= changes with every build, so browsers never keep an old client.
            'swf' => $root . 'ninja_saga.swf?v=' . substr($sha, 0, 12),
            'ruffle' => '/ruffle/ruffle.js',
            'base' => $root,
            'build' => self::BUILD,
            // One-time sign-in for the game (the player is already signed in here).
            'tokenUrl' => '/play/token',
            // The pass for the game's files comes with the token; the page renews it here (CdnPass).
            'passUrl' => CdnPass::enabled() ? '/play/pass' : null,
            // The game's frame rate reports (ClientPerfController; Admin > Client performance).
            'perfUrl' => '/play/perf',
            // A protected build: the game starts only with the key the token request brings (ClientSeal).
            'sealed' => !empty($build['sealed']),
            // Arena and chat sockets: Ruffle maps the address the game joins to the site's WebSocket tunnel.
            'socketProxy' => config('game.pvp.enabled') ? [[
                'host' => $sockets['host'],
                'port' => $sockets['port'],
                'path' => '/ws-proxy/pvp',
            ]] : [],
            // The game's own log in the browser console (?log=) is a development tool only.
            'debug' => (bool) config('app.debug'),
            'built' => $build['generated'] ?? null,
            'serves' => $build['base'] ?? null,
        ];
    }
}
