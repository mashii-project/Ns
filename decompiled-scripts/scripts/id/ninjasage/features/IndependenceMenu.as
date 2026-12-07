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
   
   public class IndependenceMenu extends MovieClip
   {
      
      private var main:*;
      
      private var panelMC:MovieClip;
      
      private var eventHandler:EventHandler;
      
      private var confirmation:Confirmation;
      
      private var response:Object;
      
      private var bossData:Array;
      
      private var milestoneData:Array;
      
      private var globalMilestoneData:Array;
      
      private var REFILL_PRICE:int = 50;
      
      private var selectedBoss:int;
      
      public function IndependenceMenu(param1:*, param2:*)
      {
         var _loc5_:int = 0;
         var _loc3_:Object = GameData.get("independence2025");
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
         this.globalMilestoneData = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.global_milestone_battle.length)
         {
            this.globalMilestoneData.push({
               "rewardId":_loc3_.global_milestone_battle[_loc5_].id.replace("%s",Character.character_gender),
               "rewardReq":_loc3_.global_milestone_battle[_loc5_].requirement,
               "rewardQty":_loc3_.global_milestone_battle[_loc5_].quantity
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
         this.eventHandler = new EventHandler();
         this.main.handleVillageHUDVisibility(false);
         this.getEventData();
      }
      
      private function getEventData() : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("IndependenceEvent2025.getBattleData",[Character.char_id,Character.sessionkey],this.onGetEventData);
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
            this.panelMC.battleMC.energyMC["heart_" + _loc1_].visible = false;
            if(this.response.energy > _loc1_)
            {
               this.panelMC.battleMC.energyMC["heart_" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function initUI() : void
      {
         this.panelMC.rewardListMC.visible = false;
         this.panelMC.milestoneMC.visible = false;
         this.panelMC.globalMilestoneMC.visible = false;
         this.panelMC.battleMC.visible = false;
         this.panelMC.bossDetailMC.visible = false;
         this.eventHandler.addListener(this.panelMC.btnClose,MouseEvent.CLICK,this.closePanel);
         this.panelMC.battleBtn.icon.gotoAndStop("battle");
         this.panelMC.milestoneBtn.icon.gotoAndStop("milestone");
         this.panelMC.spendingBtn.icon.gotoAndStop("spending");
         this.panelMC.gachaBtn.icon.gotoAndStop("gacha");
         this.panelMC.leaderboardBtn.icon.gotoAndStop("leaderboard");
         this.panelMC.materialMarketBtn.icon.gotoAndStop("materialmarket");
         this.panelMC.rewardListBtn.icon.gotoAndStop("rewardlist");
         this.panelMC.globalMilestoneBtn.icon.gotoAndStop("milestone");
         this.main.initButton(this.panelMC.battleBtn,this.openBattleMenu,"Battle");
         this.main.initButton(this.panelMC.milestoneBtn,this.openMilestone,"Milestone");
         this.main.initButton(this.panelMC.spendingBtn,this.openSpending,"Spending");
         this.main.initButton(this.panelMC.gachaBtn,this.openGacha,"Gacha");
         this.main.initButton(this.panelMC.leaderboardBtn,this.openLeaderboard,"Leaderboard");
         this.main.initButton(this.panelMC.materialMarketBtn,this.openMaterialMarket,"Material Market");
         this.main.initButton(this.panelMC.rewardListBtn,this.openRewardList,"Reward List");
         this.main.initButton(this.panelMC.globalMilestoneBtn,this.openGlobalMilestone,"Global Milestone");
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
         this.main.amf_manager.service("IndependenceEvent2025.refillEnergy",[Character.char_id,Character.sessionkey],this.refillResponse);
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
      
      private function openBattleMenu(param1:MouseEvent) : void
      {
         this.panelMC.battleMC.visible = true;
         var _loc2_:int = 0;
         while(_loc2_ < 4)
         {
            this.panelMC.battleMC["boss_" + _loc2_].headMC.gotoAndStop(_loc2_ + 1);
            this.panelMC.battleMC["boss_" + _loc2_].headMC.locked.visible = false;
            this.main.initButton(this.panelMC.battleMC["boss_" + _loc2_],this.openBossDetail,this.bossData[_loc2_].bossName);
            _loc2_++;
         }
         this.panelMC.battleMC.boss_4.gotoAndStop(1);
         this.panelMC.battleMC.boss_4.headMC.gotoAndStop(5);
         this.panelMC.battleMC.boss_4.txt.text = this.bossData[4].bossName;
         if(this.response.boss_unlocked)
         {
            this.panelMC.battleMC.boss_4.headMC.locked.visible = false;
            this.main.initButton(this.panelMC.battleMC.boss_4,this.openBossDetail,this.bossData[4].bossName);
         }
         this.panelMC.battleMC.milestoneBtn.icon.gotoAndStop(2);
         this.main.initButton(this.panelMC.battleMC.milestoneBtn,this.openMilestone,"Milestone");
         this.panelMC.battleMC.globalMilestoneBtn.icon.gotoAndStop(1);
         this.main.initButton(this.panelMC.battleMC.globalMilestoneBtn,this.openGlobalMilestone,"Global Milestone");
         this.eventHandler.addListener(this.panelMC.battleMC.energyMC.heartBtn,MouseEvent.CLICK,this.refillConfirmation);
         this.eventHandler.addListener(this.panelMC.battleMC.btnClose,MouseEvent.CLICK,this.closeBattleMenu);
      }
      
      private function closeBattleMenu(param1:MouseEvent) : void
      {
         this.panelMC.battleMC.visible = false;
      }
      
      private function openBossDetail(param1:MouseEvent) : void
      {
         this.panelMC.bossDetailMC.visible = true;
         this.selectedBoss = param1.currentTarget.name.replace("boss_","");
         var _loc2_:MovieClip = this.panelMC.bossDetailMC.panel;
         _loc2_.nameTxt.text = this.bossData[this.selectedBoss].bossName;
         _loc2_.decTxt.text = this.bossData[this.selectedBoss].bossDescription;
         _loc2_.lvMc.lvLow.txt.text = this.bossData[this.selectedBoss].bossLevel[0];
         _loc2_.lvMc.lvHigh.txt.text = this.bossData[this.selectedBoss].bossLevel[1];
         _loc2_.goldMc.txt.text = this.bossData[this.selectedBoss].bossGold;
         _loc2_.xpMc.txt.text = this.bossData[this.selectedBoss].bossXp;
         var _loc3_:int = 0;
         while(_loc3_ < 5)
         {
            _loc2_["rewardItem" + _loc3_].visible = false;
            _loc2_["rewardItem" + _loc3_].txt.text = "x1";
            if(this.bossData[this.selectedBoss].bossReward.length > _loc3_)
            {
               _loc2_["rewardItem" + _loc3_].visible = true;
               NinjaSage.loadItemIcon(_loc2_["rewardItem" + _loc3_].holder,this.bossData[this.selectedBoss].bossReward[_loc3_],"icon");
            }
            _loc3_++;
         }
         NinjaSage.loadIconSWF("enemy",this.bossData[this.selectedBoss].bossId[0],_loc2_.detailMc0.bossHolder,"StaticFullBody");
         _loc2_.detailMc0.bossHolder.scaleX = 0.6;
         _loc2_.detailMc0.bossHolder.scaleY = 0.6;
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
         this.main.amf_manager.service("IndependenceEvent2025.startBattle",[Character.char_id,_loc6_,_loc2_,_loc5_,_loc4_,Character.sessionkey],this.onStartEventAmf);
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
            Character.is_independence_event = true;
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
         GF.removeAllChild(this.panelMC.bossDetailMC.panel.detailMc0.bossHolder);
         this.panelMC.bossDetailMC.visible = false;
      }
      
      private function openMilestone(param1:MouseEvent) : void
      {
         this.panelMC.milestoneMC.visible = true;
         this.eventHandler.addListener(this.panelMC.milestoneMC.btnClose,MouseEvent.CLICK,this.closeMilestone);
         this.main.loading(true);
         this.main.amf_manager.service("IndependenceEvent2025.getBonusRewards",[Character.char_id,Character.sessionkey],this.openMilestoneRewards);
         var _loc2_:* = 0;
         while(_loc2_ < 8)
         {
            this.panelMC.milestoneMC["requiredBattleTxt" + _loc2_].text = String(this.milestoneData[_loc2_].rewardReq) + " Kills";
            this.panelMC.milestoneMC["iconMc" + _loc2_].amountTxt.text = this.milestoneData[_loc2_].rewardQty <= 1 ? "" : "x" + this.milestoneData[_loc2_].rewardQty;
            this.panelMC.milestoneMC["iconMc" + _loc2_].ownedTxt.visible = false;
            if(Character.hasSkill(this.milestoneData[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC["iconMc" + _loc2_].ownedTxt.visible = true;
               this.panelMC.milestoneMC["iconMc" + _loc2_].ownedTxt.text = "Owned";
            }
            if(Character.isItemOwned(this.milestoneData[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC["iconMc" + _loc2_].ownedTxt.visible = true;
               this.panelMC.milestoneMC["iconMc" + _loc2_].ownedTxt.text = "Owned";
            }
            NinjaSage.loadItemIcon(this.panelMC.milestoneMC["iconMc" + _loc2_],this.milestoneData[_loc2_].rewardId);
            _loc2_++;
         }
      }
      
      private function openMilestoneRewards(param1:Object) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.panelMC.milestoneMC.txt_draws.text = "You\'ve killed " + param1.milestone + " times !";
            _loc2_ = 0;
            while(_loc2_ < 8)
            {
               _loc3_ = param1.rewards[_loc2_] == false && param1.milestone >= this.milestoneData[_loc2_].rewardReq ? true : false;
               this.panelMC.milestoneMC["btn_claim_" + _loc2_].visible = _loc3_;
               if(_loc3_)
               {
                  this.eventHandler.addListener(this.panelMC.milestoneMC["btn_claim_" + _loc2_],MouseEvent.CLICK,this.onClaimBonusRequest);
               }
               _loc2_++;
            }
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function onClaimBonusRequest(param1:MouseEvent) : void
      {
         var _loc2_:int = int(param1.currentTarget.name.replace("btn_claim_",""));
         this.main.amf_manager.service("IndependenceEvent2025.claimBonusRewards",[Character.char_id,Character.sessionkey,_loc2_],this.onClaimBonusResponse);
      }
      
      private function onClaimBonusResponse(param1:Object) : void
      {
         if(param1.status == 1)
         {
            Character.addRewards(param1.reward);
            this.main.HUD.setBasicData();
            this.main.giveReward(1,param1.reward,"independence");
            this.openMilestone(null);
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      public function closeMilestone(param1:MouseEvent) : void
      {
         this.panelMC.milestoneMC.visible = false;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            GF.removeAllChild(this.panelMC.milestoneMC["iconMc" + _loc2_].rewardIcon.iconHolder);
            GF.removeAllChild(this.panelMC.milestoneMC["iconMc" + _loc2_].skillIcon.iconHolder);
            _loc2_++;
         }
      }
      
      private function openGlobalMilestone(param1:MouseEvent) : void
      {
         this.panelMC.globalMilestoneMC.visible = true;
         this.main.loading(true);
         this.main.amf_manager.service("IndependenceEvent2025.getGlobalBonusRewards",[Character.char_id,Character.sessionkey],this.openGlobalMilestoneRewards);
      }
      
      private function openGlobalMilestoneRewards(param1:Object) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.panelMC.globalMilestoneMC.txt_draws.text = "Total Kills: " + param1.global + " times !";
            this.panelMC.globalMilestoneMC.txt_notice.text = this.response.global_milestone;
            _loc2_ = 0;
            while(_loc2_ < 4)
            {
               _loc3_ = param1.claims[_loc2_] == false && param1.global >= param1.items[_loc2_][0] ? true : false;
               this.panelMC.globalMilestoneMC["btn_claim_" + _loc2_].visible = _loc3_;
               if(_loc3_)
               {
                  this.eventHandler.addListener(this.panelMC.globalMilestoneMC["btn_claim_" + _loc2_],MouseEvent.CLICK,this.onClaimGlobalBonusRequest);
               }
               this.eventHandler.addListener(this.panelMC.globalMilestoneMC.btnClose,MouseEvent.CLICK,this.closeGlobalMilestone);
               this.panelMC.globalMilestoneMC["requiredBattleTxt" + _loc2_].text = String(param1.items[_loc2_][0]) + " Kills";
               this.panelMC.globalMilestoneMC["iconMc" + _loc2_].amountTxt.text = "";
               this.panelMC.globalMilestoneMC["iconMc" + _loc2_].ownedTxt.visible = false;
               if(Character.hasSkill(param1.items[_loc2_][1]) > 0)
               {
                  this.panelMC.globalMilestoneMC["iconMc" + _loc2_].ownedTxt.visible = true;
                  this.panelMC.globalMilestoneMC["iconMc" + _loc2_].ownedTxt.text = "Owned";
               }
               if(Character.isItemOwned(param1.items[_loc2_][1]) > 0)
               {
                  this.panelMC.globalMilestoneMC["iconMc" + _loc2_].ownedTxt.visible = true;
                  this.panelMC.globalMilestoneMC["iconMc" + _loc2_].ownedTxt.text = "Owned";
               }
               NinjaSage.loadItemIcon(this.panelMC.globalMilestoneMC["iconMc" + _loc2_],param1.items[_loc2_][1]);
               _loc2_++;
            }
         }
         else
         {
            this.panelMC.globalMilestoneMC.visible = true;
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function onClaimGlobalBonusRequest(param1:MouseEvent) : void
      {
         var _loc2_:int = int(param1.currentTarget.name.replace("btn_claim_",""));
         this.main.amf_manager.service("IndependenceEvent2025.claimGlobalBonusRewards",[Character.char_id,Character.sessionkey,_loc2_],this.onClaimGlobalBonusResponse);
      }
      
      private function onClaimGlobalBonusResponse(param1:Object) : void
      {
         if(param1.status == 1)
         {
            Character.addRewards(param1.reward);
            this.main.HUD.setBasicData();
            this.main.giveReward(1,param1.reward,"independence");
            this.openGlobalMilestone(null);
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      public function closeGlobalMilestone(param1:MouseEvent) : void
      {
         this.panelMC.globalMilestoneMC.visible = false;
         var _loc2_:int = 0;
         while(_loc2_ < 4)
         {
            GF.removeAllChild(this.panelMC.globalMilestoneMC["iconMc" + _loc2_].rewardIcon.iconHolder);
            GF.removeAllChild(this.panelMC.globalMilestoneMC["iconMc" + _loc2_].skillIcon.iconHolder);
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
         var _loc2_:Object = GameData.get("independence2025");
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
      
      private function openGacha(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("IndependenceGacha","IndependenceGacha");
      }
      
      private function openSpending(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("IndependenceSpending","IndependenceSpending");
      }
      
      private function openMaterialMarket(param1:MouseEvent) : void
      {
         this.main.loadPanel("Panels.MaterialMarket");
      }
      
      private function openLeaderboard(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("Leaderboard","Leaderboard");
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

