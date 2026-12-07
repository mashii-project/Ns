package ninjasaga
{
   import com.utils.GF;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.*;
   import flash.utils.*;
   import gs.*;
   import ninjasaga.base.CharacterBattle;
   import ninjasaga.battle.*;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.SenjutsuData;
   import ninjasaga.data.Timeline;
   
   public class Enemy extends CharacterBattle
   {
      
      private static var enemyList:Object = new Object();
      
      private static var enemyMCList:Object = {};
      
      private var _enemyObj:Object = new Object();
      
      public function Enemy(param1:Object)
      {
         super();
         this.type = 4;
         this.battleAction = null;
         this._enemyObj = param1;
         this.actionBase = getEnemySwf(param1);
         if(this.actionBase == null)
         {
            Out.debug(this,"actionBase >>  null");
         }
         Out.debug(this,"actionBase >> " + this.actionBase);
         this.actionBase.setActionFinishCB(this.actionFinish_CB);
         this.actionBase.setAttackHitCB(this.attackHit_CB);
         this.effectResistance = this.actionBase.getEffectResistance();
         this.swf.addChild(actionBase);
         if(param1.limb)
         {
            this.limb = param1.limb;
         }
         this.dbChar = this.actionBase.dbChar;
         if(param1.PvEID)
         {
            this.dbChar.character_id = param1.PvEID;
         }
         else
         {
            this.dbChar.character_id = Math.round(NumberUtil.randomNumber(0,1000000));
         }
         this.restoreOriginalStatus();
      }
      
      public static function addEnemySwf(param1:String, param2:MovieClip) : void
      {
         enemyList[param1] = param2;
      }
      
      public static function getEnemySwf(param1:Object) : MovieClip
      {
         var _loc4_:MovieClip = null;
         var _loc5_:uint = 0;
         var _loc6_:int = 0;
         var _loc2_:MovieClip = enemyList[param1.swfName];
         var _loc3_:Array = enemyMCList[param1.clsName];
         if(_loc3_ == null)
         {
            _loc3_ = [];
         }
         else
         {
            _loc5_ = 0;
            while(_loc5_ < _loc3_.length)
            {
               if(_loc3_[_loc5_].parent == null)
               {
                  _loc4_ = _loc3_[_loc5_];
                  break;
               }
               _loc5_++;
            }
         }
         // GENJUTSU: the registered SWF can be one the game unloaded since (a Cooperative Hunting
         // boss shown in the room first): take the panel's copy of it then, and never spin forever
         // (the original waited a second per try until the frame script was killed).
         if(_loc4_ == null)
         {
            _loc4_ = _loc2_ != null && _loc2_.loaderInfo != null ? GF.getAsset(_loc2_,param1.clsName) : null;
         }
         if(_loc4_ == null && Item.hasItem(param1.swfName))
         {
            _loc4_ = Item.getItem(param1.swfName).getAsset(param1.clsName) as MovieClip;
         }
         if(_loc4_ == null)
         {
            Out.error("Enemy","getEnemySwf :: no art for " + param1.swfName + " / " + param1.clsName);
            _loc4_ = new MovieClip();
         }
         enemyMCList[param1.clsName] = _loc3_;
         return _loc4_;
      }
      
      public static function hasEnemySwf(param1:String) : Boolean
      {
         if(enemyList[param1] == null)
         {
            return false;
         }
         return true;
      }
      
      override public function get maxHP() : uint
      {
         return this.dbChar.character_max_hp;
      }
      
      override public function get maxCP() : uint
      {
         return this.dbChar.character_max_cp;
      }
      
      override public function get maxSP() : uint
      {
         return 0;
      }
      
      public function get rewardGold() : uint
      {
         return this.actionBase.rewardGold;
      }
      
      public function get rewardXP() : uint
      {
         return this.actionBase.rewardXP;
      }
      
      public function get rewardConsumable() : Object
      {
         return this.actionBase.rewardConsumable;
      }
      
      public function get rewardItem() : Object
      {
         return this.actionBase.rewardItem;
      }
      
      override public function setBattleAction(param1:Object = null) : void
      {
         var _loc2_:Object = null;
         if(param1)
         {
            this.battleAction = param1;
            if(this.battleAction.effect != null && this.battleAction.effect == "healing")
            {
               this.updateHP(this.battleAction.dmg);
               this.updateBattleFrame();
            }
         }
         else
         {
            if(this.isBattleDebuffActive(BattleData.EFFECT_BUNDLE))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
            }
            else if(this.isBattleDebuffActive(BattleData.SKILL_377))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
            }
            else if(this.isBattleDebuffActive(BattleData.EFFECT_MERIDIANS_SEAL))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
            }
            else if(this.isBattleDebuffActive(BattleData.EFFECT_PARALYZE))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
            }
            else if(this.isBattleDebuffActive(BattleData.EFFECT_BUBBLE_PRISON))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
            }
            else if(this.isBattleDebuffActive(BattleData.EFFECT_ECSTATIC_SOUND))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
            }
            else if(this.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK))
            {
               _loc2_ = {"action":"pass"};
               this.battleAction = _loc2_;
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(743));
            }
            else
            {
               this.battleAction = this.gjNsAction();
               if(this.battleAction == null)
               {
                  this.battleAction = this.actionBase.getBattleAction();
               }
            }
            switch(this.battleAction.target)
            {
               case "self":
                  Battle.setDefender(this);
            }
         }
      }

      // GENJUTSU: enemies ported from Ninja Sage (data gj_ai, tools/ninjasage/port_enemies.py) choose
      // their attack with Ninja Sage's rules (Combat.EnemyModel.getAttack): each turn a random attack
      // that is ready (16 draws, then the basic attack), or with Ninja Sage's priority sets a random
      // ready attack of the first set that has one. Every attack keeps its own cooldown, all ready at
      // the start; 3.3 counts them down each turn (reduceSkillCooldown). The 3.3 AI of the ported
      // class gave all attacks one shared cooldown (their names are empty) and opened with the longest
      // one, so the Minotaur shielded itself for 50 turns on turn 1. The target is picked as that AI
      // does. Anything unexpected falls back to the class's own AI.
      private function gjNsAction() : Object
      {
         var obj:Object = this._enemyObj;
         var act:Object = null;
         var sets:Array = null;
         var pool:Array = null;
         var list:Array = null;
         var party:Array = null;
         var target:* = null;
         var n:int = 0;
         var pick:int = -1;
         var i:int = 0;
         var k:int = 0;
         try
         {
            if(obj != null && obj.gj_ai == null && obj.id != null && Central.main.ENEMY_DATA != null)
            {
               obj = Central.main.ENEMY_DATA.find(obj.id);
            }
            if(obj == null || obj.gj_ai == null || obj.skill == null || this.actionBase == null)
            {
               return null;
            }
            n = int(obj.skill.length);
            if(n < 1)
            {
               return null;
            }
            sets = obj.gj_ai.sets as Array;
            if(sets != null && sets.length > 0)
            {
               for(i = 0; i < sets.length && pick < 0; i++)
               {
                  pool = (sets[i] as Array).concat();
                  while(pool.length > 0)
                  {
                     k = int(Math.floor(Math.random() * pool.length));
                     if(int(pool[k]) >= 0 && int(pool[k]) < n && !this.isBattleSkillCooldown("gj_ns_" + int(pool[k])))
                     {
                        pick = int(pool[k]);
                        break;
                     }
                     pool.splice(k,1);
                  }
               }
            }
            else
            {
               for(i = 0; i < 16 && pick < 0; i++)
               {
                  k = int(Math.floor(Math.random() * n));
                  if(!this.isBattleSkillCooldown("gj_ns_" + k))
                  {
                     pick = k;
                  }
               }
            }
            if(pick < 0)
            {
               pick = 0;
            }
            act = this.actionBase.LoadSkillData(pick,this);
            if(act == null)
            {
               return null;
            }
            // 3.3's Battle.attackHit_CB reads a "special" action's effect type without a null check;
            // Ninja Sage's self buffs ride in gj_effects, so an inert effect keeps it from throwing
            // (no 3.3 switch has a case or a default for it)
            if(act.effect == null && act.action == "special")
            {
               act.effect = {
                  "type":"gj_ns_none",
                  "duration":0,
                  "amount":0
               };
            }
            if(int(obj.skill[pick].cooldown) > 0)
            {
               this.battleSkillCooldown["gj_ns_" + pick] = int(obj.skill[pick].cooldown);
            }
            if(act.target == "self")
            {
               target = this;
            }
            else
            {
               list = [];
               party = Battle.partyArr;
               if(party != null)
               {
                  for(i = 0; i < party.length; i++)
                  {
                     if(party[i] != null && !party[i].isDead)
                     {
                        list.push(party[i]);
                     }
                  }
               }
               if(Math.random() >= 0.3 && list.length > 0)
               {
                  target = list[int(Math.floor(Math.random() * list.length))];
               }
               else
               {
                  target = Central.main.getMainChar();
               }
            }
            Battle.setDefender(target);
            return act;
         }
         catch(e:Error)
         {
            Out.error("Enemy","gjNsAction :: " + e.message);
         }
         return null;
      }
      
      public function getStaticFullBody() : MovieClip
      {
         return GF.getAsset(enemyList[this._enemyObj.swfName],"StaticFullBody");
      }
      
      public function getActionBase() : MovieClip
      {
         return this.actionBase;
      }
      
      public function get enemyObj() : Object
      {
         return this._enemyObj;
      }
      
      private function set enemyObj(param1:Object) : void
      {
         this._enemyObj = param1;
      }
   }
}

