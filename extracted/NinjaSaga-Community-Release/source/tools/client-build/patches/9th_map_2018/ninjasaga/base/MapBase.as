package ninjasaga.base
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.utils.Timer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.RankData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class MapBase extends MovieClip
   {
      
      public var highlightMc:MovieClip;
      
      public var btnNs:MovieClip;
      
      public var academyMenu:MovieClip;
      
      public var tradeHouseMenu:MovieClip;
      
      public var clanBtn:MovieClip;
      
      public var petShopBtn:MovieClip;
      
      public var btnSenjutsuShop:MovieClip;
      
      public var btnTussaud:MovieClip;
      
      public var HuntingHouseMenu:MovieClip;
      
      public var shopMenu:MovieClip;
      
      public var senjutsuShopMenu:MovieClip;
      
      public var tradeHouseBtn:MovieClip;
      
      public var petShopMenu:MovieClip;
      
      public var battleMenu:MovieClip;
      
      public var huntingHouseBtn:MovieClip;
      
      public var btnArena:MovieClip;
      
      public var btnShop:MovieClip;
      
      public var arenaMenu:MovieClip;
      
      public var btnRecruitFriends:MovieClip;
      
      public var buildingMC:MovieClip;
      
      public var btnMission:MovieClip;
      
      public var btnCrew:MovieClip;
      
      public var btnBloodlineShop:MovieClip;
      
      public var btnBattle:MovieClip;
      
      public var btnAcademy:MovieClip;
      
      public var styleMenu:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.2);
      
      private var doubleXPTimerEnd:Timer = new Timer(1000);
      
      public function MapBase()
      {
         super();
      }
      
      public function initBuildings() : void
      {
         var _loc2_:String = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:MovieClip = null;
         var _loc8_:String = null;
         var _loc1_:MovieClip = this["btnMission"];
         Central.main.initButton(this["btnMission"]["missionBtn1"],this.onClickMission,ButtonData.KAGEROOM);
         Central.main.showDynamicTooltip(this["btnMission"]["missionBtn1"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1514) + "</font>"));
         Central.main.initButton(this["btnMission"]["missionBtn2"],this.onClickMission,ButtonData.KAGEROOM);
         Central.main.showDynamicTooltip(this["btnMission"]["missionBtn2"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1514) + "</font>"));
         _loc1_["doubleXPMC"].visible = false;
         _loc1_["doubleXPTimeMc"].visible = false;
         if(Central.main.doubleXPArr.length > 0)
         {
            this.doubleXPTimerEnd.addEventListener(TimerEvent.TIMER,this.eTimer);
            this.doubleXPTimerEnd.start();
         }
         Central.main.initButton(this["btnAcademy"],this.onClickAcademy,ButtonData.ACADEMY);
         Central.main.showDynamicTooltip(this["btnAcademy"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1516) + "</font>"));
         if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
         {
            this["btnAcademy"]["saleMc"].visible = true;
         }
         else
         {
            this["btnAcademy"]["saleMc"].visible = false;
         }
         Central.main.initButton(this["btnShop"],this.onClickShop,ButtonData.SHOP);
         Central.main.showDynamicTooltip(this["btnShop"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1517) + "</font>"));
         if(Boolean(Central.main.Features.FEATURE_SHOP_HALF_TOKEN) || Boolean(Central.main.Features.FEATURE_SHOP_HALF_GOLD))
         {
            this["btnShop"]["saleMc"].visible = true;
         }
         else
         {
            this["btnShop"]["saleMc"].visible = false;
         }
         Central.main.initButton(this["btnTussaud"],this.onClickTussaud,ButtonData.HEADQUARTERS);
         Central.main.showDynamicTooltip(this["btnTussaud"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1518) + "</font>"));
         if(Boolean(Central.main.Features.FEATURE_LEVEL_CONTROL) && Central.main.getMainChar().getLevel() < 8)
         {
            this["btnRecruitFriends"].gotoAndStop(1);
            this["btnRecruitFriends"]["txt"].visible = false;
            this["btnRecruitFriends"]["woodMC"].visible = false;
            this["btnRecruitFriends"]["lockMc"].visible = false;
            this["btnRecruitFriends"]["buildingMC"].filters = [this.brightnessFilter];
            Central.main.showDynamicTooltip(this["btnRecruitFriends"]["clickMask"],String("<font size=\'16\'>" + String(Central.main.langLib.get(1525)).replace("[level]",8) + "</font>"));
         }
         else
         {
            this["btnRecruitFriends"]["lockMc"].visible = false;
            Central.main.initButton(this["btnRecruitFriends"],this.onClickRecruitFriends,ButtonData.RECRUITFRIENDS);
            Central.main.showDynamicTooltip(this["btnRecruitFriends"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1520) + "</font>"));
            this["btnRecruitFriends"]["buildingMC"].filters = null;
         }
         if(Boolean(Central.main.Features.FEATURE_LEVEL_CONTROL) && Central.main.getMainChar().getLevel() < 10)
         {
            this["btnArena"].gotoAndStop(1);
            this["btnArena"]["txt"].visible = false;
            this["btnArena"]["woodMC"].visible = false;
            this["btnArena"]["lockMc"].visible = false;
            this["btnArena"]["buildingMC"].filters = [this.brightnessFilter];
            Central.main.showDynamicTooltip(this["btnArena"]["clickMask"],String("<font size=\'16\'>" + String(Central.main.langLib.get(1525)).replace("[level]",10) + "</font>"));
         }
         else
         {
            this["btnArena"]["lockMc"].visible = false;
            Central.main.initButton(this["btnArena"],this.onClickArena,ButtonData.ARENA);
            Central.main.showDynamicTooltip(this["btnArena"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1522) + "</font>"));
            this["btnArena"]["buildingMC"].filters = null;
         }
         if(Central.main.getMainChar().getLevel() >= 10)
         {
            this["btnNs"].visible = true;
            this["btnNs"]["newMc"].visible = false;
            this["btnNs"]["ComingMc"].visible = false;
            if(Central.main.extraData.showPveComingsoon)
            {
               this["btnNs"]["ComingMc"].visible = true;
            }
            if(Central.main.extraData.showPveNew)
            {
               this["btnNs"]["newMc"].visible = true;
            }
            Central.main.initButton(this["btnNs"],this.onClickPveSystem,AppData.lang == AppData.ZH ? "協作狩獵" : "Cooperative\nHunting");
            Central.main.showDynamicTooltip(this["btnNs"]["clickMask"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "與其他忍者合作挑戰首領, 並獲得豐厚獎勵!" : "Fight the Boss alongside other ninjas and gain generous rewards!") + "</font>"));
         }
         else
         {
            this["btnNs"].visible = false;
         }
         if(Boolean(Central.main.Features.FEATURE_LEVEL_CONTROL) && Central.main.getMainChar().getLevel() < 10)
         {
            this["btnBattle"].gotoAndStop(1);
            this["btnBattle"]["txt"].visible = false;
            this["btnBattle"]["woodMC"].visible = false;
            this["btnBattle"]["lockMc"].visible = false;
            this["btnBattle"]["buildingMC"].filters = [this.brightnessFilter];
            Central.main.showDynamicTooltip(this["btnBattle"]["clickMask"],String("<font size=\'16\'>" + String(Central.main.langLib.get(1525)).replace("[level]",10) + "</font>"));
         }
         else
         {
            this["btnBattle"]["lockMc"].visible = false;
            Central.main.initButton(this["btnBattle"],this.onClickBattle,ButtonData.BATTLE);
            Central.main.showDynamicTooltip(this["btnBattle"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1521) + "</font>"));
            this["btnBattle"]["buildingMC"].filters = null;
         }
         if(Central.main.getMainChar().getLevel() < Central.main.DISPLAY_LEVEL_LIMIT_BUILDING_HUNTING_HOUSE)
         {
            this["huntingHouseBtn"].visible = false;
         }
         else
         {
            this["huntingHouseBtn"].visible = true;
            if(Central.main.getMainChar().getLevel() >= 5 || Boolean(Central.main.Features.PANEL_TUTORIAL_2))
            {
               Central.main.initButton(this["huntingHouseBtn"],this.gotoHuntingHouse,ButtonData.HUNTING);
               Central.main.showDynamicTooltip(this["huntingHouseBtn"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1658)[19] + "</font>"));
               this["huntingHouseBtn"]["lockMc"].visible = false;
               this["huntingHouseBtn"]["buildingMC"].filters = null;
               this["huntingHouseBtn"]["woodMC"].visible = true;
               this["huntingHouseBtn"]["woodMC"].filters = null;
               this["huntingHouseBtn"]["txt"].visible = true;
               if(Boolean(Central.main.GetHuntingPassport) || Boolean(this.getObjLength(Central.main.dailyDragonHuntObject) > 0) && Boolean(Central.main.dailyDragonHuntObject.easter))
               {
                  this["huntingHouseBtn"]["HuntingPassportMc"].visible = true;
                  if(Boolean(Central.main.GetHuntingPassport) && (Boolean(this.getObjLength(Central.main.dailyDragonHuntObject) > 0) && Boolean(Central.main.dailyDragonHuntObject.easter.daily_login)))
                  {
                     this["huntingHouseBtn"]["HuntingPassportMc"].gotoAndPlay("kariDragon");
                  }
                  else if(Central.main.GetHuntingPassport)
                  {
                     this["huntingHouseBtn"]["HuntingPassportMc"].gotoAndPlay("kari");
                  }
                  else if(Central.main.dailyDragonHuntObject.easter.daily_login)
                  {
                     this["huntingHouseBtn"]["HuntingPassportMc"].gotoAndPlay("dragon");
                  }
               }
               else
               {
                  this["huntingHouseBtn"]["HuntingPassportMc"].visible = false;
               }
            }
            else
            {
               Central.main.disableButton(this["huntingHouseBtn"],this.gotoHuntingHouse,ButtonData.HUNTING);
               Central.main.showDynamicTooltip(this["huntingHouseBtn"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1526) + "</font>"));
               this["huntingHouseBtn"]["lockMc"].visible = true;
               this["huntingHouseBtn"]["buildingMC"].filters = [this.brightnessFilter];
               this["huntingHouseBtn"]["woodMC"].visible = true;
               this["huntingHouseBtn"]["woodMC"].filters = [this.dimFilter];
               this["huntingHouseBtn"]["txt"].visible = true;
               this["huntingHouseBtn"]["HuntingPassportMc"].visible = false;
            }
         }
         if(Central.main.getMainChar().getLevel() < Central.main.DISPLAY_LEVEL_LIMIT_BUILDING_TALENT || Central.main.getMainChar().getData(DBCharacterData.RANK) <= RankData.GENIN)
         {
            this["btnBloodlineShop"].visible = false;
         }
         else
         {
            this["btnBloodlineShop"].visible = true;
            if(!Central.main.Features.FEATURE_BLOODLINE)
            {
               this["btnBloodlineShop"].gotoAndStop(1);
               this["btnBloodlineShop"]["txt"].visible = false;
               this["btnBloodlineShop"]["woodMC"].visible = false;
               this["btnBloodlineShop"]["lockMc"].visible = false;
               this["btnBloodlineShop"]["buildingMC"].filters = null;
            }
            else if(int(Central.main.getMainChar().getData(DBCharacterData.RANK)) >= RankData.JOUNIN && Central.main.getMainChar().getLevel() >= 40)
            {
               Central.main.initButton(this["btnBloodlineShop"],this.gotoBloodlineShop,ButtonData.TALENT);
               Central.main.showDynamicTooltip(this["btnBloodlineShop"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1519) + "</font>"));
               this["btnBloodlineShop"]["buildingMC"].filters = null;
               this["btnBloodlineShop"]["lockMc"].visible = false;
               this["btnBloodlineShop"]["woodMC"].visible = true;
               this["btnBloodlineShop"]["woodMC"].filters = null;
            }
            else
            {
               Central.main.disableButton(this["btnBloodlineShop"],this.gotoBloodlineShop,ButtonData.TALENT);
               Central.main.showDynamicTooltip(this["btnBloodlineShop"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1528) + "</font>"));
               this["btnBloodlineShop"]["woodMC"].visible = true;
               this["btnBloodlineShop"]["lockMc"].visible = true;
               this["btnBloodlineShop"]["buildingMC"].filters = [this.brightnessFilter];
               this["btnBloodlineShop"]["woodMC"].filters = [this.dimFilter];
            }
         }
         if(Central.main.getMainChar().getLevel() < Central.main.DISPLAY_LEVEL_LIMIT_BUILDING_SENJUTSU_HILL || Central.main.getMainChar().getData(DBCharacterData.RANK) < RankData.TUTOR)
         {
            this["btnSenjutsuShop"].visible = false;
         }
         else
         {
            this["btnSenjutsuShop"].visible = true;
            if(int(Central.main.getMainChar().getData(DBCharacterData.RANK)) >= RankData.TUTOR && Central.main.getMainChar().getLevel() >= 80)
            {
               Central.main.initButton(this["btnSenjutsuShop"],this.onClickSenjutsuShop,ButtonData.SENJUTSU);
               Central.main.showDynamicTooltip(this["btnSenjutsuShop"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1866)[0] + "</font>"));
               this["btnSenjutsuShop"]["buildingMC"].filters = null;
               this["btnSenjutsuShop"]["lockMc"].visible = false;
               this["btnSenjutsuShop"]["ComingMc"].visible = false;
               this["btnSenjutsuShop"]["woodMC"].visible = true;
               this["btnSenjutsuShop"]["newMc"].visible = false;
               this["btnSenjutsuShop"]["woodMC"].filters = null;
            }
            else
            {
               Central.main.disableButton(this["btnSenjutsuShop"],this.onClickSenjutsuShop,ButtonData.SENJUTSU);
               Central.main.showDynamicTooltip(this["btnSenjutsuShop"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1866)[1] + "</font>"));
               this["btnSenjutsuShop"]["woodMC"].visible = true;
               this["btnSenjutsuShop"]["lockMc"].visible = true;
               this["btnSenjutsuShop"]["newMc"].visible = false;
               this["btnSenjutsuShop"]["ComingMc"].visible = false;
               trace(this["btnSenjutsuShop"]["buildingMC"]);
               this["btnSenjutsuShop"]["buildingMC"].filters = [this.brightnessFilter];
               this["btnSenjutsuShop"]["woodMC"].filters = [this.dimFilter];
            }
         }
         if(Central.main.getMainChar().getLevel() < Central.main.DISPLAY_LEVEL_LIMIT_BUILDING_PET_SHOP || Central.main.getMainChar().getData(DBCharacterData.RANK) <= RankData.GENIN)
         {
            this["petShopBtn"].visible = false;
         }
         else
         {
            this["petShopBtn"].visible = true;
            if(Boolean(Central.main.Features.FEATURE_LEVEL_CONTROL) && Boolean(Central.main.getMainChar().getLevel() < 20) && Central.main.getMainChar().getPetNum() == 0)
            {
               this["petShopBtn"].gotoAndStop(1);
               this["petShopBtn"]["txt"].visible = false;
               this["petShopBtn"]["woodMC"].visible = false;
               this["petShopBtn"]["lockMc"].visible = false;
               this["petShopBtn"]["buildingMC"].filters = [this.brightnessFilter];
               Central.main.showDynamicTooltip(this["petShopBtn"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1649)[50] + "</font>"));
            }
            else
            {
               this["petShopBtn"]["lockMc"].visible = false;
               Central.main.initButton(this["petShopBtn"],this.onClickPetShop,Central.main.langLib.get(1649)[48]);
               Central.main.showDynamicTooltip(this["petShopBtn"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1649)[50] + "</font>"));
               this["petShopBtn"]["buildingMC"].filters = null;
               this["petShopBtn"]["lockMc"].visible = false;
            }
         }
         if(Central.main.getMainChar().getLevel() < 10)
         {
            this["tradeHouseBtn"].visible = false;
         }
         else
         {
            this["tradeHouseBtn"].visible = true;
            this["tradeHouseBtn"]["ComingMc"].visible = false;
            this["tradeHouseBtn"]["lockMc"].visible = false;
            if(Boolean(Central.main.Features.FEATURE_LEVEL_CONTROL) && Central.main.getMainChar().getLevel() < 10)
            {
               this["tradeHouseBtn"].gotoAndStop(1);
               this["tradeHouseBtn"]["txt"].visible = false;
               this["tradeHouseBtn"]["woodMC"].visible = false;
               this["tradeHouseBtn"]["lockMc"].visible = false;
               this["tradeHouseBtn"]["buildingMC"].filters = [this.brightnessFilter];
               Central.main.showDynamicTooltip(this["tradeHouseBtn"]["clickMask"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "與其他忍者交易物品" : "Trade item(s) with other ninjas") + "</font>"));
            }
            else
            {
               this["tradeHouseBtn"]["lockMc"].visible = false;
               Central.main.initButton(this["tradeHouseBtn"],this.onClickTradeHouse,AppData.lang == AppData.ZH ? "市集" : "Market");
               Central.main.showDynamicTooltip(this["tradeHouseBtn"]["clickMask"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "與其他忍者交易物品" : "Trade item(s) with other ninjas") + "</font>"));
               this["tradeHouseBtn"]["buildingMC"].filters = null;
               this["tradeHouseBtn"]["lockMc"].visible = false;
            }
         }
         if(Central.main.Features.FEATURE_CLAN)
         {
            if(Central.main.ClanStatus > 0 || Central.main.getMainChar().getLevel() >= Central.main.DISPLAY_LEVEL_LIMIT_BUILDING_CLAN)
            {
               this["clanBtn"].visible = true;
               if(Central.main.getMainChar().getLevel() == Central.main.DISPLAY_LEVEL_LIMIT_BUILDING_CLAN)
               {
                  this["clanBtn"]["newMc"].visible = true;
               }
               else
               {
                  this["clanBtn"]["newMc"].visible = false;
               }
               if(Central.main.getMainChar().getLevel() >= 10 || Central.main.clanSeason < 48)
               {
                  Central.main.initButton(this["clanBtn"],this.onClickClan,ButtonData.CLAN);
                  Central.main.showDynamicTooltip(this["clanBtn"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1523) + "</font>"));
                  this["clanBtn"]["lockMc"].visible = false;
                  this["clanBtn"]["seasonMC"].visible = true;
                  this["clanBtn"]["buildingMC"].filters = null;
                  this["clanBtn"]["woodMC"].visible = true;
                  this["clanBtn"]["woodMC"].filters = null;
                  this["clanBtn"]["txt"].visible = true;
                  this["clanBtn"]["seasonMC"].visible = true;
               }
               else
               {
                  Central.main.disableButton(this["clanBtn"],this.onClickClan,ButtonData.CLAN);
                  Central.main.showDynamicTooltip(this["clanBtn"]["clickMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1525).replace("5","10") + "</font>"));
                  this["clanBtn"]["lockMc"].visible = true;
                  this["clanBtn"]["seasonMC"].visible = false;
                  this["clanBtn"]["buildingMC"].filters = [this.dimFilter];
                  this["clanBtn"]["woodMC"].visible = true;
                  this["clanBtn"]["woodMC"].filters = [this.dimFilter];
                  this["clanBtn"]["txt"].visible = true;
                  this["clanBtn"]["seasonMC"].visible = false;
               }
               _loc2_ = Central.main.clanSeason;
               _loc3_ = this["clanBtn"]["seasonMC"]["seasonNum"];
               _loc4_ = 0;
               while(_loc4_ < 3)
               {
                  _loc5_ = _loc2_.charAt(_loc4_);
                  _loc3_["digit_" + _loc4_].visible = true;
                  _loc3_["digit_" + _loc4_].gotoAndStop("d" + _loc5_);
                  _loc4_++;
               }
            }
            else
            {
               this["clanBtn"].visible = false;
            }
         }
         else
         {
            Central.main.disableButton(this["clanBtn"],this.onClickClan,ButtonData.CLAN);
            this["clanBtn"]["lockMc"].visible = false;
            this["clanBtn"]["seasonMC"].visible = false;
            this["clanBtn"]["woodMC"].visible = false;
            this["clanBtn"]["txt"].visible = false;
         }
         // GENJUTSU: the Crew building opens Ninja Sage's crew screens (Panel.gjCrew); shown above Lv20 as in 3.3
         if(Central.main.getMainChar().getLevel() > 20)
         {
            this["btnCrew"].visible = true;
            this["btnCrew"]["ComingMc"].visible = false;
            this["btnCrew"]["seasonMC"].visible = true;
            this["btnCrew"]["lockMc"].visible = false;
            this["btnCrew"]["newMc"].visible = false;
            Central.main.initButton(this["btnCrew"],this.onClickCrew,AppData.lang == AppData.ZH ? "軍團村莊" : "Crew");
            Central.main.showDynamicTooltip(this["btnCrew"]["clickMask"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "建立屬於自己的強大的忍者軍團" : "Develop your own Crew") + "</font>"));
            _loc6_ = Central.main.crewSeason;
            _loc7_ = this["btnCrew"]["seasonMC"]["seasonNum"];
            _loc4_ = 0;
            while(_loc4_ < _loc6_.length)
            {
               _loc8_ = _loc6_.charAt(_loc4_);
               _loc7_["digit_" + _loc4_].visible = true;
               _loc7_["digit_" + _loc4_].gotoAndStop("d" + _loc8_);
               _loc4_++;
            }
         }
         else
         {
            this["btnCrew"].visible = false;
         }
         if(AppData.lang == AppData.CN || AppData.lang == AppData.ZH)
         {
            this["btnMission"]["missionBtn1"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.KAGEROOM) + "</font>";
            this["btnMission"]["missionBtn2"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.KAGEROOM) + "</font>";
            this["btnAcademy"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.ACADEMY) + "</font>";
            this["btnShop"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.SHOP) + "</font>";
            this["btnTussaud"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.HEADQUARTERS) + "</font>";
            this["btnRecruitFriends"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.RECRUITFRIENDS) + "</font>";
            if(this["btnArena"].visible)
            {
               this["btnArena"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.ARENA) + "</font>";
            }
            if(this["btnBattle"].visible)
            {
               this["btnBattle"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.BATTLE) + "</font>";
            }
            if(this["huntingHouseBtn"].visible)
            {
               this["huntingHouseBtn"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.HUNTING) + "</font>";
            }
            if(this["btnBloodlineShop"].visible)
            {
               this["btnBloodlineShop"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.TALENT) + "</font>";
            }
            if(this["petShopBtn"].visible)
            {
               this["petShopBtn"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.get(1649)[48] + "</font>";
            }
            if(this["clanBtn"].visible)
            {
               this["clanBtn"]["txt"].htmlText = "<font size=\"18\">" + Central.main.langLib.btnTxt(ButtonData.CLAN) + "</font>";
            }
         }
         switch(Central.main.mainMapStatus)
         {
            case 0:
            case 2:
         }
         if(Central.main.getMainChar().gotrade == true)
         {
            Central.main.getMainChar().gotrade = false;
            this["tradeHouseMenu"].gotoAndStop(Timeline.SHOW);
         }
      }
      
      private function onplaybtn(param1:MouseEvent) : void
      {
         Out.debug(this,"onplaybtn");
         this["fireworkMc"].gotoAndPlay(2);
         this["playBtn1"].removeEventListener(MouseEvent.CLICK,this.onplaybtn);
         this["playBtn2"].removeEventListener(MouseEvent.CLICK,this.onplaybtn);
      }
      
      public function resetButton() : void
      {
         Out.debug(this,"resetButton");
         this["playBtn1"].addEventListener(MouseEvent.CLICK,this.onplaybtn);
         this["playBtn2"].addEventListener(MouseEvent.CLICK,this.onplaybtn);
      }
      
      private function onClickMission(param1:MouseEvent = null) : void
      {
         if(Central.main.Features.PANEL_TUTORIAL_2)
         {
            Central.main.tutorial.module.updateTutorial();
         }
         Central.main.tracking.trackBuildingSelect("KageRoom");
         if(Central.main.Features.PANEL_MISSION_1)
         {
            Central.panel.getInstance().show("mission");
         }
         else if(Central.main.Features.PANEL_MISSION_2)
         {
            Central.panel.getInstance().show("mission_2");
         }
      }
      
      private function onClickAcademy(param1:MouseEvent) : void
      {
         if(Central.main.Features.PANEL_TUTORIAL_2)
         {
            Central.main.tutorial.module.updateTutorial();
         }
         if(Central.main.Features.FEATURE_UPGRADE_SKILL)
         {
            this["academyMenu"].gotoAndStop(Timeline.SHOW);
         }
         else
         {
            Central.main.tracking.trackBuildingSelect("Academy");
            Central.panel.getInstance().show("academy");
         }
      }
      
      private function onClickRecruitFriends(param1:MouseEvent) : void
      {
         Central.main.tracking.trackBuildingSelect("RecruitFriend");
         if(Central.main.Features.PANEL_RECRUIT_FRIEND_1)
         {
            Central.panel.getInstance().show("recruit_friends");
         }
         else if(Central.main.Features.PANEL_RECRUIT_FRIEND_2)
         {
            Central.panel.getInstance().show("recruit_friends_2");
         }
      }
      
      private function gotoHuntingHouse(param1:MouseEvent) : void
      {
         this["HuntingHouseMenu"].gotoAndStop("show2");
      }
      
      private function gotoBloodlineShop(param1:MouseEvent) : void
      {
         Central.main.tracking.trackBuildingSelect("TalentShop");
         if(Central.main.paymentStatus)
         {
            Central.main.proc.showPaymentStatus();
         }
         else
         {
            Central.panel.getInstance().show("bloodline_shop");
         }
      }
      
      public function onClickPetShop(param1:MouseEvent) : void
      {
         if(AppData.type == AppData.YM)
         {
            Central.panel.getInstance().show("pet_shop");
         }
         else
         {
            this["petShopMenu"].gotoAndStop(Timeline.SHOW);
         }
      }
      
      public function onClickTradeHouse(param1:MouseEvent) : void
      {
         this["tradeHouseMenu"].gotoAndStop(Timeline.SHOW);
      }
      
      private function onClickClan(param1:MouseEvent) : void
      {
         Central.main.tracking.trackBuildingSelect("Clan");
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.getClanStatus",[Account.getAccountSessionKey()],this.getClanStatus);
      }
      
      private function getClanStatus(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         Central.main.ClanStatus = param1.clan_status;
         if(param1.result.account_locked)
         {
            Central.main.showOk(AppData.lang == AppData.ZH ? "你的帳號已被封鎖。你現在無法參與家族戰。" : "Your account has locked. You cannot join the clan now");
            return;
         }
         this.onShowClan();
      }
      
      private function onShowClan() : void
      {
         switch(AppData.type)
         {
            case AppData.RR:
            case AppData.YM:
               Central.main.showOk(Central.main.langLib.get(1466),new Function());
               break;
            default:
               switch(Central.main.ClanStatus)
               {
                  case 0:
                     // GENJUTSU: the classic clan panel (the 2017 clan village is not in this build)
                     Central.panel.getInstance().show("clan_panel");
                     break;
                  case 1:
                     Central.main.showOk(AppData.lang == AppData.ZH ? "家族戰現正進行結算，請耐心等候下一個季度開放。" : "The results are currently being calculated to determine our winners! Stay tuned for the next season update.");
               }
         }
      }
      
      private function onClickCrew(param1:MouseEvent) : void
      {
         if(Central.main.getMainChar().getLevel() < 40)
         {
            if(AppData.lang == AppData.ZH)
            {
               Central.main.showOk("等級40或以上開放");
            }
            else
            {
               Central.main.showOk("You have to be Lv40 or above to enter.");
            }
            return;
         }
         this.getCrewStatus();
      }
      
      private function getCrewStatus() : void
      {
         Central.main.amfClient.service("CrewService.getCrewOpen",[Central.main.account.getAccountSessionKey()],this.getCrewStatusRepsonse);
      }
      
      private function getCrewStatusRepsonse(param1:*) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.result.account_locked)
            {
               Central.main.showOk(AppData.lang == AppData.ZH ? "你的帳號已被封鎖。你現在無法參與軍團戰。" : "Your account has locked. You cannot join the crew war now.");
            }
            else if(!param1.result.crew_open)
            {
               Central.main.showOk(AppData.lang == AppData.ZH ? "軍團戰現正進行結算，請耐心等候下一個季度開放。" : "The results are currently being calculated to determine our winners! Stay tuned for the next season update.");
            }
            else
            {
               // GENJUTSU: Ninja Sage's crew screens (the 2015 tutorial popup is not in this build)
               Central.panel.gjCrew();
            }
            Central.main.hideAmfLoading();
         }
      }
      
      private function onClickTussaud(param1:MouseEvent) : void
      {
         this["styleMenu"].gotoAndStop(Timeline.SHOW);
      }
      
      public function onShowStyleMenu(param1:MovieClip) : void
      {
         var _loc2_:String = param1.name;
         var _loc3_:MovieClip = this[_loc2_];
         _loc3_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideArenaMenu);
         switch(_loc2_)
         {
            case "styleMenu":
               Central.main.initButton(_loc3_["achievementBtn"],this.onClickStyleMenu,Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT));
               Central.main.showDynamicTooltip(_loc3_["achievementBtn"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT) + "</font>"));
               Central.main.initButton(_loc3_["headBtn"],this.onClickStyleMenu,ButtonData.HEADQUARTERS);
               Central.main.showDynamicTooltip(_loc3_["headBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(694) + "</font>"));
               Central.main.initButton(_loc3_["tokenToGoldBtn"],this.onClickStyleMenu,AppData.lang == AppData.ZH ? "藍幣轉換金幣" : "Token Exchange Gold");
               Central.main.showDynamicTooltip(_loc3_["tokenToGoldBtn"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "藍幣轉換金幣" : "Token Exchange Gold") + "</font>"));
         }
      }
      
      private function onClickStyleMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "achievementBtn":
               Central.main.loadPopupPanel("achievement","ninjasaga.linkage.panel.Achievement");
               break;
            case "tokenToGoldBtn":
               Central.main.loadPopupPanel("popup_tokenbuygold","ninjasaga.linkage.TokenBuyGold");
               break;
            case "headBtn":
               Central.main.tracking.trackBuildingSelect("Headquarters-Headquarters");
               Central.panel.getInstance().show("ninja_association");
         }
      }
      
      private function onClickShop(param1:MouseEvent) : void
      {
         if(Central.main.getMainChar().getLevel() >= 10)
         {
            this["shopMenu"].gotoAndStop("showClanShop");
         }
         else
         {
            this["shopMenu"].gotoAndStop("show2");
         }
      }
      
      private function onClickArena(param1:MouseEvent) : void
      {
         this["arenaMenu"].gotoAndStop(Timeline.SHOW);
      }
      
      private function onClickPveSystem(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("Panel_PVE_2016");
      }
      
      public function onShowArenaMenu(param1:MovieClip) : void
      {
         var _loc2_:String = param1.name;
         var _loc3_:MovieClip = this[_loc2_];
         this.gjRankBar(false);
         _loc3_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideArenaMenu);
         switch(_loc2_)
         {
            case "arenaMenu":
               Central.main.initButton(_loc3_["challengeFriendBtn"],this.onClickArenaMenu,ButtonData.CHALLENGEFRIENDS);
               Central.main.showDynamicTooltip(_loc3_["challengeFriendBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(353) + "</font>"));
               if(Central.main.Features.FEATURE_PVP)
               {
                  if(Central.main.getMainChar().getLevel() >= 10)
                  {
                     _loc3_["newMc"].visible = false;
                     Central.main.initButton(_loc3_["pvpBtn"],this.onClickArenaMenu,ButtonData.LIVEPVP);
                     Central.main.showDynamicTooltip(_loc3_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(354) + "</font>"));
                     _loc3_["lockMc"].visible = false;
                     _loc3_["pvpBtn"].filters = null;
                  }
                  else
                  {
                     Central.main.disableButton(_loc3_["pvpBtn"],this.onClickArenaMenu,ButtonData.LIVEPVP);
                     Central.main.showDynamicTooltip(_loc3_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1525).replace("5",10) + "</font>"));
                     _loc3_["lockMc"].visible = true;
                     _loc3_["pvpBtn"].filters = [this.dimFilter];
                  }
               }
               else
               {
                  Central.main.disableButton(_loc3_["pvpBtn"],this.onClickArenaMenu,ButtonData.LIVEPVP);
                  Central.main.showDynamicTooltip(_loc3_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1466) + "</font>"));
                  _loc3_["lockMc"].visible = true;
                  _loc3_["pvpBtn"].filters = [this.dimFilter];
               }
               break;
            case "shopMenu":
               if(Central.main.Features.PANEL_TUTORIAL_2)
               {
                  Central.main.tutorial.module.updateTutorial();
               }
               Central.main.initButton(_loc3_["challengeFriendBtn"],this.onClickShopMenu,ButtonData.SHOP);
               Central.main.showDynamicTooltip(_loc3_["challengeFriendBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(692) + "</font>"));
               Central.main.initButton(_loc3_["fdshopBtn"],this.onClickShopMenu,Central.main.langLib.get(1587)[0]);
               Central.main.showDynamicTooltip(_loc3_["fdshopBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1587)[26] + "</font>"));
               Central.main.initButton(_loc3_["styleshopBtn"],this.onClickShopMenu,ButtonData.STYLESHOP);
               Central.main.showDynamicTooltip(_loc3_["styleshopBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(695) + "</font>"));
               Central.main.initButton(_loc3_["pvpshopBtn"],this.onClickShopMenu,AppData.lang == AppData.ZH ? "PvP商店" : "PvP Shop");
               Central.main.showDynamicTooltip(_loc3_["pvpshopBtn"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "PvP商店" : "PvP Shop") + "</font>"));
               if(Central.main.getMainChar().getLevel() >= 10)
               {
                  _loc3_["clanShopBtn"]["newMc"].visible = false;
                  Central.main.initButton(_loc3_["clanShopBtn"],this.onClickShopMenu,ButtonData.CLANSHOP);
                  Central.main.showDynamicTooltip(_loc3_["clanShopBtn"],String("<font size=\'16\'>" + ButtonData.CLANSHOP + "</font>"));
               }
               break;
            case "petShopMenu":
               Central.main.initButton(_loc3_["challengeFriendBtn"],this.onClickPetShopMenu,ButtonData.PETSHOP);
               Central.main.showDynamicTooltip(_loc3_["challengeFriendBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1649)[51] + "</font>"));
               Central.main.initButton(_loc3_["pvpBtn"],this.onClickPetShopMenu,Central.main.langLib.get(1649)[49]);
               Central.main.showDynamicTooltip(_loc3_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1649)[52] + "</font>"));
               Central.main.initButton(_loc3_["petCombineBtn"],this.onClickPetShopMenu,Central.main.langLib.get(1832)[0]);
               break;
            case "tradeHouseMenu":
               Central.main.initButton(_loc3_["applyTradingBtn"],this.onClickTradingMenu,AppData.lang == AppData.ZH ? "提交物品" : "Trade Item");
               Central.main.initButton(_loc3_["tradingListBtn"],this.onClickTradingMenu,AppData.lang == AppData.ZH ? "拍賣列表" : "Trading List");
               Central.main.initButton(_loc3_["yourTradingBtn"],this.onClickTradingMenu,AppData.lang == AppData.ZH ? "我的交易" : "My Transaction");
               Central.main.initButton(_loc3_["tokenStatusBtn"],this.onClickTradingMenu,AppData.lang == AppData.ZH ? "銀行" : "Bank");
               break;
            case "academyMenu":
               _loc3_["newMc"].visible = true;
               _loc3_["newMc2"].visible = false;
               Central.main.initButton(_loc3_["academyBtn"],this.onClickAcademyMenu,ButtonData.ACADEMY);
               Central.main.showDynamicTooltip(_loc3_["academyBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1632)[6] + "</font>"));
               Central.main.initButton(_loc3_["upgradeSkillBtn"],this.onClickAcademyMenu,Central.main.langLib.get(1632)[7]);
               Central.main.showDynamicTooltip(_loc3_["upgradeSkillBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1632)[8] + "</font>"));
               break;
            case "HuntingHouseMenu":
               if(Central.main.Features.PANEL_TUTORIAL_2)
               {
                  Central.main.tutorial.module.updateTutorial();
               }
               if(Central.main.getMainChar().getLevel() < 9)
               {
                  Central.main.disableButton(_loc3_["dragonHuntBtn"],this.onClickHuntingHouseMenu,Central.main.langLib.get(1805)[70]);
                  Central.main.disableButton(_loc3_["gashaponBtn"],this.onClickHuntingHouseMenu,Central.main.langLib.get(1805)[55]);
                  _loc3_["HuntingBossBtn"]["HuntingPassportMc"].visible = false;
                  _loc3_["dragonHuntBtn"]["dailyDragonHuntMc"].visible = false;
                  _loc3_["dragonHuntBtn"]["lockMc"].visible = true;
                  _loc3_["gashaponBtn"]["lockMc"].visible = true;
                  _loc3_["gashaponBtn"]["lockMc"].visible = true;
                  _loc3_["dragonHuntBtn"].filters = [this.dimFilter];
                  _loc3_["gashaponBtn"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc3_["dragonHuntBtn"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "你的等級需要10或以上才能進入" : "You have to be Level 10+ to access.") + "</font>"));
                  Central.main.showDynamicTooltip(_loc3_["gashaponBtn"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "你的等級需要10或以上才能進入" : "You have to be Level 10+ to access.") + "</font>"));
               }
               else
               {
                  Central.main.initButton(_loc3_["dragonHuntBtn"],this.onClickHuntingHouseMenu,Central.main.langLib.get(1805)[70]);
                  Central.main.initButton(_loc3_["gashaponBtn"],this.onClickHuntingHouseMenu,Central.main.langLib.get(1805)[55]);
                  _loc3_["dragonHuntBtn"]["lockMc"].visible = false;
                  _loc3_["gashaponBtn"]["lockMc"].visible = false;
                  _loc3_["dragonHuntBtn"].filters = null;
                  _loc3_["gashaponBtn"].filters = null;
                  Central.main.showDynamicTooltip(_loc3_["dragonHuntBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1805)[69] + "</font>"));
                  Central.main.showDynamicTooltip(_loc3_["gashaponBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1805)[55] + "</font>"));
                  if(Central.main.GetHuntingPassport)
                  {
                     _loc3_["HuntingBossBtn"]["HuntingPassportMc"].visible = true;
                  }
                  else
                  {
                     _loc3_["HuntingBossBtn"]["HuntingPassportMc"].visible = false;
                  }
                  if(this.getObjLength(Central.main.dailyDragonHuntObject) > 0 && Boolean(Central.main.dailyDragonHuntObject.easter.daily_login))
                  {
                     _loc3_["dragonHuntBtn"]["dailyDragonHuntMc"].visible = true;
                  }
                  else
                  {
                     _loc3_["dragonHuntBtn"]["dailyDragonHuntMc"].visible = false;
                  }
               }
               Central.main.initButton(_loc3_["HuntingBossBtn"],this.onClickHuntingHouseMenu,ButtonData.HUNTING);
               Central.main.initButton(_loc3_["oldHuntingBossBtn"],this.onClickHuntingHouseMenu,AppData.lang == AppData.ZH ? "幻獸莊園" : "Eudemon Garden");
               Central.main.showDynamicTooltip(_loc3_["HuntingBossBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1658)[22] + "</font>"));
               Central.main.showDynamicTooltip(_loc3_["oldHuntingBossBtn"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "充滿奇幻生物的危險庭園﹐請勿胡亂接近。成功狩獵其中怪物的話有機會獲得珍貴物品。" : "A dangerous garden filled with powerful creatures. Get valuable items by defeating the monsters inside.") + "</font>"));
               Central.main.initButton(_loc3_["ForgePanelBtn"],this.onClickHuntingHouseMenu,Central.main.langLib.get(1658)[23]);
               Central.main.showDynamicTooltip(_loc3_["ForgePanelBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1658)[24] + "</font>"));
               break;
            case "senjutsuShopMenu":
               this.initSenjutsuHillButton();
         }
      }
      
      public function initSenjutsuHillButton() : void
      {
         var _loc1_:MovieClip = this["senjutsuShopMenu"];
         if(_loc1_.currentFrameLabel == Timeline.SHOW)
         {
            Central.main.initButton(_loc1_["btnModeSelection"],this.onClickSenjutsuShopMenu,Central.main.langLib.get(1866)[2]);
            if(Central.main.senjutsuSystem > 1)
            {
               _loc1_["btnSenjutsuShop"].filters = null;
               Central.main.initButton(_loc1_["btnSenjutsuShop"],this.onClickSenjutsuShopMenu,Central.main.langLib.get(1866)[3]);
            }
            else
            {
               _loc1_["btnSenjutsuShop"].filters = [this.dimFilter];
               Central.main.disableButton(_loc1_["btnSenjutsuShop"],this.onClickSenjutsuShopMenu,Central.main.langLib.get(1866)[3]);
            }
            _loc1_["btnSenjutsuEquipment"]["newMc"].visible = false;
            Central.main.initButton(_loc1_["btnSenjutsuEquipment"],this.onClickSenjutsuShopMenu,Central.main.langLib.get(1866)[4]);
         }
      }
      
      private function onClickSenjutsuShop(param1:MouseEvent) : void
      {
         Central.main.tracking.trackBuildingSelect("showSenjutsuShopMenu");
         this["senjutsuShopMenu"].gotoAndStop(Timeline.SHOW);
      }
      
      private function onClickSenjutsuShopMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnModeSelection":
               Central.main.tracking.trackBuildingSelect("Senjutsu-ModeSelection");
               Central.panel.getInstance().show("Panel_2015_Sage_Shop");
               break;
            case "btnSenjutsuShop":
               Central.main.tracking.trackBuildingSelect("Senjutsu-SenjutsuShop");
               Central.panel.getInstance().show("Panel_2015_Sage_Profile");
               break;
            case "btnSenjutsuEquipment":
               Central.main.tracking.trackBuildingSelect("Senjutsu-SenjutsuEquipment");
               Central.panel.getInstance().show("Panel_2014_Sage_Profile","install_toad_snake");
         }
         this["senjutsuShopMenu"].gotoAndStop(Timeline.IDLE);
      }
      
      private function onClickArenaMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "challengeFriendBtn":
               Central.main.tracking.trackBuildingSelect("Arena-ChallengeFriends");
               if(Central.main.Features.PANEL_CHALLENGE_FD_1)
               {
                  Central.panel.getInstance().show("challenge_friend");
               }
               else if(Central.main.Features.PANEL_CHALLENGE_FD_2)
               {
                  Central.main.loadPopupPanel("challenge_friend_2","ninjasaga.linkage.ChallengeFriend_2");
               }
               break;
            case "pvpBtn":
               Central.main.enterPvpFromMap = true;
               Out.debug("","MapBase > Central.main.enterPvpFromMap = " + Central.main.enterPvpFromMap);
               this.gotoPvpPannel();
         }
         this.hideArenaMenu();
      }
      
      private function gotoPvpPannel() : void
      {
         Central.main.tracking.trackBuildingSelect("Arena-LivePvP");
         if(Central.main.Features.FEATURE_PVP)
         {
            if(Central.main.getMainChar().getLevel() >= 5)
            {
               Central.main.tracking.trackBuildingSelect("Arena-LivePvP-Exact");
               Central.main.proc.streamStartEvents();
               Central.main.openArenaAfterTimetable = false;
               Central.panel.getInstance().show("arena");
            }
            else
            {
               Central.panel.getInstance().show("arena_coming_soon");
            }
         }
         else
         {
            Central.panel.getInstance().show("arena_coming_soon");
         }
      }
      
      private function loadPvpTimetable() : void
      {
         Central.main.openArenaAfterTimetable = true;
         Central.main.loadPopupPanel("pvp_timetable","ninjasaga.linkage.PVPTimetable");
      }
      
      private function onClickShopMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "challengeFriendBtn":
               if(Central.main.Features.PANEL_TUTORIAL_2)
               {
                  Central.main.tutorial.module.updateTutorial();
               }
               Central.main.tracking.trackBuildingSelect("Shop-Shop");
               Central.panel.getInstance().show("shop_new");
               break;
            case "fdshopBtn":
               Central.main.tracking.trackBuildingSelect("InviteReward");
               Central.panel.getInstance().show("invitFrdPanel");
               break;
            case "styleshopBtn":
               Central.main.tracking.trackBuildingSelect("Headquarters-Style Shop");
               Central.panel.getInstance().show("style_shop");
               break;
            case "clanShopBtn":
               Central.main.tracking.trackBuildingSelect("Clan Shop");
               Central.panel.getInstance().show("clan_shop");
               break;
            case "pvpshopBtn":
               Central.main.tracking.trackBuildingSelect("PVP Shop");
               Central.panel.getInstance().show("pvp_shop");
               break;
            case "crewShopBtn":
               Central.panel.getInstance().show("crew_shop");
         }
         this.hideArenaMenu();
      }
      
      private function onClickPetShopMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "challengeFriendBtn":
               Central.main.tracking.trackBuildingSelect("PetShop");
               Central.panel.getInstance().show("pet_shop");
               break;
            case "pvpBtn":
               Central.main.tracking.trackBuildingSelect("PetVilla");
               Central.panel.getInstance().show("pet_hotel");
               break;
            case "petCombineBtn":
               Central.main.tracking.trackBuildingSelect("PetCombine");
               // GENJUTSU: 3.3's Easter 2014 combination popup is not in this build: Ninja Sage's
               // PetCombination screen on 3.3's dragon data (Panel.gjNsPetCombo)
               Central.panel.gjNsPetCombo();
         }
         this.hideArenaMenu();
      }
      
      private function onClickTradingMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "applyTradingBtn":
               Central.panel.getInstance().show("Panel_apply_trade");
               break;
            case "tradingListBtn":
               Central.panel.getInstance().show("Panel_trading_list");
               break;
            case "yourTradingBtn":
               Central.panel.getInstance().show("Panel_your_trading");
               break;
            case "tokenStatusBtn":
               Central.panel.getInstance().show("Panel_tokenBank");
         }
         this.hideArenaMenu();
      }
      
      private function onClickAcademyMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "academyBtn":
               Central.main.tracking.trackBuildingSelect("Academy");
               Central.panel.getInstance().show("academy");
               break;
            case "upgradeSkillBtn":
               Central.main.tracking.trackBuildingSelect("AdvancedAcademy");
               Central.panel.getInstance().show("upgrade_skill");
         }
         this.hideArenaMenu();
      }
      
      private function onClickHuntingHouseMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "HuntingBossBtn":
               if(Central.main.Features.PANEL_TUTORIAL_2)
               {
                  Central.main.tutorial.module.updateTutorial();
               }
               Central.main.tracking.trackBuildingSelect("HuntingHouse");
               if(Central.main.Features.PANEL_HUNTING_HOUSE_2)
               {
                  Central.panel.getInstance().show("hunting_house2");
               }
               else
               {
                  Central.panel.getInstance().show("hunting_house");
               }
               break;
            case "ForgePanelBtn":
               Central.main.tracking.trackBuildingSelect("MaterialHouse");
               if(Central.main.Features.PANEL_TUTORIAL_2)
               {
                  Central.main.tutorial.module.updateTutorial();
               }
               Central.panel.getInstance().show("material_house");
               break;
            case "ExchangePanelBtn":
               Central.main.loadPopupPanel("popup_material_exchange","ninjasaga.linkage.MaterialExchange");
               break;
            case "dragonHuntBtn":
               // GENJUTSU: Ninja Sage's Dragon Hunt screen (Panel.gjNsDragon), on 3.3's own dragons
               Central.panel.gjNsDragon();
               break;
            case "gashaponBtn":
               // GENJUTSU: Ninja Sage's Dragon Gacha screen (Panel.gjNsDragonGacha)
               Central.panel.gjNsDragonGacha();
               break;
            case "oldHuntingBossBtn":
               Central.panel.getInstance().show("hunting_house");
         }
         this.hideArenaMenu();
      }
      
      private function hideArenaMenu(param1:MouseEvent = null) : void
      {
         this["arenaMenu"].gotoAndStop(Timeline.IDLE);
         this["shopMenu"].gotoAndStop(Timeline.IDLE);
         this["styleMenu"].gotoAndStop(Timeline.IDLE);
         this["petShopMenu"].gotoAndStop(Timeline.IDLE);
         this["tradeHouseMenu"].gotoAndStop(Timeline.IDLE);
         this["academyMenu"].gotoAndStop(Timeline.IDLE);
         this["HuntingHouseMenu"].gotoAndStop(Timeline.IDLE);
         this["senjutsuShopMenu"].gotoAndStop(Timeline.IDLE);
         this.gjRankBar(true);
      }

      // GENJUTSU: the HUD's rank bar (MapMenu lvStatusBar: "10 Lv to go" up to Jounin) covers the
      // building menus' close button; it is hidden while a menu is open and shown again by the game
      // (Main.updateLvStatusBar) when the menu closes
      private function gjRankBar(param1:Boolean) : void
      {
         try
         {
            if(param1)
            {
               Central.main.updateLvStatusBar();
            }
            else if(Central.main.mapMenu != null && Central.main.mapMenu["lvStatusBar"] != null)
            {
               Central.main.mapMenu["lvStatusBar"].visible = false;
            }
         }
         catch(e:Error)
         {
         }
      }
      
      private function onClickBattle(param1:MouseEvent) : void
      {
         this["battleMenu"].gotoAndStop(Timeline.SHOW);
      }
      
      public function onShowBattleMenu() : void
      {
         var _loc1_:MovieClip = this["battleMenu"];
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideBattleMenu);
         Central.main.initButton(_loc1_["missionBtn"],this.onClickBattleMenu,ButtonData.KAGEROOM);
         Central.main.showDynamicTooltip(_loc1_["missionBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(311) + "</font>"));
         Central.main.initButton(_loc1_["challengeFriendBtn"],this.onClickBattleMenu,ButtonData.CHALLENGEFRIENDS);
         Central.main.showDynamicTooltip(_loc1_["challengeFriendBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(353) + "</font>"));
         if(Central.main.Features.FEATURE_PVP)
         {
            if(Central.main.getMainChar().getLevel() >= 10)
            {
               Central.main.initButton(_loc1_["pvpBtn"],this.onClickBattleMenu,ButtonData.LIVEPVP);
               Central.main.showDynamicTooltip(_loc1_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(354) + "</font>"));
               _loc1_["lockMc"].visible = false;
               _loc1_["pvpBtn"].filters = null;
            }
            else
            {
               Central.main.disableButton(_loc1_["pvpBtn"],this.onClickBattleMenu,ButtonData.LIVEPVP);
               Central.main.showDynamicTooltip(_loc1_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1525).replace("5",10) + "</font>"));
               _loc1_["lockMc"].visible = true;
               _loc1_["pvpBtn"].filters = [this.dimFilter];
            }
         }
         else
         {
            Central.main.disableButton(_loc1_["pvpBtn"],this.onClickBattleMenu,ButtonData.LIVEPVP);
            Central.main.showDynamicTooltip(_loc1_["pvpBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1466) + "</font>"));
            _loc1_["lockMc"].visible = true;
            _loc1_["pvpBtn"].filters = [this.dimFilter];
         }
      }
      
      private function onClickBattleMenu(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "missionBtn":
               Central.main.tracking.trackBuildingSelect("Battle-Mission");
               if(Central.main.Features.PANEL_MISSION_1)
               {
                  Central.panel.getInstance().show("mission");
               }
               else if(Central.main.Features.PANEL_MISSION_2)
               {
                  Central.panel.getInstance().show("mission_2");
               }
               break;
            case "challengeFriendBtn":
               Central.main.tracking.trackBuildingSelect("Battle-ChallengeFriends");
               if(Central.main.Features.PANEL_CHALLENGE_FD_1)
               {
                  Central.panel.getInstance().show("challenge_friend");
               }
               else if(Central.main.Features.PANEL_CHALLENGE_FD_2)
               {
                  Central.main.loadPopupPanel("challenge_friend_2","ninjasaga.linkage.ChallengeFriend_2");
               }
               break;
            case "pvpBtn":
               Central.main.enterPvpFromMap = true;
               Out.debug("","MapBase > Central.main.enterPvpFromMap = " + Central.main.enterPvpFromMap);
               this.gotoPvpPannel();
         }
      }
      
      private function hideBattleMenu(param1:MouseEvent) : void
      {
         this["battleMenu"].gotoAndStop(Timeline.IDLE);
      }
      
      private function getObjLength(param1:Object) : uint
      {
         var _loc3_:* = undefined;
         var _loc2_:uint = 0;
         for(_loc3_ in param1)
         {
            _loc2_++;
         }
         return _loc2_;
      }
      
      private function eTimer(param1:TimerEvent) : void
      {
         var _loc2_:MovieClip = this["btnMission"];
         if(Central.main.isDoubleXP() > 0)
         {
            _loc2_["doubleXPMC"].visible = true;
            _loc2_["doubleXPTimeMc"].visible = true;
            _loc2_["doubleXPTimeMc"]["txt"].text = this.showTime(Central.main.isDoubleXP());
         }
         else if(Central.main.isDoubleXP() < 0)
         {
            _loc2_["doubleXPMC"].visible = false;
            _loc2_["doubleXPTimeMc"].visible = false;
         }
      }
      
      private function showTime(param1:int) : String
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = "";
         _loc2_ = Central.main.isDoubleXP() / 3600;
         _loc3_ = (Central.main.isDoubleXP() - _loc2_ * 3600) / 60;
         _loc4_ = Central.main.isDoubleXP() - _loc2_ * 3600 - _loc3_ * 60;
         if(_loc2_ < 10)
         {
            _loc5_ = "0" + String(_loc2_) + ":";
         }
         else
         {
            _loc5_ = String(_loc2_) + ":";
         }
         if(_loc3_ < 10)
         {
            _loc5_ = _loc5_ + "0" + String(_loc3_) + ":";
         }
         else
         {
            _loc5_ = _loc5_ + String(_loc3_) + ":";
         }
         if(_loc4_ < 10)
         {
            _loc5_ = _loc5_ + "0" + String(_loc4_);
         }
         else
         {
            _loc5_ += String(_loc4_);
         }
         return _loc5_;
      }
   }
}

