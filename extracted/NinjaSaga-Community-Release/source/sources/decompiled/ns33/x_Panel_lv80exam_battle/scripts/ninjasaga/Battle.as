package ninjasaga
{
   import bitemycode.facebook.FBUser;
   import com.dynamicflash.util.Base64;
   import com.utils.CreateFilter;
   import com.utils.Environment;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import com.utils.Sha1Encrypt;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Point;
   import flash.media.Sound;
   import flash.text.TextFormat;
   import gs.TweenGroup;
   import gs.TweenLite;
   import gs.easing.Linear;
   import ninjasaga.battle.BattleProcessor;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.ClanData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.DailyTaskData;
   import ninjasaga.data.Data;
   import ninjasaga.data.EffectLangData;
   import ninjasaga.data.EnemyAttributeData;
   import ninjasaga.data.GameEvents;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.PositionType;
   import ninjasaga.data.PvPData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.SenjutsuData;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.WeaponData;
   import ninjasaga.linkage.BattleDoc;
   import ninjasaga.objects.Npc;
   import ninjasaga.objects.Pet;
   
   public final class Battle
   {
      
      private static var battleMc:BattleDoc;
      
      public static var round:uint;
      
      private static var attacker:*;
      
      private static var defender:*;
      
      private static var selectedTarget:*;
      
      public static var partyArr:Array;
      
      public static var enemyArr:Array;
      
      public static var petArr:Array;
      
      private static var battleMusic:Sound;
      
      private static var battleBgDefault:MovieClip;
      
      private static var battleBg:MovieClip;
      
      private static var consumablesUsedHash:String;
      
      private static var rematchTimes:uint;
      
      private static var bWaitingToStartRematch:Boolean;
      
      private static var battleType:String;
      
      private static var _battleResult:uint;
      
      private static var repGain:int;
      
      private static var prestigeGain:int;
      
      public static var feedReward:Object;
      
      public static var lastBattleAction:Object;
      
      public static var showEffectCharId:String;
      
      public static var log_time:int;
      
      public static var log_server_time:int;
      
      public static var log_total_time:int;
      
      public static var log_time_user:String;
      
      public static var whole_battle_time:int;
      
      public static var start_battle_time:int;
      
      public static var finish_battle_time:int;
      
      private static var bRematchAnyPlayerOpponentLeft:Boolean;
      
      private static var bRematchTimedOut:Boolean;
      
      private static var bRematchPressedOk:Boolean;
      
      private static var bRematchOnePlayerWantRematch:Boolean;
      
      public static var commandActionSyncData:Array;
      
      private static var rewardList:Array;
      
      public static const REMATCH_TIME_LIMIT:int = 31;
      
      private static var onBattleMusic:Boolean = false;
      
      private static var atbDisplayObj:Object = {};
      
      private static var isShowLevelUp:Boolean = false;
      
      private static var tweenGroup:TweenGroup = new TweenGroup();
      
      public static var consumablesUsed:uint = 0;
      
      public static var subType:uint = 0;
      
      public static const TYPE_LOCAL:String = "local";
      
      public static const TYPE_NETWORK:String = "network";
      
      private static var connectingAmf:Boolean = false;
      
      private static var battleLog:String = "";
      
      private static var disconnect:Boolean = false;
      
      public static var bossId:String = "";
      
      public static var seal_enemy:Boolean = false;
      
      public static var use_seal_enemy:Boolean = false;
      
      public static var spy_enemy:Boolean = false;
      
      private static var bossRewardXp:int = 0;
      
      private static var bossRewardPetXp:int = 0;
      
      private static var bossRewardGold:int = 0;
      
      private static var bossRewardWeapon:int = 0;
      
      private static var bossRewardMagatama:int = 0;
      
      private static var eventBossArr:Array = ["enemy309","enemy310","enemy311","enemy312","enemy313","enemy314","enemy315","enemy317"];
      
      private static var isEventEnd:Boolean = Central.main.isEventEnd;
      
      private static var bossRewardSkill:int = 0;
      
      public static var isPartyControllable:Boolean = false;
      
      public static var AttackerRandomSkillSlot:int = 999;
      
      public static var DefenderRandomSkillSlot:int = 999;
      
      private static var pvpSyncLogSaved:Boolean = false;
      
      private static var pvpLogTimeSaved:Boolean = false;
      
      private static var isTriggerSkill2002:Boolean = false;
      
      public static var isPlayingSkillAnimation:Boolean = false;
      
      public static var syncCoolDownObj:Object = {};
      
      public static var noCoolDown:Boolean = false;
      
      public static var loadingQuitArr:Array = [];
      
      private static var defaultTarget:* = null;
      
      private static var canSelectparty:Boolean = false;
      
      private static var _selectedPartySkillID:int = -1;
      
      public static var holdTargetIsMember:* = null;
      
      private static var canSelectpartyDead:Boolean = false;
      
      private static const dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private static var battleRoundCounter:int = 0;
      
      private static var battleDamageLog:int = 0;
      
      public static var specialHpData:Object = {
         "display":true,
         "textCatch":"catch",
         "textRangeLess":0,
         "textRangeOver":0,
         "texthpTxt":"",
         "canClick":true,
         "textButton":"catch now",
         "clickFn":new Function(),
         "showConfirm":false,
         "textShowConfirm":"use",
         "textShowConfirmDetailUse":"",
         "textShowConfirmDetailBuy":"",
         "itemId":"",
         "iconData":new Object(),
         "specialRate":1,
         "showGlowBackground":false
      };
      
      public static var isActionBarShow:Boolean = false;
      
      public function Battle()
      {
         super();
      }
      
      private static function get selectedPartySkillID() : int
      {
         return _selectedPartySkillID;
      }
      
      private static function set selectedPartySkillID(param1:int) : void
      {
         if(!canSelectparty && param1 != -1)
         {
            Out.error("Battle","Party Skill selected when Select Party not allowed.");
         }
         if(param1 > 7 || param1 < -1)
         {
            Out.error("Battle","Party Skill selected invalid, skillPos=" + param1 + ".");
         }
         _selectedPartySkillID = param1;
      }
      
      public static function getConstructor() : *
      {
         return Battle.prototype.constructor;
      }
      
      public static function setBattleMusic(param1:Sound) : void
      {
         battleMusic = param1;
      }
      
      public static function setBattleBg(param1:MovieClip = null) : void
      {
         battleBg = param1;
      }
      
      public static function get battleResult() : uint
      {
         return _battleResult;
      }
      
      public static function set battleResult(param1:uint) : void
      {
         _battleResult = param1;
      }
      
      public static function changeBg(param1:MovieClip) : void
      {
         if(battleMc != null)
         {
            GF.removeAllChild(battleMc["bgHolder"]);
            battleMc["bgHolder"].addChild(param1);
            if(Mission.curMissionID == "msn135")
            {
               battleMc["bgHolder"].getChildAt(battleMc["bgHolder"].numChildren - 1).name = "bg";
            }
         }
      }
      
      public static function initBattle(param1:BattleDoc) : void
      {
         var classSkillList:Array = null;
         var i:* = undefined;
         var clanEffect:Object = null;
         var hpBonus:int = 0;
         var cpBonus:int = 0;
         var dmgBonus:int = 0;
         var _battleMc:BattleDoc = param1;
         battleMc = _battleMc;
         Main.hideMenu();
         Main.disableMenu();
         Main.invisibleMapSideBtn();
         bRematchAnyPlayerOpponentLeft = false;
         bRematchTimedOut = false;
         bRematchPressedOk = false;
         bRematchOnePlayerWantRematch = false;
         bWaitingToStartRematch = false;
         isTriggerSkill2002 = false;
         isPlayingSkillAnimation = false;
         classSkillList = Central.main.getMainChar().getClassSkillListArr();
         i = 0;
         while(i < classSkillList.length)
         {
            if(classSkillList[i] == "skill2002")
            {
               isTriggerSkill2002 = true;
            }
            i++;
         }
         battleBgDefault = Central.main.getLib("BattleBG");
         battleBgDefault.name = "";
         if(battleBg == null)
         {
            changeBg(battleBgDefault);
         }
         else
         {
            changeBg(battleBg);
         }
         resetVariables();
         partyArr = new Array();
         enemyArr = new Array();
         petArr = [];
         disconnect = false;
         Main.getMainChar().setBattleActionCB(actionFinish_CB);
         Main.getMainChar().setBattleAttackHitCB(attackHit_CB);
         Main.getMainChar().resetBattleData();
         if(subType == BattleData.SUBTYPE_CLAN)
         {
            clanEffect = {};
            hpBonus = Clan.proc.getAttackerBonus(ClanData.CLAN_HP_BONUS);
            if(hpBonus > 0)
            {
               clanEffect[ClanData.CLAN_HP_BONUS] = {};
               clanEffect[ClanData.CLAN_HP_BONUS].amount = hpBonus;
            }
            cpBonus = Clan.proc.getAttackerBonus(ClanData.CLAN_CP_BONUS);
            if(cpBonus > 0)
            {
               clanEffect[ClanData.CLAN_CP_BONUS] = {};
               clanEffect[ClanData.CLAN_CP_BONUS].amount = cpBonus;
            }
            dmgBonus = Clan.proc.getAttackerBonus(ClanData.CLAN_DAMAGE_BONUS);
            if(dmgBonus > 0)
            {
               clanEffect[ClanData.CLAN_DAMAGE_BONUS] = {};
               clanEffect[ClanData.CLAN_DAMAGE_BONUS].amount = dmgBonus;
            }
            Main.getMainChar().clanEffect = clanEffect;
            Main.getMainChar().restoreOriginalStatus();
            Main.getMainChar().updateBattleFrame();
            Main.updateMenu();
         }
         if(Mission.curMissionID == null)
         {
            Mission.isSpecialActionOfEnemy = false;
         }
         try
         {
            Main.tracking.trackBattleWeapon();
         }
         catch(err:Error)
         {
            Out.error("Battle","initBattle :: TRACKING - trackBattleWeapon");
         }
      }
      
      private static function resetVariables() : void
      {
         round = 0;
         attacker = null;
         defender = null;
         selectedTarget = null;
         consumablesUsed = 0;
         consumablesUsedHash = Sha1Encrypt.encrypt(String(0));
         rematchTimes = 0;
         battleResult = 0;
         repGain = 0;
         battleLog = "";
         bossRewardXp = 0;
         bossRewardGold = 0;
         bossRewardWeapon = 0;
         bossRewardMagatama = 0;
         bossRewardSkill = 0;
      }
      
      public static function resetBattleSetting() : void
      {
         var i:int = 0;
         try
         {
            resetVariables();
            Main.getMainChar().playStandby();
            Main.getMainChar().resetBattleData();
            atbDisplayObj.main_char.x = 0;
            i = 0;
            while(i < enemyArr.length)
            {
               enemyArr[i].restoreOriginalStatus();
               enemyArr[i].isDead = false;
               enemyArr[i].playStandby();
               enemyArr[i].updateBattleFrame();
               enemyArr[i].resetBattleData();
               atbDisplayObj["enemy_" + i].x = 0;
               i++;
            }
            if(partyArr)
            {
               i = 0;
               while(i < partyArr.length)
               {
                  partyArr[i].restoreOriginalStatus();
                  partyArr[i].isDead = false;
                  partyArr[i].playStandby();
                  partyArr[i].updateBattleFrame();
                  partyArr[i].resetBattleData();
                  atbDisplayObj["party_" + i].x = 0;
                  i++;
               }
            }
            if(petArr)
            {
               i = 0;
               while(i < petArr.length)
               {
                  petArr[i].restoreOriginalStatus();
                  petArr[i].isDead = false;
                  petArr[i].playStandby();
                  petArr[i].updateBattleFrame();
                  petArr[i].resetBattleData();
                  petArr[i].resetSkillCooldown();
                  atbDisplayObj["pet_" + i].x = 0;
                  i++;
               }
            }
            if(type == TYPE_NETWORK)
            {
               Main.getMainChar().restoreOriginalStatus();
               Main.getMainChar().SetBloodlinePassiveSkill();
               Main.getMainChar().isDead = false;
               Main.getMainChar().updateBattleFrame();
               Main.updateMenu();
            }
            consumablesUsed = 0;
            consumablesUsedHash = Sha1Encrypt.encrypt(String(0));
         }
         catch(e:Error)
         {
            Out.error("Battle","resetBattle :: " + e.getStackTrace());
            Main.submitLogDump();
         }
      }
      
      private static function sendResetBattleMessage() : void
      {
         var _loc1_:Object = {};
         _loc1_.event = "info";
         _loc1_.state = "reset";
         Out.debug("sendData_event=" + _loc1_.event + ":" + _loc1_.state + " CharacterID=" + Main.getMainChar().getData(DBCharacterData.ID),"");
         Central.client.getInstance().sendData(_loc1_);
      }
      
      public static function addEnemy(param1:*) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = {};
         _loc6_.name = param1.getData(DBCharacterData.NAME);
         _loc6_.id = String(param1.getData(DBCharacterData.ID));
         _loc6_.agility = param1.agility;
         Central.client.getInstance().addEnemy(_loc6_);
         param1.side = BattleData.SIDE_HOSTILE;
         param1.setBattleActionCB(actionFinish_CB);
         param1.setBattleAttackHitCB(attackHit_CB);
         param1.updateBattleFrame();
         param1.resetBattleData();
         if(subType == BattleData.SUBTYPE_CLAN)
         {
            _loc2_ = {};
            _loc3_ = Clan.proc.getDefenderBonus(ClanData.CLAN_HP_BONUS);
            if(_loc3_ > 0)
            {
               _loc2_[ClanData.CLAN_HP_BONUS] = {};
               _loc2_[ClanData.CLAN_HP_BONUS].amount = _loc3_;
            }
            _loc4_ = Clan.proc.getDefenderBonus(ClanData.CLAN_CP_BONUS);
            if(_loc4_ > 0)
            {
               _loc2_[ClanData.CLAN_CP_BONUS] = {};
               _loc2_[ClanData.CLAN_CP_BONUS].amount = _loc4_;
            }
            _loc5_ = Clan.proc.getDefenderBonus(ClanData.CLAN_DAMAGE_BONUS);
            if(_loc5_ > 0)
            {
               _loc2_[ClanData.CLAN_DAMAGE_BONUS] = {};
               _loc2_[ClanData.CLAN_DAMAGE_BONUS].amount = _loc5_;
            }
            param1.clanEffect = _loc2_;
            param1.restoreOriginalStatus();
            param1.updateBattleFrame();
         }
         enemyArr.push(param1);
      }
      
      public static function addParty(param1:*) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = {};
         _loc6_.name = param1.getData(DBCharacterData.NAME);
         _loc6_.id = String(param1.getData(DBCharacterData.ID));
         _loc6_.agility = param1.agility;
         Central.client.getInstance().addParty(_loc6_);
         param1.setBattleActionCB(actionFinish_CB);
         param1.setBattleAttackHitCB(attackHit_CB);
         param1.resetBattleData();
         if(subType == BattleData.SUBTYPE_CLAN)
         {
            _loc2_ = {};
            _loc3_ = Clan.proc.getAttackerBonus(ClanData.CLAN_HP_BONUS);
            if(_loc3_ > 0)
            {
               _loc2_[ClanData.CLAN_HP_BONUS] = {};
               _loc2_[ClanData.CLAN_HP_BONUS].amount = _loc3_;
            }
            _loc4_ = Clan.proc.getAttackerBonus(ClanData.CLAN_CP_BONUS);
            if(_loc4_ > 0)
            {
               _loc2_[ClanData.CLAN_CP_BONUS] = {};
               _loc2_[ClanData.CLAN_CP_BONUS].amount = _loc4_;
            }
            _loc5_ = Clan.proc.getAttackerBonus(ClanData.CLAN_DAMAGE_BONUS);
            if(_loc5_ > 0)
            {
               _loc2_[ClanData.CLAN_DAMAGE_BONUS] = {};
               _loc2_[ClanData.CLAN_DAMAGE_BONUS].amount = _loc5_;
            }
            param1.clanEffect = _loc2_;
            param1.restoreOriginalStatus();
         }
         param1.updateBattleFrame();
         partyArr.push(param1);
      }
      
      public static function addPet(param1:Pet) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = {};
         _loc6_.name = param1.getData(DBCharacterData.NAME);
         _loc6_.id = param1.getData(DBCharacterData.ID);
         _loc6_.agility = param1.agility;
         Central.client.getInstance().addPet(_loc6_);
         param1.setBattleActionCB(actionFinish_CB);
         param1.setBattleAttackHitCB(attackHit_CB);
         param1.resetBattleData();
         param1.resetSkillCooldown();
         if(subType == BattleData.SUBTYPE_CLAN)
         {
            _loc2_ = {};
            switch(param1.side)
            {
               case BattleData.SIDE_FRIENDLY:
                  _loc3_ = Clan.proc.getAttackerBonus(ClanData.CLAN_HP_BONUS);
                  _loc4_ = Clan.proc.getAttackerBonus(ClanData.CLAN_CP_BONUS);
                  _loc5_ = Clan.proc.getAttackerBonus(ClanData.CLAN_DAMAGE_BONUS);
                  break;
               case BattleData.SIDE_HOSTILE:
                  _loc3_ = Clan.proc.getDefenderBonus(ClanData.CLAN_HP_BONUS);
                  _loc4_ = Clan.proc.getDefenderBonus(ClanData.CLAN_CP_BONUS);
                  _loc5_ = Clan.proc.getDefenderBonus(ClanData.CLAN_DAMAGE_BONUS);
            }
            if(_loc3_ > 0)
            {
               _loc2_[ClanData.CLAN_HP_BONUS] = {};
               _loc2_[ClanData.CLAN_HP_BONUS].amount = _loc3_;
            }
            if(_loc4_ > 0)
            {
               _loc2_[ClanData.CLAN_CP_BONUS] = {};
               _loc2_[ClanData.CLAN_CP_BONUS].amount = _loc4_;
            }
            if(_loc5_ > 0)
            {
               _loc2_[ClanData.CLAN_DAMAGE_BONUS] = {};
               _loc2_[ClanData.CLAN_DAMAGE_BONUS].amount = _loc5_;
            }
            param1.clanEffect = _loc2_;
            param1.restoreOriginalStatus();
         }
         param1.updateBattleFrame();
         petArr.push(param1);
      }
      
      public static function restoreMainChar() : void
      {
         battleMc.addMainChar();
      }
      
      public static function onBattleStart() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:uint = 0;
         var _loc3_:TextFormat = null;
         var _loc4_:String = null;
         var _loc5_:int = int(battleMc["atbBar"]["holder"].numChildren);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            battleMc["atbBar"]["holder"].removeChildAt(0);
            _loc6_++;
         }
         var _loc7_:Array = [];
         if(!Central.main.mixer.isPlayingMusic())
         {
            if(battleMusic == null)
            {
               battleMusic = Sound(Main.getLib("BattleBGM"));
            }
            if(Mission.curMissionID == "msn0")
            {
               _loc7_.push(Sound(Main.getLib("TutorialBGM")));
            }
            else if(battleMusic != null)
            {
               _loc7_.push(battleMusic);
            }
            Central.main.mixer.playMusic(_loc7_);
            onBattleMusic = true;
         }
         _loc1_ = Main.getMainChar().getStaticFullBody();
         _loc1_.scaleX = -Data.BATTLE_ATB_CHAR_SCALE;
         _loc1_.scaleY = Data.BATTLE_ATB_CHAR_SCALE;
         _loc1_.y = 0 - _loc1_.height;
         atbDisplayObj.main_char = _loc1_;
         battleMc["atbBar"]["holder"].addChild(_loc1_);
         Main.getMainChar().resetCharMc();
         _loc2_ = 0;
         while(_loc2_ < enemyArr.length)
         {
            _loc1_ = enemyArr[_loc2_].getStaticFullBody();
            _loc1_.scaleX = -Data.BATTLE_ATB_CHAR_SCALE;
            _loc1_.scaleY = Data.BATTLE_ATB_CHAR_SCALE;
            atbDisplayObj["enemy_" + _loc2_] = _loc1_;
            battleMc["atbBar"]["holder"].addChild(_loc1_);
            enemyArr[_loc2_].resetCharMc();
            _loc2_++;
         }
         if(partyArr)
         {
            _loc2_ = 0;
            while(_loc2_ < partyArr.length)
            {
               _loc1_ = partyArr[_loc2_].getStaticFullBody();
               _loc1_.scaleX = -Data.BATTLE_ATB_CHAR_SCALE;
               _loc1_.scaleY = Data.BATTLE_ATB_CHAR_SCALE;
               atbDisplayObj["party_" + _loc2_] = _loc1_;
               battleMc["atbBar"]["holder"].addChild(_loc1_);
               partyArr[_loc2_].resetCharMc();
               _loc2_++;
            }
         }
         if(petArr)
         {
            _loc2_ = 0;
            while(_loc2_ < petArr.length)
            {
               _loc1_ = petArr[_loc2_].getStaticFullBody();
               _loc1_.scaleX = -Data.BATTLE_ATB_CHAR_SCALE;
               _loc1_.scaleY = Data.BATTLE_ATB_CHAR_SCALE;
               atbDisplayObj["pet_" + _loc2_] = _loc1_;
               battleMc["atbBar"]["holder"].addChild(_loc1_);
               petArr[_loc2_].resetCharMc();
               _loc2_++;
            }
         }
         if(type == TYPE_NETWORK)
         {
            _loc3_ = new TextFormat();
            _loc3_.font = "Arial";
            _loc3_.size = 14;
            battleMc["chatDisplayMc"].setStyle("textFormat",_loc3_);
            battleMc["chatDisplayMc"].bgAlpha = 0.5;
            battleMc["chatDisplayMc"].bgOpaqueColor = 0;
            battleMc["chatDisplayMc"].visible = true;
            Main.mapMenu.showChatInput();
            _loc4_ = "";
            if(Central.main.PvpBattleType == "quickMatch")
            {
               _loc4_ = "scrollDisplayMc_1";
            }
            if(Central.main.PvpBattleType == "private")
            {
               _loc2_ = 0;
               while(_loc2_ < Central.main.PvpPVMode)
               {
                  if(Central.main.PvpTeamA[_loc2_] == Main.getMainChar().getData(DBCharacterData.ID))
                  {
                     _loc4_ = "scrollDisplayMc_" + (_loc2_ + 1);
                  }
                  if(Central.main.PvpTeamB[_loc2_] == Main.getMainChar().getData(DBCharacterData.ID))
                  {
                     _loc4_ = "scrollDisplayMc_" + (_loc2_ + 1);
                  }
                  _loc2_++;
               }
            }
            _loc2_ = 1;
            while(_loc2_ <= BattleData.CONSUMABLE_LIMIT)
            {
               battleMc[_loc4_]["scroll_" + String(_loc2_)].gotoAndStop(1);
               _loc2_++;
            }
            start_battle_time = int(getTimeStamp());
         }
         else
         {
            battleMc["chatDisplayMc"].visible = false;
            Main.mapMenu.hideChatInput();
         }
         Central.main.logHuntingMission(true);
         if(Central.main.senjutsuFeature)
         {
            Central.main.senninModeBtn.visible = true;
            Central.main.senninModeBtn.mouseEnabled = false;
            Central.main.senninModeBtn.mouseChildren = false;
            Central.main.senninModeBtn.filters = [dimFilter];
         }
      }
      
      public static function startBattle() : void
      {
         var i:uint = 0;
         if(type == TYPE_NETWORK)
         {
            bWaitingToStartRematch = false;
         }
         if(type == TYPE_LOCAL)
         {
            Main.getMainChar().setCharMc(battleMc["playerMc_1"]["charMc"]);
         }
         else if(type == TYPE_NETWORK)
         {
            Main.getMainChar().setCharMc(battleMc[Main.PvpMainCharMc]["charMc"]);
         }
         Main.updateMenu();
         if(!Main.dispatchGameEvent(GameEvents.BATTLE_START))
         {
            startATB();
         }
         Mission135_SpecialAction();
         if(Main.getMainChar())
         {
            Main.getMainChar().SetBloodlinePassiveSkill();
         }
         i = 0;
         while(i < enemyArr.length)
         {
            if(enemyArr[i])
            {
               enemyArr[i].SetBloodlinePassiveSkill();
               enemyArr[i].setCharMc(battleMc["enemyMc_" + (i + 1)]["charMc"]);
               enemyArr[i].updateBattleFrame();
            }
            i++;
         }
         if(partyArr)
         {
            i = 0;
            while(i < partyArr.length)
            {
               if(partyArr[i])
               {
                  partyArr[i].SetBloodlinePassiveSkill();
               }
               i++;
            }
         }
         if(Main.battleModeSpecial && Main.battleModeSpecial == true)
         {
            specialHpData.showGlowBackground = false;
            specialHpData.showConfirm = false;
            specialHpData.canClick = true;
            specialHpData.display = true;
            specialHpData.lv = enemyArr[0].getLevel();
         }
         if(type == TYPE_NETWORK)
         {
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.getMainChar().pet.swfName,"Pet");
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.getMainChar().getWeapon(),Central.main.tracking.TRACK_WEAPON_TAKEN);
               if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_START + "Premuim");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_START + "Free");
               }
               trackSkillType();
            }
            catch(err:Error)
            {
               Out.error("Battle","startBattle :: TRACKING - trackSkillType");
            }
         }
      }
      
      private static function trackSkillType() : void
      {
         var _loc1_:int = int(Central.main.getMainChar().getLevel());
         var _loc2_:Array = new Array();
         var _loc3_:Array = ["wind","fire","lightning","earth","water"];
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc9_:int = 0;
         for(; _loc9_ < _loc3_.length; _loc9_++)
         {
            if(!Central.main.getMainChar().hasSkillType(_loc3_[_loc9_]))
            {
               continue;
            }
            switch(_loc3_[_loc9_])
            {
               case "wind":
                  _loc4_ = true;
                  _loc2_.push(_loc3_[_loc9_]);
                  break;
               case "fire":
                  _loc5_ = true;
                  _loc2_.push(_loc3_[_loc9_]);
                  break;
               case "lightning":
                  _loc6_ = true;
                  _loc2_.push(_loc3_[_loc9_]);
                  break;
               case "earth":
                  _loc7_ = true;
                  _loc2_.push(_loc3_[_loc9_]);
                  break;
               case "water":
                  _loc8_ = true;
                  _loc2_.push(_loc3_[_loc9_]);
            }
         }
         if(_loc2_.length == 1)
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,_loc2_[0]);
         }
         if(_loc2_.length == 2)
         {
            if(_loc7_ && _loc5_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Fire","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Fire");
               }
            }
            if(_loc7_ && _loc6_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Lighting","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Lighting");
               }
            }
            if(_loc7_ && _loc8_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Water");
               }
            }
            if(_loc7_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Wind");
               }
            }
            if(_loc5_ && _loc6_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Fire_Lighting","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Fire_Lighting");
               }
            }
            if(_loc5_ && _loc8_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Fire_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Fire_Water");
               }
            }
            if(_loc5_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Fire_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Fire_Wind");
               }
            }
            if(_loc6_ && _loc8_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Lighting_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Lighting_Water");
               }
            }
            if(_loc6_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Lighting_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Lighting_Wind");
               }
            }
            if(_loc8_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Water_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Water_Wind");
               }
            }
         }
         if(_loc2_.length == 3)
         {
            if(_loc7_ && _loc5_ && _loc6_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Fire_Lighting","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Fire_Lighting");
               }
            }
            if(_loc7_ && _loc5_ && _loc8_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Fire_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Fire_Water");
               }
            }
            if(_loc7_ && _loc5_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Fire_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Fire_Wind");
               }
            }
            if(_loc7_ && _loc6_ && _loc8_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Lighting_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Lighting");
               }
            }
            if(_loc7_ && _loc6_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Lighting_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Lighting");
               }
            }
            if(_loc7_ && _loc8_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Earth_Water_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Earth_Water_Wind");
               }
            }
            if(_loc5_ && _loc6_ && _loc8_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Fire_Lighting_Water","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Fire_Lighting_Water");
               }
            }
            if(_loc5_ && _loc6_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Fire_Lighting_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Fire_Lighting_Wind");
               }
            }
            if(_loc5_ && _loc8_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Fire_Water_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Fire_Water_Wind");
               }
            }
            if(_loc6_ && _loc8_ && _loc4_)
            {
               if(Central.main.getMainChar().getLevel() == 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,"Lighting_Water_Wind","Lv80");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP_ELEMENTS,_loc1_,"Lighting_Water_Wind");
               }
            }
         }
      }
      
      public static function onBattle() : void
      {
         if(battleMc)
         {
            if(battleMc["actionBar"])
            {
               battleMc["actionBar"].hide();
               isActionBarShow = false;
               if(Central.main.senjutsuFeature)
               {
                  disableSPButton();
               }
               if(Main.battleModeSpecial && Main.battleModeSpecial == true)
               {
                  Main.hidePopupSpecialHpBar();
               }
            }
         }
         Main.hideMenu();
         Main.disableMenu();
         disableTargetSelection();
         var _loc1_:* = Central.battle.getAttacker();
         _loc1_.hideCmdDisplay();
      }
      
      public static function getAttacker() : *
      {
         return attacker;
      }
      
      public static function getDefender() : *
      {
         return defender;
      }
      
      public static function getShowEffectChar() : String
      {
         return showEffectCharId;
      }
      
      public static function getEnemyArr() : Array
      {
         return enemyArr;
      }
      
      public static function getPetMasterById(param1:uint) : *
      {
         var _loc2_:uint = 0;
         if(Main.getMainChar().pet)
         {
            if(int(Main.getMainChar().pet.getData(DBCharacterData.ID)) == param1)
            {
               return Main.getMainChar();
            }
         }
         _loc2_ = 0;
         while(_loc2_ < enemyArr.length)
         {
            if(enemyArr[_loc2_].pet)
            {
               if(int(enemyArr[_loc2_].pet.getData(DBCharacterData.ID)) == param1)
               {
                  return enemyArr[_loc2_];
               }
            }
            _loc2_++;
         }
         if(partyArr)
         {
            _loc2_ = 0;
            while(_loc2_ < partyArr.length)
            {
               if(partyArr[_loc2_].pet)
               {
                  if(int(partyArr[_loc2_].getData(DBCharacterData.ID)) == param1)
                  {
                     return partyArr[_loc2_];
                  }
               }
               _loc2_++;
            }
         }
         return null;
      }
      
      public static function tweenATB(param1:Number, param2:Array) : void
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         tweenGroup.clear();
         tweenGroup.align = TweenGroup.ALIGN_START;
         _loc3_ = 0;
         while(_loc3_ < param2.length)
         {
            if(param2[_loc3_].charId == Main.getMainChar().getData(DBCharacterData.ID))
            {
               if(Main.getMainChar().isDead)
               {
                  atbDisplayObj.main_char.x = 0;
               }
               else
               {
                  tweenGroup.push(TweenLite.to(atbDisplayObj.main_char,param1,{
                     "x":param2[_loc3_].moveTo,
                     "ease":Linear.easeNone
                  }));
               }
            }
            else
            {
               _loc4_ = 0;
               while(_loc4_ < enemyArr.length)
               {
                  if(param2[_loc3_].charId == enemyArr[_loc4_].getData(DBCharacterData.ID))
                  {
                     if(enemyArr[_loc4_].isDead)
                     {
                        atbDisplayObj["enemy_" + _loc4_].x = 0;
                     }
                     else
                     {
                        tweenGroup.push(TweenLite.to(atbDisplayObj["enemy_" + _loc4_],param1,{
                           "x":param2[_loc3_].moveTo,
                           "ease":Linear.easeNone
                        }));
                     }
                     break;
                  }
                  _loc4_++;
               }
               if(partyArr)
               {
                  _loc4_ = 0;
                  while(_loc4_ < partyArr.length)
                  {
                     if(param2[_loc3_].charId == partyArr[_loc4_].getData(DBCharacterData.ID))
                     {
                        if(partyArr[_loc4_].isDead)
                        {
                           atbDisplayObj["party_" + _loc4_].x = 0;
                        }
                        else
                        {
                           tweenGroup.push(TweenLite.to(atbDisplayObj["party_" + _loc4_],param1,{
                              "x":param2[_loc3_].moveTo,
                              "ease":Linear.easeNone
                           }));
                        }
                        break;
                     }
                     _loc4_++;
                  }
               }
               if(petArr)
               {
                  _loc4_ = 0;
                  while(_loc4_ < petArr.length)
                  {
                     if(param2[_loc3_].charId == petArr[_loc4_].getData(DBCharacterData.ID))
                     {
                        if(petArr[_loc4_].isDead)
                        {
                           atbDisplayObj["pet_" + _loc4_].x = 0;
                        }
                        else
                        {
                           tweenGroup.push(TweenLite.to(atbDisplayObj["pet_" + _loc4_],param1,{
                              "x":param2[_loc3_].moveTo,
                              "ease":Linear.easeNone
                           }));
                        }
                        break;
                     }
                     _loc4_++;
                  }
               }
            }
            _loc3_++;
         }
         tweenGroup.onComplete = tweenATBFinish;
      }
      
      public static function tweenATBFinish() : void
      {
         var _loc1_:Object = {};
         _loc1_.event = "info";
         _loc1_.state = "action";
         _loc1_.charId = Main.getMainChar().getData("character_id");
         Central.client.getInstance().sendData(_loc1_);
      }
      
      private static function resetATBPosition() : void
      {
         if(atbDisplayObj.main_char.x >= 600)
         {
            atbDisplayObj.main_char.x = 0;
         }
         var _loc1_:uint = 0;
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            if(atbDisplayObj["enemy_" + _loc1_].x >= 600)
            {
               atbDisplayObj["enemy_" + _loc1_].x = 0;
            }
            _loc1_++;
         }
         if(partyArr)
         {
            _loc1_ = 0;
            while(_loc1_ < partyArr.length)
            {
               if(atbDisplayObj["party_" + _loc1_].x >= 600)
               {
                  atbDisplayObj["party_" + _loc1_].x = 0;
               }
               _loc1_++;
            }
         }
         if(petArr)
         {
            _loc1_ = 0;
            while(_loc1_ < petArr.length)
            {
               if(atbDisplayObj["pet_" + _loc1_].x >= 600)
               {
                  atbDisplayObj["pet_" + _loc1_].x = 0;
               }
               _loc1_++;
            }
         }
      }
      
      public static function startATB() : void
      {
         var _loc1_:Object = {};
         _loc1_.event = "info";
         _loc1_.state = "start_atb";
         _loc1_.charId = Main.getMainChar().getData("character_id");
         Central.client.getInstance().sendData(_loc1_);
      }
      
      public static function checkCanSync(param1:String, param2:Object) : Boolean
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(Boolean(param2) && Boolean(param2.debuff))
         {
            _loc3_ = 0;
            while(_loc3_ < param2.debuff.length)
            {
               _loc4_ = param2.debuff[_loc3_];
               if(_loc4_.type == BattleData.EFFECT_CHAOS)
               {
                  return false;
               }
               _loc3_++;
            }
         }
         if(param1 == "pet")
         {
            return false;
         }
         return true;
      }
      
      public static function characterTurn(param1:String, param2:uint, param3:Object, param4:Object, param5:Array = null) : void
      {
         var _loc6_:uint = 0;
         var _loc7_:Boolean = true;
         _loc7_ = checkCanSync(param1,param3);
         if(_loc7_ == true)
         {
            commandActionSyncData = param5;
         }
         else
         {
            commandActionSyncData = [];
         }
         showEffectCharId = String(param2);
         switch(param1)
         {
            case "player":
               if(param2 == int(Main.getMainChar().getData("character_id")))
               {
                  Main.getMainChar().updateSkill2003Lv();
                  nextAction(Main.getMainChar(),param3,param4);
                  disablePartySelection();
                  if(isTriggerSkill2002 && !((Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_STUN) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_SLEEP)))
                  {
                     isTriggerSkill2002 = false;
                     triggerSkill2002();
                  }
               }
               else
               {
                  _loc6_ = 0;
                  while(_loc6_ < enemyArr.length)
                  {
                     if(param2 == enemyArr[_loc6_].getData(DBCharacterData.ID))
                     {
                        nextAction(enemyArr[_loc6_],param3,param4);
                        break;
                     }
                     _loc6_++;
                  }
                  _loc6_ = 0;
                  while(_loc6_ < partyArr.length)
                  {
                     if(param2 == partyArr[_loc6_].getData(DBCharacterData.ID))
                     {
                        nextAction(partyArr[_loc6_],param3,param4);
                        break;
                     }
                     _loc6_++;
                  }
               }
               break;
            case "enemy":
               _loc6_ = 0;
               while(_loc6_ < enemyArr.length)
               {
                  if(param2 == enemyArr[_loc6_].getData(DBCharacterData.ID))
                  {
                     nextAction(enemyArr[_loc6_],param3,param4);
                     break;
                  }
                  _loc6_++;
               }
               break;
            case "party":
               _loc6_ = 0;
               while(_loc6_ < partyArr.length)
               {
                  if(param2 == partyArr[_loc6_].getData(DBCharacterData.ID))
                  {
                     nextAction(partyArr[_loc6_],param3,param4);
                     break;
                  }
                  _loc6_++;
               }
               break;
            case "pet":
               _loc6_ = 0;
               while(true)
               {
                  if(_loc6_ < petArr.length)
                  {
                     if(param2 == petArr[_loc6_].getData(DBCharacterData.ID))
                     {
                        break;
                     }
                     _loc6_++;
                     continue;
                  }
               }
               nextAction(petArr[_loc6_],param3,param4);
         }
      }
      
      private static function nextAction(param1:*, param2:Object, param3:Object) : void
      {
         attacker = param1;
         attacker.moveToFront();
         if(param2 == null)
         {
            return;
         }
         if(attacker.isDead)
         {
            actionFinish_CB();
         }
         else
         {
            if(param3)
            {
               attacker.setBattleAction(param3);
            }
            Out.debug("Battle","nextAction :: nextRound");
            attacker.nextRound(param2);
            setupAction(param3);
         }
         if(type == TYPE_LOCAL)
         {
            if(attacker.getData(DBCharacterData.ID) == Main.getMainChar().getData(DBCharacterData.ID))
            {
               ++battleRoundCounter;
            }
            if(attacker.getData(DBCharacterData.ID) == Main.getMainChar().getData(DBCharacterData.ID) && round != 0)
            {
               Mission135_SpecialAction();
            }
         }
      }
      
      public static function resetHpCpLimitOver() : void
      {
         if(attacker.hp > attacker.maxHP)
         {
            attacker.hp == attacker.maxHP;
         }
         if(attacker.cp > attacker.maxCP)
         {
            attacker.cp == attacker.maxCP;
         }
         if(attacker.sp > attacker.maxSP)
         {
            attacker.sp == attacker.maxSP;
         }
         if(defender.hp > defender.maxHP)
         {
            defender.hp == defender.maxHP;
         }
         if(defender.cp > defender.maxCP)
         {
            defender.cp == defender.maxCP;
         }
         if(defender.sp > defender.maxSP)
         {
            defender.sp == defender.maxSP;
         }
         attacker.syncHp(attacker.hp);
         attacker.syncCp(attacker.cp);
         attacker.syncSp(attacker.sp);
         defender.syncHp(defender.hp);
         defender.syncCp(defender.cp);
         defender.syncSp(defender.sp);
      }
      
      public static function syncHpCpCommandAction() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         Out.debug("syncHpCpCommandAction >> ",">>");
         var _loc4_:Array = commandActionSyncData;
         Out.debug("syncHpCpCommandAction","syncData >> " + _loc4_);
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc1_ = _loc4_[_loc5_];
            Out.debug("syncHpCpCommandAction","syncObj >> " + GF.printObject(_loc1_));
            if(_loc1_.type == 1)
            {
               _loc2_ = 0;
               while(_loc2_ < Central.main.PvpAllPlayer.length)
               {
                  if(_loc1_.ID == Central.main.PvpAllPlayer[_loc2_])
                  {
                     _loc3_ = getCharacterById(int(_loc1_.ID));
                     Out.debug("syncHpCpCommandAction","SyncHp B4 >> " + _loc3_.hp);
                     Out.debug("syncHpCpCommandAction","SyncCp B4 >> " + _loc3_.cp);
                     Out.debug("syncHpCpCommandAction","SyncSp B4 >> " + _loc3_.sp);
                     _loc3_.syncHp(_loc1_.HP);
                     _loc3_.syncCp(_loc1_.CP);
                     _loc3_.syncSp(_loc1_.SP);
                     Out.debug("syncHpCpCommandAction","SyncHp After >> " + _loc3_.hp);
                     Out.debug("syncHpCpCommandAction","SyncCp After >> " + _loc3_.cp);
                     Out.debug("syncHpCpCommandAction","SyncSp After >> " + _loc3_.sp);
                     _loc3_.updateBattleFrame();
                  }
                  _loc2_++;
               }
            }
            _loc5_++;
         }
         Central.main.updateMenu();
      }
      
      private static function setupAction(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:uint = 0;
         var _loc4_:int = 0;
         var _loc5_:uint = 0;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = attacker.getBattleDebuff();
         var _loc9_:Object = {};
         var _loc10_:uint = 0;
         var _loc11_:Array = [];
         var _loc12_:Array = [];
         var _loc13_:Array = [];
         var _loc14_:Boolean = false;
         if(param1 != null && param1.debuffOverride != true)
         {
            Out.debug("Battle","setupAction :: battleAction >> " + GF.objectToString(param1));
            if(type == TYPE_NETWORK)
            {
               attacker.setBattleAction(param1);
            }
            if(param1.targetType != null && int(param1.targetId) > 0)
            {
               setDefenderById(param1.targetId);
            }
            else
            {
               defender = Main.getMainChar();
            }
            switch(param1.action)
            {
               case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                  attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(677)).replace("[valturn]",param1.duration));
            }
            _loc9_.battleAction = param1;
            _loc9_.targetId = param1.targetId;
            callBattleAction(_loc9_);
            return;
         }
         if(type == TYPE_LOCAL || attacker.getData("character_id") == Main.getMainChar().getData("character_id"))
         {
            _loc14_ = true;
         }
         else if(Main.getMainChar().pet != null)
         {
            if(attacker.getData(DBCharacterData.ID) == Main.getMainChar().pet.getData(DBCharacterData.ID))
            {
               _loc14_ = true;
            }
         }
         if(_loc14_)
         {
            for(_loc2_ in _loc8_)
            {
               switch(_loc2_)
               {
                  case BattleData.EFFECT_CUBE_ILLUSION:
                     if(_loc8_[_loc2_] != null)
                     {
                        if(_loc8_[_loc2_].duration > 0)
                        {
                           if(type != TYPE_NETWORK)
                           {
                              defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(674)).replace("[valturn]",Math.round(_loc8_[_loc2_].duration).toString()));
                           }
                        }
                     }
               }
            }
            if(attacker.constructor == Enemy)
            {
               _loc11_.push(Main.getMainChar());
               if(partyArr)
               {
                  _loc3_ = 0;
                  while(_loc3_ < partyArr.length)
                  {
                     if(!partyArr[_loc3_].isDead)
                     {
                        _loc11_.push(partyArr[_loc3_]);
                     }
                     _loc3_++;
                  }
               }
               defender = _loc11_[Math.floor(NumberUtil.randomNumber(0,_loc11_.length - 0.001))];
               sendCommand();
            }
            if(attacker.constructor == AICharacter)
            {
               attacker.skillCheck();
               if(isPartyControllable == true)
               {
                  if(selectedTarget)
                  {
                     selectedTarget.hideSelection();
                     if(selectedTarget.isDead)
                     {
                        _loc3_ = 0;
                        while(_loc3_ < enemyArr.length)
                        {
                           if(!enemyArr[_loc3_].isDead)
                           {
                              selectedTarget = enemyArr[_loc3_];
                              break;
                           }
                           _loc3_++;
                        }
                     }
                  }
                  else
                  {
                     _loc3_ = 0;
                     while(_loc3_ < enemyArr.length)
                     {
                        if(!enemyArr[_loc3_].isDead)
                        {
                           selectedTarget = enemyArr[_loc3_];
                           break;
                        }
                        _loc3_++;
                     }
                  }
                  selectedTarget.displaySelection();
                  defender = selectedTarget;
                  onPlayerCommand();
               }
               else
               {
                  if(attacker.friendly)
                  {
                     _loc3_ = 0;
                     while(_loc3_ < enemyArr.length)
                     {
                        if(!enemyArr[_loc3_].isDead)
                        {
                           _loc6_ = enemyArr[_loc3_].getBattleDebuff();
                           if(_loc6_[BattleData.EFFECT_SLEEP] == null)
                           {
                              _loc11_.push(_loc3_);
                           }
                           else
                           {
                              _loc12_.push(_loc3_);
                           }
                        }
                        _loc3_++;
                     }
                     _loc4_ = Math.floor(Main.getMainChar().hp / Main.getMainChar().maxHP * 100);
                     holdTargetIsMember = Main.getMainChar();
                     _loc3_ = 0;
                     while(_loc3_ < partyArr.length)
                     {
                        if(!partyArr[_loc3_].isDead && partyArr[_loc3_] != attacker)
                        {
                           if(Math.floor(partyArr[_loc3_].hp / partyArr[_loc3_].maxHP * 100) < _loc4_)
                           {
                              holdTargetIsMember = partyArr[_loc3_];
                           }
                        }
                        _loc3_++;
                     }
                     if(_loc11_.length == 0)
                     {
                        _loc5_ = uint(_loc12_[Math.floor(NumberUtil.randomNumber(0,_loc12_.length - 0.001))]);
                     }
                     else
                     {
                        _loc5_ = uint(_loc11_[Math.floor(NumberUtil.randomNumber(0,_loc11_.length - 0.001))]);
                     }
                     defender = enemyArr[_loc5_];
                  }
                  else
                  {
                     _loc4_ = 0;
                     _loc3_ = 0;
                     while(_loc3_ < enemyArr.length)
                     {
                        if(!enemyArr[_loc3_].isDead && enemyArr[_loc3_] != attacker)
                        {
                           if(_loc4_ == 0 || Math.floor(enemyArr[_loc3_].hp / enemyArr[_loc3_].maxHP * 100) < _loc4_)
                           {
                              _loc4_ = Math.floor(enemyArr[_loc3_].hp / enemyArr[_loc3_].maxHP * 100);
                              holdTargetIsMember = enemyArr[_loc3_];
                           }
                        }
                        _loc3_++;
                     }
                     defender = Main.getMainChar();
                  }
                  sendCommand();
               }
            }
            if(attacker.constructor == Npc)
            {
               _loc3_ = 0;
               while(_loc3_ < enemyArr.length)
               {
                  if(!enemyArr[_loc3_].isDead)
                  {
                     _loc6_ = enemyArr[_loc3_].getBattleDebuff();
                     if(_loc6_[BattleData.EFFECT_SLEEP] == null)
                     {
                        _loc11_.push(_loc3_);
                     }
                     else
                     {
                        _loc12_.push(_loc3_);
                     }
                  }
                  _loc3_++;
               }
               if(_loc11_.length == 0)
               {
                  _loc5_ = uint(_loc12_[Math.floor(NumberUtil.randomNumber(0,_loc12_.length - 0.001))]);
               }
               else
               {
                  _loc5_ = uint(_loc11_[Math.floor(NumberUtil.randomNumber(0,_loc11_.length - 0.001))]);
               }
               defender = enemyArr[_loc5_];
               sendCommand();
            }
            if(attacker.constructor == Character)
            {
               if(selectedTarget)
               {
                  selectedTarget.hideSelection();
                  if(selectedTarget.isDead)
                  {
                     _loc3_ = 0;
                     while(_loc3_ < enemyArr.length)
                     {
                        if(!enemyArr[_loc3_].isDead)
                        {
                           selectedTarget = enemyArr[_loc3_];
                           break;
                        }
                        _loc3_++;
                     }
                  }
               }
               else
               {
                  _loc3_ = 0;
                  while(_loc3_ < enemyArr.length)
                  {
                     if(!enemyArr[_loc3_].isDead)
                     {
                        selectedTarget = enemyArr[_loc3_];
                        break;
                     }
                     _loc3_++;
                  }
               }
               selectedTarget.displaySelection();
               defender = selectedTarget;
               if(param1 != null)
               {
                  if(param1.debuffOverride == true)
                  {
                     _loc7_ = {};
                     _loc7_[BattleData.EFFECT_STUN] = Main.langLib.get(281);
                     _loc7_[BattleData.EFFECT_PET_FREEZE] = Main.langLib.get(820);
                     _loc7_[BattleData.EFFECT_PETRIFICATION] = Main.langLib.get(954);
                     _loc7_[BattleData.EFFECT_SLEEP] = Main.langLib.get(280);
                     _loc7_[BloodlineData.EFFECT_HALLUCINATIONS + ".skill1020"] = Main.langLib.get(820);
                     _loc7_[BattleData.EFFECT_CHAOS] = Main.langLib.get(734);
                     _loc7_[BattleData.EFFECT_FEAR] = Main.langLib.get(304);
                     if(_loc8_[BattleData.EFFECT_CHAOS])
                     {
                        Main.showInfo(String(Central.main.langLib.get(1454)).replace("[valamount]",_loc7_[BattleData.EFFECT_CHAOS]));
                     }
                     else
                     {
                        Main.showInfo(String(Central.main.langLib.get(1454)).replace("[valamount]",_loc7_[param1.action]));
                     }
                  }
               }
               onPlayerCommand();
            }
            if(attacker.constructor == Pet)
            {
               if(attacker.side == BattleData.SIDE_FRIENDLY)
               {
                  _loc3_ = 0;
                  while(_loc3_ < enemyArr.length)
                  {
                     if(!enemyArr[_loc3_].isDead)
                     {
                        _loc6_ = enemyArr[_loc3_].getBattleDebuff();
                        if(_loc6_[BattleData.EFFECT_SLEEP] == null)
                        {
                           _loc11_.push(_loc3_);
                        }
                        else
                        {
                           _loc12_.push(_loc3_);
                           defender = enemyArr[_loc3_];
                        }
                     }
                     _loc3_++;
                  }
                  if(_loc11_.length != 0)
                  {
                     _loc5_ = uint(_loc11_[Math.floor(NumberUtil.randomNumber(0,_loc11_.length - 0.001))]);
                     defender = enemyArr[_loc5_];
                  }
               }
               if(attacker.side == BattleData.SIDE_HOSTILE)
               {
                  defender = Main.getMainChar();
               }
               sendCommand();
            }
         }
      }
      
      private static function sendCommand() : void
      {
         var _loc1_:Object = {};
         _loc1_.event = "info";
         _loc1_.state = "battle_command";
         _loc1_.charId = attacker.getCharacterId();
         _loc1_.targetId = defender.getCharacterId();
         _loc1_.battleAction = attacker.getBattleAction();
         Central.client.getInstance().sendData(_loc1_);
      }
      
      public static function callBattleAction(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc8_:Boolean = false;
         var _loc9_:int = 0;
         var _loc10_:Object = param1.battleAction;
         lastBattleAction = _loc10_;
         if(attacker.getData(DBCharacterData.ID) == Main.getMainChar().getData(DBCharacterData.ID))
         {
            ++round;
         }
         if(_loc10_.action == "weapon_attack")
         {
            _loc4_ = Central.main.WEAPON_DATA.find(attacker.getWeapon());
            _loc5_ = _loc4_[WeaponData.ANIMATION];
            switch(_loc5_)
            {
               case "attack_01":
                  _loc6_ = PositionType.MELEE_2;
                  break;
               default:
                  _loc6_ = PositionType.MELEE_1;
            }
            _loc10_.animation = _loc5_;
            _loc10_.posType = _loc6_;
         }
         attacker.setBattleAction(_loc10_);
         setDefenderById(param1.targetId);
         if(_loc10_.attackerBuff)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc10_.attackerBuff.length)
            {
               if(type == TYPE_NETWORK)
               {
                  _loc3_ = _loc10_.attackerBuff[_loc2_];
                  attacker.setBattleBuff(_loc3_);
               }
               _loc2_++;
            }
         }
         if(_loc10_.attackerDebuff)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc10_.attackerDebuff.length)
            {
               if(checkResisted(_loc10_.attackerDebuff[_loc2_].resisted,attacker) == false)
               {
                  _loc3_ = _loc10_.attackerDebuff[_loc2_];
                  attacker.setBattleDebuff(_loc3_);
               }
               else
               {
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
               }
               _loc2_++;
            }
         }
         if(_loc10_.defenderBuff)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc10_.defenderBuff.length)
            {
               if(type == TYPE_NETWORK)
               {
                  _loc3_ = _loc10_.defenderBuff[_loc2_];
                  defender.setBattleBuff(_loc3_);
               }
               _loc2_++;
            }
         }
         if(_loc10_.defenderDebuff)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc10_.defenderDebuff.length)
            {
               if(checkResisted(_loc10_.defenderDebuff[_loc2_].resisted,defender) == false)
               {
                  _loc3_ = _loc10_.defenderDebuff[_loc2_];
                  defender.setBattleDebuff(_loc3_);
               }
               else
               {
                  defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
               }
               _loc2_++;
            }
         }
         if(type == TYPE_LOCAL && _loc10_.dodge == true)
         {
            if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
            {
               Main.achievement.updateBattleStat(Main.achievementData.DODGE,1);
            }
         }
         if(Boolean(type == TYPE_NETWORK && _loc10_.dodge) && Boolean(Boolean(_loc10_.dodge[Main.getMainChar().getCharacterId])) && _loc10_.dodge[Main.getMainChar().getCharacterId] == true)
         {
            Main.achievement.updateBattleStat(Main.achievementData.DODGE,1);
         }
         switch(_loc10_.action)
         {
            case "skill":
               if(_loc10_)
               {
                  if(_loc10_.withoutCP)
                  {
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1370));
                  }
               }
               if(type == TYPE_NETWORK)
               {
                  _loc7_ = Main.SKILL_DATA[_loc10_.skillId];
                  attacker.updateCP(0 - _loc10_.cp);
                  if(!noCoolDown)
                  {
                     attacker.setSkillCooldown(_loc7_);
                  }
                  else
                  {
                     noCoolDown = false;
                  }
               }
               break;
            case "bloodline":
               if(_loc10_)
               {
                  if(_loc10_.withoutCP)
                  {
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1370));
                  }
               }
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(0 - _loc10_.cp);
               }
               break;
            case "senjutsu":
               if(_loc10_)
               {
                  if(_loc10_.withoutSP)
                  {
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1862)[2]);
                  }
               }
               if(type == TYPE_NETWORK)
               {
                  attacker.updateSP(0 - _loc10_.sp);
               }
         }
         if(_loc10_.attackerRestoreHp != null)
         {
            if(_loc10_.attackerRestoreHp > 0)
            {
               attacker.showOverheadNumber(Timeline.HEAL,"+" + _loc10_.attackerRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateHP(_loc10_.attackerRestoreHp);
               }
            }
         }
         if(_loc10_.attackerRestoreCp != null)
         {
            if(_loc10_.attackerRestoreCp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + _loc10_.attackerRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(_loc10_.attackerRestoreCp);
               }
            }
         }
         if(_loc10_.attackerRestoreSp != null)
         {
            if(_loc10_.attackerRestoreSp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + _loc10_.attackerRestoreSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateSP(_loc10_.attackerRestoreSp);
               }
            }
         }
         if(_loc10_.attackerDamageHp != null)
         {
            if(_loc10_.attackerDamageHp < 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,_loc10_.attackerDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateHP(_loc10_.attackerDamageHp);
               }
            }
         }
         if(_loc10_.attackerDamageCp != null)
         {
            if(_loc10_.attackerDamageCp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"-" + _loc10_.attackerDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(0 - _loc10_.attackerDamageCp);
               }
            }
         }
         if(_loc10_.attackerDamageSp != null)
         {
            if(_loc10_.attackerDamageSp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"-" + _loc10_.attackerDamageSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateSP(0 - _loc10_.attackerDamageSp);
               }
            }
         }
         if(_loc10_.defenderRestoreHp != null)
         {
            if(_loc10_.defenderRestoreHp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"+" + _loc10_.defenderRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateHP(_loc10_.defenderRestoreHp);
               }
            }
         }
         if(_loc10_.defenderDamageCp != null)
         {
            if(_loc10_.defenderDamageCp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"-" + _loc10_.defenderDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateCP(0 - _loc10_.defenderDamageCp);
               }
            }
         }
         if(_loc10_.defenderDamageSp != null)
         {
            if(_loc10_.defenderDamageSp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"-" + _loc10_.defenderDamageSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateSP(0 - _loc10_.defenderDamageSp);
               }
            }
         }
         if(_loc10_.selfhit != null)
         {
            _loc8_ = false;
            _loc9_ = 0;
            if(_loc10_.skillId != null)
            {
               _loc9_ = int(_loc10_.skillId);
               _loc7_ = Central.main.SKILL_DATA[_loc10_.skillId];
               if(_loc7_ != null && _loc7_.effect.type == BattleData.EFFECT_HEAL_MEMBER)
               {
                  _loc8_ = true;
               }
            }
            if(_loc8_)
            {
               attacker.showOverheadNumber(Timeline.WORD,"-" + _loc10_.selfhit + Central.main.langLib.titleTxt(TitleData.HP));
            }
            else
            {
               attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(333)).replace("[valamt]",_loc10_.selfhit));
            }
            if(type == TYPE_NETWORK)
            {
               attacker.updateHP(0 - _loc10_.selfhit);
            }
         }
         actionFlow();
         Central.main.getMainChar().securityCheck();
      }
      
      public static function callBattleFinishHAV(param1:Object) : void
      {
         var winnerIDs:Array = null;
         var EventArray:Array = null;
         var i:* = undefined;
         var j:uint = 0;
         var signature:String = null;
         var signatureData:String = null;
         var _dataObj:Object = param1;
         if(godModeHackCheck())
         {
            Main.onError("2973","");
            return;
         }
         if(type == TYPE_LOCAL)
         {
            if(Main.dispatchGameEvent(GameEvents.BATTLE_FINISH))
            {
               return;
            }
         }
         Main.achievement.updateBattleStat(Main.achievementData.BATTLE,1);
         if(type == TYPE_NETWORK)
         {
            bWaitingToStartRematch = true;
            Main.showAmfLoading();
            Main.getMainChar().updateDB(0,0,[],"",2,Battle);
         }
         winnerIDs = _dataObj.winnerIDs as Array;
         EventArray = [];
         EventArray[0] = Central.main.eventBattleMethod;
         EventArray[1] = int(seal_enemy);
         if(Main.battleModeSpecial && Main.battleModeSpecial == true)
         {
            EventArray[1] = battleRoundCounter;
            if(specialHpData.finalHP)
            {
               EventArray[2] = specialHpData.finalHP;
            }
            else
            {
               EventArray[2] = 0;
            }
            EventArray[3] = specialHpData.lv;
            EventArray[4] = Central.main.battleId;
            EventArray[5] = int(seal_enemy);
         }
         i = 0;
         while(i < winnerIDs.length)
         {
            if(Main.getMainChar().getData(DBCharacterData.ID).toString() == winnerIDs[i].toString())
            {
               if(type == TYPE_NETWORK)
               {
                  if(_dataObj.disconnect != null)
                  {
                     disconnect = true;
                     Main.showInfo(Main.langLib.get(214));
                  }
                  showPvPBattleWin();
               }
               else if(subType == BattleData.SUBTYPE_CLAN)
               {
                  if(connectingAmf)
                  {
                     return;
                  }
                  connectingAmf = true;
                  Main.showAmfLoading();
                  battleResult = 1;
                  if(round > 5)
                  {
                     battleLog = "";
                  }
                  else
                  {
                     battleLog = "Round " + String(round) + " || " + battleLog;
                  }
                  signature = Main.getHash(String(battleResult) + battleLog + Account.getAccountSessionKey());
                  Main.amfClient.service("ClanWar.generateBattleResult",[Account.getAccountSessionKey(),Main.updateSequence(),String(battleResult),battleLog,signature],gotClanBattleResult);
               }
               else if(subType == BattleData.SUBTYPE_BOSS)
               {
                  if(connectingAmf)
                  {
                     return;
                  }
                  connectingAmf = true;
                  Main.showAmfLoading();
                  Central.main.logHuntingMission(false,true);
                  if(isEventEnd)
                  {
                     signature = Main.getHash(String(bossId) + "|0|");
                     Main.amfClient.service("ItemDAO.getBossReward",[Account.getAccountSessionKey(),signature,bossId,0],getBossRewardResponse02);
                  }
                  else
                  {
                     signatureData = "";
                     j = 0;
                     while(j < EventArray.length)
                     {
                        signatureData += EventArray[j];
                        if(j < EventArray.length - 1)
                        {
                           signatureData += ",";
                        }
                        j++;
                     }
                     signature = Main.getHash(String(bossId) + "|0|" + signatureData);
                     Main.amfClient.service("ItemDAO.getBossReward",[Account.getAccountSessionKey(),signature,bossId,0,EventArray],getBossRewardResponse02);
                  }
                  Main.removePartyNpc();
                  Main.partyMembers = null;
                  Main.emptyRecruitedFriends();
               }
               else
               {
                  showBattleWin();
               }
               return;
            }
            i++;
         }
         if(type != TYPE_NETWORK)
         {
            if(subType == BattleData.SUBTYPE_CLAN)
            {
               if(connectingAmf)
               {
                  return;
               }
               connectingAmf = true;
               Main.showAmfLoading();
               battleResult = 2;
               if(round > 5)
               {
                  battleLog = "";
               }
               else
               {
                  battleLog = "Round " + String(round) + " || " + battleLog;
               }
               signature = Main.getHash(String(battleResult) + battleLog + Account.getAccountSessionKey());
               Main.amfClient.service("ClanWar.generateBattleResult",[Account.getAccountSessionKey(),Main.updateSequence(),String(battleResult),battleLog,signature],gotClanBattleResult);
               return;
            }
         }
         if(type == TYPE_NETWORK)
         {
            showPvPBattleLose();
            return;
         }
         if(Main.challengeFriendUID != null)
         {
            if(Main.challengedFriends.indexOf(Main.challengeFriendUID) == -1)
            {
               switch(AppData.type)
               {
                  case AppData.FB:
                     break;
                  case AppData.OK:
                     SNS.sendNotification(String(String(Central.main.langLib.get(299)).replace("[valfbuserusername]",FBUser.username)).replace("[valapplicationurl]",Data.APPLICATION_URL),[Main.challengeFriendUID]);
                     break;
                  case AppData.MP:
                     SNS.sendNotification(String(String(Central.main.langLib.get(298)).replace("[valfbuserusername]",FBUser.username)).replace("[valapplicationurl]",Data.APPLICATION_URL),[Main.challengeFriendUID]);
               }
               Main.challengedFriends.push(Main.challengeFriendUID);
            }
            i = 0;
            while(i < enemyArr.length)
            {
               Main.saveChallengeRecord(enemyArr[i].getData(DBCharacterData.ID),1);
               Panel.getInstance().setChallenged(int(enemyArr[i].getData(DBCharacterData.ID)));
               i++;
            }
            Mission.updateDailyTask(DailyTaskData.TYPE_CHALLENGE,1);
            Main.challengeFriendUID = null;
         }
         if(subType == BattleData.SUBTYPE_CLAN)
         {
            battleResult = 2;
            battleMc.gotoClanResult();
         }
         else
         {
            try
            {
               Central.main.tracking.trackHuntBoss(bossId,Central.main.tracking.TRACK_HUNT_BOSS + Central.main.tracking.TRACK_FAIL);
            }
            catch(err:Error)
            {
               Out.error("Battle","callBattleFinish :: TRACKING - trackHuntBoss(TRACK_FAIL)");
            }
            battleLose();
         }
      }
      
      private static function setDefenderById(param1:int) : void
      {
         var _loc2_:uint = 0;
         Out.debug("Battle","setDefenderById :: _id >> " + param1);
         if(Main.getMainChar().getData("character_id") == param1)
         {
            defender = Main.getMainChar();
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < enemyArr.length)
         {
            if(enemyArr[_loc2_].getData("character_id") == param1)
            {
               defender = enemyArr[_loc2_];
               return;
            }
            _loc2_++;
         }
         if(partyArr)
         {
            _loc2_ = 0;
            while(_loc2_ < partyArr.length)
            {
               if(partyArr[_loc2_].getData(DBCharacterData.ID) == param1)
               {
                  defender = partyArr[_loc2_];
                  return;
               }
               _loc2_++;
            }
         }
         if(petArr)
         {
            _loc2_ = 0;
            while(_loc2_ < petArr.length)
            {
               if(petArr[_loc2_].getData(DBCharacterData.ID) == param1)
               {
                  defender = petArr[_loc2_];
                  return;
               }
               _loc2_++;
            }
         }
      }
      
      public static function setDefender(param1:*) : void
      {
         defender = param1;
      }
      
      private static function getCharacterById(param1:int) : *
      {
         var _loc2_:uint = 0;
         if(Main.getMainChar().getData("character_id") == param1)
         {
            return Main.getMainChar();
         }
         _loc2_ = 0;
         while(_loc2_ < enemyArr.length)
         {
            if(enemyArr[_loc2_].getData("character_id") == param1)
            {
               return enemyArr[_loc2_];
            }
            _loc2_++;
         }
         if(partyArr)
         {
            _loc2_ = 0;
            while(_loc2_ < partyArr.length)
            {
               if(partyArr[_loc2_].getData(DBCharacterData.ID) == param1)
               {
                  return partyArr[_loc2_];
               }
               _loc2_++;
            }
         }
         if(petArr)
         {
            _loc2_ = 0;
            while(_loc2_ < petArr.length)
            {
               if(petArr[_loc2_].getData(DBCharacterData.ID) == param1)
               {
                  return petArr[_loc2_];
               }
               _loc2_++;
            }
         }
      }
      
      private static function actionFlow() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         _loc1_ = attacker.getBattleAction();
         var _loc3_:Point = null;
         if(type == TYPE_LOCAL && _loc1_.dodge == true || Boolean(type == TYPE_NETWORK && _loc1_.dodge) && Boolean(_loc1_.dodge[defender.getCharacterId()] == true))
         {
            if(defender.getWeapon() == "wpn765" || defender.getWeapon() == "wpn921" || defender.getWeapon() == "wpn925")
            {
               defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(330));
            }
         }
         Out.debug("Battle","actionFlow :: battleAction >> " + GF.objectToString(_loc1_));
         Out.debug("Battle","actionFlow :: attacker >> " + attacker.getCharacterName() + " :: defender >> " + defender.getCharacterName() + " :: posType >> " + _loc1_.posType);
         if(_loc1_.posType != null)
         {
            switch(_loc1_.posType)
            {
               case PositionType.MELEE_1:
                  if(attacker.charMc.x < defender.charMc.x)
                  {
                     _loc3_ = new Point(defender.charMc.x - defender.getHitArea().width * Data.BATTLE_CHAR_SCALE - attacker.getHitArea().width * Data.BATTLE_CHAR_SCALE,defender.charMc.y);
                  }
                  else
                  {
                     _loc3_ = new Point(defender.charMc.x + defender.getHitArea().width * Data.BATTLE_CHAR_SCALE + attacker.getHitArea().width * Data.BATTLE_CHAR_SCALE,defender.charMc.y);
                  }
                  break;
               case PositionType.MELEE_2:
                  if(attacker.charMc.x < defender.charMc.x)
                  {
                     _loc3_ = new Point(defender.charMc.x - defender.getHitArea().width * Data.BATTLE_CHAR_SCALE - attacker.getHitArea().width * Data.BATTLE_CHAR_SCALE,defender.charMc.y);
                  }
                  else
                  {
                     _loc3_ = new Point(defender.charMc.x + defender.getHitArea().width * Data.BATTLE_CHAR_SCALE + attacker.getHitArea().width * Data.BATTLE_CHAR_SCALE,defender.charMc.y);
                  }
                  break;
               case PositionType.MELEE_3:
                  Out.debug("Battle","MELEE_3");
                  if(attacker.charMc.x < defender.charMc.x)
                  {
                     _loc3_ = new Point(defender.charMc.x - defender.getHitArea().width * Data.BATTLE_CHAR_SCALE - attacker.getHitArea().width * Data.BATTLE_CHAR_SCALE - 300,defender.charMc.y);
                  }
                  else
                  {
                     _loc3_ = new Point(defender.charMc.x + defender.getHitArea().width * Data.BATTLE_CHAR_SCALE + attacker.getHitArea().width * Data.BATTLE_CHAR_SCALE + 300,defender.charMc.y);
                  }
                  break;
               case PositionType.MELEE_4:
                  if(defender.charMc.x > Data.GAME_WIDTH / 2)
                  {
                     _loc3_ = new Point(Data.GAME_WIDTH / 2 - PositionType.RANGE_2_OFFSET * Data.BATTLE_CHAR_SCALE * 2 / 3,Central.main.getMainChar().charMc.y);
                  }
                  if(defender.charMc.x < Data.GAME_WIDTH / 2)
                  {
                     _loc3_ = new Point(Data.GAME_WIDTH / 2 + PositionType.RANGE_2_OFFSET * Data.BATTLE_CHAR_SCALE * 2 / 3,Central.main.getMainChar().charMc.y);
                  }
                  break;
               case PositionType.RANGE_1:
                  if(attacker.charMc.x < defender.charMc.x)
                  {
                     _loc3_ = new Point(defender.charMc.x,defender.charMc.y - defender.getHitArea().height * Data.BATTLE_CHAR_SCALE / 2);
                  }
                  else
                  {
                     _loc3_ = new Point(defender.charMc.x,defender.charMc.y - defender.getHitArea().height * Data.BATTLE_CHAR_SCALE / 2);
                  }
                  break;
               case PositionType.RANGE_2:
                  if(attacker.charMc.x < defender.charMc.x)
                  {
                     _loc3_ = new Point(defender.charMc.x - PositionType.RANGE_2_OFFSET * Data.BATTLE_CHAR_SCALE,defender.charMc.y);
                  }
                  else
                  {
                     _loc3_ = new Point(defender.charMc.x + defender.getHitArea().width * Data.BATTLE_CHAR_SCALE * 3,defender.charMc.y);
                  }
                  break;
               case PositionType.RANGE_3:
                  if(defender.charMc.x > Data.GAME_WIDTH / 2)
                  {
                     _loc3_ = new Point(defender.charMc.x - defender.getHitArea().width * Data.BATTLE_CHAR_SCALE / 2,defender.charMc.y);
                  }
                  if(defender.charMc.x < Data.GAME_WIDTH / 2)
                  {
                     _loc3_ = new Point(defender.charMc.x + defender.getHitArea().width * Data.BATTLE_CHAR_SCALE / 2,defender.charMc.y);
                  }
            }
         }
         Out.debug("Battle","actionFlow :: battleAction.action >> " + _loc1_.action);
         switch(_loc1_.action)
         {
            case "pass":
               actionFinish_CB();
               break;
            case "attack":
               playAttack(attacker,_loc1_,_loc3_);
               break;
            case "weapon_attack":
               if(Central.main.isNewChar)
               {
                  _loc1_.animation = "attack_01";
               }
               playAttack(attacker,_loc1_,_loc3_);
               break;
            case "charge":
               playCharge(attacker);
               break;
            case "skill":
               attacker.updateBattleFrame();
               playSkill(attacker,_loc1_,_loc3_);
               break;
            case "class_skill":
               playClassSkill(attacker,_loc1_,_loc3_);
               break;
            case "item":
               _loc2_ = Main.ITEM_DATA.find(_loc1_.item);
               if(_loc2_ == null)
               {
                  actionFinish_CB();
               }
               else
               {
                  playAction(attacker,_loc2_.animation);
               }
               break;
            case "special":
               playBattleAction(attacker,_loc1_,_loc3_);
               break;
            case BattleData.EFFECT_STUN:
               attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(332)).replace("[valamt]",_loc1_.duration));
               actionFinish_CB();
               break;
            case "bloodline":
               attacker.updateBattleFrame();
               playBloodline(attacker,_loc1_,_loc3_);
               break;
            case "senjutsu":
               attacker.updateBattleFrame();
               playSenjutsu(attacker,_loc1_,_loc3_);
               break;
            case "event_action":
               playAttack(attacker,_loc1_,_loc3_);
               break;
            default:
               actionFinish_CB();
         }
      }
      
      public static function attackHit_CB() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:Number = NaN;
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:Array = null;
         var _loc8_:* = undefined;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Object = null;
         var _loc12_:int = 0;
         var _loc13_:Object = null;
         var _loc14_:Object = null;
         var _loc15_:String = null;
         var _loc16_:Object = null;
         var _loc17_:Object = null;
         var _loc18_:Object = null;
         var _loc19_:Array = null;
         var _loc20_:String = null;
         var _loc21_:Boolean = false;
         var _loc22_:Object = null;
         var _loc23_:String = null;
         var _loc24_:Object = null;
         var _loc25_:Object = null;
         var _loc26_:Object = null;
         var _loc27_:Array = null;
         var _loc28_:Array = null;
         var _loc29_:Array = null;
         var _loc30_:Number = NaN;
         var _loc31_:int = 0;
         var _loc32_:Object = null;
         var _loc33_:String = null;
         var _loc34_:* = undefined;
         var _loc35_:Object = null;
         var _loc36_:Number = NaN;
         var _loc37_:int = 0;
         var _loc38_:Object = null;
         var _loc39_:String = null;
         var _loc40_:* = undefined;
         var _loc41_:Array = null;
         var _loc42_:uint = 0;
         var _loc43_:String = null;
         var _loc44_:int = 0;
         var _loc45_:int = 0;
         var _loc46_:Object = null;
         var _loc47_:* = undefined;
         if(Main.dispatchGameEvent(GameEvents.BATTLE_ATK_HIT))
         {
            attacker.pauseAnimation();
            return;
         }
         attacker.resumeAnimation();
         _loc1_ = attacker.getBattleAction();
         var _loc48_:Object = attacker.getBattleBuff();
         var _loc49_:Object = attacker.getBattleDebuff();
         var _loc50_:Object = defender.getBattleBuff();
         var _loc51_:Object = attacker.getBattleDebuff();
         var _loc52_:int = 0;
         var _loc53_:int = 0;
         var _loc54_:int = 0;
         var _loc55_:uint = 0;
         var _loc56_:String = "";
         var _loc57_:int = 0;
         var _loc58_:uint = 0;
         var _loc59_:String = "";
         var _loc60_:int = 0;
         if(_loc1_.hitNum == null)
         {
            _loc1_.hitNum = 1;
         }
         else
         {
            ++_loc1_.hitNum;
         }
         if(type == TYPE_LOCAL && _loc1_.dodge == false || Boolean(type == TYPE_NETWORK && _loc1_.dodge) && Boolean(_loc1_.dodge[defender.getCharacterId()] == false))
         {
            if(_loc1_.critical == true)
            {
               if(attacker.getCharacterId() == Main.getMainChar().getCharacterId())
               {
                  Main.achievement.updateBattleStat(Main.achievementData.CRITICAL,1);
               }
            }
            if(_loc1_.effect)
            {
               if(_loc1_.effect.restoreHp)
               {
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateHP(_loc1_.effect.restoreHp);
                  }
                  defender.showOverheadNumber(Timeline.WORD,"+" + _loc1_.effect.restoreHp + " " + String(Central.main.langLib.get(483)).replace("+",""));
               }
               if(_loc1_.effect.restoreCp)
               {
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateCP(_loc1_.effect.restoreCp);
                  }
                  defender.showOverheadNumber(Timeline.WORD,"+" + _loc1_.effect.restoreCp + " " + String(Central.main.langLib.get(350)).replace("+",""));
               }
               defender.updateBattleFrame();
               Main.updateMenu();
               updateSPButton();
               Out.debug("battleAction :: "," battleAction >> " + GF.printObject(_loc1_));
               if(checkResisted(_loc1_.effect.resisted,defender) == true)
               {
                  Out.debug("checkResisted"," 2120");
                  defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
               }
               if(_loc1_.effect.resisted == false || _loc1_.effect.resisted == null)
               {
               }
               if(checkResisted(_loc1_.effect.resisted,defender) == false)
               {
                  switch(_loc1_.effect.type)
                  {
                     case BattleData.EFFECT_SLEEP:
                        if(type == TYPE_NETWORK)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(280));
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_PET_FEAR_WEAKEN:
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_PET_FREEZE:
                        if(_loc1_.effect.activated == true)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(820));
                           if(type == TYPE_NETWORK)
                           {
                              defender.setBattleDebuff(_loc1_.effect);
                           }
                        }
                        break;
                     case BattleData.EFFECT_BURN_HP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.titleTxt(TitleData.HP) + String(_loc1_.effect.damageHp));
                        if(type == TYPE_NETWORK)
                        {
                           defender.updateHP(int(_loc1_.effect.damageHp));
                        }
                        break;
                     case BattleData.EFFECT_BURN_CP_FIX_NUM:
                        if(_loc1_.target == null || type == TYPE_NETWORK)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc1_.effect.damageCp));
                           if(type == TYPE_NETWORK)
                           {
                              defender.updateCP(0 - _loc1_.effect.damageCp);
                           }
                        }
                        else if(_loc1_.target == "all" && type == TYPE_LOCAL)
                        {
                           if(partyArr != null)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < partyArr.length)
                              {
                                 if(!partyArr[_loc5_].isDead)
                                 {
                                    partyArr[_loc5_].showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc1_.effect.damageCp));
                                    partyArr[_loc5_].updateCP(0 - _loc1_.effect.damageCp);
                                 }
                                 _loc5_++;
                              }
                           }
                        }
                        break;
                     case BattleData.EFFECT_ECSTATIC_SOUND:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(609));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_DISMANTLE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(817));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_PET_REDUCE_CHARGE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(804));
                        break;
                     case BattleData.EFFECT_BURN_CP_HP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(482) + String(_loc1_.effect.damageHp));
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc1_.effect.damageCp));
                        if(type == TYPE_NETWORK)
                        {
                           defender.updateHP(int(_loc1_.effect.damageHp));
                           defender.updateCP(0 - int(_loc1_.effect.damageCp));
                        }
                        break;
                     case BattleData.EFFECT_PET_BLEEDING:
                        if(_loc1_.effect.activated == true)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(286) + "(" + String(_loc1_.effect.amount) + "%)");
                           if(type == TYPE_NETWORK)
                           {
                              defender.setBattleDebuff(_loc1_.effect);
                           }
                        }
                        break;
                     case BattleData.EFFECT_FLAME_EATER:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(482) + String(_loc1_.effect.flameEaten));
                        if(type == TYPE_NETWORK)
                        {
                           defender.removeDebuff(BattleData.EFFECT_BURN);
                           defender.removeDebuff(BattleData.EFFECT_PET_BURN);
                           defender.removeDebuff(BattleData.EFFECT_BURNING);
                           defender.updateHP(int(_loc1_.effect.flameEaten));
                        }
                        break;
                     case BattleData.EFFECT_CLEAR_BUFF:
                        if(_loc1_.effect.activated == true)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                           defender.clearBuff();
                           if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                        }
                        break;
                     case BattleData.EFFECT_ADD_COOLDOWN:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(744));
                        if(type == TYPE_NETWORK)
                        {
                           addSkillCoolDown(_loc1_.effect,_loc1_);
                        }
                        break;
                     case BattleData.EFFECT_ADD_ALL_COOLDOWN:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.titleTxt(TitleData.COOLDOWN) + " + " + (_loc1_.effect.amount - 1));
                        if(type == TYPE_NETWORK)
                        {
                           defender.addAllSkillCooldown(_loc1_.effect.amount);
                        }
                        break;
                     case BattleData.EFFECT_PET_DRAIN_HP:
                        _loc9_ = int(_loc1_.effect.damageHp);
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(482) + String(_loc9_));
                        if(type == TYPE_NETWORK)
                        {
                           defender.updateHP(0 - _loc9_);
                        }
                        _loc8_ = getPetMasterById(attacker.getPetId());
                        if(_loc8_)
                        {
                           _loc8_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(483) + String(_loc9_));
                           if(type == TYPE_NETWORK)
                           {
                              _loc8_.updateHP(_loc9_);
                           }
                        }
                        break;
                     case BattleData.EFFECT_PET_DRAIN_CP:
                        _loc10_ = int(_loc1_.effect.damageCp);
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc10_));
                        if(type == TYPE_NETWORK)
                        {
                           defender.updateCP(0 - _loc10_);
                        }
                        _loc8_ = getPetMasterById(attacker.getPetId());
                        if(_loc8_)
                        {
                           _loc8_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + String(_loc10_));
                           if(type == TYPE_NETWORK)
                           {
                              _loc8_.updateCP(_loc10_);
                           }
                        }
                        break;
                     case BattleData.EFFECT_EXTRA_CP_RECOVER:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(755));
                        break;
                     case BattleData.EFFECT_CLEAR_BUFF_NO_RANDOM:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                        if(type == TYPE_NETWORK)
                        {
                           defender.clearBuff();
                           if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                        }
                        break;
                     case BattleData.EFFECT_RESTRICT_CHARGE:
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_CRIT_CHANCE_DMG:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292));
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(747));
                        break;
                     case BattleData.EFFECT_AMONG_ROCKS:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(617));
                        break;
                     case BattleData.EFFECT_HEAL_OVER_TIME:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(596));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.MONSTER_HP1:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(596));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.updateHP(_loc1_.effect.damageHp);
                        }
                        break;
                     case BattleData.EFFECT_CHAOS:
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case SkillData.EFFECT_TYPE_HEAL:
                     case BattleData.EFFECT_ALL_CP_HEAL:
                        healTarget();
                        break;
                     case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(676)));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_AGILITY_BONUS:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(282));
                        break;
                     case BattleData.EFFECT_DODGE_BONUS:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                        break;
                     case BattleData.EFFECT_ALL_CP_DODGE_BONUS:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                        break;
                     case BattleData.EFFECT_PET_DODGE_BONUS:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                        break;
                     case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292));
                        break;
                     case BattleData.EFFECT_REGENERATE_CHAKRA:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(324));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_REGENERATE_HP:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(490));
                        break;
                     case BattleData.EFFECT_MANA_SHIELD:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(594));
                        break;
                     case BattleData.EFFECT_BERSERKER_MODE:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(599));
                        break;
                     case BattleData.EFFECT_THUNDERSTORM_MODE:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(601));
                        setbuffThreat(_loc1_.effect);
                        break;
                     case BattleData.EFFECT_WIND_PEACE:
                     case BattleData.EFFECT_WIND_PEACE_2:
                     case BattleData.EFFECT_WIND_PEACE_3:
                     case BattleData.EFFECT_WIND_PEACE_4:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(611));
                        if(attacker.side == BattleData.SIDE_FRIENDLY)
                        {
                           if(attacker.getCharacterId() != Main.getMainChar().getCharacterId())
                           {
                              Main.getMainChar().showOverheadNumber(Timeline.WORD,Central.main.langLib.get(611));
                              if(type == TYPE_NETWORK)
                              {
                                 Main.getMainChar().setBattleBuff(_loc1_.effect);
                              }
                           }
                           if(partyArr)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < partyArr.length)
                              {
                                 if(!partyArr[_loc5_].isDead)
                                 {
                                    partyArr[_loc5_].showOverheadNumber(Timeline.WORD,Central.main.langLib.get(611));
                                    if(type == TYPE_NETWORK)
                                    {
                                       partyArr[_loc5_].setBattleBuff(_loc1_.effect);
                                    }
                                 }
                                 _loc5_++;
                              }
                           }
                        }
                        if(attacker.side == BattleData.SIDE_HOSTILE)
                        {
                           _loc5_ = 0;
                           while(_loc5_ < enemyArr.length)
                           {
                              if(!enemyArr[_loc5_].isDead)
                              {
                                 enemyArr[_loc5_].showOverheadNumber(Timeline.WORD,Central.main.langLib.get(611));
                                 if(type == TYPE_NETWORK)
                                 {
                                    enemyArr[_loc5_].setBattleBuff(_loc1_.effect);
                                 }
                              }
                              _loc5_++;
                           }
                        }
                        setbuffThreat(_loc1_.effect);
                        break;
                     case BattleData.EFFECT_FIRE_ENERGY_EXCITATION:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(613));
                        if(type == TYPE_NETWORK)
                        {
                           _loc2_ = {
                              "type":BattleData.EFFECT_EXCITATION_CP,
                              "duration":_loc1_.effect.amount
                           };
                           attacker.setBattleBuff(_loc2_);
                           _loc2_ = {
                              "type":BattleData.EFFECT_EXCITATION_CHARGE,
                              "duration":_loc1_.effect.duration
                           };
                           attacker.setBattleBuff(_loc2_);
                        }
                        break;
                     case BattleData.EFFECT_LIGHTING_BUNDLE:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_2:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_3:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_4:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(615));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_AMONG_ROCKS:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(617));
                        break;
                     case BattleData.EFFECT_COLLIDING_WAVE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(619));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                           _loc11_ = {
                              "type":BattleData.EFFECT_STUN,
                              "duration":_loc1_.effect.duration
                           };
                           defender.setBattleDebuff(_loc11_);
                        }
                        break;
                     case BattleData.EFFECT_DARK_CURSE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(649));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_INTERNAL_INJURY:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(648));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_CLEARBUFF_REDUCE_HP_CP:
                     case BattleData.EFFECT_CALM_TARGET:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(737));
                        if(type == TYPE_NETWORK)
                        {
                           defender.clearBuff();
                           if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                        }
                        break;
                     case BattleData.EFFECT_PROFUSION_OF_GHOSTS:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(744));
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(Math.round(defender.maxCP * (_loc1_.effect.amount / 100))));
                        if(type == TYPE_NETWORK)
                        {
                           defender.updateCP(0 - int(Math.round(defender.maxCP * (_loc1_.effect.amount / 100))));
                           defender.addAllSkillCooldown(2);
                        }
                        break;
                     case BattleData.EFFECT_BLOOD_DRINKER:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(819));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_PETRIFICATION:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(954));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_DARKNESS:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1088));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_BLOOD_FEED:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(683)));
                        break;
                     case BattleData.SKILL_307:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1366)));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                           attacker.clearAllDebuff();
                        }
                        break;
                     case BattleData.SKILL_310:
                        attacker.showOverheadNumber(Timeline.WORD,String("SKILL 310   open"));
                        break;
                     case BattleData.SKILL_311:
                        defender.showOverheadNumber(Timeline.WORD,String("SKILL 311   open"));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.SKILL_312:
                        attacker.showOverheadNumber(Timeline.WORD,String("SKILL 312   open"));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_ACCURATE:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(735));
                        break;
                     case BattleData.EFFECT_PET_DISORIENTED:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(891));
                        break;
                     case BattleData.EFFECT_CLEARBUFF_DODGEREDUCTION:
                     case BattleData.EFFECT_INTERNAL_INJURY_DARKNESS:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(799));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                           defender.clearBuff();
                           if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                        }
                        break;
                     case BattleData.SKILL_335:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1369)));
                        setbuffThreat(_loc1_.effect);
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.SKILL_285:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1366)));
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1355)));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                           attacker.clearAllDebuff();
                        }
                        break;
                     case BattleData.SKILL_302:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1366)));
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1358)));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.clearAllDebuff();
                        }
                        break;
                     case BattleData.SKILL_251:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1366)));
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(748)));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.clearAllDebuff();
                        }
                        break;
                     case BattleData.SKILL_268:
                     case BattleData.SKILL_268_2:
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1363)));
                        attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1366)));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                           attacker.clearAllDebuff();
                        }
                        break;
                     case BattleData.SKILL_304:
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1359)));
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1360)));
                        if(type == TYPE_NETWORK)
                        {
                           defender.addSkillCooldown(4,SkillData.TYPE_EARTH);
                        }
                        break;
                     case BattleData.EFFECT_REDUCE_PURIFY_CHANCE:
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1361)));
                        break;
                     case BattleData.SKILL_253:
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1361)));
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1362)));
                        if(type == TYPE_NETWORK)
                        {
                           defender.addSkillCooldown(4,SkillData.TYPE_WATER);
                        }
                        break;
                     case BattleData.EFFECT_GATE_OPENING:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(296));
                        _loc2_ = _loc1_.effect;
                        break;
                     case BattleData.EFFECT_PURIFY:
                        if(_loc1_.effect.activated == true)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(356));
                           if(defender.isBattleDebuffActive(BattleData.SKILL_253) == true)
                           {
                              defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1361) + "(" + defender.getBattleDebuff()[BattleData.SKILL_253].duration + ")"));
                           }
                           if(type == TYPE_NETWORK)
                           {
                              defender.clearAllDebuff();
                              if(_loc1_.effect.restoreHp != null || _loc1_.effect.restoreHp > 0)
                              {
                              }
                           }
                           else
                           {
                              checkWeaponPurifyRestore(defender);
                           }
                        }
                        break;
                     case BattleData.EFFECT_SOUL_CHAINS_BUNDLE:
                        _loc2_ = _loc1_.effect;
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(329));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc2_);
                        }
                        break;
                     case BattleData.EFFECT_RESTORE_CP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + _loc1_.effect.amount);
                        if(type == TYPE_NETWORK)
                        {
                           defender.updateCP(_loc1_.effect.amount);
                        }
                        break;
                     case BattleData.EFFECT_REACTIVE_FORCE:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(533));
                        _loc2_ = _loc1_.effect;
                        break;
                     case BattleData.EFFECT_FRENZY:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(834));
                        break;
                     case BattleData.EFFECT_GUARD:
                     case BattleData.EFFECT_ALL_CP_GUARD_RESIST:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(636));
                        break;
                     case BattleData.EFFECT_LIGHT_IMPLUSE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(651));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_PET_ATTENTION:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(807));
                        break;
                     case BattleData.EFFECT_PET_DAMAGE_BONUS:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(330));
                        _loc2_ = _loc1_.effect;
                        break;
                     case BattleData.EFFECT_COMPLETE_GUARD:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(636));
                        break;
                     case BattleData.EFFECT_CATALYTIC_MATTER:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(814));
                        break;
                     case BattleData.EFFECT_PET_DEBUFF_RESIST:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(822));
                        break;
                     case BattleData.EFFECT_PET_DAMAGE_REDUCTION:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(322));
                        break;
                     case BattleData.EFFECT_PET_HEAL:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(830));
                        break;
                     case BattleData.EFFECT_PET_DAMAGE_TO_CP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(832));
                        break;
                     case BattleData.EFFECT_PET_SAVE_CP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(805));
                        break;
                     case BattleData.EFFECT_PET_REFLECT_ATTACK:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(873));
                        break;
                     case BattleData.EFFECT_PET_LIGHTNING:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(875));
                        break;
                     case BattleData.EFFECT_PET_DRAIN_HP_KEKKAI:
                     case BattleData.EFFECT_ALL_CP_DRAIN_HP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(878));
                        break;
                     case BattleData.EFFECT_BLOODLUST_DEDICATION:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(356));
                        if(type == TYPE_NETWORK)
                        {
                           defender.clearAllDebuff();
                        }
                        else
                        {
                           checkWeaponPurifyRestore(defender);
                        }
                        break;
                     case BattleData.EFFECT_ATTACK_MODE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(881));
                        break;
                     case BattleData.EFFECT_DEFENCE_MODE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(883));
                        break;
                     case BattleData.EFFECT_WAKE_UP:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(890));
                        if(type == TYPE_NETWORK)
                        {
                           defender.getBattleDebuff()[BattleData.EFFECT_SLEEP] = null;
                        }
                        break;
                     case BattleData.EFFECT_PET_ENERGIZE:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(893));
                        break;
                     case BattleData.EFFECT_BUNNY_FRENZY:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(834));
                        break;
                     case BattleData.EFFECT_BATTLE_BUNNY_FRENZY:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1871));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleBuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.SKILL_234:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(807));
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(74));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                           attacker.clearAllDebuff();
                        }
                        break;
                     case BattleData.SKILL_369:
                     case BattleData.SKILL_501:
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.SKILL_377:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(325));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_DOT_HP:
                        if(type == TYPE_NETWORK)
                        {
                           attacker.setBattleBuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_CLEARBUFF_DAMAGEREDUCTION:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(737));
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                           defender.clearBuff();
                           if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                        }
                        break;
                     case BattleData.SKILL_341:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(817));
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(762));
                        if(type == TYPE_NETWORK)
                        {
                           defender.setBattleDebuff(_loc1_.effect);
                        }
                        break;
                     case BattleData.EFFECT_DAMAGE_DELAY_INJURY:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(648));
                        break;
                     case BattleData.EFFECT_HEAL_MEMBER:
                        healTarget();
                        break;
                     case BattleData.EFFECT_PET_PERSEVERANCE_MASTER:
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1807)[0]);
                  }
               }
            }
            if(_loc1_.reflectEffect)
            {
               defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(752));
               checkReflectGenjutsu(_loc1_.reflectEffect);
               if(type == TYPE_NETWORK)
               {
                  attacker.setBattleDebuff(_loc1_.reflectEffect);
               }
            }
            attacker.updateBattleFrame();
            defender.updateBattleFrame();
         }
         switch(_loc1_.action)
         {
            case "attack":
               damageTarget();
               break;
            case "weapon_attack":
               switch(attacker.getWeapon())
               {
                  case "wpn332":
                     if(_loc1_.weapon_activated)
                     {
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(887));
                        _loc1_.weapon_activated = false;
                     }
                     break;
                  case "wpn180":
                  case "wpn979":
                     if(_loc1_.weapon_activated)
                     {
                        defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                        if(defender.getCharacterId() == Main.getMainChar().getCharacterId())
                        {
                           Central.main.extream_mode = false;
                        }
                        _loc1_.weapon_activated = false;
                     }
                     break;
                  case "wpn333":
                     if(_loc1_.weapon_activated)
                     {
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(289)).replace("[valamt]","2"));
                        _loc1_.weapon_activated = false;
                     }
                     break;
                  case "wpn802":
                     if(type == TYPE_LOCAL && _loc1_.dodge == false || Boolean(type == TYPE_NETWORK && _loc1_.dodge) && Boolean(_loc1_.dodge[defender.getCharacterId()] == false))
                     {
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1609));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.reduceSkillCooldown(3,BattleData.REDUCETYPE_SKILL,SkillData.TYPE_GENJUTSU);
                        }
                     }
                     break;
                  case "wpn819":
                     if(_loc1_.weapon_activated)
                     {
                        defender.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(820)));
                        _loc1_.weapon_activated = false;
                     }
                     break;
                  case "wpn977":
                     if(type == TYPE_LOCAL && _loc1_.dodge == false || Boolean(type == TYPE_NETWORK && _loc1_.dodge) && Boolean(_loc1_.dodge[defender.getCharacterId()] == false))
                     {
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1609));
                        if(type == TYPE_NETWORK)
                        {
                           attacker.reduceSkillCooldown(1,BattleData.REDUCETYPE_SKILL,SkillData.TYPE_GENJUTSU);
                        }
                     }
               }
               damageTarget();
               break;
            case "charge":
               if(attacker.isBattleBuffActive(BattleData.EFFECT_EXTRA_CP_RECOVER))
               {
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(755));
               }
               if(_loc1_.restoreHp)
               {
                  attacker.showOverheadNumber(Timeline.HEAL,"+" + _loc1_.restoreHp + " " + String(Central.main.langLib.get(483)).replace("+",""));
               }
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(_loc1_.cpRestore);
                  if(_loc1_.restoreHp)
                  {
                     attacker.updateHP(_loc1_.restoreHp);
                  }
               }
               attacker.updateBattleFrame();
               setchargeThreat();
               break;
            case "skill":
               damageTarget();
               break;
            case "class_skill":
               switch(_loc1_.effect.type)
               {
                  case BattleData.SKILL_2000:
                     healTarget();
                     break;
                  case BattleData.SKILL_2001:
                     _loc2_ = _loc1_.effect;
                     attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1366)));
                     if(type == TYPE_NETWORK)
                     {
                        attacker.clearAllDebuff();
                     }
                     break;
                  case BattleData.SKILL_2003:
                     _loc2_ = _loc1_.effect;
                     if(type == TYPE_NETWORK)
                     {
                        attacker.setBattleDebuff(_loc2_);
                     }
               }
               damageTarget();
               break;
            case "item":
               _loc13_ = Central.main.ITEM_DATA.find(_loc1_.item);
               switch(_loc13_.effect)
               {
                  case BattleData.ITEM_PERCENT_HP:
                  case BattleData.ITEM_RESTORE_HP:
                     _loc52_ = int(_loc1_.restoreHp);
                     if(type == TYPE_NETWORK)
                     {
                        attacker.updateHP(_loc52_);
                     }
                     attacker.updateBattleFrame();
                     attacker.showOverheadNumber(Timeline.HEAL,"+" + _loc52_ + " " + String(Central.main.langLib.get(483)).replace("+",""));
                     break;
                  case BattleData.ITEM_PERCENT_CP:
                  case BattleData.ITEM_RESTORE_CP:
                     _loc53_ = int(_loc1_.restoreCp);
                     if(type == TYPE_NETWORK)
                     {
                        attacker.updateCP(_loc53_);
                     }
                     attacker.updateBattleFrame();
                     attacker.showOverheadNumber(Timeline.WORD,"+" + _loc53_ + " " + String(Central.main.langLib.get(350)).replace("+",""));
                     break;
                  case BattleData.ITEM_PERCENT_HPCP:
                  case BattleData.ITEM_SPECIAL_RUNE_SCROLL:
                     _loc52_ = int(_loc1_.restoreHp);
                     _loc53_ = int(_loc1_.restoreCp);
                     if(type == TYPE_NETWORK)
                     {
                        attacker.updateHP(_loc52_);
                        attacker.updateCP(_loc53_);
                     }
                     attacker.updateBattleFrame();
                     attacker.showOverheadNumber(Timeline.HEAL,"+" + _loc52_ + " " + String(Central.main.langLib.get(483)).replace("+",""));
                     attacker.showOverheadNumber(Timeline.WORD,"+" + _loc53_ + " " + String(Central.main.langLib.get(350)).replace("+",""));
                     break;
                  case BattleData.EFFECT_DAMAGE_BONUS:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(330));
                     break;
                  case BattleData.EFFECT_DAMAGE_REDUCTION:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(322));
                     break;
                  case BattleData.ITEM_DAMAGE_BONUS_N_REDUCTION:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(330));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(322));
                     break;
                  case BattleData.EFFECT_DODGE_BONUS:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                     break;
                  case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292));
                     break;
                  case BattleData.ITEM_DODGE_BONUS_N_CRITICAL_CHANCE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292));
                     break;
                  case BattleData.ITEM_DODGE_BONUS_N_PURIFY_CHANCE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1688));
                     break;
                  case BattleData.ITEM_CRITICAL_CHANCE_N_PURIFY_CHANCE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1688));
                     break;
                  case BattleData.ITEM_DAMAGE_BONUS_N_ACCURATE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(735));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(745));
                     break;
                  case BattleData.EFFECT_REGENERATE_HP:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(490));
                     break;
                  case BattleData.EFFECT_ADD_PURIFY_CHANCE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1688));
                     break;
                  case BattleData.EFFECT_ACCURATE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(735));
                     break;
                  case BattleData.ITEM_CLEARDEBUFF_RESIST:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(737));
                     attacker.clearAllDebuff();
                     break;
                  case BattleData.ITEM_STRENGTHEN_N_BLEEDING:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(330));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(286));
                     break;
                  case BattleData.ITEM_BOTH_DAMAGE_REDUCTION:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(322));
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
                     break;
                  case BattleData.ITEM_EFFECT_SEAL_GAN:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1725)[0]);
                     break;
                  case BattleData.ITEM_EFFECT_SPY_CP:
                     _loc53_ = int(_loc1_.restoreCp);
                     if(type == TYPE_NETWORK)
                     {
                        attacker.updateCP(_loc53_);
                     }
                     attacker.updateBattleFrame();
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1725)[1]);
                     attacker.showOverheadNumber(Timeline.WORD,"+" + _loc53_ + " " + String(Central.main.langLib.get(350)).replace("+",""));
               }
               break;
            case "special":
               switch(_loc1_.effect.type)
               {
                  case BattleData.EFFECT_PET_RANDOM_EFFECT_ON_DEFENDER:
                     _loc2_ = _loc1_.effect;
                     _loc28_ = [];
                     if(_loc2_.EffectArray)
                     {
                        _loc28_ = _loc2_.EffectArray;
                        _loc30_ = NumberUtil.getRandom();
                        _loc31_ = 0;
                        _loc32_ = {};
                        _loc33_ = "";
                        _loc34_ = 0;
                        while(_loc34_ < _loc28_.length)
                        {
                           if(_loc30_ >= _loc28_[_loc34_].chance)
                           {
                              _loc31_ = _loc34_;
                           }
                           _loc34_++;
                        }
                        _loc32_ = _loc28_[_loc31_];
                        _loc33_ = GetOverHeadString(_loc32_);
                        if(!_loc1_.dodge)
                        {
                           if(_loc32_.isDebuff == true)
                           {
                              if(defender.setBattleDebuff(_loc32_))
                              {
                                 defender.showOverheadNumber(Timeline.WORD,_loc33_);
                                 if(_loc32_.type == BattleData.EFFECT_COLLIDING_WAVE)
                                 {
                                    _loc35_ = {};
                                    _loc35_.type = BattleData.EFFECT_STUN;
                                    _loc35_.duration = _loc32_.duration;
                                    defender.setBattleDebuff(_loc35_);
                                 }
                              }
                              else
                              {
                                 defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                              }
                           }
                           else
                           {
                              defender.setBattleBuff(_loc32_);
                              defender.showOverheadNumber(Timeline.WORD,_loc33_);
                           }
                        }
                     }
                     break;
                  case BattleData.EFFECT_PET_RANDOM_EFFECT_ON_MASTER:
                     _loc2_ = _loc1_.effect;
                     _loc29_ = [];
                     if(_loc2_.EffectArray)
                     {
                        _loc29_ = _loc2_.EffectArray;
                        _loc36_ = NumberUtil.getRandom();
                        _loc37_ = 0;
                        _loc38_ = {};
                        _loc39_ = "";
                        _loc40_ = 0;
                        while(_loc40_ < _loc29_.length)
                        {
                           if(_loc36_ >= _loc29_[_loc40_].chance)
                           {
                              _loc37_ = _loc40_;
                           }
                           _loc40_++;
                        }
                        _loc38_ = _loc29_[_loc37_];
                        _loc39_ = GetOverHeadString(_loc38_);
                        switch(_loc38_.type)
                        {
                           case SkillData.EFFECT_TYPE_HEAL:
                              healTarget();
                              break;
                           case BattleData.EFFECT_RESTORE_CP:
                              defender.showOverheadNumber(Timeline.WORD,_loc39_ + _loc38_.amount);
                              defender.updateCP(_loc38_.amount);
                              break;
                           case BattleData.EFFECT_COOLDOWN_REDUCTION:
                              defender.showOverheadNumber(Timeline.WORD,_loc39_);
                              _loc41_ = defender.getData(DBCharacterData.SKILLS);
                              _loc42_ = 0;
                              _loc43_ = "";
                              _loc44_ = 0;
                              _loc42_ = 0;
                              while(true)
                              {
                                 if(_loc42_ < _loc41_.length)
                                 {
                                    _loc43_ = _loc41_[_loc42_];
                                    if(defender.isBattleSkillCooldown(_loc43_))
                                    {
                                       _loc44_ = int(defender.getBattleSkillCooldown(_loc43_));
                                       _loc44_ = _loc44_ - int(_loc38_.amount);
                                       if(_loc44_ <= 0)
                                       {
                                          _loc44_ = 0;
                                       }
                                       defender.battleSkillCooldown[_loc43_] = _loc44_;
                                    }
                                    _loc42_++;
                                    continue;
                                 }
                              }
                        }
                     }
               }
               damageTarget();
               break;
            case "bloodline":
               _loc14_ = _loc1_.effect;
               _loc15_ = "";
               if(_loc1_.BLSKILLID)
               {
                  _loc15_ = _loc1_.BLSKILLID;
               }
               _loc16_ = {};
               _loc17_ = {};
               _loc18_ = {};
               _loc19_ = [];
               if(Boolean(_loc14_.effect_type_1) && _loc14_.effect_type_1 != "")
               {
                  _loc16_.type = _loc14_.effect_type_1;
                  _loc16_.duration = _loc14_.duration_1;
                  _loc16_.target = _loc14_.effect_target_1;
                  _loc16_.chancetohit = _loc14_.effect_chancetohit_1;
                  _loc16_.chancetoeffect = _loc14_.effect_chancetoeffect_1;
                  _loc16_.requirement = _loc14_.effect_requirement_1;
                  _loc16_.amount = _loc14_.effect_amount_1;
                  _loc16_.hit = _loc14_.effect_hit_1;
                  _loc16_.resisted = _loc14_.effect_resisted_1;
                  _loc19_.push(_loc16_);
               }
               if(Boolean(_loc14_.effect_type_2) && _loc14_.effect_type_2 != "")
               {
                  _loc17_.type = _loc14_.effect_type_2;
                  _loc17_.duration = _loc14_.duration_2;
                  _loc17_.target = _loc14_.effect_target_2;
                  _loc17_.chancetohit = _loc14_.effect_chancetohit_2;
                  _loc17_.chancetoeffect = _loc14_.effect_chancetoeffect_2;
                  _loc17_.requirement = _loc14_.effect_requirement_2;
                  _loc17_.amount = _loc14_.effect_amount_2;
                  _loc17_.hit = _loc14_.effect_hit_2;
                  _loc17_.resisted = _loc14_.effect_resisted_2;
                  _loc19_.push(_loc17_);
               }
               if(Boolean(_loc14_.effect_type_3) && _loc14_.effect_type_3 != "")
               {
                  _loc18_.type = _loc14_.effect_type_3;
                  _loc18_.duration = _loc14_.duration_3;
                  _loc18_.target = _loc14_.effect_target_3;
                  _loc18_.chancetohit = _loc14_.effect_chancetohit_3;
                  _loc18_.chancetoeffect = _loc14_.effect_chancetoeffect_3;
                  _loc18_.requirement = _loc14_.effect_requirement_3;
                  _loc18_.amount = _loc14_.effect_amount_3;
                  _loc18_.hit = _loc14_.effect_hit_3;
                  _loc18_.resisted = _loc14_.effect_resisted_3;
                  _loc19_.push(_loc18_);
               }
               _loc20_ = "";
               _loc21_ = true;
               _loc5_ = 0;
               while(_loc5_ < _loc19_.length)
               {
                  if(_loc19_[_loc5_].target != 0 && _loc19_[_loc5_].target != 3 && _loc19_[_loc5_].target != 4)
                  {
                     _loc21_ = false;
                  }
                  _loc5_++;
               }
               _loc5_ = 0;
               while(_loc5_ < _loc19_.length)
               {
                  showBloodlineEffect(_loc19_[_loc5_],_loc15_,_loc1_);
                  _loc5_++;
               }
               damageTarget();
               break;
            case "senjutsu":
               _loc22_ = _loc1_.effect;
               _loc23_ = "";
               if(_loc1_.SENSKILLID)
               {
                  _loc23_ = _loc1_.SENSKILLID;
               }
               _loc24_ = {};
               _loc25_ = {};
               _loc26_ = {};
               _loc27_ = [];
               if(Boolean(_loc22_.effect_type_1) && _loc22_.effect_type_1 != "")
               {
                  _loc24_.type = _loc22_.effect_type_1;
                  _loc24_.duration = _loc22_.duration_1;
                  _loc24_.target = _loc22_.effect_target_1;
                  _loc24_.chancetohit = _loc22_.effect_chancetohit_1;
                  _loc24_.chancetoeffect = _loc22_.effect_chancetoeffect_1;
                  _loc24_.requirement = _loc22_.effect_requirement_1;
                  _loc24_.amount = _loc22_.effect_amount_1;
                  _loc24_.hit = _loc22_.effect_hit_1;
                  _loc24_.resisted = _loc22_.effect_resisted_1;
                  _loc27_.push(_loc24_);
               }
               if(Boolean(_loc22_.effect_type_2) && _loc22_.effect_type_2 != "")
               {
                  _loc25_.type = _loc22_.effect_type_2;
                  _loc25_.duration = _loc22_.duration_2;
                  _loc25_.target = _loc22_.effect_target_2;
                  _loc25_.chancetohit = _loc22_.effect_chancetohit_2;
                  _loc25_.chancetoeffect = _loc22_.effect_chancetoeffect_2;
                  _loc25_.requirement = _loc22_.effect_requirement_2;
                  _loc25_.amount = _loc22_.effect_amount_2;
                  _loc25_.hit = _loc22_.effect_hit_2;
                  _loc25_.resisted = _loc22_.effect_resisted_2;
                  _loc27_.push(_loc25_);
               }
               if(Boolean(_loc22_.effect_type_3) && _loc22_.effect_type_3 != "")
               {
                  _loc26_.type = _loc22_.effect_type_3;
                  _loc26_.duration = _loc22_.duration_3;
                  _loc26_.target = _loc22_.effect_target_3;
                  _loc26_.chancetohit = _loc22_.effect_chancetohit_3;
                  _loc26_.chancetoeffect = _loc22_.effect_chancetoeffect_3;
                  _loc26_.requirement = _loc22_.effect_requirement_3;
                  _loc26_.amount = _loc22_.effect_amount_3;
                  _loc26_.hit = _loc22_.effect_hit_3;
                  _loc26_.resisted = _loc22_.effect_resisted_3;
                  _loc27_.push(_loc26_);
               }
               _loc20_ = "";
               _loc21_ = true;
               _loc5_ = 0;
               while(_loc5_ < _loc27_.length)
               {
                  if(_loc27_[_loc5_].target != 0 && _loc27_[_loc5_].target != 3 && _loc27_[_loc5_].target != 4)
                  {
                     _loc21_ = false;
                  }
                  _loc5_++;
               }
               _loc5_ = 0;
               while(_loc5_ < _loc27_.length)
               {
                  showSenjutsuEffect(_loc27_[_loc5_],_loc23_,_loc1_);
                  _loc5_++;
               }
               damageTarget();
               break;
            case "event_action":
               damageTarget();
         }
         checkBloodlineHpCpChange(_loc1_);
         checkSenjutsuHpCpChange(_loc1_);
         if(type == TYPE_LOCAL)
         {
            if(_loc1_.attackerExtraHp != null)
            {
               if(_loc1_.attackerExtraHp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"+" + _loc1_.attackerExtraHp + Central.main.langLib.titleTxt(TitleData.HP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateHP(_loc1_.attackerExtraHp);
                  }
               }
            }
            if(_loc1_.attackerExtraCp != null)
            {
               if(_loc1_.attackerExtraCp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"+" + _loc1_.attackerExtraCp + Central.main.langLib.titleTxt(TitleData.CP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateCP(_loc1_.attackerExtraCp);
                  }
               }
            }
            if(_loc1_.attackerExtraSp != null)
            {
               if(_loc1_.attackerExtraSp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"+" + _loc1_.attackerExtraSp + Central.main.langLib.titleTxt(TitleData.SP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateSP(_loc1_.attackerExtraSp);
                  }
               }
            }
            if(_loc1_.defenderExtraHp != null)
            {
               if(_loc1_.defenderExtraHp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"+" + _loc1_.defenderExtraHp + Central.main.langLib.titleTxt(TitleData.HP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateHP(_loc1_.defenderExtraHp);
                  }
               }
            }
            if(_loc1_.defenderExtraCp != null)
            {
               if(_loc1_.defenderExtraCp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"+" + _loc1_.defenderExtraCp + Central.main.langLib.titleTxt(TitleData.CP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateCP(_loc1_.defenderExtraCp);
                  }
               }
            }
            if(_loc1_.defenderExtraSp != null)
            {
               if(_loc1_.defenderExtraSp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"+" + _loc1_.defenderExtraSp + Central.main.langLib.titleTxt(TitleData.SP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateSP(_loc1_.defenderExtraSp);
                  }
               }
            }
         }
         else if(type == TYPE_NETWORK)
         {
            if(_loc1_.extraRestore)
            {
               if(_loc1_.extraRestore.length > 0)
               {
                  _loc45_ = 0;
                  while(_loc45_ < _loc1_.extraRestore.length)
                  {
                     _loc46_ = _loc1_.extraRestore[_loc45_];
                     _loc47_ = getCharacterById(_loc46_.charId);
                     switch(_loc46_.type)
                     {
                        case "hp":
                           if(_loc46_.amount != 0)
                           {
                              _loc47_.showOverheadNumber(Timeline.WORD,"+" + _loc46_.amount + Central.main.langLib.titleTxt(TitleData.HP));
                              _loc47_.updateHP(_loc46_.amount);
                           }
                           break;
                        case "cp":
                           if(_loc46_.amount != 0)
                           {
                              _loc47_.showOverheadNumber(Timeline.WORD,"+" + _loc46_.amount + Central.main.langLib.titleTxt(TitleData.CP));
                              _loc47_.updateCP(_loc46_.amount);
                           }
                           break;
                        case "sp":
                           if(_loc46_.amount != 0)
                           {
                              _loc47_.showOverheadNumber(Timeline.WORD,"+" + _loc46_.amount + Central.main.langLib.titleTxt(TitleData.SP));
                              _loc47_.updateSP(_loc46_.amount);
                           }
                     }
                     _loc45_++;
                  }
               }
            }
         }
         Main.updateMenu();
      }
      
      public static function showBloodlineEffect(param1:Object, param2:String, param3:Object = null, param4:* = null) : void
      {
         var _loc5_:int = 0;
         var _loc6_:* = undefined;
         var _loc7_:Array = null;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:* = "";
         var _loc11_:Array = null;
         var _loc12_:String = "";
         var _loc13_:Array = null;
         var _loc14_:int = 0;
         var _loc15_:uint = 0;
         var _loc16_:String = "";
         var _loc17_:int = 0;
         var _loc18_:Array = [];
         _loc18_ = BloodlineData.NOT_STACK_ARRAY;
         var _loc19_:Boolean = false;
         var _loc20_:Boolean = false;
         if(type == TYPE_LOCAL && param3.dodge == false || type == TYPE_NETWORK)
         {
            if(param1.hit != false)
            {
               if(param1.duration == 0)
               {
                  if(type == TYPE_LOCAL && param1.resisted == false || type == TYPE_LOCAL && param1.resisted == null || type == TYPE_NETWORK)
                  {
                     switch(param1.type)
                     {
                        case BloodlineData.EFFECT_CLEAR_BUFF:
                           _loc10_ = Central.main.langLib.get(737);
                           if(param1.target == BloodlineData.TARGET_SELF)
                           {
                              if(type == TYPE_NETWORK)
                              {
                                 if(Boolean(param3.dodge) && param3.dodge[attacker.getCharacterId()] == false)
                                 {
                                    if(checkResisted(param1.resisted,attacker) == false)
                                    {
                                       attacker.clearBuff();
                                       attacker.showOverheadNumber(Timeline.WORD,_loc10_);
                                    }
                                 }
                              }
                              else
                              {
                                 attacker.showOverheadNumber(Timeline.WORD,_loc10_);
                              }
                           }
                           else if(param1.target == BloodlineData.TARGET_ENEMY)
                           {
                              if(type == TYPE_NETWORK)
                              {
                                 if(param4 == null)
                                 {
                                    if(Boolean(param3.dodge) && param3.dodge[defender.getCharacterId()] == false)
                                    {
                                       if(checkResisted(param1.resisted,defender) == false)
                                       {
                                          defender.clearBuff();
                                       }
                                       defender.showOverheadNumber(Timeline.WORD,_loc10_);
                                    }
                                 }
                                 else if(Boolean(param3.dodge) && param3.dodge[param4.getCharacterId()] == false)
                                 {
                                    if(checkResisted(param1.resisted,param4) == false)
                                    {
                                       param4.clearBuff();
                                    }
                                    param4.showOverheadNumber(Timeline.WORD,_loc10_);
                                 }
                              }
                              else
                              {
                                 defender.showOverheadNumber(Timeline.WORD,_loc10_);
                              }
                           }
                           break;
                        case BloodlineData.EFFECT_UPDATE_HP:
                        case BloodlineData.EFFECT_UPDATE_HP_CP:
                        case BloodlineData.EFFECT_DRAIN_HP:
                           if(param1.target == BloodlineData.TARGET_SELF)
                           {
                              if(haveSkill268HpEffect())
                              {
                                 if(type == TYPE_NETWORK)
                                 {
                                    if(Boolean(param3.dodge) && param3.dodge[attacker.getCharacterId()] == false)
                                    {
                                       if(checkResisted(param1.resisted,attacker) == false)
                                       {
                                          attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1363)));
                                       }
                                    }
                                 }
                                 else
                                 {
                                    attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1363)));
                                 }
                              }
                           }
                           else if(param1.target == BloodlineData.TARGET_ENEMY)
                           {
                              if(haveSkill268HpEffect())
                              {
                                 if(type == TYPE_NETWORK)
                                 {
                                    if(Boolean(param3.dodge) && param3.dodge[attacker.getCharacterId()] == false)
                                    {
                                       if(checkResisted(param1.resisted,attacker) == false)
                                       {
                                          attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1363)));
                                       }
                                    }
                                 }
                                 else
                                 {
                                    attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1363)));
                                 }
                              }
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_COOLDOWN:
                           if(type == TYPE_NETWORK)
                           {
                              addSkillCoolDown(param1,param3);
                           }
                           else
                           {
                              if(param1.amount < 0)
                              {
                                 _loc10_ = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + " ";
                              }
                              else
                              {
                                 _loc10_ = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + " + ";
                              }
                              if(param1.target == BloodlineData.TARGET_SELF)
                              {
                                 _loc14_ = int(param1.amount);
                                 _loc11_ = attacker.getData(DBCharacterData.SKILLS);
                                 _loc15_ = uint(param3.AttackerRandomSkillSlot);
                                 if(_loc15_ != 999)
                                 {
                                    if(type == TYPE_NETWORK)
                                    {
                                       _loc16_ = _loc11_[_loc15_];
                                       _loc17_ = int(attacker.getBattleSkillCooldown(_loc16_));
                                       _loc17_ = _loc17_ + _loc14_;
                                       if(_loc17_ <= 0)
                                       {
                                          _loc17_ = 0;
                                       }
                                       if(checkResisted(param1.resisted,attacker) == false)
                                       {
                                          attacker.battleSkillCooldown[_loc16_] = _loc17_;
                                          attacker.showOverheadNumber(Timeline.WORD,_loc10_ + " : " + String(_loc14_));
                                       }
                                    }
                                    else
                                    {
                                       attacker.showOverheadNumber(Timeline.WORD,_loc10_ + " : " + String(_loc14_));
                                    }
                                 }
                              }
                              else if(param1.target == BloodlineData.TARGET_ENEMY)
                              {
                                 _loc14_ = int(param1.amount);
                                 if(param4 == null)
                                 {
                                    _loc7_ = defender.getData(DBCharacterData.SKILLS);
                                 }
                                 else
                                 {
                                    _loc7_ = param4.getData(DBCharacterData.SKILLS);
                                 }
                                 _loc15_ = uint(param3.DefenderRandomSkillSlot);
                                 if(_loc15_ != 999)
                                 {
                                    if(type == TYPE_NETWORK)
                                    {
                                       _loc16_ = _loc7_[_loc15_];
                                       _loc17_ = int(defender.getBattleSkillCooldown(_loc16_));
                                       _loc17_ = _loc17_ + _loc14_;
                                       if(_loc17_ <= 0)
                                       {
                                          _loc17_ = 0;
                                       }
                                       if(param4 == null)
                                       {
                                          if(Boolean(param3.dodge) && param3.dodge[defender.getCharacterId()] == false)
                                          {
                                             if(checkResisted(param1.resisted,defender) == false)
                                             {
                                                defender.battleSkillCooldown[_loc16_] = _loc17_;
                                                defender.showOverheadNumber(Timeline.WORD,_loc10_ + " : " + String(_loc14_));
                                             }
                                          }
                                       }
                                       else if(Boolean(param3.dodge) && param3.dodge[param4.getCharacterId()] == false)
                                       {
                                          if(checkResisted(param1.resisted,param4) == false)
                                          {
                                             param4.battleSkillCooldown[_loc16_] = _loc17_;
                                             param4.showOverheadNumber(Timeline.WORD,_loc10_ + " : " + String(_loc14_));
                                          }
                                       }
                                    }
                                    else
                                    {
                                       defender.showOverheadNumber(Timeline.WORD,_loc10_ + " : " + String(_loc14_));
                                    }
                                 }
                              }
                           }
                           _loc10_ = "";
                     }
                  }
               }
               else
               {
                  switch(param1.type)
                  {
                     case BloodlineData.EFFECT_ACCURATE:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(735);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(287);
                        }
                        break;
                     case BloodlineData.EFFECT_CAPTURE:
                        _loc10_ = Central.main.langLib.get(736);
                        break;
                     case BloodlineData.EFFECT_CLEAR_BUFF:
                        _loc10_ = Central.main.langLib.get(737);
                        break;
                     case BloodlineData.EFFECT_CONVERT_DMG_CP:
                        _loc10_ = Central.main.langLib.get(738);
                        break;
                     case BloodlineData.EFFECT_CONVERT_DMG_HP:
                        _loc10_ = Central.main.langLib.get(739);
                        break;
                     case BloodlineData.EFFECT_CRITICAL:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(740);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(670);
                        }
                        break;
                     case BloodlineData.EFFECT_DODGE:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(741);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(799);
                        }
                        break;
                     case BloodlineData.EFFECT_MAX_CP:
                        _loc10_ = "";
                        break;
                     case BloodlineData.EFFECT_MAX_CP_RECOVER:
                        _loc10_ = Central.main.langLib.get(742);
                        break;
                     case BloodlineData.EFFECT_MAX_HP:
                        _loc10_ = "";
                        break;
                     case BloodlineData.EFFECT_MERIDIAN_BLOCK:
                        _loc10_ = Central.main.langLib.get(743);
                        break;
                     case BloodlineData.EFFECT_MODIFY_COOLDOWN:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(744);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(800);
                        }
                        break;
                     case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(745);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(801);
                        }
                        break;
                     case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                        _loc12_ = param1.requirement;
                        _loc12_ = String(_loc12_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                        _loc12_ = String(_loc12_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                        _loc12_ = String(_loc12_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                        _loc12_ = String(_loc12_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                        _loc12_ = String(_loc12_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                        _loc12_ = String(_loc12_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                        _loc12_ = String(_loc12_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                        _loc13_ = null;
                        _loc13_ = _loc12_.split(",");
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(746);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(801);
                        }
                        break;
                     case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(747);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(688);
                        }
                        break;
                     case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(748);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(802);
                        }
                        break;
                     case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                        _loc12_ = param1.requirement;
                        _loc12_ = String(_loc12_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                        _loc12_ = String(_loc12_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                        _loc12_ = String(_loc12_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                        _loc12_ = String(_loc12_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                        _loc12_ = String(_loc12_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                        _loc12_ = String(_loc12_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                        _loc12_ = String(_loc12_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                        _loc13_ = null;
                        _loc13_ = _loc12_.split(",");
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(748);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(803);
                        }
                        break;
                     case BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER:
                        _loc10_ = Central.main.langLib.get(749);
                        break;
                     case BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER:
                        _loc10_ = Central.main.langLib.get(750);
                        break;
                     case BloodlineData.EFFECT_REFLECT_DAMAGE:
                        break;
                     case BloodlineData.EFFECT_STUN:
                        _loc10_ = Central.main.langLib.get(281);
                        break;
                     case BloodlineData.EFFECT_UPDATE_CP:
                        _loc10_ = "";
                        break;
                     case BloodlineData.EFFECT_UPDATE_HP:
                        _loc10_ = "";
                        if(param2 == "skill1019")
                        {
                           _loc10_ = Central.main.langLib.get(753);
                        }
                        if(param2 == "skill1011")
                        {
                           _loc10_ = Central.main.langLib.get(1735);
                        }
                        break;
                     case BloodlineData.EFFECT_RESTRICT_CHARGE:
                        _loc10_ = Central.main.langLib.get(754);
                        break;
                     case BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(755);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(804);
                        }
                        break;
                     case BloodlineData.EFFECT_RESIST_DEBUFF:
                        _loc10_ = Central.main.langLib.get(756);
                        break;
                     case BloodlineData.EFFECT_DRAIN_HP:
                        _loc10_ = Central.main.langLib.get(757);
                        break;
                     case BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(758);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(806);
                        }
                        break;
                     case BloodlineData.EFFECT_INTERNAL_INJURY:
                        _loc10_ = Central.main.langLib.get(648);
                        break;
                     case BloodlineData.EFFECT_RESURRECTION:
                        _loc10_ = Central.main.langLib.get(759);
                        break;
                     case BloodlineData.EFFECT_COPY_JUTSU:
                        _loc10_ = Central.main.langLib.get(760);
                        break;
                     case BloodlineData.EFFECT_TITAN:
                        _loc10_ = Central.main.langLib.get(761);
                        break;
                     case BloodlineData.EFFECT_EXTRA_CP_USE:
                        if(param1.amount > 0)
                        {
                           _loc10_ = Central.main.langLib.get(805);
                        }
                        else
                        {
                           _loc10_ = Central.main.langLib.get(762);
                        }
                        if(type == TYPE_NETWORK)
                        {
                           if(param4 == null)
                           {
                              if(checkResisted(param1.resisted,defender) == false)
                              {
                                 defender.setBattleDebuff(param1);
                              }
                           }
                           else if(checkResisted(param1.resisted,param4) == false)
                           {
                              param4.setBattleDebuff(param1);
                           }
                        }
                        break;
                     case BloodlineData.EFFECT_EXTREME:
                        if(param4 == null)
                        {
                           if(checkResisted(param1.resisted,defender) == false)
                           {
                              if(int(showEffectCharId) == Main.getMainChar().getCharacterId())
                              {
                                 Central.main.extream_mode = true;
                              }
                           }
                        }
                        else if(checkResisted(param1.resisted,param4) == false)
                        {
                           if(int(showEffectCharId) == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = true;
                           }
                        }
                        _loc10_ = Central.main.langLib.get(763);
                        break;
                     case BloodlineData.EFFECT_HALLUCINATIONS:
                        _loc10_ = Central.main.langLib.get(734);
                        break;
                     case BloodlineData.EFFECT_BUNDLE:
                        _loc10_ = Central.main.langLib.get(325);
                        break;
                     case BloodlineData.EFFECT_PET_FREEZE:
                        _loc10_ = Central.main.langLib.get(820);
                        break;
                     case BloodlineData.EFFECT_REDUCE_CP:
                        _loc10_ = Central.main.langLib.get(1657);
                  }
                  if(_loc18_.indexOf(param1.type) < 0)
                  {
                     if(param1.type == BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER || param1.type == BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER)
                     {
                        param1.type = param1.type + "." + param2 + param1.requirement;
                     }
                     else
                     {
                        param1.type = param1.type + "." + param2;
                     }
                  }
                  switch(int(param1.target))
                  {
                     case BloodlineData.TARGET_SELF:
                        if(_loc13_)
                        {
                           _loc5_ = 0;
                           while(_loc5_ < _loc13_.length)
                           {
                              if(checkResisted(param1.resisted,attacker) == false)
                              {
                                 attacker.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                              }
                              else
                              {
                                 attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                              }
                              _loc5_++;
                           }
                        }
                        else if(checkResisted(param1.resisted,attacker) == false)
                        {
                           attacker.showOverheadNumber(Timeline.WORD,_loc10_);
                        }
                        else
                        {
                           attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        break;
                     case BloodlineData.TARGET_ENEMY:
                        if(type == TYPE_LOCAL)
                        {
                           if(!param1.resisted)
                           {
                              _loc19_ = false;
                           }
                           else
                           {
                              _loc19_ = true;
                           }
                        }
                        else if(type == TYPE_NETWORK)
                        {
                           _loc20_ = false;
                           if(param4 == null)
                           {
                              _loc19_ = checkResisted(param1.resisted,defender);
                              if(Boolean(param3.dodge) && param3.dodge[defender.getCharacterId()] == true)
                              {
                                 _loc20_ = true;
                              }
                           }
                           else
                           {
                              _loc19_ = checkResisted(param1.resisted,param4);
                              if(Boolean(param3.dodge) && param3.dodge[param4.getCharacterId()] == true)
                              {
                                 _loc20_ = true;
                              }
                           }
                        }
                        if(_loc19_ == false && _loc20_ == false)
                        {
                           if(_loc13_)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < _loc13_.length)
                              {
                                 if(param4 == null)
                                 {
                                    defender.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 }
                                 else
                                 {
                                    param4.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 }
                                 _loc5_++;
                              }
                           }
                           else if(param4 == null)
                           {
                              defender.showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                           else
                           {
                              param4.showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                        }
                        else if(param4 == null)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        else
                        {
                           param4.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        break;
                     case BloodlineData.TARGET_ARRACKER_DEBUFF:
                        if(type == TYPE_LOCAL)
                        {
                           if(!param1.resisted)
                           {
                              _loc19_ = false;
                           }
                           else
                           {
                              _loc19_ = true;
                           }
                        }
                        else if(type == TYPE_NETWORK)
                        {
                           _loc20_ = false;
                           if(param4 == null)
                           {
                              _loc19_ = checkResisted(param1.resisted,defender);
                              if(Boolean(param3.dodge) && param3.dodge[defender.getCharacterId()] == true)
                              {
                                 _loc20_ = true;
                              }
                           }
                           else
                           {
                              _loc19_ = checkResisted(param1.resisted,param4);
                              if(Boolean(param3.dodge) && param3.dodge[param4.getCharacterId()] == true)
                              {
                                 _loc20_ = true;
                              }
                           }
                        }
                        if(_loc19_ == false && _loc20_ == false)
                        {
                           if(_loc13_)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < _loc13_.length)
                              {
                                 attacker.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 _loc5_++;
                              }
                           }
                           else
                           {
                              attacker.showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                        }
                        else
                        {
                           attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        break;
                     case BloodlineData.TARGET_MAIN_CHARACTER_BUFF:
                        if(param1.type != BloodlineData.EFFECT_MAX_HP && param1.type != BloodlineData.EFFECT_MAX_CP && param1.type != BloodlineData.EFFECT_SPEED)
                        {
                           if(_loc13_)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < _loc13_.length)
                              {
                                 Central.main.getMainChar().showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 _loc5_++;
                              }
                           }
                           else
                           {
                              Central.main.getMainChar().showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                        }
                        break;
                     case BloodlineData.TARGET_SELF_AND_ENEMY_DEBUFF:
                        if(type == TYPE_LOCAL)
                        {
                           if(!param1.resisted)
                           {
                              _loc19_ = false;
                           }
                           else
                           {
                              _loc19_ = true;
                           }
                        }
                        else if(type == TYPE_NETWORK)
                        {
                           _loc20_ = false;
                           if(param4 == null)
                           {
                              _loc19_ = checkResisted(param1.resisted,defender);
                              if(Boolean(param3.dodge) && param3.dodge[defender.getCharacterId()] == true)
                              {
                                 _loc20_ = true;
                              }
                           }
                           else
                           {
                              _loc19_ = checkResisted(param1.resisted,param4);
                              if(Boolean(param3.dodge) && param3.dodge[param4.getCharacterId()] == true)
                              {
                                 _loc20_ = true;
                              }
                           }
                        }
                        if(_loc19_ == false && _loc20_ == false)
                        {
                           if(_loc13_)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < _loc13_.length)
                              {
                                 if(param4 == null)
                                 {
                                    defender.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 }
                                 else
                                 {
                                    param4.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 }
                                 _loc5_++;
                              }
                           }
                           else if(param4 == null)
                           {
                              defender.showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                           else
                           {
                              param4.showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                        }
                        else if(param4 == null)
                        {
                           defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        else
                        {
                           param4.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        if(type == TYPE_LOCAL)
                        {
                           if(!param1.resisted)
                           {
                              _loc19_ = false;
                           }
                           else
                           {
                              _loc19_ = true;
                           }
                        }
                        else if(type == TYPE_NETWORK)
                        {
                           _loc19_ = checkResisted(param1.resisted,attacker);
                        }
                        if(_loc19_ == false)
                        {
                           if(_loc13_)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < _loc13_.length)
                              {
                                 attacker.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 _loc5_++;
                              }
                           }
                           else
                           {
                              attacker.showOverheadNumber(Timeline.WORD,_loc10_);
                           }
                        }
                        else
                        {
                           attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                        }
                        break;
                     case BloodlineData.TARGET_ENEMY_ALL:
                        _loc8_ = [defender];
                        _loc9_ = 0;
                        if(attacker.side == BattleData.SIDE_FRIENDLY)
                        {
                           _loc8_ = enemyArr;
                        }
                        else
                        {
                           _loc8_ = [];
                           _loc8_.push(Main.getMainChar());
                           if(partyArr)
                           {
                              _loc8_ = _loc8_.concat(partyArr);
                           }
                        }
                        _loc9_ = 0;
                        while(true)
                        {
                           if(_loc9_ < _loc8_.length)
                           {
                              if(type == TYPE_LOCAL)
                              {
                                 if(!param1.resisted)
                                 {
                                    _loc19_ = false;
                                 }
                                 else
                                 {
                                    _loc19_ = true;
                                 }
                              }
                              else if(type == TYPE_NETWORK)
                              {
                                 _loc20_ = false;
                                 if(param4 == null)
                                 {
                                    _loc19_ = checkResisted(param1.resisted,_loc8_[_loc9_]);
                                    if(Boolean(param3.dodge) && param3.dodge[_loc8_[_loc9_].getCharacterId()] == true)
                                    {
                                       _loc20_ = true;
                                    }
                                 }
                                 else
                                 {
                                    _loc19_ = checkResisted(param1.resisted,param4);
                                    if(Boolean(param3.dodge) && param3.dodge[param4.getCharacterId()] == true)
                                    {
                                       _loc20_ = true;
                                    }
                                 }
                              }
                              if(_loc19_ == false && _loc20_ == false)
                              {
                                 if(_loc13_)
                                 {
                                    _loc5_ = 0;
                                    while(_loc5_ < _loc13_.length)
                                    {
                                       if(param4 == null)
                                       {
                                          if(type == TYPE_LOCAL || Boolean(type == TYPE_NETWORK && param3.dodge) && Boolean(param3.dodge[_loc8_[_loc9_].getData(DBCharacterData.ID)] == false))
                                          {
                                             _loc8_[_loc9_].showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                          }
                                       }
                                       else
                                       {
                                          param4.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                       }
                                       _loc5_++;
                                    }
                                 }
                                 else if(param4 == null)
                                 {
                                    if(type == TYPE_LOCAL || Boolean(type == TYPE_NETWORK && param3.dodge) && Boolean(param3.dodge[_loc8_[_loc9_].getData(DBCharacterData.ID)] == false))
                                    {
                                       _loc8_[_loc9_].showOverheadNumber(Timeline.WORD,_loc10_);
                                    }
                                 }
                                 else
                                 {
                                    param4.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                                 }
                              }
                              else if(param4 == null)
                              {
                                 if(type == TYPE_LOCAL || Boolean(type == TYPE_NETWORK && param3.dodge) && Boolean(param3.dodge[_loc8_[_loc9_].getData(DBCharacterData.ID)] == false))
                                 {
                                    _loc8_[_loc9_].showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
                                 }
                              }
                              else
                              {
                                 param4.showOverheadNumber(Timeline.WORD,_loc13_[_loc5_] + " " + _loc10_);
                              }
                              _loc9_++;
                              continue;
                           }
                        }
                  }
                  if(String(param1.type).split(".")[0] == BloodlineData.EFFECT_MAX_CP_RECOVER)
                  {
                     if(type == TYPE_NETWORK)
                     {
                        if(param4 == null)
                        {
                           defender.setBattleBuff(param1);
                           defender.updateCP(0);
                        }
                        else
                        {
                           param4.setBattleBuff(param1);
                           param4.updateCP(0);
                        }
                        Main.updateMenu();
                     }
                  }
               }
            }
         }
         attacker.updateBattleFrame();
         if(param4 == null)
         {
            defender.updateBattleFrame();
         }
         else
         {
            param4.updateBattleFrame();
         }
         Main.updateMenu();
      }
      
      public static function haveSkill268HpEffect() : Boolean
      {
         var _loc1_:String = null;
         var _loc2_:Object = attacker.getBattleBuff();
         for(_loc1_ in _loc2_)
         {
            if(!_loc2_[_loc1_])
            {
               continue;
            }
            if(_loc2_[_loc1_].duration <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.SKILL_268:
               case BattleData.SKILL_268_2:
                  return true;
            }
         }
         return false;
      }
      
      public static function showSenjutsuEffect(param1:Object, param2:String, param3:Object = null, param4:* = null) : void
      {
         var _loc18_:* = undefined;
         var _loc5_:int = 0;
         var _loc6_:* = undefined;
         var _loc7_:String = "";
         var _loc8_:Array = null;
         var _loc9_:String = "";
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:uint = 0;
         var _loc13_:String = "";
         var _loc14_:int = 0;
         var _loc15_:Array = [];
         _loc15_ = BloodlineData.NOT_STACK_ARRAY;
         var _loc16_:Boolean = false;
         var _loc17_:Boolean = false;
         if(type == TYPE_LOCAL && param3.dodge == false || type == TYPE_NETWORK)
         {
            if(param1.hit != false)
            {
               if(param1.duration == 0)
               {
                  if(type == TYPE_LOCAL && param1.resisted == false || type == TYPE_LOCAL && param1.resisted == null || type == TYPE_NETWORK)
                  {
                     _loc18_ = param1.type;
                     var _loc19_:int = 0;
                     switch(0)
                     {
                     }
                  }
               }
               else
               {
                  switch(param1.type)
                  {
                     case SenjutsuData.EFFECT_SENNIN_MODE:
                  }
               }
            }
         }
         attacker.updateBattleFrame();
         if(param4 == null)
         {
            defender.updateBattleFrame();
         }
         else
         {
            param4.updateBattleFrame();
         }
         Main.updateMenu();
      }
      
      public static function addSkillCoolDown(param1:Object, param2:Object) : void
      {
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:* = null;
         var _loc8_:int = 0;
         var _loc9_:uint = 0;
         var _loc10_:String = null;
         var _loc11_:int = 0;
         if(param2.coolDownUpdate)
         {
            _loc3_ = param2.coolDownUpdate;
            _loc8_ = 0;
            _loc9_ = 0;
            _loc10_ = "";
            _loc11_ = 0;
            _loc6_ = 0;
            while(_loc6_ < _loc3_.length)
            {
               if(_loc3_[_loc6_].amount < 0)
               {
                  _loc7_ = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + " ";
               }
               else
               {
                  _loc7_ = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + " + ";
               }
               _loc8_ = int(_loc3_[_loc6_].amount);
               _loc10_ = _loc3_[_loc6_].skillId;
               _loc4_ = getCharacterById(_loc3_[_loc6_].charId);
               _loc5_ = "skill" + _loc10_;
               _loc11_ = int(_loc4_.getBattleSkillCooldown(_loc5_));
               _loc11_ = _loc11_ + _loc8_;
               if(_loc11_ <= 0)
               {
                  _loc11_ = 0;
               }
               if(Boolean(param2.dodge) && param2.dodge[_loc4_.getCharacterId()] == false)
               {
                  if(checkResisted(param1.resisted,_loc4_) == false)
                  {
                     _loc4_.battleSkillCooldown[_loc5_] = _loc11_;
                     _loc4_.showOverheadNumber(Timeline.WORD,_loc7_ + " : " + String(_loc8_ - 1));
                  }
               }
               _loc6_++;
            }
         }
      }
      
      public static function checkReflectGenjutsu(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(checkResisted(param1.resisted,attacker) == true)
         {
            attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
         }
         if(checkResisted(param1.resisted,attacker) == false)
         {
            if(param1.attackerDamageCp != null)
            {
               if(param1.attackerDamageCp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"-" + param1.attackerDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateCP(0 - param1.attackerDamageCp);
                  }
               }
            }
            if(param1.attackerRestoreCp != null)
            {
               if(param1.attackerRestoreCp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"+" + param1.attackerRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateCP(param1.attackerRestoreCp);
                  }
               }
            }
            if(param1.attackerDamageHp != null)
            {
               if(param1.attackerDamageHp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"-" + param1.attackerDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateHP(0 - param1.attackerDamageHp);
                  }
               }
            }
            if(param1.attackerRestoreHp != null)
            {
               if(param1.attackerRestoreHp > 0)
               {
                  attacker.showOverheadNumber(Timeline.WORD,"+" + param1.attackerRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateHP(0 - param1.attackerRestoreHp);
                  }
               }
            }
            if(param1.defenderDamageCp != null)
            {
               if(param1.defenderDamageCp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"-" + param1.defenderDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateCP(0 - param1.defenderDamageCp);
                  }
               }
            }
            if(param1.defenderRestoreCp != null)
            {
               if(param1.defenderRestoreCp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"+" + param1.defenderRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateCP(param1.defenderRestoreCp);
                  }
               }
            }
            if(param1.defenderDamageHp != null)
            {
               if(param1.defenderDamageHp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"-" + param1.defenderDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateHP(0 - param1.defenderDamageHp);
                  }
               }
            }
            if(param1.defenderRestoreHp != null)
            {
               if(param1.defenderRestoreHp > 0)
               {
                  defender.showOverheadNumber(Timeline.WORD,"+" + param1.defenderRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
                  if(type == TYPE_NETWORK)
                  {
                     defender.updateHP(0 - param1.defenderRestoreHp);
                  }
               }
            }
            switch(param1.type)
            {
               case BattleData.EFFECT_PROFUSION_OF_GHOSTS:
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(744));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.addAllSkillCooldown(2);
                  }
                  break;
               case BattleData.EFFECT_CALM_TARGET:
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(737));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.clearBuff();
                     if(attacker.getCharacterId() == Main.getMainChar().getCharacterId())
                     {
                        Central.main.extream_mode = false;
                     }
                  }
                  break;
               case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                  attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(676)));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.setBattleDebuff(param1);
                  }
                  break;
               case BattleData.SKILL_336:
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc2_));
                  defender.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + String(_loc2_));
                  break;
               case BattleData.SKILL_345:
                  break;
               case BattleData.EFFECT_CLEARBUFF_DODGEREDUCTION:
               case BattleData.EFFECT_INTERNAL_INJURY_DARKNESS:
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(799));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.setBattleDebuff(param1);
                     attacker.clearBuff();
                     if(attacker.getCharacterId() == Main.getMainChar().getCharacterId())
                     {
                        Central.main.extream_mode = false;
                     }
                  }
                  break;
               case BattleData.EFFECT_CLEARBUFF_DAMAGEREDUCTION:
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(737));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.setBattleDebuff(param1);
                     attacker.clearBuff();
                     if(attacker.getCharacterId() == Main.getMainChar().getCharacterId())
                     {
                        Central.main.extream_mode = false;
                     }
                  }
                  break;
               case BattleData.EFFECT_CHAOS:
                  if(type == TYPE_NETWORK)
                  {
                     attacker.setBattleDebuff(param1);
                  }
            }
         }
      }
      
      public static function checkResisted(param1:*, param2:*) : Boolean
      {
         var _loc3_:int = int(param2.getData(DBCharacterData.ID));
         Out.debug("checkResisted :: ","type >> " + type);
         if(type == TYPE_LOCAL)
         {
            if(Boolean(param1) && param1 == true)
            {
               return true;
            }
            if(param1 == false || param1 == null)
            {
               Out.debug("checkResisted :: ","resisted >> " + param1);
               return false;
            }
         }
         else if(type == TYPE_NETWORK)
         {
            if(Boolean(param1) && Boolean(Boolean(param1[_loc3_])) && param1[_loc3_] == true)
            {
               return true;
            }
            if(!param1 || !param1[_loc3_] || param1[_loc3_] == false)
            {
               Out.debug("checkResisted !???:: ","resisted >> " + param1);
               return false;
            }
         }
         Out.debug("checkResisted Last:: ","resisted >> " + param1);
         return false;
      }
      
      public static function checkBloodlineHpCpChange(param1:Object) : void
      {
         if(param1.bl_attackerRestoreHp != null)
         {
            if(param1.bl_attackerRestoreHp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + param1.bl_attackerRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateHP(param1.bl_attackerRestoreHp);
               }
            }
         }
         if(param1.bl_attackerRestoreCp != null)
         {
            if(param1.bl_attackerRestoreCp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + param1.bl_attackerRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(param1.bl_attackerRestoreCp);
               }
            }
         }
         if(param1.bl_attackerDamageHp != null)
         {
            if(param1.bl_attackerDamageHp < 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,param1.bl_attackerDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateHP(param1.bl_attackerDamageHp);
               }
            }
         }
         if(param1.bl_attackerDamageCp != null)
         {
            if(param1.bl_attackerDamageCp < 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,param1.bl_attackerDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(param1.bl_attackerDamageCp);
               }
            }
         }
         if(param1.bl_defenderRestoreHp != null)
         {
            if(param1.bl_defenderRestoreHp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"+" + param1.bl_defenderRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateHP(param1.bl_defenderRestoreHp);
               }
            }
         }
         if(param1.bl_defenderRestoreCp != null)
         {
            if(param1.bl_defenderRestoreCp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"+" + param1.bl_defenderRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateCP(param1.bl_defenderRestoreCp);
               }
            }
         }
         if(param1.bl_defenderDamageHp != null)
         {
            if(param1.bl_defenderDamageHp < 0)
            {
               defender.showOverheadNumber(Timeline.WORD,param1.bl_defenderDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateHP(param1.bl_defenderDamageHp);
               }
            }
         }
         if(param1.bl_defenderDamageCp != null)
         {
            if(param1.bl_defenderDamageCp < 0)
            {
               defender.showOverheadNumber(Timeline.WORD,param1.bl_defenderDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateCP(param1.bl_defenderDamageCp);
               }
            }
         }
      }
      
      public static function checkSenjutsuHpCpChange(param1:Object) : void
      {
         if(param1.sen_attackerRestoreHp != null)
         {
            if(param1.sen_attackerRestoreHp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + param1.sen_attackerRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateHP(param1.sen_attackerRestoreHp);
               }
            }
         }
         if(param1.sen_attackerRestoreCp != null)
         {
            if(param1.sen_attackerRestoreCp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + param1.sen_attackerRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(param1.sen_attackerRestoreCp);
               }
            }
         }
         if(param1.sen_attackerDamageHp != null)
         {
            if(param1.sen_attackerDamageHp < 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,param1.sen_attackerDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateHP(param1.sen_attackerDamageHp);
               }
            }
         }
         if(param1.sen_attackerDamageCp != null)
         {
            if(param1.sen_attackerDamageCp < 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,param1.sen_attackerDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateCP(param1.sen_attackerDamageCp);
               }
            }
         }
         if(param1.sen_attackerDamageSp != null)
         {
            if(param1.sen_attackerDamageSp < 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,param1.sen_attackerDamageSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateSP(param1.sen_attackerDamageSp);
               }
            }
         }
         if(param1.sen_attackerRestoreSp != null)
         {
            if(param1.sen_attackerRestoreSp > 0)
            {
               attacker.showOverheadNumber(Timeline.WORD,"+" + param1.sen_attackerRestoreSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  attacker.updateSP(param1.sen_attackerRestoreSp);
               }
            }
         }
         if(param1.sen_defenderRestoreHp != null)
         {
            if(param1.sen_defenderRestoreHp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"+" + param1.sen_defenderRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateHP(param1.sen_defenderRestoreHp);
               }
            }
         }
         if(param1.sen_defenderRestoreCp != null)
         {
            if(param1.sen_defenderRestoreCp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"+" + param1.sen_defenderRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateCP(param1.sen_defenderRestoreCp);
               }
            }
         }
         if(param1.sen_defenderDamageHp != null)
         {
            if(param1.sen_defenderDamageHp < 0)
            {
               defender.showOverheadNumber(Timeline.WORD,param1.sen_defenderDamageHp + Central.main.langLib.titleTxt(TitleData.HP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateHP(param1.sen_defenderDamageHp);
               }
            }
         }
         if(param1.sen_defenderDamageCp != null)
         {
            if(param1.sen_defenderDamageCp < 0)
            {
               defender.showOverheadNumber(Timeline.WORD,param1.sen_defenderDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateCP(param1.sen_defenderDamageCp);
               }
            }
         }
         if(param1.sen_defenderDamageSp != null)
         {
            if(param1.bl_defenderDamageSp < 0)
            {
               defender.showOverheadNumber(Timeline.WORD,param1.sen_defenderDamageSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateSP(param1.sen_defenderDamageSp);
               }
            }
         }
         if(param1.sen_defenderRestoreSp != null)
         {
            if(param1.sen_defenderRestoreSp > 0)
            {
               defender.showOverheadNumber(Timeline.WORD,"+" + param1.sen_defenderRestoreSp + Central.main.langLib.titleTxt(TitleData.SP));
               if(type == TYPE_NETWORK)
               {
                  defender.updateSP(param1.sen_defenderRestoreSp);
               }
            }
         }
      }
      
      private static function processDamage(param1:Object) : void
      {
         var _loc33_:* = undefined;
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:Array = null;
         var _loc11_:Object = null;
         var _loc12_:String = null;
         var _loc13_:String = null;
         var _loc14_:int = 0;
         var _loc15_:int = 0;
         var _loc16_:Object = null;
         var _loc17_:String = null;
         var _loc18_:Object = null;
         var _loc19_:Object = null;
         var _loc20_:Array = null;
         var _loc21_:String = null;
         var _loc22_:int = 0;
         var _loc23_:int = 0;
         var _loc24_:int = 0;
         var _loc25_:Point = null;
         if(godModeHackCheck())
         {
            Main.onError("2973","");
            return;
         }
         var _loc26_:* = getCharacterById(param1.characterId);
         var _loc27_:Object = attacker.getBattleAction();
         if(Boolean(type == TYPE_LOCAL) && Boolean(_loc27_.dodge) || Boolean(type == TYPE_NETWORK && _loc27_.dodge) && Boolean(_loc27_.dodge[_loc26_.getCharacterId()] == true))
         {
            playAction(_loc26_,"dodge");
            _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(293) + "!");
            return;
         }
         if(_loc27_.effect != null && checkResisted(_loc27_.effect.resisted,_loc26_) == false)
         {
            _loc2_ = _loc27_.effect;
            Out.debug("battle","processDamage hank :: effect.type 1 >> " + _loc2_.type);
            switch(_loc2_.type)
            {
               case BattleData.EFFECT_BURN_CP:
                  break;
               case BattleData.EFFECT_STUN:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(281));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc27_.effect);
                  }
                  break;
               case BattleData.EFFECT_BLEEDING:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(286) + "(" + String(_loc2_.amount) + "%)");
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_BLEEDING_FIX_NUM:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(286));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_BURN:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(288));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_BLIND:
               case BattleData.EFFECT_ALL_CP_BLIND:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(287));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_BUNDLE:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(325));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_DRAIN_CHAKRA:
                  _loc3_ = int(_loc2_.damageCp);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc3_));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + String(_loc3_));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.updateCP(0 - _loc3_);
                     attacker.updateCP(_loc3_);
                  }
                  break;
               case BattleData.EFFECT_DRAIN_HP:
                  _loc4_ = int(_loc2_.damageHp);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(482) + String(_loc4_));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(483) + String(_loc4_));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.updateHP(0 - _loc4_);
                     attacker.updateHP(_loc4_);
                  }
                  break;
               case BattleData.EFFECT_POISON:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(321));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_FEAR:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(304));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_INTERNAL_INJURY_FEAR_WEAKEN:
               case BattleData.EFFECT_FEAR_WEAKEN:
               case BattleData.EFFECT_PET_FEAR_WEAKEN:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_PARASITE:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(319));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_CHAKRA_SUCKER:
                  _loc3_ = int(_loc2_.damageCp);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc3_));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.updateCP(0 - _loc3_);
                  }
                  break;
               case BattleData.EFFECT_BURNING:
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(289)).replace("[valamt]",Math.round(_loc2_.amount).toString()));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_DODGE_REDUCTION:
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(799)));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_MERIDIANS_SEAL:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(527));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_CUBE_ILLUSION:
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_HAMSTRING:
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_PET_BLIND:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(287));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.SKILL_342:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1361));
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(799));
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_HEAL_OVER_TIME_NPC:
               case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(596));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleBuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM_DARKNESS:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(596));
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(799));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleBuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_DAMAGE_BONUS:
               case BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(330));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleBuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_DAMAGE_REDUCTION:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(322));
                  break;
               case BattleData.EFFECT_SERENE_MIND:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(622));
                  break;
               case BattleData.SKILL_236:
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(799)));
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1357)));
                  if(_loc2_.damageHp != null)
                  {
                     _loc26_.showOverheadNumber(Timeline.WORD,"-" + _loc2_.damageHp + Central.main.langLib.titleTxt(TitleData.HP));
                  }
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.addSkillCooldown(4,SkillData.TYPE_WIND);
                     if(_loc2_.damageHp != null)
                     {
                        _loc26_.updateHP(0 - _loc2_.damageHp);
                     }
                  }
                  break;
               case BattleData.SKILL_287:
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(670)));
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1356)));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.addSkillCooldown(4,SkillData.TYPE_LIGHTNING);
                     _loc26_.setBattleDebuff({
                        "type":BattleData.EFFECT_DECREASE_CRITICAL_CHANCE,
                        "duration":4,
                        "amount":20
                     });
                  }
                  break;
               case BattleData.SKILL_270:
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1365)));
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1364)));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.addSkillCooldown(4,SkillData.TYPE_FIRE);
                     if(_loc27_.effect.extraEffect == true)
                     {
                        _loc26_.setBattleDebuff({
                           "type":BattleData.EFFECT_DAMAGE_REDUCTION,
                           "duration":5,
                           "amount":50
                        });
                     }
                  }
                  break;
               case BattleData.EFFECT_DAMAGE_DELAY:
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1807)[1]);
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleBuff(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_PET_DEBUFF_RESIST,
                        "duration":_loc2_.duration,
                        "amount":100
                     };
                     _loc26_.setBattleBuff(_loc2_);
                  }
                  break;
               case BattleData.SKILL_359:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305));
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + _loc2_.damageCp.toString());
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                     _loc26_.updateCP(0 - _loc2_.damageCp);
                  }
                  break;
               case BattleData.SKILL_336:
                  _loc3_ = int(_loc2_.damageCp);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc3_));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + String(_loc3_));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.updateCP(0 - _loc3_);
                     attacker.updateCP(_loc3_);
                  }
                  break;
               case BattleData.EFFECT_PET_BURN:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(288));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_PET_WEAKEN:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.setBattleDebuff(_loc2_);
                  }
                  break;
               case BattleData.EFFECT_COOLDOWN_REDUCTION:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(598));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.reduceSkillCooldown(_loc2_.amount,BattleData.REDUCETYPE_SKILL);
                  }
                  break;
               case BattleData.EFFECT_DRAIN_HP_CP:
                  _loc4_ = int(_loc2_.damageHp);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(482) + String(_loc4_));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(483) + String(_loc4_));
                  _loc3_ = int(_loc2_.damageCp);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc3_));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + String(_loc3_));
                  if(type == TYPE_NETWORK)
                  {
                     attacker.updateHP(_loc4_);
                     attacker.updateCP(_loc3_);
                     _loc26_.updateHP(0 - _loc4_);
                     _loc26_.updateCP(0 - _loc3_);
                  }
                  break;
               case BattleData.EFFECT_BURN_CP_CLEAR_BUFF:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1366));
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.clearBuff();
                     if(_loc26_.getCharacterId() == Main.getMainChar().getCharacterId())
                     {
                        Central.main.extream_mode = false;
                     }
                     _loc26_.clearAllDebuff();
                  }
                  break;
               case BattleData.EFFECT_BURN_CP_CLEAR_BUFF_WEAK:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                  for each(_loc16_ in _loc27_.removedEffectList)
                  {
                     if(_loc26_.getData(DBCharacterData.ID) == _loc16_.targetId)
                     {
                        _loc17_ = _loc16_.type;
                        _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1809).replace("[valeffecttype]",EffectLangData.getEffectNameByType(_loc17_)));
                        if(type == TYPE_NETWORK)
                        {
                           _loc26_.removeBuff(_loc17_);
                           if(_loc26_.getCharacterId() == Main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                           _loc26_.removeDebuff(_loc17_);
                        }
                     }
                  }
                  break;
               case BattleData.EFFECT_CLEARBUFF:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(877));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.clearBuff();
                  }
                  break;
               case BattleData.EFFECT_HALFHP_DAMAGE_REDUCTION:
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(748));
                  break;
               case BattleData.EFFECT_HEAL_MEMBER:
                  _loc3_ = int(_loc2_.cpDisplay);
                  _loc15_ = int(_loc2_.regenCP);
                  _loc26_.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(350) + String(_loc15_));
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(349) + String(_loc3_));
                  defender.updateCP(_loc15_);
            }
         }
         switch(_loc26_.getBackItem())
         {
            case "back292":
            case "back392":
               if(_loc27_.backitem_activated)
               {
                  attacker.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(820)));
                  _loc27_.backitem_activated = false;
               }
         }
         var _loc28_:Array = ["wpn924","wpn936","wpn945"];
         Out.debug("battle","processDamage hank :: battleAction.action " + _loc27_.action);
         if(type == TYPE_NETWORK && _loc27_.action == "weapon_attack")
         {
            if(_loc28_.indexOf(attacker.getWeapon()) >= 0)
            {
               Out.debug("battle","processDamage hank :: attacker.getWeapon() >> " + attacker.getWeapon());
               _loc18_ = Central.main.WEAPON_DATA.find(attacker.getWeapon());
               _loc23_ = 0;
               for(; _loc23_ < _loc18_.effect.length; _loc23_++)
               {
                  _loc19_ = _loc18_.effect[_loc23_];
                  Out.debug("battle","processDamage hank :: tmpEffect1.type 1 >> " + _loc19_.type);
                  _loc20_ = _loc19_.type.split(".");
                  if(!(type == TYPE_NETWORK && _loc20_ != null && _loc20_.length > 0 && _loc20_[0] == BattleData.EFFECT_ATTACKER_REDUCE_COOLDOWN))
                  {
                     continue;
                  }
                  Out.debug("battle","processDamage hank :: attacker.getWeapon() 1>> ");
                  Out.debug("battle","processDamage hank :: attacker.getWeapon() typeName[1]>> " + _loc20_[1]);
                  attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(598));
                  switch(_loc20_[1])
                  {
                     case "0":
                        attacker.reduceSkillCooldown(_loc19_.amount,BattleData.REDUCETYPE_ALL);
                        break;
                     case "1":
                        if(_loc20_[2] == null)
                        {
                           Out.debug("Bsttle","Skill element undefined.");
                        }
                        else
                        {
                           _loc21_ = "";
                           switch(_loc20_[2])
                           {
                              case "0":
                                 _loc21_ = SkillData.TYPE_FIRE;
                                 break;
                              case "1":
                                 _loc21_ = SkillData.TYPE_WIND;
                                 break;
                              case "2":
                                 _loc21_ = SkillData.TYPE_LIGHTNING;
                                 break;
                              case "3":
                                 _loc21_ = SkillData.TYPE_WATER;
                                 break;
                              case "4":
                                 _loc21_ = SkillData.TYPE_EARTH;
                                 break;
                              case "5":
                                 _loc21_ = SkillData.TYPE_TAIJUTSU;
                                 break;
                              case "6":
                                 _loc21_ = SkillData.TYPE_GENJUTSU;
                           }
                           attacker.reduceSkillCooldown(_loc19_.amount,BattleData.REDUCETYPE_SKILL,_loc21_);
                        }
                        break;
                     case "2":
                        attacker.reduceSkillCooldown(_loc19_.amount,BattleData.REDUCETYPE_TALENT);
                  }
               }
            }
         }
         if(param1.defenderRestoreHp > 0)
         {
            _loc26_.showOverheadNumber(Timeline.HEAL,"+" + param1.defenderRestoreHp + Central.main.langLib.titleTxt(TitleData.HP));
            if(type == TYPE_NETWORK)
            {
               _loc26_.updateHP(param1.defenderRestoreHp);
            }
         }
         if(param1.defenderRestoreCp > 0)
         {
            _loc26_.showOverheadNumber(Timeline.WORD,"+" + param1.defenderRestoreCp + Central.main.langLib.titleTxt(TitleData.CP));
            if(type == TYPE_NETWORK)
            {
               _loc26_.updateCP(param1.defenderRestoreCp);
            }
         }
         if(param1.defenderDamageCp > 0)
         {
            _loc26_.showOverheadNumber(Timeline.WORD,"-" + param1.defenderDamageCp + Central.main.langLib.titleTxt(TitleData.CP));
            if(type == TYPE_NETWORK)
            {
               _loc26_.updateCP(0 - param1.defenderDamageCp);
            }
         }
         if(param1.dmg == null)
         {
            return;
         }
         var _loc29_:int = int(param1.dmg);
         var _loc30_:Object = _loc26_.getBattleBuff();
         var _loc31_:Object = _loc26_.getBattleDebuff();
         for(_loc5_ in _loc30_)
         {
            if(!_loc30_[_loc5_])
            {
               continue;
            }
            if(int(_loc30_[_loc5_].duration) <= 0)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BattleData.SKILL_285:
                  _loc26_.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1355)));
                  if(type == TYPE_NETWORK)
                  {
                     _loc26_.reduceSkillCooldown(_loc30_[_loc5_].amount,BattleData.REDUCETYPE_SKILL,SkillData.TYPE_WIND);
                  }
            }
         }
         for(_loc5_ in _loc31_)
         {
            if(_loc31_[_loc5_])
            {
               if(int(_loc31_[_loc5_].duration) > 0)
               {
                  _loc33_ = _loc5_;
                  var _loc36_:int = 0;
                  switch(0)
                  {
                  }
                  break;
               }
            }
         }
         _loc7_ = 0;
         _loc8_ = 0;
         _loc6_ = Main.SKILL_DATA[_loc27_.skillId];
         _loc9_ = [];
         _loc10_ = [];
         _loc11_ = {};
         _loc12_ = "";
         if(_loc27_.EFFECT_REACTIVE_DEBUFF_DEFENDER)
         {
            _loc9_ = _loc27_.EFFECT_REACTIVE_DEBUFF_DEFENDER;
            _loc14_ = 0;
            while(_loc14_ < _loc9_.length)
            {
               _loc11_ = {};
               _loc12_ = "";
               _loc13_ = "";
               _loc11_ = _loc9_[_loc14_].Effect;
               _loc12_ = _loc9_[_loc14_].BLSkillID;
               _loc13_ = _loc9_[_loc14_].charId;
               if(_loc13_ == _loc26_.getData(DBCharacterData.ID) || _loc13_ == attacker.getCharacterId())
               {
                  showBloodlineEffect(_loc11_,_loc12_,_loc27_,_loc26_);
               }
               _loc14_++;
            }
            _loc27_.EFFECT_REACTIVE_DEBUFF_DEFENDER = null;
         }
         if(_loc27_.EFFECT_REACTIVE_DEBUFF_ATTACKER)
         {
            _loc10_ = _loc27_.EFFECT_REACTIVE_DEBUFF_ATTACKER;
            _loc14_ = 0;
            while(_loc14_ < _loc10_.length)
            {
               _loc11_ = {};
               _loc12_ = "";
               _loc13_ = "";
               _loc11_ = _loc10_[_loc14_].Effect;
               _loc12_ = _loc10_[_loc14_].BLSkillID;
               _loc13_ = _loc10_[_loc14_].charId;
               if(_loc13_ == _loc26_.getData(DBCharacterData.ID) || _loc13_ == attacker.getCharacterId())
               {
                  showBloodlineEffect(_loc11_,_loc12_,_loc27_,_loc26_);
               }
               _loc14_++;
            }
            _loc27_.EFFECT_REACTIVE_DEBUFF_ATTACKER = null;
         }
         if(_loc27_.critical)
         {
            _loc26_.showOverheadNumber(Timeline.CRITICAL,Math.abs(_loc29_));
         }
         else
         {
            _loc26_.showOverheadNumber(Timeline.NORMAL,Math.abs(_loc29_));
         }
         playHit(_loc26_);
         if(type == TYPE_NETWORK)
         {
            _loc26_.updateHP(_loc29_);
         }
         if(int(_loc27_.hitNum) > 1 && type == TYPE_LOCAL)
         {
            _loc22_ = 99;
            if(_loc27_.action == BattleData.ACTION_SKILL)
            {
               _loc6_ = Main.SKILL_DATA[_loc27_.skillId];
               if(_loc6_.skill_hit_num > 0)
               {
                  _loc22_ = int(_loc6_.skill_hit_num);
               }
            }
            Out.debug("Battle","battleAction.hitNum >> " + _loc27_.hitNum + " :: maxHit >> " + _loc22_);
            if(int(_loc27_.hitNum) <= _loc22_)
            {
               _loc26_.updateHP(_loc29_);
            }
         }
         if(type == TYPE_LOCAL)
         {
            if(_loc27_.rebound == true)
            {
               attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(751));
               attacker.updateBattleFrame();
            }
         }
         else if(type == TYPE_NETWORK)
         {
            if(_loc27_.rebound)
            {
               if(_loc27_.rebound.length > 0)
               {
                  _loc23_ = 0;
                  while(_loc23_ < _loc27_.rebound.length)
                  {
                     _loc24_ = int(_loc27_.rebound[_loc23_].damage);
                     if(_loc26_.getData(DBCharacterData.ID) == _loc27_.rebound[_loc23_].charId)
                     {
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(751));
                        attacker.updateHP(_loc24_);
                        attacker.updateBattleFrame();
                     }
                     _loc23_++;
                  }
               }
            }
         }
         if(!Central.main.isNewChar)
         {
            if(_loc26_.hp <= 0 && attacker.getCharacterId() == Main.getMainChar().getCharacterId())
            {
               Main.achievement.updateBattleStat(Main.achievementData.ENEMY_KILLED,1);
            }
         }
         var _loc32_:Object = _loc27_.reactiveEffect;
         if(_loc32_ != null)
         {
            if(checkResisted(_loc32_.resisted,attacker) == false)
            {
               switch(_loc32_.type)
               {
                  case BattleData.EFFECT_STUN:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(331));
                     break;
                  case BattleData.EFFECT_SLEEP:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(280));
                     break;
                  case BattleData.EFFECT_BUNDLE:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(325));
                     break;
                  case BattleData.EFFECT_MERIDIANS_SEAL:
                     attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(527));
               }
               if(type == TYPE_NETWORK)
               {
                  attacker.setBattleDebuff(_loc32_);
               }
            }
            else
            {
               attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(484));
            }
            if(type == TYPE_NETWORK)
            {
               _loc26_.removeBuff(BattleData.EFFECT_REACTIVE_DEBUFF);
            }
         }
         if(_loc27_.titan == true)
         {
            _loc25_ = null;
            if(attacker.charMc.x < _loc26_.charMc.x)
            {
               _loc25_ = new Point(_loc26_.charMc.x - PositionType.RANGE_2_OFFSET * Data.BATTLE_CHAR_SCALE,_loc26_.charMc.y);
            }
            else
            {
               _loc25_ = new Point(_loc26_.charMc.x + _loc26_.getHitArea().width * Data.BATTLE_CHAR_SCALE * 3,_loc26_.charMc.y);
            }
            _loc27_.TitanattackPoint = _loc25_;
            attacker.setBattleAction(_loc27_);
         }
         _loc26_.updateBattleFrame();
      }
      
      private static function damageTarget() : void
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:Object = attacker.getBattleAction();
         var _loc5_:Array = _loc4_.dmgArr;
         var _loc6_:uint = 0;
         while(_loc6_ < _loc5_.length)
         {
            processDamage(_loc5_[_loc6_]);
            _loc6_++;
         }
         if(_loc4_.feedback)
         {
            if(_loc4_.feedback.length > 0)
            {
               _loc1_ = 0;
               while(_loc1_ < _loc4_.feedback.length)
               {
                  _loc2_ = _loc4_.feedback[_loc1_].type;
                  _loc3_ = int(_loc4_.feedback[_loc1_].damage);
                  switch(_loc2_)
                  {
                     case BattleData.EFFECT_REACTIVE_FORCE:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(533));
                        attacker.showOverheadNumber(Timeline.WORD,"-" + _loc3_ + Central.main.langLib.titleTxt(TitleData.HP));
                        break;
                     case BattleData.EFFECT_BERSERKER_MODE:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(599));
                        attacker.showOverheadNumber(Timeline.WORD,"-" + _loc3_ + Central.main.langLib.titleTxt(TitleData.HP));
                        break;
                     case BloodlineData.EFFECT_PASSIVE_STUN:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1870));
                        break;
                     case BloodlineData.EFFECT_CPDMG:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1869) + " -" + _loc3_ + "HP");
                        break;
                     case BloodlineData.EFFECT_CPDMG_STUN:
                        attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1870));
                  }
                  _loc1_++;
               }
            }
         }
         if(type == TYPE_NETWORK)
         {
            _loc4_.effect = null;
            _loc4_.feedback = null;
         }
         attacker.updateBattleFrame();
      }
      
      public static function healTarget() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         var _loc4_:Object = attacker.getBattleAction();
         if(_loc4_.healTarget)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc4_.healTarget.length)
            {
               _loc2_ = _loc4_.healTarget[_loc1_];
               if(type == TYPE_NETWORK)
               {
                  _loc3_ = getCharacterById(_loc2_.target);
                  _loc3_.updateHP(_loc2_.heal);
                  _loc3_.updateBattleFrame();
                  _loc3_.showOverheadNumber(Timeline.HEAL,_loc2_.heal);
               }
               else
               {
                  _loc2_.target.updateBattleFrame();
                  _loc2_.target.showOverheadNumber(Timeline.HEAL,_loc2_.heal);
               }
               _loc1_++;
            }
            return;
         }
         if(_loc4_.heal == null)
         {
            return;
         }
         var _loc5_:int = int(_loc4_.heal);
         if(_loc4_.target)
         {
            switch(_loc4_.target)
            {
               case "self":
                  defender = attacker;
            }
         }
         if(type == TYPE_NETWORK)
         {
            defender.updateHP(_loc5_);
         }
         defender.updateBattleFrame();
         sethealThreat(_loc5_);
         if(_loc4_.critical)
         {
            defender.showOverheadNumber(Timeline.HEAL,_loc5_);
         }
         else
         {
            defender.showOverheadNumber(Timeline.HEAL,_loc5_);
         }
      }
      
      public static function setdamageThreat(param1:int, param2:Object) : void
      {
         defender.setThreat(attacker,param1,0,param2);
      }
      
      public static function sethealThreat(param1:int) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < enemyArr.length)
         {
            enemyArr[_loc2_].setThreat(attacker,0,param1);
            _loc2_++;
         }
      }
      
      public static function setchargeThreat() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            enemyArr[_loc1_].setThreat(attacker,0,0,null,"CHARGE");
            _loc1_++;
         }
      }
      
      public static function setbuffThreat(param1:Object = null) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < enemyArr.length)
         {
            enemyArr[_loc2_].setThreat(attacker,0,0,null,"BUFF");
            _loc2_++;
         }
      }
      
      public static function setDebuffThreat(param1:Object = null) : void
      {
         defender.setThreat(attacker,0,0,null,"DEBUFF");
      }
      
      private static function playExtraAttack() : Boolean
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:Object = null;
         _loc1_ = null;
         _loc2_ = null;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = 0;
         _loc8_ = 0;
         _loc9_ = null;
         _loc10_ = null;
         _loc11_ = null;
         _loc12_ = attacker.getBattleAction();
         if(_loc12_ == null)
         {
            return false;
         }
         Out.debug("Battle",attacker.getCharacterName() + " :: defender.hp >> " + defender.hp + " :: playExtraAttack :: .titan >> " + _loc12_.titan);
         if(_loc12_.titan == true)
         {
            attacker.isPlayingAnimation = true;
            _loc1_ = {};
            _loc2_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1021"];
            _loc3_ = {};
            _loc4_ = attacker.getBloodlineListArr();
            _loc5_ = 0;
            _loc6_ = 0;
            _loc7_ = 0;
            while(_loc7_ < _loc4_.length)
            {
               if(_loc4_[_loc7_].skill_id == "1021")
               {
                  _loc5_ = int(_loc4_[_loc7_].level);
                  _loc6_ = _loc7_;
               }
               _loc7_++;
            }
            _loc8_ = 0;
            while(_loc8_ < 10)
            {
               if(_loc2_.effect[_loc8_].skill_level == _loc5_)
               {
                  _loc3_ = _loc2_.effect[_loc8_];
               }
               _loc8_++;
            }
            _loc9_ = {};
            _loc9_.id = _loc2_.skill_id;
            _loc9_.dbid = String(_loc2_.skill_id).replace("skill","");
            _loc9_.name = _loc2_.name;
            _loc9_.gold = 0;
            _loc9_.crystal = 0;
            _loc9_.damage = 0 - int(_loc12_.titanDamage);
            _loc9_.rarity = _loc2_.rarity;
            _loc9_.swfName = _loc2_.swf_name;
            _loc9_.description = _loc2_.description;
            _loc9_.cp = 0;
            _loc9_.cooldown = _loc2_.cooldown;
            _loc9_.posType = _loc2_.postype;
            _loc9_.tooltip = _loc2_.tooltip;
            _loc9_.type = _loc2_.type;
            _loc9_.effect = _loc3_;
            _loc9_.level = _loc3_.skill_level;
            _loc9_.premium = _loc2_.premium;
            _loc9_.vendor = _loc2_.vendor;
            _loc9_.train_time = 0;
            _loc9_.bloodline_id = _loc2_.bloodline_id;
            _loc9_.bloodline_type = Central.main.BLOODLINE_DATA["bloodline1"].type;
            _loc10_ = {};
            if(_loc12_.titanstun == true)
            {
               _loc10_ = _loc12_.titanEffect;
            }
            else
            {
               _loc10_ = {};
            }
            _loc1_ = {
               "action":"bloodline",
               "skillId":_loc6_,
               "posType":_loc9_.posType,
               "cp":0,
               "dmg":_loc9_.damage,
               "effect":_loc10_,
               "BLSKILLID":_loc9_.id,
               "BLTYPE":_loc9_.bloodline_type
            };
            if(_loc12_.BLSKILLID)
            {
               _loc12_.BLSKILLID = null;
            }
            _loc11_ = {};
            _loc11_.characterType = defender.type;
            _loc11_.characterId = defender.getCharacterId();
            _loc11_.dmg = _loc1_.dmg;
            _loc12_.dmgArr = [_loc11_];
            Out.debug("Battle","playExtraAttack :: .dmgObj.dmg >> " + _loc11_.dmg);
            _loc12_.titan = false;
            _loc12_.effect = _loc1_.effect;
            attacker.setBattleAction(_loc12_);
            playBloodline(attacker,_loc1_,_loc12_.TitanattackPoint);
            return true;
         }
         return false;
      }
      
      public static function playerDisconnect(param1:String) : void
      {
         var _loc2_:* = undefined;
         _loc2_ = getCharacterById(int(param1));
         _loc2_.pvpPlayerDisconnect();
      }
      
      public static function checkLoadingQuit() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         _loc1_ = undefined;
         _loc2_ = 0;
         while(_loc2_ < loadingQuitArr.length)
         {
            _loc1_ = getCharacterById(int(loadingQuitArr[_loc2_]));
            _loc1_.pvpPlayerDisconnect();
            _loc2_++;
         }
         loadingQuitArr = [];
      }
      
      private static function actionFinish_CB() : void
      {
         var checkActionFinish:Boolean = false;
         var i:* = undefined;
         var j:uint = 0;
         var EventArray:Array = null;
         var signature:String = null;
         var signatureData:String = null;
         var battleAction:Object = null;
         var dataObj:Object = null;
         var skillData:Object = null;
         var itemData:Object = null;
         var decreaseItem:Boolean = false;
         var isEventBoss:Boolean = false;
         var tmpAttacker:* = undefined;
         var tmpDefender:* = undefined;
         var serverAttackerHP:int = 0;
         var serverAttackerCP:int = 0;
         var serverAttackerSP:int = 0;
         var serverDefenderHP:int = 0;
         var serverDefenderCP:int = 0;
         var serverDefenderSP:int = 0;
         var logToServer:Boolean = false;
         var syncData:Array = null;
         var syncObj:Object = null;
         var k:int = 0;
         var target:* = undefined;
         var action:String = null;
         var attackerSkillList:Array = null;
         var attackerClassSkillList:Array = null;
         var attackerSkill:String = null;
         var attackerBLObj:Object = null;
         var attackerBloodline:String = null;
         var attackerSENObj:Object = null;
         var attackerSenjutsu:String = null;
         var defenderSkillList:Array = null;
         var defenderClassSkillList:Array = null;
         var defenderSkill:String = null;
         var defenderBLObj:Object = null;
         var defenderBloodline:String = null;
         var defenderSENObj:Object = null;
         var defenderSenjutsu:String = null;
         checkActionFinish = false;
         i = undefined;
         j = 0;
         EventArray = null;
         signature = null;
         signatureData = null;
         battleAction = null;
         dataObj = null;
         skillData = null;
         itemData = null;
         decreaseItem = false;
         isEventBoss = false;
         tmpAttacker = undefined;
         tmpDefender = undefined;
         serverAttackerHP = 0;
         serverAttackerCP = 0;
         serverAttackerSP = 0;
         serverDefenderHP = 0;
         serverDefenderCP = 0;
         serverDefenderSP = 0;
         logToServer = false;
         syncData = null;
         syncObj = null;
         k = 0;
         target = undefined;
         action = null;
         var actionItem:String = null;
         var attackerWeapon:String = null;
         var attackerBackitem:String = null;
         var attackerPetId:int = 0;
         var attackerAPStr:String = null;
         attackerSkillList = null;
         attackerClassSkillList = null;
         attackerSkill = null;
         attackerBLObj = null;
         attackerBloodline = null;
         attackerSENObj = null;
         attackerSenjutsu = null;
         var defenderWeapon:String = null;
         var defenderBackitem:String = null;
         var defenderPetId:int = 0;
         var defenderAPStr:String = null;
         defenderSkillList = null;
         defenderClassSkillList = null;
         defenderSkill = null;
         defenderBLObj = null;
         defenderBloodline = null;
         defenderSENObj = null;
         defenderSenjutsu = null;
         Out.debug("battle","actionFinish_CB");
         checkActionFinish = isAllActionFinish();
         holdTargetIsMember = null;
         EventArray = [];
         EventArray[0] = Central.main.eventBattleMethod;
         EventArray[1] = int(seal_enemy);
         if(Main.battleModeSpecial && Main.battleModeSpecial == true)
         {
            EventArray[1] = battleRoundCounter;
            if(specialHpData.finalHP)
            {
               EventArray[2] = specialHpData.finalHP;
            }
            else
            {
               EventArray[2] = 0;
            }
            EventArray[3] = specialHpData.lv;
            EventArray[4] = Central.main.battleId;
            EventArray[5] = int(seal_enemy);
         }
         signatureData = "";
         j = 0;
         while(j < EventArray.length)
         {
            signatureData += EventArray[j];
            if(j < EventArray.length - 1)
            {
               signatureData += ",";
            }
            j++;
         }
         if(!checkActionFinish)
         {
            Out.debug("battle","checkActionFinish");
            return;
         }
         battleAction = attacker.getBattleAction();
         try
         {
            if(int(battleAction.hitNum) > 1 && battleAction.action == "skill")
            {
               skillData = Main.SKILL_DATA[battleAction.skillId];
               if(int(skillData.skill_hit_num) != int(battleAction.hitNum))
               {
                  Main.amfClient.service("ReportService.pvpActionHitLog",[battleAction.action,battleAction.skillId,int(battleAction.hitNum),int(skillData.skill_hit_num)],Main.saveLogResult);
               }
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","pvpActionHitLog error");
         }
         if(playExtraAttack() == true)
         {
            Out.debug("battle","playExtraAttack");
            return;
         }
         if(type == TYPE_LOCAL && !attacker.isDead)
         {
            if(attacker.getBattleAction().action == "item")
            {
               itemData = Main.ITEM_DATA.find(attacker.getBattleAction().item);
               if(itemData.effect == BattleData.ITEM_SMOKE)
               {
                  decreaseItem = false;
                  if(Mission.curMissionID == "msn0")
                  {
                     Main.dispatchGameEvent(GameEvents.BATTLE_RUN);
                     return;
                  }
                  if(Main.challengeFriendUID != null)
                  {
                     if(Main.challengedFriends.indexOf(Main.challengeFriendUID) == -1)
                     {
                        switch(AppData.type)
                        {
                           case AppData.FB:
                              break;
                           case AppData.OK:
                              SNS.sendNotification(String(String(Central.main.langLib.get(301)).replace("[valfbuserusername]",FBUser.username)).replace("[valapplicationurl]",Data.APPLICATION_URL),[Main.challengeFriendUID]);
                              break;
                           case AppData.MP:
                              SNS.sendNotification(String(String(Central.main.langLib.get(300)).replace("[valfbuserusername]",FBUser.username)).replace("[valapplicationurl]",Data.APPLICATION_URL),[Main.challengeFriendUID]);
                        }
                        Main.challengedFriends.push(Main.challengeFriendUID);
                     }
                     i = 0;
                     while(i < enemyArr.length)
                     {
                        Main.saveChallengeRecord(enemyArr[i].getData(DBCharacterData.ID),2);
                        Panel.getInstance().setChallenged(int(enemyArr[i].getData(DBCharacterData.ID)));
                        i++;
                     }
                     Mission.updateDailyTask(DailyTaskData.TYPE_CHALLENGE,1);
                     Main.challengeFriendUID = null;
                     decreaseItem = true;
                  }
                  if(subType == BattleData.SUBTYPE_BOSS)
                  {
                     decreaseItem = true;
                     isEventBoss = false;
                     i = 0;
                     while(i < eventBossArr.length)
                     {
                        if(bossId.indexOf(eventBossArr[i]) >= 0)
                        {
                           isEventBoss = true;
                           break;
                        }
                        i++;
                     }
                     if(isEventBoss)
                     {
                        Main.showAmfLoading();
                        signature = Main.getHash(String(bossId) + "|1|" + signatureData);
                        Main.amfClient.service("ItemDAO.getBossReward",[Account.getAccountSessionKey(),signature,bossId,1,EventArray],getBossRewardResponse04);
                     }
                  }
                  if(decreaseItem)
                  {
                     decreaseItem = false;
                     Main.getMainChar().updateDB(0,0,[],"",1,Battle);
                  }
                  try
                  {
                     Central.main.tracking.trackHuntBoss(Central.main.bossId,Central.main.tracking.TRACK_HUNT_BOSS + Central.main.tracking.TRACK_FAIL);
                  }
                  catch(err:Error)
                  {
                     Out.error("Battle","actionFinish_CB :: TRACKING - trackHuntBoss(TRACK_FAIL)");
                  }
                  battleFinish();
                  Main.battleRun();
                  return;
               }
            }
         }
         dataObj = {};
         resetATBPosition();
         if(battleAction != null)
         {
            if(battleAction.copyJutsu == true)
            {
               tmpAttacker = attacker;
               tmpDefender = defender;
               attacker = null;
               defender = null;
               attacker = tmpDefender;
               defender = tmpAttacker;
               attacker.moveToFront();
               attacker.showOverheadNumber(Timeline.WORD,Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1023"].name);
               noCoolDown = true;
            }
         }
         dataObj.event = "info";
         dataObj.charId = String(Main.getMainChar().getData("character_id"));
         if(type == TYPE_LOCAL)
         {
            if(isBattleWin())
            {
               dataObj.state = "battle_win";
               Central.client.getInstance().sendData(dataObj,"BATTLE_HAV_WIN");
               return;
            }
            if(isBattleLose())
            {
               if(subType == BattleData.SUBTYPE_BOSS)
               {
                  Central.main.logHuntingMission(false,false);
                  Main.showAmfLoading();
                  signature = Main.getHash(String(bossId) + "|1|" + signatureData);
                  Main.amfClient.service("ItemDAO.getBossReward",[Account.getAccountSessionKey(),signature,bossId,1,EventArray],getBossRewardResponse03);
               }
               if(Main.challengeFriendUID != null)
               {
                  Main.getMainChar().updateDB(0,0,[],"",1,Battle);
               }
               dataObj.state = "battle_lose";
               Central.client.getInstance().sendData(dataObj);
               return;
            }
            dataObj.state = "action_finish";
            Central.client.getInstance().sendData(dataObj);
         }
         else
         {
            try
            {
               logToServer = false;
               syncData = lastBattleAction.syncData;
               j = 0;
               while(j < syncData.length)
               {
                  syncObj = syncData[j];
                  if(syncObj.type == 1)
                  {
                     if(attacker.getCharacterId() == int(syncObj.ID))
                     {
                        serverAttackerHP = int(syncObj.HP);
                     }
                     if(defender.getCharacterId() == int(syncObj.ID))
                     {
                        serverDefenderHP = int(syncObj.HP);
                     }
                     if(attacker.getCharacterId() == int(syncObj.ID))
                     {
                        serverAttackerCP = int(syncObj.CP);
                     }
                     if(defender.getCharacterId() == int(syncObj.ID))
                     {
                        serverDefenderCP = int(syncObj.CP);
                     }
                     if(attacker.getData(DBCharacterData.RANK) >= 8 && attacker.getCharacterId() == int(syncObj.ID))
                     {
                        serverAttackerSP = int(syncObj.SP);
                     }
                     if(defender.getData(DBCharacterData.RANK) >= 8 && defender.getCharacterId() == int(syncObj.ID))
                     {
                        serverDefenderSP = int(syncObj.SP);
                     }
                  }
                  j++;
               }
               try
               {
                  i = 0;
                  while(i < syncData.length)
                  {
                     syncObj = syncData[i];
                     if(syncObj.type == 1)
                     {
                        k = 0;
                        while(k < Central.main.PvpAllPlayer.length)
                        {
                           if(syncObj.ID == Central.main.PvpAllPlayer[k])
                           {
                              target = getCharacterById(int(syncObj.ID));
                              Out.debug("syncHpCpCommandAction","SyncHp B4 >> " + target.hp);
                              Out.debug("syncHpCpCommandAction","SyncCp B4 >> " + target.cp);
                              Out.debug("syncHpCpCommandAction","SyncSp B4 >> " + target.sp);
                              target.syncHp(syncObj.HP);
                              target.syncCp(syncObj.CP);
                              target.syncSp(syncObj.SP);
                              Out.debug("syncHpCpCommandAction","SyncHp After >> " + target.hp);
                              Out.debug("syncHpCpCommandAction","SyncCp After >> " + target.cp);
                              Out.debug("syncHpCpCommandAction","SyncSp After >> " + target.sp);
                              target.updateBattleFrame();
                              if(Math.abs(target.hp - syncObj.HP) > 300)
                              {
                                 logToServer = true;
                              }
                              if(Math.abs(target.cp - syncObj.CP) > 300)
                              {
                                 logToServer = true;
                              }
                              if(Central.main.senjutsuFeature)
                              {
                                 target.syncSp(syncObj.SP);
                                 Out.debug("syncHpCpCommandAction","SyncSp B4 >> " + target.sp);
                                 Out.debug("syncHpCpCommandAction","SyncSp After >> " + target.sp);
                                 if(Math.abs(target.sp - syncObj.SP) > 300)
                                 {
                                    logToServer = true;
                                 }
                              }
                           }
                           k++;
                        }
                     }
                     i++;
                  }
                  attacker.updateBattleFrame();
                  defender.updateBattleFrame();
                  Central.main.updateMenu();
               }
               catch(e:Error)
               {
                  Out.error("Battle","syncHpCp error");
               }
               if(serverAttackerHP != attacker.hp)
               {
                  logToServer = true;
               }
               if(serverAttackerCP != attacker.cp)
               {
                  logToServer = true;
               }
               if(serverDefenderHP != defender.hp)
               {
               }
               if(serverDefenderCP != defender.cp)
               {
                  logToServer = true;
               }
               if(Central.main.senjutsuFeature)
               {
                  if(serverAttackerSP != attacker.sp)
                  {
                     logToServer = true;
                  }
                  logToServer = true;
                  if(serverDefenderSP != defender.sp)
                  {
                     logToServer = true;
                  }
               }
               if(logToServer == true && type == TYPE_NETWORK)
               {
                  action = lastBattleAction.action;
                  actionItem = "";
                  switch(action)
                  {
                     case "weapon_attack":
                        actionItem = attacker.getWeapon();
                        break;
                     case "skill":
                     case "class_skill":
                        actionItem = lastBattleAction.skillId;
                        break;
                     case "bloodline":
                        actionItem = lastBattleAction.BLSKILLID;
                        break;
                     case "senjutsu":
                        actionItem = lastBattleAction.SENSKILLID;
                  }
                  attackerWeapon = "";
                  attackerBackitem = "";
                  attackerPetId = 0;
                  attackerAPStr = "";
                  attackerSkillList = [];
                  attackerClassSkillList = [];
                  attackerSkill = "";
                  attackerBLObj = {};
                  attackerBloodline = "";
                  attackerSENObj = {};
                  attackerSenjutsu = "";
                  attackerWeapon = attacker.getWeapon();
                  attackerBackitem = attacker.getBackItem();
                  switch(attacker.type)
                  {
                     case 1:
                     case 2:
                     case 3:
                     case 4:
                     case 6:
                        if(attacker.pet == null)
                        {
                           attackerPetId = int(attacker.pet.id);
                        }
                  }
                  attackerAPStr = attacker.getData(DBCharacterData.WIND) + "," + attacker.getData(DBCharacterData.FIRE) + "," + attacker.getData(DBCharacterData.LIGHTNING) + "," + attacker.getData(DBCharacterData.WATER) + "," + attacker.getData(DBCharacterData.EARTH);
                  attackerSkillList = attacker.getSkillListArr();
                  j = 0;
                  while(j < attackerSkillList.length)
                  {
                     if(attackerSkill == "")
                     {
                        attackerSkill = attackerSkillList[j];
                     }
                     else
                     {
                        attackerSkill = attackerSkill + "," + attackerSkillList[j];
                     }
                     j++;
                  }
                  switch(attacker.type)
                  {
                     case 1:
                     case 2:
                     case 3:
                     case 4:
                     case 6:
                        attackerClassSkillList = attacker.getClassSkillListArr();
                        j = 0;
                        while(j < attackerClassSkillList.length)
                        {
                           if(attackerSkill == "")
                           {
                              attackerSkill = attackerClassSkillList[j];
                           }
                           else
                           {
                              attackerSkill = attackerSkill + "," + attackerClassSkillList[j];
                           }
                           j++;
                        }
                        for each(attackerBLObj in attacker.bloodline)
                        {
                           if(attackerBloodline == "")
                           {
                              attackerBloodline = attackerBLObj.bloodline_id + "|" + attackerBLObj.skill_id + "|" + attackerBLObj.level;
                           }
                           else
                           {
                              attackerBloodline = attackerBloodline + "," + attackerBLObj.bloodline_id + "|" + attackerBLObj.skill_id + "|" + attackerBLObj.level;
                           }
                        }
                        if(Central.main.senjutsuFeature)
                        {
                           for each(attackerSENObj in attacker.senjutsu)
                           {
                              if(attackerSenjutsu == "")
                              {
                                 attackerSenjutsu = attackerSENObj.senjutsu_id + "|" + attackerSENObj.skill_id + "|" + attackerSENObj.level;
                              }
                              else
                              {
                                 attackerBloodline = attackerSenjutsu + "," + attackerSENObj.senjutsu_id + "|" + attackerSENObj.skill_id + "|" + attackerSENObj.level;
                              }
                           }
                        }
                  }
                  defenderWeapon = "";
                  defenderBackitem = "";
                  defenderPetId = 0;
                  defenderAPStr = "";
                  defenderSkillList = [];
                  defenderClassSkillList = [];
                  defenderSkill = "";
                  defenderBLObj = {};
                  defenderBloodline = "";
                  defenderSENObj = {};
                  defenderSenjutsu = "";
                  defenderWeapon = defender.getWeapon();
                  defenderBackitem = defender.getBackItem();
                  switch(defender.type)
                  {
                     case 1:
                     case 2:
                     case 3:
                     case 4:
                     case 6:
                        if(defender.pet != null)
                        {
                           defenderPetId = int(defender.pet.id);
                        }
                  }
                  defenderAPStr = defender.getData(DBCharacterData.WIND) + "," + defender.getData(DBCharacterData.FIRE) + "," + defender.getData(DBCharacterData.LIGHTNING) + "," + defender.getData(DBCharacterData.WATER) + "," + defender.getData(DBCharacterData.EARTH);
                  defenderSkillList = defender.getSkillListArr();
                  j = 0;
                  while(j < defenderSkillList.length)
                  {
                     if(defenderSkill == "")
                     {
                        defenderSkill = defenderSkillList[j];
                     }
                     else
                     {
                        defenderSkill = defenderSkill + "," + defenderSkillList[j];
                     }
                     j++;
                  }
                  switch(attacker.type)
                  {
                     case 1:
                     case 2:
                     case 3:
                     case 4:
                     case 6:
                        defenderClassSkillList = attacker.getClassSkillListArr();
                        j = 0;
                        while(j < defenderClassSkillList.length)
                        {
                           if(defenderSkill == "")
                           {
                              defenderSkill = defenderClassSkillList[j];
                           }
                           else
                           {
                              defenderSkill = defenderSkill + "," + defenderClassSkillList[j];
                           }
                           j++;
                        }
                        for each(defenderBLObj in defender.bloodline)
                        {
                           if(defenderBloodline == "")
                           {
                              defenderBloodline = defenderBLObj.bloodline_id + "|" + defenderBLObj.skill_id + "|" + defenderBLObj.level;
                           }
                           else
                           {
                              defenderBloodline = defenderBloodline + "," + defenderBLObj.bloodline_id + "|" + defenderBLObj.skill_id + "|" + defenderBLObj.level;
                           }
                        }
                        for each(defenderSENObj in defender.senjutsu)
                        {
                           if(defenderSenjutsu == "")
                           {
                              defenderSenjutsu = defenderSENObj.senjutsu_id + "|" + defenderSENObj.skill_id + "|" + defenderSENObj.level;
                           }
                           else
                           {
                              defenderSenjutsu = defenderSenjutsu + "," + defenderSENObj.senjutsu_id + "|" + defenderSENObj.skill_id + "|" + defenderSENObj.level;
                           }
                        }
                  }
                  if(pvpSyncLogSaved == false)
                  {
                  }
               }
            }
            catch(e:Error)
            {
               Out.error("Battle","pvp sync report error");
            }
            if(String(log_time_user) == String(Main.getMainChar().getData("character_id")))
            {
               if(pvpLogTimeSaved == false)
               {
                  pvpLogTimeSaved = true;
               }
            }
            if(Main.getMainChar().isDead)
            {
               dataObj.char_dead = true;
            }
            else
            {
               dataObj.char_dead = false;
            }
            dataObj.state = "action_finish";
            Central.client.getInstance().sendData(dataObj);
            if(type == TYPE_NETWORK)
            {
               attacker.resetBuff();
               defender.resetBuff();
            }
         }
      }
      
      private static function getBossRewardResponse03(param1:Object) : void
      {
         var i:uint = 0;
         var tempArr:Array = null;
         var addItem:Boolean = false;
         var response:Object = null;
         i = 0;
         tempArr = null;
         addItem = false;
         response = param1;
         Main.hideAmfLoading();
         if(Main.validateAmfResponse(response))
         {
            connectingAmf = false;
            tempArr = String(bossId).split(",");
            addItem = true;
            i = 0;
            while(i < eventBossArr.length)
            {
               if(tempArr.indexOf(eventBossArr[i]) >= 0)
               {
                  addItem = false;
                  break;
               }
               i++;
            }
            if(addItem)
            {
               try
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,bossId,"Boss_loss");
               }
               catch(err:Error)
               {
                  Out.error("Battle","TRACK_HUNT_BOSS >> " + err.message);
               }
            }
            Central.main.Sakura2013BattleMethod == "";
            Main.getMainChar().updateDB(0,0,[],"",1,Battle);
         }
      }
      
      private static function getBossRewardResponse04(param1:Object) : void
      {
         var response:Object = null;
         var i:uint = 0;
         response = param1;
         Main.hideAmfLoading();
         if(Main.validateAmfResponse(response))
         {
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,bossId,"Boss_loss");
            }
            catch(err:Error)
            {
               Out.error("Battle","TRACK_HUNT_BOSS >> " + err.message);
            }
            Central.main.Sakura2013BattleMethod == "";
         }
      }
      
      public static function isAllActionFinish() : Boolean
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         if(Main.getMainChar().isPlayingAnimation)
         {
            Out.debug("battle","isAllActionFinish ：：  getMainChar");
            return false;
         }
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            if(enemyArr[_loc1_].isPlayingAnimation)
            {
               Out.debug("battle","isAllActionFinish ：：  enemyArr");
               return false;
            }
            _loc1_++;
         }
         if(partyArr)
         {
            _loc1_ = 0;
            while(_loc1_ < partyArr.length)
            {
               if(partyArr[_loc1_].isPlayingAnimation)
               {
                  Out.debug("battle","isAllActionFinish ：：  partyArr");
                  return false;
               }
               _loc1_++;
            }
         }
         if(petArr)
         {
            _loc1_ = 0;
            while(_loc1_ < petArr.length)
            {
               if(petArr[_loc1_].isPlayingAnimation)
               {
                  Out.debug("battle","isAllActionFinish ：：  petArr");
                  return false;
               }
               _loc1_++;
            }
         }
         return true;
      }
      
      private static function isBattleWin() : Boolean
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         _loc1_ = 0;
         _loc2_ = 0;
         Out.debug("battle","isBattleWin :: hhhhhhhhhhhhhhhhhhhank");
         if(Mission.curMissionID == "msn136")
         {
            if(enemyArr)
            {
               _loc2_ = 0;
               while(_loc2_ < enemyArr.length)
               {
                  if(enemyArr[_loc2_].getData(DBCharacterData.SESSION_PLAYTIME) == -1 && enemyArr[_loc2_].hp <= 0)
                  {
                     return true;
                  }
                  if(enemyArr[_loc2_].getData(DBCharacterData.SESSION_PLAYTIME) == -2 && enemyArr[_loc2_].hp / enemyArr[_loc2_].maxHP <= 0.5)
                  {
                     return true;
                  }
                  _loc2_++;
               }
            }
         }
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            if(enemyArr[_loc1_].hp > 0)
            {
               return false;
            }
            enemyArr[_loc1_].updateHP(0);
            _loc1_++;
         }
         return true;
      }
      
      private static function isBattleLose() : Boolean
      {
         var _loc1_:uint = 0;
         var _loc2_:int = 0;
         _loc1_ = 0;
         _loc2_ = 0;
         if(Mission.curMissionID == "msn135")
         {
            if(partyArr)
            {
               _loc1_ = 0;
               while(_loc1_ < partyArr.length)
               {
                  if(partyArr[_loc1_].hp <= 0)
                  {
                     return true;
                  }
                  _loc1_++;
               }
            }
         }
         Out.debug("battle","isBattleLose :: round >> " + round);
         if(Central.main.battleRuleArr.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < Central.main.battleRuleArr.length)
            {
               switch(Central.main.battleRuleArr[_loc2_].attribute)
               {
                  case EnemyAttributeData.ROUND:
                     if(Central.main.battleRuleArr[_loc2_].type == EnemyAttributeData.OVER)
                     {
                        if(round >= Central.main.battleRuleArr[_loc2_].amount)
                        {
                           return true;
                        }
                     }
               }
               _loc2_++;
            }
         }
         if(Main.getMainChar().isDead)
         {
            return true;
         }
         return false;
      }
      
      private static function gotClanBattleResult(param1:Object) : void
      {
         if(Main.validateAmfResponse(param1))
         {
            Main.hideAmfLoading();
            connectingAmf = false;
            if(param1.quit_clan)
            {
               Central.main.showOk(Central.main.langLib.get(1792)[6],membershipRemoved);
               return;
            }
            repGain = param1.result;
            prestigeGain = param1.prestige_gain;
            Clan.getInstance().clanData.reputation = int(Clan.getInstance().clanData.reputation) + repGain;
            Clan.getInstance().battleClanData.reputation = Clan.getInstance().battleClanData.reputation;
            battleMc.gotoClanResult();
         }
      }
      
      private static function membershipRemoved() : void
      {
         battleFinish();
         Battle.subType = BattleData.SUBTYPE_NORMAL;
         Central.main.gotoMap();
      }
      
      private static function getBossRewardResponse02(param1:Object) : void
      {
         var i:uint = 0;
         var bossRewardList:Array = null;
         var bossRewardGetList:Array = null;
         var reward:Array = null;
         var reward_get:Array = null;
         var rewardId:String = null;
         var myEffect:Object = null;
         var mData:Object = null;
         var tempArr:Array = null;
         var addItem:Boolean = false;
         var tmp:Array = null;
         var extra_reward_get:Array = null;
         var reward_petData:Array = null;
         var extra_reward:Array = null;
         var response:Object = null;
         i = 0;
         bossRewardList = null;
         bossRewardGetList = null;
         reward = null;
         reward_get = null;
         rewardId = null;
         myEffect = null;
         mData = null;
         tempArr = null;
         addItem = false;
         tmp = null;
         extra_reward_get = null;
         reward_petData = null;
         extra_reward = null;
         response = param1;
         Main.hideAmfLoading();
         if(Main.validateAmfResponse(response))
         {
            connectingAmf = false;
            bossRewardList = [];
            bossRewardGetList = [];
            reward = response.reward;
            reward_get = response.reward_get;
            rewardId = "";
            i = 0;
            while(i < reward.length)
            {
               rewardId = itemPrototype(reward[i]);
               if(String(reward[i]).indexOf("petxp") >= 0)
               {
                  bossRewardPetXp = int(rewardId);
                  Main.getMainChar().showLevelUp(Main.getMainChar().updateXP(bossRewardPetXp,true,true));
               }
               else if(String(reward[i]).indexOf("xp") >= 0)
               {
                  bossRewardXp = int(rewardId);
               }
               else if(String(reward[i]).indexOf("gold") >= 0)
               {
                  bossRewardGold = int(rewardId);
                  Central.main.getMainChar().updateGold(bossRewardGold);
               }
               else if(String(reward[i]).indexOf("item_741") >= 0 || String(reward[i]).indexOf("item_742") >= 0)
               {
                  tmp = [];
                  tmp = reward[i].split("_");
                  rewardId = tmp[0] + tmp[1] + "_" + String(parseInt(tmp[2]) + 1);
                  bossRewardList.push(rewardId);
               }
               else
               {
                  bossRewardList.push(rewardId);
               }
               i++;
            }
            i = 0;
            while(i < reward_get.length)
            {
               rewardId = itemPrototype(reward_get[i]);
               if(!(String(reward_get[i]).indexOf("petxp") >= 0 || String(reward_get[i]).indexOf("xp") >= 0 || String(reward_get[i]).indexOf("gold") >= 0))
               {
                  bossRewardGetList.push(rewardId);
               }
               i++;
            }
            if(Boolean(response.extra_reward) && Boolean(response.extra_reward_get) && Boolean(response.pet))
            {
               extra_reward_get = response.extra_reward_get;
               reward_petData = response.pet;
               extra_reward = response.extra_reward;
               i = 0;
               while(i < extra_reward.length)
               {
                  tmp = extra_reward[i].split("_");
                  rewardId = tmp[0] + tmp[1];
                  bossRewardList.push(rewardId);
                  i++;
               }
               i = 0;
               while(i < extra_reward_get.length)
               {
                  tmp = extra_reward_get[i].split("_");
                  rewardId = tmp[0] + tmp[1];
                  bossRewardGetList.push(rewardId);
                  Central.main.petData = reward_petData;
                  i++;
               }
            }
            myEffect = {
               "gold_effect":1,
               "xp_effect":1
            };
            mData = {
               "gold":bossRewardGold,
               "tp":0,
               "xp":bossRewardXp,
               "name":" ",
               "type":subType
            };
            if(Number(mData.gold) == 0 && Number(mData.xp) == 0)
            {
               BattleReward();
            }
            else
            {
               Central.main.popup.missionComplete02.init(true,true,mData,myEffect,bossRewardList,bossRewardGetList,battleWin);
            }
            Main.updateMenu(false);
            tempArr = String(bossId).split(",");
            addItem = true;
            i = 0;
            while(i < eventBossArr.length)
            {
               if(tempArr.indexOf(eventBossArr[i]) >= 0)
               {
                  addItem = false;
                  break;
               }
               i++;
            }
            if(addItem)
            {
               try
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,bossId,"Boss_win");
               }
               catch(err:Error)
               {
                  Out.error("Battle","TRACK_HUNT_BOSS >> " + err.message);
               }
            }
            Main.getMainChar().updateDB(0,0,[],"",0,Battle);
         }
      }
      
      private static function itemPrototype(param1:String) : String
      {
         var _loc2_:Array = null;
         _loc2_ = null;
         _loc2_ = param1.split("_");
         if(_loc2_ == null)
         {
            Out.error("itemPrototype","parameter type not match");
            return null;
         }
         if(_loc2_.length <= 1)
         {
            return _loc2_[0];
         }
         switch(_loc2_[0])
         {
            case "petxp":
            case "xp":
            case "gold":
               return _loc2_[1];
            case "item":
               return _loc2_[0] + _loc2_[1];
            default:
               return _loc2_[0] + _loc2_[1];
         }
      }
      
      public static function addBattleReward(param1:Array) : *
      {
         rewardList = param1;
      }
      
      public static function BattleReward() : *
      {
         if(rewardList != null && rewardList.length != 0)
         {
            Central.main.mainMc.popupMc.addReward(rewardList);
            Central.main.mainMc.popupMc.showReward();
         }
         rewardList = new Array();
         battleWin();
      }
      
      public static function onClanResult() : void
      {
         Central.main.partyMembers = null;
         battleMc["lbl_battle_result_title"].text = Central.main.langLib.titleTxt(TitleData.BATTLERESULT);
         battleMc["lbl_battle_result_win"].text = Central.main.langLib.titleTxt(TitleData.WIN);
         battleMc["lbl_battle_result_lose"].text = Central.main.langLib.titleTxt(TitleData.LOSE);
         battleMc["lbl_reputation_win"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION) + ":";
         battleMc["lbl_reputation_lose"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION) + ":";
         switch(battleResult)
         {
            case 1:
               battleMc["winClanTxt"].text = Clan.getInstance().clanData.name;
               battleMc["loseClanTxt"].text = Clan.getInstance().battleClanData.name;
               battleMc["winRepTxt"].text = String(repGain);
               battleMc["SelfWinRepTxt"].text = String(prestigeGain);
               Central.main.clanPrestige += prestigeGain;
               battleMc["loseRepTxt"].text = "";
               battleMc["selfLoseRepTxt"].text = "-";
               battleMc["winTotalRepTxt"].text = String(Clan.getInstance().clanData.reputation);
               battleMc["loseTotalRepTxt"].text = String(Clan.getInstance().battleClanData.reputation);
               battleMc["okBtn"].addEventListener(MouseEvent.CLICK,battleWin);
               break;
            case 2:
               battleMc["winClanTxt"].text = Clan.getInstance().battleClanData.name;
               battleMc["loseClanTxt"].text = Clan.getInstance().clanData.name;
               battleMc["winRepTxt"].text = "0";
               battleMc["SelfWinRepTxt"].text = "-";
               Central.main.clanPrestige += prestigeGain;
               battleMc["loseRepTxt"].text = "";
               battleMc["selfLoseRepTxt"].text = String(prestigeGain);
               battleMc["winTotalRepTxt"].text = String(Clan.getInstance().battleClanData.reputation);
               battleMc["loseTotalRepTxt"].text = String(Clan.getInstance().clanData.reputation);
               battleMc["okBtn"].addEventListener(MouseEvent.CLICK,battleLose);
               break;
            default:
               return;
         }
      }
      
      public static function showBattleWin() : void
      {
         battleMc.gotoWin();
      }
      
      public static function onShowBattleWin() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:uint = 0;
         var _loc6_:String = null;
         var _loc7_:Array = null;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         _loc1_ = 0;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = null;
         _loc9_ = null;
         _loc1_ = 0;
         _loc2_ = 0;
         _loc3_ = [];
         _loc4_ = [];
         _loc7_ = [];
         battleMc["okBtn"].addEventListener(MouseEvent.CLICK,battleWin);
         Main.getMainChar().playWin();
         battleMc["itemTitle"].visible = false;
         GF.removeAllChild(battleMc["displayHolder"]);
         GF.removeAllChild(battleMc["specialHolder"]);
         if(type == TYPE_LOCAL)
         {
            if(subType != BattleData.SUBTYPE_BOSS)
            {
               _loc5_ = 0;
               while(_loc5_ < enemyArr.length)
               {
                  _loc2_ += enemyArr[_loc5_].rewardGold;
                  _loc1_ += enemyArr[_loc5_].rewardXP;
                  if(Main.challengeFriendUID != null)
                  {
                     _loc7_.push(enemyArr[_loc5_].getData(DBCharacterData.ID));
                     switch(AppData.type)
                     {
                        case AppData.FB:
                           if(enemyArr[_loc5_].getData(DBCharacterData.XP) > 0)
                           {
                              _loc6_ = "";
                           }
                           else
                           {
                              _loc6_ = "";
                           }
                           break;
                        case AppData.OK:
                           if(enemyArr[_loc5_].getData(DBCharacterData.XP) > 0)
                           {
                              _loc6_ = String(Central.main.langLib.get(278)).replace("[valfbuserusername]",FBUser.username);
                              _loc6_ = String(_loc6_).replace("[valdbcharacterdataname]",enemyArr[_loc5_].getData(DBCharacterData.NAME));
                              _loc6_ = String(_loc6_).replace("[valapplicationurl]",Data.APPLICATION_URL);
                           }
                           else
                           {
                              _loc6_ = String(Central.main.langLib.get(303)).replace("[valfbuserusername]",FBUser.username);
                              _loc6_ = String(_loc6_).replace("[valapplicationurl]",Data.APPLICATION_URL);
                           }
                           break;
                        case AppData.MP:
                           if(enemyArr[_loc5_].getData(DBCharacterData.XP) > 0)
                           {
                              _loc6_ = String(Central.main.langLib.get(297)).replace("[valfbuserusername]",FBUser.username);
                              _loc6_ = String(_loc6_).replace("[valdbcharacterdataname]",enemyArr[_loc5_].getData(DBCharacterData.NAME));
                              _loc6_ = String(_loc6_).replace("[valapplicationurl]",Data.APPLICATION_URL);
                           }
                           else
                           {
                              _loc6_ = String(Central.main.langLib.get(302)).replace("[valfbuserusername]",FBUser.username);
                              _loc6_ = String(_loc6_).replace("[valapplicationurl]",Data.APPLICATION_URL);
                           }
                     }
                     Main.saveChallengeRecord(enemyArr[_loc5_].getData(DBCharacterData.ID),0);
                     Panel.getInstance().setChallenged(int(enemyArr[_loc5_].getData(DBCharacterData.ID)));
                  }
                  _loc5_++;
               }
               battleMc["xpTxt"].text = String(_loc1_);
               battleMc["goldTxt"].text = String(_loc2_);
               isShowLevelUp = Main.getMainChar().updateXP(_loc1_);
               Main.getMainChar().saveGold(_loc2_);
               _loc8_ = "";
               if(_loc3_.length > 0 || _loc4_.length > 0)
               {
                  if(Main.getMainChar().calcInventoryUsage() >= Data.INV_SPACE_FREE && Account.getAccountType() == Account.FREE)
                  {
                     Main.showInfo(Central.main.langLib.get(348));
                     _loc3_ = [];
                     _loc4_ = [];
                  }
                  if(Main.getMainChar().calcInventoryUsage() >= Data.INV_SPACE_FREE && Account.getAccountType() == Account.PREMIUM)
                  {
                     Main.provision();
                     if(Main.getMainChar().calcInventoryUsage() >= Data.INV_SPACE_PREMIUM)
                     {
                        Main.showInfo(Central.main.langLib.get(348));
                        _loc3_ = [];
                        _loc4_ = [];
                     }
                  }
               }
               _loc9_ = new Array();
               if(_loc4_.length > 0)
               {
                  _loc8_ += _loc4_[0].name + "<br>";
                  Main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,_loc4_[0].id);
                  battleMc["itemTitle"].visible = true;
                  _loc9_.push(_loc4_[0].id);
               }
               _loc5_ = 0;
               while(_loc5_ < (_loc3_.length > 3 ? 3 : _loc3_.length))
               {
                  _loc8_ += _loc3_[_loc5_].name + "<br>";
                  Main.getMainChar().addInventory(InventoryData.TYPE_ITEM,_loc3_[_loc5_].id);
                  battleMc["itemTitle"].visible = true;
                  _loc9_.push(_loc3_[0].id);
                  _loc5_++;
               }
               battleMc["itemTxt"].htmlText = _loc8_;
            }
         }
         if(Main.challengeFriendUID != null)
         {
            SNS.publishFeed(SNSData.FEED_CHALLENGE_WON,SNS.challengeFriendName);
            if(Main.challengedFriends.indexOf(Main.challengeFriendUID) == -1)
            {
               if(_loc6_ != "")
               {
                  SNS.sendNotification(_loc6_,[Main.challengeFriendUID]);
               }
               Main.challengedFriends.push(Main.challengeFriendUID);
            }
            Mission.updateDailyTask(DailyTaskData.TYPE_CHALLENGE,1);
            Main.challengeFriendUID = null;
         }
         if(Main.getMainChar().getData(DBCharacterData.RANK) >= 8 && subType != BattleData.SUBTYPE_BOSS)
         {
            _loc1_ = 0;
         }
         Main.getMainChar().updateDB(_loc1_,_loc2_,[],null,0,Battle);
         Main.updateMenu();
         battleMc["itemTitle"].htmlText = Central.main.langLib.titleTxt(TitleData.ITEMS) + ":";
         battleMc["lbl_battle_result"].htmlText = Central.main.langLib.titleTxt(TitleData.VICTORY) + "!";
      }
      
      private static function battleWin(param1:MouseEvent = null) : void
      {
         if(isShowLevelUp)
         {
            isShowLevelUp = false;
            Main.showLevelUp(battleWin);
         }
         else
         {
            battleFinish();
            Main.battleWin();
         }
      }
      
      private static function battleLose(param1:MouseEvent = null) : void
      {
         battleFinish();
         Main.battleLose();
      }
      
      private static function showPvPBattleWin() : void
      {
         battleResult = 1;
         battleMc.gotoPvPWin();
      }
      
      private static function showPvPBattleLose() : void
      {
         battleResult = 2;
         battleMc.gotoPvPLose();
      }
      
      public static function onShowPvPBattleWin() : void
      {
         Main.getMainChar().pvpRecord[PvPData.PLAY] = Main.getMainChar().pvpRecord[PvPData.PLAY] + 1;
         Main.getMainChar().pvpRecord[PvPData.WIN] = Main.getMainChar().pvpRecord[PvPData.WIN] + 1;
         Main.achievement.updateBattleStat(Main.achievementData.LIVE_BATTLE_WIN,1);
         battleMc["lbl_rematch_title"].text = "";
         battleMc["lbl_rematch_title"].visible = false;
         battleMc["lbl_battle_result"].text = Central.main.langLib.get(183);
         if(type == TYPE_NETWORK)
         {
            if(Central.main.PvpPlayerPost == "quick")
            {
               battleMc["lbl_rematch_title"].text = "";
               battleMc["lbl_rematch_title"].visible = true;
               enableButtonsOnRematchRequest();
               battleMc.startRematchCountdown(REMATCH_TIME_LIMIT);
               if(Central.main.PvphavePlayerDisconnect)
               {
                  disableButtonsOnRematchTimerCompleted();
                  pvpWinLossPanelSomeoneLeft();
                  if(battleMc["lbl_rematch_title"])
                  {
                     battleMc["lbl_rematch_title"].text = Battle.getPvpWinLossPanelMessage();
                  }
               }
            }
            else
            {
               battleMc["defeatBarTxt"].visible = false;
               battleMc["signalMc"].visible = false;
               battleMc["okBtn"].visible = false;
               battleMc["noBtn"].visible = false;
               battleMc["backBtn"].visible = true;
               battleMc["lbl_rematch_title"].visible = true;
               battleMc["backBtn"].addEventListener(MouseEvent.CLICK,onBackBtn);
            }
         }
         else
         {
            battleMc["defeatBarTxt"].visible = false;
            battleMc["signalMc"].visible = false;
            if(disconnect)
            {
               battleMc["backBtn"].visible = true;
               battleMc["backBtn"].addEventListener(MouseEvent.CLICK,onBackBtn);
               battleMc["rematchMc"].visible = false;
               battleMc["okBtn"].visible = false;
               battleMc["noBtn"].visible = false;
            }
            else
            {
               battleMc["backBtn"].visible = false;
               battleMc["rematchMc"].visible = true;
               battleMc["okBtn"].addEventListener(MouseEvent.CLICK,onOkBtn);
               battleMc["noBtn"].addEventListener(MouseEvent.CLICK,onNoBtn);
            }
            if(rematchTimes == 0)
            {
            }
         }
      }
      
      public static function onShowPvPBattleLose() : void
      {
         Main.getMainChar().pvpRecord[PvPData.PLAY] = Main.getMainChar().pvpRecord[PvPData.PLAY] + 1;
         Main.getMainChar().pvpRecord[PvPData.LOSE] = Main.getMainChar().pvpRecord[PvPData.LOSE] + 1;
         battleMc["lbl_rematch_title"].text = "";
         battleMc["lbl_rematch_title"].visible = false;
         battleMc["lbl_battle_result"].text = Central.main.langLib.get(347);
         if(type == TYPE_NETWORK)
         {
            if(Central.main.PvpPlayerPost == "quick")
            {
               battleMc["lbl_rematch_title"].text = "";
               battleMc["lbl_rematch_title"].visible = true;
               enableButtonsOnRematchRequest();
               battleMc.startRematchCountdown(REMATCH_TIME_LIMIT);
               if(Central.main.PvphavePlayerDisconnect)
               {
                  disableButtonsOnRematchTimerCompleted();
                  pvpWinLossPanelSomeoneLeft();
                  if(battleMc["lbl_rematch_title"])
                  {
                     battleMc["lbl_rematch_title"].text = Battle.getPvpWinLossPanelMessage();
                  }
               }
            }
            else
            {
               battleMc["defeatBarTxt"].visible = false;
               battleMc["signalMc"].visible = false;
               battleMc["okBtn"].visible = false;
               battleMc["noBtn"].visible = false;
               battleMc["backBtn"].visible = true;
               battleMc["lbl_rematch_title"].visible = false;
               battleMc["backBtn"].addEventListener(MouseEvent.CLICK,onBackBtn);
               battleMc["okBtn"].addEventListener(MouseEvent.CLICK,onOkBtn);
               battleMc["noBtn"].addEventListener(MouseEvent.CLICK,onNoBtn);
            }
         }
         else
         {
            battleMc["defeatBarTxt"].visible = false;
            battleMc["signalMc"].visible = false;
            battleMc["backBtn"].visible = false;
            battleMc["okBtn"].addEventListener(MouseEvent.CLICK,onOkBtn);
            battleMc["noBtn"].addEventListener(MouseEvent.CLICK,onNoBtn);
            battleMc["lbl_rematch_title"].text = Central.main.langLib.titleTxt(TitleData.REMATCH) + "?";
         }
      }
      
      public static function onOkBtn(param1:MouseEvent) : void
      {
         battleMc["okBtn"].removeEventListener(MouseEvent.CLICK,onOkBtn);
         battleMc["noBtn"].removeEventListener(MouseEvent.CLICK,onNoBtn);
         battleMc["okBtn"].alpha = 0.5;
         battleMc["okBtn"].filters = [CreateFilter.getSaturationFilter(0.5)];
         battleMc["okBtn"].enabled = false;
         battleMc["noBtn"].alpha = 0.5;
         battleMc["noBtn"].filters = [CreateFilter.getSaturationFilter(0.5)];
         battleMc["noBtn"].enabled = false;
         pvpWinLossPanelPressedOk();
         if(battleMc["lbl_rematch_title"] != null)
         {
            battleMc["lbl_rematch_title"].text = getPvpWinLossPanelMessage();
         }
         sendResetBattleMessage();
         ++rematchTimes;
         Main.socket.rematch();
      }
      
      public static function onNoBtn(param1:MouseEvent) : void
      {
         if(Central.main.PvpPlayerPost == "quick")
         {
            Central.main.socket.leaveRoom();
         }
         battleFinish();
         Main.battleWin();
      }
      
      public static function onBackBtn(param1:MouseEvent) : void
      {
         Out.debug("battle","onBackBtn PvpPlayerPost >> " + Central.main.PvpPlayerPost);
         if(Central.main.PvpPlayerPost == "quick")
         {
            Central.main.socket.leaveRoom();
         }
         battleFinish();
         Main.battleWin();
      }
      
      public static function showRematch(param1:uint) : void
      {
         pvpWinLossPanelSomeoneWantRematch();
         if(battleMc["lbl_rematch_title"])
         {
            battleMc["lbl_rematch_title"].text = getPvpWinLossPanelMessage();
         }
      }
      
      public static function updatePvpRematchPanel() : void
      {
         if(battleMc["lbl_rematch_title"])
         {
            battleMc["lbl_rematch_title"].text = getPvpWinLossPanelMessage();
         }
         switch(getPvpWinLossPanelStatus())
         {
            case "allow_go_away":
               disableButtonsOnRematchTimerCompleted();
               break;
            case "confirmed":
               disableButtonsNoExitOnRematchTimerCompleted();
               break;
            case "unstated":
               enableButtonsOnRematchRequest();
         }
      }
      
      public static function showDisconnect() : void
      {
         battleMc["backBtn"].visible = true;
         battleMc["backBtn"].addEventListener(MouseEvent.CLICK,onBackBtn);
         battleMc["rematchMc"].visible = false;
         battleMc["okBtn"].visible = false;
         battleMc["noBtn"].visible = false;
         Main.showInfo(Main.langLib.get(214));
      }
      
      public static function battleFinish() : void
      {
         var i:uint = 0;
         var enemy:* = undefined;
         var teamate:* = undefined;
         var pet:* = undefined;
         var hairColorArr_all:Array = null;
         var skinColorArr_all:Array = null;
         i = 0;
         enemy = undefined;
         teamate = undefined;
         pet = undefined;
         hairColorArr_all = null;
         skinColorArr_all = null;
         var countryAreaMatch:Array = null;
         try
         {
            if(battleMc != null)
            {
               battleMc.gotoAndStop(Timeline.IDLE);
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 1 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            Main.getMainChar().resetBattleData();
            Main.getMainChar().removeParent();
            Main.getMainChar().setCharMc(null);
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 2 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            if(enemyArr != null)
            {
               i = 0;
               while(i < enemyArr.length)
               {
                  enemy = enemyArr[i];
                  enemy.resetBattleData();
                  enemy.removeParent();
                  enemy.setCharMc(null);
                  i++;
               }
            }
            if(partyArr)
            {
               i = 0;
               while(i < partyArr.length)
               {
                  teamate = partyArr[i];
                  teamate.resetBattleData();
                  teamate.removeParent();
                  teamate.setCharMc(null);
                  i++;
               }
            }
            if(petArr)
            {
               i = 0;
               while(i < petArr.length)
               {
                  pet = petArr[i];
                  pet.resetBattleData();
                  pet.removeParent();
                  pet.setCharMc(null);
                  pet.resetSkillCooldown();
                  i++;
               }
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 3 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            if(onBattleMusic)
            {
               Central.main.mixer.stopMusic();
               onBattleMusic = false;
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 4.1 :: " + e.getStackTrace());
         }
         try
         {
            Main.mapMenu.hideChatInput();
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 5 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            GF.removeAllChild(battleMc["displayHolder"]);
            GF.removeAllChild(battleMc["specialHolder"]);
            enemyArr = null;
            partyArr = null;
            petArr = null;
            attacker = null;
            defender = null;
            selectedTarget = null;
            battleMc = null;
            consumablesUsed = 0;
            rematchTimes = 0;
            battleResult = 0;
            repGain = 0;
            bossId = "";
            use_seal_enemy = false;
            seal_enemy = false;
            spy_enemy = false;
            Central.main.battleRuleArr = [];
            Central.main.actionChecker = true;
            Central.main.battleId = "";
            Central.main.battleModeSpecial = false;
            isPartyControllable = false;
            pvpSyncLogSaved = false;
            pvpLogTimeSaved = false;
            specialHpData = {};
            battleRoundCounter = 0;
            battleDamageLog = 0;
            if(Central.main.senjutsuFeature)
            {
               Central.main.senninModeBtn.visible = false;
               Central.main.senninModeBtn.mouseEnabled = false;
               Central.main.senninModeBtn.mouseChildren = false;
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 4.2 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         if(type == TYPE_NETWORK)
         {
            try
            {
               if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_COMPLETE + "Premuim");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_COMPLETE + "Free");
               }
               if(Central.main.PvpPlayerPlace == "quick")
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.PvpQMMode,Central.main.tracking.TRACK_PVP_QUICK_MATCH_FINISH);
               }
               else if(Central.main.PvpPlayerPlace == "private")
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.PvpPVMode,Central.main.tracking.TRACK_PVP_PRIVATE_FINISH);
               }
            }
            catch(err:Error)
            {
               Out.error("Battle","battleFinish :: TRACKING - TRACK_PVP(TRACK_COMPLETE)");
            }
            finish_battle_time = int(getTimeStamp());
            whole_battle_time = finish_battle_time - start_battle_time;
         }
         if(Boolean(Central.main.isNewChar) && Boolean(Central.main.isNewCharByCreate))
         {
            Central.main.isNewChar = false;
            hairColorArr_all = Data.getHairColorArr();
            skinColorArr_all = Data.getSkinColorArr();
            countryAreaMatch = [[7,2],[7,7],[1,0],[7,6],[0,0]];
            Central.main.showAmfLoading();
            Central.main.amfClient.service("CharacterDAO.createCharacter",[Account.getAccountSessionKey(),Central.main.getDBChar().character_name,Central.main.getDBChar().character_gender,hairColorArr_all.indexOf(Central.main.getMainChar().getData("character_hair_color")),skinColorArr_all.indexOf(Central.main.getMainChar().getData("character_skin_color")),Central.main.getDBChar().character_hair.replace("hair_",""),Central.main.getDBChar().character_face.replace("face_","")],onAmfCreateCharacter);
         }
         else
         {
            Main.achievement.flushBattleStat();
         }
      }
      
      private static function onAmfCreateCharacter(param1:Object) : void
      {
         if(Main.validateAmfResponse(param1))
         {
            Central.main.getDBChar().character_id = param1.character_id;
            Central.main.amfClient.service("SystemData.getCreateCharacter",[Account.getAccountSessionKey(),Data.TEST_VERSION],onAmfGetCreateCharacter);
         }
      }
      
      private static function onAmfGetCreateCharacter(param1:Object) : void
      {
         var _loc2_:String = null;
         _loc2_ = null;
         if(Central.main.dataParser.parseSystemData(param1))
         {
            _loc2_ = Central.main.getHash(String(Central.main.getMainChar().xp));
            Central.main.amfClient.service("CharacterDAO.getExtraData",[Account.getAccountSessionKey(),_loc2_,Central.main.ACCESS_TOKEN],getExtraDataResult);
         }
      }
      
      private static function getExtraDataResult(param1:Object) : void
      {
         var _loc2_:Object = null;
         _loc2_ = null;
         if(Main.validateAmfResponse(param1))
         {
            _loc2_ = param1.result as Object;
            if(Central.main.dataParser.parseCharacterData(_loc2_))
            {
               if(_loc2_.char_login_per_day == 0)
               {
                  Central.main.tracking.trackAppLang(Central.main.tracking.TRACK_APP_LANG);
                  Central.main.tracking.trackACBalance(Central.main.tracking.TRACK_GOLD);
                  if(Account.getAccountType() == Account.FREE)
                  {
                     Central.main.tracking.trackClick2(Central.main.tracking.TRACK_LOGIN,Central.main.tracking.TRACK_FREE + Central.main.tracking.TRACK_UNIQUE);
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_LONGIN_LV,Central.main.getMainChar().getLevel());
                  }
               }
               if(Environment.IS_IN_BROWSER)
               {
                  Central.main.initRank();
               }
               Central.main.hideAmfLoading();
               Central.main.amfClient.service("CharacterService.selectFreeSkill",[Central.main.account.getAccountSessionKey(),Central.main.getDBChar().character_skills[0]],Central.main.onAmfResult);
            }
            else
            {
               Out.error("main","getExtraDataResult :: parseCharacterData failed");
            }
         }
      }
      
      public static function updateSPButton() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Boolean = false;
         _loc1_ = null;
         _loc2_ = false;
         if(Central.main.senjutsuFeature)
         {
            if(Main.getMainChar().getData(DBCharacterData.SP) >= Main.getMainChar().maxSP)
            {
               Main.updateMenu();
               _loc1_ = Central.battle.getAttacker().getBattleAction();
               _loc2_ = false;
               if(Boolean(_loc1_) && _loc1_.debuffOverride == true)
               {
                  _loc2_ = true;
               }
               if(isActionBarShow && !_loc2_)
               {
                  Central.main.senninModeBtn.visible = true;
                  Central.main.senninModeBtn.mouseEnabled = true;
                  Central.main.senninModeBtn.mouseChildren = true;
                  Central.main.senninModeBtn.buttonMode = true;
                  Central.main.senninModeBtn.filters = null;
               }
               else
               {
                  Central.main.senninModeBtn.visible = true;
                  Central.main.senninModeBtn.mouseEnabled = false;
                  Central.main.senninModeBtn.mouseChildren = false;
                  Central.main.senninModeBtn.buttonMode = false;
                  if(!_loc2_)
                  {
                     Central.main.senninModeBtn.filters = null;
                  }
                  else
                  {
                     Central.main.senninModeBtn.filters = [dimFilter];
                  }
               }
            }
            else
            {
               Central.main.senninModeBtn.visible = true;
               Central.main.senninModeBtn.mouseEnabled = false;
               Central.main.senninModeBtn.mouseChildren = false;
               Central.main.senninModeBtn.buttonMode = false;
               Central.main.senninModeBtn.filters = [dimFilter];
            }
         }
      }
      
      public static function enableSPButton() : void
      {
         updateSPButton();
      }
      
      public static function disableSPButton() : void
      {
         Central.main.senninModeBtn.mouseEnabled = false;
         Central.main.senninModeBtn.mouseChildren = false;
         Central.main.senninModeBtn.buttonMode = false;
      }
      
      private static function onPlayerCommand() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc1_ = undefined;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc1_ = Central.battle.getAttacker();
         _loc1_.showCmdDisplay();
         enableTargetSelection();
         battleMc["actionBar"].show();
         isActionBarShow = true;
         if(Main.battleModeSpecial && Main.battleModeSpecial == true)
         {
            _loc2_ = Math.ceil(defender.hp / defender.maxHP * 100);
            _loc3_ = Math.floor(defender.hp / defender.maxHP * 100);
            if(Main.battleModeSpecial && Main.battleModeSpecial == true && _loc2_ >= Central.main.battleRuleArr[0].amount_over && _loc3_ <= Central.main.battleRuleArr[0].amount_less)
            {
               specialHpData.showGlowBackground = true;
            }
            else
            {
               specialHpData.showGlowBackground = false;
            }
            if(!((Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_STUN) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_SLEEP) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_FEAR) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_CHAOS)))
            {
               Main.showPopupSpecialHpBar(specialHpData);
            }
         }
         if(!isPlayingSkillAnimation)
         {
            Main.enableMenu();
         }
         enableSPButton();
         refreshGearBtn();
      }
      
      private static function refreshGearBtn() : void
      {
         var _loc1_:Boolean = false;
         _loc1_ = false;
         _loc1_ = true;
         if(Main.battleModeSpecial && Main.battleModeSpecial == true)
         {
            if((Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_STUN) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_SLEEP) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_FEAR) || (Central.main.getMainChar() as Character).isBattleDebuffActive(BattleData.EFFECT_CHAOS))
            {
               _loc1_ = false;
            }
         }
         if(selectedPartySkillID != -1)
         {
            _loc1_ = false;
         }
         if(_loc1_)
         {
            Main.enableGearBtn();
         }
         else
         {
            Main.disableGearBtn();
         }
      }
      
      private static function refreshPartySelectCancelBtnPosition() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         _loc1_ = null;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = null;
         if(battleMc == null)
         {
            return;
         }
         _loc1_ = battleMc["actionBar"];
         if(_loc1_ == null)
         {
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < 8)
         {
            _loc3_ = _loc1_["skill_" + _loc2_];
            if(_loc3_ != null)
            {
               _loc4_ = MovieClip(_loc3_.getChildByName("redcross"));
               if(_loc4_ != null)
               {
                  _loc4_.visible = _loc2_ == selectedPartySkillID;
               }
            }
            _loc2_++;
         }
      }
      
      public static function onPass() : void
      {
         if(selectedPartySkillID != -1)
         {
            disablePartySelection();
         }
         onBattle();
         Character(attacker).setPlayerCommand("pass");
         sendCommand();
      }
      
      public static function onAttack(param1:Event) : void
      {
         if(Mission.curMissionID == "msn0" && Boolean(Central.main.isNewAccount))
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CREATE_CHAR,"Attack","Step9");
            Central.main.amfClient.service("Tracking.tutTracking",[Central.main.account.getAccountSessionKey(),"STEP9"],trackingResponse);
         }
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         if(!Central.main.isNewChar)
         {
            if(attacker.getCharacterId() == Main.getMainChar().getCharacterId())
            {
               Main.achievement.updateBattleStat(Main.achievementData.USE_WEAPON,1);
            }
         }
         if(attacker.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK))
         {
            Main.showInfo(Central.main.langLib.get(797));
            return;
         }
         if(attacker.isBattleDebuffActive(BattleData.EFFECT_DISMANTLE))
         {
            Main.showInfo(Central.main.langLib.get(797));
            return;
         }
         if(attacker.isBattleDebuffActive(BattleData.SKILL_341))
         {
            Main.showInfo(Central.main.langLib.get(797));
            return;
         }
         onBattle();
         Character(attacker).setPlayerCommand("weapon_attack");
         sendCommand();
      }
      
      public static function onCharge(param1:Event) : void
      {
         if(Mission.curMissionID == "msn0" && Boolean(Central.main.isNewAccount))
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CREATE_CHAR,"Charge","Step7");
            Central.main.amfClient.service("Tracking.tutTracking",[Central.main.account.getAccountSessionKey(),"STEP7"],trackingResponse);
         }
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         if(attacker.isBattleDebuffActive(BattleData.EFFECT_MERIDIANS_SEAL))
         {
            Main.showInfo(Central.main.langLib.get(526));
            return;
         }
         if(attacker.isBattleDebuffActive(BattleData.EFFECT_RESTRICT_CHARGE))
         {
            Main.showInfo(Central.main.langLib.get(796));
            return;
         }
         if(attacker.isBattleBuffActive(BattleData.EFFECT_EXCITATION_CHARGE))
         {
            Main.showInfo(Central.main.langLib.get(621));
            return;
         }
         if(attacker.isBattleDebuffActive(BloodlineData.EFFECT_RESTRICT_CHARGE))
         {
            Main.showInfo(Central.main.langLib.get(796));
            return;
         }
         onBattle();
         Character(attacker).setPlayerCommand("charge");
         sendCommand();
      }
      
      public static function onSkill(param1:Event) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         var _loc5_:Boolean = false;
         var _loc6_:int = 0;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = false;
         _loc6_ = 0;
         if(Mission.curMissionID == "msn0" && Boolean(Central.main.isNewAccount))
         {
            if(Central.main.tutorialMsnStep == 0)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CREATE_CHAR,"Skill","Step6");
               Central.main.amfClient.service("Tracking.tutTracking",[Central.main.account.getAccountSessionKey(),"STEP6"],trackingResponse);
            }
            else if(Central.main.tutorialMsnStep == 1)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CREATE_CHAR,"Skill","Step8");
               Central.main.amfClient.service("Tracking.tutTracking",[Central.main.account.getAccountSessionKey(),"STEP8"],trackingResponse);
            }
         }
         _loc2_ = uint(int(String(param1.currentTarget.name).split("_")[1]));
         if(selectedPartySkillID == _loc2_)
         {
            disablePartySelection();
            _loc6_ = 0;
            while(_loc6_ < enemyArr.length)
            {
               if(!enemyArr[_loc6_].isDead)
               {
                  enemyArr[_loc6_].enableSelection();
               }
               else
               {
                  enemyArr[_loc6_].diableSelection();
               }
               enemyArr[_loc6_].hideSelection();
               _loc6_++;
            }
            if(defaultTarget)
            {
               selectedTarget = defaultTarget;
            }
            else
            {
               _loc6_ = 0;
               while(_loc6_ < enemyArr.length)
               {
                  if(!enemyArr[_loc6_].isDead)
                  {
                     selectedTarget = enemyArr[_loc6_];
                     break;
                  }
                  _loc6_++;
               }
            }
            selectedTarget.displaySelection();
            defender = selectedTarget;
            return;
         }
         _loc3_ = Central.main.getMainChar().getSkillListArr();
         _loc4_ = Main.SKILL_DATA[_loc3_[_loc2_]];
         if(_loc3_[_loc2_])
         {
            switch(_loc4_.target)
            {
               case SkillData.TARGET_SINGLE_FRIENDLY:
                  if(partyArr.length < 1)
                  {
                     Main.showInfo(String(Central.main.langLib.get(1801)[1]));
                     return;
                  }
                  _loc5_ = false;
                  _loc6_ = 0;
                  while(_loc6_ < partyArr.length)
                  {
                     if(!partyArr[_loc6_].isDead)
                     {
                        _loc5_ = true;
                        break;
                     }
                     _loc6_++;
                  }
                  if(!_loc5_)
                  {
                     Main.showInfo(String(Central.main.langLib.get(1801)[1]));
                     return;
                  }
                  if(selectedPartySkillID == -1 && Character(attacker).setPlayerCommand("skill",_loc2_))
                  {
                     selectedPartySkillID = _loc2_;
                     enablePartySelection();
                     return;
                  }
            }
         }
         if(selectedPartySkillID == -1)
         {
            if(Character(attacker).setPlayerCommand("skill",_loc2_))
            {
               onBattle();
               sendCommand();
            }
         }
         else
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
         }
      }
      
      public static function enableSageMode() : Boolean
      {
         if(attacker.sp == attacker.maxSP)
         {
            return true;
         }
         return false;
      }
      
      public static function onDodge(param1:Event) : void
      {
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         onBattle();
         Character(attacker).setPlayerCommand("dodge");
         sendCommand();
      }
      
      public static function onClassSkill(param1:Event) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = null;
         _loc2_ = 0;
         _loc3_ = null;
         _loc2_ = uint(int(String(param1.currentTarget.name).split("_")[1]));
         _loc3_ = Central.main.getMainChar().getClassSkillListArr();
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         if((attacker as Character).getIsClassSkillAvailable(_loc2_ - 1) && _loc3_[_loc2_ - 1] != "skill2002")
         {
            (attacker as Character).setIsClassSkillAvailable(_loc2_ - 1,false);
            onBattle();
            attacker.setPlayerCommand("class_skill",_loc3_[_loc2_ - 1]);
            sendCommand();
         }
      }
      
      public static function onClassSkillMouseOver(param1:Event) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = undefined;
         _loc2_ = uint(int(String(param1.currentTarget.name).split("_")[1]));
         _loc3_ = Central.main.getMainChar().getClassSkillListArr();
         if(_loc3_[_loc2_ - 1] == "skill2002")
         {
            _loc4_ = 0;
            while(_loc4_ < enemyArr.length)
            {
               enemyArr[_loc4_].showClassSkillDetail();
               _loc4_++;
            }
         }
      }
      
      public static function onClassSkillMouseOut(param1:Event) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = undefined;
         _loc2_ = uint(int(String(param1.currentTarget.name).split("_")[1]));
         _loc3_ = Central.main.getMainChar().getClassSkillListArr();
         if(_loc3_[_loc2_ - 1] == "skill2002")
         {
            _loc4_ = 0;
            while(_loc4_ < enemyArr.length)
            {
               enemyArr[_loc4_].hideClassSkillDetail();
               _loc4_++;
            }
         }
      }
      
      private static function triggerSkill2002() : void
      {
         var _loc1_:MovieClip = null;
         _loc1_ = null;
         isPlayingSkillAnimation = true;
         Central.main.disableMenu();
         _loc1_ = Skill.getSpecialEffect("skill2002");
         addSpecialEffect(_loc1_);
      }
      
      public static function onRun(param1:MouseEvent) : void
      {
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         if(type == TYPE_NETWORK)
         {
            Main.showInfo(Central.main.langLib.get(343));
            return;
         }
         if(Mission.curMissionID == "msn0")
         {
            onBattle();
            Character(attacker).setPlayerCommand("item","item1");
            sendCommand();
         }
         else
         {
            Main.showConfirmation(Central.main.langLib.get(285),checkRun,new Function());
         }
      }
      
      public static function checkRun() : void
      {
         var _loc1_:Number = NaN;
         _loc1_ = NaN;
         _loc1_ = NumberUtil.getRandom();
         if(_loc1_ < BattleData.BATTLE_RUN_CHANGE)
         {
            Main.achievement.updateBattleStat(Main.achievementData.RUN,1);
            onBattle();
            Character(attacker).setPlayerCommand("item","item1");
            sendCommand();
         }
         else
         {
            Main.showInfo(Central.main.langLib.get(345));
            onBattle();
            Character(attacker).setPlayerCommand("pass");
            actionFinish_CB();
         }
      }
      
      public static function useItem(param1:String) : void
      {
         var check:String = null;
         var numberToHash:uint = 0;
         var scrollMc:String = null;
         var i:int = 0;
         var itemId:String = null;
         check = null;
         numberToHash = 0;
         scrollMc = null;
         i = 0;
         itemId = param1;
         check = Sha1Encrypt.encrypt(consumablesUsed.toString());
         if(check != consumablesUsedHash)
         {
            return;
         }
         numberToHash = Math.round(consumablesUsed + 0);
         if(consumablesUsed >= BattleData.CONSUMABLE_LIMIT)
         {
            Main.showInfo(String(Central.main.langLib.get(339)).replace("[valconsumablelimit]",BattleData.CONSUMABLE_LIMIT.toString()));
            return;
         }
         if(type == TYPE_NETWORK)
         {
            ++consumablesUsed;
            numberToHash++;
            consumablesUsedHash = Sha1Encrypt.encrypt(numberToHash.toString());
            scrollMc = "";
            if(Central.main.PvpBattleType == "quickMatch")
            {
               scrollMc = "scrollDisplayMc_1";
            }
            if(Central.main.PvpBattleType == "private")
            {
               i = 0;
               while(i < Central.main.PvpPVMode)
               {
                  if(Central.main.PvpTeamA[i] == Main.getMainChar().getData(DBCharacterData.ID))
                  {
                     scrollMc = "scrollDisplayMc_" + (i + 1);
                  }
                  if(Central.main.PvpTeamB[i] == Main.getMainChar().getData(DBCharacterData.ID))
                  {
                     scrollMc = "scrollDisplayMc_" + (i + 1);
                  }
                  i++;
               }
            }
            battleMc[scrollMc]["scroll_" + consumablesUsed].gotoAndStop(2);
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,itemId,Central.main.tracking.TRACK_ITEM_USED);
            }
            catch(err:Error)
            {
               Out.error("Battle","useItem :: TRACKING - TRACK_PVP(TRACK_ITEM_USED)");
            }
         }
         onBattle();
         attacker.setPlayerCommand("item",itemId);
         if(Main.checkUseTokenInsteadItem)
         {
            Main.checkUseTokenInsteadItem = false;
         }
         else
         {
            Main.getMainChar().addUsedBattleItem(itemId);
         }
         sendCommand();
      }
      
      private static function enableTargetSelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            if(!enemyArr[_loc1_].isDead)
            {
               if(Boolean(selectedTarget) && Boolean(defaultTarget))
               {
                  selectedTarget.hideSelection();
                  selectedTarget = defaultTarget;
                  defender = selectedTarget;
                  defaultTarget = null;
                  selectedTarget.displaySelection();
               }
               enemyArr[_loc1_].enableSelection();
            }
            _loc1_++;
         }
      }
      
      private static function disableTargetSelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            enemyArr[_loc1_].disableSelection();
            _loc1_++;
         }
      }
      
      private static function enablePartySelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         if(selectedTarget)
         {
            defaultTarget = selectedTarget;
            selectedTarget.hideSelection();
         }
         _loc1_ = 0;
         while(_loc1_ < partyArr.length)
         {
            if(!partyArr[_loc1_].isDead)
            {
               partyArr[_loc1_].enableSelection();
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < partyArr.length)
         {
            if(!partyArr[_loc1_].isDead)
            {
               selectedTarget = partyArr[_loc1_];
               break;
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            enemyArr[_loc1_].disableSelection();
            _loc1_++;
         }
         selectedTarget.displaySelection();
         defender = selectedTarget;
         canSelectparty = true;
         refreshGearBtn();
         refreshPartySelectCancelBtnPosition();
      }
      
      private static function disablePartySelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         _loc1_ = 0;
         while(_loc1_ < partyArr.length)
         {
            partyArr[_loc1_].disableSelection();
            partyArr[_loc1_].hideSelection();
            _loc1_++;
         }
         canSelectparty = false;
         selectedPartySkillID = -1;
         refreshGearBtn();
         refreshPartySelectCancelBtnPosition();
      }
      
      private static function enablePetSelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         _loc1_ = 0;
         while(_loc1_ < petArr.length)
         {
            if(!petArr[_loc1_].isDead)
            {
               if(Boolean(selectedTarget) && Boolean(defaultTarget))
               {
                  selectedTarget.hideSelection();
                  selectedTarget = defaultTarget;
                  defender = selectedTarget;
                  defaultTarget = null;
                  selectedTarget.displaySelection();
               }
               petArr[_loc1_].enableSelection();
            }
            _loc1_++;
         }
      }
      
      private static function disablePetSelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         _loc1_ = 0;
         while(_loc1_ < petArr.length)
         {
            petArr[_loc1_].disableSelection();
            _loc1_++;
         }
      }
      
      private static function enableDeadSelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         canSelectpartyDead = true;
         _loc1_ = 0;
         while(_loc1_ < partyArr.length)
         {
            if(partyArr[_loc1_].isDead)
            {
               if(Boolean(selectedTarget) && defaultTarget == null)
               {
                  defaultTarget = selectedTarget;
                  selectedTarget.hideSelection();
               }
               selectedTarget = partyArr[_loc1_];
               selectedTarget.displaySelection();
               partyArr[_loc1_].enableSelection();
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < enemyArr.length)
         {
            enemyArr[_loc1_].disableSelection();
            _loc1_++;
         }
      }
      
      private static function disableDeadSelection() : void
      {
         var _loc1_:uint = 0;
         _loc1_ = 0;
         canSelectpartyDead = false;
         _loc1_ = 0;
         while(_loc1_ < petArr.length)
         {
            petArr[_loc1_].disableSelection();
            _loc1_++;
         }
      }
      
      public static function selectTarget(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         _loc2_ = undefined;
         var _loc3_:int = 0;
         _loc2_ = param1.currentTarget.char;
         if(!_loc2_.isDead)
         {
            if(selectedTarget)
            {
               selectedTarget.hideSelection();
            }
            selectedTarget = _loc2_;
            selectedTarget.displaySelection();
            defender = selectedTarget;
            if(canSelectparty)
            {
               holdTargetIsMember = selectedTarget;
               disablePartySelection();
               onBattle();
               sendCommand();
            }
         }
         else if(canSelectpartyDead)
         {
            if(selectedTarget)
            {
               selectedTarget.hideSelection();
            }
            selectedTarget = _loc2_;
            selectedTarget.displaySelection();
            defender = selectedTarget;
            defender.isDead = false;
            holdTargetIsMember = selectedTarget;
            disableDeadSelection();
            onBattle();
            sendCommand();
         }
      }
      
      private static function playAttack(param1:*, param2:Object, param3:Point) : void
      {
         param1.playAttack(param2,param3);
      }
      
      private static function playCharge(param1:*) : void
      {
         param1.playCharge();
      }
      
      private static function playSkill(param1:*, param2:Object, param3:Point) : void
      {
         param1.playSkill(param2,param3);
      }
      
      private static function playClassSkill(param1:*, param2:Object, param3:Point) : void
      {
         param1.playClassSkill(param2,param3);
      }
      
      private static function playHit(param1:*) : void
      {
         if(!param1.isDead)
         {
            param1.playHit();
         }
      }
      
      private static function playAction(param1:*, param2:String) : void
      {
         param1.playAction(param2);
      }
      
      private static function playBattleAction(param1:*, param2:Object, param3:Point) : void
      {
         param1.playBattleAction(param2,param3);
      }
      
      private static function playBloodline(param1:*, param2:Object, param3:Point) : void
      {
         param1.playBloodline(param2,param3);
      }
      
      private static function playSenjutsu(param1:*, param2:Object, param3:Point) : void
      {
         param1.playSenjutsu(param2,param3);
      }
      
      public static function enableButtons(param1:Array) : void
      {
         var _loc2_:uint = 0;
         _loc2_ = 0;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            battleMc["actionBar"].enableButton(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      public static function showTutorialTips(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         _loc2_ = null;
         _loc3_ = null;
         _loc2_ = Central.main.getMainMc();
         _loc2_["tutorialHintMc"].visible = true;
         _loc2_["tutorialHintMc"]["tutorialTipsMc"].gotoAndStop(param1);
         _loc3_ = _loc2_["tutorialHintMc"]["tutorialTipsMc"];
         _loc3_["lbl_tutorial_attack"].text = "";
         _loc3_["lbl_tutorial_useskill"].text = "";
         _loc3_["lbl_tutorial_charge"].text = "";
         _loc3_["lbl_tutorial_run"].text = "";
         _loc3_["lbl_tutorial_skill"].text = "";
         switch(param1)
         {
            case "attack":
               _loc2_["tutorialHintMc"]["tutorialTipsMc"]["lbl_tutorial_attack"].text = Central.main.langLib.get(411);
               break;
            case "charge":
               _loc2_["tutorialHintMc"]["tutorialTipsMc"]["lbl_tutorial_useskill"].text = Central.main.langLib.get(413);
               _loc2_["tutorialHintMc"]["tutorialTipsMc"]["lbl_tutorial_charge"].text = Central.main.langLib.get(412);
               break;
            case "run":
               _loc2_["tutorialHintMc"]["tutorialTipsMc"]["lbl_tutorial_run"].text = Central.main.langLib.get(414);
               break;
            case "skill":
               _loc2_["tutorialHintMc"]["tutorialTipsMc"]["lbl_tutorial_skill"].text = Central.main.langLib.get(415);
         }
      }
      
      public static function addSpecialEffect(param1:MovieClip) : void
      {
         Main.playBattleEffect(param1);
      }
      
      private static function removeSpecialEffect() : void
      {
         Main.removeBattleEffect();
      }
      
      public static function checkWeaponPurifyRestore(param1:*) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         _loc2_ = null;
         _loc3_ = null;
         _loc4_ = 0;
         _loc5_ = 0;
         var _loc6_:Object = {};
         _loc2_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
         if(_loc2_ != null)
         {
            if(_loc2_.effect.length > 0)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc2_.effect.length)
               {
                  _loc3_ = _loc2_.effect[_loc4_];
                  if(_loc3_.type == BattleData.EFFECT_PURIFY_RESTORE_HP)
                  {
                     _loc5_ = Math.round(int(param1.maxHP) * (_loc3_.amount / 100));
                  }
                  _loc4_++;
               }
               if(_loc5_ > 0)
               {
                  param1.updateHP(_loc5_);
                  param1.showOverheadNumber(Timeline.HEAL,_loc5_);
               }
            }
         }
      }
      
      public static function onIncomingRoomMessage(param1:String) : void
      {
         param1 = Base64.decode(param1);
         if(battleMc["chatDisplayMc"])
         {
            if(String(battleMc["chatDisplayMc"].htmlText).length >= Data.CHAT_MAX_DISPLAY_CHARACTERS)
            {
               battleMc["chatDisplayMc"].htmlText = String(battleMc["chatDisplayMc"].htmlText).substr(200,String(battleMc["chatDisplayMc"].htmlText).length - 200);
            }
            battleMc["chatDisplayMc"].htmlText += "<font color=\'#FFFFFF\'>" + param1 + "</font>";
            battleMc["chatDisplayMc"].verticalScrollPosition = battleMc["chatDisplayMc"].maxVerticalScrollPosition;
         }
      }
      
      public static function set type(param1:String) : void
      {
         battleType = param1;
      }
      
      public static function get type() : String
      {
         return battleType;
      }
      
      public static function Mission135_SpecialAction() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:Array = null;
         var _loc5_:uint = 0;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         _loc1_ = 0;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = null;
         _loc7_ = 0;
         _loc8_ = 0;
         if(Mission.curMissionID == "msn135")
         {
            _loc1_ = uint(Central.mission.curMission.NoofTurnChange);
            _loc2_ = uint(Central.mission.curMission.NoofTurnChangeBG_Modifier);
            _loc4_ = [];
            if(enemyArr != null)
            {
               _loc3_ = 0;
               while(_loc3_ < enemyArr.length)
               {
                  if(!enemyArr[_loc3_].isDead)
                  {
                     _loc4_.push(enemyArr[_loc3_]);
                  }
                  _loc3_++;
               }
            }
            _loc5_ = 0;
            _loc5_ = Math.abs(_loc4_.length - 3);
            _loc1_ -= _loc5_ * _loc2_;
            if(round == 0 || round % _loc1_ == 0)
            {
               _loc6_ = MovieClip(battleMc["bgHolder"].getChildByName("bg")).currentLabel;
               _loc7_ = Math.floor(NumberUtil.randomInt(1,5));
               _loc8_ = int(String(_loc6_).replace("bg_",""));
               if(_loc7_ == _loc8_)
               {
                  _loc7_++;
               }
               if(_loc7_ >= 6)
               {
                  _loc7_ = 1;
               }
               switch(_loc7_)
               {
                  case 1:
                     MovieClip(battleMc["bgHolder"].getChildByName("bg")).gotoAndPlay("bg_1");
                     Mission135_SetElementalMan(_loc7_,_loc4_);
                     break;
                  case 2:
                     MovieClip(battleMc["bgHolder"].getChildByName("bg")).gotoAndPlay("bg_2");
                     Mission135_SetElementalMan(_loc7_,_loc4_);
                     break;
                  case 3:
                     MovieClip(battleMc["bgHolder"].getChildByName("bg")).gotoAndPlay("bg_3");
                     Mission135_SetElementalMan(_loc7_,_loc4_);
                     break;
                  case 4:
                     MovieClip(battleMc["bgHolder"].getChildByName("bg")).gotoAndPlay("bg_4");
                     Mission135_SetElementalMan(_loc7_,_loc4_);
                     break;
                  case 5:
                     MovieClip(battleMc["bgHolder"].getChildByName("bg")).gotoAndPlay("bg_5");
                     Mission135_SetElementalMan(_loc7_,_loc4_);
               }
            }
         }
      }
      
      public static function Mission135_SetElementalMan(param1:uint, param2:Array) : void
      {
         var _loc3_:uint = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         _loc3_ = 0;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc4_ = Math.floor(NumberUtil.randomInt(0,param2.length - 1));
         _loc5_ = int(param1);
         _loc6_ = 0;
         _loc3_ = 0;
         while(_loc3_ < param2.length)
         {
            if(_loc3_ == _loc4_)
            {
               Mission135_SetElementalMan_attribute(param1,param2[_loc3_],param1,param2.length);
            }
            else
            {
               while(true)
               {
                  _loc5_ = Math.floor(NumberUtil.randomInt(1,5));
                  if(!(_loc5_ == param1 || _loc5_ == _loc6_))
                  {
                     break;
                  }
               }
               Mission135_SetElementalMan_attribute(param1,param2[_loc3_],_loc5_,param2.length);
               _loc6_ = _loc5_;
            }
            _loc3_++;
         }
      }
      
      public static function Mission135_SetElementalMan_attribute(param1:uint, param2:*, param3:uint, param4:uint) : void
      {
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc9_:uint = 0;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:uint = 0;
         var _loc17_:uint = 0;
         var _loc18_:uint = 0;
         var _loc19_:uint = 0;
         var _loc20_:uint = 0;
         var _loc21_:uint = 0;
         var _loc5_:uint = 0;
         _loc6_ = 0;
         _loc7_ = 0;
         _loc8_ = 0;
         _loc9_ = 0;
         _loc10_ = NaN;
         _loc11_ = NaN;
         _loc12_ = NaN;
         _loc13_ = NaN;
         _loc14_ = NaN;
         _loc15_ = NaN;
         _loc16_ = 0;
         _loc17_ = 0;
         _loc18_ = 0;
         _loc19_ = 0;
         _loc20_ = 0;
         _loc21_ = 0;
         _loc6_ = uint(Central.mission.curMission.MaxAttribute);
         _loc7_ = uint(Central.mission.curMission.MinAttribute);
         _loc8_ = uint(Central.mission.curMission.NormalAttribute);
         _loc9_ = uint(Central.mission.curMission.SecondAttribute);
         var _loc22_:uint = uint(Central.mission.curMission.SecondAttribute);
         var _loc23_:uint = uint(Central.mission.curMission.SecondAttribute);
         _loc10_ = Number(Central.mission.curMission.EnemyDealDamageModifier_2);
         _loc11_ = Number(Central.mission.curMission.EnemySufferDamageModifier_2);
         _loc12_ = Number(Central.mission.curMission.EnemyDealDamageModifier_1);
         _loc13_ = Number(Central.mission.curMission.EnemySufferDamageModifier_1);
         _loc14_ = 1;
         _loc15_ = 1;
         if(!param4)
         {
            param4 = 0;
         }
         switch(param4)
         {
            case 3:
               _loc14_ = 1;
               _loc15_ = 1;
               break;
            case 2:
               _loc14_ = _loc10_;
               _loc15_ = _loc11_;
               break;
            case 1:
               _loc14_ = _loc12_;
               _loc15_ = _loc13_;
               break;
            default:
               _loc14_ = 1;
               _loc15_ = 1;
         }
         _loc16_ = Math.round(Central.mission.curMission.NormalDealDamageModifier * _loc14_);
         _loc17_ = Math.round(Central.mission.curMission.NormalSufferDamageModifier * _loc15_);
         _loc18_ = Math.round(Central.mission.curMission.SuperDealDamageModifier * _loc14_);
         _loc19_ = Math.round(Central.mission.curMission.SuperSufferDamageModifier * _loc15_);
         _loc20_ = Math.round(Central.mission.curMission.WeakenDealDamageModifier * _loc14_);
         _loc21_ = Math.round(Central.mission.curMission.WeakenSufferDamageModifier * _loc15_);
         switch(param3)
         {
            case 1:
               param2.updateData(DBCharacterData.LIGHTNING,_loc9_);
               param2.updateData(DBCharacterData.FIRE,_loc8_);
               param2.updateData(DBCharacterData.WATER,_loc7_);
               param2.updateData(DBCharacterData.WIND,_loc7_);
               param2.updateData(DBCharacterData.EARTH,_loc9_);
               param2.setElemental(param1);
               param2.setElemental_Mode(param3);
               param2.setSufferDamageModifier(_loc17_);
               param2.setDealDamageModifier(_loc16_);
               if(param1 == 1)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc8_);
                  param2.updateData(DBCharacterData.FIRE,_loc6_);
                  param2.updateData(DBCharacterData.WATER,_loc9_);
                  param2.updateData(DBCharacterData.WIND,_loc9_);
                  param2.updateData(DBCharacterData.EARTH,_loc9_);
                  param2.setSufferDamageModifier(_loc19_);
                  param2.setDealDamageModifier(_loc18_);
               }
               else if(param1 == 5)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
                  param2.updateData(DBCharacterData.FIRE,_loc7_);
                  param2.updateData(DBCharacterData.WATER,_loc7_);
                  param2.updateData(DBCharacterData.WIND,_loc7_);
                  param2.updateData(DBCharacterData.EARTH,_loc7_);
                  param2.setSufferDamageModifier(_loc21_);
                  param2.setDealDamageModifier(_loc20_);
               }
               break;
            case 2:
               param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
               param2.updateData(DBCharacterData.FIRE,_loc7_);
               param2.updateData(DBCharacterData.WATER,_loc9_);
               param2.updateData(DBCharacterData.WIND,_loc8_);
               param2.updateData(DBCharacterData.EARTH,_loc7_);
               param2.setElemental(param1);
               param2.setElemental_Mode(param3);
               param2.setSufferDamageModifier(_loc17_);
               param2.setDealDamageModifier(_loc16_);
               if(param1 == 2)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc9_);
                  param2.updateData(DBCharacterData.FIRE,_loc9_);
                  param2.updateData(DBCharacterData.WATER,_loc8_);
                  param2.updateData(DBCharacterData.WIND,_loc6_);
                  param2.updateData(DBCharacterData.EARTH,_loc9_);
                  param2.setSufferDamageModifier(_loc19_);
                  param2.setDealDamageModifier(_loc18_);
               }
               else if(param1 == 1)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
                  param2.updateData(DBCharacterData.FIRE,_loc7_);
                  param2.updateData(DBCharacterData.WATER,_loc7_);
                  param2.updateData(DBCharacterData.WIND,_loc7_);
                  param2.updateData(DBCharacterData.EARTH,_loc7_);
                  param2.setSufferDamageModifier(_loc21_);
                  param2.setDealDamageModifier(_loc20_);
               }
               break;
            case 3:
               param2.updateData(DBCharacterData.LIGHTNING,_loc8_);
               param2.updateData(DBCharacterData.FIRE,_loc7_);
               param2.updateData(DBCharacterData.WATER,_loc7_);
               param2.updateData(DBCharacterData.WIND,_loc9_);
               param2.updateData(DBCharacterData.EARTH,_loc7_);
               param2.setElemental(param1);
               param2.setElemental_Mode(param3);
               param2.setSufferDamageModifier(_loc17_);
               param2.setDealDamageModifier(_loc16_);
               if(param1 == 3)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc6_);
                  param2.updateData(DBCharacterData.FIRE,_loc9_);
                  param2.updateData(DBCharacterData.WATER,_loc8_);
                  param2.updateData(DBCharacterData.WIND,_loc8_);
                  param2.updateData(DBCharacterData.EARTH,_loc8_);
                  param2.setSufferDamageModifier(_loc19_);
                  param2.setDealDamageModifier(_loc18_);
               }
               else if(param1 == 4)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
                  param2.updateData(DBCharacterData.FIRE,_loc7_);
                  param2.updateData(DBCharacterData.WATER,_loc7_);
                  param2.updateData(DBCharacterData.WIND,_loc7_);
                  param2.updateData(DBCharacterData.EARTH,_loc7_);
                  param2.setSufferDamageModifier(_loc21_);
                  param2.setDealDamageModifier(_loc20_);
               }
               break;
            case 4:
               param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
               param2.updateData(DBCharacterData.FIRE,_loc9_);
               param2.updateData(DBCharacterData.WATER,_loc7_);
               param2.updateData(DBCharacterData.WIND,_loc7_);
               param2.updateData(DBCharacterData.EARTH,_loc8_);
               param2.setElemental(param1);
               param2.setElemental_Mode(param3);
               param2.setSufferDamageModifier(_loc17_);
               param2.setDealDamageModifier(_loc16_);
               if(param1 == 4)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc9_);
                  param2.updateData(DBCharacterData.FIRE,_loc8_);
                  param2.updateData(DBCharacterData.WATER,_loc9_);
                  param2.updateData(DBCharacterData.WIND,_loc9_);
                  param2.updateData(DBCharacterData.EARTH,_loc6_);
                  param2.setSufferDamageModifier(_loc19_);
                  param2.setDealDamageModifier(_loc18_);
               }
               else if(param1 == 2)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
                  param2.updateData(DBCharacterData.FIRE,_loc7_);
                  param2.updateData(DBCharacterData.WATER,_loc7_);
                  param2.updateData(DBCharacterData.WIND,_loc7_);
                  param2.updateData(DBCharacterData.EARTH,_loc7_);
                  param2.setSufferDamageModifier(_loc21_);
                  param2.setDealDamageModifier(_loc20_);
               }
               break;
            case 5:
               param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
               param2.updateData(DBCharacterData.FIRE,_loc7_);
               param2.updateData(DBCharacterData.WATER,_loc8_);
               param2.updateData(DBCharacterData.WIND,_loc7_);
               param2.updateData(DBCharacterData.EARTH,_loc9_);
               param2.setElemental(param1);
               param2.setElemental_Mode(param3);
               param2.setSufferDamageModifier(_loc17_);
               param2.setDealDamageModifier(_loc16_);
               if(param1 == 5)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc9_);
                  param2.updateData(DBCharacterData.FIRE,_loc9_);
                  param2.updateData(DBCharacterData.WATER,_loc6_);
                  param2.updateData(DBCharacterData.WIND,_loc9_);
                  param2.updateData(DBCharacterData.EARTH,_loc8_);
                  param2.setSufferDamageModifier(_loc19_);
                  param2.setDealDamageModifier(_loc18_);
               }
               else if(param1 == 3)
               {
                  param2.updateData(DBCharacterData.LIGHTNING,_loc7_);
                  param2.updateData(DBCharacterData.FIRE,_loc7_);
                  param2.updateData(DBCharacterData.WATER,_loc7_);
                  param2.updateData(DBCharacterData.WIND,_loc7_);
                  param2.updateData(DBCharacterData.EARTH,_loc7_);
                  param2.setSufferDamageModifier(_loc21_);
                  param2.setDealDamageModifier(_loc20_);
               }
               break;
            default:
               param2.updateData(DBCharacterData.LIGHTNING,_loc8_);
               param2.updateData(DBCharacterData.FIRE,_loc8_);
               param2.updateData(DBCharacterData.WATER,_loc8_);
               param2.updateData(DBCharacterData.WIND,_loc8_);
               param2.updateData(DBCharacterData.EARTH,_loc8_);
               param2.setElemental(1);
               param2.setElemental_Mode(1);
               param2.setSufferDamageModifier(_loc17_);
               param2.setDealDamageModifier(_loc16_);
         }
      }
      
      public static function onBloodline(param1:Event) : void
      {
         var BloodlineId:uint = 0;
         var btn:MovieClip = null;
         var evt:Event = null;
         BloodlineId = 0;
         btn = null;
         evt = param1;
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         BloodlineId = uint(int(String(evt.currentTarget.name).split("_")[1]));
         btn = MovieClip(evt.currentTarget);
         btn.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OUT));
         if(Character(attacker).setPlayerCommand("bloodline",BloodlineId,btn))
         {
            onBattle();
            try
            {
               if(type == TYPE_NETWORK)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,String(String(evt.currentTarget.name).split("_")[0]) + "_" + btn.skillData.id,Central.main.tracking.TRACK_PVP_SKILL_USED + "Talent");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SKILL_USED,String(String(evt.currentTarget.name).split("_")[0]) + "_" + btn.skillData.id,"Talent");
               }
            }
            catch(err:Error)
            {
               Out.error("Battle","onBloodline :: TRACKING - TRACK_PVP/TRACK_SKILL_USED");
            }
            sendCommand();
         }
      }
      
      public static function onSenjutsu(param1:Event) : void
      {
         var SenjutsuId:uint = 0;
         var btn:MovieClip = null;
         var evt:Event = null;
         SenjutsuId = 0;
         btn = null;
         evt = param1;
         if(selectedPartySkillID != -1)
         {
            Main.showInfo(String(Central.main.langLib.get(1801)[0]));
            return;
         }
         SenjutsuId = 8;
         if(Central.main.senninModeBtn != evt.currentTarget)
         {
            SenjutsuId = uint(int(String(evt.currentTarget.name).split("_")[1]));
         }
         btn = MovieClip(evt.currentTarget);
         btn.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OUT));
         if(Character(attacker).setPlayerCommand("senjutsu",SenjutsuId,btn))
         {
            onBattle();
            try
            {
               if(type == TYPE_NETWORK)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,String(String(evt.currentTarget.name).split("_")[0]) + "_" + btn.skillData.id,Central.main.tracking.TRACK_PVP_SKILL_USED + "Senjutsu");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SKILL_USED,String(String(evt.currentTarget.name).split("_")[0]) + "_" + btn.skillData.id,"Senjutsu");
               }
            }
            catch(err:Error)
            {
               Out.error("Battle","onSenjutsu :: TRACKING - TRACK_PVP/TRACK_SKILL_USED");
            }
            sendCommand();
         }
      }
      
      public static function getTimeStamp() : uint
      {
         var _loc1_:Date = null;
         _loc1_ = null;
         _loc1_ = new Date();
         return _loc1_.getTime();
      }
      
      public static function GetOverHeadString(param1:Object) : String
      {
         var _loc2_:* = undefined;
         _loc2_ = null;
         _loc2_ = "";
         switch(param1.type)
         {
            case BattleData.EFFECT_DODGE_BONUS:
            case BattleData.EFFECT_ALL_CP_DODGE_BONUS:
            case BattleData.EFFECT_PET_DODGE_BONUS:
               _loc2_ = Central.main.langLib.get(306);
               break;
            case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
               _loc2_ = Central.main.langLib.get(292);
               break;
            case BattleData.EFFECT_REGENERATE_HP:
               _loc2_ = Central.main.langLib.get(490);
               break;
            case BattleData.EFFECT_SOUL_CHAINS_BUNDLE:
               _loc2_ = Central.main.langLib.get(329);
               break;
            case BattleData.EFFECT_STUN:
               _loc2_ = Central.main.langLib.get(281);
               break;
            case BattleData.EFFECT_SLEEP:
               _loc2_ = Central.main.langLib.get(280);
               break;
            case BattleData.EFFECT_INTERNAL_INJURY_FEAR_WEAKEN:
            case BattleData.EFFECT_FEAR_WEAKEN:
            case BattleData.EFFECT_PET_FEAR_WEAKEN:
               _loc2_ = Central.main.langLib.get(305);
               break;
            case BattleData.EFFECT_BUNDLE:
            case BattleData.SKILL_377:
               _loc2_ = Central.main.langLib.get(325);
               break;
            case BattleData.EFFECT_HEAL:
               _loc2_ = "";
               break;
            case BattleData.EFFECT_RESTORE_CP:
               _loc2_ = Central.main.langLib.get(350);
               break;
            case BattleData.EFFECT_COOLDOWN_REDUCTION:
               _loc2_ = Central.main.langLib.get(598);
               break;
            case BattleData.EFFECT_PET_BURN:
               _loc2_ = Central.main.langLib.get(288) + " (" + String(param1.amount) + "%)";
               break;
            case BattleData.EFFECT_BLIND:
            case BattleData.EFFECT_ALL_CP_BLIND:
               _loc2_ = Central.main.langLib.get(287);
               break;
            case BattleData.EFFECT_DODGE_REDUCTION:
               _loc2_ = String(Central.main.langLib.get(308)).replace("[valamt]",Math.round(param1.amount).toString() + "%");
               break;
            case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
               _loc2_ = Central.main.langLib.get(292);
               break;
            case BattleData.EFFECT_HAMSTRING:
               _loc2_ = Central.main.langLib.get(688);
               break;
            case BattleData.EFFECT_COLLIDING_WAVE:
               _loc2_ = Central.main.langLib.get(619);
               break;
            case BattleData.EFFECT_POISON:
               _loc2_ = Central.main.langLib.get(321);
               break;
            case BattleData.EFFECT_FIRE_ENERGY_EXCITATION:
            case BattleData.EFFECT_EXCITATION_CP:
            case BattleData.EFFECT_EXCITATION_CHARGE:
               _loc2_ = Central.main.langLib.get(613);
               break;
            case BattleData.EFFECT_INTERNAL_INJURY:
               _loc2_ = Central.main.langLib.get(648);
               break;
            case BattleData.EFFECT_DAMAGE_DELAY_INJURY:
               _loc2_ = Central.main.langLib.get(648);
               break;
            default:
               _loc2_ = "";
         }
         return _loc2_;
      }
      
      public static function get processor() : BattleProcessor
      {
         return BattleProcessor.getInstance();
      }
      
      public static function destroyProcessor() : void
      {
         BattleProcessor.destroyInstance();
      }
      
      public static function reverseShowChaosChecking() : void
      {
         BattleProcessor.showOHN_chaos = !BattleProcessor.showOHN_chaos;
      }
      
      public static function getShowChaos() : Boolean
      {
         return BattleProcessor.showOHN_chaos;
      }
      
      private static function godModeHackCheck() : Boolean
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         _loc1_ = Central.main.getMainChar().getData(DBCharacterData.WIND) + Central.main.getMainChar().getData(DBCharacterData.FIRE) + Central.main.getMainChar().getData(DBCharacterData.LIGHTNING) + Central.main.getMainChar().getData(DBCharacterData.WATER) + Central.main.getMainChar().getData(DBCharacterData.EARTH);
         Out.debug("battle","godModeHackCheck :: ap point >> " + _loc1_);
         Out.debug("battle","godModeHackCheck :: char lv >> " + Central.main.getMainChar().getLevel());
         if(_loc1_ < 0 || _loc1_ > Central.main.getMainChar().getLevel())
         {
            return true;
         }
         return false;
      }
      
      private static function trackingResponse(param1:Object = null) : void
      {
      }
      
      public static function setRematchPanelOnCancelReadyResponse() : void
      {
         if(!bWaitingToStartRematch)
         {
            return;
         }
         if(battleMc == null)
         {
            return;
         }
         disableButtonsOnRematchTimerCompleted();
         pvpWinLossPanelSomeoneLeft();
         if(battleMc["lbl_rematch_title"])
         {
            battleMc["lbl_rematch_title"].text = getPvpWinLossPanelMessage();
         }
      }
      
      public static function cancelReadyResponse() : void
      {
         setRematchPanelOnCancelReadyResponse();
      }
      
      public static function onPlayerLeaveQuickMatch() : void
      {
         setRematchPanelOnCancelReadyResponse();
      }
      
      public static function callMcToReload() : void
      {
         battleMc.cancelRematchCountdown();
         battleMc.gotoAndStop("init");
      }
      
      public static function deleteBattleLikeFinish() : void
      {
         var i:uint = 0;
         var enemy:* = undefined;
         var teamate:* = undefined;
         var pet:* = undefined;
         i = 0;
         enemy = undefined;
         teamate = undefined;
         pet = undefined;
         battleMc.removeChild(battleMc["atbBar"]);
         battleMc.removeChild(battleMc["playerMc_1"]);
         battleMc.removeChild(battleMc["playerPetMc"]);
         battleMc.removeChild(battleMc["partyMc_1"]);
         battleMc.removeChild(battleMc["partyPetMc1"]);
         battleMc.removeChild(battleMc["partyMc_2"]);
         battleMc.removeChild(battleMc["partyPetMc2"]);
         battleMc.removeChild(battleMc["enemyMc_1"]);
         battleMc.removeChild(battleMc["enemyPetMc_1"]);
         battleMc.removeChild(battleMc["enemyMc_2"]);
         battleMc.removeChild(battleMc["enemyPetMc_2"]);
         battleMc.removeChild(battleMc["enemyMc_3"]);
         battleMc.removeChild(battleMc["enemyPetMc_3"]);
         try
         {
            if(battleMc != null)
            {
               battleMc.gotoAndStop(Timeline.IDLE);
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 1 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            Main.getMainChar().resetBattleData();
            Main.getMainChar().removeParent();
            Main.getMainChar().setCharMc(null);
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 2 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            if(enemyArr != null)
            {
               i = 0;
               while(i < enemyArr.length)
               {
                  enemy = enemyArr[i];
                  enemy.resetBattleData();
                  enemy.removeParent();
                  enemy.setCharMc(null);
                  i++;
               }
            }
            if(partyArr)
            {
               i = 0;
               while(i < partyArr.length)
               {
                  teamate = partyArr[i];
                  teamate.resetBattleData();
                  teamate.removeParent();
                  teamate.setCharMc(null);
                  i++;
               }
            }
            if(petArr)
            {
               i = 0;
               while(i < petArr.length)
               {
                  pet = petArr[i];
                  pet.resetBattleData();
                  pet.removeParent();
                  pet.setCharMc(null);
                  pet.resetSkillCooldown();
                  i++;
               }
            }
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 3 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            Main.mapMenu.hideChatInput();
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 5 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         try
         {
            GF.removeAllChild(battleMc["displayHolder"]);
            GF.removeAllChild(battleMc["specialHolder"]);
            attacker = null;
            defender = null;
            selectedTarget = null;
            consumablesUsed = 0;
            rematchTimes = 0;
            battleResult = 0;
            repGain = 0;
            bossId = "";
            use_seal_enemy = false;
            seal_enemy = false;
            spy_enemy = false;
            Central.main.battleRuleArr = [];
            Central.main.actionChecker = true;
            isPartyControllable = false;
            pvpSyncLogSaved = false;
            pvpLogTimeSaved = false;
            Central.main.PvpPlayerPlace = "quick";
         }
         catch(e:Error)
         {
            Out.error("Battle","battleFinish :: Step 4.2 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
      }
      
      public static function disableButtonsOnRematchTimerCompleted() : void
      {
         battleMc["okBtn"].alpha = 0.5;
         battleMc["okBtn"].filters = [CreateFilter.getSaturationFilter(0.5)];
         battleMc["okBtn"].enabled = false;
         battleMc["okBtn"].removeEventListener(MouseEvent.CLICK,onOkBtn);
         battleMc["noBtn"].alpha = 0.5;
         battleMc["noBtn"].filters = [CreateFilter.getSaturationFilter(0.5)];
         battleMc["noBtn"].enabled = false;
         battleMc["noBtn"].removeEventListener(MouseEvent.CLICK,onNoBtn);
         battleMc["backBtn"].visible = true;
         battleMc["backBtn"].addEventListener(MouseEvent.CLICK,onBackBtn);
         battleMc["lbl_rematch_title"].visible = true;
      }
      
      public static function disableButtonsNoExitOnRematchTimerCompleted() : void
      {
         battleMc["okBtn"].alpha = 0.5;
         battleMc["okBtn"].filters = [CreateFilter.getSaturationFilter(0.5)];
         battleMc["okBtn"].enabled = false;
         battleMc["okBtn"].removeEventListener(MouseEvent.CLICK,onOkBtn);
         battleMc["noBtn"].alpha = 0.5;
         battleMc["noBtn"].filters = [CreateFilter.getSaturationFilter(0.5)];
         battleMc["noBtn"].enabled = false;
         battleMc["noBtn"].removeEventListener(MouseEvent.CLICK,onNoBtn);
         battleMc["backBtn"].visible = false;
         battleMc["backBtn"].removeEventListener(MouseEvent.CLICK,onBackBtn);
         battleMc["lbl_rematch_title"].visible = true;
      }
      
      public static function enableButtonsOnRematchRequest() : void
      {
         battleMc["signalMc"].gotoAndStop("show");
         battleMc["signalMc"].visible = true;
         battleMc["okBtn"].visible = true;
         battleMc["okBtn"].alpha = 1;
         battleMc["okBtn"].addEventListener(MouseEvent.CLICK,onOkBtn);
         battleMc["noBtn"].visible = true;
         battleMc["noBtn"].alpha = 1;
         battleMc["noBtn"].addEventListener(MouseEvent.CLICK,onNoBtn);
         battleMc["backBtn"].visible = false;
         battleMc["backBtn"].addEventListener(MouseEvent.CLICK,onBackBtn);
      }
      
      public static function getPvpWinLossPanelStatus() : String
      {
         if(bRematchAnyPlayerOpponentLeft || bRematchTimedOut)
         {
            return "allow_go_away";
         }
         if(bRematchPressedOk)
         {
            return "confirmed";
         }
         return "unstated";
      }
      
      public static function getPvpWinLossPanelMessage() : String
      {
         if(bRematchAnyPlayerOpponentLeft)
         {
            return Central.main.langLib.get(1840)[3];
         }
         if(bRematchTimedOut)
         {
            return Central.main.langLib.get(1840)[4];
         }
         if(bRematchPressedOk)
         {
            return Central.main.langLib.get(1840)[0];
         }
         if(bRematchOnePlayerWantRematch)
         {
            return Central.main.langLib.get(1840)[1];
         }
         return "";
      }
      
      public static function pvpWinLossPanelSomeoneWantRematch() : void
      {
         bRematchOnePlayerWantRematch = true;
      }
      
      public static function pvpWinLossPanelSomeoneLeft() : void
      {
         bRematchAnyPlayerOpponentLeft = true;
      }
      
      public static function pvpWinLossPanelTimedOut() : void
      {
         bRematchTimedOut = true;
      }
      
      public static function pvpWinLossPanelPressedOk() : void
      {
         bRematchPressedOk = true;
      }
      
      public static function getBattleBackground() : MovieClip
      {
         if(battleBg != null)
         {
            return battleBg;
         }
         return battleBgDefault;
      }
   }
}

