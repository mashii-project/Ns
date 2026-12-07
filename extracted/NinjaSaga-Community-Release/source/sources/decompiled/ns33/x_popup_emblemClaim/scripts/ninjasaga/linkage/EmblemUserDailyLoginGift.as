package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol143")]
   public class EmblemUserDailyLoginGift extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array = [];
      
      private var tokenNum:int = 10;
      
      private var claimType:String = "";
      
      private const CLAIM_LEVEL_LIMIT:int = 80;
      
      public function EmblemUserDailyLoginGift()
      {
         addFrameScript(0,this.frame1,8,this.frame9,12,this.frame13,28,this.frame29);
         super();
         if(Central.main.isTrailEmblem)
         {
            this.tokenNum = 5;
         }
         this.langArr = Central.main.langLib.get(1634);
      }
      
      public function show() : void
      {
         Out.debug(this,"show ");
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         var evt:MouseEvent = param1;
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"Close_EmblemBonus");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.removeEventPopupPanel();
         Central.main.proc.streamStartEvents();
      }
      
      public function onExit() : void
      {
      }
      
      public function onShow(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["titleTxt"].text = this.langArr[0];
         param1["subTitleTxt"].text = this.langArr[1];
         Central.main.initButton(param1["convertBtn"],this.showPaymentGateway,ButtonData.BUYGOLD);
         Central.main.initButton(param1["getMoreBtn"],this.showPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(param1["claimBtn"],this.upgrade,ButtonData.UPGRADE);
         param1["dailyTxt"].text = this.langArr[38];
         param1["oneTimeTxt"].text = this.langArr[39];
         this.updatePanel();
         this.updateGoldDisplay();
      }
      
      private function upgrade(param1:MouseEvent) : void
      {
         Central.main.loadPopupPanel("popup_newemblem","ninjasaga.linkage.EmblemClaimChange");
      }
      
      private function updatePanel() : void
      {
         var _loc1_:MovieClip = this["panel"];
         _loc1_["tab1"]["titleTxt1"].text = this.langArr[2];
         _loc1_["tab1"]["titleTxt2"].text = "";
         _loc1_["tab1"]["tokenIcon"]["txt"].text = this.tokenNum;
         _loc1_["tab1"]["oneYearTokenIcon"]["tokenTxt"].text = this.tokenNum * 365;
         _loc1_["tab1"]["oneYearTokenIcon"]["titleTxt"].text = this.langArr[4];
         _loc1_["tab1"]["oneYearTokenIcon"]["skillTxt"].text = "";
         _loc1_["tab1"]["oneYearTokenIcon"]["skillTxt"].visible = false;
         _loc1_["tab1"]["oneYearTokenIcon"]["levelTxt"].text = "";
         _loc1_["tab1"]["oneYearTokenIcon"]["levelTxt"].visible = false;
         _loc1_["tab1"]["oneYearTokenIcon"]["levelLimitTxt"].visible = false;
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            _loc1_["tab1"]["upgradeBtn"].visible = false;
            Central.main.disableButton(_loc1_["tab1"]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
            if(Central.main.premium_daily_token)
            {
               _loc1_["tab1"]["comebackTxt"].text = "";
               _loc1_["tab1"]["claimBtn"].visible = true;
               Central.main.initButton(_loc1_["tab1"]["claimBtn"],this.gotoClaimGift,ButtonData.CLAIM);
            }
            else
            {
               _loc1_["tab1"]["comebackTxt"].text = this.langArr[5];
               _loc1_["tab1"]["claimBtn"].visible = false;
               Central.main.disableButton(_loc1_["tab1"]["claimBtn"],this.gotoClaimGift,ButtonData.CLAIM);
            }
         }
         else
         {
            _loc1_["tab1"]["comebackTxt"].text = "";
            _loc1_["tab1"]["claimBtn"].visible = false;
            Central.main.disableButton(_loc1_["tab1"]["claimBtn"],this.gotoClaimGift,ButtonData.CLAIM);
            _loc1_["tab1"]["upgradeBtn"].visible = true;
            Central.main.initButton(_loc1_["tab1"]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
         }
         _loc1_["tab2"].gotoAndStop("skill");
         _loc1_["tab2"]["titleTxt1"].text = this.langArr[2];
         _loc1_["tab2"]["titleTxt2"].text = "";
         _loc1_["tab2"]["oneYearTokenIcon"]["tokenTxt"].text = "";
         _loc1_["tab2"]["oneYearTokenIcon"]["tokenTxt"].visible = false;
         _loc1_["tab2"]["oneYearTokenIcon"]["icon"].visible = false;
         _loc1_["tab2"]["oneYearTokenIcon"]["skillTxt"].text = this.langArr[26];
         _loc1_["tab2"]["oneYearTokenIcon"]["titleTxt"].text = this.langArr[27];
         _loc1_["tab2"]["oneYearTokenIcon"]["levelTxt"].text = "";
         _loc1_["tab2"]["oneYearTokenIcon"]["levelTxt"].visible = false;
         _loc1_["tab2"]["oneYearTokenIcon"]["levelLimitTxt"].visible = false;
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            _loc1_["tab2"]["upgradeBtn"].visible = false;
            Central.main.disableButton(_loc1_["tab2"]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
            _loc1_["tab2"]["comebackTxt"].text = "";
            _loc1_["tab2"]["claimBtn"].visible = true;
            Central.main.initButton(_loc1_["tab2"]["claimBtn"],this.gotoClaimSkillPanel,ButtonData.USE);
         }
         else
         {
            _loc1_["tab2"]["comebackTxt"].text = "";
            _loc1_["tab2"]["claimBtn"].visible = true;
            Central.main.initButton(_loc1_["tab2"]["claimBtn"],this.gotoClaimSkillPanel,ButtonData.USE);
            _loc1_["tab2"]["upgradeBtn"].visible = false;
            Central.main.disableButton(_loc1_["tab2"]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
         }
         _loc1_["tab3"].gotoAndStop("level");
         _loc1_["tab3"]["titleTxt1"].text = this.langArr[2];
         _loc1_["tab3"]["titleTxt2"].text = "";
         _loc1_["tab3"]["oneYearTokenIcon"]["tokenTxt"].text = "";
         _loc1_["tab3"]["oneYearTokenIcon"]["tokenTxt"].visible = false;
         _loc1_["tab3"]["oneYearTokenIcon"]["icon"].visible = false;
         _loc1_["tab3"]["oneYearTokenIcon"]["skillTxt"].text = "";
         _loc1_["tab3"]["oneYearTokenIcon"]["skillTxt"].visible = false;
         _loc1_["tab3"]["oneYearTokenIcon"]["titleTxt"].text = "";
         _loc1_["tab3"]["oneYearTokenIcon"]["titleTxt"].visible = false;
         _loc1_["tab3"]["oneYearTokenIcon"]["levelTxt"].text = this.langArr[32];
         _loc1_["tab3"]["oneYearTokenIcon"]["levelLimitTxt"].text = this.langArr[41];
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            _loc1_["tab3"]["upgradeBtn"].visible = false;
            Central.main.disableButton(_loc1_["tab3"]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
            if(Central.main.premium_claim_level)
            {
               if(Central.main.getMainChar().isLevelCap())
               {
                  _loc1_["tab3"]["comebackTxt"].text = this.langArr[31];
                  _loc1_["tab3"]["claimBtn"].visible = false;
                  Central.main.disableButton(_loc1_["tab3"]["claimBtn"],this.gotoClaimLevel,ButtonData.CLAIM);
               }
               else if(Central.main.getMainChar().getLevel() < this.CLAIM_LEVEL_LIMIT)
               {
                  _loc1_["tab3"]["comebackTxt"].text = "";
                  _loc1_["tab3"]["claimBtn"].visible = true;
                  Central.main.initButton(_loc1_["tab3"]["claimBtn"],this.gotoClaimLevel,ButtonData.CLAIM);
               }
               else
               {
                  _loc1_["tab3"]["comebackTxt"].text = this.langArr[42];
                  _loc1_["tab3"]["claimBtn"].visible = false;
                  Central.main.disableButton(_loc1_["tab3"]["claimBtn"],this.gotoClaimLevel,ButtonData.CLAIM);
               }
            }
            else
            {
               _loc1_["tab3"]["comebackTxt"].text = this.langArr[33];
               _loc1_["tab3"]["claimBtn"].visible = false;
               Central.main.disableButton(_loc1_["tab3"]["claimBtn"],this.gotoClaimLevel,ButtonData.CLAIM);
            }
         }
         else
         {
            _loc1_["tab3"]["comebackTxt"].text = "";
            _loc1_["tab3"]["claimBtn"].visible = false;
            Central.main.disableButton(_loc1_["tab3"]["claimBtn"],this.gotoClaimLevel,ButtonData.CLAIM);
            _loc1_["tab3"]["upgradeBtn"].visible = true;
            Central.main.initButton(_loc1_["tab3"]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
         }
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.parent.name)
         {
            case "tab1":
               Central.main.showUpgradeAccount(this.langArr[8],"CreateChar");
               break;
            case "tab3":
               Central.main.showUpgradeAccount(this.langArr[30],"CreateChar");
         }
      }
      
      private function gotoClaimLevel(param1:MouseEvent) : void
      {
         this.claimType = "level";
         var _loc2_:MovieClip = this["panel"]["popupConfirmMc"];
         _loc2_.gotoAndPlay("show");
      }
      
      private function gotoClaimSkill(param1:MouseEvent) : void
      {
         this.claimType = "skill";
         var _loc2_:MovieClip = this["panel"]["popupConfirmMc"];
         _loc2_.gotoAndPlay("show");
      }
      
      private function gotoClaimSkillPanel(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"EmblemBonus_Skill");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         Central.main.loadPopupPanel("popup_claimSkill","ninjasaga.linkage.EmblemUserSkillSet");
      }
      
      private function gotoClaimGift(param1:MouseEvent) : void
      {
         this.confirmClaimGift(param1);
      }
      
      public function onConfirmClaimGift(param1:MovieClip) : void
      {
         switch(this.claimType)
         {
            case "skill":
               param1["panel"]["noticeTxt"].text = String(this.langArr[11]).replace("[playername]",Central.main.getMainChar().getCharacterName());
               Central.main.initButton(param1["panel"]["okMc"],this.confirmClaimSkill,ButtonData.ACCEPT);
               break;
            case "level":
               param1["panel"]["noticeTxt"].text = String(this.langArr[34]).replace("[playername]",Central.main.getMainChar().getCharacterName());
               Central.main.initButton(param1["panel"]["okMc"],this.confirmClaimLevel,ButtonData.ACCEPT);
         }
         Central.main.initButton(param1["panel"]["btnClose"],this.hideConfirmClaimGift,ButtonData.BACK);
      }
      
      public function onShowIconTooltip(param1:MovieClip) : void
      {
         Central.main.showDynamicTooltip(param1["Icon"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item503") + "</font>"),true);
      }
      
      private function confirmClaimLevel(param1:MouseEvent) : void
      {
         this.hideConfirmClaimGift();
         var _loc2_:String = "claim";
         Central.main.showAmfLoading();
         if(Central.main.premium_claim_level)
         {
            Central.main.amfClient.service("CharacterDAO.claimLevelUp",[Central.main.account.getAccountSessionKey(),"claim",Central.main.getHash(String(_loc2_))],this.claimLevelResponse);
         }
      }
      
      private function claimLevelResponse(param1:Object) : void
      {
         var response:Object = param1;
         var isLvup:Boolean = false;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.premium_claim_level = false;
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_EMBLEM_DAILY,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_EMBLEM_DAILY_LEVEL_UP);
            try
            {
               if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
               {
                  Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"EmblemBonus_Level");
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
            }
            isLvup = false;
            isLvup = Boolean(Central.main.getMainChar().updateXP(response.xp_reward,false));
            if(isLvup)
            {
               Central.main.showLevelUp();
               Central.main.updateLvStatusBar();
               Central.main.initMapButtons();
            }
            this.updatePanel();
         }
      }
      
      private function confirmClaimSkill(param1:MouseEvent) : void
      {
         this.hideConfirmClaimGift();
         Central.main.showAmfLoading();
         if(Central.main.premium_claim_skill_set)
         {
            Central.main.amfClient.service("SpecialReward.premiumClaimSkillSet",[Central.main.account.getAccountSessionKey()],this.claimSkillResponse);
         }
      }
      
      private function claimSkillResponse(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.premium_claim_skill_set = false;
            _loc2_ = this["panel"]["popUpGetReward"];
            _loc2_.gotoAndPlay("show");
            this.updatePanel();
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_EMBLEM_DAILY,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_EMBLEM_DAILY_BOOK);
         }
      }
      
      public function onShowGetReward(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         var _loc3_:MovieClip = param1["panelMC"];
         var _loc4_:MovieClip = new MovieClip();
         var _loc5_:String = "";
         var _loc6_:String = "";
         _loc4_ = Central.main.getLib("wisdomScroll");
         GF.removeAllChild(_loc3_["rewardIcon"]["iconHolder"]);
         _loc3_["rewardIcon"]["iconHolder"].addChild(_loc4_);
         Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,"item503");
         _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item503");
         _loc2_ = Central.main.ESSENCE_DATA.find("item503");
         if(_loc2_)
         {
            _loc6_ = _loc2_.name;
         }
         Central.main.showDynamicTooltip(_loc3_["rewardIcon"],String("<font size=\'16\'>" + _loc5_ + "</font>"),true);
         _loc3_["titleTxt"].text = this.langArr[12];
         _loc3_["subTitleTxt"].text = this.langArr[13];
         Central.main.initButton(_loc3_["btnOk"],this.exitGetReward,ButtonData.OK);
      }
      
      private function exitGetReward(param1:MouseEvent = null) : void
      {
         this["panel"]["popUpGetReward"].gotoAndPlay(Timeline.EXIT);
         Central.main.loadPopupPanel("popup_claimSkill","ninjasaga.linkage.EmblemUserSkillSet");
      }
      
      private function confirmClaimGift(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         if(Central.main.premium_daily_token)
         {
            Central.main.amfClient.service("SpecialReward.premiumDailyToken",[Central.main.account.getAccountSessionKey()],this.claimGiftResponse);
         }
      }
      
      private function hideConfirmClaimGift(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["panel"]["popupConfirmMc"];
         _loc2_.gotoAndPlay("exit");
      }
      
      private function claimGiftResponse(param1:Object) : void
      {
         var response:Object = param1;
         var mc:MovieClip = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            mc = this["panel"];
            mc["tokenAni"].gotoAndPlay("show");
            mc["btnClose"].removeEventListener(MouseEvent.CLICK,this.hide);
            Central.main.account.balance = Central.main.account.getAccountBalance() + this.tokenNum;
            Central.main.premium_daily_token = false;
            this.updatePanel();
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_TOKEN_SOURCE,this.tokenNum,Central.main.tracking.TRACK_PREMIUM + Central.main.tracking.TRACK_TOKEN,"",this.tokenNum);
            try
            {
               if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
               {
                  Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"EmblemBonus_Token");
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
            }
         }
      }
      
      public function onplayAni(param1:MovieClip) : void
      {
         param1["tokenIcon"]["txt"].text = this.tokenNum;
      }
      
      public function onUpdateToken() : void
      {
         Central.main.updateMenu();
         this.updateGoldDisplay();
      }
      
      private function updateGoldDisplay() : void
      {
         var _loc1_:MovieClip = this["panel"];
         _loc1_["goldTxt"].text = String(Central.main.getMainChar().getGold());
         _loc1_["tokenTxt"].text = Central.main.account.getAccountBalance();
         _loc1_["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame13() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

