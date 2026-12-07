<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\CharacterPresenter;
use App\Game\Support\ClientHash;
use App\Game\Support\GameData;
use App\Game\Support\Ledger;
use App\Game\Support\PvpRecords;
use App\Models\Character;
use App\Models\CharacterPet;
use App\Game\Support\GameDb;
use Illuminate\Support\Facades\DB;

/** Character list, select, create, delete and the login-time "extra data". */
class CharacterDAO
{
    public const FREE_SLOTS = 1;
    public const PREMIUM_SLOTS = 6;

    /** CharacterDAO.getCharactersList(key) -> result: [[id, name, level, gender], ...] */
    public function getCharactersList(Context $ctx): array
    {
        $user = $ctx->user();
        $list = $user->characters()->orderBy('id')->limit(self::PREMIUM_SLOTS)->get(['id', 'name', 'level', 'gender'])
            ->map(fn (Character $c) => [(int) $c->id, (string) $c->name, (int) $c->level, (int) $c->gender])->all();

        // Picking a character again later starts from a clean selection.
        $ctx->session->forceFill(['character_id' => null])->save();

        return ['status' => 1, 'result' => $list, 'login_per_day' => 1];
    }

    /** CharacterDAO.getCharacterById(key, characterId) — selects the character for this session. */
    public function getCharacterById(Context $ctx): array
    {
        $user = $ctx->user();
        $id = $ctx->int(1, 1);
        $allowed = $user->characters()->orderBy('id')->limit($user->isPremium() ? self::PREMIUM_SLOTS : self::FREE_SLOTS)->pluck('id')->all();
        if (!in_array($id, $allowed, true)) {
            // Characters above the free slot stay locked until the emblem is active again.
            throw new GameError($user->characters()->whereKey($id)->exists()
                ? 'This character needs an active Ninja Emblem.'
                : 'Character not found.');
        }
        $character = Character::findOrFail($id);
        $character->forceFill(['last_login_at' => now()])->save();
        $ctx->session->forceFill(['character_id' => $character->id])->save();
        $ctx->character = $character;
        DailyTaskService::assign($character);
        // before the character data goes out: its equipped list must already hold Sage Mode
        \App\Game\Support\Senjutsu::ensureTutor($character);

        return ['status' => 1, 'result' => CharacterPresenter::raw($character, $ctx->sessionKey())];
    }

    /**
     * CharacterDAO.createCharacter(key, name, gender, hairColor, skinColor, hair, face)
     * Called after the tutorial battle (Battle.battleFinish).
     */
    public function createCharacter(Context $ctx): array
    {
        $user = $ctx->user();
        $gender = $ctx->int(2, 0, 1);
        $hairColor = $ctx->int(3, 0, 19);
        $skinColor = $ctx->int(4, 0, 19);
        $hair = $ctx->str(5, 10, '/^\d{1,3}_[01]$/');
        $face = $ctx->str(6, 10, '/^\d{1,3}_[01]$/');
        $name = self::mendName($ctx->str(1, 200), (string) $user->username);

        if (!str_ends_with($hair, '_' . $gender) || !str_ends_with($face, '_' . $gender)) {
            throw new GameError('Invalid appearance.');
        }
        $createHairs = GameData::get('hair_lists')['create'][$gender] ?? [];
        if (!in_array('hair_' . $hair, $createHairs, true)) {
            throw new GameError('Invalid hair style.');
        }
        $slots = $user->isPremium() ? self::PREMIUM_SLOTS : self::FREE_SLOTS;
        if ($user->characters()->count() >= $slots) {
            throw new GameError($user->isPremium() ? 'All character slots are used.' : 'Free accounts have one character. A Ninja Emblem unlocks 6 slots.');
        }
        // The client creates the character after the tutorial battle, so it starts
        // with the tutorial (msn0) already won: its xp, gold and reward items.
        $tutorial = GameData::mission('msn0');
        $character = GameDb::transaction(function () use ($user, $name, $gender, $hairColor, $skinColor, $hair, $face, $tutorial) {
            $c = new Character();
            $c->forceFill([
                'user_id' => $user->id,
                'name' => $name,
                'gender' => $gender,
                'level' => 1,
                'xp' => (int) ($tutorial['xp'] ?? 0),
                'rank' => Character::RANK_GENIN,
                'gold' => (int) config('game.start_gold', 300) + (int) ($tutorial['gold'] ?? 0),
                'hair_color' => $hairColor,
                'skin_color' => $skinColor,
                'hair' => $hair,
                'face' => $face,
                'equipped_weapon' => 1,
                'equipped_body_set' => 1,
                'equipped_skills' => '',
                'inv_slots' => ['weapon' => 0, 'body_set' => 0, 'item' => 0, 'essence' => 0, 'material' => 0, 'back' => 0, 'pet' => 0],
            ])->save();
            $c->inventory()->add('weapon', 1);
            $c->inventory()->add('set', 1);
            if ($hairNum = StyleService::hairNumber($hair, $gender)) {
                $c->inventory()->add('hair', $hairNum);
            }
            foreach (CharacterService::TUTORIAL_REWARD as $item) {
                [$cat, $num] = \App\Game\Support\Inventory::parse($item);
                $c->inventory()->add($cat, $num);
            }
            GameDb::table('character_missions')->insert(['character_id' => $c->id, 'mission_id' => 0, 'success' => 1, 'fail' => 0, 'last_time' => time()]);
            Ledger::record($c, 'character.create');

            return $c;
        });

        $ctx->session->forceFill(['character_id' => $character->id])->save();
        $ctx->character = $character;

        return ['status' => 1, 'character_id' => (int) $character->id];
    }

