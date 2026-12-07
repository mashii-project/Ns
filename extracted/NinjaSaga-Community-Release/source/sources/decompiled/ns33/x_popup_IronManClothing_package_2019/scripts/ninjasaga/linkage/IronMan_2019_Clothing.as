package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol519")]
   public class IronMan_2019_Clothing extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var packageItem:Array = Central.main.getMainChar().getGender() == 0 ? [{"id":"set2654"},{"id":"hair834"}] : [{"id":"set2655"},{"id":"hair835"}];
      
      private var serviceWithBuyPackage:* = "LimitedPackage201904.buyPackage";
      
      private var FREE_TOKEN:int = 299;
      
      internal var btnNum:int;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function IronMan_2019_Clothing()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],AppData.lang == AppData.ZH ? "限定套裝" : "Limited Package",["titleTxt2"],AppData.lang == AppData.ZH ? "穿上新型套裝並成為正義的鋼鐵忍者! 感受強力的能量增幅。" : "Be the iron ninja of justice with the new clothing package! Feel the surge of power.",["skillName_2"],AppData.lang == AppData.ZH ? "免費" : "Free",["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")",["price_0"],this.FREE_TOKEN];
         this.panelContent.arrB = [["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["getEmblemBtn"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true,["buyBtn_2","buyBtn_1"],this.buyPackage,ButtonData.BUY,true,["buyBtn_0"],this.buyPackage,AppData.lang == AppData.ZH ? "換取" : "Claim",true];
         this.panelContent.arrC = [["btnClose"],this.hide,true,["convertBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrE = [["buyBtn_2","buyBtn_1"],!Central.main.toolkit.hasItem(this.packageItem[0].id),["buyBtn_2","tick"],Central.main.toolkit.hasItem(this.packageItem[0].id),["price_0"],!Central.main.toolkit.hasItem(this.packageItem[0].id),["tokenIcon_0"],!Central.main.toolkit.hasItem(this.packageItem[0].id),["box"],!Central.main.toolkit.hasItem(this.packageItem[0].id),["getEmblemBtn"],!Central.main.toolkit.hasItem(this.packageItem[0].id)];
      }
      
      public function show(param1:String = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.8;
         }
         this.loadPanelContent();
         var _loc2_:int = 0;
         while(_loc2_ < this.packageItem.length)
         {
            Central.main.showIconData(this.mc["icon_" + _loc2_],this.packageItem[_loc2_].id);
            _loc2_++;
         }
      }
      
      private function buyPackage(param1:MouseEvent) : void
      {
         var _loc2_:int = this.FREE_TOKEN;
         switch(param1.currentTarget.name)
         {
            case "buyBtn_1":
               this.btnNum = 1;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.FREE_TOKEN + "藍幣購買嗎?" : "Are you sure to use " + this.FREE_TOKEN + " Tokens to buy?",this.confirmBuyPackage,new Function());
               break;
            case "buyBtn_0":
               this.btnNum = 2;
               this.confirmBuyPackage();
         }
      }
      
      private function confirmBuyPackage() : void
      {
         var _loc1_:int = this.FREE_TOKEN;
         if(Central.main.account.getAccountBalance() < _loc1_ && this.btnNum == 1)
         {
            Central.main.showInfo(this.isZh ? "你不夠藍幣喔" : "You don\'t have enough Tokens.");
            return;
         }
         if(!Central.main.toolkit.checkInventoryByArray([this.packageItem[this.btnNum - 1].id]))
         {
            Central.main.showInfo(Central.main.langLib.get(348));
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service(this.serviceWithBuyPackage,[Account.getAccountSessionKey(),1],this.getBuyPackage);
      }
      
      private function getBuyPackage(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function hide(param1:MouseEvent = null) : void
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
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame15() : *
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

