package Combat
{
   import Managers.NinjaSage;
   import Storage.NpcInfo;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.utils.setTimeout;
   import id.ninjasage.Log;
   
   public class NpcModel
   {
      
      public var player_team:String;
      
      public var player_number:int;
      
      public var player_identification:String;
      
      public var npc_info:*;
      
      public var object_mc:MovieClip;
      
      public var object_head:MovieClip;
      
      public var npc_movieclip_holder:String;
      
      public var theft_mode:Boolean = false;
      
      public var unyielding_mode:Boolean = false;
      
      public var debuff_resist:Boolean = false;
      
      public var attack_results:Array = [];
      
      public var attack_result:Object = {
         "damage":0,
         "effects":[],
         "multi_hit":false,
         "self_target":false
      };
      
      public var IS_BLOCK_DAMAGE:Boolean = false;
      
      public var IS_DODGED:Boolean = false;
      
      public var IS_CHAOS:Boolean = false;
      
      public var knowledge_of_time:Object;
      
      public var health_manager:HealthManager;
      
      public var effects_manager:EffectsManager;
      
      public function NpcModel(param1:String, param2:int, param3:String)
      {
         super();
         this.player_team = param1;
         this.player_number = param2;
         this.player_identification = param3;
         this.knowledge_of_time = {
            "is_active":false,
            "stored_damage":0
         };
         this.npc_movieclip_holder = this.player_team == "player" ? "charMc_" : "enemyMc_";
         BattleManager.getBattle()[this.npc_movieclip_holder + this.player_number].charMc.scaleX = this.player_team == "player" ? -1 : 1;
         this.health_manager = new HealthManager(this.player_team,this.player_number);
         this.effects_manager = new EffectsManager(this.player_team,this.player_number);
         BattleManager.getMain().loadNpcSWF(this.player_identification,this.onNpcLoaded);
      }
      
      public function onNpcLoaded(param1:Event) : *
      {
         var _loc3_:int;
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         this.npc_info = NpcInfo.getCopy(this.player_identification);
         this.npc_info.curr_skill_cooldowns = [0,0,0,0,0,0,0];
         this.object_mc = param1.target.content[this.player_identification];
         this.object_mc.gotoAndStop(1);
         this.object_mc.stopAllMovieClips();
         this.object_head = param1.target.content["npc_head"];
         this.setFrameScript();
         this.object_mc.scaleX = this.npc_info.size_x * BattleVars.NPC_SCALE;
         this.object_mc.scaleY = this.npc_info.size_y * BattleVars.NPC_SCALE;
         this.health_manager.fillHealth(this.npc_info);
         GF.removeAllChild(BattleManager.getBattle()[this.npc_movieclip_holder + this.player_number].charMc);
         BattleManager.getBattle()[this.npc_movieclip_holder + this.player_number].charMc.addChild(this.object_mc);
         BattleManager.getBattle()[this.npc_movieclip_holder + this.player_number].charMc.character_model = this;
         _loc3_ = this.player_number + 1;
         setTimeout(BattleManager.loadPlayerTeam,100,_loc3_);
         try
         {
            param1.target.loader.unloadAndStop(true);
         }
         catch(e:*)
         {
         }
      }
      
      public function getAgility() : Number
      {
         return Number(this.npc_info.npc_agility);
      }
      
      public function getHead() : MovieClip
      {
         return this.object_head;
      }
      
      public function findSkillByOrder() : *
      {
         var _loc1_:int = 0;
         var _loc2_:int = -1;
         var _loc3_:Array = this.npc_info.attacks;
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = int(_loc3_[_loc4_].order);
            if(this.npc_info.curr_skill_cooldowns[_loc1_] < 1)
            {
               _loc2_ = _loc1_;
               break;
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function viceRapidCooldown(param1:int, param2:String) : *
      {
         var _loc3_:* = 1;
         while(_loc3_ < this.npc_info.curr_skill_cooldowns.length)
         {
            this.npc_info.curr_skill_cooldowns[_loc3_] = int(this.npc_info.curr_skill_cooldowns[_loc3_]) + param1;
            _loc3_++;
         }
         Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),param2,false);
      }
      
      public function randomOblivion(param1:int, param2:String = "", param3:int = 0) : *
      {
         var _loc4_:* = NumberUtil.randomInt(0,this.npc_info.curr_skill_cooldowns.length - 1);
         if(this.npc_info.curr_skill_cooldowns[_loc4_] == 0)
         {
            this.npc_info.curr_skill_cooldowns[_loc4_] = param1;
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),param2,false);
         }
         else if(param3 < this.npc_info.curr_skill_cooldowns.length)
         {
            param3++;
            this.randomOblivion(param1,param2,param3);
         }
         else
         {
            this.npc_info.curr_skill_cooldowns[_loc4_] = param1;
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),param2,false);
         }
      }
      
      public function targetIsSleeping() : *
      {
         var target:int = 0;
         var target_model:* = undefined;
         try
         {
            target = this.player_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
            target_model = this.player_team == "player" ? BattleManager.getBattle().enemy_team_players[target] : BattleManager.getBattle().character_team_players[target];
            if(Boolean(target_model.effects_manager.hadEffect("sleep")) || Boolean(target_model.effects_manager.hadEffect("pet_sleep")))
            {
               return true;
            }
         }
         catch(e:*)
         {
            Log.error(this,"targetIsSleeping",e);
         }
         return false;
      }
      
      public function getAttack(param1:Boolean = true) : *
      {
         var _loc2_:* = 0;
         while(_loc2_ < this.npc_info.curr_skill_cooldowns.length)
         {
            if(this.npc_info.curr_skill_cooldowns[_loc2_] > 0 && param1)
            {
               --this.npc_info.curr_skill_cooldowns[_loc2_];
            }
            _loc2_++;
         }
         var _loc3_:int = -1;
         var _loc4_:* = NumberUtil.randomInt(0,this.npc_info.attacks.length - 1);
         if(_loc3_ != -1)
         {
            _loc4_ = _loc3_;
         }
         if(this.npc_info.curr_skill_cooldowns[_loc4_] > 0)
         {
            return this.getAttack(false);
         }
         if(this.player_team == "player")
         {
            BattleVars.getRandomPlayerTarget();
         }
         this.npc_info.curr_skill_cooldowns[_loc4_] = this.npc_info.attacks[_loc4_].cooldown;
         BattleManager.getBattle().setDefender("enemy",BattleVars.PLAYER_TARGET);
         var _loc5_:* = BattleManager.getBattle().getDefender();
         var _loc6_:* = Math.round(20 + _loc5_.getLevel() / 2 * (1 + 0.06 * _loc5_.getLevel()));
         var _loc7_:Object = this.npc_info.attacks[_loc4_];
         var _loc8_:* = Math.floor(_loc7_.dmg * _loc6_);
         if("is_static" in _loc7_ && Boolean(_loc7_.is_static))
         {
            _loc8_ = Math.floor(_loc7_.dmg);
         }
         var _loc9_:* = _loc7_.multi_hit;
         var _loc10_:* = _loc7_.effects;
         _loc10_ = BattleManager.getBattle().checkForDisperse(_loc10_);
         var _loc11_:Boolean = _loc7_.dmg == 0 ? true : false;
         var _loc12_:Boolean = this.targetIsSleeping();
         if(_loc12_ && !_loc11_)
         {
            BattleManager.startRun();
            return [0,[],false,false];
         }
         this.gotoAttackPos(_loc7_,BattleVars.PLAYER_TARGET,_loc9_);
         this.attack_results = [_loc8_,_loc10_,_loc9_,_loc11_];
         this.attack_result = {
            "damage":_loc8_,
            "effects":_loc10_,
            "multi_hit":_loc9_,
            "self_target":_loc11_
         };
         this.object_mc.gotoAndPlay(_loc7_.animation);
         return _loc7_;
      }
      
      public function handleChaos() : *
      {
         BattleManager.startRun();
      }
      
      public function getAccuracy() : int
      {
         var _loc1_:int = int(this.npc_info.npc_accuracy);
         var _loc2_:Array = this.effects_manager.getActiveBuff("accuracy");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("accuracy");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"accuracy");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"accuracy");
      }
      
      public function getDodgeRate() : int
      {
         var _loc4_:Number = Number(NaN);
         var _loc1_:int = int(this.npc_info.npc_dodge);
         var _loc2_:Array = this.effects_manager.getActiveBuff("dodge");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("dodge");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"dodge");
         _loc1_ = BattleManager.modifyChance(_loc3_,"RM",_loc1_,"dodge");
         _loc4_ = Number(BattleManager.getBattle().attacker_model.effects_manager.getIgnoreDodgeBySenjutsu());
         if(_loc4_ > 0 && BattleVars.SKILL_USED_ID == "skill_3104")
         {
            _loc1_ -= _loc4_;
         }
         return _loc1_;
      }
      
      public function getCombustionChance() : int
      {
         var _loc1_:Number = Number(this.npc_info.npc_combustion);
         var _loc2_:Array = this.effects_manager.getActiveBuff("combustion");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("combustion");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_);
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_);
      }
      
      public function getCriticalChance() : int
      {
         var _loc1_:Number = Number(this.npc_info.npc_critical);
         var _loc2_:Array = this.effects_manager.getActiveBuff("critical");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("critical");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"critical");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"critical");
      }
      
      public function getPurify() : int
      {
         var _loc1_:Number = Number(this.npc_info.npc_purify);
         var _loc2_:Array = this.effects_manager.getActiveBuff("purify");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("purify");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"purify");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"purify");
      }
      
      public function getReactiveForce() : int
      {
         return 0;
      }
      
      public function getAttackResults() : Array
      {
         return this.attack_results;
      }
      
      public function getAttackResult() : Object
      {
         return this.attack_result;
      }
      
      public function getLevel() : int
      {
         return this.npc_info.npc_level;
      }
      
      public function isCharacter() : Boolean
      {
         return false;
      }
      
      public function isDead() : Boolean
      {
         return this.health_manager.isDead();
      }
      
      public function isPet() : Boolean
      {
         return false;
      }
      
      public function isEnemy() : Boolean
      {
         return false;
      }
      
      public function isNpc() : Boolean
      {
         return true;
      }
      
      public function checkBlockDamage() : Boolean
      {
         return false;
      }
      
      public function checkConvertDamage() : Boolean
      {
         return false;
      }
      
      public function checkConvertDamageCP() : Boolean
      {
         return false;
      }
      
      public function reduceHealth(param1:int) : *
      {
         this.health_manager.reduceHealth(param1);
      }
      
      public function playWin() : *
      {
      }
      
      public function playRun() : *
      {
      }
      
      public function playAnimation(param1:String) : *
      {
         this.object_mc.gotoAndPlay(param1);
      }
      
      public function getPlayerTeam() : String
      {
         return this.player_team;
      }
      
      public function getPlayerNumber() : int
      {
         return this.player_number;
      }
      
      public function standByFrameEnd() : *
      {
         this.object_mc.x = 0;
         this.object_mc.y = 0;
         this.object_mc.gotoAndPlay("standby");
      }
      
      public function attackHit() : *
      {
         BattleManager.getBattle().hitEnemyNpc();
      }
      
      public function attackFinish() : *
      {
         this.standByFrameEnd();
         BattleManager.getBattle().npcAttacked();
      }
      
      public function dodgeFrame() : *
      {
         this.standByFrameEnd();
      }
      
      public function attackedFrame() : *
      {
         this.standByFrameEnd();
      }
      
      public function deadFrame() : *
      {
         this.object_mc.gotoAndStop(this.object_mc.totalFrames - 1);
         BattleManager.getBattle().enemyDead();
      }
      
      public function setFrameScript() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc1_:int = 0;
         while(_loc1_ < this.npc_info.attacks.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.npc_info.attacks[_loc1_].anims.hit.length)
            {
               this.object_mc.addFrameScript(this.npc_info.attacks[_loc1_].anims.hit[_loc2_],this.attackHit);
               _loc2_++;
            }
            _loc3_ = NinjaSage.getLabelFrames(this.object_mc,this.npc_info.attacks[_loc1_].animation).end - 1;
            this.object_mc.addFrameScript(_loc3_,this.attackFinish);
            _loc1_++;
         }
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"standby").end - 1,this.standByFrameEnd);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dodge").end - 1,this.dodgeFrame);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"hit").end - 1,this.attackedFrame);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dead").end - 1,this.deadFrame);
         this.object_mc.gotoAndPlay("standby");
      }
      
      public function clearFrameScript() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc1_:int = 0;
         while(_loc1_ < this.npc_info.attacks.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.npc_info.attacks[_loc1_].anims.hit.length)
            {
               this.object_mc.addFrameScript(this.npc_info.attacks[_loc1_].anims.hit[_loc2_],null);
               _loc2_++;
            }
            _loc3_ = NinjaSage.getLabelFrames(this.object_mc,this.npc_info.attacks[_loc1_].animation).end - 1;
            this.object_mc.addFrameScript(_loc3_,null);
            _loc1_++;
         }
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"standby").end - 1,null);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dodge").end - 1,null);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"hit").end - 1,null);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dead").end - 1,null);
         this.object_mc.stopAllMovieClips();
      }
      
      public function gotoAttackPos(param1:Object, param2:int, param3:Boolean) : *
      {
         if(param1.posType == BattleVars.Position_START)
         {
            this.object_mc.x = 0;
            this.object_mc.y = 0;
            return;
         }
         switch(param1.posType)
         {
            case BattleVars.Position_MELEE_1:
               this.object_mc.x = -470;
               break;
            case BattleVars.Position_MELEE_2:
               this.object_mc.x = -420;
               break;
            case BattleVars.Position_MELEE_3:
               this.object_mc.x = -370;
               break;
            case BattleVars.Position_RANGE_1:
               this.object_mc.x = -220;
               break;
            case BattleVars.Position_RANGE_2:
               this.object_mc.x = -120;
               break;
            case BattleVars.Position_RANGE_3:
               this.object_mc.x = 20;
         }
         if(this.player_number > 0 && !param3)
         {
            this.object_mc.x -= 130;
         }
         if(param2 > 0 && !param3)
         {
            this.object_mc.x -= 130;
         }
         if(this.player_number == 1 && param2 == 0)
         {
            this.object_mc.y += 80;
         }
         if(this.player_number == 2 && param2 == 0)
         {
            this.object_mc.y -= 80;
         }
         if(this.player_number == 0 && param2 == 1)
         {
            this.object_mc.y -= 80;
         }
         if(this.player_number == 0 && param2 == 2)
         {
            this.object_mc.y += 80;
         }
         if(this.player_number == 1 && param2 == 2)
         {
            this.object_mc.y += 160;
         }
         if(this.player_number == 2 && param2 == 1)
         {
            this.object_mc.y -= 160;
         }
         if(param3)
         {
            this.object_mc.y = 0;
         }
      }
      
      public function destroy() : *
      {
         var _loc1_:* = this.npc_movieclip_holder + this.player_number;
         Log.debug(this,"destroy",this.npc_info.npc_id,_loc1_);
         var _loc2_:* = BattleManager.getBattle();
         if(this.object_mc != null && _loc2_ != null)
         {
            if(_loc2_ && _loc1_ in _loc2_ && Boolean(_loc2_[_loc1_].charMc.contains(this.object_mc)))
            {
               _loc2_[_loc1_].charMc.removeChild(this.object_mc);
            }
            _loc2_[_loc1_].charMc.character_model = null;
            GF.removeAllChild(_loc2_[_loc1_].charMc);
            if("skillMc" in _loc2_[_loc1_])
            {
               GF.removeAllChild(_loc2_[_loc1_].skillMc);
            }
            _loc2_[_loc1_] = null;
            this.clearFrameScript();
            GF.removeAllChild(this.object_head);
            GF.removeAllChild(this.object_mc);
            this.object_head = null;
            this.object_mc = null;
         }
         GF.clearArray(this.attack_results);
         this.npc_info = null;
         this.attack_results = null;
         this.attack_result = null;
         this.player_team = null;
         this.player_number = null;
         this.player_identification = null;
         this.npc_movieclip_holder = null;
         this.health_manager.destroy();
         this.health_manager = null;
         this.effects_manager.destroy();
         this.effects_manager = null;
         _loc2_ = null;
         _loc1_ = null;
      }
   }
}

