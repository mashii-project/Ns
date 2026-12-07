<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterMail;
use Illuminate\Support\Facades\DB;

/**
 * Clan management (clan_panel ClanManagement.*): creating, buildings, members,
 * donations, announcement, slots, renaming, dismissing; clan invitations by mail.
 */
class ClanManagementService
{
    public const INVITE_MAIL = 1;          // Popup mail type "clan invite"
    public const INVITE_SECONDS = 259200;  // Popup.checkMailData: 3 days

    public function __construct(private readonly ClanService $clans) {}

    /** ClanManagement.createClan(key, seq, hash(balance), name, balance) -> result 0 ok / 1 name taken / 2 already in a clan */
    public function createClan(Context $ctx): array
    {
        $c = $ctx->character();
        $name = self::cleanName((string) $ctx->arg(3, ''), 20) ?? throw new GameError('Please input a valid clan name (letters, numbers and spaces, up to 20).');
        if (Clans::member($c)) {
            return ['status' => 1, 'result' => 2];
        }
        if ((int) $c->level < (int) Clans::cfg('min_level')) {
            throw new GameError('You have to reach LEVEL ' . Clans::cfg('min_level') . ' first.');
        }
        if (GameDb::table('clans')->where('name', $name)->exists()) {
            return ['status' => 1, 'result' => 1];
        }
        $clanId = GameDb::transaction(function () use ($c, $name) {
            Wallet::spend($c, 0, (int) Clans::cfg('create_tokens'), 'clan.create');
            $id = GameDb::table('clans')->insertGetId([
                'name' => $name, 'master_id' => $c->id, 'season' => Clans::season(),
                'member_slots' => (int) Clans::cfg('start_slots'), 'buildings' => json_encode((object) []),
                'today' => Clans::today(), 'created_at' => now(), 'updated_at' => now(),
            ]);
            Clans::addMember($id, (int) $c->id);

            return $id;
        });
        $clan = Clans::clan($clanId);

        return [
            'status' => 1, 'result' => 0, 'server_time' => time(),
            'clan_data' => Clans::clientData($clan, Clans::member($c)),
            'stamina_item' => $c->inventory()->count('item', (int) Clans::cfg('stamina_item')),
        ];
    }

    /** ClanManagement.constructBuilding(key, hash(buildingId), buildingId) -> building_data {id, level} (master, clan treasury) */
    public function constructBuilding(Context $ctx): array
    {
        [$c, , $clan] = $this->clans->master($ctx);
        $id = $ctx->int(2, 1, 4);
        if (!$ctx->signed((string) $ctx->arg(2), (string) $ctx->arg(1))) {
            throw new GameError('Invalid request.');
        }
        $level = GameDb::transaction(function () use ($clan, $id, $c) {
            $clan = GameDb::table('clans')->where('id', $clan->id)->lockForUpdate()->first();
            $now = Clans::buildingLevel($clan, $id);
            if ($now >= 3) {
                throw new GameError('This building is at its highest level.');
            }
            $gold = Clans::BUILDINGS[$id]['gold'][$now];
            $tokens = Clans::BUILDINGS[$id]['token'][$now];
            if ((int) $clan->gold < $gold) {
                throw new GameError('Not enough gold for construction.');
            }
            if ((int) $clan->tokens < $tokens) {
                throw new GameError("Sorry, your clan doesn't have enough clan token to upgrade this building.");
            }
            $levels = (array) json_decode((string) $clan->buildings, true);
            $levels[$id] = $now + 1;
            GameDb::table('clans')->where('id', $clan->id)->update([
                'gold' => (int) $clan->gold - $gold, 'tokens' => (int) $clan->tokens - $tokens,
                'buildings' => json_encode($levels), 'updated_at' => now(),
            ]);
            Clans::history((int) $clan->id, 1000, "{$c->name} upgraded a clan building to level " . ($now + 1) . '.<br><br>');

            return $now + 1;
        });

        return ['status' => 1, 'building_data' => ['id' => $id, 'level' => $level]];
    }

