package ninjasaga.battle
{
   import com.utils.GF;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.ClanData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.EnemyAttributeData;
   import ninjasaga.data.Formula;
   import ninjasaga.data.PositionType;
   import ninjasaga.data.SenjutsuData;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.WeaponData;
   
   public final class BattleProcessor
   {
      
      private static var instance:BattleProcessor;
      
      public static var showOHN_chaos:Boolean = false;
      
      private var characterArr:Array = [];
      
      private var petArr:Array = [];
      
      private var attacker:*;
      
      private var defender:*;
      
      private var initialized:Boolean = false;
      
      private var roundObj:Object;
      
      private var actionLimited:int = 0;
      
      public var backItemMaxEffectNum:int = 3;
      
      private var HpCondition:Boolean = false;
      
      private var CpCondition:Boolean = false;
      
      public function BattleProcessor(param1:InstanceBlocker)
      {
         super();
         if(param1 == null)
         {
            throw new Error("Error: [BattleProcessor] Instantiation failed: Use Client.getInstance() instead of new.");
         }
      }
      
      public static function getInstance() : BattleProcessor
      {
         if(instance == null)
         {
            instance = new BattleProcessor(new InstanceBlocker());
         }
         return instance;
      }
      
      public static function destroyInstance() : void
      {
         instance = null;
      }
      
      public function init() : void
      {
         if(this.initialized == true)
         {
            return;
         }
         var _loc1_:int = 0;
         this.characterArr.push(Central.main.getMainChar());
         var _loc2_:Array = Central.battle.enemyArr;
         _loc1_ = 0;
         while(_loc1_ < _loc2_.length)
         {
            this.characterArr.push(_loc2_[_loc1_]);
            _loc1_++;
         }
         var _loc3_:Array = Central.battle.partyArr;
         if(_loc3_ != null)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc3_.length)
            {
               this.characterArr.push(_loc3_[_loc1_]);
               _loc1_++;
            }
         }
         var _loc4_:Array = Central.battle.petArr;
         if(_loc4_ != null)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc4_.length)
            {
               this.petArr.push(_loc4_[_loc1_]);
               _loc1_++;
            }
         }
         this.initialized = true;
      }
      
      public function getAttacker() : *
      {
         return this.attacker;
      }
      
      public function setDefenderById(param1:int) : void
      {
         var _loc2_:uint = 0;
         _loc2_ = 0;
         while(_loc2_ < this.characterArr.length)
         {
            if(this.characterArr[_loc2_].getCharacterId() == param1)
            {
               this.defender = this.characterArr[_loc2_];
               return;
            }
            _loc2_++;
         }
         if(this.petArr)
         {
            _loc2_ = 0;
            while(_loc2_ < this.petArr.length)
            {
               if(this.petArr[_loc2_].getCharacterId() == param1)
               {
                  this.defender = this.petArr[_loc2_];
                  return;
               }
               _loc2_++;
            }
         }
      }
      
      public function getDefender() : *
      {
         return this.defender;
      }
      
      public function characterTurn(param1:String, param2:uint) : Boolean
      {
         var _loc3_:uint = 0;
         Out.debug(this,"characterTurn :: _type " + param1 + " :: _id " + param2);
         this.attacker = null;
         this.defender = null;
         switch(param1)
         {
            case "player":
               _loc3_ = 0;
               while(_loc3_ < this.characterArr.length)
               {
                  if(param2 == this.characterArr[_loc3_].getCharacterId())
                  {
                     this.attacker = this.characterArr[_loc3_];
                     break;
                  }
                  _loc3_++;
               }
               break;
            case "enemy":
               _loc3_ = 0;
               while(_loc3_ < this.characterArr.length)
               {
                  if(param2 == this.characterArr[_loc3_].getCharacterId())
                  {
                     this.attacker = this.characterArr[_loc3_];
                     break;
                  }
                  _loc3_++;
               }
               break;
            case "party":
               _loc3_ = 0;
               while(_loc3_ < this.characterArr.length)
               {
                  if(param2 == this.characterArr[_loc3_].getCharacterId())
                  {
                     this.attacker = this.characterArr[_loc3_];
                     break;
                  }
                  _loc3_++;
               }
               break;
            case "pet":
               _loc3_ = 0;
               while(true)
               {
                  if(_loc3_ < this.petArr.length)
                  {
                     if(param2 == this.petArr[_loc3_].getData(DBCharacterData.ID))
                     {
                        break;
                     }
                     _loc3_++;
                     continue;
                  }
               }
               this.attacker = this.petArr[_loc3_];
         }
         this.defender = this.attacker;
         if(this.attacker.isDead == true)
         {
            return false;
         }
         return true;
      }
      
      public function nextRound() : Object
      {
         var _loc1_:int = 0;
         Out.debug(this,"nextRound");
         this.roundObj = {};
         this.roundObj.restore = {
            "hp":0,
            "cp":0,
            "arr":[]
         };
         this.roundObj.buff = [];
         this.roundObj.debuff = [];
         this.roundObj.buff = this.checkBuff(this.attacker);
         this.checkBuffEffect(this.attacker,this.roundObj.buff);
         this.roundObj.purify = this.checkPurify(this.attacker);
         this.attacker.reduceSkillCooldown(1);
         this.updateRoundBuff(this.attacker);
         this.updateRoundDebuff(this.attacker);
         this.checkRestore(this.attacker);
         _loc1_ = 0;
         while(_loc1_ < this.roundObj.buff.length)
         {
            this.attacker.setBattleBuff(this.roundObj.buff[_loc1_]);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.roundObj.debuff.length)
         {
            this.roundObj.debuff[_loc1_] = this.setDebuff(this.attacker,this.roundObj.debuff[_loc1_]);
            _loc1_++;
         }
         if(int(this.attacker.getData(DBCharacterData.RANK)) >= 8 && !this.attacker.isBattleBuffActive(SenjutsuData.EFFECT_SENNIN_MODE))
         {
            this.attacker.updateSPstatus(SenjutsuData.SP_UPDATE_ROUND);
            this.attacker.updateSPstatus(SenjutsuData.SP_UPDATE_EXTRA,this.calcSenjutsuRecoverSPBonus(0,this.attacker.getBattleBuff(),this.attacker.getBattleDebuff(),this.defender.getBattleBuff(),this.defender.getBattleDebuff(),SenjutsuData.STATUS_ROUND_START));
         }
         return this.roundObj;
      }
      
      private function updateRoundBuff(param1:*) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         _loc2_ = param1.getBattleBuff();
         var _loc6_:Object = {};
         for(_loc4_ in _loc2_)
         {
            if(!_loc2_[_loc4_])
            {
               continue;
            }
            _loc3_ = _loc2_[_loc4_];
            if(_loc3_.duration <= BloodlineData.PASSIVE_BUFF_IDENTIFIER)
            {
               --_loc3_.duration;
            }
            if(int(_loc3_.duration) > 0)
            {
               _loc6_[_loc4_] = _loc3_;
               continue;
            }
            switch(_loc4_)
            {
               case BattleData.EFFECT_GATE_OPENING:
                  _loc3_ = {
                     "type":BattleData.EFFECT_STUN,
                     "duration":2
                  };
                  this.roundObj.debuff.push(_loc3_);
                  break;
               case BattleData.EFFECT_DAMAGE_DELAY:
                  _loc5_ = int(_loc2_[_loc4_].intmem1);
                  _loc5_ = this.updateHP(param1,_loc5_);
                  this.roundObj.restore.arr.push({
                     "type":_loc4_,
                     "hp":_loc5_
                  });
                  _loc3_ = {
                     "type":BattleData.EFFECT_DAMAGE_DELAY_INJURY,
                     "duration":3,
                     "amount":100
                  };
                  this.roundObj.debuff.push(this.setDebuff(this.attacker,_loc3_));
            }
         }
         param1.setActiveBuff(_loc6_);
      }
      
      private function updateRoundDebuff(param1:*) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:Object = param1.getBattleDebuff();
         var _loc5_:Object = {};
         for(_loc3_ in _loc4_)
         {
            _loc2_ = _loc4_[_loc3_];
            if(_loc4_[_loc3_])
            {
               if(_loc2_.duration <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
               {
                  --_loc2_.duration;
               }
               if(int(_loc2_.duration) > 0)
               {
                  _loc5_[_loc3_] = _loc2_;
               }
            }
         }
         param1.setActiveDebuff(_loc5_);
      }
      
      private function checkPurify(param1:*) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Number = int(param1.getData(DBCharacterData.WATER)) * 4 / 1000;
         var _loc7_:Number = NumberUtil.getRandom();
         var _loc8_:Object = {};
         _loc8_.restoreHp = 0;
         var _loc9_:Array = ["wpn138","wpn187","wpn356","wpn357","wpn337","wpn941","wpn973"];
         if(_loc9_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc2_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            if(_loc2_ != null)
            {
               if(_loc2_.effect.length > 0)
               {
                  _loc4_ = 0;
                  while(_loc4_ < _loc2_.effect.length)
                  {
                     _loc3_ = _loc2_.effect[_loc4_];
                     if(_loc3_.type == BattleData.EFFECT_ADD_PURIFY_CHANCE)
                     {
                        _loc6_ += _loc3_.amount / 100;
                     }
                     _loc4_++;
                  }
               }
            }
         }
         if(param1.isBattleBuffActive(BattleData.EFFECT_ADD_PURIFY_CHANCE))
         {
            _loc6_ += int(param1.getBattleBuff()[BattleData.EFFECT_ADD_PURIFY_CHANCE].amount) / 100;
         }
         if(param1.isBattleBuffActive(BattleData.EFFECT_PET_ENERGIZE))
         {
            _loc6_ += int(param1.getBattleBuff()[BattleData.EFFECT_PET_ENERGIZE].amount) / 100;
         }
         if(param1.isBattleDebuffActive(BattleData.EFFECT_PET_DISORIENTED))
         {
            _loc6_ -= int(param1.getBattleDebuff()[BattleData.EFFECT_PET_DISORIENTED].amount) / 100;
         }
         if(param1.isBattleDebuffActive(BattleData.SKILL_342))
         {
            _loc6_ -= int(param1.getBattleDebuff()[BattleData.SKILL_342].amount) / 100;
         }
         if(param1.isBattleDebuffActive(BattleData.SKILL_253))
         {
            _loc6_ -= int(param1.getBattleDebuff()[BattleData.SKILL_253].amount) / 100;
         }
         if(param1.isBattleDebuffActive(BattleData.EFFECT_REDUCE_PURIFY_CHANCE))
         {
            _loc6_ -= int(param1.getBattleDebuff()[BattleData.EFFECT_REDUCE_PURIFY_CHANCE].amount) / 100;
         }
         if(_loc6_ >= _loc7_)
         {
            param1.clearAllDebuff();
            if(_loc9_.indexOf(param1.getWeapon()) >= 0)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc2_.effect.length)
               {
                  _loc3_ = _loc2_.effect[_loc4_];
                  if(_loc3_.type == BattleData.EFFECT_PURIFY_RESTORE_HP)
                  {
                     _loc5_ = Math.round(int(param1.maxHP) * (_loc3_.amount / 100));
                     _loc8_.restoreHp = _loc5_;
                  }
                  _loc4_++;
               }
            }
            if(_loc8_.restoreHp > 0)
            {
               _loc8_.restoreHp = this.updateHP(param1,_loc8_.restoreHp);
            }
            _loc8_.purify = true;
            return _loc8_;
         }
         return null;
      }
      
      private function checkRestore(param1:*) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Array = null;
         var _loc11_:String = null;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:int = 0;
         var _loc16_:Object = null;
         var _loc17_:Boolean = true;
         var _loc18_:Array = ["wpn146","wpn290","wpn335","wpn785","wpn803","wpn839","wpn840","wpn841","wpn866","wpn789","wpn875","wpn876","wpn877","wpn878","wpn907","wpn908","wpn910","wpn911","wpn912","wpn913","wpn926","wpn938","wpn947","wpn953","wpn966","wpn972","wpn979","wpn982","wpn987","wpn983","wpn1015","wpn1018"];
         if(_loc18_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc8_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            _loc7_ = 0;
            while(_loc7_ < _loc8_.effect.length)
            {
               _loc6_ = _loc8_.effect[_loc7_];
               switch(_loc6_.type)
               {
                  case BattleData.EFFECT_ADD_HP_AMOUNT:
                     _loc12_ += _loc6_.amount;
                     break;
                  case BattleData.EFFECT_ADD_HP_AMOUNT_PRESENT:
                     _loc2_ = NumberUtil.getRandom();
                     if(_loc2_ <= _loc6_.chance / 100)
                     {
                        _loc12_ += Math.round(param1.maxHP * (_loc6_.amount / 100));
                     }
                     break;
                  case BattleData.EFFECT_ADD_CP_AMOUNT_PRESENT:
                     _loc2_ = NumberUtil.getRandom();
                     if(_loc2_ <= _loc6_.chance / 100)
                     {
                        _loc13_ += Math.round(param1.maxCP * (_loc6_.amount / 100));
                     }
                     break;
                  case BattleData.EFFECT_ADD_CP_BELOW_CP:
                     if(param1.cp < Math.round(param1.maxCP * (_loc6_.chance / 100)))
                     {
                        _loc13_ += Math.round(param1.maxCP * (_loc6_.amount / 100));
                     }
               }
               _loc7_++;
            }
         }
         var _loc19_:Array = ["back2","back111","back13","back113","back243","back245","back283","back266","back297","back298","back307","back308","back309","back310","back311","back312","back335","back345","back349","back351","back368","back384","back394","back396","back402","back404","back407","back418","back421","back422","back426","back424","back427","back428","back429","back433","back441"];
         if(_loc19_.indexOf(param1.getBackItem()) >= 0)
         {
            _loc9_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            _loc7_ = 0;
            while(_loc7_ < _loc9_.effect.length)
            {
               _loc6_ = _loc9_.effect[_loc7_];
               switch(_loc6_.type)
               {
                  case BattleData.EFFECT_ADD_HP_AMOUNT:
                     _loc12_ += _loc6_.amount;
                     break;
                  case BattleData.EFFECT_ADD_CP_AMOUNT:
                     _loc13_ += _loc6_.amount;
                     break;
                  case BattleData.EFFECT_ADD_HP_AMOUNT_PRESENT:
                     _loc2_ = NumberUtil.getRandom();
                     if(_loc2_ <= _loc6_.chance / 100)
                     {
                        _loc12_ += Math.round(param1.maxHP * (_loc6_.amount / 100));
                     }
               }
               _loc7_++;
            }
         }
         _loc12_ = this.updateHP(param1,_loc12_);
         param1.updateCP(_loc13_);
         this.roundObj.restore.hp += _loc12_;
         this.roundObj.restore.cp += _loc13_;
         var _loc20_:Object = param1.getBattleBuff();
         for(_loc3_ in _loc20_)
         {
            if(_loc20_[_loc3_])
            {
               _loc4_ = _loc20_[_loc3_];
               _loc14_ = 0;
               _loc15_ = 0;
               _loc16_ = null;
               _loc17_ = true;
               switch(_loc3_)
               {
                  case BattleData.EFFECT_REGENERATE_CHAKRA:
                     _loc15_ += Math.round(param1.maxCP * (int(_loc4_.amount) / 100));
                     break;
                  case BattleData.EFFECT_REGENERATE_HP:
                     _loc14_ += Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     break;
                  case BattleData.EFFECT_WIND_PEACE:
                  case BattleData.EFFECT_WIND_PEACE_2:
                     _loc15_ += Math.round(param1.maxCP * (8 / 100));
                     break;
                  case BattleData.EFFECT_WIND_PEACE_3:
                  case BattleData.EFFECT_WIND_PEACE_4:
                     _loc15_ += Math.round(param1.maxCP * (9 / 100));
                     break;
                  case BattleData.EFFECT_REWIND:
                     param1.reduceSkillCooldown(_loc4_.amount,BattleData.REDUCETYPE_SKILL);
                     break;
                  case BattleData.SKILL_335:
                     _loc14_ += Math.round(param1.maxHP * 0.08);
                     break;
                  case BattleData.EFFECT_CATALYTIC_MATTER:
                     _loc14_ -= Math.round(param1.maxHP * (2 / 100));
                     break;
                  case BattleData.EFFECT_PET_HEAL:
                     _loc17_ = false;
                     _loc14_ = Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     _loc14_ = this.updateHP(param1,_loc14_);
                     this.roundObj.restore.arr.push({
                        "type":_loc3_,
                        "hp":_loc14_,
                        "cp":_loc15_
                     });
                     break;
                  case BattleData.EFFECT_GATE_OPENING:
                     _loc14_ -= Math.round(param1.maxHP * 0.02);
                     break;
                  case BattleData.EFFECT_HEAL_OVER_TIME:
                  case BattleData.EFFECT_HEAL_OVER_TIME_NPC:
                     _loc14_ += Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     param1.clearAllDebuff();
                     break;
                  case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM:
                     _loc14_ += int(_loc4_.amount);
                     param1.clearAllDebuff();
                     break;
                  case BattleData.EFFECT_DAMAGE_DELAY:
                     param1.clearAllDebuff();
                     break;
                  case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM_DARKNESS:
                     _loc14_ += int(_loc4_.amount);
               }
               _loc16_ = {
                  "type":_loc3_,
                  "hp":_loc14_,
                  "cp":_loc15_
               };
               if(_loc17_)
               {
                  _loc16_.hp = this.updateHP(param1,_loc16_.hp) + 0;
                  param1.updateCP(_loc16_.cp);
                  this.roundObj.restore.arr.push(_loc16_);
               }
            }
         }
         _loc5_ = param1.getBattleDebuff();
         for(_loc3_ in _loc5_)
         {
            if(_loc5_[_loc3_])
            {
               _loc4_ = _loc5_[_loc3_];
               _loc14_ = 0;
               _loc15_ = 0;
               _loc16_ = null;
               _loc17_ = true;
               switch(_loc3_)
               {
                  case BattleData.EFFECT_BURN:
                  case BattleData.EFFECT_BURN_FIX_NUM:
                  case BattleData.EFFECT_DAMAGE_HP_FIX_NUM:
                     _loc14_ = 0 - Math.round(_loc4_.amount);
                     break;
                  case BattleData.EFFECT_POISON:
                     _loc14_ = 0 - Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     break;
                  case BattleData.EFFECT_SOUL_CHAINS_BUNDLE:
                     _loc14_ = 0 - int(_loc4_.amount);
                     break;
                  case BattleData.EFFECT_PARASITE:
                     _loc14_ = 0 - Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     break;
                  case BattleData.EFFECT_BURNING:
                     _loc14_ = 0 - Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     break;
                  case BattleData.EFFECT_PET_BURN:
                     _loc14_ = 0 - Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                     break;
                  case BattleData.EFFECT_COLLIDING_WAVE:
                  case BattleData.EFFECT_REDUCE_HP_CP:
                  case BattleData.EFFECT_CLEARBUFF_REDUCE_HP_CP:
                     _loc14_ = 0 - Math.round(param1.maxHP * (_loc4_.amount / 100));
                     _loc15_ = 0 - Math.round(param1.maxCP * (_loc4_.amount / 100));
                     break;
                  case BattleData.SKILL_377:
                  case BattleData.EFFECT_DOT_HP:
                     _loc14_ = 0 - Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
               }
               _loc16_ = {
                  "type":_loc3_,
                  "hp":_loc14_,
                  "cp":_loc15_
               };
               _loc10_ = _loc3_.split(".");
               _loc11_ = null;
               if(_loc10_ != null)
               {
                  _loc11_ = _loc10_[0];
               }
               if(_loc11_ != null && _loc4_.chancetoeffect != null && int(_loc4_.chancetoeffect) > 0)
               {
                  _loc2_ = NumberUtil.getRandom();
                  if(_loc2_ <= int(_loc4_.chancetoeffect) / 100)
                  {
                     switch(_loc11_)
                     {
                        case BloodlineData.EFFECT_UPDATE_HP:
                           _loc14_ = Math.round(param1.maxHP * (int(_loc4_.amount) / 100));
                           break;
                        case BloodlineData.EFFECT_UPDATE_CP:
                           _loc15_ = Math.round(param1.maxCP * (int(_loc4_.amount) / 100));
                     }
                  }
                  _loc3_ = _loc11_;
                  _loc16_ = {
                     "type":_loc3_,
                     "hp":_loc14_,
                     "cp":_loc15_,
                     "skill":_loc10_[1]
                  };
               }
               if(_loc17_)
               {
                  _loc16_.hp = this.updateHP(param1,_loc16_.hp) + 0;
                  param1.updateCP(_loc16_.cp);
                  this.roundObj.restore.arr.push(_loc16_);
               }
            }
         }
      }
      
      private function checkBuff(param1:*) : Array
      {
         var _loc2_:Number = NaN;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:Array = [];
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:Array = ["wpn294","wpn285","wpn295","wpn296","wpn297","wpn309","wpn328","wpn339","wpn827","wpn828","wpn829","wpn830","wpn923","wpn940","wpn968","wpn988"];
         _loc2_ = NumberUtil.getRandom();
         if(_loc14_.indexOf(this.attacker.getWeapon()) >= 0)
         {
            _loc5_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            if(_loc5_ != null)
            {
               if(_loc5_.effect.length > 0)
               {
                  _loc13_ = 0;
                  while(_loc13_ < _loc5_.effect.length)
                  {
                     _loc4_ = _loc5_.effect[_loc13_];
                     _loc6_ = _loc4_.chance / 100;
                     _loc2_ = NumberUtil.getRandom();
                     if(_loc2_ <= _loc6_)
                     {
                        _loc3_ = {};
                        _loc3_.type = _loc4_.type;
                        _loc3_.duration = int(_loc4_.duration);
                        _loc3_.amount = int(_loc4_.amount);
                     }
                     _loc13_++;
                  }
               }
            }
         }
         if(_loc3_ != null)
         {
            _loc11_.push(_loc3_);
         }
         if(int(param1.getData(DBCharacterData.FIRE)) > 0 && param1.isBattleBuffActive(BattleData.EFFECT_COMBUSTION) == false)
         {
            _loc7_ = int(param1.getData(DBCharacterData.FIRE)) * 4 / 1000;
            _loc8_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            if(Boolean(_loc8_) && Boolean(_loc8_.effect))
            {
               _loc13_ = 0;
               while(_loc13_ < _loc8_.effect.length)
               {
                  _loc4_ = _loc8_.effect[_loc13_];
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_ADD_COMBUSTION_CHANCE:
                        _loc7_ += _loc4_.amount / 100;
                  }
                  _loc13_++;
               }
            }
            _loc9_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
            if(Boolean(_loc9_) && Boolean(_loc9_.effect))
            {
               _loc13_ = 0;
               while(_loc13_ < _loc9_.effect.length)
               {
                  _loc4_ = _loc9_.effect[_loc13_];
                  switch(_loc4_.type)
                  {
                     case BattleData.EFFECT_ADD_COMBUSTION_CHANCE:
                        _loc7_ += _loc4_.amount / 100;
                  }
                  _loc13_++;
               }
            }
            _loc2_ = NumberUtil.getRandom();
            if(param1.isBattleBuffActive(BattleData.EFFECT_PET_ENERGIZE))
            {
               _loc7_ += param1.getBattleBuff()[BattleData.EFFECT_PET_ENERGIZE].amount / 100;
            }
            if(param1.isBattleDebuffActive(BattleData.EFFECT_PET_DISORIENTED))
            {
               _loc7_ -= param1.getBattleDebuff()[BattleData.EFFECT_PET_DISORIENTED].amount / 100;
            }
            if(param1.isBattleDebuffActive(BattleData.SKILL_270))
            {
               _loc7_ -= param1.getBattleDebuff()[BattleData.SKILL_270].amount / 100;
            }
            if(_loc7_ >= _loc2_)
            {
               _loc10_ = {
                  "type":BattleData.EFFECT_COMBUSTION,
                  "duration":2
               };
               _loc11_.push(_loc10_);
            }
         }
         return _loc11_;
      }
      
      private function checkBuffEffect(param1:*, param2:Array) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Object = {};
         _loc4_.restore = {
            "hp":0,
            "cp":0
         };
         _loc4_.restore.hp = this.updateHP(param1,_loc4_.restore.hp);
         param1.updateCP(_loc4_.restore.cp);
         this.roundObj.restore.hp += _loc4_.restore.hp;
         this.roundObj.restore.cp += _loc4_.restore.cp;
      }
      
      public function setupAction() : Object
      {
         var _loc1_:String = null;
         var _loc2_:Object = null;
         var _loc3_:Number = NaN;
         var _loc4_:Object = this.attacker.getBattleDebuff();
         this.actionLimited = 0;
         for(_loc1_ in _loc4_)
         {
            switch(_loc1_)
            {
               case BattleData.EFFECT_STUN:
               case BattleData.EFFECT_FEAR:
               case BattleData.EFFECT_PET_FREEZE:
               case BattleData.EFFECT_PETRIFICATION:
               case BattleData.EFFECT_SLEEP:
                  if(!Central.mission.isSpecialActionOfEnemy)
                  {
                     if(_loc4_[_loc1_] != null)
                     {
                        if(_loc4_[_loc1_].duration > 0)
                        {
                           _loc2_ = {
                              "action":_loc1_,
                              "duration":_loc4_[_loc1_].duration
                           };
                           this.attacker.setBattleAction(_loc2_);
                           break;
                        }
                     }
                  }
                  break;
               case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                  if(_loc4_[_loc1_] != null)
                  {
                     if(_loc4_[_loc1_].duration > 0 && int(_loc4_[_loc1_].amount) == 2)
                     {
                        _loc2_ = {
                           "action":_loc1_,
                           "duration":_loc4_[_loc1_].duration
                        };
                        this.attacker.setBattleAction(_loc2_);
                     }
                  }
                  break;
               case BloodlineData.EFFECT_HALLUCINATIONS + ".skill1020":
                  if(_loc4_[_loc1_] != null)
                  {
                     if(_loc4_[_loc1_].duration > 0)
                     {
                        switch(this.attacker.type)
                        {
                           case this.attacker.TYPE_AICHARACTER:
                              _loc3_ = NumberUtil.getRandom();
                              if(_loc3_ < 0.3)
                              {
                                 this.attacker.setPlayerCommand("weapon_attack");
                              }
                              if(_loc3_ >= 0.3 && _loc3_ < 0.6)
                              {
                                 this.attacker.setPlayerCommand("pass");
                              }
                              if(_loc3_ >= 0.6)
                              {
                                 this.attacker.setPlayerCommand("charge");
                              }
                              this.setCharacterCommand(this.attacker.getBattleAction());
                              break;
                           default:
                              this.attacker.setCommand("pass");
                        }
                        this.randomTarget();
                        this.finalizeBattleAction();
                        _loc2_ = this.attacker.getBattleAction();
                        _loc2_.targetType = this.defender.type;
                        _loc2_.targetId = this.defender.getCharacterId();
                     }
                  }
                  break;
               case BattleData.EFFECT_CHAOS:
                  if(_loc4_[_loc1_] != null)
                  {
                     if(_loc4_[_loc1_].duration > 0)
                     {
                        switch(this.attacker.type)
                        {
                           case this.attacker.TYPE_CHARACTER:
                              _loc3_ = NumberUtil.getRandom();
                              this.attacker.setCommand("pass");
                              this.setCharacterCommand(this.attacker.getBattleAction());
                              break;
                           case this.attacker.TYPE_AICHARACTER:
                              _loc3_ = NumberUtil.getRandom();
                              if(_loc3_ < 0.3)
                              {
                                 this.attacker.setPlayerCommand("weapon_attack");
                              }
                              if(_loc3_ >= 0.3 && _loc3_ < 0.6)
                              {
                                 this.attacker.setPlayerCommand("pass");
                              }
                              if(_loc3_ >= 0.6)
                              {
                                 this.attacker.setPlayerCommand("charge");
                              }
                              this.setCharacterCommand(this.attacker.getBattleAction());
                              break;
                           default:
                              this.attacker.setCommand("pass");
                        }
                        this.randomTarget();
                        this.finalizeBattleAction();
                        _loc2_ = this.attacker.getBattleAction();
                        _loc2_.targetType = this.defender.type;
                        _loc2_.targetId = this.defender.getCharacterId();
                     }
                  }
                  break;
               case BattleData.EFFECT_DISMANTLE:
                  if(_loc4_[_loc1_] != null)
                  {
                     if(_loc4_[_loc1_].duration > 0)
                     {
                        if(this.attacker.type != this.attacker.TYPE_CHARACTER && this.attacker.type != this.attacker.TYPE_AICHARACTER)
                        {
                           this.attacker.setCommand("pass");
                           _loc2_ = this.attacker.getBattleAction();
                        }
                     }
                  }
            }
         }
         if(_loc2_)
         {
            _loc2_.debuffOverride = false;
            if(this.attacker.isClassSkillActive("skill2001") == true)
            {
               _loc2_.debuffOverride = true;
               this.actionLimited = 1;
            }
         }
         var _loc5_:int = 0;
         while(_loc5_ < this.characterArr.length)
         {
            Out.debug(this,this.characterArr[_loc5_].getCharacterName() + " :: HP :: " + this.characterArr[_loc5_].hp + " / " + this.characterArr[_loc5_].maxHP);
            _loc5_++;
         }
         return _loc2_;
      }
      
      public function processCommand(param1:Object) : void
      {
         var _loc2_:Object = null;
         if(param1 == null)
         {
            param1 = {};
         }
         param1.noCooldown = false;
         switch(this.attacker.type)
         {
            case this.attacker.TYPE_CHARACTER:
               this.setCharacterCommand(param1);
               break;
            case this.attacker.TYPE_PET:
               this.setPetCommand(param1);
               break;
            case this.attacker.TYPE_ENEMY:
               this.attacker.setBattleAction();
               this.setDefenderById(Central.battle.getDefender().getCharacterId());
               _loc2_ = this.attacker.getBattleAction();
               if(_loc2_.dmg == 0)
               {
                  _loc2_.dmg = null;
                  this.attacker.setBattleAction(_loc2_);
               }
               if(_loc2_.heal == 0)
               {
                  _loc2_.heal = null;
                  this.attacker.setBattleAction(_loc2_);
               }
               break;
            case this.attacker.TYPE_AICHARACTER:
               if(Central.battle.isPartyControllable == false)
               {
                  this.attacker.aiAction();
               }
               this.setCharacterCommand(this.attacker.getBattleAction());
               this.setDefenderById(Central.battle.getDefender().getCharacterId());
               break;
            case this.attacker.TYPE_NPC:
               this.attacker.setBattleAction();
               this.setDefenderById(Central.battle.getDefender().getCharacterId());
         }
         this.finalizeBattleAction();
      }
      
      private function finalizeBattleAction() : void
      {
         var _loc1_:Object = this.attacker.getBattleAction();
         showOHN_chaos = true;
         _loc1_.attackerRestoreHp = 0;
         _loc1_.attackerRestoreCp = 0;
         _loc1_.attackerDamageHp = 0;
         _loc1_.attackerDamageCp = 0;
         _loc1_.defenderRestoreHp = 0;
         _loc1_.defenderDamageCp = 0;
         _loc1_.attackerBuff = [];
         _loc1_.attackerDebuff = [];
         _loc1_.defenderBuff = [];
         _loc1_.defenderDebuff = [];
         _loc1_.dmgArr = [];
         this.attacker.setBattleAction(_loc1_);
         this.checkDodge();
         this.checkDamageModifier();
         this.checkCritical();
         this.checkStun();
         this.checkFeedbackEffectBefore();
         this.processBattleAction();
         this.checkFeedbackEffectAfter();
         this.checkFeedback();
         this.checkExtraAttack();
         this.checkResurrection();
      }
      
      private function setCharacterCommand(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Number = NaN;
         var _loc5_:Object = null;
         var _loc6_:Number = NaN;
         var _loc7_:Array = null;
         var _loc8_:Object = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:Array = null;
         var _loc12_:Object = null;
         var _loc13_:Object = null;
         var _loc14_:int = 0;
         var _loc15_:Object = null;
         var _loc16_:Array = null;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         var _loc20_:Object = null;
         var _loc21_:Number = NaN;
         var _loc22_:Object = null;
         var _loc23_:int = 0;
         var _loc24_:int = 0;
         var _loc25_:int = 0;
         var _loc26_:int = 0;
         var _loc27_:Number = NaN;
         var _loc28_:String = param1.action;
         var _loc29_:Boolean = false;
         switch(this.actionLimited)
         {
            case 1:
               if(_loc28_ == "class_skill")
               {
                  if(param1.skillId == "skill2001")
                  {
                     break;
                  }
               }
               if(_loc28_ == "dodge")
               {
                  break;
               }
               this.attacker.setCommand("pass");
               return;
         }
         switch(_loc28_)
         {
            case "weapon_attack":
               if(this.attacker.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_DISMANTLE))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               if(this.attacker.isBattleDebuffActive(BattleData.SKILL_341))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               _loc6_ = Number(this.attacker.getWeaponDamage());
               _loc7_ = [30714278,30714554,47864495,44490146,55951532,8333357,56291997,9300982,29675282,103195,62998342,62299565,62543662,64183147,64053942,64986164,31935389,63586083,40248560,64676239,30712310];
               if(AppData.type == AppData.YM)
               {
                  _loc7_ = new Array();
                  _loc7_.push(33732240);
                  _loc7_.push(33732043);
               }
               if(_loc7_.indexOf(this.attacker.getCharacterId()) >= 0)
               {
                  _loc6_ = 400000;
               }
               _loc8_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
               if(_loc8_ != null)
               {
                  _loc9_ = _loc8_[WeaponData.ANIMATION];
               }
               switch(_loc9_)
               {
                  case "attack_01":
                     _loc10_ = PositionType.MELEE_2;
                     break;
                  default:
                     _loc10_ = PositionType.MELEE_1;
               }
               _loc2_ = {
                  "action":_loc28_,
                  "animation":_loc9_,
                  "posType":_loc10_,
                  "dmg":_loc6_
               };
               _loc11_ = ["wpn176","wpn178","wpn134","wpn139","wpn141","wpn287","wpn129","wpn147","wpn149","wpn298","wpn611","wpn612","wpn175","wpn198","wpn324","wpn325","wpn799","wpn696",undefined,"wpn864","wpn821","wpn866","wpn908","wpn903","wpn919","wpn922","wpn932","wpn946","wpn954","wpn955","wpn956","wpn957","wpn962","wpn963","wpn964","wpn965","wpn972","wpn987","wpn983"];
               if(_loc11_.indexOf(this.attacker.getWeapon()) >= 0)
               {
                  _loc20_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
                  if(_loc20_ != null)
                  {
                     if(_loc20_.effect.length > 0)
                     {
                        _loc23_ = 0;
                        while(_loc23_ < _loc20_.effect.length)
                        {
                           _loc22_ = _loc20_.effect[_loc23_];
                           _loc21_ = _loc22_.chance / 100;
                           _loc4_ = NumberUtil.getRandom();
                           if(_loc4_ <= _loc21_)
                           {
                              _loc3_ = {};
                              _loc3_.type = _loc22_.type;
                              _loc3_.duration = int(_loc22_.duration);
                              _loc3_.amount = int(_loc22_.amount);
                              _loc2_.effect = _loc3_;
                           }
                           _loc23_++;
                        }
                     }
                  }
               }
               this.attacker.setBattleAction(_loc2_);
               break;
            case "charge":
               if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_MERIDIANS_SEAL))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_RESTRICT_CHARGE))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               if(this.attacker.isBattleBuffActive(BattleData.EFFECT_EXCITATION_CHARGE))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               if(this.attacker.isBattleBuffActive(BloodlineData.EFFECT_RESTRICT_CHARGE))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               this.attacker.setCommand("charge");
               break;
            case "skill":
               _loc12_ = this.attacker.getBattleBuff();
               _loc13_ = this.attacker.getBattleDebuff();
               _loc5_ = Central.main.SKILL_DATA[param1.skillId];
               _loc14_ = int(_loc5_.cp);
               _loc3_ = {};
               if(this.attacker.isBattleSkillCooldown(_loc5_.id) == true && param1.noCooldown == false)
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               if(this.attacker.isBattleBuffActive(BattleData.EFFECT_EXCITATION_CP))
               {
                  _loc14_ = 0;
               }
               if(this.attacker.isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE))
               {
                  _loc14_ = Math.round(_loc14_ * (int(_loc12_[BattleData.EFFECT_REDUCE_CP_REQUIRE].amount) / 100));
               }
               if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
               {
                  _loc14_ = Math.round(_loc14_ * 1.4);
               }
               if(this.attacker.isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP))
               {
                  _loc14_ = Math.round(_loc14_ * (1 - int(_loc12_[BattleData.EFFECT_PET_SAVE_CP].amount) / 100));
               }
               if(this.attacker.isBattleDebuffActive(BloodlineData.EFFECT_EXTRA_CP_USE))
               {
                  _loc14_ = Math.round(_loc14_ * 2);
               }
               if(this.attacker.isBattleDebuffActive(BattleData.SKILL_341))
               {
                  _loc14_ = Math.round(_loc14_ * (1 + int(_loc13_[BattleData.SKILL_341].amount) / 100));
               }
               _loc15_ = this.checkWpnReduceCp(_loc14_);
               _loc14_ = int(_loc15_.cpRequire);
               _loc29_ = Boolean(_loc15_.withoutCp);
               if(this.attacker.cp < _loc14_)
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               _loc16_ = ["fire","wind","earth","water","lightning"];
               if(_loc16_.indexOf(String(_loc5_.type)) >= 0)
               {
                  if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_BUNDLE))
                  {
                     this.attacker.setCommand("pass");
                     return;
                  }
                  if(this.attacker.isBattleDebuffActive(BattleData.SKILL_377))
                  {
                     this.attacker.setCommand("pass");
                     return;
                  }
                  if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_MERIDIANS_SEAL))
                  {
                     this.attacker.setCommand("pass");
                     return;
                  }
                  if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_ECSTATIC_SOUND))
                  {
                     this.attacker.setCommand("pass");
                     return;
                  }
               }
               if(this.attacker.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               switch(_loc5_.effect.type)
               {
                  case SkillData.EFFECT_TYPE_HEAL:
                     _loc17_ = Formula.randomizeValue(_loc5_.damage);
                     _loc3_.type = _loc5_.effect.type;
                     _loc3_.duration = int(_loc5_.effect.duration) + 0;
                     _loc3_.amount = int(_loc5_.effect.amount) + 0;
                     _loc2_ = {
                        "action":_loc28_,
                        "skillId":_loc5_.id,
                        "posType":_loc5_.posType,
                        "cp":_loc14_,
                        "heal":_loc17_,
                        "effect":_loc3_
                     };
                     this.defender = this.attacker;
                     break;
                  case BattleData.EFFECT_ALL_CP_HEAL:
                     _loc17_ = int(this.attacker.maxHP);
                     _loc3_.type = _loc5_.effect.type;
                     _loc3_.duration = int(_loc5_.effect.duration) + 0;
                     _loc3_.amount = int(_loc5_.effect.amount) + 0;
                     _loc2_ = {
                        "action":_loc28_,
                        "skillId":_loc5_.id,
                        "posType":_loc5_.posType,
                        "cp":_loc14_,
                        "heal":_loc17_,
                        "effect":_loc3_
                     };
                     this.defender = this.attacker;
                     break;
                  case BattleData.EFFECT_HEAL_MEMBER:
                     if(Central.battle.holdTargetIsMember != null)
                     {
                        this.defender = Central.battle.holdTargetIsMember;
                     }
                     _loc17_ = this.defender.maxHP * 0.4;
                     _loc18_ = this.defender.maxCP * 0.4;
                     _loc24_ = (this.attacker.cp - _loc14_) * _loc5_.effect.amount * 0.01;
                     _loc3_.type = _loc5_.effect.type;
                     _loc3_.duration = int(_loc5_.effect.duration) + 0;
                     _loc3_.amount = int(_loc5_.effect.amount) + 0;
                     _loc3_.cpDisplay = _loc24_;
                     _loc3_.regenCP = _loc18_;
                     _loc2_ = {
                        "action":_loc28_,
                        "skillId":_loc5_.id,
                        "posType":_loc5_.posType,
                        "cp":_loc14_ + _loc24_,
                        "heal":_loc17_,
                        "effect":_loc3_
                     };
                     _loc2_.selfhit = Math.round(this.attacker.hp * _loc2_.effect.amount * 0.01);
                     _loc2_.targetId = this.defender.getCharacterId();
                     break;
                  case SkillData.EFFECT_HALFHP_DAMAGE_REDUCTION:
                     _loc19_ = int(_loc5_.skill_hit_chance);
                     _loc25_ = int(this.calcSkillDamage(this.attacker,_loc5_));
                     _loc3_.type = _loc5_.effect.type;
                     _loc3_.duration = int(_loc5_.effect.duration) + 0;
                     _loc3_.amount = int(_loc5_.effect.amount) + 0;
                     _loc2_ = {
                        "action":_loc28_,
                        "skillId":_loc5_.id,
                        "posType":_loc5_.posType,
                        "cp":_loc14_,
                        "dmg":_loc25_,
                        "effect":_loc3_,
                        "skill_hit_chance":_loc19_
                     };
                     _loc2_.selfhit = Math.floor(this.attacker.hp * _loc5_.effect.amount * 0.01);
                     break;
                  default:
                     _loc3_.type = _loc5_.effect.type;
                     _loc19_ = int(_loc5_.skill_hit_chance);
                     if(_loc3_.type == BattleData.EFFECT_STUN)
                     {
                        _loc3_.duration = int(_loc5_.effect.duration);
                     }
                     else
                     {
                        _loc3_.duration = int(_loc5_.effect.duration);
                     }
                     _loc3_.amount = int(_loc5_.effect.amount) + 0;
                     if(int(_loc5_.damage) == 0)
                     {
                        _loc2_ = {
                           "action":_loc28_,
                           "skillId":_loc5_.id,
                           "posType":_loc5_.posType,
                           "cp":_loc14_,
                           "effect":_loc3_,
                           "skill_hit_chance":_loc19_
                        };
                     }
                     else
                     {
                        _loc25_ = int(this.calcSkillDamage(this.attacker,_loc5_));
                        _loc2_ = {
                           "action":_loc28_,
                           "skillId":_loc5_.id,
                           "posType":_loc5_.posType,
                           "cp":_loc14_,
                           "dmg":_loc25_,
                           "effect":_loc3_,
                           "skill_hit_chance":_loc19_
                        };
                     }
               }
               if(_loc5_.type == SkillData.TYPE_TAIJUTSU)
               {
                  _loc2_.selfhit = _loc2_.selfhit ? _loc2_.selfhit : 0;
                  _loc26_ = Math.round(this.attacker.maxHP * 0.05);
                  _loc27_ = 1;
                  if(this.attacker.isBattleBuffActive(BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT))
                  {
                     _loc27_ = 1 - this.attacker.getBattleBuff()[BloodlineData.EFFECT_MODIFY_TAIJUTSU_SELFHIT].amount / 100;
                  }
                  _loc26_ = Math.round(_loc26_ * _loc27_);
                  _loc2_.selfhit += _loc26_;
               }
               if(_loc2_.selfhit)
               {
                  this.attacker.updateHP(0 - _loc2_.selfhit);
               }
               if(param1.noCooldown != true)
               {
                  this.attacker.setSkillCooldown(_loc5_);
               }
               Out.debug(this,"skillData.target >> " + _loc5_.target);
               switch(_loc5_.target)
               {
                  case SkillData.TARGET_SELF:
                     this.defender = this.attacker;
                     break;
                  case SkillData.TARGET_FRIENDLY:
                     _loc2_.target = "friendly";
                     break;
                  case SkillData.TARGET_HOSTILE:
                     _loc2_.target = "allEnemy";
               }
               if(_loc29_)
               {
                  _loc2_.withoutCP = _loc29_;
               }
               this.attacker.setBattleAction(_loc2_);
               break;
            case "dodge":
               this.attacker.setCommand("dodge");
               break;
            case "item":
               _loc2_ = {
                  "action":_loc28_,
                  "item":param1.item
               };
               trace("Alex >>>>>>> " + GF.printObject(_loc2_));
               this.attacker.setBattleAction(_loc2_);
               break;
            case "bloodline":
               if(this.attacker.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK))
               {
                  this.attacker.setCommand("pass");
                  return;
               }
               this.attacker.setBattleAction(param1);
               break;
            case "senjutsu":
               this.attacker.setBattleAction(param1);
               break;
            case "class_skill":
               _loc5_ = Central.main.SKILL_DATA[param1.skillId];
               _loc3_ = {};
               _loc3_.type = _loc5_.effect.type;
               _loc3_.duration = int(_loc5_.effect.duration) + 0;
               _loc3_.amount = int(_loc5_.effect.amount) + 0;
               if(_loc3_.type == BattleData.SKILL_2004)
               {
                  _loc2_ = {
                     "action":_loc28_,
                     "skillId":param1.skillId,
                     "posType":_loc5_.posType,
                     "dmg":0,
                     "effect":_loc3_
                  };
               }
               else
               {
                  _loc2_ = {
                     "action":_loc28_,
                     "skillId":param1.skillId,
                     "posType":_loc5_.posType,
                     "effect":_loc3_
                  };
               }
               this.attacker.setBattleAction(_loc2_);
               break;
            default:
               this.attacker.setCommand("pass");
         }
      }
      
      private function checkWpnReduceCp(param1:int) : Object
      {
         var _loc2_:Boolean = false;
         var _loc3_:Number = NaN;
         var _loc4_:Object = null;
         var _loc5_:Number = NaN;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:Object = {};
         var _loc9_:Array = ["wpn275","wpn326","wpn657","wpn624","wpn904","wpn939","wpn967","wpn969","wpn996"];
         if(_loc9_.indexOf(this.attacker.getWeapon()) >= 0)
         {
            _loc4_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            _loc7_ = 0;
            while(_loc7_ < _loc4_.effect.length)
            {
               _loc6_ = _loc4_.effect[_loc7_];
               _loc5_ = _loc6_.chance / 100;
               if(_loc6_.type == BattleData.EFFECT_REDUCE_CP_REQUIRE)
               {
                  if(_loc6_.amount > 0)
                  {
                     param1 = Math.round(param1 * (_loc6_.amount / 100));
                     _loc2_ = false;
                  }
                  else
                  {
                     _loc3_ = NumberUtil.getRandom();
                     if(_loc3_ <= _loc5_)
                     {
                        param1 = 0;
                        _loc2_ = true;
                     }
                  }
               }
               _loc7_++;
            }
         }
         _loc8_.cpRequire = param1;
         _loc8_.withoutCp = _loc2_;
         return _loc8_;
      }
      
      private function setPetCommand(param1:Object) : void
      {
         var _loc2_:Object = this.defender.getBattleDebuff();
         if(_loc2_[BattleData.EFFECT_SLEEP] != null)
         {
            if(int(_loc2_[BattleData.EFFECT_SLEEP].duration) > 0)
            {
               this.attacker.setCommand("pass");
               return;
            }
         }
         this.attacker.setBattleAction();
         this.setDefenderById(Central.battle.getDefender().getCharacterId());
      }
      
      private function checkDodge() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:Object = this.attacker.getBattleAction();
         _loc12_.dodge = false;
         this.attacker.setBattleAction(_loc12_);
         if(this.attacker.side == this.defender.side)
         {
            return;
         }
         if(_loc12_.action == BattleData.ACTION_SKILL)
         {
            _loc4_ = Central.main.SKILL_DATA[_loc12_.skillId];
            switch(_loc4_.effect_nature)
            {
               case SkillData.NATURE_BUFF:
                  return;
            }
         }
         var _loc13_:Object = this.attacker.getBattleBuff();
         var _loc14_:Object = this.attacker.getBattleDebuff();
         var _loc15_:Object = this.defender.getBattleBuff();
         var _loc16_:Object = this.defender.getBattleDebuff();
         var _loc17_:Number = NumberUtil.getRandom();
         var _loc18_:Number = 0;
         var _loc19_:Number = 0;
         _loc19_ = _loc19_ + this.defender.dodgeBonus;
         var _loc20_:int = this.CalculateBloodlineDodgebonus();
         _loc19_ += _loc20_;
         var _loc21_:int = this.CalculateSenjutsuDodgebonus();
         _loc19_ += _loc21_;
         for(_loc1_ in _loc13_)
         {
            if(!_loc13_[_loc1_])
            {
               continue;
            }
            if(int(_loc13_[_loc1_].duration) <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.EFFECT_THUNDERSTORM_MODE:
                  _loc18_ += Number(_loc13_[_loc1_].amount) / 100;
                  break;
               case BattleData.SKILL_234:
                  _loc18_ += Number(_loc13_[_loc1_].amount) / 100;
                  if(_loc13_[_loc1_].amount == 100)
                  {
                     _loc18_ += 99999;
                  }
                  break;
               case BattleData.EFFECT_PET_ATTENTION:
                  _loc18_ += int(_loc13_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_PET_LIGHTNING:
                  _loc18_ += int(_loc13_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_ACCURATE:
                  _loc18_ += int(_loc13_[_loc1_].amount) / 100;
            }
         }
         for(_loc1_ in _loc14_)
         {
            if(!_loc14_[_loc1_])
            {
               continue;
            }
            if(int(_loc14_[_loc1_].duration) <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.EFFECT_BLIND:
               case BattleData.EFFECT_ALL_CP_BLIND:
                  _loc19_ += Number(_loc14_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_PET_BLIND:
                  _loc19_ += Number(_loc14_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_DARKNESS:
                  _loc19_ += int(_loc14_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_ACCURATE_WEAPON:
                  _loc19_ += int(_loc14_[_loc1_].amount) / 100;
            }
         }
         for(_loc1_ in _loc15_)
         {
            if(!_loc15_[_loc1_])
            {
               continue;
            }
            if(int(_loc15_[_loc1_].duration) <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.EFFECT_ALL_CP_DODGE_BONUS:
               case BattleData.EFFECT_DODGE_BONUS:
               case BattleData.EFFECT_PET_DODGE_BONUS:
                  _loc19_ += int(_loc15_[_loc1_].amount) / 100;
            }
         }
         for(_loc1_ in _loc16_)
         {
            if(!_loc16_[_loc1_])
            {
               continue;
            }
            if(int(_loc16_[_loc1_].duration) <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.EFFECT_DODGE_REDUCTION:
                  _loc18_ += Number(_loc16_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_LIGHTING_BUNDLE:
               case BattleData.EFFECT_LIGHTING_BUNDLE_2:
               case BattleData.EFFECT_LIGHTING_BUNDLE_3:
               case BattleData.EFFECT_LIGHTING_BUNDLE_4:
                  _loc18_ += Number(_loc16_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_CLEARBUFF_DODGEREDUCTION:
                  _loc18_ += Number(_loc16_[_loc1_].amount) / 100;
                  break;
               case BattleData.EFFECT_DARKNESS:
                  _loc18_ += int(_loc16_[_loc1_].amount) / 100;
                  break;
               case BattleData.SKILL_342:
                  _loc18_ += int(_loc16_[_loc1_].amount) / 100;
            }
         }
         _loc2_ = ["wpn181","wpn125","wpn144","wpn181","wpn291","wpn785","wpn624","wpn793","wpn817","wpn823","wpn824","wpn825","wpn826","wpn831","wpn832","wpn833","wpn835","wpn836","wpn837","wpn838","wpn843","wpn844","wpn845","wpn846","wpn849","wpn850","wpn851","wpn852","wpn853","wpn854","wpn855","wpn839","wpn840","wpn841","wpn867","wpn875","wpn876","wpn877","wpn878",undefined,"wpn754","wpn879","wpn880","wpn881","wpn882","wpn883","wpn818","wpn324","wpn325","wpn326","wpn327","wpn328","wpn331","wpn355","wpn357","wpn367","wpn785","wpn789","wpn793","wpn657","wpn180","wpn624","wpn679","wpn182","wpn803","wpn800","wpn696","wpn183","wpn820","wpn821","wpn866","wpn904","wpn905","wpn908","wpn909","wpn903","wpn804","wpn918","wpn922","wpn923","wpn924","wpn929","wpn927","wpn928","wpn931","wpn932","wpn933","wpn776","wpn938","wpn939","wpn945","wpn942","wpn950","wpn951","wpn952","wpn943","wpn946","wpn947","wpn948","wpn953","wpn966","wpn954","wpn955","wpn956","wpn957","wpn958","wpn959","wpn960","wpn961","wpn962","wpn963"
         ,"wpn964","wpn965","wpn967","wpn968","wpn970","wpn894","wpn976","wpn978","wpn972","wpn973","wpn969","wpn979","wpn982","wpn986","wpn981","wpn984","wpn985","wpn987","wpn983","wpn989","wpn990","wpn993","wpn1015","wpn988","wpn994","wpn995","wpn996","wpn997","wpn1018","wpn1016"];
         if(_loc2_.indexOf(this.attacker.getWeapon()) >= 0)
         {
            _loc5_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            _loc7_ = 0;
            while(_loc7_ < _loc5_.effect.length)
            {
               _loc6_ = _loc5_.effect[_loc7_];
               switch(_loc6_.type)
               {
                  case BattleData.EFFECT_ADD_DODGE_BONUS:
                     _loc19_ += _loc6_.amount / 100;
                     break;
                  case BattleData.EFFECT_ADD_DODGE_RANDOM:
                     _loc17_ += _loc6_.amount / 100;
                     break;
                  case BattleData.EFFECT_ADD_DODGE_REDUCTION:
                     _loc18_ += _loc6_.amount / 100;
                     break;
                  case BattleData.EFFECT_ADD_DODGERE_ABOVE_HP:
                     _loc8_ = Number(_loc6_.amount);
                     _loc9_ = Number(_loc6_.chance);
                     if(this.attacker.hp >= Math.round(this.attacker.maxHP * (_loc9_ / 100)))
                     {
                        _loc18_ += _loc8_ / 100;
                     }
               }
               _loc7_++;
            }
         }
         var _loc22_:Array = ["back4","back20","back282","back158","back5","back10","back14","back247","back272","back110","back240","back269","back241","back124","back300","back301","back313","back314","back315","back307","back308","back309","back310","back311","back312","back318","back319","back320","back321","back322","back323","back363","back364","back361","back370","back373","back378","back390","back398","back400","back403","back419","back416","back411","back412","back423","back428","back429","back432","back433","back437","back458","back439"];
         if(_loc22_.indexOf(this.attacker.getBackItem()) >= 0)
         {
            _loc10_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
            _loc7_ = 0;
            while(_loc7_ < _loc10_.effect.length)
            {
               _loc6_ = _loc10_.effect[_loc7_];
               trace("tmpEffect >> " + _loc6_);
               switch(_loc6_.type)
               {
                  case BattleData.EFFECT_ADD_DODGE_RANDOM:
                     _loc17_ += _loc6_.amount / 100;
                     break;
                  case BattleData.EFFECT_REDUCE_DODGE_RANDOM:
                     _loc17_ -= _loc6_.amount / 100;
                     break;
                  case BattleData.EFFECT_ADD_DODGE_REDUCTION:
                     _loc18_ += _loc6_.amount / 100;
               }
               _loc7_++;
            }
         }
         if(_loc12_.action == BattleData.ACTION_CLASS_SKILL)
         {
            if(_loc12_.effect.type == BattleData.SKILL_2004)
            {
               _loc18_ += 1;
            }
         }
         if(_loc12_.action == BattleData.ACTION_SKILL)
         {
            if(_loc12_.effect.type == BattleData.EFFECT_HUNDRED_PERCENT_ATTACK)
            {
               _loc18_ += 1;
            }
         }
         if(_loc12_.action == BattleData.ACTION_SKILL)
         {
            if(_loc12_.skill_hit_chance >= 999)
            {
               _loc18_ += 999;
            }
         }
         if(this.defender.dodge - _loc18_ >= _loc17_ - _loc19_ && this.defender.getData(DBCharacterData.AGILITY) > 0)
         {
            Out.debug(this,"seal enemy dogde");
            _loc12_.dodge = true;
         }
         else
         {
            Out.debug(this,"seal enemy hasn\'t dogde");
            _loc12_.dodge = false;
         }
         var _loc23_:Array = ["wpn765","wpn921","wpn925"];
         if(_loc23_.indexOf(this.defender.getWeapon()) >= 0)
         {
            _loc11_ = Central.main.WEAPON_DATA.find(this.defender.getWeapon());
            _loc7_ = 0;
            while(_loc7_ < _loc11_.effect.length)
            {
               _loc6_ = _loc11_.effect[_loc7_];
               if(_loc6_.type == BattleData.EFFECT_DODGE_SUCCESS_DAMAGE_BONUS)
               {
                  if(_loc12_.dodge == true)
                  {
                     _loc3_ = {};
                     _loc3_.type = BattleData.EFFECT_DAMAGE_BONUS;
                     _loc3_.duration = _loc6_.duration;
                     _loc3_.amount = _loc6_.amount;
                     _loc12_.defenderBuff.push(_loc3_);
                  }
               }
               _loc7_++;
            }
         }
         if(Central.mission.curMissionID == "msn0")
         {
            _loc12_.dodge = false;
         }
         this.attacker.setBattleAction(_loc12_);
      }
      
      public function checkCritical() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:Number = NumberUtil.getRandom();
         var _loc8_:Number = Formula.calcCritical(this.attacker,Central.main.BLOODLINE_SKILL_DATA_ARR,Central.main.SENJUTSU_SKILL_DATA_ARR);
         var _loc9_:Object = this.attacker.getBattleDebuff();
         var _loc10_:Object = this.attacker.getBattleBuff();
         var _loc11_:Object = this.defender.getBattleDebuff();
         var _loc12_:Object = this.attacker.getBattleAction();
         _loc12_.critical = false;
         if(_loc12_.dodge == true || _loc12_.dmg == null)
         {
            _loc12_.critical = false;
            this.attacker.setBattleAction(_loc12_);
            return;
         }
         for(_loc1_ in _loc9_)
         {
            if(!_loc9_[_loc1_])
            {
               continue;
            }
            if(_loc9_[_loc1_].duration <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.EFFECT_DISTRACT:
                  _loc7_ += _loc9_[_loc1_].amount;
            }
         }
         for(_loc1_ in _loc10_)
         {
            if(!_loc10_[_loc1_])
            {
               continue;
            }
            if(_loc10_[_loc1_].duration <= 0)
            {
               continue;
            }
            switch(_loc1_)
            {
               case BattleData.EFFECT_CRIT_CHANCE_DMG:
                  _loc7_ -= 0.15;
                  break;
               case BattleData.EFFECT_ADD_CRITICAL_CHANCE:
                  _loc7_ -= _loc10_[_loc1_].amount / 100;
            }
         }
         _loc2_ = ["wpn143","wpn137","wpn194","wpn288","wpn186","wpn195","wpn193","wpn827","wpn828","wpn829","wpn830","wpn899","wpn900","wpn901","wpn902","wpn942","wpn950","wpn951","wpn952","wpn970","wpn974"];
         if(_loc2_.indexOf(this.attacker.getWeapon()) >= 0)
         {
            _loc3_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            _loc5_ = 0;
            while(_loc5_ < _loc3_.effect.length)
            {
               _loc4_ = _loc3_.effect[_loc5_];
               if(_loc4_.type == BattleData.EFFECT_ADD_CRITICAL_CHANCE)
               {
                  _loc7_ -= _loc4_.amount / 100;
               }
               _loc5_++;
            }
         }
         var _loc13_:Array = ["back5","back291","back20","back282","back14","back245","back272","back244","back288","back301","back323","back324","back365","back391","back398","back410","back423","back429","back434","back436","back438","back439","back441"];
         if(_loc13_.indexOf(this.attacker.getBackItem()) >= 0)
         {
            _loc6_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
            _loc5_ = 0;
            while(_loc5_ < _loc6_.effect.length)
            {
               _loc4_ = _loc6_.effect[_loc5_];
               if(_loc4_.type == BattleData.EFFECT_ADD_CRITICAL_CHANCE)
               {
                  _loc7_ -= _loc4_.amount / 100;
               }
               _loc5_++;
            }
         }
         if(_loc12_.effect)
         {
            if(_loc12_.effect.type == BattleData.SKILL_304)
            {
               if(this.attacker.isBattleBuffActive(BattleData.SKILL_302))
               {
                  _loc7_ = 0;
               }
            }
         }
         if(_loc7_ <= _loc8_)
         {
            _loc12_.critical = true;
         }
         if(Central.mission.curMissionID == "msn0")
         {
            _loc12_.critical = false;
         }
         this.attacker.setBattleAction(_loc12_);
      }
      
      public function checkStun() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:Number = NaN;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Boolean = false;
         var _loc6_:Object = this.attacker.getBattleAction();
         if(_loc6_.dodge == true)
         {
            _loc6_.stun = false;
            this.attacker.setBattleAction(_loc6_);
            return;
         }
         var _loc7_:Number = NumberUtil.getRandom();
         var _loc8_:int = 0;
         this.defender.reseteffectResistance();
         this.attacker.reseteffectResistance();
         this.defender.initResistance();
         this.attacker.initResistance();
         if(_loc6_.effect)
         {
            if(this.defender.effectResistance)
            {
               _loc3_ = this.defender.effectResistance;
               _loc1_ = 0;
               while(_loc1_ < _loc3_.length)
               {
                  _loc5_ = false;
                  _loc2_ = NumberUtil.getRandom();
                  if(_loc6_.action == "skill")
                  {
                     if(_loc3_[_loc1_].type == _loc6_.effect.type && _loc2_ <= _loc3_[_loc1_].change / 100)
                     {
                        _loc8_ = 1;
                     }
                  }
                  if(_loc6_.action == "bloodline")
                  {
                     if(Boolean(_loc6_.effect.effect_type_1) && _loc6_.effect.effect_type_1 != "")
                     {
                        if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_1 && _loc2_ <= _loc3_[_loc1_].change / 100)
                        {
                           _loc6_.effect["effect_resisted_1"] = true;
                           _loc8_ = 1;
                        }
                        else if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_1)
                        {
                           _loc6_.effect["effect_resisted_1"] = false;
                        }
                     }
                     if(Boolean(_loc6_.effect.effect_type_2) && _loc6_.effect.effect_type_2 != "")
                     {
                        if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_2 && _loc2_ <= _loc3_[_loc1_].change / 100)
                        {
                           _loc6_.effect["effect_resisted_2"] = true;
                           _loc8_ = 1;
                        }
                        else if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_2)
                        {
                           _loc6_.effect["effect_resisted_2"] = false;
                        }
                     }
                     if(Boolean(_loc6_.effect.effect_type_3) && _loc6_.effect.effect_type_3 != "")
                     {
                        if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_3 && _loc2_ <= _loc3_[_loc1_].change / 100)
                        {
                           _loc6_.effect["effect_resisted_3"] = true;
                           _loc8_ = 1;
                        }
                        else if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_3)
                        {
                           _loc6_.effect["effect_resisted_3"] = false;
                        }
                     }
                  }
                  if(_loc6_.action == "senjutsu")
                  {
                     if(Boolean(_loc6_.effect.effect_type_1) && _loc6_.effect.effect_type_1 != "")
                     {
                        if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_1 && _loc2_ <= _loc3_[_loc1_].change / 100)
                        {
                           _loc6_.effect["effect_resisted_1"] = true;
                           _loc8_ = 1;
                        }
                        else if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_1)
                        {
                           _loc6_.effect["effect_resisted_1"] = false;
                        }
                     }
                     if(Boolean(_loc6_.effect.effect_type_2) && _loc6_.effect.effect_type_2 != "")
                     {
                        if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_2 && _loc2_ <= _loc3_[_loc1_].change / 100)
                        {
                           _loc6_.effect["effect_resisted_2"] = true;
                           _loc8_ = 1;
                        }
                        else if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_2)
                        {
                           _loc6_.effect["effect_resisted_2"] = false;
                        }
                     }
                     if(Boolean(_loc6_.effect.effect_type_3) && _loc6_.effect.effect_type_3 != "")
                     {
                        if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_3 && _loc2_ <= _loc3_[_loc1_].change / 100)
                        {
                           _loc6_.effect["effect_resisted_3"] = true;
                           _loc8_ = 1;
                        }
                        else if(_loc3_[_loc1_].type == _loc6_.effect.effect_type_3)
                        {
                           _loc6_.effect["effect_resisted_3"] = false;
                        }
                     }
                  }
                  _loc1_++;
               }
            }
         }
         _loc6_.stun = true;
         this.attacker.setBattleAction(_loc6_);
      }
      
      public function checkDamageModifier() : void
      {
         var _loc1_:Object = this.attacker.getBattleAction();
         if(_loc1_.dodge == true || _loc1_.dmg == null)
         {
            return;
         }
         this.attacker.setBattleAction(_loc1_);
      }
      
      public function checkFeedback() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Object = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Number = NaN;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:Object = null;
         var _loc13_:Object = null;
         var _loc14_:* = undefined;
         var _loc15_:int = 0;
         var _loc16_:Object = null;
         var _loc17_:Object = null;
         var _loc18_:Object = null;
         var _loc19_:Object = null;
         var _loc20_:Object = this.attacker.getBattleAction();
         if(_loc20_.dodge == true)
         {
            _loc20_.feedback = null;
            _loc20_.AttackerRandomSkillSlot = 999;
            _loc20_.DefenderRandomSkillSlot = 999;
            this.attacker.setBattleAction(_loc20_);
            return;
         }
         if(this.attacker != this.defender)
         {
            _loc2_ = this.defender.getBattleBuff();
            if(Boolean(this.defender.isBattleBuffActive(BattleData.EFFECT_REACTIVE_DEBUFF)) && this.attacker.type != this.attacker.TYPE_PET)
            {
               _loc6_ = NumberUtil.randomInt(1,4);
               _loc7_ = {};
               switch(_loc6_)
               {
                  case 1:
                     _loc7_.type = BattleData.EFFECT_STUN;
                     break;
                  case 2:
                     _loc7_.type = BattleData.EFFECT_SLEEP;
                     break;
                  case 3:
                     _loc7_.type = BattleData.EFFECT_BUNDLE;
                     break;
                  default:
                     _loc7_.type = BattleData.EFFECT_MERIDIANS_SEAL;
               }
               _loc7_.duration = _loc2_[BattleData.EFFECT_REACTIVE_DEBUFF].amount;
               _loc7_.amount = 0;
               _loc20_.reactiveEffect = this.setDebuff(this.attacker,_loc7_);
               this.defender.removeBuff(BattleData.EFFECT_REACTIVE_DEBUFF);
            }
            _loc3_ = 0;
            _loc4_ = 0;
            if(int(this.defender.getData(DBCharacterData.EARTH)) >= 0)
            {
               _loc3_ += int(this.defender.getData(DBCharacterData.EARTH)) * (4 / 1000);
            }
            _loc5_ = ["wpn150","wpn836","wpn837","wpn838","wpn930"];
            if(_loc5_.indexOf(this.defender.getWeapon()) >= 0)
            {
               _loc8_ = Central.main.WEAPON_DATA.find(this.defender.getWeapon());
               _loc11_ = 0;
               while(_loc11_ < _loc8_.effect.length)
               {
                  _loc10_ = _loc8_.effect[_loc11_];
                  if(_loc10_.type == BattleData.EFFECT_ADD_FEEDBACK_CHANCE)
                  {
                     _loc3_ += _loc10_.amount / 100;
                  }
                  _loc11_++;
               }
            }
            if(this.defender.isBattleBuffActive(BattleData.EFFECT_REACTIVE_FORCE))
            {
               _loc3_ += int(_loc2_[BattleData.EFFECT_REACTIVE_FORCE].chance) / 100;
            }
            if(this.defender.isBattleBuffActive(BattleData.EFFECT_PET_ENERGIZE))
            {
               _loc3_ += int(this.defender.getBattleBuff()[BattleData.EFFECT_PET_ENERGIZE].amount) / 100;
            }
            if(this.defender.isBattleDebuffActive(BattleData.EFFECT_PET_DISORIENTED))
            {
               _loc3_ -= int(this.defender.getBattleDebuff()[BattleData.EFFECT_PET_DISORIENTED].amount) / 100;
            }
            if(this.defender.isBattleDebuffActive(BattleData.SKILL_304))
            {
               _loc3_ -= int(this.defender.getBattleDebuff()[BattleData.SKILL_304].amount) / 100;
            }
            _loc1_ = NumberUtil.getRandom();
            if(_loc3_ >= _loc1_)
            {
               _loc12_ = {};
               _loc12_.damage = Math.round(Math.abs(_loc20_.dmg) * (0.3 + _loc4_));
               _loc12_.type = BattleData.EFFECT_REACTIVE_FORCE;
               this.setBattleActionFeedback(_loc20_,_loc12_);
            }
            if(this.defender.isBattleBuffActive(BattleData.EFFECT_BERSERKER_MODE))
            {
               if(_loc20_.action != "class_skill" || _loc20_.action == "class_skill" && _loc20_.effect.type != BattleData.SKILL_2004)
               {
                  _loc13_ = {};
                  _loc13_.damage = Math.round(Math.abs(_loc20_.dmg));
                  _loc13_.type = BattleData.EFFECT_BERSERKER_MODE;
                  this.setBattleActionFeedback(_loc20_,_loc13_);
               }
            }
            if(this.defender.isBattleBuffActive(BloodlineData.EFFECT_PASSIVE_STUN + ".skill1039"))
            {
               _loc14_ = int(_loc2_[BloodlineData.EFFECT_PASSIVE_STUN + ".skill1039"].chancetohit);
               _loc15_ = Math.random() * 100;
               if(_loc15_ < _loc14_)
               {
                  _loc16_ = {};
                  _loc16_.type = BattleData.EFFECT_STUN;
                  _loc16_.duration = 2;
                  this.setDebuff(this.attacker,_loc16_);
                  _loc17_ = {};
                  _loc17_.type = BloodlineData.EFFECT_PASSIVE_STUN;
                  this.setBattleActionFeedback(_loc20_,_loc17_);
               }
            }
            if(_loc20_.feedback_skipcheck)
            {
               for each(_loc18_ in _loc20_.feedback_skipcheck)
               {
                  if(!_loc20_.feedback)
                  {
                     _loc20_.feedback = new Array();
                  }
                  _loc20_.feedback.push(_loc18_);
               }
               delete _loc20_.feedback_skipcheck;
            }
            if(_loc20_.feedback != null)
            {
               for each(_loc19_ in _loc20_.feedback)
               {
                  if(this.defender.hp > 0)
                  {
                     if(_loc19_.damage)
                     {
                        this.attacker.updateHP(0 - _loc19_.damage);
                     }
                  }
               }
            }
         }
         this.attacker.setBattleAction(_loc20_);
      }
      
      private function checkFeedbackEffectBefore() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Boolean = false;
         var _loc8_:Object = this.attacker.getBattleAction();
         var _loc9_:Object = this.defender.getBattleBuff();
         for(_loc2_ in _loc9_)
         {
            _loc4_ = [];
            if(!_loc9_[_loc2_])
            {
               continue;
            }
            if(int(_loc9_[_loc2_].duration) <= 0)
            {
               continue;
            }
            _loc4_ = _loc2_.split(".");
            if(_loc4_)
            {
               _loc5_ = _loc4_[0];
               _loc6_ = _loc4_[1];
            }
            if(_loc9_[_loc2_].chancetoeffect == null)
            {
               if(int(_loc9_[_loc2_].chancetoeffect) <= 0)
               {
                  _loc5_ = null;
               }
            }
            if(_loc5_ == null)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BloodlineData.EFFECT_REFLECT_DAMAGE:
                  _loc1_ = NumberUtil.getRandom();
                  if(_loc1_ <= int(_loc9_[_loc2_].chancetoeffect) / 100)
                  {
                     _loc8_.rebound = true;
                     _loc8_.reboundDamage = int(_loc9_[_loc2_].amount);
                  }
                  break;
               case BloodlineData.EFFECT_REFLECT_GENJUTSU:
                  _loc1_ = NumberUtil.getRandom();
                  if(_loc1_ <= int(_loc9_[_loc2_].chancetoeffect) / 100)
                  {
                     if(_loc8_.action == BattleData.ACTION_SKILL && this.attacker.getCharacterId() != this.defender.getCharacterId())
                     {
                        _loc3_ = Central.main.SKILL_DATA[_loc8_.skillId];
                        if(_loc3_)
                        {
                           if(_loc3_.type == SkillData.TYPE_GENJUTSU)
                           {
                              _loc7_ = true;
                              if(Boolean(this.defender.isBattleDebuffActive(BattleData.EFFECT_BUNDLE)) || Boolean(this.defender.isBattleDebuffActive(BattleData.EFFECT_MERIDIANS_SEAL)) || Boolean(this.defender.isBattleDebuffActive(BattleData.EFFECT_ECSTATIC_SOUND)) || Boolean(this.defender.isBattleDebuffActive(BattleData.EFFECT_STUN)) || Boolean(this.defender.isBattleDebuffActive(BattleData.EFFECT_SLEEP)) || Boolean(this.defender.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK)) || Boolean(this.defender.isBattleDebuffActive(BattleData.SKILL_377)))
                              {
                                 _loc7_ = false;
                              }
                              if(_loc3_.target == SkillData.TARGET_SINGLE_FRIENDLY)
                              {
                                 _loc7_ = false;
                              }
                              if(_loc7_)
                              {
                                 _loc8_.reflectEffect = _loc8_.effect;
                                 _loc8_.reflectEffect.resisted = false;
                                 _loc8_.effect = null;
                              }
                           }
                        }
                     }
                  }
            }
         }
         this.attacker.setBattleAction(_loc8_);
      }
      
      public function checkFeedbackEffectAfter() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Array = null;
         var _loc8_:Object = this.attacker.getBattleAction();
         var _loc9_:Object = this.defender.getBattleBuff();
         _loc8_ = this.reactiveBufforDebuffTarget(_loc8_);
         for(_loc2_ in _loc9_)
         {
            _loc4_ = [];
            if(!_loc9_[_loc2_])
            {
               continue;
            }
            if(int(_loc9_[_loc2_].duration) <= 0)
            {
               continue;
            }
            _loc4_ = _loc2_.split(".");
            if(_loc4_)
            {
               _loc5_ = _loc4_[0];
               _loc6_ = _loc4_[1];
            }
            if(_loc9_[_loc2_].chancetoeffect == null)
            {
               if(int(_loc9_[_loc2_].chancetoeffect) <= 0)
               {
                  _loc5_ = null;
               }
            }
            if(_loc5_ == null)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BloodlineData.EFFECT_COPY_JUTSU:
                  _loc1_ = NumberUtil.getRandom();
                  if(_loc1_ <= int(_loc9_[_loc2_].chancetoeffect) / 100)
                  {
                     if(_loc8_.action == BattleData.ACTION_SKILL && this.attacker.getCharacterId() != this.defender.getCharacterId())
                     {
                        _loc7_ = [];
                        _loc7_.push(SkillData.TYPE_GENJUTSU);
                        _loc7_.push(SkillData.TYPE_TAIJUTSU);
                        _loc7_.push(SkillData.TYPE_EARTH);
                        _loc7_.push(SkillData.TYPE_FIRE);
                        _loc7_.push(SkillData.TYPE_LIGHTNING);
                        _loc7_.push(SkillData.TYPE_WATER);
                        _loc7_.push(SkillData.TYPE_WIND);
                        _loc3_ = Central.main.SKILL_DATA[_loc8_.skillId];
                        if(_loc3_)
                        {
                           if(_loc7_.indexOf(_loc3_.type) >= 0 && this.defender.cp >= _loc8_.cp && !this.defender.isBattleDebuffActive(BattleData.EFFECT_BUNDLE) && !this.defender.isBattleDebuffActive(BattleData.EFFECT_MERIDIANS_SEAL) && !this.defender.isBattleDebuffActive(BattleData.EFFECT_ECSTATIC_SOUND) && !this.defender.isBattleDebuffActive(BattleData.EFFECT_STUN) && !this.defender.isBattleDebuffActive(BattleData.EFFECT_SLEEP) && !this.defender.isBattleDebuffActive(BloodlineData.EFFECT_MERIDIAN_BLOCK) && !this.defender.isBattleDebuffActive(BattleData.SKILL_377))
                           {
                              _loc8_.copyJutsu = true;
                           }
                           if(_loc8_.effect)
                           {
                              if(_loc8_.effect.type == BattleData.EFFECT_STUN && _loc8_.stun == true)
                              {
                                 _loc8_.copyJutsu = false;
                              }
                              if(_loc8_.effect.target == SkillData.TARGET_SINGLE_FRIENDLY)
                              {
                                 _loc8_.copyJutsu = false;
                              }
                           }
                        }
                     }
                  }
            }
         }
         this.attacker.setBattleAction(_loc8_);
      }
      
      private function checkExtraAttack() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Number = NaN;
         var _loc11_:Array = null;
         var _loc12_:String = null;
         var _loc13_:Object = this.attacker.getBattleAction();
         var _loc14_:Boolean = false;
         var _loc15_:Boolean = false;
         _loc13_.titan = false;
         if(_loc13_.action == "bloodline")
         {
            if(_loc13_.effect.effect_type_1 == BloodlineData.EFFECT_TITAN || _loc13_.effect.effect_type_2 == BloodlineData.EFFECT_TITAN || _loc13_.effect.effect_type_3 == BloodlineData.EFFECT_TITAN)
            {
               _loc14_ = true;
            }
         }
         var _loc16_:Array = _loc13_.dmgArr;
         if(_loc16_)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc16_.length)
            {
               if(_loc16_[_loc2_].dmg != 0)
               {
                  _loc15_ = true;
               }
               _loc2_++;
            }
         }
         if(Boolean(this.attacker.isBattleBuffActive(BloodlineData.EFFECT_TITAN)) && _loc14_ == false)
         {
            if(this.attacker.hp > 0 && this.defender.hp > 0 && this.attacker.getCharacterId() != this.defender.getCharacterId() && this.attacker.side != this.defender.side && _loc13_.dmg != null && _loc15_ == true)
            {
               _loc2_ = 0;
               _loc3_ = 0;
               _loc4_ = this.attacker.getBloodlineListArr();
               _loc5_ = 0;
               _loc6_ = 0;
               while(_loc6_ < _loc4_.length)
               {
                  if(_loc4_[_loc6_].skill_id == "1021")
                  {
                     _loc5_ = int(_loc4_[_loc6_].level);
                  }
                  _loc6_++;
               }
               _loc1_ = NumberUtil.getRandom();
               if(_loc1_ <= _loc5_ / 100)
               {
                  _loc13_.titanstun = true;
               }
               else
               {
                  _loc13_.titanstun = false;
               }
               _loc7_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1021"];
               _loc8_ = {};
               _loc2_ = 0;
               while(_loc2_ < 10)
               {
                  if(_loc7_.effect[_loc2_].skill_level == _loc5_)
                  {
                     _loc8_ = _loc7_.effect[_loc2_];
                  }
                  _loc2_++;
               }
               _loc3_ = Math.round(_loc8_.skill_damage / 100 * this.attacker.getLevel());
               if(_loc13_.critical)
               {
                  _loc3_ *= this.attacker.criticalBonus;
               }
               _loc3_ = 0 - this.updateHP(this.defender,0 - _loc3_);
               _loc13_.titan = true;
               _loc13_.titanDamage = _loc3_;
               if(_loc13_.titanstun == true)
               {
                  _loc9_ = {
                     "type":BloodlineData.EFFECT_STUN,
                     "duration":2,
                     "amount":0
                  };
                  this.defender.initResistance();
                  if(this.defender.effectResistance)
                  {
                     _loc11_ = this.defender.effectResistance;
                     _loc2_ = 0;
                     while(_loc2_ < _loc11_.length)
                     {
                        _loc10_ = NumberUtil.getRandom();
                        if(_loc11_[_loc2_].type == _loc9_.type && _loc10_ <= _loc11_[_loc2_].change / 100)
                        {
                           _loc9_["resisted"] = true;
                        }
                        _loc2_++;
                     }
                  }
                  _loc13_.titanEffect = this.setDebuff(this.defender,_loc9_);
               }
            }
         }
         this.attacker.setBattleAction(_loc13_);
      }
      
      public function checkExtraTurn() : Boolean
      {
         var _loc1_:Object = this.attacker.getBattleAction();
         var _loc2_:* = this.attacker;
         var _loc3_:* = this.defender;
         if(_loc1_)
         {
            if(_loc1_.copyJutsu == true)
            {
               this.attacker = _loc3_;
               this.defender = _loc2_;
               this.setCharacterCommand({
                  "action":"skill",
                  "skillId":_loc1_.skillId,
                  "noCooldown":true
               });
               this.finalizeBattleAction();
               return true;
            }
         }
         return false;
      }
      
      private function processBattleAction() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:Array = null;
         var _loc12_:Object = null;
         var _loc13_:int = 0;
         var _loc14_:Object = null;
         var _loc15_:int = 0;
         var _loc16_:int = 0;
         var _loc17_:Array = null;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         var _loc20_:Object = null;
         var _loc21_:Object = null;
         var _loc22_:Object = null;
         var _loc23_:int = 0;
         var _loc24_:int = 0;
         var _loc25_:Object = null;
         var _loc26_:Array = null;
         _loc1_ = this.attacker.getBattleAction();
         var _loc27_:Object = this.attacker.getBattleBuff();
         var _loc28_:Object = this.attacker.getBattleDebuff();
         var _loc29_:Object = this.defender.getBattleBuff();
         var _loc30_:Object = this.defender.getBattleDebuff();
         this.HpCondition = true;
         this.CpCondition = true;
         _loc4_ = 0;
         while(_loc4_ < Central.main.battleRuleArr.length)
         {
            switch(Central.main.battleRuleArr[_loc4_].attribute)
            {
               case EnemyAttributeData.HP:
                  if(Central.main.battleRuleArr[_loc4_].type == EnemyAttributeData.OVER)
                  {
                     this.HpCondition = this.attacker.hp / this.attacker.maxHP * 100 >= Central.main.battleRuleArr[_loc4_].amount ? true : false;
                  }
                  else
                  {
                     this.HpCondition = this.attacker.hp / this.attacker.maxHP * 100 <= Central.main.battleRuleArr[_loc4_].amount ? true : false;
                  }
                  break;
               case EnemyAttributeData.CP:
                  if(Central.main.battleRuleArr[_loc4_].type == EnemyAttributeData.OVER)
                  {
                     this.CpCondition = this.attacker.cp / this.attacker.maxCP * 100 >= Central.main.battleRuleArr[_loc4_].amount ? true : false;
                  }
                  else
                  {
                     this.CpCondition = this.attacker.cp / this.attacker.maxCP * 100 <= Central.main.battleRuleArr[_loc4_].amount ? true : false;
                  }
            }
            _loc4_++;
         }
         switch(_loc1_.action)
         {
            case "attack":
               this.hitTarget();
               break;
            case "weapon_attack":
               this.hitTarget();
               break;
            case "charge":
               _loc6_ = 0;
               _loc7_ = 0;
               _loc8_ = 0;
               if(this.attacker.isBattleBuffActive(BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER))
               {
                  _loc6_ = Number(this.attacker.getBattleBuff()[BloodlineData.EFFECT_EXTRA_CHARGE_RECOVER].amount);
                  _loc7_ += Math.round(this.attacker.maxCP * (_loc6_ / 100));
               }
               if(this.attacker.isBattleBuffActive(BattleData.EFFECT_EXTRA_CP_RECOVER))
               {
                  _loc6_ = Number(this.attacker.getBattleBuff()[BattleData.EFFECT_EXTRA_CP_RECOVER].amount);
                  _loc7_ += Math.round(this.attacker.maxCP * (_loc6_ / 100));
               }
               if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_PET_REDUCE_CHARGE))
               {
                  _loc6_ = Number(this.attacker.getBattleBuff()[BattleData.EFFECT_PET_REDUCE_CHARGE].amount);
                  _loc7_ -= Math.round(this.attacker.maxCP * BattleData.CHAKRA_RECOVER_CHARGE * _loc6_ / 100);
               }
               _loc9_ = ["back15","back334","back371","back381","back385","back390","back402","back414","back434"];
               if(_loc9_.indexOf(this.attacker.getBackItem()) >= 0)
               {
                  trace("chargeCpBackItemChanged :: this.attacker.getBackItem() >> " + this.attacker.getBackItem());
                  _loc20_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
                  _loc3_ = 0;
                  while(_loc3_ < _loc20_.effect.length)
                  {
                     _loc21_ = _loc20_.effect[_loc3_];
                     trace("tmpeffect >> " + _loc21_);
                     switch(_loc21_.type)
                     {
                        case BattleData.EFFECT_CHARGE_CP_BONUS:
                           _loc7_ += Math.round(this.attacker.maxCP * (_loc21_.amount / 100));
                           break;
                        case BattleData.EFFECT_CHARGE_RECOVER_HP:
                           _loc8_ += Math.round(this.attacker.maxHP * (_loc21_.amount / 100));
                     }
                     _loc3_++;
                  }
               }
               if(_loc8_ > 0)
               {
                  this.attacker.updateHP(_loc8_);
                  _loc1_.restoreHp = _loc8_;
               }
               _loc10_ = Math.round(this.attacker.maxCP * BattleData.CHAKRA_RECOVER_CHARGE + _loc7_);
               this.attacker.updateCP(_loc10_);
               _loc1_.cpRestore = _loc10_;
               break;
            case "skill":
               if(Central.mission.curMissionID == "msn0")
               {
                  ++Central.main.tutorialMsnStep;
               }
               _loc11_ = ["wpn151"];
               if(_loc11_.indexOf(this.attacker.getWeapon()) >= 0)
               {
                  _loc22_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
                  _loc3_ = 0;
                  while(_loc3_ < _loc22_.effect.length)
                  {
                     _loc21_ = _loc22_.effect[_loc3_];
                     if(_loc21_.type == BattleData.EFFECT_CP_CONSUME_TO_HP)
                     {
                        _loc1_.attackerRestoreHp += Math.round(_loc1_.cp * (_loc21_.amount / 100));
                     }
                     _loc3_++;
                  }
               }
               _loc12_ = Central.main.SKILL_DATA[_loc1_.skillId];
               if(this.attacker.isBattleBuffActive(BattleData.SKILL_251))
               {
                  if(_loc12_.type == SkillData.TYPE_EARTH && _loc12_.id != "skill251")
                  {
                     _loc1_.attackerBuff.push({
                        "type":BattleData.EFFECT_COMPLETE_GUARD,
                        "duration":2,
                        "amount":0
                     });
                  }
               }
               if(this.attacker.isBattleBuffActive(BattleData.SKILL_302))
               {
                  if(_loc12_.type == SkillData.TYPE_LIGHTNING)
                  {
                     if(this.attacker != this.defender)
                     {
                        this.defender.setBattleDebuff({
                           "type":BattleData.EFFECT_STUN,
                           "duration":2,
                           "amount":0
                        });
                     }
                  }
               }
               switch(String(_loc12_.effect.type))
               {
                  case BattleData.EFFECT_ALL_CP_DODGE_BONUS:
                  case BattleData.EFFECT_ALL_CP_DRAIN_HP:
                  case BattleData.EFFECT_ALL_CP_BLIND:
                  case BattleData.EFFECT_ALL_CP_GUARD_RESIST:
                  case BattleData.EFFECT_ALL_CP_HEAL:
                     _loc1_.cp = this.attacker.cp;
               }
               this.attacker.updateCP(0 - _loc1_.cp);
               this.hitTarget();
               break;
            case "class_skill":
               switch(_loc1_.effect.type)
               {
                  case BattleData.SKILL_2001:
                     _loc2_ = _loc1_.effect;
                     this.attacker.clearAllDebuff();
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.SKILL_2003:
                     _loc2_ = _loc1_.effect;
                     _loc1_.attackerBuff.push(_loc2_);
               }
               break;
            case "item":
               _loc14_ = Central.main.ITEM_DATA.find(_loc1_.item);
               _loc15_ = 0;
               _loc16_ = 0;
               switch(_loc14_.effect)
               {
                  case BattleData.ITEM_RESTORE_HP:
                     _loc15_ = _loc14_.amount + 0;
                     break;
                  case BattleData.ITEM_RESTORE_CP:
                     _loc16_ = _loc14_.amount + 0;
                     break;
                  case BattleData.ITEM_SPECIAL_RUNE_SCROLL:
                     _loc15_ = 800;
                     _loc16_ = 800;
                     break;
                  case BattleData.ITEM_PERCENT_HP:
                     _loc15_ = Math.round(this.attacker.maxHP * ((_loc14_.amount + 0) / 100));
                     break;
                  case BattleData.ITEM_PERCENT_CP:
                     _loc16_ = Math.round(this.attacker.maxCP * ((_loc14_.amount + 0) / 100));
                     break;
                  case BattleData.ITEM_PERCENT_HPCP:
                     _loc15_ = Math.round(this.attacker.maxHP * ((_loc14_.amount + 0) / 100));
                     _loc16_ = Math.round(this.attacker.maxCP * ((_loc14_.amount + 0) / 100));
                     break;
                  case BattleData.EFFECT_DODGE_BONUS:
                     _loc2_ = {
                        "type":_loc14_.effect,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.EFFECT_DAMAGE_BONUS:
                  case BattleData.EFFECT_DAMAGE_REDUCTION:
                  case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                     _loc2_ = {
                        "type":_loc14_.effect,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_DAMAGE_BONUS_N_REDUCTION:
                     _loc2_ = {
                        "type":BattleData.EFFECT_DAMAGE_BONUS,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_DAMAGE_REDUCTION,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_DODGE_BONUS_N_CRITICAL_CHANCE:
                     _loc2_ = {
                        "type":BattleData.EFFECT_DODGE_BONUS,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_ADD_CRITICAL_CHANCE,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_DODGE_BONUS_N_PURIFY_CHANCE:
                     _loc2_ = {
                        "type":BattleData.EFFECT_DODGE_BONUS,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_ADD_PURIFY_CHANCE,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_CRITICAL_CHANCE_N_PURIFY_CHANCE:
                     _loc2_ = {
                        "type":BattleData.EFFECT_ADD_CRITICAL_CHANCE,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_ADD_PURIFY_CHANCE,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_DAMAGE_BONUS_N_ACCURATE:
                     _loc2_ = {
                        "type":BattleData.EFFECT_DAMAGE_BONUS,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_ACCURATE,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.EFFECT_REGENERATE_HP:
                  case BattleData.EFFECT_ADD_PURIFY_CHANCE:
                  case BattleData.EFFECT_ACCURATE:
                     _loc2_ = {
                        "type":_loc14_.effect,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_CLEARDEBUFF_RESIST:
                     _loc2_ = {
                        "type":BattleData.EFFECT_PET_DEBUFF_RESIST,
                        "duration":_loc14_.duration,
                        "amount":100
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     this.attacker.clearAllDebuff();
                     break;
                  case BattleData.ITEM_STRENGTHEN_N_BLEEDING:
                     _loc2_ = {
                        "type":BattleData.EFFECT_DAMAGE_BONUS,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_BLEEDING,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerDebuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_BOTH_DAMAGE_REDUCTION:
                     _loc2_ = {
                        "type":BattleData.EFFECT_DAMAGE_REDUCTION,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerBuff.push(_loc2_);
                     _loc2_ = {
                        "type":BattleData.EFFECT_PET_WEAKEN,
                        "duration":_loc14_.duration,
                        "amount":_loc14_.amount
                     };
                     _loc1_.attackerDebuff.push(_loc2_);
                     break;
                  case BattleData.ITEM_EFFECT_SEAL_GAN:
                     _loc4_ = 0;
                     while(_loc4_ < Central.main.battleRuleArr.length)
                     {
                        switch(Central.main.battleRuleArr[_loc4_].attribute)
                        {
                           case EnemyAttributeData.SEAL_GAN:
                              Central.battle.use_seal_enemy = true;
                              _loc23_ = Math.ceil(this.defender.hp / this.defender.maxHP * 100);
                              _loc24_ = Math.floor(this.defender.hp / this.defender.maxHP * 100);
                              Central.battle.seal_enemy = _loc23_ >= Central.main.battleRuleArr[_loc4_].amount_over && _loc24_ <= Central.main.battleRuleArr[_loc4_].amount_less ? true : false;
                              Out.debug(this,"processbattleaction :: defender >> " + Central.battle.seal_enemy);
                              if(Central.battle.seal_enemy)
                              {
                                 _loc1_.dmg = this.defender.maxHP;
                                 if(Boolean(Central.main.battleModeSpecial) && Central.main.battleModeSpecial == true)
                                 {
                                    Central.battle.specialHpData.finalHP = this.defender.hp;
                                 }
                              }
                        }
                        _loc4_++;
                     }
                     break;
                  case BattleData.ITEM_EFFECT_SPY_CP:
                     _loc16_ = Math.round(this.attacker.maxCP * ((_loc14_.amount + 0) / 100));
                     Central.battle.spy_enemy = true;
               }
               _loc17_ = ["back3","back262","back271","back304","back305","back306","back400","back406"];
               if(_loc17_.indexOf(this.attacker.getBackItem()) >= 0)
               {
                  _loc25_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
                  _loc3_ = 0;
                  while(_loc3_ < _loc25_.effect.length)
                  {
                     _loc21_ = _loc25_.effect[_loc3_];
                     switch(_loc21_.type)
                     {
                        case BattleData.EFFECT_ITEM_RESTORE_BONUS_PRESENT:
                           if(_loc15_ > 0)
                           {
                              _loc15_ = Math.round(_loc15_ * (1 + _loc21_.amount / 100));
                           }
                           break;
                        case BattleData.EFFECT_ITEM_RESTORE_BONUS:
                           if(_loc15_ > 0)
                           {
                              _loc15_ += _loc21_.amount;
                           }
                           break;
                        case BattleData.EFFECT_ITEM_RESTORE_CP_BONUS_PRESENT:
                           _loc16_ = Math.round(_loc16_ * (1 + _loc21_.amount / 100));
                     }
                     _loc3_++;
                  }
               }
               if(_loc15_ > 0)
               {
                  _loc15_ = this.updateHP(this.attacker,_loc15_);
                  _loc1_.restoreHp = _loc15_;
               }
               if(_loc16_ > 0)
               {
                  this.attacker.updateCP(_loc16_);
                  _loc1_.restoreCp = _loc16_;
               }
               break;
            case "special":
               this.hitTarget();
               break;
            case "bloodline":
               _loc18_ = int(_loc1_.cp);
               if(this.attacker.isBattleBuffActive(BattleData.EFFECT_EXCITATION_CP))
               {
                  _loc18_ = 0;
               }
               this.attacker.updateCP(0 - _loc18_);
               this.hitTarget();
               break;
            case "senjutsu":
               _loc19_ = int(_loc1_.sp);
               this.attacker.updateSP(0 - _loc19_);
               this.hitTarget();
         }
         this.healTarget();
         this.damageTarget();
         if(_loc1_.action != "dodge" && _loc1_.action != "pass" && _loc1_.action != "charge")
         {
            if(this.attacker.isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
            {
               _loc1_.attackerDamageHp += Math.round(this.attacker.maxHP * 0.03);
               _loc1_.attackerDamageCp += Math.round(this.attacker.maxCP * 0.03);
            }
         }
         if(_loc1_.action == "attack" || _loc1_.action == "weapon_attack")
         {
            _loc26_ = [this.attacker.TYPE_CHARACTER,this.attacker.TYPE_AICHARACTER,this.attacker.TYPE_PVPCHARACTER];
            if(_loc26_.indexOf(this.attacker.type) >= 0)
            {
               _loc1_.attackerRestoreCp += Math.round(this.attacker.maxCP * BattleData.CHAKRA_NATURAL_REGENERATION);
            }
         }
         _loc3_ = 0;
         while(_loc3_ < _loc1_.attackerBuff.length)
         {
            _loc2_ = _loc1_.attackerBuff[_loc3_];
            this.attacker.setBattleBuff(_loc2_);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc1_.attackerDebuff.length)
         {
            _loc2_ = _loc1_.attackerDebuff[_loc3_];
            _loc1_.attackerDebuff[_loc3_] = this.setDebuff(this.attacker,_loc2_);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc1_.defenderBuff.length)
         {
            _loc2_ = _loc1_.defenderBuff[_loc3_];
            this.defender.setBattleBuff(_loc2_);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc1_.defenderDebuff.length)
         {
            _loc2_ = _loc1_.defenderDebuff[_loc3_];
            _loc1_.defenderDebuff[_loc3_] = this.setDebuff(this.defender,_loc2_);
            _loc3_++;
         }
         if(_loc1_.attackerRestoreHp > 0)
         {
            _loc1_.attackerRestoreHp = this.updateHP(this.attacker,_loc1_.attackerRestoreHp);
         }
         if(_loc1_.attackerRestoreCp > 0)
         {
            this.attacker.updateCP(_loc1_.attackerRestoreCp);
         }
         if(_loc1_.attackerDamageHp > 0)
         {
            _loc1_.attackerDamageHp = this.updateHP(this.attacker,0 - _loc1_.attackerDamageHp);
         }
         if(_loc1_.attackerDamageCp > 0)
         {
            this.attacker.updateCP(0 - _loc1_.attackerDamageCp);
         }
         if(_loc1_.defenderRestoreHp > 0)
         {
            _loc1_.defenderRestoreHp = this.updateHP(this.defender,_loc1_.defenderRestoreHp);
         }
         if(_loc1_.defenderDamageCp > 0)
         {
            this.defender.updateCP(0 - _loc1_.defenderDamageCp,true,this.attacker);
         }
         this.attacker.setBattleAction(_loc1_);
      }
      
      private function hitTarget() : void
      {
         var _loc1_:Object = null;
         var _loc2_:* = undefined;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:String = null;
         var _loc13_:int = 0;
         var _loc14_:Object = null;
         var _loc15_:Object = null;
         var _loc16_:Object = null;
         var _loc17_:Array = null;
         var _loc18_:Array = null;
         var _loc19_:Array = null;
         var _loc20_:Object = null;
         var _loc21_:Object = null;
         var _loc22_:Object = null;
         var _loc23_:Object = null;
         var _loc24_:Object = null;
         var _loc25_:Object = null;
         var _loc26_:Array = null;
         var _loc27_:String = null;
         var _loc28_:Object = null;
         var _loc29_:Object = null;
         var _loc30_:int = 0;
         _loc1_ = this.attacker.getBattleAction();
         if(_loc1_.action == "bloodline")
         {
            this.checkBloodlineEffect();
         }
         if(_loc1_.action == "senjutsu")
         {
            this.checkSenjutsuEffect();
         }
         if(_loc1_.dodge == true)
         {
            return;
         }
         if(_loc1_.effect)
         {
            switch(_loc1_.effect.type)
            {
               case BattleData.EFFECT_SLEEP:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_FEAR_WEAKEN:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_FREEZE:
                  _loc5_ = NumberUtil.getRandom();
                  if(_loc5_ <= _loc1_.effect.amount / 100)
                  {
                     _loc1_.effect.activated = true;
                     _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  }
                  else
                  {
                     _loc1_.effect.activated = false;
                  }
                  break;
               case BattleData.EFFECT_BURN_HP:
                  _loc1_.effect.damageHp = Math.round(this.defender.maxHP * (int(_loc1_.effect.amount) / 100));
                  _loc1_.effect.damageHp = this.updateHP(this.defender,0 - int(_loc1_.effect.damageHp));
                  break;
               case BattleData.EFFECT_BURN_CP_HP:
                  _loc1_.effect.damageHp = int(this.defender.maxHP * int(_loc1_.effect.amount) / 100);
                  _loc1_.effect.damageCp = int(this.defender.maxCP * int(_loc1_.effect.amount) / 100);
                  _loc1_.effect.damageHp = this.updateHP(this.defender,0 - _loc1_.effect.damageHp);
                  this.defender.updateCP(0 - _loc1_.effect.damageCp,true,this.attacker);
                  break;
               case BattleData.EFFECT_ECSTATIC_SOUND:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_DISMANTLE:
               case BattleData.SKILL_341:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_BLEEDING:
                  _loc5_ = NumberUtil.getRandom();
                  if(_loc5_ <= int(_loc1_.effect.chance) / 100)
                  {
                     _loc1_.effect.activated = true;
                     _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  }
                  else
                  {
                     _loc1_.effect.activated = false;
                  }
                  break;
               case BattleData.EFFECT_STUN_RANDOM:
                  _loc5_ = NumberUtil.getRandom();
                  if(_loc5_ <= int(_loc1_.effect.amount) / 100 && _loc1_.stun == true)
                  {
                     _loc1_.effect = {
                        "type":BattleData.EFFECT_STUN,
                        "duration":_loc1_.effect.duration,
                        "amount":0
                     };
                     _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  }
                  break;
               case BattleData.EFFECT_FLAME_EATER:
                  _loc7_ = 0;
                  if(this.defender.isBattleDebuffActive(BattleData.EFFECT_BURN))
                  {
                     _loc7_ += Math.round(this.defender.maxHP * 0.05);
                     this.defender.removeDebuff(BattleData.EFFECT_BURN);
                  }
                  if(this.defender.isBattleDebuffActive(BattleData.EFFECT_PET_BURN))
                  {
                     _loc7_ += Math.round(this.defender.maxHP * 0.05);
                     this.defender.removeDebuff(BattleData.EFFECT_PET_BURN);
                  }
                  if(this.defender.isBattleDebuffActive(BattleData.EFFECT_BURNING))
                  {
                     _loc7_ += Math.round(this.defender.maxHP * 0.05);
                     this.defender.removeDebuff(BattleData.EFFECT_BURNING);
                  }
                  if(_loc7_ == 0)
                  {
                     _loc7_ = int(this.defender.maxHP * 0.01);
                  }
                  _loc7_ = this.updateHP(this.defender,0 - _loc7_);
                  _loc1_.effect.flameEaten = _loc7_;
                  break;
               case BattleData.EFFECT_INTERNAL_INJURY_RANDOM:
                  _loc5_ = NumberUtil.getRandom();
                  if(_loc5_ <= int(_loc1_.effect.amount) / 100)
                  {
                     _loc1_.effect = {
                        "type":BattleData.EFFECT_INTERNAL_INJURY,
                        "duration":_loc1_.effect.duration,
                        "amount":_loc1_.effect.amount
                     };
                     _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  }
                  break;
               case BattleData.EFFECT_CLEAR_BUFF:
                  _loc5_ = NumberUtil.getRandom();
                  if(_loc5_ <= int(_loc1_.effect.amount) / 100)
                  {
                     _loc1_.effect.activated = true;
                     this.defender.clearBuff();
                  }
                  else
                  {
                     _loc1_.effect.activated = false;
                  }
                  break;
               case BattleData.EFFECT_PET_DRAIN_HP:
                  _loc8_ = Math.round(this.defender.maxHP * int(_loc1_.effect.amount) / 100);
                  this.defender.updateHP(0 - _loc8_);
                  _loc1_.effect.damageHp = _loc8_;
                  _loc2_ = this.getPetMasterById(this.attacker.getCharacterId());
                  if(_loc2_)
                  {
                     _loc2_.updateHP(_loc8_);
                  }
                  break;
               case BattleData.EFFECT_PET_DRAIN_CP:
                  _loc9_ = Math.round(this.defender.maxCP * int(_loc1_.effect.amount) / 100);
                  if(_loc9_ > this.defender.cp)
                  {
                     _loc9_ = int(this.defender.cp);
                  }
                  this.defender.updateCP(0 - _loc9_,true,this.attacker);
                  _loc1_.effect.damageCp = _loc9_;
                  _loc2_ = this.getPetMasterById(this.attacker.getCharacterId());
                  if(_loc2_)
                  {
                     _loc2_.updateCP(_loc9_);
                  }
                  break;
               case BattleData.EFFECT_INTERNAL_INJURY:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_EXTRA_CP_RECOVER:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_CLEAR_BUFF_NO_RANDOM:
                  this.defender.clearBuff();
                  break;
               case BattleData.EFFECT_RESTRICT_CHARGE:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_CRIT_CHANCE_DMG:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_AMONG_ROCKS:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_ALL_CP_DRAIN_HP:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.MONSTER_HP1:
                  _loc1_.effect.damageHp = this.updateHP(this.attacker,1 - this.attacker.hp);
                  break;
               case BattleData.EFFECT_CHAOS:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_SILVER_CHAIN_BUNDLE:
                  if(this.defender.hp / this.defender.maxHP >= 0.5)
                  {
                     _loc1_.effect.amount = 1;
                  }
                  else
                  {
                     _loc1_.effect.amount = 2;
                  }
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_AGILITY_BONUS:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_DODGE_BONUS:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_ALL_CP_DODGE_BONUS:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DODGE_BONUS:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_CRITICAL_CHANCE_BONUS:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_REGENERATE_CHAKRA:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_REGENERATE_HP:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_BURN_CP_FIX_NUM:
                  _loc10_ = int(_loc1_.effect.amount);
                  this.defender.updateCP(0 - _loc10_,true,this.attacker);
                  _loc1_.effect.damageCp = _loc10_;
                  break;
               case BattleData.EFFECT_MANA_SHIELD:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_BERSERKER_MODE:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  _loc1_.attackerDebuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_THUNDERSTORM_MODE:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_WIND_PEACE:
               case BattleData.EFFECT_WIND_PEACE_2:
               case BattleData.EFFECT_WIND_PEACE_3:
               case BattleData.EFFECT_WIND_PEACE_4:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  _loc6_ = 0;
                  while(_loc6_ < this.characterArr.length)
                  {
                     if(this.characterArr[_loc6_].isDead == false && this.characterArr[_loc6_].side == this.attacker.side)
                     {
                        this.characterArr[_loc6_].setBattleBuff(_loc1_.effect);
                     }
                     _loc6_++;
                  }
                  break;
               case BattleData.EFFECT_FIRE_ENERGY_EXCITATION:
                  _loc3_ = {
                     "type":BattleData.EFFECT_EXCITATION_CP,
                     "duration":_loc1_.effect.amount
                  };
                  _loc1_.attackerBuff.push(_loc3_);
                  _loc3_ = {
                     "type":BattleData.EFFECT_EXCITATION_CHARGE,
                     "duration":_loc1_.effect.duration
                  };
                  _loc1_.attackerBuff.push(_loc3_);
                  break;
               case BattleData.EFFECT_LIGHTING_BUNDLE:
               case BattleData.EFFECT_LIGHTING_BUNDLE_2:
               case BattleData.EFFECT_LIGHTING_BUNDLE_3:
               case BattleData.EFFECT_LIGHTING_BUNDLE_4:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_AMONG_ROCKS:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_COLLIDING_WAVE:
                  _loc3_ = {
                     "type":BattleData.EFFECT_STUN,
                     "duration":_loc1_.effect.duration
                  };
                  _loc3_ = this.setDebuff(this.defender,_loc3_);
                  _loc1_.defenderDebuff.push(_loc3_);
                  break;
               case BattleData.EFFECT_DARK_CURSE:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_CLEARBUFF_REDUCE_HP_CP:
               case BattleData.EFFECT_CALM_TARGET:
                  this.defender.clearBuff();
                  break;
               case BattleData.EFFECT_PROFUSION_OF_GHOSTS:
                  _loc1_.effect.damageCp = Math.round(this.defender.maxCP * (_loc1_.effect.amount / 100));
                  this.defender.updateCP(0 - _loc1_.effect.damageCp,true,this.attacker);
                  this.defender.addAllSkillCooldown(2);
                  break;
               case BattleData.EFFECT_ADD_ALL_COOLDOWN:
                  this.defender.addAllSkillCooldown(_loc1_.effect.amount);
                  break;
               case BattleData.EFFECT_BLOOD_DRINKER:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_REACTIVE_DEBUFF:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PETRIFICATION:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_DARKNESS:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_BLOOD_FEED:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.SKILL_310:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.SKILL_311:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.SKILL_312:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_ACCURATE:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DISORIENTED:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_CLEARBUFF_DODGEREDUCTION:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  this.defender.clearBuff();
                  break;
               case BattleData.EFFECT_INTERNAL_INJURY_DARKNESS:
                  this.defender.clearBuff();
                  break;
               case BattleData.SKILL_335:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.SKILL_285:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  this.attacker.clearAllDebuff();
                  break;
               case BattleData.SKILL_234:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  this.attacker.clearAllDebuff();
                  break;
               case BattleData.SKILL_302:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  this.attacker.clearAllDebuff();
                  break;
               case BattleData.SKILL_251:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  this.attacker.clearAllDebuff();
                  break;
               case BattleData.SKILL_268:
               case BattleData.SKILL_268_2:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  this.attacker.clearAllDebuff();
                  break;
               case BattleData.EFFECT_REDUCE_PURIFY_CHANCE:
                  _loc1_.defenderDebuff.push(_loc1_.effect);
                  break;
               case BattleData.SKILL_253:
                  _loc3_ = {
                     "type":BattleData.SKILL_253,
                     "duration":5,
                     "amount":20
                  };
                  _loc1_.defenderDebuff.push(_loc3_);
                  this.defender.addSkillCooldown(4,SkillData.TYPE_WATER);
                  if(this.attacker.isBattleBuffActive(BattleData.SKILL_251))
                  {
                     this.defender.setBattleDebuff({
                        "type":BattleData.EFFECT_INTERNAL_INJURY,
                        "duration":5,
                        "amount":0
                     });
                  }
                  break;
               case BattleData.EFFECT_GATE_OPENING:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PURIFY:
                  _loc11_ = 1;
                  _loc5_ = NumberUtil.getRandom();
                  if(this.defender.isBattleDebuffActive(BattleData.SKILL_253) == true)
                  {
                     _loc11_ = 0;
                  }
                  if(_loc5_ <= _loc11_)
                  {
                     this.defender.clearAllDebuff();
                     _loc1_.effect.activated = true;
                  }
                  else
                  {
                     _loc1_.effect.activated = false;
                  }
                  break;
               case BattleData.EFFECT_SOUL_CHAINS_BUNDLE:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_RESTORE_CP:
                  this.defender.updateCP(_loc1_.effect.amount);
                  break;
               case BattleData.EFFECT_REACTIVE_FORCE:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_FRENZY:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_GUARD:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_LIGHT_IMPLUSE:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_ATTENTION:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DAMAGE_BONUS:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_ALL_CP_GUARD_RESIST:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  _loc3_ = {
                     "type":BattleData.EFFECT_PET_DEBUFF_RESIST,
                     "duration":_loc1_.effect.duration,
                     "amount":100
                  };
                  _loc1_.defenderBuff.push(_loc3_);
                  break;
               case BattleData.EFFECT_COMPLETE_GUARD:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_CATALYTIC_MATTER:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DEBUFF_RESIST:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DAMAGE_REDUCTION:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_HEAL:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DAMAGE_TO_CP:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_SAVE_CP:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_REFLECT_ATTACK:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_LIGHTNING:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_DRAIN_HP_KEKKAI:
                  _loc1_.defenderDebuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_BLOODLUST_DEDICATION:
                  this.defender.clearAllDebuff();
                  _loc1_.effect.restoreHp = Math.round(this.defender.maxHP * int(_loc1_.effect.amount) / 100);
                  this.defender.updateHP(_loc1_.effect.restoreHp);
                  break;
               case BattleData.EFFECT_ATTACK_MODE:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_DEFENCE_MODE:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_WAKE_UP:
                  if(this.defender.isBattleDebuffActive(BattleData.EFFECT_SLEEP))
                  {
                     this.defender.getBattleDebuff()[BattleData.EFFECT_SLEEP] = null;
                  }
                  break;
               case BattleData.EFFECT_RANDOM_SLEEP:
                  _loc5_ = NumberUtil.getRandom();
                  if(_loc5_ <= int(_loc1_.effect.amount) / 100)
                  {
                     _loc3_ = {
                        "type":BattleData.EFFECT_SLEEP,
                        "duration":_loc1_.effect.duration,
                        "amount":0
                     };
                     _loc1_.effect = this.setDebuff(this.defender,_loc3_);
                  }
                  break;
               case BattleData.EFFECT_PET_ENERGIZE:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_BUNNY_FRENZY:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_BATTLE_BUNNY_FRENZY:
                  _loc3_ = {
                     "type":BattleData.EFFECT_BATTLE_BUNNY_FRENZY,
                     "duration":_loc1_.effect.duration
                  };
                  _loc1_.effect = this.setBuff(this.defender,_loc3_);
                  break;
               case BattleData.EFFECT_ADD_COOLDOWN:
                  this.defender.addRandomSkillCooldown(_loc1_.effect.amount);
                  break;
               case BattleData.SKILL_369:
               case BattleData.SKILL_501:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.SKILL_377:
               case BattleData.EFFECT_DOT_HP:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_CLEARBUFF_DAMAGEREDUCTION:
                  this.defender.setBattleDebuff(_loc1_.effect);
                  this.defender.clearBuff();
                  break;
               case BattleData.INSTANT_KILL:
                  _loc1_.dmg = this.defender.maxHP;
                  break;
               case BattleData.INSTANT_CUT_HALF_HP:
                  _loc1_.dmg = this.defender.maxHP / 2;
                  break;
               case BattleData.EFFECT_HALFHP_DAMAGE_REDUCTION:
                  _loc1_.attackerBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_DAMAGE_DELAY_INJURY:
                  _loc1_.effect = this.setDebuff(this.defender,_loc1_.effect);
                  break;
               case BattleData.EFFECT_PET_PERSEVERANCE_MASTER:
                  _loc1_.defenderBuff.push(_loc1_.effect);
                  break;
               case BattleData.EFFECT_BURN_CP_CLEAR_BUFF_WEAK:
                  if(Central.battle.type == Central.battle.TYPE_LOCAL)
                  {
                     _loc12_ = this.defender.getData(DBCharacterData.ID);
                     _loc13_ = 0;
                     while(_loc13_ < 2)
                     {
                        _loc14_ = _loc13_ == 0 ? this.defender.getBattleBuff() : this.defender.getBattleDebuff();
                        if(_loc14_)
                        {
                           _loc15_ = this.getOneRandomNonPassiveEffectFromLists(new Array(_loc14_));
                           if(_loc15_)
                           {
                              if(!_loc1_.removedEffectList)
                              {
                                 _loc1_.removedEffectList = [];
                              }
                              _loc16_ = {
                                 "targetId":_loc12_,
                                 "type":_loc15_.type
                              };
                              _loc1_.removedEffectList.push(_loc16_);
                           }
                        }
                        _loc13_++;
                     }
                  }
            }
         }
         if(_loc1_.action == "weapon_attack")
         {
            _loc17_ = ["wpn894"];
            if(_loc17_.indexOf(this.attacker.getWeapon()) >= 0)
            {
               _loc20_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
               _loc6_ = 0;
               while(_loc6_ < _loc20_.effect.length)
               {
                  _loc21_ = _loc20_.effect[_loc6_];
                  switch(_loc21_.type)
                  {
                     case BattleData.EFFECT_WEAPON_CHAOS_PERCENT:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= int(_loc21_.chance) / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_CHAOS,
                              "duration":_loc21_.duration,
                              "amount":_loc21_.amount
                           };
                           _loc1_.defenderDebuff.push(_loc3_);
                        }
                  }
                  _loc6_++;
               }
            }
            _loc18_ = ["back362"];
            _loc19_ = ["wpn111","wpn119","wpn127","wpn131","wpn135","wpn129","wpn136","wpn140","wpn130","wpn148","wpn179","wpn198","wpn293","wpn299","wpn801","wpn333","wpn338","wpn325","wpn821","wpn696","wpn368","wpn182","wpn341","wpn355","wpn180","wpn802","wpn819","wpn831","wpn832","wpn833","wpn822","wpn823","wpn824","wpn825","wpn826","wpn827","wpn828","wpn829","wpn830","wpn831","wpn832","wpn833","wpn847","wpn848","wpn849","wpn850","wpn851","wpn852","wpn853","wpn854","wpn855","wpn754","wpn899","wpn900","wpn901","wpn902","wpn903","wpn818","wpn324","wpn916","wpn917","wpn924","wpn927","wpn928","wpn930","wpn935","wpn936","wpn937","wpn945","wpn942","wpn950","wpn951","wpn952","wpn954","wpn955","wpn956","wpn957","wpn967","wpn977","wpn978","wpn979","wpn986","wpn983","wpn989","wpn992","wpn990","wpn993","wpn1014","wpn994"];
            if(_loc19_.indexOf(this.attacker.getWeapon()) >= 0)
            {
               _loc22_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
               _loc6_ = 0;
               while(_loc6_ < _loc22_.effect.length)
               {
                  _loc23_ = _loc22_.effect[_loc6_];
                  Out.debug(this,"restoreWeaponChanged.effect.type >> " + _loc23_.type);
                  switch(_loc23_.type)
                  {
                     case BattleData.EFFECT_BURN:
                     case BattleData.EFFECT_BURNING:
                     case BattleData.EFFECT_PET_BURN:
                     case BattleData.EFFECT_BURN_FIX_NUM:
                     case BattleData.EFFECT_DEFENDER_BURNING:
                        if(_loc18_.indexOf(this.defender.getBackItem()) >= 0)
                        {
                           _loc24_ = Central.main.BACK_ITEM_DATA.find(this.defender.getBackItem());
                           _loc6_ = 0;
                           while(_loc6_ < _loc24_.effect.length)
                           {
                              _loc25_ = _loc24_.effect[_loc6_];
                              switch(_loc25_.type)
                              {
                                 case BattleData.EFFECT_BURN_PROTECTION:
                                    _loc5_ = NumberUtil.getRandom();
                                    if(_loc5_ <= _loc25_.chance / 100)
                                    {
                                       _loc23_.type = null;
                                    }
                              }
                              _loc6_++;
                           }
                        }
                  }
                  switch(_loc23_.type)
                  {
                     case BattleData.EFFECT_ATTACKER_RESTORE_HP:
                        _loc1_.attackerRestoreHp += _loc23_.amount;
                        break;
                     case BattleData.EFFECT_ATTACKER_RESTORE_CP:
                        _loc1_.attackerRestoreCp += _loc23_.amount;
                        break;
                     case BattleData.EFFECT_DEFENDER_DAMAGE_CP:
                        _loc1_.defenderDamageCp += _loc23_.amount;
                        break;
                     case BattleData.EFFECT_DEFENDER_BURNING:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_BURNING,
                              "duration":_loc23_.duration,
                              "amount":_loc23_.amount
                           };
                           _loc1_.defenderDebuff.push(_loc3_);
                           _loc1_.weapon_activated = true;
                        }
                        break;
                     case BattleData.EFFECT_DEFENDER_BUNDLE:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_BUNDLE,
                              "duration":_loc23_.duration,
                              "amount":_loc23_.amount
                           };
                           _loc1_.defenderDebuff.push(_loc3_);
                        }
                        break;
                     case BattleData.EFFECT_DEFENDER_POISON:
                        _loc3_ = {
                           "type":BattleData.EFFECT_POISON,
                           "duration":_loc23_.duration,
                           "amount":_loc23_.amount
                        };
                        _loc1_.defenderDebuff.push(_loc3_);
                        break;
                     case BattleData.EFFECT_ATTACKER_DAMAGE_REDUCTION:
                        _loc3_ = {
                           "type":BattleData.EFFECT_DAMAGE_REDUCTION,
                           "duration":_loc23_.duration,
                           "amount":_loc23_.amount
                        };
                        _loc1_.attackerBuff.push(_loc3_);
                        break;
                     case BattleData.EFFECT_ATTACKER_DAMAGE_BONUS:
                        _loc3_ = {
                           "type":BattleData.EFFECT_DAMAGE_BONUS,
                           "duration":_loc23_.duration,
                           "amount":_loc23_.amount
                        };
                        _loc1_.attackerBuff.push(_loc3_);
                        break;
                     case BattleData.EFFECT_DEFENDER_CLEAR_BUFF:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           this.defender.clearBuff();
                           _loc1_.weapon_activated = true;
                        }
                        break;
                     case BattleData.EFFECT_ATTACKER_REDUCE_COOLDOWN:
                        this.attacker.reduceSkillCooldown(_loc23_.amount,BattleData.REDUCETYPE_SKILL,SkillData.TYPE_GENJUTSU);
                        break;
                     case BattleData.EFFECT_DEFENDER_FREEZE:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_PET_FREEZE,
                              "duration":_loc23_.duration,
                              "amount":_loc23_.amount
                           };
                           _loc1_.defenderDebuff.push(_loc3_);
                           _loc1_.weapon_activated = true;
                        }
                        break;
                     case BattleData.EFFECT_BLEEDING_FIX_NUM:
                     case BattleData.EFFECT_BLEEDING:
                        _loc1_.defenderDebuff.push(_loc23_);
                        break;
                     case BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON_FIX_NUM:
                        _loc1_.attackerBuff.push(_loc23_);
                        break;
                     case BattleData.EFFECT_BURN_FIX_NUM:
                     case BattleData.EFFECT_DAMAGE_HP_FIX_NUM:
                        _loc1_.defenderDebuff.push(_loc23_);
                        break;
                     case BattleData.EFFECT_PET_WEAKEN_FIX_NUM:
                        _loc1_.defenderDebuff.push(_loc23_);
                        break;
                     case BattleData.EFFECT_DODGE_REDUCTION:
                        _loc1_.defenderDebuff.push(_loc23_);
                        break;
                     default:
                        if(_loc23_.type != null)
                        {
                           _loc26_ = _loc23_.type.split(".");
                           if(_loc26_ != null && _loc26_.length > 0 && _loc26_[0] == BattleData.EFFECT_ATTACKER_REDUCE_COOLDOWN)
                           {
                              switch(_loc26_[1])
                              {
                                 case "0":
                                    this.attacker.reduceSkillCooldown(_loc23_.amount,BattleData.REDUCETYPE_ALL);
                                    break;
                                 case "1":
                                    if(_loc26_[2] == null)
                                    {
                                       Out.debug(this,"Skill element undefined.");
                                       break;
                                    }
                                    _loc27_ = "";
                                    switch(_loc26_[2])
                                    {
                                       case "0":
                                          _loc27_ = SkillData.TYPE_FIRE;
                                          break;
                                       case "1":
                                          _loc27_ = SkillData.TYPE_WIND;
                                          break;
                                       case "2":
                                          _loc27_ = SkillData.TYPE_LIGHTNING;
                                          break;
                                       case "3":
                                          _loc27_ = SkillData.TYPE_WATER;
                                          break;
                                       case "4":
                                          _loc27_ = SkillData.TYPE_EARTH;
                                          break;
                                       case "5":
                                          _loc27_ = SkillData.TYPE_TAIJUTSU;
                                          break;
                                       case "6":
                                          _loc27_ = SkillData.TYPE_GENJUTSU;
                                    }
                                    this.attacker.reduceSkillCooldown(_loc23_.amount,BattleData.REDUCETYPE_SKILL,_loc27_);
                                    break;
                                 case "2":
                                    this.attacker.reduceSkillCooldown(_loc23_.amount,BattleData.REDUCETYPE_TALENT);
                              }
                              this.attacker.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(598));
                           }
                        }
                  }
                  _loc6_++;
               }
            }
         }
         var _loc31_:Array = ["wpn336","wpn789","wpn800","wpn984"];
         var _loc32_:Array = ["back12","back292","back6","back268","back284","back374","back379","back392","back395","back405","back409","back420","back426","back425","back462"];
         if(this.attacker.side != this.defender.side)
         {
            if(_loc31_.indexOf(this.defender.getWeapon()) >= 0)
            {
               _loc28_ = Central.main.WEAPON_DATA.find(this.defender.getWeapon());
               _loc6_ = 0;
               while(_loc6_ < _loc28_.effect.length)
               {
                  _loc23_ = _loc28_.effect[_loc6_];
                  switch(_loc23_.type)
                  {
                     case BattleData.EFFECT_DEFENDER_CRITICAL_CHANCE:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_CRITICAL_CHANCE_BONUS_WEAPON,
                              "duration":_loc23_.duration,
                              "amount":_loc23_.amount
                           };
                           _loc1_.defenderBuff.push(_loc3_);
                        }
                        break;
                     case BattleData.EFFECT_DEFENDER_RESTORE_HP_PRESENT:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc1_.defenderRestoreHp += Math.round(this.defender.maxHP * (_loc23_.amount / 100));
                        }
                        break;
                     case BattleData.EFFECT_ATTACKER_BLEEDING:
                        _loc3_ = {
                           "type":BattleData.EFFECT_BLEEDING,
                           "duration":_loc23_.duration,
                           "amount":_loc23_.amount
                        };
                        _loc1_.attackerDebuff.push(_loc3_);
                  }
                  _loc6_++;
               }
            }
            if(_loc32_.indexOf(this.defender.getBackItem()) >= 0)
            {
               _loc29_ = Central.main.BACK_ITEM_DATA.find(this.defender.getBackItem());
               _loc6_ = 0;
               while(_loc6_ < _loc29_.effect.length)
               {
                  _loc23_ = _loc29_.effect[_loc6_];
                  switch(_loc23_.type)
                  {
                     case BattleData.EFFECT_ATTACKER_FREEZE:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_PET_FREEZE,
                              "duration":_loc23_.duration,
                              "amount":_loc23_.amount
                           };
                           _loc1_.attackerDebuff.push(_loc3_);
                           _loc1_.backitem_activated = true;
                        }
                        break;
                     case BattleData.EFFECT_ABSORB_ATTACKER_HP_PRESENT:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc30_ = Math.round(this.attacker.maxHP * (_loc23_.amount / 100));
                           _loc1_.defenderRestoreHp += _loc30_;
                           _loc1_.attackerDamageHp += _loc30_;
                        }
                        break;
                     case BattleData.EFFECT_ATTACK_BUNDLE:
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc3_ = {
                              "type":BattleData.EFFECT_BUNDLE,
                              "duration":_loc23_.duration
                           };
                           _loc1_.attackerDebuff.push(_loc3_);
                        }
                  }
                  _loc6_++;
               }
            }
         }
         this.attacker.setBattleAction(_loc1_);
      }
      
      public function getBloodlineEffectArr(param1:Object) : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Array = null;
         _loc2_ = {};
         _loc3_ = {};
         _loc4_ = {};
         _loc5_ = [];
         if(param1 == null)
         {
            return _loc5_;
         }
         if(Boolean(param1.effect_type_1) && param1.effect_type_1 != "")
         {
            _loc2_.type = param1.effect_type_1;
            _loc2_.duration = param1.duration_1;
            _loc2_.target = param1.effect_target_1;
            _loc2_.chancetohit = param1.effect_chancetohit_1;
            _loc2_.chancetoeffect = param1.effect_chancetoeffect_1;
            _loc2_.requirement = param1.effect_requirement_1;
            _loc2_.amount = param1.effect_amount_1;
            _loc2_.hit = false;
            _loc2_.resisted = param1.effect_resisted_1;
            _loc5_.push(_loc2_);
         }
         if(Boolean(param1.effect_type_2) && param1.effect_type_2 != "")
         {
            _loc3_.type = param1.effect_type_2;
            _loc3_.duration = param1.duration_2;
            _loc3_.target = param1.effect_target_2;
            _loc3_.chancetohit = param1.effect_chancetohit_2;
            _loc3_.chancetoeffect = param1.effect_chancetoeffect_2;
            _loc3_.requirement = param1.effect_requirement_2;
            _loc3_.amount = param1.effect_amount_2;
            _loc3_.hit = false;
            _loc3_.resisted = param1.effect_resisted_2;
            _loc5_.push(_loc3_);
         }
         if(Boolean(param1.effect_type_3) && param1.effect_type_3 != "")
         {
            _loc4_.type = param1.effect_type_3;
            _loc4_.duration = param1.duration_3;
            _loc4_.target = param1.effect_target_3;
            _loc4_.chancetohit = param1.effect_chancetohit_3;
            _loc4_.chancetoeffect = param1.effect_chancetoeffect_3;
            _loc4_.requirement = param1.effect_requirement_3;
            _loc4_.amount = param1.effect_amount_3;
            _loc4_.hit = false;
            _loc4_.resisted = param1.effect_resisted_3;
            _loc5_.push(_loc4_);
         }
         return _loc5_;
      }
      
      public function checkBloodlineEffect() : *
      {
         var _loc4_:Number = NaN;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:Boolean = false;
         var _loc1_:* = undefined;
         var _loc2_:Object = null;
         var _loc3_:String = null;
         _loc4_ = NaN;
         _loc5_ = 0;
         _loc6_ = this.attacker.getBattleAction();
         _loc7_ = _loc6_.effect;
         _loc8_ = "";
         if(_loc6_.BLSKILLID)
         {
            _loc8_ = _loc6_.BLSKILLID;
         }
         _loc9_ = this.getBloodlineEffectArr(_loc7_);
         _loc4_ = NumberUtil.getRandom();
         _loc10_ = true;
         _loc5_ = 0;
         while(_loc5_ < _loc9_.length)
         {
            if(_loc9_[_loc5_].target != 0 && _loc9_[_loc5_].target != 3 && _loc9_[_loc5_].target != 4)
            {
               _loc10_ = false;
            }
            _loc5_++;
         }
         _loc6_.bl_attackerRestoreHp = 0;
         _loc6_.bl_attackerRestoreCp = 0;
         _loc6_.bl_attackerDamageHp = 0;
         _loc6_.bl_attackerDamageCp = 0;
         _loc6_.bl_defenderRestoreHp = 0;
         _loc6_.bl_defenderRestoreCp = 0;
         _loc6_.bl_defenderDamageHp = 0;
         _loc6_.bl_defenderDamageCp = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc9_.length)
         {
            if(_loc4_ <= _loc9_[_loc5_].chancetohit / 100)
            {
               if(!_loc6_.dodge || _loc10_)
               {
                  if(_loc9_[_loc5_].duration == 0)
                  {
                     this.SetBloodlineInstantEffect(_loc9_[_loc5_],_loc8_,_loc6_);
                     _loc9_[_loc5_].hit = true;
                  }
                  else
                  {
                     this.SetBloodlineBuffOrDebuffEffect(_loc9_[_loc5_],_loc8_);
                     _loc9_[_loc5_].hit = true;
                  }
               }
            }
            _loc6_.effect["effect_hit_" + [_loc5_ + 1]] = _loc9_[_loc5_].hit;
            _loc5_++;
         }
      }
      
      public function getSenjutsuEffectArr(param1:Object) : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Array = null;
         _loc2_ = {};
         _loc3_ = {};
         _loc4_ = {};
         _loc5_ = [];
         if(param1 == null)
         {
            return _loc5_;
         }
         if(Boolean(param1.effect_type_1) && param1.effect_type_1 != "")
         {
            _loc2_.type = param1.effect_type_1;
            _loc2_.duration = param1.duration_1;
            _loc2_.target = param1.effect_target_1;
            _loc2_.chancetohit = param1.effect_chancetohit_1;
            _loc2_.chancetoeffect = param1.effect_chancetoeffect_1;
            _loc2_.requirement = param1.effect_requirement_1;
            _loc2_.amount = param1.effect_amount_1;
            _loc2_.hit = false;
            _loc2_.resisted = param1.effect_resisted_1;
            _loc5_.push(_loc2_);
         }
         if(Boolean(param1.effect_type_2) && param1.effect_type_2 != "")
         {
            _loc3_.type = param1.effect_type_2;
            _loc3_.duration = param1.duration_2;
            _loc3_.target = param1.effect_target_2;
            _loc3_.chancetohit = param1.effect_chancetohit_2;
            _loc3_.chancetoeffect = param1.effect_chancetoeffect_2;
            _loc3_.requirement = param1.effect_requirement_2;
            _loc3_.amount = param1.effect_amount_2;
            _loc3_.hit = false;
            _loc3_.resisted = param1.effect_resisted_2;
            _loc5_.push(_loc3_);
         }
         if(Boolean(param1.effect_type_3) && param1.effect_type_3 != "")
         {
            _loc4_.type = param1.effect_type_3;
            _loc4_.duration = param1.duration_3;
            _loc4_.target = param1.effect_target_3;
            _loc4_.chancetohit = param1.effect_chancetohit_3;
            _loc4_.chancetoeffect = param1.effect_chancetoeffect_3;
            _loc4_.requirement = param1.effect_requirement_3;
            _loc4_.amount = param1.effect_amount_3;
            _loc4_.hit = false;
            _loc4_.resisted = param1.effect_resisted_3;
            _loc5_.push(_loc4_);
         }
         return _loc5_;
      }
      
      public function checkSenjutsuEffect() : *
      {
         var _loc4_:Number = NaN;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:Boolean = false;
         var _loc1_:* = undefined;
         var _loc2_:Object = null;
         var _loc3_:String = null;
         _loc4_ = NaN;
         _loc5_ = 0;
         _loc6_ = this.attacker.getBattleAction();
         _loc7_ = _loc6_.effect;
         _loc8_ = "";
         if(_loc6_.SENSKILLID)
         {
            _loc8_ = _loc6_.SENSKILLID;
         }
         _loc9_ = this.getSenjutsuEffectArr(_loc7_);
         _loc4_ = NumberUtil.getRandom();
         _loc10_ = true;
         _loc5_ = 0;
         while(_loc5_ < _loc9_.length)
         {
            if(_loc9_[_loc5_].target != 0 && _loc9_[_loc5_].target != 3 && _loc9_[_loc5_].target != 4)
            {
               _loc10_ = false;
            }
            _loc5_++;
         }
         _loc6_.sen_attackerRestoreHp = 0;
         _loc6_.sen_attackerRestoreCp = 0;
         _loc6_.sen_attackerDamageHp = 0;
         _loc6_.sen_attackerDamageCp = 0;
         _loc6_.sen_defenderRestoreHp = 0;
         _loc6_.sen_defenderRestoreCp = 0;
         _loc6_.sen_defenderDamageHp = 0;
         _loc6_.sen_defenderDamageCp = 0;
         _loc6_.sen_attackerRestoreSp = 0;
         _loc6_.sen_defenderRestoreSp = 0;
         _loc6_.sen_attackerDamageSp = 0;
         _loc6_.sen_defenderDamageSp = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc9_.length)
         {
            if(_loc4_ <= _loc9_[_loc5_].chancetohit / 100)
            {
               if(!_loc6_.dodge || _loc10_)
               {
                  if(_loc9_[_loc5_].duration == 0)
                  {
                     this.SetSenjutsuInstantEffect(_loc9_[_loc5_],_loc8_,_loc6_);
                     _loc9_[_loc5_].hit = true;
                  }
                  else
                  {
                     this.SetSenjutsuBuffOrDebuffEffect(_loc9_[_loc5_],_loc8_);
                     _loc9_[_loc5_].hit = true;
                  }
               }
            }
            _loc6_.effect["effect_hit_" + [_loc5_ + 1]] = _loc9_[_loc5_].hit;
            _loc5_++;
         }
      }
      
      private function healTarget() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Number = NaN;
         _loc1_ = 0;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = this.attacker.getBattleAction();
         if(_loc5_.effect)
         {
            switch(_loc5_.effect.type)
            {
               case BattleData.SKILL_2000:
                  _loc3_ = this.attacker.getLevel() - 60;
                  if(_loc3_ < 0)
                  {
                     _loc3_ = 0;
                  }
                  _loc2_ = Math.round(1000 + _loc3_ * 70);
                  _loc5_.healTarget = [];
                  _loc1_ = 0;
                  while(_loc1_ < this.characterArr.length)
                  {
                     if(this.characterArr[_loc1_].side == this.attacker.side)
                     {
                        _loc2_ = this.updateHP(this.characterArr[_loc1_],_loc2_);
                        _loc4_ = {
                           "target":this.characterArr[_loc1_],
                           "heal":_loc2_
                        };
                        _loc5_.healTarget.push(_loc4_);
                     }
                     _loc1_++;
                  }
                  this.attacker.setBattleAction(_loc5_);
                  return;
            }
         }
         if(_loc5_.heal == null)
         {
            return;
         }
         _loc6_ = int(_loc5_.heal);
         _loc7_ = Number(int(this.attacker.getData(DBCharacterData.WATER)) * 1 / 100);
         _loc6_ = Math.round(_loc6_ * (1 + _loc7_));
         if(_loc5_.critical == true)
         {
            _loc6_ = Math.round(_loc6_ * this.attacker.criticalBonus);
         }
         if(this.attacker.side != this.defender.side)
         {
            this.defender = this.attacker;
            _loc5_.target = "self";
         }
         _loc6_ = this.updateHP(this.defender,_loc6_);
         _loc5_.heal = _loc6_;
         this.attacker.setBattleAction(_loc5_);
      }
      
      private function damageTarget() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         _loc1_ = 0;
         _loc2_ = this.attacker.getBattleAction();
         _loc3_ = [this.defender];
         Out.debug(this,"damageTarget :: targetArr.length >> " + _loc3_.length);
         if(_loc2_.target)
         {
            if(_loc2_.target == "all")
            {
               _loc3_ = [];
               _loc1_ = 0;
               while(_loc1_ < this.characterArr.length)
               {
                  if(this.characterArr[_loc1_].side != this.attacker.side)
                  {
                     _loc3_.push(this.characterArr[_loc1_]);
                  }
                  _loc1_++;
               }
            }
            if(_loc2_.target == "allEnemy")
            {
               _loc3_ = [];
               _loc1_ = 0;
               while(_loc1_ < this.characterArr.length)
               {
                  if(this.characterArr[_loc1_].side != this.attacker.side)
                  {
                     _loc3_.push(this.characterArr[_loc1_]);
                  }
                  _loc1_++;
               }
            }
            if(_loc2_.target == "map")
            {
               _loc3_ = this.characterArr;
            }
            if(_loc2_.target == "friendly")
            {
               _loc3_ = [];
               _loc1_ = 0;
               while(_loc1_ < this.characterArr.length)
               {
                  if(this.characterArr[_loc1_].side == this.attacker.side)
                  {
                     _loc3_.push(this.characterArr[_loc1_]);
                  }
                  _loc1_++;
               }
            }
         }
         _loc1_ = 0;
         while(_loc1_ < _loc3_.length)
         {
            this.processDamage(_loc3_[_loc1_]);
            _loc1_++;
         }
         _loc4_ = _loc2_.dmgArr;
         if(_loc4_)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc4_.length)
            {
               if(_loc4_[_loc1_].characterId == this.defender.getCharacterId())
               {
                  if(_loc4_[_loc1_].dmg != null)
                  {
                     _loc2_.dmg = _loc4_[_loc1_].dmg;
                  }
                  break;
               }
               _loc1_++;
            }
         }
         this.attacker.setBattleAction(_loc2_);
      }
      
      private function processDamage(param1:*) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Boolean = false;
         var _loc4_:int = 0;
         var _loc5_:Number = NaN;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Number = NaN;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Object = null;
         var _loc16_:Object = null;
         var _loc17_:Array = null;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         var _loc20_:Object = null;
         var _loc21_:int = 0;
         var _loc22_:Array = null;
         var _loc23_:Object = null;
         var _loc24_:int = 0;
         var _loc25_:Array = null;
         var _loc26_:Object = null;
         var _loc27_:Object = null;
         var _loc28_:Object = null;
         var _loc29_:Object = null;
         var _loc30_:Array = null;
         var _loc31_:Array = null;
         var _loc32_:Object = null;
         var _loc33_:Array = null;
         var _loc34_:Object = null;
         var _loc35_:Object = null;
         var _loc36_:int = 0;
         var _loc37_:int = 0;
         var _loc38_:int = 0;
         var _loc39_:Object = null;
         var _loc40_:String = null;
         var _loc41_:Object = null;
         var _loc42_:Number = NaN;
         var _loc43_:Object = null;
         var _loc44_:Object = null;
         var _loc45_:Object = null;
         var _loc46_:Number = NaN;
         var _loc47_:Object = null;
         var _loc48_:Object = null;
         var _loc49_:uint = 0;
         var _loc50_:uint = 0;
         var _loc51_:int = 0;
         var _loc53_:int = 0;
         var _loc54_:int = 0;
         var _loc55_:int = 0;
         var _loc56_:Object = null;
         _loc2_ = null;
         _loc3_ = false;
         _loc4_ = 0;
         _loc5_ = NaN;
         _loc6_ = null;
         _loc7_ = 0;
         _loc8_ = null;
         _loc9_ = 0;
         _loc10_ = 0;
         _loc11_ = NaN;
         _loc12_ = 0;
         _loc13_ = 0;
         _loc14_ = 0;
         _loc15_ = null;
         _loc16_ = null;
         _loc17_ = null;
         _loc18_ = 0;
         _loc19_ = 0;
         _loc20_ = null;
         _loc21_ = 0;
         _loc22_ = null;
         _loc23_ = null;
         _loc24_ = 0;
         _loc25_ = null;
         _loc26_ = null;
         _loc27_ = null;
         _loc28_ = null;
         _loc29_ = null;
         _loc30_ = null;
         _loc31_ = null;
         _loc32_ = null;
         _loc33_ = null;
         _loc34_ = null;
         _loc35_ = null;
         _loc36_ = 0;
         _loc37_ = 0;
         _loc38_ = 0;
         _loc39_ = null;
         _loc40_ = null;
         _loc41_ = null;
         _loc42_ = NaN;
         _loc43_ = null;
         _loc44_ = null;
         _loc45_ = null;
         _loc46_ = NaN;
         _loc47_ = null;
         _loc48_ = null;
         _loc49_ = 0;
         _loc50_ = 0;
         _loc51_ = 0;
         var _loc52_:int = 0;
         _loc53_ = 0;
         _loc54_ = 0;
         _loc55_ = 0;
         _loc56_ = null;
         Out.debug(this,"processDamage :: target >> " + param1.getCharacterName());
         Out.debug(this,"processDamage :: attacker maxcp >> " + this.attacker.maxCP);
         Out.debug(this,"processDamage :: attacker cp >> " + this.attacker.cp);
         Out.debug(this,"processDamage :: attacker maxhp >> " + this.attacker.maxHP);
         Out.debug(this,"processDamage :: attacker hp >> " + this.attacker.hp);
         Out.debug(this,"processDamage :: defender.type >> " + this.defender.type);
         Out.debug(this,"processDamage :: attacker.type >> " + this.attacker.type);
         _loc2_ = this.attacker.getBattleAction();
         Out.debug(this,"processDamage :: battleAction.dmg >> " + _loc2_.dmg);
         Central.main.petExtraDmg = false;
         Central.main.petExtraDmgAmount = 0;
         if(this.attacker.type == this.attacker.TYPE_CHARACTER || this.attacker.type == this.attacker.TYPE_PET)
         {
            if(!this.HpCondition || !this.CpCondition)
            {
               _loc2_.dmg = 0;
            }
         }
         this.HpCondition = true;
         this.CpCondition = true;
         _loc3_ = false;
         _loc4_ = 0 - _loc2_.dmg;
         _loc11_ = 0;
         _loc12_ = 0;
         _loc16_ = {};
         _loc16_.characterType = param1.type;
         _loc16_.characterId = param1.getCharacterId();
         _loc16_.defenderRestoreHp = 0;
         _loc16_.defenderRestoreCp = 0;
         _loc16_.defenderDamageCp = 0;
         if(!Central.battle.seal_enemy)
         {
            if(_loc2_.dodge == true)
            {
               Out.debug(this,"seal enemy was dogde");
               _loc2_.dmgArr.push(_loc16_);
               this.attacker.setBattleAction(_loc2_);
               return;
            }
         }
         else
         {
            Out.debug(this,"seal enemy can\'t dogde");
         }
         _loc17_ = ["back362"];
         if(_loc2_.effect)
         {
            Out.debug(this,"battleAction.effect.type >> " + _loc2_.effect.type);
            switch(_loc2_.effect.type)
            {
               case BattleData.EFFECT_BURN:
               case BattleData.EFFECT_BURNING:
               case BattleData.EFFECT_PET_BURN:
               case BattleData.EFFECT_BURN_FIX_NUM:
               case BattleData.EFFECT_DEFENDER_BURNING:
                  if(_loc17_.indexOf(param1.getBackItem()) >= 0)
                  {
                     _loc34_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
                     _loc24_ = 0;
                     while(_loc24_ < _loc34_.effect.length)
                     {
                        _loc35_ = _loc34_.effect[_loc24_];
                        switch(_loc35_.type)
                        {
                           case BattleData.EFFECT_BURN_PROTECTION:
                              _loc5_ = NumberUtil.getRandom();
                              if(_loc5_ <= _loc35_.chance / 100)
                              {
                                 Out.debug(this,"battleAction.effect.type >> back350");
                                 _loc2_.effect = null;
                              }
                        }
                        _loc24_++;
                     }
                  }
            }
         }
         if(_loc2_.effect)
         {
            _loc8_ = _loc2_.effect;
            switch(_loc8_.type)
            {
               case BattleData.EFFECT_STUN:
                  if(_loc2_.stun == true)
                  {
                     _loc2_.effect = this.setDebuff(param1,_loc8_);
                  }
                  break;
               case BattleData.EFFECT_BLEEDING:
               case BattleData.EFFECT_BLEEDING_FIX_NUM:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_BURN:
                  _loc8_.amount = Math.round(param1.maxHP * (_loc8_.amount / 100));
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_BURN_FIX_NUM:
               case BattleData.EFFECT_DAMAGE_HP_FIX_NUM:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_BLIND:
               case BattleData.EFFECT_ALL_CP_BLIND:
                  if(_loc8_.amount == null || int(_loc8_.amount) <= 0)
                  {
                     _loc8_.amount = 70;
                  }
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_BUNDLE:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_DRAIN_CHAKRA:
                  _loc14_ = Math.round(param1.cp * (_loc8_.amount / 100));
                  param1.updateCP(0 - _loc14_,true,this.attacker);
                  this.attacker.updateCP(_loc14_);
                  _loc2_.effect.damageCp = _loc14_;
                  break;
               case BattleData.EFFECT_DRAIN_HP:
                  _loc13_ = Math.round(param1.hp * 0.15);
                  _loc13_ = Math.abs(this.updateHP(param1,0 - _loc13_));
                  this.attacker.updateHP(_loc13_);
                  _loc2_.effect.damageHp = _loc13_;
                  break;
               case BattleData.EFFECT_POISON:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_INTERNAL_INJURY_FEAR_WEAKEN:
                  _loc15_ = {
                     "type":BattleData.EFFECT_FEAR_WEAKEN,
                     "duration":5,
                     "amount":50
                  };
                  param1.setBattleDebuff(_loc15_);
                  _loc15_ = {
                     "type":BattleData.EFFECT_INTERNAL_INJURY,
                     "duration":5,
                     "amount":0
                  };
                  param1.setBattleDebuff(_loc15_);
                  break;
               case BattleData.EFFECT_INTERNAL_INJURY_DARKNESS:
                  Out.debug(this,"processDamage :: effect hank >> " + _loc8_.type);
                  _loc15_ = {
                     "type":BattleData.EFFECT_DARKNESS,
                     "duration":_loc8_.duration,
                     "amount":_loc8_.amount
                  };
                  param1.setBattleDebuff(_loc15_);
                  _loc15_ = {
                     "type":BattleData.EFFECT_INTERNAL_INJURY,
                     "duration":_loc8_.duration,
                     "amount":0
                  };
                  param1.setBattleDebuff(_loc15_);
                  break;
               case BattleData.EFFECT_FEAR:
               case BattleData.EFFECT_FEAR_WEAKEN:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_PARASITE:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_CHAKRA_SUCKER:
                  _loc14_ = Math.round(param1.maxCP * (int(_loc8_.amount) / 100));
                  param1.updateCP(0 - _loc14_,true,this.attacker);
                  _loc2_.effect.damageCp = _loc14_;
                  break;
               case BattleData.EFFECT_BURNING:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_DODGE_REDUCTION:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_MERIDIANS_SEAL:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_CUBE_ILLUSION:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_HAMSTRING:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_PET_BLIND:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.SKILL_342:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_HEAL_OVER_TIME:
               case BattleData.EFFECT_HEAL_OVER_TIME_NPC:
               case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM:
               case BattleData.EFFECT_HEAL_OVER_TIME_FIX_NUM_DARKNESS:
                  Out.debug(this,"processDamage :: effect hank >> " + _loc8_.type);
                  param1.setBattleBuff(_loc8_);
                  _loc8_ = {
                     "type":BattleData.EFFECT_DARKNESS,
                     "duration":_loc2_.effect.duration,
                     "amount":5
                  };
                  param1.setBattleDebuff(_loc8_);
                  break;
               case BattleData.EFFECT_DAMAGE_BONUS:
               case BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM:
               case BattleData.EFFECT_DAMAGE_REDUCTION:
               case BattleData.EFFECT_SERENE_MIND:
                  param1.setBattleBuff(_loc8_);
                  break;
               case BattleData.SKILL_236:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  param1.addSkillCooldown(4,SkillData.TYPE_WIND);
                  if(this.attacker.isBattleBuffActive(BattleData.SKILL_234))
                  {
                     _loc13_ = Math.round(param1.maxHP * 0.08);
                     param1.updateHP(0 - _loc13_);
                     _loc2_.effect.damageHp = _loc13_;
                  }
                  break;
               case BattleData.SKILL_287:
                  _loc15_ = {
                     "type":BattleData.EFFECT_DECREASE_CRITICAL_CHANCE,
                     "duration":_loc8_.duration,
                     "amount":_loc8_.amount
                  };
                  _loc15_ = this.setDebuff(param1,_loc15_);
                  _loc2_.effect.resisted = _loc15_.resisted;
                  param1.addSkillCooldown(3,SkillData.TYPE_LIGHTNING);
                  if(this.attacker.isBattleBuffActive(BattleData.SKILL_285))
                  {
                     _loc4_ = Math.round(_loc4_ * 1.2);
                  }
                  break;
               case BattleData.SKILL_270:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  param1.addSkillCooldown(4,SkillData.TYPE_FIRE);
                  if(this.attacker.isBattleBuffActive(BattleData.SKILL_268))
                  {
                     _loc15_ = {
                        "type":BattleData.EFFECT_DAMAGE_REDUCTION,
                        "duration":5,
                        "amount":50
                     };
                     param1.setBattleDebuff(_loc15_);
                     _loc2_.effect.extraEffect = true;
                  }
                  break;
               case BattleData.SKILL_304:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  param1.addSkillCooldown(4,SkillData.TYPE_EARTH);
                  break;
               case BattleData.SKILL_307:
                  param1.setBattleBuff(_loc8_);
                  param1.clearAllDebuff();
                  break;
               case BattleData.SKILL_359:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  _loc14_ = Math.round(param1.maxCP * 0.75);
                  if(_loc14_ <= 0)
                  {
                     _loc14_ = 0;
                  }
                  param1.updateCP(0 - _loc14_,true,this.attacker);
                  _loc2_.effect.damageCp = _loc14_;
                  break;
               case BattleData.SKILL_336:
                  _loc14_ = Math.round(param1.cp * (_loc8_.amount / 100));
                  param1.updateCP(0 - _loc14_,true,this.attacker);
                  this.attacker.updateCP(_loc14_);
                  _loc2_.effect.damageCp = _loc14_;
                  _loc8_ = {
                     "type":BattleData.EFFECT_CHAOS,
                     "duration":_loc8_.duration
                  };
                  param1.setBattleDebuff(_loc8_);
                  break;
               case BattleData.EFFECT_PET_BURN:
               case BattleData.EFFECT_PET_WEAKEN:
               case BattleData.EFFECT_PET_WEAKEN_FIX_NUM:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_COOLDOWN_REDUCTION:
                  param1.reduceSkillCooldown(_loc8_.amount,BattleData.REDUCETYPE_SKILL);
                  break;
               case BattleData.EFFECT_WIND_PEACE:
               case BattleData.EFFECT_WIND_PEACE_2:
               case BattleData.EFFECT_WIND_PEACE_3:
               case BattleData.EFFECT_WIND_PEACE_4:
                  param1.setBattleBuff(_loc8_);
                  break;
               case BattleData.EFFECT_DRAIN_HP_CP:
                  _loc13_ = Math.round(param1.hp * (_loc8_.amount / 100));
                  _loc2_.effect.damageHp = _loc13_;
                  _loc14_ = Math.round(param1.cp * (_loc8_.amount / 100));
                  _loc2_.effect.damageCp = _loc14_;
                  this.attacker.updateHP(_loc13_);
                  this.attacker.updateCP(_loc14_);
                  param1.updateHP(0 - _loc13_);
                  param1.updateCP(0 - _loc14_,true,this.attacker);
                  break;
               case BattleData.EFFECT_COLLIDING_WAVE:
               case BattleData.EFFECT_REDUCE_HP_CP:
               case BattleData.EFFECT_CLEARBUFF_REDUCE_HP_CP:
                  _loc2_.effect = this.setDebuff(param1,_loc8_);
                  break;
               case BattleData.EFFECT_CLEARBUFF_STUN:
                  _loc15_ = {
                     "type":BattleData.EFFECT_STUN,
                     "duration":_loc8_.duration
                  };
                  _loc2_.effect = this.setDebuff(param1,_loc15_);
                  param1.clearBuff();
                  break;
               case BattleData.EFFECT_CLEARBUFF:
                  param1.clearBuff();
                  _loc15_ = {"type":BattleData.EFFECT_CLEARBUFF};
                  _loc2_.effect = this.setDebuff(param1,_loc15_);
                  break;
               case BattleData.EFFECT_BURN_CP_CLEAR_BUFF:
                  param1.clearBuff();
                  param1.clearAllDebuff();
                  _loc36_ = Math.ceil(Math.random() * 25);
                  _loc37_ = Math.round(param1.cp * ((int(_loc2_.effect.amount) - _loc36_) / 100));
                  _loc16_.defenderDamageCp = _loc37_;
                  break;
               case BattleData.EFFECT_BURN_CP_CLEAR_BUFF_WEAK:
                  _loc38_ = param1.cp * (15 + Math.floor(Math.random() * 21)) / 100;
                  _loc16_.defenderDamageCp = _loc38_;
                  if(!_loc2_.removedEffectList)
                  {
                     break;
                  }
                  for each(_loc39_ in _loc2_.removedEffectList)
                  {
                     if(param1.getData(DBCharacterData.ID) == _loc39_.targetId)
                     {
                        _loc40_ = _loc39_.type;
                        param1.removeBuff(_loc40_);
                        param1.removeDebuff(_loc40_);
                     }
                  }
                  break;
               case BattleData.EFFECT_BURN_CP:
                  _loc37_ = Math.round(param1.maxCP * (int(_loc2_.effect.amount) / 100));
                  _loc16_.defenderDamageCp = _loc37_;
                  break;
               case BattleData.EFFECT_DAMAGE_DELAY:
                  _loc8_.intmem1 = 0;
                  _loc8_.intmem2 = Math.floor(param1.maxHP * _loc8_.amount * 0.01);
                  param1.setBattleBuff(_loc8_);
                  _loc8_ = {
                     "type":BattleData.EFFECT_PET_DEBUFF_RESIST,
                     "duration":_loc8_.duration,
                     "amount":100
                  };
                  param1.setBattleBuff(_loc8_);
            }
         }
         if(_loc2_.dmg == null)
         {
            _loc2_.dmgArr.push(_loc16_);
            this.attacker.setBattleAction(_loc2_);
            return;
         }
         if(_loc4_ > 0)
         {
            return;
         }
         if(_loc2_.critical)
         {
            _loc4_ *= this.attacker.criticalBonus;
         }
         _loc18_ = 0;
         _loc19_ = 0;
         _loc20_ = Central.main.SKILL_DATA[_loc2_.skillId];
         _loc18_ = this.CalculateBloodlineDamagebonus(_loc2_,_loc8_,_loc20_,_loc4_);
         _loc4_ += _loc18_;
         _loc4_ = this.calcSenjutsuDamageBonus(_loc4_,this.attacker.getBattleBuff(),this.attacker.getBattleDebuff(),param1.getBattleBuff(),param1.getBattleDebuff());
         if(_loc18_ > 0 && param1.hp > 0 || _loc18_ < 0)
         {
            param1.updateHP(_loc18_);
         }
         _loc21_ = this.calculateSkillDamageReduction(_loc2_,_loc8_,_loc20_,_loc4_);
         _loc4_ += _loc21_;
         if(_loc21_ > 0)
         {
            param1.updateHP(_loc21_);
         }
         _loc19_ = this.CalculateBloodlineDamageConvert(_loc2_,_loc4_);
         _loc4_ += _loc19_;
         param1.updateHP(_loc19_);
         _loc22_ = ["wpn128","wpn142","wpn145","wpn288","wpn332","wpn292","wpn334","wpn300","wpn327","wpn183","wpn676","wpn126","wpn679","wpn820","wpn827","wpn828","wpn829","wpn830","wpn831","wpn832","wpn833",undefined,"wpn839","wpn840","wpn841","wpn844","wpn845","wpn846","wpn847","wpn848","wpn849","wpn850","wpn851",undefined,"wpn852","wpn853","wpn854","wpn855",undefined,"wpn862","wpn863","wpn865","wpn867","wpn869","wpn870","wpn871","wpn872","wpn873","wpn874","wpn875","wpn876","wpn877","wpn895","wpn896","wpn897","wpn899","wpn900","wpn901","wpn902","wpn907","wpn804","wpn915","wpn931","wpn930","wpn934","wpn776","wpn886","wpn885","wpn884","wpn953","wpn958","wpn959","wpn960","wpn961","wpn962","wpn963","wpn964","wpn965","wpn976","wpn978","wpn973","wpn974","wpn982","wpn985","wpn992","wpn997","wpn1018","wpn1016"];
         if(_loc22_.indexOf(this.attacker.getWeapon()) >= 0)
         {
            _loc41_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            _loc24_ = 0;
            while(_loc24_ < _loc41_.effect.length)
            {
               _loc23_ = _loc41_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_DAMAGE_BONUS_WEAPON_FIX_NUM:
                     _loc4_ -= this.updateDamageByHitNum(_loc2_,_loc23_.amount);
                     break;
                  case BattleData.EFFECT_ADD_DAMAGE_BONUS:
                     if(_loc2_.action == "weapon_attack")
                     {
                        _loc5_ = NumberUtil.getRandom();
                        if(_loc5_ <= _loc23_.chance / 100)
                        {
                           _loc4_ = Math.round(_loc4_ * (1 + _loc23_.amount / 100));
                        }
                     }
                     else
                     {
                        _loc4_ = Math.round(_loc4_ * (1 + _loc23_.amount / 100));
                     }
                     break;
                  case BattleData.EFFECT_REDUCE_HP_PRESENT:
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ <= _loc23_.chance / 100)
                     {
                        _loc4_ -= Math.round(this.defender.hp * (_loc23_.amount / 100));
                     }
                     break;
                  case BattleData.EFFECT_INSTANT_KILL_BELOW_HP:
                     _loc42_ = Number(_loc23_.amount);
                     if(_loc2_.action == "weapon_attack")
                     {
                        if(param1.hp / param1.maxHP < _loc42_ / 100)
                        {
                           _loc4_ -= param1.maxHP;
                           _loc2_.weapon_activated = true;
                        }
                     }
                     break;
                  case BattleData.EFFECT_REDUCE_TARGET_CP:
                     if(_loc2_.action == "weapon_attack")
                     {
                        _loc10_ = Math.round(param1.maxCP * (_loc23_.amount / 100));
                        if(_loc10_ <= 0)
                        {
                           _loc10_ = 0;
                        }
                        _loc16_.defenderDamageCp += _loc10_;
                     }
                     break;
                  case BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON_FIX_NUM:
                     if(_loc2_.critical)
                     {
                        _loc4_ -= _loc23_.amount;
                     }
               }
               _loc24_++;
            }
         }
         if(_loc22_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc43_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            _loc24_ = 0;
            while(_loc24_ < _loc43_.effect.length)
            {
               _loc23_ = _loc43_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_REDUCE_DAMAGE_BONUS:
                     _loc4_ += _loc23_.amount;
                     if(_loc4_ > 0)
                     {
                        _loc4_ = 0;
                     }
                     break;
                  case BattleData.EFFECT_ATTACKER_BLIND:
                     _loc8_ = {};
                     _loc8_.type = BattleData.EFFECT_BLIND;
                     _loc8_.duration = int(_loc23_.duration);
                     _loc8_.amount = int(_loc23_.amount);
                     _loc2_.attackerDebuff.push(_loc8_);
                     break;
                  case BattleData.EFFECT_WEAPON_MANA_SHIELD:
                     _loc9_ = Math.round(_loc4_ * (_loc23_.amount / 100));
                     _loc10_ = Math.round(Math.abs(_loc9_) / 2);
                     if(param1.cp >= _loc10_)
                     {
                        _loc16_.defenderDamageCp += _loc10_;
                     }
                     _loc4_ -= _loc9_;
                     break;
                  case BattleData.EFFECT_REDUCE_DAMAGE_BONUS_PRESENT:
                     _loc4_ = Math.round(_loc4_ * (1 - _loc23_.amount / 100));
                     break;
                  case BattleData.EFFECT_REDUCE_DAMAGE_AMOUNT:
                     _loc4_ = Math.round(_loc4_ * (_loc23_.amount / 100));
               }
               _loc24_++;
            }
         }
         _loc25_ = ["back1","back10","back278","back283","back9","back113","back247","back267","back264","back273","back286","back288","back7","back9","back11","back112","back243","back244","back287","back297","back298","back296","back302","back303","back304","back305","back306","back310","back311","back312","back318","back319","back320","back321","back322","back335","back336","back337","back338","back349","back324","back351","back353","back354","back355","back366","back372","back378","back294","back380","back387","back385","back384","back389","back396","back397","back401","back405","back406","back409","back420","back416","back417","back411","back422","back424","back427","back428","back434","back435","back436","back437","back458","back438","back441","back466","back463"];
         if(_loc25_.indexOf(this.attacker.getBackItem()) >= 0)
         {
            _loc44_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
            _loc24_ = 0;
            while(_loc24_ < _loc44_.effect.length)
            {
               _loc23_ = _loc44_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_ATTACKER_DAMAGE_BONUS:
                     _loc4_ = Math.round(_loc4_ * (1 + _loc23_.amount / 100));
                     break;
                  case BattleData.EFFECT_ATTACKER_CRITICAL_DAMAGE_BONUS:
                     if(_loc2_.critical)
                     {
                        _loc4_ *= 1 + _loc23_.amount / 100;
                     }
                     break;
                  case BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM:
                     _loc4_ -= this.updateDamageByHitNum(_loc2_,_loc23_.amount);
               }
               _loc24_++;
            }
         }
         if(_loc25_.indexOf(param1.getBackItem()) >= 0)
         {
            _loc45_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            _loc24_ = 0;
            while(_loc24_ < _loc45_.effect.length)
            {
               _loc23_ = _loc45_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_REDUCE_DAMAGE_AMOUNT:
                     _loc4_ -= Math.round(_loc4_ * (_loc23_.amount / 100));
                     break;
                  case BattleData.EFFECT_REDUCE_DAMAGE_BONUS:
                     _loc4_ += _loc23_.amount;
                     if(_loc4_ > 0)
                     {
                        _loc4_ = 0;
                     }
               }
               _loc24_++;
            }
         }
         _loc26_ = this.attacker.getBattleBuff();
         _loc27_ = this.attacker.getBattleDebuff();
         _loc28_ = param1.getBattleBuff();
         _loc29_ = param1.getBattleDebuff();
         for(_loc6_ in _loc26_)
         {
            if(!_loc26_[_loc6_])
            {
               continue;
            }
            if(int(_loc26_[_loc6_].duration) <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case BattleData.EFFECT_DAMAGE_BONUS:
               case BattleData.SKILL_369:
               case BattleData.SKILL_501:
               case BattleData.EFFECT_PUMPKIN_POWER:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM:
                  _loc4_ -= _loc26_[_loc6_].amount;
                  break;
               case BattleData.EFFECT_GATE_OPENING:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * 0.5);
                  break;
               case BattleData.EFFECT_FRENZY:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * 0.2);
                  break;
               case BattleData.EFFECT_BUNNY_FRENZY:
                  _loc4_ += _loc4_;
                  break;
               case BattleData.EFFECT_BATTLE_BUNNY_FRENZY:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * 0.25);
                  break;
               case BattleData.EFFECT_THUNDERSTORM_MODE:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_BERSERKER_MODE:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_AMONG_ROCKS:
                  if(int(_loc26_[_loc6_].duration) == 1)
                  {
                     _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  }
                  break;
               case BattleData.EFFECT_PET_DAMAGE_BONUS:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_CATALYTIC_MATTER:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_PET_LIGHTNING:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_ATTACK_MODE:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * 0.5);
                  break;
               case BattleData.EFFECT_DEFENCE_MODE:
                  _loc4_ += Math.round(Math.abs(_loc4_) * 0.5);
                  break;
               case BattleData.SKILL_310:
                  _loc4_ -= _loc26_[_loc6_].amount;
                  break;
               case BattleData.EFFECT_CRIT_CHANCE_DMG:
                  if(_loc2_.critical)
                  {
                     _loc4_ += Math.round(_loc4_ * _loc26_[_loc6_].amount / 100);
                  }
                  break;
               case BattleData.SKILL_2003:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_DAMAGE_BONUS_WEAPON:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc26_[_loc6_].amount / 100));
            }
         }
         for(_loc6_ in _loc27_)
         {
            if(_loc27_[_loc6_])
            {
               if(int(_loc27_[_loc6_].duration) > 0)
               {
                  switch(_loc6_)
                  {
                     case BattleData.EFFECT_DAMAGE_REDUCTION:
                        _loc4_ += Math.round(Math.abs(_loc4_) * (_loc27_[_loc6_].amount / 100));
                     case BattleData.EFFECT_FEAR_WEAKEN:
                        if(int(_loc27_[_loc6_].amount) > 0)
                        {
                           _loc4_ -= int(Math.round(_loc4_ * (int(_loc27_[_loc6_].amount) / 100)));
                        }
                        else
                        {
                           _loc4_ = int(Math.round(_loc4_ * 0.85));
                        }
                        break;
                     case BattleData.EFFECT_INTERNAL_INJURY_FEAR_WEAKEN:
                        if(int(_loc27_[_loc6_].amount) > 0)
                        {
                           _loc4_ -= int(Math.round(_loc4_ * (int(_loc27_[_loc6_].amount) / 100)));
                        }
                        else
                        {
                           _loc4_ = int(Math.round(_loc4_ * 0.5));
                        }
                        break;
                     case BattleData.EFFECT_PET_FEAR_WEAKEN:
                        _loc4_ = Math.round(_loc4_ * ((100 - _loc27_[_loc6_].amount) / 100));
                        break;
                     case BattleData.EFFECT_ECSTATIC_SOUND:
                        _loc4_ -= _loc4_ * (_loc27_[_loc6_].amount / 100);
                        break;
                     case BattleData.EFFECT_LIGHTING_BUNDLE:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_2:
                        _loc7_ = Math.round(this.attacker.maxCP * (8 / 100));
                        _loc2_.attackerDamageCp += _loc7_;
                        break;
                     case BattleData.EFFECT_LIGHTING_BUNDLE_3:
                     case BattleData.EFFECT_LIGHTING_BUNDLE_4:
                        _loc7_ = Math.round(this.attacker.maxCP * (9 / 100));
                        _loc2_.attackerDamageCp += _loc7_;
                        break;
                     case BattleData.EFFECT_DARK_CURSE:
                        _loc4_ = Math.round(_loc4_ * 0.9);
                        break;
                     case BattleData.EFFECT_LIGHT_IMPLUSE:
                        if(_loc2_.critical)
                        {
                           _loc4_ = Math.round(_loc4_ * 0.75);
                        }
                        break;
                     case BattleData.EFFECT_HAMSTRING:
                        if(_loc2_.critical)
                        {
                           _loc4_ = Math.round(_loc4_ / 1.5 * (1.5 - _loc27_[_loc6_].amount));
                        }
                        break;
                     case BattleData.EFFECT_PET_WEAKEN:
                        _loc4_ = Math.round(_loc4_ * (1 - int(_loc27_[_loc6_].amount) / 100));
                        break;
                     case BattleData.EFFECT_PET_WEAKEN_FIX_NUM:
                        _loc4_ += this.updateDamageByHitNum(_loc2_,_loc27_[_loc6_].amount);
                        if(_loc4_ > 0)
                        {
                           _loc4_ = 0;
                        }
                        break;
                     case BattleData.SKILL_311:
                        _loc7_ = int(_loc27_[_loc6_].amount);
                        _loc2_.attackerDamageCp += _loc7_;
                        break;
                     case BattleData.SKILL_342:
                        _loc4_ = Math.round(_loc4_ * (1 - int(_loc27_[_loc6_].amount) / 100));
                        break;
                     case BattleData.SKILL_359:
                        _loc4_ -= _loc4_ * (_loc27_[_loc6_].amount / 100);
                        break;
                     case BattleData.EFFECT_CLEARBUFF_DAMAGEREDUCTION:
                        _loc4_ += Math.round(Math.abs(_loc4_) * (_loc27_[_loc6_].amount / 100));
                  }
               }
            }
         }
         for(_loc6_ in _loc28_)
         {
            if(!_loc28_[_loc6_])
            {
               continue;
            }
            if(int(_loc28_[_loc6_].duration) <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case BattleData.EFFECT_DAMAGE_REDUCTION:
               case BattleData.EFFECT_PUMPKIN_POWER:
                  _loc4_ += Math.round(Math.abs(_loc4_) * (_loc28_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_FRENZY:
                  _loc4_ = Math.round(_loc4_ * 1.2);
                  break;
               case BattleData.EFFECT_BUNNY_FRENZY:
                  _loc4_ = Math.round(_loc4_ * 1.2);
                  break;
               case BattleData.EFFECT_BATTLE_BUNNY_FRENZY:
                  break;
               case BattleData.EFFECT_PET_DAMAGE_REDUCTION:
                  _loc4_ += Math.round(Math.abs(_loc4_) * (_loc28_[_loc6_].amount / 100));
                  break;
               case BattleData.EFFECT_PET_REFLECT_ATTACK:
                  _loc8_ = {
                     "type":BattleData.EFFECT_PET_BURN,
                     "duration":2,
                     "amount":int(_loc28_[_loc6_].amount)
                  };
                  _loc2_.attackerDebuff.push(_loc8_);
                  break;
               case BattleData.EFFECT_ATTACK_MODE:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * 0.5);
                  break;
               case BattleData.EFFECT_DEFENCE_MODE:
                  _loc4_ += Math.round(Math.abs(_loc4_) * 0.5);
                  break;
               case BattleData.SKILL_307:
                  _loc4_ = 0;
                  break;
               case BattleData.SKILL_285:
                  param1.reduceSkillCooldown(_loc28_[_loc6_].amount,BattleData.REDUCETYPE_SKILL,SkillData.TYPE_WIND);
                  break;
               case BattleData.SKILL_251:
                  _loc4_ = Math.round(_loc4_ * (100 - _loc28_[_loc6_].amount) / 100);
                  break;
               case BattleData.SKILL_335:
                  _loc11_ = int(_loc28_[_loc6_].amount) / 100;
                  _loc12_ = Math.round(Math.abs(_loc4_) * _loc11_);
                  _loc4_ += _loc12_;
                  _loc2_.attackerDamageHp += Math.abs(_loc12_);
                  break;
               case BattleData.SKILL_268:
                  _loc2_.attackerDamageCp += Math.round(this.attacker.cp * 0.1);
                  break;
               case BattleData.SKILL_268_2:
                  _loc2_.attackerDamageCp += Math.round(this.attacker.cp * 0.15);
                  break;
               case BattleData.EFFECT_PET_DAMAGE_TO_CP:
                  _loc7_ = Math.round(Math.abs(_loc4_) * (int(_loc28_[_loc6_].amount) / 100));
                  _loc16_.defenderRestoreCp += _loc7_;
            }
         }
         for(_loc6_ in _loc29_)
         {
            if(!_loc29_[_loc6_])
            {
               continue;
            }
            if(_loc29_[_loc6_].duration <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case BattleData.EFFECT_BLEEDING:
               case BattleData.EFFECT_PET_BLEEDING:
                  _loc4_ += int(Math.round(_loc4_ * Number(int(_loc29_[_loc6_].amount) / 100)));
                  break;
               case BattleData.EFFECT_BLEEDING_FIX_NUM:
                  Central.main.petExtraDmg = true;
                  Central.main.petExtraDmgAmount = int(_loc29_[_loc6_].amount);
                  _loc4_ -= this.updateDamageByHitNum(_loc2_,int(_loc29_[_loc6_].amount));
                  break;
               case BattleData.EFFECT_PET_FREEZE:
                  _loc4_ += Math.round(Math.abs(_loc4_) * 0.8);
                  break;
               case BattleData.EFFECT_BLOOD_DRINKER:
                  _loc2_.attackerRestoreHp += Math.round(int(_loc29_[_loc6_].amount) / 100 * _loc4_ * -1);
                  break;
               case BattleData.EFFECT_BERSERKER_MODE:
                  _loc4_ -= Math.round(Math.abs(_loc4_) * (_loc29_[_loc6_].amount / 100));
            }
         }
         if(param1.isBattleBuffActive(BattleData.EFFECT_GUARD))
         {
            _loc46_ = 0.5;
            _loc5_ = NumberUtil.getRandom();
            if(_loc5_ >= _loc46_)
            {
               _loc4_ = 0;
            }
         }
         if(param1.isBattleBuffActive(BattleData.EFFECT_COMPLETE_GUARD))
         {
            _loc4_ = 0;
         }
         if(param1.isBattleBuffActive(BattleData.EFFECT_ALL_CP_GUARD_RESIST))
         {
            _loc4_ = 0;
         }
         if(param1.isBattleDebuffActive(BattleData.EFFECT_PETRIFICATION))
         {
            _loc4_ = 0;
         }
         if(_loc2_.rebound == true)
         {
            _loc2_.reboundDamage = Math.round(int(_loc2_.reboundDamage) / 100 * Math.abs(_loc4_));
            _loc4_ += _loc2_.reboundDamage;
            _loc2_.reboundDamage = this.updateHP(this.attacker,0 - _loc2_.reboundDamage);
         }
         _loc6_ = BattleData.EFFECT_AMONG_ROCKS;
         if(param1.isBattleBuffActive(_loc6_))
         {
            if(_loc28_[_loc6_].duration == 2)
            {
               _loc4_ = 0;
            }
         }
         _loc6_ = BattleData.EFFECT_SERENE_MIND;
         if(param1.isBattleBuffActive(_loc6_))
         {
            _loc2_.attackerDamageHp += Math.abs(_loc4_);
            _loc4_ = 0;
         }
         _loc6_ = BattleData.EFFECT_SILVER_CHAIN_BUNDLE;
         if(this.attacker.isBattleDebuffActive(_loc6_))
         {
            if(int(_loc27_[_loc6_].amount) == 1)
            {
               _loc4_ = 0;
            }
         }
         _loc30_ = ["wpn329","wpn331","wpn367","wpn289","wpn905","wpn929","wpn933","wpn969","wpn981","wpn1015"];
         if(_loc30_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc47_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            _loc24_ = 0;
            while(_loc24_ < _loc47_.effect.length)
            {
               _loc23_ = _loc47_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_GUARD_BELOW_DAMAGE:
                     _loc5_ = NumberUtil.getRandom();
                     if(param1.hp / param1.maxHP < _loc23_.amount / 100 && _loc5_ <= _loc23_.chance / 100)
                     {
                        _loc4_ = 0;
                     }
                     break;
                  case BattleData.EFFECT_WEAPON_FULL_GUARD:
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ <= _loc23_.chance / 100)
                     {
                        _loc4_ = 0;
                     }
                     break;
                  case BattleData.EFFECT_RECIEVE_DAMAGE_CP:
                     _loc7_ = Math.round(Math.abs(_loc4_) * (_loc23_.amount / 100));
                     _loc16_.defenderRestoreCp += _loc7_;
               }
               _loc24_++;
            }
         }
         _loc31_ = ["back16","back277","back377","back383","back393","back418","back425","back440"];
         if(_loc31_.indexOf(param1.getBackItem()) >= 0)
         {
            _loc48_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            _loc24_ = 0;
            while(_loc24_ < _loc48_.effect.length)
            {
               _loc23_ = _loc48_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_CONVERT_FULLDMG_TO_HP:
                     _loc5_ = NumberUtil.getRandom();
                     if(_loc5_ <= _loc23_.chance / 100)
                     {
                        _loc16_.defenderRestoreHp += Math.abs(_loc4_);
                        _loc4_ = 0;
                     }
               }
               _loc24_++;
            }
         }
         _loc6_ = BattleData.EFFECT_ALL_CP_DRAIN_HP;
         if(param1.isBattleBuffActive(_loc6_))
         {
            _loc16_.defenderRestoreHp = Math.abs(_loc4_) * (int(_loc28_[_loc6_].amount) / 100);
            _loc4_ = 0;
         }
         _loc6_ = BattleData.EFFECT_MANA_SHIELD;
         if(param1.isBattleBuffActive(_loc6_))
         {
            _loc10_ = Math.round(Math.abs(_loc4_) / int(_loc28_[_loc6_].amount));
            if(param1.cp >= _loc10_)
            {
               _loc16_.defenderDamageCp += _loc10_;
               _loc4_ = 0;
            }
            else
            {
               _loc16_.defenderDamageCp = param1.cp;
               _loc4_ += Math.round((_loc10_ - param1.cp) * int(_loc28_[_loc6_].amount));
            }
         }
         _loc32_ = this.attacker.getClanEffect();
         if(_loc32_)
         {
            if(_loc32_[ClanData.CLAN_DAMAGE_BONUS])
            {
               _loc4_ += Math.round(_loc4_ * (int(_loc32_[ClanData.CLAN_DAMAGE_BONUS].amount) / 100));
            }
         }
         if(Central.mission.curMissionID == "msn135")
         {
            if(this.attacker.side == BattleData.SIDE_FRIENDLY)
            {
               _loc49_ = uint(param1.getSufferDamageModifier());
               _loc4_ = Math.round(_loc4_ * (_loc49_ / 100));
            }
            else
            {
               _loc50_ = uint(this.attacker.getDealDamageModifier());
               _loc4_ = Math.round(_loc4_ * (_loc50_ / 100));
            }
         }
         if(_loc2_.action == BattleData.ACTION_CLASS_SKILL)
         {
            switch(_loc2_.effect.type)
            {
               case BattleData.SKILL_2004:
                  _loc51_ = Math.round(this.attacker.getLevel() - 60);
                  if(_loc51_ < 0)
                  {
                     _loc51_ = 0;
                  }
                  _loc4_ = _loc52_ = Math.round(-((700 + _loc51_ * 64) * (param1.hp / param1.maxHP)));
                  _loc3_ = true;
            }
         }
         if(_loc2_.action == BattleData.ACTION_SKILL)
         {
            if(_loc2_.effect)
            {
               switch(_loc2_.effect.type)
               {
                  case BattleData.SKILL_345:
                     _loc4_ -= Math.round(param1.hp * (_loc2_.effect.amount / 100));
                     _loc3_ = true;
                     break;
                  case BattleData.SKILL_368:
                  case BattleData.SKILL_369:
                     _loc4_ -= Math.round(param1.maxHP * (_loc2_.effect.amount / 100));
                     _loc3_ = true;
               }
            }
         }
         for(_loc6_ in _loc28_)
         {
            if(!_loc28_[_loc6_])
            {
               continue;
            }
            if(int(_loc28_[_loc6_].duration) <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case BattleData.EFFECT_DAMAGE_DELAY:
                  _loc53_ = _loc28_[_loc6_].intmem1 + _loc28_[_loc6_].intmem2;
                  _loc54_ = _loc53_ < -_loc4_ ? int(-_loc53_) : _loc4_;
                  _loc55_ = _loc53_ < -_loc4_ ? int(_loc4_ + _loc53_) : 0;
                  _loc28_[_loc6_].intmem1 += _loc54_;
                  _loc4_ = _loc55_;
            }
         }
         for(_loc6_ in _loc26_)
         {
            if(!_loc26_[_loc6_])
            {
               continue;
            }
            if(int(_loc26_[_loc6_].duration) <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case BattleData.EFFECT_BLOOD_FEED:
                  _loc7_ = Math.round(Math.abs(_loc4_) * (int(_loc26_[_loc6_].amount) / 100));
                  _loc2_.attackerRestoreHp += _loc7_;
            }
         }
         for(_loc6_ in _loc28_)
         {
            if(!_loc29_[_loc6_])
            {
               continue;
            }
            if(int(_loc29_[_loc6_].duration) <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case BattleData.EFFECT_PET_DRAIN_HP_KEKKAI:
                  _loc7_ = Math.round(Math.abs(_loc4_) * (int(_loc29_[_loc6_].amount) / 100));
                  _loc2_.attackerRestoreHp += _loc7_;
            }
         }
         if(Central.battle.seal_enemy)
         {
            _loc4_ = -this.defender.maxHP;
         }
         if(Central.mission.curMissionID == "msn0" && (_loc2_.action == "weapon_attack" || _loc2_.action == "attack"))
         {
            _loc4_ = -this.defender.hp;
         }
         if(_loc3_)
         {
            param1.updateHP(_loc4_);
         }
         else
         {
            _loc4_ = this.updateHP(param1,_loc4_);
         }
         if(_loc2_.action == BattleData.ACTION_SKILL)
         {
            if(Central.battle.type == Central.battle.TYPE_NETWORK)
            {
               if(_loc20_.skill_hit_num != null)
               {
                  if(_loc20_.skill_hit_num > 0)
                  {
                     param1.updateHP(Math.round(_loc4_ * (_loc20_.skill_hit_num - 1)));
                  }
               }
            }
         }
         _loc33_ = ["back261","back293","back357","back375"];
         if(_loc33_.indexOf(param1.getBackItem()) >= 0)
         {
            _loc56_ = Central.main.BACK_ITEM_DATA.find(param1.getBackItem());
            _loc24_ = 0;
            while(_loc24_ < _loc56_.effect.length)
            {
               _loc23_ = _loc56_.effect[_loc24_];
               switch(_loc23_.type)
               {
                  case BattleData.EFFECT_RECIEVE_DAMAGE_CP:
                     if(_loc4_ < 0)
                     {
                        _loc16_.defenderRestoreCp += Math.round(Math.abs(_loc4_) * (_loc23_.amount / 100));
                     }
               }
               _loc24_++;
            }
         }
         if(_loc16_.defenderRestoreHp > 0)
         {
            _loc16_.defenderRestoreHp = this.updateHP(param1,_loc16_.defenderRestoreHp);
         }
         if(_loc16_.defenderRestoreCp > 0)
         {
            param1.updateCP(_loc16_.defenderRestoreCp);
         }
         if(_loc16_.defenderDamageCp > 0)
         {
            param1.updateCP(0 - _loc16_.defenderDamageCp,true,this.attacker);
         }
         this.processDrainHp(_loc2_,_loc4_);
         _loc16_.dmg = _loc4_;
         Central.battle.battleDamageLog = _loc4_;
         if(int(param1.getData(DBCharacterData.RANK)) >= 8)
         {
            this.calcDmgRestoreSp(_loc4_,param1);
         }
         _loc2_.dmgArr.push(_loc16_);
         this.attacker.setBattleAction(_loc2_);
      }
      
      public function calcDmgRestoreSp(param1:int, param2:*) : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         _loc3_ = NaN;
         _loc4_ = NaN;
         _loc5_ = NaN;
         _loc3_ = 0.3;
         _loc4_ = 0.4;
         _loc5_ = Math.random() < 0.5 ? _loc3_ : _loc4_;
         param2.updateSPstatus(SenjutsuData.SP_UPDATE_EXTRA,Math.abs(int(param1 * _loc5_)));
         if(param2.getData(DBCharacterData.ID) == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            Central.battle.updateSPButton();
            Central.battle.disableSPButton();
         }
      }
      
      public function calcSenjutsuRecoverSPBonus(param1:int, param2:Object, param3:Object, param4:Object, param5:Object, param6:String = "") : int
      {
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         _loc7_ = 0;
         _loc8_ = 0;
         _loc9_ = null;
         _loc10_ = null;
         _loc11_ = 0;
         _loc12_ = null;
         _loc7_ = param1;
         _loc8_ = 0;
         _loc12_ = ["back430"];
         if(_loc12_.indexOf(this.attacker.getBackItem()) >= 0)
         {
            _loc10_ = Central.main.BACK_ITEM_DATA.find(this.attacker.getBackItem());
            _loc11_ = 0;
            while(_loc11_ < _loc10_.effect.length)
            {
               _loc9_ = _loc10_.effect[_loc11_];
               switch(_loc9_.type)
               {
                  case BattleData.EFFECT_BACKITEM_RECOVER_TURN_SP:
                     if(param6 == SenjutsuData.STATUS_ROUND_START)
                     {
                        _loc8_ += int(this.attacker.maxSP * _loc9_.amount * 0.01);
                     }
               }
               _loc11_++;
            }
         }
         return _loc7_ + _loc8_;
      }
      
      public function calcSenjutsuDamageBonus(param1:int, param2:Object, param3:Object, param4:Object, param5:Object) : int
      {
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         _loc6_ = null;
         _loc7_ = 0;
         _loc8_ = 0;
         _loc9_ = null;
         _loc10_ = null;
         _loc11_ = 0;
         _loc12_ = null;
         _loc6_ = "";
         _loc7_ = param1;
         _loc8_ = 0;
         _loc12_ = ["wpn988"];
         if(_loc12_.indexOf(this.attacker.getWeapon()) >= 0)
         {
            _loc10_ = Central.main.WEAPON_DATA.find(this.attacker.getWeapon());
            _loc11_ = 0;
            while(_loc11_ < _loc10_.effect.length)
            {
               _loc9_ = _loc10_.effect[_loc11_];
               switch(_loc9_.type)
               {
                  case BattleData.EFFECT_WEAPON_SENJUTSU_DMG_BONUS:
                     if(this.attacker.getBattleAction().action == "senjutsu")
                     {
                        _loc8_ += int(param1 * _loc9_.amount * 0.01);
                     }
               }
               _loc11_++;
            }
         }
         for(_loc6_ in param2)
         {
            if(!param2[_loc6_])
            {
               continue;
            }
            if(int(param2[_loc6_].duration) <= 0)
            {
               continue;
            }
            switch(_loc6_)
            {
               case SenjutsuData.EFFECT_SENNIN_MODE:
                  _loc7_ += int(_loc7_ * param2[_loc6_].amount * 0.01);
            }
         }
         return _loc7_ + _loc8_;
      }
      
      public function calcSenjutsuDodgeBonus(param1:int, param2:Object, param3:Object, param4:Object, param5:Object) : int
      {
         var _loc6_:int = 0;
         return param1;
      }
      
      public function calcSenjutsuRecoverHPBonus(param1:int, param2:Object, param3:Object, param4:Object, param5:Object) : int
      {
         var _loc6_:int = 0;
         return param1;
      }
      
      public function calcSenjutsuRecoverCPBonus(param1:int, param2:Object, param3:Object, param4:Object, param5:Object) : int
      {
         var _loc6_:int = 0;
         return param1;
      }
      
      public function calcSenjutsuAgiBonus(param1:int, param2:Object, param3:Object, param4:Object, param5:Object) : int
      {
         var _loc6_:int = 0;
         return param1;
      }
      
      private function updateHP(param1:*, param2:int) : int
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc6_:Boolean = false;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = false;
         _loc3_ = param1.getBattleBuff();
         _loc5_ = param1.getBattleAction();
         _loc6_ = false;
         if(_loc5_)
         {
            if(_loc5_.action)
            {
               if(_loc5_.action != "item")
               {
                  _loc6_ = true;
               }
            }
         }
         if((Boolean(param1.isBattleDebuffActive(BloodlineData.EFFECT_INTERNAL_INJURY)) || Boolean(param1.isBattleDebuffActive(BattleData.EFFECT_INTERNAL_INJURY))) && _loc6_)
         {
            if(param2 > 0)
            {
               param2 = 0;
            }
         }
         if(Boolean(param1.isBattleDebuffActive(BattleData.EFFECT_DAMAGE_DELAY_INJURY)) && param2 > 0)
         {
            param2 = 0;
         }
         if(param1.isBattleDebuffActive(BattleData.SKILL_312))
         {
            if(param2 < 0)
            {
               param2 = 0;
            }
            else
            {
               param2 *= Math.round(int(param1.battleDebuff[BattleData.SKILL_312].amount) / 100);
            }
         }
         for(_loc4_ in _loc3_)
         {
            if(!_loc3_[_loc4_])
            {
               continue;
            }
            if(_loc3_[_loc4_].duration <= 0)
            {
               continue;
            }
            switch(_loc4_)
            {
               case BattleData.SKILL_268:
               case BattleData.SKILL_268_2:
                  if(param2 > 0)
                  {
                     param2 = Math.round(param2 * (100 + int(_loc3_[_loc4_].amount)) / 100);
                  }
                  break;
               case BattleData.EFFECT_DAMAGE_DELAY:
                  if(param2 < 0 && _loc3_[_loc4_].intmem1 + _loc3_[_loc4_].intmem2 > 0)
                  {
                     param2 = 0;
                  }
                  break;
               case BattleData.EFFECT_PET_PERSEVERANCE_MASTER:
                  if(param2 < 0 && Math.abs(param2) >= param1.hp)
                  {
                     if(Math.floor(param1.hp / param1.maxHP * 100) >= _loc3_[_loc4_].amount)
                     {
                        param2 = -(param1.hp - 1);
                     }
                  }
            }
         }
         if(param2 < 0)
         {
            param1.removeDebuff(BattleData.EFFECT_SLEEP);
         }
         param1.updateHP(param2);
         return param2;
      }
      
      private function setDebuff(param1:*, param2:Object) : Object
      {
         var _loc3_:uint = 0;
         var _loc5_:Array = null;
         var _loc6_:Boolean = false;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         _loc3_ = 0;
         var _loc4_:Number = NaN;
         _loc5_ = null;
         _loc6_ = false;
         _loc7_ = null;
         _loc8_ = null;
         _loc9_ = 0;
         _loc10_ = 0;
         if(param2.resisted == null || param2.resisted == false)
         {
            param2.resisted = false;
            if(param1.isStunResist() == true && param2.type == BattleData.EFFECT_STUN)
            {
               param2.resisted = true;
               return param2;
            }
         }
         _loc5_ = ["wpn286","wpn958","wpn959","wpn960","wpn961","wpn980","wpn990"];
         if(_loc5_.indexOf(param1.getWeapon()) >= 0)
         {
            _loc7_ = Central.main.WEAPON_DATA.find(param1.getWeapon());
            _loc3_ = 0;
            while(_loc3_ < _loc7_.effect.length)
            {
               _loc8_ = _loc7_.effect[_loc3_];
               switch(_loc8_.type)
               {
                  case BattleData.EFFECT_DEBUFF_RESTORE_HP_PRESENT:
                     _loc9_ = Math.round(param1.maxHP * (_loc8_.amount / 100));
                     _loc9_ = this.updateHP(param1,_loc9_);
                     param2.restoreHp = _loc9_;
                     break;
                  case BattleData.EFFECT_DEBUFF_RESTORE_CP_PRESENT:
                     _loc10_ = Math.round(param1.maxCP * (_loc8_.amount / 100));
                     param1.updateCP(_loc10_);
                     param2.restoreCp = _loc10_;
               }
               _loc3_++;
            }
         }
         _loc6_ = true;
         _loc6_ = Boolean(param1.setBattleDebuff(param2));
         if(_loc6_ == false)
         {
            param2.resisted = true;
         }
         return param2;
      }
      
      private function setBuff(param1:*, param2:Object) : Object
      {
         param1.setBattleBuff(param2);
         return param2;
      }
      
      private function getPetMasterById(param1:uint) : *
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         _loc2_ = 0;
         _loc2_ = 0;
         while(_loc2_ < this.characterArr.length)
         {
            if(this.characterArr[_loc2_].pet != null)
            {
               if(this.characterArr[_loc2_].pet.getCharacterId() == param1)
               {
                  return this.characterArr[_loc2_];
               }
            }
            _loc2_++;
         }
      }
      
      private function calcSkillDamage(param1:*, param2:Object) : uint
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         _loc3_ = 0;
         _loc4_ = 0;
         _loc5_ = null;
         _loc6_ = NaN;
         _loc7_ = NaN;
         _loc8_ = NaN;
         _loc9_ = NaN;
         _loc10_ = NaN;
         _loc11_ = NaN;
         _loc12_ = NaN;
         _loc13_ = 0;
         _loc14_ = 0;
         _loc4_ = int(param2.damage);
         _loc5_ = param1.getBattleBuff();
         switch(param2.type)
         {
            case "fire":
               _loc3_ = int(param1.getData(DBCharacterData.FIRE));
               break;
            case "wind":
               _loc3_ = int(param1.getData(DBCharacterData.WIND));
               break;
            case "water":
               _loc3_ = int(param1.getData(DBCharacterData.WATER));
               break;
            case "lightning":
               _loc3_ = int(param1.getData(DBCharacterData.LIGHTNING));
               break;
            case "earth":
               _loc3_ = int(param1.getData(DBCharacterData.EARTH));
               break;
            default:
               _loc3_ = 0;
         }
         _loc6_ = 1 * 1 * _loc4_ * (_loc3_ / 100);
         _loc8_ = _loc4_ * (_loc3_ * 0.01);
         _loc9_ = Math.random();
         _loc10_ = _loc4_ * (_loc3_ * 0.01);
         var _loc15_:int = _loc7_;
         _loc11_ = _loc4_ * (_loc3_ * 1 / 100);
         var _loc16_:Boolean = Boolean(_loc7_);
         _loc12_ = _loc4_ * (_loc3_ / 100);
         if(_loc9_ <= 0.2)
         {
            _loc7_ = 1 * (_loc6_ == _loc8_ ? _loc6_ : _loc4_ * (_loc3_ * 1 / 100));
         }
         else if(_loc9_ <= 0.4)
         {
            _loc7_ = _loc8_ == _loc10_ ? _loc8_ : 1 * _loc4_ * (_loc3_ / 100);
         }
         else if(_loc9_ <= 0.6)
         {
            _loc7_ = _loc10_ == _loc11_ ? _loc10_ : _loc4_ * (_loc3_ / 100);
         }
         else if(_loc9_ <= 0.8)
         {
            _loc7_ = _loc11_ == _loc12_ ? _loc11_ : 1 * _loc4_ * (_loc3_ / 100);
         }
         else
         {
            _loc7_ = _loc12_ == _loc6_ ? _loc12_ : 1 * _loc4_ * (_loc3_ / 100);
         }
         _loc13_ = Math.round(_loc4_ * (int(param1.getData(DBCharacterData.FIRE)) * 4 / 1000));
         _loc14_ = 0;
         if(_loc5_[BattleData.EFFECT_COMBUSTION])
         {
            if(_loc5_[BattleData.EFFECT_COMBUSTION].duration > 0)
            {
               _loc14_ = Math.round(_loc4_ * 0.3);
            }
         }
         _loc4_ += Math.round(1 * _loc4_ * (_loc3_ * 0.01)) + _loc13_ + _loc14_;
         return Formula.randomizeValue(_loc4_);
      }
      
      private function randomTarget() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         _loc1_ = null;
         _loc2_ = 0;
         Out.debug(this,"randomTarget");
         _loc1_ = [];
         _loc2_ = 0;
         while(_loc2_ < this.characterArr.length)
         {
            if(this.characterArr[_loc2_].side != this.attacker.side && this.characterArr[_loc2_].hp > 0)
            {
               _loc1_.push(this.characterArr[_loc2_]);
            }
            _loc2_++;
         }
         this.defender = _loc1_[NumberUtil.randomInt(0,_loc1_.length - 1)];
      }
      
      private function checkResurrection() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         _loc1_ = null;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc1_ = this.attacker.getBattleAction();
         _loc1_.resurrectionObj = {};
         _loc4_ = 0;
         _loc5_ = 0;
         _loc2_ = 0;
         while(_loc2_ < this.characterArr.length)
         {
            if(this.characterArr[_loc2_].hp <= 0)
            {
               _loc3_ = this.characterArr[_loc2_].checkBloodlineresurrection();
               _loc4_ = int(_loc3_.HPRec);
               _loc5_ = int(_loc3_.CPRec);
               if(_loc4_ > 0)
               {
                  this.characterArr[_loc2_].updateHP(_loc4_);
                  this.characterArr[_loc2_].updateCP(_loc5_);
                  this.characterArr[_loc2_].setActiveBuff({});
                  this.characterArr[_loc2_].setActiveDebuff({});
                  _loc5_ = int(this.characterArr[_loc2_].getData(DBCharacterData.CP));
                  _loc1_.resurrectionObj[this.characterArr[_loc2_].getCharacterId()] = {
                     "hp":_loc4_,
                     "cp":_loc5_
                  };
               }
            }
            _loc2_++;
         }
         this.attacker.setBattleAction(_loc1_);
      }
      
      public function reactiveBufforDebuffTarget(param1:Object) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Array = null;
         var _loc8_:Number = NaN;
         var _loc9_:Array = null;
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc12_:Array = null;
         var _loc13_:Object = null;
         var _loc14_:Array = null;
         var _loc15_:Array = null;
         var _loc16_:Array = null;
         var _loc17_:Object = null;
         var _loc18_:int = 0;
         var _loc19_:Object = null;
         var _loc20_:Number = NaN;
         var _loc21_:Boolean = false;
         var _loc22_:Array = null;
         var _loc23_:Object = null;
         var _loc24_:int = 0;
         var _loc25_:int = 0;
         _loc2_ = null;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = NaN;
         _loc9_ = null;
         _loc10_ = null;
         _loc11_ = null;
         _loc12_ = null;
         _loc13_ = null;
         _loc14_ = null;
         _loc15_ = null;
         _loc16_ = null;
         _loc17_ = null;
         _loc18_ = 0;
         _loc19_ = null;
         _loc20_ = NaN;
         _loc21_ = false;
         _loc22_ = null;
         _loc23_ = null;
         _loc24_ = 0;
         _loc25_ = 0;
         _loc2_ = this.attacker.getBattleBuff();
         var _loc26_:Object = this.attacker.getBattleDebuff();
         _loc3_ = this.defender.getBattleBuff();
         var _loc27_:Object = this.defender.getBattleDebuff();
         _loc5_ = "";
         _loc6_ = "";
         _loc7_ = [];
         _loc9_ = [];
         _loc10_ = "";
         _loc11_ = "";
         _loc12_ = [];
         var _loc28_:Array = null;
         _loc13_ = {};
         var _loc29_:int = 0;
         var _loc30_:int = 0;
         _loc14_ = [];
         _loc15_ = [];
         _loc16_ = [BattleData.EFFECT_HEAL];
         _loc17_ = {};
         for(_loc4_ in _loc2_)
         {
            _loc7_ = [];
            _loc5_ = "";
            _loc6_ = "";
            _loc9_ = [];
            _loc10_ = "";
            _loc12_ = [];
            _loc11_ = "";
            _loc19_ = {};
            if(!_loc2_[_loc4_])
            {
               continue;
            }
            if(_loc2_[_loc4_].duration <= 0)
            {
               continue;
            }
            _loc7_ = _loc4_.split(".");
            if(_loc7_)
            {
               _loc5_ = _loc7_[0];
               _loc6_ = _loc7_[1];
            }
            if(!(Boolean(_loc5_) && Boolean(_loc2_[_loc4_].chancetoeffect) && _loc2_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc8_ = NumberUtil.getRandom();
            _loc20_ = 0;
            if(String(_loc6_).indexOf("skill1034") >= 0)
            {
               _loc20_ = this.GetShadowCaptureBonus();
            }
            if(_loc8_ > (_loc2_[_loc4_].chancetoeffect + _loc20_) / 100)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER:
                  _loc10_ = _loc2_[_loc4_].requirement;
                  _loc9_ = _loc10_.split("|");
                  _loc19_ = null;
                  _loc19_ = {};
                  _loc19_.type = _loc9_[0];
                  _loc19_.duration = int(_loc9_[1]) + 0;
                  _loc19_.target = int(_loc9_[2]) + 0;
                  _loc19_.amount = int(_loc9_[3]) + 0;
                  _loc19_.chancetohit = int(_loc9_[4]) + 0;
                  _loc19_.chancetoeffect = int(_loc9_[5]) + 0;
                  _loc19_.requirement = _loc9_[6];
                  _loc11_ = "";
                  if(_loc9_[7])
                  {
                     _loc11_ = _loc9_[7];
                  }
                  if(_loc11_.length > 2)
                  {
                     _loc12_ = _loc11_.split(",");
                     _loc13_ = Central.main.SKILL_DATA[param1.skillId];
                     if((Boolean(_loc13_)) && Boolean(_loc13_.type) && param1.action == BattleData.ACTION_SKILL)
                     {
                        if(_loc12_.indexOf(_loc13_.type) >= 0)
                        {
                           if(_loc13_.damage > 0)
                           {
                              if(_loc16_.indexOf(_loc13_.effect.type) < 0)
                              {
                                 _loc17_ = {};
                                 _loc17_ = {
                                    "Effect":_loc19_,
                                    "BLSkillID":_loc6_,
                                    "charId":this.defender.getCharacterId()
                                 };
                                 _loc14_.push(_loc17_);
                                 this.defender.setBattleDebuff(_loc19_);
                              }
                           }
                           else if(this.defender == this.attacker && _loc19_.target == BloodlineData.TARGET_SELF)
                           {
                              _loc17_ = {};
                              _loc17_ = {
                                 "Effect":_loc19_,
                                 "BLSkillID":_loc6_,
                                 "charId":this.defender.getCharacterId()
                              };
                              _loc14_.push(_loc17_);
                              this.defender.setBattleDebuff(_loc19_);
                           }
                        }
                     }
                  }
                  else if(param1.action == BattleData.ACTION_SKILL || param1.action == "weapon_attack" || param1.action == "bloodline" || param1.action == "attack")
                  {
                     _loc21_ = false;
                     _loc22_ = param1.dmgArr;
                     if(_loc22_)
                     {
                        _loc18_ = 0;
                        while(_loc18_ < _loc22_.length)
                        {
                           if(_loc22_[_loc18_].dmg)
                           {
                              if(_loc22_[_loc18_].dmg != 0)
                              {
                                 _loc21_ = true;
                              }
                           }
                           _loc18_++;
                        }
                     }
                     if(_loc21_ == true)
                     {
                        _loc17_ = {};
                        _loc17_ = {
                           "Effect":_loc19_,
                           "BLSkillID":_loc6_,
                           "charId":this.defender.getCharacterId()
                        };
                        _loc14_.push(_loc17_);
                        this.defender.setBattleDebuff(_loc19_);
                     }
                  }
            }
         }
         for(_loc4_ in _loc3_)
         {
            _loc7_ = [];
            _loc5_ = "";
            _loc6_ = "";
            _loc9_ = [];
            _loc10_ = "";
            _loc12_ = [];
            _loc11_ = "";
            if(!_loc3_[_loc4_])
            {
               continue;
            }
            if(_loc3_[_loc4_].duration <= 0)
            {
               continue;
            }
            _loc7_ = _loc4_.split(".");
            if(_loc7_)
            {
               _loc5_ = _loc7_[0];
               _loc6_ = _loc7_[1];
            }
            if(!(Boolean(_loc5_) && Boolean(_loc3_[_loc4_].chancetoeffect) && _loc3_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc8_ = NumberUtil.getRandom();
            if(_loc8_ > _loc3_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER:
                  _loc10_ = _loc3_[_loc4_].requirement;
                  _loc9_ = _loc10_.split("|");
                  _loc19_ = null;
                  _loc19_ = {};
                  _loc19_.type = _loc9_[0];
                  _loc19_.duration = int(_loc9_[1]) + 0;
                  _loc19_.target = int(_loc9_[2]) + 0;
                  _loc19_.amount = int(_loc9_[3]) + 0;
                  _loc19_.chancetohit = int(_loc9_[4]) + 0;
                  _loc19_.chancetoeffect = int(_loc9_[5]) + 0;
                  _loc19_.requirement = _loc9_[6];
                  _loc11_ = "";
                  if(_loc9_[7])
                  {
                     _loc11_ = _loc9_[7];
                  }
                  if(_loc11_.length > 2)
                  {
                     _loc12_ = _loc11_.split(",");
                     _loc13_ = Central.main.SKILL_DATA[param1.skillId];
                     if((Boolean(_loc13_)) && Boolean(_loc13_.type) && param1.action == BattleData.ACTION_SKILL)
                     {
                        if(_loc12_.indexOf(_loc13_.type) >= 0 && _loc13_.damage > 0)
                        {
                           _loc17_ = {};
                           _loc17_ = {
                              "Effect":_loc19_,
                              "BLSkillID":_loc6_,
                              "charId":this.defender.getCharacterId()
                           };
                           _loc15_.push(_loc17_);
                           this.attacker.setBattleDebuff(_loc19_);
                        }
                     }
                  }
                  else if(param1.action == BattleData.ACTION_SKILL || param1.action == "weapon_attack" || param1.action == "bloodline" || param1.action == "attack")
                  {
                     _loc17_ = {};
                     _loc17_ = {
                        "Effect":_loc19_,
                        "BLSkillID":_loc6_,
                        "charId":this.defender.getCharacterId()
                     };
                     _loc15_.push(_loc17_);
                     this.attacker.setBattleDebuff(_loc19_);
                  }
            }
         }
         param1.EFFECT_REACTIVE_DEBUFF_DEFENDER = _loc14_;
         param1.EFFECT_REACTIVE_DEBUFF_ATTACKER = _loc15_;
         _loc18_ = 0;
         while(_loc18_ < _loc14_.length)
         {
            if(_loc14_[_loc18_].Effect.type == BloodlineData.EFFECT_UPDATE_HP_CP)
            {
               _loc23_ = _loc14_[_loc18_].Effect;
               _loc24_ = 0;
               if(_loc23_.target == BloodlineData.TARGET_SELF)
               {
                  _loc24_ = Math.round(this.attacker.maxHP * (_loc23_.amount / 100));
                  _loc24_ = this.applySkill268HpEffect(_loc24_);
                  this.attacker.updateHP(_loc24_);
                  if(_loc24_ > 0)
                  {
                     param1.bl_attackerRestoreHp = _loc24_;
                  }
                  else if(_loc24_ < 0)
                  {
                     param1.bl_attackerDamageHp = _loc24_;
                  }
               }
               else if(_loc23_.target == BloodlineData.TARGET_ENEMY)
               {
                  _loc24_ = Math.round(this.defender.maxHP * (_loc23_.amount / 100));
                  _loc24_ = this.applySkill268HpEffect(_loc24_);
                  this.defender.updateHP(_loc24_);
                  if(_loc24_ > 0)
                  {
                     param1.bl_defenderRestoreHp = _loc24_;
                  }
                  else if(_loc24_ < 0)
                  {
                     param1.bl_defenderDamageHp = _loc24_;
                  }
               }
               _loc25_ = 0;
               if(_loc23_.target == BloodlineData.TARGET_SELF)
               {
                  _loc25_ = Math.round(this.attacker.maxCP * (_loc23_.amount / 100));
                  this.attacker.updateCP(_loc25_);
                  if(_loc25_ > 0)
                  {
                     param1.bl_attackerRestoreCp = _loc25_;
                  }
                  else if(_loc25_ < 0)
                  {
                     param1.bl_attackerDamageCp = _loc25_;
                  }
               }
               else if(_loc23_.target == BloodlineData.TARGET_ENEMY)
               {
                  _loc25_ = Math.round(this.defender.maxCP * (_loc23_.amount / 100));
                  this.defender.updateCP(_loc25_,true,this.attacker);
                  if(_loc25_ > 0)
                  {
                     param1.bl_defenderRestoreCp = _loc25_;
                  }
                  else if(_loc25_ < 0)
                  {
                     param1.bl_defenderDamageCp = _loc25_;
                  }
               }
            }
            _loc18_++;
         }
         return param1;
      }
      
      public function applySkill268HpEffect(param1:int) : int
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         _loc2_ = null;
         _loc3_ = null;
         _loc2_ = this.attacker.getBattleBuff();
         for(_loc3_ in _loc2_)
         {
            if(!_loc2_[_loc3_])
            {
               continue;
            }
            if(_loc2_[_loc3_].duration <= 0)
            {
               continue;
            }
            switch(_loc3_)
            {
               case BattleData.SKILL_268:
               case BattleData.SKILL_268_2:
                  param1 = param1 * (100 + _loc2_[_loc3_].amount) / 100;
            }
         }
         return param1;
      }
      
      private function GetShadowCaptureBonus() : Number
      {
         var _loc1_:Array = null;
         var _loc2_:Number = NaN;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         _loc1_ = null;
         _loc2_ = NaN;
         _loc3_ = 0;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc1_ = this.attacker.getData(DBCharacterData.BLOODLINE_SKILL);
         _loc2_ = 0;
         _loc3_ = 0;
         for(; _loc3_ < _loc1_.length; _loc3_++)
         {
            _loc4_ = int(_loc1_[_loc3_].skill_id);
            _loc5_ = int(_loc1_[_loc3_].level);
            if(String(_loc4_) == "1011")
            {
               switch(String(_loc5_))
               {
                  case "1":
                     _loc2_ += 1;
                     break;
                  case "2":
                     _loc2_ += 1.5;
                     break;
                  case "3":
                     _loc2_ += 2;
                     break;
                  case "4":
                     _loc2_ += 3;
                     break;
                  case "5":
                     _loc2_ += 4;
                     break;
                  case "6":
                     _loc2_ += 5;
                     break;
                  case "7":
                     _loc2_ += 6;
                     break;
                  case "8":
                     _loc2_ += 7;
                     break;
                  case "9":
                     _loc2_ += 8.5;
                     break;
                  case "10":
                     _loc2_ += 10;
               }
            }
            if(String(_loc4_) != "1012")
            {
               continue;
            }
            switch(String(_loc5_))
            {
               case "1":
                  _loc2_ += 1;
                  break;
               case "2":
                  _loc2_ += 2;
                  break;
               case "3":
                  _loc2_ += 2;
                  break;
               case "4":
                  _loc2_ += 3;
                  break;
               case "5":
                  _loc2_ += 4.2;
                  break;
               case "6":
                  _loc2_ += 5.6;
                  break;
               case "7":
                  _loc2_ += 6;
                  break;
               case "8":
                  _loc2_ += 7;
                  break;
               case "9":
                  _loc2_ += 8.5;
                  break;
               case "10":
                  _loc2_ += 10;
            }
         }
         return _loc2_;
      }
      
      public function processDrainHp(param1:Object, param2:int) : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         _loc3_ = null;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = 0;
         var _loc9_:Object = null;
         _loc3_ = this.getBloodlineEffectArr(param1.effect);
         _loc4_ = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc6_ = _loc3_[_loc5_];
            _loc7_ = _loc3_[_loc5_].type;
            switch(_loc7_)
            {
               case BloodlineData.EFFECT_DRAIN_HP:
                  _loc8_ = 0;
                  if(_loc6_.target == BloodlineData.TARGET_SELF)
                  {
                     _loc8_ = Math.round(Math.abs(param2) * (_loc6_.amount / 100));
                     _loc8_ = this.applySkill268HpEffect(_loc8_);
                     this.attacker.updateHP(_loc8_);
                     if(_loc8_ > 0)
                     {
                        param1.bl_attackerRestoreHp = _loc8_;
                     }
                     else if(_loc4_ < 0)
                     {
                        param1.bl_attackerDamageHp = _loc8_;
                     }
                  }
                  else if(_loc6_.target == BloodlineData.TARGET_ENEMY)
                  {
                     _loc8_ = Math.round(Math.abs(param2) * (_loc6_.amount / 100));
                     _loc9_ = this.defender.getBattleBuff();
                     _loc8_ = this.applySkill268HpEffect(_loc8_);
                     this.defender.updateHP(_loc8_);
                     if(_loc8_ > 0)
                     {
                        param1.bl_defenderRestoreHp = _loc8_;
                     }
                     else if(_loc4_ < 0)
                     {
                        param1.bl_defenderDamageHp = _loc8_;
                     }
                  }
            }
            _loc5_++;
         }
      }
      
      public function SetBloodlineInstantEffect(param1:Object, param2:String, param3:Object = null) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:uint = 0;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc13_:Array = null;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = null;
         _loc8_ = 0;
         _loc9_ = 0;
         _loc10_ = 0;
         var _loc11_:Object = null;
         var _loc12_:String = null;
         _loc13_ = null;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = "";
         _loc8_ = 0;
         var _loc14_:Object = null;
         switch(param1.type)
         {
            case BloodlineData.EFFECT_CLEAR_BUFF:
               if(param1.target == BloodlineData.TARGET_SELF)
               {
                  this.attacker.clearBuff();
               }
               else if(param1.target == BloodlineData.TARGET_ENEMY)
               {
                  this.defender.clearBuff();
               }
               break;
            case BloodlineData.EFFECT_UPDATE_CP:
               _loc9_ = 0;
               if(param1.target == BloodlineData.TARGET_SELF)
               {
                  _loc9_ = Math.round(this.attacker.maxCP * (param1.amount / 100));
                  this.attacker.updateCP(_loc9_);
                  if(_loc9_ > 0)
                  {
                     param3.bl_attackerRestoreCp = _loc9_;
                  }
                  else if(_loc9_ < 0)
                  {
                     param3.bl_attackerDamageCp = _loc9_;
                  }
               }
               else if(param1.target == BloodlineData.TARGET_ENEMY)
               {
                  _loc9_ = Math.round(this.defender.maxCP * (param1.amount / 100));
                  this.defender.updateCP(_loc9_,true,this.attacker);
                  if(_loc9_ > 0)
                  {
                     param3.bl_defenderRestoreCp = _loc9_;
                  }
                  else if(_loc9_ < 0)
                  {
                     param3.bl_defenderDamageCp = _loc9_;
                  }
               }
               break;
            case BloodlineData.EFFECT_UPDATE_HP:
               _loc10_ = 0;
               if(param1.target == BloodlineData.TARGET_SELF)
               {
                  _loc10_ = Math.round(this.attacker.maxHP * (param1.amount / 100));
                  _loc11_ = this.attacker.getBattleBuff();
                  _loc10_ = this.applySkill268HpEffect(_loc10_);
                  this.attacker.updateHP(_loc10_);
                  if(_loc10_ > 0)
                  {
                     param3.bl_attackerRestoreHp = _loc10_;
                  }
                  else if(_loc10_ < 0)
                  {
                     param3.bl_attackerDamageHp = _loc10_;
                  }
               }
               else if(param1.target == BloodlineData.TARGET_ENEMY)
               {
                  _loc10_ = Math.round(this.defender.maxHP * (param1.amount / 100));
                  _loc14_ = this.defender.getBattleBuff();
                  _loc10_ = this.applySkill268HpEffect(_loc10_);
                  this.defender.updateHP(_loc10_);
                  if(_loc10_ > 0)
                  {
                     param3.bl_defenderRestoreHp = _loc10_;
                  }
                  else if(_loc10_ < 0)
                  {
                     param3.bl_defenderDamageHp = _loc10_;
                  }
               }
               break;
            case BloodlineData.EFFECT_MODIFY_COOLDOWN:
               if(param1.target == BloodlineData.TARGET_SELF)
               {
                  _loc5_ = int(param1.amount);
                  _loc4_ = this.attacker.getData(DBCharacterData.SKILLS);
                  _loc6_ = uint(param3.AttackerRandomSkillSlot);
                  if(_loc6_ != 999)
                  {
                     _loc7_ = _loc4_[_loc6_];
                     _loc8_ = int(this.attacker.getBattleSkillCooldown(_loc7_));
                     _loc8_ = _loc8_ + _loc5_;
                     if(_loc8_ <= 0)
                     {
                        _loc8_ = 0;
                     }
                     this.attacker.battleSkillCooldown[_loc7_] = _loc8_;
                  }
               }
               else if(param1.target == BloodlineData.TARGET_ENEMY)
               {
                  _loc5_ = int(param1.amount);
                  _loc13_ = this.defender.getData(DBCharacterData.SKILLS);
                  _loc6_ = uint(param3.DefenderRandomSkillSlot);
                  if(_loc6_ != 999)
                  {
                     _loc7_ = _loc13_[_loc6_];
                     _loc8_ = int(this.defender.getBattleSkillCooldown(_loc7_));
                     _loc8_ = _loc8_ + _loc5_;
                     if(_loc8_ <= 0)
                     {
                        _loc8_ = 0;
                     }
                     this.defender.battleSkillCooldown[_loc7_] = _loc8_;
                  }
               }
         }
      }
      
      public function SetSenjutsuInstantEffect(param1:Object, param2:String, param3:Object = null) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc6_ = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:uint = 0;
         var _loc10_:String = "";
         var _loc11_:int = 0;
         var _loc12_:Object = null;
         _loc4_ = 0;
         _loc5_ = 0;
         var _loc13_:int = 0;
         switch(param1.type)
         {
            case BattleData.EFFECT_SENJUTSU_RECOVER_HP_CP:
               _loc6_ = 0;
               if(this.attacker.isBattleBuffActive(SenjutsuData.EFFECT_SENNIN_MODE))
               {
                  _loc6_ = 15;
               }
               _loc5_ += int(this.attacker.maxHP * (param1.amount + _loc6_) * 0.01);
               _loc4_ += int(this.attacker.maxCP * (param1.amount + _loc6_) * 0.01);
               this.attacker.updateHP(_loc5_);
               this.attacker.updateCP(_loc4_);
               param3.sen_attackerRestoreHp += _loc5_;
               param3.sen_attackerRestoreCp += _loc4_;
         }
      }
      
      public function SetBloodlineBuffOrDebuffEffect(param1:Object, param2:String) : void
      {
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = null;
         _loc9_ = null;
         _loc10_ = null;
         _loc11_ = 0;
         _loc3_ = Central.battle.enemyArr;
         _loc4_ = Central.battle.partyArr;
         _loc5_ = [];
         _loc5_ = BloodlineData.NOT_STACK_ARRAY;
         if(_loc5_.indexOf(param1.type) < 0)
         {
            if(param1.type == BloodlineData.EFFECT_REACTIVE_DEBUFF_ATTACKER || param1.type == BloodlineData.EFFECT_REACTIVE_DEBUFF_DEFENDER)
            {
               param1.type = param1.type + "." + param2 + param1.requirement;
            }
            else
            {
               param1.type = param1.type + "." + param2;
            }
         }
         if(param2 == "skill1011")
         {
            _loc6_ = this.defender.getBattleDebuff();
            _loc8_ = "";
            _loc9_ = [];
            for(_loc7_ in _loc6_)
            {
               _loc9_ = [];
               _loc8_ = "";
               if(!_loc6_[_loc7_])
               {
                  continue;
               }
               if(_loc6_[_loc7_].duration <= 0)
               {
                  continue;
               }
               _loc9_ = _loc7_.split(".");
               if(_loc9_)
               {
                  _loc8_ = _loc9_[0];
               }
               if(!_loc8_)
               {
                  continue;
               }
               switch(_loc8_)
               {
                  case BloodlineData.EFFECT_CAPTURE:
                     param1.amount *= 3;
               }
            }
         }
         var _loc12_:int = 0;
         switch(int(param1.target))
         {
            case BloodlineData.TARGET_SELF:
               this.attacker.setBattleBuff(param1);
               break;
            case BloodlineData.TARGET_ENEMY:
               this.defender.setBattleDebuff(param1);
               break;
            case BloodlineData.TARGET_ARRACKER_DEBUFF:
               this.attacker.setBattleDebuff(param1);
               break;
            case BloodlineData.TARGET_MAIN_CHARACTER_BUFF:
               if(param1.type != BloodlineData.EFFECT_MAX_HP && param1.type != BloodlineData.EFFECT_MAX_CP && param1.type != BloodlineData.EFFECT_SPEED)
               {
                  Central.main.getMainChar().setBattleBuff(param1);
               }
               break;
            case BloodlineData.TARGET_SELF_AND_ENEMY_DEBUFF:
               this.defender.setBattleDebuff(param1);
               this.attacker.setBattleDebuff(param1);
               break;
            case BloodlineData.TARGET_ENEMY_ALL:
               _loc10_ = [this.defender];
               _loc11_ = 0;
               if(this.attacker.side == BattleData.SIDE_FRIENDLY)
               {
                  _loc10_ = _loc3_;
               }
               else
               {
                  _loc10_ = [];
                  _loc10_.push(Central.main.getMainChar());
                  if(_loc4_)
                  {
                     _loc10_ = _loc10_.concat(_loc4_);
                  }
               }
               _loc11_ = 0;
               while(true)
               {
                  if(_loc11_ < _loc10_.length)
                  {
                     _loc10_[_loc11_].setBattleDebuff(param1);
                     _loc11_++;
                     continue;
                  }
               }
         }
         if(String(param1.type).split(".")[0] == BloodlineData.EFFECT_MAX_CP_RECOVER)
         {
            this.defender.updateCP(0);
         }
      }
      
      public function SetSenjutsuBuffOrDebuffEffect(param1:Object, param2:String) : void
      {
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = 0;
         _loc3_ = Central.battle.enemyArr;
         _loc4_ = Central.battle.partyArr;
         var _loc7_:Array = [];
         _loc7_ = SenjutsuData.NOT_STACK_ARRAY;
         var _loc8_:int = 0;
         switch(int(param1.target))
         {
            case SenjutsuData.TARGET_SELF:
               this.attacker.setBattleBuff(param1);
               break;
            case SenjutsuData.TARGET_ENEMY:
               this.defender.setBattleDebuff(param1);
               break;
            case SenjutsuData.TARGET_ARRACKER_DEBUFF:
               this.attacker.setBattleDebuff(param1);
               break;
            case SenjutsuData.TARGET_MAIN_CHARACTER_BUFF:
               break;
            case SenjutsuData.TARGET_SELF_AND_ENEMY_DEBUFF:
               this.defender.setBattleDebuff(param1);
               this.attacker.setBattleDebuff(param1);
               break;
            case SenjutsuData.TARGET_ENEMY_ALL:
               _loc5_ = [this.defender];
               _loc6_ = 0;
               if(this.attacker.side == BattleData.SIDE_FRIENDLY)
               {
                  _loc5_ = _loc3_;
               }
               else
               {
                  _loc5_ = [];
                  _loc5_.push(Central.main.getMainChar());
                  if(_loc4_)
                  {
                     _loc5_ = _loc5_.concat(_loc4_);
                  }
               }
               _loc6_ = 0;
               while(true)
               {
                  if(_loc6_ < _loc5_.length)
                  {
                     _loc5_[_loc6_].setBattleDebuff(param1);
                     _loc6_++;
                     continue;
                  }
               }
         }
      }
      
      public function updateDamageByHitNum(param1:Object, param2:int) : int
      {
         var _loc3_:Object = null;
         _loc3_ = null;
         if(param1.action == BattleData.ACTION_SKILL)
         {
            _loc3_ = Central.main.SKILL_DATA[param1.skillId];
            if(_loc3_.skill_hit_num != null)
            {
               if(_loc3_.skill_hit_num > 1)
               {
                  param2 = Math.round(param2 / _loc3_.skill_hit_num);
               }
            }
         }
         return param2;
      }
      
      public function CalculateBloodlineDamagebonus(param1:Object, param2:Object, param3:Object, param4:int) : int
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:String = null;
         var _loc12_:String = null;
         var _loc13_:Array = null;
         var _loc14_:String = null;
         var _loc15_:Array = null;
         var _loc16_:int = 0;
         var _loc17_:String = null;
         _loc5_ = null;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = null;
         _loc9_ = 0;
         _loc10_ = 0;
         _loc11_ = null;
         _loc12_ = null;
         _loc13_ = null;
         _loc14_ = null;
         _loc15_ = null;
         _loc16_ = 0;
         _loc17_ = null;
         _loc5_ = this.attacker.getBattleBuff();
         _loc6_ = this.attacker.getBattleDebuff();
         _loc7_ = this.defender.getBattleBuff();
         _loc8_ = this.defender.getBattleDebuff();
         _loc9_ = 0;
         _loc10_ = 0;
         if(param4 > 0)
         {
            _loc10_ = 0;
         }
         else
         {
            _loc10_ = Math.abs(param4);
         }
         _loc12_ = "";
         _loc13_ = [];
         _loc14_ = "";
         _loc15_ = [];
         _loc16_ = 0;
         _loc17_ = "";
         var _loc18_:String = "";
         if(param1.BLSKILLID)
         {
            _loc17_ = param1.BLSKILLID;
         }
         if(param1.BLTYPE)
         {
            _loc18_ = param1.BLTYPE;
         }
         for(_loc11_ in _loc5_)
         {
            _loc13_ = [];
            _loc12_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(!_loc5_[_loc11_])
            {
               continue;
            }
            if(_loc5_[_loc11_].duration <= 0)
            {
               continue;
            }
            _loc13_ = _loc11_.split(".");
            if(_loc13_)
            {
               _loc12_ = _loc13_[0];
            }
            if(!_loc12_)
            {
               continue;
            }
            switch(_loc12_)
            {
               case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                  _loc9_ -= Number(_loc5_[_loc11_].amount) / 100 * _loc10_;
                  break;
               case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                  _loc14_ = _loc5_[_loc11_].requirement;
                  _loc15_ = _loc14_.split(",");
                  if(param1.action == "bloodline")
                  {
                     if(_loc17_ != null)
                     {
                        if(Central.main.BLOODLINE_SKILL_DATA["bloodline_" + _loc17_])
                        {
                           if(_loc15_.indexOf(Central.main.BLOODLINE_SKILL_DATA["bloodline_" + _loc17_].type) >= 0)
                           {
                              _loc9_ -= Number(_loc5_[_loc11_].amount) / 100 * _loc10_;
                           }
                        }
                     }
                  }
                  Out.debug("sssss","DamageBonus b4>> " + _loc9_);
                  if(param1.action == "skill")
                  {
                     if(param3)
                     {
                        if(_loc15_.indexOf(param3.type) >= 0)
                        {
                           _loc9_ -= Number(_loc5_[_loc11_].amount) / 100 * _loc10_;
                        }
                     }
                  }
                  Out.debug("sssss","DamageBonus after>> " + _loc9_);
                  break;
               case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                  if(param1.critical)
                  {
                     _loc9_ -= Number(_loc5_[_loc11_].amount) / 100 * _loc10_;
                  }
            }
         }
         for(_loc11_ in _loc6_)
         {
            _loc13_ = [];
            _loc12_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(!_loc6_[_loc11_])
            {
               continue;
            }
            if(_loc6_[_loc11_].duration <= 0)
            {
               continue;
            }
            _loc13_ = _loc11_.split(".");
            if(_loc13_)
            {
               _loc12_ = _loc13_[0];
            }
            if(!_loc12_)
            {
               continue;
            }
            switch(_loc12_)
            {
               case BloodlineData.EFFECT_MODIFY_DAMAGE_ALL:
                  _loc9_ -= Number(_loc6_[_loc11_].amount) / 100 * _loc10_;
                  break;
               case BloodlineData.EFFECT_MODIFY_DAMAGE_BYTYPE:
                  _loc14_ = _loc6_[_loc11_].requirement;
                  _loc15_ = _loc14_.split(",");
                  if(param1.action == "bloodline")
                  {
                     if(_loc17_ != null)
                     {
                        if(Central.main.BLOODLINE_SKILL_DATA["bloodline_" + _loc17_])
                        {
                           if(_loc15_.indexOf(Central.main.BLOODLINE_SKILL_DATA["bloodline_" + _loc17_].type) >= 0)
                           {
                              _loc9_ -= Number(_loc5_[_loc11_].amount) / 100 * _loc10_;
                           }
                        }
                     }
                  }
                  if(param1.action == "skill")
                  {
                     if(param3)
                     {
                        if(_loc15_.indexOf(param3.type) >= 0)
                        {
                           _loc9_ -= Number(_loc5_[_loc11_].amount) / 100 * _loc10_;
                        }
                     }
                  }
                  break;
               case BloodlineData.EFFECT_MODIFY_DAMAGE_CRITICAL:
                  if(param1.critical)
                  {
                     _loc9_ -= Number(_loc6_[_loc11_].amount) / 100 * _loc10_;
                  }
            }
         }
         for(_loc11_ in _loc7_)
         {
            _loc13_ = [];
            _loc12_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(!_loc7_[_loc11_])
            {
               continue;
            }
            if(_loc7_[_loc11_].duration <= 0)
            {
               continue;
            }
            _loc13_ = _loc11_.split(".");
            if(_loc13_)
            {
               _loc12_ = _loc13_[0];
            }
            if(!_loc12_)
            {
               continue;
            }
            switch(_loc12_)
            {
               case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                  _loc9_ += Number(_loc7_[_loc11_].amount) / 100 * _loc10_;
                  break;
               case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                  if(Boolean(param3) && Boolean(param3.type))
                  {
                     _loc14_ = _loc7_[_loc11_].requirement;
                     _loc15_ = _loc14_.split(",");
                     if(_loc15_.indexOf(param3.type) >= 0)
                     {
                        _loc9_ += Number(_loc7_[_loc11_].amount) / 100 * _loc10_;
                     }
                  }
                  break;
               case BloodlineData.EFFECT_REDUCE_CP:
                  _loc16_ = Math.round(this.attacker.maxCP * (_loc7_[_loc11_].amount / 100));
                  this.attacker.updateCP(0 - _loc16_);
                  if(0 - _loc16_ > 0)
                  {
                     param1.bl_attackerRestoreCp = 0 - _loc16_;
                  }
                  else if(0 - _loc16_ < 0)
                  {
                     param1.bl_attackerDamageCp = 0 - _loc16_;
                  }
            }
         }
         for(_loc11_ in _loc8_)
         {
            _loc13_ = [];
            _loc12_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(!_loc8_[_loc11_])
            {
               continue;
            }
            if(_loc8_[_loc11_].duration <= 0)
            {
               continue;
            }
            _loc13_ = _loc11_.split(".");
            if(_loc13_)
            {
               _loc12_ = _loc13_[0];
            }
            if(!_loc12_)
            {
               continue;
            }
            switch(_loc12_)
            {
               case BloodlineData.EFFECT_MODIFY_DEFENCE_ALL:
                  _loc9_ += Number(_loc8_[_loc11_].amount) / 100 * _loc10_;
                  break;
               case BloodlineData.EFFECT_MODIFY_DEFENCE_BYTYPE:
                  if(Boolean(param3) && Boolean(param3.type))
                  {
                     _loc14_ = _loc8_[_loc11_].requirement;
                     _loc15_ = _loc14_.split(",");
                     if(_loc15_.indexOf(param3.type) >= 0)
                     {
                        _loc9_ += Number(_loc8_[_loc11_].amount) / 100 * _loc10_;
                     }
                  }
                  break;
               case BloodlineData.EFFECT_CAPTURE:
                  if(_loc17_ == "skill1012")
                  {
                     _loc9_ += -3 * _loc10_;
                  }
            }
         }
         return _loc9_;
      }
      
      public function CalculateSenjutsuDamagebonus(param1:Object, param2:Object, param3:Object, param4:int) : int
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc12_:Array = null;
         var _loc19_:* = undefined;
         _loc5_ = null;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = null;
         _loc9_ = 0;
         _loc10_ = null;
         _loc11_ = null;
         _loc12_ = null;
         _loc5_ = this.attacker.getBattleBuff();
         _loc6_ = this.attacker.getBattleDebuff();
         _loc7_ = this.defender.getBattleBuff();
         _loc8_ = this.defender.getBattleDebuff();
         _loc9_ = 0;
         var _loc13_:int = 0;
         if(param4 > 0)
         {
            _loc13_ = 0;
         }
         else
         {
            _loc13_ = Math.abs(param4);
         }
         _loc11_ = "";
         _loc12_ = [];
         var _loc14_:String = "";
         var _loc15_:Array = [];
         var _loc16_:int = 0;
         var _loc17_:String = "";
         var _loc18_:String = "";
         if(param1.SENSKILLID)
         {
            _loc17_ = param1.SENSKILLID;
         }
         if(param1.SENTYPE)
         {
            _loc18_ = param1.SENTYPE;
         }
         for(_loc10_ in _loc5_)
         {
            _loc12_ = [];
            _loc11_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(_loc5_[_loc10_])
            {
               if(_loc5_[_loc10_].duration > 0)
               {
                  _loc12_ = _loc10_.split(".");
                  if(_loc12_)
                  {
                     _loc11_ = _loc12_[0];
                  }
                  if(_loc11_)
                  {
                     _loc19_ = _loc11_;
                     var _loc22_:int = 0;
                     switch(0)
                     {
                     }
                     break;
                  }
               }
            }
         }
         for(_loc10_ in _loc6_)
         {
            _loc12_ = [];
            _loc11_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(_loc6_[_loc10_])
            {
               if(_loc6_[_loc10_].duration > 0)
               {
                  _loc12_ = _loc10_.split(".");
                  if(_loc12_)
                  {
                     _loc11_ = _loc12_[0];
                  }
                  if(_loc11_)
                  {
                     _loc19_ = _loc11_;
                     _loc22_ = 0;
                     switch(0)
                     {
                     }
                     break;
                  }
               }
            }
         }
         for(_loc10_ in _loc7_)
         {
            _loc12_ = [];
            _loc11_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(_loc7_[_loc10_])
            {
               if(_loc7_[_loc10_].duration > 0)
               {
                  _loc12_ = _loc10_.split(".");
                  if(_loc12_)
                  {
                     _loc11_ = _loc12_[0];
                  }
                  if(_loc11_)
                  {
                     _loc19_ = _loc11_;
                     _loc22_ = 0;
                     switch(0)
                     {
                     }
                     break;
                  }
               }
            }
         }
         for(_loc10_ in _loc8_)
         {
            _loc12_ = [];
            _loc11_ = "";
            _loc15_ = [];
            _loc14_ = "";
            if(_loc8_[_loc10_])
            {
               if(_loc8_[_loc10_].duration > 0)
               {
                  _loc12_ = _loc10_.split(".");
                  if(_loc12_)
                  {
                     _loc11_ = _loc12_[0];
                  }
                  if(_loc11_)
                  {
                     _loc19_ = _loc11_;
                     _loc22_ = 0;
                     switch(0)
                     {
                     }
                     break;
                  }
               }
            }
         }
         return _loc9_;
      }
      
      public function CalculateBloodlineDamageConvert(param1:Object, param2:int) : int
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:Array = null;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = 0;
         _loc8_ = 0;
         _loc9_ = null;
         _loc10_ = null;
         _loc11_ = null;
         var _loc12_:Object = this.attacker.getBattleBuff();
         var _loc13_:Object = this.attacker.getBattleDebuff();
         _loc3_ = this.defender.getBattleBuff();
         _loc4_ = this.defender.getBattleDebuff();
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = 0;
         var _loc14_:String = "";
         _loc8_ = 0;
         if(param2 > 0)
         {
            _loc8_ = 0;
         }
         else
         {
            _loc8_ = Math.abs(param2);
         }
         _loc10_ = "";
         _loc11_ = [];
         for(_loc9_ in _loc3_)
         {
            _loc11_ = [];
            _loc10_ = "";
            if(!_loc3_[_loc9_])
            {
               continue;
            }
            if(_loc3_[_loc9_].duration <= 0)
            {
               continue;
            }
            _loc11_ = _loc9_.split(".");
            if(_loc11_)
            {
               _loc10_ = _loc11_[0];
            }
            if(!_loc10_)
            {
               continue;
            }
            switch(_loc10_)
            {
               case BloodlineData.EFFECT_CONVERT_DMG_CP:
                  _loc6_ += Number(_loc3_[_loc9_].amount) / 100 * _loc8_;
                  break;
               case BloodlineData.EFFECT_CONVERT_DMG_HP:
                  _loc7_ += Number(_loc3_[_loc9_].amount) / 100 * _loc8_;
            }
         }
         for(_loc9_ in _loc4_)
         {
            _loc11_ = [];
            _loc10_ = "";
            if(!_loc4_[_loc9_])
            {
               continue;
            }
            if(_loc4_[_loc9_].duration <= 0)
            {
               continue;
            }
            _loc11_ = _loc9_.split(".");
            if(_loc11_)
            {
               _loc10_ = _loc11_[0];
            }
            if(!_loc10_)
            {
               continue;
            }
            switch(_loc10_)
            {
               case BloodlineData.EFFECT_CONVERT_DMG_CP:
                  _loc6_ += Number(_loc4_[_loc9_].amount) / 100 * _loc8_;
                  break;
               case BloodlineData.EFFECT_CONVERT_DMG_HP:
                  _loc7_ += Number(_loc4_[_loc9_].amount) / 100 * _loc8_;
            }
         }
         if(_loc6_ >= _loc8_)
         {
            _loc6_ = _loc8_;
         }
         if(_loc7_ >= _loc8_)
         {
            _loc7_ = _loc8_;
         }
         if(_loc7_ + _loc6_ >= _loc8_)
         {
            _loc5_ = _loc8_;
         }
         else
         {
            _loc5_ = _loc7_ + _loc6_;
         }
         if(_loc7_ > 0)
         {
            _loc3_ = this.defender.getBattleBuff();
            _loc7_ = this.applySkill268HpEffect(_loc7_);
            this.defender.updateHP(_loc7_);
            param1.bl_defenderRestoreHp = _loc7_;
         }
         if(_loc6_ > 0)
         {
            _loc14_ = "CP +" + _loc6_;
            this.defender.updateCP(_loc6_);
            param1.bl_defenderRestoreCp = _loc6_;
         }
         return _loc5_;
      }
      
      private function CalculateBloodlineDodgebonus() : int
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:Number = NaN;
         _loc1_ = null;
         _loc2_ = null;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = null;
         _loc7_ = NaN;
         _loc1_ = this.attacker.getBattleBuff();
         _loc2_ = this.attacker.getBattleDebuff();
         _loc3_ = 0;
         _loc5_ = "";
         _loc6_ = [];
         for(_loc4_ in _loc1_)
         {
            _loc6_ = [];
            _loc5_ = "";
            if(!_loc1_[_loc4_])
            {
               continue;
            }
            if(_loc1_[_loc4_].duration <= 0)
            {
               continue;
            }
            _loc6_ = _loc4_.split(".");
            if(_loc6_)
            {
               _loc5_ = _loc6_[0];
            }
            if(!(Boolean(_loc5_) && Boolean(_loc1_[_loc4_].chancetoeffect) && _loc1_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc7_ = NumberUtil.getRandom();
            if(_loc7_ > _loc1_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BloodlineData.EFFECT_ACCURATE:
                  _loc3_ -= Number(_loc1_[_loc4_].amount) / 100;
            }
         }
         for(_loc4_ in _loc2_)
         {
            _loc6_ = [];
            _loc5_ = "";
            if(!_loc2_[_loc4_])
            {
               continue;
            }
            if(_loc2_[_loc4_].duration <= 0)
            {
               continue;
            }
            _loc6_ = _loc4_.split(".");
            if(_loc6_)
            {
               _loc5_ = _loc6_[0];
            }
            if(!(Boolean(_loc5_) && Boolean(_loc2_[_loc4_].chancetoeffect) && _loc2_[_loc4_].chancetoeffect > 0))
            {
               continue;
            }
            _loc7_ = NumberUtil.getRandom();
            if(_loc7_ > _loc2_[_loc4_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc5_)
            {
               case BloodlineData.EFFECT_ACCURATE:
                  _loc3_ -= Number(_loc2_[_loc4_].amount) / 100;
            }
         }
         return _loc3_;
      }
      
      private function CalculateSenjutsuDodgebonus() : int
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:Number = NaN;
         var _loc8_:* = undefined;
         _loc1_ = null;
         _loc2_ = null;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = null;
         _loc7_ = NaN;
         _loc1_ = this.attacker.getBattleBuff();
         _loc2_ = this.attacker.getBattleDebuff();
         _loc3_ = 0;
         _loc5_ = "";
         _loc6_ = [];
         for(_loc4_ in _loc1_)
         {
            _loc6_ = [];
            _loc5_ = "";
            if(_loc1_[_loc4_])
            {
               if(_loc1_[_loc4_].duration > 0)
               {
                  _loc6_ = _loc4_.split(".");
                  if(_loc6_)
                  {
                     _loc5_ = _loc6_[0];
                  }
                  if(Boolean(_loc5_) && Boolean(_loc1_[_loc4_].chancetoeffect) && _loc1_[_loc4_].chancetoeffect > 0)
                  {
                     _loc7_ = NumberUtil.getRandom();
                     if(_loc7_ <= _loc1_[_loc4_].chancetoeffect / 100)
                     {
                        _loc8_ = _loc5_;
                        var _loc11_:int = 0;
                        switch(0)
                        {
                        }
                        break;
                     }
                  }
               }
            }
         }
         for(_loc4_ in _loc2_)
         {
            _loc6_ = [];
            _loc5_ = "";
            if(_loc2_[_loc4_])
            {
               if(_loc2_[_loc4_].duration > 0)
               {
                  _loc6_ = _loc4_.split(".");
                  if(_loc6_)
                  {
                     _loc5_ = _loc6_[0];
                  }
                  if(Boolean(_loc5_) && Boolean(_loc2_[_loc4_].chancetoeffect) && _loc2_[_loc4_].chancetoeffect > 0)
                  {
                     _loc7_ = NumberUtil.getRandom();
                     if(_loc7_ <= _loc2_[_loc4_].chancetoeffect / 100)
                     {
                        _loc8_ = _loc5_;
                        _loc11_ = 0;
                        switch(0)
                        {
                        }
                        break;
                     }
                  }
               }
            }
         }
         return _loc3_;
      }
      
      private function getOneRandomNonPassiveEffectFromLists(param1:Array) : Object
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = null;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = 0;
         _loc2_ = 0;
         _loc5_ = 0;
         while(_loc5_ < param1.length)
         {
            if(param1[_loc5_])
            {
               _loc3_ = param1[_loc5_];
               for(_loc4_ in _loc3_)
               {
                  if(_loc3_[_loc4_])
                  {
                     if(_loc3_[_loc4_].duration <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
                     {
                        _loc2_++;
                     }
                  }
               }
            }
            _loc5_++;
         }
         if(_loc2_ == 0)
         {
            return null;
         }
         _loc6_ = Math.floor(NumberUtil.getRandom() * _loc2_);
         _loc7_ = 0;
         _loc5_ = 0;
         while(_loc5_ < param1.length)
         {
            if(param1[_loc5_])
            {
               _loc3_ = param1[_loc5_];
               for(_loc4_ in _loc3_)
               {
                  if(_loc3_[_loc4_].duration <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
                  {
                     if(_loc4_.indexOf(BattleData.EFFECT_DAMAGE_DELAY) < 0)
                     {
                        if(_loc4_.indexOf(BattleData.EFFECT_DAMAGE_DELAY_INJURY) < 0)
                        {
                           if(_loc4_.indexOf(SenjutsuData.EFFECT_SENNIN_MODE) < 0)
                           {
                              if(_loc7_ == _loc6_)
                              {
                                 return _loc3_[_loc4_];
                              }
                              _loc7_++;
                           }
                        }
                     }
                  }
               }
            }
            _loc5_++;
         }
         return null;
      }
      
      private function calculateSkillDamageReduction(param1:Object, param2:Object, param3:Object, param4:int) : int
      {
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:Number = NaN;
         var _loc9_:String = null;
         var _loc10_:uint = 0;
         var _loc11_:uint = 0;
         var _loc12_:Number = NaN;
         _loc5_ = 0;
         _loc6_ = null;
         _loc7_ = 0;
         _loc8_ = NaN;
         _loc9_ = null;
         _loc10_ = 0;
         _loc11_ = 0;
         _loc12_ = NaN;
         _loc5_ = param4 > 0 ? 0 : int(Math.abs(param4));
         _loc6_ = this.defender.getBattleBuff();
         _loc7_ = 0;
         _loc8_ = Math.random();
         for(_loc9_ in _loc6_)
         {
            if(_loc6_[_loc9_] == null)
            {
               continue;
            }
            if(_loc6_[_loc9_].duration < 0)
            {
               continue;
            }
            switch(_loc9_)
            {
               case BattleData.EFFECT_HALFHP_DAMAGE_REDUCTION:
                  _loc10_ = 25;
                  _loc11_ = 75;
                  _loc12_ = _loc11_ - _loc10_ + 1;
                  _loc7_ += (Math.floor(_loc8_ * _loc12_) + _loc10_) * 0.01 * _loc5_;
            }
         }
         return _loc7_;
      }
      
      public function checkDmgHack(param1:int, param2:int, param3:String, param4:String, param5:int) : void
      {
         var missionId:String = null;
         var hash:String = null;
         var dmg:int = 0;
         var round:int = 0;
         var members:String = null;
         var defId:String = null;
         var defMaxHP:int = 0;
         missionId = null;
         hash = null;
         dmg = param1;
         round = param2;
         members = param3;
         defId = param4;
         defMaxHP = param5;
         missionId = Central.mission.curMissionID == null ? "0" : Central.mission.curMissionID;
         hash = Central.main.getHash(String(round) + missionId + String(dmg) + members + defId + String(defMaxHP));
         Central.main.amfClient.service("CharacterDAO.makeBattleBetter",[Account.getAccountSessionKey(),round,missionId,dmg,members,defId,defMaxHP,hash],function(param1:Object):*
         {
            if(Central.main.validateAmfResponse(param1))
            {
               Central.main.onError("1120");
            }
         });
      }
      
      private function setBattleActionFeedback(param1:Object, param2:Object) : *
      {
         if(!param1.feedback)
         {
            param1.feedback = new Array();
         }
         param1.feedback.push(param2);
      }
   }
}

class InstanceBlocker
{
   
   public function InstanceBlocker()
   {
      super();
   }
}
