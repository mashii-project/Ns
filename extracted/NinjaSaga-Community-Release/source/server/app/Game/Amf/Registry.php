<?php

namespace App\Game\Amf;

use App\Game\Services;

/**
 * Every AMF call the server answers. Anything not listed here is refused.
 *
 * auth:  PUBLIC    no session (login, telemetry)
 *        SESSION   first argument must be a live session key (account level)
 *        CHARACTER session + a character picked on the select screen
 */
final class Registry
{
    public const PUBLIC = 'public';
    public const SESSION = 'session';
    public const CHARACTER = 'character';

    /** @return array<string, array{0: class-string, 1: string, 2: string}> */
    public static function routes(): array
    {
        $S = self::SESSION;
        $C = self::CHARACTER;
        $P = self::PUBLIC;

        return [
            // Login
            'SystemService.login' => [Services\SystemService::class, 'login', $P],
            'SystemService.snsLogin' => [Services\SystemService::class, 'snsLogin', $P],
            'SystemService.requireLogin' => [Services\SystemService::class, 'requireLogin', $P],
            'SystemService.checkAmf' => [Services\SystemService::class, 'checkAmf', $P],

            // Character select
            'CharacterDAO.getCharactersList' => [Services\CharacterDAO::class, 'getCharactersList', $S],
            'CharacterDAO.getCharacterById' => [Services\CharacterDAO::class, 'getCharacterById', $S],
            'CharacterDAO.createCharacter' => [Services\CharacterDAO::class, 'createCharacter', $S],
            'CharacterDAO.deleteCharacter' => [Services\CharacterDAO::class, 'deleteCharacter', $S],
            'CharacterDAO.getExtraData' => [Services\CharacterDAO::class, 'getExtraData', $C],
            'SystemData.get' => [Services\SystemData::class, 'get', $S],
            'SystemData.getCreateCharacter' => [Services\SystemData::class, 'getCreateCharacter', $S],

            // Missions
            'CharacterService.startMission' => [Services\CharacterService::class, 'startMission', $C],
            'CharacterService.updateCharacter' => [Services\CharacterService::class, 'updateCharacter', $C],
            'CharacterService.selectFreeSkill' => [Services\CharacterService::class, 'selectFreeSkill', $S],

            // Friends (original Facebook calls, now the Genjutsu friend list)
            'FacebookService.getFriendList' => [Services\FriendService::class, 'getFriendList', $C],
            'FacebookService.getFriendsData' => [Services\FriendService::class, 'getFriendsData', $C],

            // Mission Room party: hired NPCs, recruited friends, profiles
            'FacebookService.getRecruitRecord' => [Services\FriendService::class, 'getRecruitRecord', $C],
            'FacebookService.payToRecruit' => [Services\RecruitService::class, 'payToRecruit', $C],
            'FacebookService.saveRecruitRecord' => [Services\RecruitService::class, 'saveRecruitRecord', $C],
            'CharacterDAO.recruitNpc' => [Services\RecruitService::class, 'recruitNpc', $C],
            'CharacterDAO.getCharacterProfileById' => [Services\RecruitService::class, 'getCharacterProfileById', $C],
            'FacebookService.getChallengeRecord' => [Services\RecruitService::class, 'getChallengeRecord', $C],
            'FacebookService.saveChallengeRecord' => [Services\RecruitService::class, 'saveChallengeRecord', $C],
            'CharacterDAO.rankup' => [Services\CharacterDAO::class, 'rankup', $C],

            // Level-up and emblem gifts
            'SpecialReward.getLvUpReward' => [Services\SpecialRewardService::class, 'getLvUpReward', $C],
            'SpecialReward.claimLvUpReward' => [Services\SpecialRewardService::class, 'claimLvUpReward', $C],
            'SpecialReward.premiumDailyToken' => [Services\SpecialRewardService::class, 'premiumDailyToken', $C],
            'SpecialReward.premiumClaimSkillSet' => [Services\SpecialRewardService::class, 'premiumClaimSkillSet', $C],
            // the free Ninja Emblem trial (3.3's trial popup, App\Support\EmblemTrial)
            'SpecialReward.claimTrialEmblem' => [Services\SpecialRewardService::class, 'claimTrialEmblem', $S],

            // Request Inbox and daily gifts (new requests come from the play page friend picker)
            'FacebookService.getRequestList' => [Services\RequestService::class, 'getRequestList', $C],
            'RequestIndexService.acceptGift' => [Services\RequestService::class, 'acceptGift', $C],
            'RequestIndexService.acceptGiftAll' => [Services\RequestService::class, 'acceptGiftAll', $C],
            'RequestIndexService.ignoreGift' => [Services\RequestService::class, 'ignoreGift', $C],
            'RequestIndexService.ignoreGiftAll' => [Services\RequestService::class, 'ignoreGiftAll', $C],
            'FriendReward.getDailygiftStatus' => [Services\RequestService::class, 'getDailygiftStatus', $C],
            'GiftService.createGiftRecord' => [Services\RequestService::class, 'createGiftRecord', $C],
            'GiftService.confirmDailyItemReward' => [Services\DailyRewardService::class, 'confirmDailyItemReward', $C],

            // Small character calls
            'CharacterDAO.SJClassChange' => [Services\CharacterExtraService::class, 'changeClass', $C],
            'CharacterDAO.payMinigame' => [Services\CharacterExtraService::class, 'payMinigame', $C],
            'CharacterDAO.payMissiongame' => [Services\CharacterExtraService::class, 'payMissiongame', $C],
            'CharacterDAO.checkMiniGameTimeKick' => [Services\CharacterExtraService::class, 'miniGameTimeKick', $C],
            'CharacterDAO.startMission' => [Services\CharacterService::class, 'announceMission', $C],
            'SSTraining.startSSMission' => [Services\SSTrainingService::class, 'startSSMission', $C],

            // Seasonal Pass (App\Game\Pass\SeasonPass)
            'SeasonPass.get' => [Services\SeasonPassService::class, 'get', $C],
            'SeasonPass.claim' => [Services\SeasonPassService::class, 'claim', $C],
            'SeasonPass.claimAll' => [Services\SeasonPassService::class, 'claimAll', $C],
            'EasterFestival.sendBattleEvent' => [Services\CharacterExtraService::class, 'useSealReel', $C],
            'CharacterDAO.makeBattleBetter' => [Services\CharacterExtraService::class, 'damageReport', $C],
            'CharacterDAO.AccRegTutNoticeRead' => [Services\CharacterExtraService::class, 'noticeRead', $S],
            'OptionData.setOption' => [Services\CharacterExtraService::class, 'setOption', $C],
            'CharacterManagement.recoverCharacter' => [Services\CharacterExtraService::class, 'recoverCharacter', $S],
            'Halloween.checkRequestSent' => [Services\RequestService::class, 'checkRequestSent', $C],
            'VisitFriendService.learnSkillFromFriend' => [Services\VisitFriendService::class, 'learnSkillFromFriend', $C],
            'VisitFriendService.learn' => [Services\VisitFriendService::class, 'learn', $C],
            'VisitFriendService.getLearningStatus' => [Services\VisitFriendService::class, 'getLearningStatus', $C],
            'VisitFriendService.getLearnedSkill' => [Services\VisitFriendService::class, 'getLearnedSkill', $C],
            'VisitFriendService.unlearn' => [Services\VisitFriendService::class, 'unlearn', $C],

            // Eudemon Garden (old Hunting House)
            'EudemonGarden.getHuntingStatus' => [Services\EudemonService::class, 'getHuntingStatus', $C],
            'EudemonGarden.buyHuntingTime' => [Services\EudemonService::class, 'buyHuntingTime', $C],
            'EudemonGarden.startHunting' => [Services\EudemonService::class, 'startHunting', $C],
            'EudemonGarden.finishHunting' => [Services\EudemonService::class, 'finishHunting', $C],

            // S-grade missions
            'SLevelMission.getBattleStatus' => [Services\SLevelMissionService::class, 'getBattleStatus', $C],
            'SLevelMission.getChapterStatus' => [Services\SLevelMissionService::class, 'getChapterStatus', $C],
            'SLevelMission.startMission' => [Services\SLevelMissionService::class, 'startMission', $C],
            'SLevelMission.finishMission' => [Services\SLevelMissionService::class, 'finishMission', $C],
            'SLevelMission.useRamen' => [Services\SLevelMissionService::class, 'useRamen', $C],
            'SLevelMission.buyBigRamen' => [Services\SLevelMissionService::class, 'buyBigRamen', $C],

            // Sage training (SS missions)
            'SSTraining.getMissionStatus' => [Services\SSTrainingService::class, 'getMissionStatus', $C],
            'SSTraining.refreshMission' => [Services\SSTrainingService::class, 'refreshMission', $C],
            'SSTraining.finishSSMission' => [Services\SSTrainingService::class, 'finishSSMission', $C],

            // Six-Element Gauntlet (Gauntlet)
            'GodSnap.buyPackage' => [Services\GodSnapService::class, 'buyPackage', $C],
            'GodSnap.buySkillPackage' => [Services\GodSnapService::class, 'buySkillPackage', $C],
            'GodSnap.upgradeWeapon' => [Services\GodSnapService::class, 'upgradeWeapon', $C],
            'GodSnap.learnSlotSkill' => [Services\GodSnapService::class, 'learnSlotSkill', $C],
            'GodSnap.unlockPower' => [Services\GodSnapService::class, 'unlockPower', $C],
            'GodSnap.updateGodSnap' => [Services\GodSnapService::class, 'updateGodSnap', $C],

            // Nine Kage event (KageEvent)
            'Anni9th.kageMissionStatus' => [Services\KageEventService::class, 'kageMissionStatus', $C],
            'Anni9th.selectKageMission' => [Services\KageEventService::class, 'selectKageMission', $C],
            'Anni9th.claimKageMissionReward' => [Services\KageEventService::class, 'claimKageMissionReward', $C],
            'Anni9th.changeKageMission' => [Services\KageEventService::class, 'changeKageMission', $C],
            'Anni9th.upgradeKageSkillPackacge' => [Services\KageEventService::class, 'upgradeKageSkillPackacge', $C],
            'Anni9th.getBattleStatus' => [Services\KageEventService::class, 'getBattleStatus', $C],
            'Anni9th.buyBattleEnergy' => [Services\KageEventService::class, 'buyBattleEnergy', $C],
            'Anni9th.startBattle' => [Services\KageEventService::class, 'startBattle', $C],

            // Tailed Beast pet shop (offer.tailed_beasts)
            'Anni5th.getTailPet' => [Services\TailPetService::class, 'getTailPet', $C],
            'Anni5th.buyPet' => [Services\TailPetService::class, 'buyPet', $C],

            // Limited offer packages (config/packages.php)
            'LimitedPackage201904.buyPackage' => [Services\PackageService::class, 'buy', $C],
            'LimitedPackage201904.buySkillPackage' => [Services\PackageService::class, 'buy', $C],
            'LimitedPackage201904.upgradeSkillPackacge' => [Services\PackageService::class, 'buy', $C],
            'IronMan2016.buyPackage' => [Services\PackageService::class, 'buy', $C],
            'LimitedPackage201904.buySkillPackage2' => [Services\PackageService::class, 'buy', $C],
            'LimitedPackage201904.upgradeSkillPackacge2' => [Services\PackageService::class, 'buy', $C],
            'FathersDayPackage2017.buyPackage' => [Services\PackageService::class, 'buy', $C],
            'FathersDay2016.buySkillPackage' => [Services\PackageService::class, 'buy', $C],
            'FathersDay2016.upgradeSkillPackacge' => [Services\PackageService::class, 'buy', $C],
            'EasterEvent2017.buySkill2' => [Services\PackageService::class, 'buy', $C],
            'EasterEvent2017.upgradeSkill2' => [Services\PackageService::class, 'buy', $C],
            'SkillPackageLimit.getPackageStatus' => [Services\PackageService::class, 'merchantStatus', $C],
            // Special Deals window (Genjutsu, patched client)
            'GjDeals.getDeals' => [Services\DealsService::class, 'list', $C],
            'GjDeals.buy' => [Services\DealsService::class, 'buy', $C],
            // Server-drawn windows (App\Game\Ui): Events, Welcome Login, Daily Gacha, Giveaway Center, ...
            'GjUi.open' => [Services\GjUiService::class, 'open', $C],
            'GjUi.act' => [Services\GjUiService::class, 'act', $C],
            'GjUi.say' => [Services\GjUiService::class, 'say', $C],
            'GjUi.events' => [Services\GjUiService::class, 'events', $C],
            'SkillPackageLimit.buySkillLimit' => [Services\PackageService::class, 'merchantBuy', $C],
            'SkillPackageLimit.buyLimitPackage' => [Services\PackageService::class, 'merchantBuy', $C],
            'InviteToken.getTokenClaimStatus' => [Services\RequestService::class, 'getTokenClaimStatus', $C],

            // Invite Friends panel (Friendship Kunai from website invites)
            'FacebookService.getInviteRecord' => [Services\InviteService::class, 'getInviteRecord', $C],
            'FacebookService.claimInviteReward' => [Services\InviteService::class, 'claimInviteReward', $C],

            // Events (calendar driven; side bar "Events" button)
            'HalloweenEvent2016.getBattleStatus' => [Services\HalloweenEventService::class, 'getBattleStatus', $C],
            'HalloweenEvent2016.buyBattleHeart' => [Services\HalloweenEventService::class, 'buyBattleHeart', $C],
            'HalloweenEvent2016.startBattle' => [Services\HalloweenEventService::class, 'startBattle', $C],

            // Monthly packages (Ninja Association claim popups)
            'SpecialReward.claimValentinePackage' => [Services\MonthlyPackageService::class, 'claimValentinePackage', $C],
            'SpecialReward.claimMarchPackage' => [Services\MonthlyPackageService::class, 'claimMarchPackage', $C],
            'SpecialReward.claimEasterPackage' => [Services\MonthlyPackageService::class, 'claimEasterPackage', $C],
            'SpecialReward.claimAprilPackage' => [Services\MonthlyPackageService::class, 'claimAprilPackage', $C],
            'SpecialReward.claimMayPackage' => [Services\MonthlyPackageService::class, 'claimMayPackage', $C],
            'SpecialReward.claimSakuraPackage' => [Services\MonthlyPackageService::class, 'claimSakuraPackage', $C],
            'SpecialReward.claimJunePackage' => [Services\MonthlyPackageService::class, 'claimJunePackage', $C],
            'SpecialReward.claimJulyPackage' => [Services\MonthlyPackageService::class, 'claimJulyPackage', $C],
            'SpecialReward.claimAugustPackage' => [Services\MonthlyPackageService::class, 'claimAugustPackage', $C],
            'SpecialReward.claimSoccerPackage' => [Services\MonthlyPackageService::class, 'claimSoccerPackage', $C],
            'SpecialReward.claimPatriotPackage' => [Services\MonthlyPackageService::class, 'claimPatriotPackage', $C],
            'SpecialReward.claimMagicPackage' => [Services\MonthlyPackageService::class, 'claimMagicPackage', $C],
            'SpecialReward.claimSeptemberPackage' => [Services\MonthlyPackageService::class, 'claimSeptemberPackage', $C],
            'SpecialReward.claimSpookyPackage' => [Services\MonthlyPackageService::class, 'claimSpookyPackage', $C],

            // Clans (clan_panel / clan_shop)
            'ClanService.getClanStatus' => [Services\ClanService::class, 'getClanStatus', $C],
            'ClanService.getClan' => [Services\ClanService::class, 'getClan', $C],
            'ClanService.getClanList' => [Services\ClanService::class, 'getClanList', $C],
            'ClanService.searchClan' => [Services\ClanService::class, 'searchClan', $C],
            'ClanService.requestMembership' => [Services\ClanService::class, 'requestMembership', $C],
            'ClanService.getMemberRequest' => [Services\ClanService::class, 'getMemberRequest', $C],
            'ClanService.getMemberList' => [Services\ClanService::class, 'getMemberList', $C],
            'ClanService.getHistory' => [Services\ClanService::class, 'getHistory', $C],
            'ClanService.getClanHallData' => [Services\ClanService::class, 'getClanHallData', $C],
            'ClanService.getWarList' => [Services\ClanService::class, 'getWarList', $C],
            'ClanService.buyStamina' => [Services\ClanService::class, 'buyStamina', $C],
            'ClanService.upgradeStamina' => [Services\ClanService::class, 'upgradeStamina', $C],
            'ClanService.getRemainingTime' => [Services\ClanService::class, 'getRemainingTime', $C],
            'ClanService.joinTournament' => [Services\ClanService::class, 'joinTournament', $C],
            'ClanService.getCharacterByUIDs' => [Services\ClanService::class, 'getCharacterByUIDs', $C],
            'ClanManagement.createClan' => [Services\ClanManagementService::class, 'createClan', $C],
            'ClanManagement.constructBuilding' => [Services\ClanManagementService::class, 'constructBuilding', $C],
            'ClanManagement.acceptMemberRequest' => [Services\ClanManagementService::class, 'acceptMemberRequest', $C],
            'ClanManagement.rejectMemberRequest' => [Services\ClanManagementService::class, 'rejectMemberRequest', $C],
            'ClanManagement.rejectAllMemberRequest' => [Services\ClanManagementService::class, 'rejectAllMemberRequest', $C],
            'ClanManagement.removeMember' => [Services\ClanManagementService::class, 'removeMember', $C],
            'ClanManagement.quitClan' => [Services\ClanManagementService::class, 'quitClan', $C],
            'ClanManagement.dismissClan' => [Services\ClanManagementService::class, 'dismissClan', $C],
            'ClanManagement.saveAnnouncement' => [Services\ClanManagementService::class, 'saveAnnouncement', $C],
            'ClanManagement.donateGold' => [Services\ClanManagementService::class, 'donateGold', $C],
            'ClanManagement.donateToken' => [Services\ClanManagementService::class, 'donateToken', $C],
            'ClanManagement.buyMemberSlot' => [Services\ClanManagementService::class, 'buyMemberSlot', $C],
            'ClanManagement.changeClanName' => [Services\ClanManagementService::class, 'changeClanName', $C],
            'ClanManagement.acceptClanInvite' => [Services\ClanManagementService::class, 'acceptClanInvite', $C],
            'MailService.sendClanInvite' => [Services\ClanManagementService::class, 'sendClanInvite', $C],
            'MailService.sendClanInviteById' => [Services\ClanManagementService::class, 'sendClanInviteById', $C],
            'ClanWar.searchClan' => [Services\ClanWarService::class, 'searchClan', $C],
            'ClanWar.getMemberList' => [Services\ClanWarService::class, 'getMemberList', $C],
            'ClanWar.getBattleDefender' => [Services\ClanWarService::class, 'getBattleDefender', $C],
            'ClanWar.generateBattleResult' => [Services\ClanWarService::class, 'generateBattleResult', $C],
            'CharacterDAO.buyItemWithPrestige' => [Services\ShopService::class, 'buyItemWithPrestige', $C],
            'CrewService.getCrewOpen' => [Services\ClanService::class, 'getCrewOpen', $C],

            // Talents (bloodlines), sage modes, resets
            'BloodlineService.discoverBloodline' => [Services\TalentService::class, 'discoverBloodline', $C],
            'BloodlineService.skillUpdate' => [Services\TalentService::class, 'skillUpdate', $C],
            'BloodlineService.convertBP' => [Services\TalentService::class, 'convertBP', $C],
            'BloodlineService.useTalentPill' => [Services\TalentService::class, 'useTalentPill', $C],
            'SenjutsuService.discoverSenjutsu' => [Services\SenjutsuService::class, 'discoverSenjutsu', $C],
            'SenjutsuService.skillUpdate' => [Services\SenjutsuService::class, 'skillUpdate', $C],
            'SenjutsuService.convertSS' => [Services\SenjutsuService::class, 'convertSS', $C],
            'CharacterManagement.resetSkillTalent' => [Services\ResetService::class, 'resetSkillTalent', $C],
            'CharacterManagement.resetSkillSenjutsu' => [Services\ResetService::class, 'resetSkillSenjutsu', $C],
            'CharacterDAO.resetSkill' => [Services\ResetService::class, 'resetSkill', $C],
            'CharacterDAO.claimLevelUp' => [Services\EmblemService::class, 'claimLevelUp', $C],
            'CharacterDAO.upgradeEmblemType' => [Services\EmblemService::class, 'upgradeEmblemType', $C],
            'CharacterDAO.downgradeEmblemType' => [Services\EmblemService::class, 'downgradeEmblemType', $C],
            'CharacterDAO.claimEmblemType2XpBonus' => [Services\EmblemService::class, 'claimEmblemType2XpBonus', $C],
            'CharacterDAO.learnFullSkillSet' => [Services\EmblemService::class, 'learnFullSkillSet', $C],
            'CharacterService.reviveBattleCharacter' => [Services\MiscService::class, 'reviveBattleCharacter', $C],
            'CharacterService.useFriendshipBox' => [Services\MiscService::class, 'useFriendshipBox', $C],
            'CharacterService.getNewsfeedReward' => [Services\MiscService::class, 'getNewsfeedReward', $C],
            'CharacterService.checkFacebookFan' => [Services\MiscService::class, 'checkFacebookFan', $C],
            'CharacterDAO.verify_hp_cp_ap' => [Services\StatTrainingService::class, 'verify', $C],
            'CharacterDAO.train_hp_cp_ap' => [Services\StatTrainingService::class, 'train', $C],

            // Arena (live PvP runs in pvp-server)
            'SystemData.getPvpServerInit' => [Services\PvpService::class, 'getPvpServerInit', $C],
            'SystemData.getPvpServer' => [Services\PvpService::class, 'getPvpServer', $C],
            'CharacterDAO.getPvpCharacter' => [Services\PvpService::class, 'getPvpCharacter', $C],
            'CharacterDAO.applySkillProfile' => [Services\PvpService::class, 'applySkillProfile', $C],
            'PVPService.getRankingList' => [Services\PvpService::class, 'getRankingList', $C],
            'PVPService.getMyRanking' => [Services\PvpService::class, 'getMyRanking', $C],
            'PVPService.buyTournamentTicket' => [Services\PvpService::class, 'buyTournamentTicket', $C],
            'CharacterValidation.validateSkill' => [Services\GearService::class, 'validateSkill', $C],
            'PVPService.pvpFinishRecord' => [Services\PvpService::class, 'pvpFinishRecord', $C],

            // Daily Scratch
            'RouletteService.randomAddScatchCard' => [Services\ScratchService::class, 'randomAddScatchCard', $C],
            'RouletteService.getScratchCardData' => [Services\ScratchService::class, 'getScratchCardData', $C],
            'RouletteService.scratchCardAtfer20Level' => [Services\ScratchService::class, 'scratchCardAtfer20Level', $C],
            'RouletteService.scratchCard' => [Services\ScratchService::class, 'scratchCard', $C],
            'RouletteService.luckySpin' => [Services\LuckySpinService::class, 'luckySpin', $C],
            'Football2018.getFootballData' => [Services\Football2018Service::class, 'getFootballData', $C],
            'Football2018.buyFootballCard' => [Services\Football2018Service::class, 'buyFootballCard', $C],
            'Football2018.getFootballCardHistory' => [Services\Football2018Service::class, 'getFootballCardHistory', $C],
            'Football2018.claimCard' => [Services\Football2018Service::class, 'claimCard', $C],
            'FathersDay2015.getBattleStatus' => [Services\FathersDay2015Service::class, 'getBattleStatus', $C],
            'FathersDay2015.startBattle' => [Services\FathersDay2015Service::class, 'startBattle', $C],
            'FathersDay2015.buyShrineKey' => [Services\FathersDay2015Service::class, 'buyShrineKey', $C],
            'FathersDay2015.buyMotherMaterial' => [Services\FathersDay2015Service::class, 'buyMotherMaterial', $C],
            'FathersDay2015.claimPackage' => [Services\FathersDay2015Service::class, 'claimPackage', $C],
            'FathersDay2015.claimSecretReward' => [Services\FathersDay2015Service::class, 'claimSecretReward', $C],
            'ChildrensDay2018.getSpecialBattleStatus' => [Services\DailyBossService::class, 'getSpecialBattleStatus', $C],
            'ChildrensDay2018.startBattle' => [Services\DailyBossService::class, 'startBattle', $C],
            'MothersDay2016.getSpecialBattleStatus' => [Services\DailyBossService::class, 'getSpecialBattleStatus', $C],
            'MothersDay2016.startBattle' => [Services\DailyBossService::class, 'startBattle', $C],
            'ChildrensDay2018.buyPackage' => [Services\PackageService::class, 'buy', $C],
            'ChildrensDay2018.buySkillPackage' => [Services\PackageService::class, 'buy', $C],
            'Anni4th.claimStickerGift' => [Services\GiftCodeService::class, 'claimStickerGift', $C],
            'WishingTree.claimWishingTreeReward' => [Services\WishingTreeService::class, 'claimWishingTreeReward', $C],
            'GenzusEvent.getStoryStatus' => [Services\GenzuService::class, 'getStoryStatus', $C],
            'SystemData.getPvEServerInit' => [Services\PveService::class, 'init', $C],
            'PVEService.buyEnergy' => [Services\PveService::class, 'buyEnergy', $C],
            'PVEService.getRankingList' => [Services\PveService::class, 'getRankingList', $C],
            'PVEService.getForgeHouseStatus' => [Services\PveService::class, 'getForgeHouseStatus', $C],
            'PVEService.claimPVEForgeHouseReward' => [Services\PveService::class, 'claimPVEForgeHouseReward', $C],

            // Rank exams
            'CharacterService.startSJExam' => [Services\ExamService::class, 'startSJExam', $C],
            'CharacterDAO.watchSJENotice' => [Services\ExamService::class, 'watchSJENotice', $C],
            'CharacterDAO.SJClassSelect' => [Services\ExamService::class, 'SJClassSelect', $C],
            'CharacterService.startNTExam' => [Services\ExamService::class, 'startNTExam', $C],
            'CharacterDAO.NTExamNotice' => [Services\ExamService::class, 'NTExamNotice', $C],
            'CharacterDAO.NTClassSelect' => [Services\ExamService::class, 'NTClassSelect', $C],
            'Lvl80Exam.markRewardListRead' => [Services\ExamService::class, 'markRewardListRead', $C],

            // Hunting House
            'ItemDAO.getCharacterHuntingList' => [Services\HuntingService::class, 'getCharacterHuntingList', $C],
            'ItemDAO.getDailyHuntingPassport' => [Services\HuntingService::class, 'getDailyHuntingPassport', $C],
            'ItemDAO.startHunting' => [Services\HuntingService::class, 'startHunting', $C],
            'ItemDAO.getBossReward' => [Services\HuntingService::class, 'getBossReward', $C],
            'CharacterDAO.startHunting' => [Services\HuntingService::class, 'logBossStart', $C],
            'CharacterDAO.finishHunting' => [Services\HuntingService::class, 'logBossFinish', $C],

            'ItemDAO.forgeObject' => [Services\ForgeService::class, 'forgeObject', $C],

            // Daily task
            'CharacterDAO.updateDailyTask' => [Services\DailyTaskService::class, 'updateDailyTask', $C],
            'CharacterService.completeDailyTask' => [Services\DailyTaskService::class, 'completeDailyTask', $C],
            'FriendReward.getFriendReward' => [Services\DailyTaskService::class, 'getFriendReward', $C],

            // Style Shop
            'SystemData.getHairData' => [Services\StyleService::class, 'getHairData', $C],
            'CharacterManagement.getInvHair' => [Services\StyleService::class, 'getInvHair', $C],
            'CharacterManagement.buyHair' => [Services\StyleService::class, 'buyHair', $C],
            'CharacterManagement.changeHair' => [Services\StyleService::class, 'changeHair', $C],
            'CharacterDAO.changeAppearance' => [Services\StyleService::class, 'changeAppearance', $C],

            // Academy
            'CharacterDAO.trainSkill' => [Services\AcademyService::class, 'trainSkill', $C],
            'CharacterDAO.verifyTrainingSkill' => [Services\AcademyService::class, 'verifyTrainingSkill', $C],
            'CharacterDAO.instantTrainByToken' => [Services\AcademyService::class, 'instantTrainByToken', $C],
            'CharacterDAO.reduceTrainTime' => [Services\AcademyService::class, 'reduceTrainTime', $C],

            // Shops
            'CharacterDAO.buyItem' => [Services\ShopService::class, 'buyItem', $C],
            'CharacterDAO.sellItem' => [Services\ShopService::class, 'sellItem', $C],
            'CharacterDAO.buyItemWithPvpPoint' => [Services\ShopService::class, 'buyItemWithPvpPoint', $C],
            'CharacterDAO.upgradeInvSlot' => [Services\ShopService::class, 'upgradeInvSlot', $C],
            'CharacterService.exchangeTokenToGold' => [Services\ShopService::class, 'exchangeTokenToGold', $C],
            'CharacterDAO.convertCrystal' => [Services\ShopService::class, 'convertCrystal', $C],

            // Gear, attributes, names
            'CharacterDAO.equipCharacter' => [Services\GearService::class, 'equipCharacter', $C],
            'CharacterDAO.updateAP' => [Services\GearService::class, 'updateAP', $C],
            'CharacterDAO.saveResetAP' => [Services\GearService::class, 'saveResetAP', $C],
            'CharacterDAO.resetAPbyToken' => [Services\GearService::class, 'resetAPbyToken', $C],
            'CharacterService.newChangeCharPetName' => [Services\GearService::class, 'newChangeCharPetName', $C],
            'CharacterService.changeName' => [Services\GearService::class, 'changeName', $C],
            'CharacterService.changePetName' => [Services\GearService::class, 'changePetName', $C],

            // Pets
            'CharacterDAO.buyPet' => [Services\PetService::class, 'buyPet', $C],
            'CharacterDAO.activatePet' => [Services\PetService::class, 'activatePet', $C],
            'CharacterDAO.deactivatePet' => [Services\PetService::class, 'deactivatePet', $C],
            'CharacterDAO.deletePet' => [Services\PetService::class, 'deletePet', $C],
            'CharacterDAO.trainPetSkill' => [Services\PetService::class, 'trainPetSkill', $C],
            'CharacterDAO.upgradePet' => [Services\PetService::class, 'upgradePet', $C],
            'PetDAO.addPetMaturityByItem' => [Services\PetService::class, 'addPetMaturityByItem', $C],

            // Mail
            'MailService.getMail' => [Services\MailService::class, 'getMail', $C],
            'MailService.claimRewards' => [Services\MailService::class, 'claimRewards', $C],
            'MailService.claimMail' => [Services\MailService::class, 'claimSingle', $C],
            'MailService.claimSkill' => [Services\MailService::class, 'claimSingle', $C],
            'MailService.claimClothing' => [Services\MailService::class, 'claimSingle', $C],
            'MailService.claimWeapon' => [Services\MailService::class, 'claimSingle', $C],
            'MailService.claimBackItem' => [Services\MailService::class, 'claimSingle', $C],
            'MailService.claimMagatama' => [Services\MailService::class, 'claimSingle', $C],
            'MailService.deleteMail' => [Services\MailService::class, 'deleteMail', $C],

            // Daily features
            'NewDailyRewardStamp2017.getStatus' => [Services\DailyStampService::class, 'getStatus', $C],
            'NewDailyRewardStamp2017.claimReward' => [Services\DailyStampService::class, 'claimReward', $C],

            // Achievements
            'Achievement.flushBattleStat' => [Services\AchievementService::class, 'flushBattleStat', $C],
            'Achievement.flushCharStat' => [Services\AchievementService::class, 'flushCharStat', $C],
            'Achievement.validate' => [Services\AchievementService::class, 'validate', $C],

            // Telemetry (accepted, not used for game logic)
            'Tracking.tutTracking' => [Services\Telemetry::class, 'ok', $P],
            'Tracking.clickIngameLoginBanner' => [Services\Telemetry::class, 'ok', $P],
            'Tracking.generated' => [Services\Telemetry::class, 'ok', $P],
            'Tracking.posted' => [Services\Telemetry::class, 'ok', $P],
            'ReportService.reportAmfError2' => [Services\Telemetry::class, 'report', $P],
            'ReportService.reportBug2' => [Services\Telemetry::class, 'report', $P],
            'ReportService.reportLogDump' => [Services\Telemetry::class, 'report', $P],
            'ReportService.submitData' => [Services\Telemetry::class, 'report', $P],
            'ReportService.saveLog' => [Services\Telemetry::class, 'report', $P],
            'ReportService.submitSkillTrainingError' => [Services\Telemetry::class, 'report', $P],
            'ReportService.reportFriendError' => [Services\Telemetry::class, 'ok', $P],
            'ReportService.pvpActionHitLog' => [Services\Telemetry::class, 'ok', $P],
            'PVPServiceDebug.logData' => [Services\Telemetry::class, 'ok', $P],
            'ReportService.pvpSyncLog' => [Services\Telemetry::class, 'ok', $P],
            'ReportService.pvpTimeLog' => [Services\Telemetry::class, 'ok', $P],
            'ReportService.reportAmfError' => [Services\Telemetry::class, 'report', $P],
            'FriendReward.publishDailyFeed' => [Services\Telemetry::class, 'ok', $P],
            'SmallEvent.gotoWelcomePackageLink' => [Services\Telemetry::class, 'ok', $P],
            'SmallEvent.replyAmazingDraw2014' => [Services\Telemetry::class, 'ok', $P],
            'FileChecking.checkHackActivity' => [Services\Telemetry::class, 'report', $P],
        ];
    }

    public static function find(string $target): ?array
    {
        static $routes = null;
        $routes ??= self::routes();

        return $routes[$target] ?? null;
    }
}
