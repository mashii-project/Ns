package ninjasaga.base
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import com.utils.Sha1Encrypt;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import ninjasaga.Battle;
   import ninjasaga.Central;
   import ninjasaga.Main;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.PositionType;
   import ninjasaga.data.RankData;
   import ninjasaga.data.SenjutsuData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   public class CharacterDisplay extends CharacterBase
   {
      
      protected var swf:MovieClip = new MovieClip();
      
      protected var actionBase:MovieClip;
      
      protected var skillSwfArr:Array = new Array();
      
      protected var bloodlineSwfArr:Array = new Array();
      
      protected var secretSwfArr:Array = new Array();
      
      protected var classSkillSwfArr:Array = new Array();
      
      protected var senjutsuSwfArr:Array = new Array();
      
      public var charMc:MovieClip;
      
      public var charOrigPoint:Point = null;
      
      public var charHitPoint:Point = null;
      
      public var speedBonus:int = 0;
      
      protected var battleAction_CB:Function = null;
      
      protected var battleAttackHit_CB:Function = null;
      
      public var atbTimer:uint = 0;
      
      protected var _clanEffect:Object = {};
      
      protected var threat:Object = {};
      
      protected var enemyGlowFilter:GlowFilter = CreateFilter.getGlowFilter();
      
      protected var commandGlowFilter:GlowFilter = CreateFilter.getGlowFilter({"color":16777215});
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var anni4Enemy:Array = ["enemy293","enemy294","enemy295","enemy296","enemy297","enemy298"];
      
      public var isPlayingAnimation:Boolean = false;
      
      private var hpHashString:String;
      
      private var cpHashString:String;
      
      private var spHashString:String;
      
      protected var BG_elemental:int = 0;
      
      protected var elemental_Mode:int = 0;
      
      protected var SufferDamageModifier:uint = 100;
      
      protected var DealDamageModifier:uint = 100;
      
      public var checkTitanRes:Boolean = false;
      
      public var titanRes:Boolean = false;
      
      public var resurrection:Boolean = false;
      
      protected var fuckNoBloodline:Boolean = false;
      
      public var waitingForCommand:Boolean = false;
      
      public var lastBattleAction:Object;
      
      public var pendingSkills:Array;
      
      public var skill_2003_lv:int = 0;
      
      private var buttonEnableArr:Array = [true,true,true,true];
      
      private var skillButtonEnableArr:Array = [true,true,true,true,true,true,true,true];
      
      private var senjutsuButtonEnableArr:Array = [false,false,false,false,false,false,false,false];
      
      private var bloodlineButtonEnableArr:Array = [true,true,true,true];
      
      private var secretButtonEnableArr:Array = [true,true,true,true];
      
      public var startResurrection:Boolean = false;
      
      public function CharacterDisplay()
      {
         super();
      }
      
      public function getSwf() : MovieClip
      {
         this.restoreScale();
         return this.swf;
      }
      
      public function setCharMc(param1:MovieClip) : void
      {
         this.charMc = param1;
         if(param1 != null)
         {
            this.resetCharMc();
         }
      }
      
      public function resetCharMc() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:MovieClip = MovieClip(this.charMc.parent);
         var _loc8_:Array = _loc7_.name.split("_");
         if(_loc8_[0].indexOf("enemyMc") >= 0)
         {
            _loc1_ = _loc7_.parent["detail_box_" + _loc8_[1]];
            (_loc1_ as MovieClip).visible = false;
            _loc2_ = new Array();
            _loc3_ = 0;
            while(_loc3_ < this.skillSwfArr.length)
            {
               _loc2_.push(_loc3_);
               _loc3_++;
            }
            _loc4_ = 0;
            while(_loc4_ < 4)
            {
               _loc5_ = _loc4_ + 1;
               if(_loc4_ < this.skillSwfArr.length)
               {
                  _loc6_ = Math.floor(NumberUtil.getRandom() * _loc2_.length);
                  _loc1_["skill_" + _loc5_]["holder"].addChild(this.skillSwfArr[_loc2_[_loc6_]].getAsset("icon"));
                  _loc2_.splice(_loc6_,1);
               }
               else
               {
                  (_loc1_["skill_" + _loc5_] as MovieClip).visible = false;
               }
               _loc4_++;
            }
         }
         this.initSkill2003Lv();
      }
      
      public function getHitArea() : Object
      {
         if(this.actionBase == null)
         {
            Out.error(this,"getHitArea :: action base is null");
         }
         if(this.actionBase["hitAreaMc"] == null)
         {
            Out.error(this,"getHitArea :: hit area is null");
         }
         return {
            "width":this.actionBase["hitAreaMc"].width,
            "height":this.actionBase["hitAreaMc"].height
         };
      }
      
      public function get hitArea() : MovieClip
      {
         if(this.actionBase == null)
         {
            Out.error(this,"hitArea :: action base is null");
         }
         if(this.actionBase["hitAreaMc"] == null)
         {
            Out.error(this,"hitArea :: hit area is null");
         }
         return this.actionBase["hitAreaMc"];
      }
      
      public function isHitObject(param1:MovieClip) : Boolean
      {
         if(this.swf != null && param1 != null)
         {
            return this.swf.hitTestObject(param1);
         }
         return false;
      }
      
      public function removeParent() : void
      {
         GF.removeParent(this.swf);
         this.clearSwf();
         this.swf.stop();
      }
      
      public function setScale(param1:Number) : void
      {
         this.swf.scaleX *= param1;
         this.swf.scaleY *= Math.abs(param1);
      }
      
      public function restoreScale() : void
      {
         this.swf.scaleX = 1;
         this.swf.scaleY = 1;
         this.swf.x = 0;
         this.swf.y = 0;
      }
      
      public function getCloseup() : MovieClip
      {
         var _loc1_:MovieClip = GF.cloneAsBitmap(this.actionBase["head"],1,25,25);
         _loc1_.scaleX *= -1;
         _loc1_.x += _loc1_.width;
         return _loc1_;
      }
      
      public function getHalfBody(param1:Number = 1, param2:Number = 115, param3:Number = 250, param4:Number = 100, param5:Number = 150) : MovieClip
      {
         return GF.cloneAsBitmap(this.actionBase,param1,param2,param3,{
            "width":param4,
            "height":param5
         });
      }
      
      public function moveToFront() : void
      {
         if(this.charMc != null)
         {
            GF.moveToFront(MovieClip(this.charMc.parent));
         }
      }
      
      public function getCharacterName() : String
      {
         return this.dbChar.character_name;
      }
      
      public function setCharacterName(param1:String) : void
      {
         this.dbChar.character_name = param1;
      }
      
      public function getName() : String
      {
         return this.dbChar.character_name;
      }
      
      public function restoreOriginalStatus() : void
      {
         if(this.getData(DBCharacterData.SESSION_PLAYTIME) == -1)
         {
            this.updateHP(0 - this.maxHP);
            this.updateHP(this.maxHP / 2);
            this.updateCP(0 - this.maxCP);
         }
         else
         {
            this.updateHP(this.maxHP);
            this.updateCP(this.maxCP);
            this.updateSP(-this.maxSP);
         }
      }
      
      public function pvpPlayerDisconnect() : void
      {
         var _loc1_:MovieClip = new MovieClip();
         _loc1_ = Central.main.getLib("disconnect_Icon");
         this.charMc.parent["disconnect_holder"].addChild(_loc1_);
         if(this.swf.scaleX > 0)
         {
            this.charMc.parent["disconnect_holder"].x = this.charMc.x - this.hitArea.width * Data.BATTLE_CHAR_SCALE / 2 - 20;
         }
         else
         {
            this.charMc.parent["disconnect_holder"].x = this.charMc.x + this.hitArea.width * Data.BATTLE_CHAR_SCALE / 2 - 10;
         }
         if(this.isDead == true)
         {
            this.charMc.parent["disconnect_holder"].y = this.charMc.y - this.hitArea.height * Data.BATTLE_CHAR_SCALE / 2 - 20;
         }
         else
         {
            this.charMc.parent["disconnect_holder"].y = this.charMc.y - this.hitArea.height * Data.BATTLE_CHAR_SCALE - 20;
         }
      }
      
      public function SetBloodlinePassiveSkill() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:Array = this.dbChar.bloodline;
         var _loc8_:Object = {};
         var _loc9_:Object = {};
         var _loc10_:Object = {};
         Out.debug("characterDisplay","SetBloodlinePassiveSkill ");
         if(_loc7_)
         {
            _loc1_ = 0;
            for(; _loc1_ < _loc7_.length; _loc1_++)
            {
               _loc2_ = int(_loc7_[_loc1_].skill_id);
               _loc3_ = int(_loc7_[_loc1_].level);
               _loc4_ = 0;
               while(_loc4_ < Central.main.BLOODLINE_SKILL_DATA_ARR.length)
               {
                  if(Central.main.BLOODLINE_SKILL_DATA_ARR[_loc4_].skill_id == String("skill" + _loc2_) && Central.main.BLOODLINE_SKILL_DATA_ARR[_loc4_].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                  {
                     _loc5_ = Central.main.BLOODLINE_SKILL_DATA_ARR[_loc4_].effect;
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.length)
                     {
                        if(_loc5_[_loc6_].skill_level == _loc3_)
                        {
                           if(_loc5_[_loc6_].effect_type_1)
                           {
                              _loc8_ = {};
                              _loc8_.type = _loc5_[_loc6_].effect_type_1;
                              _loc8_.duration = _loc5_[_loc6_].duration_1;
                              _loc8_.target = _loc5_[_loc6_].effect_target_1;
                              _loc8_.chancetohit = _loc5_[_loc6_].effect_chancetohit_1;
                              _loc8_.chancetoeffect = _loc5_[_loc6_].effect_chancetoeffect_1;
                              _loc8_.requirement = _loc5_[_loc6_].effect_requirement_1;
                              _loc8_.amount = _loc5_[_loc6_].effect_amount_1;
                              this.SetBloodlineBuffOrDebuffEffect(_loc8_,String("skill" + _loc2_));
                           }
                           if(_loc5_[_loc6_].effect_type_2)
                           {
                              _loc9_ = {};
                              _loc9_.type = _loc5_[_loc6_].effect_type_2;
                              _loc9_.duration = _loc5_[_loc6_].duration_2;
                              _loc9_.target = _loc5_[_loc6_].effect_target_2;
                              _loc9_.chancetohit = _loc5_[_loc6_].effect_chancetohit_2;
                              _loc9_.chancetoeffect = _loc5_[_loc6_].effect_chancetoeffect_2;
                              _loc9_.requirement = _loc5_[_loc6_].effect_requirement_2;
                              _loc9_.amount = _loc5_[_loc6_].effect_amount_2;
                              this.SetBloodlineBuffOrDebuffEffect(_loc9_,String("skill" + _loc2_));
                           }
                           if(_loc5_[_loc6_].effect_type_3)
                           {
                              _loc10_ = {};
                              _loc10_.type = _loc5_[_loc6_].effect_type_3;
                              _loc10_.duration = _loc5_[_loc6_].duration_3;
                              _loc10_.target = _loc5_[_loc6_].effect_target_3;
                              _loc10_.chancetohit = _loc5_[_loc6_].effect_chancetohit_3;
                              _loc10_.chancetoeffect = _loc5_[_loc6_].effect_chancetoeffect_3;
                              _loc10_.requirement = _loc5_[_loc6_].effect_requirement_3;
                              _loc10_.amount = _loc5_[_loc6_].effect_amount_3;
                              this.SetBloodlineBuffOrDebuffEffect(_loc10_,String("skill" + _loc2_));
                           }
                        }
                        _loc6_++;
                     }
                     break;
                  }
                  _loc4_++;
               }
            }
         }
      }
      
      public function SetSenjutsuPassiveSkill() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:Array = this.dbChar.senjutsu;
         var _loc8_:Object = {};
         var _loc9_:Object = {};
         var _loc10_:Object = {};
         Out.debug("characterDisplay","SetSenjutsuPassiveSkill ");
         if(_loc7_)
         {
            _loc1_ = 0;
            for(; _loc1_ < _loc7_.length; _loc1_++)
            {
               _loc2_ = int(_loc7_[_loc1_].skill_id);
               _loc3_ = int(_loc7_[_loc1_].level);
               _loc4_ = 0;
               while(_loc4_ < Central.main.SENJUTSU_SKILL_DATA_ARR.length)
               {
                  if(Central.main.SENJUTSU_SKILL_DATA_ARR[_loc4_].skill_id == String("skill" + _loc2_) && Central.main.SENJUTSU_SKILL_DATA_ARR[_loc4_].senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                  {
                     _loc5_ = Central.main.SENJUTSU_SKILL_DATA_ARR[_loc4_].effect;
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.length)
                     {
                        if(_loc5_[_loc6_].skill_level == _loc3_)
                        {
                           if(_loc5_[_loc6_].effect_type_1)
                           {
                              _loc8_ = {};
                              _loc8_.type = _loc5_[_loc6_].effect_type_1;
                              _loc8_.duration = _loc5_[_loc6_].duration_1;
                              _loc8_.target = _loc5_[_loc6_].effect_target_1;
                              _loc8_.chancetohit = _loc5_[_loc6_].effect_chancetohit_1;
                              _loc8_.chancetoeffect = _loc5_[_loc6_].effect_chancetoeffect_1;
                              _loc8_.requirement = _loc5_[_loc6_].effect_requirement_1;
                              _loc8_.amount = _loc5_[_loc6_].effect_amount_1;
                              this.SetSenjutsuBuffOrDebuffEffect(_loc8_,String("skill" + _loc2_));
                           }
                           if(_loc5_[_loc6_].effect_type_2)
                           {
                              _loc9_ = {};
                              _loc9_.type = _loc5_[_loc6_].effect_type_2;
                              _loc9_.duration = _loc5_[_loc6_].duration_2;
                              _loc9_.target = _loc5_[_loc6_].effect_target_2;
                              _loc9_.chancetohit = _loc5_[_loc6_].effect_chancetohit_2;
                              _loc9_.chancetoeffect = _loc5_[_loc6_].effect_chancetoeffect_2;
                              _loc9_.requirement = _loc5_[_loc6_].effect_requirement_2;
                              _loc9_.amount = _loc5_[_loc6_].effect_amount_2;
                              this.SetSenjutsuBuffOrDebuffEffect(_loc9_,String("skill" + _loc2_));
                           }
                           if(_loc5_[_loc6_].effect_type_3)
                           {
                              _loc10_ = {};
                              _loc10_.type = _loc5_[_loc6_].effect_type_3;
                              _loc10_.duration = _loc5_[_loc6_].duration_3;
                              _loc10_.target = _loc5_[_loc6_].effect_target_3;
                              _loc10_.chancetohit = _loc5_[_loc6_].effect_chancetohit_3;
                              _loc10_.chancetoeffect = _loc5_[_loc6_].effect_chancetoeffect_3;
                              _loc10_.requirement = _loc5_[_loc6_].effect_requirement_3;
                              _loc10_.amount = _loc5_[_loc6_].effect_amount_3;
                              this.SetSenjutsuBuffOrDebuffEffect(_loc10_,String("skill" + _loc2_));
                           }
                        }
                        _loc6_++;
                     }
                     break;
                  }
                  _loc4_++;
               }
            }
         }
      }
      
      public function SetBloodlineBuffOrDebuffEffect(param1:Object, param2:String) : void
      {
         var _loc3_:Array = [];
         _loc3_ = BloodlineData.NOT_STACK_ARRAY;
         if(_loc3_.indexOf(param1.type) < 0)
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
         switch(int(param1.target))
         {
            case BloodlineData.TARGET_MAIN_CHARACTER_BUFF:
               if(param1.type != BloodlineData.EFFECT_MAX_HP && param1.type != BloodlineData.EFFECT_MAX_CP && param1.type != BloodlineData.EFFECT_SPEED)
               {
                  this.setBattleBuff(param1);
               }
         }
      }
      
      public function SetSenjutsuBuffOrDebuffEffect(param1:Object, param2:String) : void
      {
         var _loc3_:Array = [];
      }
      
      public function syncHp(param1:int) : void
      {
         var _loc2_:int = param1;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > this.maxHP)
         {
            _loc2_ = int(this.maxHP);
         }
         this.hpHashString = Sha1Encrypt.encrypt(String(_loc2_));
         this.updateData(DBCharacterData.HP,_loc2_);
      }
      
      public function syncCp(param1:int) : void
      {
         var _loc2_:int = param1;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > this.maxCP)
         {
            _loc2_ = int(this.maxCP);
         }
         this.cpHashString = Sha1Encrypt.encrypt(String(_loc2_));
         this.updateData(DBCharacterData.CP,_loc2_);
      }
      
      public function syncSp(param1:int) : void
      {
         var _loc2_:int = param1;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > this.maxSP)
         {
            _loc2_ = int(this.maxSP);
         }
         this.spHashString = Sha1Encrypt.encrypt(String(_loc2_));
         this.updateData(DBCharacterData.SP,_loc2_);
      }
      
      override public function updateHP(param1:int) : uint
      {
         if(!this.hpCheck())
         {
            Main.onError();
         }
         var _loc2_:int = super.updateHP(param1);
         this.hpHashString = Sha1Encrypt.encrypt(String(_loc2_));
         if(param1 < 0)
         {
            this.removeDebuff(BattleData.EFFECT_SLEEP);
         }
         return _loc2_;
      }
      
      protected function hpCheck() : Boolean
      {
         var _loc1_:String = null;
         if(this.hpHashString)
         {
            _loc1_ = Sha1Encrypt.encrypt(String(hp));
            if(_loc1_ == this.hpHashString)
            {
               return true;
            }
            return false;
         }
         return true;
      }
      
      public function updateCP(param1:int, param2:Boolean = false, param3:* = null) : uint
      {
         var _loc4_:int = this.getData(DBCharacterData.CP);
         if(!this.cpCheck())
         {
            Main.onError();
         }
         var _loc5_:int = _loc4_;
         _loc4_ += param1;
         if(_loc4_ < 0)
         {
            _loc4_ = 0;
         }
         if(_loc4_ > this.maxCP)
         {
            _loc4_ = int(this.maxCP);
         }
         var _loc6_:Number = this.getBloodlineCPMax();
         var _loc7_:Number = this.maxCP * _loc6_ / 100;
         if(_loc4_ > this.maxCP + _loc7_)
         {
            _loc4_ = this.maxCP + _loc7_;
         }
         if(_loc4_ > this.maxCP)
         {
            _loc4_ = int(this.maxCP);
         }
         var _loc8_:int = _loc4_;
         var _loc9_:int = _loc8_ - _loc5_;
         this.cpHashString = Sha1Encrypt.encrypt(String(_loc4_));
         if(Central.battle.type != Central.battle.TYPE_NETWORK)
         {
            if(param2 && Boolean(param3))
            {
               this.triggerFeedbackOnUpdateCP(param3,param1,_loc9_);
            }
         }
         this.updateData(DBCharacterData.CP,_loc4_);
         if(_loc4_ < 0)
         {
            _loc4_ = 0;
         }
         return _loc4_;
      }
      
      protected function cpCheck() : Boolean
      {
         var _loc1_:String = null;
         if(this.cpHashString)
         {
            _loc1_ = Sha1Encrypt.encrypt(String(cp));
            if(_loc1_ == this.cpHashString)
            {
               return true;
            }
            return false;
         }
         return true;
      }
      
      public function Add_Dbchar_Bloodline(param1:Array) : void
      {
         this.dbChar.bloodline = param1;
      }
      
      public function Add_Dbchar_Senjutsu(param1:Array) : void
      {
         this.dbChar.senjutsu = param1;
      }
      
      public function Get_Dbchar_Bloodline() : Array
      {
         return this.dbChar.bloodline;
      }
      
      public function Get_Dbchar_Senjutsu() : Array
      {
         return this.dbChar.senjutsu;
      }
      
      public function getSpecialClass() : uint
      {
         return this.dbChar[DBCharacterData.CONTROL];
      }
      
      protected function actionFinish_CB() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:uint = 0;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:Object = null;
         var _loc9_:Array = null;
         var _loc10_:Boolean = false;
         var _loc11_:Object = null;
         var _loc12_:int = 0;
         var _loc13_:Array = null;
         var _loc14_:Array = null;
         var _loc15_:Array = null;
         var _loc16_:* = undefined;
         var _loc17_:Point = null;
         var _loc18_:Object = null;
         var _loc19_:* = undefined;
         var _loc20_:* = undefined;
         var _loc21_:Object = null;
         var _loc22_:Object = null;
         var _loc23_:Array = null;
         var _loc24_:int = 0;
         var _loc25_:int = 0;
         var _loc26_:uint = 0;
         var _loc27_:uint = 0;
         var _loc28_:Object = null;
         Central.main.getMainChar().securityCheck();
         var _loc29_:Object = Central.battle.getAttacker().getBattleAction();
         if(Boolean(Central.battle.seal_enemy) && Boolean(Central.main.actionChecker))
         {
            Central.main.actionChecker = false;
            Central.battle.getDefender().isDead = true;
            Central.battle.getDefender().playDead();
            this.isPlayingAnimation = false;
            _loc29_.titan = false;
            return;
         }
         if(this.hp > 0)
         {
            if(this.startResurrection == false)
            {
               this.playStandby();
            }
         }
         else if(!this.isDead)
         {
            _loc1_ = true;
            if(_loc29_)
            {
               if(_loc29_.resurrectionObj)
               {
                  if(_loc29_.resurrectionObj[this.getCharacterId()] != null)
                  {
                     _loc1_ = false;
                  }
               }
            }
            if(_loc1_)
            {
               this.isDead = true;
               this.playDead();
               _loc29_.titan = false;
               if(this.getCharacterId() == Main.getMainChar().getCharacterId())
               {
                  Main.achievement.updateBattleStat(Main.achievementData.DEATH,1);
               }
               _loc2_ = [30714278,30714554,47864495,44490146,55951532,8333357,56291997,9300982,29675282,103195,62998342,62299565,62543662,64183147,64053942,64986164,31935389,63586083,40248560,64676239];
               _loc3_ = [13573,32985,48257,65425,70254,71581,72485,125463];
               _loc4_ = int(Central.battle.battleRoundCounter);
               _loc5_ = 8;
               if(_loc4_ > _loc5_)
               {
                  _loc4_ = int(_loc5_);
               }
               _loc6_ = Central.battle.getDefender();
               _loc7_ = Central.battle.getAttacker();
               _loc8_ = Central.main.WEAPON_DATA.find(_loc7_.getWeapon());
               _loc9_ = ["wpn332","wpn862","wpn934","wpn974"];
               _loc10_ = true;
               if(Boolean(_loc8_) && Boolean(_loc8_.effect))
               {
                  _loc27_ = 0;
                  while(_loc27_ < _loc8_.effect.length)
                  {
                     _loc11_ = _loc8_.effect[_loc27_];
                     switch(_loc11_.type)
                     {
                        case BattleData.EFFECT_INSTANT_KILL_BELOW_HP:
                           _loc12_ = int(_loc11_.amount);
                           if(_loc6_.hp <= _loc6_.maxHP * _loc11_.amount / 100)
                           {
                              if(Central.battle.battleDamageLog > -(_loc6_.maxHP + 1) * 4)
                              {
                                 _loc10_ = false;
                              }
                           }
                     }
                     _loc27_++;
                  }
               }
               if(_loc29_.effect)
               {
                  if(_loc29_.effect.type == BattleData.INSTANT_KILL && Central.battle.battleDamageLog > -(_loc6_.maxHP * 4 + 1))
                  {
                     _loc10_ = false;
                  }
                  if(_loc29_.effect.type == BattleData.INSTANT_CUT_HALF_HP && Central.battle.battleDamageLog > -(_loc6_.maxHP * 2 + 1))
                  {
                     _loc10_ = false;
                  }
               }
               if(Central.battle.seal_enemy == false && Central.battle.subType != BattleData.SUBTYPE_CLAN && Math.abs(Central.battle.battleDamageLog) > _loc3_[_loc4_ - 1] && _loc2_.indexOf(_loc7_.getCharacterId()) < 0 && this.type == 4 && _loc10_)
               {
                  _loc13_ = [];
                  _loc14_ = Central.main.getPartyNpc();
                  _loc15_ = Central.main.partyMembers;
                  if(_loc14_ != null)
                  {
                     _loc16_ = 0;
                     while(_loc16_ < _loc14_.length)
                     {
                        _loc13_.push(_loc14_[_loc16_].npcObj.id + "_" + _loc14_[_loc16_].npcObj.level);
                        _loc16_++;
                     }
                  }
                  if(_loc15_ != null)
                  {
                     _loc16_ = 0;
                     while(_loc16_ < _loc15_.length)
                     {
                        _loc13_.push(_loc15_[_loc16_].getCharacterId());
                        _loc16_++;
                     }
                  }
                  Central.battle.processor.checkDmgHack(Math.abs(Central.battle.battleDamageLog),_loc4_,_loc13_.toString(),_loc6_.enemyObj.id,_loc6_.maxHP);
               }
               return;
            }
         }
         if(this.charOrigPoint != null)
         {
            this.charMc.x = this.charOrigPoint.x;
            this.charMc.y = this.charOrigPoint.y;
            this.charOrigPoint = null;
         }
         if(_loc29_.resurrectionObj[this.getCharacterId()] != null)
         {
            if(_loc29_.titan == false && this.startResurrection == false)
            {
               this.startResurrection = true;
               this.fuckNoBloodline = true;
               _loc17_ = null;
               _loc18_ = {};
               _loc19_ = Central.battle.getDefender();
               _loc20_ = Central.battle.getAttacker();
               if(Central.battle.type == Central.battle.TYPE_NETWORK)
               {
                  if(_loc29_.resurrectionObj[this.getCharacterId()] != null)
                  {
                     if(this.getCharacterId() == Main.getMainChar().getCharacterId())
                     {
                        Central.main.resurrection = true;
                     }
                  }
               }
               _loc17_ = new Point(0,0);
               _loc21_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1022"];
               _loc22_ = {};
               _loc23_ = this.getBloodlineListArr();
               _loc24_ = 0;
               _loc25_ = 0;
               _loc26_ = 0;
               while(_loc26_ < _loc23_.length)
               {
                  if(_loc23_[_loc26_].skill_id == "1022")
                  {
                     _loc24_ = int(_loc23_[_loc26_].level);
                     _loc25_ = int(_loc26_);
                  }
                  _loc26_++;
               }
               _loc27_ = 0;
               while(_loc27_ < 10)
               {
                  if(_loc21_.effect[_loc27_].skill_level == _loc24_)
                  {
                     _loc22_ = _loc21_.effect[_loc27_];
                  }
                  _loc27_++;
               }
               _loc28_ = {};
               _loc28_.id = _loc21_.skill_id;
               _loc28_.dbid = String(_loc21_.skill_id).replace("skill","");
               _loc28_.name = _loc21_.name;
               _loc28_.gold = 0;
               _loc28_.crystal = 0;
               _loc28_.damage = 0;
               _loc28_.rarity = _loc21_.rarity;
               _loc28_.swfName = _loc21_.swf_name;
               _loc28_.description = _loc21_.description;
               _loc28_.cp = 0;
               _loc28_.cooldown = _loc21_.cooldown;
               _loc28_.posType = _loc21_.postype;
               _loc28_.tooltip = _loc21_.tooltip;
               _loc28_.type = _loc21_.type;
               _loc28_.effect = _loc22_;
               _loc28_.level = _loc22_.skill_level;
               _loc28_.premium = _loc21_.premium;
               _loc28_.vendor = _loc21_.vendor;
               _loc28_.train_time = 0;
               _loc28_.bloodline_id = _loc21_.bloodline_id;
               _loc28_.bloodline_type = Central.main.BLOODLINE_DATA["bloodline1"].type;
               _loc18_ = {
                  "action":"bloodline",
                  "skillId":_loc25_,
                  "posType":_loc28_.posType,
                  "cp":0,
                  "dmg":0,
                  "effect":{},
                  "BLSKILLID":_loc28_.id,
                  "BLTYPE":_loc28_.bloodline_type
               };
               _loc29_.copyJutsu = false;
               this.playBloodline(_loc18_,_loc17_);
               this.showOverheadNumber(Timeline.WORD,"+" + _loc29_.resurrectionObj[this.getCharacterId()].hp + " " + String(Central.main.langLib.get(483)).replace("+",""));
               this.showOverheadNumber(Timeline.WORD,"+" + _loc29_.resurrectionObj[this.getCharacterId()].cp + " " + String(Central.main.langLib.get(350)).replace("+",""));
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  _loc20_.resetBuff();
                  _loc19_.resetBuff();
                  this.updateHP(_loc29_.resurrectionObj[this.getCharacterId()].hp);
                  this.updateCP(_loc29_.resurrectionObj[this.getCharacterId()].cp);
                  this.setActiveBuff({});
                  this.setActiveDebuff({});
               }
               _loc29_.resurrectionObj[this.getCharacterId()] = null;
               Battle.getAttacker().setBattleAction(_loc29_);
               return;
            }
            this.titanRes = false;
         }
         else if(this.startResurrection == true)
         {
            this.startResurrection = false;
         }
         if(this.startResurrection == false)
         {
            this.isPlayingAnimation = false;
            if(this.battleAction_CB != null)
            {
               this.battleAction_CB();
            }
         }
      }
      
      protected function attackHit_CB() : void
      {
         this.moveToHitBox();
         if(this.battleAttackHit_CB != null)
         {
            this.battleAttackHit_CB();
         }
      }
      
      public function moveToHitBox() : void
      {
         if(this.charHitPoint != null)
         {
            this.charMc.x = this.charHitPoint.x;
            this.charMc.y = this.charHitPoint.y;
            this.charHitPoint = null;
         }
      }
      
      public function setBattleActionCB(param1:Function) : void
      {
         this.battleAction_CB = param1;
      }
      
      public function setBattleAttackHitCB(param1:Function) : void
      {
         this.battleAttackHit_CB = param1;
      }
      
      public function updateBattleFrame() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:* = null;
         var _loc3_:* = null;
         var _loc4_:* = null;
         var _loc5_:* = null;
         if(this.charMc == null)
         {
            Out.error(this,"updateBattleFrame :: charMc is null");
            return;
         }
         var _loc6_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc6_ == null)
         {
            Out.error(this,"updateBattleFrame :: battleFrame is null");
            return;
         }
         _loc6_["nameTxt"].text = Central.main.langLib.titleTxt(TitleData.LV) + this.getLevel() + " " + this.getCharacterName();
         _loc6_["hpBar"].scaleX = this.hp / this.maxHP;
         if(this.anni4Enemy.indexOf(Central.battle.bossId) >= 0 && _loc6_.name == "enemyMc_1")
         {
            _loc6_["hpBar"].filters = [this.dimFilter];
         }
         else
         {
            _loc6_["hpBar"].filters = null;
         }
         var _loc7_:Array = _loc6_.name.split("_");
         if(_loc7_[0].indexOf("enemyMc") >= 0)
         {
            _loc1_ = _loc6_.parent["detail_box_" + _loc7_[1]];
            _loc1_.visible = false;
            _loc2_ = "";
            _loc3_ = "";
            _loc4_ = "";
            _loc5_ = "";
            if(this.hp >= 10000)
            {
               _loc2_ = Math.round(this.hp / 1000) + "k";
            }
            else
            {
               _loc2_ = String(this.hp);
            }
            if(this.maxHP >= 10000)
            {
               _loc3_ = Math.round(this.maxHP / 1000) + "k";
            }
            else
            {
               _loc3_ = String(this.maxHP);
            }
            if(this.cp >= 10000)
            {
               _loc4_ = Math.round(this.cp / 1000) + "k";
            }
            else
            {
               _loc4_ = String(this.cp);
            }
            if(this.hp >= 10000)
            {
               _loc5_ = Math.round(this.maxCP / 1000) + "k";
            }
            else
            {
               _loc5_ = String(this.maxCP);
            }
            (_loc1_["txt_hp"] as TextField).text = _loc2_ + "/" + _loc3_;
            (_loc1_["txt_cp"] as TextField).text = _loc4_ + "/" + _loc5_;
         }
         if(RankData.ALL_RANK.indexOf(this.getData(DBCharacterData.RANK)) >= 0)
         {
            _loc6_["rankIcon"].gotoAndStop(this.getData(DBCharacterData.RANK));
         }
         else
         {
            _loc6_["rankIcon"].visible = false;
         }
      }
      
      public function showOverheadNumber(param1:String, param2:String) : void
      {
         var _loc3_:MovieClip = MovieClip(this.charMc.parent);
         _loc3_["ohNumber"].showNumber(param1,param2);
         var _loc4_:Object = this.getHitArea();
         if(this.swf.scaleX > 0)
         {
            _loc3_["ohNumber"].x = this.charMc.x - _loc4_.width * Data.BATTLE_CHAR_SCALE / 2;
         }
         else
         {
            _loc3_["ohNumber"].x = this.charMc.x + _loc4_.width * Data.BATTLE_CHAR_SCALE / 2;
         }
         _loc3_["ohNumber"].y = this.charMc.y - _loc4_.height * Data.BATTLE_CHAR_SCALE;
      }
      
      public function resetBattleData() : void
      {
         this.battleSkillCooldown = {};
         this.battleBuff = {};
         this.battleDebuff = {};
         this.atbTimer = 0;
         this.isPlayingAnimation = false;
         this.clanEffect = {};
         this.threat = {};
      }
      
      public function setElemental(param1:int) : void
      {
         this.BG_elemental = param1;
      }
      
      public function getElemental() : Object
      {
         return this.BG_elemental;
      }
      
      public function setElemental_Mode(param1:int) : void
      {
         this.elemental_Mode = param1;
      }
      
      public function getElemental_Mode() : Object
      {
         return this.elemental_Mode;
      }
      
      public function setSufferDamageModifier(param1:uint) : void
      {
         this.SufferDamageModifier = param1;
      }
      
      public function getSufferDamageModifier() : Object
      {
         return this.SufferDamageModifier;
      }
      
      public function setDealDamageModifier(param1:uint) : void
      {
         this.DealDamageModifier = param1;
      }
      
      public function getDealDamageModifier() : Object
      {
         return this.DealDamageModifier;
      }
      
      public function setThreat(param1:Object, param2:int = 0, param3:int = 0, param4:Object = null, param5:String = "") : void
      {
         var _loc6_:Object = null;
         var _loc7_:int = 200;
         var _loc8_:int = 5;
         var _loc9_:int = 5;
         var _loc10_:int = 20;
         var _loc11_:int = 1500;
         var _loc12_:int = 0 - 1500;
         var _loc13_:int = 2000;
         var _loc14_:int = int(param1.getData(DBCharacterData.LEVEL)) * _loc7_;
         var _loc15_:int = int(param1.maxHP) * _loc8_;
         var _loc16_:int = _loc14_ + _loc15_;
         var _loc17_:int = Math.abs(param2) * _loc9_;
         var _loc18_:int = Math.abs(param3) * _loc10_;
         var _loc19_:int = 0;
         if(param4)
         {
            if(String(param4.type).length > 0)
            {
               _loc19_ = _loc11_;
            }
         }
         var _loc20_:int = 0;
         var _loc21_:int = 0;
         switch(param5)
         {
            case "CHARGE":
               _loc20_ = _loc12_;
               break;
            case "BUFF":
               _loc21_ = _loc13_;
         }
         var _loc22_:int = _loc17_ + _loc19_ + _loc18_ + _loc20_ + _loc21_;
         if(this.threat[param1.getData(DBCharacterData.ID)])
         {
            this.threat[param1.getData(DBCharacterData.ID)].base = _loc16_;
            this.threat[param1.getData(DBCharacterData.ID)].accuthreat = this.threat[param1.getData(DBCharacterData.ID)].accuthreat + _loc22_;
            this.threat[param1.getData(DBCharacterData.ID)].total = this.threat[param1.getData(DBCharacterData.ID)].base + this.threat[param1.getData(DBCharacterData.ID)].accuthreat;
         }
         else
         {
            _loc6_ = {};
            _loc6_.base = _loc16_;
            _loc6_.accuthreat = _loc22_;
            _loc6_.total = _loc16_ + _loc22_;
            this.threat[param1.getData(DBCharacterData.ID)] = _loc6_;
         }
      }
      
      public function getThreat() : Object
      {
         return this.threat;
      }
      
      public function clearTargetDeBuff(param1:Object) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in this.battleDebuff)
         {
            if(_loc2_ == param1.type)
            {
               this.battleDebuff[_loc2_] = null;
            }
         }
      }
      
      public function clearDeBuff(param1:Object) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in this.battleDebuff)
         {
            if(this.battleDebuff[_loc2_])
            {
               if(this.battleDebuff[_loc2_].duration <= BloodlineData.PASSIVE_DEBUFF_IDENTIFIER)
               {
                  this.battleDebuff[_loc2_] = null;
               }
            }
         }
      }
      
      public function removeBattleBuff() : void
      {
         this.battleBuff = {};
      }
      
      public function removeBuff(param1:String) : void
      {
         this.battleBuff[param1] = null;
      }
      
      public function updateATB() : Boolean
      {
         ++this.atbTimer;
         if(this.atbTimer >= Data.BATTLE_ATB_ACTION_TIME - Math.round(this.agility / 10))
         {
            this.atbTimer = 0;
            return true;
         }
         return false;
      }
      
      public function get atbScale() : Number
      {
         return this.atbTimer / (Data.BATTLE_ATB_ACTION_TIME - Math.round(this.agility / 10));
      }
      
      public function get agility() : int
      {
         return Formula.calcAgility(this,Central.main.BLOODLINE_SKILL_DATA_ARR,Central.main.SENJUTSU_SKILL_DATA_ARR) + this.speedBonus;
      }
      
      public function get critical() : Number
      {
         return Formula.calcCritical(this,Central.main.BLOODLINE_SKILL_DATA_ARR,Central.main.SENJUTSU_SKILL_DATA_ARR);
      }
      
      public function get dodge() : Number
      {
         return Formula.calcDodge(this,Central.main.BLOODLINE_SKILL_DATA_ARR,Central.main.SENJUTSU_SKILL_DATA_ARR);
      }
      
      public function get criticalBonus() : Number
      {
         var _loc1_:Number = 0.008;
         var _loc2_:Number = Main.coreData.BASE_CRITICAL_MULTIPLIER + Number(int(this.getData(DBCharacterData.LIGHTNING)) * _loc1_);
         if(this.isBattleBuffActive(BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON))
         {
            _loc2_ += int(this.getBattleBuff()[BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON].amount) / 100;
         }
         if(this.isBattleBuffActive(BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON_FIX_NUM))
         {
            _loc2_ += this.getBattleBuff()[BattleData.EFFECT_CRITICAL_DAMAGE_BONUS_WEAPON_FIX_NUM].amount;
         }
         return _loc2_;
      }
      
      public function enableSelection() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         _loc1_.buttonMode = true;
         _loc1_.addEventListener(MouseEvent.CLICK,Battle.selectTarget);
      }
      
      public function disableSelection() : void
      {
         this.hideSelection();
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         _loc1_.buttonMode = false;
         _loc1_.removeEventListener(MouseEvent.CLICK,Battle.selectTarget);
      }
      
      public function displaySelection() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         _loc1_.filters = [this.enemyGlowFilter];
         _loc1_["targetArrow"].gotoAndPlay(Timeline.SHOW);
         var _loc2_:Object = this.getHitArea();
         if(this.swf.scaleX > 0)
         {
            _loc1_["targetArrow"].x = this.charMc.x - _loc2_.width * Data.BATTLE_CHAR_SCALE / 2;
         }
         else
         {
            _loc1_["targetArrow"].x = this.charMc.x + _loc2_.width * Data.BATTLE_CHAR_SCALE / 2;
         }
         _loc1_["targetArrow"].y = this.charMc.y - _loc2_.height * Data.BATTLE_CHAR_SCALE;
      }
      
      public function hideSelection() : void
      {
         if(this.charMc == null)
         {
            return;
         }
         if(this.charMc.parent == null)
         {
            return;
         }
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc1_ == null)
         {
            return;
         }
         if(_loc1_["targetArrow"] == null)
         {
            return;
         }
         _loc1_.filters = null;
         _loc1_["targetArrow"].gotoAndStop(Timeline.IDLE);
      }
      
      public function showCmdDisplay() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         _loc1_.filters = [this.commandGlowFilter];
      }
      
      public function hideCmdDisplay() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         _loc1_.filters = null;
      }
      
      public function set clanEffect(param1:Object) : void
      {
         this._clanEffect = param1;
      }
      
      public function getClanEffect() : Object
      {
         return this._clanEffect;
      }
      
      public function pauseAnimation() : void
      {
         var _loc1_:MovieClip = MovieClip(this.swf.getChildAt(0));
         _loc1_.stop();
      }
      
      public function resumeAnimation() : void
      {
         var _loc1_:MovieClip = MovieClip(this.swf.getChildAt(0));
         _loc1_.play();
      }
      
      protected function clearSwf() : void
      {
         GF.removeAllChild(this.swf);
      }
      
      public function playRun() : void
      {
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoRun();
      }
      
      public function playStand() : void
      {
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoStand();
      }
      
      public function playStandby() : void
      {
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoStandby();
      }
      
      public function playWin() : void
      {
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoWin();
      }
      
      public function playBloodline(param1:Object, param2:Point) : void
      {
         var _loc3_:uint = 0;
         var _loc4_:String = null;
         var _loc5_:uint = 0;
         var _loc6_:String = null;
         Out.debug(this,this.getCharacterId() + " :: " + this.getCharacterName() + " :: playBloodline");
         this.isPlayingAnimation = true;
         this.clearSwf();
         switch(param1.posType)
         {
            case PositionType.MELEE_1:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
               break;
            case PositionType.MELEE_2:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charHitPoint = param2;
               }
               break;
            case PositionType.MELEE_3:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
               break;
            case PositionType.MELEE_4:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
         }
         var _loc7_:String = String(param1.BLSKILLID).replace("skill","");
         if(param1.BLTYPE == BloodlineData.SKILL_TYPE_BLOODLINE)
         {
            _loc3_ = 0;
            while(_loc3_ < this.bloodlineSwfArr.length)
            {
               _loc4_ = String(String(this.bloodlineSwfArr[_loc3_]).replace("[object Skill_","")).replace("]","");
               if(_loc7_ == _loc4_)
               {
                  this.swf.addChild(this.bloodlineSwfArr[_loc3_]);
                  this.bloodlineSwfArr[_loc3_].playAnimation(param1,param2);
               }
               _loc3_++;
            }
         }
         else
         {
            _loc5_ = 0;
            while(_loc5_ < this.secretSwfArr.length)
            {
               _loc6_ = String(String(this.secretSwfArr[_loc5_]).replace("[object Skill_","")).replace("]","");
               if(_loc7_ == _loc6_)
               {
                  this.swf.addChild(this.secretSwfArr[_loc5_]);
                  this.secretSwfArr[_loc5_].playAnimation(param1,param2);
               }
               _loc5_++;
            }
         }
      }
      
      public function playSenjutsu(param1:Object, param2:Point) : void
      {
         var _loc3_:String = null;
         Out.debug(this,this.getCharacterId() + " :: " + this.getCharacterName() + " :: playSenjutsu");
         this.isPlayingAnimation = true;
         this.clearSwf();
         switch(param1.posType)
         {
            case PositionType.MELEE_1:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
               break;
            case PositionType.MELEE_2:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charHitPoint = param2;
               }
               break;
            case PositionType.MELEE_3:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
         }
         var _loc4_:String = String(param1.SENSKILLID).replace("skill","");
         var _loc5_:uint = 0;
         while(_loc5_ < this.senjutsuSwfArr.length)
         {
            _loc3_ = String(String(this.senjutsuSwfArr[_loc5_]).replace("[object Skill_","")).replace("]","");
            if(_loc4_ == _loc3_)
            {
               this.swf.addChild(this.senjutsuSwfArr[_loc5_]);
               this.senjutsuSwfArr[_loc5_].playAnimation(param1,param2);
            }
            _loc5_++;
         }
      }
      
      public function showCharacterSenjutsuBuffAndDebuff() : void
      {
         var _loc1_:Object = null;
         for each(_loc1_ in this.battleBuff)
         {
            if(_loc1_.duration <= 0)
            {
               continue;
            }
            switch(_loc1_.type)
            {
               case SenjutsuData.EFFECT_SENNIN_MODE:
                  this.showOverheadNumber(Timeline.WORD,Central.main.langLib.get(1862)[0].replace("[valturn]",_loc1_.duration));
            }
         }
      }
      
      public function playAttack(param1:Object, param2:Point = null) : void
      {
         this.isPlayingAnimation = true;
         this.clearSwf();
         switch(param1.posType)
         {
            case PositionType.MELEE_1:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
               break;
            case PositionType.MELEE_2:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charHitPoint = param2;
               }
               break;
            case PositionType.MELEE_3:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
               break;
            case PositionType.MELEE_4:
               if(param2 != null)
               {
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
               }
         }
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoPlay(param1,param2);
      }
      
      public function playCharge() : void
      {
         this.isPlayingAnimation = true;
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoCharge();
      }
      
      public function playHit() : void
      {
         this.isPlayingAnimation = true;
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoHit();
      }
      
      public function playDead() : void
      {
         this.isPlayingAnimation = true;
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoDead();
      }
      
      public function playRevival() : void
      {
         this.isPlayingAnimation = true;
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoStandby();
      }
      
      public function playAction(param1:String, param2:Boolean = true) : void
      {
         this.isPlayingAnimation = param2;
         this.clearSwf();
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoAction(param1);
      }
      
      public function playBattleAction(param1:Object, param2:Point) : void
      {
         this.isPlayingAnimation = true;
         this.clearSwf();
         if(param2 != null)
         {
            switch(param1.posType)
            {
               case PositionType.MELEE_1:
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
                  break;
               case PositionType.MELEE_2:
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charHitPoint = param2;
                  break;
               case PositionType.MELEE_3:
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
                  break;
               case PositionType.MELEE_4:
                  this.charOrigPoint = new Point(this.charMc.x,this.charMc.y);
                  this.charMc.x = param2.x;
                  this.charMc.y = param2.y;
            }
         }
         this.swf.addChild(this.actionBase);
         this.actionBase.gotoPlay(param1,param2);
      }
      
      public function getEffectResistance() : Array
      {
         return this.effectResistance;
      }
      
      public function getBloodlineCPMax() : Number
      {
         var _loc1_:String = null;
         var _loc2_:Number = NaN;
         var _loc3_:String = "";
         var _loc4_:String = "";
         var _loc5_:Array = [];
         var _loc6_:Object = {};
         var _loc7_:Array = [];
         var _loc8_:String = "";
         var _loc9_:String = "";
         var _loc10_:Array = [];
         var _loc11_:Boolean = false;
         var _loc12_:Number = 0;
         for(_loc1_ in this.battleBuff)
         {
            _loc5_ = [];
            _loc3_ = "";
            _loc4_ = "";
            _loc7_ = [];
            _loc8_ = "";
            _loc10_ = [];
            _loc9_ = "";
            if(!this.battleBuff[_loc1_])
            {
               continue;
            }
            if(this.battleBuff[_loc1_].duration <= 0)
            {
               continue;
            }
            _loc5_ = _loc1_.split(".");
            if(_loc5_)
            {
               _loc3_ = _loc5_[0];
               _loc4_ = _loc5_[1];
            }
            if(!(Boolean(_loc3_) && Boolean(this.battleBuff[_loc1_].chancetoeffect) && this.battleBuff[_loc1_].chancetoeffect > 0))
            {
               continue;
            }
            _loc2_ = NumberUtil.getRandom();
            if(_loc2_ > this.battleBuff[_loc1_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc3_)
            {
               case BloodlineData.EFFECT_MAX_CP_RECOVER:
                  if(!_loc11_)
                  {
                     _loc12_ = 0;
                     _loc12_ = _loc12_ + int(this.battleBuff[_loc1_].amount);
                     _loc11_ = true;
                  }
            }
         }
         for(_loc1_ in this.battleDebuff)
         {
            _loc5_ = [];
            _loc3_ = "";
            _loc4_ = "";
            _loc7_ = [];
            _loc8_ = "";
            _loc10_ = [];
            _loc9_ = "";
            if(!this.battleDebuff[_loc1_])
            {
               continue;
            }
            if(this.battleDebuff[_loc1_].duration <= 0)
            {
               continue;
            }
            _loc5_ = _loc1_.split(".");
            if(_loc5_)
            {
               _loc3_ = _loc5_[0];
               _loc4_ = _loc5_[1];
            }
            if(!(Boolean(_loc3_) && Boolean(this.battleDebuff[_loc1_].chancetoeffect) && this.battleDebuff[_loc1_].chancetoeffect > 0))
            {
               continue;
            }
            _loc2_ = NumberUtil.getRandom();
            if(_loc2_ > this.battleDebuff[_loc1_].chancetoeffect / 100)
            {
               continue;
            }
            switch(_loc3_)
            {
               case BloodlineData.EFFECT_MAX_CP_RECOVER:
                  if(!_loc11_)
                  {
                     _loc12_ = 0;
                     _loc12_ = _loc12_ + int(this.battleDebuff[_loc1_].amount);
                     _loc11_ = true;
                  }
            }
         }
         return _loc12_;
      }
      
      public function showClassSkillDetail() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = MovieClip(this.charMc.parent);
         var _loc3_:Array = _loc2_.name.split("_");
         if(_loc3_[0].indexOf("enemyMc") >= 0)
         {
            _loc1_ = _loc2_.parent["detail_box_" + _loc3_[1]];
            (_loc1_ as MovieClip).visible = true;
         }
      }
      
      public function hideClassSkillDetail() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = MovieClip(this.charMc.parent);
         var _loc3_:Array = _loc2_.name.split("_");
         if(_loc3_[0].indexOf("enemyMc") >= 0)
         {
            _loc1_ = _loc2_.parent["detail_box_" + _loc3_[1]];
            (_loc1_ as MovieClip).visible = false;
         }
      }
      
      public function getIsClassSkillAvailable(param1:int) : Boolean
      {
         return isClassSkillAvailable[param1];
      }
      
      public function setIsClassSkillAvailable(param1:int, param2:Boolean) : void
      {
         var _loc3_:MovieClip = MovieClip(this.charMc.parent);
         if(!param2 && Boolean(_loc3_["skill_2003_storage"]))
         {
            _loc3_["skill_2003_storage"].visible = false;
         }
         isClassSkillAvailable[param1] = param2;
      }
      
      public function getButtonEnableArr() : Array
      {
         return this.buttonEnableArr;
      }
      
      public function getSkillButtonEnableArr() : Array
      {
         return this.skillButtonEnableArr;
      }
      
      public function getBloodlineButtonEnableArr() : Array
      {
         return this.bloodlineButtonEnableArr;
      }
      
      public function getSecretButtonEnableArr() : Array
      {
         return this.secretButtonEnableArr;
      }
      
      public function getSenjutsuButtonEnableArr() : Array
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.senjutsuButtonEnableArr.length)
         {
            if(_loc1_ < Central.main.senjutsuSlot)
            {
               this.senjutsuButtonEnableArr[Central.main.SENJUTSU_BUTTON_ENABLE_ORDER[_loc1_] - 1] = true;
            }
            else
            {
               this.senjutsuButtonEnableArr[Central.main.SENJUTSU_BUTTON_ENABLE_ORDER[_loc1_] - 1] = false;
            }
            _loc1_++;
         }
         return this.senjutsuButtonEnableArr;
      }
      
      protected function initSkill2003Lv() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc1_["skill_2003_storage"])
         {
            _loc1_["skill_2003_storage"].visible = false;
         }
      }
      
      private function triggerFeedbackOnUpdateCP(param1:*, param2:int, param3:int) : void
      {
         var _loc4_:* = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:Object = param1.getBattleAction();
         _loc4_ = BloodlineData.EFFECT_CPDMG + ".skill1039";
         if(this.isBattleBuffActive(_loc4_))
         {
            if(param3 < 0)
            {
               _loc5_ = this.getBattleBuff()[_loc4_];
               if(_loc5_)
               {
                  if(!_loc12_.feedback_skipcheck)
                  {
                     _loc12_.feedback_skipcheck = new Array();
                  }
                  _loc6_ = int(param3 * _loc5_.amount * 0.01);
                  _loc7_ = {
                     "type":BloodlineData.EFFECT_CPDMG,
                     "damage":-_loc6_
                  };
                  _loc12_.feedback_skipcheck.push(_loc7_);
                  if(this.isBattleBuffActive(BloodlineData.EFFECT_CPDMG_STUN + ".skill1039"))
                  {
                     _loc8_ = int(this.getBattleBuff()[BloodlineData.EFFECT_CPDMG_STUN + ".skill1039"].chancetohit);
                     _loc9_ = Math.random() * 100;
                     if(_loc9_ < _loc8_)
                     {
                        _loc10_ = {};
                        _loc10_.type = BattleData.EFFECT_STUN;
                        _loc10_.duration = 2;
                        param1.setBattleDebuff(_loc10_);
                        _loc11_ = {};
                        _loc11_.type = BloodlineData.EFFECT_CPDMG_STUN;
                        _loc12_.feedback_skipcheck.push(_loc11_);
                     }
                  }
               }
            }
         }
      }
   }
}

