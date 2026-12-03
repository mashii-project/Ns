package id.ninjasage.features
{
   import Combat.BattleManager;
   import Combat.BattleVars;
   import Managers.NinjaSage;
   import Managers.PreviewManager;
   import Managers.StatManager;
   import Panels.PetFrenzy;
   import Popups.Confirmation;
   import Storage.Character;
   import Storage.EnemyInfo;
   import Storage.GameData;
   import Storage.SkillLibrary;
   import br.com.stimuli.loading.BulkLoader;
   import com.hurlant.crypto.Crypto;
   import com.hurlant.util.Hex;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import id.ninjasage.EventHandler;
   import id.ninjasage.Util;
   
   public class ChristmasMenu extends MovieClip
   {
      
      private var main:*;
      
      private var panelMC:MovieClip;
      
      private var eventHandler:EventHandler;
      
      private var confirmation:Confirmation;
      
      private var response:Object;
      
      public var minigameResponse:Object;
      
      private var bossData:Array;
      
      private var milestoneData:Array;
      
      private var newYearData:Array;
      
      private var minigameData:Array;
      
      private var selectedBoss:int;
      
      private var REFILL_PRICE:int = 50;
      
      private var selectedPreviewSkill:String;
      
      private var loaderSwf:BulkLoader;
      
      private var previewMC:PreviewManager;
      
      private var isMinigameOpen:Boolean = false;
      
      private var petFrenzy:PetFrenzy;
      
      public function ChristmasMenu(param1:*, param2:*)
      {
         var _loc5_:int = 0;
         var _loc3_:Object = GameData.get("christmas2025");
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
         this.newYearData = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.new_year.length)
         {
            this.newYearData.push(_loc3_.new_year[_loc5_].replace("%s",Character.character_gender));
            _loc5_++;
         }
         this.minigameData = [];
         _loc5_ = 0;
         while(_loc5_ < _loc3_.minigame.length)
         {
            this.minigameData.push(_loc3_.minigame[_loc5_].replace("%s",Character.character_gender));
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
         this.loaderSwf = BulkLoader.createUniqueNamedLoader(12);
         this.main.handleVillageHUDVisibility(false);
         this.getEventData();
      }
      
      private function getEventData() : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("ChristmasEvent2025.getBattleData",[Character.char_id,Character.sessionkey],this.onGetEventData);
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
         while(_loc1_ < 10)
         {
            this.panelMC.bossDetailMc.content["heart_" + _loc1_].visible = false;
            if(this.response.energy > _loc1_)
            {
               this.panelMC.bossDetailMc.content["heart_" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function hidePanels() : void
      {
         this.panelMC.milestoneMC.visible = false;
         this.panelMC.rewardListMC.visible = false;
         this.panelMC.bossDetailMc.visible = false;
         this.panelMC.bossDetailMc.content.visible = false;
         this.panelMC.previewMC.visible = false;
         this.panelMC.newYearMC.visible = false;
         this.panelMC.minigameCoverMC.visible = false;
         this.panelMC.menuMC.visible = false;
      }
      
      private function initUI() : void
      {
         this.hidePanels();
         this.panelMC.menuMC.visible = true;
         this.eventHandler.addListener(this.panelMC.menuMC.btn_close,MouseEvent.CLICK,this.closePanel);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_rewardList,MouseEvent.CLICK,this.openRewardList);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_milestone,MouseEvent.CLICK,this.openMilestone);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_battle,MouseEvent.CLICK,this.openBossUI);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_newYear,MouseEvent.CLICK,this.openNewYear);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_minigame,MouseEvent.CLICK,this.openMinigame);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_leaderboard,MouseEvent.CLICK,this.openLeaderboard);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_gacha,MouseEvent.CLICK,this.openChristmasGacha);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_materialmarket,MouseEvent.CLICK,this.openMaterialMarket);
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
         if(this.isMinigameOpen)
         {
            this.main.amf_manager.service("ChristmasEvent2025.refillMinigameEnergy",[Character.char_id,Character.sessionkey],this.refillResponse);
         }
         else
         {
            this.main.amf_manager.service("ChristmasEvent2025.refillEnergy",[Character.char_id,Character.sessionkey],this.refillResponse);
         }
      }
      
      private function refillResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            if(this.isMinigameOpen)
            {
               this.minigameResponse.energy = param1.energy;
            }
            else
            {
               this.response.energy = param1.energy;
            }
            Character.account_tokens = int(Character.account_tokens) - this.REFILL_PRICE;
            this.panelMC.bossDetailMc.content.tokenTxt.text = Character.account_tokens;
            this.panelMC.minigameCoverMC.tokenTxt.text = Character.account_tokens;
            this.main.HUD.setBasicData();
            this.updateEnergy();
            this.updateMinigameEnergy();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function openBossUI(param1:MouseEvent) : void
      {
         this.hidePanels();
         this.panelMC.bossDetailMc.visible = true;
         this.eventHandler.addListener(this.panelMC.bossDetailMc.btn_close,MouseEvent.CLICK,this.closeBossUI);
         var _loc2_:MovieClip = this.panelMC.bossDetailMc;
         var _loc3_:int = 0;
         while(_loc3_ < 3)
         {
            _loc2_["enemy_" + _loc3_].enemyMC.gotoAndStop(_loc3_ + 1);
            _loc2_["enemy_" + _loc3_].txt_name.text = this.bossData[_loc3_].bossName;
            this.eventHandler.addListener(_loc2_["enemy_" + _loc3_],MouseEvent.CLICK,this.openBossDetail);
            _loc3_++;
         }
      }
      
      private function closeBossUI(param1:MouseEvent) : void
      {
         this.panelMC.bossDetailMc.visible = false;
         this.panelMC.menuMC.visible = true;
      }
      
      private function openBossDetail(param1:MouseEvent) : void
      {
         this.selectedBoss = param1.currentTarget.name.replace("enemy_","");
         this.panelMC.bossDetailMc.content.visible = true;
         this.panelMC.bossDetailMc.content.enemyMC.gotoAndStop(this.selectedBoss + 1);
         this.eventHandler.addListener(this.panelMC.bossDetailMc.content.btn_close,MouseEvent.CLICK,this.closeBossDetail);
         this.eventHandler.addListener(this.panelMC.bossDetailMc.content.btn_start,MouseEvent.CLICK,this.startBattle);
         this.eventHandler.addListener(this.panelMC.bossDetailMc.content.heartBtn,MouseEvent.CLICK,this.refillConfirmation);
         this.panelMC.bossDetailMc.content.tokenTxt.text = Character.account_tokens;
         this.panelMC.bossDetailMc.content.goldMc.txt.text = this.bossData[this.selectedBoss].bossGold;
         this.panelMC.bossDetailMc.content.xpMc.txt.text = this.bossData[this.selectedBoss].bossXp;
         this.panelMC.bossDetailMc.content.txt_level.text = "Lv. " + this.bossData[this.selectedBoss].bossLevel[1];
         this.panelMC.bossDetailMc.content.txt_name.text = this.bossData[this.selectedBoss].bossName;
         this.panelMC.bossDetailMc.content.txt_description.text = this.bossData[this.selectedBoss].bossDescription;
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            this.panelMC.bossDetailMc.content["iconMc_" + _loc2_].visible = false;
            this.panelMC.bossDetailMc.content["iconMc_" + _loc2_].btn_preview.visible = false;
            if(this.bossData[this.selectedBoss].bossReward.length > _loc2_)
            {
               this.panelMC.bossDetailMc.content["iconMc_" + _loc2_].visible = true;
               NinjaSage.loadItemIcon(this.panelMC.bossDetailMc.content["iconMc_" + _loc2_],this.bossData[this.selectedBoss].bossReward[_loc2_]);
            }
            this.panelMC.bossDetailMc.content["iconMc_" + _loc2_].amountTxt.text = "";
            this.panelMC.bossDetailMc.content["iconMc_" + _loc2_].ownedTxt.text = "";
            _loc2_++;
         }
      }
      
      private function startBattle(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = this.bossData[this.selectedBoss].bossId[0];
         Character.christmas_boss_num = 0;
         Character.christmas_boss_id = _loc6_;
         _loc2_ = StatManager.calculate_stats_with_data("agility");
         _loc3_ = EnemyInfo.getCopy(_loc6_);
         _loc5_ = "id:" + _loc3_["enemy_id"] + "|hp:" + _loc3_["enemy_hp"] + "|agility:" + _loc3_["enemy_agility"];
         _loc4_ = Hex.fromArray(Crypto.getHash("sha256").hash(Crypto.bytesArray(String(Character.char_id) + String(_loc6_) + _loc5_ + String(_loc2_))));
         this.main.loading(true);
         this.main.amf_manager.service("ChristmasEvent2025.startBattle",[Character.char_id,_loc6_,_loc2_,_loc5_,_loc4_,Character.sessionkey],this.onStartEventAmf);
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
            Character.is_christmas_event = true;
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
         this.panelMC.bossDetailMc.content.visible = false;
      }
      
      private function openMilestone(param1:MouseEvent) : *
      {
         this.hidePanels();
         this.panelMC.milestoneMC.visible = true;
         this.eventHandler.addListener(this.panelMC.milestoneMC.btn_close,MouseEvent.CLICK,this.closeMilestone);
         this.main.loading(true);
         this.main.amf_manager.service("ChristmasEvent2025.getBonusRewards",[Character.char_id,Character.sessionkey],this.openMilestoneRewards);
         var _loc2_:* = 0;
         while(_loc2_ < 8)
         {
            this.panelMC.milestoneMC["reward_" + _loc2_]["txt_requiredBattle"].text = String(this.milestoneData[_loc2_].rewardReq) + " Battles";
            this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].amountTxt.text = this.milestoneData[_loc2_].rewardQty <= 1 ? "" : "x" + this.milestoneData[_loc2_].rewardQty;
            this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].ownedTxt.visible = false;
            if(Character.hasSkill(this.milestoneData[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].ownedTxt.visible = true;
               this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].ownedTxt.text = "Owned";
            }
            if(Character.isItemOwned(this.milestoneData[_loc2_].rewardId) > 0)
            {
               this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].ownedTxt.visible = true;
               this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].ownedTxt.text = "Owned";
            }
            this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].btn_preview.visible = this.milestoneData[_loc2_].rewardId.indexOf("skill_") == -1 ? false : true;
            this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].btn_preview.metaData = {"skillId":this.milestoneData[_loc2_].rewardId};
            this.eventHandler.addListener(this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].btn_preview,MouseEvent.CLICK,this.openPreview);
            NinjaSage.loadItemIcon(this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"],this.milestoneData[_loc2_].rewardId);
            _loc2_++;
         }
      }
      
      private function openMilestoneRewards(param1:Object) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.panelMC.milestoneMC.txt_draws.text = "Battles: " + param1.milestone;
            _loc2_ = 0;
            while(_loc2_ < 8)
            {
               _loc3_ = param1.rewards[_loc2_] == false && param1.milestone >= this.milestoneData[_loc2_].rewardReq ? true : false;
               _loc4_ = param1.rewards[_loc2_] == true;
               this.panelMC.milestoneMC["reward_" + _loc2_]["btn_claim"].visible = _loc3_;
               this.panelMC.milestoneMC["reward_" + _loc2_].lock.visible = true;
               if(_loc3_)
               {
                  this.panelMC.milestoneMC["reward_" + _loc2_].lock.visible = false;
                  this.eventHandler.addListener(this.panelMC.milestoneMC["reward_" + _loc2_]["btn_claim"],MouseEvent.CLICK,this.onClaimBonusRequest);
               }
               if(_loc4_)
               {
                  this.panelMC.milestoneMC["reward_" + _loc2_].lock.visible = false;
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
         var _loc2_:int = int(param1.currentTarget.parent.name.replace("reward_",""));
         this.main.amf_manager.service("ChristmasEvent2025.claimBonusRewards",[Character.char_id,Character.sessionkey,_loc2_],this.onClaimBonusResponse);
      }
      
      private function onClaimBonusResponse(param1:Object) : *
      {
         if(param1.status == 1)
         {
            Character.addRewards(param1.reward);
            this.main.HUD.setBasicData();
            this.main.giveReward(1,param1.reward,"winter");
            this.openMilestone(null);
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      public function closeMilestone(param1:MouseEvent) : *
      {
         this.panelMC.milestoneMC.visible = false;
         this.panelMC.menuMC.visible = true;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            GF.removeAllChild(this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].rewardIcon.iconHolder);
            GF.removeAllChild(this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].skillIcon.iconHolder);
            _loc2_++;
         }
      }
      
      private function openNewYear(param1:MouseEvent) : void
      {
         this.hidePanels();
         this.panelMC.newYearMC.visible = true;
         this.eventHandler.addListener(this.panelMC.newYearMC.btn_close,MouseEvent.CLICK,this.closeNewYear);
         this.eventHandler.addListener(this.panelMC.newYearMC.btn_claim,MouseEvent.CLICK,this.claimNewYear);
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         while(_loc3_ < this.newYearData.length)
         {
            NinjaSage.loadItemIcon(this.panelMC.newYearMC["iconMc_" + _loc3_],this.newYearData[_loc3_]);
            this.panelMC.newYearMC["iconMc_" + _loc3_].amountTxt.text = "";
            this.panelMC.newYearMC["iconMc_" + _loc3_].btn_preview.visible = this.newYearData[_loc3_].indexOf("skill_") == -1 ? false : true;
            this.panelMC.newYearMC["iconMc_" + _loc3_].btn_preview.metaData = {"skillId":this.newYearData[_loc3_]};
            this.eventHandler.addListener(this.panelMC.newYearMC["iconMc_" + _loc3_].btn_preview,MouseEvent.CLICK,this.openPreview);
            this.panelMC.newYearMC["iconMc_" + _loc3_].ownedTxt.visible = false;
            if(Character.hasSkill(this.newYearData[_loc3_]) > 0)
            {
               this.panelMC.newYearMC["iconMc_" + _loc3_].ownedTxt.visible = true;
               this.panelMC.newYearMC["iconMc_" + _loc3_].ownedTxt.text = "Owned";
               _loc2_ = true;
            }
            if(Character.isItemOwned(this.newYearData[_loc3_]) > 0)
            {
               this.panelMC.newYearMC["iconMc_" + _loc3_].ownedTxt.visible = true;
               this.panelMC.newYearMC["iconMc_" + _loc3_].ownedTxt.text = "Owned";
               _loc2_ = true;
            }
            _loc3_++;
         }
         this.panelMC.newYearMC.btn_claim.visible = !_loc2_;
      }
      
      private function claimNewYear(param1:MouseEvent) : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("NewYear2026.claim",[Character.char_id,Character.sessionkey],this.claimNewYearResponse);
      }
      
      private function claimNewYearResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.main.giveReward(1,param1.rewards,"christmas");
            Character.addRewards(param1.rewards);
            this.openNewYear(null);
         }
         else
         {
            this.main.getNotice(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function closeNewYear(param1:MouseEvent) : void
      {
         this.panelMC.newYearMC.visible = false;
         this.panelMC.menuMC.visible = true;
      }
      
      private function openRewardList(param1:MouseEvent) : void
      {
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         this.hidePanels();
         this.panelMC.rewardListMC.visible = true;
         this.eventHandler.addListener(this.panelMC.rewardListMC.btn_close,MouseEvent.CLICK,this.closeRewardList);
         this.eventHandler.addListener(this.panelMC.rewardListMC.btn_mm,MouseEvent.CLICK,this.openMaterialMarket);
         var _loc2_:Object = GameData.get("christmas2025");
         var _loc3_:Array = ["hair","set","back","weapon","skill"];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc2_.rewards_preview[_loc3_[_loc4_]];
            _loc6_ = 0;
            while(_loc6_ < 4)
            {
               this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].visible = false;
               this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].amountTxt.text = "";
               this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].btn_preview.visible = false;
               if(_loc6_ < _loc5_.length)
               {
                  _loc7_ = _loc5_[_loc6_].replace("%s",Character.character_gender);
                  this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].visible = true;
                  this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].btn_preview.visible = _loc7_.indexOf("skill_") == -1 ? false : true;
                  this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].btn_preview.metaData = {"skillId":_loc7_};
                  this.eventHandler.addListener(this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].btn_preview,MouseEvent.CLICK,this.openPreview);
                  NinjaSage.loadItemIcon(this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_],_loc7_);
                  this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = false;
                  if(Character.hasSkill(_loc7_) > 0)
                  {
                     this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = true;
                     this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.text = "Owned";
                  }
                  if(Character.isItemOwned(_loc7_) > 0)
                  {
                     this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.visible = true;
                     this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].ownedTxt.text = "Owned";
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
         this.panelMC.menuMC.visible = true;
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            _loc3_ = 0;
            while(_loc3_ < 4)
            {
               GF.removeAllChild(this.panelMC.rewardListMC["item_" + _loc2_]["iconMC_" + _loc3_].rewardIcon.iconHolder);
               GF.removeAllChild(this.panelMC.rewardListMC["item_" + _loc2_]["iconMC_" + _loc3_].skillIcon.iconHolder);
               _loc3_++;
            }
            _loc2_++;
         }
      }
      
      private function openPreview(param1:MouseEvent) : void
      {
         this.panelMC.previewMC.visible = true;
         this.eventHandler.addListener(this.panelMC.previewMC.btn_close,MouseEvent.CLICK,this.closePreview);
         this.eventHandler.addListener(this.panelMC.previewMC.btn_replay,MouseEvent.CLICK,this.handleReplay);
         this.selectedPreviewSkill = param1.currentTarget.metaData.skillId;
         this.loadSkillAndPreview();
      }
      
      private function loadSkillAndPreview() : void
      {
         var _loc1_:* = "skills/" + this.selectedPreviewSkill + ".swf";
         var _loc2_:* = this.loaderSwf.add(_loc1_);
         _loc2_.addEventListener(BulkLoader.COMPLETE,this.completePreview);
         this.loaderSwf.start();
      }
      
      private function completePreview(param1:Event) : void
      {
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         var _loc3_:Object = SkillLibrary.getSkillInfo(this.selectedPreviewSkill);
         var _loc4_:MovieClip = param1.target.content[this.selectedPreviewSkill];
         this.previewMC = new PreviewManager(this.main,_loc4_,_loc3_);
         this.panelMC.previewMC.skillMc.scaleX = 1.5;
         this.panelMC.previewMC.skillMc.scaleY = 1.5;
         this.panelMC.previewMC.skillMc.addChild(this.previewMC.preview_mc);
         this.previewMC.preview_mc.gotoAndPlay(2);
      }
      
      private function closePreview(param1:MouseEvent) : void
      {
         GF.removeAllChild(this.panelMC.previewMC.skillMc);
         this.previewMC.destroy();
         this.previewMC = null;
         this.panelMC.previewMC.visible = false;
      }
      
      private function openMinigame(param1:MouseEvent) : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("ChristmasEvent2025.getMinigameData",[Character.char_id,Character.sessionkey],this.onGetMinigameData);
      }
      
      private function onGetMinigameData(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.minigameResponse = param1;
            this.openMinigameUI();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function openMinigameUI() : void
      {
         this.isMinigameOpen = true;
         this.panelMC.minigameCoverMC.visible = true;
         this.eventHandler.addListener(this.panelMC.minigameCoverMC.btn_close,MouseEvent.CLICK,this.closeMinigame);
         this.eventHandler.addListener(this.panelMC.minigameCoverMC.heartBtn,MouseEvent.CLICK,this.refillConfirmation);
         this.eventHandler.addListener(this.panelMC.minigameCoverMC.btn_start,MouseEvent.CLICK,this.startMinigame);
         this.eventHandler.addListener(this.panelMC.minigameCoverMC.getMoreBtn,MouseEvent.CLICK,this.openRecharge);
         this.panelMC.minigameCoverMC.tokenTxt.text = Character.account_tokens;
         this.updateMinigameEnergy();
         var _loc1_:int = 0;
         while(_loc1_ < 2)
         {
            NinjaSage.loadItemIcon(this.panelMC.minigameCoverMC["iconMc_" + _loc1_],this.minigameData[_loc1_]);
            this.panelMC.minigameCoverMC["iconMc_" + _loc1_].amountTxt.text = "";
            this.panelMC.minigameCoverMC["iconMc_" + _loc1_].btn_preview.visible = this.minigameData[_loc1_].indexOf("skill_") == -1 ? false : true;
            this.panelMC.minigameCoverMC["iconMc_" + _loc1_].btn_preview.metaData = {"skillId":this.minigameData[_loc1_]};
            this.eventHandler.addListener(this.panelMC.minigameCoverMC["iconMc_" + _loc1_].btn_preview,MouseEvent.CLICK,this.openPreview);
            this.panelMC.minigameCoverMC["iconMc_" + _loc1_].ownedTxt.visible = false;
            if(Character.hasSkill(this.minigameData[_loc1_]) > 0)
            {
               this.panelMC.minigameCoverMC["iconMc_" + _loc1_].ownedTxt.visible = true;
               this.panelMC.minigameCoverMC["iconMc_" + _loc1_].ownedTxt.text = "Owned";
            }
            if(Character.isItemOwned(this.minigameData[_loc1_]) > 0)
            {
               this.panelMC.minigameCoverMC["iconMc_" + _loc1_].ownedTxt.visible = true;
               this.panelMC.minigameCoverMC["iconMc_" + _loc1_].ownedTxt.text = "Owned";
            }
            _loc1_++;
         }
      }
      
      private function startMinigame(param1:MouseEvent) : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("ChristmasEvent2025.startMinigame",[Character.char_id,Character.sessionkey],this.onStartMinigame);
      }
      
      private function onStartMinigame(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            if(this.petFrenzy)
            {
               GF.removeAllChild(this.petFrenzy);
               this.petFrenzy.destroy();
               this.petFrenzy = null;
            }
            Character.battle_code = param1.code;
            this.petFrenzy = new PetFrenzy(this.main,this);
            this.main.loader.addChild(this.petFrenzy);
            this.hideThisPanel();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      public function showThisPanel() : void
      {
         this.panelMC.visible = true;
         this.updateMinigameEnergy();
      }
      
      public function hideThisPanel() : void
      {
         this.panelMC.visible = false;
      }
      
      private function updateMinigameEnergy() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < 8)
         {
            this.panelMC.minigameCoverMC["heart_" + _loc1_].visible = false;
            if(this.minigameResponse.energy > _loc1_)
            {
               this.panelMC.minigameCoverMC["heart_" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function closeMinigame(param1:MouseEvent) : void
      {
         this.isMinigameOpen = false;
         this.panelMC.minigameCoverMC.visible = false;
      }
      
      private function handleReplay(param1:MouseEvent) : void
      {
         this.previewMC.preview_mc.gotoAndPlay(2);
      }
      
      private function openRecharge(param1:MouseEvent) : void
      {
         this.main.loadPanel("Panels.Recharge");
      }
      
      private function openMaterialMarket(param1:MouseEvent) : void
      {
         this.main.loadPanel("Panels.MaterialMarket");
      }
      
      private function openLeaderboard(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("Leaderboard","Leaderboard");
      }
      
      private function openChristmasGacha(param1:MouseEvent) : void
      {
         this.main.loadExternalSwfPanel("ChristmasGacha","ChristmasGacha");
      }
      
      private function closePanel(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         this.main.handleVillageHUDVisibility(true);
         GF.removeAllChild(this.panelMC);
         NinjaSage.clearLoader();
         this.loaderSwf.clear();
         this.loaderSwf = null;
         this.eventHandler.removeAllEventListeners();
         if(this.previewMC)
         {
            this.previewMC.destroy();
         }
         this.previewMC = null;
         GF.removeAllChild(this.petFrenzy);
         if(this.petFrenzy)
         {
            this.petFrenzy.destroy();
         }
         this.petFrenzy = null;
         this.eventHandler = null;
         this.panelMC = null;
         this.response = null;
         this.bossData = null;
         this.milestoneData = null;
         this.newYearData = null;
         this.minigameData = null;
         this.main = null;
      }
   }
}

