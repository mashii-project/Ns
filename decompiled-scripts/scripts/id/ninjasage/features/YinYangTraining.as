package id.ninjasage.features
{
   import Managers.NinjaSage;
   import Popups.Confirmation;
   import Storage.Character;
   import Storage.GameData;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import id.ninjasage.EventHandler;
   
   public dynamic class YinYangTraining extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var trainingData:Array = [];
      
      private var selectedBuySkill:int = -1;
      
      private var response:Object;
      
      private var confirmation:Confirmation;
      
      private var eventHandler:EventHandler;
      
      private var main:*;
      
      public function YinYangTraining(param1:*, param2:*)
      {
         var _loc3_:Object = GameData.get("yinyang2025");
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.training.length)
         {
            this.trainingData.push({
               "skillId":_loc3_.training[_loc4_].id,
               "skillPrice":_loc3_.training[_loc4_].price,
               "skillName":_loc3_.training[_loc4_].name
            });
            _loc4_++;
         }
         super();
         this.main = param1;
         this.panelMC = param2.panelMC;
         this.eventHandler = new EventHandler();
         this.initUI();
      }
      
      private function initUI() : void
      {
         this.panelMC.tokenTxt.text = Character.account_tokens;
         this.panelMC.txt_title.text = "Get Now!";
         this.eventHandler.addListener(this.panelMC.btnClose,MouseEvent.CLICK,this.closePanel);
         this.eventHandler.addListener(this.panelMC.getMoreBtn,MouseEvent.CLICK,this.openRecharge);
         var _loc1_:int = 0;
         while(_loc1_ < 2)
         {
            NinjaSage.loadItemIcon(this.panelMC["Icon_" + _loc1_],this.trainingData[_loc1_].skillId);
            this.panelMC["skillName" + _loc1_].text = this.trainingData[_loc1_].skillName;
            this.panelMC["box" + _loc1_]["price_0"].text = this.trainingData[_loc1_].skillPrice[0];
            this.panelMC["box" + _loc1_]["price_1"].text = this.trainingData[_loc1_].skillPrice[1];
            this.eventHandler.addListener(this.panelMC["box" + _loc1_].buyBtn_0,MouseEvent.CLICK,this.showConfirmationSkill);
            this.eventHandler.addListener(this.panelMC["box" + _loc1_].buyBtn_1,MouseEvent.CLICK,this.showConfirmationSkill);
            if(Character.account_type == 1)
            {
               this.panelMC["box" + _loc1_].getEmblemBtn.visible = false;
               this.panelMC["box" + _loc1_].buyBtn_0.visible = false;
               this.panelMC["box" + _loc1_].buyBtn_1.visible = true;
            }
            else
            {
               this.panelMC["box" + _loc1_].getEmblemBtn.visible = true;
               this.panelMC["box" + _loc1_].buyBtn_0.visible = true;
               this.panelMC["box" + _loc1_].buyBtn_1.visible = false;
            }
            this.panelMC["tick" + _loc1_].visible = false;
            if(Character.hasSkill(this.trainingData[_loc1_].skillId) > 0 || Boolean(Character.hasSkill(this.trainingData[1].skillId)))
            {
               this.panelMC["box" + _loc1_].buyBtn_0.visible = false;
               this.panelMC["box" + _loc1_].buyBtn_1.visible = false;
               this.panelMC["tick" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function showConfirmationSkill(param1:MouseEvent) : void
      {
         var e:MouseEvent = param1;
         this.confirmation = new Confirmation();
         this.selectedBuySkill = e.currentTarget.parent.name.replace("box","");
         this.confirmation.txtMc.txt.text = "Confirm buying " + this.trainingData[this.selectedBuySkill].skillName + " for " + this.trainingData[this.selectedBuySkill].skillPrice[Character.account_type] + " tokens ?";
         this.eventHandler.addListener(this.confirmation.btn_close,MouseEvent.CLICK,function(param1:MouseEvent):*
         {
            GF.removeAllChild(confirmation);
         });
         this.eventHandler.addListener(this.confirmation.btn_confirm,MouseEvent.CLICK,this.buyPackage);
         this.panelMC.addChild(this.confirmation);
      }
      
      private function buyPackage(param1:MouseEvent) : void
      {
         GF.removeAllChild(this.confirmation);
         this.main.loading(true);
         this.main.amf_manager.service("YinYangEvent.buySkill",[Character.char_id,Character.sessionkey,this.selectedBuySkill],this.buyResponse);
      }
      
      private function buyResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.main.giveReward(1,this.trainingData[this.selectedBuySkill].skillId,"anniversary");
            Character.updateSkills(this.trainingData[this.selectedBuySkill].skillId,true);
            if(this.selectedBuySkill > 0)
            {
               Character.updateSkills(this.trainingData[this.selectedBuySkill - 1].skillId,false);
            }
            Character.account_tokens = int(Character.account_tokens) - this.trainingData[this.selectedBuySkill].skillPrice[Character.account_type];
            this.panelMC.tokenTxt.text = Character.account_tokens;
            this.initUI();
            this.main.HUD.setBasicData();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function openRecharge(param1:MouseEvent) : void
      {
         this.main.loadPanel("Panels.Recharge");
      }
      
      private function closePanel(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         this.eventHandler.removeAllEventListeners();
         this.main.removeExternalSwfPanel();
         NinjaSage.clearLoader();
         NinjaSage.clearEventListener();
         this.trainingData = [];
         this.main = null;
         this.eventHandler = null;
         this.response = null;
         GF.removeAllChild(this.panelMC);
         this.panelMC = null;
      }
   }
}

