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
   
   public dynamic class SummerTraining extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var rewardData:Array = [];
      
      private var price:int;
      
      private var selectedBuy:int;
      
      private var confirmation:Confirmation;
      
      private var eventHandler:EventHandler;
      
      private var main:*;
      
      public function SummerTraining(param1:*, param2:*)
      {
         var _loc3_:Object = GameData.get("summer2025");
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.training.length)
         {
            this.rewardData.push({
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
         var _loc2_:MovieClip = null;
         this.eventHandler.addListener(this.panelMC.btnClose,MouseEvent.CLICK,this.closePanel);
         var _loc1_:int = 0;
         while(_loc1_ < this.rewardData.length)
         {
            _loc2_ = this.panelMC.contentMC["Item_" + _loc1_];
            _loc2_.skillName.text = this.rewardData[_loc1_].skillName;
            NinjaSage.loadItemIcon(_loc2_.iconMC,this.rewardData[_loc1_].skillId);
            _loc1_++;
         }
         this.panelMC.contentMC["Item_0"].tick.visible = false;
         this.panelMC.contentMC["Item_1"].tick.visible = false;
         this.main.initButton(this.panelMC.contentMC["Item_0"].skill.buyBtn_1.buyBtn,this.showConfirmation,"Buy");
         this.main.initButton(this.panelMC.contentMC["Item_0"].skill.buyBtn_2.buyBtn,this.showConfirmation,"Buy");
         this.panelMC.contentMC["Item_0"].skill.price_1.text = this.rewardData[0].skillPrice[0];
         this.panelMC.contentMC["Item_0"].skill.price_2.text = this.rewardData[0].skillPrice[1];
         if(Character.hasSkill(this.rewardData[0].skillId))
         {
            this.panelMC.contentMC["Item_0"].tick.visible = true;
            this.panelMC.contentMC["Item_0"].skill.buyBtn_1.buyBtn.visible = false;
            this.panelMC.contentMC["Item_0"].skill.buyBtn_2.buyBtn.visible = false;
         }
         this.main.initButton(this.panelMC.contentMC["Item_1"].skill.buyBtn_1.buyBtn,this.showConfirmation,"Buy");
         this.main.initButton(this.panelMC.contentMC["Item_1"].skill.buyBtn_2.buyBtn,this.showConfirmation,"Buy");
         this.panelMC.contentMC["Item_1"].skill.price_1.text = this.rewardData[1].skillPrice[0];
         this.panelMC.contentMC["Item_1"].skill.price_2.text = this.rewardData[1].skillPrice[1];
         if(Character.hasSkill(this.rewardData[1].skillId))
         {
            this.panelMC.contentMC["Item_1"].tick.visible = true;
            this.panelMC.contentMC["Item_1"].skill.buyBtn_1.buyBtn.visible = false;
            this.panelMC.contentMC["Item_1"].skill.buyBtn_2.buyBtn.visible = false;
         }
         if(Character.account_type == 1)
         {
            this.panelMC.contentMC["Item_0"].skill.getEmblemBtn.visible = false;
            this.panelMC.contentMC["Item_0"].skill.buyBtn_1.visible = false;
            this.panelMC.contentMC["Item_1"].skill.getEmblemBtn.visible = false;
            this.panelMC.contentMC["Item_1"].skill.buyBtn_1.visible = false;
         }
         else
         {
            this.panelMC.contentMC["Item_0"].skill.getEmblemBtn.visible = true;
            this.panelMC.contentMC["Item_0"].skill.buyBtn_2.visible = false;
            this.main.initButton(this.panelMC.contentMC["Item_0"].skill.getEmblemBtn,this.openRecharge,"GET EMBLEM");
            this.panelMC.contentMC["Item_1"].skill.getEmblemBtn.visible = true;
            this.panelMC.contentMC["Item_1"].skill.buyBtn_2.visible = false;
            this.main.initButton(this.panelMC.contentMC["Item_1"].skill.getEmblemBtn,this.openRecharge,"GET EMBLEM");
         }
      }
      
      private function showConfirmation(param1:MouseEvent) : void
      {
         var target:int;
         var e:MouseEvent = param1;
         this.selectedBuy = e.currentTarget.parent.parent.parent.name.replace("Item_","");
         target = e.currentTarget.parent.name == "buyBtn_2" ? 1 : 0;
         this.confirmation = new Confirmation();
         this.price = this.rewardData[this.selectedBuy].skillPrice[target];
         this.confirmation.txtMc.txt.text = "Confirm buying " + this.rewardData[this.selectedBuy].skillName + " for " + this.price + " tokens?";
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
         this.confirmation = null;
         this.main.loading(true);
         this.main.amf_manager.service("SummerEvent2025.buySkill",[Character.char_id,Character.sessionkey,this.selectedBuy],this.buyResponse);
      }
      
      private function buyResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.main.giveReward(1,this.rewardData[this.selectedBuy].skillId,"summer");
            Character.updateSkills(this.rewardData[this.selectedBuy].skillId,true);
            Character.account_tokens = int(Character.account_tokens) - this.price;
            if(this.selectedBuy > 0)
            {
               Character.updateSkills(this.rewardData[0].skillId,false);
            }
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
         this.rewardData = [];
         this.main = null;
         this.eventHandler = null;
         this.confirmation = null;
         GF.removeAllChild(this.panelMC);
         this.panelMC = null;
      }
   }
}

