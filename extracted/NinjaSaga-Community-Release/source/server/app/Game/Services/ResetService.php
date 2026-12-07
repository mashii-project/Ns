<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Senjutsu;
use App\Game\Support\State;
use App\Game\Support\Talents;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Resets (popup_reset_skill "Secret Kinjutsu Ritual", and the older Reset Jutsu panel).
 * Nothing spent on what is removed comes back (the panels say so).
 *
 * Ninja Seal Gan (item505) per reset, free / emblem account:
 *   element jutsu 5 / 1, extreme or secret talent 3 / 1, sage mode 6 / 2.
 */
class ResetService
{
    public const GAN = 505;
    public const GAN_SKILL = [5, 1];
    public const GAN_TALENT = [3, 1];
    public const GAN_SENJUTSU = [6, 2];
    /** Old Reset Jutsu panel: every elemental ninjutsu for tokens, free / emblem. */
    public const RESET_TOKENS = [1000, 200];

    /** CharacterManagement.resetSkillTalent(key, "SKILL"|"EXTREME"|"SECRET", subType, hash(type + subType)) */
    public function resetSkillTalent(Context $ctx): array
    {
        $c = $ctx->character();
        $type = $ctx->str(1, 10);
        $sub = $ctx->str(2, 60);
        if (!$ctx->signed($type . $sub, (string) $ctx->arg(3))) {
            throw new GameError('Invalid request.');
        }
        $premium = $ctx->user()->isPremium();

        GameDb::transaction(function () use ($c, $type, $sub, $premium) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            switch ($type) {
                case 'SKILL':
                    $elements = array_values(array_unique(array_filter(explode(',', $sub), 'strlen')));
                    if (!$elements || array_diff($elements, AcademyService::ELEMENTS)) {
                        throw new GameError('Please select an element.');
                    }
                    if (!$this->removeElementSkills($c, $elements)) {
                        throw new GameError("You haven't learnt any jutsu of this element.");
                    }
                    $this->useGan($c, self::GAN_SKILL[$premium ? 1 : 0], 'reset.skill.' . implode('_', $elements));
                    break;
                case 'EXTREME':
                case 'SECRET':
                    $id = (int) $sub;
                    $want = $type === 'EXTREME' ? Talents::EXTREME : Talents::SECRET;
                    if (!in_array($id, Talents::owned($c), true) || Talents::type($id) !== $want) {
                        throw new GameError("You haven't learnt this talent.");
                    }
                    Talents::put($c, array_filter(Talents::all($c), fn ($t) => (int) $t['bloodline_id'] !== $id));
                    $this->useGan($c, self::GAN_TALENT[$premium ? 1 : 0], 'reset.talent.bloodline' . $id);
                    break;
                default:
                    throw new GameError('Invalid request.');
            }
        });

        return ['status' => 1];
    }

    /** CharacterManagement.resetSkillSenjutsu(key) — drops the sage mode and its skills (the basic sage skills stay). */
    public function resetSkillSenjutsu(Context $ctx): array
    {
        $c = $ctx->character();
        $premium = $ctx->user()->isPremium();
        GameDb::transaction(function () use ($c, $premium) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            if (Senjutsu::system($c) <= Senjutsu::NONE) {
                throw new GameError("You haven't learnt any sage mode.");
            }
            $keep = array_filter(Senjutsu::all($c), fn ($s) => (int) $s['senjutsu_id'] === 1);
            Senjutsu::put($c, $keep);
            Senjutsu::setSystem($c, Senjutsu::NONE);
            $kept = array_map(fn ($s) => (int) $s['skill_id'], $keep);
            $equipped = array_filter($c->equippedSkillIds(), fn ($id) => $id < 3000 || $id >= 4000 || in_array($id, $kept, true));
            $c->forceFill(['equipped_skills' => implode(',', $equipped)])->save();
            $this->useGan($c, self::GAN_SENJUTSU[$premium ? 1 : 0], 'reset.senjutsu');
        });

        return ['status' => 1];
    }

    /** CharacterDAO.resetSkill(key, element) — old panel: removes every elemental ninjutsu for tokens. */
    public function resetSkill(Context $ctx): array
    {
        $c = $ctx->character();
        $ctx->str(1, 12);
        $tokens = self::RESET_TOKENS[$ctx->user()->isPremium() ? 1 : 0];
        GameDb::transaction(function () use ($c, $tokens) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            if (!$this->removeElementSkills($c, AcademyService::ELEMENTS)) {
                throw new GameError("You haven't learnt any jutsu.");
            }
            Wallet::spend($c, 0, $tokens, 'reset.skill.all');
        });

        return ['status' => 1];
    }

    /** Removes learned skills of these elements, unequips them and stops their training. Returns how many went. */
    private function removeElementSkills(Character $c, array $elements): int
    {
        $inv = $c->inventory();
        $removed = [];
        foreach (array_keys($inv->all()['skill'] ?? []) as $id) {
            $type = GameData::skill('skill' . $id)['type'] ?? null;
            if (in_array($type, $elements, true)) {
                $inv->remove('skill', (int) $id, $inv->count('skill', (int) $id));
                $removed[] = (int) $id;
            }
        }
        $training = State::get($c->id, 'academy.training');
        if ($training && in_array(GameData::skill($training['id'])['type'] ?? null, $elements, true)) {
            State::forget($c->id, 'academy.training');
            $removed[] = (int) substr((string) $training['id'], 5);
        }
        if ($removed) {
            $c->forceFill(['equipped_skills' => implode(',', array_diff($c->equippedSkillIds(), $removed))])->save();
            Ledger::record($c, 'reset.skills', 0, 0, array_map(fn ($id) => 'skill' . $id, $removed));
        }

        return count($removed);
    }

    private function useGan(Character $c, int $count, string $reason): void
    {
        if (!$c->inventory()->has('essence', self::GAN, $count)) {
            throw new GameError('Not enough Ninja Seal Gan.');
        }
        $c->inventory()->remove('essence', self::GAN, $count);
        Ledger::record($c, $reason, 0, 0, ['item' . self::GAN . '_-' . $count]);
    }
}
