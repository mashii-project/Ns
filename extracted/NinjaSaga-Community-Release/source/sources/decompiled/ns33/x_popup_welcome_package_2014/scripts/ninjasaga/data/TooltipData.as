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
         var _loc5_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:String = null;
         var _loc13_:String = null;
         var _loc14_:Array = null;
         var _loc15_:Array = null;
         var _loc16_:Array = null;
         var _loc17_:Object = null;
         var _loc18_:Object = null;
         var _loc19_:int = 0;
         var _loc20_:int = 0;
         var _loc21_:int = 0;
         var _loc22_:int = 0;
         var _loc4_:String = "";
         var _loc6_:String = "";
         var _loc7_:Boolean = false;
         if(String(param3).length > 0)
         {
            _loc7_ = true;
         }
         switch(param1)
         {
            case TOOLTIP_TYPE_HAIR:
               _loc5_ = Central.main.HAIR_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc4_ = String("<b>" + _loc5_.description + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + String(Central.main.langLib.titleTxt(TitleData.HAIRSTYLE)).replace(":","") + ")";
                  }
               }
               break;
            case TOOLTIP_TYPE_CLOTHING:
               _loc8_ = {};
               _loc8_ = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               if(_loc8_[param2])
               {
                  _loc5_ = _loc8_[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + ")";
                     _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_WEAPON:
               _loc5_ = Central.main.WEAPON_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.WEAPON) + ")";
                     _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     _loc4_ = _loc4_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc5_.damage + "</font>";
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_BACKITEM:
               _loc5_ = Central.main.BACK_ITEM_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + ")";
                     _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc5_.description;
                     }
                     else
                     {
                        _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ITEM:
               _loc5_ = Central.main.ITEM_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ITEM) + ")";
                     _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ESSENCE:
               _loc5_ = Central.main.ESSENCE_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + ")";
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_MATERIAL:
               _loc5_ = Central.main.MATERIAL_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + ")";
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_CURRENCY:
               _loc5_ = Central.main.CURRENCY_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL:
               if(Central.main.SKILL_DATA[param2])
               {
                  _loc5_ = Central.main.SKILL_DATA[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc6_ = getSkillTypeName(_loc5_.type);
                     _loc10_ = int(_loc5_.damage);
                     if(_loc5_.skill_hit_num >= 2)
                     {
                        _loc10_ = Math.round(_loc5_.damage * _loc5_.skill_hit_num);
                     }
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + _loc6_ + ")";
                     _loc4_ = _loc4_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341)) || Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP)))
                     {
                        _loc11_ = 0;
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
                        {
                           _loc11_ = Math.round(_loc5_.cp * 1.4);
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341))
                        {
                           _loc11_ = Math.round(_loc5_.cp * (int(Central.main.getMainChar().getBattleDebuff()[BattleData.SKILL_341].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BloodlineData.EFFECT_EXTRA_CP_USE))
                        {
                           _loc11_ = Math.round(_loc5_.cp * 2);
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP))
                        {
                           _loc11_ = Math.round(_loc5_.cp * (1 - int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_PET_SAVE_CP].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE))
                        {
                           _loc11_ = Math.round(_loc5_.cp * (int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_REDUCE_CP_REQUIRE].amount) / 100));
                        }
                        _loc4_ = _loc4_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc11_ + "</font>";
                     }
                     else
                     {
                        _loc4_ = _loc4_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc5_.cp + "</font>";
                     }
                     if(_loc5_.effect)
                     {
                        if(_loc5_.effect.type == SkillData.EFFECT_TYPE_HEAL)
                        {
                           _loc4_ = _loc4_ + "<br><font color=\'#00FF00\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + ": " + _loc10_ + "</font>";
                        }
                        else
                        {
                           _loc4_ = _loc4_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc10_ + "</font>";
                        }
                     }
                     else
                     {
                        _loc4_ = _loc4_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc10_ + "</font>";
                     }
                     _loc4_ = _loc4_ + "<br>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + _loc5_.cooldown;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + _loc5_.description;
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SENJUTSU:
               if(Central.main.SENJUTSU_SKILL_DATA[param2])
               {
                  _loc5_ = Central.main.SENJUTSU_SKILL_DATA[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc12_ = "";
                     _loc13_ = "";
                     _loc14_ = [];
                     _loc15_ = [];
                     _loc16_ = [];
                     _loc17_ = _loc5_;
                     _loc18_ = _loc5_.effect[0];
                     if(param2 == "senjutsu_skill3000")
                     {
                        _loc18_.skill_sp = Central.main.getMainChar().maxSP;
                     }
                     _loc4_ = String("<b>" + _loc17_.name + "</b>");
                     if(_loc17_.senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc4_ = _loc4_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                        _loc4_ = _loc4_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                        _loc4_ = _loc4_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                        _loc4_ = _loc4_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                     }
                     else
                     {
                        if(_loc18_.skill_damage == 0)
                        {
                           _loc4_ = _loc4_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                        }
                        else
                        {
                           _loc4_ = _loc4_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(_loc18_.skill_damage) + "</font>";
                        }
                        if(_loc18_.skill_sp == 0)
                        {
                           _loc4_ = _loc4_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                        }
                        else
                        {
                           _loc4_ = _loc4_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": " + String(_loc18_.skill_sp) + "</font>";
                        }
                        _loc4_ = _loc4_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc17_.cooldown) + "</font>";
                     }
                     _loc12_ = _loc17_.tooltip;
                     if(String(_loc18_.effect_requirement_1).length > 0)
                     {
                        _loc14_ = _loc18_.effect_requirement_1.split("|");
                     }
                     if(String(_loc18_.effect_requirement_2).length > 0)
                     {
                        _loc15_ = _loc18_.effect_requirement_2.split("|");
                     }
                     if(String(_loc18_.effect_requirement_3).length > 0)
                     {
                        _loc16_ = _loc18_.effect_requirement_3.split("|");
                     }
                     _loc12_ = String(_loc12_).replace("[valCHANCETOEFFECT_1]",Math.abs(_loc18_.effect_chancetoeffect_1));
                     _loc12_ = String(_loc12_).replace("[valCHANCETOEFFECT_2]",Math.abs(_loc18_.effect_chancetoeffect_2));
                     _loc12_ = String(_loc12_).replace("[valCHANCETOEFFECT_3]",Math.abs(_loc18_.effect_chancetoeffect_3));
                     _loc12_ = String(_loc12_).replace("[valCHANCETOHIT_1]",Math.abs(_loc18_.effect_chancetohit_1));
                     _loc12_ = String(_loc12_).replace("[valCHANCETOHIT_2]",Math.abs(_loc18_.effect_chancetohit_2));
                     _loc12_ = String(_loc12_).replace("[valCHANCETOHIT_3]",Math.abs(_loc18_.effect_chancetohit_3));
                     _loc12_ = String(_loc12_).replace("[valAMOUNT_1]",Math.abs(_loc18_.effect_amount_1));
                     _loc12_ = String(_loc12_).replace("[valAMOUNT_2]",Math.abs(_loc18_.effect_amount_2));
                     _loc12_ = String(_loc12_).replace("[valAMOUNT_3]",Math.abs(_loc18_.effect_amount_3));
                     _loc12_ = String(_loc12_).replace("[val100minusAMOUNT_1]",String(100 - Number(_loc18_.effect_amount_1)));
                     _loc12_ = String(_loc12_).replace("[val100minusAMOUNT_2]",String(100 - Number(_loc18_.effect_amount_2)));
                     _loc12_ = String(_loc12_).replace("[val100minusAMOUNT_3]",String(100 - Number(_loc18_.effect_amount_3)));
                     _loc12_ = String(_loc12_).replace("[val100plusAMOUNT_1]",String(100 + Number(_loc18_.effect_amount_1)));
                     _loc12_ = String(_loc12_).replace("[val100plusAMOUNT_2]",String(100 + Number(_loc18_.effect_amount_2)));
                     _loc12_ = String(_loc12_).replace("[val100plusAMOUNT_3]",String(100 + Number(_loc18_.effect_amount_3)));
                     _loc12_ = String(_loc12_).replace("[valTURN_1]",Math.abs(int(_loc18_.duration_1) - 1));
                     _loc12_ = String(_loc12_).replace("[valTURN_2]",Math.abs(int(_loc18_.duration_2) - 1));
                     _loc12_ = String(_loc12_).replace("[valTURN_3]",Math.abs(int(_loc18_.duration_3) - 1));
                     _loc12_ = String(_loc12_).replace("[valDAMAGE]",Math.abs(_loc18_.skill_damage));
                     _loc12_ = String(_loc12_).replace("[valLEVEL]",Math.abs(_loc18_.skill_level));
                     if(_loc14_.length > 0)
                     {
                        _loc12_ = String(_loc12_).replace("[valreqAMOUNT_1]",Math.abs(_loc14_[3]));
                     }
                     if(_loc15_.length > 0)
                     {
                        _loc12_ = String(_loc12_).replace("[valreqAMOUNT_2]",Math.abs(_loc15_[3]));
                     }
                     if(_loc16_.length > 0)
                     {
                        _loc12_ = String(_loc12_).replace("[valreqAMOUNT_3]",Math.abs(_loc16_[3]));
                     }
                     if(_loc12_ == "")
                     {
                        _loc4_ = String("<font size=\'13\'>" + _loc4_ + "</font>");
                     }
                     else
                     {
                        _loc4_ = String("<font size=\'13\'>" + _loc4_ + "<br>" + _loc12_ + "</font>");
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL_CLASS:
               if(Central.main.SKILL_DATA[param2])
               {
                  _loc5_ = Central.main.SKILL_DATA[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc7_)
                  {
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc4_ = _loc4_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = int(_loc5_.special_class);
                     _loc6_ = String(Central.main.langLib.get(1580)[_loc21_ - 1]);
                     switch(param2)
                     {
                        case "skill2004":
                           _loc19_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc19_ < 0)
                           {
                              _loc19_ = 0;
                           }
                           _loc20_ = 700 + _loc19_ * 64;
                           break;
                        case "skill2000":
                           _loc19_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc19_ < 0)
                           {
                              _loc19_ = 0;
                           }
                           _loc20_ = 1000 + _loc19_ * 70;
                     }
                     _loc4_ = String("<b>" + _loc5_.name + "</b>");
                     _loc4_ = _loc4_ + "<br>(" + _loc6_ + ")";
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc4_ = _loc4_ + "<br><br>" + String(_loc5_.description).replace("[valamount]",_loc20_.toString()).replace("[valamount]",_loc20_.toString());
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_PET:
               _loc9_ = Central.main.PET_DATA.toArray();
               if(_loc9_)
               {
                  if(_loc9_.length > 0)
                  {
                     _loc22_ = 0;
                     while(_loc22_ < _loc9_.length)
                     {
                        if(Central.main.dataFilter(_loc9_[_loc22_]) == false)
                        {
                           return null;
                        }
                        if(_loc9_[_loc22_].id == param2)
                        {
                           if(_loc7_)
                           {
                              _loc4_ = String("<b>" + _loc9_[_loc22_].name + "</b>");
                              _loc4_ = _loc4_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[5]);
                              break;
                           }
                           _loc4_ = String("<b>" + _loc9_[_loc22_].name + "</b>");
                           _loc4_ = _loc4_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.PET) + ")";
                           if(String(_loc9_[_loc22_].description).length > 0)
                           {
                              _loc4_ = _loc4_ + "<br><br>" + String(_loc9_[_loc22_].description);
                           }
                           break;
                        }
                        _loc22_++;
                     }
                  }
               }
         }
         return _loc4_;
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

