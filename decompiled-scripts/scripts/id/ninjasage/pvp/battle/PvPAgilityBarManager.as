package id.ninjasage.pvp.battle
{
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   import gs.easing.Linear;
   import id.ninjasage.Log;
   import id.ninjasage.multiplayer.battle.Battle;
   import id.ninjasage.multiplayer.battle.CharacterManager;
   import id.ninjasage.multiplayer.battle.CharacterModel;
   import id.ninjasage.pvp.PvPSocket;
   
   public class PvPAgilityBarManager
   {
      
      private static const INITIAL_DELAY_MS:int = 500;
      
      private static const ACTION_BAR_DIVIDER:int = 20;
      
      private static const ACTION_BAR_WIDTH:int = 600;
      
      private static const HEAD_Y_PLAYER:int = -30;
      
      private static const HEAD_Y_ENEMY:int = 7;
      
      private static const HEAD_SCALE:Number = 0.5;
      
      private static const TEAM_PLAYER:String = "player";
      
      private static const TEAM_ENEMY:String = "enemy";
      
      private var _actionBar:MovieClip;
      
      private var _playersMcHolders:Object;
      
      private var _teamHeadMcAgility:Array;
      
      private var _battle:Battle;
      
      private var _isRunning:Boolean = false;
      
      private var _enableActions:Boolean = false;
      
      private var _turns:int = 0;
      
      private var _destroyed:Boolean = false;
      
      private var _timeoutId:uint = 0;
      
      private var _headOriginalParents:Array;
      
      private var _toRepeatNumber:int = 0;
      
      private var _calcType:String = "Integer";
      
      private var _plusXNextRound:Array;
      
      private var _lastAmbushIndex:int = -1;
      
      private var _ambushTeam:String = "";
      
      private var _ambushNum:int = -1;
      
      private var _sortIndices:Object = {};
      
      public function PvPAgilityBarManager()
      {
         super();
         this._teamHeadMcAgility = [];
         this._playersMcHolders = {};
         this._headOriginalParents = [];
         this._plusXNextRound = [0,0,0,0,0,0];
         this._battle = PvPBattleManager.getBattle();
         if(!this._battle)
         {
            Log.warning("PvPAgilityBarManager","constructor","Battle not initialized");
            return;
         }
         if(!this.initializeActionBar())
         {
            return;
         }
         if(!this.initializePlayerHolders())
         {
            return;
         }
      }
      
      public function setup() : void
      {
         this.setupHeadsAndAgility();
         this._actionBar.visible = true;
         PvPSocket.getInstance().on("Battle.startAttackBar",this.onStartAttackBar);
      }
      
      public function onStartAttackBar(param1:Object) : void
      {
         var _loc5_:String = null;
         var _loc6_:* = 0;
         var _loc7_:Boolean = false;
         var _loc8_:CharacterManager = null;
         var _loc9_:* = undefined;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:int = 0;
         var _loc13_:Object = null;
         var _loc2_:Object = {};
         var _loc3_:int = int(this._teamHeadMcAgility.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc10_ = this._teamHeadMcAgility[_loc4_];
            if(_loc10_)
            {
               _loc2_[int(_loc10_.id)] = _loc10_;
            }
            _loc4_++;
         }
         for(_loc5_ in this._sortIndices)
         {
            delete this._sortIndices[_loc5_];
         }
         _loc6_ = 0;
         _loc7_ = PvPBattleManager.getIsSpectator();
         for(_loc9_ in param1.x)
         {
            _loc11_ = param1.x[_loc9_];
            _loc12_ = int(_loc11_.i);
            this._sortIndices[_loc12_] = _loc6_++;
            _loc8_ = PvPBattleManager.getCharacterManagerByID(_loc11_.i);
            if(_loc8_)
            {
               _loc8_.updateStats({"agility":_loc11_.a});
            }
            if(_loc7_)
            {
               _loc13_ = _loc2_[_loc12_];
               if(_loc13_)
               {
                  _loc13_.x = this._turns == 0 ? _loc11_.p : _loc11_.s;
               }
            }
         }
         if(_loc6_ > 0)
         {
            this._teamHeadMcAgility.sort(this.sortAgilityHeads);
         }
         this.startRun(INITIAL_DELAY_MS,param1);
      }
      
      private function sortAgilityHeads(param1:Object, param2:Object) : int
      {
         var _loc3_:Object = this._sortIndices[int(param1.id)];
         var _loc4_:Object = this._sortIndices[int(param2.id)];
         var _loc5_:int = _loc3_ != null ? int(_loc3_) : 9999;
         var _loc6_:int = _loc4_ != null ? int(_loc4_) : 9999;
         return _loc5_ - _loc6_;
      }
      
      private function initializeActionBar() : Boolean
      {
         this._actionBar = this._battle.atbBar;
         if(!this._actionBar)
         {
            Log.warning("PvPAgilityBarManager","initializeActionBar","Action bar not found");
            return false;
         }
         return true;
      }
      
      private function initializePlayerHolders() : Boolean
      {
         this._playersMcHolders = {
            "enemy_0":this._battle.enemyMc_0,
            "player_0":this._battle.charMc_0,
            "player_pet_0":this._battle.charPetMc_0,
            "enemy_pet_0":this._battle.enemyPetMc_0
         };
         return true;
      }
      
      public function setupHeadsAndAgility() : void
      {
         var _loc2_:String = null;
         var _loc3_:MovieClip = null;
         var _loc4_:CharacterManager = null;
         var _loc5_:MovieClip = null;
         var _loc6_:* = undefined;
         var _loc7_:Boolean = false;
         var _loc8_:int = 0;
         var _loc1_:int = 0;
         for(_loc2_ in this._playersMcHolders)
         {
            _loc3_ = this._playersMcHolders[_loc2_] as MovieClip;
            if(_loc3_)
            {
               _loc4_ = this.getCharacterManager(_loc3_);
               if(_loc4_)
               {
                  _loc5_ = _loc4_.getCharacterModel().getHead();
                  if(_loc5_)
                  {
                     _loc6_ = _loc5_.parent;
                     this._headOriginalParents.push(_loc6_);
                     _loc7_ = _loc2_.indexOf(TEAM_PLAYER) >= 0;
                     this.configureHead(_loc5_,_loc4_.getCharacterModel(),_loc7_);
                     _loc8_ = int(_loc4_.getAgility());
                     if(_loc8_ > _loc1_)
                     {
                        _loc1_ = _loc8_;
                     }
                     this._teamHeadMcAgility.push({
                        "team":_loc4_.getPlayerTeam(),
                        "num":_loc4_.getPlayerNumber(),
                        "id":_loc4_.getID(),
                        "agility":_loc8_,
                        "headMc":_loc5_,
                        "x":_loc5_.x
                     });
                  }
               }
            }
         }
         this.addHeadsToActionBar();
      }
      
      private function getCharacterManager(param1:MovieClip) : CharacterManager
      {
         var _loc2_:* = int(param1.name.split("_")[1]);
         if(param1.name.indexOf("charMc_") >= 0)
         {
            return PvPBattleManager.CHARACTER_MANAGERS["player"][_loc2_];
         }
         if(param1.name.indexOf("enemyMc_") >= 0)
         {
            return PvPBattleManager.CHARACTER_MANAGERS["enemy"][_loc2_];
         }
         return null;
      }
      
      private function configureHead(param1:MovieClip, param2:CharacterModel, param3:Boolean) : void
      {
         param1.x = 0;
         param1.y = param3 ? HEAD_Y_PLAYER : HEAD_Y_ENEMY;
         param1.scaleX = param2.isCharacter() ? HEAD_SCALE : -HEAD_SCALE;
         param1.scaleY = HEAD_SCALE;
      }
      
      private function addHeadsToActionBar() : void
      {
         var _loc3_:MovieClip = null;
         if(!this._actionBar || !this._actionBar.hasOwnProperty("holder"))
         {
            return;
         }
         var _loc1_:Sprite = this._actionBar.holder as Sprite;
         var _loc2_:int = 0;
         while(_loc2_ < this._teamHeadMcAgility.length)
         {
            _loc3_ = this._teamHeadMcAgility[_loc2_].headMc as MovieClip;
            if(Boolean(_loc3_) && _loc3_.parent != _loc1_)
            {
               if(_loc3_.parent)
               {
                  _loc3_.parent.removeChild(_loc3_);
               }
               _loc1_.addChild(_loc3_);
            }
            _loc2_++;
         }
      }
      
      public function startRun(param1:int = 0, param2:* = null) : void
      {
         var animation:* = undefined;
         var delayMs:int = param1;
         var data:* = param2;
         if(this._timeoutId > 0)
         {
            clearTimeout(this._timeoutId);
            this._timeoutId = 0;
         }
         if(delayMs > 0)
         {
            this._timeoutId = setTimeout(this.startRun,delayMs,0);
            return;
         }
         if(!PvPBattleManager.BATTLE_VARS.matchRunning || this._destroyed)
         {
            Log.debug("PvPAgilityBarManager","startRun","Match not running or destroyed, aborting");
            return;
         }
         if(this._turns == 0 && !PvPBattleManager.getIsSpectator())
         {
            animation = new Animation(this._battle,true);
            animation.addFrameScript(animation.totalFrames - 1,function():void
            {
               animation.destroy();
               PvPBattleManager.getMain().loader.removeChild(animation);
               animation.addFrameScript(animation.totalFrames - 1,null);
               run(data);
            });
            PvPBattleManager.getMain().loader.addChild(animation);
            animation.gotoAndPlay(1);
         }
         else
         {
            this.run(data);
         }
      }
      
      public function run(param1:* = null) : *
      {
         ++this._turns;
         this.updateAgilityToActionBar();
         this.checkAmbush();
      }
      
      public function updateAgilityToActionBar() : void
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc1_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < this._teamHeadMcAgility.length)
         {
            _loc5_ = this._teamHeadMcAgility[_loc4_].team as String;
            _loc6_ = this._teamHeadMcAgility[_loc4_].num as int;
            _loc2_ = PvPBattleManager.CHARACTER_MANAGERS[_loc5_][_loc6_];
            if(_loc2_)
            {
               _loc3_ = int(_loc2_.getAgility());
               this._teamHeadMcAgility[_loc4_].agility = _loc3_;
               if(_loc3_ > _loc1_)
               {
                  _loc1_ = _loc3_;
               }
            }
            _loc4_++;
         }
         this._toRepeatNumber = Math.floor(_loc1_ / ACTION_BAR_DIVIDER);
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
         var _loc15_:String = null;
         var _loc16_:int = 0;
         var _loc17_:MovieClip = null;
         var _loc18_:* = undefined;
         var _loc19_:Number = NaN;
         var _loc20_:* = undefined;
         var _loc21_:Number = NaN;
         var _loc8_:Number = -1;
         var _loc9_:Boolean = false;
         var _loc10_:Number = ACTION_BAR_WIDTH;
         var _loc11_:Array = [];
         var _loc12_:uint = 0;
         var _loc13_:Number = 0;
         var _loc14_:uint = 0;
         while(_loc14_ < this._teamHeadMcAgility.length)
         {
            _loc13_ = this._teamHeadMcAgility[_loc14_].x as Number;
            _loc3_ = int(this._teamHeadMcAgility[_loc14_].agility);
            _loc15_ = this._teamHeadMcAgility[_loc14_].team as String;
            _loc16_ = this._teamHeadMcAgility[_loc14_].num as int;
            _loc4_ = PvPBattleManager.CHARACTER_MANAGERS[_loc15_][_loc16_];
            _loc17_ = this._teamHeadMcAgility[_loc14_].headMc as MovieClip;
            if(this._lastAmbushIndex == _loc14_)
            {
               this._lastAmbushIndex = -1;
               _loc17_.x = this._plusXNextRound[_loc14_];
               _loc13_ = Number(this._plusXNextRound[_loc14_]);
               this._plusXNextRound[_loc14_] = 0;
            }
            _loc5_ = _loc13_;
            _loc7_ = _loc3_;
            if(this._toRepeatNumber > 2)
            {
               if(this._calcType == "Integer")
               {
                  _loc7_ = Math.floor(_loc3_ / this._toRepeatNumber);
               }
               else
               {
                  _loc7_ = Number(Number(_loc3_ / this._toRepeatNumber).toFixed(1));
               }
            }
            _loc6_ = _loc5_ + _loc7_;
            if(this._plusXNextRound[_loc14_] > 0)
            {
               _loc6_ += this._plusXNextRound[_loc14_];
               this._plusXNextRound[_loc14_] = 0;
            }
            _loc11_.push({
               "team":_loc15_,
               "num":_loc16_,
               "x":_loc6_
            });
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
            _loc18_ = _loc11_[_loc14_];
            _loc19_ = Number(_loc18_.x);
            _loc20_ = this._teamHeadMcAgility[_loc14_];
            if(_loc19_ >= _loc10_)
            {
               if(!_loc9_ && _loc12_ == _loc14_)
               {
                  _loc9_ = true;
                  this._lastAmbushIndex = _loc14_;
               }
               this._plusXNextRound[_loc14_] = _loc19_ - _loc10_;
               _loc20_.x = _loc10_;
            }
            else
            {
               _loc20_.x = _loc19_;
            }
            _loc14_++;
         }
         if(_loc9_)
         {
            this.stop();
            this._ambushTeam = _loc11_[_loc12_].team as String;
            this._ambushNum = int(_loc11_[_loc12_].num);
            _loc14_ = 0;
            while(_loc14_ < _loc11_.length)
            {
               _loc20_ = this._teamHeadMcAgility[_loc14_];
               _loc2_ = _loc20_.headMc as MovieClip;
               _loc21_ = _loc20_.x as Number;
               if(_loc2_)
               {
                  TweenLite.to(_loc2_,0.8,{
                     "x":_loc21_,
                     "ease":Linear.easeNone,
                     "onComplete":this.onAmbush,
                     "onCompleteParams":[_loc2_,_loc14_,_loc12_]
                  });
               }
               _loc14_++;
            }
            return;
         }
         this.checkAmbush();
      }
      
      public function onAmbush(param1:MovieClip, param2:int, param3:int) : void
      {
         var _loc4_:CharacterManager = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:* = undefined;
         TweenLite.killTweensOf(param1);
         if(param3 == param2)
         {
            Log.debug("PvPAgilityBarManager","onAmbush","Ambush triggered by " + this._ambushTeam + "_" + this._ambushNum);
            _loc4_ = PvPBattleManager.CHARACTER_MANAGERS[this._ambushTeam][this._ambushNum];
            _loc5_ = [];
            _loc6_ = 0;
            while(_loc6_ < this._teamHeadMcAgility.length)
            {
               _loc7_ = this._teamHeadMcAgility[_loc6_];
               _loc5_.push({
                  "team":_loc7_.team,
                  "num":_loc7_.num,
                  "id":_loc7_.id,
                  "x":_loc7_.x
               });
               _loc6_++;
            }
            PvPSocket.getInstance().emit("Battle.ambush",{
               "battle_id":PvPBattleManager.getBattleID(),
               "team":this._ambushTeam,
               "num":this._ambushNum,
               "char_id":_loc4_.getID(),
               "x":_loc5_
            });
         }
      }
      
      public function stop() : void
      {
         this._isRunning = false;
         this._enableActions = false;
         if(this._timeoutId > 0)
         {
            clearTimeout(this._timeoutId);
            this._timeoutId = 0;
         }
      }
      
      public function get isRunning() : Boolean
      {
         return this._isRunning;
      }
      
      public function get enableActions() : Boolean
      {
         return this._enableActions;
      }
      
      public function set enableActions(param1:Boolean) : void
      {
         this._enableActions = param1;
      }
      
      public function get turns() : int
      {
         return this._turns;
      }
      
      public function destroy() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         var _loc4_:MovieClip = null;
         if(this._destroyed)
         {
            return;
         }
         this._destroyed = true;
         this.stop();
         PvPSocket.getInstance().off("Battle.startAttackBar",this.onStartAttackBar);
         this._sortIndices = {};
         if(Boolean(this._actionBar) && this._actionBar.hasOwnProperty("holder"))
         {
            _loc1_ = this._actionBar.holder;
            if(_loc1_)
            {
               _loc2_ = 0;
               while(_loc2_ < this._teamHeadMcAgility.length)
               {
                  _loc3_ = this._teamHeadMcAgility[_loc2_];
                  if(Boolean(_loc3_) && _loc3_.length > 1)
                  {
                     _loc4_ = _loc3_[1] as MovieClip;
                     if(_loc4_)
                     {
                        TweenLite.killTweensOf(_loc4_);
                        if(_loc4_.parent == _loc1_)
                        {
                           _loc1_.removeChild(_loc4_);
                        }
                        _loc4_ = null;
                     }
                  }
                  _loc2_++;
               }
               GF.removeAllChild(_loc1_);
            }
         }
         if(this._teamHeadMcAgility)
         {
            _loc2_ = 0;
            while(_loc2_ < this._teamHeadMcAgility.length)
            {
               this._teamHeadMcAgility[_loc2_] = null;
               _loc2_++;
            }
            this._teamHeadMcAgility = [];
         }
         if(this._headOriginalParents)
         {
            this._headOriginalParents = [];
         }
         this._playersMcHolders = null;
         this._actionBar = null;
         this._battle = null;
      }
   }
}

