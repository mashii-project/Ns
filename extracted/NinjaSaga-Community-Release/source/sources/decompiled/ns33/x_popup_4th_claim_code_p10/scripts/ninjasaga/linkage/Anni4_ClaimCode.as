package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Toolkit;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol306")]
   public class Anni4_ClaimCode extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      private var ClaimRewardArr:Array = ["hair_757","set_1255","back_684","wpn_1498"];
      
      private var langArr:Array;
      
      private var ClaimStatus:int = 0;
      
      private var testMode:Boolean = false;
      
      private var selectedClaimID:int;
      
      private var MAX_CHARS_ONE:int = 8;
      
      private var MAX_CHARS_TWO:int = 16;
      
      private var ClaimCode_1:String = "";
      
      private var ClaimCode_2:String = "";
      
      private var ClaimRewardResult:int;
      
      private var rewardID:String = "";
      
      private var popUpMsg:String = "";
      
      public function Anni4_ClaimCode()
      {
         addFrameScript(0,this.frame1,5,this.frame6,12,this.frame13,28,this.frame29);
         super();
      }
      
      public function show() : void
      {
         this.langArr = Central.main.langLib.get(1741);
         if(this.CHAR_GENDER == 0)
         {
            this.ClaimRewardArr = ["set_2188","wpn_1117","hair_187","back_529","skill_541","pet_73"];
         }
         else
         {
            this.ClaimRewardArr = ["set_2189","wpn_1117","hair_120","back_529","skill_541","pet_73"];
         }
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.proc.showLuckyDrawAfterPopup();
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         Out.debug(this,"onShow");
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["titleTxt"].htmlText = this.langArr[39];
         param1["freeDescTxt"].text = this.langArr[38];
         param1["sub_0"].text = this.langArr[40];
         param1["sub_1"].text = this.langArr[43];
         param1["subsub_0"].text = this.langArr[44];
         param1["subsub_1"].text = this.langArr[42];
         param1["outOfStockMc"].visible = true;
         switch(AppData.lang)
         {
            case AppData.ZH:
            case AppData.CN:
               param1["endedMc_0"].gotoAndStop("zh");
               break;
            default:
               param1["endedMc_0"].gotoAndStop("en");
         }
         Central.main.initButton(param1["claimCodeBtn"],this.gotoClaimPanel,this.langArr[29]);
         Central.main.initButton(param1["detailBtn"],this.gotoRewardListPanel,this.langArr[30]);
         if(Account.getAccountType() == Account.PREMIUM)
         {
            Central.main.disableButton(param1["getStickerBtn"],this.gotoGetStickerWebsite,this.langArr[33]);
            param1["getStickerBtn"].filters = [this.dimFilter];
            param1["getStickerBtn"]["btn"].gotoAndStop(1);
            param1["emblemBtn"].visible = false;
            param1["redMc_0"].visible = true;
            Central.main.disableButton(param1["emblemBtn"],this.showUpgradePage,"");
            param1["emblemBtn"]["txt0"].text = "";
            param1["emblemBtn"]["txt1"].text = "";
         }
         else
         {
            Central.main.disableButton(param1["getStickerBtn"],this.gotoGetStickerWebsite,this.langArr[34]);
            param1["getStickerBtn"].filters = [this.dimFilter];
            param1["getStickerBtn"]["btn"].gotoAndStop(1);
            param1["emblemBtn"].visible = true;
            param1["redMc_0"].visible = false;
            Central.main.initButton(param1["emblemBtn"],this.showUpgradePage,"");
            param1["emblemBtn"]["txt0"].text = this.langArr[36];
            param1["emblemBtn"]["txt1"].text = this.langArr[37];
         }
         _loc2_ = 0;
         while(_loc2_ < this.ClaimRewardArr.length)
         {
            GF.removeAllChild(param1["IconMc_" + _loc2_]["skillIcon"]["iconHolder"]);
            GF.removeAllChild(param1["IconMc_" + _loc2_]["rewardIcon"]["iconHolder"]);
            _loc4_ = this.ClaimRewardArr[_loc2_].split("_");
            _loc3_ = Toolkit.getDisplayData(String(_loc4_[0] + _loc4_[1]));
            if(String(_loc4_[0]).indexOf("skill") >= 0)
            {
               param1["IconMc_" + _loc2_]["skillIcon"].visible = true;
               param1["IconMc_" + _loc2_]["rewardIcon"].visible = false;
               param1["IconMc_" + _loc2_]["skillIcon"]["iconHolder"].addChild(_loc3_.mc);
            }
            else
            {
               param1["IconMc_" + _loc2_]["rewardIcon"].visible = true;
               param1["IconMc_" + _loc2_]["skillIcon"].visible = false;
               param1["IconMc_" + _loc2_]["rewardIcon"]["iconHolder"].addChild(_loc3_.mc);
            }
            Central.main.showDynamicTooltip(param1["IconMc_" + _loc2_],String("<font size=\'16\'>" + _loc3_.tooltip + "</font>"));
            _loc2_++;
         }
      }
      
      private function gotoGetStickerWebsite(param1:MouseEvent) : void
      {
         Central.main.gotoURL(String(this.langArr[35]),"_blank");
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(this.langArr[27],"Academy");
      }
      
      private function gotoRewardListPanel(param1:MouseEvent) : void
      {
         Out.debug(this,"gotoClaimPanel");
         this["panel"]["popupRewardMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowRewardList(param1:MovieClip) : void
      {
         Out.debug(this,"onShowRewardList");
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.backPanel);
         param1["titleTxt"].text = this.langArr[46];
         param1["subTitleTxt"].text = this.langArr[43];
         param1["decTxt"].htmlText = this.langArr[26];
         Central.main.initButton(param1["claimCodeBtn"],this.rewardGotoClaimPanel,this.langArr[29]);
         this.updateRewardPanel(param1);
      }
      
      private function rewardGotoClaimPanel(param1:MouseEvent = null) : void
      {
         Out.debug(this,"reward to claim");
         this["panel"]["popupRewardMc"].gotoAndPlay(Timeline.EXIT);
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 >= Data.INV_SPACE_BODYSET)
         {
            this.popUpMsg = this.langArr[4];
            this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.SHOW);
            return;
         }
         if(Central.main.getMainChar().getBackItem() != "")
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 >= Data.INV_SPACE_BACKITEM)
            {
               this.popUpMsg = this.langArr[5];
               this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.SHOW);
               return;
            }
         }
         else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length >= Data.INV_SPACE_BACKITEM)
         {
            this.popUpMsg = this.langArr[5];
            this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.SHOW);
            return;
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
         {
            this.popUpMsg = this.langArr[6];
            this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.SHOW);
            return;
         }
         this["panel"]["popupClaimCodeMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function backPanel(param1:MouseEvent = null) : void
      {
         Out.debug(this,"backPanel");
         this["panel"]["popupRewardMc"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function updateRewardPanel(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         Out.debug(this,"updateRewardPanel");
         _loc2_ = 0;
         while(_loc2_ < this.ClaimRewardArr.length)
         {
            GF.removeAllChild(param1["IconMc_" + _loc2_]["skillIcon"]["iconHolder"]);
            GF.removeAllChild(param1["IconMc_" + _loc2_]["rewardIcon"]["iconHolder"]);
            _loc4_ = this.ClaimRewardArr[_loc2_].split("_");
            _loc3_ = Toolkit.getDisplayData(String(_loc4_[0] + _loc4_[1]));
            if(String(_loc4_[0]).indexOf("skill") >= 0)
            {
               param1["IconMc_" + _loc2_]["skillIcon"].visible = true;
               param1["IconMc_" + _loc2_]["rewardIcon"].visible = false;
               param1["IconMc_" + _loc2_]["skillIcon"]["iconHolder"].addChild(_loc3_.mc);
            }
            else
            {
               param1["IconMc_" + _loc2_]["rewardIcon"].visible = true;
               param1["IconMc_" + _loc2_]["skillIcon"].visible = false;
               param1["IconMc_" + _loc2_]["rewardIcon"]["iconHolder"].addChild(_loc3_.mc);
            }
            Central.main.showDynamicTooltip(param1["IconMc_" + _loc2_],String("<font size=\'16\'>" + _loc3_.tooltip + "</font>"));
            _loc2_++;
         }
      }
      
      private function gotoClaimPanel(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SpecialReward.claimJulyPackage",[Central.main.account.getAccountSessionKey()],this.ClaimItemResponse);
      }
      
      public function onShowClaimCodeMc(param1:MovieClip) : void
      {
         Out.debug(this,"onShowClaimCodeMc");
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.backSelectPanel);
         param1["titleTxt"].text = this.langArr[46];
         param1["subtitleTxt"].text = this.langArr[9];
         param1["decTxt0"].text = this.langArr[47];
         param1["decTxt1"].text = this.langArr[48];
         param1["decTxt2"].text = this.langArr[49];
         param1["decTxt3"].text = this.langArr[50];
         param1["decTxt4"].text = this.langArr[51];
         param1["decTxt5"].text = this.langArr[52];
         param1["decTxt6"].text = this.langArr[53];
         this.updateClaimPanel(param1);
      }
      
      private function updateClaimPanel(param1:MovieClip) : void
      {
         Out.debug(this,"updateClaimPanel");
         param1["claimcodeInput_1"].maxChars = this.MAX_CHARS_ONE;
         param1["claimcodeInput_2"].maxChars = this.MAX_CHARS_TWO;
         Central.main.showDynamicTooltip(param1["tooltip1MC"],String("<font size=\'16\'>" + this.langArr[23] + "</font>"));
         Central.main.showDynamicTooltip(param1["tooltip2MC"],String("<font size=\'16\'>" + this.langArr[24] + "</font>"));
         Central.main.initButton(param1["claimItemBtn"],this.claimReward,ButtonData.CLAIMITEM);
      }
      
      private function backSelectPanel(param1:MouseEvent = null) : void
      {
         Out.debug(this,"backSelectPanel");
         this["panel"]["popupClaimCodeMc"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function claimReward(param1:MouseEvent) : void
      {
         Out.debug(this,"claimReward");
         var _loc2_:MovieClip = this["panel"]["popupClaimCodeMc"]["panel"];
         if(String(_loc2_["claimcodeInput_1"].text).length <= 0 || String(_loc2_["claimcodeInput_1"].text).length > this.MAX_CHARS_ONE || String(_loc2_["claimcodeInput_1"].text).length < this.MAX_CHARS_ONE)
         {
            this.popUpMsg = String(this.langArr[22]).replace("10",this.MAX_CHARS_ONE);
            this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.SHOW);
            _loc2_["claimcodeInput_1"].text = "";
            return;
         }
         if(String(_loc2_["claimcodeInput_2"].text).length <= 0 || String(_loc2_["claimcodeInput_2"].text).length > this.MAX_CHARS_TWO || String(_loc2_["claimcodeInput_2"].text).length < this.MAX_CHARS_TWO)
         {
            this.popUpMsg = String(this.langArr[22]).replace("10",this.MAX_CHARS_TWO);
            this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.SHOW);
            _loc2_["claimcodeInput_2"].text = "";
            return;
         }
         this.ClaimCode_1 = String(_loc2_["claimcodeInput_1"].text);
         this.ClaimCode_2 = String(_loc2_["claimcodeInput_2"].text);
         if(this.ClaimCode_1 != "" && this.ClaimCode_2 != "")
         {
            if(this.testMode)
            {
               this.ClaimItemResponse({
                  "status":1,
                  "result":{
                     "ClaimRewardResult":0,
                     "rewardID":this.ClaimRewardArr[this.selectedClaimID]
                  }
               });
            }
            else
            {
               Central.main.showAmfLoading();
               Central.main.amfClient.service("Anni4th.claimStickerGift",[Central.main.account.getAccountSessionKey(),this.ClaimCode_1,this.ClaimCode_2],this.ClaimItemResponse);
            }
         }
      }
      
      private function ClaimItemResponse(param1:Object = null) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         Out.debug(this,"ClaimItemResponse");
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(param1.message == "You do not have a claim for this package.")
            {
               if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
               {
                  Central.main.getMainMc().showWebView({"action":"show_store"});
                  return;
               }
               if(!ExternalInterface.available)
               {
                  return;
               }
               ExternalInterface.call("eval","parent.postMessage({action: \'show_store\'}, \'*\');");
               return;
            }
            Central.main.showOk(param1.message);
         }
      }
      
      public function onShowMessage(param1:MovieClip) : void
      {
         Out.debug(this,"onShowMessage");
         Central.main.initButton(param1["panel"]["okBtn"],this.hidePopupMessage,ButtonData.OK);
         param1["panel"]["decTxt"].text = this.popUpMsg;
      }
      
      private function hidePopupMessage(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hidePopupMessage");
         this.popUpMsg = "";
         this["panel"]["popupMessageMc"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onShowReward(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         Out.debug(this,"onShowReward");
         var _loc3_:Array = [];
         param1 = param1["panel"];
         param1["titleTxt"].text = this.langArr[11];
         param1["decTxt"].text = this.langArr[12];
         Central.main.initButton(param1["okBtn"],this.hideReward,ButtonData.OK);
         GF.removeAllChild(param1["IconMC"]["skillIcon"]["iconHolder"]);
         GF.removeAllChild(param1["IconMC"]["rewardIcon"]["iconHolder"]);
         _loc3_ = this.rewardID.split("_");
         _loc2_ = Toolkit.getDisplayData(String(_loc3_[0] + _loc3_[1]));
         Toolkit.DisplayDataAddInventory(_loc2_);
         if(String(_loc3_[0]).indexOf("skill") >= 0)
         {
            param1["IconMC"]["skillIcon"].visible = true;
            param1["IconMC"]["rewardIcon"].visible = false;
            param1["IconMC"]["skillIcon"]["iconHolder"].addChild(_loc2_.mc);
         }
         else
         {
            param1["IconMC"]["rewardIcon"].visible = true;
            param1["IconMC"]["skillIcon"].visible = false;
            param1["IconMC"]["rewardIcon"]["iconHolder"].addChild(_loc2_.mc);
         }
         Central.main.showDynamicTooltip(param1["IconMC"],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
         this.selectedClaimID = 0;
      }
      
      private function hideReward(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hideReward");
         this["panel"]["popupRewardMc1"].gotoAndPlay(Timeline.EXIT);
         this.backSelectPanel();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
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