    /**
     * CharacterDAO.deleteCharacter(key, secureCodeHash, characterId, idHash, log, logHash)
     * Requires the account's secure code (set on the website, Settings page).
     */
    public function deleteCharacter(Context $ctx): array
    {
        $user = $ctx->user();
        $codeHash = (string) $ctx->arg(1, '');
        $id = $ctx->int(2, 1);

        if (!$user->hasSecureCode()) {
            throw new GameError('Set a secure code on the website (Settings) before deleting a character.');
        }
        if (!$user->secureCodeMatches($ctx->sessionKey(), $codeHash)) {
            return ['status' => 1, 'msg' => 'wrong_password'];
        }
        $character = $user->characters()->whereKey($id)->first();
        if ($character === null) {
            throw new GameError('Character not found.');
        }
        $character->delete(); // soft delete: support can restore it
        Ledger::record($character, 'character.delete');

        return ['status' => 1];
    }

    /**
     * CharacterDAO.getExtraData(key, xpHash, accessToken) — everything the client loads
     * after picking a character (DataParser.parseCharacterData).
     */
    public function getExtraData(Context $ctx): array
    {
        $c = $ctx->character();
        // The welcome Free Tokens come with the free Emblem trial (SpecialReward.claimTrialEmblem);
        // an account that gets no trial offer has them from its first time in the game.
        if ($ctx->user()->free_tokens_welcome_at === null && !\App\Support\EmblemTrial::eligible($ctx->user())) {
            \App\Support\FreeTokens::welcome($ctx->user());
        }

        $pets = CharacterPet::where('character_id', $c->id)->orderBy('id')->get()
            ->map(fn (CharacterPet $p) => CharacterPresenter::pet($p))->all();

        $pvp = PvpRecords::forClient($c);
        $pvpStr = implode(',', [$pvp['play'], $pvp['win'], $pvp['lose'], $pvp['disconnect'], $pvp['avg_level_diff']]);
        $training = AcademyService::trainingForClient($c);
        $trainingStr = $training ? $training['id'] . ',' . $training['time'] : '';
        $petsStr = implode(',', array_map([CharacterPresenter::class, 'petHashPart'], $pets));
        $consecutiveDays = 1;
        $rouletteAllowed = false;
        $isFan = true;

        $extra = [
            'pvp_record' => $pvp,
            'prestige' => (string) (int) $c->prestige,   // clan prestige (clan shop)
            'player_pet' => $pets,
            'training_skill' => $training,
            'DailyReward' => DailyRewardService::forClient($c),   // Daily Login line (daily_login)
            'free_roulette_times' => ScratchService::lowFreeCards($c, $ctx->user()->isPremium()),   // daily_login_3 (level 20 and below)
            ...LuckySpinService::forClient($c, $ctx->user()),   // Daily Lucky Spin (dailyRouletteBtn)
            'wishing_tree_time' => WishingTreeService::left($c, $ctx->user()),   // Wishing Tree wishes left today
            'wishing_tree_rewards' => WishingTreeService::shown(),   // its Reward List when the prizes are not its own
            'football_2018_claim' => \App\Game\Events\SoccerFever::tier($c),   // Soccer Fever prize to claim
            ...\App\Game\Events\Gauntlet::cooldowns($c),   // GodSnapCountDown, UnstoppableRageCountDown
            'get_learning_status' => VisitFriendService::status($c) ?? [],
            'bloodline' => \App\Game\Support\Talents::all($c),
            'consecutive_days' => $consecutiveDays,
            'roulette_allowed' => $rouletteAllowed,
            'is_fan' => $isFan,
            'showFanPage' => false,
            'friend_list_avtice' => true,   // (sic) hides the "friend list unavailable" overlay
            // Panel file check (Main.checkPanelFile): which of the three lists to use. Empty
            // lists accept every panel and remember its size for the rest of the session.
            // Token display (MapMenu): "total (available)"; the token bank can hold some back.
            'totalToken' => \App\Game\Support\Wallet::tokens((int) $ctx->user()->id),   // with the Free Tokens (their own bar: free_token)
            // the M bar: Market Coins (App\Game\Ui\Panels\Market)
            'MCoin' => \App\Game\Support\MarketCoins::balance((int) $ctx->user()->id),
            'totalMCoin' => \App\Game\Support\MarketCoins::balance((int) $ctx->user()->id),
            'map_key' => '11',
            'file_1' => [], 'file_2' => [], 'file_3' => [],
            'sum_1' => [], 'sum_2' => [], 'sum_3' => [],
            'invite_accepted' => 0,
            'veteran_return_fk_accepted' => 0,
            'new_mail' => GameDb::table('character_mails')->where('character_id', $c->id)->whereNull('claimed_at')->exists(),
            'character_create_date' => $c->created_at?->format('Y-m-d H:i:s') ?? '',
            'char_login_per_day' => 1,
            'date' => now()->format('Y-m-d'),
            'pvp_invite' => 0,
            'newsId' => 0,
            'pvpSchedule' => [],
            // event enemies that can be met now: tooltips of gear with an extra effect against
            // them read this list unchecked (it must always be there)
            'activeEnemy' => \App\Game\Support\ActiveEnemies::ids(),
            // MapBase shows them digit by digit ("d" + digit frames): clan 3 digits, crew 2.
            'seasonNumber' => \App\Game\Support\Seasons::label('clan', 3),
            'seasonNumber_crew' => \App\Game\Support\Seasons::label('crew', 2),
        ];
        $extra += AchievementService::extraData($c->id);
        $extra += ExamService::extraData($c);
        $extra += SpecialRewardService::extraData($c, $ctx->user());
        $extra += EmblemService::extraData($c, $ctx->user());
        // the free Ninja Emblem trial: the game's trial popup at start (claim_fowte) and its reminder
        $extra += \App\Support\EmblemTrial::extraData($ctx->user());
        // the Free Token bar only while staff gave some (Free Tokens were retired 2026-11-22; the
        // welcome gift is real tokens now, so the trial popup no longer names Free Tokens)
        $extra += \App\Support\FreeTokens::fields((int) $ctx->user()->id);
        $extra += DailyStampService::extraData($c);   // the stamps side button's tooltip and "New!"
        // XP events for the mission screen (weekend Double XP shown in the mission result)
        $extra += \App\Game\Support\MissionRewards::clientWindows();
        // Map side bar buttons (events, monthly package) follow the event calendar.
        $extra['gj_side'] = \App\Game\Events\SideButtons::forCharacter($c, $ctx->user());
        \App\Game\Ui\Panels\WelcomeLogin::touch($ctx->user());   // a login day of a new account
        $extra['gj_events'] = \App\Game\Ui\Panels\EventHub::alert($c, $ctx->user());   // red dot on the Events button
        $extra['gj_forge'] = \App\Game\Events\EventForge::recipes();   // event Material House recipes
        $extra['gj_forge_events'] = \App\Game\Events\EventForge::events();   // their materials, names and panels
        // Seasonal music (Halloween, Christmas...) and the saved music options (OptionData.setOption).
        $extra['gj_music'] = \App\Support\SeasonMusic::forClient();
        // The seasonal look of the village (snow at Christmas): Panel.gjTheme*.
        $extra['gj_season'] = \App\Support\Season::theme();
        $extra['gj_season_roofs'] = $extra['gj_season'] === 'christmas';   // snow on the roofs with the Christmas look
        if (\App\Support\Season::scan()) {
            $extra['gj_season_scan'] = true;
        }
        $extra['option_data'] = \App\Support\SeasonMusic::options((array) \App\Game\Support\State::get($c->id, 'options', []));
        // In-game chat: the socket server (the PvP one) and this player's chat details.
        $chatServer = config('game.chat.enabled') ? (PvpService::serverList()[0] ?? null) : null;
        $extra['gj_chat'] = $chatServer ? ['ip' => $chatServer['ip'], 'port' => $chatServer['port'],
            'minLevel' => (int) config('game.chat.min_level'), 'maxLength' => (int) config('game.chat.max_length')] : null;
        // Request Inbox count (side bar) and the daily gift popup's choices.
        $extra['requests'] = \App\Game\Support\GameRequests::inbox($c);
        $extra['dailygift_gift_list'] = array_map('strval', array_values(array_diff(\App\Game\Support\GameRequests::SENDABLE, [0])));
        $extra['extra_data_hash'] = $ctx->hash($pvpStr . ',' . $trainingStr . ',' . $petsStr . ',' . $consecutiveDays
            . ',' . ($rouletteAllowed ? '1' : '0') . ',' . ($isFan ? '1' : '0'));

        return ['status' => 1, 'result' => $extra];
    }

