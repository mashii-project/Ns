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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol64")]
   public class getmask extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var langArr:Array = new Array();
      
      private var reward1:String;
      
      private var reward2:String;
      
      private var serfun:String;
      
      private var giftObj:Object;
      
      private var giftToken:int = 0;
      
      private var buyType:int;
      
      private var isEmblem:Boolean = Central.main.account.getAccountType() != Central.main.account.FREE;
      
      private var confirmPoup:Boolean = false;
      
      private var skill_inv:Array = [];
      
      private var getNum:int = -1;
      
      internal var btnNum:int;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      public function getmask()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,15,this.frame16,28,this.frame29);
      }
      
      override protected function setPanelContent() : void
      {
         var i:int = 0;
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "免費口罩" : "FREE Mask",["txt"],this.isZh ? "二選一" : "Choose either one of them",["txt2"],this.isZh ? "*每個角色只能領取一個" : "* You can only claim once per character",["Ortxt"],this.isZh ? "或" : "OR"];
         this.panelContent.arrB = [["claimBtn1"],this.buyPackage2,AppData.lang == AppData.ZH ? "領取" : "Claim",true,["claimBtn2"],this.buyPackage2,AppData.lang == AppData.ZH ? "領取" : "Claim",true];
         this.panelContent.arrC = [["btnClose"],this.onClickHide,true];
         this.panelContent.arrE = [];
         this.panelContent.arrF = [];
      }
      
      private function buyPackage2(evt:MouseEvent) : void
      {
         switch(evt.currentTarget.name)
         {
            case "claimBtn1":
               this.btnNum = 1;
               this.confirmBuyPackage();
               break;
            case "claimBtn2":
               this.btnNum = 2;
               this.confirmBuyPackage();
         }
      }
      
      private function confirmBuyPackage() : void
      {
         this.serfun = this.giftObj.server_func;
         Central.main.showAmfLoading();
         Central.main.amfClient.service(this.serfun,[Account.getAccountSessionKey(),this.btnNum],this.getBuyPackage);
      }
      
      private function getBuyPackage(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.showInfo(this.isZh ? "領取成功~" : "Claim Successful~");
            this.loadPanelContent();
            Central.main.hideAmfLoading();
            Central.main.updateMenu();
            --Central.main.onceGiftLeft;
            ++Central.main.thisonceGift;
            this.gotoAndPlay("exit");
            Central.main.proc.streamStartEvents();
         }
      }
      
      public function show() : void
      {
         var length:int = int(Central.main.onceGift.length);
         this.giftObj = Central.main.onceGift[length - Central.main.onceGiftLeft];
         this.gotoAndPlay("show");
      }
      
      public function onShow(mc:MovieClip) : void
      {
         this.mc = mc["panelMC"];
         this.loadPanelContent();
         this.reward1 = this.giftObj.select_reward[1];
         this.reward2 = this.giftObj.select_reward[2];
         var itemData1:Array = this.reward1.split("_");
         var itemData2:Array = this.reward2.split("_");
         Central.main.showIconData(this.mc["icon_1"],itemData1[0] + itemData1[1]);
         Central.main.showIconData(this.mc["icon_2"],itemData2[0] + itemData2[1]);
      }
      
      private function onClickHide(evt:MouseEvent) : void
      {
         this.gotoAndPlay("exit");
         --Central.main.onceGiftLeft;
         ++Central.main.thisonceGift;
         Central.main.removeEventPopupPanel();
         Central.main.proc.streamStartEvents();
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame16() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

