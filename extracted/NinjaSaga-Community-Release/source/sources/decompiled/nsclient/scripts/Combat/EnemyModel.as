package Combat
{
   import Managers.NinjaSage;
   import Storage.EnemyInfo;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.utils.setTimeout;
   import id.ninjasage.Log;
   
   public class EnemyModel
   {
      
      public var player_team:String;
      
      public var player_number:int;
      
      public var player_identification:String;
      
      public var movieclip_holder:String;
      
      public var enemy_info:*;
      
      public var health_manager:HealthManager;
      
      public var effects_manager:EffectsManager;
      
      public var object_mc:MovieClip;
      
      public var object_head:MovieClip;
      
      public var attack_results:Array = [];
      
      public var attack_result:Object = {
         "damage":0,
         "effects":[],
         "multi_hit":false,
         "self_target":false
      };
      
      public var theft_mode:Boolean = false;
      
      public var unyielding_mode:Boolean = false;
      
      public var debuff_resist:Boolean = false;
      
      public var IS_BLOCK_DAMAGE:Boolean = false;
      
      public var IS_DODGED:Boolean = false;
      
      public var IS_CHAOS:Boolean = false;
      
      public var knowledge_of_time:Object;
      
      private var mode:String;
      
      private var stage_mode:String;
      
      private var stage_element_list:Array = ["wind","fire","thunder","earth","water"];
      
      public function EnemyModel(param1:String, param2:int, param3:String)
      {
         super();
         this.player_team = param1;
         this.player_number = param2;
         this.player_identification = param3;
         this.knowledge_of_time = {
            "is_active":false,
            "stored_damage":0
         };
         this.movieclip_holder = this.player_team == "player" ? "charMc_" : "enemyMc_";
         this.effects_manager = new EffectsManager(this.player_team,this.player_number);
         BattleManager.getBattle()[this.movieclip_holder + this.player_number].charMc.scaleX = this.player_team == "player" ? -1 : 1;
         BattleManager.getMain().loadEnemySWF(this.player_identification,this.onEnemyLoaded);
      }
      
      public function onEnemyLoaded(param1:Event) : *
      {
         var _loc3_:int;
         var _loc4_:int;
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         this.enemy_info = EnemyInfo.getCopy(this.player_identification);
         this.enemy_info.curr_skill_cooldowns = [];
         this.enemy_info.used_skill_order = [];
         this.enemy_info.order_used_count = 0;
         this.enemy_info.next_skill = -1;
         _loc3_ = 0;
         while(_loc3_ < this.enemy_info.attacks.length)
         {
            this.enemy_info.curr_skill_cooldowns.push(0);
            this.enemy_info.used_skill_order.push(false);
            _loc3_++;
         }
         this.object_mc = param1.target.content[this.player_identification];
         this.object_mc.gotoAndStop(1);
         this.object_mc.stopAllMovieClips();
         this.object_head = param1.target.content["enemy_head"];
         this.setFrameScript();
         this.object_mc.scaleX = this.enemy_info.size_x * BattleVars.ENEMY_SCALE;
         this.object_mc.scaleY = this.enemy_info.size_y * BattleVars.ENEMY_SCALE;
         GF.removeAllChild(BattleManager.getBattle()[this.movieclip_holder + this.player_number].charMc);
         BattleManager.getBattle()[this.movieclip_holder + this.player_number].charMc.addChild(this.object_mc);
         BattleManager.getBattle()[this.movieclip_holder + this.player_number].charMc.character_model = this;
         this.health_manager = new HealthManager(this.player_team,this.player_number);
         this.health_manager.fillHealth(this.enemy_info);
         _loc4_ = this.player_number + 1;
         if(this.player_team != "player")
         {
            setTimeout(BattleManager.loadEnemyTeam,100,_loc4_);
         }
         else
         {
            setTimeout(BattleManager.loadPlayerTeam,100,_loc4_);
         }
         try
         {
            param1.target.loader.unloadAndStop(true);
         }
         catch(e:*)
         {
         }
      }
      
      public function findSkillByOrder() : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(!this.enemy_info.attacks[0].hasOwnProperty("order"))
         {
            return -1;
         }
         var _loc1_:int = 0;
         var _loc2_:Array = this.enemy_info.attacks;
         if(this.enemy_info.order_used_count == _loc2_.length)
         {
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               this.enemy_info.used_skill_order[_loc3_] = false;
               _loc3_++;
            }
            this.enemy_info.order_used_count = 0;
         }
         _loc3_ = 0;
         loop1:
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = 0;
            while(true)
            {
               if(_loc4_ >= _loc2_.length)
               {
                  _loc3_++;
                  continue loop1;
               }
               _loc1_ = int(_loc2_[_loc4_].order);
               if(_loc1_ == _loc3_ && this.enemy_info.curr_skill_cooldowns[_loc4_] < 1 && !this.enemy_info.used_skill_order[_loc4_])
               {
                  break;
               }
               _loc4_++;
            }
            this.enemy_info.used_skill_order[_loc4_] = true;
            ++this.enemy_info.order_used_count;
            return _loc4_;
         }
         return -1;
      }
      
      public function viceRapidCooldown(param1:int, param2:String) : *
      {
         var text:String = null;
         var cooldown:int = param1;
         var effectName:String = param2;
         var s:* = undefined;
         var total:int = cooldown;
         text = effectName;
         try
         {
            s = 1;
            while(s < this.enemy_info.curr_skill_cooldowns.length)
            {
               this.enemy_info.curr_skill_cooldowns[s] = int(this.enemy_info.curr_skill_cooldowns[s]) + total;
               s++;
            }
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),text,false);
         }
         catch(e:*)
         {
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),text,false);
         }
      }
      
      public function randomOblivion(param1:int, param2:String = "", param3:int = 0) : *
      {
         var text:String = null;
         var cooldown:int = param1;
         var effectName:String = param2;
         var counter:int = param3;
         var rand_skill_id:* = undefined;
         var amount:int = cooldown;
         text = effectName;
         var retries:int = counter;
         try
         {
            rand_skill_id = NumberUtil.randomInt(0,this.enemy_info.curr_skill_cooldowns.length - 1);
            if(this.enemy_info.curr_skill_cooldowns[rand_skill_id] == 0)
            {
               this.enemy_info.curr_skill_cooldowns[rand_skill_id] = amount;
               Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),text,false);
            }
            else if(retries < this.enemy_info.curr_skill_cooldowns.length)
            {
               retries++;
               this.randomOblivion(amount,text,retries);
            }
            else
            {
               this.enemy_info.curr_skill_cooldowns[rand_skill_id] = amount;
               Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),text,false);
            }
         }
         catch(e:*)
         {
            Effects.showEffectInfo(this.getPlayerTeam(),this.getPlayerNumber(),text,false);
         }
      }
      
      public function setModes(param1:String, param2:String) : Boolean
      {
         this.stage_mode = param1;
         this.mode = param2;
         var _loc3_:int = 0;
         while(_loc3_ < this.enemy_info.curr_skill_cooldowns.length)
         {
            this.enemy_info.curr_skill_cooldowns[_loc3_] = 0;
            _loc3_++;
         }
         if(!this.isDead())
         {
            this.object_mc.gotoAndPlay(25);
            return true;
         }
         return false;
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
      
      public function getAttack(param1:Boolean = true, param2:int = 0) : *
      {
         var _loc15_:int = 0;
         var _loc16_:int = 0;
         var _loc17_:int = 0;
         var _loc3_:* = 0;
         while(_loc3_ < this.enemy_info.curr_skill_cooldowns.length)
         {
            if(this.enemy_info.curr_skill_cooldowns[_loc3_] > 0 && param1)
            {
               --this.enemy_info.curr_skill_cooldowns[_loc3_];
            }
            _loc3_++;
         }
         var _loc4_:int = this.findSkillByOrder();
         var _loc5_:* = NumberUtil.randomInt(0,this.enemy_info.attacks.length - 1);
         if(_loc4_ != -1)
         {
            _loc5_ = _loc4_;
         }
         if(this.enemy_info.combo_skill && this.enemy_info.next_skill >= 0 && this.enemy_info.curr_skill_cooldowns[this.enemy_info.next_skill] < 1)
         {
            _loc5_ = this.enemy_info.next_skill;
            this.enemy_info.next_skill = -1;
         }
         if(this.enemy_info.attacks[_loc5_].hasOwnProperty("next_skill"))
         {
            this.enemy_info.next_skill = this.enemy_info.attacks[_loc5_].next_skill;
         }
         _loc5_ = Boolean(this.enemy_info.hasOwnProperty("priority")) && this.enemy_info.priority != null ? this.getSkillByPrioritySet() : _loc5_;
         if(this.player_identification == "ene_98")
         {
            _loc15_ = int(this.stage_element_list.indexOf(this.mode));
            _loc16_ = _loc15_ >= 0 ? _loc15_ : 0;
            _loc17_ = NumberUtil.randomInt(0,_loc16_ + 1 - 1);
            _loc5_ = _loc17_ * 3;
         }
         if(this.enemy_info.curr_skill_cooldowns[_loc5_] > 0)
         {
            if(++param2 <= 15)
            {
               return this.getAttack(false,param2);
            }
            _loc5_ = 0;
         }
         this.enemy_info.curr_skill_cooldowns[_loc5_] = this.enemy_info.attacks[_loc5_].cooldown;
         if(this.player_team == "player")
         {
            BattleVars.getRandomPlayerTarget();
            BattleManager.getBattle().setDefender("enemy",BattleVars.PLAYER_TARGET);
         }
         else
         {
            BattleVars.getRandomEnemyTarget();
            BattleManager.getBattle().setDefender("player",BattleVars.ENEMY_TARGET);
         }
         var _loc6_:* = BattleManager.getBattle().getDefender();
         var _loc7_:* = Math.round(20 + this.getLevel() / 2 * (1 + 0.06 * this.getLevel()));
         var _loc8_:Object = this.enemy_info.attacks[_loc5_];
         var _loc9_:* = Math.floor(_loc8_.dmg * _loc7_);
         if("is_static" in _loc8_ && Boolean(_loc8_.is_static))
         {
            _loc9_ = Math.floor(_loc8_.dmg);
         }
         var _loc10_:* = "multi_hit" in _loc8_ ? _loc8_.multi_hit : false;
         var _loc11_:Boolean = "is_self_skill" in _loc8_ ? Boolean(_loc8_.is_self_skill) : false;
         var _loc12_:Boolean = this.targetIsSleeping();
         if(_loc12_ && !_loc11_)
         {
            param2++;
            this.enemy_info.curr_skill_cooldowns[_loc5_] = 0;
            if(param2 > 15)
            {
               BattleManager.startRun();
               return [0,[],false,false];
            }
            return this.getAttack(false,param2);
         }
         var _loc13_:* = _loc8_.effects;
         _loc13_ = BattleManager.getBattle().checkForDisperse(_loc13_);
         var _loc14_:int = this.player_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
         this.gotoAttackPos(_loc8_,_loc14_,_loc10_);
         this.attack_results = [_loc9_,_loc13_,_loc10_,_loc11_];
         this.attack_result = {
            "damage":_loc9_,
            "effects":_loc13_,
            "multi_hit":_loc10_,
            "self_target":_loc11_
         };
         this.object_mc.gotoAndPlay(_loc8_.animation);
         return _loc8_;
      }
      
      private function getSkillByPrioritySet(param1:int = 1) : *
      {
         var _loc5_:* = undefined;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc2_:Array = this.enemy_info.priority[param1];
         var _loc3_:Array = _loc2_.concat();
         while(_loc3_.length > 0)
         {
            _loc6_ = NumberUtil.randomInt(0,_loc3_.length - 1);
            _loc7_ = _loc3_[_loc6_] - 1;
            if(this.enemy_info.curr_skill_cooldowns[_loc7_] <= 0)
            {
               return _loc7_;
            }
            _loc3_.splice(_loc6_,1);
         }
         var _loc4_:int = 0;
         for(_loc5_ in this.enemy_info.priority)
         {
            _loc4_++;
         }
         if(param1 >= _loc4_)
         {
            return 0;
         }
         return this.getSkillByPrioritySet(param1 + 1);
      }
      
      public function getLevel() : int
      {
         return this.enemy_info.enemy_level;
      }
      
      public function handleChaos() : *
      {
         BattleManager.startRun();
      }
      
      public function getAccuracy() : int
      {
         var _loc1_:int = int(this.enemy_info.enemy_accuracy);
         var _loc2_:Array = this.effects_manager.getActiveBuff("accuracy");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("accuracy");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"accuracy");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"accuracy");
      }
      
      public function getDodgeRate() : int
      {
         var _loc4_:Number = Number(NaN);
         var _loc1_:int = int(this.enemy_info.enemy_dodge);
         var _loc2_:Array = this.effects_manager.getActiveBuff("dodge");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("dodge");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"dodge");
         _loc1_ = BattleManager.modifyChance(_loc3_,"RM",_loc1_,"dodge");
         if(this.player_identification == "ene_98")
         {
            if(this.mode == "wind" && this.stage_mode == "wind")
            {
               _loc1_ += 40;
            }
         }
         _loc4_ = Number(BattleManager.getBattle().attacker_model.effects_manager.getIgnoreDodgeBySenjutsu());
         if(_loc4_ > 0 && BattleVars.SKILL_USED_ID == "skill_3104")
         {
            _loc1_ -= _loc4_;
         }
         return _loc1_;
      }
      
      public function getCombustionChance() : int
      {
         var _loc1_:Number = Number(this.enemy_info.enemy_combustion);
         var _loc2_:Array = this.effects_manager.getActiveBuff("combustion");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("combustion");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_);
         _loc1_ = BattleManager.modifyChance(_loc3_,"RM",_loc1_);
         if(this.player_identification == "ene_98")
         {
            if(this.mode == "fire" && this.stage_mode == "fire")
            {
               _loc1_ += 50;
            }
         }
         return _loc1_;
      }
      
      public function getCriticalChance() : int
      {
         var _loc1_:Number = Number(this.enemy_info.enemy_critical);
         var _loc2_:Array = this.effects_manager.getActiveBuff("critical");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("critical");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"critical");
         _loc1_ = BattleManager.modifyChance(_loc3_,"RM",_loc1_,"critical");
         if(this.player_identification == "ene_98")
         {
            if(this.mode == "thunder" && this.stage_mode == "thunder")
            {
               _loc1_ += 40;
            }
         }
         return _loc1_;
      }
      
      public function getPurify() : int
      {
         var _loc1_:Number = Number(this.enemy_info.enemy_purify);
         var _loc2_:Array = this.effects_manager.getActiveBuff("purify");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("purify");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"purify");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"purify");
      }
      
      public function getReactiveForce() : int
      {
         var _loc1_:Number = Number(this.enemy_info.enemy_reactive);
         var _loc2_:Array = this.effects_manager.getActiveBuff("reactive");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("reactive");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"reactive_force");
         return BattleManager.modifyChance(_loc3_,"RM",_loc1_,"reactive_force");
      }
      
      public function getHead() : MovieClip
      {
         return this.object_head;
      }
      
      public function getAttackResults() : Array
      {
         return this.attack_results;
      }
      
      public function getAttackResult() : Object
      {
         return this.attack_result;
      }
      
      public function reloadInfo() : *
      {
      }
      
      public function playDodge() : *
      {
         this.object_mc.gotoAndPlay("dodge");
      }
      
      public function playHit() : *
      {
         this.object_mc.gotoAndPlay("hit");
      }
      
      public function playWin() : *
      {
      }
      
      public function playRun() : *
      {
      }
      
      public function playDead() : *
      {
         this.object_mc.gotoAndPlay("dead");
      }
      
      public function getPlayerTeam() : String
      {
         return this.player_team;
      }
      
      public function getPlayerNumber() : int
      {
         return this.player_number;
      }
      
      public function getAgility() : Number
      {
         var _loc1_:int = int(this.enemy_info.enemy_agility);
         var _loc2_:Array = this.effects_manager.getActiveBuff("agility");
         var _loc3_:Array = this.effects_manager.getActiveDebuff("agility");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_);
         _loc1_ = BattleManager.modifyChance(_loc3_,"RM",_loc1_);
         return int(Math.max(_loc1_,Math.round(this.enemy_info.enemy_agility * 25 / 100)));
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
         return true;
      }
      
      public function isNpc() : Boolean
      {
         return false;
      }
      
      public function reduceHealth(param1:int) : *
      {
         this.health_manager.reduceHealth(param1);
      }
      
      public function playAnimation(param1:String) : *
      {
         this.object_mc.gotoAndPlay(param1);
      }
      
      public function standByFrameEnd() : *
      {
         this.object_mc.x = 0;
         this.object_mc.y = 0;
         this.object_mc.gotoAndPlay("standby");
      }
      
      public function attackHit() : *
      {
         BattleManager.getBattle().hitPlayer();
      }
      
      public function attackFinish() : *
      {
         this.standByFrameEnd();
         BattleManager.getBattle().enemyAttacked();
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
         BattleManager.getBattle().enemyDead();
      }
      
      public function addFullScreen() : *
      {
         try
         {
            this.object_mc.fullScreenEffect.x = 0;
            this.object_mc.fullScreenEffect.y = 0;
            this.object_mc.fullScreenEffect.scaleX = 1;
            this.object_mc.fullScreenEffect.scaleY = 1;
            BattleManager.getMain().loader.addChild(this.object_mc.fullScreenEffect);
         }
         catch(e:*)
         {
         }
      }
      
      public function removeFullScreen() : *
      {
         try
         {
            BattleManager.getMain().loader.removeChild(this.object_mc.fullScreenEffect);
         }
         catch(e:*)
         {
         }
      }
      
      public function setFrameScript() : void
      {
         var stopAnimation:Function;
         var updateElementAnim:Function;
         var j:int = 0;
         var finishFrame:int = 0;
         var i:int = 0;
         while(i < this.enemy_info.attacks.length)
         {
            j = 0;
            while(j < this.enemy_info.attacks[i].anims.hit.length)
            {
               this.object_mc.addFrameScript(this.enemy_info.attacks[i].anims.hit[j],this.attackHit);
               j++;
            }
            if(this.enemy_info.attacks[i].anims.hasOwnProperty("fullscreen"))
            {
               this.object_mc.addFrameScript(this.enemy_info.attacks[i].anims.fullscreen.add,this.addFullScreen);
               this.object_mc.addFrameScript(this.enemy_info.attacks[i].anims.fullscreen.remove,this.removeFullScreen);
            }
            finishFrame = NinjaSage.getLabelFrames(this.object_mc,this.enemy_info.attacks[i].animation).end - 1;
            this.object_mc.addFrameScript(finishFrame,this.attackFinish);
            i++;
         }
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"standby").end - 1,this.standByFrameEnd);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dodge").end - 1,this.dodgeFrame);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"hit").end - 1,this.attackedFrame);
         this.object_mc.addFrameScript(NinjaSage.getLabelFrames(this.object_mc,"dead").end - 1,this.deadFrame);
         if(this.player_identification == "ene_98")
         {
            stopAnimation = function():*
            {
               object_mc.elementeffect.stop();
            };
            updateElementAnim = function():*
            {
               object_mc.elementeffect.gotoAndStop(mode);
            };
            this.object_mc.addFrameScript(0,updateElementAnim);
         }
         this.object_mc.gotoAndPlay("standby");
      }
      
      public function clearFrameScript() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc1_:int = 0;
         while(_loc1_ < this.enemy_info.attacks.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.enemy_info.attacks[_loc1_].anims.hit.length)
            {
               this.object_mc.addFrameScript(this.enemy_info.attacks[_loc1_].anims.hit[_loc2_],null);
               _loc2_++;
            }
            if(this.enemy_info.attacks[_loc1_].anims.hasOwnProperty("fullscreen"))
            {
               this.object_mc.addFrameScript(this.enemy_info.attacks[_loc1_].anims.fullscreen.add,null);
               this.object_mc.addFrameScript(this.enemy_info.attacks[_loc1_].anims.fullscreen.remove,null);
            }
            _loc3_ = NinjaSage.getLabelFrames(this.object_mc,this.enemy_info.attacks[_loc1_].animation).end - 1;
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
         Log.debug(this,"destroy",this.enemy_info.enemy_id);
         var _loc1_:* = BattleManager.getBattle();
         var _loc2_:* = this.movieclip_holder + this.player_number;
         if(_loc1_ != null)
         {
            if(_loc1_ && _loc2_ in _loc1_)
            {
               if("character_model" in _loc1_[_loc2_].charMc)
               {
                  _loc1_[_loc2_].charMc.character_model = null;
               }
               if(this.object_mc != null && Boolean(_loc1_[_loc2_].charMc.contains(this.object_mc)))
               {
                  _loc1_[_loc2_].charMc.removeChild(this.object_mc);
               }
            }
            GF.removeAllChild(_loc1_[_loc2_].charMc);
            if("skillMc" in _loc1_[_loc2_])
            {
               GF.removeAllChild(_loc1_[_loc2_].skillMc);
            }
            _loc1_[_loc2_] = null;
         }
         this.clearFrameScript();
         GF.removeAllChild(this.object_head);
         GF.removeAllChild(this.object_mc);
         this.object_head = null;
         this.object_mc = null;
         GF.clearArray(this.attack_results);
         this.enemy_info = null;
         this.health_manager.destroy();
         this.health_manager = null;
         this.stage_element_list = null;
         this.attack_results = null;
         this.attack_result = null;
         this.player_team = null;
         this.player_number = null;
         this.player_identification = null;
         this.movieclip_holder = null;
         this.effects_manager.destroy();
         this.effects_manager = null;
         _loc1_ = null;
         _loc2_ = null;
      }
   }
}

