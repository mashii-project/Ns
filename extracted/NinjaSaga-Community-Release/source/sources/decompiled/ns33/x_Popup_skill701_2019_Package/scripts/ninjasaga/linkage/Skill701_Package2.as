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
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol478")]
   public class Skill701_Package2 extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var packageItem:Array = Central.main.getMainChar().getGender() == 0 ? ["skill700","skill701"] : ["skill700","skill701"];
      
      private var serviceWithBuyPackage:* = "LimitedPackage201904.buySkillPackage2";
      
      private const FREE_TOKEN:Array = ["2199","2899"];
      
      private const EMBLEM_TOKEN:Array = ["1499","1999"];
      
      private var isPlayings:Boolean = true;
      
      private var buyType:int;
      
      private var menu:String = "Popup_IronManPackage_2019_Menu2";
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function Skill701_Package2()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "禁術：靈魂脈衝" : "Kinjutsu: Soul Impulse",["skillName"],this.isZh ? "禁術：靈魂脈衝" : "Kinjutsu: Soul Impulse",["skillName2"],this.isZh ? "禁術：進階靈魂脈衝" : "Kinjutsu: Advance Soul Impulse",["free1"],this.isZh ? "普通用戶" : "Free User",["free2"],this.isZh ? "普通用戶" : "Free User",["emb1"],this.isZh ? "高級用戶" : "Emblem User",["emb2"],this.isZh ? "高級用戶" : "Emblem User",["emblemTxt_0"],this.isZh ? "忍者紋章玩家\n可享有" : "Emblem User\nprivilege",["emblemTxt_1"],this.isZh ? "7折優惠" : "30% OFF",["bonus1"],this.isZh ? "額外獎勵" : "Bonus",["bonus2"],this.isZh ? "額外獎勵" : "Bonus",["titleTxt2"],this.langArr[2],["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")",["price_1"],this.FREE_TOKEN[0],["price_2"],this.EMBLEM_TOKEN[0],["price_3"],this.FREE_TOKEN[1],["price_4"],this.EMBLEM_TOKEN[1]];
         this.panelContent.arrB = [["buyBtn_1","buyBtn_1"],this.buyPackage,ButtonData.BUY,Account.getAccountType() != Account.PREMIUM,["buyBtn_2","buyBtn_1"],this.buyPackage,ButtonData.BUY,Account.getAccountType() == Account.PREMIUM,["buyBtn_3","buyBtn_1"],this.buyPackage,this.isZh ? "確認升級" : "Upgrade",Account.getAccountType() != Account.PREMIUM && Central.main.getMainChar().hasSkill(this.packageItem[0]),["buyBtn_4","buyBtn_1"],this.buyPackage,this.isZh ? "確認升級" : "Upgrade",Account.getAccountType() == Account.PREMIUM && Central.main.getMainChar().hasSkill(this.packageItem[0]),["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["replay"],this.replay,this.isZh ? "重播" : "Replay",this.isPlayings == false,["getEmblemBtn"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true,["getEmblemBtn2"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true];
         this.panelContent.arrE = [["buyBtn_1","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["buyBtn_3","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["buyBtn_1","tick"],false,["buyBtn_3","tick"],false,["buyBtn_2","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && Account.getAccountType() == Account.PREMIUM && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["buyBtn_4","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account.getAccountType() == Account.PREMIUM,["buyBtn_2","tick"],false,["buyBtn_4","tick"],false,["tick"],Central.main.getMainChar().hasSkill(this.packageItem[0]) || Central.main.getMainChar().hasSkill(this.packageItem[1]),["tick2"],Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_2"]
         ,!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["free1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["emb1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_2"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_3"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["free2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["emb2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["emblemBtn1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["emblemBtn2"],!Central
         .main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_3"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["box"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["box2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["getEmblemBtn"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && Account.getAccountType() == Account.FREE && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["getEmblemBtn2"],Central.main.getMainChar().hasSkill(this.packageItem[0]) && Account.getAccountType() == Account.FREE];
         this.panelContent.arrC = [["btnClose"],this.hide,true,["emblemBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrG = [["Icon_0"],this.packageItem[0],"1",false,["Icon_1"],this.packageItem[1],"1",false];
      }
      
      public function show() : void
      {
         this.gotoAndPlay("show");
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleX = 0.75;
            this.mc.scaleY = 0.75;
            this.mc.x += 100;
         }
         this.loadPanelContent();
      }
      
      private function replay(param1:MouseEvent) : void
      {
         this.isPlayings = true;
         this.loadPanelContent();
         this.mc["skill"].gotoAndPlay(2);
      }
      
      public function skillFinish() : void
      {
         this.isPlayings = false;
         this.loadPanelContent();
      }
      
      private function buyPackage(param1:MouseEvent) : void
      {
         this.buyType = int(param1.currentTarget.parent.name.replace("buyBtn_",""));
         if(this.buyType > 2)
         {
            this.buyType = 1;
         }
         else
         {
            this.buyType = 0;
         }
         var _loc2_:int = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[this.buyType]) : int(this.FREE_TOKEN[this.buyType]);
         Central.main.showConfirmation(this.langArr[1].replace("[token]",_loc2_),this.confirmBuyPackage,new Function());
      }
      
      private function confirmBuyPackage() : void
      {
         var _loc1_:int = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[this.buyType]) : int(this.FREE_TOKEN[this.buyType]);
         if(Account.getAccountBalance() < _loc1_)
         {
            Central.main.showInfo(Central.main.langLib.get(19));
            return;
         }
         Central.main.showAmfLoading();
         if(this.buyType == 0)
         {
            Central.main.amfClient.service(this.serviceWithBuyPackage,[Account.getAccountSessionKey(),1],this.getBuyPackage);
         }
         else
         {
            Central.main.amfClient.service("LimitedPackage201904.upgradeSkillPackacge2",[Account.getAccountSessionKey()],this.getBuyPackage);
         }
      }
      
      private function getBuyPackage(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[this.buyType]) : int(this.FREE_TOKEN[this.buyType]);
            Central.main.showInfo(this.isZh ? "購買成功" : "Buy Successful.");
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
         Central.panel.getInstance().show("Popup_IronManPackage_2019_Menu2");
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

