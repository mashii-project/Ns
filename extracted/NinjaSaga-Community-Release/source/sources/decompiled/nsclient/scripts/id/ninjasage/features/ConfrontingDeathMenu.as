package id.ninjasage.features
{
   import Managers.NinjaSage;
   import Managers.PreviewManager;
   import Managers.StatManager;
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
   
   public class ConfrontingDeathMenu extends MovieClip
   {
      
      private var main:*;
      
      private var panelMC:MovieClip;
      
      private var eventHandler:EventHandler;
      
      private var confirmation:Confirmation;
      
      private var response:Object;
      
      private var bossData:Object;
      
      private var milestoneData:Array;
      
      private var selectedBoss:int;
      
      private var skillData:Array;
      
      private var REFILL_PRICE:int = 50;
      
      private var selectedBuySkill:int = -1;
      
      private var selectedPreviewSkill:String;
      
      private var skillPrice:int;
      
      private var loaderSwf:BulkLoader;
      
      private var previewMC:PreviewManager;
      
      public function ConfrontingDeathMenu(param1:*, param2:*)
      {
         var _loc5_:int = 0;
         var _loc3_:Object = GameData.get("confrontingdeath2025");
         var _loc4_:* = {"level":Character.character_lvl};
         super();
         this.skillData = [];
         this.bossData = {
            "bossId":_loc3_.bosses.id,
            "bossName":_loc3_.bosses.name,
            "bossDescription":_loc3_.bosses.description,
            "bossLevel":[int(Character.character_lvl) + _loc3_.bosses.levels[0],int(Character.character_lvl) + _loc3_.bosses.levels[1]],
            "bossGold":int(Util.calculateFromString(_loc3_.bosses.gold,_loc4_)),
            "bossXp":int(Util.calculateFromString(_loc3_.bosses.gold,_loc4_)),
            "bossReward":_loc3_.bosses.rewards,
            "battleBackground":_loc3_.bosses.background
         };
         _loc5_ = 0;
         while(_loc5_ < _loc3_.training.length)
         {
            this.skillData.push({
               "skillId":_loc3_.training[_loc5_].id,
               "skillPrice":_loc3_.training[_loc5_].price,
               "skillName":_loc3_.training[_loc5_].name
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
         this.loaderSwf = BulkLoader.createUniqueNamedLoader(12);
         this.main.handleVillageHUDVisibility(false);
         this.getEventData();
      }
      
      private function getEventData() : void
      {
         this.main.loading(true);
         this.main.amf_manager.service("ConfrontingDeathEvent2025.getBattleData",[Character.char_id,Character.sessionkey],this.onGetEventData);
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
            this.panelMC.bossDetailMc.energyMC["heart_" + _loc1_].visible = false;
            if(this.response.energy > _loc1_)
            {
               this.panelMC.bossDetailMc.energyMC["heart_" + _loc1_].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function initUI() : void
      {
         this.panelMC.milestoneMC.visible = false;
         this.panelMC.rewardListMC.visible = false;
         this.panelMC.trainingMC.visible = false;
         this.panelMC.bossDetailMc.visible = false;
         this.panelMC.menuMC.visible = true;
         this.eventHandler.addListener(this.panelMC.menuMC.btn_close,MouseEvent.CLICK,this.closePanel);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_rewardList,MouseEvent.CLICK,this.openRewardList);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_milestone,MouseEvent.CLICK,this.openMilestone);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_battle,MouseEvent.CLICK,this.openBossDetail);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_training,MouseEvent.CLICK,this.openTraining);
         this.eventHandler.addListener(this.panelMC.menuMC.btn_leaderboard,MouseEvent.CLICK,this.openLeaderboard);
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
         this.main.amf_manager.service("ConfrontingDeathEvent2025.refillEnergy",[Character.char_id,Character.sessionkey],this.refillResponse);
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
         this.eventHandler.addListener(this.panelMC.bossDetailMc.btn_close,MouseEvent.CLICK,this.closeBossDetail);
         this.eventHandler.addListener(this.panelMC.bossDetailMc.btn_start,MouseEvent.CLICK,this.startBattle);
         this.eventHandler.addListener(this.panelMC.bossDetailMc.energyMC.heartBtn,MouseEvent.CLICK,this.refillConfirmation);
         this.eventHandler.addListener(this.panelMC.bossDetailMc.btn_milestone,MouseEvent.CLICK,this.openMilestone);
         this.panelMC.bossDetailMc.rewardMC.goldMc.txt.text = this.bossData.bossGold;
         this.panelMC.bossDetailMc.rewardMC.xpMc.txt.text = this.bossData.bossXp;
         this.panelMC.bossDetailMc.txt_level.text = "Lv. " + this.bossData.bossLevel[1];
         this.panelMC.bossDetailMc.txt_name.text = this.bossData.bossName;
         this.panelMC.bossDetailMc.txt_description.text = this.bossData.bossDescription;
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            this.panelMC.bossDetailMc.rewardMC["iconMc_" + _loc2_].visible = false;
            if(this.bossData.bossReward.length > _loc2_)
            {
               this.panelMC.bossDetailMc.rewardMC["iconMc_" + _loc2_].visible = true;
               NinjaSage.loadItemIcon(this.panelMC.bossDetailMc.rewardMC["iconMc_" + _loc2_],this.bossData.bossReward[_loc2_]);
            }
            this.panelMC.bossDetailMc.rewardMC["iconMc_" + _loc2_].amountTxt.text = "";
            this.panelMC.bossDetailMc.rewardMC["iconMc_" + _loc2_].ownedTxt.text = "";
            _loc2_++;
         }
      }
      
      private function startBattle(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = this.bossData.bossId["battle_2"][0];
         Character.christmas_boss_num = 0;
         Character.christmas_boss_id = _loc6_;
         _loc2_ = StatManager.calculate_stats_with_data("agility");
         _loc3_ = EnemyInfo.getCopy(_loc6_);
         _loc5_ = "id:" + _loc3_["enemy_id"] + "|hp:" + _loc3_["enemy_hp"] + "|agility:" + _loc3_["enemy_agility"];
         _loc4_ = Hex.fromArray(Crypto.getHash("sha256").hash(Crypto.bytesArray(String(Character.char_id) + String(_loc6_) + _loc5_ + String(_loc2_))));
         this.main.loading(true);
         this.main.amf_manager.service("ConfrontingDeathEvent2025.startBattle",[Character.char_id,_loc6_,_loc2_,_loc5_,_loc4_,Character.sessionkey],this.onStartEventAmf);
      }
      
      private function onStartEventAmf(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            Character.battle_code = param1.code;
            this.main.confronting_death_battle_counter = 0;
            this.main.loadConfrontingDeathDialogue("scene_1");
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
         this.panelMC.milestoneMC.txt_title.text = "Milestone";
         this.eventHandler.addListener(this.panelMC.milestoneMC.btn_close,MouseEvent.CLICK,this.closeMilestone);
         this.main.loading(true);
         this.main.amf_manager.service("ConfrontingDeathEvent2025.getBonusRewards",[Character.char_id,Character.sessionkey],this.openMilestoneRewards);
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
            this.panelMC.milestoneMC.txt_draws.text = "You\'ve Battles " + param1.milestone + " times !";
            _loc2_ = 0;
            while(_loc2_ < 8)
            {
               _loc3_ = param1.rewards[_loc2_] == false && param1.milestone >= this.milestoneData[_loc2_].rewardReq ? true : false;
               _loc4_ = param1.rewards[_loc2_] == true;
               this.panelMC.milestoneMC["reward_" + _loc2_]["btn_claim"].visible = _loc3_;
               this.panelMC.milestoneMC["reward_" + _loc2_].lock.visible = true;
               this.panelMC.milestoneMC["reward_" + _loc2_].skullMc.greenSkull.visible = false;
               if(_loc3_)
               {
                  this.panelMC.milestoneMC["reward_" + _loc2_].lock.visible = false;
                  this.panelMC.milestoneMC["reward_" + _loc2_].skullMc.greenSkull.visible = true;
                  this.eventHandler.addListener(this.panelMC.milestoneMC["reward_" + _loc2_]["btn_claim"],MouseEvent.CLICK,this.onClaimBonusRequest);
               }
               if(_loc4_)
               {
                  this.panelMC.milestoneMC["reward_" + _loc2_].lock.visible = false;
                  this.panelMC.milestoneMC["reward_" + _loc2_].skullMc.greenSkull.visible = true;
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
         this.main.amf_manager.service("ConfrontingDeathEvent2025.claimBonusRewards",[Character.char_id,Character.sessionkey,_loc2_],this.onClaimBonusResponse);
      }
      
      private function onClaimBonusResponse(param1:Object) : *
      {
         if(param1.status == 1)
         {
            Character.addRewards(param1.reward);
            this.main.HUD.setBasicData();
            this.main.giveReward(1,param1.reward,"halloween");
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
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            GF.removeAllChild(this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].rewardIcon.iconHolder);
            GF.removeAllChild(this.panelMC.milestoneMC["reward_" + _loc2_]["iconMc"].skillIcon.iconHolder);
            _loc2_++;
         }
      }
      
      private function openRewardList(param1:MouseEvent) : void
      {
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         this.panelMC.rewardListMC.visible = true;
         this.eventHandler.addListener(this.panelMC.rewardListMC.btn_close,MouseEvent.CLICK,this.closeRewardList);
         this.eventHandler.addListener(this.panelMC.rewardListMC.btn_mm,MouseEvent.CLICK,this.openMaterialMarket);
         var _loc2_:Object = GameData.get("confrontingdeath2025");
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
               if(_loc6_ < _loc5_.length)
               {
                  _loc7_ = _loc5_[_loc6_].replace("%s",Character.character_gender);
                  this.panelMC.rewardListMC["item_" + _loc4_]["iconMC_" + _loc6_].visible = true;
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
      
      private function openTraining(param1:MouseEvent) : void
      {
         this.panelMC.trainingMC.visible = true;
         this.panelMC.trainingMC.previewMC.visible = false;
         this.eventHandler.addListener(this.panelMC.trainingMC.btn_close,MouseEvent.CLICK,this.closeTraining);
         var _loc2_:int = 0;
         while(_loc2_ < this.skillData.length)
         {
            this.panelMC.trainingMC["skill_" + _loc2_]["iconMC"].amountTxt.text = "";
            this.panelMC.trainingMC["skill_" + _loc2_]["iconMC"].ownedTxt.text = "";
            this.panelMC.trainingMC["skill_" + _loc2_].txt_name.text = this.skillData[_loc2_].skillName;
            this.panelMC.trainingMC["skill_" + _loc2_]["price_0"].text = this.skillData[_loc2_].skillPrice[0];
            this.panelMC.trainingMC["skill_" + _loc2_]["price_1"].text = this.skillData[_loc2_].skillPrice[1];
            NinjaSage.loadItemIcon(this.panelMC.trainingMC["skill_" + _loc2_]["iconMC"],this.skillData[_loc2_].skillId);
            this.eventHandler.addListener(this.panelMC.trainingMC["skill_" + _loc2_].btn_emblem,MouseEvent.CLICK,this.openRecharge);
            this.eventHandler.addListener(this.panelMC.trainingMC["skill_" + _loc2_].btn_preview,MouseEvent.CLICK,this.openPreview);
            this.eventHandler.addListener(this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_0,MouseEvent.CLICK,this.showConfirmationSkill);
            this.eventHandler.addListener(this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_1,MouseEvent.CLICK,this.showConfirmationSkill);
            if(Character.account_type == 0)
            {
               this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_0.visible = true;
               this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_1.visible = false;
               this.panelMC.trainingMC["skill_" + _loc2_].btn_emblem.visible = true;
               this.panelMC.trainingMC["skill_" + _loc2_].txt_bought_0.visible = true;
               this.panelMC.trainingMC["skill_" + _loc2_].txt_bought_1.visible = false;
            }
            else
            {
               this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_0.visible = false;
               this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_1.visible = true;
               this.panelMC.trainingMC["skill_" + _loc2_].btn_emblem.visible = false;
               this.panelMC.trainingMC["skill_" + _loc2_].txt_bought_0.visible = false;
               this.panelMC.trainingMC["skill_" + _loc2_].txt_bought_1.visible = true;
            }
            if(Character.hasSkill(this.skillData[_loc2_].skillId) > 0)
            {
               this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_0.visible = false;
               this.panelMC.trainingMC["skill_" + _loc2_].btn_buy_1.visible = false;
               if(Character.account_type == 1)
               {
                  this.panelMC.trainingMC["skill_" + _loc2_].btn_emblem.visible = false;
               }
               this.panelMC.trainingMC["skill_" + _loc2_]["iconMC"].ownedTxt.text = "Owned";
            }
            _loc2_++;
         }
         if(Character.hasSkill(this.skillData[1].skillId) > 0)
         {
            this.panelMC.trainingMC["skill_0"].btn_buy_0.visible = false;
            this.panelMC.trainingMC["skill_0"].btn_buy_1.visible = false;
            if(Character.account_type == 1)
            {
               this.panelMC.trainingMC["skill_0"].btn_emblem.visible = false;
            }
            this.panelMC.trainingMC["skill_0"]["iconMC"].ownedTxt.text = "Owned";
         }
      }
      
      private function openPreview(param1:MouseEvent) : void
      {
         this.panelMC.trainingMC.previewMC.visible = true;
         this.eventHandler.addListener(this.panelMC.trainingMC.previewMC.btn_close,MouseEvent.CLICK,this.closePreview);
         this.eventHandler.addListener(this.panelMC.trainingMC.previewMC.btn_replay,MouseEvent.CLICK,this.handleReplay);
         this.selectedPreviewSkill = this.skillData[param1.currentTarget.parent.name.replace("skill_","")].skillId;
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
         this.panelMC.trainingMC.previewMC.skillMc.addChild(this.previewMC.preview_mc);
         this.previewMC.preview_mc.gotoAndPlay(2);
      }
      
      private function closePreview(param1:MouseEvent) : void
      {
         GF.removeAllChild(this.panelMC.trainingMC.previewMC.skillMc);
         this.panelMC.trainingMC.previewMC.visible = false;
      }
      
      private function handleReplay(param1:MouseEvent) : void
      {
         this.previewMC.preview_mc.gotoAndPlay(2);
      }
      
      private function showConfirmationSkill(param1:MouseEvent) : void
      {
         var e:MouseEvent = param1;
         this.selectedBuySkill = e.currentTarget.parent.name.replace("skill_","");
         this.confirmation = new Confirmation();
         this.skillPrice = this.skillData[this.selectedBuySkill].skillPrice[Character.account_type];
         this.confirmation.txtMc.txt.text = "Confirm buying " + this.skillData[this.selectedBuySkill].skillName + " for " + this.skillPrice + " tokens?";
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
         this.main.amf_manager.service("ConfrontingDeathEvent2025.buySkill",[Character.char_id,Character.sessionkey,this.selectedBuySkill],this.buyResponse);
      }
      
      private function buyResponse(param1:Object) : void
      {
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.main.giveReward(1,this.skillData[this.selectedBuySkill].skillId,"halloween");
            Character.updateSkills(this.skillData[this.selectedBuySkill].skillId,true);
            Character.account_tokens = int(Character.account_tokens) - this.skillPrice;
            if(this.selectedBuySkill > 0)
            {
               Character.updateSkills(this.skillData[0].skillId,false);
            }
            this.openTraining(null);
            this.main.HUD.setBasicData();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
         }
      }
      
      private function closeTraining(param1:MouseEvent) : void
      {
         this.panelMC.trainingMC.visible = false;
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
         this.skillData = null;
         this.main = null;
      }
   }
}

