package Combat
{
   import Storage.Character;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   import gs.easing.Linear;
   import id.ninjasage.Log;
   
   public class AgilityBarManager
   {
      
      public var action_bar:*;
      
      public var players_mc_holders:Object;
      
      public var team_headMc_agility:Array = [];
      
      public var plus_x_next_round:Array = [0,0,0,0,0,0];
      
      public var calc_type:String = "Number";
      
      public var ambush_team:String = "";
      
      public var ambush_num:int = -1;
      
      public var action_bar_width:int = 600;
      
      public var action_bar_divider:int = 20;
      
      public var to_repeat_number:int = 0;
      
      public var last_ambush_index:int = -1;
      
      public var turns:int = 0;
      
      public var player_turns:int = 7;
      
      public var is_running:Boolean = false;
      
      public var enable_actions:Boolean = false;
      
      private var destroyed:* = false;
      
      public function AgilityBarManager()
      {
         super();
         var _loc1_:* = BattleManager.getBattle();
         this.action_bar = _loc1_["atbBar"];
         this.players_mc_holders = {
            "enemy_0":_loc1_["enemyMc_0"],
            "player_0":_loc1_["charMc_0"],
            "player_1":_loc1_["charMc_1"],
            "enemy_1":_loc1_["enemyMc_1"],
            "player_2":_loc1_["charMc_2"],
            "enemy_2":_loc1_["enemyMc_2"],
            "player_pet_0":_loc1_["charPetMc_0"],
            "enemy_pet_0":_loc1_["enemyPetMc_0"],
            "player_pet_1":_loc1_["charPetMc_1"],
            "enemy_pet_1":_loc1_["enemyPetMc_1"],
            "player_pet_2":_loc1_["charPetMc_2"],
            "enemy_pet_2":_loc1_["enemyPetMc_2"]
         };
         this.setupHeadsAndAgility();
         this.action_bar.visible = true;
         this.startRun(500);
      }
      
      public function setupHeadsAndAgility() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:* = undefined;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = -30;
         for(_loc3_ in this.players_mc_holders)
         {
            if("character_model" in this.players_mc_holders[_loc3_].charMc)
            {
               _loc1_ = this.players_mc_holders[_loc3_].charMc.character_model;
               _loc2_ = _loc1_.getHead();
               _loc7_ = -30;
               if(_loc3_.indexOf("player") == -1)
               {
                  _loc7_ = 7;
               }
               if(!_loc1_.isCharacter())
               {
               }
               if(!_loc1_.isCharacter() && _loc3_.indexOf("player") == -1)
               {
               }
               _loc2_.x = 0;
               _loc2_.y = _loc7_;
               _loc2_.scaleX = _loc1_.isCharacter() ? 0.5 : -0.5;
               _loc2_.scaleY = _loc1_.isCharacter() ? 0.5 : 0.5;
               _loc5_ = int(_loc1_.getAgility());
               if(_loc5_ > _loc6_)
               {
                  _loc6_ = _loc5_;
               }
               this.team_headMc_agility.push([_loc3_,_loc2_,_loc5_,_loc1_,_loc2_.x]);
            }
         }
         this.to_repeat_number = Math.floor(_loc6_ / this.action_bar_divider);
         _loc4_ = 0;
         while(_loc4_ < this.team_headMc_agility.length)
         {
            _loc2_ = this.team_headMc_agility[_loc4_][1];
            this.action_bar.holder.addChild(_loc2_);
            _loc4_++;
         }
      }
      
      public function startRun(param1:int = 0) : *
      {
         var _loc2_:* = undefined;
         if(param1 > 0)
         {
            setTimeout(this.startRun,param1,0);
            return;
         }
         if(this.enable_actions)
         {
            this.enable_actions = false;
            BattleManager.getBattle().character_team_players[0].actions_manager.greyOutActions(false);
         }
         if(this.turns == 0)
         {
            if(!this.checkAllActionsManagerLoaded())
            {
               setTimeout(this.startRun,200);
               return;
            }
            _loc2_ = new Animation(BattleManager.getBattle(),false);
            _loc2_.gotoAndPlay(1);
            BattleManager.getMain().loader.addChild(_loc2_);
            BattleManager.getMain().loading(false);
         }
         BattleManager.getBattle()["btn_UI_Gear"].visible = false;
         BattleManager.getBattle()["char_hpcp"]["btn_activate_senjutsu"].visible = false;
         if(!BattleVars.MATCH_RUNNING)
         {
            return;
         }
         BattleManager.getBattle().hideDragonHuntHint();
         BattleManager.getBattle().checkPlayDeadAnimation();
         var _loc3_:Boolean = this.checkActivateUnyielding();
         var _loc4_:Boolean = !_loc3_ ? this.checkReviveEOM() : false;
         var _loc5_:String = !_loc3_ && !_loc4_ ? this.checkForBattleStatus() : "";
         if(!_loc3_ && !_loc4_)
         {
            if(_loc5_ == "")
            {
               ++this.turns;
               this.is_running = true;
               this.updateAgilityToActionBar();
               this.checkAmbush();
            }
            else if(_loc5_ == "LOST")
            {
               BattleManager.getBattle().endBattle(false);
            }
            else if(_loc5_ == "WON")
            {
               this.playWinAnimationToSelfAndTeammates();
               BattleManager.getBattle().endBattle(true);
            }
         }
      }
      
      public function checkForEndGame() : *
      {
         var _loc1_:String = this.checkForBattleStatus();
         if(_loc1_ == "LOST")
         {
            this.startRun();
         }
         else if(_loc1_ == "WON")
         {
            this.startRun();
         }
      }
      
      public function checkAllActionsManagerLoaded() : Boolean
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < BattleManager.getBattle().character_team_players.length)
         {
            _loc1_ = BattleManager.getBattle().character_team_players[_loc2_];
            if(Boolean(_loc1_.isCharacter()) && !_loc1_.character_manager.isActionsManagerLoaded())
            {
               return false;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < BattleManager.getBattle().enemy_team_players.length)
         {
            _loc1_ = BattleManager.getBattle().enemy_team_players[_loc2_];
            if(Boolean(_loc1_.isCharacter()) && !_loc1_.character_manager.isActionsManagerLoaded())
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function playWinAnimationToSelfAndTeammates() : *
      {
         var _loc1_:int = 0;
         while(_loc1_ < BattleManager.getBattle().character_team_players.length)
         {
            if(!BattleManager.getBattle().character_team_players[_loc1_].health_manager.isDead())
            {
               BattleManager.getBattle().character_team_players[_loc1_].playWin();
            }
            _loc1_++;
         }
      }
      
      public function checkForBattleStatus() : String
      {
         var _loc6_:int = 0;
         var _loc1_:Battle = BattleManager.getBattle();
         var _loc2_:Boolean = Boolean(Character.is_jounin_stage_4) || Boolean(Character.is_jounin_stage_5_1) || Boolean(Character.is_jounin_stage_5_2);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.character_team_players.length)
         {
            if(Boolean(_loc1_.character_team_players[_loc3_].health_manager.isDead()) && (_loc2_ || _loc3_ == 0))
            {
               return "LOST";
            }
            _loc3_++;
         }
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < _loc1_.enemy_team_players.length)
         {
            if(_loc1_.enemy_team_players[_loc3_].health_manager.isDead())
            {
               if(BattleVars.PLAYER_TARGET == _loc3_)
               {
                  _loc1_.resetTargetArrows();
                  BattleVars.PLAYER_TARGET = -1;
               }
               _loc4_++;
            }
            else
            {
               _loc5_.push(_loc3_);
               if(BattleVars.PLAYER_TARGET == -1)
               {
                  BattleVars.MASTER_PLAYER_TARGET = _loc3_;
                  BattleVars.PLAYER_TARGET = _loc3_;
                  _loc1_.showTargetArrow();
               }
            }
            _loc3_++;
         }
         if(_loc4_ == _loc1_.enemy_team_players.length)
         {
            return "WON";
         }
         if(_loc2_ && Boolean(_loc1_.enemy_team_players[0].health_manager.isDead()))
         {
            return "WON";
         }
         if(_loc5_.length > 0 && BattleVars.PLAYER_TARGET == -1)
         {
            _loc6_ = NumberUtil.randomInt(0,_loc5_.length - 1);
            BattleVars.PLAYER_TARGET = _loc5_[_loc6_];
            BattleVars.MASTER_PLAYER_TARGET = BattleVars.PLAYER_TARGET;
            _loc1_.showTargetArrow();
         }
         else if(_loc5_.length == 0)
         {
            BattleVars.PLAYER_TARGET = 0;
         }
         return "";
      }
      
      public function checkReviveEOM() : Boolean
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         while(_loc2_ < BattleManager.getBattle().character_team_players.length)
         {
            if(BattleManager.getBattle().character_team_players[_loc2_].health_manager.checkReviveEOM())
            {
               _loc1_ = true;
               break;
            }
            _loc2_++;
         }
         if(!_loc1_)
         {
            _loc2_ = 0;
            while(_loc2_ < BattleManager.getBattle().enemy_team_players.length)
            {
               if(BattleManager.getBattle().enemy_team_players[_loc2_].health_manager.checkReviveEOM())
               {
                  _loc1_ = true;
                  break;
               }
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function checkActivateUnyielding() : Boolean
      {
         var _loc3_:* = undefined;
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         while(_loc2_ < BattleManager.getBattle().character_team_players.length)
         {
            _loc3_ = BattleManager.getBattle().character_team_players[_loc2_];
            if(!_loc3_.isCharacter)
            {
               return false;
            }
            if(_loc3_.health_manager.checkActivateUnyielding())
            {
               _loc1_ = true;
               break;
            }
            _loc2_++;
         }
         if(!_loc1_)
         {
            _loc2_ = 0;
            while(_loc2_ < BattleManager.getBattle().enemy_team_players.length)
            {
               _loc3_ = BattleManager.getBattle().enemy_team_players[_loc2_];
               if(!_loc3_.isCharacter)
               {
                  return false;
               }
               if(_loc3_.health_manager.checkActivateUnyielding())
               {
                  _loc1_ = true;
                  break;
               }
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function checkMemekKudaActivation() : Boolean
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         while(_loc2_ < BattleManager.getBattle().character_team_players.length)
         {
            if(BattleManager.getBattle().character_team_players[_loc2_].health_manager.checkActivateICM())
            {
               _loc1_ = true;
               break;
            }
            _loc2_++;
         }
         if(!_loc1_)
         {
            _loc2_ = 0;
            while(_loc2_ < BattleManager.getBattle().enemy_team_players.length)
            {
               if(BattleManager.getBattle().enemy_team_players[_loc2_].health_manager.checkActivateICM())
               {
                  _loc1_ = true;
                  break;
               }
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function checkICMActivation() : Boolean
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         while(_loc2_ < BattleManager.getBattle().character_team_players.length)
         {
            if(BattleManager.getBattle().character_team_players[_loc2_].health_manager.checkActivateICM())
            {
               _loc1_ = true;
               break;
            }
            _loc2_++;
         }
         if(!_loc1_)
         {
            _loc2_ = 0;
            while(_loc2_ < BattleManager.getBattle().enemy_team_players.length)
            {
               if(BattleManager.getBattle().enemy_team_players[_loc2_].health_manager.checkActivateICM())
               {
                  _loc1_ = true;
                  break;
               }
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function stopRun() : *
      {
         this.is_running = false;
      }
      
      public function checkAmbush() : void
      {
         var _loc1_:Array = null;
         var _loc2_:MovieClip = null;
         var _loc3_:Number = NaN;
         var _loc4_:* = undefined;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc15_:Array = null;
         var _loc16_:Number = NaN;
         var _loc17_:Array = null;
         var _loc18_:Number = NaN;
         var _loc8_:Number = -1;
         var _loc9_:Boolean = false;
         var _loc10_:Number = this.action_bar_width;
         var _loc11_:Array = [];
         var _loc12_:uint = 0;
         var _loc13_:Number = 0;
         var _loc14_:uint = 0;
         while(_loc14_ < this.team_headMc_agility.length)
         {
            _loc1_ = this.team_headMc_agility[_loc14_][0].split("_");
            if(_loc1_.length == 3)
            {
               _loc1_ = [_loc1_[0] + "_pet",_loc1_[2]];
            }
            _loc13_ = Number(this.team_headMc_agility[_loc14_][4]);
            _loc3_ = int(this.team_headMc_agility[_loc14_][2]);
            _loc4_ = this.team_headMc_agility[_loc14_][3];
            if(this.last_ambush_index == _loc14_)
            {
               this.last_ambush_index = -1;
               this.team_headMc_agility[_loc14_][1].x = this.plus_x_next_round[_loc14_];
               _loc13_ = Number(this.plus_x_next_round[_loc14_]);
               this.plus_x_next_round[_loc14_] = 0;
            }
            _loc5_ = _loc13_;
            _loc7_ = _loc3_;
            if(this.to_repeat_number > 2)
            {
               _loc7_ = Number(Number(_loc3_ / this.to_repeat_number).toFixed(1));
               if(this.calc_type == "Integer")
               {
                  _loc7_ = Math.floor(_loc3_ / this.to_repeat_number);
               }
            }
            _loc6_ = _loc5_ + _loc7_;
            if(this.plus_x_next_round[_loc14_] > 0)
            {
               _loc6_ += this.plus_x_next_round[_loc14_];
               this.plus_x_next_round[_loc14_] = 0;
            }
            if(_loc4_.isDead())
            {
               this.team_headMc_agility[_loc14_][1].x = 0;
               _loc6_ = 0;
            }
            _loc11_.push([_loc1_[0],_loc1_[1],_loc6_]);
            if(_loc6_ > _loc8_)
            {
               _loc8_ = _loc6_;
               _loc12_ = _loc14_;
            }
            _loc14_++;
         }
         _loc14_ = 0;
         while(_loc14_ < _loc11_.length)
         {
            _loc15_ = _loc11_[_loc14_];
            _loc16_ = Number(_loc15_[2]);
            _loc17_ = this.team_headMc_agility[_loc14_];
            if(_loc16_ >= _loc10_)
            {
               if(!_loc9_ && _loc12_ == _loc14_)
               {
                  _loc9_ = true;
                  this.last_ambush_index = _loc14_;
               }
               this.plus_x_next_round[_loc14_] = _loc16_ - _loc10_;
               _loc17_[4] = _loc10_;
            }
            else
            {
               _loc17_[4] = _loc16_;
            }
            _loc14_++;
         }
         if(_loc9_)
         {
            this.stopRun();
            this.ambush_team = _loc11_[_loc12_][0];
            this.ambush_num = _loc11_[_loc12_][1];
            _loc14_ = 0;
            while(_loc14_ < _loc11_.length)
            {
               _loc15_ = _loc11_[_loc14_];
               _loc17_ = this.team_headMc_agility[_loc14_];
               _loc2_ = _loc17_[1];
               _loc18_ = Number(_loc17_[4]);
               TweenLite.to(_loc2_,0.8,{
                  "x":_loc18_,
                  "ease":Linear.easeNone,
                  "onComplete":this.onAmbush,
                  "onCompleteParams":[_loc2_,_loc14_,_loc12_]
               });
               _loc14_++;
            }
            return;
         }
         this.checkAmbush();
      }
      
      public function onAmbush(param1:*, param2:*, param3:*) : *
      {
         TweenLite.killTweensOf(param1);
         if(param3 == param2)
         {
            BattleManager.getBattle().setupViewForAmbush(this.ambush_team,this.ambush_num);
            if(this.ambush_team == "player" && this.ambush_num == 0)
            {
               --this.player_turns;
            }
         }
      }
      
      public function updateAgilityToActionBar() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         this.calc_type = "Number";
         var _loc6_:* = 0;
         while(_loc6_ < this.team_headMc_agility.length)
         {
            _loc1_ = this.team_headMc_agility[_loc6_][3];
            _loc3_ = int(_loc1_.getAgility());
            if(_loc3_ > _loc4_)
            {
               _loc4_ = _loc3_;
            }
            this.team_headMc_agility[_loc6_][2] = _loc3_;
            _loc5_.push(_loc3_);
            _loc6_++;
         }
         this.to_repeat_number = Math.floor(_loc4_ / this.action_bar_divider);
      }
      
      public function destroy() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         if(this.destroyed)
         {
            return;
         }
         this.destroyed = true;
         Log.debug(this,"destroy");
         this.stopRun();
         GF.removeAllChild(this.action_bar.holder);
         this.action_bar = null;
         for each(_loc1_ in this.players_mc_holders)
         {
            GF.removeAllChild(this.players_mc_holders[_loc1_]);
            this.players_mc_holders[_loc1_] = null;
         }
         this.players_mc_holders = null;
         _loc2_ = 0;
         while(_loc2_ < this.team_headMc_agility.length)
         {
            TweenLite.killTweensOf(this.team_headMc_agility[_loc2_][1]);
            GF.removeAllChild(this.team_headMc_agility[_loc2_][1]);
            _loc2_++;
         }
         GF.clearArray(this.team_headMc_agility);
         this.plus_x_next_round = null;
         this.team_headMc_agility = null;
      }
   }
}

