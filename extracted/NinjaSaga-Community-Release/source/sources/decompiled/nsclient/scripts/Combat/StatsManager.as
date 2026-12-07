package Combat
{
   import Storage.AccessoryBuffs;
   import Storage.BackItemBuffs;
   import Storage.Character;
   import Storage.WeaponBuffs;
   
   public class StatsManager
   {
      
      public function StatsManager()
      {
         super();
      }
      
      public static function canCheckWpnEffects(param1:CharacterManager) : *
      {
         var characterManager:CharacterManager = param1;
         var effects:* = undefined;
         try
         {
            effects = characterManager.character_model.effects_manager.user_debuffs;
            return effects["disable_weapon_effect"].duration > 0 ? false : true;
         }
         catch(e:*)
         {
            return true;
         }
      }
      
      public static function getSp(param1:CharacterManager) : *
      {
         return int(1000 + (param1.getLevel() - 80) * 40);
      }
      
      public static function recalculateHp(param1:CharacterManager) : *
      {
         var _loc3_:Object = null;
         var _loc2_:int = 60 + param1.getLevel() * 40 + int(param1.getEarthAttributes() * 30);
         if(param1.isActionsManagerLoaded())
         {
            _loc2_ += param1.character_model.effects_manager.getIncreaseMaxHPByTalent(_loc2_);
            _loc2_ += param1.character_model.effects_manager.getIncreaseMaxHPBySenjutsu(_loc2_);
            _loc2_ = getMaxHpByEquippedItems(param1,_loc2_);
         }
         if(Character.is_clan_war && Boolean(param1.characterClanData))
         {
            _loc3_ = param1.characterClanData;
            _loc2_ += Math.floor(_loc2_ * int(_loc3_.hot_spring * 30) / 100);
         }
         return _loc2_;
      }
      
      public static function getHp(param1:CharacterManager) : *
      {
         var _loc3_:Object = null;
         var _loc2_:int = 60 + param1.getLevel() * 40 + int(param1.getEarthAttributes() * 30);
         if(param1.isActionsManagerLoaded())
         {
            _loc2_ += param1.character_model.effects_manager.getIncreaseMaxHPByTalent(_loc2_);
            _loc2_ += param1.character_model.effects_manager.getIncreaseMaxHPBySenjutsu(_loc2_);
            _loc2_ = getMaxHpByEquippedItems(param1,_loc2_);
         }
         if(Character.is_clan_war && Boolean(param1.characterClanData))
         {
            _loc3_ = param1.characterClanData;
            _loc2_ += Math.floor(_loc2_ * int(_loc3_.hot_spring * 30) / 100);
         }
         return _loc2_;
      }
      
      public static function getMaxHpByEquippedItems(param1:CharacterManager, param2:int) : *
      {
         var _loc3_:int = canCheckWpnEffects(param1) ? getIncreaseMaxHpFromBuff("weapon",param1.getWeapon(),param2) : 0;
         param2 += !param1.character_model.effects_manager.hadEffect("disable_weapon_effect") ? _loc3_ : 0;
         var _loc4_:int = getIncreaseMaxHpFromBuff("back_item",param1.getBackItem(),param2);
         param2 += _loc4_;
         var _loc5_:int = getIncreaseMaxHpFromBuff("accessory",param1.getAccessory(),param2);
         return param2 + _loc5_;
      }
      
      public static function getIncreaseMaxHpFromBuff(param1:String, param2:String, param3:int) : int
      {
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         if(param1 == "accessory")
         {
            _loc5_ = AccessoryBuffs.getCopy(param2).effects;
         }
         else if(param1 == "weapon")
         {
            _loc5_ = WeaponBuffs.getCopy(param2).effects;
         }
         else if(param1 == "back_item")
         {
            _loc5_ = BackItemBuffs.getCopy(param2).effects;
         }
         var _loc6_:* = 0;
         while(_loc6_ < _loc5_.length)
         {
            if(_loc5_[_loc6_].effect == "max_hp_increase")
            {
               if(_loc5_[_loc6_].calc_type == "number")
               {
                  _loc4_ += int(_loc5_[_loc6_].amount);
               }
               else
               {
                  _loc4_ += Math.floor(int(_loc5_[_loc6_].amount) * param3 / 100);
               }
            }
            if(_loc5_[_loc6_].effect == "max_hp_decrease")
            {
               if(_loc5_[_loc6_].calc_type == "number")
               {
                  _loc4_ -= int(_loc5_[_loc6_].amount);
               }
               else
               {
                  _loc4_ -= Math.floor(int(_loc5_[_loc6_].amount) * param3 / 100);
               }
            }
            _loc6_++;
         }
         return int(_loc4_);
      }
      
      public static function recalculateCp(param1:CharacterManager) : *
      {
         var _loc4_:Object = null;
         var _loc2_:int = 60 + param1.getLevel() * 40 + int(param1.getWaterAttributes() * 30);
         var _loc3_:Number = param1.isActionsManagerLoaded() ? Number(param1.character_model.effects_manager.getIncreaseMaxCPByTalent()) : 0;
         if(_loc3_ > 0)
         {
            _loc2_ += Math.floor(_loc2_ * _loc3_ / 100);
         }
         _loc2_ = getMaxCpByEquippedItems(param1,_loc2_);
         if(Character.is_clan_war && Boolean(param1.characterClanData))
         {
            _loc4_ = param1.characterClanData;
            _loc2_ += Math.floor(_loc2_ * int(_loc4_.temple * 30) / 100);
         }
         return _loc2_;
      }
      
      public static function getCp(param1:CharacterManager) : *
      {
         var _loc4_:Object = null;
         var _loc2_:int = 60 + param1.getLevel() * 40 + int(param1.getWaterAttributes() * 30);
         var _loc3_:Number = param1.isActionsManagerLoaded() ? Number(param1.character_model.effects_manager.getIncreaseMaxCPByTalent()) : 0;
         if(_loc3_ > 0)
         {
            _loc2_ += Math.floor(_loc2_ * _loc3_ / 100);
         }
         _loc2_ = getMaxCpByEquippedItems(param1,_loc2_);
         if(Character.is_clan_war && Boolean(param1.characterClanData))
         {
            _loc4_ = param1.characterClanData;
            _loc2_ += Math.floor(_loc2_ * int(_loc4_.temple * 30) / 100);
         }
         return _loc2_;
      }
      
      public static function getMaxCpByEquippedItems(param1:CharacterManager, param2:int) : *
      {
         var _loc3_:int = canCheckWpnEffects(param1) ? getIncreaseMaxCpFromBuff("weapon",param1.getWeapon(),param2) : 0;
         param2 += !param1.character_model.effects_manager.hadEffect("disable_weapon_effect") ? _loc3_ : 0;
         var _loc4_:int = getIncreaseMaxCpFromBuff("back_item",param1.getBackItem(),param2);
         param2 += _loc4_;
         var _loc5_:int = getIncreaseMaxCpFromBuff("accessory",param1.getAccessory(),param2);
         return param2 + _loc5_;
      }
      
      public static function getIncreaseMaxCpFromBuff(param1:String, param2:String, param3:int) : int
      {
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         if(param1 == "accessory")
         {
            _loc5_ = AccessoryBuffs.getCopy(param2).effects;
         }
         else if(param1 == "weapon")
         {
            _loc5_ = WeaponBuffs.getCopy(param2).effects;
         }
         else if(param1 == "back_item")
         {
            _loc5_ = BackItemBuffs.getCopy(param2).effects;
         }
         var _loc6_:* = 0;
         while(_loc6_ < _loc5_.length)
         {
            if(_loc5_[_loc6_].effect == "max_cp_increase")
            {
               if(_loc5_[_loc6_].calc_type == "number")
               {
                  _loc4_ += int(_loc5_[_loc6_].amount);
               }
               else
               {
                  _loc4_ += Math.floor(int(_loc5_[_loc6_].amount) * param3 / 100);
               }
            }
            if(_loc5_[_loc6_].effect == "max_cp_decrease")
            {
               if(_loc5_[_loc6_].calc_type == "number")
               {
                  _loc4_ -= int(_loc5_[_loc6_].amount);
               }
               else
               {
                  _loc4_ -= Math.floor(int(_loc5_[_loc6_].amount) * param3 / 100);
               }
            }
            _loc6_++;
         }
         return int(_loc4_);
      }
      
      public static function getPurify(param1:CharacterManager) : *
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = int(NaN);
         var _loc3_:int = 0;
         var _loc4_:int = param1.getWaterAttributes() * 0.4;
         _loc3_ += _loc4_;
         _loc6_ = param1.isActionsManagerLoaded() ? int(param1.character_model.effects_manager.checkForIncreasePurifyFromHPPercentage()) : 0;
         if(_loc6_ > 0)
         {
            _loc3_ += _loc6_;
         }
         _loc5_ = param1.isActionsManagerLoaded() ? int(param1.character_model.effects_manager.getIncreasePurifyByTalent()) : 0;
         if(_loc5_ > 0)
         {
            _loc3_ += _loc5_;
         }
         return getPurifyByEquippedItems(param1,_loc3_);
      }
      
      public static function getPurifyByEquippedItems(param1:CharacterManager, param2:int) : *
      {
         var _loc3_:int = getIncDecPurifyFromBuff("accessory",param1.getAccessory(),param2);
         var _loc4_:int = canCheckWpnEffects(param1) ? getIncDecPurifyFromBuff("weapon",param1.getWeapon(),param2) : 0;
         var _loc5_:int = getIncDecPurifyFromBuff("back_item",param1.getBackItem(),param2);
         var _loc6_:int = _loc3_ + _loc4_ + _loc5_;
         param2 += _loc6_;
         var _loc7_:Array = param1.character_model.effects_manager.getActiveBuff("purify");
         var _loc8_:Array = param1.character_model.effects_manager.getActiveDebuff("purify");
         param2 = BattleManager.modifyChance(_loc7_,"ADD",param2,"purify");
         return BattleManager.modifyChance(_loc8_,"RM",param2,"purify");
      }
      
      public static function getIncDecPurifyFromBuff(param1:String, param2:String, param3:int) : int
      {
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         if(param1 == "accessory")
         {
            _loc5_ = AccessoryBuffs.getCopy(param2).effects;
         }
         else if(param1 == "weapon")
         {
            _loc5_ = WeaponBuffs.getCopy(param2).effects;
         }
         else if(param1 == "back_item")
         {
            _loc5_ = BackItemBuffs.getCopy(param2).effects;
         }
         var _loc6_:Array = ["purify_increase","increase_purify"];
         var _loc7_:Array = ["purify_decrease","decrease_purify"];
         var _loc8_:* = 0;
         while(_loc8_ < _loc5_.length)
         {
            if(_loc6_.indexOf(_loc5_[_loc8_].effect) >= 0)
            {
               _loc4_ += int(_loc5_[_loc8_].amount);
            }
            if(_loc7_.indexOf(_loc5_[_loc8_].effect) >= 0)
            {
               _loc4_ -= int(_loc5_[_loc8_].amount);
            }
            _loc8_++;
         }
         return int(_loc4_);
      }
      
      public static function getAgility(param1:CharacterManager) : Number
      {
         var _loc4_:Number = Number(NaN);
         var _loc2_:Number = 9 + param1.getLevel() + param1.getWindAttributes();
         if(param1.isActionsManagerLoaded())
         {
            _loc4_ = Number(param1.character_model.effects_manager.getIncreaseAgilityByTalent());
            if(_loc4_ > 0)
            {
               _loc2_ += Math.floor(_loc2_ * _loc4_ / 100);
            }
            _loc2_ += param1.character_model.effects_manager.getFlatAgilityByTalent();
         }
         return getAgilityByEquippedItems(param1,_loc2_);
      }
      
      public static function getAgilityByEquippedItems(param1:CharacterManager, param2:int) : *
      {
         var _loc3_:int = canCheckWpnEffects(param1) ? getIncDecAgilityFromBuff("weapon",param1.getWeapon(),param2) : 0;
         param2 += _loc3_;
         var _loc4_:int = getIncDecAgilityFromBuff("back_item",param1.getBackItem(),param2);
         param2 += _loc4_;
         var _loc5_:int = getIncDecAgilityFromBuff("accessory",param1.getAccessory(),param2);
         param2 += _loc5_;
         var _loc6_:Array = param1.character_model.effects_manager.getActiveBuff("agility");
         var _loc7_:Array = param1.character_model.effects_manager.getActiveDebuff("agility");
         param2 = BattleManager.modifyChance(_loc6_,"ADD",param2);
         return BattleManager.modifyChance(_loc7_,"RM",param2);
      }
      
      public static function getIncDecAgilityFromBuff(param1:String, param2:String, param3:int) : int
      {
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         if(param1 == "accessory")
         {
            _loc5_ = AccessoryBuffs.getCopy(param2).effects;
         }
         else if(param1 == "weapon")
         {
            _loc5_ = WeaponBuffs.getCopy(param2).effects;
         }
         else if(param1 == "back_item")
         {
            _loc5_ = BackItemBuffs.getCopy(param2).effects;
         }
         var _loc6_:Array = ["agility_increase","increase_agility"];
         var _loc7_:Array = ["agility_decrease","decrease_agility"];
         var _loc8_:int = 0;
         while(_loc8_ < _loc5_.length)
         {
            if(_loc6_.indexOf(_loc5_[_loc8_].effect) >= 0)
            {
               if(Boolean(_loc5_[_loc8_].hasOwnProperty("calc_type")) && _loc5_[_loc8_].calc_type != null)
               {
                  _loc4_ += _loc5_[_loc8_].calc_type == "number" ? Number(_loc5_[_loc8_].amount) : Math.floor(_loc5_[_loc8_].amount * param3 / 100);
               }
               else
               {
                  _loc4_ += _loc5_[_loc8_].amount;
               }
            }
            if(_loc7_.indexOf(_loc5_[_loc8_].effect) >= 0)
            {
               if(Boolean(_loc5_[_loc8_].hasOwnProperty("calc_type")) && _loc5_[_loc8_].calc_type != null)
               {
                  _loc4_ -= _loc5_[_loc8_].calc_type == "number" ? Number(_loc5_[_loc8_].amount) : Math.floor(_loc5_[_loc8_].amount * param3 / 100);
               }
               else
               {
                  _loc4_ += _loc5_[_loc8_].amount;
               }
            }
            _loc8_++;
         }
         return Number(_loc4_);
      }
      
      public static function getBlockChance(param1:CharacterManager) : *
      {
         var _loc10_:* = undefined;
         var _loc2_:Array = null;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:int = int(param1.character_model.health_manager.getCurrentHP());
         var _loc6_:int = int(param1.character_model.health_manager.getMaxHP());
         var _loc7_:Boolean = false;
         var _loc8_:Array = param1.character_model.effects_manager.getAllCharacterSetEffects();
         var _loc9_:* = 0;
         while(_loc9_ < _loc8_.length)
         {
            _loc2_ = _loc8_[_loc9_];
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               if(_loc2_[_loc3_].effect == "block_damage")
               {
                  _loc4_ += _loc2_[_loc3_].amount;
               }
               if(_loc2_[_loc3_].effect == "guard_below_hp")
               {
                  _loc10_ = _loc6_ * _loc2_[_loc3_].amount / 100;
                  if(_loc5_ < _loc10_)
                  {
                     _loc4_ += _loc2_[_loc3_].chance;
                  }
               }
               _loc3_++;
            }
            _loc9_++;
         }
         return _loc4_;
      }
      
      public static function getIgnoreBlockChance(param1:CharacterManager) : *
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Array = param1.character_model.effects_manager.getAllCharacterSetEffects();
         var _loc5_:* = 0;
         var _loc6_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_];
            _loc6_ = 0;
            while(_loc6_ < _loc2_.length)
            {
               if(_loc2_[_loc6_].effect == "ignore_block_damage")
               {
                  _loc3_ += _loc2_[_loc6_].amount;
               }
               _loc6_++;
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function getConvertChance(param1:CharacterManager) : *
      {
         var _loc2_:Array = null;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:Array = param1.character_model.effects_manager.getAllCharacterSetEffects();
         var _loc6_:* = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc2_ = _loc5_[_loc6_];
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               if(_loc2_[_loc3_].effect == "convert_fulldmg_to_hp" || _loc2_[_loc3_].effect == "convert_damage_taken_hp")
               {
                  _loc4_ += _loc2_[_loc3_].chance;
               }
               _loc3_++;
            }
            _loc6_++;
         }
         return _loc4_;
      }
      
      public static function getConvertChanceCP(param1:CharacterManager) : *
      {
         var _loc2_:Array = null;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:Array = param1.character_model.effects_manager.getAllCharacterSetEffects();
         var _loc6_:* = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc2_ = _loc5_[_loc6_];
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               if(_loc2_[_loc3_].effect == "convert_damage_taken_cp")
               {
                  _loc4_ += _loc2_[_loc3_].chance;
               }
               _loc3_++;
            }
            _loc6_++;
         }
         return _loc4_;
      }
   }
}

