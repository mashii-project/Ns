package Combat
{
   import Managers.NinjaSage;
   import Managers.OutfitManager;
   import NinjaSage_fla.Symbol42_64;
   import Storage.Character;
   import Storage.WeaponBuffs;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.utils.getDefinitionByName;
   import flash.utils.setTimeout;
   import id.ninjasage.Log;
   import id.ninjasage.multiplayer.battle.base.CharacterModelBase;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol698")]
   public class CharacterModel extends CharacterModelBase
   {
      
      public var shadow:MovieClip;
      
      public var throw02Mc:Symbol42_64;
      
      public var back:MovieClip;
      
      public var back_hair:MovieClip;
      
      public var head:MovieClip;
      
      public var hitAreaMc:MovieClip;
      
      public var holderMc:MovieClip;
      
      public var left_hand:MovieClip;
      
      public var left_lower_arm:MovieClip;
      
      public var left_lower_leg:MovieClip;
      
      public var left_shoe:MovieClip;
      
      public var left_upper_arm:MovieClip;
      
      public var left_upper_leg:MovieClip;
      
      public var lower_body:MovieClip;
      
      public var right_hand:MovieClip;
      
      public var right_lower_arm:MovieClip;
      
      public var right_lower_leg:MovieClip;
      
      public var right_shoe:MovieClip;
      
      public var right_upper_arm:MovieClip;
      
      public var right_upper_leg:MovieClip;
      
      public var skirt:MovieClip;
      
      public var upper_body:MovieClip;
      
      public var weapon:MovieClip;
      
      public var character_id:int;
      
      public var attack_results:Array;
      
      public var attack_result:Object;
      
      public var for_exam:Boolean;
      
      public var library:*;
      
      public var character_manager:CharacterManager;
      
      public var pet_model:PetModel = null;
      
      public var IS_DODGED:Boolean = false;
      
      public var IS_BLOCK_DAMAGE:Boolean = false;
      
      public var health_manager:HealthManager;
      
      public var actions_manager:ActionsManager;
      
      public var theft_mode:Boolean = false;
      
      public var unyielding_mode:Boolean = false;
      
      public var knowledge_of_time:Object;
      
      public var ultimate_string:Object;
      
      public var debuff_resist:Boolean = false;
      
      public var effects_manager:EffectsManager;
      
      public var are_random_skills_set:Boolean = false;
      
      public var random_skills:Array;
      
      public var IS_CHAOS:Boolean = false;
      
      public var outfits:* = [];
      
      private var isTooltipSkillLoaded:Array = [];
      
      public var action_type:String = "start";
      
      public function CharacterModel(param1:String = "", param2:int = 0, param3:String = "", param4:Boolean = false)
      {
         addFrameScript(339,this.frame340);
         super();
         if(param1 == "" && param2 == 0 && param3 == "" && param4 == false)
         {
            return;
         }
         this.attack_result = {
            "damage":0,
            "effects":[],
            "multi_hit":false,
            "self_target":false
         };
         this.attack_result = {};
         this.random_skills = [];
         this.player_team = param1;
         this.player_number = param2;
         this.player_identification = param3;
         this.for_exam = param4;
         if(!this.for_exam)
         {
            this.health_manager = new HealthManager(this.player_team,this.player_number);
            this.actions_manager = new ActionsManager(this.player_team,this.player_number,this);
            this.effects_manager = new EffectsManager(this.player_team,this.player_number);
            this.library = BattleManager.getMain().getLibrary();
         }
         this.knowledge_of_time = {
            "is_active":false,
            "stored_damage":0
         };
         this.character_id = int(this.player_identification.replace("char_",""));
         this.handlePlayerParentObjects();
         this.setScalingAndSaveStartingPosition();
         this.setModelFramescript();
         if(BattleManager.BATTLE_VARS.BATTLE_MODE == BattleVars.SHADOWWAR_MATCH)
         {
            BattleManager.getMain().amf_manager.service("ShadowWar.executeService",["getEnemyInfo",[Character.char_id,Character.sessionkey,this.character_id]],this.handleCharacterData);
         }
         else
         {
            BattleManager.getMain().amf_manager.service("CharacterService.getInfo",[Character.char_id,Character.sessionkey,this.character_id,BattleManager.BATTLE_VARS.BATTLE_MODE],this.handleCharacterData);
         }
      }
      
      public function handleCharacterData(param1:Object) : *
      {
         var _loc2_:OutfitManager = null;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         param1.char_id = this.character_id;
         _loc6_ = Boolean(param1.character_sets.hasOwnProperty("anims")) ? param1.character_sets.anims : null;
         this.characterAnimations = {
            "dodge":(_loc6_ != null && _loc6_.hasOwnProperty("dodge") ? _loc6_.dodge : "ani_1"),
            "standby":(_loc6_ != null && _loc6_.hasOwnProperty("standby") ? _loc6_.standby : "ani_5"),
            "win":(_loc6_ != null && _loc6_.hasOwnProperty("win") ? _loc6_.win : "ani_7"),
            "dead":(_loc6_ != null && _loc6_.hasOwnProperty("dead") ? _loc6_.dead : "ani_3"),
            "charge":(_loc6_ != null && _loc6_.hasOwnProperty("charge") ? _loc6_.charge : "ani_9"),
            "hit":(_loc6_ != null && _loc6_.hasOwnProperty("hit") ? _loc6_.hit : "ani_10"),
            "run":(_loc6_ != null && _loc6_.hasOwnProperty("run") ? _loc6_.run : "ani_11")
         };
         if("pet_id" in param1.pet_data && param1.pet_data != null && !this.for_exam)
         {
            _loc5_ += 200;
            _loc3_ = param1.pet_data;
            this.pet_model = new PetModel(this.getPlayerTeam(),this.getPlayerNumber(),param1.pet_data.pet_swf,_loc3_);
         }
         if(!this.for_exam)
         {
            this.character_manager = new CharacterManager(param1);
            this.character_manager.setModel(this);
            this.character_info = this.character_manager.getAllCharacterInfo();
            _loc2_ = new OutfitManager();
            if(!Character.is_stickman)
            {
               _loc2_.fillOutfit(this,this.character_manager.getWeapon(),this.character_manager.getBackItem(),this.character_manager.getClothing(),this.character_manager.getHair(),this.character_manager.getFace(),this.character_info.hair_color,this.character_info.skin_color);
            }
            this.outfits.push(_loc2_);
            GF.removeAllChild(this.getMovieClipHolder().charMc);
            this.getMovieClipHolder().charMc.addChild(this);
            this.getMovieClipHolder().charMc.character_model = this;
            this.getMovieClipHolder().visible = true;
            this.health_manager.fillHealth(this.character_info);
            _loc4_ = this.player_number + 1;
            if(this.player_team == "player")
            {
               setTimeout(BattleManager.loadPlayerTeam,_loc5_,_loc4_);
            }
            if(this.player_team != "player")
            {
               setTimeout(BattleManager.loadEnemyTeam,_loc5_,_loc4_);
            }
            this.actions_manager.init();
         }
         else
         {
            this.weapon.visible = false;
            _loc2_ = new OutfitManager();
            if(!Character.is_stickman)
            {
               _loc2_.fillOutfit(this,null,null,Character.character_set,Character.character_hair,Character.character_face,Character.character_color_hair,Character.character_color_skin);
            }
            this.outfits.push(_loc2_);
         }
      }
      
      public function reloadInfo() : *
      {
         this.character_info = this.character_manager.getAllCharacterInfo();
         this.health_manager.fillHealth(this.character_info);
      }
      
      public function get characterClanData() : Object
      {
         return this.character_manager.character.clan;
      }
      
      public function getAccuracy() : int
      {
         var _loc1_:int = 0;
         var _loc2_:Array = this.effects_manager.getActiveBuff("accuracy");
         var _loc3_:Array = this.effects_manager.getEquippedSetForEffects("accuracy");
         var _loc4_:Array = this.effects_manager.getEquippedSetForEffects("accuracy",false);
         var _loc5_:Array = this.effects_manager.getActiveDebuff("accuracy");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"accuracy");
         _loc1_ = BattleManager.modifyChance(_loc3_,"ADD",_loc1_,"accuracy");
         _loc1_ = BattleManager.modifyChance(_loc5_,"RM",_loc1_,"accuracy");
         _loc1_ = BattleManager.modifyChance(_loc4_,"RM",_loc1_,"accuracy");
         var _loc6_:int = this.effects_manager.getIncreaseAccuracyByTalent();
         if(_loc6_ > 0)
         {
            _loc1_ += _loc6_;
         }
         return _loc1_;
      }
      
      public function getDodgeRate() : int
      {
         var _loc1_:int = Math.round(int(5) + Math.round(this.character_manager.getWindAttributes() * 0.4));
         var _loc2_:Array = this.effects_manager.getActiveBuff("dodge");
         var _loc3_:Array = this.effects_manager.getEquippedSetForEffects("dodge");
         var _loc4_:Array = this.effects_manager.getEquippedSetForEffects("dodge",false);
         var _loc5_:Array = this.effects_manager.getActiveDebuff("dodge");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"dodge");
         _loc1_ = BattleManager.modifyChance(_loc3_,"ADD",_loc1_,"dodge");
         _loc1_ = BattleManager.modifyChance(_loc5_,"RM",_loc1_,"dodge");
         _loc1_ = BattleManager.modifyChance(_loc4_,"RM",_loc1_,"dodge");
         _loc1_ += this.effects_manager.getIncreaseDodgeByTalent();
         return int(_loc1_ - (BattleVars.SKILL_USED_ID == "skill_3104" ? this.effects_manager.getIgnoreDodgeBySenjutsu() : 0));
      }
      
      public function getCombustionChance() : int
      {
         var _loc1_:Number = Math.ceil(this.character_manager.getFireAttributes() * 0.4);
         var _loc2_:Array = this.effects_manager.getActiveBuff("combustion");
         var _loc3_:Array = this.effects_manager.getEquippedSetForEffects("combustion");
         var _loc4_:Array = this.effects_manager.getEquippedSetForEffects("combustion",false);
         var _loc5_:Array = this.effects_manager.getActiveDebuff("combustion");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_);
         _loc1_ = BattleManager.modifyChance(_loc3_,"ADD",_loc1_);
         _loc1_ = BattleManager.modifyChance(_loc5_,"RM",_loc1_);
         return BattleManager.modifyChance(_loc4_,"RM",_loc1_);
      }
      
      public function getCriticalChance() : int
      {
         var _loc1_:Number = Math.round(int(5) + Math.round(this.character_manager.getLightningAttributes() * 0.4));
         var _loc2_:Array = this.effects_manager.getActiveBuff("critical");
         var _loc3_:Array = this.effects_manager.getEquippedSetForEffects("critical");
         var _loc4_:Array = this.effects_manager.getActiveDebuff("critical");
         var _loc5_:Array = this.effects_manager.getEquippedSetForEffects("critical",false);
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"critical");
         _loc1_ = BattleManager.modifyChance(_loc3_,"ADD",_loc1_,"critical");
         _loc1_ = BattleManager.modifyChance(_loc4_,"RM",_loc1_,"critical");
         return BattleManager.modifyChance(_loc5_,"RM",_loc1_,"critical");
      }
      
      public function getPurifyChance() : int
      {
         var _loc1_:Number = Math.ceil(this.character_manager.getWaterAttributes() * 0.4);
         var _loc2_:Array = this.effects_manager.getActiveBuff("purify");
         var _loc3_:Array = this.effects_manager.getEquippedSetForEffects("purify");
         var _loc4_:Array = this.effects_manager.getEquippedSetForEffects("purify",false);
         var _loc5_:Array = this.effects_manager.getActiveDebuff("purify");
         _loc1_ = BattleManager.modifyChance(_loc2_,"ADD",_loc1_,"purify");
         _loc1_ = BattleManager.modifyChance(_loc3_,"ADD",_loc1_,"purify");
         _loc1_ = BattleManager.modifyChance(_loc5_,"RM",_loc1_,"purify");
         return BattleManager.modifyChance(_loc4_,"RM",_loc1_,"purify");
      }
      
      public function getMovieClipHolder() : *
      {
         return BattleManager.getBattle()[this.movieclip_holder + this.player_number];
      }
      
      public function attackWithWeapon() : *
      {
         var _loc1_:* = this.library.getItemInfo(this.character_manager.getWeapon());
         var _loc2_:* = "attack_01";
         if("attack_type" in _loc1_)
         {
            _loc2_ = _loc1_.attack_type;
         }
         var _loc3_:int = this.player_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
         var _loc4_:Array = [];
         var _loc5_:Object = this.calculateAttackPosition(_loc3_,_loc2_,_loc4_);
         this.x = _loc5_.x;
         this.y = _loc5_.y;
         this.gotoAndPlay(_loc2_);
      }
      
      override public function handleHitFrame() : *
      {
         var _loc1_:* = this.library.getItemInfo(this.character_manager.getWeapon());
         var _loc2_:* = WeaponBuffs.getCopy(this.character_manager.getWeapon()).effects == null ? [] : WeaponBuffs.getCopy(this.character_manager.getWeapon()).effects;
         var _loc3_:Array = this.effects_manager.hadEffect("disable_weapon_effect") ? [] : _loc2_;
         _loc3_ = BattleManager.getBattle().checkForDisperse(_loc3_);
         var _loc4_:String = this.player_team == "player" ? "enemy" : "player";
         var _loc5_:int = this.player_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
         BattleManager.getBattle().setDefender(_loc4_,_loc5_);
         var _loc6_:int = int(_loc1_.item_damage);
         this.attack_results = [_loc6_,_loc3_,false];
         this.attack_result = {
            "damage":_loc6_,
            "effects":_loc3_,
            "multi_hit":false,
            "self_target":false
         };
         BattleManager.getBattle().weaponAttack();
         this.health_manager.chargePlayer(5,"Weapon");
      }
      
      public function checkBlockDamage() : int
      {
         return this.character_manager.checkBlockDamage();
      }
      
      public function checkIgnoreBlockDamage() : int
      {
         return this.character_manager.checkIgnoreBlockDamage();
      }
      
      public function checkConvertDamage() : Boolean
      {
         return this.character_manager.checkConvertDamage();
      }
      
      public function checkConvertDamageCP() : Boolean
      {
         return this.character_manager.checkConvertDamageCP();
      }
      
      public function getAttackResults() : Array
      {
         return this.attack_results;
      }
      
      public function getAttackResult() : Object
      {
         return this.attack_result;
      }
      
      public function targetIsSleeping() : *
      {
         var target:int = 0;
         var target_model:* = undefined;
         try
         {
            target = this.player_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
            target_model = this.player_team == "player" ? BattleManager.getBattle().enemy_team_players[target] : BattleManager.getBattle().character_team_players[target];
            if(Boolean(target_model.effects_manager.hadEffect("sleep")) || Boolean(target_model.effects_manager.hadEffect("pet_sleep")))
            {
               return true;
            }
         }
         catch(e:*)
         {
         }
         return false;
      }
      
      public function getSkillsCooldown() : *
      {
         return this.skills_with_cooldown;
      }
      
      public function handleRandomSkill(param1:*, param2:*) : *
      {
         var curr_skill_mc:* = undefined;
         var skill_holder:* = param1;
         var num:* = param2;
         var character_skills_mc:Array = this.actions_manager.character_skills_mc;
         if(!this.are_random_skills_set)
         {
            this.are_random_skills_set = true;
            try
            {
               this.random_skills = this.getRandomSequence(0,character_skills_mc.length - 1);
            }
            catch(e:*)
            {
               random_skills = [];
            }
         }
         if(this.random_skills.length > num)
         {
            skill_holder.visible = true;
            skill_holder.cdTxt.text = character_skills_mc[this.random_skills[num]].getCurrentCooldown() > 0 ? character_skills_mc[this.random_skills[num]].getCurrentCooldown() : "";
            if(!this.isTooltipSkillLoaded[num])
            {
               GF.removeAllChild(skill_holder.holder);
               NinjaSage.loadIconSWF("skills",character_skills_mc[this.random_skills[num]].skill_info.skill_id,skill_holder.holder,"icon");
               this.isTooltipSkillLoaded[num] = true;
            }
         }
         else
         {
            skill_holder.visible = false;
         }
      }
      
      internal function copyClip(param1:MovieClip) : *
      {
         var _loc2_:Class = Object(param1).constructor;
         return new _loc2_();
      }
      
      public function getAttack(param1:int = 0, param2:int = -1) : *
      {
         var _loc3_:* = undefined;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Array = this.actions_manager.character_skills_mc;
         var _loc7_:Array = this.actions_manager.character_talent_skills_mc;
         var _loc8_:Array = this.actions_manager.character_senjutsu_skills_mc;
         var _loc9_:SkillHandler = this.actions_manager.class_skill;
         var _loc10_:int = 1;
         var _loc11_:int = -1;
         if(_loc6_.length > 0)
         {
            _loc10_ = 2;
         }
         if(_loc7_.length > 0 && _loc6_.length > 0)
         {
            _loc10_ = NumberUtil.randomInt(0,3) + 2;
         }
         if(param2 != -1 && param1 < 5)
         {
            _loc10_ = param2;
         }
         if(param1 > 10)
         {
            _loc10_ = 1;
         }
         if(this.player_team == "player")
         {
            BattleVars.getRandomPlayerTarget();
         }
         if(this.player_team == "enemy")
         {
            BattleVars.getRandomEnemyTarget();
         }
         var _loc12_:int = this.player_team == "player" ? BattleVars.PLAYER_TARGET : BattleVars.ENEMY_TARGET;
         var _loc13_:Boolean = this.targetIsSleeping();
         if(_loc10_ == 1 && _loc13_)
         {
            _loc10_ = 6;
         }
         if(_loc10_ == 1)
         {
            this.actions_manager.onWeaponAttack();
         }
         else if(_loc10_ == 2)
         {
            _loc11_ = NumberUtil.randomInt(0,_loc6_.length - 1);
            _loc3_ = _loc6_[_loc11_];
            if(_loc3_ == null)
            {
               this.getAttack(param1 + 1,2);
               return;
            }
            _loc4_ = Boolean(_loc3_.setPositionAndAttack(this.player_team,this.player_number,_loc12_,false));
            if(_loc4_)
            {
               _loc5_ = this.actions_manager.onUseSkill(_loc11_,_loc13_);
               if(!_loc5_)
               {
                  this.getAttack(param1 + 1,2);
               }
            }
            else
            {
               this.getAttack(param1 + 1,2);
            }
         }
         else if(_loc10_ == 3)
         {
            _loc11_ = NumberUtil.randomInt(0,_loc7_.length - 1);
            _loc3_ = _loc7_[_loc11_];
            if(_loc3_ == null)
            {
               this.getAttack(param1 + 1,3);
               return;
            }
            _loc4_ = Boolean(_loc3_.setPositionAndAttack(this.player_team,this.player_number,_loc12_,false));
            if(_loc4_)
            {
               _loc5_ = this.actions_manager.useTalentSkill(_loc11_,_loc13_);
               if(!_loc5_)
               {
                  this.getAttack(param1 + 1,3);
               }
            }
            else
            {
               this.getAttack(param1 + 1,3);
            }
         }
         else if(_loc10_ == 4)
         {
            _loc11_ = NumberUtil.randomInt(0,_loc8_.length - 1);
            _loc3_ = _loc8_[_loc11_];
            if(_loc3_ == null)
            {
               this.getAttack(param1 + 1,4);
               return;
            }
            _loc4_ = Boolean(_loc3_.setPositionAndAttack(this.player_team,this.player_number,_loc12_,false));
            if(_loc4_)
            {
               _loc5_ = this.actions_manager.useSenjutsuSkill(_loc11_,_loc13_);
               if(!_loc5_)
               {
                  this.getAttack(param1 + 1,4);
               }
            }
            else
            {
               this.getAttack(param1 + 1,4);
            }
         }
         else if(_loc10_ == 5)
         {
            _loc3_ = _loc9_;
            if(_loc3_ == null)
            {
               this.getAttack(0,1);
               return;
            }
            _loc4_ = Boolean(_loc3_.setPositionAndAttack(this.player_team,this.player_number,_loc12_,false));
            if(_loc4_)
            {
               _loc5_ = this.actions_manager.onUseClassSkill(null);
               if(!_loc5_)
               {
                  this.getAttack(0,1);
               }
            }
            else
            {
               this.getAttack(0,1);
            }
         }
         else if(_loc10_ == 6)
         {
            this.actions_manager.onChargeUsed();
         }
      }
      
      public function handleChaos() : *
      {
         this.actions_manager.handleChaos();
      }
      
      public function handleTease() : *
      {
         this.actions_manager.handleTease();
      }
      
      public function chargePlayer() : *
      {
         this.gotoAndPlay(this.getFrameLabel("charge"));
         this.health_manager.chargePlayer();
      }
      
      override public function weaponAttackFinished() : *
      {
         this.gotoStandby();
         BattleManager.getBattle().weaponAttackFinish();
      }
      
      override public function setScalingAndSaveStartingPosition() : *
      {
         if(!this.for_exam)
         {
            BattleManager.getBattle()[this.movieclip_holder + this.player_number].charMc.scaleX = this.player_team == "player" ? -1 : 1;
         }
         super.setScalingAndSaveStartingPosition();
      }
      
      public function isDead() : Boolean
      {
         return this.health_manager.isDead();
      }
      
      public function getAgility() : Number
      {
         return this.character_manager.getAgility();
      }
      
      public function getPurify() : Number
      {
         return this.character_manager.getPurify();
      }
      
      public function getHead() : MovieClip
      {
         var _loc1_:MovieClip = new (getDefinitionByName("CharHead") as Class)();
         var _loc2_:OutfitManager = new OutfitManager();
         _loc2_.fillHead(_loc1_,this.character_manager.getHair(),this.character_manager.getFace(),this.character_info.hair_color,this.character_info.skin_color);
         this.outfits.push(_loc2_);
         return _loc1_;
      }
      
      public function getLevel() : int
      {
         return this.character_info.character_level;
      }
      
      public function reduceHealth(param1:int) : *
      {
         this.health_manager.reduceHealth(param1);
      }
      
      override public function chargeAnimationFinished() : *
      {
         this.gotoStandby();
         BattleManager.getBattle().agility_bar_manager.startRun();
      }
      
      override public function playAnimation(param1:String) : *
      {
         if(param1 == "hit" || param1 == "dodge")
         {
            this.effects_manager.wakePlayer();
         }
         var _loc2_:String = this.getFrameLabel(param1);
         this.gotoAndPlay(_loc2_);
      }
      
      override public function destroy() : *
      {
         var _loc3_:* = undefined;
         Log.info(this,"destroy",this.player_identification);
         this.characterAnimations = null;
         this.library = null;
         this.character_info = null;
         this.unyielding_mode = null;
         this.ultimate_string = null;
         this.theft_mode = null;
         this.IS_CHAOS = null;
         this.attack_result = null;
         this.isTooltipSkillLoaded = null;
         this.attack_results = null;
         this.skills_with_cooldown = null;
         this.random_skills = null;
         var _loc1_:* = BattleManager.getBattle();
         var _loc2_:String = this.movieclip_holder + String(this.player_number);
         if(_loc1_ && _loc2_ in _loc1_)
         {
            _loc3_ = _loc1_[_loc2_];
            _loc3_.charMc.character_model = null;
            GF.removeAllChild(_loc3_);
            _loc3_ = null;
         }
         _loc1_ = null;
         _loc2_ = null;
         if(this.pet_model)
         {
            this.pet_model.destroy();
         }
         this.pet_model = null;
         GF.destroyArray(this.outfits);
         this.outfits = null;
         if(this.character_manager)
         {
            this.character_manager.destroy();
         }
         this.character_manager = null;
         if(this.health_manager)
         {
            this.health_manager.destroy();
         }
         this.health_manager = null;
         if(this.actions_manager)
         {
            this.actions_manager.destroy();
         }
         this.actions_manager = null;
         if(this.effects_manager)
         {
            this.effects_manager.destroy();
         }
         this.effects_manager = null;
         super.destroy();
         GF.removeAllChild(this);
      }
      
      internal function frame340() : *
      {
         this.stop();
      }
   }
}

