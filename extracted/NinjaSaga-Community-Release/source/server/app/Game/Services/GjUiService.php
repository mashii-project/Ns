<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;

/**
 * Server-drawn windows of the patched client (App\Game\Ui):
 *   GjUi.open(key, panel, tab)                          -> panel
 *   GjUi.act(key, panel, action, arg, hash(panel+action+arg), tab) -> panel, update_inventory?, message?
 */
class GjUiService
{
    private const KEY = '/^[a-z][a-z0-9_]{0,23}$/';

    /** GjUi.events(key) -> the entries of Ninja Sage's Event Menu (App\Game\Ui\NsEventMenu) */
    public function events(Context $ctx): array
    {
        return ['status' => 1, 'events' => \App\Game\Ui\NsEventMenu::data($ctx->character(), $ctx->user())];
    }

    public function open(Context $ctx): array
    {
        $key = $ctx->str(1, 24, self::KEY);
        $panel = Panels::get($key, $ctx->character(), $ctx->user());
        if (!$panel->available()) {
            throw new GameError('This is not running right now. Watch the news!');
        }

        return ['status' => 1, 'panel' => $this->view($key, $panel, self::tab($ctx, 2))];
    }

    public function act(Context $ctx): array
    {
        $key = $ctx->str(1, 24, self::KEY);
        $action = $ctx->str(2, 24, '/^[a-z0-9_]+$/');
        $arg = $ctx->str(3, 40, '/^[A-Za-z0-9_.-]*$/');
        if (!$ctx->signed($key . $action . $arg, (string) $ctx->arg(4, ''))) {
            throw new GameError('Invalid request.');
        }
        $c = $ctx->character();
        $panel = Panels::get($key, $c, $ctx->user());
        if (!$panel->available()) {
            throw new GameError('This is not running right now. Watch the news!');
        }
        // the state change, the payment and the rewards stand or fall together
        $result = GameDb::transaction(fn () => $panel->act($action, $arg));

        return $this->reply($ctx, $key, $c, $result);
    }

    /**
     * GjUi.say(key, panel, action, text, hash(panel + action + text), tab): an action with free text
     * (a crew's name, an announcement), up to 300 characters; the panel checks and cleans it.
     */
    public function say(Context $ctx): array
    {
        $key = $ctx->str(1, 24, self::KEY);
        $action = $ctx->str(2, 24, '/^[a-z0-9_]+$/');
        $text = (string) $ctx->str(3, 300);
        // signed over the text as encodeURIComponent writes it: ASCII both sides hash the same way
        $encoded = strtr(rawurlencode($text), ['%21' => '!', '%2A' => '*', '%27' => "'", '%28' => '(', '%29' => ')']);
        if (!$ctx->signed($key . $action . $encoded, (string) $ctx->arg(4, ''))) {
            throw new GameError('Invalid request.');
        }
        $c = $ctx->character();
        $panel = Panels::get($key, $c, $ctx->user());
        if (!$panel->available()) {
            throw new GameError('This is not running right now. Watch the news!');
        }
        $result = GameDb::transaction(fn () => $panel->say($action, $text));

        return $this->reply($ctx, $key, $c, $result);
    }

    /** The answer to an act or say: inventory and HUD changes, a battle, a message, the panel again. */
    private function reply(Context $ctx, string $key, \App\Models\Character $c, array $result): array
    {
        $out = ['status' => 1];
        if (isset($result['granted'])) {
            $out['update_inventory'] = Rewards::updateBlock($c, $result['granted']) + ['showPopup' => true];
            if (!empty($result['removed'])) {
                $out['update_inventory']['remove_item_id'] = array_values($result['removed']);   // e.g. a jutsu an upgrade replaced
            }
        } elseif (!empty($result['spent'])) {
            $c->refresh();
            $tokens = Wallet::tokens($c->user_id);
            $out['update_inventory'] = ['gold' => (int) $c->gold, 'token' => $tokens, 'total_token' => $tokens];
            if (!empty($result['removed'])) {
                $out['update_inventory']['remove_item_id'] = array_values($result['removed']);   // e.g. the Dragon Balls a hunt used
            }
        }
        if (!empty($result['mcoin'])) {
            // the HUD's M bar (Market Coins)
            $out['update_inventory'] = ($out['update_inventory'] ?? []) + \App\Game\Support\MarketCoins::fields((int) $c->user_id);
        }
        if (isset($result['battle'])) {
            $out['battle'] = $result['battle'];   // the client starts this battle (enemy ids, background)
        }
        if (isset($result['message'])) {
            $out['message'] = (string) $result['message'];
        }
        if (isset($result['client'])) {
            $out['client'] = $result['client'];   // what the client's screen shows of the result
        }
        $c->refresh();
        $panel = Panels::get($key, $c, $ctx->user());
        $out['panel'] = $this->view($key, $panel, self::tab($ctx, 5));

        return $out;
    }

    /** Optional tab argument ('' = the panel's first tab). */
    private static function tab(Context $ctx, int $i): string
    {
        $t = $ctx->arg($i, '');

        return is_string($t) && preg_match('/^[a-z0-9_]{0,24}$/', $t) ? $t : '';
    }

    private function view(string $key, \App\Game\Ui\Panel $panel, string $tab): array
    {
        $v = $panel->view($tab) + ['info' => '', 'stats' => '', 'ends' => 0, 'tabs' => [], 'tab' => '', 'cols' => 4, 'cards' => [], 'actions' => []];
        $v['key'] = $key;
        $v['title'] = $panel->title();

        return $v;
    }
}
