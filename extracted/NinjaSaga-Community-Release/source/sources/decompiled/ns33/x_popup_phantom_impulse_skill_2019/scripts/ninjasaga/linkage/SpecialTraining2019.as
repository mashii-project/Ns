package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol137")]
   public class SpecialTraining2019 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      private var buyList:Array = ["skill_368","skill_369"];
      
      private var langArr:Array;
      
      private var buttonStatusList:Array = new Array(2);
      
      private var buttonText:Array = [ButtonData.BUY,ButtonData.UPGRADE];
      
      private var emblemPrice:Array = [1199,1199];
      
      private var originalPrice:Array = [1499,1499];
      
      private var currentPrice:Array = new Array(2);
      
      private const SKILL_STATUS_BOUGHT:String = "BOUGHT";
      
      private const SKILL_STATUS_INVALID:String = "INVALID";
      
      private const SKILL_STATUS_VALID:String = "VALID";
      
      private var isEmblem:Boolean;
      
      private var currentBuyId:int;
      
      private var daysLeft:int;
      
      private var hasSkill:Array = new Array(2);
      
      private var price:int = 0;
      
      public function SpecialTraining2019()
      {
         addFrameScript(0,this.frame1,5,this.frame6,8,this.frame9,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(1717);
      }
      
      public function show(param1:String = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function getEventResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.daysLeft = param1.result.daysLeft;
            this.gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         param1 = param1["panel"];
         this.isEmblem = Central.main.account.getAccountType() == Central.main.account.PREMIUM;
         if(this.isEmblem)
         {
            this.currentPrice = this.emblemPrice;
            this.price = this.emblemPrice[0];
         }
         else
         {
            this.currentPrice = this.originalPrice;
            this.price = this.originalPrice[0];
         }
         if(!param1["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "忍術套裝" : "Skill Package";
         if(AppData.lang == AppData.ZH)
         {
            _loc2_ = 0;
            while(_loc2_ < 3)
            {
               _loc2_++;
            }
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < 4)
            {
               _loc2_++;
            }
         }
         param1["descTxt"].text = this.langArr[2];
         param1["skillName_0"].text = this.langArr[3];
         param1["skillName_1"].text = this.langArr[4];
         _loc2_ = 0;
         while(_loc2_ < this.buyList.length)
         {
            GF.removeAllChild(param1["iconMc_" + _loc2_]["skillIcon"]["iconHolder"]);
            GF.removeAllChild(param1["iconMc_" + _loc2_]["rewardIcon"]["iconHolder"]);
            _loc3_ = this.buyList[_loc2_].split("_");
            _loc4_ = Central.main.toolkit.getDisplayData(String(_loc3_[0] + _loc3_[1]));
            if(String(_loc3_[0]).indexOf("skill") >= 0)
            {
               param1["iconMc_" + _loc2_]["skillIcon"].visible = true;
               param1["iconMc_" + _loc2_]["rewardIcon"].visible = false;
               param1["iconMc_" + _loc2_]["skillIcon"]["iconHolder"].addChild(_loc4_.mc);
            }
            else
            {
               param1["iconMc_" + _loc2_]["rewardIcon"].visible = true;
               param1["iconMc_" + _loc2_]["skillIcon"].visible = false;
               param1["iconMc_" + _loc2_]["rewardIcon"]["iconHolder"].addChild(_loc4_.mc);
            }
            Central.main.showDynamicTooltip(param1["iconMc_" + _loc2_],String("<font size=\'16\'>" + _loc4_.tooltip + "</font>"));
            param1["originalPrice_" + _loc2_]["priceTxt"].text = String(this.originalPrice[_loc2_]);
            param1["originalPrice_" + _loc2_].visible = this.isEmblem;
            param1["price_" + _loc2_].visible = true;
            param1["price_" + _loc2_].text = String(this.currentPrice[_loc2_]);
            _loc2_++;
         }
         if(!this.isEmblem)
         {
            Central.main.initButton(param1["emblemBtn"],this.showUpgradePage,"");
         }
         else
         {
            Central.main.disableButton(param1["emblemBtn"],this.showUpgradePage,"");
         }
         param1["emblemBtn"].visible = true;
         param1["emblemTxt_0"].text = this.langArr[5];
         param1["emblemTxt_1"].text = AppData.lang == AppData.ZH ? "8折優惠" : "20% Off";
         this.updateButton();
      }
      
      private function updateButton() : void
      {
         var _loc1_:String = null;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = this["panel"];
         _loc2_ = 0;
         while(_loc2_ < this.buyList.length)
         {
            _loc1_ = this.buyList[_loc2_].replace("_","");
            this.hasSkill[_loc2_] = Central.main.getMainChar().hasItem(InventoryData.TYPE_SKILL,_loc1_);
            _loc3_["buyBtn_" + _loc2_].id = _loc2_;
            _loc2_++;
         }
         if(this.hasSkill[1] == true)
         {
            this.buttonStatusList[0] = this.SKILL_STATUS_BOUGHT;
            this.buttonStatusList[1] = this.SKILL_STATUS_BOUGHT;
         }
         else if(this.hasSkill[0] == true)
         {
            this.buttonStatusList[0] = this.SKILL_STATUS_BOUGHT;
            this.buttonStatusList[1] = this.SKILL_STATUS_VALID;
         }
         else
         {
            this.buttonStatusList[0] = this.SKILL_STATUS_VALID;
            this.buttonStatusList[1] = this.SKILL_STATUS_INVALID;
         }
         _loc2_ = 0;
         while(_loc2_ < this.buyList.length)
         {
            switch(this.buttonStatusList[_loc2_])
            {
               case this.SKILL_STATUS_BOUGHT:
                  _loc3_["buyBtn_" + _loc2_].status = this.SKILL_STATUS_BOUGHT;
                  Central.main.disableButton(_loc3_["buyBtn_" + _loc2_],this.showConfirm,this.buttonText[_loc2_]);
                  _loc3_["buyBtn_" + _loc2_].visible = false;
                  _loc3_["tick_" + _loc2_].visible = true;
                  break;
               case this.SKILL_STATUS_INVALID:
                  _loc3_["buyBtn_" + _loc2_].status = this.SKILL_STATUS_INVALID;
                  Central.main.initButton(_loc3_["buyBtn_" + _loc2_],this.showConfirm,this.buttonText[_loc2_]);
                  _loc3_["buyBtn_" + _loc2_].visible = true;
                  _loc3_["tick_" + _loc2_].visible = false;
                  break;
               case this.SKILL_STATUS_VALID:
                  _loc3_["buyBtn_" + _loc2_].status = this.SKILL_STATUS_VALID;
                  Central.main.initButton(_loc3_["buyBtn_" + _loc2_],this.showConfirm,this.buttonText[_loc2_]);
                  _loc3_["buyBtn_" + _loc2_].visible = true;
                  _loc3_["tick_" + _loc2_].visible = false;
            }
            _loc2_++;
         }
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(this.langArr[7],"Academy");
      }
      
      private function showConfirm(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         if(evt.currentTarget.status == this.SKILL_STATUS_INVALID)
         {
            this.showPopup();
            return;
         }
         if(Account.getAccountBalance() < this.currentPrice[evt.currentTarget.id])
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         this.currentBuyId = evt.currentTarget.id;
         if(this.hasSkill[0] == true)
         {
            Central.main.showConfirmation(AppData.lang == AppData.ZH ? "要使用" + this.price + "個藍幣升級嗎?" : "Are you sure to buy by using " + this.price + " Tokens?",this.buyItem,function():*
            {
            });
         }
         else
         {
            Central.main.showConfirmation(AppData.lang == AppData.ZH ? "要使用" + this.price + "個藍幣購買嗎?" : "Are you sure to buy by using " + this.price + " Tokens?",this.buyItem,function():*
            {
            });
         }
      }
      
      private function buyItem() : void
      {
         Central.main.showAmfLoading();
         if(this.hasSkill[0] == true)
         {
            Central.main.amfClient.service("LimitedPackage201904.upgradeSkillPackacge",[Central.main.account.getAccountSessionKey()],this.getBuyResponse);
         }
         else
         {
            Central.main.amfClient.service("LimitedPackage201904.buySkillPackage",[Central.main.account.getAccountSessionKey(),1],this.getBuyResponse);
         }
      }
      
      private function showPopup() : void
      {
         this["panel"]["popupMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hidePopup);
         param1["detailTxt"].text = this.langArr[8];
      }
      
      private function hidePopup(param1:MouseEvent) : void
      {
         this["panel"]["popupMc"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function getBuyResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = Central.main.itemPrototype(this.buyList[this.currentBuyId]);
            Central.main.getMainChar().addNewSkill(_loc2_);
            if(this.currentBuyId == 1)
            {
               Central.main.toolkit.removeExpiryItem(this.buyList[0]);
            }
            this.updateButton();
            Central.main.updateMenu();
            Central.main.hideAmfLoading();
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().show("Popup_IronManPackage_2019_Menu");
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.onShow(this);
      }
      
      internal function frame9() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
         this.onExit();
      }
   }
}

