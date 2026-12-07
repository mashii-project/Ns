package ninjasaga.base
{
   import com.utils.GF;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import ninjasaga.Central;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Formula;
   import ninjasaga.data.RankData;
   import ninjasaga.data.SenjutsuData;
   
   public class CharacterBase
   {
      
      protected var dbChar:*;
      
      public var battleSkillCooldown:Object = {};
      
      protected var battleAction:Object = null;
      
      protected var battleBuff:Object = {};
      
      protected var battleDebuff:Object = {};
      
      public var isDead:Boolean = false;
      
      public var hpBonus:int = 0;
      
      public var cpBonus:int = 0;
      
      public var spBonus:int = 0;
      
      public var side:uint = 1;
      
      public var type:int;
      
      public var dodgeBonus:Number = 0;
      
      public var effectResistance:Array = [];
      
      public var isStunResistBoo:Boolean = false;
      
      public const TYPE_CHARACTER:int = 1;
      
      public const TYPE_AICHARACTER:int = 2;
      
      public const TYPE_PVPCHARACTER:int = 3;
      
      public const TYPE_ENEMY:int = 4;
      
      public const TYPE_PET:int = 5;
      
      public const TYPE_NPC:int = 6;
      
      protected var isClassSkillAvailable:Array = new Array();
      
      protected var classSkillList:Array = [];
      
      public var salfLifeSkill:Array = [BattleData.EFFECT_ALL_CP_DODGE_BONUS,BattleData.EFFECT_ALL_CP_DRAIN_HP,BattleData.EFFECT_ALL_CP_BLIND,BattleData.EFFECT_ALL_CP_GUARD_RESIST,BattleData.EFFECT_ALL_CP_HEAL,BattleData.EFFECT_PET_DEBUFF_RESIST];
      
      public function CharacterBase()
      {
         super();
      }
      
      public function getData(param1:String) : *
      {
         return this.dbChar[param1];
      }
      
      public function updateData(param1:String, param2:*) : void
      {
         this.dbChar[param1] = param2;
      }
      
      public function getCharacterId() : int
      {
         return this.getData(DBCharacterData.ID);
      }
      
      private function isLevelHack() : Boolean
      {
         if(Formula.getLvByXp(Central.main.getMainChar().getData(DBCharacterData.XP)) != Central.main.getMainChar().getData(DBCharacterData.LEVEL))
         {
            return true;
         }
         switch(Central.main.getMainChar().getData(DBCharacterData.RANK))
         {
            case RankData.GENIN:
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) > RankData.GENIN_LEVEL_CAP)
               {
                  return true;
               }
               break;
            case RankData.CHUNIN:
            case RankData.CHUNIN_TALENTED:
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) > RankData.CHUNIN_LEVEL_CAP)
               {
                  return true;
               }
               break;
            case RankData.JOUNIN:
            case RankData.JOUNIN_TALENTED:
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) > RankData.JOUNIN_LEVEL_CAP)
               {
                  return true;
               }
               break;
            case RankData.SPECIAL_JOUNIN:
            case RankData.SPECIAL_JOUNIN_TALENTED:
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) > RankData.SPECIAL_JOUNIN_LEVEL_CAP)
               {
                  return true;
               }
               break;
            case RankData.TUTOR:
            case RankData.TUTOR_SENIOR:
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) > RankData.TUTOR_LEVEL_CAP)
               {
                  return true;
               }
         }
         return false;
      }
      
      public function getLevel() : uint
      {
         if(this.isLevelHack())
         {
            Central.main.onError("2977","");
            return 0;
         }
         return this.dbChar.character_level;
      }
      
      public function get hp() : uint
      {
         return this.getData(DBCharacterData.HP);
      }
      
      public function get cp() : uint
      {
         return this.getData(DBCharacterData.CP);
      }
      
      public function get sp() : uint
      {
         return this.getData(DBCharacterData.SP);
      }
      
      public function get maxHP() : uint
      {
         return Formula.calcHP(this,Central.main.BLOODLINE_SKILL_DATA_ARR,Central.main.SENJUTSU_SKILL_DATA_ARR) + this.hpBonus;
      }
      
      public function get maxCP() : uint
      {
         return Formula.calcCP(this,Central.main.BLOODLINE_SKILL_DATA_ARR,Central.main.SENJUTSU_SKILL_DATA_ARR) + this.cpBonus;
      }
      
      public function get maxSP() : uint
      {
         return Formula.calcSP(this) + this.spBonus;
      }
      
      public function updateHP(param1:int) : uint
      {
         var _loc2_:int = this.getData(DBCharacterData.HP);
         if(Central.battle.type == Central.battle.TYPE_LOCAL)
         {
            if(this.getCharacterId() != Central.main.getMainChar().getCharacterId())
            {
               if(this.isDead == true)
               {
                  return _loc2_;
               }
            }
         }
         _loc2_ += param1;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > this.maxHP)
         {
            _loc2_ = int(this.maxHP);
         }
         this.updateData(DBCharacterData.HP,_loc2_);
         return _loc2_;
      }
      
      public function updateSP(param1:int) : uint
      {
         var _loc2_:int = this.getData(DBCharacterData.SP);
         if(Central.battle.type == Central.battle.TYPE_LOCAL)
         {
            if(this.getCharacterId() != Central.main.getMainChar().getCharacterId())
            {
               if(this.isDead == true)
               {
                  return _loc2_;
               }
            }
         }
         _loc2_ += param1;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > this.maxSP)
         {
            _loc2_ = int(this.maxSP);
         }
         this.updateData(DBCharacterData.SP,_loc2_);
         return _loc2_;
      }
      
      public function updateSPstatus(param1:String, param2:int = 0) : void
      {
         switch(param1)
         {
            case SenjutsuData.SP_UPDATE_ROUND:
               this.updateSP(int(this.maxSP * SenjutsuData.SP_UPDATE_ROUND_PERCENTAGE * 0.01));
               break;
            case SenjutsuData.SP_UPDATE_EXTRA:
               this.updateSP(param2);
         }
      }
      
      public function getWeapon() : String
      {
         return "";
      }
      
      public function getBackItem() : String
      {
         return "";
      }
      
      public function getSkillListArr() : Array
      {
         var _loc1_:int = 0;
         if(this.dbChar.character_skills == null)
         {
            return [];
         }
         var _loc2_:Array = this.dbChar.character_skills;
         var _loc3_:Boolean = false;
         _loc1_ = 0;
         while(_loc1_ < _loc2_.length)
         {
            if(_loc2_[_loc1_] == null)
            {
               _loc3_ = true;
               break;
            }
            _loc1_++;
         }
         if(!_loc3_)
         {
            switch(this.type)
            {
               case this.TYPE_PET:
                  _loc1_ = 0;
                  while(_loc1_ < _loc2_.length)
                  {
                     if(!(_loc2_[_loc1_] >= 0 && _loc2_[_loc1_] <= 5))
                     {
                        _loc3_ = true;
                        break;
                     }
                     _loc1_++;
                  }
                  break;
               default:
                  _loc1_ = 0;
                  while(_loc1_ < _loc2_.length)
                  {
                     if(_loc2_[_loc1_] == 0)
                     {
                        _loc3_ = true;
                        break;
                     }
                     _loc1_++;
                  }
                  if(_loc3_)
                  {
                     break;
                  }
                  _loc1_ = 0;
                  while(_loc1_ < _loc2_.length)
                  {
                     if(Central.main.SKILL_DATA != null)
                     {
                        if(Central.main.SKILL_DATA[_loc2_[_loc1_]] == null)
                        {
                           _loc3_ = true;
                           break;
                        }
                     }
                     _loc1_++;
                  }
            }
         }
         if(_loc3_)
         {
            this.dbChar.character_skills = [];
            return [];
         }
         return _loc2_;
      }
      
      public function getWeaponDamage() : int
      {
         var _loc1_:String = this.getWeapon();
         var _loc2_:Object = Central.main.WEAPON_DATA.find(_loc1_);
         if(_loc2_ == null)
         {
            Out.debug(this,"getWeaponDamage :: weapon not found");
            return 0;
         }
         return Formula.calcDamage(_loc2_);
      }
      
      public function isBattleSkillCooldown(param1:String) : Boolean
      {
         if(this.battleSkillCooldown[param1])
         {
            if(this.battleSkillCooldown[param1] > 0)
            {
               return true;
            }
         }
         return false;
      }
      
      public function getBattleSkillCooldown(param1:String) : int
      {
         if(this.battleSkillCooldown[param1])
         {
            return this.battleSkillCooldown[param1];
         }
         return 0;
      }
      
      public function setSkillCooldown(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(param1.skill_cooldown_group != 0 && param1.skill_cooldown_group != null)
         {
            _loc2_ = this.getSkillListArr();
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = Central.main.SKILL_DATA[_loc2_[_loc3_]];
               if(_loc4_.skill_cooldown_group == param1.skill_cooldown_group)
               {
                  this.battleSkillCooldown[_loc4_.id] = param1.cooldown;
               }
               _loc3_++;
            }
         }
         else
         {
            this.battleSkillCooldown[param1.id] = param1.cooldown;
         }
      }
      
      public function setBattleSkillCooldown(param1:String, param2:int) : void
      {
         this.battleSkillCooldown[param1] = Math.round(param2 + 0);
      }
      
      public function reduceSkillCooldown(param1:int, param2:int = 0, param3:String = null) : void
      {
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:Boolean = false;
         var _loc7_:Object = {};
         for(_loc4_ in this.battleSkillCooldown)
         {
            switch(param2)
            {
               case BattleData.REDUCETYPE_ALL:
                  _loc6_ = true;
                  break;
               case BattleData.REDUCETYPE_SKILL:
                  if(Central.main.SKILL_DATA[_loc4_])
                  {
                     if(param3 != null)
                     {
                        if(Central.main.SKILL_DATA[_loc4_].type == param3)
                        {
                           _loc6_ = true;
                        }
                     }
                     else
                     {
                        _loc6_ = true;
                     }
                  }
                  break;
               case BattleData.REDUCETYPE_TALENT:
                  if(Central.main.BLOODLINE_SKILL_DATA["bloodline_" + _loc4_])
                  {
                     _loc6_ = true;
                  }
            }
            _loc5_ = int(this.battleSkillCooldown[_loc4_]);
            if(_loc6_)
            {
               _loc5_ -= param1;
               _loc6_ = false;
            }
            if(_loc5_ > 0)
            {
               _loc7_[_loc4_] = _loc5_;
            }
         }
         this.battleSkillCooldown = _loc7_;
      }
      
      public function addSkillCooldown(param1:int, param2:String = null) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc6_:Array = this.getSkillListArr();
         _loc3_ = 0;
         while(_loc3_ < _loc6_.length)
         {
            if(param2 != null)
            {
               if(Central.main.SKILL_DATA[_loc6_[_loc3_]])
               {
                  if(Central.main.SKILL_DATA[_loc6_[_loc3_]].type == param2)
                  {
                     _loc5_ = true;
                  }
               }
            }
            else
            {
               _loc5_ = true;
            }
            if(_loc5_)
            {
               _loc4_ = this.getBattleSkillCooldown(_loc6_[_loc3_]);
               _loc4_ = _loc4_ + param1;
               this.setBattleSkillCooldown(_loc6_[_loc3_],_loc4_);
               _loc5_ = false;
            }
            _loc3_++;
         }
      }
      
      public function addAllSkillCooldown(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Array = this.getSkillListArr();
         _loc2_ = 0;
         while(_loc2_ < _loc4_.length)
         {
            _loc3_ = this.getBattleSkillCooldown(_loc4_[_loc2_]);
            _loc3_ += param1;
            this.setBattleSkillCooldown(_loc4_[_loc2_],_loc3_);
            _loc2_++;
         }
      }
      
      public function addRandomSkillCooldown(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = this.getSkillListArr();
         if(_loc5_.length > 0)
         {
            _loc3_ = NumberUtil.randomInt(0,_loc5_.length - 1);
            _loc4_ = this.getBattleSkillCooldown(_loc5_[_loc3_]);
            _loc4_ = _loc4_ + param1;
            this.setBattleSkillCooldown(_loc5_[_loc3_],_loc4_);
         }
      }
      
      public function syncCoolDown() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = this.getSkillListArr();
         var _loc3_:Object = Central.battle.syncCoolDownObj;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc1_ = _loc2_[_loc4_];
            trace("Central.battle.syncCoolDownObj.skillList[i] >> " + _loc3_[_loc1_]);
            if(_loc3_[_loc1_])
            {
               this.setBattleSkillCooldown(_loc2_[_loc4_],_loc3_[_loc1_]);
            }
            _loc4_++;
         }
      }
      
      public function setCommand(param1:String) : void
      {
         Out.debug(this,"setCommand :: action >> " + param1);
         switch(param1)
         {
            case "pass":
               this.battleAction = {"action":param1};
               break;
            case "dodge":
               this.battleAction = {"action":param1};
         }
      }
      
      public function setBattleAction(param1:Object = null) : void
      {
         this.battleAction = param1;
      }
      
      public function getBattleAction() : Object
      {
         return this.battleAction;
      }
      
      public function updateBattleAction(param1:String, param2:*) : void
      {
         if(this.battleAction)
         {
            this.battleAction[param1] = param2;
         }
      }
      
      public function resetBuff() : void
      {
         this.battleBuff = {};
         this.battleDebuff = {};
      }
      
      public function isBattleBuffActive(param1:String) : Boolean
      {
         if(this.battleBuff[param1] != null)
         {
            if(this.battleBuff[param1].duration > 0)
            {
               return true;
            }
         }
         return false;
      }
      
      public function getBattleBuff() : Object
      {
         return this.battleBuff;
      }
      
      public function setBattleBuff(param1:Object) : void
      {
         var _loc2_:Object = {};
         _loc2_.type = param1.type;
         _loc2_.duration = Math.round(int(param1.duration) + 0);
         _loc2_.amount = param1.amount + 0;
         if(param1.chance != null)
         {
            _loc2_.chance = param1.chance;
         }
         if(param1.target != null)
         {
            _loc2_.target = param1.target;
         }
         if(param1.chancetohit != null)
         {
            _loc2_.chancetohit = Math.round(int(param1.chancetohit) + 0);
         }
         if(param1.chancetoeffect != null)
         {
            _loc2_.chancetoeffect = Math.round(int(param1.chancetoeffect) + 0);
         }
         if(param1.requirement != null)
         {
            _loc2_.requirement = param1.requirement;
         }
         if(param1.intmem1 != null)
         {
            _loc2_.intmem1 = param1.intmem1;
         }
         if(param1.intmem2 != null)
         {
            _loc2_.intmem2 = param1.intmem2;
         }
         this.battleBuff[_loc2_.type] = _loc2_;
      }
      
      public function setActiveBuff(param1:Object) : void
      {
         this.battleBuff = param1;
      }
      
      public function clearBuff() : void
      {
         var _loc1_:String = null;
         for(_loc1_ in this.battleBuff)
         {
            if(this.battleBuff[_loc1_])
            {
               if(this.salfLifeSkill.indexOf(_loc1_) >= 0)
               {
                  return;
               }
               if(_loc1_.indexOf(BattleData.EFFECT_DAMAGE_DELAY) < 0)
               {
                  if(_loc1_.indexOf(BattleData.EFFECT_DAMAGE_DELAY_INJURY) < 0)
                  {
                     if(_loc1_.indexOf(SenjutsuData.EFFECT_SENNIN_MODE) < 0)
                     {
                        if(this.battleBuff[_loc1_].duration <= BloodlineData.PASSIVE_BUFF_IDENTIFIER)
                        {
                           this.battleBuff[_loc1_] = null;
                        }
                     }
                  }
               }
            }
         }
      }
      
      public function isBattleDebuffActive(param1:String) : Boolean
      {
         if(this.battleDebuff[param1])
         {
            if(this.battleDebuff[param1].duration > 0)
            {
               return true;
            }
         }
         return false;
      }
      
      public function getBattleDebuff() : Object
      {
         return this.battleDebuff;
      }
      
      public function setBattleDebuff(param1:Object) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:Number = NaN;
         if(Boolean(param1.resisted) && param1.resisted == true)
         {
            return false;
         }
         if(Central.battle.type == Central.battle.TYPE_LOCAL)
         {
            if(this.isBattleBuffActive(BattleData.EFFECT_PET_DEBUFF_RESIST) && this.checkDebuffCanResist(param1.type))
            {
               _loc2_ = NumberUtil.getRandom();
               _loc3_ = int(this.getBattleBuff()[BattleData.EFFECT_PET_DEBUFF_RESIST].amount) / 100;
               if(_loc2_ < _loc3_)
               {
                  return false;
               }
            }
         }
         Out.debug("setBattleDebuff","_effect >> " + GF.printObject(param1));
         var _loc4_:Object = {};
         _loc4_.type = param1.type;
         _loc4_.duration = Math.round(int(param1.duration) + 0);
         _loc4_.amount = param1.amount + 0;
         if(param1.target != null)
         {
            _loc4_.target = param1.target;
         }
         if(param1.chancetohit != null)
         {
            _loc4_.chancetohit = Math.round(int(param1.chancetohit) + 0);
         }
         if(param1.chancetoeffect != null)
         {
            _loc4_.chancetoeffect = Math.round(int(param1.chancetoeffect) + 0);
         }
         if(param1.requirement != null)
         {
            _loc4_.requirement = param1.requirement;
         }
         if(param1.intmem1 != null)
         {
            _loc4_.intmem1 = param1.intmem1;
         }
         if(param1.intmem2 != null)
         {
            _loc4_.intmem2 = param1.intmem2;
         }
         this.battleDebuff[_loc4_.type] = _loc4_;
         return true;
      }
      
      private function checkDebuffCanResist(param1:String) : Boolean
      {
         switch(param1)
         {
            case BattleData.EFFECT_DAMAGE_DELAY:
            case BattleData.EFFECT_DAMAGE_DELAY_INJURY:
               return false;
            default:
               return true;
         }
      }
      
      public function removeDebuff(param1:String) : void
      {
         if(this.battleDebuff[param1])
         {
            this.battleDebuff[param1] = null;
         }
      }
      
      public function setActiveDebuff(param1:Object) : void
      {
         this.battleDebuff = param1;
      }
      
      public function clearAllDebuff() : void
      {
         var _loc1_:String = null;
         for(_loc1_ in this.battleDebuff)
         {
            if(this.battleDebuff[_loc1_])
            {
               if(this.salfLifeSkill.indexOf(_loc1_) >= 0)
               {
                  return;
               }
               if(this.battleDebuff[_loc1_].duration <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
               {
                  this.battleDebuff[_loc1_] = null;
               }
            }
         }
      }
      
      public function getBloodlineListArr() : Array
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Array = [];
         if(this.dbChar.bloodline == null)
         {
            return [];
         }
         for each(_loc2_ in this.dbChar.bloodline)
         {
            if(Boolean(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + _loc2_.skill_id]) && Boolean(Central.main.BLOODLINE_DATA["bloodline" + _loc2_.bloodline_id]))
            {
               _loc3_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + _loc2_.skill_id];
               _loc4_ = Central.main.BLOODLINE_DATA["bloodline" + _loc2_.bloodline_id];
               if(_loc3_.bloodline_type == BloodlineData.SKILL_TYPE_ACTIVE && _loc4_.type == BloodlineData.SKILL_TYPE_BLOODLINE)
               {
                  _loc5_.push(_loc2_);
               }
               if(_loc3_.bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE && _loc3_.skill_id == "skill1022")
               {
                  _loc5_.push(_loc2_);
               }
            }
         }
         return _loc5_;
      }
      
      public function getSenjutsuListArr() : Array
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Array = [];
         if(this.dbChar.senjutsu == null)
         {
            return [];
         }
         for each(_loc2_ in this.dbChar.senjutsu)
         {
            if(Boolean(Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc2_.skill_id]) && Boolean(Central.main.SENJUTSU_DATA["senjutsu" + _loc2_.senjutsu_id]))
            {
               _loc3_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc2_.skill_id];
               if(_loc3_.senjutsu_type == SenjutsuData.SKILL_TYPE_ACTIVE)
               {
                  _loc4_.push(_loc2_);
               }
            }
         }
         return _loc4_;
      }
      
      public function reseteffectResistance() : void
      {
         this.effectResistance = [];
      }
      
      public function initResistance() : void
      {
         var _loc1_:String = null;
         var _loc2_:Number = NaN;
         var _loc3_:uint = 0;
         var _loc4_:String = "";
         var _loc5_:String = "";
         var _loc6_:Array = [];
         var _loc7_:Object = {};
         var _loc8_:Array = [];
         var _loc9_:String = "";
         var _loc10_:String = "";
         var _loc11_:Array = [];
         var _loc12_:String = "";
         var _loc13_:Number = 0;
         var _loc14_:Object = {};
         var _loc15_:Array = this.effectResistance;
         var _loc16_:Boolean = false;
         var _loc17_:Number = 0;
         var _loc18_:Boolean = true;
         this.isStunResistBoo = false;
         if(this.type == this.TYPE_AICHARACTER)
         {
            _loc17_ = 30;
         }
         for(_loc1_ in this.battleBuff)
         {
            _loc6_ = [];
            _loc4_ = "";
            _loc5_ = "";
            _loc8_ = [];
            _loc9_ = "";
            _loc11_ = [];
            _loc10_ = "";
            _loc12_ = "";
            _loc13_ = 0;
            _loc14_ = {};
            _loc16_ = false;
            if(!this.battleBuff[_loc1_])
            {
               continue;
            }
            if(this.battleBuff[_loc1_].duration <= 0)
            {
               continue;
            }
            _loc6_ = _loc1_.split(".");
            if(_loc6_)
            {
               _loc4_ = _loc6_[0];
               _loc5_ = _loc6_[1];
            }
            if(!(Boolean(_loc4_) && Boolean(this.battleBuff[_loc1_].chancetoeffect) && this.battleBuff[_loc1_].chancetoeffect > 0))
            {
               continue;
            }
            switch(_loc4_)
            {
               case BloodlineData.EFFECT_RESIST_DEBUFF:
                  _loc12_ = this.battleBuff[_loc1_].requirement;
                  _loc13_ = this.battleBuff[_loc1_].amount + _loc17_;
                  _loc14_ = {
                     "type":_loc12_,
                     "change":_loc13_
                  };
                  if(_loc15_)
                  {
                     _loc3_ = 0;
                     while(_loc3_ < _loc15_.length)
                     {
                        if(_loc15_[_loc3_].type == _loc12_)
                        {
                           _loc15_[_loc3_].change = _loc13_;
                           _loc16_ = true;
                        }
                        _loc3_++;
                     }
                  }
                  if(_loc16_ == false)
                  {
                     this.effectResistance.push(_loc14_);
                  }
                  _loc18_ = false;
            }
         }
         for(_loc1_ in this.battleDebuff)
         {
            _loc6_ = [];
            _loc4_ = "";
            _loc5_ = "";
            _loc8_ = [];
            _loc9_ = "";
            _loc11_ = [];
            _loc10_ = "";
            _loc12_ = "";
            _loc13_ = 0;
            _loc14_ = {};
            _loc16_ = false;
            if(!this.battleDebuff[_loc1_])
            {
               continue;
            }
            if(this.battleDebuff[_loc1_].duration <= 0)
            {
               continue;
            }
            _loc6_ = _loc1_.split(".");
            if(_loc6_)
            {
               _loc4_ = _loc6_[0];
               _loc5_ = _loc6_[1];
            }
            if(!(Boolean(_loc4_) && Boolean(this.battleDebuff[_loc1_].chancetoeffect) && this.battleDebuff[_loc1_].chancetoeffect > 0))
            {
               continue;
            }
            switch(_loc4_)
            {
               case BloodlineData.EFFECT_RESIST_DEBUFF:
                  _loc12_ = this.battleDebuff[_loc1_].requirement;
                  _loc13_ = this.battleDebuff[_loc1_].amount + _loc17_;
                  _loc14_ = {
                     "type":_loc12_,
                     "change":_loc13_
                  };
                  if(_loc15_)
                  {
                     _loc3_ = 0;
                     while(_loc3_ < _loc15_.length)
                     {
                        if(_loc15_[_loc3_].type == _loc12_)
                        {
                           _loc15_[_loc3_].change = _loc13_;
                           _loc16_ = true;
                        }
                        _loc3_++;
                     }
                  }
                  if(_loc16_ == false)
                  {
                     this.effectResistance.push(_loc14_);
                  }
                  _loc18_ = false;
            }
         }
         if(_loc18_)
         {
            _loc12_ = BattleData.EFFECT_STUN;
            _loc13_ = _loc17_;
            _loc14_ = {
               "type":_loc12_,
               "change":_loc13_
            };
            this.effectResistance.push(_loc14_);
         }
         _loc2_ = NumberUtil.getRandom();
         _loc3_ = 0;
         while(_loc3_ < this.effectResistance.length)
         {
            if(_loc2_ < this.effectResistance[_loc3_].change / 100 && this.effectResistance[_loc3_].type == BattleData.EFFECT_STUN)
            {
               Out.debug("initResistance :: ","initResistance >> " + _loc2_);
               Out.debug("initResistance :: ","effectResistance[i].change / 100 >> " + this.effectResistance[_loc3_].change / 100);
               this.isStunResistBoo = true;
            }
            _loc3_++;
         }
      }
      
      public function isStunResist() : Boolean
      {
         return this.isStunResistBoo;
      }
      
      public function checkBloodlineresurrection() : Object
      {
         var _loc1_:String = null;
         var _loc2_:Number = NaN;
         var _loc3_:int = 0;
         var _loc4_:String = "";
         var _loc5_:String = "";
         var _loc6_:Array = [];
         var _loc7_:Object = {};
         var _loc8_:Array = [];
         var _loc9_:String = "";
         var _loc10_:String = "";
         var _loc11_:Array = [];
         var _loc12_:Object = {};
         var _loc13_:Number = 0;
         var _loc14_:Number = 0;
         for(_loc1_ in this.battleBuff)
         {
            _loc6_ = [];
            _loc4_ = "";
            _loc5_ = "";
            _loc8_ = [];
            _loc9_ = "";
            _loc11_ = [];
            _loc10_ = "";
            if(!this.battleBuff[_loc1_])
            {
               continue;
            }
            if(this.battleBuff[_loc1_].duration <= 0)
            {
               continue;
            }
            _loc6_ = _loc1_.split(".");
            if(_loc6_)
            {
               _loc4_ = _loc6_[0];
               _loc5_ = _loc6_[1];
            }
            if(!(Boolean(_loc4_) && Boolean(this.battleBuff[_loc1_].chancetoeffect) && this.battleBuff[_loc1_].chancetoeffect > 0))
            {
               continue;
            }
            switch(_loc4_)
            {
               case BloodlineData.EFFECT_RESURRECTION:
                  _loc13_ += int(this.battleBuff[_loc1_].amount / 100 * this.maxHP - this.hp);
                  _loc14_ += int(this.battleBuff[_loc1_].amount / 100 * this.maxCP - this.cp);
                  this.resetBuff();
                  this.battleBuff[_loc1_] = null;
                  this.battleBuff[BloodlineData.EFFECT_COPY_JUTSU + ".skill1023"] = null;
                  this.battleBuff[BloodlineData.EFFECT_REFLECT_GENJUTSU + ".skill1024"] = null;
            }
         }
         _loc12_["HPRec"] = _loc13_;
         _loc12_["CPRec"] = _loc14_;
         return _loc12_;
      }
      
      public function isClassSkillActive(param1:String) : Boolean
      {
         var _loc2_:int = int(this.classSkillList.indexOf(param1));
         return this.isClassSkillAvailable[_loc2_];
      }
   }
}

