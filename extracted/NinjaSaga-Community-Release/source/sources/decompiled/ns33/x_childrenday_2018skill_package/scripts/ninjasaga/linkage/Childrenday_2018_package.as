package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol240")]
   public class Childrenday_2018_package extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private const ITEM_LIST:Array = [{
         "id":"skill872",
         "FreePrice":299,
         "EmblemPrice":199
      }];
      
      private const TOTAL_FREE_PRICE:int = 6999;
      
      private const TOTAL_PRICE:int = 3499;
      
      private var buyType:int;
      
      private var isEmblem:Boolean = Central.main.account.getAccountType() != Central.main.account.FREE;
      
      private var confirmPoup:Boolean = false;
      
      private var skill_inv:Array = [];
      
      private var getNum:int = -1;
      
      public function Childrenday_2018_package()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
      }
      
      override protected function setPanelContent() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:* = false;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "忍術套裝" : "Skill Package",["subTitle"],this.isZh ? "禁術" : "Kinjutsu",["skill_info_0","skillName"],this.isZh ? "電子世界的雷銳箭" : "Game World Lightning Arrow Strike",["discount","emblemTxt_0"],this.isZh ? "忍者紋章玩家\n可享有" : "Emblem User\nprivilege",["discount","emblemTxt_1"],this.isZh ? "67折優惠" : "33% OFF",["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")"];
         this.panelContent.arrB = [["getMoreBtn"],Central.main.gotoPaymentGateway,"",true];
         this.panelContent.arrC = [["btnClose"],this.onClickHide,true,["discount","emblemBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrE = [];
         this.panelContent.arrF = [];
         this.skill_inv = [];
         _loc1_ = 0;
         while(_loc1_ < this.ITEM_LIST.length)
         {
            this.skill_inv.push(Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_].id));
            _loc1_++;
         }
         this.getNum = -1;
         _loc1_ = 0;
         while(_loc1_ < this.ITEM_LIST.length)
         {
            if(Boolean(this.skill_inv[_loc1_]) && this.getNum == -1)
            {
               this.getNum = _loc1_;
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.ITEM_LIST.length)
         {
            _loc2_ = this.ITEM_LIST[_loc1_];
            this.panelContent.arrA.push(["skill" + _loc1_,"price"],_loc2_.FreePrice);
            this.panelContent.arrA.push(["skill" + _loc1_,"price_2"],_loc2_.EmblemPrice);
            this.panelContent.arrA.push(["skill" + _loc1_,"free1"],this.isZh ? "免費用戶" : "Free User");
            this.panelContent.arrA.push(["skill" + _loc1_,"emb1"],this.isZh ? "高級用戶" : "Emblem User");
            _loc3_ = !Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_].id);
            _loc4_ = true;
            if(_loc1_ > 0)
            {
               _loc4_ = Boolean(Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_ - 1 < 0 ? 0 : _loc1_ - 1].id));
            }
            _loc5_ = Boolean(_loc3_) && _loc4_;
            this.panelContent.arrB.push(["skill" + _loc1_,"buyBtn_free","buyBtn_1"],this.onClickBuy,this.isZh ? "購買" : "Buy",_loc5_);
            this.panelContent.arrB.push(["skill" + _loc1_,"buyBtn_emb","buyBtn_1"],this.onClickBuy,this.isZh ? "購買" : "Buy",_loc5_);
            this.panelContent.arrB.push(["skill" + _loc1_,"getEmblemBtn"],Central.main.gotoPaymentGateway,this.isZh ? "購買高級" : "Get Emblem",true);
            this.panelContent.arrE.push(["tick" + _loc1_],_loc1_ <= this.getNum);
            this.panelContent.arrE.push(["skill" + _loc1_],_loc1_ > this.getNum);
            trace("i > this.getNum = " + (_loc1_ > this.getNum));
            this.panelContent.arrE.push(["skill" + _loc1_,"buyBtn_free"],!this.isEmblem);
            this.panelContent.arrE.push(["skill" + _loc1_,"buyBtn_emb"],this.isEmblem);
            this.panelContent.arrE.push(["skill" + _loc1_,"getEmblemBtn"],!this.isEmblem);
            this.panelContent.arrG.push(["skill_info_" + _loc1_,"IconMC"],_loc2_.id,"1",true);
            if(Central.main.toolkit.hasItem(_loc2_.id))
            {
               this.confirmPoup = true;
            }
            _loc1_++;
         }
      }
      
      private function buyItem() : void
      {
         var _loc1_:String = Central.main.getHash(this.buyType + 1);
         Central.main.showAmfLoading();
         if(this.buyType == 0)
         {
            Central.main.amfClient.service("ChildrensDay2018.buySkillPackage",[Account.getAccountSessionKey(),1],this.buyItemResponse);
         }
      }
      
      private function buyItemResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function checkAllItem() : Boolean
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.ITEM_LIST.length)
         {
            if(!Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_].id))
            {
               return false;
            }
            _loc1_++;
         }
         return true;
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
      
      private function onClickHide(param1:MouseEvent) : void
      {
         this.gotoAndPlay("exit");
      }
      
      private function gotoBank(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("Panel_tokenBank");
      }
      
      private function checkHasAllSkill() : Boolean
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.ITEM_LIST.length)
         {
            if(Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_].id) == true)
            {
               _loc2_++;
            }
            _loc1_++;
         }
         if(_loc2_ == this.ITEM_LIST.length)
         {
            return false;
         }
         return true;
      }
      
      private function onClickBuy(param1:MouseEvent) : void
      {
         var price:int = 0;
         var evt:MouseEvent = param1;
         this.buyType = int(evt.currentTarget.parent.parent.name.replace("skill",""));
         if(this.buyType < 0 || this.buyType > 1)
         {
            return;
         }
         price = this.isEmblem ? int(this.ITEM_LIST[this.buyType].EmblemPrice) : int(this.ITEM_LIST[this.buyType].FreePrice);
         if(Central.main.account.getAccountBalance() < price)
         {
            Central.main.showInfo(this.isZh ? "你的藍幣不足" : "Not enough Token(s)");
            return;
         }
         if(this.buyType != 0)
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + price + "個藍幣升級嗎?" : "Are you sure to buy by using " + price + " Tokens?",this.buyItem,function():*
            {
            });
         }
         else
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + price + "個藍幣購買嗎?" : "Are you sure to buy by using " + price + " Tokens?",this.buyItem,function():*
            {
            });
         }
      }
      
      public function onExit() : void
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
         this.onExit();
      }
   }
}

