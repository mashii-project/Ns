package ninjasaga.base
{
   import com.utils.NumberUtil;
   import com.utils.Out;
   import ninjasaga.Central;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.PetData;
   
   public class PetBase extends ActionController
   {
      
      public var skillData:Array = [];
      
      public var allActions:Array = [];
      
      public var availableSkills:Array = [];
      
      protected var petDataId:int = 0;
      
      protected var damage:int = 0;
      
      protected var cooldown:Object = {};
      
      public function PetBase()
      {
         super();
      }
      
      public function getBattleAction(param1:uint) : Object
      {
         var _loc2_:Object = null;
         var _loc4_:uint = 0;
         var _loc5_:String = null;
         var _loc8_:Array = null;
         var _loc3_:Array = [];
         for(_loc5_ in this.cooldown)
         {
            Out.debug(this,"getBattleAction :: cooldown :: " + _loc5_ + " - " + this.cooldown[_loc5_].remainingTurn);
            if(this.cooldown[_loc5_].remainingTurn > 0)
            {
               --this.cooldown[_loc5_].remainingTurn;
            }
         }
         Out.debug(this,"getBattleAction :: availableSkills >> " + this.availableSkills);
         _loc4_ = 0;
         while(_loc4_ < this.availableSkills.length)
         {
            if(this.cooldown[String(this.availableSkills[_loc4_].id)] == null)
            {
               _loc3_.push(this.availableSkills[_loc4_]);
            }
            else if(this.cooldown[String(this.availableSkills[_loc4_].id)].remainingTurn == 0)
            {
               _loc3_.push(this.availableSkills[_loc4_]);
            }
            _loc4_++;
         }
         Out.debug(this,"getBattleAction :: usableSkills >> " + _loc3_);
         var _loc6_:int = Math.floor(NumberUtil.randomInt(0,_loc3_.length - 1));
         var _loc7_:Object = _loc3_[_loc6_];
         this.cooldown[String(_loc7_.id)] = {};
         this.cooldown[String(_loc7_.id)].remainingTurn = Math.round(int(_loc7_.cooldown) + 0);
         if(_loc7_)
         {
            switch(_loc7_.target)
            {
               case "master":
                  Central.battle.setDefender(Central.battle.getPetMasterById(param1));
                  break;
               case "self":
                  _loc8_ = Central.battle.petArr;
                  _loc4_ = 0;
                  while(_loc4_ < _loc8_.length)
                  {
                     if(_loc8_[_loc4_].getData(DBCharacterData.ID) == param1)
                     {
                        Central.battle.setDefender(_loc8_[_loc4_]);
                        break;
                     }
                     _loc4_++;
                  }
            }
         }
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
      
      public function setupAvailableSkills(param1:Array) : void
      {
         var _loc2_:uint = 0;
         Out.debug(this,"setupAvailableSkills :: skills >> " + param1);
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(this.skillData[param1[_loc2_]] == null)
            {
               Out.error(this,"setupAvailableSkills :: petDataId " + this.petDataId + " :: i " + _loc2_ + " is null");
            }
            else
            {
               this.availableSkills.push(this.skillData[param1[_loc2_]]);
            }
            _loc2_++;
         }
      }
      
      public function setupDamage(param1:int) : void
      {
         if(param1 <= 0)
         {
            return;
         }
         var _loc2_:Object = Central.main.PET_DATA.find("pet" + String(this.petDataId));
         if(_loc2_)
         {
            switch(_loc2_.type)
            {
               case 1:
                  this.damage = Math.round(param1 * 0.75);
                  break;
               case 2:
                  this.damage = Math.round(param1 * 0.4);
                  break;
               case 3:
                  this.damage = Math.round(param1 * 0.6);
            }
         }
         if(this.damage <= 0)
         {
            this.damage = 1;
         }
      }
      
      public function getDamage() : int
      {
         return this.damage;
      }
      
      public function resetSkillCooldown() : void
      {
         this.cooldown = {};
      }
      
      public function setPetAttributes() : void
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc1_:String = "pet" + this.petDataId;
         var _loc2_:int = 0;
         while(_loc2_ < Central.main.PET_DATA.find(_loc1_)["skill"].length)
         {
            _loc3_ = {};
            _loc3_.gold = PetData.petSkillGold[_loc2_];
            _loc3_.magatama = PetData.petSkillMgt_type6[_loc2_];
            _loc3_.id = _loc2_;
            _loc3_.level = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["level"];
            _loc3_.cls = "Skill_" + _loc2_;
            _loc3_.damageBonus = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["damageBonus"];
            _loc3_.cooldown = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["cooldown"];
            _loc3_.description = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["description"];
            if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["target"] != "")
            {
               _loc3_.target = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["target"];
            }
            this.skillData.push(_loc3_);
            _loc4_ = {};
            _loc4_.action = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["action"];
            _loc4_.animation = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["animation"];
            _loc4_.posType = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["posType"];
            if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["hasDamage"] == true)
            {
               _loc4_.dmg = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["hasDamage"];
            }
            if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["target"] != "")
            {
               _loc4_.target = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["target"];
            }
            _loc5_ = 0;
            while(_loc5_ < Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"].length)
            {
               if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["type"] != "no effect")
               {
                  _loc6_ = new Object();
                  _loc6_.type = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["type"];
                  if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["duration"] != null)
                  {
                     _loc6_.duration = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["duration"];
                  }
                  if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["amount"] != null)
                  {
                     _loc6_.amount = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["amount"];
                  }
                  if(Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["chance"] != null)
                  {
                     _loc6_.chance = Central.main.PET_DATA.find(_loc1_)["skill"][_loc2_]["effect"][_loc5_]["chance"];
                  }
                  _loc4_.effect = _loc6_;
               }
               _loc5_++;
            }
            this.allActions.push(_loc4_);
            _loc2_++;
         }
      }
   }
}

