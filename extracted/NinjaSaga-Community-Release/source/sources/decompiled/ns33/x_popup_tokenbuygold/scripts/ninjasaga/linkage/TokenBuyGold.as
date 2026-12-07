package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol519")]
   public class TokenBuyGold extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var packageItem:Array = [{
         "gold":[3000,0],
         "token":50
      },{
         "gold":[15000,2000],
         "token":250
      },{
         "gold":[60000,10000],
         "token":1000
      },{
         "gold":[300000,70000],
         "token":5000
      }];
      
      private var serviceWithBuyPackage:* = "CharacterService.exchangeTokenToGold";
      
      private var FREE_TOKEN:int = 2500000;
      
      private var selected:int = 1;
      
      private var choose:Boolean = false;
      
      internal var btnNum:int;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function TokenBuyGold()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["lbl_getBP"],AppData.lang == AppData.ZH ? "藍幣轉換金幣" : "Token Buy Gold",["lbl_text"],AppData.lang == AppData.ZH ? "需要更多金幣? 我有村中最好的兌換率。更優惠的\"購買金幣\"服務已經推出, 以後就能以更便宜的價錢購入了。" : "Do you need more gold? I have the best deal in village. Gold package is now available, you can cheaper gold from now on.",["tokenTxt"],String(Account.getAccountBalance()),["goldTxt"],Central.main.getMainChar().getGold()];
         this.panelContent.arrB = [["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["getEmblemBtn"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true,["convertBtn"],this.buyPackage,AppData.lang == AppData.ZH ? "轉換金幣" : "Exchange Gold",this.choose];
         this.panelContent.arrC = [["btnClose"],this.hide,true];
         this.panelContent.arrE = [];
         for(var x:int = 0; x < this.packageItem.length; x++)
         {
            this.panelContent.arrC.push(["p" + (x + 1)],this.selectGold,true);
         }
      }
      
      public function show(_frame:String = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(mc:MovieClip) : void
      {
         this.mc = mc["panel"];
         this.loadPanelContent();
         for(var x:int = 0; x < this.packageItem.length; x++)
         {
            this.mc["p" + (x + 1)].gotoAndStop(x + 1);
            if(this.packageItem[x].gold[1] != 0)
            {
               this.mc["p" + (x + 1)]["goldTxt"].text = this.packageItem[x].gold[0] + "\n+" + this.packageItem[x].gold[1];
            }
            else
            {
               this.mc["p" + (x + 1)]["goldTxt"].text = this.packageItem[x].gold[0];
            }
            this.mc["p" + (x + 1)]["tokenTxt"].text = this.packageItem[x].token;
         }
      }
      
      private function selectGold(evt:MouseEvent) : void
      {
         this.mc["p" + this.selected]["highlight"].gotoAndStop("idle");
         this.mc[evt.currentTarget.name]["highlight"].gotoAndStop("show");
         this.selected = evt.currentTarget.name.replace("p","");
         this.choose = true;
         this.loadPanelContent();
      }
      
      private function buyPackage(evt:MouseEvent) : void
      {
         Central.main.showConfirmation(this.isZh ? "你確定要使用" + this.packageItem[this.selected - 1].token + "藍幣轉換成" + (this.packageItem[this.selected - 1].gold[0] + this.packageItem[this.selected - 1].gold[1]) + " 金幣嗎?" : "Are you sure to use " + this.packageItem[this.selected - 1].token + " token to buy" + (this.packageItem[this.selected - 1].gold[0] + this.packageItem[this.selected - 1].gold[1]) + " gold ?",this.confirmBuyPackage,new Function());
      }
      
      private function confirmBuyPackage() : void
      {
         var token:int = this.FREE_TOKEN;
         if(Account.getAccountBalance() < this.packageItem[this.selected - 1].token)
         {
            Central.main.showInfo(this.isZh ? "你不夠藍幣喔" : "You don\'t have enough Token.");
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service(this.serviceWithBuyPackage,[Account.getAccountSessionKey(),this.selected],this.getBuyPackage);
      }
      
      private function getBuyPackage(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function hide(evt:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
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

