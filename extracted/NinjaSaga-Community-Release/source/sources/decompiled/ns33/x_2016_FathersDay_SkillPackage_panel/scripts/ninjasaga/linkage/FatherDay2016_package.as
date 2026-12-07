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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol333")]
   public class FatherDay2016_package extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var packageItem:Array = ["skill418","skill500"];
      
      private var serviceWithBuyPackage:* = "FathersDay2016.buySkillPackage";
      
      private const FREE_TOKEN:Array = ["2499","1999"];
      
      private const EMBLEM_TOKEN:Array = ["1499","1199"];
      
      private var buyType:int;
      
      private var menu:String = "Panel_FathersDay2016_special_enemy";
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function FatherDay2016_package()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["textTitle"],this.isZh ? "忍術套裝" : "Skill Package",["skillName"],this.isZh ? "禁術：完美揮擊" : "Kinjutsu: Patriarchal Faith",["skillName2"],this.isZh ? "禁術：神奇全壘打" : "Kinjutsu: Patriarchal Devotion",["free1"],this.isZh ? "普通用戶" : "Free User",["free2"],this.isZh ? "普通用戶" : "Free User",["emb1"],this.isZh ? "高級用戶" : "Emblem User",["emb2"],this.isZh ? "高級用戶" : "Emblem User",["emblemTxt_0"],this.isZh ? "忍者紋章玩家\n可享有" : "Emblem User\nprivilege",["emblemTxt_1"],this.isZh ? "6折優惠" : "40% OFF",["titleTxt2"],this.langArr[2],["tokenTxt"],String(Account.getAccountBalance()),["price_1"],this.FREE_TOKEN[0],["price_2"],this.EMBLEM_TOKEN[0],["price_3"],this.FREE_TOKEN[1],["price_4"],this.EMBLEM_TOKEN[1],["MtokenTxt"],Central.main.extraData.totalMCoin + "(" + Central.main.extraData.MCoin + ")"];
         this.panelContent.arrB = [["buyBtn_1","buyBtn_1"],this.buyPackage,ButtonData.BUY,Account.getAccountType() != Account.PREMIUM,["buyBtn_2","buyBtn_1"],this.buyPackage,ButtonData.BUY,Account.getAccountType() == Account.PREMIUM,["buyBtn_3","buyBtn_1"],this.buyPackage,this.isZh ? "確認升級" : "Upgrade",Account.getAccountType() != Account.PREMIUM && Central.main.getMainChar().hasSkill(this.packageItem[0]),["buyBtn_4","buyBtn_1"],this.buyPackage,this.isZh ? "確認升級" : "Upgrade",Account.getAccountType() == Account.PREMIUM && Central.main.getMainChar().hasSkill(this.packageItem[0]),["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["getMoreMBtn"],Central.main.gotoPaymentGateway,"",true,["getEmblemBtn"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true,["getEmblemBtn2"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true];
         this.panelContent.arrE = [["buyBtn_1","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["buyBtn_3","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["buyBtn_1","tick"],false,["buyBtn_3","tick"],false,["buyBtn_2","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && Account.getAccountType() == Account.PREMIUM && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["buyBtn_4","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account.getAccountType() == Account.PREMIUM,["buyBtn_2","tick"],false,["buyBtn_4","tick"],false,["tick"],Central.main.getMainChar().hasSkill(this.packageItem[0]) || Central.main.getMainChar().hasSkill(this.packageItem[1]),["tick2"],Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_2"]
         ,!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["free1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["emb1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_2"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_3"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["free2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["emb2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["emblemBtn1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) || !Central.main
         .getMainChar().hasSkill(this.packageItem[1]),["emblemBtn2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_3"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["box"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["box2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["getEmblemBtn"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["getEmblemBtn2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account.getAccountType() == Account.FREE];
         this.panelContent.arrC = [["closeBtn"],this.hide,true,["emblemBtn"],Central.main.gotoPaymentGateway,true];
         var _loc1_:String = Central.main.getMainChar().getGender() == 0 ? "set1420" : "set1421";
         this.panelContent.arrG = [["Icon_0"],this.packageItem[0],"1",false,["Icon_1"],this.packageItem[1],"1",false,["Icon_2"],_loc1_,"1",false];
         trace("!Central.main.getMainChar().hasSkill(this.packageItem[0]) = " + !Central.main.getMainChar().hasSkill(this.packageItem[0]));
      }
      
      public function show() : void
      {
         trace("show 1");
         this.gotoAndPlay("show");
         trace("show 2");
      }
      
      public function onShow(param1:MovieClip) : void
      {
         trace("onshow");
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.8;
         }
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
            Central.main.amfClient.service(this.serviceWithBuyPackage,[Account.getAccountSessionKey()],this.getBuyPackage);
         }
         else
         {
            Central.main.amfClient.service("FathersDay2016.upgradeSkillPackacge",[Account.getAccountSessionKey()],this.getBuyPackage);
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

