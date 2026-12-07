package ninjasaga
{
   import com.utils.NumberUtil;
   import com.utils.Out;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SenjutsuData;
   import ninjasaga.data.SkillData;
   import ninjasaga.dbclass.DBCharacter;
   
   public class AICharacter extends Character
   {
      
      public var friendly:Boolean = false;
      
      public function AICharacter(param1:DBCharacter)
      {
         super(param1);
         this.type = this.TYPE_AICHARACTER;
      }
      
      override public function skillCheck() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         while(this.hasItem(InventoryData.TYPE_SKILL,"skill91"))
         {
            this.removeInventory(InventoryData.TYPE_SKILL,"skill91");
         }
         var _loc3_:Array = this.getSkillListArr();
         if(_loc3_.indexOf("skill91") >= 0)
         {
            this.dbChar.character_skills = [];
         }
         else
         {
            _loc1_ = 0;
            while(_loc1_ < _loc3_.length)
            {
               _loc2_ = Main.SKILL_DATA[_loc3_[_loc1_]];
               if(!_loc2_)
               {
                  this.dbChar.character_skills = [];
                  break;
               }
               if(int(_loc2_.level) > int(Main.getMainChar().getLevel()))
               {
                  this.dbChar.character_skills = [];
                  break;
               }
               _loc1_++;
            }
         }
      }
      
      public function aiAction() : void
      {
         var _loc34_:Array = null;
         var _loc1_:Number = NaN;
         var _loc2_:uint = 0;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:uint = 0;
         var _loc11_:Object = null;
         var _loc12_:Object = null;
         var _loc13_:int = 0;
         var _loc14_:Object = null;
         var _loc15_:int = 0;
         var _loc16_:Object = null;
         var _loc17_:uint = 0;
         var _loc18_:Object = null;
         var _loc19_:Object = null;
         var _loc20_:int = 0;
         var _loc21_:Object = null;
         var _loc22_:int = 0;
         var _loc23_:Object = null;
         var _loc24_:uint = 0;
         var _loc25_:Array = null;
         var _loc26_:Object = null;
         var _loc27_:Object = null;
         var _loc28_:uint = 0;
         var _loc29_:int = 0;
         var _loc30_:int = 0;
         trace("rockman>trace senjutsu> AI character>DBCharacterData.SENJUTSU = " + getData(DBCharacterData.SENJUTSU));
         trace("rockman>trace senjutsu> AI character>SenjutsuListArr = " + this.getSenjutsuListArr());
         trace("rockman>trace senjutsu> AI character>bloodline_skill_arr = " + this.getBloodlineListArr());
         trace("rockman>trace senjutsu> AI character>Secret_skill_arr = " + this.getSecretListArr());
         trace("rockman>trace senjutsu> AI character>skills = " + this.getSkillListArr());
         if(this.battleDebuff[BattleData.EFFECT_BUNDLE])
         {
            if(this.battleDebuff[BattleData.EFFECT_BUNDLE].duration > 0)
            {
               this.setPlayerCommand("weapon_attack");
               return;
            }
         }
         if(this.battleDebuff[BattleData.SKILL_377])
         {
            if(this.battleDebuff[BattleData.SKILL_377].duration > 0)
            {
               this.setPlayerCommand("weapon_attack");
               return;
            }
         }
         if(this.battleDebuff[BattleData.EFFECT_MERIDIANS_SEAL])
         {
            if(this.battleDebuff[BattleData.EFFECT_MERIDIANS_SEAL].duration > 0)
            {
               this.setPlayerCommand("weapon_attack");
               return;
            }
         }
         if(this.battleDebuff[BattleData.EFFECT_ECSTATIC_SOUND])
         {
            if(this.battleDebuff[BattleData.EFFECT_ECSTATIC_SOUND].duration > 0)
            {
               this.setPlayerCommand("weapon_attack");
               return;
            }
         }
         if(this.battleDebuff[BloodlineData.EFFECT_MERIDIAN_BLOCK])
         {
            if(this.battleDebuff[BloodlineData.EFFECT_MERIDIAN_BLOCK].duration > 0)
            {
               this.setPlayerCommand("pass");
               return;
            }
         }
         var _loc31_:Array = this.getBloodlineListArr();
         if(this.fuckNoBloodline == true)
         {
            _loc31_ = [];
         }
         _loc28_ = 0;
         while(_loc28_ < _loc31_.length)
         {
            _loc2_ = Math.floor(NumberUtil.randomNumber(0,_loc31_.length));
            _loc3_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + _loc31_[_loc2_].skill_id];
            _loc4_ = {};
            _loc29_ = 0;
            while(_loc29_ < 10)
            {
               if(_loc3_.effect[_loc29_].skill_level == _loc31_[_loc2_].level)
               {
                  _loc4_ = _loc3_.effect[_loc29_];
               }
               _loc29_++;
            }
            _loc5_ = int(this.getLevel() * (_loc4_.skill_cp / 100));
            trace("AI Character :: bloodline_skill_arr[randomBloodlineSkillId].skill_id :: " + _loc31_[_loc2_].skill_id);
            _loc1_ = NumberUtil.getRandom();
            _loc6_ = true;
            if(_loc31_[_loc2_].skill_id == "1010")
            {
               if(this.isBattleBuffActive(BloodlineData.EFFECT_EXTREME + ".skill1009"))
               {
                  _loc6_ = true;
               }
               else
               {
                  _loc6_ = false;
               }
            }
            _loc7_ = true;
            if(_loc31_[_loc2_].skill_id == "1022")
            {
               _loc7_ = false;
            }
            if(_loc1_ > 0.5 && this.getBattleSkillCooldown(_loc3_.skill_id) <= 0 && this.cp >= _loc5_ && _loc6_ == true && _loc7_ == true)
            {
               _loc8_ = {};
               _loc8_.id = _loc3_.skill_id;
               _loc8_.dbid = String(_loc3_.skill_id).replace("skill","");
               _loc8_.name = _loc3_.name;
               _loc8_.gold = 0;
               _loc8_.crystal = 0;
               _loc8_.damage = int(this.getLevel() * (_loc4_.skill_damage / 100));
               _loc8_.rarity = _loc3_.rarity;
               _loc8_.swfName = _loc3_.swf_name;
               _loc8_.description = _loc3_.description;
               _loc8_.cp = int(this.getLevel() * (_loc4_.skill_cp / 100));
               _loc8_.cooldown = _loc3_.cooldown;
               _loc8_.posType = _loc3_.postype;
               _loc8_.tooltip = _loc3_.tooltip;
               _loc8_.type = _loc3_.type;
               _loc8_.effect = _loc4_;
               _loc8_.level = _loc4_.skill_level;
               _loc8_.premium = _loc3_.premium;
               _loc8_.vendor = _loc3_.vendor;
               _loc8_.train_time = 0;
               _loc8_.bloodline_id = _loc3_.bloodline_id;
               _loc8_.bloodline_type = Central.main.BLOODLINE_DATA["bloodline" + _loc3_.bloodline_id].type;
               _loc9_ = {};
               _loc9_.skillData = _loc8_;
               this.setPlayerCommand("bloodline",_loc2_,_loc9_);
               return;
            }
            _loc28_++;
         }
         var _loc32_:Array = this.getSecretListArr();
         _loc28_ = 0;
         while(_loc28_ < _loc32_.length)
         {
            _loc10_ = Math.floor(NumberUtil.randomNumber(0,_loc32_.length - 0.001));
            Out.debug(this,"randomSecretSkillId >> " + _loc10_);
            Out.debug(this,"bl_skill >> " + _loc32_[_loc10_]);
            Out.debug(this,"bl_skill_id >> " + _loc32_[_loc10_].skill_id);
            _loc11_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + _loc32_[_loc10_].skill_id];
            _loc12_ = {};
            _loc29_ = 0;
            while(_loc29_ < 10)
            {
               if(_loc11_.effect[_loc29_].skill_level == _loc32_[_loc10_].level)
               {
                  _loc12_ = _loc11_.effect[_loc29_];
               }
               _loc29_++;
            }
            _loc13_ = int(this.getLevel() * (_loc12_.skill_cp / 100));
            _loc1_ = NumberUtil.getRandom();
            if(_loc1_ > 0.5 && this.getBattleSkillCooldown(_loc11_.skill_id) <= 0 && this.cp >= _loc13_)
            {
               _loc14_ = {};
               _loc15_ = 0;
               _loc15_ = int(this.getLevel() * (_loc12_.skill_damage / 100));
               _loc14_.id = _loc11_.skill_id;
               _loc14_.dbid = String(_loc11_.skill_id).replace("skill","");
               _loc14_.name = _loc11_.name;
               _loc14_.gold = 0;
               _loc14_.crystal = 0;
               _loc14_.damage = _loc15_;
               _loc14_.rarity = _loc11_.rarity;
               _loc14_.swfName = _loc11_.swf_name;
               _loc14_.description = _loc11_.description;
               _loc14_.cp = _loc13_;
               _loc14_.cooldown = _loc11_.cooldown;
               _loc14_.posType = _loc11_.postype;
               _loc14_.tooltip = _loc11_.tooltip;
               _loc14_.type = _loc11_.type;
               _loc14_.effect = _loc12_;
               _loc14_.level = _loc12_.skill_level;
               _loc14_.premium = _loc11_.premium;
               _loc14_.vendor = _loc11_.vendor;
               _loc14_.train_time = 0;
               _loc14_.bloodline_id = _loc11_.bloodline_id;
               _loc14_.bloodline_type = Central.main.BLOODLINE_DATA["bloodline" + _loc11_.bloodline_id].type;
               _loc16_ = {};
               _loc16_.skillData = _loc14_;
               this.setPlayerCommand("bloodline",_loc10_,_loc16_);
               return;
            }
            _loc28_++;
         }
         var _loc33_:Array = this.getSenjutsuListArr();
         _loc28_ = 0;
         while(_loc28_ < _loc33_.length)
         {
            _loc17_ = Math.floor(NumberUtil.randomNumber(0,_loc33_.length - 0.001));
            _loc18_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc33_[_loc17_].skill_id];
            Out.debug(this,"sen_skill_id >> " + _loc33_[_loc17_].skill_id);
            _loc19_ = {};
            _loc29_ = 0;
            while(_loc29_ < 10)
            {
               if(_loc18_.effect[_loc29_].skill_level == _loc33_[_loc17_].level)
               {
                  _loc19_ = _loc18_.effect[_loc29_];
                  break;
               }
               _loc29_++;
            }
            _loc20_ = 0;
            if(_loc33_[_loc17_].skill_id == "3000")
            {
               _loc20_ = int(this.maxSP);
            }
            else if(isBattleBuffActive(SenjutsuData.EFFECT_SENNIN_MODE))
            {
               _loc20_ = 0;
            }
            else
            {
               _loc20_ = int(_loc19_.skill_sp);
            }
            _loc1_ = NumberUtil.getRandom();
            if(_loc1_ > 0.5 && this.getBattleSkillCooldown(_loc18_.skill_id) <= 0 && this.sp >= _loc20_)
            {
               _loc21_ = {};
               _loc22_ = 0;
               _loc22_ = int(this.getLevel() * (_loc19_.skill_damage / 100));
               _loc21_.id = _loc18_.skill_id;
               _loc21_.dbid = String(_loc18_.skill_id).replace("skill","");
               _loc21_.name = _loc18_.name;
               _loc21_.gold = 0;
               _loc21_.crystal = 0;
               _loc21_.damage = _loc22_;
               _loc21_.rarity = _loc18_.rarity;
               _loc21_.swfName = _loc18_.swf_name;
               _loc21_.description = _loc18_.description;
               _loc21_.sp = _loc20_;
               _loc21_.cooldown = _loc18_.cooldown;
               _loc21_.posType = _loc18_.postype;
               _loc21_.tooltip = _loc18_.tooltip;
               _loc21_.type = _loc18_.type;
               _loc21_.effect = _loc19_;
               _loc21_.level = _loc19_.skill_level;
               _loc21_.premium = _loc18_.premium;
               _loc21_.vendor = _loc18_.vendor;
               _loc21_.train_time = 0;
               _loc21_.senjutsu_id = _loc18_.senjutsu_id;
               _loc23_ = {};
               _loc23_.skillData = _loc21_;
               this.setPlayerCommand("senjutsu",_loc17_,_loc23_);
               return;
            }
            _loc28_++;
         }
         _loc34_ = this.getSkillListArr();
         _loc28_ = 0;
         for(; _loc28_ < _loc34_.length; _loc28_++)
         {
            _loc24_ = Math.floor(NumberUtil.randomNumber(0,_loc34_.length));
            _loc1_ = NumberUtil.getRandom();
            if(_loc1_ > 0.5 && this.getBattleSkillCooldown(_loc34_[_loc24_]) <= 0 && this.cp >= Main.SKILL_DATA[_loc34_[_loc24_]].cp)
            {
               if(!(this.hp > this.maxHP * 0.8 && Main.SKILL_DATA[_loc34_[_loc24_]].effect.type == SkillData.EFFECT_TYPE_HEAL))
               {
                  if(Main.SKILL_DATA[_loc34_[_loc24_]].effect.type != BattleData.EFFECT_HEAL_MEMBER)
                  {
                     _loc25_ = ["fire","water","wind","earth","lightning"];
                     _loc26_ = {
                        "fire":"wind",
                        "wind":"lightning",
                        "lightning":"earth",
                        "earth":"water",
                        "water":"fire"
                     };
                     _loc27_ = {
                        "noTaijutsu":"taijutsu",
                        "noGenjutsu":"genjutsu"
                     };
                     if(String(Main.SKILL_DATA[_loc34_[_loc24_]].type).indexOf(_loc27_[String(Central.battle.getBattleBackground().name)]) >= 0)
                     {
                        break;
                     }
                     if(Central.battle.getBattleBackground().name == "noNinjutsu" && _loc25_.indexOf(String(Main.SKILL_DATA[_loc34_[_loc24_]].type)) >= 0)
                     {
                        break;
                     }
                     if(String(Main.SKILL_DATA[_loc34_[_loc24_]].type).indexOf(_loc26_[String(Central.battle.getBattleBackground().name)]) >= 0)
                     {
                        break;
                     }
                     this.setPlayerCommand("skill",_loc24_);
                     return;
                  }
                  if(this.friendly != true)
                  {
                     _loc30_ = 0;
                     while(_loc30_ < Battle.enemyArr.length)
                     {
                        if(!Battle.enemyArr[_loc30_].isDead && Battle.enemyArr[_loc30_] != this && Battle.enemyArr[_loc30_].hp < Battle.enemyArr[_loc30_].maxHP * 0.8)
                        {
                           Battle.setDefender(Battle.enemyArr[_loc30_]);
                           this.setPlayerCommand("skill",_loc24_);
                           return;
                           break;
                        }
                        _loc30_++;
                     }
                  }
                  if(Central.main.getMainChar().hp < Central.main.getMainChar().maxHP * 0.8)
                  {
                     Battle.setDefender(Central.main.getMainChar());
                     this.setPlayerCommand("skill",_loc24_);
                     return;
                  }
                  _loc30_ = 0;
                  while(_loc30_ < Battle.partyArr.length)
                  {
                     if(!Battle.partyArr[_loc30_].isDead && Battle.partyArr[_loc30_] != this && Battle.partyArr[_loc30_].hp < Battle.partyArr[_loc30_].maxHP * 0.8)
                     {
                        Battle.setDefender(Battle.partyArr[_loc30_]);
                        this.setPlayerCommand("skill",_loc24_);
                        return;
                     }
                     _loc30_++;
                  }
               }
            }
         }
         _loc1_ = NumberUtil.getRandom();
         if(_loc1_ > 0.5 && this.cp < this.maxCP / 2)
         {
            this.setPlayerCommand("charge");
            return;
         }
         if(_loc1_ > 0.3 && this.cp < this.maxCP / 3)
         {
            this.setPlayerCommand("charge");
            return;
         }
         this.setPlayerCommand("weapon_attack");
      }
      
      public function get rewardGold() : uint
      {
         if(this.getLevel() < 3)
         {
            return 25;
         }
         return this.getLevel() * 10;
      }
      
      public function get rewardXP() : uint
      {
         if(this.getLevel() == 1)
         {
            return 10;
         }
         return this.getLevel() * 5;
      }
      
      public function get rewardConsumable() : Object
      {
         var _loc1_:uint = 0;
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         if(this.getLevel() >= Main.getMainChar().getLevel() - 1)
         {
            _loc2_ = Central.main.ITEM_DATA.toArray();
            _loc3_ = [];
            _loc1_ = 0;
            while(_loc1_ < _loc2_.length)
            {
               if(_loc2_[_loc1_].level >= this.getLevel() - Data.BATTLE_REWARDS_CONSUMABLE_LEVEL_RESTRICTION && _loc2_[_loc1_].level <= this.getLevel() && _loc2_[_loc1_].rarity == 1)
               {
                  _loc3_.push(_loc2_[_loc1_]);
               }
               _loc1_++;
            }
            return _loc3_[Math.floor(NumberUtil.randomNumber(0,_loc3_.length - 1.0001))];
         }
         return null;
      }
      
      public function get rewardItem() : Object
      {
         return null;
      }
   }
}

