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
      
      public static function getItemTooltip(type:String, id:String, _limitedMsg:String = "") : String
      {
         var obj:Object = null;
         var body_set_obj:Object = null;
         var petArr:Array = null;
         var finalDmg:int = 0;
         var _tmpCp:int = 0;
         var levelBouns:int = 0;
         var amount:int = 0;
         var special_class:int = 0;
         var i:int = 0;
         var tooltipStr:String = "";
         var skillTypeStr:String = "";
         var isLimited:Boolean = false;
         if(String(_limitedMsg).length > 0)
         {
            isLimited = true;
         }
         switch(type)
         {
            case TOOLTIP_TYPE_HAIR:
               obj = Central.main.HAIR_DATA.find(id);
               if(obj)
               {
                  if(String(obj.description).length > 0)
                  {
                     tooltipStr = String("<b>" + obj.description + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + String(Central.main.langLib.titleTxt(TitleData.HAIRSTYLE)).replace(":","") + ")";
                  }
               }
               break;
            case TOOLTIP_TYPE_CLOTHING:
               body_set_obj = {};
               body_set_obj = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               if(body_set_obj[id])
               {
                  obj = body_set_obj[id];
               }
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + ")";
                     tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + obj.level;
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_WEAPON:
               obj = Central.main.WEAPON_DATA.find(id);
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.titleTxt(TitleData.WEAPON) + ")";
                     tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + obj.level;
                     tooltipStr = tooltipStr + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + obj.damage + "</font>";
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_BACKITEM:
               obj = Central.main.BACK_ITEM_DATA.find(id);
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + ")";
                     tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + obj.level;
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + obj.description;
                     }
                     else
                     {
                        tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ITEM:
               obj = Central.main.ITEM_DATA.find(id);
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.titleTxt(TitleData.ITEM) + ")";
                     tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + obj.level;
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ESSENCE:
               obj = Central.main.ESSENCE_DATA.find(id);
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + ")";
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_MATERIAL:
               obj = Central.main.MATERIAL_DATA.find(id);
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + ")";
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_CURRENCY:
               obj = Central.main.CURRENCY_DATA.find(id);
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL:
               if(Central.main.SKILL_DATA[id])
               {
                  obj = Central.main.SKILL_DATA[id];
               }
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(_limitedMsg);
                  }
                  else
                  {
                     skillTypeStr = getSkillTypeName(obj.type);
                     finalDmg = int(obj.damage);
                     if(obj.skill_hit_num >= 2)
                     {
                        finalDmg = Math.round(obj.damage * obj.skill_hit_num);
                     }
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + skillTypeStr + ")";
                     tooltipStr = tooltipStr + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + obj.level;
                     if(Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341)) || Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE)))
                     {
                        _tmpCp = 0;
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
                        {
                           _tmpCp = Math.round(obj.cp * 1.4);
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341))
                        {
                           _tmpCp = Math.round(obj.cp * (int(Central.main.getMainChar().getBattleDebuff()[BattleData.SKILL_341].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BloodlineData.EFFECT_EXTRA_CP_USE))
                        {
                           _tmpCp = Math.round(obj.cp * 2);
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE))
                        {
                           _tmpCp = Math.round(obj.cp * (int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_REDUCE_CP_REQUIRE].amount) / 100));
                        }
                        tooltipStr = tooltipStr + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _tmpCp + "</font>";
                     }
                     else
                     {
                        tooltipStr = tooltipStr + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + obj.cp + "</font>";
                     }
                     if(obj.effect)
                     {
                        if(obj.effect.type == SkillData.EFFECT_TYPE_HEAL)
                        {
                           tooltipStr = tooltipStr + "<br><font color=\'#00FF00\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + ": " + finalDmg + "</font>";
                        }
                        else
                        {
                           tooltipStr = tooltipStr + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + finalDmg + "</font>";
                        }
                     }
                     else
                     {
                        tooltipStr = tooltipStr + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + finalDmg + "</font>";
                     }
                     tooltipStr = tooltipStr + "<br>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + obj.cooldown;
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + obj.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL_CLASS:
               if(Central.main.SKILL_DATA[id])
               {
                  obj = Central.main.SKILL_DATA[id];
               }
               if(obj)
               {
                  if(isLimited)
                  {
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     tooltipStr = tooltipStr + "<br>" + _limitedMsg + "</font>";
                  }
                  else
                  {
                     special_class = int(obj.special_class);
                     skillTypeStr = String(Central.main.langLib.get(1580)[special_class - 1]);
                     switch(id)
                     {
                        case "skill2004":
                           levelBouns = int(Central.main.getMainChar().getLevel()) - 60;
                           if(levelBouns < 0)
                           {
                              levelBouns = 0;
                           }
                           amount = 700 + levelBouns * 64;
                           break;
                        case "skill2000":
                           levelBouns = int(Central.main.getMainChar().getLevel()) - 60;
                           if(levelBouns < 0)
                           {
                              levelBouns = 0;
                           }
                           amount = 1000 + levelBouns * 70;
                     }
                     tooltipStr = String("<b>" + obj.name + "</b>");
                     tooltipStr = tooltipStr + "<br>(" + skillTypeStr + ")";
                     if(String(obj.description).length > 0)
                     {
                        tooltipStr = tooltipStr + "<br><br>" + String(obj.description).replace("[valamount]",amount.toString()).replace("[valamount]",amount.toString());
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_PET:
               petArr = Central.main.PET_DATA.toArray();
               if(petArr)
               {
                  if(petArr.length > 0)
                  {
                     for(i = 0; i < petArr.length; i++)
                     {
                        if(petArr[i].id == id)
                        {
                           if(isLimited)
                           {
                              tooltipStr = String("<b>" + petArr[i].name + "</b>");
                              tooltipStr = tooltipStr + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[5]);
                              break;
                           }
                           tooltipStr = String("<b>" + petArr[i].name + "</b>");
                           tooltipStr = tooltipStr + "<br>(" + Central.main.langLib.titleTxt(TitleData.PET) + ")";
                           if(String(petArr[i].description).length > 0)
                           {
                              tooltipStr = tooltipStr + "<br><br>" + String(petArr[i].description);
                           }
                           break;
                        }
                     }
                  }
               }
         }
         return tooltipStr;
      }
      
      private static function getSkillTypeName(skillType:String) : String
      {
         var i:int = 0;
         for(i = 0; i < ALL_NINJUTSU_TYPES.length; i++)
         {
            if(ALL_NINJUTSU_TYPES[i] == skillType)
            {
               return Central.main.langLib.btnTxt(SKILL_TYPE_BUTTON_NAME_ARR[i]);
            }
         }
         return null;
      }
   }
}

