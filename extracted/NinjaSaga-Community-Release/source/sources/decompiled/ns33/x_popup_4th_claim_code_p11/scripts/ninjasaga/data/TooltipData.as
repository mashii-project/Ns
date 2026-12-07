package ninjasaga.data
{
   import ninjasaga.Central;
   
   public final class TooltipData
   {
      
      public static const TOOLTIP_TYPE_HAIR:String = "hair";
      
      public static const TOOLTIP_TYPE_CLOTHING:String = "set";
      
      public static const TOOLTIP_TYPE_WEAPON:String = "wpn";
      
      public static const TOOLTIP_TYPE_BACKITEM:String = "backitem";
      
      public static const TOOLTIP_TYPE_ITEM:String = "item";
      
      public static const TOOLTIP_TYPE_ESSENCE:String = "essence";
      
      public static const TOOLTIP_TYPE_MATERIAL:String = "material";
      
      public static const TOOLTIP_TYPE_CURRENCY:String = "currency";
      
      public static const TOOLTIP_TYPE_SKILL:String = "skill";
      
      public static const TOOLTIP_TYPE_SKILL_CLASS:String = "skill_class";
      
      public static const TOOLTIP_TYPE_PET:String = "pet";
      
      private static const ALL_NINJUTSU_TYPES:Array = [SkillData.TYPE_WIND,SkillData.TYPE_FIRE,SkillData.TYPE_LIGHTNING,SkillData.TYPE_EARTH,SkillData.TYPE_WATER,SkillData.TYPE_TAIJUTSU,SkillData.TYPE_GENJUTSU];
      
      private static const SKILL_TYPE_BUTTON_NAME_ARR:Array = [ButtonData.WIND,ButtonData.FIRE,ButtonData.THUNDER,ButtonData.EARTH,ButtonData.WATER,ButtonData.TAIJUTSU,ButtonData.GENJUTSU];
      
      public function TooltipData()
      {
         super();
      }
      
      public static function getItemTooltip(param1:String, param2:String, param3:String = "") : String
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:* = "";
         var _loc14_:String = "";
         var _loc15_:Boolean = false;
         if(String(param3).length > 0)
         {
            _loc15_ = true;
         }
         switch(param1)
         {
            case TOOLTIP_TYPE_HAIR:
               _loc4_ = Central.main.HAIR_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(String(_loc4_.description).length > 0)
                  {
                     _loc13_ = String("<b>" + _loc4_.description + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + String(Central.main.langLib.titleTxt(TitleData.HAIRSTYLE)).replace(":","") + ")";
                  }
               }
               break;
            case TOOLTIP_TYPE_CLOTHING:
               _loc5_ = {};
               _loc5_ = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               if(_loc5_[param2])
               {
                  _loc4_ = _loc5_[param2];
               }
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + ")";
                     _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_WEAPON:
               _loc4_ = Central.main.WEAPON_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.WEAPON) + ")";
                     _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     _loc13_ = _loc13_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc4_.damage + "</font>";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_BACKITEM:
               _loc4_ = Central.main.BACK_ITEM_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + ")";
                     _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc4_.description;
                     }
                     else
                     {
                        _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ITEM:
               _loc4_ = Central.main.ITEM_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ITEM) + ")";
                     _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ESSENCE:
               _loc4_ = Central.main.ESSENCE_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_MATERIAL:
               _loc4_ = Central.main.MATERIAL_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_CURRENCY:
               _loc4_ = Central.main.CURRENCY_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL:
               if(Central.main.SKILL_DATA[param2])
               {
                  _loc4_ = Central.main.SKILL_DATA[param2];
               }
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc14_ = getSkillTypeName(_loc4_.type);
                     _loc7_ = int(_loc4_.damage);
                     if(_loc4_.skill_hit_num >= 2)
                     {
                        _loc7_ = Math.round(_loc4_.damage * _loc4_.skill_hit_num);
                     }
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + _loc14_ + ")";
                     _loc13_ = _loc13_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341)) || Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP)))
                     {
                        _loc8_ = 0;
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
                        {
                           _loc8_ = Math.round(_loc4_.cp * 1.4);
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341))
                        {
                           _loc8_ = Math.round(_loc4_.cp * (int(Central.main.getMainChar().getBattleDebuff()[BattleData.SKILL_341].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BloodlineData.EFFECT_EXTRA_CP_USE))
                        {
                           _loc8_ = Math.round(_loc4_.cp * 2);
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP))
                        {
                           _loc8_ = Math.round(_loc4_.cp * (1 - int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_PET_SAVE_CP].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE))
                        {
                           _loc8_ = Math.round(_loc4_.cp * (int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_REDUCE_CP_REQUIRE].amount) / 100));
                        }
                        _loc13_ = _loc13_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc8_ + "</font>";
                     }
                     else
                     {
                        _loc13_ = _loc13_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc4_.cp + "</font>";
                     }
                     if(_loc4_.effect)
                     {
                        if(_loc4_.effect.type == SkillData.EFFECT_TYPE_HEAL)
                        {
                           _loc13_ = _loc13_ + "<br><font color=\'#00FF00\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + ": " + _loc7_ + "</font>";
                        }
                        else
                        {
                           _loc13_ = _loc13_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc7_ + "</font>";
                        }
                     }
                     else
                     {
                        _loc13_ = _loc13_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc7_ + "</font>";
                     }
                     _loc13_ = _loc13_ + "<br>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + _loc4_.cooldown;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL_CLASS:
               if(Central.main.SKILL_DATA[param2])
               {
                  _loc4_ = Central.main.SKILL_DATA[param2];
               }
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc15_)
                  {
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc13_ = _loc13_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc11_ = int(_loc4_.special_class);
                     _loc14_ = String(Central.main.langLib.get(1580)[_loc11_ - 1]);
                     switch(param2)
                     {
                        case "skill2004":
                           _loc9_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc9_ < 0)
                           {
                              _loc9_ = 0;
                           }
                           _loc10_ = 700 + _loc9_ * 64;
                           break;
                        case "skill2000":
                           _loc9_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc9_ < 0)
                           {
                              _loc9_ = 0;
                           }
                           _loc10_ = 1000 + _loc9_ * 70;
                     }
                     _loc13_ = String("<b>" + _loc4_.name + "</b>");
                     _loc13_ = _loc13_ + "<br>(" + _loc14_ + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc13_ = _loc13_ + "<br><br>" + String(_loc4_.description).replace("[valamount]",_loc10_.toString()).replace("[valamount]",_loc10_.toString());
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_PET:
               _loc6_ = Central.main.PET_DATA.toArray();
               if(_loc6_)
               {
                  if(_loc6_.length > 0)
                  {
                     _loc12_ = 0;
                     while(_loc12_ < _loc6_.length)
                     {
                        if(Central.main.dataFilter(_loc6_[_loc12_]) == false)
                        {
                           return null;
                        }
                        if(_loc6_[_loc12_].id == param2)
                        {
                           if(_loc15_)
                           {
                              _loc13_ = String("<b>" + _loc6_[_loc12_].name + "</b>");
                              _loc13_ = _loc13_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[5]);
                              break;
                           }
                           _loc13_ = String("<b>" + _loc6_[_loc12_].name + "</b>");
                           _loc13_ = _loc13_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.PET) + ")";
                           if(String(_loc6_[_loc12_].description).length > 0)
                           {
                              _loc13_ = _loc13_ + "<br><br>" + String(_loc6_[_loc12_].description);
                           }
                           break;
                        }
                        _loc12_++;
                     }
                  }
               }
         }
         return _loc13_;
      }
      
      private static function getSkillTypeName(param1:String) : String
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < ALL_NINJUTSU_TYPES.length)
         {
            if(ALL_NINJUTSU_TYPES[_loc2_] == param1)
            {
               return Central.main.langLib.btnTxt(SKILL_TYPE_BUTTON_NAME_ARR[_loc2_]);
            }
            _loc2_++;
         }
         return null;
      }
   }
}

