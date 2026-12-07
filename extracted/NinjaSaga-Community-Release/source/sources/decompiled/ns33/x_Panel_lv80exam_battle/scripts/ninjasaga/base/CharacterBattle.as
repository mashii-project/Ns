package ninjasaga.base
{
   import com.utils.NumberUtil;
   import com.utils.Out;
   import ninjasaga.Battle;
   import ninjasaga.Central;
   import ninjasaga.Main;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   public class CharacterBattle extends CharacterDisplay
   {
      
      public function CharacterBattle()
      {
         super();
      }
      
      public function nextRound(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:Object = null;
         var _loc11_:String = null;
         if(param1 == null)
         {
            Out.error(this,"nextRound :: roundObj is null");
            return;
         }
         if(param1.purify != null)
         {
            if(Battle.type == Battle.TYPE_NETWORK)
            {
               this.clearAllDebuff();
            }
            this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(356));
            if(param1.purify.restoreHp != null)
            {
               if(param1.purify.restoreHp > 0)
               {
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     this.updateHP(param1.purify.restoreHp);
                  }
                  this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(483) + " " + param1.purify.restoreHp));
               }
               this.updateBattleFrame();
               Main.updateMenu();
            }
         }
         if(Battle.type == Battle.TYPE_NETWORK)
         {
            this.reduceSkillCooldown(1);
         }
         if(param1.buff != null)
         {
            _loc4_ = param1.buff;
            _loc2_ = 0;
            while(_loc2_ < _loc4_.length)
            {
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  this.setBattleBuff(_loc4_[_loc2_]);
               }
               _loc2_++;
            }
         }
         if(param1.debuff != null)
         {
            _loc5_ = param1.debuff;
            _loc2_ = 0;
            while(_loc2_ < _loc5_.length)
            {
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  this.setBattleDebuff(_loc5_[_loc2_]);
               }
               _loc2_++;
            }
         }
         this.nextBattleRound();
         var _loc12_:Boolean = true;
         if(param1.restore != null)
         {
            _loc6_ = int(param1.restore.hp);
            _loc7_ = int(param1.restore.cp);
            if(_loc6_ != 0)
            {
               if(_loc6_ > 0)
               {
                  _loc8_ = "+";
               }
               if(_loc6_ < 0)
               {
                  _loc8_ = "-";
               }
               this.showOverheadNumber(Timeline.WORD,_loc8_ + Math.abs(_loc6_) + " " + String(Central.main.langLib.get(483)).replace("+",""));
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  this.updateHP(_loc6_);
               }
            }
            if(_loc7_ != 0)
            {
               if(_loc7_ > 0)
               {
                  _loc8_ = "+";
               }
               if(_loc7_ < 0)
               {
                  _loc8_ = "-";
               }
               this.showOverheadNumber(Timeline.WORD,_loc8_ + _loc7_ + " " + String(Central.main.langLib.get(350)).replace("+",""));
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  this.updateCP(_loc7_);
               }
            }
            if(param1.restore.arr != null)
            {
               _loc9_ = param1.restore.arr;
               _loc6_ = 0;
               _loc7_ = 0;
               _loc2_ = 0;
               while(_loc2_ < _loc9_.length)
               {
                  _loc10_ = _loc9_[_loc2_];
                  if(!_loc12_ && _loc10_.hp < 0)
                  {
                     _loc10_.hp = 0;
                  }
                  switch(_loc10_.type)
                  {
                     case BattleData.EFFECT_BURN:
                     case BattleData.EFFECT_BURN_FIX_NUM:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(375)).replace("[valamount]",String(_loc10_.hp)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_DAMAGE_HP_FIX_NUM:
                        this.showOverheadNumber(Timeline.WORD,String(String(_loc10_.hp) + Central.main.langLib.titleTxt(TitleData.HP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_POISON:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(376)).replace("[valamount]",String(_loc10_.hp)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_SOUL_CHAINS_BUNDLE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(377)).replace("[valamount]",String(_loc10_.hp)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_PARASITE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(378)).replace("[valamount]",String(_loc10_.hp)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_BURNING:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(379)).replace("[valamount]",String(_loc10_.hp)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_PET_BURN:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(379)).replace("[valamount]",String(_loc10_.hp)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_COLLIDING_WAVE:
                     case BattleData.EFFECT_CLEARBUFF_REDUCE_HP_CP:
                     case BattleData.EFFECT_REDUCE_HP_CP:
                        this.showOverheadNumber(Timeline.WORD,String(_loc10_.hp.toString() + Central.main.langLib.titleTxt(TitleData.HP) + ", " + _loc10_.cp.toString() + Central.main.langLib.titleTxt(TitleData.CP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        _loc7_ += Math.round(_loc10_.cp);
                        break;
                     case BattleData.EFFECT_CATALYTIC_MATTER:
                        this.showOverheadNumber(Timeline.WORD,String(_loc10_.hp.toString() + Central.main.langLib.titleTxt(TitleData.HP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BloodlineData.EFFECT_UPDATE_HP:
                        if(int(_loc10_.hp) > 0)
                        {
                           _loc3_ = "+" + _loc10_.hp + " " + String(Central.main.langLib.get(483)).replace("+","");
                        }
                        else
                        {
                           _loc3_ = _loc10_.hp + " " + String(Central.main.langLib.get(483)).replace("+","");
                        }
                        if(_loc10_.skill == "skill1019")
                        {
                           _loc3_ = Central.main.langLib.get(753) + " " + _loc3_;
                        }
                        this.showOverheadNumber(Timeline.WORD,_loc3_);
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BloodlineData.EFFECT_UPDATE_CP:
                        if(int(_loc10_.cp) > 0)
                        {
                           _loc3_ = "+" + _loc10_.cp + " " + Central.main.langLib.get(295);
                        }
                        else
                        {
                           _loc3_ = _loc10_.cp + " " + Central.main.langLib.get(295);
                        }
                        this.showOverheadNumber(Timeline.WORD,_loc3_);
                        break;
                     case BattleData.EFFECT_HEAL_OVER_TIME:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(596)));
                     case BattleData.EFFECT_PET_HEAL:
                     case BattleData.EFFECT_HEAL_OVER_TIME_NPC:
                     case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM:
                     case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM_DARKNESS:
                        _loc6_ += _loc10_.hp;
                        break;
                     case BattleData.SKILL_377:
                        this.showOverheadNumber(Timeline.WORD,String(_loc10_.hp.toString() + Central.main.langLib.titleTxt(TitleData.HP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_DOT_HP:
                        this.showOverheadNumber(Timeline.WORD,String(_loc10_.hp.toString() + Central.main.langLib.titleTxt(TitleData.HP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_WIND_PEACE:
                     case BattleData.EFFECT_WIND_PEACE_2:
                     case BattleData.EFFECT_WIND_PEACE_3:
                     case BattleData.EFFECT_WIND_PEACE_4:
                        this.showOverheadNumber(Timeline.WORD,"+" + String(_loc10_.cp.toString() + Central.main.langLib.titleTxt(TitleData.CP)));
                        _loc7_ += Math.round(_loc10_.cp);
                        break;
                     case BattleData.EFFECT_REGENERATE_HP:
                        this.showOverheadNumber(Timeline.WORD,"+" + String(_loc10_.hp.toString() + Central.main.langLib.titleTxt(TitleData.HP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_REGENERATE_CHAKRA:
                        this.showOverheadNumber(Timeline.WORD,"+" + String(_loc10_.cp.toString() + Central.main.langLib.titleTxt(TitleData.CP)));
                        _loc7_ += Math.round(_loc10_.cp);
                        break;
                     case BattleData.SKILL_335:
                        this.showOverheadNumber(Timeline.WORD,"+" + String(_loc10_.hp.toString() + Central.main.langLib.titleTxt(TitleData.HP)));
                        _loc6_ += Math.round(_loc10_.hp);
                        break;
                     case BattleData.EFFECT_DAMAGE_DELAY:
                        if(Boolean(_loc10_.hp) && _loc10_.hp != 0)
                        {
                           this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1807)[3] + "(" + String(_loc10_.hp.toString()) + Central.main.langLib.titleTxt(TitleData.HP) + ")");
                           _loc6_ += Math.round(_loc10_.hp);
                        }
                  }
                  this.showOverheadNumber(Timeline.HEAL,_loc10_.hp);
                  _loc2_++;
               }
            }
         }
         if(this.battleBuff)
         {
            for(_loc11_ in this.battleBuff)
            {
               if(!this.battleBuff[_loc11_])
               {
                  continue;
               }
               if(this.battleBuff[_loc11_].duration <= 0)
               {
                  continue;
               }
               switch(_loc11_)
               {
                  case BattleData.EFFECT_DAMAGE_DELAY:
                     this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1844) + Number(-this.battleBuff[_loc11_].intmem1).toString() + "/" + Number(this.battleBuff[_loc11_].intmem2).toString());
                     _loc6_ = int(this.battleBuff[_loc11_].intmem1);
               }
            }
         }
         Out.debug(this,"hpAmount = " + _loc6_);
         if(Battle.type == Battle.TYPE_NETWORK)
         {
            if(_loc6_ != 0)
            {
               this.updateHP(_loc6_);
            }
            if(_loc7_ != 0)
            {
               this.updateCP(_loc7_);
            }
            Central.battle.syncHpCpCommandAction();
         }
         this.updateBattleFrame();
         Main.updateMenu();
      }
      
      public function nextBattleRound() : void
      {
         var _loc1_:String = null;
         var _loc2_:Number = NaN;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = "";
         var _loc9_:Array = [];
         var _loc10_:String = "";
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:* = "";
         var _loc14_:String = "";
         var _loc15_:Number = 0;
         var _loc16_:String = "";
         var _loc17_:Number = 0;
         var _loc18_:Array = null;
         var _loc19_:int = 0;
         var _loc20_:Number = 0;
         var _loc21_:Array = [];
         if(Central.main.senjutsuFeature)
         {
            showCharacterSenjutsuBuffAndDebuff();
         }
         for(_loc1_ in this.battleBuff)
         {
            if(this.battleBuff[_loc1_])
            {
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  if(this.battleBuff[_loc1_].duration <= BloodlineData.PASSIVE_BUFF_IDENTIFIER)
                  {
                  }
               }
               if(this.battleBuff[_loc1_].duration > 0)
               {
                  switch(_loc1_)
                  {
                     case BattleData.EFFECT_REWIND:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(800));
                        if(Battle.type == Battle.TYPE_NETWORK)
                        {
                           this.reduceSkillCooldown(this.battleBuff[_loc1_].amount,BattleData.REDUCETYPE_SKILL);
                        }
                        break;
                     case BattleData.EFFECT_PET_LIGHTNING:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(875) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(330)));
                        break;
                     case BattleData.EFFECT_DAMAGE_BONUS:
                     case BattleData.EFFECT_PET_DAMAGE_BONUS:
                     case BattleData.SKILL_369:
                     case BattleData.SKILL_501:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(330) + "(" + this.battleBuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.EFFECT_PET_SAVE_CP:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(805) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_ATTENTION:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(807) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_DAMAGE_REDUCTION:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(322) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_DRAIN_HP_KEKKAI:
                     case BattleData.EFFECT_ALL_CP_DRAIN_HP:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(878)));
                        break;
                     case BattleData.EFFECT_PET_DAMAGE_TO_CP:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(832) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_DAMAGE_REDUCTION:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(322) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_ATTACK_MODE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(881) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_DEFENCE_MODE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(883) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_SERENE_MIND:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(622) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_ENERGIZE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(893) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_DEBUFF_RESIST:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(822) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_GUARD:
                     case BattleData.EFFECT_ALL_CP_GUARD_RESIST:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(636)));
                        break;
                     case BattleData.EFFECT_BUNNY_FRENZY:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(834) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_BATTLE_BUNNY_FRENZY:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1871) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_REFLECT_ATTACK:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(873) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_BLOOD_FEED:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(683) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_CRIT_CHANCE_DMG:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(292) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(747) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleBuff[_loc1_].duration))));
                        break;
                     case BattleData.SKILL_302:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1358) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.SKILL_234:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(807) + "(" + battleBuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.EFFECT_CATALYTIC_MATTER:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(814) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.SKILL_307:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(322) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.SKILL_268:
                     case BattleData.SKILL_268_2:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1363) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_MANA_SHIELD:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(594) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_REGENERATE_CHAKRA:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(324) + "(" + battleBuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_WIND_PEACE:
                     case BattleData.EFFECT_WIND_PEACE_2:
                     case BattleData.EFFECT_WIND_PEACE_3:
                     case BattleData.EFFECT_WIND_PEACE_4:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(324));
                        break;
                     case BattleData.EFFECT_DODGE_BONUS:
                     case BattleData.EFFECT_ALL_CP_DODGE_BONUS:
                     case BattleData.EFFECT_PET_DODGE_BONUS:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(306));
                        break;
                     case BattleData.EFFECT_FIRE_ENERGY_EXCITATION:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(613));
                        break;
                     case BattleData.EFFECT_BERSERKER_MODE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(599));
                        break;
                     case BattleData.EFFECT_THUNDERSTORM_MODE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(601));
                        break;
                     case BattleData.SKILL_251:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(748));
                        break;
                     case BattleData.SKILL_285:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1355));
                        this.syncCoolDown();
                     case BattleData.EFFECT_ADD_PURIFY_CHANCE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1688));
                        break;
                     case BattleData.EFFECT_ACCURATE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(735));
                        break;
                     case BattleData.EFFECT_ADD_CRITICAL_CHANCE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(292));
                        break;
                     case BattleData.EFFECT_HALFHP_DAMAGE_REDUCTION:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(748));
                        break;
                     case BattleData.EFFECT_DAMAGE_DELAY:
                  }
                  _loc9_ = [];
                  _loc8_ = "";
                  _loc9_ = _loc1_.split(".");
                  if(Boolean(_loc9_) && _loc9_.length > 0)
                  {
                     _loc8_ = _loc9_[0];
                  }
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     if(_loc9_.indexOf("skill1005") >= 0)
                     {
                        _loc8_ = "";
                     }
                  }
                  if(Boolean(_loc8_) && Boolean(this.battleBuff[_loc1_].chancetoeffect) && this.battleBuff[_loc1_].chancetoeffect > 0)
                  {
                     _loc2_ = NumberUtil.getRandom();
                     if(_loc2_ <= this.battleBuff[_loc1_].chancetoeffect / 100)
                     {
                        switch(_loc8_)
                        {
                           case BloodlineData.EFFECT_UPDATE_HP:
                              _loc11_ = 0;
                              _loc11_ = Math.round(this.maxHP * (this.battleBuff[_loc1_].amount / 100));
                              this.updateHP(_loc11_);
                              _loc10_ = "";
                              if(_loc11_ > 0)
                              {
                                 _loc10_ = "+" + _loc11_ + " " + String(Central.main.langLib.get(483)).replace("+","");
                              }
                              else
                              {
                                 _loc10_ = _loc11_ + " " + String(Central.main.langLib.get(483)).replace("+","");
                              }
                              if(_loc9_[1] == "skill1019")
                              {
                                 _loc10_ = Central.main.langLib.get(753) + " " + _loc10_;
                              }
                              this.showOverheadNumber(Timeline.WORD,_loc10_);
                              this.updateBattleFrame();
                              Main.updateMenu();
                              break;
                           case BloodlineData.EFFECT_UPDATE_CP:
                              _loc12_ = 0;
                              _loc12_ = Math.round(this.maxCP * (this.battleBuff[_loc1_].amount / 100));
                              this.updateCP(_loc12_);
                              _loc10_ = "";
                              if(_loc12_ > 0)
                              {
                                 _loc10_ = "+" + _loc12_ + " " + Central.main.langLib.get(295);
                              }
                              else
                              {
                                 _loc10_ = _loc12_ + " " + Central.main.langLib.get(295);
                              }
                              this.showOverheadNumber(Timeline.WORD,_loc10_);
                              this.updateBattleFrame();
                              Main.updateMenu();
                              break;
                           case BloodlineData.EFFECT_MAX_CP_RECOVER:
                              this.updateCP(0);
                              this.updateBattleFrame();
                              Main.updateMenu();
                        }
                     }
                  }
               }
               _loc15_ = 0;
               _loc16_ = "";
               if(this.battleBuff[_loc1_].duration <= 0)
               {
                  if(this.battleBuff[_loc1_].amount)
                  {
                     _loc15_ = Number(this.battleBuff[_loc1_].amount);
                  }
                  if(this.battleBuff[_loc1_].requirement)
                  {
                     _loc16_ = this.battleBuff[_loc1_].requirement;
                  }
                  this.battleBuff[_loc1_] = null;
                  switch(_loc1_)
                  {
                     case BattleData.SKILL_285:
                        this.syncCoolDown();
                        break;
                     case BattleData.EFFECT_DAMAGE_REDUCTION:
                     case BattleData.EFFECT_DAMAGE_BONUS:
                     case BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM:
                     case BattleData.EFFECT_PET_DAMAGE_BONUS:
                     case BattleData.SKILL_369:
                     case BattleData.EFFECT_DODGE_BONUS:
                     case BattleData.EFFECT_PET_DODGE_BONUS:
                     case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                     case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                     case BattleData.EFFECT_COMBUSTION:
                     case BattleData.EFFECT_GATE_OPENING:
                     case BattleData.EFFECT_REACTIVE_FORCE:
                     case BattleData.EFFECT_MANA_SHIELD:
                     case BattleData.EFFECT_HEAL_OVER_TIME:
                     case BattleData.EFFECT_BERSERKER_MODE:
                     case BattleData.EFFECT_THUNDERSTORM_MODE:
                     case BattleData.EFFECT_PET_ATTENTION:
                     case BattleData.EFFECT_COMPLETE_GUARD:
                     case BattleData.EFFECT_CATALYTIC_MATTER:
                     case BattleData.EFFECT_PET_DEBUFF_RESIST:
                     case BattleData.EFFECT_PET_DAMAGE_REDUCTION:
                     case BattleData.EFFECT_PET_HEAL:
                     case BattleData.EFFECT_PET_DAMAGE_TO_CP:
                     case BattleData.EFFECT_PET_SAVE_CP:
                     case BattleData.EFFECT_PET_REFLECT_ATTACK:
                     case BattleData.EFFECT_PET_LIGHTNING:
                     case BattleData.EFFECT_PET_DRAIN_HP_KEKKAI:
                     case BattleData.EFFECT_FRENZY:
                     case BattleData.EFFECT_SERENE_MIND:
                     case BattleData.EFFECT_ATTACK_MODE:
                     case BattleData.EFFECT_DEFENCE_MODE:
                     case BattleData.EFFECT_PET_ENERGIZE:
                     case BattleData.EFFECT_GUARD:
                     case BattleData.EFFECT_BUNNY_FRENZY:
                     case BattleData.EFFECT_BATTLE_BUNNY_FRENZY:
                     case BattleData.EFFECT_EXTRA_CP_RECOVER:
                     case BattleData.EFFECT_BLOOD_FEED:
                     case BattleData.EFFECT_CRIT_CHANCE_DMG:
                     case BattleData.SKILL_307:
                  }
                  _loc13_ = "";
                  _loc14_ = "";
                  _loc8_ = "";
                  _loc9_ = [];
                  _loc9_ = _loc1_.split(".");
                  if(Boolean(_loc9_) && _loc9_.length > 0)
                  {
                     _loc8_ = _loc9_[0];
                  }
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     if(_loc9_.indexOf("skill1005") >= 0)
                     {
                        _loc8_ = "";
                     }
                  }
                  if(Boolean(_loc8_) && _loc8_ != "")
                  {
                     if(_loc15_ > 0)
                     {
                        _loc14_ = "+";
                     }
                     switch(_loc8_)
                     {
                        case BloodlineData.EFFECT_ACCURATE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(735);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(287);
                           }
                           break;
                        case BloodlineData.EFFECT_CAPTURE:
                           _loc13_ = Central.main.langLib.get(736);
                           break;
                        case BloodlineData.EFFECT_CLEAR_BUFF:
                           _loc13_ = Central.main.langLib.get(737);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_CP:
                           _loc13_ = Central.main.langLib.get(738);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_HP:
                           _loc13_ = Central.main.langLib.get(739);
                           break;
                        case BloodlineData.EFFECT_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(740);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(670);
                           }
                           break;
                        case BloodlineData.EFFECT_DODGE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(741);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(799);
                           }
                           break;
                        case BloodlineData.EFFECT_MAX_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MAX_CP_RECOVER:
                           _loc13_ = Central.main.langLib.get(742);
                           break;
                        case BloodlineData.EFFECT_MAX_HP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MERIDIAN_BLOCK:
                           break;
                        case BloodlineData.EFFECT_MODIFY_COOLDOWN:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(744);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(800);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(745);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(746);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(747);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(688);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(802);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(803);
                           }
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER:
                           _loc13_ = Central.main.langLib.get(749);
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER:
                           _loc13_ = Central.main.langLib.get(750);
                           break;
                        case BloodlineData.EFFECT_REFLECT_DAMAGE:
                           _loc13_ = Central.main.langLib.get(751);
                           break;
                        case BloodlineData.EFFECT_REFLECT_GENJUTSU:
                           _loc13_ = Central.main.langLib.get(752);
                           break;
                        case BloodlineData.EFFECT_STUN:
                           _loc13_ = Central.main.langLib.get(281);
                           break;
                        case BloodlineData.EFFECT_UPDATE_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_UPDATE_HP:
                           _loc13_ = "";
                           if(_loc9_[1] == "skill1019")
                           {
                              _loc13_ = Central.main.langLib.get(753);
                           }
                           break;
                        case BloodlineData.EFFECT_RESTRICT_CHARGE:
                           _loc13_ = Central.main.langLib.get(754);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(755);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(804);
                           }
                           break;
                        case BloodlineData.EFFECT_RESIST_DEBUFF:
                           _loc13_ = Central.main.langLib.get(756);
                           break;
                        case BloodlineData.EFFECT_DRAIN_HP:
                           _loc13_ = Central.main.langLib.get(757);
                           break;
                        case BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(758);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(806);
                           }
                           break;
                        case BloodlineData.EFFECT_INTERNAL_INJURY:
                           _loc13_ = Central.main.langLib.get(648);
                           break;
                        case BloodlineData.EFFECT_RESURRECTION:
                           _loc13_ = Central.main.langLib.get(759);
                           break;
                        case BloodlineData.EFFECT_COPY_JUTSU:
                           _loc13_ = Central.main.langLib.get(760);
                           break;
                        case BloodlineData.EFFECT_TITAN:
                           _loc13_ = Central.main.langLib.get(761);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CP_USE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(805);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(762);
                           }
                           break;
                        case BloodlineData.EFFECT_EXTREME:
                           _loc13_ = Central.main.langLib.get(763);
                           _loc7_ = Central.battle.getShowEffectChar();
                           if(_loc7_ == Central.main.getMainChar().getCharacterId())
                           {
                              Central.main.extream_mode = false;
                           }
                           break;
                        case BloodlineData.EFFECT_HALLUCINATIONS:
                           _loc13_ = Central.main.langLib.get(734);
                     }
                     if(_loc13_ != "")
                     {
                        _loc13_ = _loc13_ + " " + Central.main.langLib.get(647);
                        if(_loc18_)
                        {
                           _loc19_ = 0;
                           while(_loc19_ < _loc18_.length)
                           {
                              _loc19_++;
                           }
                        }
                     }
                  }
               }
               else
               {
                  _loc15_ = 0;
                  _loc16_ = "";
                  _loc17_ = 0;
                  if(this.battleBuff[_loc1_].amount)
                  {
                     _loc15_ = Number(this.battleBuff[_loc1_].amount);
                  }
                  if(this.battleBuff[_loc1_].requirement)
                  {
                     _loc16_ = this.battleBuff[_loc1_].requirement;
                  }
                  if(this.battleBuff[_loc1_].duration)
                  {
                     _loc17_ = Number(this.battleBuff[_loc1_].duration);
                  }
                  _loc13_ = "";
                  _loc14_ = "";
                  _loc8_ = "";
                  _loc9_ = [];
                  _loc9_ = _loc1_.split(".");
                  if(Boolean(_loc9_) && _loc9_.length > 0)
                  {
                     _loc8_ = _loc9_[0];
                  }
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     if(_loc9_.indexOf("skill1005") >= 0)
                     {
                        _loc8_ = "";
                     }
                  }
                  if(Boolean(_loc8_) && Boolean(_loc8_ != "") && _loc17_ <= BloodlineData.PASSIVE_BUFF_IDENTIFIER)
                  {
                     if(_loc15_ > 0)
                     {
                        _loc14_ = "+";
                     }
                     switch(_loc8_)
                     {
                        case BloodlineData.EFFECT_ACCURATE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(735);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(287);
                           }
                           break;
                        case BloodlineData.EFFECT_CAPTURE:
                           _loc13_ = Central.main.langLib.get(736);
                           break;
                        case BloodlineData.EFFECT_CLEAR_BUFF:
                           _loc13_ = Central.main.langLib.get(737);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_CP:
                           _loc13_ = Central.main.langLib.get(738);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_HP:
                           _loc13_ = Central.main.langLib.get(739);
                           break;
                        case BloodlineData.EFFECT_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(740);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(670);
                           }
                           break;
                        case BloodlineData.EFFECT_DODGE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(741);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(799);
                           }
                           break;
                        case BloodlineData.EFFECT_MAX_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MAX_CP_RECOVER:
                           _loc13_ = Central.main.langLib.get(742);
                           break;
                        case BloodlineData.EFFECT_MAX_HP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MODIFY_COOLDOWN:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(744);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(800);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(745);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(746);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(747);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(688);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(802);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(803);
                           }
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER:
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER:
                           break;
                        case BloodlineData.EFFECT_REFLECT_DAMAGE:
                           _loc13_ = Central.main.langLib.get(751);
                           break;
                        case BloodlineData.EFFECT_REFLECT_GENJUTSU:
                           _loc13_ = Central.main.langLib.get(752);
                           break;
                        case BloodlineData.EFFECT_STUN:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_UPDATE_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_UPDATE_HP:
                           _loc13_ = "";
                           if(_loc9_[1] == "skill1019")
                           {
                              _loc13_ = "";
                           }
                           break;
                        case BloodlineData.EFFECT_RESTRICT_CHARGE:
                           _loc13_ = Central.main.langLib.get(754);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(755);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(804);
                           }
                           break;
                        case BloodlineData.EFFECT_RESIST_DEBUFF:
                           _loc13_ = Central.main.langLib.get(756);
                           break;
                        case BloodlineData.EFFECT_DRAIN_HP:
                           _loc13_ = Central.main.langLib.get(757);
                           break;
                        case BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(758);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(806);
                           }
                           break;
                        case BloodlineData.EFFECT_INTERNAL_INJURY:
                           _loc13_ = Central.main.langLib.get(648);
                           break;
                        case BloodlineData.EFFECT_RESURRECTION:
                           _loc13_ = Central.main.langLib.get(759);
                           break;
                        case BloodlineData.EFFECT_COPY_JUTSU:
                           _loc13_ = Central.main.langLib.get(760);
                           break;
                        case BloodlineData.EFFECT_TITAN:
                           _loc13_ = Central.main.langLib.get(761);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CP_USE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(805);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(762);
                           }
                           break;
                        case BloodlineData.EFFECT_EXTREME:
                           _loc13_ = Central.main.langLib.get(763);
                           break;
                        case BloodlineData.EFFECT_HALLUCINATIONS:
                           _loc13_ = Central.main.langLib.get(734);
                     }
                     if(_loc13_ != "")
                     {
                        _loc13_ = _loc13_ + "(" + String(_loc17_) + ")";
                        if(_loc18_)
                        {
                           _loc19_ = 0;
                           while(_loc19_ < _loc18_.length)
                           {
                              this.showOverheadNumber(Timeline.WORD,_loc18_[_loc19_] + " " + _loc13_);
                              _loc19_++;
                           }
                        }
                        else
                        {
                           this.showOverheadNumber(Timeline.WORD,_loc13_);
                        }
                     }
                  }
               }
            }
         }
         for(_loc1_ in this.battleDebuff)
         {
            if(this.battleDebuff[_loc1_])
            {
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  if(this.battleDebuff[_loc1_].duration <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
                  {
                  }
               }
               if(this.battleDebuff[_loc1_].duration <= 0)
               {
                  _loc15_ = 0;
                  _loc16_ = "";
                  if(this.battleDebuff[_loc1_].amount)
                  {
                     _loc15_ = Number(this.battleDebuff[_loc1_].amount);
                  }
                  if(this.battleDebuff[_loc1_].requirement)
                  {
                     _loc16_ = this.battleDebuff[_loc1_].requirement;
                  }
                  this.battleDebuff[_loc1_] = null;
                  switch(_loc1_)
                  {
                     case BattleData.EFFECT_BLEEDING:
                     case BattleData.EFFECT_BLEEDING_FIX_NUM:
                     case BattleData.EFFECT_PET_BLEEDING:
                     case BattleData.EFFECT_BURN:
                     case BattleData.EFFECT_BLIND:
                     case BattleData.EFFECT_BUNDLE:
                     case BattleData.SKILL_377:
                     case BattleData.EFFECT_POISON:
                     case BattleData.EFFECT_FEAR:
                     case BattleData.EFFECT_FEAR_WEAKEN:
                     case BattleData.EFFECT_SOUL_CHAINS_BUNDLE:
                     case BattleData.EFFECT_PARASITE:
                     case BattleData.EFFECT_BURNING:
                     case BattleData.EFFECT_PET_BURN:
                     case BattleData.EFFECT_DODGE_REDUCTION:
                     case BattleData.EFFECT_DISTRACT:
                     case BattleData.EFFECT_HAMSTRING:
                     case BattleData.EFFECT_CUBE_ILLUSION:
                        break;
                     case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                        if(_loc15_ == 2)
                        {
                        }
                        break;
                     case BattleData.EFFECT_INTERNAL_INJURY:
                     case BattleData.EFFECT_DARK_CURSE:
                     case BattleData.EFFECT_LIGHT_IMPLUSE:
                     case BattleData.EFFECT_BLOOD_DRINKER:
                     case BattleData.EFFECT_PET_BLIND:
                     case BattleData.EFFECT_PET_WEAKEN:
                     case BattleData.EFFECT_DISMANTLE:
                     case BattleData.EFFECT_CHAOS:
                     case BattleData.EFFECT_PET_FREEZE:
                     case BattleData.EFFECT_PETRIFICATION:
                     case BattleData.EFFECT_ECSTATIC_SOUND:
                     case BattleData.EFFECT_PET_REDUCE_CHARGE:
                     case BattleData.EFFECT_PET_DISORIENTED:
                     case BattleData.EFFECT_SLEEP:
                     case BattleData.EFFECT_DARKNESS:
                     case BattleData.SKILL_342:
                     case BattleData.EFFECT_MERIDIANS_SEAL:
                     case BattleData.EFFECT_RESTRICT_CHARGE:
                     case BattleData.SKILL_359:
                  }
                  _loc13_ = "";
                  _loc14_ = "";
                  _loc8_ = "";
                  _loc9_ = [];
                  _loc9_ = _loc1_.split(".");
                  if(Boolean(_loc9_) && _loc9_.length > 0)
                  {
                     _loc8_ = _loc9_[0];
                  }
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     if(_loc9_.indexOf("skill1005") >= 0)
                     {
                        _loc8_ = "";
                     }
                  }
                  if(Boolean(_loc8_) && _loc8_ != "")
                  {
                     if(_loc15_ > 0)
                     {
                        _loc14_ = "+";
                     }
                     switch(_loc8_)
                     {
                        case BloodlineData.EFFECT_ACCURATE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(735);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(287);
                           }
                           break;
                        case BloodlineData.EFFECT_CAPTURE:
                           _loc13_ = Central.main.langLib.get(736);
                           break;
                        case BloodlineData.EFFECT_CLEAR_BUFF:
                           _loc13_ = Central.main.langLib.get(737);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_CP:
                           _loc13_ = Central.main.langLib.get(738);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_HP:
                           _loc13_ = Central.main.langLib.get(739);
                           break;
                        case BloodlineData.EFFECT_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(740);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(670);
                           }
                           break;
                        case BloodlineData.EFFECT_DODGE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(741);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(799);
                           }
                           break;
                        case BloodlineData.EFFECT_MAX_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MAX_CP_RECOVER:
                           break;
                        case BloodlineData.EFFECT_MAX_HP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MODIFY_COOLDOWN:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(744);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(800);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(745);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(746);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(747);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(688);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(802);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(803);
                           }
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER:
                           _loc13_ = Central.main.langLib.get(749);
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER:
                           _loc13_ = Central.main.langLib.get(750);
                           break;
                        case BloodlineData.EFFECT_REFLECT_DAMAGE:
                           _loc13_ = Central.main.langLib.get(751);
                           break;
                        case BloodlineData.EFFECT_REFLECT_GENJUTSU:
                           _loc13_ = Central.main.langLib.get(752);
                           break;
                        case BloodlineData.EFFECT_STUN:
                           _loc13_ = Central.main.langLib.get(281);
                           break;
                        case BloodlineData.EFFECT_UPDATE_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_UPDATE_HP:
                           _loc13_ = "";
                           if(_loc9_[1] == "skill1019")
                           {
                              _loc13_ = Central.main.langLib.get(753);
                           }
                           break;
                        case BloodlineData.EFFECT_RESTRICT_CHARGE:
                           _loc13_ = Central.main.langLib.get(754);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(755);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(804);
                           }
                           break;
                        case BloodlineData.EFFECT_RESIST_DEBUFF:
                           _loc13_ = Central.main.langLib.get(756);
                           break;
                        case BloodlineData.EFFECT_DRAIN_HP:
                           _loc13_ = Central.main.langLib.get(757);
                           break;
                        case BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(758);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(806);
                           }
                           break;
                        case BloodlineData.EFFECT_INTERNAL_INJURY:
                           _loc13_ = Central.main.langLib.get(648);
                           break;
                        case BloodlineData.EFFECT_RESURRECTION:
                           _loc13_ = Central.main.langLib.get(759);
                           break;
                        case BloodlineData.EFFECT_COPY_JUTSU:
                           _loc13_ = Central.main.langLib.get(760);
                           break;
                        case BloodlineData.EFFECT_TITAN:
                           _loc13_ = Central.main.langLib.get(761);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CP_USE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(805);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(762);
                           }
                           break;
                        case BloodlineData.EFFECT_EXTREME:
                           _loc13_ = Central.main.langLib.get(763);
                           break;
                        case BloodlineData.EFFECT_HALLUCINATIONS:
                           _loc13_ = Central.main.langLib.get(734);
                     }
                     if(_loc13_ != "")
                     {
                        _loc13_ = _loc13_ + " " + Central.main.langLib.get(647);
                        if(_loc18_)
                        {
                           _loc19_ = 0;
                           while(_loc19_ < _loc18_.length)
                           {
                              _loc19_++;
                           }
                        }
                     }
                  }
               }
               else
               {
                  switch(_loc1_)
                  {
                     case BattleData.EFFECT_BLEEDING:
                     case BattleData.EFFECT_BLEEDING_FIX_NUM:
                     case BattleData.EFFECT_PET_BLEEDING:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(286) + "(" + this.battleDebuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.EFFECT_DECREASE_CRITICAL_CHANCE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(670) + "(" + this.battleDebuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.EFFECT_BLIND:
                     case BattleData.EFFECT_ALL_CP_BLIND:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(287)));
                        break;
                     case BattleData.EFFECT_DODGE_REDUCTION:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(799));
                        break;
                     case BattleData.EFFECT_DISTRACT:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(671)).replace("[valamt]",(this.battleDebuff[_loc1_].amount * 100).toString()));
                        break;
                     case BattleData.EFFECT_HAMSTRING:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(688)));
                        break;
                     case BattleData.EFFECT_INTERNAL_INJURY:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(648));
                        break;
                     case BattleData.EFFECT_DARK_CURSE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(649));
                        break;
                     case BattleData.EFFECT_BLOOD_DRINKER:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(819));
                        break;
                     case BattleData.EFFECT_PET_BLIND:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(287) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_DISMANTLE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(816).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.SKILL_341:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(817)));
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(762)));
                        break;
                     case BattleData.EFFECT_CHAOS:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(734));
                        break;
                     case BattleData.EFFECT_PET_REDUCE_CHARGE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(804) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PET_WEAKEN:
                     case BattleData.EFFECT_PET_WEAKEN_FIX_NUM:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(801)));
                        break;
                     case BattleData.EFFECT_PET_FREEZE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(820) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_PETRIFICATION:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(954) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                        if(this.battleDebuff[BattleData.EFFECT_SILVER_CHAIN_BUNDLE].amount == 1)
                        {
                           this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(801) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        }
                        break;
                     case BattleData.EFFECT_PET_DISORIENTED:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(891) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_LIGHT_IMPLUSE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(651) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_ECSTATIC_SOUND:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(609) + Central.main.langLib.get(880).replace("[valturn]",String(this.battleDebuff[_loc1_].duration))));
                        break;
                     case BattleData.EFFECT_DARKNESS:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1088) + " (" + String(this.battleDebuff[_loc1_].duration) + ")");
                        break;
                     case BattleData.SKILL_236:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(799) + "(" + battleDebuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.SKILL_304:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1359) + "(" + battleDebuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.EFFECT_REDUCE_PURIFY_CHANCE:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1361)));
                        break;
                     case BattleData.SKILL_253:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1361) + "(" + battleDebuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.SKILL_270:
                        this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(1364) + "(" + battleDebuff[_loc1_].duration + ")"));
                        break;
                     case BattleData.SKILL_342:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1361) + "(" + battleDebuff[_loc1_].duration + ")");
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(670) + "(" + battleDebuff[_loc1_].duration + ")");
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_SLEEP:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(280) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_FEAR:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(304) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_INTERNAL_INJURY_FEAR_WEAKEN:
                     case BattleData.EFFECT_FEAR_WEAKEN:
                     case BattleData.EFFECT_PET_FEAR_WEAKEN:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_MERIDIANS_SEAL:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(527) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_BUNDLE:
                     case BattleData.SKILL_377:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(325) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_RESTRICT_CHARGE:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(754) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.SKILL_359:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.EFFECT_CLEARBUFF_DAMAGEREDUCTION:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
                        break;
                     case BattleData.EFFECT_LIGHTING_BUNDLE:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_2:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_3:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_4:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(615) + "(" + battleDebuff[_loc1_].duration + ")");
                        break;
                     case BattleData.SKILL_285:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1355));
                        this.syncCoolDown();
                        break;
                     case BattleData.EFFECT_CUBE_ILLUSION:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(673));
                        break;
                     case BattleData.EFFECT_CLEARBUFF_DODGEREDUCTION:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(799));
                        break;
                     case BattleData.EFFECT_DAMAGE_DELAY_INJURY:
                        this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(648));
                  }
                  _loc9_ = [];
                  _loc8_ = "";
                  _loc9_ = _loc1_.split(".");
                  if(_loc9_)
                  {
                     _loc8_ = _loc9_[0];
                  }
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     if(_loc9_.indexOf("skill1005") >= 0)
                     {
                        _loc8_ = "";
                     }
                  }
                  _loc15_ = 0;
                  _loc16_ = "";
                  _loc17_ = 0;
                  if(this.battleDebuff[_loc1_].amount)
                  {
                     _loc15_ = Number(this.battleDebuff[_loc1_].amount);
                  }
                  if(this.battleDebuff[_loc1_].requirement)
                  {
                     _loc16_ = this.battleDebuff[_loc1_].requirement;
                  }
                  if(this.battleDebuff[_loc1_].duration)
                  {
                     _loc17_ = Number(this.battleDebuff[_loc1_].duration);
                  }
                  _loc13_ = "";
                  _loc14_ = "";
                  _loc8_ = "";
                  _loc9_ = [];
                  _loc9_ = _loc1_.split(".");
                  if(Boolean(_loc9_) && _loc9_.length > 0)
                  {
                     _loc8_ = _loc9_[0];
                  }
                  if(Battle.type == Battle.TYPE_NETWORK)
                  {
                     if(_loc9_.indexOf("skill1005") >= 0)
                     {
                        _loc8_ = "";
                     }
                  }
                  if(Boolean(_loc8_) && Boolean(_loc8_ != "") && _loc17_ <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
                  {
                     if(_loc15_ > 0)
                     {
                        _loc14_ = "+";
                     }
                     switch(_loc8_)
                     {
                        case BloodlineData.EFFECT_ACCURATE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(735);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(287);
                           }
                           break;
                        case BloodlineData.EFFECT_CAPTURE:
                           _loc13_ = Central.main.langLib.get(736);
                           break;
                        case BloodlineData.EFFECT_CLEAR_BUFF:
                           _loc13_ = Central.main.langLib.get(737);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_CP:
                           _loc13_ = Central.main.langLib.get(738);
                           break;
                        case BloodlineData.EFFECT_CONVERT_DMG_HP:
                           _loc13_ = Central.main.langLib.get(739);
                           break;
                        case BloodlineData.EFFECT_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(740);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(670);
                           }
                           break;
                        case BloodlineData.EFFECT_DODGE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(741);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(799);
                           }
                           break;
                        case BloodlineData.EFFECT_MAX_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MAX_CP_RECOVER:
                           break;
                        case BloodlineData.EFFECT_MAX_HP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_MERIDIAN_BLOCK:
                           _loc13_ = Central.main.langLib.get(743);
                           break;
                        case BloodlineData.EFFECT_MODIFY_COOLDOWN:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(744);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(800);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(745);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(746);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(801);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(747);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(688);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(802);
                           }
                           break;
                        case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                           _loc16_ = String(_loc16_).replace("fire",Central.main.langLib.titleTxt(TitleData.FIRE));
                           _loc16_ = String(_loc16_).replace("wind",Central.main.langLib.titleTxt(TitleData.WIND));
                           _loc16_ = String(_loc16_).replace("lightning",Central.main.langLib.titleTxt(TitleData.THUNDER));
                           _loc16_ = String(_loc16_).replace("water",Central.main.langLib.titleTxt(TitleData.WATER));
                           _loc16_ = String(_loc16_).replace("earth",Central.main.langLib.titleTxt(TitleData.EARTH));
                           _loc16_ = String(_loc16_).replace("taijutsu",Central.main.langLib.btnTxt(ButtonData.TAIJUTSU));
                           _loc16_ = String(_loc16_).replace("genjutsu",Central.main.langLib.btnTxt(ButtonData.GENJUTSU));
                           _loc18_ = null;
                           _loc18_ = _loc16_.split(",");
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(748);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(803);
                           }
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER:
                           _loc13_ = Central.main.langLib.get(749);
                           break;
                        case BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER:
                           _loc13_ = Central.main.langLib.get(750);
                           break;
                        case BloodlineData.EFFECT_REFLECT_DAMAGE:
                           _loc13_ = Central.main.langLib.get(751);
                           break;
                        case BloodlineData.EFFECT_REFLECT_GENJUTSU:
                           _loc13_ = Central.main.langLib.get(752);
                           break;
                        case BloodlineData.EFFECT_STUN:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_UPDATE_CP:
                           _loc13_ = "";
                           break;
                        case BloodlineData.EFFECT_UPDATE_HP:
                           _loc13_ = "";
                           if(_loc9_[1] == "skill1019")
                           {
                              _loc13_ = "";
                           }
                           break;
                        case BloodlineData.EFFECT_RESTRICT_CHARGE:
                           _loc13_ = Central.main.langLib.get(754);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(755);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(804);
                           }
                           break;
                        case BloodlineData.EFFECT_RESIST_DEBUFF:
                           _loc13_ = Central.main.langLib.get(756);
                           break;
                        case BloodlineData.EFFECT_DRAIN_HP:
                           _loc13_ = Central.main.langLib.get(757);
                           break;
                        case BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(758);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(806);
                           }
                           break;
                        case BloodlineData.EFFECT_INTERNAL_INJURY:
                           _loc13_ = Central.main.langLib.get(648);
                           break;
                        case BloodlineData.EFFECT_RESURRECTION:
                           _loc13_ = Central.main.langLib.get(759);
                           break;
                        case BloodlineData.EFFECT_COPY_JUTSU:
                           _loc13_ = Central.main.langLib.get(760);
                           break;
                        case BloodlineData.EFFECT_TITAN:
                           _loc13_ = Central.main.langLib.get(761);
                           break;
                        case BloodlineData.EFFECT_EXTRA_CP_USE:
                           if(_loc15_ > 0)
                           {
                              _loc13_ = Central.main.langLib.get(805);
                           }
                           else
                           {
                              _loc13_ = Central.main.langLib.get(762);
                           }
                           break;
                        case BloodlineData.EFFECT_EXTREME:
                           _loc13_ = Central.main.langLib.get(763);
                           break;
                        case BloodlineData.EFFECT_HALLUCINATIONS:
                           _loc13_ = Central.main.langLib.get(734);
                     }
                     if(_loc13_ != "")
                     {
                        _loc13_ = _loc13_ + "(" + String(_loc17_) + ")";
                        if(_loc18_)
                        {
                           _loc19_ = 0;
                           while(_loc19_ < _loc18_.length)
                           {
                              this.showOverheadNumber(Timeline.WORD,_loc18_[_loc19_] + " " + _loc13_);
                              _loc19_++;
                           }
                           _loc18_ = null;
                        }
                        else
                        {
                           this.showOverheadNumber(Timeline.WORD,_loc13_);
                        }
                     }
                  }
               }
            }
         }
      }
      
      override public function setBattleBuff(param1:Object) : void
      {
         super.setBattleBuff(param1);
         switch(param1.type)
         {
            case BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON:
               this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(691)).replace("[valamt]",String(param1.amount)));
               break;
            case BattleData.EFFECT_ACCURATE_WEAPON:
               this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(685)).replace("[valamt]",String(param1.amount)));
               break;
            case BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON:
               this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(686)).replace("[valamt]",String(param1.amount)));
               break;
            case BattleData.EFFECT_DAMAGE_BONUS_WEAPON:
               this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(687)).replace("[valamt]",String(param1.amount)));
               break;
            case BattleData.EFFECT_DAMAGE_BONUS_WEAPON_FIX_NUM:
               this.showOverheadNumber(Timeline.WORD,String(Central.main.langLib.get(687)).replace("[valamt]",String(param1.amount)));
               break;
            case BattleData.EFFECT_COMBUSTION:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(357));
               break;
            case BattleData.EFFECT_POISON:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(321));
               break;
            case BattleData.EFFECT_STUN:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(281));
               break;
            case BattleData.EFFECT_PET_BURN:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(288) + " (" + String(param1.amount) + "%)");
               break;
            case BattleData.EFFECT_PET_FEAR_WEAKEN:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(305));
               break;
            case BattleData.EFFECT_PET_FREEZE:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(820));
               break;
            case BattleData.EFFECT_PET_WEAKEN:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
               break;
            case BattleData.EFFECT_DISMANTLE:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(816).replace("[valturn]",String(param1.duration - 1)));
               break;
            case BattleData.EFFECT_CUBE_ILLUSION:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(673));
               break;
            case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
               if(int(param1.amount) == 1)
               {
                  this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(801));
               }
               if(int(param1.amount) == 2)
               {
                  this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(676));
               }
               break;
            case BattleData.EFFECT_PUMPKIN_POWER:
               this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1603) + " " + param1.amount + "%");
         }
      }
      
      override public function setBattleDebuff(param1:Object) : Boolean
      {
         var _loc2_:Boolean = super.setBattleDebuff(param1);
         switch(param1.type)
         {
            case BattleData.EFFECT_CHAOS:
               if(param1.duration > 0)
               {
                  if(Battle.getShowChaos())
                  {
                     Battle.reverseShowChaosChecking();
                     this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(734));
                  }
               }
               break;
            case BattleData.EFFECT_RESTRICT_CHARGE:
               if(param1.duration > 0)
               {
                  this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(754));
               }
               break;
            case BattleData.EFFECT_SLEEP:
               if(param1.duration > 0)
               {
                  this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(280));
               }
         }
         return _loc2_;
      }
   }
}

