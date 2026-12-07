package id.ninjasage.features
{
   import Managers.NinjaSage;
   import Storage.Character;
   import Storage.GameData;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import id.ninjasage.EventHandler;
   
   public dynamic class IndependenceSpending extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var eventHandler:EventHandler;
      
      private var main:*;
      
      private var response:Object;
      
      private var rewardData:Array = [];
      
      private var targetClaim:int;
      
      public function IndependenceSpending(param1:*, param2:*)
      {
         var _loc3_:Object = GameData.get("independence2025");
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.spending.length)
         {
            this.rewardData.push({
               "rewardId":_loc3_.spending[_loc4_].id.replace("%s",Character.character_gender),
               "rewardReq":_loc3_.spending[_loc4_].requirement,
               "rewardQty":_loc3_.spending[_loc4_].quantity
            });
            _loc4_++;
         }
         super();
         this.main = param1;
         this.panelMC = param2.panelMC;
         this.eventHandler = new EventHandler();
         this.getData();
      }
      
      private function getData() : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("IndependenceEvent2025.getSpendingRewards",[Character.char_id,Character.sessionkey],this.onGetEventData);
      }
      
      private function onGetEventData(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.response = param1;
            this.initUI();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
            this.destroy();
         }
      }
      
      private function initUI() : void
      {
         this.eventHandler.addListener(this.panelMC.btnClose,MouseEvent.CLICK,this.closePanel);
         this.panelMC.tokenTxt.text = this.response.spent;
         var _loc1_:int = 0;
         while(_loc1_ < 13)
         {
            this.panelMC["IconMc_" + _loc1_].tokenTxt.text = this.rewardData[_loc1_].rewardReq;
            this.panelMC["arrowMc_" + _loc1_].visible = false;
            if(this.response.spent < this.rewardData[_loc1_].rewardReq || this.response.rewards[_loc1_] == true)
            {
               this.main.initButtonDisable(this.panelMC["IconMc_" + _loc1_].claimBtn,this.claimReward,"Claim");
               this.panelMC["IconMc_" + _loc1_].claimBtn.visible = false;
               this.panelMC["IconMc_" + _loc1_].IconMc.lockMC.visible = true;
            }
            else
            {
               this.main.initButton(this.panelMC["IconMc_" + _loc1_].claimBtn,this.claimReward,"Claim");
               this.panelMC["IconMc_" + _loc1_].claimBtn.visible = true;
               this.panelMC["IconMc_" + _loc1_].IconMc.lockMC.visible = false;
            }
            if(this.response.rewards[_loc1_] == true)
            {
               this.panelMC["IconMc_" + _loc1_].IconMc.tickMC.visible = true;
               this.panelMC["IconMc_" + _loc1_].IconMc.lockMC.visible = false;
            }
            else
            {
               this.panelMC["IconMc_" + _loc1_].IconMc.tickMC.visible = false;
            }
            this.panelMC["IconMc_" + _loc1_].IconMc.amountTxt.visible = false;
            this.panelMC["IconMc_" + _loc1_].IconMc.ownedTxt.visible = false;
            if(Character.hasSkill(this.rewardData[_loc1_].rewardId) > 0)
            {
               this.panelMC["IconMc_" + _loc1_].IconMc.ownedTxt.visible = true;
               this.panelMC["IconMc_" + _loc1_].IconMc.ownedTxt.text = "Owned";
            }
            if(Character.isItemOwned(this.rewardData[_loc1_].rewardId) > 0)
            {
               this.panelMC["IconMc_" + _loc1_].IconMc.ownedTxt.visible = true;
               this.panelMC["IconMc_" + _loc1_].IconMc.ownedTxt.text = "Owned";
            }
            if(this.rewardData[_loc1_].rewardQty > 1)
            {
               this.panelMC["IconMc_" + _loc1_].IconMc.amountTxt.visible = true;
               this.panelMC["IconMc_" + _loc1_].IconMc.amountTxt.text = "x" + String(this.rewardData[_loc1_].rewardQty);
            }
            NinjaSage.loadItemIcon(this.panelMC["IconMc_" + _loc1_].IconMc,this.rewardData[_loc1_].rewardId);
            _loc1_++;
         }
      }
      
      private function claimReward(param1:MouseEvent) : void
      {
         this.targetClaim = param1.currentTarget.parent.name.replace("IconMc_","");
         this.main.loading(false);
         this.main.amf_manager.service("IndependenceEvent2025.claimSpendingRewards",[Character.char_id,Character.sessionkey,this.rewardData[this.targetClaim].rewardReq],this.onRewardClaimed);
      }
      
      private function onRewardClaimed(param1:Object) : void
      {
         if(param1.status == 1)
         {
            Character.addRewards(this.rewardData[this.targetClaim].rewardId);
            this.main.giveReward(1,this.rewardData[this.targetClaim].rewardId,"independence");
            this.response.rewards[this.targetClaim] = true;
            this.initUI();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function closePanel(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         this.eventHandler.removeAllEventListeners();
         NinjaSage.clearLoader();
         NinjaSage.clearEventListener();
         this.main = null;
         this.eventHandler = null;
         this.response = null;
         this.rewardData.length = 0;
         GF.removeAllChild(this.panelMC);
         this.panelMC = null;
      }
   }
}

