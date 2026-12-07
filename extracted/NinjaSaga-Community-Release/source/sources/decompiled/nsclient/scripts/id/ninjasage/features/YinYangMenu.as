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
   
   public class YinYangMenu extends MovieClip
   {
      
      private var main:*;
      
      private var panelMC:MovieClip;
      
      private var eventHandler:EventHandler;
      
      private var confirmation:Confirmation;
      
      private var response:Object;
      
      private var bossData:Array;
      
      private var milestoneDataYin:Array;
      
      private var milestoneDataYang:Array;
      
      private var selectedMilestone:Array;
      
      private var milestoneType:int;
      
      private var selectedBoss:int;
      
      private var currentPage:int;
      
      private var totalPage:int;
      
      private var REFILL_PRICE:int = 50;
      
      public function YinYangMenu(param1:*, param2:*)
      {
         var _loc5_:int = 0;
         var _loc3_:Object = GameData.get("yinyang2025");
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
         this.milestoneDataYin = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.milestone_battle_yin.length)
         {
            this.milestoneDataYin.push({
               "rewardId":_loc3_.milestone_battle_yin[_loc5_].id.replace("%s",Character.character_gender),
               "rewardReq":_loc3_.milestone_battle_yin[_loc5_].requirement,
               "rewardQty":_loc3_.milestone_battle_yin[_loc5_].quantity
            });
            _loc5_++;
         }
         this.milestoneDataYang = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.milestone_battle_yang.length)
         {
            this.milestoneDataYang.push({
               "rewardId":_loc3_.milestone_battle_yang[_loc5_].id.replace("%s",Character.character_gender),
               "rewardReq":_loc3_.milestone_battle_yang[_loc5_].requirement,
               "rewardQty":_loc3_.milestone_battle_yang[_loc5_].quantity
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
         this.main.amf_manager.service("YinYangEvent.getBattleData",[Character.char_id,Character.sessionkey],this.onGetEventData);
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
         while(_loc1_ < 12)
         {
            this.panelMC.energyMC["heart_" + _loc1_].visible = false;
            if(this.response.energy > _loc1_)
            {
               this.panelMC.energyMC["heart_" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function initUI() : void
      {
         this.panelMC.milestoneMC.visible = false;
         this.panelMC.rewardListMC.visible = false;
         this.panelMC.bossDetailMc.visible = false;
         this.panelMC.tokenMC.tokenTxt.text = Character.account_tokens;
         this.panelMC.txt_title.text = "Yin & Yang";
         var _loc1_:int = 0;
         while(_loc1_ < 2)
         {
            this.panelMC["enemy" + _loc1_].txt.text = this.bossData[_loc1_].bossName;
            this.panelMC["enemy" + _loc1_].buttonMode = true;
            this.eventHandler.addListener(this.panelMC["enemy" + _loc1_],MouseEvent.CLICK,this.openBossDetail);
            _loc1_++;
         }
         this.eventHandler.addListener(this.panelMC.btn_close,MouseEvent.CLICK,this.closePanel);
         this.eventHandler.addListener(this.panelMC.rewardListBtn,MouseEvent.CLICK,this.openRewardList);
         this.eventHandler.addListener(this.panelMC.milestoneYinBtn,MouseEvent.CLICK,this.openMilestone);
         this.eventHandler.addListener(this.panelMC.milestoneYangBtn,MouseEvent.CLICK,this.openMilestone);
         this.eventHandler.addListener(this.panelMC.trainingBtn,MouseEvent.CLICK,this.openTraining);
         this.eventHandler.addListener(this.panelMC.materialMarketBtn,MouseEvent.CLICK,this.openMaterialMarket);
         this.eventHandler.addListener(this.panelMC.energyMC.heartBtn,MouseEvent.CLICK,this.refillConfirmation);
         this.eventHandler.addListener(this.panelMC.tokenMC.getMoreBtn,MouseEvent.CLICK,this.openRecharge);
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
         this.main.amf_manager.service("YinYangEvent.refillEnergy",[Character.char_id,Character.sessionkey],this.refillResponse);
      }
      
      private function refillResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.response.energy = param1.energy;
            Character.account_tokens = int(Character.account_tokens) - this.REFILL_PRICE;
            this.panelMC.tokenMC.tokenTxt.text = Character.account_tokens;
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
         this.selectedBoss = param1.currentTarget.name.replace("enemy","");
         this.panelMC.bossDetailMc.visible = true;
         var _loc2_:MovieClip = this.panelMC.bossDetailMc.panel;
         _loc2_.detailMc0.nameTxt.text = this.bossData[this.selectedBoss].bossName;
         _loc2_.detailMc0.decTxt.text = this.bossData[this.selectedBoss].bossDescription;
         _loc2_.detailMc0.lvMc.lvLow.txt.text = this.bossData[this.selectedBoss].bossLevel[0];
         _loc2_.detailMc0.lvMc.lvHigh.txt.text = this.bossData[this.selectedBoss].bossLevel[1];
         _loc2_.detailMc0.goldMc.txt.text = this.bossData[this.selectedBoss].bossGold;
         _loc2_.detailMc0.xpMc.txt.text = this.bossData[this.selectedBoss].bossXp;
         _loc2_.detailMc0.bossHolder.scaleX = 0.7;
         _loc2_.detailMc0.bossHolder.scaleY = 0.7;
         GF.removeAllChild(_loc2_.detailMc0.bossHolder);
         NinjaSage.loadIconSWF("enemy",this.bossData[this.selectedBoss].bossId[0],_loc2_.detailMc0.bossHolder,"StaticFullBody");
         var _loc3_:int = 0;
         while(_loc3_ < 4)
         {
            _loc2_.detailMc0["rewardItem" + _loc3_].visible = false;
            if(this.bossData[this.selectedBoss].bossReward.length > _loc3_)
            {
               _loc2_.detailMc0["rewardItem" + _loc3_].visible = true;
               NinjaSage.loadItemIcon(_loc2_.detailMc0["rewardItem" + _loc3_].holder,this.bossData[this.selectedBoss].bossReward[_loc3_],"icon");
            }
            _loc3_++;
         }
         this.eventHandler.addListener(_loc2_.btnClose,MouseEvent.CLICK,this.closeBossDetail);
         this.eventHandler.addListener(_loc2_.attackBtn,MouseEvent.CLICK,this.startBattle);
      }
      
      private function startBattle(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = this.bossData[this.selectedBoss].bossId[0];
         Character.christmas_boss_num = this.selectedBoss;
         Character.christmas_boss_id = _loc6_;
         _loc2_ = StatManager.calculate_stats_with_data("agility");
         _loc3_ = EnemyInfo.getCopy(_loc6_);
         _loc5_ = "id:" + _loc3_["enemy_id"] + "|hp:" + _loc3_["enemy_hp"] + "|agility:" + _loc3_["enemy_agility"];
         _loc4_ = Hex.fromArray(Crypto.getHash("sha256").hash(Crypto.bytesArray(String(Character.char_id) + String(_loc6_) + _loc5_ + String(_loc2_))));
         this.main.loading(true);
         this.main.amf_manager.service("YinYangEvent.startBattle",[Character.char_id,_loc6_,_loc2_,_loc5_,_loc4_,Character.sessionkey],this.onStartEventAmf);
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
            Character.is_yinyang_event = true;
            Character.battle_code = param1.code;
            Character.mission_id = this.bossData[this.selectedBoss].bossBackground;
            this.main.combat = this.main.loadPanel("Combat.Battle",true);
            BattleManager.init(this.main.combat,this.main,BattleVars.EVENT_MATCH,Character.mission_id);
            BattleManager.addPlayerToTeam("player","char_" + Character.char_id);
            _loc2_ = 0;
            while(_loc2_ < this.bossData[this.selectedBoss].bossId.length)
            {
               BattleManager.addPlayerToTeam("enemy",this.bossData[this.selectedBoss].bossId[_loc2_]);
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
         this.selectedMilestone = param1.currentTarget.name == "milestoneYinBtn" ? this.milestoneDataYin : this.milestoneDataYang;
         this.milestoneType = param1.currentTarget.name == "milestoneYinBtn" ? 0 : 1;
         this.panelMC.milestoneMC.panel.txt_title.text = param1.currentTarget.name == "milestoneYinBtn" ? "Yin Milestone" : "Yang Milestone";
         this.eventHandler.addListener(this.panelMC.milestoneMC.panel.btnClose,MouseEvent.CLICK,this.closeMilestone);
         this.main.loading(true);
         this.main.amf_manager.service("YinYangEvent.getBonusRewards",[Character.char_id,Character.sessionkey,this.milestoneType],this.openMilestoneRewards);
         var _loc2_:* = 0;
         while(_loc2_ < 8)
         {
            this.panelMC.milestoneMC.panel["requiredBattleTxt" + _loc2_].text = String(this.selectedMilestone[_loc2_].rewardReq) + " Battles";
            this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].amountTxt.text = this.selectedMilestone[_loc2_].rewardQty <= 1 ? "" : "x" + this.selectedMilestone[_loc2_].rewardQty;
            this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].ownedTxt.visible = false;
            if(Character.hasSkill(this.selectedMilestone[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].ownedTxt.visible = true;
               this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].ownedTxt.text = "Owned";
            }
            if(Character.isItemOwned(this.selectedMilestone[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].ownedTxt.visible = true;
               this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].ownedTxt.text = "Owned";
            }
            NinjaSage.loadItemIcon(this.panelMC.milestoneMC.panel["IconMc_" + _loc2_],this.selectedMilestone[_loc2_].rewardId);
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
               this.panelMC.milestoneMC.panel.txt_draws.text = "You\'ve Battles " + param1.milestone + " times !";
               _loc3_ = param1.rewards[_loc2_] == false && param1.milestone >= this.selectedMilestone[_loc2_].rewardReq ? true : false;
               this.panelMC.milestoneMC.panel["btn_claim_" + _loc2_].visible = _loc3_;
               if(_loc3_)
               {
                  this.eventHandler.addListener(this.panelMC.milestoneMC.panel["btn_claim_" + _loc2_],MouseEvent.CLICK,this.onClaimBonusRequest);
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
         this.main.amf_manager.service("YinYangEvent.claimBonusRewards",[Character.char_id,Character.sessionkey,this.milestoneType,_loc2_],this.onClaimBonusResponse);
      }
      
      private function onClaimBonusResponse(param1:Object) : *
      {
         if(param1.status == 1)
         {
            Character.addRewards(param1.reward);
            this.main.HUD.setBasicData();
            this.main.giveReward(1,param1.reward,"winter");
            this.panelMC.tokenMC.tokenTxt.text = Character.account_tokens;
            this.closeMilestone(null);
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
            GF.removeAllChild(this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].rewardIcon.iconHolder);
            GF.removeAllChild(this.panelMC.milestoneMC.panel["IconMc_" + _loc2_].skillIcon.iconHolder);
            _loc2_++;
         }
      }
      
      private function openRewardList(param1:MouseEvent) : void
      {
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         this.panelMC.rewardListMC.visible = true;
         this.eventHandler.addListener(this.panelMC.rewardListMC.panel.btnClose,MouseEvent.CLICK,this.closeRewardList);
         var _loc2_:Object = GameData.get("yinyang2025");
         var _loc3_:Array = ["hair","set","back","weapon","skill"];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc2_.rewards_preview[_loc3_[_loc4_]];
            _loc6_ = 0;
            while(_loc6_ < 4)
            {
               this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].visible = false;
               if(_loc6_ < _loc5_.length)
               {
                  _loc7_ = _loc5_[_loc6_].replace("%s",Character.character_gender);
                  this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].visible = true;
                  NinjaSage.loadItemIcon(this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_],_loc7_);
                  this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = false;
                  if(Character.hasSkill(_loc7_) > 0)
                  {
                     this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = true;
                     this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.text = "Owned";
                  }
                  if(Character.isItemOwned(_loc7_) > 0)
                  {
                     this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = true;
                     this.panelMC.rewardListMC.panel["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.text = "Owned";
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
               GF.removeAllChild(this.panelMC.rewardListMC.panel["item_" + _loc2_]["iconMC_" + _loc3_].rewardIcon.iconHolder);
               GF.removeAllChild(this.panelMC.rewardListMC.panel["item_" + _loc2_]["iconMC_" + _loc3_].skillIcon.iconHolder);
               _loc3_++;
            }
            _loc2_++;
         }
      }
      
      private function openTraining(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("YinYangTraining","YinYangTraining");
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
         this.milestoneDataYin = null;
         this.milestoneDataYang = null;
         this.selectedMilestone = null;
         this.main = null;
      }
   }
}

