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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol230")]
   public class Childrenday2018ClothingPackage extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var packageItem:Array = [{"id":"wpn1582"}];
      
      private var packageItem2:Array = Central.main.getMainChar().getGender() == 0 ? [{"id":"set2494"}] : [{"id":"set2495"}];
      
      private var packageItem3:Array = Central.main.getMainChar().getGender() == 0 ? [{"id":"hair786"}] : [{"id":"hair787"}];
      
      private const FREE_TOKEN:Array = [3000000];
      
      private const EMBLEM_TOKEN:Array = [399,299,199,500];
      
      internal var btnNum:int;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function Childrenday2018ClothingPackage()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],AppData.lang == AppData.ZH ? "忍者套裝" : "Ninja Package",["tokenTxt"],String(Account.getAccountBalance()),["goldTxt"],Central.main.getMainChar().getGold(),["price1","price_0"],String(this.FREE_TOKEN[0]),["price2","price_0"],String(this.FREE_TOKEN[0]),["price3","price_0"],String(this.FREE_TOKEN[0])];
         this.panelContent.arrB = [["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["getEmblemBtn"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true,["buyBtn_1"],this.buyPackage2,AppData.lang == AppData.ZH ? "購買" : "Buy",true,["buyBtn_2"],this.buyPackage2,AppData.lang == AppData.ZH ? "購買" : "Buy",true,["buyBtn_3"],this.buyPackage2,AppData.lang == AppData.ZH ? "購買" : "Buy",true];
         this.panelContent.arrC = [["btnClose"],this.hide,true,["convertBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrE = [["buyBtn_1"],!Central.main.toolkit.hasItem(this.packageItem[0].id),["buyBtn_2"],!Central.main.toolkit.hasItem(this.packageItem2[0].id),["buyBtn_3"],!Central.main.toolkit.hasItem(this.packageItem3[0].id),["tick1"],Central.main.toolkit.hasItem(this.packageItem[0].id),["tick2"],Central.main.toolkit.hasItem(this.packageItem2[0].id),["tick3"],Central.main.toolkit.hasItem(this.packageItem3[0].id),["price1"],!Central.main.toolkit.hasItem(this.packageItem[0].id),["price2"],!Central.main.toolkit.hasItem(this.packageItem2[0].id),["price3"],!Central.main.toolkit.hasItem(this.packageItem3[0].id)];
      }
      
      public function show(param1:String = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.8;
         }
         this.loadPanelContent();
         Central.main.showIconData(this.mc["icon_1"],this.packageItem[0].id);
         trace("Central.main.getMainChar().getGender() " + Central.main.getMainChar().getGender());
      }
      
      private function buyPackage2(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "payBtn1":
               this.btnNum = 1;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.EMBLEM_TOKEN[0] + "藍幣購買嗎?" : "Are you sure to use " + this.EMBLEM_TOKEN[0] + " token to buy?",this.confirmBuyPackage,new Function());
               break;
            case "payBtn2":
               this.btnNum = 2;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.EMBLEM_TOKEN[1] + "藍幣購買嗎?" : "Are you sure to use " + this.EMBLEM_TOKEN[1] + " token to buy?",this.confirmBuyPackage,new Function());
               break;
            case "payBtn3":
               this.btnNum = 3;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.EMBLEM_TOKEN[2] + "藍幣購買嗎?" : "Are you sure to use " + this.EMBLEM_TOKEN[2] + " token to buy?",this.confirmBuyPackage,new Function());
               break;
            case "payBtn4":
               this.btnNum = 5;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.EMBLEM_TOKEN[3] + "藍幣購買嗎?" : "Are you sure to use " + this.EMBLEM_TOKEN[3] + " token to buy?",this.confirmBuyPackage,new Function());
               break;
            case "buyBtn_1":
               this.btnNum = 1;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.FREE_TOKEN[0] + "金幣購買嗎?" : "Are you sure to use " + this.FREE_TOKEN[0] + " gold to buy?",this.confirmBuyPackage,new Function());
               break;
            case "buyBtn_2":
               this.btnNum = 2;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.FREE_TOKEN[0] + "金幣購買嗎?" : "Are you sure to use " + this.FREE_TOKEN[0] + " gold to buy?",this.confirmBuyPackage,new Function());
               break;
            case "buyBtn_3":
               this.btnNum = 3;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.FREE_TOKEN[0] + "金幣購買嗎?" : "Are you sure to use " + this.FREE_TOKEN[0] + " gold to buy?",this.confirmBuyPackage,new Function());
         }
      }
      
      private function confirmBuyPackage() : void
      {
         if(Central.main.getMainChar().getGold() < this.FREE_TOKEN[0] && this.btnNum == 1)
         {
            Central.main.showInfo(this.isZh ? "你不夠金幣喔" : "You don\'t have enough Gold.");
            return;
         }
         if(Central.main.getMainChar().getGold() < this.FREE_TOKEN[0] && this.btnNum == 2)
         {
            Central.main.showInfo(this.isZh ? "你不夠金幣喔" : "You don\'t have enough Gold.");
            return;
         }
         if(Central.main.getMainChar().getGold() < this.FREE_TOKEN[0] && this.btnNum == 3)
         {
            Central.main.showInfo(this.isZh ? "你不夠金幣喔" : "You don\'t have enough Gold.");
            return;
         }
         if(this.btnNum == 1 && !Central.main.toolkit.checkInventoryByArray([this.packageItem[0].id]))
         {
            Central.main.showInfo(Central.main.langLib.get(348));
            return;
         }
         if(this.btnNum == 2 && !Central.main.toolkit.checkInventoryByArray([this.packageItem2[0].id]))
         {
            Central.main.showInfo(Central.main.langLib.get(348));
            return;
         }
         if(this.btnNum == 3 && !Central.main.toolkit.checkInventoryByArray([this.packageItem3[0].id]))
         {
            Central.main.showInfo(Central.main.langLib.get(348));
            return;
         }
         if(this.btnNum != 1 && this.btnNum != 2 && this.btnNum != 3 && this.btnNum != 4 && this.btnNum != 5)
         {
            Central.main.showInfo(Central.main.langLib.get(348));
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ChildrensDay2018.buyPackage",[Account.getAccountSessionKey(),this.btnNum,Central.main.getHash(String(this.btnNum))],this.getBuyPackage);
      }
      
      private function getBuyPackage(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.showInfo(this.isZh ? "購買成功~" : "Buy Successful~");
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().show("childrenday_mainmenu_2018");
      }
      
      private function onExit() : void
      {
         Central.panel.getInstance().show("childrenday_mainmenu_2018");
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
      }
   }
}

