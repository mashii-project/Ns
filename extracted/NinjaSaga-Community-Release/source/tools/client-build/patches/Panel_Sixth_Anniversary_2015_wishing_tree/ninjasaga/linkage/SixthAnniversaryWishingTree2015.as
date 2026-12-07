package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.Toolkit;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#333333", frameRate="24")]
   public class SixthAnniversaryWishingTree2015 extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var rewardList:Array = ["xp0","gold0","tp0","token0","item503","wpn1214","wpn1215"];
      
      private var rewardItem:String;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var tokenToPay:int;
      
      private var showResponse:Object;
      
      private var packageType:int;
      
      private var popupMc:MovieClip;
      
      private var treeplaying:Boolean = false;
      
      public function SixthAnniversaryWishingTree2015()
      {
         super();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "許願樹" : (this.isEn ? "Wishing Tree" : "árbol de deseos"),["popupRewardList","panel","titleTxt"],this.isZh ? "獎品清單" : (this.isEn ? "Reward List" : "lista de recompensas"),["popupRewardList","panel","dec1Txt"],this.isZh ? "隱藏獎品" : (this.isEn ? "Secret Reward" : "recompensa secreta"),["popupRewardList","panel","dec2Txt"],this.isZh ? "其他獎品" : (this.isEn ? "Other Reward" : "otra recompensa"),["emb","emblemTxt_0"],this.isZh ? "忍者紋章玩家每天可享有2次搖樹" : "Emblem users can spin\ntwice a day",["desctxt"],this.isZh ? "每一個帳戶每天只能參加許願樹一次; 高級用户每天則可抽獎兩次。\n\n許願樹會在伺服器時間00:00時更新。" : (this.isEn ? "Cada cuenta puede participar en el árbol de deseo solamenta una vez al día. Los usuarios del emblem lo pueden echar dos veces al dia. El árbol de deseo se renueva cada dia a las 00:00 hora del servidor." : "Each account can only take part in the wishing tree once a day. Emblem users can draw it twice a day.\nWishing tree renews every day at 00:00 Server Time."),["goldTxt"]
         ,Central.main.getMainChar().getGold(),["tokenTxt"],Account.getAccountBalance()];
         this.panelContent.arrB = [["claimBtn"],this.confirmBuy,this.isZh ? "許願" : (this.isEn ? "Wish" : "deseo"),Central.main.extraData.wishing_tree_time > 0 && this.treeplaying == false,["rewardListBtn"],this.showPopup,this.isZh ? "獎品清單" : (this.isEn ? "Reward List" : "lista de recompensas"),this.treeplaying == false,["emb","emblemBtn"],Central.main.gotoPaymentGateway,"",this.treeplaying == false];
         this.panelContent.arrE = [["btnClose"],this.treeplaying == false,["claimBtn"],this.treeplaying == false,["rewardListBtn"],this.treeplaying == false];
         this.panelContent.arrC = [["btnClose"],this.hidePopupAndBack,true,["popupRewardList","panel","btnClose"],this.hidePopup,true];
         this.panelContent.arrG = [["tree","right1","IconMc_0"],"wpn1","1"];
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("material_house");
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
         Central.main.proc.streamStartEvents();
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         this.showResponse = param1;
         Central.main.hideAmfLoading();
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.75;
         }
         if(Account.getAccountType() == Account.PREMIUM)
         {
            this.mc["emb"].visible = false;
         }
         this.addEventListener(Event.ENTER_FRAME,this.leaf);
         this.loadPanelContent();
      }
      
      private function confirmBuy(param1:MouseEvent) : void
      {
         var _loc2_:Array = ["wpn1","item503"];
         if(!Toolkit.checkInventoryByArray(_loc2_))
         {
            Central.main.showInfo(Central.main.langLib.get(348));
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("WishingTree.claimWishingTreeReward",[Central.main.account.getAccountSessionKey()],this.getBuyResponse);
      }
      
      private function getBuyResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         this.treeplaying = true;
         this.loadPanelContent();
         this.mc["tree"].gotoAndPlay(Timeline.SHOW);
         this.showResponse = param1;
      }
      
      public function leaf(param1:Event) : void
      {
         var _loc2_:Number = NumberUtil.getRandom();
         if(_loc2_ < 0.02)
         {
            if(this.mc["tree"].currentFrame == 81 || this.mc["tree"].currentFrame == 1)
            {
               this.mc["tree"].gotoAndPlay(81);
            }
         }
         if(_loc2_ < 0.022)
         {
            _loc2_ = Math.round(NumberUtil.randomInt(1,12));
            if(this.mc["tree"]["leaf_move"]["leaf" + _loc2_].currentFrame == 1)
            {
               this.mc["tree"]["leaf_move"]["leaf" + _loc2_].visible = true;
               this.mc["tree"]["leaf_move"]["leaf" + _loc2_].gotoAndPlay(1);
            }
         }
      }
      
      public function spinfinish() : void
      {
         if(Central.main.validateAmfResponse(this.showResponse))
         {
            --Central.main.extraData.wishing_tree_time;
            this.treeplaying = false;
            this.loadPanelContent();
         }
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "rewardListBtn":
               this.mc["popupRewardList"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "popupRewardList":
               // GENJUTSU: the prizes the tree shakes now, when they are not its own (the Anniversary
               // Festival's tree: Ninja Sage's anniversary prizes; extraData.wishing_tree_rewards, by
               // slot: four other rewards, then three secret ones)
               if(Central.main.extraData.wishing_tree_rewards is Array && Central.main.extraData.wishing_tree_rewards.length == this.rewardList.length)
               {
                  this.rewardList = Central.main.extraData.wishing_tree_rewards;
               }
               _loc2_ = 0;
               while(_loc2_ < this.rewardList.length)
               {
                  Central.main.showIconData(param1["IconMc2_" + _loc2_],this.rewardList[_loc2_]);
                  _loc2_++;
               }
               break;
            case "tutorialMc":
         }
         this.loadPanelContent();
      }
      
      private function hidePopupAndBack(param1:MouseEvent) : *
      {
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
   }
}

