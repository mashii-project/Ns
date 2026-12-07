package id.ninjasage.multiplayer
{
   import flash.display.MovieClip;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.getDefinitionByName;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   import gs.easing.Linear;
   import id.ninjasage.multiplayer.battle.Battle;
   import id.ninjasage.multiplayer.battle.CharacterManager;
   
   public class EffectOverlay
   {
      
      private var _battle:Battle;
      
      private var timeouts:Array = [];
      
      private var buffOverlayList:Array = [];
      
      public function EffectOverlay(param1:Battle)
      {
         super();
         this._battle = param1;
      }
      
      public function init() : *
      {
         this.timeouts.push(setTimeout(this.buffOverlay,200,this.timeouts.length));
      }
      
      public function buffOverlay(param1:int = 0) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:Number = NaN;
         if(this.buffOverlayList.length > 0)
         {
            _loc2_ = this.buffOverlayList[0].mc;
            _loc3_ = int(this.buffOverlayList.length);
            _loc2_.y -= _loc3_ * 25;
            this._battle.addChild(_loc2_);
            _loc4_ = _loc2_.y - 200;
            TweenLite.to(_loc2_,1.5,{
               "y":_loc4_,
               "ease":Linear.easeNone,
               "onComplete":this.removeBuffFromScreen,
               "onCompleteParams":[_loc2_]
            });
            this.buffOverlayList.shift();
         }
         if(this.timeouts.length > 0)
         {
            this.timeouts.shift();
         }
         this.init();
      }
      
      public function removeBuffFromScreen(param1:*) : void
      {
         var _loc2_:* = this._battle;
         if(Boolean(_loc2_) && param1.parent == _loc2_)
         {
            TweenLite.killTweensOf(param1);
            _loc2_.removeChild(param1);
         }
      }
      
      public function showEffectFromText(param1:*, param2:String) : void
      {
         var _loc3_:String = this.getMcModel(param2);
         if(_loc3_ == "healing" || _loc3_ == "charging")
         {
            param2 = this.getNumberFromText(param2);
         }
         var _loc4_:MovieClip = new (getDefinitionByName(_loc3_) as Class)();
         _loc4_.x = param1.x + 130;
         _loc4_.y = param1.y - 100;
         _loc4_.stop();
         _loc4_.txt.text = param2;
         this.changeBuffTextColor(_loc4_,16777215);
         this.buffOverlayList.push({
            "mc":_loc4_,
            "text":param2
         });
      }
      
      public function showEffectInfo(param1:CharacterManager, param2:String) : void
      {
         var _loc3_:* = this._battle.getObjectHolder(param1.getPlayerTeam(),param1.getPlayerNumber());
         this.showEffectFromText(_loc3_,param2);
      }
      
      public function showOverlays(param1:*, param2:Array) : *
      {
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            _loc4_ = param1.getCharacterManagerByID(param2[_loc3_].id);
            if(_loc4_)
            {
               _loc5_ = this._battle.getObjectHolder(_loc4_.getPlayerTeam(),_loc4_.getPlayerNumber());
               this.showOverlay(_loc5_,param2[_loc3_]);
            }
            _loc3_++;
         }
      }
      
      public function showOverlayEffects(param1:CharacterManager, param2:Array) : *
      {
         var _loc3_:* = this._battle.getObjectHolder(param1.getPlayerTeam(),param1.getPlayerNumber());
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            this.showOverlay(_loc3_,param2[_loc4_]);
            _loc4_++;
         }
      }
      
      private function showOverlay(param1:MovieClip, param2:Object) : *
      {
         param2.icon = param2.icon == "h" ? "healing" : "damagedeal";
         var _loc3_:MovieClip = new (getDefinitionByName(param2.icon) as Class)();
         _loc3_.x = param1.x + 130;
         _loc3_.y = param1.y - 100;
         _loc3_.stop();
         var _loc4_:String = "";
         if(param2.icon == "healing" && Boolean(param2.amount))
         {
            _loc4_ = String(param2.amount);
         }
         else if(param2.hasOwnProperty("txt"))
         {
            _loc4_ = param2.txt;
         }
         _loc3_.txt.text = _loc4_;
         this.changeBuffTextColor(_loc3_,param2.color);
         this.buffOverlayList.push({
            "mc":_loc3_,
            "text":_loc4_
         });
      }
      
      public function getMcModel(param1:String) : String
      {
         var _loc2_:Array = ["BloodfeedMC","BloodlustMC","HealMC","DamageAbsorption","DamageToHp","LiquidationArmor"];
         var _loc3_:Array = [param1];
         if(param1.indexOf(" ") >= 0)
         {
            _loc3_ = param1.split(" ");
         }
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(_loc2_.indexOf(_loc3_[_loc4_]) >= 0)
            {
               return "healing";
            }
            _loc4_++;
         }
         return "damagedeal";
      }
      
      public function getNumberFromText(param1:String) : String
      {
         var _loc2_:Array = [param1];
         if(param1.indexOf(" ") >= 0)
         {
            _loc2_ = param1.split(" ");
         }
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(!isNaN(Number(_loc2_[_loc3_])))
            {
               return _loc2_[_loc3_];
            }
            _loc3_++;
         }
         return "0";
      }
      
      public function changeBuffTextColor(param1:MovieClip, param2:*) : *
      {
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.color = param2;
         param1.txt.setTextFormat(_loc3_);
      }
      
      public function destroy() : void
      {
         var _loc2_:Object = null;
         var _loc1_:int = 0;
         while(_loc1_ < this.timeouts.length)
         {
            clearTimeout(this.timeouts[_loc1_]);
            _loc1_++;
         }
         this.timeouts = [];
         _loc1_ = 0;
         while(_loc1_ < this.buffOverlayList.length)
         {
            _loc2_ = this.buffOverlayList[_loc1_];
            if(Boolean(_loc2_) && Boolean(_loc2_.mc))
            {
               this.removeBuffFromScreen(_loc2_.mc);
            }
            _loc1_++;
         }
         this.buffOverlayList = [];
         this.buffOverlayList = null;
         this.timeouts = null;
         this._battle = null;
      }
   }
}

