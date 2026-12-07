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
         var _loc2_:MovieClip = null;
         var _loc3_:* = undefined;
         var _loc4_:Array = null;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         var _loc7_:int = 0;
         this.charMc = param1;
         if(param1 != null)
         {
            _loc2_ = MovieClip(this.charMc.parent);
            if(_loc2_["detail_box"])
            {
               (_loc2_["detail_box"] as MovieClip).visible = false;
               _loc3_ = this.skillSwfArr.length - 1;
               _loc4_ = new Array();
               if(_loc3_ > 4)
               {
                  _loc3_ = 4;
               }
               _loc5_ = 0;
               while(_loc5_ < this.skillSwfArr.length - 1)
               {
                  _loc4_.push(_loc5_);
                  _loc5_++;
               }
               _loc6_ = 1;
               while(_loc6_ <= 4)
               {
                  if(_loc6_ <= _loc3_)
                  {
                     _loc7_ = Math.floor(NumberUtil.getRandom() * _loc4_.length);
                     _loc2_["detail_box"]["skill_" + _loc6_]["holder"].addChild(this.skillSwfArr[_loc7_].getAsset("icon"));
                     _loc4_.splice(_loc7_,1);
                  }
                  else
                  {
                     (_loc2_["detail_box"]["skill_" + _loc6_] as MovieClip).visible = false;
                  }
                  _loc6_++;
               }
            }
            this.initSkill2003Lv();
         }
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
      
      public function updateCP(param1:int) : uint
      {
         var _loc2_:int = this.getData(DBCharacterData.CP);
         if(!this.cpCheck())
         {
            Main.onError();
         }
         _loc2_ += param1;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > this.maxCP)
         {
            _loc2_ = int(this.maxCP);
         }
         var _loc3_:Number = this.getBloodlineCPMax();
         var _loc4_:Number = this.maxCP * _loc3_ / 100;
         if(_loc2_ > this.maxCP + _loc4_)
         {
            _loc2_ = this.maxCP + _loc4_;
         }
         if(_loc2_ > this.maxCP)
         {
            _loc2_ = int(this.maxCP);
         }
         this.cpHashString = Sha1Encrypt.encrypt(String(_loc2_));
         this.updateData(DBCharacterData.CP,_loc2_);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         return _loc2_;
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
      
      public function Get_Dbchar_Bloodline() : Array
      {
         return this.dbChar.bloodline;
      }
      
      public function getSpecialClass() : uint
      {
         return this.dbChar[DBCharacterData.CONTROL];
      }
      
      protected function actionFinish_CB() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:Point = null;
         var _loc3_:Object = null;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:uint = 0;
         var _loc12_:uint = 0;
         var _loc13_:Object = null;
         Main.getMainChar().securityCheck();
         var _loc14_:Object = Central.battle.getAttacker().getBattleAction();
         if(Boolean(Central.battle.seal_enemy) && Boolean(Central.main.actionChecker))
         {
            Central.main.actionChecker = false;
            Central.battle.getDefender().isDead = true;
            Central.battle.getDefender().playDead();
            this.isPlayingAnimation = false;
            _loc14_.titan = false;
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
            if(_loc14_)
            {
               if(_loc14_.resurrectionObj)
               {
                  if(_loc14_.resurrectionObj[this.getCharacterId()] != null)
                  {
                     _loc1_ = false;
                  }
               }
            }
            if(_loc1_)
            {
               this.isDead = true;
               this.playDead();
               _loc14_.titan = false;
               if(this.getCharacterId() == Main.getMainChar().getCharacterId())
               {
                  Main.achievement.updateBattleStat(Main.achievementData.DEATH,1);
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
         if(_loc14_.resurrectionObj[this.getCharacterId()] != null)
         {
            if(_loc14_.titan == false && this.startResurrection == false)
            {
               this.startResurrection = true;
               this.fuckNoBloodline = true;
               _loc2_ = null;
               _loc3_ = {};
               _loc4_ = Central.battle.getDefender();
               _loc5_ = Central.battle.getAttacker();
               if(Central.battle.type == Central.battle.TYPE_NETWORK)
               {
                  if(_loc14_.resurrectionObj[this.getCharacterId()] != null)
                  {
                     if(this.getCharacterId() == Main.getMainChar().getCharacterId())
                     {
                        Central.main.resurrection = true;
                     }
                  }
               }
               _loc2_ = new Point(0,0);
               _loc6_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1022"];
               _loc7_ = {};
               _loc8_ = this.getBloodlineListArr();
               _loc9_ = 0;
               _loc10_ = 0;
               _loc11_ = 0;
               while(_loc11_ < _loc8_.length)
               {
                  if(_loc8_[_loc11_].skill_id == "1022")
                  {
                     _loc9_ = int(_loc8_[_loc11_].level);
                     _loc10_ = int(_loc11_);
                  }
                  _loc11_++;
               }
               _loc12_ = 0;
               while(_loc12_ < 10)
               {
                  if(_loc6_.effect[_loc12_].skill_level == _loc9_)
                  {
                     _loc7_ = _loc6_.effect[_loc12_];
                  }
                  _loc12_++;
               }
               _loc13_ = {};
               _loc13_.id = _loc6_.skill_id;
               _loc13_.dbid = String(_loc6_.skill_id).replace("skill","");
               _loc13_.name = _loc6_.name;
               _loc13_.gold = 0;
               _loc13_.crystal = 0;
               _loc13_.damage = 0;
               _loc13_.rarity = _loc6_.rarity;
               _loc13_.swfName = _loc6_.swf_name;
               _loc13_.description = _loc6_.description;
               _loc13_.cp = 0;
               _loc13_.cooldown = _loc6_.cooldown;
               _loc13_.posType = _loc6_.postype;
               _loc13_.tooltip = _loc6_.tooltip;
               _loc13_.type = _loc6_.type;
               _loc13_.effect = _loc7_;
               _loc13_.level = _loc7_.skill_level;
               _loc13_.premium = _loc6_.premium;
               _loc13_.vendor = _loc6_.vendor;
               _loc13_.train_time = 0;
               _loc13_.bloodline_id = _loc6_.bloodline_id;
               _loc13_.bloodline_type = Central.main.BLOODLINE_DATA["bloodline1"].type;
               _loc3_ = {
                  "action":"bloodline",
                  "skillId":_loc10_,
                  "posType":_loc13_.posType,
                  "cp":0,
                  "dmg":0,
                  "effect":{},
                  "BLSKILLID":_loc13_.id,
                  "BLTYPE":_loc13_.bloodline_type
               };
               _loc14_.copyJutsu = false;
               this.playBloodline(_loc3_,_loc2_);
               this.showOverheadNumber(Timeline.WORD,"+" + _loc14_.resurrectionObj[this.getCharacterId()].hp + " " + String(Central.main.langLib.get(483)).replace("+",""));
               this.showOverheadNumber(Timeline.WORD,"+" + _loc14_.resurrectionObj[this.getCharacterId()].cp + " " + String(Central.main.langLib.get(350)).replace("+",""));
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  _loc5_.resetBuff();
                  _loc4_.resetBuff();
                  this.updateHP(_loc14_.resurrectionObj[this.getCharacterId()].hp);
                  this.updateCP(_loc14_.resurrectionObj[this.getCharacterId()].cp);
                  this.setActiveBuff({});
                  this.setActiveDebuff({});
               }
               _loc14_.resurrectionObj[this.getCharacterId()] = null;
               Battle.getAttacker().setBattleAction(_loc14_);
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
         var _loc1_:* = null;
         var _loc2_:* = null;
         var _loc3_:* = null;
         var _loc4_:* = null;
         if(this.charMc == null)
         {
            Out.error(this,"updateBattleFrame :: charMc is null");
            return;
         }
         var _loc5_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc5_ == null)
         {
            Out.error(this,"updateBattleFrame :: battleFrame is null");
            return;
         }
         _loc5_["nameTxt"].text = Central.main.langLib.titleTxt(TitleData.LV) + this.getLevel() + " " + this.getCharacterName();
         _loc5_["hpBar"].scaleX = this.hp / this.maxHP;
         if(this.anni4Enemy.indexOf(Central.battle.bossId) >= 0 && _loc5_.name == "enemyMc_1")
         {
            _loc5_["hpBar"].filters = [this.dimFilter];
         }
         else
         {
            _loc5_["hpBar"].filters = null;
         }
         Out.debug(this,this.getCharacterName() + " :: detail_box >> " + _loc5_["detail_box"]);
         if(_loc5_["detail_box"])
         {
            _loc5_["detail_box"].visible = false;
            _loc1_ = "";
            _loc2_ = "";
            _loc3_ = "";
            _loc4_ = "";
            if(this.hp >= 10000)
            {
               _loc1_ = Math.round(this.hp / 1000) + "k";
            }
            else
            {
               _loc1_ = String(this.hp);
            }
            if(this.maxHP >= 10000)
            {
               _loc2_ = Math.round(this.maxHP / 1000) + "k";
            }
            else
            {
               _loc2_ = String(this.maxHP);
            }
            if(this.cp >= 10000)
            {
               _loc3_ = Math.round(this.cp / 1000) + "k";
            }
            else
            {
               _loc3_ = String(this.cp);
            }
            if(this.hp >= 10000)
            {
               _loc4_ = Math.round(this.maxCP / 1000) + "k";
            }
            else
            {
               _loc4_ = String(this.maxCP);
            }
            (_loc5_["detail_box"]["txt_hp"] as TextField).text = _loc1_ + "/" + _loc2_;
            (_loc5_["detail_box"]["txt_cp"] as TextField).text = _loc3_ + "/" + _loc4_;
         }
         if(RankData.ALL_RANK.indexOf(this.getData(DBCharacterData.RANK)) >= 0)
         {
            _loc5_["rankIcon"].gotoAndStop(this.getData(DBCharacterData.RANK));
         }
         else
         {
            _loc5_["rankIcon"].visible = false;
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
         return Formula.calcAgility(this,Central.main.BLOODLINE_SKILL_DATA_ARR) + this.speedBonus;
      }
      
      public function get critical() : Number
      {
         return Formula.calcCritical(this,Central.main.BLOODLINE_SKILL_DATA_ARR);
      }
      
      public function get dodge() : Number
      {
         return Formula.calcDodge(this,Central.main.BLOODLINE_SKILL_DATA_ARR);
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
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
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
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc1_["detail_box"])
         {
            (_loc1_["detail_box"] as MovieClip).visible = true;
            GF.moveToFront(_loc1_);
         }
      }
      
      public function hideClassSkillDetail() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc1_["detail_box"])
         {
            (_loc1_["detail_box"] as MovieClip).visible = false;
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
      
      protected function initSkill2003Lv() : void
      {
         var _loc1_:MovieClip = MovieClip(this.charMc.parent);
         if(_loc1_["skill_2003_storage"])
         {
            _loc1_["skill_2003_storage"].visible = false;
         }
      }
   }
}

