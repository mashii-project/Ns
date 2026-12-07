package
{
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import ninjasaga.Central;
   import ninjasaga.base.PetBase;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.PetData;
   import ninjasaga.data.PositionType;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol124")]
   public class Toad_1 extends PetBase
   {
      
      public var hitAreaMc:MovieClip;
      
      internal var oilBottle:int = 0;
      
      public function Toad_1()
      {
         super();
         addFrameScript(26,this.frame27,38,this.frame39,49,this.frame50,66,this.frame67,80,this.frame81,126,this.frame127,162,this.frame163,187,this.frame188,205,this.frame206,260,this.frame261,273,this.frame274,304,this.frame305,350,this.frame351,370,this.frame371,397,this.frame398,434,this.frame435,455,this.frame456);
         this.petDataId = 1;
         this.skillData.push({
            "gold":PetData.petSkillGold[0],
            "magatama":PetData.petSkillMgt_type6[0],
            "id":0,
            "level":1,
            "cls":"Skill_0",
            "damageBonus":0.1,
            "cooldown":0,
            "description":Central.main.langLib.petDataTxt(26)
         });
         this.skillData.push({
            "gold":PetData.petSkillGold[1],
            "magatama":PetData.petSkillMgt_type6[1],
            "id":1,
            "level":5,
            "cls":"Skill_1",
            "damageBonus":0.4,
            "cooldown":12,
            "description":Central.main.langLib.petDataTxt(27)
         });
         this.skillData.push({
            "gold":PetData.petSkillGold[2],
            "magatama":PetData.petSkillMgt_type6[2],
            "id":2,
            "level":10,
            "cls":"Skill_2",
            "damageBonus":1,
            "cooldown":10,
            "description":Central.main.langLib.petDataTxt(28)
         });
         this.skillData.push({
            "gold":PetData.petSkillGold[3],
            "magatama":PetData.petSkillMgt_type6[3],
            "id":3,
            "level":15,
            "cls":"Skill_3",
            "damageBonus":1.2,
            "cooldown":10,
            "description":Central.main.langLib.petDataTxt(55)
         });
         this.skillData.push({
            "gold":PetData.petSkillGold[4],
            "magatama":PetData.petSkillMgt_type6[4],
            "id":4,
            "level":20,
            "cls":"Skill_4",
            "damageBonus":0,
            "cooldown":12,
            "description":Central.main.langLib.petDataTxt(56)
         });
         this.skillData.push({
            "gold":PetData.petSkillGold[5],
            "magatama":PetData.petSkillMgt_type6[5],
            "id":5,
            "level":25,
            "cls":"Skill_5",
            "damageBonus":0,
            "cooldown":14,
            "description":Central.main.langLib.petDataTxt(57)
         });
         this.allActions.push({
            "action":"attack",
            "animation":"attack_02",
            "posType":PositionType.MELEE_2,
            "dmg":this.damage
         });
         this.allActions.push({
            "action":"attack",
            "animation":"attack_01",
            "posType":PositionType.MELEE_1,
            "dmg":this.damage,
            "effect":{
               "type":BattleData.EFFECT_BUNDLE,
               "duration":2
            }
         });
         this.allActions.push({
            "action":"attack",
            "animation":"attack_03",
            "posType":PositionType.MELEE_1,
            "dmg":this.damage,
            "effect":{
               "type":BattleData.EFFECT_BURNING,
               "duration":3,
               "amount":3
            }
         });
         this.allActions.push({
            "action":"attack",
            "animation":"attack_04",
            "posType":PositionType.MELEE_1,
            "dmg":this.damage,
            "effect":{
               "type":BattleData.EFFECT_DISMANTLE,
               "duration":3
            }
         });
         this.allActions.push({
            "action":"special",
            "animation":"attack_05",
            "posType":PositionType.MELEE_1,
            "effect":{
               "type":BattleData.EFFECT_CHAOS,
               "duration":2
            }
         });
         this.allActions.push({
            "action":"special",
            "animation":"attack_06",
            "posType":PositionType.RANGE_1,
            "effect":{"type":""}
         });
      }
      
      override public function getBattleAction(param1:uint) : Object
      {
         var _loc2_:Object = null;
         var _loc4_:uint = 0;
         var _loc5_:String = null;
         var _loc3_:Array = [];
         for(_loc5_ in this.cooldown)
         {
            if(this.cooldown[_loc5_].remainingTurn > 0)
            {
               --this.cooldown[_loc5_].remainingTurn;
            }
         }
         _loc4_ = 0;
         for(; _loc4_ < this.availableSkills.length; _loc4_++)
         {
            if(_loc4_ == 5)
            {
               if(this.cooldown["3"] == null)
               {
                  continue;
               }
               if(this.cooldown["3"] <= 0)
               {
                  continue;
               }
            }
            if(this.cooldown[String(this.availableSkills[_loc4_].id)] == null)
            {
               _loc3_.push(this.availableSkills[_loc4_]);
            }
            else if(this.cooldown[String(this.availableSkills[_loc4_].id)].remainingTurn == 0)
            {
               _loc3_.push(this.availableSkills[_loc4_]);
            }
         }
         var _loc6_:int = Math.floor(NumberUtil.randomInt(0,_loc3_.length - 1));
         var _loc7_:Object = _loc3_[_loc6_];
         if(_loc7_)
         {
            switch(_loc7_.target)
            {
               case "master":
                  Central.battle.setDefender(Central.battle.getPetMasterById(param1));
            }
         }
         if(this.oilBottle > 0)
         {
            _loc7_ = this.skillData[2];
            this.oilBottle = 0;
         }
         if(_loc7_.id == 5)
         {
            this.oilBottle = 1;
            this.cooldown["3"] = {};
            this.cooldown["3"].remainingTurn = 0;
         }
         this.cooldown[String(_loc7_.id)] = {};
         this.cooldown[String(_loc7_.id)].remainingTurn = Math.round(int(_loc7_.cooldown) + 0);
         _loc2_ = this.allActions[_loc7_.id];
         if(_loc2_.dmg != null)
         {
            _loc2_.dmg = Central.main.formula.calcDamage({"damage":int(this.damage + Math.round(this.damage * _loc7_.damageBonus))});
            if(int(_loc2_.dmg) <= 0)
            {
               _loc2_.dmg = 1;
            }
         }
         return _loc2_;
      }
      
      internal function frame27() : *
      {
         gotoAndPlay("standby");
      }
      
      internal function frame39() : *
      {
         this.onAttackHit();
      }
      
      internal function frame50() : *
      {
         this.onActionFinish();
      }
      
      internal function frame67() : *
      {
         this.onAttackHit();
      }
      
      internal function frame81() : *
      {
         this.onActionFinish();
      }
      
      internal function frame127() : *
      {
         this.onAttackHit();
      }
      
      internal function frame163() : *
      {
         this.onActionFinish();
      }
      
      internal function frame188() : *
      {
         this.onAttackHit();
      }
      
      internal function frame206() : *
      {
         this.onActionFinish();
      }
      
      internal function frame261() : *
      {
         this.onAttackHit();
      }
      
      internal function frame274() : *
      {
         this.onActionFinish();
      }
      
      internal function frame305() : *
      {
         this.onAttackHit();
      }
      
      internal function frame351() : *
      {
         this.onActionFinish();
      }
      
      internal function frame371() : *
      {
         this.onActionFinish();
      }
      
      internal function frame398() : *
      {
         this.onActionFinish();
      }
      
      internal function frame435() : *
      {
         this.onActionFinish();
      }
      
      internal function frame456() : *
      {
         this.stop();
         this.onActionFinish();
      }
   }
}

