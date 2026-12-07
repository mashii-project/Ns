package ninjasaga.data
{
   import com.utils.Out;
   import ninjasaga.Central;
   
   public final class TooltipData
   {
      
      public static const TOOLTIP_TYPE_HAIR:String = "hair";
      
      public static const TOOLTIP_TYPE_CLOTHING:String = "set";
      
      public static const TOOLTIP_TYPE_WEAPON:String = "wpn";
      
      public static const TOOLTIP_TYPE_BACKITEM:String = "backitem";
      
      public static const TOOLTIP_TYPE_ACCESSORY:String = "accessory";
      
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
      
      private static function getEffectDescription(param1:Object) : String
      {
         var _loc2_:* = param1.amount;
         var _loc3_:* = param1.chance;
         var _loc4_:* = param1.duration;
         var _loc5_:* = Central.main.langLib.effectDataTxt(param1.type);
         if(!_loc5_)
         {
            return "[" + param1 + "]";
         }
         if(_loc2_ < 0)
         {
            _loc5_ = "<font color=\'#FF0000\'>" + _loc5_ + "</font>";
            _loc2_ *= -1;
            _loc5_ = _loc5_.replace("[increase]","[decrease]");
            _loc5_ = _loc5_.replace("[decrease]","[increase]");
            _loc5_ = _loc5_.replace("[up]","[down]");
            _loc5_ = _loc5_.replace("[down]","[up]");
         }
         else
         {
            _loc5_ = "<font color=\'#0000FF\'>" + _loc5_ + "</font>";
         }
         _loc5_ = _loc5_.replace("[chance]",_loc3_);
         _loc5_ = _loc5_.replace("[amount]",_loc2_);
         _loc5_ = _loc5_.replace("[100-amount]",100 - _loc2_);
         _loc5_ = _loc5_.replace("[duration]",_loc4_ - 1);
         _loc5_ = _loc5_.replace("[increase]",AppData.lang == AppData.ZH ? "增加" : "increase");
         _loc5_ = _loc5_.replace("[decrease]",AppData.lang == AppData.ZH ? "減少" : "decrease");
         _loc5_ = _loc5_.replace("[up]",AppData.lang == AppData.ZH ? "上升" : "");
         return _loc5_.replace("[down]",AppData.lang == AppData.ZH ? "下降" : "");
      }
      
      private static function getGearsetEffectDescription(param1:Object) : *
      {
         var _loc2_:String = Central.main.langLib.getGearsetText(param1.type);
         if(!_loc2_)
         {
            return "DEBUG: gearsetText[\"" + param1.type + "\"] not found";
         }
         _loc2_ = _loc2_.replace("[chance]",param1.chance);
         _loc2_ = _loc2_.replace("[duration]",param1.duration - 1);
         return _loc2_.replace("[amount]",param1.amount);
      }
      
      private static function getExtraEffectDescription(param1:Object) : *
      {
         var _loc2_:int = 0;
         var _loc3_:String = Central.main.langLib.getExtraEffectText(param1.type);
         var _loc4_:String = "";
         _loc2_ = 0;
         while(_loc2_ < param1.enemy.length)
         {
            _loc4_ += _loc4_ == "" ? Central.main.ENEMY_DATA.find(param1.enemy[_loc2_]).name : "/" + Central.main.ENEMY_DATA.find(param1.enemy[_loc2_]).name;
            _loc2_++;
         }
         if(!_loc3_)
         {
            return "";
         }
         _loc3_ = _loc3_.replace("[amount]",param1.amount);
         return _loc3_.replace("[enemy]",_loc4_);
      }
      
      public static function getItemTooltip(param1:String, param2:String, param3:String = "") : String
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:String = null;
         var _loc12_:String = null;
         var _loc13_:Array = null;
         var _loc14_:Array = null;
         var _loc15_:Array = null;
         var _loc16_:Object = null;
         var _loc17_:Object = null;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         var _loc20_:int = 0;
         var _loc21_:* = "";
         var _loc22_:String = "";
         var _loc23_:String = "";
         var _loc24_:Boolean = NinjaSaga.isTestMode;
         var _loc25_:Boolean = false;
         if(String(param3).length > 0)
         {
            _loc25_ = true;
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
                     _loc21_ = String("<b>" + _loc4_.description + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + String(Central.main.langLib.titleTxt(TitleData.HAIRSTYLE)).replace(":","") + ")";
                  }
                  if(Boolean(_loc4_.relate_set) && _loc4_.relate_set != "")
                  {
                     _loc21_ += getGearsetTooltip(_loc4_);
                  }
               }
               break;
            case TOOLTIP_TYPE_CLOTHING:
               _loc7_ = {};
               _loc7_ = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               if(_loc7_[param2])
               {
                  _loc4_ = _loc7_[param2];
               }
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + ")";
                     _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
                     }
                  }
                  if(Boolean(_loc4_.relate_set) && _loc4_.relate_set != "")
                  {
                     _loc21_ += getGearsetTooltip(_loc4_);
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.WEAPON) + ")";
                     _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     _loc21_ = _loc21_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc4_.damage + "</font>";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
                     }
                     if(Boolean(_loc4_.relate_set) && _loc4_.relate_set != "")
                     {
                        _loc21_ += getGearsetTooltip(_loc4_);
                     }
                     if(Boolean(_loc4_.extra_effect) && _loc4_.extra_effect != null)
                     {
                        _loc6_ = 0;
                        while(_loc6_ < _loc4_.extra_effect.enemy.length)
                        {
                           if(Central.main.extraData.activeEnemy.indexOf(_loc4_.extra_effect.enemy[_loc6_]) >= 0)
                           {
                              _loc21_ += getExtraEffectTooltip(_loc4_);
                              break;
                           }
                           _loc6_++;
                        }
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + ")";
                     _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc4_.description;
                     }
                     else
                     {
                        _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                     }
                     if(Boolean(_loc4_.relate_set) && _loc4_.relate_set != "")
                     {
                        _loc21_ += getGearsetTooltip(_loc4_);
                     }
                     if(Boolean(_loc4_.extra_effect) && _loc4_.extra_effect != null)
                     {
                        _loc6_ = 0;
                        while(_loc6_ < _loc4_.extra_effect.enemy.length)
                        {
                           if(Central.main.extraData.activeEnemy.indexOf(_loc4_.extra_effect.enemy[_loc6_]) >= 0)
                           {
                              _loc21_ += getExtraEffectTooltip(_loc4_);
                              break;
                           }
                           _loc6_++;
                        }
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_ACCESSORY:
               _loc4_ = Central.main.ACCESSORY_DATA.find(param2);
               if(_loc4_)
               {
                  if(Central.main.dataFilter(_loc4_) == false)
                  {
                     return null;
                  }
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ACCESSORY) + ")";
                     _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc4_.description;
                     }
                     else
                     {
                        _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                     }
                  }
                  if(Boolean(_loc4_.relate_set) && _loc4_.relate_set != "")
                  {
                     _loc21_ += getGearsetTooltip(_loc4_);
                  }
                  if(Boolean(_loc4_.extra_effect) && _loc4_.extra_effect != null)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc4_.extra_effect.enemy.length)
                     {
                        if(Central.main.extraData.activeEnemy.indexOf(_loc4_.extra_effect.enemy[_loc6_]) >= 0)
                        {
                           _loc21_ += getExtraEffectTooltip(_loc4_);
                           break;
                        }
                        _loc6_++;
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ITEM) + ")";
                     _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
                     }
                  }
                  if(Boolean(_loc4_.extra_effect) && _loc4_.extra_effect != null)
                  {
                     Out.debug(null,"hihi");
                     _loc6_ = 0;
                     while(_loc6_ < _loc4_.extra_effect.enemy.length)
                     {
                        Out.debug(null,"hihi999");
                        if(Central.main.extraData.activeEnemy.indexOf(_loc4_.extra_effect.enemy[_loc6_]) >= 0)
                        {
                           Out.debug(null,"hihi333");
                           _loc21_ += getExtraEffectTooltip(_loc4_);
                           break;
                        }
                        _loc6_++;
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc22_ = getSkillTypeName(_loc4_.type);
                     _loc9_ = int(_loc4_.damage);
                     if(_loc4_.skill_hit_num >= 2)
                     {
                        _loc9_ = Math.round(_loc4_.damage * _loc4_.skill_hit_num);
                     }
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + _loc22_ + ")";
                     _loc21_ = _loc21_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc4_.level;
                     if(Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341)) || Boolean(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE)) || Boolean(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP)))
                     {
                        _loc10_ = 0;
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
                        {
                           _loc10_ = Math.round(_loc4_.cp * 1.4);
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BattleData.SKILL_341))
                        {
                           _loc10_ = Math.round(_loc4_.cp * (int(Central.main.getMainChar().getBattleDebuff()[BattleData.SKILL_341].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleDebuffActive(BloodlineData.EFFECT_EXTRA_CP_USE))
                        {
                           _loc10_ = Math.round(_loc4_.cp * 2);
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP))
                        {
                           _loc10_ = Math.round(_loc4_.cp * (1 - int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_PET_SAVE_CP].amount) / 100));
                        }
                        if(Central.main.getMainChar().isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE))
                        {
                           _loc10_ = Math.round(_loc4_.cp * (int(Central.main.getMainChar().getBattleBuff()[BattleData.EFFECT_REDUCE_CP_REQUIRE].amount) / 100));
                        }
                        _loc21_ = _loc21_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc10_ + "</font>";
                     }
                     else
                     {
                        _loc21_ = _loc21_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc4_.cp + "</font>";
                     }
                     if(_loc4_.effect)
                     {
                        if(_loc4_.effect.type == SkillData.EFFECT_TYPE_HEAL)
                        {
                           _loc21_ = _loc21_ + "<br><font color=\'#33CC33\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + ": " + _loc9_ + "</font>";
                        }
                        else
                        {
                           _loc21_ = _loc21_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc9_ + "</font>";
                        }
                     }
                     else
                     {
                        _loc21_ = _loc21_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc9_ + "</font>";
                     }
                     _loc21_ = _loc21_ + "<br>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + _loc4_.cooldown;
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + _loc4_.description;
                     }
                     if(Boolean(_loc4_.extra_effect) && _loc4_.extra_effect != null)
                     {
                        _loc6_ = 0;
                        while(_loc6_ < _loc4_.extra_effect.enemy.length)
                        {
                           if(Central.main.extraData.activeEnemy.indexOf(_loc4_.extra_effect.enemy[_loc6_]) >= 0)
                           {
                              _loc21_ += getExtraEffectTooltip(_loc4_);
                              break;
                           }
                           _loc6_++;
                        }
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                  }
                  else
                  {
                     _loc11_ = "";
                     _loc12_ = "";
                     _loc13_ = [];
                     _loc14_ = [];
                     _loc15_ = [];
                     _loc16_ = _loc4_;
                     _loc17_ = _loc4_.effect[0];
                     if(param2 == "senjutsu_skill3000")
                     {
                        _loc17_.skill_sp = Central.main.getMainChar().maxSP;
                     }
                     _loc21_ = String("<b>" + _loc16_.name + "</b>");
                     if(_loc16_.senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                     {
                        _loc21_ = _loc21_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                        _loc21_ = _loc21_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                        _loc21_ = _loc21_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                        _loc21_ = _loc21_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                     }
                     else
                     {
                        if(_loc17_.skill_damage == 0)
                        {
                           _loc21_ = _loc21_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                        }
                        else
                        {
                           _loc21_ = _loc21_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(_loc17_.skill_damage) + "</font>";
                        }
                        if(_loc17_.skill_sp == 0)
                        {
                           _loc21_ = _loc21_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                        }
                        else
                        {
                           _loc21_ = _loc21_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": " + String(_loc17_.skill_sp) + "</font>";
                        }
                        _loc21_ = _loc21_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc16_.cooldown) + "</font>";
                     }
                     _loc11_ = _loc16_.tooltip;
                     if(String(_loc17_.effect_requirement_1).length > 0)
                     {
                        _loc13_ = _loc17_.effect_requirement_1.split("|");
                     }
                     if(String(_loc17_.effect_requirement_2).length > 0)
                     {
                        _loc14_ = _loc17_.effect_requirement_2.split("|");
                     }
                     if(String(_loc17_.effect_requirement_3).length > 0)
                     {
                        _loc15_ = _loc17_.effect_requirement_3.split("|");
                     }
                     _loc11_ = String(_loc11_).replace(/\[valCHANCETOEFFECT_1\]/g,Math.abs(_loc17_.effect_chancetoeffect_1));
                     _loc11_ = String(_loc11_).replace(/\[valCHANCETOEFFECT_2\]/g,Math.abs(_loc17_.effect_chancetoeffect_2));
                     _loc11_ = String(_loc11_).replace(/\[valCHANCETOEFFECT_3\]/g,Math.abs(_loc17_.effect_chancetoeffect_3));
                     _loc11_ = String(_loc11_).replace(/\[valCHANCETOHIT_1\]/g,Math.abs(_loc17_.effect_chancetohit_1));
                     _loc11_ = String(_loc11_).replace(/\[valCHANCETOHIT_2\]/g,Math.abs(_loc17_.effect_chancetohit_2));
                     _loc11_ = String(_loc11_).replace(/\[valCHANCETOHIT_3\]/g,Math.abs(_loc17_.effect_chancetohit_3));
                     _loc11_ = String(_loc11_).replace(/\[valAMOUNT_1\]/g,Math.abs(_loc17_.effect_amount_1));
                     _loc11_ = String(_loc11_).replace(/\[valAMOUNT_2\]/g,Math.abs(_loc17_.effect_amount_2));
                     _loc11_ = String(_loc11_).replace(/\[valAMOUNT_3\]/g,Math.abs(_loc17_.effect_amount_3));
                     _loc11_ = String(_loc11_).replace(/\[val100minusAMOUNT_1\]/g,String(100 - Number(_loc17_.effect_amount_1)));
                     _loc11_ = String(_loc11_).replace(/\[val100minusAMOUNT_2\]/g,String(100 - Number(_loc17_.effect_amount_2)));
                     _loc11_ = String(_loc11_).replace(/\[val100minusAMOUNT_3\]/g,String(100 - Number(_loc17_.effect_amount_3)));
                     _loc11_ = String(_loc11_).replace(/\[val100plusAMOUNT_1\]/g,String(100 + Number(_loc17_.effect_amount_1)));
                     _loc11_ = String(_loc11_).replace(/\[val100plusAMOUNT_2\]/g,String(100 + Number(_loc17_.effect_amount_2)));
                     _loc11_ = String(_loc11_).replace(/\[val100plusAMOUNT_3\]/g,String(100 + Number(_loc17_.effect_amount_3)));
                     _loc11_ = String(_loc11_).replace(/\[valTURN_1\]/g,Math.abs(int(_loc17_.duration_1) - 1));
                     _loc11_ = String(_loc11_).replace(/\[valTURN_2\]/g,Math.abs(int(_loc17_.duration_2) - 1));
                     _loc11_ = String(_loc11_).replace(/\[valTURN_3\]/g,Math.abs(int(_loc17_.duration_3) - 1));
                     _loc11_ = String(_loc11_).replace(/\[valDAMAGE\]/g,Math.abs(_loc17_.skill_damage));
                     _loc11_ = String(_loc11_).replace(/\[valLEVEL\]/g,Math.abs(_loc17_.skill_level));
                     if(_loc13_.length > 0)
                     {
                        _loc11_ = String(_loc11_).replace(/\[valreqAMOUNT_1\]/g,Math.abs(_loc13_[3]));
                     }
                     if(_loc14_.length > 0)
                     {
                        _loc11_ = String(_loc11_).replace(/\[valreqAMOUNT_2\]/g,Math.abs(_loc14_[3]));
                     }
                     if(_loc15_.length > 0)
                     {
                        _loc11_ = String(_loc11_).replace(/\[valreqAMOUNT_3\]/g,Math.abs(_loc15_[3]));
                     }
                     if(_loc11_ == "")
                     {
                        _loc21_ = String("<font size=\'13\'>" + _loc21_ + "</font>");
                     }
                     else
                     {
                        _loc21_ = String("<font size=\'13\'>" + _loc21_ + "<br>" + _loc11_ + "</font>");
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
                  if(_loc25_)
                  {
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc21_ = _loc21_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc20_ = int(_loc4_.special_class);
                     _loc22_ = String(Central.main.langLib.get(1580)[_loc20_ - 1]);
                     switch(param2)
                     {
                        case "skill2004":
                           _loc18_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc18_ < 0)
                           {
                              _loc18_ = 0;
                           }
                           _loc19_ = 700 + _loc18_ * 64;
                           break;
                        case "skill2000":
                           _loc18_ = int(Central.main.getMainChar().getLevel()) - 60;
                           if(_loc18_ < 0)
                           {
                              _loc18_ = 0;
                           }
                           _loc19_ = 1000 + _loc18_ * 70;
                     }
                     _loc21_ = String("<b>" + _loc4_.name + "</b>");
                     _loc21_ = _loc21_ + "<br>(" + _loc22_ + ")";
                     if(String(_loc4_.description).length > 0)
                     {
                        _loc21_ = _loc21_ + "<br><br>" + String(_loc4_.description).replace("[valamount]",_loc19_.toString()).replace("[valamount]",_loc19_.toString());
                     }
                  }
               }
               break;
            case TOOLTIP_TYPE_PET:
               _loc8_ = Central.main.PET_DATA.toArray();
               if(_loc8_)
               {
                  if(_loc8_.length > 0)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc8_.length)
                     {
                        if(Central.main.dataFilter(_loc8_[_loc6_]) == false)
                        {
                           return null;
                        }
                        if(_loc8_[_loc6_].id == param2)
                        {
                           if(_loc25_)
                           {
                              _loc21_ = String("<b>" + _loc8_[_loc6_].name + "</b>");
                              _loc21_ = _loc21_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[5]);
                              break;
                           }
                           _loc21_ = String("<b>" + _loc8_[_loc6_].name + "</b>");
                           _loc21_ = _loc21_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.PET) + ")";
                           if(String(_loc8_[_loc6_].description).length > 0)
                           {
                              _loc21_ = _loc21_ + "<br><br>" + String(_loc8_[_loc6_].description);
                           }
                           break;
                        }
                        _loc6_++;
                     }
                  }
               }
         }
         return _loc21_;
      }
      
      private static function getGearsetTooltip(param1:Object) : String
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:String = "";
         var _loc8_:Object = Central.main.getMainChar().getGearset();
         var _loc9_:String = "gearset" + param1.relate_set;
         var _loc10_:Object = Central.main.GEAR_SET_DATA.find(_loc9_);
         var _loc11_:int = _loc8_[_loc9_] ? int(_loc8_[_loc9_]) : 0;
         var _loc12_:Array = _loc10_.member_list;
         _loc7_ += "<br><br><b>" + _loc10_.name + "(" + _loc11_ + "/" + (_loc10_.effect.length + 1) + ")</b></br></br>";
         _loc2_ = 0;
         while(_loc2_ < _loc12_.length)
         {
            _loc3_ = Central.main.toolkit.getItemDataByID(_loc12_[_loc2_]);
            if(_loc3_ !== null)
            {
               if(!(_loc3_.gender != null && _loc3_.gender != Central.main.getMainChar().getGender()))
               {
                  _loc4_ = Central.main.toolkit.getItemType(_loc12_[_loc2_]);
                  _loc5_ = "";
                  switch(_loc4_)
                  {
                     case InventoryData.TYPE_WEAPON:
                        _loc5_ = Central.main.getMainChar().getWeapon();
                        break;
                     case InventoryData.TYPE_BACK_ITEM:
                        _loc5_ = Central.main.getMainChar().getBackItem();
                        break;
                     case InventoryData.TYPE_HAIR:
                        _loc5_ = Central.main.HAIR_DATA ? Central.main.toolkit.getIDBySubData("swfName",Central.main.getMainChar().getHair().replace("hair_",""),Central.main.HAIR_DATA) : "";
                        break;
                     case InventoryData.TYPE_BODY_SET:
                        _loc5_ = Central.main.getMainChar().getBodySet();
                        break;
                     case InventoryData.TYPE_ACCESSORY:
                        _loc5_ = Central.main.getMainChar().getAccessory();
                  }
                  if(_loc5_ == _loc12_[_loc2_])
                  {
                     _loc6_++;
                     _loc7_ += "<br><font color=\'#33CC33\'><b>" + _loc3_.name + "</b></font></br>";
                  }
                  else
                  {
                     _loc7_ += "<br><font color=\'#999999\'><b>" + _loc3_.name + "</b></font></br>";
                  }
               }
            }
            _loc2_++;
         }
         _loc7_ += "<br><br><b>" + (AppData.lang == AppData.ZH ? "套裝效果(" : "Set Effect(s)(") + (_loc6_ > 0 ? _loc6_ - 1 : 0) + "/" + _loc10_.effect.length + ")</b></br></br>";
         _loc2_ = 0;
         while(_loc2_ < _loc10_.effect.length)
         {
            if(_loc6_ - 1 > _loc2_)
            {
               _loc7_ += "<br><font color=\'#33CC33\'><b>" + getGearsetEffectDescription(_loc10_.effect[_loc2_]) + "</b></font></br>";
            }
            else
            {
               _loc7_ += "<br><font color=\'#999999\'><b>" + getGearsetEffectDescription(_loc10_.effect[_loc2_]) + "</b></font></br>";
            }
            _loc2_++;
         }
         return _loc7_;
      }
      
      private static function getExtraEffectTooltip(param1:Object) : String
      {
         var _loc2_:int = 0;
         var _loc3_:String = "";
         var _loc4_:String = "";
         _loc3_ += "<br><br><b>" + (AppData.lang == AppData.ZH ? "額外效果" : "Extra Effect") + "</b></br></br>";
         _loc3_ += "<br>" + (AppData.lang == AppData.ZH ? "有效目標:" : "Target Enemy:") + "</br>";
         _loc2_ = 0;
         while(_loc2_ < param1.extra_effect.enemy.length)
         {
            _loc4_ += _loc4_ == "" ? Central.main.ENEMY_DATA.find(param1.extra_effect.enemy[_loc2_]).name : "/" + Central.main.ENEMY_DATA.find(param1.extra_effect.enemy[_loc2_]).name;
            _loc2_++;
         }
         _loc3_ += "<br>" + _loc4_ + "</br>";
         _loc3_ += "<br><font color=\'#33CC33\'>" + getExtraEffectDescription(param1.extra_effect) + "</font></br>";
         return _loc3_ + ("<br><br>**" + (AppData.lang == AppData.ZH ? "以上額外效果只在 " + param1.extra_effect.event_name + " 期間生效**" : "Above extra effect only active during " + param1.extra_effect.event_name + " **") + "</br></br>");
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

