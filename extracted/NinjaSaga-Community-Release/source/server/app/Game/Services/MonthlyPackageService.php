<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Support\GameDb;
use App\Game\Support\MonthlyPackage;
use App\Game\Support\Rewards;
use Illuminate\Database\UniqueConstraintViolationException;

/**
 * SpecialReward.claim<Name>Package(key): the monthly package popups. Every store
 * purchase of a Ninja Emblem or a big token package is one claim for one character:
 * for the package the buyer chose at the Store checkout, or (a claim without a choice)
 * for the month's package. Without a claim the "no claim" message makes the popup
 * open the store.
 * Replies: message (shown with an OK box), update_inventory on success.
 */
class MonthlyPackageService
{
    public function claimValentinePackage(Context $ctx): array { return $this->claim($ctx, 'valentine'); }
    public function claimMarchPackage(Context $ctx): array { return $this->claim($ctx, 'march'); }
    public function claimEasterPackage(Context $ctx): array { return $this->claim($ctx, 'easter'); }
    public function claimAprilPackage(Context $ctx): array { return $this->claim($ctx, 'april'); }
    public function claimMayPackage(Context $ctx): array { return $this->claim($ctx, 'may'); }
    public function claimSakuraPackage(Context $ctx): array { return $this->claim($ctx, 'sakura'); }
    public function claimJunePackage(Context $ctx): array { return $this->claim($ctx, 'june'); }
    public function claimJulyPackage(Context $ctx): array { return $this->claim($ctx, 'july'); }
    public function claimAugustPackage(Context $ctx): array { return $this->claim($ctx, 'august'); }
    public function claimSoccerPackage(Context $ctx): array { return $this->claim($ctx, 'soccer'); }
    public function claimPatriotPackage(Context $ctx): array { return $this->claim($ctx, 'patriot'); }
    public function claimMagicPackage(Context $ctx): array { return $this->claim($ctx, 'magic'); }
    public function claimSeptemberPackage(Context $ctx): array { return $this->claim($ctx, 'september'); }
    public function claimSpookyPackage(Context $ctx): array { return $this->claim($ctx, 'spooky'); }

    private function claim(Context $ctx, string $key): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $at = \App\Game\Events\Calendar::now();
        $now = MonthlyPackage::current($at);
        $name = MonthlyPackage::PACKAGES[$key][2];
        if (MonthlyPackage::claimedBy($c, $key)) {
            return ['status' => 1, 'message' => "This character already claimed the $name."];
        }
        $offered = in_array($key, MonthlyPackage::offered($at), true);

        try {
            $granted = GameDb::transaction(function () use ($c, $user, $key, $now, $offered) {
                // One claim per purchase: the account's claims and picks under a lock, so two characters cannot share one.
                GameDb::table('monthly_package_claims')->where('user_id', $user->id)->lockForUpdate()->get(['id']);
                $picks = GameDb::table('monthly_package_picks')->where('user_id', $user->id)->whereNull('claim_id')->orderBy('id')->lockForUpdate()->get();
                // the buyer's own choice of this package first; else a claim without a choice
                $pick = $picks->firstWhere('package', $key);
                if (!$pick) {
                    if (!$offered) {
                        return 'off';
                    }
                    if (MonthlyPackage::unassigned($user, $now) <= 0) {
                        return $picks->isNotEmpty() ? (string) $picks[0]->package : null;
                    }
                }
                $claim = GameDb::table('monthly_package_claims')->insertGetId([
                    'user_id' => $user->id, 'character_id' => $c->id, 'package' => $key,
                    'period' => $pick->period ?? $now['start']->format('Y-m-d'), 'created_at' => now(),
                ]);
                if ($pick) {
                    GameDb::table('monthly_package_picks')->where('id', $pick->id)->update(['claim_id' => $claim]);
                }

                return Rewards::grant($c, MonthlyPackage::rewards($key, (int) $c->gender), 'monthly_package.' . $key);
            });
        } catch (UniqueConstraintViolationException) {
            return ['status' => 1, 'message' => "This character already claimed the $name."];
        }
        if ($granted === null) {
            return ['status' => 1, 'message' => MonthlyPackage::NO_CLAIM];   // the popup opens the store
        }
        if ($granted === 'off') {
            return ['status' => 1, 'message' => "The $name is not on offer right now."];
        }
        if (is_string($granted)) {
            // the account's claim was chosen for another package
            $other = MonthlyPackage::PACKAGES[$granted][2] ?? 'another package';

            return ['status' => 1, 'message' => "Your claim is for the $other. " . (MonthlyPackage::claimedBy($c, $granted)
                ? 'This character has it already: claim it with another character.' : 'Open it with the Package button.')];
        }

        return [
            'status' => 1,
            'message' => "Congratulations! The $name has been added to your inventory.",
            'update_inventory' => Rewards::updateBlock($c, $granted),
        ];
    }
}