    /** ClanManagement.acceptMemberRequest(key, hash(charId), charId) -> 0 joined / 1 in another clan / 2 clan full / 3 gone */
    public function acceptMemberRequest(Context $ctx): array
    {
        [, , $clan] = $this->clans->master($ctx);
        $id = $ctx->int(2, 1);
        $this->check($ctx, (string) $ctx->arg(2), 1);
        $request = GameDb::table('clan_requests')->where(['clan_id' => $clan->id, 'character_id' => $id])->exists();
        $who = Character::find($id);
        if (!$request || !$who) {
            GameDb::table('clan_requests')->where(['clan_id' => $clan->id, 'character_id' => $id])->delete();

            return ['status' => 1, 'result' => 3];
        }
        $result = GameDb::transaction(function () use ($clan, $who) {
            GameDb::table('clans')->where('id', $clan->id)->lockForUpdate()->first();
            if (Clans::member($who)) {
                GameDb::table('clan_requests')->where('character_id', $who->id)->where('clan_id', $clan->id)->delete();

                return 1;
            }
            if (Clans::memberCount((int) $clan->id) >= (int) $clan->member_slots) {
                return 2;
            }
            Clans::addMember((int) $clan->id, (int) $who->id);

            return 0;
        });
        $out = ['status' => 1, 'result' => $result];
        if ($result === 0) {
            $all = ClanService::members((int) $clan->id);
            $out['accept_member'] = [(string) $who->id => $all[(string) $who->id] ?? null];
        }

        return $out;
    }

    /** ClanManagement.rejectMemberRequest(key, hash(charId), charId) */
    public function rejectMemberRequest(Context $ctx): array
    {
        [, , $clan] = $this->clans->master($ctx);
        $this->check($ctx, (string) $ctx->arg(2), 1);
        GameDb::table('clan_requests')->where(['clan_id' => $clan->id, 'character_id' => $ctx->int(2, 1)])->delete();

        return ['status' => 1];
    }

    /** ClanManagement.rejectAllMemberRequest(key) */
    public function rejectAllMemberRequest(Context $ctx): array
    {
        [, , $clan] = $this->clans->master($ctx);
        GameDb::table('clan_requests')->where('clan_id', $clan->id)->delete();

        return ['status' => 1];
    }

    /** ClanManagement.removeMember(key, hash(charId), charId) -> result charId / quitted_clan */
    public function removeMember(Context $ctx): array
    {
        [$c, , $clan] = $this->clans->master($ctx);
        $id = $ctx->int(2, 1);
        $this->check($ctx, (string) $ctx->arg(2), 1);
        if ($id === (int) $c->id) {
            throw new GameError('You cannot remove the clan master.');
        }
        $deleted = GameDb::table('clan_members')->where(['clan_id' => $clan->id, 'character_id' => $id])->delete();
        if (!$deleted) {
            return ['status' => 1, 'quitted_clan' => true];
        }
        $name = (string) Character::whereKey($id)->value('name');
        Clans::history((int) $clan->id, 1000, "{$name} was removed from the clan.<br><br>");

        return ['status' => 1, 'result' => (string) $id];
    }

