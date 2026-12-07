<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Models\Character;
use App\Models\CharacterMail;

/**
 * In-game mail box (Popup mailbox). Every automatic reward (events, seasons,
 * store bonuses, compensation) arrives here as a type 9 "rewards" mail.
 *
 * Client mail types: 1 clan invite, 2 clan reward, 3 skill, 4 clothing, 5 weapon,
 * 6 magatama, 7/8 back item/weapon, 9 rewards list, 10 crew invite.
 */
class MailService
{
    public const TYPE_REWARDS = 9;
    public const KEEP_DAYS = 30;

    /** MailService.getMail(key) -> result: [{id, title, sender_name, date, body, type, type_data}], now_time */
    public function getMail(Context $ctx): array
    {
        $c = $ctx->character();
        $mails = CharacterMail::where('character_id', $c->id)
            ->whereNull('claimed_at')
            ->where(fn ($q) => $q->whereNull('expires_at')->orWhere('expires_at', '>', now()))
            ->orderByDesc('id')->limit(100)->get();
        CharacterMail::whereIn('id', $mails->pluck('id'))->whereNull('read_at')->update(['read_at' => now()]);

        return [
            'status' => 1,
            'result' => $mails->isEmpty() ? null : $mails->map(fn (CharacterMail $m) => self::forClient($m))->values()->all(),
            'now_time' => time(),
        ];
    }

    /** MailService.claimRewards(key, hash, mailId) — type 9 */
    public function claimRewards(Context $ctx): array
    {
        return $this->claim($ctx, $ctx->int(2, 1));
    }

    /** MailService.claimSkill / claimClothing / claimWeapon / claimBackItem / claimMagatama / claimMail (key, signature, mailId) */
    public function claimSingle(Context $ctx): array
    {
        $reply = $this->claim($ctx, $ctx->int(2, 1));
        $first = $reply['granted'][0] ?? '';
        unset($reply['granted']);
        // The single-item claim screens read the id from these fields.
        foreach (['skill' => 'skill_id', 'wpn' => 'weapon_id', 'set' => 'clothing_id', 'back' => 'back_item_id', 'mgt' => 'magatama_id'] as $prefix => $field) {
            if (str_starts_with($first, $prefix)) {
                $reply[$field] = (int) preg_replace('/\D.*$/', '', substr($first, strlen($prefix)));
            }
        }

        return $reply;
    }

    /** MailService.deleteMail(key, signature, mailId) */
    public function deleteMail(Context $ctx): array
    {
        $c = $ctx->character();
        CharacterMail::where('character_id', $c->id)->whereKey($ctx->int(2, 1))->delete();

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    private function claim(Context $ctx, int $mailId): array
    {
        $c = $ctx->character();
        $rewards = GameDb::transaction(function () use ($c, $mailId) {
            $mail = CharacterMail::where('character_id', $c->id)->whereKey($mailId)->lockForUpdate()->first();
            if (!$mail || $mail->claimed_at !== null) {
                throw new GameError('This mail has no rewards left.');
            }
            $mail->forceFill(['claimed_at' => now()])->save();

            return (array) ($mail->rewards ?? []);
        });
        $granted = $rewards ? Rewards::grant($c, $rewards, 'mail.' . $mailId) : ['add_item_id' => [], 'gold' => 0, 'tokens' => 0, 'xp' => 0, 'pets' => []];

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted), 'granted' => $rewards];
    }

    public static function forClient(CharacterMail $m): array
    {
        $rewards = (array) ($m->rewards ?? []);
        $type = (int) $m->type;
        // an invite button only on a real invite (it carries what to join); anything else is a notice
        if (in_array($type, [CharacterMail::TYPE_CLAN_INVITE, CharacterMail::TYPE_CREW_INVITE], true) && empty($m->meta)) {
            $type = CharacterMail::TYPE_NOTICE;
        }

        return [
            'id' => (int) $m->id,
            'title' => (string) $m->title,
            'sender_name' => (string) $m->sender,
            'date' => $m->created_at?->format('Y-m-d') ?? date('Y-m-d'),
            'body' => (string) ($m->body ?? ''),
            'type' => $rewards ? self::TYPE_REWARDS : $type,
            'type_data' => implode(',', $rewards),
        ];
    }

    /** Send a rewards mail to a character (used by events, seasons, store, staff). */
    public static function send(Character|int $character, string $title, string $body, array $rewards, string $sender = 'Genjutsu'): CharacterMail
    {
        Rewards::validate($rewards);
        $id = $character instanceof Character ? $character->id : $character;

        return CharacterMail::create([
            'character_id' => $id,
            'type' => $rewards ? self::TYPE_REWARDS : 0,
            'title' => mb_substr($title, 0, 100),
            'body' => $body,
            'sender' => mb_substr($sender, 0, 40),
            'rewards' => $rewards ?: null,
            'expires_at' => now()->addDays(self::KEEP_DAYS),
        ]);
    }
}
