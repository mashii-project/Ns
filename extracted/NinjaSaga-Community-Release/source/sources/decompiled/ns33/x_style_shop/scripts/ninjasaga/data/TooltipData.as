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
      
      public static const TOOLTIP_TYPE_SENJUTSU:String = "senjutsu";
      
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
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:Array = null;
         var _loc12_:Array = null;
         var _loc13_:Array = null;
         var _loc14_:Object = null;
         var _loc15_:Object = null;
         var _loc16_:int = 0;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         var _loc20_:* = "";
         var _loc21_:String = "";
         var _loc22_:Boolean = false;
         if(String(param3).length > 0)
         {
            _loc22_ = true;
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
                     _loc20_ = String("<b>" + _loc4_.description + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + String(Central.main.langLib.titleTxt(TitleData.HAIRSTYLE)).replace(":","") + ")";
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + ")";
                     _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.WEAPON) + ")";
                     _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     _loc20_ = _loc20_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc4_.damage + "</font>";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + ")";
                     _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc4_.description;
                     }
                     else
                     {
                        _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ITEM) + ")";
                     _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc21_ = getSkillTypeName(_loc4_.type);
                     _loc7_ = int(_loc4_.damage);
                     if(_loc4_.skill_hit_num >= 2)
                     {
                        _loc7_ = Math.round(_loc4_.damage * _loc4_.skill_hit_num);
                     }
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + _loc21_ + ")";
                     _loc20_ = _loc20_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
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
                        _loc20_ = _loc20_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc8_ + "</font>";
                     }
                     else
                     {
                        _loc20_ = _loc20_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc4_.cp + "</font>";
                     }
                     if(_loc4_.effect)
                     {
                        if(_loc4_.effect.type == SkillData.EFFECT_TYPE_HEAL)
                        {
                           _loc20_ = _loc20_ + "<br><font color=\'#00FF00\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + ": " + _loc7_ + "</font>";
                        }
                        else
                        {
                           _loc20_ = _loc20_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc7_ + "</font>";
                        }
                     }
                     else
                     {
                        _loc20_ = _loc20_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc7_ + "</font>";
                     }
                     _loc20_ = _loc20_ + "<br>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + _loc4_.cooldown;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + _loc4_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SENJUTSU:
               if(Central.main.SENJUTSU_SKILL_DATA[param2])
               {
                  _loc4_ = Central.main.SENJUTSU_SKILL_DATA[param2];
               }
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc9_ = "";
                     _loc10_ = "";
                     _loc11_ = [];
                     _loc12_ = [];
                     _loc13_ = [];
                     _loc14_ = _loc4_;
                     _loc15_ = _loc4_.effect[0];
                     if(param2 == "senjutsu_skill3000")
                     {
                        _loc15_.skill_sp = Central.main.getMainChar().maxSP;
                     }
                     _loc20_ = String("<b>" + _loc14_.name + "</b>");
                     if(_loc14_.senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc20_ = _loc20_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                        _loc20_ = _loc20_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                        _loc20_ = _loc20_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                        _loc20_ = _loc20_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                     }
                     else
                     {
                        if(_loc15_.skill_damage == 0)
                        {
                           _loc20_ = _loc20_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                        }
                        else
                        {
                           _loc20_ = _loc20_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(_loc15_.skill_damage) + "</font>";
                        }
                        if(_loc15_.skill_sp == 0)
                        {
                           _loc20_ = _loc20_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                        }
                        else
                        {
                           _loc20_ = _loc20_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": " + String(_loc15_.skill_sp) + "</font>";
                        }
                        _loc20_ = _loc20_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc14_.cooldown) + "</font>";
                     }
                     _loc9_ = _loc14_.tooltip;
                     if(String(_loc15_.effect_requirement_1).length > 0)
                     {
                        _loc11_ = _loc15_.effect_requirement_1.split("|");
                     }
                     if(String(_loc15_.effect_requirement_2).length > 0)
                     {
                        _loc12_ = _loc15_.effect_requirement_2.split("|");
                     }
                     if(String(_loc15_.effect_requirement_3).length > 0)
                     {
                        _loc13_ = _loc15_.effect_requirement_3.split("|");
                     }
                     _loc9_ = String(_loc9_).replace("[valCHANCETOEFFECT_1]",Math.abs(_loc15_.effect_chancetoeffect_1));
                     _loc9_ = String(_loc9_).replace("[valCHANCETOEFFECT_2]",Math.abs(_loc15_.effect_chancetoeffect_2));
                     _loc9_ = String(_loc9_).replace("[valCHANCETOEFFECT_3]",Math.abs(_loc15_.effect_chancetoeffect_3));
                     _loc9_ = String(_loc9_).replace("[valCHANCETOHIT_1]",Math.abs(_loc15_.effect_chancetohit_1));
                     _loc9_ = String(_loc9_).replace("[valCHANCETOHIT_2]",Math.abs(_loc15_.effect_chancetohit_2));
                     _loc9_ = String(_loc9_).replace("[valCHANCETOHIT_3]",Math.abs(_loc15_.effect_chancetohit_3));
                     _loc9_ = String(_loc9_).replace("[valAMOUNT_1]",Math.abs(_loc15_.effect_amount_1));
                     _loc9_ = String(_loc9_).replace("[valAMOUNT_2]",Math.abs(_loc15_.effect_amount_2));
                     _loc9_ = String(_loc9_).replace("[valAMOUNT_3]",Math.abs(_loc15_.effect_amount_3));
                     _loc9_ = String(_loc9_).replace("[val100minusAMOUNT_1]",String(100 - Number(_loc15_.effect_amount_1)));
                     _loc9_ = String(_loc9_).replace("[val100minusAMOUNT_2]",String(100 - Number(_loc15_.effect_amount_2)));
                     _loc9_ = String(_loc9_).replace("[val100minusAMOUNT_3]",String(100 - Number(_loc15_.effect_amount_3)));
                     _loc9_ = String(_loc9_).replace("[val100plusAMOUNT_1]",String(100 + Number(_loc15_.effect_amount_1)));
                     _loc9_ = String(_loc9_).replace("[val100plusAMOUNT_2]",String(100 + Number(_loc15_.effect_amount_2)));
                     _loc9_ = String(_loc9_).replace("[val100plusAMOUNT_3]",String(100 + Number(_loc15_.effect_amount_3)));
                     _loc9_ = String(_loc9_).replace("[valTURN_1]",Math.abs(int(_loc15_.duration_1) - 1));
                     _loc9_ = String(_loc9_).replace("[valTURN_2]",Math.abs(int(_loc15_.duration_2) - 1));
                     _loc9_ = String(_loc9_).replace("[valTURN_3]",Math.abs(int(_loc15_.duration_3) - 1));
                     _loc9_ = String(_loc9_).replace("[valDAMAGE]",Math.abs(_loc15_.skill_damage));
                     _loc9_ = String(_loc9_).replace("[valLEVEL]",Math.abs(_loc15_.skill_level));
                     if(_loc11_.length > 0)
                     {
                        _loc9_ = String(_loc9_).replace("[valreqAMOUNT_1]",Math.abs(_loc11_[3]));
                     }
                     if(_loc12_.length > 0)
                     {
                        _loc9_ = String(_loc9_).replace("[valreqAMOUNT_2]",Math.abs(_loc12_[3]));
                     }
                     if(_loc13_.length > 0)
                     {
                        _loc9_ = String(_loc9_).replace("[valreqAMOUNT_3]",Math.abs(_loc13_[3]));
                     }
                     if(_loc9_ == "")
                     {
                        _loc20_ = String("<font size=\'13\'>" + _loc20_ + "</font>");
                     }
                     else
                     {
                        _loc20_ = String("<font size=\'13\'>" + _loc20_ + "<br>" + _loc9_ + "</font>");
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
                  if(_loc22_)
                  {
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc20_ = _loc20_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc18_ = int(_loc4_.special_class);
                     _loc21_ = String(Central.main.langLib.get(1580)[_loc18_ - 1]);
                     switch(param2)
                     {
                        case "skill2004":
                           _loc16_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc16_ < 0)
                           {
                              _loc16_ = 0;
                           }
                           _loc17_ = 700 + _loc16_ * 64;
                           break;
                        case "skill2000":
                           _loc16_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc16_ < 0)
                           {
                              _loc16_ = 0;
                           }
                           _loc17_ = 1000 + _loc16_ * 70;
                     }
                     _loc20_ = String("<b>" + _loc4_.name + "</b>");
                     _loc20_ = _loc20_ + "<br>(" + _loc21_ + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc20_ = _loc20_ + "<br><br>" + String(_loc4_.description).replace("[valamount]",_loc17_.toString()).replace("[valamount]",_loc17_.toString());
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
                     _loc19_ = 0;
                     while(_loc19_ < _loc6_.length)
                     {
                        if(Central.main.dataFilter(_loc6_[_loc19_]) == false)
                        {
                           return null;
                        }
                        if(_loc6_[_loc19_].id == param2)
                        {
                           if(_loc22_)
                           {
                              _loc20_ = String("<b>" + _loc6_[_loc19_].name + "</b>");
                              _loc20_ = _loc20_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[5]);
                              break;
                           }
                           _loc20_ = String("<b>" + _loc6_[_loc19_].name + "</b>");
                           _loc20_ = _loc20_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.PET) + ")";
                           if(String(_loc6_[_loc19_].description).length > 0)
                           {
                              _loc20_ = _loc20_ + "<br><br>" + String(_loc6_[_loc19_].description);
                           }
                           break;
                        }
                        _loc19_++;
                     }
                  }
               }
         }
         return _loc20_;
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

