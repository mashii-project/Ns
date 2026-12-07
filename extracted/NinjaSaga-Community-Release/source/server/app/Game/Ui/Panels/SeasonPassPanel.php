<?php

namespace App\Game\Ui\Panels;

use App\Game\Pass\SeasonPass;
use App\Game\Ui\Panel;

/**
 * The Seasonal Pass in the Event Menu (Main Events) and on the side bar: the client opens its own
 * screen (Panel.gjPass, client/gj/ns/SeasonPass.swf) and talks to SeasonPass.* directly; this window
 * only says whether a pass runs and what its card shows.
 */
class SeasonPassPanel extends Panel
{
    public function title(): string
    {
        return (string) (SeasonPass::current()['name'] ?? 'Seasonal Pass');
    }

    public function available(): bool
    {
        return SeasonPass::current() !== null;
    }

    public function hubCard(): ?array
    {
        $pass = SeasonPass::current();
        if ($pass === null) {
            return null;
        }
        $last = SeasonPass::rewards($pass)[(int) config('pass.tiers')]['plus'] ?? [];

        return $this->card($last, $this->title(), '50 tiers of rewards: win battles to fill it.', $this->button('Open', '@open', $this->key), 'new');
    }

    public function view(string $tab): array
    {
        return ['title' => $this->title(), 'info' => 'Open the Pass from the side bar.', 'cards' => [], 'actions' => []];
    }
}