    /** ClanManagement.quitClan(key) — members leave; a master dismisses the clan instead. */
    public function quitClan(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1];
        }
        $clan = Clans::clan((int) $member->clan_id);
        if ((int) $clan->master_id === (int) $c->id) {
            return ['status' => 1, 'message' => 'The clan master cannot quit. Dismiss the clan instead.'];
        }
        GameDb::table('clan_members')->where('character_id', $c->id)->delete();
        Clans::history((int) $clan->id, 1000, "{$c->name} quit the clan.<br><br>");

        return ['status' => 1];
    }

    /**
     * ClanManagement.dismissClan(key, getHash(secure code) | null, log, hash(log)) —
     * needs the account secure code when the account has one.
     */
    public function dismissClan(Context $ctx): array
    {
        [$c, , $clan] = $this->clans->master($ctx);
        $user = $ctx->user();
        if ($user->hasSecureCode() && !$user->secureCodeMatches($ctx->sessionKey(), $ctx->arg(1))) {
            return ['status' => 1, 'msg' => 'wrong_password'];
        }
        GameDb::transaction(function () use ($clan) {
            GameDb::table('clan_members')->where('clan_id', $clan->id)->delete();
            GameDb::table('clan_requests')->where('clan_id', $clan->id)->delete();
            GameDb::table('clan_history')->where('clan_id', $clan->id)->delete();
            GameDb::table('clans')->where('id', $clan->id)->delete();
        });
        Ledger::record($c, 'clan.dismiss', 0, 0, ['clan' . $clan->id]);

        return ['status' => 1];
    }

    /** ClanManagement.saveAnnouncement(key, text, hash(text)) -> result text (master, up to 1000 characters) */
    public function saveAnnouncement(Context $ctx): array
    {
        [, , $clan] = $this->clans->master($ctx);
        $raw = (string) $ctx->arg(1, '');
        $this->check($ctx, $raw, 2);
        $text = trim(mb_substr(strip_tags(str_replace("\0", '', $raw)), 0, 1000));
        if ($text === '') {
            throw new GameError('You cannot save empty announcement.');
        }
        GameDb::table('clans')->where('id', $clan->id)->update(['announcement' => $text, 'updated_at' => now()]);

        return ['status' => 1, 'result' => $text];
    }

    /** ClanManagement.donateGold(key, seq, hash(amount), amount) -> result amount */
    public function donateGold(Context $ctx): array
    {
        $c = $ctx->character();
        $amount = $ctx->int(3, 1, 2000000000);
        $this->check($ctx, (string) $ctx->arg(3), 2);
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        GameDb::transaction(function () use ($c, $member, $amount) {
            Wallet::spend($c, $amount, 0, 'clan.donate');
            GameDb::table('clans')->where('id', $member->clan_id)->increment('gold', $amount);
            GameDb::table('clan_members')->where('character_id', $c->id)->increment('donated_gold', $amount);
            Clans::history((int) $member->clan_id, 1000, "{$c->name} donated {$amount} gold.<br><br>");
        });

        return ['status' => 1, 'result' => $amount];
    }

    /** ClanManagement.donateToken(key, getHash(secure code), seq, hash(amount), amount, log, hash(log)) -> result amount */
    public function donateToken(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $amount = $ctx->int(4, 1, 1000000);
        $this->check($ctx, (string) $ctx->arg(4), 3);
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        if (!$user->hasSecureCode()) {
            return ['status' => 1, 'msg' => 'not_registered'];
        }
        if (!$user->secureCodeMatches($ctx->sessionKey(), $ctx->arg(1))) {
            return ['status' => 1, 'msg' => 'wrong_password'];
        }
        if (Wallet::paid($user->id) - $amount < (int) Clans::cfg('token_reserve')) {
            throw new GameError("You don't have enough token to donate.");
        }
        GameDb::transaction(function () use ($c, $member, $amount) {
            Wallet::spend($c, 0, $amount, 'clan.donate');
            GameDb::table('clans')->where('id', $member->clan_id)->increment('tokens', $amount);
            GameDb::table('clan_members')->where('character_id', $c->id)->increment('donated_tokens', $amount);
            Clans::history((int) $member->clan_id, 1000, "{$c->name} donated {$amount} tokens.<br><br>");
        });

        return ['status' => 1, 'result' => $amount];
    }

    /** ClanManagement.buyMemberSlot(key) -> member_slots (+10 for (slots + 10) x 10 clan tokens, up to 40) */
    public function buyMemberSlot(Context $ctx): array
    {
        [, , $clan] = $this->clans->master($ctx);
        $slots = GameDb::transaction(function () use ($clan) {
            $clan = GameDb::table('clans')->where('id', $clan->id)->lockForUpdate()->first();
            $next = (int) $clan->member_slots + 10;
            if ($next > (int) Clans::cfg('max_slots')) {
                throw new GameError('Your clan has maximum member slots.');
            }
            $cost = $next * (int) Clans::cfg('slot_tokens_per_slot');
            if ((int) $clan->tokens < $cost) {
                throw new GameError('Not enough token.');
            }
            GameDb::table('clans')->where('id', $clan->id)->update(['member_slots' => $next, 'tokens' => (int) $clan->tokens - $cost]);

            return $next;
        });

        return ['status' => 1, 'member_slots' => $slots];
    }

    /** ClanManagement.changeClanName(key, name, hash(name)) -> same_name when taken (3000 clan tokens) */
    public function changeClanName(Context $ctx): array
    {
        [, , $clan] = $this->clans->master($ctx);
        $raw = (string) $ctx->arg(1, '');
        $this->check($ctx, $raw, 2);
        $name = self::cleanName($raw, 16) ?? throw new GameError('Name must not be empty');
        $cost = (int) Clans::cfg('rename_tokens');
        if (GameDb::table('clans')->where('name', $name)->where('id', '!=', $clan->id)->exists()) {
            return ['status' => 1, 'same_name' => true];
        }
        $ok = GameDb::table('clans')->where('id', $clan->id)->where('tokens', '>=', $cost)
            ->update(['name' => $name, 'tokens' => DB::raw('tokens - ' . $cost), 'updated_at' => now()]);
        if ($ok !== 1) {
            throw new GameError('Not enough clan token.');
        }

        return ['status' => 1];
    }

    /** ClanManagement.acceptClanInvite(key, hash(mailId + "1"), mailId) -> 0 joined / 1 full / 2 in a clan / 3 level */
    public function acceptClanInvite(Context $ctx): array
    {
        $c = $ctx->character();
        $mailId = $ctx->int(2, 1);
        $this->check($ctx, $mailId . '1', 1);
        $mail = CharacterMail::where('character_id', $c->id)->whereKey($mailId)->where('type', self::INVITE_MAIL)->first()
            ?? throw new GameError('This invitation is no longer valid.');
        $clan = Clans::clan((int) ($mail->meta['clan_id'] ?? 0));
        if (!$clan || $mail->created_at->timestamp + self::INVITE_SECONDS < time()) {
            $mail->delete();
            throw new GameError('This invitation is no longer valid.');
        }
        if (Clans::member($c)) {
            return ['status' => 1, 'result' => 2];
        }
        if ((int) $c->level < (int) Clans::cfg('min_level')) {
            return ['status' => 1, 'result' => 3];
        }
        $result = GameDb::transaction(function () use ($clan, $c) {
            GameDb::table('clans')->where('id', $clan->id)->lockForUpdate()->first();
            if (Clans::memberCount((int) $clan->id) >= (int) $clan->member_slots) {
                return 1;
            }
            Clans::addMember((int) $clan->id, (int) $c->id);
            Clans::history((int) $clan->id, 1000, "{$c->name} joined the clan.<br><br>");

            return 0;
        });
        if ($result !== 0) {
            return ['status' => 1, 'result' => $result];
        }
        $mail->delete();

        return ['status' => 1, 'result' => 0, 'clan_data' => Clans::clientData(Clans::clan((int) $clan->id), Clans::member($c))];
    }

    /** MailService.sendClanInvite(key, hash(charId), charId) — invite a friend (recruit tab). */
    public function sendClanInvite(Context $ctx): array
    {
        return $this->invite($ctx);
    }

    /** MailService.sendClanInviteById(key, hash(charId), charId) -> 0 not found / 1 sent / 2 in a clan / 3 level */
    public function sendClanInviteById(Context $ctx): array
    {
        return $this->invite($ctx);
    }

    private function invite(Context $ctx): array
    {
        [$c, , $clan] = $this->clans->master($ctx);
        $id = $ctx->int(2, 0);
        $this->check($ctx, (string) $ctx->arg(2), 1);
        $who = $id > 0 ? Character::whereKey($id)->notBanned()->first() : null;
        if (!$who) {
            return ['status' => 1, 'result' => 0];
        }
        if (Clans::member($who)) {
            return ['status' => 1, 'result' => 2, 'char_name' => $who->name];
        }
        if ((int) $who->level < (int) Clans::cfg('min_level')) {
            return ['status' => 1, 'result' => 3, 'char_name' => $who->name];
        }
        $recent = CharacterMail::where('character_id', $who->id)->where('type', self::INVITE_MAIL)
            ->where('created_at', '>=', now()->subSeconds(self::INVITE_SECONDS))->get()
            ->contains(fn ($m) => (int) ($m->meta['clan_id'] ?? 0) === (int) $clan->id);
        if (!$recent) {
            CharacterMail::create([
                'character_id' => $who->id, 'type' => self::INVITE_MAIL,
                'title' => 'Clan Invitation', 'sender' => mb_substr($c->name, 0, 40),
                'body' => "{$c->name} invites you to join the clan {$clan->name} (ID {$clan->id}).",
                'meta' => ['clan_id' => (int) $clan->id], 'expires_at' => now()->addSeconds(self::INVITE_SECONDS),
            ]);
        }

        return ['status' => 1, 'result' => 1, 'char_name' => $who->name];
    }

    /** Letters, digits and single spaces (Unicode letters allowed); null when nothing is left. */
    public static function cleanName(string $raw, int $max): ?string
    {
        $name = trim(preg_replace('/\s+/u', ' ', preg_replace('/[^\p{L}\p{N} ]/u', '', $raw)));
        if ($name === '' || mb_strlen($name) > $max) {
            return null;
        }

        return $name;
    }

    private function check(Context $ctx, string $data, int $arg): void
    {
        if (!$ctx->signed($data, (string) $ctx->arg($arg))) {
            throw new GameError('Invalid request.');
        }
    }
}
