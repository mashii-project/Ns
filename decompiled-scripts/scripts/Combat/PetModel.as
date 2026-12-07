package Combat
{
   import Managers.NinjaSage;
   import Storage.PetInfo;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.events.Event;
   import id.ninjasage.Log;
   
   public class PetModel
   {
      
      public var pet_team:String;
      
      public var pet_number:int;
      
      public var player_identification:String;
      
      public var pet_data:*;
      
      public var pet_info:*;
      
      public var object_mc:MovieClip;
      
      public var object_head:MovieClip;
      
      public var theft_mode:Boolean = false;
      
      public var unyielding_mode:Boolean = false;
      
      public var debuff_resist:Boolean = false;
      
      public var IS_BLOCK_DAMAGE:Boolean = false;
      
      public var IS_DODGED:Boolean = false;
      
      public var IS_CHAOS:Boolean = false;
      
      public var knowledge_of_time:Object;
      
      public var pet_movieclip_holder:String;
      
      public var health_manager:HealthManager;
      
      public var effects_manager:EffectsManager;
      
      public var attack_results:Array = [];
      
      public var attack_result:Object = {
         "damage":0,
         "effects":[],
         "multi_hit":false,
         "self_target":false
      };
      
      private var destroyed:* = false;
      
      public function PetModel(param1:String, param2:int, param3:String, param4:*)
      {
         super();
         this.pet_team = param1;
         this.pet_number = param2;
         this.player_identification = param3;
         this.pet_data = param4;
         this.knowledge_of_time = {
            "is_active":false,
            "stored_damage":0
         };
         this.health_manager = new HealthManager(this.pet_team + "_pet",this.pet_number);
         this.effects_manager = new EffectsManager(this.pet_team + "_pet",this.pet_number);
         this.pet_movieclip_holder = this.pet_team == "player" ? "charPetMc_" : "enemyPetMc_";
         BattleManager.getBattle()[this.pet_movieclip_holder + this.pet_number].charMc.scaleX = this.pet_team == "player" ? -1 : 1;
         BattleManager.getMain().loadPetSWF(this.player_identification,this.onPetLoaded);
      }
      
      public function getPetMovieClipHolder() : *
      {
         return BattleManager.getBattle()[this.pet_movieclip_holder + this.pet_number];
      }
      
      public function onPetLoaded(param1:Event) : *
      {
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         this.pet_info = PetInfo.getCopy(this.pet_data.pet_swf);
         this.pet_info.pet_level = this.pet_data.pet_level;
         this.pet_info.pet_name = this.pet_data.pet_name;
         this.pet_info.pet_hp = 60 + int(this.pet_info.pet_level) * 40;
         this.pet_info.pet_max_hp = this.pet_info.pet_hp;
         this.pet_info.pet_cp = 60 + int(this.pet_info.pet_level) * 40;
         this.pet_info.pet_max_cp = this.pet_info.pet_cp;
         this.pet_info.pet_agility = 9 + int(this.pet_info.pet_level);
         this.pet_info.team = this.pet_team;
         this.pet_info.num = this.pet_number;
         this.pet_info.pet_skills = "";
         this.pet_info.skills_available = this.pet_data.pet_skills.split(",");
         this.pet_info.curr_skill_cooldowns = [0,0,0,0,0,0];
         this.object_mc = param1.target.content[this.player_identification];
         this.object_mc.gotoAndStop(1);
         this.object_mc.stopAllMovieClips();
         this.object_head = param1.target.content["pet_head"];
         this.setFrameScript();
         this.object_mc.scaleX = this.pet_info.size_x * BattleVars.PET_SCALE;
         this.object_mc.scaleY = this.pet_info.size_y * BattleVars.PET_SCALE;
         GF.removeAllChild(this.getPetMovieClipHolder().charMc);
         this.getPetMovieClipHolder().charMc.addChild(this.object_mc);
         this.getPetMovieClipHolder().charMc.character_model = this;
         this.getPetMovieClipHolder().visible = true;
         this.health_manager.fillHealth(this.pet_info);
         try
         {
            param1.target.loader.unloadAndStop(true);
         }
         catch(e:*)
         {
         }
      }
      
      public function viceRapidCooldown(param1:int, param2:String) : *
      {
         var _loc3_:* = 1;
         while(_loc3_ < this.pet_info.curr_skill_cooldowns.length)
         {
            this.pet_info.curr_skill_cooldowns[_loc3_] = int(this.pet_info.curr_skill_cooldowns[_loc3_]) + param1;
            _loc3_++;
         }
         Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),param2);
      }
      
      public function randomOblivion(param1:int, param2:String = "", param3:int = 0) : *
      {
         var _loc4_:* = NumberUtil.randomInt(0,this.pet_info.curr_skill_cooldowns.length - 1);
         if(this.pet_info.curr_skill_cooldowns[_loc4_] == 0)
         {
            this.pet_info.curr_skill_cooldowns[_loc4_] = param1;
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),param2);
         }
         else if(param3 < this.pet_info.curr_skill_cooldowns.length)
         {
            param3++;
            this.randomOblivion(param1,param2,param3);
         }
         else
         {
            this.pet_info.curr_skill_cooldowns[_loc4_] = param1;
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),param2);
         }
      }
      
      public function resetCooldowns(param1:int = 0) : *
      {
         var _loc2_:* = NumberUtil.randomInt(0,this.pet_info.curr_skill_cooldowns.length - 1);
         if(this.pet_info.curr_skill_cooldowns[_loc2_] > 0)
         {
            this.pet_info.curr_skill_cooldowns[_loc2_] = 0;
         }
         else if(param1 < this.pet_info.curr_skill_cooldowns.length)
         {
            param1++;
            this.resetCooldowns(param1);
         }
      }
      
      public function targetIsSleeping() : *
      {
         var target:int = 0;
         var target_model:* = undefined;
         try
         {
            target = this.pet_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
            target_model = this.pet_team == "player" ? BattleManager.getBattle().enemy_team_players[target] : BattleManager.getBattle().character_team_players[target];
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
      
      public function getAttack(param1:Boolean = true, param2:int = 0) : *
      {
         var _loc13_:* = undefined;
         if(param1)
         {
            _loc13_ = 0;
            while(_loc13_ < this.pet_info.curr_skill_cooldowns.length)
            {
               if(this.pet_info.curr_skill_cooldowns[_loc13_] > 0)
               {
                  --this.pet_info.curr_skill_cooldowns[_loc13_];
               }
               _loc13_++;
            }
         }
         var _loc3_:* = NumberUtil.randomInt(0,this.pet_info.curr_skill_cooldowns.length - 1);
         if(int(this.pet_info.curr_skill_cooldowns[_loc3_]) > 0 || this.pet_info.skills_available[_loc3_] == 0)
         {
            return this.getAttack(false,param2 + 1);
         }
         this.pet_info.curr_skill_cooldowns[_loc3_] = this.pet_info.attacks[_loc3_].cooldown;
         if(this.pet_team == "player")
         {
            BattleVars.getRandomPlayerTarget();
         }
         if(this.pet_team == "enemy")
         {
            BattleVars.getRandomEnemyTarget();
         }
         var _loc4_:Boolean = this.targetIsSleeping();
         var _loc5_:* = this.pet_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
         var _loc6_:* = this.pet_team == "player" ? "enemy" : "player";
         BattleManager.getBattle().setDefender(_loc6_,_loc5_);
         var _loc7_:* = Math.round(3 * this.pet_info.pet_level);
         var _loc8_:Object = this.pet_info.attacks[_loc3_];
         var _loc9_:* = Math.floor(_loc8_.dmg * _loc7_);
         if("is_static" in _loc8_ && Boolean(_loc8_.is_static))
         {
            _loc9_ = Math.floor(_loc8_.dmg);
         }
         var _loc10_:* = _loc8_.effects;
         var _loc11_:Boolean = "is_self_skill" in _loc8_ ? Boolean(_loc8_.is_self_skill) : false;
         var _loc12_:Boolean = "multi_hit" in _loc8_ ? Boolean(_loc8_.multi_hit) : false;
         if(_loc4_ && !_loc11_)
         {
            if(param2 > 20)
            {
               BattleManager.startRun();
               return [0,[],false,false];
            }
            this.pet_info.curr_skill_cooldowns[_loc3_] = 0;
            return this.getAttack(false,param2 + 1);
         }
         _loc10_ = BattleManager.getBattle().checkForDisperse(_loc10_);
         this.gotoAttackPos(_loc5_,_loc8_.posType);
         this.attack_results = [_loc9_,_loc10_,_loc12_,_loc11_];
         this.attack_result = {
            "damage":_loc9_,
            "effects":_loc10_,
            "multi_hit":_loc12_,
            "self_target":_loc11_
         };
         this.object_mc.gotoAndPlay(_loc8_.animation);
         if(BattleManager.getBattle().showGUI)
         {
            BattleManager.giveMessage(_loc8_.name);
         }
         return _loc8_;
      }
      
      public function standByFrameEnd() : *
      {
         this.object_mc.x = 0;
         this.object_mc.y = 0;
         this.object_mc.gotoAndPlay("standby");
      }
      
      public function attackHit() : *
      {
         BattleManager.getBattle().hitByPet();
      }
      
      public function attackFinish() : *
      {
         this.standByFrameEnd();
         BattleManager.getBattle().petAttacked();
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
         this.object_mc.stop();
      }
      
      public function addFullScreen() : *
      {
         this.object_mc.fullScreenEffect.x = 0;
         this.object_mc.fullScreenEffect.y = 0;
         this.object_mc.fullScreenEffect.scaleX = 2;
         this.object_mc.fullScreenEffect.scaleY = 2;
         BattleManager.getMain().loader.addChild(this.object_mc.fullScreenEffect);
      }
      
      public function removeFullScreen() : *
      {
         BattleManager.getMain().loader.removeChild(this.object_mc.fullScreenEffect);
      }
      
      public function setFrameScript() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc1_:int = 0;
         while(_loc1_ < this.pet_info.attacks.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.pet_info.attacks[_loc1_].anims.hit.length)
            {
               this.object_mc.addFrameScript(this.pet_info.attacks[_loc1_].anims.hit[_loc2_],this.attackHit);
               _loc2_++;
            }
            if(this.pet_info.attacks[_loc1_].anims.hasOwnProperty("fullscreen"))
            {
               this.object_mc.addFrameScript(this.pet_info.attacks[_loc1_].anims.fullscreen.add,this.addFullScreen);
               this.object_mc.addFrameScript(this.pet_info.attacks[_loc1_].anims.fullscreen.remove,this.removeFullScreen);
            }
            _loc3_ = NinjaSage.getLabelFrames(this.object_mc,this.pet_info.attacks[_loc1_].animation).end - 1;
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
         while(_loc1_ < this.pet_info.attacks.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.pet_info.attacks[_loc1_].anims.hit.length)
            {
               this.object_mc.addFrameScript(this.pet_info.attacks[_loc1_].anims.hit[_loc2_],null);
               _loc2_++;
            }
            _loc3_ = NinjaSage.getLabelFrames(this.object_mc,this.pet_info.attacks[_loc1_].animation).end - 1;
            this.object_mc.addFrameScript(_loc3_,null);
            if(this.pet_info.attacks[_loc1_].anims.hasOwnProperty("fullscreen"))
            {
               this.object_mc.addFrameScript(this.pet_info.attacks[_loc1_].anims.fullscreen.add,null);
               this.object_mc.addFrameScript(this.pet_info.attacks[_loc1_].anims.fullscreen.remove,null);
            }
            _loc1_++;
         }
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"standby").end - 1,null);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dodge").end - 1,null);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"hit").end - 1,null);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dead").end - 1,null);
         this.object_mc.stopAllMovieClips();
      }
      
      public function gotoAttackPos(param1:*, param2:* = "") : *
      {
         if(param2 == "startpos")
         {
            return;
         }
         switch(param2)
         {
            case BattleVars.Position_MELEE_1:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -540;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 540;
               }
               break;
            case BattleVars.Position_MELEE_2:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -440;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 440;
               }
               break;
            case BattleVars.Position_MELEE_3:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -410;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 410;
               }
               break;
            case BattleVars.Position_MELEE_4:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -325;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 325;
               }
               break;
            case BattleVars.Position_MELEE_5:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -665;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 665;
               }
               break;
            case BattleVars.Position_RANGE_1:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -240;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 240;
               }
               break;
            case BattleVars.Position_RANGE_2:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = -140;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = 140;
               }
               break;
            case BattleVars.Position_RANGE_3:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = 20;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = -20;
               }
               break;
            case BattleVars.Position_RANGE_4:
               if(this.pet_info.team != "player_pet")
               {
                  this.object_mc.x = 185;
               }
               if(this.pet_info.team == "player_pet")
               {
                  this.object_mc.x = -185;
               }
         }
         if(this.pet_info.team == "player_pet")
         {
            if(this.pet_info.num > 0)
            {
               this.object_mc.x += 140;
            }
            if(param1 > 0)
            {
               this.object_mc.x += 140;
            }
            if(this.pet_info.num == 1 && param1 == 0)
            {
               this.object_mc.y += 80;
            }
            if(this.pet_info.num == 2 && param1 == 0)
            {
               this.object_mc.y -= 80;
            }
            if(this.pet_info.num == 0 && param1 == 1)
            {
               this.object_mc.y -= 80;
            }
            if(this.pet_info.num == 0 && param1 == 2)
            {
               this.object_mc.y += 80;
            }
            if(this.pet_info.num == 1 && param1 == 2)
            {
               this.object_mc.y += 160;
            }
            if(this.pet_info.num == 2 && param1 == 1)
            {
               this.object_mc.y -= 160;
            }
         }
         else
         {
            if(this.pet_info.num > 0)
            {
               this.object_mc.x -= 140;
            }
            if(param1 > 0)
            {
               this.object_mc.x -= 140;
            }
            if(this.pet_info.num == 1 && param1 == 0)
            {
               this.object_mc.y += 80;
            }
            if(this.pet_info.num == 2 && param1 == 0)
            {
               this.object_mc.y -= 80;
            }
            if(this.pet_info.num == 0 && param1 == 1)
            {
               this.object_mc.y -= 80;
            }
            if(this.pet_info.num == 0 && param1 == 2)
            {
               this.object_mc.y += 80;
            }
            if(this.pet_info.num == 1 && param1 == 2)
            {
               this.object_mc.y += 160;
            }
            if(this.pet_info.num == 2 && param1 == 1)
            {
               this.object_mc.y -= 160;
            }
         }
      }
      
      public function handleChaos() : *
      {
         BattleManager.startRun();
      }
      
      public function getAccuracy() : int
      {
         var _loc1_:int = int(this.pet_info.pet_accuracy);
         var _loc2_:Array = this.effects_manager.getActiveBuff("accuracy");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("accuracy");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"accuracy");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"accuracy");
      }
      
      public function getDodgeRate() : int
      {
         var _loc1_:int = int(this.pet_info.pet_dodge);
         var _loc2_:Array = this.effects_manager.getActiveBuff("dodge");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("dodge");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"dodge");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"dodge");
      }
      
      public function getCombustionChance() : int
      {
         var _loc1_:Number = Number(this.pet_info.pet_combustion);
         var _loc2_:Array = this.effects_manager.getActiveBuff("combustion");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("combustion");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_);
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_);
      }
      
      public function getCriticalChance() : int
      {
         var _loc1_:Number = Number(this.pet_info.pet_critical);
         var _loc2_:Array = this.effects_manager.getActiveBuff("critical");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("critical");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"critical");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"critical");
      }
      
      public function getPurify() : int
      {
         var _loc1_:Number = Number(this.pet_info.pet_purify);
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
      
      public function getAgility() : Number
      {
         return Number(this.pet_info.pet_agility);
      }
      
      public function getHead() : MovieClip
      {
         return this.object_head;
      }
      
      public function getLevel() : int
      {
         return this.pet_info.pet_level;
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
         return true;
      }
      
      public function isEnemy() : Boolean
      {
         return false;
      }
      
      public function isNpc() : Boolean
      {
         return false;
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
         return this.pet_team;
      }
      
      public function getPlayerNumber() : int
      {
         return this.pet_number;
      }
      
      public function destroy() : *
      {
         var _loc2_:* = undefined;
         if(this.destroyed)
         {
            return;
         }
         this.destroyed = true;
         Log.info(this,"destroy",this.player_identification);
         var _loc1_:* = BattleManager.getBattle();
         if(_loc1_ && this.pet_movieclip_holder + this.pet_number in _loc1_)
         {
            _loc2_ = _loc1_[this.pet_movieclip_holder + this.pet_number];
            if(this.object_mc != null && Boolean(_loc2_.charMc.contains(this.object_mc)))
            {
               _loc2_.charMc.removeChild(this.object_mc);
            }
            GF.removeAllChild(_loc2_.charMc);
            _loc2_.charMc.character_model = null;
            if("skillMc" in _loc2_)
            {
               GF.removeAllChild(_loc2_.skillMc);
            }
            GF.removeAllChild(_loc2_);
            _loc1_ = null;
            _loc2_ = null;
         }
         this.clearFrameScript();
         this.pet_team = null;
         this.pet_number = null;
         this.player_identification = null;
         this.pet_data = null;
         this.pet_info = null;
         GF.removeAllChild(this.object_head);
         GF.removeAllChild(this.object_mc);
         this.object_head = null;
         this.object_mc = null;
         this.pet_movieclip_holder = null;
         this.health_manager.destroy();
         this.health_manager = null;
         this.effects_manager.destroy();
         this.effects_manager = null;
         GF.clearArray(this.attack_results);
         this.attack_results = null;
         this.attack_result = null;
      }
   }
}

