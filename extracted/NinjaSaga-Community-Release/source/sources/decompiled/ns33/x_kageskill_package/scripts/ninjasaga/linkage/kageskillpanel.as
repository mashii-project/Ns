package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol345")]
   public class kageskillpanel extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var ITEM_LIST:Array = [{
         "id":"skill900",
         "FreePrice":4999,
         "EmblemPrice":3749
      },{
         "id":"skill901",
         "FreePrice":4199,
         "EmblemPrice":2939
      }];
      
      private const TOTAL_FREE_PRICE:int = 6999;
      
      private const TOTAL_PRICE:int = 3499;
      
      private var buyType:int;
      
      private var isEmblem:Boolean = Central.main.account.getAccountType() != Central.main.account.FREE;
      
      private var confirmPoup:Boolean = false;
      
      private var kage:String;
      
      private var skill_inv:Array = [];
      
      private var skillrock:int = 0;
      
      private var resetprice:int = 250;
      
      private var resetrock:int = 100;
      
      private var cantreset:Boolean = false;
      
      private var getNum:int = -1;
      
      private var haveitem:int;
      
      private var needItem:int;
      
      private var iconData:Object;
      
      private var thisitem:Array = ["item1126","item1127","item1128","item1129","item1130"];
      
      public function kageskillpanel()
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
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "村長的學徒" : "Kage Apprenticeship",["subTitle"],this.isZh ? "禁術" : "Kinjutsu",["skill_info_0","skillName"],this.isZh ? "禁術：蟾蜍召喚攻擊" : "Kinjutsu: Summon Toad Skill",["skill_info_1","skillName"],this.isZh ? "禁術：進階蟾蜍召喚攻擊" : "Kinjutsu: Advanced Toad Skill",["discount","emblemTxt_0"],this.isZh ? "忍者紋章玩家\n可享有" : "Emblem User\nprivilege",["discount","emblemTxt_1"],this.isZh ? "7折優惠" : "30% OFF",["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")"];
         this.panelContent.arrB = [["battlebtn"],this.gotoKageBattle,this.isZh ? "戰鬥" : "Battle",true,["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["MaterialsMarket"],this.gotoMaterialHouse,this.isZh ? "村長的學徒" : "Kage Apprenticeship",!Central.main.toolkit.hasItem(this.ITEM_LIST[0].id),["buyreset"],this.buyreset,this.isZh ? "元気" : "Genki Up",Central.main.toolkit.hasItem(this.ITEM_LIST[1].id) && this.cantreset == false];
         this.panelContent.arrC = [["btnClose"],this.onClickHide,true,["discount","emblemBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrE = [["MaterialsMarket"],!Central.main.toolkit.hasItem(this.ITEM_LIST[0].id) && !Central.main.toolkit.hasItem(this.ITEM_LIST[1].id)];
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
         this.haveitem = 0;
         while(this.haveitem < 5)
         {
            this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
            this.mc["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
            this.mc["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
            Central.main.showDynamicTooltip(this.mc["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
            ++this.haveitem;
         }
         this.needItem = 0;
         while(this.needItem < 5)
         {
            this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.needItem]);
            this.mc["needItem" + this.needItem]["holder"].addChild(this.iconData.mc);
            this.mc["needItem" + this.needItem]["txt"].text = this.skillrock;
            Central.main.showDynamicTooltip(this.mc["needItem" + this.needItem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
            if(this.skillrock == 0 || Boolean(Central.main.toolkit.hasItem(this.ITEM_LIST[1].id)))
            {
               this.mc["needItem" + this.needItem].visible = false;
               this.mc["aand"].visible = false;
            }
            ++this.needItem;
         }
         _loc1_ = 0;
         while(_loc1_ < this.ITEM_LIST.length)
         {
            _loc2_ = this.ITEM_LIST[_loc1_];
            if(_loc1_ == 1)
            {
               this.panelContent.arrA.push(["skill" + _loc1_,"price"],_loc2_.FreePrice);
               this.panelContent.arrA.push(["skill" + _loc1_,"price_2"],_loc2_.EmblemPrice);
               this.panelContent.arrA.push(["skill" + _loc1_,"free1"],this.isZh ? "免費用戶" : "Free User");
               this.panelContent.arrA.push(["skill" + _loc1_,"emb1"],this.isZh ? "高級用戶" : "Emblem User");
            }
            _loc3_ = !Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_].id);
            _loc4_ = true;
            if(_loc1_ > 0)
            {
               _loc4_ = Boolean(Central.main.toolkit.hasItem(this.ITEM_LIST[_loc1_ - 1 < 0 ? 0 : _loc1_ - 1].id));
            }
            _loc5_ = Boolean(_loc3_) && _loc4_;
            if(_loc1_ == 1)
            {
               this.panelContent.arrB.push(["skill" + _loc1_,"buyBtn_free","buyBtn_1"],this.onClickBuy,this.isZh ? "購買" : "Buy",_loc5_);
               this.panelContent.arrB.push(["skill" + _loc1_,"buyBtn_emb","buyBtn_1"],this.onClickBuy,this.isZh ? "購買" : "Buy",_loc5_);
               this.panelContent.arrB.push(["skill" + _loc1_,"getEmblemBtn"],Central.main.gotoPaymentGateway,this.isZh ? "購買高級" : "Get Emblem",true);
            }
            this.panelContent.arrE.push(["tick" + _loc1_],_loc1_ <= this.getNum);
            if(_loc1_ == 1)
            {
               this.panelContent.arrE.push(["skill" + _loc1_],_loc1_ > this.getNum);
            }
            trace("i > this.getNum = " + (_loc1_ > this.getNum));
            if(_loc1_ == 1)
            {
               this.panelContent.arrE.push(["skill" + _loc1_,"buyBtn_free"],!this.isEmblem);
               this.panelContent.arrE.push(["skill" + _loc1_,"buyBtn_emb"],this.isEmblem);
               this.panelContent.arrE.push(["skill" + _loc1_,"getEmblemBtn"],!this.isEmblem);
            }
            this.panelContent.arrG.push(["skill_info_" + _loc1_,"IconMC"],_loc2_.id,"1",true);
            if(Central.main.toolkit.hasItem(_loc2_.id))
            {
               this.confirmPoup = true;
            }
            if(this.kage == "f1")
            {
               this.panelContent.arrE.push(["f1"],true);
               this.panelContent.arrE.push(["e1"],false);
               this.panelContent.arrE.push(["l1"],false);
               this.panelContent.arrE.push(["wa1"],false);
               this.panelContent.arrE.push(["wi1"],false);
               this.panelContent.arrA[5] = this.isZh ? "禁術:生命的灼熱" : "Kinjutsu: Scorch of Life";
               this.panelContent.arrA[7] = this.isZh ? "禁術：進階生命的灼熱" : "Kinjutsu: Advanced Scorch of Life";
            }
            else if(this.kage == "e1")
            {
               this.panelContent.arrE.push(["f1"],false);
               this.panelContent.arrE.push(["e1"],true);
               this.panelContent.arrE.push(["l1"],false);
               this.panelContent.arrE.push(["wa1"],false);
               this.panelContent.arrE.push(["wi1"],false);
               this.panelContent.arrA[5] = this.isZh ? "禁術:鋼鐵衝擊波" : "Kinjutsu: Iron Shockwave";
               this.panelContent.arrA[7] = this.isZh ? "禁術：進階鋼鐵衝擊波" : "Kinjutsu: Advanced Iron Shockwave";
            }
            else if(this.kage == "l1")
            {
               this.panelContent.arrE.push(["f1"],false);
               this.panelContent.arrE.push(["e1"],false);
               this.panelContent.arrE.push(["l1"],true);
               this.panelContent.arrE.push(["wa1"],false);
               this.panelContent.arrE.push(["wi1"],false);
               this.panelContent.arrA[5] = this.isZh ? "禁術:黑豹電擊" : "Kinjutsu: Black Panther Zap";
               this.panelContent.arrA[7] = this.isZh ? "禁術：進階黑豹電擊" : "Kinjutsu: Advanced Black Lightning Maul";
            }
            else if(this.kage == "wa1")
            {
               this.panelContent.arrE.push(["f1"],false);
               this.panelContent.arrE.push(["e1"],false);
               this.panelContent.arrE.push(["l1"],false);
               this.panelContent.arrE.push(["wa1"],true);
               this.panelContent.arrE.push(["wi1"],false);
               this.panelContent.arrA[5] = this.isZh ? "禁術:霧中潛伏" : "Kinjutsu: Hiding in Mist";
               this.panelContent.arrA[7] = this.isZh ? "禁術：進階霧中潛伏" : "Kinjutsu: Advanced Hiding in Mist";
            }
            else if(this.kage == "wi1")
            {
               this.panelContent.arrE.push(["f1"],false);
               this.panelContent.arrE.push(["e1"],false);
               this.panelContent.arrE.push(["l1"],false);
               this.panelContent.arrE.push(["wa1"],false);
               this.panelContent.arrE.push(["wi1"],true);
               this.panelContent.arrA[5] = this.isZh ? "禁術:時間操作" : "Kinjutsu: Time Manipulation";
               this.panelContent.arrA[7] = this.isZh ? "禁術：進階時間操作" : "Kinjutsu: Advanced Time Restoration";
            }
            _loc1_++;
         }
      }
      
      private function gotoKageBattle(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("kage_battle");
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("kage_menu");
      }
      
      private function buyreset(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         if(Central.main.account.getAccountBalance() < this.resetprice)
         {
            Central.main.showInfo(this.isZh ? "你需要" + this.resetprice + "藍幣" : "You need " + this.resetprice + "Tokens");
            return;
         }
         this.haveitem = 0;
         while(this.haveitem < 5)
         {
            if(Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]) < this.resetrock)
            {
               Central.main.showInfo(this.isZh ? "你需要 " + this.resetrock + " 精華" : "you need " + this.resetrock + " Essence(s)");
               return;
            }
            ++this.haveitem;
         }
         Central.main.showConfirmation(this.isZh ? "要使用 " + this.resetprice + " 個藍幣和" + this.resetrock + " 個五種精華重新拜師嗎?" : "Are you sure to re follow by using " + this.resetprice + " Tokens and " + this.resetrock + " Five Essence?",this.resetkage,function():*
         {
         });
      }
      
      private function resetkage() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.changeKageMission",[Account.getAccountSessionKey()],this.resetkageResponse);
      }
      
      private function resetkageResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            Central.panel.getInstance().show("kage_menu");
         }
      }
      
      private function buyItem() : void
      {
         var _loc1_:String = Central.main.getHash(this.buyType + 1);
         Central.main.showAmfLoading();
         if(this.kage == "f1")
         {
            Central.main.amfClient.service("Anni9th.upgradeKageSkillPackacge",[Account.getAccountSessionKey(),3],this.buyItemResponse);
         }
         else if(this.kage == "e1")
         {
            Central.main.amfClient.service("Anni9th.upgradeKageSkillPackacge",[Account.getAccountSessionKey(),1],this.buyItemResponse);
         }
         else if(this.kage == "l1")
         {
            Central.main.amfClient.service("Anni9th.upgradeKageSkillPackacge",[Account.getAccountSessionKey(),2],this.buyItemResponse);
         }
         else if(this.kage == "wa1")
         {
            Central.main.amfClient.service("Anni9th.upgradeKageSkillPackacge",[Account.getAccountSessionKey(),4],this.buyItemResponse);
         }
         else if(this.kage == "wi1")
         {
            Central.main.amfClient.service("Anni9th.upgradeKageSkillPackacge",[Account.getAccountSessionKey(),5],this.buyItemResponse);
         }
         this.loadPanelContent();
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
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.kageMissionStatus",[Central.main.account.getAccountSessionKey()],this.showResponseFunction);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.gotoAndPlay("show");
            if(param1.kage != null)
            {
               this.kage = param1.kage;
               if(param1.learned_kaga != null)
               {
                  if(param1.learned_kaga.length == 0)
                  {
                     this.resetprice = 250;
                  }
                  else if(param1.learned_kaga.length == 1)
                  {
                     this.resetprice = 500;
                     this.resetrock = 200;
                     this.skillrock = 100;
                  }
                  else if(param1.learned_kaga.length == 2)
                  {
                     this.resetprice = 1000;
                     this.resetrock = 400;
                     this.skillrock = 200;
                  }
                  else if(param1.learned_kaga.length == 3)
                  {
                     this.resetprice = 2000;
                     this.resetrock = 800;
                     this.skillrock = 400;
                  }
                  else if(param1.learned_kaga.length >= 4)
                  {
                     this.cantreset = true;
                     this.skillrock = 800;
                  }
               }
               if(param1.kage == "f1")
               {
                  this.ITEM_LIST = [{
                     "id":"skill889",
                     "FreePrice":4999,
                     "EmblemPrice":3749
                  },{
                     "id":"skill913",
                     "FreePrice":4499,
                     "EmblemPrice":3149
                  }];
               }
               else if(param1.kage == "e1")
               {
                  this.ITEM_LIST = [{
                     "id":"skill893",
                     "FreePrice":4999,
                     "EmblemPrice":3749
                  },{
                     "id":"skill915",
                     "FreePrice":3299,
                     "EmblemPrice":2309
                  }];
               }
               else if(param1.kage == "l1")
               {
                  this.ITEM_LIST = [{
                     "id":"skill891",
                     "FreePrice":4999,
                     "EmblemPrice":3749
                  },{
                     "id":"skill914",
                     "FreePrice":4099,
                     "EmblemPrice":2869
                  }];
               }
               else if(param1.kage == "wa1")
               {
                  this.ITEM_LIST = [{
                     "id":"skill897",
                     "FreePrice":4999,
                     "EmblemPrice":3749
                  },{
                     "id":"skill916",
                     "FreePrice":4499,
                     "EmblemPrice":3149
                  }];
               }
               else if(param1.kage == "wi1")
               {
                  this.ITEM_LIST = [{
                     "id":"skill899",
                     "FreePrice":4999,
                     "EmblemPrice":3749
                  },{
                     "id":"skill917",
                     "FreePrice":4299,
                     "EmblemPrice":3009
                  }];
               }
            }
            else
            {
               Central.panel.getInstance().show("kage_menu");
            }
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.9;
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
         this.haveitem = 0;
         while(this.haveitem < 5)
         {
            if(Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]) < this.skillrock)
            {
               Central.main.showInfo(this.isZh ? "你的精華不足" : "Not enough Essence(s)");
               return;
            }
            ++this.haveitem;
         }
         if(this.buyType != 0)
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + price + "個藍幣和" + this.skillrock + " 個五種精華升級嗎?" : "Are you sure to buy by using " + price + " Tokens and " + this.skillrock + " Five Essence?",this.buyItem,function():*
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
         Central.main.removeEventPopupPanel();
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

