package Managers
{
   import Storage.AccessoryBuffs;
   import Storage.BackItemBuffs;
   import Storage.Character;
   import Storage.WeaponBuffs;
   
   public class StatManager
   {
      
      public static var check_talent:Boolean = false;
      
      public static var check_senjutsu:Boolean = false;
      
      public var main:*;
      
      public function StatManager(param1:* = false)
      {
         super();
         this.main = param1;
      }
      
      public static function calculate_stats_with_data(param1:String, param2:* = 0, param3:* = 0, param4:* = 0, param5:* = 0, param6:* = 0, param7:* = "", param8:* = "", param9:* = "") : *
      {
         var _loc10_:Number = Number(NaN);
         var _loc11_:* = undefined;
         var _loc12_:* = undefined;
         var _loc13_:* = undefined;
         var _loc14_:* = undefined;
         var _loc15_:* = undefined;
         var _loc16_:* = undefined;
         var _loc17_:* = undefined;
         check_talent = false;
         check_senjutsu = false;
         if(param7 == "" || param2 == 0)
         {
            check_talent = true;
            check_senjutsu = true;
            param2 = Character.character_lvl;
            param3 = Character.atrrib_earth;
            param4 = Character.atrrib_water;
            param5 = Character.atrrib_wind;
            param6 = Character.atrrib_lightning;
            param7 = Character.character_weapon;
            param9 = Character.character_accessory;
            param8 = Character.character_back_item;
         }
         var _loc18_:* = WeaponBuffs.getCopy(param7).effects == null ? [] : WeaponBuffs.getCopy(param7).effects;
         var _loc19_:* = BackItemBuffs.getCopy(param8).effects == null ? [] : BackItemBuffs.getCopy(param8).effects;
         var _loc20_:* = AccessoryBuffs.getCopy(param9).effects == null ? [] : AccessoryBuffs.getCopy(param9).effects;
         var _loc21_:Array = [_loc18_,_loc19_,_loc20_];
         if(param1 == "hp")
         {
            _loc11_ = 60 + int(param2) * 40 + param3 * 30;
            return checkEquippedSetNew("hp",_loc11_,_loc21_);
         }
         if(param1 == "cp")
         {
            _loc12_ = _loc10_ = 60 + int(param2) * 40 + param4 * 30;
            return checkEquippedSetNew("cp",_loc12_,_loc21_);
         }
         if(param1 == "sp")
         {
            _loc12_ = _loc10_ = 1000 + int(param2 - 80) * 40;
            return checkEquippedSetNew("sp",_loc12_,_loc21_);
         }
         if(param1 == "agility")
         {
            _loc13_ = Number(9) + Number(param2) + Number(param5);
            return checkEquippedSetNew("agility",_loc13_,_loc21_);
         }
         if(param1 == "critical")
         {
            _loc14_ = 5 + param6 * 0.4;
            _loc14_ = checkEquippedSetNew("critical",_loc14_,_loc21_);
            return _loc14_.toFixed(1);
         }
         if(param1 == "dodge")
         {
            _loc15_ = 5 + param5 * 0.4;
            _loc15_ = checkEquippedSetNew("dodge",_loc15_,_loc21_);
            return _loc15_.toFixed(1);
         }
         if(param1 == "purify")
         {
            _loc16_ = 0 + param4 * 0.4;
            _loc16_ = checkEquippedSetNew("purify",_loc16_,_loc21_);
            return _loc16_.toFixed(1);
         }
         if(param1 == "accuracy")
         {
            _loc17_ = 0;
            _loc17_ = checkEquippedSetNew("accuracy",_loc17_,_loc21_);
            return _loc17_.toFixed(1);
         }
      }
      
      private static function applyEffects(param1:Number, param2:Array, param3:Array, param4:Array) : Number
      {
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc7_:int = 0;
         while(_loc7_ < param2.length)
         {
            _loc6_ = param2[_loc7_];
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc5_ = _loc6_[_loc8_];
               if(param3.indexOf(_loc5_.effect) >= 0 || param4.indexOf(_loc5_.effect) >= 0)
               {
                  _loc9_ = int(_loc5_.amount);
                  if(Boolean(_loc5_.hasOwnProperty("calc_type")) && _loc5_.calc_type != null)
                  {
                     _loc10_ = _loc5_.calc_type == "number" ? _loc9_ : int(Math.floor(_loc9_ * param1 / 100));
                  }
                  else
                  {
                     _loc10_ = _loc9_;
                  }
                  if(param3.indexOf(_loc5_.effect) >= 0)
                  {
                     param1 += _loc10_;
                  }
                  if(param4.indexOf(_loc5_.effect) >= 0)
                  {
                     param1 -= _loc10_;
                  }
               }
               _loc8_++;
            }
            _loc7_++;
         }
         return param1;
      }
      
      private static function applyMaxEffects(param1:Number, param2:Array, param3:String, param4:String) : Number
      {
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc7_:int = 0;
         while(_loc7_ < param2.length)
         {
            _loc6_ = param2[_loc7_];
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc5_ = _loc6_[_loc8_];
               if(_loc5_.effect == param3 || _loc5_.effect == param4)
               {
                  _loc9_ = int(_loc5_.amount);
                  _loc10_ = _loc5_.calc_type == "number" ? _loc9_ : int(Math.floor(_loc9_ * param1 / 100));
                  if(_loc5_.effect == param3)
                  {
                     param1 += _loc10_;
                  }
                  else
                  {
                     param1 -= _loc10_;
                  }
               }
               _loc8_++;
            }
            _loc7_++;
         }
         return param1;
      }
      
      public static function checkEquippedSetNew(param1:*, param2:*, param3:*) : *
      {
         var _loc4_:Object = {
            "agility":{
               "inc":["agility_increase","increase_agility"],
               "dec":["agility_decrease","decrease_agility"]
            },
            "critical":{
               "inc":["critical_increase","increase_critical"],
               "dec":["critical_decrease","decrease_critical"]
            },
            "dodge":{
               "inc":["dodge_increase","increase_dodge"],
               "dec":["dodge_decrease","decrease_dodge"]
            },
            "purify":{
               "inc":["purify_increase","increase_purify"],
               "dec":["decrease_purify","decrease_purify"]
            },
            "accuracy":{
               "inc":["accuracy_increase","increase_accuracy"],
               "dec":["accuracy_decrease","decrease_accuracy"]
            }
         };
         switch(param1)
         {
            case "hp":
               param2 = getMaximumHPByMaxCPFromTalent(param2);
               param2 = getMaximumHPFixedFromTalent(param2);
               param2 = getMaximumHPFromTalent(param2);
               param2 = getMaximumHPFromSenjutsu(param2);
               param2 = applyMaxEffects(param2,param3,"max_hp_increase","max_hp_decrease");
               break;
            case "cp":
               param2 = getMaximumCPFromTalent(param2);
               param2 = applyMaxEffects(param2,param3,"max_cp_increase","max_cp_decrease");
               break;
            case "agility":
               param2 = getAgilityRateFromTalent(param2);
               param2 = getAgilityFromPassiveTalent(param2);
               param2 = applyEffects(param2,param3,_loc4_.agility.inc,_loc4_.agility.dec);
               break;
            case "critical":
               param2 = getCriticalRateFromTalent(param2);
               param2 = applyEffects(param2,param3,_loc4_.critical.inc,_loc4_.critical.dec);
               break;
            case "dodge":
               param2 = getDodgeFromTalent(param2);
               param2 = applyEffects(param2,param3,_loc4_.dodge.inc,_loc4_.dodge.dec);
               break;
            case "purify":
               param2 = getPurifyRateFromTalent(param2);
               param2 = getPurifyRateFromTalentByCP(param2);
               param2 = getPurifyRateFromTalentByHP(param2);
               param2 = applyEffects(param2,param3,_loc4_.purify.inc,_loc4_.purify.dec);
               break;
            case "accuracy":
               param2 = getAccuracyFromTalent(param2);
               param2 = applyEffects(param2,param3,_loc4_.accuracy.inc,_loc4_.accuracy.dec);
         }
         return param2;
      }
      
      public static function checkEquippedSet(param1:*, param2:*, param3:*, param4:*, param5:*) : *
      {
         var _loc6_:* = 0;
         if(param1 == "hp")
         {
            if(check_talent)
            {
               param2 = getMaximumHPFromTalent(param2);
               param2 = getMaximumHPByMaxCPFromTalent(param2);
               param2 = getMaximumHPFixedFromTalent(param2);
            }
            if(check_senjutsu)
            {
               param2 = getMaximumHPFromSenjutsu(param2);
            }
            if(param3 != null)
            {
               param2 = maxHpIncrease(param2,param3);
               param2 = maxHpDecrease(param2,param3);
            }
            if(param4 != null)
            {
               param2 = maxHpIncrease(param2,param4);
               param2 = maxHpDecrease(param2,param4);
            }
            if(param5 != null)
            {
               param2 = maxHpIncrease(param2,param5);
               param2 = maxHpDecrease(param2,param5);
            }
         }
         else if(param1 == "cp")
         {
            if(param3 != null)
            {
               param2 = maxCpIncrease(param2,param3);
               param2 = maxCpDecrease(param2,param3);
            }
            if(param4 != null)
            {
               param2 = maxCpIncrease(param2,param4);
               param2 = maxCpDecrease(param2,param4);
            }
            if(param5 != null)
            {
               param2 = maxCpIncrease(param2,param5);
               param2 = maxCpDecrease(param2,param5);
            }
            if(check_talent)
            {
               param2 = getMaximumCPFromTalent(param2);
            }
         }
         else if(param1 == "agility")
         {
            if(param3 != null)
            {
               param2 = checkIncreaseAgility(param2,param3);
               param2 = checkDecreaseAgility(param2,param3);
            }
            if(param4 != null)
            {
               param2 = checkIncreaseAgility(param2,param4);
               param2 = checkDecreaseAgility(param2,param4);
            }
            if(param5 != null)
            {
               param2 = checkIncreaseAgility(param2,param5);
               param2 = checkDecreaseAgility(param2,param5);
            }
            if(check_talent)
            {
               param2 = getAgilityRateFromTalent(param2);
            }
         }
         else if(param1 == "critical")
         {
            if(param3 != null)
            {
               param2 = checkIncreaseCritical(param2,param3);
               param2 = checkDecreaseCritical(param2,param3);
            }
            if(param4 != null)
            {
               param2 = checkIncreaseCritical(param2,param4);
               param2 = checkDecreaseCritical(param2,param4);
            }
            if(param5 != null)
            {
               param2 = checkIncreaseCritical(param2,param5);
               param2 = checkDecreaseCritical(param2,param5);
            }
            if(check_talent)
            {
               param2 = getCriticalRateFromTalent(param2);
            }
         }
         else if(param1 == "dodge")
         {
            if(param3 != null)
            {
               param2 = checkIncreaseDodge(param2,param3);
               param2 = checkDecreaseDodge(param2,param3);
            }
            if(param4 != null)
            {
               param2 = checkIncreaseDodge(param2,param4);
               param2 = checkDecreaseDodge(param2,param4);
            }
            if(param5 != null)
            {
               param2 = checkIncreaseDodge(param2,param5);
               param2 = checkDecreaseDodge(param2,param5);
            }
            if(check_talent)
            {
               param2 = getDodgeFromTalent(param2);
            }
         }
         else if(param1 == "purify")
         {
            if(param3 != null)
            {
               param2 = checkIncreasePurify(param2,param3);
               param2 = checkDecreasePurify(param2,param3);
            }
            if(param4 != null)
            {
               param2 = checkIncreasePurify(param2,param4);
               param2 = checkDecreasePurify(param2,param4);
            }
            if(param5 != null)
            {
               param2 = checkIncreasePurify(param2,param5);
               param2 = checkDecreasePurify(param2,param5);
            }
            if(check_talent)
            {
               param2 = getPurifyRateFromTalentByCP(param2);
               param2 = getPurifyRateFromTalentByHP(param2);
            }
         }
         return param2;
      }
      
      public static function maxHpIncrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_hp_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_hp_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_hp_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public static function maxHpDecrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_hp_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_hp_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_hp_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public static function maxCpIncrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_cp_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_cp_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_cp_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public static function maxCpDecrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_cp_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_cp_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_cp_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkIncreaseAgility(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "agility_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "agility_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "agility_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect4" in param2)
         {
            if(param2.effect4 == "agility_increase")
            {
               _loc3_ = param2.amount4;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkDecreaseAgility(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "agility_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "agility_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "agility_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkIncreaseCritical(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "critical_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "critical_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "critical_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkDecreaseCritical(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "critical_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "critical_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "critical_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public static function getDodgeFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            if(_loc2_[0] == "skill_1006")
            {
               _loc3_ = _loc2_[1];
            }
            _loc5_++;
         }
         return param1 + int(_loc3_);
      }
      
      public static function getCriticalDamageFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentCriticalDamageByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentCriticalDamageByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1009:1":0.1,
            "skill_1009:2":0.2,
            "skill_1009:3":0.3,
            "skill_1009:4":0.4,
            "skill_1009:5":0.5,
            "skill_1009:6":0.6,
            "skill_1009:7":0.7,
            "skill_1009:8":0.8,
            "skill_1009:9":0.9,
            "skill_1009:10":1
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getExtraChargeCPFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentExtraCPByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentExtraCPByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1010:1":3,
            "skill_1010:2":5,
            "skill_1010:3":8,
            "skill_1010:4":10,
            "skill_1010:5":13,
            "skill_1010:6":15,
            "skill_1010:7":18,
            "skill_1010:8":20,
            "skill_1010:9":23,
            "skill_1010:10":25
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getExtraDamageForTaijutsuFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentExtraDmgTaijutsuByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentExtraDmgTaijutsuByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1001:1":1,
            "skill_1001:2":1.5,
            "skill_1001:3":2.4,
            "skill_1001:4":3.7,
            "skill_1001:5":5.4,
            "skill_1001:6":7.6,
            "skill_1001:7":10.1,
            "skill_1001:8":13,
            "skill_1001:9":16.1,
            "skill_1001:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getReduceHPForTaijutsuFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentExtraReduceDmgTaijutsuByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentExtraReduceDmgTaijutsuByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1001:1":10,
            "skill_1001:2":20,
            "skill_1001:3":30,
            "skill_1001:4":40,
            "skill_1001:5":50,
            "skill_1001:6":60,
            "skill_1001:7":70,
            "skill_1001:8":80,
            "skill_1001:9":90,
            "skill_1001:10":100
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getCopyJutsuPrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentCopyJutsuPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentCopyJutsuPrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1018:1":1,
            "skill_1018:2":2,
            "skill_1018:3":3,
            "skill_1018:4":5,
            "skill_1018:5":7,
            "skill_1018:6":10,
            "skill_1018:7":13,
            "skill_1018:8":16,
            "skill_1018:9":21,
            "skill_1018:10":25
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getCopyGenjutsuPrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentCopyGenjutsuPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentCopyGenjutsuPrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1019:1":1,
            "skill_1019:2":2,
            "skill_1019:3":3,
            "skill_1019:4":5,
            "skill_1019:5":8,
            "skill_1019:6":11,
            "skill_1019:7":15,
            "skill_1019:8":19,
            "skill_1019:9":24,
            "skill_1019:10":30
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getHPCPRevivePrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentHPCPRevivePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentHPCPRevivePrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1023:1":2,
            "skill_1023:2":3,
            "skill_1023:3":5,
            "skill_1023:4":7,
            "skill_1023:5":11,
            "skill_1023:6":15,
            "skill_1023:7":20,
            "skill_1023:8":26,
            "skill_1023:9":32,
            "skill_1023:10":40
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getReboundChanceFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentReboundChanceByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentReboundChanceByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1007:1":13,
            "skill_1007:2":19,
            "skill_1007:3":25,
            "skill_1007:4":31,
            "skill_1007:5":37,
            "skill_1007:6":44,
            "skill_1007:7":51,
            "skill_1007:8":58,
            "skill_1007:9":64,
            "skill_1007:10":71
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getStunChanceFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentStunChanceByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentStunChanceByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1007:1":5,
            "skill_1007:2":12,
            "skill_1007:3":18,
            "skill_1007:4":22,
            "skill_1007:5":28,
            "skill_1007:6":34,
            "skill_1007:7":40,
            "skill_1007:8":46,
            "skill_1007:9":52,
            "skill_1007:10":60
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getReduceDamagePercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentReduceDamagePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentReduceDamagePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1014:1":1,
            "skill_1014:2":1,
            "skill_1014:3":1,
            "skill_1014:4":2,
            "skill_1014:5":2,
            "skill_1014:6":3,
            "skill_1014:7":3,
            "skill_1014:8":4,
            "skill_1014:9":4,
            "skill_1014:10":5,
            "skill_1024:1":1,
            "skill_1024:2":2,
            "skill_1024:3":3,
            "skill_1024:4":4,
            "skill_1024:5":5,
            "skill_1024:6":6,
            "skill_1024:7":7,
            "skill_1024:8":8,
            "skill_1024:9":9,
            "skill_1024:10":10,
            "skill_1101:1":2,
            "skill_1101:2":4,
            "skill_1101:3":6,
            "skill_1101:4":8,
            "skill_1101:5":10,
            "skill_1101:6":12,
            "skill_1101:7":14,
            "skill_1101:8":16,
            "skill_1101:9":18,
            "skill_1101:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getWeakenChancePercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:Array = [0,0];
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc1_ = _loc4_[_loc5_].split(":");
            _loc2_ = talentWeakenChancePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc3_[0] += _loc2_[0];
            _loc3_[1] += _loc2_[1];
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function talentWeakenChancePrcByLvl(param1:*, param2:*) : Array
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1030:1":[5,1],
            "skill_1030:2":[7,2],
            "skill_1030:3":[10,3],
            "skill_1030:4":[14,4],
            "skill_1030:5":[20,5],
            "skill_1030:6":[27,7],
            "skill_1030:7":[36,10],
            "skill_1030:8":[46,13],
            "skill_1030:9":[57,16],
            "skill_1030:10":[70,20]
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return [0,0];
      }
      
      public static function getRecoverHPCPChancePercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:Array = [0,0];
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc1_ = _loc4_[_loc5_].split(":");
            _loc2_ = talentRecoverHPCPChancePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc3_[0] += _loc2_[0];
            _loc3_[1] += _loc2_[1];
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function talentRecoverHPCPChancePrcByLvl(param1:*, param2:*) : Array
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1033:1":[1,1],
            "skill_1033:2":[2,1],
            "skill_1033:3":[4,2],
            "skill_1033:4":[8,2],
            "skill_1033:5":[12,2],
            "skill_1033:6":[17,3],
            "skill_1033:7":[23,3],
            "skill_1033:8":[30,4],
            "skill_1033:9":[39,5],
            "skill_1033:10":[48,6]
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return [0,0];
      }
      
      public static function getHPRecoverPercentUnder50PRCFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentHPRPUnder50PrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentHPRPUnder50PrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1024:1":1,
            "skill_1024:2":1,
            "skill_1024:3":1,
            "skill_1024:4":2,
            "skill_1024:5":2,
            "skill_1024:6":2,
            "skill_1024:7":3,
            "skill_1024:8":3,
            "skill_1024:9":3,
            "skill_1024:10":4
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getReboundDamagePercentAndAmountFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:Array = [0,0];
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc1_ = _loc4_[_loc5_].split(":");
            _loc2_ = talentReboundDamagePrcAndAmtByLvl(_loc1_[0],_loc1_[1]);
            _loc3_[0] += _loc2_[0];
            _loc3_[1] += _loc2_[1];
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function talentReboundDamagePrcAndAmtByLvl(param1:*, param2:*) : Array
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1015:1":[1,3],
            "skill_1015:2":[3,5],
            "skill_1015:3":[5,7],
            "skill_1015:4":[7,10],
            "skill_1015:5":[9,14],
            "skill_1015:6":[11,18],
            "skill_1015:7":[13,22],
            "skill_1015:8":[15,28],
            "skill_1015:9":[17,36],
            "skill_1015:10":[19,50]
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return [0,0];
      }
      
      public static function getStunResistPercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentStunResistPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentStunResistPrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1014:1":1,
            "skill_1014:2":2,
            "skill_1014:3":3,
            "skill_1014:4":4,
            "skill_1014:5":6,
            "skill_1014:6":8,
            "skill_1014:7":11,
            "skill_1014:8":14,
            "skill_1014:9":17,
            "skill_1014:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getChanceToRecoverHPByAttackFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentRecoverHPPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentRecoverHPPrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1025:1":2,
            "skill_1025:2":4,
            "skill_1025:3":6,
            "skill_1025:4":8,
            "skill_1025:5":10,
            "skill_1025:6":12,
            "skill_1025:7":14,
            "skill_1025:8":16,
            "skill_1025:9":18,
            "skill_1025:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getChanceToReduceDodgeFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentReduceDodgePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentReduceDodgePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1036:1":1,
            "skill_1036:2":2,
            "skill_1036:3":3,
            "skill_1036:4":4,
            "skill_1036:5":6,
            "skill_1036:6":8,
            "skill_1036:7":11,
            "skill_1036:8":14,
            "skill_1036:9":16,
            "skill_1036:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getCaptureReduceDodgeFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentCaptureReduceDodgePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentCaptureReduceDodgePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1036:1":1,
            "skill_1036:2":2,
            "skill_1036:3":3,
            "skill_1036:4":4,
            "skill_1036:5":5,
            "skill_1036:6":6,
            "skill_1036:7":7,
            "skill_1036:8":8,
            "skill_1036:9":9,
            "skill_1036:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getExtraFireEarthDamageFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentExtraFireEarthDamagePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentExtraFireEarthDamagePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1040:1":2,
            "skill_1040:2":3,
            "skill_1040:3":4,
            "skill_1040:4":6,
            "skill_1040:5":8,
            "skill_1040:6":10,
            "skill_1040:7":12,
            "skill_1040:8":14,
            "skill_1040:9":17,
            "skill_1040:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getExtraWindWaterDamageFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentExtraWindWaterDamagePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentExtraWindWaterDamagePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1044:1":1,
            "skill_1044:2":1,
            "skill_1044:3":2,
            "skill_1044:4":3,
            "skill_1044:5":4,
            "skill_1044:6":5,
            "skill_1044:7":6,
            "skill_1044:8":8,
            "skill_1044:9":10,
            "skill_1044:10":12
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getCapturePercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentCapturePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentCapturePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1036:1":1,
            "skill_1036:2":2,
            "skill_1036:3":3,
            "skill_1036:4":4,
            "skill_1036:5":5,
            "skill_1036:6":6,
            "skill_1036:7":8,
            "skill_1036:8":10,
            "skill_1036:9":12,
            "skill_1036:10":15
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getExtraFireEarthDamagePassiveFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentExtraFireEarthDamagePassivePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentExtraFireEarthDamagePassivePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1040:1":1,
            "skill_1040:2":2,
            "skill_1040:3":3,
            "skill_1040:4":4,
            "skill_1040:5":5,
            "skill_1040:6":6,
            "skill_1040:7":7,
            "skill_1040:8":8,
            "skill_1040:9":9,
            "skill_1040:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getFrozenChanceFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentFrozenChancePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentFrozenChancePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1042:1":1,
            "skill_1042:2":1,
            "skill_1042:3":2,
            "skill_1042:4":3,
            "skill_1042:5":3,
            "skill_1042:6":5,
            "skill_1042:7":6,
            "skill_1042:8":7,
            "skill_1042:9":9,
            "skill_1042:10":11
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getPoisonResistPercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentPoisonResistPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public static function talentPoisonResistPrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1025:1":100,
            "skill_1025:2":100,
            "skill_1025:3":100,
            "skill_1025:4":100,
            "skill_1025:5":100,
            "skill_1025:6":100,
            "skill_1025:7":100,
            "skill_1025:8":100,
            "skill_1025:9":100,
            "skill_1025:10":100
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getCriticalRateFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentCriticalByLvl(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         return param1 + int(_loc3_);
      }
      
      public static function talentCriticalByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1009:1":1,
            "skill_1009:2":1,
            "skill_1009:3":1,
            "skill_1009:4":2,
            "skill_1009:5":2,
            "skill_1009:6":3,
            "skill_1009:7":3,
            "skill_1009:8":4,
            "skill_1009:9":4,
            "skill_1009:10":5
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getAccuracyFromTalent(param1:int) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentAccuracyByLvl(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         param1 += _loc3_;
         return int(param1);
      }
      
      public static function talentAccuracyByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1006:1":1,
            "skill_1006:2":2,
            "skill_1006:3":3,
            "skill_1006:4":4,
            "skill_1006:5":5,
            "skill_1006:6":6,
            "skill_1006:7":7,
            "skill_1006:8":8,
            "skill_1006:9":9,
            "skill_1006:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getAgilityRateFromTalent(param1:int) : int
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc2_:Array = [{
            "key":"skill_1003:1",
            "value":1
         },{
            "key":"skill_1003:2",
            "value":2
         },{
            "key":"skill_1003:3",
            "value":3
         },{
            "key":"skill_1003:4",
            "value":4
         },{
            "key":"skill_1003:5",
            "value":6
         },{
            "key":"skill_1003:6",
            "value":8
         },{
            "key":"skill_1003:7",
            "value":11
         },{
            "key":"skill_1003:8",
            "value":14
         },{
            "key":"skill_1003:9",
            "value":17
         },{
            "key":"skill_1003:10",
            "value":20
         }];
         if(Character.character_talent_skills == null || Character.character_talent_skills == "")
         {
            return param1;
         }
         var _loc3_:Number = 0;
         var _loc4_:Array = Character.character_talent_skills.indexOf(",") >= 0 ? Character.character_talent_skills.split(",") : [Character.character_talent_skills];
         _loc5_ = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc7_ = String(_loc4_[_loc5_]);
            _loc6_ = 0;
            while(_loc6_ < _loc2_.length)
            {
               if(_loc2_[_loc6_].key == _loc7_)
               {
                  _loc3_ += Number(_loc2_[_loc6_].value);
                  break;
               }
               _loc6_++;
            }
            _loc5_++;
         }
         return param1 + Math.floor(param1 * _loc3_ / 100);
      }
      
      public static function getAgilityFromPassiveTalent(param1:*) : *
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         var _loc2_:Array = [{
            "key":"skill_1119:1",
            "max_hp_count":900,
            "increase_agility":1
         },{
            "key":"skill_1119:2",
            "max_hp_count":860,
            "increase_agility":1
         },{
            "key":"skill_1119:3",
            "max_hp_count":820,
            "increase_agility":1
         },{
            "key":"skill_1119:4",
            "max_hp_count":780,
            "increase_agility":1
         },{
            "key":"skill_1119:5",
            "max_hp_count":740,
            "increase_agility":1
         },{
            "key":"skill_1119:6",
            "max_hp_count":700,
            "increase_agility":1
         },{
            "key":"skill_1119:7",
            "max_hp_count":660,
            "increase_agility":1
         },{
            "key":"skill_1119:8",
            "max_hp_count":620,
            "increase_agility":1
         },{
            "key":"skill_1119:9",
            "max_hp_count":570,
            "increase_agility":1
         },{
            "key":"skill_1119:10",
            "max_hp_count":500,
            "increase_agility":2
         }];
         if(Character.character_talent_skills == null || Character.character_talent_skills == "")
         {
            return param1;
         }
         var _loc3_:Array = Character.character_talent_skills.indexOf(",") >= 0 ? Character.character_talent_skills.split(",") : [Character.character_talent_skills];
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc6_ = String(_loc3_[_loc4_]);
            _loc5_ = 0;
            while(_loc5_ < _loc2_.length)
            {
               if(_loc2_[_loc5_].key == _loc6_)
               {
                  var _loc8_:Number = Number(calculate_stats_with_data("hp"));
                  param1 += Math.round(_loc8_ / _loc2_[_loc5_].max_hp_count) * _loc2_[_loc5_].increase_agility;
                  break;
               }
               _loc5_++;
            }
            _loc4_++;
         }
         return param1;
      }
      
      public static function getPurifyRateFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentPurifyByTalent(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         return param1 + _loc3_;
      }
      
      public static function talentPurifyByTalent(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1061:1":1,
            "skill_1061:2":2,
            "skill_1061:3":3,
            "skill_1061:4":4,
            "skill_1061:5":5,
            "skill_1061:6":6,
            "skill_1061:7":7,
            "skill_1061:8":8,
            "skill_1061:9":9,
            "skill_1061:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getPurifyRateFromTalentByCP(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentPurifyByLvlCP(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         var _loc6_:int = Math.round(calculate_stats_with_data("cp") / _loc3_);
         return param1 + _loc6_;
      }
      
      public static function talentPurifyByLvlCP(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1051:1":1100,
            "skill_1051:2":1050,
            "skill_1051:3":1000,
            "skill_1051:4":950,
            "skill_1051:5":900,
            "skill_1051:6":850,
            "skill_1051:7":800,
            "skill_1051:8":750,
            "skill_1051:9":725,
            "skill_1051:10":700
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getPurifyRateFromTalentByHP(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentPurifyByLvlHP(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         var _loc6_:int = Math.round(calculate_stats_with_data("hp") / _loc3_);
         return param1 + _loc6_;
      }
      
      public static function talentPurifyByLvlHP(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1102:1":1100,
            "skill_1102:2":1075,
            "skill_1102:3":1050,
            "skill_1102:4":1025,
            "skill_1102:5":1000,
            "skill_1102:6":975,
            "skill_1102:7":950,
            "skill_1102:8":900,
            "skill_1102:9":800,
            "skill_1102:10":700
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function getMaximumCPFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentMaxCPByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return int(int(param1) + int(_loc3_));
      }
      
      public static function talentMaxCPByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_1010:1":2,
            "skill_1010:2":4,
            "skill_1010:3":6,
            "skill_1010:4":8,
            "skill_1010:5":10,
            "skill_1010:6":12,
            "skill_1010:7":14,
            "skill_1010:8":16,
            "skill_1010:9":18,
            "skill_1010:10":20,
            "skill_1061:1":1,
            "skill_1061:2":2,
            "skill_1061:3":3,
            "skill_1061:4":4,
            "skill_1061:5":5,
            "skill_1061:6":6,
            "skill_1061:7":7,
            "skill_1061:8":8,
            "skill_1061:9":9,
            "skill_1061:10":10
         };
         if(param1 in _loc3_)
         {
            return Math.floor(param2 * _loc3_[param1] / 100);
         }
         return int(0);
      }
      
      public static function getMaximumHPFixedFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentMaxHPFixedByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return param1 + _loc3_;
      }
      
      public static function talentMaxHPFixedByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_1046:1":100,
            "skill_1046:2":200,
            "skill_1046:3":300,
            "skill_1046:4":400,
            "skill_1046:5":450,
            "skill_1046:6":500,
            "skill_1046:7":550,
            "skill_1046:8":600,
            "skill_1046:9":650,
            "skill_1046:10":800
         };
         if(param1 in _loc3_)
         {
            return _loc3_[param1];
         }
         return int(0);
      }
      
      public static function getMaximumHPByMaxCPFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentMaxHPByMaxCP(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         var _loc6_:* = Math.round(calculate_stats_with_data("cp") * _loc3_ / 100);
         return param1 + _loc6_;
      }
      
      public static function talentMaxHPByMaxCP(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_1052:1":5,
            "skill_1052:2":6,
            "skill_1052:3":6,
            "skill_1052:4":7,
            "skill_1052:5":7,
            "skill_1052:6":8,
            "skill_1052:7":8,
            "skill_1052:8":9,
            "skill_1052:9":9,
            "skill_1052:10":10
         };
         if(param1 in _loc3_)
         {
            return _loc3_[param1];
         }
         return int(0);
      }
      
      public static function getMaximumHPFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentMaxHPByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return int(int(param1) + int(_loc3_));
      }
      
      public static function talentMaxHPByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_1003:1":1,
            "skill_1003:2":2,
            "skill_1003:3":3,
            "skill_1003:4":4,
            "skill_1003:5":5,
            "skill_1003:6":6,
            "skill_1003:7":7,
            "skill_1003:8":8,
            "skill_1003:9":9,
            "skill_1003:10":10
         };
         if(param1 in _loc3_)
         {
            return Math.floor(param2 * _loc3_[param1] / 100);
         }
         return int(0);
      }
      
      public static function getMaximumHPFromSenjutsu(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(Character.character_senjutsu_skills != "")
         {
            if(Character.character_senjutsu_skills.indexOf(",") >= 0)
            {
               _loc4_ = Character.character_senjutsu_skills.split(",");
            }
            else
            {
               _loc4_ = [Character.character_senjutsu_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += senjutsuMaxHPByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return int(int(param1) + int(_loc3_));
      }
      
      public static function senjutsuMaxHPByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_3001:1":5,
            "skill_3001:2":5,
            "skill_3001:3":6,
            "skill_3001:4":6,
            "skill_3001:5":7,
            "skill_3001:6":8,
            "skill_3001:7":9,
            "skill_3001:8":10,
            "skill_3001:9":11,
            "skill_3001:10":12
         };
         if(param1 in _loc3_)
         {
            return Math.floor(param2 * _loc3_[param1] / 100);
         }
         return int(0);
      }
      
      public static function getHealPrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentHealPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentHealPrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1048:1":4,
            "skill_1048:2":8,
            "skill_1048:3":12,
            "skill_1048:4":16,
            "skill_1048:5":20,
            "skill_1048:6":24,
            "skill_1048:7":28,
            "skill_1048:8":32,
            "skill_1048:9":36,
            "skill_1048:10":40
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getHealTurnPrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentHealTurnPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentHealTurnPrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1046:1":20,
            "skill_1046:2":40,
            "skill_1046:3":60,
            "skill_1046:4":80,
            "skill_1046:5":100,
            "skill_1046:6":120,
            "skill_1046:7":140,
            "skill_1046:8":160,
            "skill_1046:9":180,
            "skill_1046:10":200
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function getMaxHpFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(Character.character_talent_skills != "")
         {
            if(Character.character_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = Character.character_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [Character.character_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += talentMaxHpByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function talentMaxHpByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1046:1":100,
            "skill_1046:2":200,
            "skill_1046:3":300,
            "skill_1046:4":400,
            "skill_1046:5":450,
            "skill_1046:6":500,
            "skill_1046:7":550,
            "skill_1046:8":600,
            "skill_1046:9":650,
            "skill_1046:10":800
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public static function checkIncreaseDodge(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "dodge_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "dodge_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "dodge_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkDecreaseDodge(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "dodge_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "dodge_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "dodge_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkIncreasePurify(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "purify_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "purify_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "purify_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public static function checkDecreasePurify(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "purify_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "purify_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "purify_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public static function formatNumber(param1:*) : *
      {
         var _loc2_:* = ["","K","M"];
         var _loc3_:* = 0;
         while(param1 >= 1000)
         {
            param1 /= 1000;
            _loc3_++;
         }
         return Math.round(param1) + _loc2_[_loc3_];
      }
      
      public static function calculate_pet_xp(param1:int) : *
      {
         var _loc2_:Array = [0,28,61,99,142,192,249,315,389,473,569,676,798,935,1088,1261,1455,1671,1914,2184,2487,2823,3198,3616,4080,4596,5196,5805,6510,7291,8156,9114,10173,11345,12640,14071,15651,17395,19319,21440,23780,27733,30696,33471,36193,39579,42140,46342,49634,53379,56695,59936,66622,70841,74605,79734,86755,90227,95427,103740,110291,125307,145705,174070,211985,259748,314393,377280,447571,526381,612222,705963,806478,912730,1026380,1144886,1269847,1402425,1538415,1683103,1831845,2049957,2372858,2695758,3018659,3541560,4057490,4639279,5221067,5902856,6184644,7297879,8611498,10161568,11990650,14148967,65910291,81728761,101343664,125666144,155826018];
         return param1 >= 1 && param1 <= 100 ? Number(_loc2_[param1]) : Number(99999999999);
      }
      
      public function calculate_stats(param1:String) : *
      {
         var _loc2_:Number = Number(NaN);
         if(param1 == "hp")
         {
            return 60 + int(Character.character_lvl) * 40 + Character.atrrib_earth * 30;
         }
         if(param1 == "cp")
         {
            return Number(60 + int(Character.character_lvl) * 40 + Character.atrrib_water * 30);
         }
         if(param1 == "agility")
         {
            return Number(9 + int(Character.character_lvl) + Character.atrrib_wind);
         }
         if(param1 == "critical")
         {
            _loc2_ = 5 + Character.atrrib_lightning * 0.4;
            return _loc2_.toFixed(1);
         }
         if(param1 == "dodge")
         {
            _loc2_ = 5 + Character.atrrib_wind * 0.4;
            return _loc2_.toFixed(1);
         }
         if(param1 == "purify")
         {
            _loc2_ = 0 + Character.atrrib_water * 0.4;
            return _loc2_.toFixed(1);
         }
      }
      
      public function calculate_xp(param1:int) : *
      {
         var _loc2_:Array = [0,15,304,493,711,961,1247,1574,1945,2366,2843,3382,3989,4673,5542,6306,7273,8537,9569,10922,12433,14117,15992,18080,20401,22981,25845,29024,32548,36454,40780,45569,50867,56725,63201,70354,78254,86973,96593,107202,118899,131790,145991,161632,178850,197801,218652,241587,266806,294530,325000,358478,395253,435640,479982,528656,582073,640648,704980,775497,858822,973598,1030523,1132364,1243956,1366211,1500266,1646789,1807388,1983211,2175702,3857490,5539279,7221067,8902856,10584644,34958287,38667739,42377192,46086644,49796096,69149957,73172858,77195758,81218659,85241560,118206898,130658489,143202210,155837542,168563974,586602629,686931906,811340210,965606507,1156896715,4164828174,5067207611,6240300880,7765322130,9747849755];
         return param1 >= 1 && param1 <= 100 ? int(_loc2_[param1]) : int(99999999999);
      }
   }
}

