package id.ninjasage.multiplayer.battle
{
   import Managers.OutfitManager;
   import NinjaSage_fla.Symbol42_64;
   import Storage.Character;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.utils.getDefinitionByName;
   import id.ninjasage.Log;
   import id.ninjasage.multiplayer.battle.base.CharacterModelBase;
   import id.ninjasage.pvp.battle.PvPBattleManager;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol7606")]
   public class CharacterModel extends CharacterModelBase
   {
      
      public var back:MovieClip;
      
      public var back_hair:MovieClip;
      
      public var head:MovieClip;
      
      public var hitAreaMc:MovieClip;
      
      public var left_hand:MovieClip;
      
      public var left_lower_arm:MovieClip;
      
      public var left_lower_leg:MovieClip;
      
      public var left_shoe:MovieClip;
      
      public var left_upper_arm:MovieClip;
      
      public var left_upper_leg:MovieClip;
      
      public var lower_body:MovieClip;
      
      public var right_hand:MovieClip;
      
      public var right_lower_arm:MovieClip;
      
      public var right_lower_leg:MovieClip;
      
      public var right_shoe:MovieClip;
      
      public var right_upper_arm:MovieClip;
      
      public var right_upper_leg:MovieClip;
      
      public var shadow:MovieClip;
      
      public var skirt:MovieClip;
      
      public var throw02Mc:Symbol42_64;
      
      public var upper_body:MovieClip;
      
      public var weapon:MovieClip;
      
      private var outfits:* = [];
      
      private var headMC:MovieClip = null;
      
      public function CharacterModel(param1:String = "player", param2:int = 0)
      {
         addFrameScript(339,this.frame340);
         super(param1,param2);
         gotoAndStop(1);
      }
      
      public function setup(param1:CharacterManager, param2:Battle) : *
      {
         this.setModelFramescript();
         this.setAnimations(param1.getAnimations());
         this.setScalingAndSaveStartingPosition();
         this.loadOutfits(param1,param2);
         this.loadHead(param1);
         this.setupBottomBarInfo(param1,param2);
         this.setupTopLeftInfo(param1,param2);
         param2.getObjectHolder(this.getPlayerTeam(),this.getPlayerNumber()).charMc.scaleX = this.player_team == "player" ? -1 : 1;
      }
      
      public function loadOutfits(param1:CharacterManager, param2:Battle) : *
      {
         var _loc3_:* = new OutfitManager();
         if(!Character.is_stickman)
         {
            _loc3_.fillOutfit(this,param1.getWeapon(),param1.getBackItem(),param1.getClothing(),param1.getHair(),param1.getFace(),this.character_info.hair_color,this.character_info.skin_color);
         }
         this.outfits.push(_loc3_);
         var _loc4_:* = param2.getObjectHolder(this.getPlayerTeam(),this.getPlayerNumber());
         GF.removeAllChild(_loc4_.charMc);
         _loc4_.charMc.addChild(this);
         _loc4_.visible = true;
         this.gotoStandby();
      }
      
      public function loadHead(param1:CharacterManager) : *
      {
         if(this.headMC)
         {
            GF.removeAllChild(this.headMC);
         }
         this.headMC = new (getDefinitionByName("CharHead") as Class)();
         var _loc2_:OutfitManager = new OutfitManager();
         _loc2_.fillHead(this.headMC,param1.getHair(),param1.getFace(),param1.getHairColor(),param1.getSkinColor());
         this.outfits.push(_loc2_);
      }
      
      public function getHead() : MovieClip
      {
         if(this.headMC)
         {
            return this.headMC;
         }
         return null;
      }
      
      public function setupBottomBarInfo(param1:CharacterManager, param2:*) : *
      {
         var _loc3_:* = param2.getObjectHolder(this.getPlayerTeam(),this.getPlayerNumber());
         _loc3_.hpBar.scaleX = Math.max(Math.min(param1.getCurrentHP() / param1.getMaxHP(),1),0);
         _loc3_.nameTxt.htmlText = Character.colorifyText(param1.getID(),"Lv. " + param1.getLevel() + " " + param1.getName());
         _loc3_.rankMC.gotoAndStop(param1.getRank());
      }
      
      public function setupTopLeftInfo(param1:CharacterManager, param2:*) : *
      {
         if(param1.getID() == Character.char_id)
         {
            param2.char_hpcp.visible = true;
            param2.char_hpcp.txt_lvl.text = param1.getLevel();
            param2.char_hpcp.txt_name.text = param1.getName();
            param2.char_hpcp.txt_hp.text = param1.getCurrentHP() + "/" + param1.getMaxHP();
            param2.char_hpcp.txt_cp.text = param1.getCurrentCP() + "/" + param1.getMaxCP();
            param2.char_hpcp.txt_xp.text = param1.getCurrentXP() + "/" + param1.getMaxXP();
            param2.char_hpcp.txt_sp.text = param1.getCurrentSP() + "/" + param1.getMaxSP();
            param2.char_hpcp.hpBar.scaleX = Math.max(Math.min(param1.getCurrentHP() / param1.getMaxHP(),1),0);
            param2.char_hpcp.cpBar.scaleX = Math.max(Math.min(param1.getCurrentCP() / param1.getMaxCP(),1),0);
            param2.char_hpcp.xpBar.scaleX = Math.max(Math.min(param1.getCurrentXP() / param1.getMaxXP(),1),0);
            param2.char_hpcp.spBar.scaleX = Math.max(Math.min(param1.getCurrentSP() / param1.getMaxSP(),1),0);
         }
      }
      
      public function refreshStats(param1:CharacterManager, param2:*) : CharacterModel
      {
         this.setupTopLeftInfo(param1,param2);
         param2.getObjectHolder(this.getPlayerTeam(),this.getPlayerNumber()).hpBar.scaleX = Math.max(Math.min(param1.getCurrentHP() / param1.getMaxHP(),1),0);
         return this;
      }
      
      public function attackWithWeapon(param1:CharacterManager) : *
      {
         var _loc2_:Object = PvPBattleManager.getMain().getLibrary().getItemInfo(param1.getWeapon());
         var _loc3_:String = "attack_01";
         if(_loc2_.hasOwnProperty("attack_type"))
         {
            _loc3_ = _loc2_.attack_type;
         }
         var _loc4_:int = this.getPlayerTeam() == "player" ? PvPBattleManager.BATTLE_VARS.playerTarget : PvPBattleManager.BATTLE_VARS.enemyTarget;
         var _loc5_:Array = [];
         var _loc6_:Object = this.calculateAttackPosition(_loc4_,_loc3_,_loc5_);
         this.x = _loc6_.x;
         this.y = _loc6_.y;
         this.gotoAndPlay(_loc3_);
      }
      
      override public function handleHitFrame() : *
      {
         this.dispatchEvent(new BattleAnimationEvent(BattleAnimationEvent.HIT));
      }
      
      override public function dodgeAnimationFinished() : *
      {
         super.dodgeAnimationFinished();
         this.dispatchEvent(new BattleAnimationEvent(BattleAnimationEvent.DODGE_FINISHED));
      }
      
      override public function chargeAnimationFinished() : *
      {
         super.chargeAnimationFinished();
         this.dispatchEvent(new BattleAnimationEvent(BattleAnimationEvent.CHARGE_FINISHED));
      }
      
      override public function weaponAttackFinished() : *
      {
         super.weaponAttackFinished();
         this.dispatchEvent(new BattleAnimationEvent(BattleAnimationEvent.WEAPON_FINISHED));
      }
      
      override public function itemAnimationFinished() : *
      {
         super.itemAnimationFinished();
         this.dispatchEvent(new BattleAnimationEvent(BattleAnimationEvent.ITEM_FINISHED));
      }
      
      override public function destroy() : *
      {
         Log.debug(this,"destroy",this.player_team + "_" + this.player_number);
         super.destroy();
         if(this.headMC)
         {
            GF.removeAllChild(this.headMC);
         }
         GF.destroyArray(this.outfits);
         GF.removeAllChild(this);
         this.outfits = null;
         this.headMC = null;
      }
      
      internal function frame340() : *
      {
         this.stop();
      }
   }
}

