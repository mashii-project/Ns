package ninjasaga.data
{
   import com.utils.NumberUtil;
   import ninjasaga.Central;
   
   public final class Formula
   {
      
      public function Formula()
      {
         super();
      }
      
      public static function calcDamage(param1:Object) : int
      {
         var _loc2_:Number = Number(param1.damage);
         return randomizeValue(_loc2_);
      }
      
      public static function randomizeValue(param1:int) : int
      {
         var _loc2_:Number = 0.2;
         var _loc3_:Number = param1 - param1 * _loc2_;
         var _loc4_:Number = param1 + param1 * _loc2_;
         return Math.round(NumberUtil.randomNumber(_loc3_,_loc4_));
      }
      
      public static function calcAgility(param1:*, param2:Array = null) : int
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:int = int(param1.getData(DBCharacterData.AGILITY)) + int((param1.getData(DBCharacterData.LEVEL) - 1) * Data.LEVEL_INC_AGILITY) + int(param1.getData(DBCharacterData.WIND));
         var _loc11_:Object = param1.getBattleBuff();
         if(_loc11_[BattleData.EFFECT_AGILITY_BONUS])
         {
            if(_loc11_[BattleData.EFFECT_AGILITY_BONUS].duration > 0)
            {
               _loc10_ += int(_loc11_[BattleData.EFFECT_AGILITY_BONUS].amount);
            }
         }
         var _loc12_:String = param1.getBackItem();
         if(_loc12_ == "back238" || _loc12_ == "back361")
         {
            _loc10_ += 1;
         }
         var _loc13_:int = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc3_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc3_)
            {
               _loc4_ = 0;
               for(; _loc4_ < _loc3_.length; _loc4_++)
               {
                  _loc5_ = int(_loc3_[_loc4_].skill_id);
                  _loc6_ = int(_loc3_[_loc4_].level);
                  _loc7_ = 0;
                  while(_loc7_ < param2.length)
                  {
                     if(param2[_loc7_].skill_id == String("skill" + _loc5_) && param2[_loc7_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc8_ = param2[_loc7_].effect;
                        _loc9_ = 0;
                        while(_loc9_ < _loc8_.length)
                        {
                           if(_loc8_[_loc9_].skill_level == _loc6_)
                           {
                              if(_loc8_[_loc9_].effect_type_1 == BloodlineData.EFFECT_SPEED)
                              {
                                 _loc13_ += Math.round(_loc8_[_loc9_].effect_amount_1 / 100 * _loc10_);
                              }
                              if(_loc8_[_loc9_].effect_type_2 == BloodlineData.EFFECT_SPEED)
                              {
                                 _loc13_ += Math.round(_loc8_[_loc9_].effect_amount_2 / 100 * _loc10_);
                              }
                              if(_loc8_[_loc9_].effect_type_3 == BloodlineData.EFFECT_SPEED)
                              {
                                 _loc13_ += Math.round(_loc8_[_loc9_].effect_amount_3 / 100 * _loc10_);
                              }
                           }
                           _loc9_++;
                        }
                        break;
                     }
                     _loc7_++;
                  }
               }
            }
         }
         return _loc10_ + _loc13_;
      }
      
      public static function calcCritical(param1:*, param2:Array = null) : Number
      {
         var _loc3_:String = null;
         var _loc4_:Number = NaN;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:Number = Central.main.coreData.BASE_CRITICAL_CHANCE + Number(int(param1.getData(DBCharacterData.LIGHTNING)) * 4 / 1000);
         var _loc13_:Object = param1.getBattleBuff();
         if(_loc13_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS])
         {
            if(_loc13_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS].duration > 0)
            {
               _loc12_ += Number(int(_loc13_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS].amount) / 100);
            }
         }
         if(_loc13_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON])
         {
            if(_loc13_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON].duration > 0)
            {
               _loc12_ += int(_loc13_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON].amount) / 100;
            }
         }
         if(_loc13_[BattleData.EFFECT_FRENZY])
         {
            if(_loc13_[BattleData.EFFECT_FRENZY].duration > 0)
            {
               _loc12_ += 0.2;
            }
         }
         if(_loc13_[BattleData.EFFECT_BUNNY_FRENZY])
         {
            if(_loc13_[BattleData.EFFECT_BUNNY_FRENZY].duration > 0)
            {
               _loc12_ += 0.25;
            }
         }
         if(_loc13_[BattleData.EFFECT_THUNDERSTORM_MODE])
         {
            if(_loc13_[BattleData.EFFECT_THUNDERSTORM_MODE].duration > 0)
            {
               _loc12_ += Number(int(_loc13_[BattleData.EFFECT_THUNDERSTORM_MODE].amount) / 100);
            }
         }
         var _loc14_:Object = param1.getBattleDebuff();
         if(_loc14_[BattleData.EFFECT_DARK_CURSE])
         {
            if(_loc14_[BattleData.EFFECT_DARK_CURSE].duration > 0)
            {
               _loc12_ -= 0.1;
            }
         }
         if(Boolean(_loc13_[BattleData.EFFECT_PET_ENERGIZE]) && _loc13_[BattleData.EFFECT_PET_ENERGIZE].duration > 0)
         {
            _loc12_ += _loc13_[BattleData.EFFECT_PET_ENERGIZE].amount / 100;
         }
         if(Boolean(_loc14_[BattleData.EFFECT_PET_DISORIENTED]) && _loc14_[BattleData.EFFECT_PET_DISORIENTED].duration > 0)
         {
            _loc12_ -= _loc14_[BattleData.EFFECT_PET_DISORIENTED].amount / 100;
         }
         if(Boolean(_loc14_[BattleData.EFFECT_DECREASE_CRITICAL_CHANCE]) && _loc14_[BattleData.EFFECT_DECREASE_CRITICAL_CHANCE].duration > 0)
         {
            _loc12_ -= _loc14_[BattleData.EFFECT_DECREASE_CRITICAL_CHANCE].amount / 100;
         }
         var _loc15_:Number = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc5_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc5_)
            {
               _loc6_ = 0;
               for(; _loc6_ < _loc5_.length; _loc6_++)
               {
                  _loc7_ = int(_loc5_[_loc6_].skill_id);
                  _loc8_ = int(_loc5_[_loc6_].level);
                  _loc9_ = 0;
                  while(_loc9_ < param2.length)
                  {
                     if(param2[_loc9_].skill_id == String("skill" + _loc7_) && param2[_loc9_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc10_ = param2[_loc9_].effect;
                        _loc11_ = 0;
                        while(_loc11_ < _loc10_.length)
                        {
                           if(_loc10_[_loc11_].skill_level == _loc8_)
                           {
                              if(_loc10_[_loc11_].effect_type_1 == BloodlineData.EFFECT_CRITICAL)
                              {
                                 _loc15_ += Number(_loc10_[_loc11_].effect_amount_1) / 100;
                              }
                              if(_loc10_[_loc11_].effect_type_2 == BloodlineData.EFFECT_CRITICAL)
                              {
                                 _loc15_ += Number(_loc10_[_loc11_].effect_amount_2) / 100;
                              }
                              if(_loc10_[_loc11_].effect_type_3 == BloodlineData.EFFECT_CRITICAL)
                              {
                                 _loc15_ += Number(_loc10_[_loc11_].effect_amount_3) / 100;
                              }
                           }
                           _loc11_++;
                        }
                        break;
                     }
                     _loc9_++;
                  }
               }
            }
         }
         var _loc16_:Number = 0;
         var _loc17_:String = "";
         var _loc18_:Array = [];
         for(_loc3_ in _loc13_)
         {
            _loc18_ = [];
            _loc17_ = "";
            if(!_loc13_[_loc3_])
            {
               continue;
            }
            if(!(_loc13_[_loc3_].duration > 0 && _loc13_[_loc3_].duration < BloodlineData.PASSIVE_BUFF_IDENTIFIER))
            {
               continue;
            }
            _loc18_ = _loc3_.split(".");
            if(_loc18_)
            {
               _loc17_ = _loc18_[0];
            }
            if(!(Boolean(_loc17_) && Boolean(_loc13_[_loc3_].chancetoeffect) && _loc13_[_loc3_].chancetoeffect > 0))
            {
               continue;
            }
            _loc4_ = NumberUtil.getRandom();
            if(_loc4_ > _loc13_[_loc3_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc17_)
            {
               case BloodlineData.EFFECT_CRITICAL:
                  _loc16_ += Number(_loc13_[_loc3_].amount) / 100;
            }
         }
         for(_loc3_ in _loc14_)
         {
            _loc18_ = [];
            _loc17_ = "";
            if(!_loc14_[_loc3_])
            {
               continue;
            }
            if(!(_loc14_[_loc3_].duration > 0 && _loc14_[_loc3_].duration < BloodlineData.PASSIVE_DEBUFF_IDENTIFIER))
            {
               continue;
            }
            _loc18_ = _loc3_.split(".");
            if(_loc18_)
            {
               _loc17_ = _loc18_[0];
            }
            if(!(Boolean(_loc17_) && Boolean(_loc14_[_loc3_].chancetoeffect) && _loc14_[_loc3_].chancetoeffect > 0))
            {
               continue;
            }
            _loc4_ = NumberUtil.getRandom();
            if(_loc4_ > _loc14_[_loc3_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc17_)
            {
               case BloodlineData.EFFECT_CRITICAL:
                  _loc16_ += Number(_loc14_[_loc3_].amount) / 100;
            }
         }
         _loc12_ = _loc12_ + _loc15_ + _loc16_;
         _loc12_ = Number(_loc12_.toFixed(3));
         if(_loc12_ < 0)
         {
            _loc12_ = 0;
         }
         return _loc12_;
      }
      
      public static function calcDodge(param1:*, param2:Array = null) : Number
      {
         var _loc3_:String = null;
         var _loc4_:Number = NaN;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:Number = Central.main.coreData.BASE_DODGE_CHANCE + Number(int(param1.getData(DBCharacterData.WIND)) * 4 / 1000);
         var _loc13_:Object = param1.getBattleBuff();
         if(_loc13_[BattleData.EFFECT_DODGE_BONUS])
         {
            if(_loc13_[BattleData.EFFECT_DODGE_BONUS].duration > 0)
            {
               _loc12_ += Number(int(_loc13_[BattleData.EFFECT_DODGE_BONUS].amount) / 100);
            }
         }
         if(_loc13_[BattleData.EFFECT_PET_DODGE_BONUS])
         {
            if(_loc13_[BattleData.EFFECT_PET_DODGE_BONUS].duration > 0)
            {
               _loc12_ += Number(int(_loc13_[BattleData.EFFECT_PET_DODGE_BONUS].amount) / 100);
            }
         }
         var _loc14_:int = 0;
         while(_loc14_ < BattleData.WIND_PEACE_ARR.length)
         {
            if(_loc13_[BattleData.WIND_PEACE_ARR[_loc14_]])
            {
               if(_loc13_[BattleData.WIND_PEACE_ARR[_loc14_]].duration > 0)
               {
                  _loc12_ += Number(int(_loc13_[BattleData.WIND_PEACE_ARR[_loc14_]].amount) / 100);
               }
            }
            _loc14_++;
         }
         var _loc15_:Object = param1.getBattleDebuff();
         if(_loc15_[BattleData.EFFECT_DARK_CURSE])
         {
            if(_loc15_[BattleData.EFFECT_DARK_CURSE].duration > 0)
            {
               _loc12_ -= 0.1;
            }
         }
         if(_loc15_[BattleData.SKILL_236])
         {
            if(_loc15_[BattleData.SKILL_236].duration > 0)
            {
               _loc12_ -= Number(int(_loc15_[BattleData.SKILL_236].amount) / 100);
            }
         }
         if(Boolean(_loc13_[BattleData.EFFECT_PET_ENERGIZE]) && _loc13_[BattleData.EFFECT_PET_ENERGIZE].duration > 0)
         {
            _loc12_ += _loc13_[BattleData.EFFECT_PET_ENERGIZE].amount / 100;
         }
         if(Boolean(_loc15_[BattleData.EFFECT_PET_DISORIENTED]) && _loc15_[BattleData.EFFECT_PET_DISORIENTED].duration > 0)
         {
            _loc12_ -= _loc15_[BattleData.EFFECT_PET_DISORIENTED].amount / 100;
         }
         var _loc16_:Number = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc5_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc5_)
            {
               _loc6_ = 0;
               for(; _loc6_ < _loc5_.length; _loc6_++)
               {
                  _loc7_ = int(_loc5_[_loc6_].skill_id);
                  _loc8_ = int(_loc5_[_loc6_].level);
                  _loc9_ = 0;
                  while(_loc9_ < param2.length)
                  {
                     if(param2[_loc9_].skill_id == String("skill" + _loc7_) && param2[_loc9_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc10_ = param2[_loc9_].effect;
                        _loc11_ = 0;
                        while(_loc11_ < _loc10_.length)
                        {
                           if(_loc10_[_loc11_].skill_level == _loc8_)
                           {
                              if(_loc10_[_loc11_].effect_type_1 == BloodlineData.EFFECT_DODGE)
                              {
                                 _loc16_ += Number(_loc10_[_loc11_].effect_amount_1) / 100;
                              }
                              if(_loc10_[_loc11_].effect_type_2 == BloodlineData.EFFECT_DODGE)
                              {
                                 _loc16_ += Number(_loc10_[_loc11_].effect_amount_2) / 100;
                              }
                              if(_loc10_[_loc11_].effect_type_3 == BloodlineData.EFFECT_DODGE)
                              {
                                 _loc16_ += Number(_loc10_[_loc11_].effect_amount_3) / 100;
                              }
                           }
                           _loc11_++;
                        }
                        break;
                     }
                     _loc9_++;
                  }
               }
            }
         }
         var _loc17_:Number = 0;
         var _loc18_:String = "";
         var _loc19_:Array = [];
         for(_loc3_ in _loc13_)
         {
            _loc19_ = [];
            _loc18_ = "";
            if(!_loc13_[_loc3_])
            {
               continue;
            }
            if(!(_loc13_[_loc3_].duration > 0 && _loc13_[_loc3_].duration < BloodlineData.PASSIVE_BUFF_IDENTIFIER))
            {
               continue;
            }
            _loc19_ = _loc3_.split(".");
            if(_loc19_)
            {
               _loc18_ = _loc19_[0];
            }
            if(!(Boolean(_loc18_) && Boolean(_loc13_[_loc3_].chancetoeffect) && _loc13_[_loc3_].chancetoeffect > 0))
            {
               continue;
            }
            _loc4_ = NumberUtil.getRandom();
            if(_loc4_ > _loc13_[_loc3_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc18_)
            {
               case BloodlineData.EFFECT_DODGE:
                  _loc17_ += Number(_loc13_[_loc3_].amount) / 100;
                  break;
               case BloodlineData.EFFECT_CAPTURE:
                  _loc17_ += Number(_loc13_[_loc3_].amount) / 100;
            }
         }
         for(_loc3_ in _loc15_)
         {
            _loc19_ = [];
            _loc18_ = "";
            if(!_loc15_[_loc3_])
            {
               continue;
            }
            if(!(_loc15_[_loc3_].duration > 0 && _loc15_[_loc3_].duration < BloodlineData.PASSIVE_DEBUFF_IDENTIFIER))
            {
               continue;
            }
            _loc19_ = _loc3_.split(".");
            if(_loc19_)
            {
               _loc18_ = _loc19_[0];
            }
            if(!(Boolean(_loc18_) && Boolean(_loc15_[_loc3_].chancetoeffect) && _loc15_[_loc3_].chancetoeffect > 0))
            {
               continue;
            }
            _loc4_ = NumberUtil.getRandom();
            if(_loc4_ > _loc15_[_loc3_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc18_)
            {
               case BloodlineData.EFFECT_DODGE:
                  _loc17_ += Number(_loc15_[_loc3_].amount) / 100;
                  break;
               case BloodlineData.EFFECT_CAPTURE:
                  _loc17_ += Number(_loc15_[_loc3_].amount) / 100;
            }
         }
         _loc12_ = _loc12_ + _loc16_ + _loc17_;
         _loc12_ = Number(_loc12_.toFixed(3));
         if(_loc12_ < 0)
         {
            _loc12_ = 0;
         }
         return _loc12_;
      }
      
      public static function calcHP(param1:*, param2:Array = null) : uint
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Object = null;
         var _loc8_:Number = NaN;
         var _loc9_:Object = null;
         var _loc10_:Number = NaN;
         var _loc11_:Array = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Array = null;
         var _loc16_:int = 0;
         var _loc17_:uint = 30;
         var _loc18_:int = Math.round(param1.getData(DBCharacterData.MAX_HP)) + Math.round((param1.getData(DBCharacterData.LEVEL) - 1) * Data.LEVEL_INC_HP) + Math.round(param1.getData(DBCharacterData.EARTH) * _loc17_);
         var _loc19_:Object = param1.getClanEffect();
         if(_loc19_)
         {
            if(_loc19_[ClanData.CLAN_HP_BONUS])
            {
               _loc6_ = int(_loc19_[ClanData.CLAN_HP_BONUS].amount) / 100;
               _loc18_ += Math.round(_loc18_ * _loc6_);
            }
         }
         var _loc20_:Array = ["wpn834","wpn835","wpn836","wpn837","wpn838","wpn879","wpn880","wpn881","wpn882","wpn883"];
         if(_loc20_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc7_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            _loc3_ = {};
            if(_loc7_ != null)
            {
               if(_loc7_.effect.length > 0)
               {
                  _loc4_ = 0;
                  for(; _loc4_ < _loc7_.effect.length; _loc4_++)
                  {
                     _loc3_ = _loc7_.effect[_loc4_];
                     _loc8_ = _loc3_.chance / 100;
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ > _loc8_)
                     {
                        continue;
                     }
                     switch(_loc3_.type)
                     {
                        case BattleData.EFFECT_MAX_HP:
                           _loc18_ += _loc3_.amount;
                     }
                  }
               }
            }
         }
         var _loc21_:Array = ["back8","back200","back279","back290","back356","back360","back359","back363","back365","back367","back369","back370","back376"];
         if(_loc21_.indexOf(param1.getBackItem()) >= 0)
         {
            _loc9_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            _loc3_ = {};
            if(_loc9_ != null)
            {
               if(_loc9_.effect.length > 0)
               {
                  _loc4_ = 0;
                  for(; _loc4_ < _loc9_.effect.length; _loc4_++)
                  {
                     _loc3_ = _loc9_.effect[_loc4_];
                     _loc10_ = _loc3_.chance / 100;
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ > _loc10_)
                     {
                        continue;
                     }
                     switch(_loc3_.type)
                     {
                        case BattleData.EFFECT_MAX_HP_PRESENT:
                           _loc18_ = Math.round(_loc18_ * (1 + _loc3_.amount / 100));
                     }
                  }
               }
            }
         }
         var _loc22_:int = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc11_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc11_)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc11_.length)
               {
                  _loc12_ = int(_loc11_[_loc4_].skill_id);
                  _loc13_ = int(_loc11_[_loc4_].level);
                  _loc14_ = 0;
                  while(_loc14_ < param2.length)
                  {
                     if(param2[_loc14_].skill_id == String("skill" + _loc12_) && param2[_loc14_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc15_ = param2[_loc14_].effect;
                        _loc16_ = 0;
                        while(_loc16_ < _loc15_.length)
                        {
                           if(_loc15_[_loc16_].skill_level == _loc13_)
                           {
                              if(_loc15_[_loc16_].effect_type_1 == BloodlineData.EFFECT_MAX_HP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_1 / 100 * _loc18_);
                              }
                              if(_loc15_[_loc16_].effect_type_2 == BloodlineData.EFFECT_MAX_HP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_2 / 100 * _loc18_);
                              }
                              if(_loc15_[_loc16_].effect_type_3 == BloodlineData.EFFECT_MAX_HP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_3 / 100 * _loc18_);
                              }
                           }
                           _loc16_++;
                        }
                     }
                     _loc14_++;
                  }
                  _loc4_++;
               }
            }
         }
         return _loc18_ + _loc22_;
      }
      
      public static function calcCP(param1:*, param2:Array = null) : uint
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Object = null;
         var _loc8_:Number = NaN;
         var _loc9_:Object = null;
         var _loc10_:Number = NaN;
         var _loc11_:Array = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Array = null;
         var _loc16_:int = 0;
         var _loc17_:uint = 30;
         var _loc18_:int = Math.round(param1.getData(DBCharacterData.MAX_CP)) + Math.round((param1.getData(DBCharacterData.LEVEL) - 1) * Data.LEVEL_INC_CP) + Math.round(param1.getData(DBCharacterData.WATER) * _loc17_);
         var _loc19_:Object = param1.getClanEffect();
         if(_loc19_)
         {
            if(_loc19_[ClanData.CLAN_CP_BONUS])
            {
               _loc6_ = int(_loc19_[ClanData.CLAN_CP_BONUS].amount) / 100;
               _loc18_ += Math.round(_loc18_ * _loc6_);
            }
         }
         var _loc20_:Array = ["wpn842","wpn843","wpn844","wpn845","wpn846","wpn879","wpn880","wpn881","wpn882","wpn883"];
         if(_loc20_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc7_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            _loc3_ = {};
            if(_loc7_ != null)
            {
               if(_loc7_.effect.length > 0)
               {
                  _loc4_ = 0;
                  for(; _loc4_ < _loc7_.effect.length; _loc4_++)
                  {
                     _loc3_ = _loc7_.effect[_loc4_];
                     _loc8_ = _loc3_.chance / 100;
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ > _loc8_)
                     {
                        continue;
                     }
                     switch(_loc3_.type)
                     {
                        case BattleData.EFFECT_MAX_CP:
                           _loc18_ += _loc3_.amount;
                     }
                  }
               }
            }
         }
         var _loc21_:Array = ["back279","back356","back360","back358","back363","back367","back372","back376","back381"];
         if(_loc21_.indexOf(param1.getBackItem()) >= 0)
         {
            _loc9_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            _loc3_ = {};
            if(_loc9_ != null)
            {
               if(_loc9_.effect.length > 0)
               {
                  _loc4_ = 0;
                  for(; _loc4_ < _loc9_.effect.length; _loc4_++)
                  {
                     _loc3_ = _loc9_.effect[_loc4_];
                     _loc10_ = _loc3_.chance / 100;
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ > _loc10_)
                     {
                        continue;
                     }
                     switch(_loc3_.type)
                     {
                        case BattleData.EFFECT_MAX_CP_PRESENT:
                           _loc18_ = Math.round(_loc18_ * (1 + _loc3_.amount / 100));
                     }
                  }
               }
            }
         }
         var _loc22_:int = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc11_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc11_)
            {
               _loc4_ = 0;
               for(; _loc4_ < _loc11_.length; _loc4_++)
               {
                  _loc12_ = int(_loc11_[_loc4_].skill_id);
                  _loc13_ = int(_loc11_[_loc4_].level);
                  _loc14_ = 0;
                  while(_loc14_ < param2.length)
                  {
                     if(param2[_loc14_].skill_id == String("skill" + _loc12_) && param2[_loc14_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc15_ = param2[_loc14_].effect;
                        _loc16_ = 0;
                        while(_loc16_ < _loc15_.length)
                        {
                           if(_loc15_[_loc16_].skill_level == _loc13_)
                           {
                              if(_loc15_[_loc16_].effect_type_1 == BloodlineData.EFFECT_MAX_CP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_1 / 100 * _loc18_);
                              }
                              if(_loc15_[_loc16_].effect_type_2 == BloodlineData.EFFECT_MAX_CP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_2 / 100 * _loc18_);
                              }
                              if(_loc15_[_loc16_].effect_type_3 == BloodlineData.EFFECT_MAX_CP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_3 / 100 * _loc18_);
                              }
                           }
                           _loc16_++;
                        }
                        break;
                     }
                     _loc14_++;
                  }
               }
            }
         }
         return _loc18_ + _loc22_;
      }
      
      public static function getXpByLv(param1:uint) : uint
      {
         var _loc2_:uint = 130;
         var _loc3_:uint = 50;
         var _loc4_:uint = 50;
         var _loc5_:uint = 0;
         var _loc6_:uint = 1;
         while(_loc6_ < param1)
         {
            _loc5_ += Math.round(_loc6_ * _loc2_ * Math.pow(_loc3_,_loc6_ / _loc4_));
            _loc6_++;
         }
         if(_loc5_ < 0)
         {
            _loc5_ = 0;
         }
         return _loc5_;
      }
      
      public static function getLvByXp(param1:uint) : uint
      {
         var _loc2_:uint = 130;
         var _loc3_:uint = 50;
         var _loc4_:uint = 50;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         while(_loc5_ <= param1)
         {
            _loc6_++;
            _loc5_ += Math.round(_loc6_ * _loc2_ * Math.pow(_loc3_,_loc6_ / _loc4_));
         }
         return _loc6_;
      }
      
      public static function getPetXpByLv(param1:uint) : uint
      {
         var _loc2_:uint = 130;
         var _loc3_:uint = 50;
         var _loc4_:uint = 50;
         var _loc5_:uint = 0;
         var _loc6_:uint = 1;
         while(_loc6_ < param1)
         {
            _loc5_ += Math.round(_loc6_ * _loc2_ * Math.pow(_loc3_,_loc6_ / _loc4_) * 0.2);
            _loc6_++;
         }
         if(_loc5_ < 0)
         {
            _loc5_ = 0;
         }
         return _loc5_;
      }
      
      public static function getPetLvByXp(param1:uint) : uint
      {
         var _loc2_:uint = 130;
         var _loc3_:uint = 50;
         var _loc4_:uint = 50;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         while(_loc5_ <= param1)
         {
            _loc6_++;
            _loc5_ += Math.round(_loc6_ * _loc2_ * Math.pow(_loc3_,_loc6_ / _loc4_) * 0.2);
         }
         return _loc6_;
      }
      
      public static function calcXpPenalty(param1:int, param2:int) : int
      {
         var _loc3_:int = 0;
         return param2;
      }
   }
}

