package ninjasaga.data
{
   import com.utils.NumberUtil;
   import com.utils.Out;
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
      
      public static function calcAgility(param1:*, param2:Array = null, param3:Array = null) : int
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:Array = null;
         var _loc14_:int = 0;
         var _loc15_:Array = null;
         var _loc16_:int = int(param1.getData(DBCharacterData.AGILITY)) + int((param1.getData(DBCharacterData.LEVEL) - 1) * Data.LEVEL_INC_AGILITY) + int(param1.getData(DBCharacterData.WIND));
         var _loc17_:Object = param1.getBattleBuff();
         if(_loc17_[BattleData.EFFECT_AGILITY_BONUS])
         {
            if(_loc17_[BattleData.EFFECT_AGILITY_BONUS].duration > 0)
            {
               _loc16_ += int(_loc17_[BattleData.EFFECT_AGILITY_BONUS].amount);
            }
         }
         if(param1.getBackItem())
         {
            _loc5_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            if(_loc5_)
            {
               for each(_loc4_ in _loc5_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case "effect_agility":
                        _loc16_ += _loc4_.amount;
                  }
               }
            }
         }
         if(param1.getWeapon())
         {
            _loc6_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            if(_loc6_)
            {
               for each(_loc4_ in _loc6_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case "effect_agility":
                        _loc16_ += _loc4_.amount;
                  }
               }
            }
         }
         if(param1.getAccessory())
         {
            _loc7_ = Central.main.ACCESSORY_DATA.find(param1.getAccessory());
            if(_loc7_)
            {
               for each(_loc4_ in _loc7_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case "effect_agility":
                        _loc16_ += _loc4_.amount;
                  }
               }
            }
         }
         var _loc18_:int = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc8_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc8_)
            {
               _loc9_ = 0;
               for(; _loc9_ < _loc8_.length; _loc9_++)
               {
                  _loc10_ = int(_loc8_[_loc9_].skill_id);
                  _loc11_ = int(_loc8_[_loc9_].level);
                  _loc12_ = 0;
                  while(_loc12_ < param2.length)
                  {
                     if(param2[_loc12_].skill_id == String("skill" + _loc10_) && param2[_loc12_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc13_ = param2[_loc12_].effect;
                        _loc14_ = 0;
                        while(_loc14_ < _loc13_.length)
                        {
                           if(_loc13_[_loc14_].skill_level == _loc11_)
                           {
                              if(_loc13_[_loc14_].effect_type_1 == BloodlineData.EFFECT_SPEED)
                              {
                                 _loc18_ += Math.round(_loc13_[_loc14_].effect_amount_1 / 100 * _loc16_);
                              }
                              if(_loc13_[_loc14_].effect_type_2 == BloodlineData.EFFECT_SPEED)
                              {
                                 _loc18_ += Math.round(_loc13_[_loc14_].effect_amount_2 / 100 * _loc16_);
                              }
                              if(_loc13_[_loc14_].effect_type_3 == BloodlineData.EFFECT_SPEED)
                              {
                                 _loc18_ += Math.round(_loc13_[_loc14_].effect_amount_3 / 100 * _loc16_);
                              }
                           }
                           _loc14_++;
                        }
                        break;
                     }
                     _loc12_++;
                  }
               }
            }
         }
         var _loc19_:int = 0;
         if(Boolean(param3) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc15_ = param1.getData(DBCharacterData.SENJUTSU_SKILL);
            if(_loc15_)
            {
               _loc9_ = 0;
               for(; _loc9_ < _loc15_.length; _loc9_++)
               {
                  _loc10_ = int(_loc15_[_loc9_].skill_id);
                  _loc11_ = int(_loc15_[_loc9_].level);
                  _loc12_ = 0;
                  while(_loc12_ < param3.length)
                  {
                     if(param3[_loc12_].skill_id == String("skill" + _loc10_) && param3[_loc12_].senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc13_ = param3[_loc12_].effect;
                        _loc14_ = 0;
                        while(_loc14_ < _loc13_.length)
                        {
                           if(_loc13_[_loc14_].skill_level == _loc11_)
                           {
                           }
                           _loc14_++;
                        }
                        break;
                     }
                     _loc12_++;
                  }
               }
            }
         }
         return _loc16_ + _loc18_ + _loc19_;
      }
      
      public static function calcCritical(param1:*, param2:Array = null, param3:Array = null) : Number
      {
         var _loc4_:String = null;
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         var _loc13_:int = 0;
         var _loc14_:Array = null;
         var _loc15_:Number = Central.main.coreData.BASE_CRITICAL_CHANCE + Number(int(param1.getData(DBCharacterData.LIGHTNING)) * 4 / 1000);
         var _loc16_:Object = param1.getBattleBuff();
         if(_loc16_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS])
         {
            if(_loc16_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS].duration > 0)
            {
               _loc15_ += Number(int(_loc16_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS].amount) / 100);
            }
         }
         if(_loc16_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON])
         {
            if(_loc16_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON].duration > 0)
            {
               _loc15_ += int(_loc16_[BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON].amount) / 100;
            }
         }
         if(_loc16_[BattleData.EFFECT_FRENZY])
         {
            if(_loc16_[BattleData.EFFECT_FRENZY].duration > 0)
            {
               _loc15_ += 0.2;
            }
         }
         if(_loc16_[BattleData.EFFECT_BUNNY_FRENZY])
         {
            if(_loc16_[BattleData.EFFECT_BUNNY_FRENZY].duration > 0)
            {
               _loc15_ += 0.25;
            }
         }
         if(_loc16_[BattleData.EFFECT_BATTLE_BUNNY_FRENZY])
         {
            if(_loc16_[BattleData.EFFECT_BATTLE_BUNNY_FRENZY].duration > 0)
            {
               _loc15_ += 0.25;
            }
         }
         if(_loc16_[BattleData.EFFECT_THUNDERSTORM_MODE])
         {
            if(_loc16_[BattleData.EFFECT_THUNDERSTORM_MODE].duration > 0)
            {
               _loc15_ += Number(int(_loc16_[BattleData.EFFECT_THUNDERSTORM_MODE].amount) / 100);
            }
         }
         var _loc17_:Object = param1.getBattleDebuff();
         if(_loc17_[BattleData.EFFECT_DARK_CURSE])
         {
            if(_loc17_[BattleData.EFFECT_DARK_CURSE].duration > 0)
            {
               _loc15_ -= 0.1;
            }
         }
         if(Boolean(_loc16_[BattleData.EFFECT_PET_ENERGIZE]) && _loc16_[BattleData.EFFECT_PET_ENERGIZE].duration > 0)
         {
            _loc15_ += _loc16_[BattleData.EFFECT_PET_ENERGIZE].amount / 100;
         }
         if(Boolean(_loc17_[BattleData.EFFECT_PET_DISORIENTED]) && _loc17_[BattleData.EFFECT_PET_DISORIENTED].duration > 0)
         {
            _loc15_ -= _loc17_[BattleData.EFFECT_PET_DISORIENTED].amount / 100;
         }
         if(Boolean(_loc17_[BattleData.EFFECT_DECREASE_CRITICAL_CHANCE]) && _loc17_[BattleData.EFFECT_DECREASE_CRITICAL_CHANCE].duration > 0)
         {
            _loc15_ -= _loc17_[BattleData.EFFECT_DECREASE_CRITICAL_CHANCE].amount / 100;
         }
         var _loc18_:Number = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc7_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc7_)
            {
               _loc8_ = 0;
               for(; _loc8_ < _loc7_.length; _loc8_++)
               {
                  _loc9_ = int(_loc7_[_loc8_].skill_id);
                  _loc10_ = int(_loc7_[_loc8_].level);
                  _loc11_ = 0;
                  while(_loc11_ < param2.length)
                  {
                     if(param2[_loc11_].skill_id == String("skill" + _loc9_) && param2[_loc11_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc12_ = param2[_loc11_].effect;
                        _loc13_ = 0;
                        while(_loc13_ < _loc12_.length)
                        {
                           if(_loc12_[_loc13_].skill_level == _loc10_)
                           {
                              if(_loc12_[_loc13_].effect_type_1 == BloodlineData.EFFECT_CRITICAL)
                              {
                                 _loc18_ += Number(_loc12_[_loc13_].effect_amount_1) / 100;
                              }
                              if(_loc12_[_loc13_].effect_type_2 == BloodlineData.EFFECT_CRITICAL)
                              {
                                 _loc18_ += Number(_loc12_[_loc13_].effect_amount_2) / 100;
                              }
                              if(_loc12_[_loc13_].effect_type_3 == BloodlineData.EFFECT_CRITICAL)
                              {
                                 _loc18_ += Number(_loc12_[_loc13_].effect_amount_3) / 100;
                              }
                           }
                           _loc13_++;
                        }
                        break;
                     }
                     _loc11_++;
                  }
               }
            }
         }
         var _loc19_:Number = 0;
         var _loc20_:String = "";
         var _loc21_:Array = [];
         for(_loc4_ in _loc16_)
         {
            _loc21_ = [];
            _loc20_ = "";
            if(!_loc16_[_loc4_])
            {
               continue;
            }
            if(!(_loc16_[_loc4_].duration > 0 && _loc16_[_loc4_].duration < BloodlineData.PASSIVE_BUFF_IDENTIFIER))
            {
               continue;
            }
            _loc21_ = _loc4_.split(".");
            if(_loc21_)
            {
               _loc20_ = _loc21_[0];
            }
            if(!(Boolean(_loc20_) && Boolean(_loc16_[_loc4_].chancetoeffect) && _loc16_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc5_ = NumberUtil.getRandom();
            if(_loc5_ > _loc16_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc20_)
            {
               case BloodlineData.EFFECT_CRITICAL:
                  _loc19_ += Number(_loc16_[_loc4_].amount) / 100;
            }
         }
         for(_loc4_ in _loc17_)
         {
            _loc21_ = [];
            _loc20_ = "";
            if(!_loc17_[_loc4_])
            {
               continue;
            }
            if(!(_loc17_[_loc4_].duration > 0 && _loc17_[_loc4_].duration < BloodlineData.PASSIVE_DEBUFF_IDENTIFIER))
            {
               continue;
            }
            _loc21_ = _loc4_.split(".");
            if(_loc21_)
            {
               _loc20_ = _loc21_[0];
            }
            if(!(Boolean(_loc20_) && Boolean(_loc17_[_loc4_].chancetoeffect) && _loc17_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc5_ = NumberUtil.getRandom();
            if(_loc5_ > _loc17_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc20_)
            {
               case BloodlineData.EFFECT_CRITICAL:
                  _loc19_ += Number(_loc17_[_loc4_].amount) / 100;
            }
         }
         _loc6_ = 0;
         if(Boolean(param3) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc14_ = param1.getData(DBCharacterData.SENJUTSU_SKILL);
            if(_loc14_)
            {
               _loc8_ = 0;
               for(; _loc8_ < _loc14_.length; _loc8_++)
               {
                  _loc9_ = int(_loc14_[_loc8_].skill_id);
                  _loc10_ = int(_loc14_[_loc8_].level);
                  _loc11_ = 0;
                  while(_loc11_ < param3.length)
                  {
                     if(param3[_loc11_].skill_id == String("skill" + _loc9_) && param3[_loc11_].senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc12_ = param3[_loc11_].effect;
                        _loc13_ = 0;
                        while(_loc13_ < _loc12_.length)
                        {
                           if(_loc12_[_loc13_].skill_level == _loc10_)
                           {
                           }
                           _loc13_++;
                        }
                        break;
                     }
                     _loc11_++;
                  }
               }
            }
         }
         _loc15_ = _loc15_ + _loc18_ + _loc19_ + _loc6_;
         _loc15_ = Number(_loc15_.toFixed(3));
         if(_loc15_ < 0)
         {
            _loc15_ = 0;
         }
         return _loc15_;
      }
      
      public static function calcDodge(param1:*, param2:Array = null, param3:Array = null) : Number
      {
         var _loc4_:String = null;
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         var _loc13_:int = 0;
         var _loc14_:Array = null;
         var _loc15_:Number = Central.main.coreData.BASE_DODGE_CHANCE + Number(int(param1.getData(DBCharacterData.WIND)) * 4 / 1000);
         var _loc16_:Object = param1.getBattleBuff();
         if(_loc16_[BattleData.EFFECT_DODGE_BONUS])
         {
            if(_loc16_[BattleData.EFFECT_DODGE_BONUS].duration > 0)
            {
               _loc15_ += Number(int(_loc16_[BattleData.EFFECT_DODGE_BONUS].amount) / 100);
            }
         }
         if(_loc16_[BattleData.EFFECT_PET_DODGE_BONUS])
         {
            if(_loc16_[BattleData.EFFECT_PET_DODGE_BONUS].duration > 0)
            {
               _loc15_ += Number(int(_loc16_[BattleData.EFFECT_PET_DODGE_BONUS].amount) / 100);
            }
         }
         var _loc17_:int = 0;
         while(_loc17_ < BattleData.WIND_PEACE_ARR.length)
         {
            if(_loc16_[BattleData.WIND_PEACE_ARR[_loc17_]])
            {
               if(_loc16_[BattleData.WIND_PEACE_ARR[_loc17_]].duration > 0)
               {
                  _loc15_ += Number(int(_loc16_[BattleData.WIND_PEACE_ARR[_loc17_]].amount) / 100);
               }
            }
            _loc17_++;
         }
         var _loc18_:Object = param1.getBattleDebuff();
         if(_loc18_[BattleData.EFFECT_DARK_CURSE])
         {
            if(_loc18_[BattleData.EFFECT_DARK_CURSE].duration > 0)
            {
               _loc15_ -= 0.1;
            }
         }
         if(_loc18_[BattleData.SKILL_236])
         {
            if(_loc18_[BattleData.SKILL_236].duration > 0)
            {
               _loc15_ -= Number(int(_loc18_[BattleData.SKILL_236].amount) / 100);
            }
         }
         if(Boolean(_loc16_[BattleData.EFFECT_PET_ENERGIZE]) && _loc16_[BattleData.EFFECT_PET_ENERGIZE].duration > 0)
         {
            _loc15_ += _loc16_[BattleData.EFFECT_PET_ENERGIZE].amount / 100;
         }
         if(Boolean(_loc18_[BattleData.EFFECT_PET_DISORIENTED]) && _loc18_[BattleData.EFFECT_PET_DISORIENTED].duration > 0)
         {
            _loc15_ -= _loc18_[BattleData.EFFECT_PET_DISORIENTED].amount / 100;
         }
         var _loc19_:Number = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc7_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc7_)
            {
               _loc8_ = 0;
               for(; _loc8_ < _loc7_.length; _loc8_++)
               {
                  _loc9_ = int(_loc7_[_loc8_].skill_id);
                  _loc10_ = int(_loc7_[_loc8_].level);
                  _loc11_ = 0;
                  while(_loc11_ < param2.length)
                  {
                     if(param2[_loc11_].skill_id == String("skill" + _loc9_) && param2[_loc11_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                     {
                        _loc12_ = param2[_loc11_].effect;
                        _loc13_ = 0;
                        while(_loc13_ < _loc12_.length)
                        {
                           if(_loc12_[_loc13_].skill_level == _loc10_)
                           {
                              if(_loc12_[_loc13_].effect_type_1 == BloodlineData.EFFECT_DODGE)
                              {
                                 _loc19_ += Number(_loc12_[_loc13_].effect_amount_1) / 100;
                              }
                              if(_loc12_[_loc13_].effect_type_2 == BloodlineData.EFFECT_DODGE)
                              {
                                 _loc19_ += Number(_loc12_[_loc13_].effect_amount_2) / 100;
                              }
                              if(_loc12_[_loc13_].effect_type_3 == BloodlineData.EFFECT_DODGE)
                              {
                                 _loc19_ += Number(_loc12_[_loc13_].effect_amount_3) / 100;
                              }
                           }
                           _loc13_++;
                        }
                        break;
                     }
                     _loc11_++;
                  }
               }
            }
         }
         var _loc20_:Number = 0;
         var _loc21_:String = "";
         var _loc22_:Array = [];
         for(_loc4_ in _loc16_)
         {
            _loc22_ = [];
            _loc21_ = "";
            if(!_loc16_[_loc4_])
            {
               continue;
            }
            if(!(_loc16_[_loc4_].duration > 0 && _loc16_[_loc4_].duration < BloodlineData.PASSIVE_BUFF_IDENTIFIER))
            {
               continue;
            }
            _loc22_ = _loc4_.split(".");
            if(_loc22_)
            {
               _loc21_ = _loc22_[0];
            }
            if(!(Boolean(_loc21_) && Boolean(_loc16_[_loc4_].chancetoeffect) && _loc16_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc5_ = NumberUtil.getRandom();
            if(_loc5_ > _loc16_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc21_)
            {
               case BloodlineData.EFFECT_DODGE:
                  _loc20_ += Number(_loc16_[_loc4_].amount) / 100;
                  break;
               case BloodlineData.EFFECT_CAPTURE:
                  _loc20_ += Number(_loc16_[_loc4_].amount) / 100;
            }
         }
         for(_loc4_ in _loc18_)
         {
            _loc22_ = [];
            _loc21_ = "";
            if(!_loc18_[_loc4_])
            {
               continue;
            }
            if(!(_loc18_[_loc4_].duration > 0 && _loc18_[_loc4_].duration < BloodlineData.PASSIVE_DEBUFF_IDENTIFIER))
            {
               continue;
            }
            _loc22_ = _loc4_.split(".");
            if(_loc22_)
            {
               _loc21_ = _loc22_[0];
            }
            if(!(Boolean(_loc21_) && Boolean(_loc18_[_loc4_].chancetoeffect) && _loc18_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc5_ = NumberUtil.getRandom();
            if(_loc5_ > _loc18_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc21_)
            {
               case BloodlineData.EFFECT_DODGE:
                  _loc20_ += Number(_loc18_[_loc4_].amount) / 100;
                  break;
               case BloodlineData.EFFECT_CAPTURE:
                  _loc20_ += Number(_loc18_[_loc4_].amount) / 100;
            }
         }
         _loc6_ = 0;
         if(Boolean(param3) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc14_ = param1.getData(DBCharacterData.SENJUTSU_SKILL);
            if(_loc14_)
            {
               _loc8_ = 0;
               for(; _loc8_ < _loc14_.length; _loc8_++)
               {
                  _loc9_ = int(_loc14_[_loc8_].skill_id);
                  _loc10_ = int(_loc14_[_loc8_].level);
                  _loc11_ = 0;
                  while(_loc11_ < param3.length)
                  {
                     if(param3[_loc11_].skill_id == String("skill" + _loc9_) && param3[_loc11_].senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc12_ = param3[_loc11_].effect;
                        _loc13_ = 0;
                        while(_loc13_ < _loc12_.length)
                        {
                           if(_loc12_[_loc13_].skill_level == _loc10_)
                           {
                           }
                           _loc13_++;
                        }
                        break;
                     }
                     _loc11_++;
                  }
               }
            }
         }
         _loc15_ = _loc15_ + _loc19_ + _loc20_ + _loc6_;
         _loc15_ = Number(_loc15_.toFixed(3));
         if(_loc15_ < 0)
         {
            _loc15_ = 0;
         }
         return _loc15_;
      }
      
      public static function calcHP(param1:*, param2:Array = null, param3:Array = null) : uint
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:Array = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Array = null;
         var _loc16_:int = 0;
         var _loc17_:Array = null;
         var _loc18_:uint = 30;
         var _loc19_:int = Math.round(param1.getData(DBCharacterData.MAX_HP)) + Math.round((param1.getData(DBCharacterData.LEVEL) - 1) * Data.LEVEL_INC_HP) + Math.round(param1.getData(DBCharacterData.EARTH) * _loc18_);
         var _loc20_:Object = param1.getClanEffect();
         if(_loc20_)
         {
            if(_loc20_[ClanData.CLAN_HP_BONUS])
            {
               _loc7_ = int(_loc20_[ClanData.CLAN_HP_BONUS].amount) / 100;
               _loc19_ += Math.round(_loc19_ * _loc7_);
            }
         }
         if(param1.getWeapon())
         {
            _loc8_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            if(_loc8_)
            {
               for each(_loc4_ in _loc8_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_MAX_HP:
                        if(NumberUtil.getRandom() <= _loc4_.chance / 100)
                        {
                           _loc19_ += _loc4_.amount;
                        }
                  }
               }
            }
         }
         if(param1.getBackItem())
         {
            _loc9_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            if(_loc9_)
            {
               for each(_loc4_ in _loc9_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_MAX_HP_PRESENT:
                        if(NumberUtil.getRandom() <= _loc4_.chance / 100)
                        {
                           _loc19_ += Math.round(_loc19_ * _loc4_.amount / 100);
                        }
                  }
               }
            }
         }
         if(param1.getAccessory())
         {
            _loc10_ = Central.main.ACCESSORY_DATA.find(param1.getAccessory());
            if(_loc10_)
            {
               for each(_loc4_ in _loc10_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_MAX_HP_PRESENT:
                        if(NumberUtil.getRandom() <= _loc4_.chance / 100)
                        {
                           _loc19_ += Math.round(_loc19_ * _loc4_.amount / 100);
                        }
                        Out.debug("","accessory EFFECT_MAX_HP_PRESENT");
                  }
               }
            }
         }
         var _loc21_:int = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc11_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc11_)
            {
               _loc5_ = 0;
               while(_loc5_ < _loc11_.length)
               {
                  _loc12_ = int(_loc11_[_loc5_].skill_id);
                  _loc13_ = int(_loc11_[_loc5_].level);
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
                                 _loc21_ += Math.round(_loc15_[_loc16_].effect_amount_1 / 100 * _loc19_);
                              }
                              if(_loc15_[_loc16_].effect_type_2 == BloodlineData.EFFECT_MAX_HP)
                              {
                                 _loc21_ += Math.round(_loc15_[_loc16_].effect_amount_2 / 100 * _loc19_);
                              }
                              if(_loc15_[_loc16_].effect_type_3 == BloodlineData.EFFECT_MAX_HP)
                              {
                                 _loc21_ += Math.round(_loc15_[_loc16_].effect_amount_3 / 100 * _loc19_);
                              }
                           }
                           _loc16_++;
                        }
                     }
                     _loc14_++;
                  }
                  _loc5_++;
               }
            }
         }
         _loc19_ += _loc21_;
         var _loc22_:int = 0;
         if(Boolean(param3) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc17_ = param1.getData(DBCharacterData.SENJUTSU_SKILL);
            if(_loc17_)
            {
               _loc5_ = 0;
               for(; _loc5_ < _loc17_.length; _loc5_++)
               {
                  _loc12_ = int(_loc17_[_loc5_].skill_id);
                  _loc13_ = int(_loc17_[_loc5_].level);
                  _loc14_ = 0;
                  while(_loc14_ < param3.length)
                  {
                     if(param3[_loc14_].skill_id == String("skill" + _loc12_) && param3[_loc14_].senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc15_ = param3[_loc14_].effect;
                        _loc16_ = 0;
                        while(_loc16_ < _loc15_.length)
                        {
                           if(_loc15_[_loc16_].skill_level == _loc13_)
                           {
                              if(_loc15_[_loc16_].effect_type_1 == SenjutsuData.EFFECT_SS_MAX_HP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_1 / 100 * _loc19_);
                              }
                              if(_loc15_[_loc16_].effect_type_2 == SenjutsuData.EFFECT_SS_MAX_HP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_2 / 100 * _loc19_);
                              }
                              if(_loc15_[_loc16_].effect_type_3 == SenjutsuData.EFFECT_SS_MAX_HP)
                              {
                                 _loc22_ += Math.round(_loc15_[_loc16_].effect_amount_3 / 100 * _loc19_);
                              }
                              Out.debug("formula","skill_id :: " + _loc12_ + ":: i :: " + _loc5_ + " :: k :: " + _loc14_ + " :: j :: " + _loc16_ + ":: senjutsuBonus :: " + String(_loc22_) + " effect[j].skill_level :: " + _loc15_[_loc16_].skill_level);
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
         return _loc19_ + _loc22_;
      }
      
      public static function calcCP(param1:*, param2:Array = null, param3:Array = null) : uint
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:Array = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Array = null;
         var _loc16_:int = 0;
         var _loc17_:Array = null;
         var _loc18_:uint = 30;
         var _loc19_:int = Math.round(param1.getData(DBCharacterData.MAX_CP)) + Math.round((param1.getData(DBCharacterData.LEVEL) - 1) * Data.LEVEL_INC_CP) + Math.round(param1.getData(DBCharacterData.WATER) * _loc18_);
         var _loc20_:Object = param1.getClanEffect();
         if(_loc20_)
         {
            if(_loc20_[ClanData.CLAN_CP_BONUS])
            {
               _loc7_ = int(_loc20_[ClanData.CLAN_CP_BONUS].amount) / 100;
               _loc19_ += Math.round(_loc19_ * _loc7_);
            }
         }
         if(param1.getWeapon())
         {
            _loc8_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            if(_loc8_)
            {
               for each(_loc4_ in _loc8_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_MAX_CP:
                        if(NumberUtil.getRandom() <= _loc4_.chance / 100)
                        {
                           _loc19_ += _loc4_.amount;
                        }
                  }
               }
            }
         }
         if(param1.getBackItem())
         {
            _loc9_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            if(_loc9_)
            {
               for each(_loc4_ in _loc9_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_MAX_CP_PRESENT:
                        if(NumberUtil.getRandom() <= _loc4_.chance / 100)
                        {
                           _loc19_ += Math.round(_loc19_ * _loc4_.amount / 100);
                        }
                  }
               }
            }
         }
         if(param1.getAccessory())
         {
            _loc10_ = Central.main.ACCESSORY_DATA.find(param1.getAccessory());
            if(_loc10_)
            {
               for each(_loc4_ in _loc10_.effect)
               {
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_MAX_CP_PRESENT:
                        if(NumberUtil.getRandom() <= _loc4_.chance / 100)
                        {
                           _loc19_ += Math.round(_loc19_ * _loc4_.amount / 100);
                        }
                  }
               }
            }
         }
         var _loc21_:int = 0;
         if(Boolean(param2) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc11_ = param1.getData(DBCharacterData.BLOODLINE_SKILL);
            if(_loc11_)
            {
               _loc5_ = 0;
               for(; _loc5_ < _loc11_.length; _loc5_++)
               {
                  _loc12_ = int(_loc11_[_loc5_].skill_id);
                  _loc13_ = int(_loc11_[_loc5_].level);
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
                                 _loc21_ += Math.round(_loc15_[_loc16_].effect_amount_1 / 100 * _loc19_);
                              }
                              if(_loc15_[_loc16_].effect_type_2 == BloodlineData.EFFECT_MAX_CP)
                              {
                                 _loc21_ += Math.round(_loc15_[_loc16_].effect_amount_2 / 100 * _loc19_);
                              }
                              if(_loc15_[_loc16_].effect_type_3 == BloodlineData.EFFECT_MAX_CP)
                              {
                                 _loc21_ += Math.round(_loc15_[_loc16_].effect_amount_3 / 100 * _loc19_);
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
         var _loc22_:int = 0;
         if(Boolean(param3) && (String(param1.constructor) == "[class Character]" || String(param1.constructor) == "[class PvPCharacter]" || String(param1.constructor) == "[class AICharacter]"))
         {
            _loc17_ = param1.getData(DBCharacterData.SENJUTSU_SKILL);
            if(_loc17_)
            {
               _loc5_ = 0;
               for(; _loc5_ < _loc17_.length; _loc5_++)
               {
                  _loc12_ = int(_loc17_[_loc5_].skill_id);
                  _loc13_ = int(_loc17_[_loc5_].level);
                  _loc14_ = 0;
                  while(_loc14_ < param3.length)
                  {
                     if(param3[_loc14_].skill_id == String("skill" + _loc12_) && param3[_loc14_].senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc15_ = param3[_loc14_].effect;
                        _loc16_ = 0;
                        while(_loc16_ < _loc15_.length)
                        {
                           if(_loc15_[_loc16_].skill_level == _loc13_)
                           {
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
         _loc19_ = _loc19_ + _loc21_ + _loc22_;
         if(param1.isBattleDebuffActive(SenjutsuData.EFFECT_SS_MAX_CP_CHANGE))
         {
            Out.debug("formula","EFFECT_SS_MAX_CP_CHANGE cp before >> " + _loc19_);
            _loc19_ *= 1 - param1.getBattleDebuff()[SenjutsuData.EFFECT_SS_MAX_CP_CHANGE].amount / 100;
            Out.debug("formula","EFFECT_SS_MAX_CP_CHANGE cp after >> " + _loc19_);
         }
         if(param1.isBattleDebuffActive(SenjutsuData.EFFECT_SS_MAX_CP_CHANGE_EXTRA))
         {
            Out.debug("formula","EFFECT_SS_MAX_CP_CHANGE_EXTRA cp before >> " + _loc19_);
            _loc19_ *= 1 - param1.getBattleDebuff()[SenjutsuData.EFFECT_SS_MAX_CP_CHANGE_EXTRA].amount / 100;
            Out.debug("formula","EFFECT_SS_MAX_CP_CHANGE_EXTRA cp after >> " + _loc19_);
         }
         return _loc19_;
      }
      
      public static function calcSP(param1:*, param2:Array = null) : uint
      {
         return int(SenjutsuData.SENJUTSU_MAX_SP + (param1.getData(DBCharacterData.LEVEL) - SenjutsuData.SENJUTSU_LEVEL) * SenjutsuData.SENJUTSU_MAX_SP_INCREMENT);
      }
      
      public static function getSenjutsuSlot(param1:uint) : int
      {
         var _loc2_:int = 8;
         var _loc3_:int = 4;
         var _loc4_:uint = 0;
         if(param1 - SenjutsuData.SENJUTSU_LEVEL >= 0)
         {
            _loc4_ = uint(_loc3_ + int(Math.floor((param1 - SenjutsuData.SENJUTSU_LEVEL) * 0.1)));
         }
         if(_loc4_ <= _loc2_)
         {
            return _loc4_;
         }
         return _loc2_;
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

