package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import gs.easing.*;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol401")]
   public class daily_login4 extends MovieClip
   {
      
      public var PanelMc:MovieClip;
      
      private var MAX_LOGINDAY:int = 3;
      
      private var isLevelUp:Boolean;
      
      private var loginDay:int;
      
      private var canWallFeed:Boolean = false;
      
      private var showRewardIcon:MovieClip;
      
      private var showRewardAmount:String;
      
      private var showRewardTooltip:String;
      
      private var showRewardType:String;
      
      private var scratchTokenPrice:int = 5;
      
      private var scratchType:String = "free";
      
      private var rewardArr:Array;
      
      private var haveScratchTime:int = 0;
      
      private var remainScratchTime:int;
      
      private var remainSpcScratchTime:int;
      
      private var selectScratch:int;
      
      private var langArr:Array = new Array();
      
      internal var charRank:int = Central.main.getMainChar().getData(DBCharacterData.RANK);
      
      internal var session_key:String = Central.main.account.getAccountSessionKey();
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var TestMode:Boolean = false;
      
      private var firstTimeGrand:Boolean = false;
      
      private var skillBase:String = "";
      
      private var iiconData:Object = null;
      
      private var specialGrandPrize:Array = ["TOKEN_2000","TOKEN_2000"];
      
      private var specialGrandPrizeRR:Array = ["SKILL_376","SKILL_377","SKILL_339"];
      
      private var specialGrand:Boolean = true;
      
      private var superPrize:String = "TOKEN_2000";
      
      private var PetID:String = "14";
      
      private var petObject:Object;
      
      private var pet_id:int;
      
      private var package_icon:String = "";
      
      private var package_hair:String = "";
      
      private var package_clothing:String = "";
      
      private var package_backitem:String = "back264";
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      public function daily_login4()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,19,this.frame20);
         this.langArr = Central.main.langLib.get(1760);
         this.skillBase = "skill401";
         if(this.CHAR_GENDER == 0)
         {
         }
         var charLevel:int = int(Central.main.getMainChar().getLevel());
         this.remainSpcScratchTime = Central.main.dailyRoulette_spc_remainTime;
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("RouletteService.getScratchCardData",[this.session_key],this.getEventResponse);
      }
      
      private function getEventResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Out.debug("Timmy","getrespone2");
            this.remainScratchTime = response.dailyRoulette_remainTime;
            if(response.bouns_discount)
            {
               Out.debug("Timmy","bouns_discount");
               this.scratchTokenPrice = 3;
            }
            Central.main.hideAmfLoading();
            this.gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShow() : void
      {
         var mc:MovieClip = this["PanelMc"];
         this.stop();
         mc["tokenTxt"].text = String(Account.getAccountBalance());
         Central.main.initButton(mc["getMoreBtn"],this.getMoreToken,ButtonData.GETMORE);
         mc["dailyScratch_Title"].text = this.langArr[0];
         mc["txtWarning"].text = this.langArr[38];
         mc["scratchPanel"].gotoAndStop("standBy");
         if(AppData.type == AppData.RR)
         {
            mc["dialogueMC"]["dialogueTxt"].text = this.langArr[42];
         }
         else
         {
            mc["dialogueMC"].visible = false;
         }
         if(Central.main.getMainChar().isFan)
         {
            if(this.remainScratchTime == this.haveScratchTime)
            {
               this.canWallFeed = true;
               if(AppData.type == AppData.RR)
               {
                  mc["popupFreeCard"].gotoAndPlay("show");
               }
               else
               {
                  this.updatePanel();
               }
            }
            else
            {
               this.updatePanel();
            }
         }
         else
         {
            this.updatePanel();
         }
         this.updatePanel();
      }
      
      public function showSuperPrize(form:String) : void
      {
         var superPrizeArr:Array = null;
         var prizeType:String = null;
         var amountOrId:String = null;
         var displayMc:MovieClip = null;
         var tooltipStr:String = null;
         var place:MovieClip = null;
         var packageMc:MovieClip = null;
         var rewardIndex:* = 0;
         var numOfReward:uint = 1;
         var iconData:Object = null;
         if(AppData.type == AppData.RR)
         {
            rewardIndex = 0;
            numOfReward = this.specialGrandPrizeRR.length;
         }
         while(rewardIndex != numOfReward)
         {
            if(this.specialGrand)
            {
               if(AppData.type == AppData.RR)
               {
                  superPrizeArr = this.specialGrandPrizeRR[rewardIndex].split("_");
                  prizeType = superPrizeArr[0];
                  amountOrId = superPrizeArr[1];
               }
               else if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
               {
                  superPrizeArr = this.specialGrandPrize[0].split("_");
                  prizeType = superPrizeArr[0];
                  amountOrId = superPrizeArr[1];
               }
               else
               {
                  superPrizeArr = this.specialGrandPrize[1].split("_");
                  prizeType = superPrizeArr[0];
                  amountOrId = superPrizeArr[1];
               }
            }
            else
            {
               superPrizeArr = this.superPrize.split("_");
               prizeType = superPrizeArr[0];
               amountOrId = superPrizeArr[1];
            }
            displayMc = new LoadingMc();
            switch(form)
            {
               case "idlePost":
                  if(numOfReward > 1)
                  {
                     place = this["PanelMc"]["scratchPanel"]["idlePost"]["bigToken"]["reward_" + rewardIndex];
                     packageMc = this["PanelMc"]["scratchPanel"]["idlePost"]["bigToken"];
                  }
                  else
                  {
                     place = this["PanelMc"]["scratchPanel"]["idlePost"]["bigToken"]["reward"];
                     packageMc = this["PanelMc"]["scratchPanel"]["idlePost"]["bigToken"];
                  }
                  break;
               case "rewardList":
                  if(numOfReward > 1)
                  {
                     place = this["PanelMc"]["scratchPanel"]["rewardListPost"]["reward_" + rewardIndex];
                     packageMc = this["PanelMc"]["scratchPanel"]["rewardListPost"];
                  }
                  else
                  {
                     place = this["PanelMc"]["scratchPanel"]["rewardListPost"]["reward"];
                     packageMc = this["PanelMc"]["scratchPanel"]["rewardListPost"];
                  }
            }
            if(prizeType != "SKILL")
            {
               place.gotoAndStop("item");
            }
            else
            {
               place.gotoAndStop("skill");
            }
            packageMc["btnHelp"].visible = false;
            switch(prizeType)
            {
               case "GOLD":
                  displayMc = Central.main.getLib("GoldIcon");
                  displayMc["txt"].text = amountOrId;
                  tooltipStr = amountOrId + " " + this.langArr[12];
                  break;
               case "TOKEN":
                  displayMc = Central.main.getLib("TokenIcon");
                  displayMc["txt"].text = amountOrId;
                  tooltipStr = amountOrId + " " + this.langArr[6];
                  break;
               case "XP%":
                  displayMc = Central.main.getLib("XPIcon");
                  displayMc["txt"].text = amountOrId + "%";
                  tooltipStr = amountOrId + "% XP";
                  break;
               case "XP":
                  displayMc = Central.main.getLib("XPIcon");
                  displayMc["txt"].text = amountOrId;
                  tooltipStr = amountOrId + " XP";
                  break;
               case "TP":
                  displayMc = Central.main.getLib("TPIcon");
                  displayMc["txt"].text = amountOrId;
                  tooltipStr = amountOrId + " TP";
                  break;
               case "WEAPON":
                  Item.getWeaponIcon("wpn" + amountOrId,displayMc);
                  tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,"wpn" + amountOrId);
                  break;
               case "SKILL":
                  displayMc = Central.main.getLib("skill_" + amountOrId);
                  tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,"skill" + amountOrId);
                  break;
               case "ITEM":
                  iconData = Central.main.toolkit.getDisplayData(String("item" + amountOrId));
                  displayMc = iconData.mc;
                  tooltipStr = iconData.tooltip;
                  break;
               case "BACK":
                  Item.getBackItemIcon("back" + amountOrId,displayMc);
                  tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,"back" + amountOrId);
                  break;
               case "CLOTH":
                  Item.getClothIcon("set" + amountOrId,displayMc);
                  tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,"set" + amountOrId);
                  break;
               case "EMBLEM":
                  displayMc = Central.main.getLib("emblemIcon");
                  tooltipStr = this.langArr[39];
                  break;
               case "PET":
                  iconData = Central.main.toolkit.getDisplayData(String("pet" + amountOrId));
                  displayMc = iconData.mc;
                  tooltipStr = iconData.tooltip;
                  break;
               case "PACKAGE":
                  packageMc["btnHelp"].visible = true;
                  packageMc["btnHelp"].addEventListener(MouseEvent.CLICK,this.showPackageReward);
                  displayMc = Central.main.getLib(this.package_icon);
                  tooltipStr = this.langArr[43];
            }
            GF.removeAllChild(place["rewardIcon"]["iconHolder"]);
            place["rewardIcon"]["iconHolder"].addChild(displayMc);
            Central.main.showDynamicTooltip(place,String("<font size=\'16\'>" + tooltipStr + "</font>"));
            rewardIndex++;
         }
      }
      
      private function showPackageReward(evt:MouseEvent) : void
      {
         var mc:MovieClip = this["PanelMc"]["helpMc"];
         mc.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onshowPackageReward(mc:MovieClip) : void
      {
         mc = mc["panel"];
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hideshowPackageReward);
         mc["titleTxt"].text = this.langArr[44];
         for(var i:int = 0; i < 3; i++)
         {
            GF.removeAllChild(mc["reward" + (i + 1)]["rewardIcon"]["iconHolder"]);
         }
         var hairMC:MovieClip = new MovieClip();
         Item.getHairIcon(this.package_hair,hairMC);
         mc["reward1"]["rewardIcon"]["iconHolder"].addChild(hairMC);
         Central.main.showDynamicTooltip(mc["reward1"],String("<font size=\'16\'>" + String(TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_HAIR,this.package_hair)) + "</font>"));
         var clothMC:MovieClip = new MovieClip();
         Item.getClothIcon(this.package_clothing,clothMC);
         mc["reward2"]["rewardIcon"]["iconHolder"].addChild(clothMC);
         Central.main.showDynamicTooltip(mc["reward2"],String("<font size=\'16\'>" + String(TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,this.package_clothing)) + "</font>"));
         var backitemMC:MovieClip = new MovieClip();
         Item.getBackItemIcon(this.package_backitem,backitemMC);
         mc["reward3"]["rewardIcon"]["iconHolder"].addChild(backitemMC);
         Central.main.showDynamicTooltip(mc["reward3"],String("<font size=\'16\'>" + String(TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,this.package_backitem)) + "</font>"));
         this.updatePanel();
      }
      
      private function hideshowPackageReward(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["PanelMc"]["helpMc"];
         mc.gotoAndPlay("exit");
      }
      
      public function onshowPopUpFreeCard(mc:MovieClip) : void
      {
         mc.stop();
         Central.main.initButton(this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["ShareBtn"],this.getFreeCard,ButtonData.CONFIRM);
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["emblemMc"]["extraScratchBtn"].visible = false;
         }
         else
         {
            Central.main.initButton(this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["emblemMc"]["extraScratchBtn"],this.getMoreToken,ButtonData.GETMORE);
         }
         this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["remainCard"].gotoAndStop("left_" + this.loginDay);
         this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["lbl_draw_title"].text = this.langArr[23];
         this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["remainScratch_Txt"].text = this.langArr[24];
         this["PanelMc"]["popupFreeCard"]["popUpPanelMc"]["emblemMc"]["extraTxt"].text = this.langArr[25];
         this.updatePanel();
      }
      
      public function getFreeCard(evt:MouseEvent) : void
      {
         this["PanelMc"]["popupFreeCard"].gotoAndPlay("exit");
      }
      
      public function startCardFly(mc:MovieClip) : void
      {
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            switch(int(this.haveScratchTime))
            {
               case 2:
                  this["PanelMc"]["popupFreeCard"]["FlyCard"].gotoAndPlay("fourCard");
                  break;
               case 3:
                  this["PanelMc"]["popupFreeCard"]["FlyCard"].gotoAndPlay("fiveCard");
                  break;
               case 4:
                  this["PanelMc"]["popupFreeCard"]["FlyCard"].gotoAndPlay("sixCard");
            }
         }
         else
         {
            switch(this.haveScratchTime)
            {
               case 1:
                  this["PanelMc"]["popupFreeCard"]["FlyCard"].gotoAndPlay("oneCard");
                  break;
               case 2:
                  this["PanelMc"]["popupFreeCard"]["FlyCard"].gotoAndPlay("twoCard");
                  break;
               case 3:
                  this["PanelMc"]["popupFreeCard"]["FlyCard"].gotoAndPlay("threeCard");
            }
         }
      }
      
      public function FinishCardFly(mc:MovieClip) : void
      {
         this.updatePanel();
      }
      
      private function updateTokenMenu() : void
      {
         this["PanelMc"]["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      public function updatePanel() : void
      {
         var mc:MovieClip = this["PanelMc"];
         if(!mc["closeBtn"].hasEventListener(MouseEvent.CLICK))
         {
            mc["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         this.updateTokenMenu();
         this.remainSpcScratchTime = Central.main.dailyRoulette_spc_remainTime;
         trace("remainScratchTime >> " + this.remainScratchTime + " haveScratchTime >> " + this.haveScratchTime);
         Central.main.updateMenu();
         if(this.isLevelUp == true)
         {
            Central.main.showLevelUp(this.showlvreward);
            this.isLevelUp = false;
         }
      }
      
      public function showlvreward() : void
      {
         Central.main.getMainChar().checkLvUpReward();
      }
      
      public function resetBtnDisplay() : void
      {
         GF.removeAllChild(this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder1"]);
         GF.removeAllChild(this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder2"]);
         GF.removeAllChild(this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder3"]);
         this["PanelMc"]["scratchPanel"]["idlePost"]["scratch1"].visible = true;
         this["PanelMc"]["scratchPanel"]["idlePost"]["scratch2"].visible = true;
         this["PanelMc"]["scratchPanel"]["idlePost"]["scratch3"].visible = true;
         GF.removeAllChild(this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["iconHolder"]);
      }
      
      public function updateIdlePanel() : void
      {
         var mc:MovieClip = this["PanelMc"];
         var idlePostMc:MovieClip = mc["scratchPanel"]["idlePost"];
         this.showSuperPrize("idlePost");
         idlePostMc["bigToken"]["grandPrizeTxt"].text = this.langArr[19];
         idlePostMc["bigToken"]["dateTxt"].text = this.langArr[28];
         mc["closeBtn"].visible = true;
         Central.main.initButton(idlePostMc["prizeListBtn"],this.showRewardList);
         idlePostMc["prizeListBtn"]["txt"].text = this.langArr[3];
         Central.main.disableButton(idlePostMc["scratch1"]["scratchBtn"],this.gotoApplicationPage);
         Central.main.disableButton(idlePostMc["scratch2"]["scratchBtn"],this.gotoApplicationPage);
         Central.main.disableButton(idlePostMc["scratch3"]["scratchBtn"],this.gotoApplicationPage);
         if(Central.main.getMainChar().isFan)
         {
            if(this.remainScratchTime != 0 || this.remainSpcScratchTime != 0)
            {
               this.scratchType = "free";
               idlePostMc["scratch1"].gotoAndStop("button");
               idlePostMc["scratch2"].gotoAndStop("button");
               idlePostMc["scratch3"].gotoAndStop("button");
               Central.main.initButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
               Central.main.initButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
               Central.main.initButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
               idlePostMc["scratch1"]["scratchBtn"]["txtFree"].text = this.langArr[22];
               idlePostMc["scratch2"]["scratchBtn"]["txtFree"].text = this.langArr[22];
               idlePostMc["scratch3"]["scratchBtn"]["txtFree"].text = this.langArr[22];
            }
            else
            {
               this.scratchType = "token";
               idlePostMc["scratch1"].gotoAndStop("button_token");
               idlePostMc["scratch2"].gotoAndStop("button_token");
               idlePostMc["scratch3"].gotoAndStop("button_token");
               Central.main.initButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
               Central.main.initButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
               Central.main.initButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
               idlePostMc["scratch1"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
               idlePostMc["scratch2"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
               idlePostMc["scratch3"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            }
            if(idlePostMc["btnHelp"])
            {
               idlePostMc["btnHelp"].visible = false;
            }
         }
         else
         {
            if(AppData.type != AppData.RR)
            {
               if(idlePostMc["btnHelp"])
               {
                  idlePostMc["btnHelp"].visible = true;
                  idlePostMc["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpLike);
               }
            }
            else if(idlePostMc["btnHelp"])
            {
               idlePostMc["btnHelp"].visible = false;
            }
            this.notFans();
         }
         if(this.remainScratchTime <= 0)
         {
            idlePostMc["free_scratch"].filters = [this.dimFilter];
         }
      }
      
      public function disableBtn() : void
      {
         var mc:MovieClip = this["PanelMc"];
         var idlePostMc:MovieClip = mc["scratchPanel"]["idlePost"];
         var fakeMC1:MovieClip = new fakeBall();
         var fakeMC2:MovieClip = new fakeBall();
         mc["closeBtn"].visible = false;
         Central.main.disableButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
         Central.main.disableButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
         Central.main.disableButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
         Central.main.disableButton(idlePostMc["prizeListBtn"],this.showRewardList);
         switch(this.selectScratch)
         {
            case 1:
               this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder2"].addChild(fakeMC1);
               this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder3"].addChild(fakeMC2);
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch2"].visible = false;
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch3"].visible = false;
               break;
            case 2:
               this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder1"].addChild(fakeMC1);
               this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder3"].addChild(fakeMC2);
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch1"].visible = false;
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch3"].visible = false;
               break;
            case 3:
               this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder1"].addChild(fakeMC1);
               this["PanelMc"]["scratchPanel"]["idlePost"]["fakeIconHolder2"].addChild(fakeMC2);
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch1"].visible = false;
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch2"].visible = false;
         }
      }
      
      public function showRewardList(evt:MouseEvent) : void
      {
         Central.main.disableButton(this["PanelMc"]["scratchPanel"]["idlePost"]["prizeListBtn"],this.showRewardList);
         this["PanelMc"]["scratchPanel"].gotoAndPlay("flip");
      }
      
      public function onRewardList(rewardListMc:MovieClip) : void
      {
         rewardListMc.stop();
         this["PanelMc"]["closeBtn"].visible = true;
         Central.main.initButton(this["PanelMc"]["scratchPanel"]["rewardListPost"]["scatchNowBtn"],this.flipBack);
      }
      
      public function flipBack(evt:MouseEvent) : void
      {
         Central.main.disableButton(this["PanelMc"]["scratchPanel"]["rewardListPost"]["scatchNowBtn"],this.flipBack);
         this["PanelMc"]["scratchPanel"].gotoAndPlay("flipBack");
      }
      
      public function onStandBy(scatchPanel:MovieClip) : void
      {
         scatchPanel.stop();
         if(AppData.type == AppData.RR)
         {
            scatchPanel["idlePost"].gotoAndStop("rr_promote");
         }
         this.updateIdlePanel();
      }
      
      public function checkScratch(evt:MouseEvent) : void
      {
         this["PanelMc"]["scratchPanel"]["idlePost"]["youcantsee"].visible = true;
         switch(evt.currentTarget.parent.name)
         {
            case "scratch1":
               this.selectScratch = 1;
               break;
            case "scratch2":
               this.selectScratch = 2;
               break;
            case "scratch3":
               this.selectScratch = 3;
         }
         this.startScratchAmf();
      }
      
      public function gotoShop(evt:MouseEvent = null) : void
      {
         Central.panel.getInstance().show("shop_new","xmas");
      }
      
      public function startScratchAmf() : void
      {
         if(this.scratchType == "token")
         {
            if(Account.getAccountBalance() < this.scratchTokenPrice)
            {
               Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
               return;
            }
         }
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + 1 > Data.INV_SPACE_PREMIUM)
            {
            }
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + 1 > Data.INV_SPACE_MATERIAL_PREMIUM)
            {
            }
         }
         else
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + 1 > Data.INV_SPACE_FREE)
            {
            }
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + 1 > Data.INV_SPACE_MATERIAL_FREE)
            {
            }
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + 1 > Data.INV_SPACE_ESSENCE)
         {
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
         {
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 >= Data.INV_SPACE_BODYSET)
         {
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 >= Data.INV_SPACE_BACKITEM)
         {
         }
         this.disableBtn();
         this.startCallAmf();
      }
      
      public function startCallAmf(evt:MouseEvent = null) : void
      {
         var hash:String = Central.main.getHash(this.scratchType);
         this.disableBtn();
         if(this.scratchType == "token")
         {
            Account.balance = Account.getAccountBalance() - this.scratchTokenPrice;
         }
         --this.remainScratchTime;
         if(this.remainScratchTime <= 0)
         {
            this.remainScratchTime = 0;
         }
         this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["scratchBtn"].gotoAndStop(3);
         this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"].visible = false;
         Central.main.updateMenu();
         this.updateTokenMenu();
         Central.main.amfClient.service("RouletteService.scratchCardAtfer20Level",[this.session_key,this.scratchType,this.selectScratch,hash],this.ScratchAmfGetResult);
      }
      
      public function ScratchAmfGetResult(response:Object) : void
      {
         var hash:String = null;
         this.dailyScratchTrack();
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"Scratch_" + this.scratchType);
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         if(Central.main.validateAmfResponse(response))
         {
            hash = String(response.reward_type) + String(response.reward_amount);
            if(response.signature != Central.main.getHash(String(hash)))
            {
               Out.error(this,"ScratchAmfGetResult :: error");
               Central.main.onError("1216","");
               return;
            }
            if(this.scratchType == "token")
            {
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch].gotoAndPlay("select_token");
            }
            else
            {
               this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch].gotoAndPlay("select");
            }
            this.startScratch(response);
         }
      }
      
      public function startScratch(response:Object) : void
      {
         var tooltipStr:String = null;
         var displayMc:MovieClip = null;
         var t_xp:* = undefined;
         var t_percent:uint = 0;
         var swfToLoad:Array = null;
         var petData:Object = null;
         var playerPet:* = undefined;
         var iconData:Object = null;
         displayMc = new LoadingMc();
         switch(response.reward_type)
         {
            case "GOLD":
               displayMc = Central.main.getLib("GoldIcon");
               displayMc["txt"].text = response.reward_amount;
               tooltipStr = response.reward_amount + " " + this.langArr[12];
               Central.main.getMainChar().updateGold(0 + response.reward_amount);
               break;
            case "XP%":
               displayMc = Central.main.getLib("XPIcon");
               displayMc["txt"].text = response.reward_amount + "%";
               tooltipStr = response.reward_amount + "% XP";
               t_percent = uint(response.reward_amount);
               t_xp = Formula.getXpByLv(Central.main.getMainChar().getLevel() + 1) - Formula.getXpByLv(Central.main.getMainChar().getLevel());
               t_xp = Math.round(t_xp * t_percent / 100);
               this.isLevelUp = Central.main.getMainChar().updateXP(t_xp);
               break;
            case "XP":
               displayMc = Central.main.getLib("XPIcon");
               displayMc["txt"].text = response.reward_amount;
               tooltipStr = response.reward_amount + " XP";
               t_xp = response.reward_amount;
               this.isLevelUp = Central.main.getMainChar().updateXP(t_xp);
               break;
            case "TOKEN":
               displayMc = Central.main.getLib("TokenIcon");
               displayMc["txt"].text = response.reward_amount;
               tooltipStr = response.reward_amount + " " + this.langArr[6];
               Account.balance = Account.getAccountBalance() + response.reward_amount;
               break;
            case "TP":
               displayMc = Central.main.getLib("TPIcon");
               displayMc["txt"].text = response.reward_amount;
               tooltipStr = response.reward_amount + " TP";
               Central.main.getMainChar().updateData(DBCharacterData.BLOODLINE,int(response.reward_amount) + int(Central.main.getMainChar().getData(DBCharacterData.BLOODLINE)));
               break;
            case "ITEM":
               iconData = Central.main.toolkit.getDisplayData(String("item" + response.reward_amount));
               this.iiconData = iconData;
               displayMc = iconData.mc;
               if(response.reward_amount == 1144)
               {
                  displayMc = new redstone();
               }
               else if(response.reward_amount == 1145)
               {
                  displayMc = new greenstone();
               }
               else if(response.reward_amount == 1146)
               {
                  displayMc = new bluestone();
               }
               else if(response.reward_amount == 1147)
               {
                  displayMc = new pupstone();
               }
               else if(response.reward_amount == 1148)
               {
                  displayMc = new yellowstone();
               }
               else if(response.reward_amount == 1150)
               {
                  displayMc = new greenbulestone();
               }
               tooltipStr = iconData.tooltip;
               Central.main.toolkit.DisplayDataAddInventory(iconData);
               break;
            case "WEAPON":
               Item.getWeaponIcon("wpn" + response.reward_amount,displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,"wpn" + response.reward_amount);
               Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,"wpn" + response.reward_amount);
               break;
            case "BACK":
               Item.getBackItemIcon("back" + response.reward_amount,displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,"back" + response.reward_amount);
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,"back" + response.reward_amount);
               break;
            case "SKILL":
               displayMc = Central.main.getLib("skill_" + response.reward_amount);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,"skill" + response.reward_amount);
               if(this.skillBase != "")
               {
                  if(Central.main.getMainChar().hasSkill(this.skillBase))
                  {
                     Central.main.getMainChar().removeEquippedSkill(this.skillBase);
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_SKILL,this.skillBase);
                  }
               }
               Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,"skill" + response.reward_amount);
               break;
            case "CLOTH":
               Item.getClothIcon("set" + response.reward_amount,displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,"set" + response.reward_amount);
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,"set" + response.reward_amount);
               break;
            case "EMBLEM":
               displayMc = Central.main.getLib("emblemIcon");
               tooltipStr = this.langArr[39];
               break;
            case "PET":
               iconData = Central.main.toolkit.getDisplayData(String("pet" + response.reward_amount));
               displayMc = iconData.mc;
               tooltipStr = iconData.tooltip;
               swfToLoad = [];
               if(response.pet_data)
               {
                  this.petObject = response.pet_data as Object;
               }
               petData = this.petObject;
               if(petData)
               {
                  if(petData.equipped)
                  {
                     playerPet = Central.main.dataParser.parsePetData(petData);
                     Central.main.getMainChar().initStandbyPet(playerPet,petData.swfName,petData.clsName);
                     swfToLoad = [];
                     swfToLoad.push("swf/pets/" + petData.swfName + ".swf");
                     Central.main.enableMenu();
                     this.pet_id = petData.id;
                  }
               }
               if(swfToLoad)
               {
                  Central.main.loadSwf(swfToLoad,this.loadPetFinish,null,Central.main.langLib.get(102));
               }
               else
               {
                  this.loadPetFinish();
               }
               break;
            case "PACKAGE":
               displayMc = Central.main.getLib(this.package_icon);
               tooltipStr = this.langArr[43];
               Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,this.package_hair);
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,this.package_clothing);
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,this.package_backitem);
         }
         this.showRewardIcon = displayMc;
         this.showRewardAmount = response.reward_amount;
         this.showRewardTooltip = tooltipStr;
         this.showRewardType = response.reward_type;
         if(response.reward_type == "SKILL")
         {
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"].visible = true;
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"]["iconHolder"].addChild(displayMc);
         }
         else
         {
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"].visible = false;
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["iconHolder"].addChild(displayMc);
         }
         Central.main.updateMenu();
         this.updateTokenMenu();
         Central.main.updateMapSideBtn();
      }
      
      private function loadPetFinish(swfObj:Object = null) : void
      {
         var petArray:Array = null;
         var i:int = 0;
         if(swfObj)
         {
            petArray = Central.main.getMainChar().pets;
            for(i = 0; i < petArray.length; i++)
            {
               if(petArray[i].getPetId() == this.pet_id)
               {
               }
            }
         }
         Central.main.updateMenu();
         Central.main.hideAmfLoading();
      }
      
      public function onFinishScratch() : void
      {
         this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch].stop();
         this["PanelMc"]["popupReward"].gotoAndPlay("show");
         this["PanelMc"]["scratchPanel"]["idlePost"]["youcantsee"].visible = false;
      }
      
      public function notFans() : void
      {
         var mc:MovieClip = this["PanelMc"];
         var idlePostMc:MovieClip = mc["scratchPanel"]["idlePost"];
         idlePostMc["likeMc"].gotoAndStop("show");
         idlePostMc["likeMc"].addEventListener(MouseEvent.CLICK,this.gotoApplicationPage);
         idlePostMc["likeMc"].buttonMode = true;
         idlePostMc["likeMc"]["lbl_loginnotice"].text = this.langArr[18];
         idlePostMc["bigToken"]["grandPrizeTxt"].text = this.langArr[19];
         idlePostMc["bigToken"]["dateTxt"].text = this.langArr[28];
         if(this.remainScratchTime != 0 || this.remainSpcScratchTime != 0)
         {
            this.scratchType = "free";
            idlePostMc["scratch1"].gotoAndStop("button");
            idlePostMc["scratch2"].gotoAndStop("button");
            idlePostMc["scratch3"].gotoAndStop("button");
            Central.main.initButton(idlePostMc["scratch1"]["scratchBtn"],this.gotoApplicationPage);
            Central.main.initButton(idlePostMc["scratch2"]["scratchBtn"],this.gotoApplicationPage);
            Central.main.initButton(idlePostMc["scratch3"]["scratchBtn"],this.gotoApplicationPage);
            idlePostMc["scratch1"]["scratchBtn"]["txtFree"].text = this.langArr[22];
            idlePostMc["scratch2"]["scratchBtn"]["txtFree"].text = this.langArr[22];
            idlePostMc["scratch3"]["scratchBtn"]["txtFree"].text = this.langArr[22];
         }
         else
         {
            this.scratchType = "token";
            idlePostMc["scratch1"].gotoAndStop("button_token");
            idlePostMc["scratch2"].gotoAndStop("button_token");
            idlePostMc["scratch3"].gotoAndStop("button_token");
            Central.main.initButton(idlePostMc["scratch1"]["scratchBtn"],this.gotoApplicationPage);
            Central.main.initButton(idlePostMc["scratch2"]["scratchBtn"],this.gotoApplicationPage);
            Central.main.initButton(idlePostMc["scratch3"]["scratchBtn"],this.gotoApplicationPage);
            idlePostMc["scratch1"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            idlePostMc["scratch2"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            idlePostMc["scratch3"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
         }
      }
      
      public function onshowPopUpReward(mc:MovieClip) : void
      {
         var displayMc:MovieClip = null;
         var tooltipStr:String = null;
         var amount:String = null;
         var superPrizeArr:Array = null;
         var prizeType:String = null;
         var amountOrId:String = null;
         var hash:String = null;
         var seqHash:String = null;
         mc.stop();
         var rewardMc:MovieClip = mc["popUpPanelMc"];
         displayMc = new LoadingMc();
         displayMc = this.showRewardIcon;
         amount = this.showRewardAmount;
         tooltipStr = this.showRewardTooltip;
         rewardMc["lbl_draw_title"].text = this.langArr[17];
         switch(this.showRewardType)
         {
            case "GOLD":
            case "TP":
            case "TOKEN":
               rewardMc["skillIconMC"].visible = false;
               rewardMc["rewardIcon"].visible = true;
               rewardMc["rewardIcon"]["iconHolder"].addChild(displayMc);
               displayMc["txt"].text = amount;
               break;
            case "XP%":
               rewardMc["skillIconMC"].visible = false;
               rewardMc["rewardIcon"].visible = true;
               rewardMc["rewardIcon"]["iconHolder"].addChild(displayMc);
               displayMc["txt"].text = Number(amount) + "%";
               break;
            case "XP":
               rewardMc["skillIconMC"].visible = false;
               rewardMc["rewardIcon"].visible = true;
               rewardMc["rewardIcon"]["iconHolder"].addChild(displayMc);
               displayMc["txt"].text = Number(amount);
               break;
            case "WEAPON":
            case "BACK":
            case "CLOTH":
            case "PET":
            case "PACKAGE":
               rewardMc["skillIconMC"].visible = false;
               rewardMc["rewardIcon"].visible = true;
               rewardMc["rewardIcon"]["iconHolder"].addChild(displayMc);
               break;
            case "ITEM":
               displayMc = this.iiconData.mc;
               rewardMc["skillIconMC"].visible = false;
               rewardMc["rewardIcon"].visible = true;
               rewardMc["rewardIcon"]["iconHolder"].addChild(displayMc);
               break;
            case "SKILL":
               rewardMc["skillIconMC"].visible = true;
               rewardMc["rewardIcon"].visible = false;
               displayMc = Central.main.getLib("skill_" + this.showRewardAmount);
               rewardMc["skillIconMC"]["iconHolder"].addChild(displayMc);
               break;
            case "EMBLEM":
               rewardMc["skillIconMC"].visible = false;
               rewardMc["rewardIcon"].visible = true;
               rewardMc["rewardIcon"]["iconHolder"].addChild(displayMc);
         }
         if(this.showRewardType == "SKILL")
         {
            Central.main.showDynamicTooltip(rewardMc["skillIconMC"],String("<font size=\'16\'>" + tooltipStr + "</font>"));
         }
         else
         {
            Central.main.showDynamicTooltip(rewardMc["rewardIcon"],String("<font size=\'16\'>" + tooltipStr + "</font>"));
         }
         if(this.showRewardType == "TOKEN")
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_TOKEN_SOURCE,amount,Central.main.tracking.TRACK_DAILY_TOKEN_SOURCES,"","",amount);
         }
         if(this.specialGrand)
         {
            if(this.showRewardType == "EMBLEM")
            {
               if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
               {
                  superPrizeArr = this.specialGrandPrize[0].split("_");
                  prizeType = superPrizeArr[0];
                  amountOrId = superPrizeArr[1];
                  Central.main.initButton(rewardMc["ShareBtn"],this.onClickShare,ButtonData.CONFIRM);
               }
               else
               {
                  superPrizeArr = this.specialGrandPrize[1].split("_");
                  prizeType = superPrizeArr[0];
                  amountOrId = superPrizeArr[1];
                  Central.main.initButton(rewardMc["ShareBtn"],this.showEmblemPopup,ButtonData.CONFIRM);
               }
            }
            else
            {
               superPrizeArr = this.specialGrandPrize[0].split("_");
               prizeType = superPrizeArr[0];
               amountOrId = superPrizeArr[1];
               Central.main.initButton(rewardMc["ShareBtn"],this.onClickShare,ButtonData.CONFIRM);
            }
         }
         else
         {
            superPrizeArr = this.superPrize.split("_");
            prizeType = superPrizeArr[0];
            amountOrId = superPrizeArr[1];
            Central.main.initButton(rewardMc["ShareBtn"],this.onClickShare,ButtonData.CONFIRM);
         }
         if(this.showRewardType == prizeType && amount == amountOrId)
         {
            if(AppData.type != AppData.RR)
            {
               Central.sns.publishFeedById(SNSData.FEED_1,this.langArr[26],this.langArr[27],"wf_96");
            }
            else
            {
               Central.sns.publishShareFeed("dailyscratch",this.langArr[26],this.langArr[27],"wf_96");
            }
            if(this.canWallFeed == true && this.firstTimeGrand == false)
            {
               this.firstTimeGrand = true;
               this.canWallFeed = false;
            }
         }
         if(this.canWallFeed == true && AppData.type != AppData.RR)
         {
            this.firstTimeGrand = false;
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,"Day" + this.loginDay,Central.main.tracking.TRACK_FREE_STAGE_FIRST_CLAIM);
            hash = this.session_key + "4" + "" + 1 + amount.toString();
            seqHash = Central.main.updateSequence();
            Central.main.amfClient.service("FriendReward.getFriendReward",[this.session_key,"4","",1,amount.toString(),Central.main.getHash(String(hash)),seqHash],this.respondFriendReward);
         }
      }
      
      public function showEmblemPopup(evt:MouseEvent) : void
      {
         Central.main.showRefreshConfirmation(this.langArr[40],this.langArr[41],this.onClickRefresh,ButtonData.RELOAD);
      }
      
      public function dailyScratchTrack() : void
      {
         var charLevel:int = int(Central.main.getMainChar().getLevel());
         if(this.scratchType == "free")
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,"Free",Central.main.tracking.TRACK_TOTAL_SCRATCH);
            switch(charLevel)
            {
               case 60:
                  if(this.charRank < 6)
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
                  }
                  else
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_NOT_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
                  }
                  break;
               case 40:
                  if(this.charRank == 2 || this.charRank == 3)
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
                  }
                  else
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_NOT_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
                  }
                  break;
               case 20:
                  if(this.charRank == 1)
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
                  }
                  else
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_NOT_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
                  }
                  break;
               default:
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,Central.main.tracking.TRACK_NOT_LEVEL_CAP,Central.main.tracking.TRACK_FREE_SCRATCH);
            }
         }
         if(this.scratchType == "token")
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,"Token",Central.main.tracking.TRACK_TOTAL_SCRATCH);
            if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,charLevel,Central.main.tracking.TRACK_SALE_PREMIUM);
            }
            else
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN_SCRATCH,charLevel,Central.main.tracking.TRACK_SALE_FREE);
            }
         }
      }
      
      public function startFlip(flipMc:MovieClip) : void
      {
         var mc:MovieClip = this["PanelMc"];
         var idlePostMc:MovieClip = mc["scratchPanel"]["idlePost"];
         mc["closeBtn"].visible = false;
         idlePostMc["prizeListBtn"]["txt"].text = this.langArr[3];
      }
      
      public function onInitRewardListFB(mc:MovieClip) : void
      {
         mc["lbl_loginnotice2"].text = this.langArr[3];
         mc["grandPrizeTxt"].text = this.langArr[19];
         mc["scatchNowBtn"]["txt"].text = this.langArr[5];
         mc["tokenTxt"].text = this.langArr[6];
         mc["skillTxt"].text = this.langArr[7];
         mc["weaponTxt"].text = this.langArr[8];
         mc["backTxt"].text = this.langArr[9];
         mc["tpTxt"].text = this.langArr[10];
         mc["xpTxt"].text = this.langArr[11];
         mc["goldTxt"].text = this.langArr[12];
         mc["itemTxt"].text = this.langArr[13];
         this.showSuperPrize("rewardList");
      }
      
      public function onInitRewardListRR(mc:MovieClip) : void
      {
         mc["lbl_loginnotice2"].text = this.langArr[3];
         mc["grandPrizeTxt"].text = this.langArr[19];
         mc["dateTxt"].text = this.langArr[28];
         mc["scatchNowBtn"]["txt"].text = this.langArr[5];
         mc["tokenTxt"].text = this.langArr[6];
         mc["weaponTxt"].text = this.langArr[8];
         mc["backTxt"].text = this.langArr[9];
         mc["xpTxt"].text = this.langArr[11];
         mc["goldTxt"].text = this.langArr[12];
         mc["itemTxt"].text = this.langArr[13];
         this.showSuperPrize("rewardList");
      }
      
      public function onflip(flipMc:MovieClip) : void
      {
         if(AppData.type == AppData.RR)
         {
            flipMc["rewardListPost"].gotoAndStop("rr_promote");
         }
      }
      
      public function startFlipBack(flipMc:MovieClip) : void
      {
         if(AppData.type == AppData.RR)
         {
            flipMc["rewardListPost"].gotoAndStop("rr_promote");
         }
         this["PanelMc"]["closeBtn"].visible = false;
      }
      
      public function onflipBack(flipMc:MovieClip) : void
      {
         if(AppData.type == AppData.RR)
         {
            flipMc["idlePost"].gotoAndStop("rr_promote");
         }
         var mc:MovieClip = this["PanelMc"];
         var idlePostMc:MovieClip = mc["scratchPanel"]["idlePost"];
         this.showSuperPrize("idlePost");
         idlePostMc["bigToken"]["grandPrizeTxt"].text = this.langArr[19];
         idlePostMc["bigToken"]["dateTxt"].text = this.langArr[28];
         idlePostMc["prizeListBtn"]["txt"].text = this.langArr[3];
         if(!Central.main.getMainChar().isFan)
         {
            idlePostMc["likeMc"].gotoAndStop("show");
            idlePostMc["likeMc"]["lbl_loginnotice"].text = this.langArr[18];
         }
         if(this.remainScratchTime != 0 || this.remainSpcScratchTime != 0)
         {
            this.scratchType = "free";
            idlePostMc["scratch1"].gotoAndStop("button");
            idlePostMc["scratch2"].gotoAndStop("button");
            idlePostMc["scratch3"].gotoAndStop("button");
            Central.main.disableButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
            Central.main.disableButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
            Central.main.disableButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
         }
         else
         {
            this.scratchType = "token";
            idlePostMc["scratch1"].gotoAndStop("button_token");
            idlePostMc["scratch2"].gotoAndStop("button_token");
            idlePostMc["scratch3"].gotoAndStop("button_token");
            Central.main.disableButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
            Central.main.disableButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
            Central.main.disableButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
            idlePostMc["scratch1"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            idlePostMc["scratch2"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            idlePostMc["scratch3"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
         }
      }
      
      public function onClickShare(evt:MouseEvent) : void
      {
         this.popUpHide();
      }
      
      public function getExtraScratch(evt:MouseEvent) : void
      {
      }
      
      public function showSelect(selectMc:MovieClip) : void
      {
      }
      
      public function getMoreToken(evt:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      public function popUpHide() : void
      {
         if(this.remainScratchTime != 0)
         {
            --this.remainScratchTime;
         }
         else if(this.remainSpcScratchTime != 0)
         {
            --Central.main.dailyRoulette_spc_remainTime;
         }
         this.updatePanel();
         this["PanelMc"]["popupReward"].gotoAndPlay(Timeline.EXIT);
         this["PanelMc"]["scratchPanel"].gotoAndPlay("next");
      }
      
      public function startNext(nextMc:MovieClip) : void
      {
         var displayMc:MovieClip = null;
         if(AppData.type == AppData.RR)
         {
            this["PanelMc"]["scratchPanel"]["idlePost"].gotoAndStop("rr_promote");
         }
         displayMc = this.showRewardIcon;
         if(this.showRewardType == "SKILL")
         {
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"].visible = true;
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"]["iconHolder"].addChild(displayMc);
         }
         else
         {
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["skillIconHolder"].visible = false;
            this["PanelMc"]["scratchPanel"]["idlePost"]["scratch" + this.selectScratch]["iconHolder"].addChild(displayMc);
         }
         switch(this.showRewardType)
         {
            case "GOLD":
               displayMc["txt"].text = this.showRewardAmount;
               break;
            case "XP%":
               displayMc["txt"].text = Number(this.showRewardAmount) + "%";
               break;
            case "XP":
               displayMc["txt"].text = this.showRewardAmount;
               break;
            case "TOKEN":
               displayMc["txt"].text = this.showRewardAmount;
               break;
            case "TP":
               displayMc["txt"].text = this.showRewardAmount;
         }
      }
      
      public function resetScratch() : void
      {
         this.resetBtnDisplay();
         var mc:MovieClip = this["PanelMc"];
         var idlePostMc:MovieClip = mc["scratchPanel"]["idlePost"];
         if(AppData.type == AppData.RR)
         {
            idlePostMc.gotoAndStop("rr_promote");
         }
         idlePostMc["bigToken"]["grandPrizeTxt"].text = this.langArr[19];
         idlePostMc["bigToken"]["dateTxt"].text = this.langArr[28];
         if(this.remainScratchTime != 0 || this.remainSpcScratchTime != 0)
         {
            this.scratchType = "free";
            idlePostMc["scratch1"].gotoAndStop("button");
            idlePostMc["scratch2"].gotoAndStop("button");
            idlePostMc["scratch3"].gotoAndStop("button");
            Central.main.initButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
            Central.main.initButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
            Central.main.initButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
         }
         else
         {
            this.scratchType = "token";
            idlePostMc["scratch1"].gotoAndStop("button_token");
            idlePostMc["scratch2"].gotoAndStop("button_token");
            idlePostMc["scratch3"].gotoAndStop("button_token");
            Central.main.initButton(idlePostMc["scratch1"]["scratchBtn"],this.checkScratch);
            Central.main.initButton(idlePostMc["scratch2"]["scratchBtn"],this.checkScratch);
            Central.main.initButton(idlePostMc["scratch3"]["scratchBtn"],this.checkScratch);
            idlePostMc["scratch1"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            idlePostMc["scratch2"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
            idlePostMc["scratch3"]["scratchBtn"]["tokenTxt"].text = this.scratchTokenPrice;
         }
         this.showRewardAmount = "";
         this.showRewardIcon = null;
         this.showRewardTooltip = "";
         this.showRewardType = "";
      }
      
      public function hide(evt:MouseEvent) : void
      {
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"Close_ScratchCard");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         Central.main.updateMenu();
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.removeEventPopupPanel();
         Central.main.proc.streamStartEvents();
         if(Central.main.battleToPage != "" && Central.panel.getInstance().getCurPanelName() == Central.main.battleToPage)
         {
            Central.panel.getInstance().show(Central.main.battleToPage);
         }
      }
      
      public function checkWallFeedOK() : void
      {
      }
      
      private function respondFriendReward(response:Object) : void
      {
         var reward:Object = null;
         var chkHash:String = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.canWallFeed = false;
            reward = response;
            chkHash = Central.main.getHash(String(String(reward.status) + String(reward.reward_type) + String(reward.reward_amount) + String(reward.reward_id) + String(reward.wallfeed_id)));
            if(int(reward.status) > 0)
            {
               if(chkHash == reward.hash_str)
               {
                  switch(reward.reward_id)
                  {
                     case "1180":
                        Central.sns.publishShareFeed(SNSData.FEED_FR_LUCKY_DRAW_XP,reward.wallfeed_id,reward.reward_amount);
                        break;
                     case "1190":
                        Central.sns.publishShareFeed(SNSData.FEED_FR_LUCKY_DRAW_GOLD,reward.wallfeed_id,reward.reward_amount);
                        break;
                     case "1200":
                        Central.sns.publishShareFeed(SNSData.FEED_FR_LUCKY_DRAW_TOKEN,reward.wallfeed_id,reward.reward_amount);
                  }
               }
               else
               {
                  Central.main.onError("120","");
               }
            }
         }
      }
      
      private function gotoApplicationPage(evt:MouseEvent = null) : void
      {
         this["PanelMc"]["scratchPanel"]["idlePost"]["youcantsee"].visible = true;
         this["PanelMc"]["maskMc"].gotoAndPlay(Timeline.SHOW);
         Central.main.callJS("openFanBox");
      }
      
      public function onPopupMask() : void
      {
         this["PanelMc"]["maskMc"]["closeBtn"].visible = true;
         this["PanelMc"]["maskMc"]["closeBtn"].addEventListener(MouseEvent.CLICK,this.hidePopupMask);
      }
      
      private function hidePopupMask(evt:MouseEvent = null) : void
      {
         Central.main.callJS("closeFanBox");
         this["PanelMc"]["maskMc"].gotoAndStop(Timeline.IDLE);
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterService.checkFacebookFan",[this.session_key,AppData.lang],this.isFanResponse);
      }
      
      private function isFanResponse(response:Object) : *
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.getMainChar().isFan = response.result.is_fan;
            if(Central.main.getMainChar().isFan)
            {
               if(this.remainScratchTime == this.haveScratchTime)
               {
                  this.canWallFeed = true;
               }
               this["PanelMc"]["scratchPanel"]["idlePost"]["likeMc"].gotoAndStop(Timeline.IDLE);
               this["PanelMc"]["scratchPanel"]["idlePost"]["btnHelp"].visible = false;
               this["PanelMc"]["scratchPanel"]["idlePost"]["btnHelp"].removeEventListener(MouseEvent.CLICK,this.gotoHelpLike);
               this.updateIdlePanel();
            }
         }
      }
      
      private function onClickRefresh(e:MouseEvent = null) : void
      {
         switch(AppData.type)
         {
            case AppData.FB:
               switch(AppData.lang)
               {
                  case AppData.ZH:
                     Central.main.gotoURL("http://apps.facebook.com/ninjasaga_zh/");
                     break;
                  case AppData.ES:
                     Central.main.gotoURL("http://apps.facebook.com/ninjasaga_es/");
                     break;
                  default:
                     Central.main.gotoURL("http://apps.facebook.com/ninjasaga/");
               }
               break;
            case AppData.RR:
               Central.main.gotoURL("http://apps.renren.com/ninjasaga/");
               break;
            case AppData.YM:
               Central.main.gotoURL("http://tw.socialgame.yahoo.net/userapp/userapp.php?appid=622");
               break;
            default:
               Central.main.gotoURL("http://www.ninjasaga.com");
         }
      }
      
      private function gotoHelpLike(evt:MouseEvent) : void
      {
         switch(AppData.type)
         {
            case AppData.FB:
               switch(AppData.lang)
               {
                  case AppData.ZH:
                     Central.main.gotoURL("http://www.ninjasaga.com/game-info/scratch_cards_problem.php?lang=zh","_blank");
                     break;
                  default:
                     Central.main.gotoURL("http://www.ninjasaga.com/game-info/scratch_cards_problem.php?lang=en","_blank");
               }
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.onShow();
      }
      
      internal function frame20() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

