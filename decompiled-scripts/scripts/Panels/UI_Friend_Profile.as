package Panels
{
   import Combat.BattleVars;
   import Managers.NinjaSage;
   import Managers.OutfitManager;
   import Managers.StatManager;
   import Storage.AccessoryBuffs;
   import Storage.BackItemBuffs;
   import Storage.Character;
   import Storage.Library;
   import Storage.PetInfo;
   import Storage.SkillLibrary;
   import Storage.WeaponBuffs;
   import br.com.stimuli.loading.BulkLoader;
   import com.abrahamyan.liquid.ToolTip;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.system.System;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   import id.ninjasage.EventHandler;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol7058")]
   public class UI_Friend_Profile extends MovieClip
   {
      
      public static var check_talent:Boolean = false;
      
      public static var check_senjutsu:Boolean = false;
      
      public var bgSkill:MovieClip;
      
      public var btn_detail:SimpleButton;
      
      public var btn_rename:SimpleButton;
      
      public var clanLogoHolder:MovieClip;
      
      public var classMC:MovieClip;
      
      public var txt_accuracy:TextField;
      
      public var btn_close:SimpleButton;
      
      public var btn_unfriend:SimpleButton;
      
      public var btn_AddFriend:SimpleButton;
      
      public var char_mc:MovieClip;
      
      public var cpBar:MovieClip;
      
      public var element_1:MovieClip;
      
      public var element_2:MovieClip;
      
      public var element_3:MovieClip;
      
      public var emblemMC:MovieClip;
      
      public var hpBar:MovieClip;
      
      public var rankMC:MovieClip;
      
      public var talent_1:MovieClip;
      
      public var talent_2:MovieClip;
      
      public var talent_3:MovieClip;
      
      public var skill_1:MovieClip;
      
      public var skill_2:MovieClip;
      
      public var skill_3:MovieClip;
      
      public var skill_4:MovieClip;
      
      public var skill_5:MovieClip;
      
      public var skill_6:MovieClip;
      
      public var skill_7:MovieClip;
      
      public var skill_8:MovieClip;
      
      public var detailMC:MovieClip;
      
      public var txt_agility:TextField;
      
      public var txt_cp:TextField;
      
      public var txt_crit:TextField;
      
      public var txt_dodge:TextField;
      
      public var txt_earth:TextField;
      
      public var txt_fire:TextField;
      
      public var txt_free:TextField;
      
      public var txt_hp:TextField;
      
      public var txt_id:TextField;
      
      public var txt_lightning:TextField;
      
      public var txt_lvl:TextField;
      
      public var txt_name:TextField;
      
      public var txt_purify:TextField;
      
      public var txt_water:TextField;
      
      public var txt_wind:TextField;
      
      public var txt_xp:TextField;
      
      public var xpBar:MovieClip;
      
      public var profileTitle:TextField;
      
      public var main:*;
      
      public var char_id:*;
      
      private var clan:*;
      
      private var character:*;
      
      private var sets:*;
      
      private var pets:*;
      
      private var points:*;
      
      private var inventory:*;
      
      private var self:UI_Friend_Profile;
      
      private var tooltip:ToolTip;
      
      private var skillInformations:Array = [];
      
      private var confirmation:*;
      
      public var eventHandler:* = new EventHandler();
      
      public var outfit_manager:*;
      
      public var is_sw:Boolean = false;
      
      private var destroyed:* = false;
      
      public function UI_Friend_Profile(param1:*, param2:String, param3:Boolean = false)
      {
         super();
         this.self = this;
         this.main = param1;
         this.is_sw = param3;
         this.outfit_manager = new OutfitManager();
         this.char_id = param2;
         this.tooltip = ToolTip.getInstance();
         this.eventHandler.addListener(this.btn_close,MouseEvent.CLICK,this.closePanel);
         this.eventHandler.addListener(this.btn_detail,MouseEvent.CLICK,this.openDetail);
         this.detailMC.visible = false;
         this.btn_unfriend.visible = false;
         this.btn_AddFriend.visible = false;
         this.loadProfile();
      }
      
      public static function talentPurifyByTalent(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1061:1":1,
            "skill_1061:2":2,
            "skill_1061:3":3,
            "skill_1061:4":4,
            "skill_1061:5":5,
            "skill_1061:6":6,
            "skill_1061:7":7,
            "skill_1061:8":8,
            "skill_1061:9":9,
            "skill_1061:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function talentPurifyByLvlCP(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1051:1":1100,
            "skill_1051:2":1050,
            "skill_1051:3":1000,
            "skill_1051:4":950,
            "skill_1051:5":900,
            "skill_1051:6":850,
            "skill_1051:7":800,
            "skill_1051:8":750,
            "skill_1051:9":725,
            "skill_1051:10":700
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function talentPurifyByLvlHP(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1102:1":1100,
            "skill_1102:2":1075,
            "skill_1102:3":1050,
            "skill_1102:4":1025,
            "skill_1102:5":1000,
            "skill_1102:6":975,
            "skill_1102:7":950,
            "skill_1102:8":900,
            "skill_1102:9":800,
            "skill_1102:10":700
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public static function talentMaxHPFixedByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1046:1":100,
            "skill_1046:2":200,
            "skill_1046:3":300,
            "skill_1046:4":400,
            "skill_1046:5":450,
            "skill_1046:6":500,
            "skill_1046:7":550,
            "skill_1046:8":600,
            "skill_1046:9":650,
            "skill_1046:10":800
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return int(0);
      }
      
      public static function talentMaxHPByMaxCP(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1052:1":5,
            "skill_1052:2":6,
            "skill_1052:3":6,
            "skill_1052:4":7,
            "skill_1052:5":7,
            "skill_1052:6":8,
            "skill_1052:7":8,
            "skill_1052:8":9,
            "skill_1052:9":9,
            "skill_1052:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return int(0);
      }
      
      public function loadProfile() : *
      {
         this.main.loading(true);
         try
         {
            this.main.amf_manager.service("CharacterService.getInfo",[Character.char_id,Character.sessionkey,this.char_id],this.friendProfileCallback);
         }
         catch(e:Error)
         {
            this.main.loading(false);
         }
      }
      
      public function friendProfileCallback(param1:Object) : *
      {
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         this.main.loading(false);
         if(param1.status > 1)
         {
            this.main.getNotice(param1.result);
            return;
         }
         if(param1.status == 0)
         {
            this.main.getError(param1.error);
            return;
         }
         if(param1.clan != null)
         {
            if(param1.clan.banner != null)
            {
               _loc4_ = BulkLoader.getLoader("assets");
               this.clan = param1.clan;
               _loc4_.add(param1.clan.banner,{"id":"clanBanner"});
               _loc4_.addEventListener(BulkLoader.COMPLETE,this.onClanLogoLoaded);
               _loc4_.start();
               _loc4_ = null;
            }
            else
            {
               this.clanLogoHolder.visible = false;
            }
         }
         if(this.char_id != Character.char_id)
         {
            _loc5_ = param1.hasOwnProperty("friend") && param1.friend === true;
            this.btn_unfriend.visible = _loc5_;
            if(!_loc5_)
            {
               this.btn_AddFriend.visible = true;
               this.btn_AddFriend.x -= 150;
            }
            this.eventHandler.addListener(this.btn_unfriend,MouseEvent.CLICK,this.unfriendConfirmation);
            this.eventHandler.addListener(this.btn_AddFriend,MouseEvent.CLICK,this.sendFriendRequest);
         }
         var _loc2_:* = param1.character_data;
         if(_loc2_.character_class != null)
         {
            this.classMC.gotoAndStop(_loc2_.character_class);
         }
         else
         {
            this.classMC.gotoAndStop("classNull");
         }
         if(_loc2_.character_level < 60 && _loc2_.character_class == null && _loc2_.character_rank < 7)
         {
            this.classMC.visible = false;
         }
         this.classMC.changeClassBtn.visible = false;
         this.character = param1.character_data;
         this.sets = param1.character_sets;
         this.points = param1.character_points;
         this.inventory = param1.character_inventory;
         this.pets = param1.pet_data;
         this.profileTitle.text = _loc2_.character_name + "\'s Profile";
         this.txt_id.text = "ID  " + this.char_id;
         this.eventHandler.addListener(this.txt_id,MouseEvent.CLICK,this.onCopyText);
         this.txt_name.htmlText = Character.colorifyText(this.char_id,_loc2_.character_name);
         this.eventHandler.addListener(this.txt_name,MouseEvent.CLICK,this.onCopyText);
         this.txt_lvl.text = "Lv. " + _loc2_.character_level;
         this.rankMC.gotoAndStop(_loc2_.character_rank);
         this.element_1.gotoAndStop(int(_loc2_.character_element_1) + 1);
         this.element_2.gotoAndStop(int(_loc2_.character_element_2) + 1);
         this.element_3.gotoAndStop(int(_loc2_.character_element_3) + 1);
         this.txt_wind.text = String(this.points.atrrib_wind);
         this.txt_fire.text = String(this.points.atrrib_fire);
         this.txt_lightning.text = String(this.points.atrrib_lightning);
         this.txt_water.text = String(this.points.atrrib_water);
         this.txt_earth.text = String(this.points.atrrib_earth);
         var _loc3_:* = new StatManager(this.main).calculate_xp(int(_loc2_.character_level));
         this.txt_hp.text = this.calculate_stats_with_data("hp") + " / " + this.calculate_stats_with_data("hp");
         this.txt_cp.text = this.calculate_stats_with_data("cp") + " / " + this.calculate_stats_with_data("cp");
         this.txt_agility.text = this.calculate_stats_with_data("agility");
         this.txt_crit.text = this.calculate_stats_with_data("critical") + "%";
         this.txt_dodge.text = this.calculate_stats_with_data("dodge") + "%";
         this.txt_purify.text = this.calculate_stats_with_data("purify") + "%";
         this.txt_accuracy.text = this.calculate_stats_with_data("accuracy") + "%";
         this.txt_xp.text = _loc2_.character_xp + " / " + _loc3_;
         this.xpBar.scaleX = int(_loc2_.character_xp) / int(_loc3_);
         this.emblemMC.gotoAndStop(int(param1.account_type) + 1);
         if(_loc2_.character_talent_1)
         {
            this.talent_1.gotoAndStop(_loc2_.character_talent_1);
         }
         else
         {
            this.talent_1.gotoAndStop(3);
         }
         if(_loc2_.character_talent_2)
         {
            this.talent_2.gotoAndStop(_loc2_.character_talent_2);
         }
         else
         {
            this.talent_2.gotoAndStop(4);
         }
         if(_loc2_.character_talent_3)
         {
            this.talent_3.gotoAndStop(_loc2_.character_talent_3);
         }
         else
         {
            this.talent_3.gotoAndStop(4);
         }
         this.outfit_manager.fillOutfit(this.char_mc,this.sets.weapon,this.sets.back_item,this.sets.clothing,this.sets.hairstyle,this.sets.face,this.sets.hair_color,this.sets.skin_color);
         if(this.is_sw)
         {
            this.hideSkills();
         }
         else
         {
            this.loadSkills();
         }
      }
      
      internal function openDetail(param1:MouseEvent) : *
      {
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         this.detailMC.visible = true;
         this.detailMC.nicknameTxt.text = this.character.character_name;
         var _loc2_:Array = [this.sets.hairstyle,this.sets.clothing,this.sets.back_item,this.sets.weapon,this.sets.accessory];
         var _loc3_:* = 0;
         while(_loc3_ < 5)
         {
            GF.removeAllChild(this.detailMC["item" + _loc3_].iconHolder);
            if(_loc2_[_loc3_].split("_")[1] != "00")
            {
               this.detailMC["item" + _loc3_].visible = true;
               NinjaSage.loadIconSWF("items",_loc2_[_loc3_],this.detailMC["item" + _loc3_].iconHolder,"icon");
               _loc4_ = Library.getItemInfo(_loc2_[_loc3_]);
               this.detailMC["item" + _loc3_].tooltip = _loc4_;
               this.detailMC["item" + _loc3_].item_type = _loc4_.item_id.split("_")[0];
               this.eventHandler.addListener(this.detailMC["item" + _loc3_],MouseEvent.ROLL_OVER,this.tooltipOnHover,false,0,true);
               this.eventHandler.addListener(this.detailMC["item" + _loc3_],MouseEvent.ROLL_OUT,this.tooltipOnOut,false,0,true);
            }
            else
            {
               this.detailMC["item" + _loc3_].visible = false;
            }
            _loc3_++;
         }
         if("pet_swf" in this.pets && this.pets.pet_swf != null)
         {
            GF.removeAllChild(this.detailMC["item5"].iconHolder);
            GF.removeAllChild(this.detailMC.petMc.charMc);
            this.detailMC.petTxt.text = this.pets.pet_name;
            NinjaSage.loadIconSWF("pets",this.pets.pet_swf,this.detailMC.item5.iconHolder,"icon");
            NinjaSage.loadIconSWF("pets",this.pets.pet_swf,this.detailMC.petMc.charMc,this.pets.pet_swf);
            _loc5_ = PetInfo.getPetStats(this.pets.pet_swf);
            _loc5_.pet_level_player = this.pets.pet_level;
            this.detailMC["item5"].tooltip = _loc5_;
            this.detailMC["item5"].item_type = _loc5_.pet_id.split("_")[0];
            this.eventHandler.addListener(this.detailMC["item5"],MouseEvent.ROLL_OVER,this.tooltipOnHover,false,0,true);
            this.eventHandler.addListener(this.detailMC["item5"],MouseEvent.ROLL_OUT,this.tooltipOnOut,false,0,true);
            this.detailMC.petMc.charMc.scaleX = 1.2;
            this.detailMC.petMc.charMc.scaleY = 1.2;
         }
         else
         {
            this.detailMC["item5"].visible = false;
         }
         this.outfit_manager.fillOutfit(this.detailMC.char_mc,this.sets.weapon,this.sets.back_item,this.sets.clothing,this.sets.hairstyle,this.sets.face,this.sets.hair_color,this.sets.skin_color);
         this.eventHandler.addListener(this.detailMC.closeBtn,MouseEvent.CLICK,this.closeDetail);
      }
      
      internal function closeDetail(param1:MouseEvent) : *
      {
         this.detailMC.visible = false;
         var _loc2_:* = 0;
         while(_loc2_ < 6)
         {
            GF.removeAllChild(this.detailMC["item" + _loc2_].iconHolder);
            _loc2_++;
         }
         GF.removeAllChild(this.detailMC.petMc.charMc);
         System.gc();
      }
      
      internal function onCopyText(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.currentTarget.name;
         switch(_loc2_)
         {
            case "txt_id":
               System.setClipboard(this.txt_id.text.replace("ID  ",""));
               this.main.showMessage("ID Copied!");
               break;
            case "txt_name":
               System.setClipboard(this.txt_name.text);
               this.main.showMessage("Nickname Copied!");
         }
      }
      
      private function onClanLogoLoaded(param1:*) : *
      {
         BulkLoader.getLoader("assets").removeEventListener(BulkLoader.COMPLETE,this.onClanLogoLoaded);
         this.clanLogoHolder.addChild(BulkLoader.getLoader("assets").getContent("clanBanner",true));
         NinjaSage.showDynamicTooltip(this.clanLogoHolder,"[" + this.clan.id + "] " + this.clan.name);
         this.clanLogoHolder.scaleX = 0.5;
         this.clanLogoHolder.scaleY = 0.5;
      }
      
      protected function calculate_stats(param1:*) : *
      {
         return StatManager.calculate_stats_with_data(param1,this.character.character_level,this.points.atrrib_earth,this.points.atrrib_water,this.points.atrrib_wind,this.points.atrrib_lightning,this.sets.weapon,this.sets.accessory,this.sets.back_item);
      }
      
      public function calculate_stats_with_data(param1:String, param2:* = 0, param3:* = 0, param4:* = 0, param5:* = 0, param6:* = 0, param7:* = "", param8:* = "", param9:* = "") : *
      {
         var _loc10_:Number = NaN;
         var _loc11_:* = undefined;
         var _loc12_:* = undefined;
         var _loc13_:* = undefined;
         var _loc14_:* = undefined;
         var _loc15_:* = undefined;
         var _loc16_:* = undefined;
         var _loc17_:* = undefined;
         check_talent = false;
         check_senjutsu = false;
         if(param7 == "" || param2 == 0)
         {
            check_talent = true;
            check_senjutsu = true;
            param2 = this.character.character_level;
            param3 = this.points.atrrib_earth;
            param4 = this.points.atrrib_water;
            param5 = this.points.atrrib_wind;
            param6 = this.points.atrrib_lightning;
            param7 = this.sets.weapon;
            param9 = this.sets.accessory;
            param8 = this.sets.back_item;
         }
         var _loc18_:* = WeaponBuffs.getWeaponBuff(param7).effects == null ? [] : WeaponBuffs.getWeaponBuff(param7).effects;
         var _loc19_:* = BackItemBuffs.getBackItemBuff(param8).effects == null ? [] : BackItemBuffs.getBackItemBuff(param8).effects;
         var _loc20_:* = AccessoryBuffs.getAccessoryBuff(param9).effects == null ? [] : AccessoryBuffs.getAccessoryBuff(param9).effects;
         var _loc21_:Array = [_loc18_,_loc19_,_loc20_];
         if(param1 == "hp")
         {
            _loc11_ = 60 + int(param2) * 40 + param3 * 30;
            return this.checkEquippedSetNew("hp",_loc11_,_loc21_);
         }
         if(param1 == "cp")
         {
            _loc12_ = _loc10_ = 60 + int(param2) * 40 + param4 * 30;
            return this.checkEquippedSetNew("cp",_loc12_,_loc21_);
         }
         if(param1 == "agility")
         {
            _loc13_ = int(9) + int(param2) + int(param5);
            return this.checkEquippedSetNew("agility",_loc13_,_loc21_);
         }
         if(param1 == "critical")
         {
            _loc14_ = 5 + param6 * 0.4;
            _loc14_ = this.checkEquippedSetNew("critical",_loc14_,_loc21_);
            return _loc14_.toFixed(1);
         }
         if(param1 == "dodge")
         {
            _loc15_ = 5 + param5 * 0.4;
            _loc15_ = this.checkEquippedSetNew("dodge",_loc15_,_loc21_);
            return _loc15_.toFixed(1);
         }
         if(param1 == "purify")
         {
            _loc16_ = 0 + param4 * 0.4;
            _loc16_ = this.checkEquippedSetNew("purify",_loc16_,_loc21_);
            return _loc16_.toFixed(1);
         }
         if(param1 == "accuracy")
         {
            _loc17_ = 0;
            _loc17_ = this.checkEquippedSetNew("accuracy",_loc17_,_loc21_);
            return _loc17_.toFixed(1);
         }
      }
      
      private function applyEffects(param1:Number, param2:Array, param3:Array, param4:Array) : Number
      {
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc7_:int = 0;
         while(_loc7_ < param2.length)
         {
            _loc6_ = param2[_loc7_];
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc5_ = _loc6_[_loc8_];
               if(param3.indexOf(_loc5_.effect) >= 0 || param4.indexOf(_loc5_.effect) >= 0)
               {
                  _loc9_ = int(_loc5_.amount);
                  if(_loc5_.hasOwnProperty("calc_type") && _loc5_.calc_type != null)
                  {
                     _loc10_ = _loc5_.calc_type == "number" ? _loc9_ : int(Math.floor(_loc9_ * param1 / 100));
                  }
                  else
                  {
                     _loc10_ = _loc9_;
                  }
                  if(param3.indexOf(_loc5_.effect) >= 0)
                  {
                     param1 += _loc10_;
                  }
                  if(param4.indexOf(_loc5_.effect) >= 0)
                  {
                     param1 -= _loc10_;
                  }
               }
               _loc8_++;
            }
            _loc7_++;
         }
         return param1;
      }
      
      private function applyMaxEffects(param1:Number, param2:Array, param3:String, param4:String) : Number
      {
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc7_:int = 0;
         while(_loc7_ < param2.length)
         {
            _loc6_ = param2[_loc7_];
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc5_ = _loc6_[_loc8_];
               if(_loc5_.effect == param3 || _loc5_.effect == param4)
               {
                  _loc9_ = int(_loc5_.amount);
                  _loc10_ = _loc5_.calc_type == "number" ? _loc9_ : int(Math.floor(_loc9_ * param1 / 100));
                  if(_loc5_.effect == param3)
                  {
                     param1 += _loc10_;
                  }
                  else
                  {
                     param1 -= _loc10_;
                  }
               }
               _loc8_++;
            }
            _loc7_++;
         }
         return param1;
      }
      
      public function checkEquippedSetNew(param1:*, param2:*, param3:*) : *
      {
         var _loc4_:Object = {
            "agility":{
               "inc":["agility_increase","increase_agility"],
               "dec":["agility_decrease","decrease_agility"]
            },
            "critical":{
               "inc":["critical_increase","increase_critical"],
               "dec":["critical_decrease","decrease_critical"]
            },
            "dodge":{
               "inc":["dodge_increase","increase_dodge"],
               "dec":["dodge_decrease","decrease_dodge"]
            },
            "purify":{
               "inc":["purify_increase","increase_purify"],
               "dec":["decrease_purify","decrease_purify"]
            },
            "accuracy":{
               "inc":["accuracy_increase","increase_accuracy"],
               "dec":["accuracy_decrease","decrease_accuracy"]
            }
         };
         switch(param1)
         {
            case "hp":
               param2 = this.getMaximumHPByMaxCPFromTalent(param2);
               param2 = this.getMaximumHPFixedFromTalent(param2);
               param2 = this.getMaximumHPFromTalent(param2);
               param2 = this.getMaximumHPFromSenjutsu(param2);
               param2 = this.applyMaxEffects(param2,param3,"max_hp_increase","max_hp_decrease");
               break;
            case "cp":
               param2 = this.getMaximumCPFromTalent(param2);
               param2 = this.applyMaxEffects(param2,param3,"max_cp_increase","max_cp_decrease");
               break;
            case "agility":
               param2 = this.getAgilityRateFromTalent(param2);
               param2 = this.applyEffects(param2,param3,_loc4_.agility.inc,_loc4_.agility.dec);
               break;
            case "critical":
               param2 = this.getCriticalRateFromTalent(param2);
               param2 = this.applyEffects(param2,param3,_loc4_.critical.inc,_loc4_.critical.dec);
               break;
            case "dodge":
               param2 = this.getDodgeFromTalent(param2);
               param2 = this.applyEffects(param2,param3,_loc4_.dodge.inc,_loc4_.dodge.dec);
               break;
            case "purify":
               param2 = this.getPurifyRateFromTalent(param2);
               param2 = this.getPurifyRateFromTalentByCP(param2);
               param2 = this.getPurifyRateFromTalentByHP(param2);
               param2 = this.applyEffects(param2,param3,_loc4_.purify.inc,_loc4_.purify.dec);
               break;
            case "accuracy":
               param2 = this.getAccuracyFromTalent(param2);
               param2 = this.applyEffects(param2,param3,_loc4_.accuracy.inc,_loc4_.accuracy.dec);
         }
         return param2;
      }
      
      public function checkEquippedSet(param1:*, param2:*, param3:*, param4:*, param5:*) : *
      {
         var _loc6_:* = 0;
         if(param1 == "hp")
         {
            if(param3 != null)
            {
               param2 = this.maxHpIncrease(param2,param3);
               param2 = this.maxHpDecrease(param2,param3);
            }
            if(param4 != null)
            {
               param2 = this.maxHpIncrease(param2,param4);
               param2 = this.maxHpDecrease(param2,param4);
            }
            if(param5 != null)
            {
               param2 = this.maxHpIncrease(param2,param5);
               param2 = this.maxHpDecrease(param2,param5);
            }
            if(check_talent)
            {
               param2 = this.getMaximumHPFromTalent(param2);
            }
            if(check_senjutsu)
            {
               param2 = this.getMaximumHPFromSenjutsu(param2);
            }
         }
         else if(param1 == "cp")
         {
            if(param3 != null)
            {
               param2 = this.maxCpIncrease(param2,param3);
               param2 = this.maxCpDecrease(param2,param3);
            }
            if(param4 != null)
            {
               param2 = this.maxCpIncrease(param2,param4);
               param2 = this.maxCpDecrease(param2,param4);
            }
            if(param5 != null)
            {
               param2 = this.maxCpIncrease(param2,param5);
               param2 = this.maxCpDecrease(param2,param5);
            }
            if(check_talent)
            {
               param2 = this.getMaximumCPFromTalent(param2);
            }
         }
         else if(param1 == "agility")
         {
            if(param3 != null)
            {
               param2 = this.checkIncreaseAgility(param2,param3);
               param2 = this.checkDecreaseAgility(param2,param3);
            }
            if(param4 != null)
            {
               param2 = this.checkIncreaseAgility(param2,param4);
               param2 = this.checkDecreaseAgility(param2,param4);
            }
            if(param5 != null)
            {
               param2 = this.checkIncreaseAgility(param2,param5);
               param2 = this.checkDecreaseAgility(param2,param5);
            }
            if(check_talent)
            {
               param2 = this.getAgilityRateFromTalent(param2);
            }
         }
         else if(param1 == "critical")
         {
            if(param3 != null)
            {
               param2 = this.checkIncreaseCritical(param2,param3);
               param2 = this.checkDecreaseCritical(param2,param3);
            }
            if(param4 != null)
            {
               param2 = this.checkIncreaseCritical(param2,param4);
               param2 = this.checkDecreaseCritical(param2,param4);
            }
            if(param5 != null)
            {
               param2 = this.checkIncreaseCritical(param2,param5);
               param2 = this.checkDecreaseCritical(param2,param5);
            }
            if(check_talent)
            {
               param2 = this.getCriticalRateFromTalent(param2);
            }
         }
         else if(param1 == "dodge")
         {
            if(param3 != null)
            {
               param2 = this.checkIncreaseDodge(param2,param3);
               param2 = this.checkDecreaseDodge(param2,param3);
            }
            if(param4 != null)
            {
               param2 = this.checkIncreaseDodge(param2,param4);
               param2 = this.checkDecreaseDodge(param2,param4);
            }
            if(param5 != null)
            {
               param2 = this.checkIncreaseDodge(param2,param5);
               param2 = this.checkDecreaseDodge(param2,param5);
            }
            if(check_talent)
            {
               param2 = this.getDodgeFromTalent(param2);
            }
         }
         else if(param1 == "purify")
         {
            if(param3 != null)
            {
               param2 = this.checkIncreasePurify(param2,param3);
               param2 = this.checkDecreasePurify(param2,param3);
            }
            if(param4 != null)
            {
               param2 = this.checkIncreasePurify(param2,param4);
               param2 = this.checkDecreasePurify(param2,param4);
            }
            if(param5 != null)
            {
               param2 = this.checkIncreasePurify(param2,param5);
               param2 = this.checkDecreasePurify(param2,param5);
            }
            if(check_talent)
            {
               param2 = this.getPurifyRateFromTalent(param2);
               param2 = this.getPurifyRateFromTalentByCP(param2);
               param2 = this.getPurifyRateFromTalentByHP(param2);
            }
         }
         return param2;
      }
      
      public function maxHpIncrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_hp_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_hp_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_hp_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public function maxHpDecrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_hp_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_hp_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_hp_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public function maxCpIncrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_cp_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_cp_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_cp_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public function maxCpDecrease(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "max_cp_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "max_cp_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "max_cp_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public function checkIncreaseAgility(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "agility_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "agility_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "agility_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect4" in param2)
         {
            if(param2.effect4 == "agility_increase")
            {
               _loc3_ = param2.amount4;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public function checkDecreaseAgility(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "agility_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "agility_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "agility_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public function checkIncreaseCritical(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "critical_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "critical_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "critical_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public function checkDecreaseCritical(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "critical_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "critical_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "critical_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public function getDodgeFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            if(_loc2_[0] == "skill_1006")
            {
               _loc3_ = _loc2_[1];
            }
            _loc5_++;
         }
         return param1 + int(_loc3_);
      }
      
      public function getCriticalDamageFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentCriticalDamageByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentCriticalDamageByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1009:1":0.1,
            "skill_1009:2":0.2,
            "skill_1009:3":0.3,
            "skill_1009:4":0.4,
            "skill_1009:5":0.5,
            "skill_1009:6":0.6,
            "skill_1009:7":0.7,
            "skill_1009:8":0.8,
            "skill_1009:9":0.9,
            "skill_1009:10":1
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getExtraChargeCPFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentExtraCPByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentExtraCPByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1010:1":3,
            "skill_1010:2":5,
            "skill_1010:3":8,
            "skill_1010:4":10,
            "skill_1010:5":13,
            "skill_1010:6":15,
            "skill_1010:7":18,
            "skill_1010:8":20,
            "skill_1010:9":23,
            "skill_1010:10":25
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getExtraDamageForTaijutsuFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentExtraDmgTaijutsuByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentExtraDmgTaijutsuByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1001:1":1,
            "skill_1001:2":1.5,
            "skill_1001:3":2.4,
            "skill_1001:4":3.7,
            "skill_1001:5":5.4,
            "skill_1001:6":7.6,
            "skill_1001:7":10.1,
            "skill_1001:8":13,
            "skill_1001:9":16.1,
            "skill_1001:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getReduceHPForTaijutsuFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentExtraReduceDmgTaijutsuByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentExtraReduceDmgTaijutsuByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1001:1":10,
            "skill_1001:2":20,
            "skill_1001:3":30,
            "skill_1001:4":40,
            "skill_1001:5":50,
            "skill_1001:6":60,
            "skill_1001:7":70,
            "skill_1001:8":80,
            "skill_1001:9":90,
            "skill_1001:10":100
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getCopyJutsuPrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentCopyJutsuPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentCopyJutsuPrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1018:1":1,
            "skill_1018:2":2,
            "skill_1018:3":3,
            "skill_1018:4":5,
            "skill_1018:5":7,
            "skill_1018:6":10,
            "skill_1018:7":13,
            "skill_1018:8":16,
            "skill_1018:9":21,
            "skill_1018:10":25
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getCopyGenjutsuPrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentCopyGenjutsuPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentCopyGenjutsuPrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1019:1":1,
            "skill_1019:2":2,
            "skill_1019:3":3,
            "skill_1019:4":5,
            "skill_1019:5":8,
            "skill_1019:6":11,
            "skill_1019:7":15,
            "skill_1019:8":19,
            "skill_1019:9":24,
            "skill_1019:10":30
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getHPCPRevivePrcFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentHPCPRevivePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentHPCPRevivePrcByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1023:1":2,
            "skill_1023:2":3,
            "skill_1023:3":5,
            "skill_1023:4":7,
            "skill_1023:5":11,
            "skill_1023:6":15,
            "skill_1023:7":20,
            "skill_1023:8":26,
            "skill_1023:9":32,
            "skill_1023:10":40
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getReboundChanceFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentReboundChanceByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentReboundChanceByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1007:1":13,
            "skill_1007:2":19,
            "skill_1007:3":25,
            "skill_1007:4":31,
            "skill_1007:5":37,
            "skill_1007:6":44,
            "skill_1007:7":51,
            "skill_1007:8":58,
            "skill_1007:9":64,
            "skill_1007:10":71
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getStunChanceFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentStunChanceByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function talentStunChanceByLvl(param1:*, param2:*) : *
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1007:1":5,
            "skill_1007:2":12,
            "skill_1007:3":18,
            "skill_1007:4":22,
            "skill_1007:5":28,
            "skill_1007:6":34,
            "skill_1007:7":40,
            "skill_1007:8":46,
            "skill_1007:9":52,
            "skill_1007:10":60
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return 0;
      }
      
      public function getReduceDamagePercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentReduceDamagePrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public function talentReduceDamagePrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1014:1":1,
            "skill_1014:2":1,
            "skill_1014:3":1,
            "skill_1014:4":2,
            "skill_1014:5":2,
            "skill_1014:6":3,
            "skill_1014:7":3,
            "skill_1014:8":4,
            "skill_1014:9":4,
            "skill_1014:10":5,
            "skill_1024:1":1,
            "skill_1024:2":2,
            "skill_1024:3":3,
            "skill_1024:4":4,
            "skill_1024:5":5,
            "skill_1024:6":6,
            "skill_1024:7":7,
            "skill_1024:8":8,
            "skill_1024:9":9,
            "skill_1024:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getHPRecoverPercentUnder50PRCFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentHPRPUnder50PrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public function talentHPRPUnder50PrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1024:1":1,
            "skill_1024:2":1,
            "skill_1024:3":1,
            "skill_1024:4":2,
            "skill_1024:5":2,
            "skill_1024:6":2,
            "skill_1024:7":3,
            "skill_1024:8":3,
            "skill_1024:9":3,
            "skill_1024:10":4
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getReboundDamagePercentAndAmountFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:Array = [0,0];
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc1_ = _loc4_[_loc5_].split(":");
            _loc2_ = this.talentReboundDamagePrcAndAmtByLvl(_loc1_[0],_loc1_[1]);
            _loc3_[0] += _loc2_[0];
            _loc3_[1] += _loc2_[1];
            _loc5_++;
         }
         return _loc3_;
      }
      
      public function talentReboundDamagePrcAndAmtByLvl(param1:*, param2:*) : Array
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1015:1":[1,3],
            "skill_1015:2":[3,5],
            "skill_1015:3":[5,7],
            "skill_1015:4":[7,10],
            "skill_1015:5":[9,14],
            "skill_1015:6":[11,18],
            "skill_1015:7":[13,22],
            "skill_1015:8":[15,28],
            "skill_1015:9":[17,36],
            "skill_1015:10":[19,50]
         };
         if(_loc3_ in _loc4_)
         {
            return _loc4_[_loc3_];
         }
         return [0,0];
      }
      
      public function getStunResistPercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentStunResistPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public function talentStunResistPrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1014:1":1,
            "skill_1014:2":2,
            "skill_1014:3":3,
            "skill_1014:4":4,
            "skill_1014:5":6,
            "skill_1014:6":8,
            "skill_1014:7":11,
            "skill_1014:8":14,
            "skill_1014:9":17,
            "skill_1014:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getChanceToRecoverHPByAttackFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentRecoverHPPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public function talentRecoverHPPrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1025:1":2,
            "skill_1025:2":4,
            "skill_1025:3":6,
            "skill_1025:4":8,
            "skill_1025:5":10,
            "skill_1025:6":12,
            "skill_1025:7":14,
            "skill_1025:8":16,
            "skill_1025:9":18,
            "skill_1025:10":20
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getPoisonResistPercentFromTalent() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc3_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc3_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc1_ = _loc3_[_loc4_].split(":");
            _loc2_ += this.talentPoisonResistPrcByLvl(_loc1_[0],_loc1_[1]);
            _loc4_++;
         }
         return int(_loc2_);
      }
      
      public function talentPoisonResistPrcByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1025:1":100,
            "skill_1025:2":100,
            "skill_1025:3":100,
            "skill_1025:4":100,
            "skill_1025:5":100,
            "skill_1025:6":100,
            "skill_1025:7":100,
            "skill_1025:8":100,
            "skill_1025:9":100,
            "skill_1025:10":100
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getCriticalRateFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += this.talentCriticalByLvl(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         return param1 + int(_loc3_);
      }
      
      public function talentCriticalByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1009:1":1,
            "skill_1009:2":1,
            "skill_1009:3":1,
            "skill_1009:4":2,
            "skill_1009:5":2,
            "skill_1009:6":3,
            "skill_1009:7":3,
            "skill_1009:8":4,
            "skill_1009:9":4,
            "skill_1009:10":5
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getAccuracyFromTalent(param1:int) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += this.talentAccuracyByLvl(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         param1 += _loc3_;
         return int(param1);
      }
      
      public function talentAccuracyByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = param1 + ":" + param2;
         var _loc4_:* = {
            "skill_1006:1":1,
            "skill_1006:2":2,
            "skill_1006:3":3,
            "skill_1006:4":4,
            "skill_1006:5":5,
            "skill_1006:6":6,
            "skill_1006:7":7,
            "skill_1006:8":8,
            "skill_1006:9":9,
            "skill_1006:10":10
         };
         if(_loc3_ in _loc4_)
         {
            return int(_loc4_[_loc3_]);
         }
         return int(0);
      }
      
      public function getPurifyRateFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentPurifyByTalent(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         return param1 + _loc3_;
      }
      
      public function getPurifyRateFromTalentByCP(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentPurifyByLvlCP(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         var _loc6_:int = Math.round(this.calculate_stats_with_data("cp") / _loc3_);
         return param1 + _loc6_;
      }
      
      public function getPurifyRateFromTalentByHP(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentPurifyByLvlHP(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         var _loc6_:int = Math.round(this.calculate_stats_with_data("hp") / _loc3_);
         return param1 + _loc6_;
      }
      
      public function getAgilityRateFromTalent(param1:int) : int
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc2_:Array = [{
            "key":"skill_1003:1",
            "value":1
         },{
            "key":"skill_1003:2",
            "value":2
         },{
            "key":"skill_1003:3",
            "value":3
         },{
            "key":"skill_1003:4",
            "value":4
         },{
            "key":"skill_1003:5",
            "value":6
         },{
            "key":"skill_1003:6",
            "value":8
         },{
            "key":"skill_1003:7",
            "value":11
         },{
            "key":"skill_1003:8",
            "value":14
         },{
            "key":"skill_1003:9",
            "value":17
         },{
            "key":"skill_1003:10",
            "value":20
         }];
         if(this.inventory.char_talent_skills == null || this.inventory.char_talent_skills == "")
         {
            return param1;
         }
         var _loc3_:Array = this.inventory.char_talent_skills.indexOf(",") >= 0 ? this.inventory.char_talent_skills.split(",") : [this.inventory.char_talent_skills];
         var _loc4_:int = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc7_ = String(_loc3_[_loc5_]);
            _loc6_ = 0;
            while(_loc6_ < _loc2_.length)
            {
               if(_loc2_[_loc6_].key == _loc7_)
               {
                  _loc4_ += int(_loc2_[_loc6_].value);
                  break;
               }
               _loc6_++;
            }
            _loc5_++;
         }
         return param1 + Math.floor(param1 * _loc4_ / 100);
      }
      
      public function getMaximumCPFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += this.talentMaxCPByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return int(int(param1) + int(_loc3_));
      }
      
      public function talentMaxCPByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_1010:1":2,
            "skill_1010:2":4,
            "skill_1010:3":6,
            "skill_1010:4":8,
            "skill_1010:5":10,
            "skill_1010:6":12,
            "skill_1010:7":14,
            "skill_1010:8":16,
            "skill_1010:9":18,
            "skill_1010:10":20
         };
         if(param1 in _loc3_)
         {
            return Math.floor(param2 * _loc3_[param1] / 100);
         }
         return int(0);
      }
      
      public function getMaximumHPFixedFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentMaxHPFixedByLvl(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         return param1 + _loc3_;
      }
      
      public function getMaximumHPByMaxCPFromTalent(param1:int) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += talentMaxHPByMaxCP(_loc2_[0],_loc2_[1]);
            _loc5_++;
         }
         var _loc6_:int = Math.round(this.calculate_stats_with_data("cp") * _loc3_ / 100);
         return param1 + _loc6_;
      }
      
      public function getMaximumHPFromTalent(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_talent_skills != "")
         {
            if(this.inventory.char_talent_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_talent_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_talent_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += this.talentMaxHPByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return int(int(param1) + int(_loc3_));
      }
      
      public function talentMaxHPByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_1003:1":1,
            "skill_1003:2":2,
            "skill_1003:3":3,
            "skill_1003:4":4,
            "skill_1003:5":5,
            "skill_1003:6":6,
            "skill_1003:7":7,
            "skill_1003:8":8,
            "skill_1003:9":9,
            "skill_1003:10":10
         };
         if(param1 in _loc3_)
         {
            return Math.floor(param2 * _loc3_[param1] / 100);
         }
         return int(0);
      }
      
      public function getMaximumHPFromSenjutsu(param1:*) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         if(this.inventory.char_senjutsu_skills != "")
         {
            if(this.inventory.char_senjutsu_skills.indexOf(",") >= 0)
            {
               _loc4_ = this.inventory.char_senjutsu_skills.split(",");
            }
            else
            {
               _loc4_ = [this.inventory.char_senjutsu_skills];
            }
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc4_[_loc5_].split(":");
            _loc3_ += this.senjutsuMaxHPByLvl(_loc4_[_loc5_],param1);
            _loc5_++;
         }
         return int(int(param1) + int(_loc3_));
      }
      
      public function senjutsuMaxHPByLvl(param1:*, param2:*) : int
      {
         var _loc3_:* = {
            "skill_3001:1":5,
            "skill_3001:2":5,
            "skill_3001:3":6,
            "skill_3001:4":6,
            "skill_3001:5":7,
            "skill_3001:6":8,
            "skill_3001:7":9,
            "skill_3001:8":10,
            "skill_3001:9":11,
            "skill_3001:10":12
         };
         if(param1 in _loc3_)
         {
            return Math.floor(param2 * _loc3_[param1] / 100);
         }
         return int(0);
      }
      
      public function checkIncreaseDodge(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "dodge_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "dodge_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "dodge_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public function checkDecreaseDodge(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "dodge_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "dodge_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "dodge_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      public function checkIncreasePurify(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "purify_increase")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 += _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "purify_increase")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "purify_increase")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 += _loc3_;
            }
         }
         return param1;
      }
      
      public function checkDecreasePurify(param1:*, param2:*) : *
      {
         var _loc3_:* = undefined;
         if(param2.effect == "purify_decrease")
         {
            _loc3_ = param2.amount;
            if(param2.type == "percent")
            {
               _loc3_ = Math.floor(param1 * _loc3_ / 100);
            }
            param1 -= _loc3_;
         }
         if("effect2" in param2)
         {
            if(param2.effect2 == "purify_decrease")
            {
               _loc3_ = param2.amount2;
               if(param2.type2 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         if("effect3" in param2)
         {
            if(param2.effect3 == "purify_decrease")
            {
               _loc3_ = param2.amount3;
               if(param2.type3 == "percent")
               {
                  _loc3_ = Math.floor(param1 * _loc3_ / 100);
               }
               param1 -= _loc3_;
            }
         }
         return param1;
      }
      
      private function hideSkills() : void
      {
         this.bgSkill.visible = false;
         var _loc1_:* = 1;
         while(_loc1_ < 9)
         {
            this["skill_" + _loc1_].visible = false;
            _loc1_++;
         }
      }
      
      protected function loadSkills() : *
      {
         var _loc3_:* = undefined;
         var _loc1_:* = this.sets.skills.split(",");
         var _loc2_:* = 1;
         while(_loc2_ < 9)
         {
            if(_loc2_ <= _loc1_.length)
            {
               _loc3_ = SkillLibrary.getSkillInfo(_loc1_[_loc2_ - 1]);
               if(_loc3_.item_id == "null")
               {
                  return;
               }
               this["skill_" + _loc2_].tooltip = _loc3_;
               this["skill_" + _loc2_].item_type = _loc3_.skill_id.split("_")[0];
               this.eventHandler.addListener(this["skill_" + _loc2_],MouseEvent.ROLL_OVER,this.tooltipOnHover,false,0,true);
               this.eventHandler.addListener(this["skill_" + _loc2_],MouseEvent.ROLL_OUT,this.tooltipOnOut,false,0,true);
               NinjaSage.loadIconSWF("skills",_loc1_[_loc2_ - 1],this["skill_" + _loc2_]);
            }
            _loc2_++;
         }
      }
      
      protected function unfriendConfirmation(param1:MouseEvent) : *
      {
         var e:MouseEvent = param1;
         this.confirmation = getDefinitionByName("Popups.Confirmation") as Class;
         this.confirmation = new this.confirmation();
         this.confirmation.txtMc.txt.text = "Are you sure want to unfriend " + this.character.character_name + "?";
         this.confirmation.btn_close.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):*
         {
            removeChild(self.confirmation);
         });
         this.confirmation.btn_confirm.addEventListener(MouseEvent.CLICK,this.unfriendCharacter);
         addChild(this.confirmation);
      }
      
      protected function unfriendCharacter(param1:MouseEvent) : void
      {
         try
         {
            removeChild(this.confirmation);
            this.main.amf_manager.service("FriendService.removeFriend",[Character.char_id,Character.sessionkey,this.char_id],this.unfriendCallback);
         }
         catch(e:Error)
         {
            this.main.loading(false);
         }
      }
      
      public function unfriendCallback(param1:Object) : *
      {
         if(param1.status > 1)
         {
            this.main.getNotice(param1.result);
            return;
         }
         if(param1.status == 0)
         {
            this.main.getError(param1.error);
            return;
         }
         this.main.giveMessage(param1.result);
         this.closePanel(null);
      }
      
      public function sendFriendRequest(param1:MouseEvent) : *
      {
         this.main.amf_manager.service("FriendService.addFriend",[Character.char_id,Character.sessionkey,this.char_id],this.onFriendRequestSent);
      }
      
      public function onFriendRequestSent(param1:Object) : *
      {
         if(param1.status == 1)
         {
            this.main.showMessage(param1.result);
         }
         else if(param1.status > 1)
         {
            this.main.showMessage(param1.result);
         }
         else
         {
            this.main.getError(param1.error);
         }
      }
      
      private function tooltipOnHover(param1:MouseEvent) : *
      {
         var _loc2_:* = undefined;
         switch(param1.currentTarget.item_type)
         {
            case "skill":
               _loc2_ = "" + param1.currentTarget.tooltip.skill_name + "\n(Skill)\n" + "\nLevel " + param1.currentTarget.tooltip.skill_level + "\n<font color=\"#ff0000\">Damage: " + param1.currentTarget.tooltip.skill_damage + "</font>\n<font color=\"#0000ff\">CP Cost: " + param1.currentTarget.tooltip.skill_cp_cost + "</font>\n<font color=\"#ffcc00\">Cooldown: " + param1.currentTarget.tooltip.skill_cooldown + "</font>\n\n" + param1.currentTarget.tooltip.skill_description;
               break;
            case "wpn":
               _loc2_ = "" + param1.currentTarget.tooltip.item_name + "\n(Weapon)\n" + "\nLevel " + param1.currentTarget.tooltip.item_level + "\n<font color=\"#ff0000\">Damage: " + param1.currentTarget.tooltip.item_damage + "</font>\n\n" + param1.currentTarget.tooltip.item_description;
               break;
            case "back":
               _loc2_ = "" + param1.currentTarget.tooltip.item_name + "\n(Back Item)\n" + "\nLevel " + param1.currentTarget.tooltip.item_level + "\n\n" + param1.currentTarget.tooltip.item_description;
               break;
            case "set":
               _loc2_ = "" + param1.currentTarget.tooltip.item_name + "\n(Clothes)\n" + "\nLevel " + param1.currentTarget.tooltip.item_level + "\n\n" + param1.currentTarget.tooltip.item_description;
               break;
            case "hair":
               _loc2_ = "" + param1.currentTarget.tooltip.item_name + "\n(Hairstyle)\n" + "\nLevel " + param1.currentTarget.tooltip.item_level + "\n\n" + param1.currentTarget.tooltip.item_description;
               break;
            case "accessory":
               _loc2_ = "" + param1.currentTarget.tooltip.item_name + "\n(Accessory)\n" + "\nLevel " + param1.currentTarget.tooltip.item_level + "\n\n" + param1.currentTarget.tooltip.item_description;
               break;
            case "pet":
               _loc2_ = "" + param1.currentTarget.tooltip.pet_name + "\n(Pet)\n" + "\nLevel " + param1.currentTarget.tooltip.pet_level_player + "\n\n" + param1.currentTarget.tooltip.description;
         }
         this.addChild(this.tooltip);
         this.tooltip.followMouse = true;
         this.tooltip.fixedWidth = 350;
         this.tooltip.multiLine = true;
         this.tooltip.show(_loc2_);
      }
      
      internal function tooltipOnOut(param1:MouseEvent) : void
      {
         this.tooltip.hide();
      }
      
      internal function closePanel(param1:MouseEvent) : void
      {
         if(this.destroyed)
         {
            return;
         }
         this.destroyed = true;
         parent.removeChild(this);
         this.outfit_manager.destroy();
         this.outfit_manager = null;
         if(!BattleVars.MATCH_RUNNING)
         {
            BulkLoader.getLoader("assets").removeAll();
         }
         GF.removeAllChild(this.char_mc);
         this.char_mc = null;
         this.eventHandler.removeAllEventListeners();
         this.eventHandler = null;
         this.tooltip.destroy();
         this.clan = null;
         this.character = null;
         this.sets = null;
         this.pets = null;
         this.points = null;
         this.inventory = null;
         this.skillInformations = [];
         this.confirmation = null;
         this.tooltip = null;
         this.self = null;
         this.main = null;
         var _loc2_:* = 1;
         while(_loc2_ < 9)
         {
            GF.removeAllChild(this["skill_" + _loc2_].iconHolder);
            _loc2_++;
         }
         NinjaSage.clearDynamicTooltip(this.clanLogoHolder);
         NinjaSage.clearLoader();
         NinjaSage.clearEventListener();
         System.gc();
         GF.removeAllChild(this);
      }
   }
}

