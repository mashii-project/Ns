package id.ninjasage.features
{
   import Combat.BattleManager;
   import Combat.BattleVars;
   import Managers.NinjaSage;
   import Managers.StatManager;
   import Popups.Confirmation;
   import Storage.Character;
   import Storage.EnemyInfo;
   import Storage.GameData;
   import com.hurlant.crypto.Crypto;
   import com.hurlant.util.Hex;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import id.ninjasage.EventHandler;
   import id.ninjasage.Util;
   
   public class HalloweenMenu extends MovieClip
   {
      
      private var main:*;
      
      private var panelMC:MovieClip;
      
      private var eventHandler:EventHandler;
      
      private var confirmation:Confirmation;
      
      private var response:Object;
      
      private var bossData:Array;
      
      private var milestoneData:Array;
      
      private var currentPage:int;
      
      private var totalPage:int;
      
      private var REFILL_PRICE:int = 50;
      
      public function HalloweenMenu(param1:*, param2:*)
      {
         var _loc5_:int = 0;
         var _loc3_:Object = GameData.get("halloween2025");
         var _loc4_:* = {"level":Character.character_lvl};
         super();
         this.bossData = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.bosses.length)
         {
            this.bossData.push({
               "bossId":_loc3_.bosses[_loc5_].id,
               "bossName":_loc3_.bosses[_loc5_].name,
               "bossDescription":_loc3_.bosses[_loc5_].description,
               "bossLevel":[int(Character.character_lvl) + _loc3_.bosses[_loc5_].levels[0],int(Character.character_lvl) + _loc3_.bosses[_loc5_].levels[1]],
               "bossGold":int(Util.calculateFromString(_loc3_.bosses[_loc5_].gold,_loc4_)),
               "bossXp":int(Util.calculateFromString(_loc3_.bosses[_loc5_].gold,_loc4_)),
               "bossReward":_loc3_.bosses[_loc5_].rewards,
               "bossBackground":_loc3_.bosses[_loc5_].background
            });
            _loc5_++;
         }
         this.milestoneData = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.milestone_battle.length)
         {
            this.milestoneData.push({
               "rewardId":_loc3_.milestone_battle[_loc5_].id.replace("%s",Character.character_gender),
               "rewardReq":_loc3_.milestone_battle[_loc5_].requirement,
               "rewardQty":_loc3_.milestone_battle[_loc5_].quantity
            });
            _loc5_++;
         }
         this.main = param1;
         this.panelMC = param2.panelMC;
         this.eventHandler = this.main.eventHandler;
         this.main.handleVillageHUDVisibility(false);
         this.getEventData();
      }
      
      private function getEventData() : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("HalloweenEvent2025.getBattleData",[Character.char_id,Character.sessionkey],this.onGetEventData);
      }
      
      private function onGetEventData(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.response = param1;
            this.updateEnergy();
            this.initUI();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function updateEnergy() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < 8)
         {
            this.panelMC.bossDetailMc.content.energyMC["heart_" + _loc1_].visible = false;
            if(this.response.energy > _loc1_)
            {
               this.panelMC.bossDetailMc.content.energyMC["heart_" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function initUI() : void
      {
         this.panelMC.milestoneMC.visible = false;
         this.panelMC.rewardListMC.visible = false;
         this.panelMC.bossDetailMc.visible = false;
         this.panelMC.rulesMC.visible = false;
         this.eventHandler.addListener(this.panelMC.menuMC.content.btn_close,MouseEvent.CLICK,this.closePanel);
         this.eventHandler.addListener(this.panelMC.menuMC.content.rewardListBtn,MouseEvent.CLICK,this.openRewardList);
         this.eventHandler.addListener(this.panelMC.menuMC.content.gachaBtn,MouseEvent.CLICK,this.openGacha);
         this.eventHandler.addListener(this.panelMC.menuMC.content.battleBtn,MouseEvent.CLICK,this.openBossDetail);
         this.eventHandler.addListener(this.panelMC.menuMC.content.trainingBtn,MouseEvent.CLICK,this.openTraining);
         this.eventHandler.addListener(this.panelMC.menuMC.content.materialMarketBtn,MouseEvent.CLICK,this.openMaterialMarket);
      }
      
      private function refillConfirmation(param1:MouseEvent) : void
      {
         var e:MouseEvent = param1;
         this.confirmation = new Confirmation();
         this.confirmation.txtMc.txt.text = "Are you sure to refill full energy for " + this.REFILL_PRICE + " tokens?";
         this.eventHandler.addListener(this.confirmation.btn_close,MouseEvent.CLICK,function():*
         {
            GF.removeAllChild(confirmation);
         });
         this.eventHandler.addListener(this.confirmation.btn_confirm,MouseEvent.CLICK,this.refillAmf);
         this.panelMC.addChild(this.confirmation);
      }
      
      public function refillAmf(param1:MouseEvent) : *
      {
         GF.removeAllChild(this.confirmation);
         this.main.loading(true);
         this.main.amf_manager.service("HalloweenEvent2025.refillEnergy",[Character.char_id,Character.sessionkey],this.refillResponse);
      }
      
      private function refillResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.response.energy = param1.energy;
            Character.account_tokens = int(Character.account_tokens) - this.REFILL_PRICE;
            this.main.HUD.setBasicData();
            this.updateEnergy();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function openBossDetail(param1:MouseEvent) : void
      {
         this.panelMC.bossDetailMc.visible = true;
         var _loc2_:MovieClip = this.panelMC.bossDetailMc.content;
         this.eventHandler.addListener(_loc2_.btnClose,MouseEvent.CLICK,this.closeBossDetail);
         this.eventHandler.addListener(_loc2_.attackBtn,MouseEvent.CLICK,this.startBattle);
         this.eventHandler.addListener(_loc2_.energyMC.heartBtn,MouseEvent.CLICK,this.refillConfirmation);
         this.eventHandler.addListener(_loc2_.milestoneBtn,MouseEvent.CLICK,this.openMilestone);
         this.eventHandler.addListener(_loc2_.rulesBtn,MouseEvent.CLICK,this.openRules);
         this.eventHandler.addListener(_loc2_.pageMC.btn_prev,MouseEvent.CLICK,this.changePage);
         this.eventHandler.addListener(_loc2_.pageMC.btn_next,MouseEvent.CLICK,this.changePage);
         this.currentPage = 1;
         this.totalPage = this.bossData.length;
         this.updateBossDetail();
         this.updatePageText();
      }
      
      private function updateBossDetail() : void
      {
         var _loc1_:MovieClip = this.panelMC.bossDetailMc.content;
         var _loc2_:* = this.bossData[this.currentPage - 1].bossId[0];
         _loc1_.nameTxt.text = this.bossData[this.currentPage - 1].bossName;
         _loc1_.lvMc.lvLow.txt.text = this.bossData[this.currentPage - 1].bossLevel[0];
         _loc1_.lvMc.lvHigh.txt.text = this.bossData[this.currentPage - 1].bossLevel[1];
         _loc1_.goldMc.txt.text = this.bossData[this.currentPage - 1].bossGold;
         _loc1_.xpMc.txt.text = this.bossData[this.currentPage - 1].bossXp;
         _loc1_.enemyMc.gotoAndStop(this.currentPage);
         _loc1_.enemyMc.mc.lock.visible = false;
         if(this.currentPage == 5 && !this.response.final_boss_unlocked)
         {
            _loc1_.enemyMc.mc.lock.visible = true;
         }
         _loc1_.killMC.killTxt.text = this.response.kill_counts[_loc2_] + "/25 Kills";
         var _loc3_:int = 0;
         while(_loc3_ < 5)
         {
            _loc1_["rewardItem" + _loc3_].visible = false;
            if(this.bossData[this.currentPage - 1].bossReward.length > _loc3_)
            {
               _loc1_["rewardItem" + _loc3_].visible = true;
               NinjaSage.loadItemIcon(_loc1_["rewardItem" + _loc3_].holder,this.bossData[this.currentPage - 1].bossReward[_loc3_],"icon");
            }
            _loc3_++;
         }
      }
      
      private function openRules(param1:MouseEvent) : void
      {
         this.panelMC.rulesMC.visible = true;
         this.eventHandler.addListener(this.panelMC.rulesMC.content.btnClose,MouseEvent.CLICK,this.closeRules);
      }
      
      private function closeRules(param1:MouseEvent) : void
      {
         this.panelMC.rulesMC.visible = false;
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btn_next":
               if(this.totalPage > this.currentPage)
               {
                  ++this.currentPage;
               }
               break;
            case "btn_prev":
               if(this.currentPage > 1)
               {
                  --this.currentPage;
               }
         }
         this.updateBossDetail();
         this.updatePageText();
      }
      
      private function updatePageText() : void
      {
         this.panelMC.bossDetailMc.content.pageMC.txt_page.text = this.currentPage + "/" + this.totalPage;
      }
      
      private function startBattle(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = this.bossData[this.currentPage - 1].bossId[0];
         Character.christmas_boss_num = this.currentPage - 1;
         Character.christmas_boss_id = _loc6_;
         _loc2_ = StatManager.calculate_stats_with_data("agility");
         _loc3_ = EnemyInfo.getCopy(_loc6_);
         _loc5_ = "id:" + _loc3_["enemy_id"] + "|hp:" + _loc3_["enemy_hp"] + "|agility:" + _loc3_["enemy_agility"];
         _loc4_ = Hex.fromArray(Crypto.getHash("sha256").hash(Crypto.bytesArray(String(Character.char_id) + String(_loc6_) + _loc5_ + String(_loc2_))));
         this.main.loading(true);
         this.main.amf_manager.service("HalloweenEvent2025.startBattle",[Character.char_id,_loc6_,_loc2_,_loc5_,_loc4_,Character.sessionkey],this.onStartEventAmf);
      }
      
      private function onStartEventAmf(param1:Object) : void
      {
         var _loc2_:int = 0;
         this.main.loading(false);
         if(param1.status == 1)
         {
            if(param1.hash != Hex.fromArray(Crypto.getHash("sha256").hash(Crypto.bytesArray(String(Character.christmas_boss_id) + param1.code + Character.char_id))))
            {
               this.main.showMessage(param1.result);
               return;
            }
            Character.is_halloween_event = true;
            Character.battle_code = param1.code;
            Character.mission_id = this.bossData[this.currentPage - 1].bossBackground;
            this.main.combat = this.main.loadPanel("Combat.Battle",true);
            BattleManager.init(this.main.combat,this.main,BattleVars.EVENT_MATCH,Character.mission_id);
            BattleManager.addPlayerToTeam("player","char_" + Character.char_id);
            _loc2_ = 0;
            while(_loc2_ < this.bossData[this.currentPage - 1].bossId.length)
            {
               BattleManager.addPlayerToTeam("enemy",this.bossData[this.currentPage - 1].bossId[_loc2_]);
               _loc2_++;
            }
            BattleManager.startBattle();
            this.destroy();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function closeBossDetail(param1:MouseEvent) : void
      {
         this.panelMC.bossDetailMc.visible = false;
      }
      
      private function openMilestone(param1:MouseEvent) : *
      {
         this.panelMC.milestoneMC.visible = true;
         this.panelMC.milestoneMC.content.txt_title.text = "Halloween Milestone";
         this.eventHandler.addListener(this.panelMC.milestoneMC.content.btnClose,MouseEvent.CLICK,this.closeMilestone);
         this.main.loading(true);
         this.main.amf_manager.service("HalloweenEvent2025.getBonusRewards",[Character.char_id,Character.sessionkey,0],this.openMilestoneRewards);
         var _loc2_:* = 0;
         while(_loc2_ < 8)
         {
            this.panelMC.milestoneMC.content["requiredBattleTxt" + _loc2_].text = String(this.milestoneData[_loc2_].rewardReq) + " Battles";
            this.panelMC.milestoneMC.content["iconMc" + _loc2_].amountTxt.text = this.milestoneData[_loc2_].rewardQty <= 1 ? "" : "x" + this.milestoneData[_loc2_].rewardQty;
            this.panelMC.milestoneMC.content["iconMc" + _loc2_].ownedTxt.visible = false;
            if(Character.hasSkill(this.milestoneData[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC.content["iconMc" + _loc2_].ownedTxt.visible = true;
               this.panelMC.milestoneMC.content["iconMc" + _loc2_].ownedTxt.text = "Owned";
            }
            if(Character.isItemOwned(this.milestoneData[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC.content["iconMc" + _loc2_].ownedTxt.visible = true;
               this.panelMC.milestoneMC.content["iconMc" + _loc2_].ownedTxt.text = "Owned";
            }
            NinjaSage.loadItemIcon(this.panelMC.milestoneMC.content["iconMc" + _loc2_],this.milestoneData[_loc2_].rewardId);
            _loc2_++;
         }
      }
      
      private function openMilestoneRewards(param1:Object) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         this.main.loading(false);
         if(param1.status == 1)
         {
            _loc2_ = 0;
            while(_loc2_ < 8)
            {
               this.panelMC.milestoneMC.content.txt_draws.text = "You\'ve Battles " + param1.milestone + " times !";
               _loc3_ = param1.rewards[_loc2_] == false && param1.milestone >= this.milestoneData[_loc2_].rewardReq ? true : false;
               this.panelMC.milestoneMC.content["btn_claim_" + _loc2_].visible = _loc3_;
               if(_loc3_)
               {
                  this.eventHandler.addListener(this.panelMC.milestoneMC.content["btn_claim_" + _loc2_],MouseEvent.CLICK,this.onClaimBonusRequest);
               }
               _loc2_++;
            }
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function onClaimBonusRequest(param1:MouseEvent) : *
      {
         var _loc2_:int = int(param1.currentTarget.name.replace("btn_claim_",""));
         this.main.amf_manager.service("HalloweenEvent2025.claimBonusRewards",[Character.char_id,Character.sessionkey,_loc2_],this.onClaimBonusResponse);
      }
      
      private function onClaimBonusResponse(param1:Object) : *
      {
         if(param1.status == 1)
         {
            this.openMilestone(null);
            Character.addRewards(param1.reward);
            this.main.HUD.setBasicData();
            this.main.giveReward(1,param1.reward,"halloween");
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      public function closeMilestone(param1:MouseEvent) : *
      {
         this.panelMC.milestoneMC.visible = false;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            GF.removeAllChild(this.panelMC.milestoneMC.content["iconMc" + _loc2_].rewardIcon.iconHolder);
            GF.removeAllChild(this.panelMC.milestoneMC.content["iconMc" + _loc2_].skillIcon.iconHolder);
            _loc2_++;
         }
      }
      
      private function openRewardList(param1:MouseEvent) : void
      {
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         this.panelMC.rewardListMC.visible = true;
         this.eventHandler.addListener(this.panelMC.rewardListMC.content.btnClose,MouseEvent.CLICK,this.closeRewardList);
         var _loc2_:Object = GameData.get("halloween2025");
         var _loc3_:Array = ["hair","set","back","weapon","skill"];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc2_.rewards_preview[_loc3_[_loc4_]];
            _loc6_ = 0;
            while(_loc6_ < 4)
            {
               this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].visible = false;
               if(_loc6_ < _loc5_.length)
               {
                  _loc7_ = _loc5_[_loc6_].replace("%s",Character.character_gender);
                  this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].visible = true;
                  NinjaSage.loadItemIcon(this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_],_loc7_);
                  this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = false;
                  if(Character.hasSkill(_loc7_) > 0)
                  {
                     this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = true;
                     this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.text = "Owned";
                  }
                  if(Character.isItemOwned(_loc7_) > 0)
                  {
                     this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = true;
                     this.panelMC.rewardListMC.content["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.text = "Owned";
                  }
               }
               _loc6_++;
            }
            _loc4_++;
         }
      }
      
      private function closeRewardList(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         this.panelMC.rewardListMC.visible = false;
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            _loc3_ = 0;
            while(_loc3_ < 4)
            {
               GF.removeAllChild(this.panelMC.rewardListMC.content["item_" + _loc2_]["iconMC_" + _loc3_].rewardIcon.iconHolder);
               GF.removeAllChild(this.panelMC.rewardListMC.content["item_" + _loc2_]["iconMC_" + _loc3_].skillIcon.iconHolder);
               _loc3_++;
            }
            _loc2_++;
         }
      }
      
      private function openTraining(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("HalloweenTraining","HalloweenTraining");
      }
      
      private function openGacha(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("HalloweenGacha","HalloweenGacha");
      }
      
      private function openRecharge(param1:MouseEvent) : void
      {
         this.main.loadPanel("Panels.Recharge");
      }
      
      private function openMaterialMarket(param1:MouseEvent) : void
      {
         this.main.loadPanel("Panels.MaterialMarket");
      }
      
      private function closePanel(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         this.main.handleVillageHUDVisibility(true);
         GF.removeAllChild(this.panelMC);
         this.eventHandler.removeAllEventListeners();
         this.eventHandler = null;
         this.panelMC = null;
         this.response = null;
         this.bossData = null;
         this.milestoneData = null;
         this.main = null;
      }
   }
}

