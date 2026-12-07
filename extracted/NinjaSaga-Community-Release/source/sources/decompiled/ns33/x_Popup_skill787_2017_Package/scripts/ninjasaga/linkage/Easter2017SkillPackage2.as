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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol284")]
   public class Easter2017SkillPackage2 extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var packageItem:Array = ["skill787","skill803"];
      
      private const FREE_TOKEN:Array = ["6999","249"];
      
      private const EMBLEM_TOKEN:Array = ["5599","199"];
      
      private var _isPlaying:Boolean = true;
      
      private var buyType:int;
      
      private var btnNum:int;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function Easter2017SkillPackage2()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "限定忍術套裝" : "Limited Skill Package",["skillName"],this.isZh ? "禁術：秘傳兔子拳法" : "Kinjutsu: Esoteric Rabbit Boxing",["skillName2"],this.isZh ? "禁術：究極兔子拳法" : "Kinjutsu: Extreme Rabbit Boxing",["free1"],this.isZh ? "普通用戶" : "Free User",["free2"],this.isZh ? "普通用戶" : "Free User",["emb1"],this.isZh ? "高級用戶" : "Emblem User",["emb2"],this.isZh ? "高級用戶" : "Emblem User",["emblemTxt_0"],this.isZh ? "忍者紋章玩家\n可享有" : "Emblem User\nprivilege",["emblemTxt_1"],this.isZh ? "8折優惠" : "20% OFF",["tokenTxt"],String(Account.getAccountBalance()),["price_1"],this.FREE_TOKEN[0],["price_2"],this.EMBLEM_TOKEN[0],["price_3"],this.FREE_TOKEN[1],["price_4"],this.EMBLEM_TOKEN[1]];
         this.panelContent.arrB = [["btn_token1","buyBtn_1"],this.buyPackage,ButtonData.BUY,Account.getAccountType() != Account.PREMIUM,["btn_token2","buyBtn_1"],this.buyPackage,ButtonData.BUY,Account.getAccountType() == Account.PREMIUM,["btn_token3","buyBtn_1"],this.buyPackage2,ButtonData.BUY,Account.getAccountType() != Account.PREMIUM,["btn_token4","buyBtn_1"],this.buyPackage2,ButtonData.BUY,Account.getAccountType() == Account.PREMIUM,["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["EmblemBtn3"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true,["EmblemBtn4"],Central.main.gotoPaymentGateway,ButtonData.GET_EMBLEM,true];
         this.panelContent.arrE = [["btn_token1","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["btn_token3","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]) && Central.main.getMainChar().hasSkill(this.packageItem[0]),["btn_token1","tick"],false,["btn_token2","tick"],false,["btn_token2","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account.getAccountType() == Account.PREMIUM,["btn_token4","buyBtn_1"],!Central.main.getMainChar().hasSkill(this.packageItem[1]) && Central.main.getMainChar().hasSkill(this.packageItem[0]) && Account.getAccountType() == Account.PREMIUM,["btn_token3","tick"],false,["btn_token4","tick"],false,["tick"],Central.main.getMainChar().hasSkill(this.packageItem[0]) || Central.main.getMainChar().hasSkill(this.packageItem[1]),["tick2"],Central.main.getMainChar().hasSkill(this.packageItem[1])
         ,["price_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_2"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["free1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["emb1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_1"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_2"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_3"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["coin_4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_3"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["price_4"],!Central
         .main.getMainChar().hasSkill(this.packageItem[1]),["free2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["emb2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["EmblemBtn3"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account.getAccountType() == Account.FREE,["EmblemBtn4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account.getAccountType() == Account.FREE,["emblemBtn2"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["emblemBtn4"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["box"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]),["box2"],!Central.main.getMainChar().hasSkill(this.packageItem[1]),["EmblemBtn"],!Central.main.getMainChar().hasSkill(this.packageItem[0]) && !Central.main.getMainChar().hasSkill(this.packageItem[1]) && Account
         .getAccountType() == Account.FREE];
         this.panelContent.arrC = [["btnClose"],this.hide,true,["emblemBtn"],Central.main.gotoPaymentGateway,true,["emblemBtn2"],Central.main.gotoPaymentGateway,true];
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
            this.mc.scaleY = 0.8;
         }
         this.loadPanelContent();
      }
      
      public function skillFinish() : void
      {
         this._isPlaying = false;
         this.loadPanelContent();
      }
      
      private function buyPackage(param1:MouseEvent) : void
      {
         this.buyType = int(param1.currentTarget.parent.name.replace("buyBtn_",""));
         if(this.buyType > 2)
         {
            this.buyType = 1;
            this.btnNum = 1;
         }
         else
         {
            this.buyType = 0;
            this.btnNum = 2;
         }
         var _loc2_:int = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[this.buyType]) : int(this.FREE_TOKEN[this.buyType]);
         Central.main.showConfirmation(this.langArr[1].replace("[token]",_loc2_),this.confirmBuyPackage,new Function());
      }
      
      private function buyPackage2(param1:MouseEvent) : void
      {
         var _loc2_:int = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[1]) : int(this.FREE_TOKEN[1]);
         Central.main.showConfirmation(this.langArr[1].replace("[token]",_loc2_),this.confirmBuyPackage2,new Function());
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
         Central.main.amfClient.service("EasterEvent2017.buySkill2",[Account.getAccountSessionKey()],this.getBuyPackage);
      }
      
      private function confirmBuyPackage2() : void
      {
         var _loc1_:int = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[1]) : int(this.FREE_TOKEN[1]);
         if(Account.getAccountBalance() < _loc1_)
         {
            Central.main.showInfo(Central.main.langLib.get(19));
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("EasterEvent2017.upgradeSkill2",[Account.getAccountSessionKey()],this.getBuyPackage2);
      }
      
      private function getBuyPackage(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[this.buyType]) : int(this.FREE_TOKEN[this.buyType]);
            Central.main.showInfo(this.isZh ? "購買成功~" : "Buy Successful~");
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function getBuyPackage2(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = Account.getAccountType() == Account.PREMIUM ? int(this.EMBLEM_TOKEN[1]) : int(this.FREE_TOKEN[1]);
            Central.main.showInfo(this.isZh ? "購買成功~" : "Buy Successful~");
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