    /**
     * CharacterDAO.rankup(key) — Genin -> Chunin once the Chunin exam (msn59) is won
     * (the client checks this when the character loads). Later ranks have their own exams.
     */
    public function rankup(Context $ctx): array
    {
        $c = $ctx->character();
        $passed = GameDb::table('character_missions')->where(['character_id' => $c->id, 'mission_id' => 59])->where('success', '>', 0)->exists();
        if ((int) $c->rank === Character::RANK_GENIN && $passed) {
            $c->forceFill(['rank' => Character::RANK_CHUNIN])->save();
            Ledger::record($c, 'rank.chunin');
            ExamService::promotionRewards($c, 'chunin');   // the package, once per ninja
        }

        return ['status' => 1];
    }

    /**
     * A new ninja's name. 3.3 sends the name typed before the tutorial battle only after it, has no
     * check of its own and shows any refusal as a connection error (the player then fights the
     * tutorial again and again), so the name is mended instead of refused: characters names may not
     * use are dropped, it is cut to 20, the account's username stands in when too little is left,
     * and 4 digits are added when it is taken or reserved.
     */
    public static function mendName(string $typed, string $fallback): string
    {
        $name = (string) preg_replace('/[^\p{L}\p{N} _.\-]+/u', '', $typed);   // also control and invisible characters
        $name = (string) preg_replace('/^[^\p{L}\p{N}]+/u', '', (string) preg_replace('/ {2,}/', ' ', $name));
        $name = rtrim(mb_substr($name, 0, 20));
        if (mb_strlen($name) < 3) {
            $name = mb_substr($fallback, 0, 20);
        }
        for ($try = 0; $try < 25; $try++) {
            $candidate = $try === 0 ? $name : rtrim(mb_substr($name, 0, 16)) . random_int(1000, 9999);
            try {
                self::validateName($candidate);
            } catch (GameError) {
                continue;
            }
            if (!Character::withTrashed()->where('name', $candidate)->exists()) {
                return $candidate;
            }
        }

        throw new GameError('This name is already taken.');
    }

    public static function validateName(string $name): void
    {
        $len = mb_strlen($name);
        if ($len < 3 || $len > 20) {
            throw new GameError('Names must be 3 to 20 characters long.');
        }
        if (!preg_match('/^[\p{L}\p{N}][\p{L}\p{N} _.\-]*$/u', $name) || str_contains($name, '  ')) {
            throw new GameError('Names may use letters, numbers, spaces, "_", "." and "-".');
        }
        $plain = mb_strtolower(preg_replace('/[^\p{L}\p{N}]/u', '', $name));
        foreach (['admin', 'administrator', 'moderator', 'genjutsu', 'staff', 'support', 'system', 'kage'] as $reserved) {
            if ($plain === $reserved || str_starts_with($plain, 'gm') && mb_strlen($plain) <= 4) {
                throw new GameError('This name is reserved.');
            }
        }
    }
}
