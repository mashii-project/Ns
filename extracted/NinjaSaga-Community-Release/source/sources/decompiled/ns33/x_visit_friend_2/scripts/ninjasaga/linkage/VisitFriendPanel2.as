package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.utils.Timer;
   import gs.TweenLite;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.Skill;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   import ninjasaga.dbclass.DBCharacter;
   import ninjasaga.linkage.panel.Achievement;
   
   [SWF(width="960", height="550", backgroundColor="#333333", frameRate="24")]
   public class VisitFriendPanel2 extends MovieClip
   {
      
      private static var BODY_SET_BOY:Object;
      
      private static var BODY_SET_GIRL:Object;
      
      private static const MAX_PROGRESS:uint = 8;
      
      public var profileMC:MovieClip;
      
      public var menuMC:MovieClip;
      
      public var leftBtn:SimpleButton;
      
      public var rightBtn:SimpleButton;
      
      public var learnMC:MovieClip;
      
      public var achievementMC:Achievement;
      
      public var progressMc:UIModule_TrainTimer;
      
      public var backBtn:SimpleButton;
      
      public var panelMC:MovieClip;
      
      private const skillProfileBtn:Array = ["idle","nextElement","wind","fire","lightning","earth","water"];
      
      private const telentBtn:Array = ["learnExTalent","learnSecretTalent","extremeTalent","secretTalent","mirrorEye","eight","darkEye","deadBone","demonSound","lava","shadow","forest","ice"];
      
      private const upgradeArr:Array = ["hp","cp","ap"];
      
      private const SKILL_TYPE_BUTTONS:Array = ["btnWind","btnFire","btnLightning","btnEarth","btnWater","btnTaijutsu","btnGenjutsu"];
      
      private const TOOLTIP_BUTTONS:Array = ["wind","fire","lightning","earth","water","agility","critical","dodge"];
      
      private const ATTRIBUTE_TOOLTIPS:Object = {
         "fire":Central.main.langLib.get(245),
         "water":Central.main.langLib.get(246),
         "wind":Central.main.langLib.get(247),
         "lightning":Central.main.langLib.get(248),
         "earth":Central.main.langLib.get(249),
         "agility":Central.main.langLib.get(250),
         "critical":Central.main.langLib.get(251),
         "dodge":Central.main.langLib.get(252),
         "ap":Central.main.langLib.get(253)
      };
      
      internal var localTestMode:Boolean = false;
      
      internal var panelPosition:uint = 1;
      
      internal var modelCharArr:Array;
      
      internal var modelCharClothingArr:Array;
      
      internal var clothingHolderArr:Array;
      
      private var visitCharacterId:uint;
      
      private var visitFacebookId:String;
      
      private var sessionKey:String;
      
      private var uid:String;
      
      private var myCharacterId:int;
      
      private var targetCharacterId:int;
      
      private var targetChar:*;
      
      private var myChar:*;
      
      private var targetCharPet:*;
      
      private var targetCharAccount:Object;
      
      private var loadingChar:*;
      
      private var library:MovieClip;
      
      private var message:String;
      
      private var currentLearnMc:*;
      
      private const ICON_SCALE:Number = 1;
      
      private const SKILL_PER_PAGE:uint = 6;
      
      private const SKILL_TYPE:Array = ["wind","fire","lightning","earth","water"];
      
      private const ALL_NINJUTSU_TYPES:Array = ["wind","fire","lightning","earth","water","taijutsu","genjutsu"];
      
      private const SKILL_TYPE_BUTTON_ARR:Array = ["btnWind","btnFire","btnLightning","btnEarth","btnWater","btnTaijutsu","btnGenjutsu"];
      
      private const SKILL_TYPE_BUTTON_NAME_ARR:Array = [ButtonData.WIND,ButtonData.FIRE,ButtonData.THUNDER,ButtonData.EARTH,ButtonData.WATER,ButtonData.TAIJUTSU,ButtonData.GENJUTSU];
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var selectedSkill:Object = null;
      
      private var selectedSkillTypeButton:MovieClip;
      
      private var selectedSkillType:String;
      
      private var selectedSkillButton:MovieClip;
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var hour:int = 0;
      
      private var mintue:int = 0;
      
      private var second:int = 0;
      
      private var timer:Timer;
      
      private var loadedSkill:MovieClip;
      
      private var salt:String;
      
      private var fbSig:String = "";
      
      private var HOST:String;
      
      private var isSelectBtn:Boolean;
      
      private var isSelectBtnPress:Boolean;
      
      private var targetPumpkinPower:uint = 0;
      
      private var isRequestToday:Boolean = false;
      
      public function VisitFriendPanel2()
      {
         addFrameScript(0,this.frame1,6,this.frame7,25,this.frame26);
         super();
         this.visitCharacterId = Central.panel.getInstance().visitCharacterId;
         this.visitFacebookId = Central.panel.getInstance().visitFacebookId;
      }
      
      public static function getBodySetBoy() : Object
      {
         return BODY_SET_BOY;
      }
      
      public static function getBodySetGirl() : Object
      {
         return BODY_SET_GIRL;
      }
      
      public function show() : void
      {
         this.targetChar = Central.main.getMainChar();
         this.myChar = Central.main.getMainChar();
         if(this.localTestMode)
         {
            this.gotoShow();
         }
         else
         {
            this.amfGetCharacter(this.visitCharacterId);
         }
      }
      
      public function gotoShow() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoEquip(param1:MouseEvent) : void
      {
         this.hide();
         Central.main.mapMenu.gotoAndPlay(Timeline.SKILL);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.stopTrainingTimer();
         Central.panel.getInstance().hide(this);
      }
      
      public function stopTrainingTimer() : void
      {
         this["progressMc"].stopTrainSkillModule();
      }
      
      public function onIdle() : void
      {
         this.stop();
         this.modelCharArr = [];
         this.modelCharClothingArr = [];
         this.clothingHolderArr = [];
      }
      
      public function onProfile() : void
      {
         var _loc1_:uint = 0;
         this.stop();
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_VISIT_FRIEND,Central.main.tracking.TRACK_VISIT_CLICK,Central.main.tracking.TRACK_VISIT_PROFILE);
         var _loc2_:MovieClip = this["profileMC"];
         var _loc3_:* = this.targetChar;
         _loc2_["btnClose"].addEventListener(MouseEvent.CLICK,this.onBtnCloseProfile);
         _loc2_["rankIcon"].gotoAndStop(_loc3_.getData(DBCharacterData.RANK));
         switch(_loc3_.getData(DBCharacterData.RANK))
         {
            case 1:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
               break;
            case 2:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
               break;
            case 3:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
               break;
            case 4:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
               break;
            case 5:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
               break;
            case 6:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
               break;
            case 7:
               Central.main.showDynamicTooltip(_loc2_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
         }
         _loc1_ = uint(_loc3_.getData(DBCharacterData.CONTROL));
         switch(_loc1_)
         {
            case 0:
               _loc2_["iconMC"].gotoAndStop("idle");
               break;
            case 1:
               _loc2_["iconMC"].gotoAndStop("class1");
               break;
            case 2:
               _loc2_["iconMC"].gotoAndStop("class2");
               break;
            case 3:
               _loc2_["iconMC"].gotoAndStop("class3");
               break;
            case 4:
               _loc2_["iconMC"].gotoAndStop("class4");
               break;
            case 5:
               _loc2_["iconMC"].gotoAndStop("class5");
         }
         if(_loc1_ > 0)
         {
            Central.main.showDynamicTooltip(_loc2_["iconMC"],String("<font size=\'16\'>" + Central.main.langLib.get(1580)[_loc1_ - 1] + "</font>"));
         }
         _loc2_["nameTxt"].text = _loc3_.getCharacterName();
         _loc2_["lvTxt"].text = _loc3_.getData("character_level");
         Central.main.showDynamicTooltip(_loc2_["hpMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1585)[0] + "</font>"));
         Central.main.showDynamicTooltip(_loc2_["cpMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1585)[1] + "</font>"));
         Central.main.showDynamicTooltip(_loc2_["xpMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1585)[2] + "</font>"));
         _loc2_["xpTxt"].text = _loc3_.getData(DBCharacterData.XP) - Formula.getXpByLv(_loc3_.getLevel()) + " / " + (Formula.getXpByLv(_loc3_.getLevel() + 1) - Formula.getXpByLv(_loc3_.getLevel()));
         _loc2_["xpBar"].scaleX = (_loc3_.getData(DBCharacterData.XP) - Formula.getXpByLv(_loc3_.getLevel())) / (Formula.getXpByLv(_loc3_.getLevel() + 1) - Formula.getXpByLv(_loc3_.getLevel()));
         _loc3_.playStand();
         var _loc4_:MovieClip = new MovieClip();
         _loc4_ = _loc3_.getSwf();
         _loc2_["charMc"].addChild(_loc4_);
         var _loc5_:MovieClip = new MovieClip();
         _loc5_ = _loc3_.getHead();
         _loc2_["headIcon"].addChild(_loc5_);
         _loc1_ = 0;
         while(_loc1_ < this.TOOLTIP_BUTTONS.length)
         {
            Central.main.showDynamicTooltip(_loc2_[this.TOOLTIP_BUTTONS[_loc1_] + "Tooltip"],String("<font size=\'16\'>" + this.ATTRIBUTE_TOOLTIPS[this.TOOLTIP_BUTTONS[_loc1_]] + "</font>"));
            _loc1_++;
         }
         _loc2_["lbl_profile_title"].text = Central.main.langLib.titleTxt(TitleData.PROFILE);
         _loc2_["lbl_lv"].text = Central.main.langLib.titleTxt(TitleData.LV) + ".";
         _loc2_["lbl_agility"].text = Central.main.langLib.titleTxt(TitleData.AGILITY) + " :";
         _loc2_["lbl_critical"].text = Central.main.langLib.titleTxt(TitleData.CRITICAL) + " :";
         _loc2_["lbl_dodge"].text = Central.main.langLib.titleTxt(TitleData.DODGE) + " :";
         _loc2_["lbl_wind"].text = Central.main.langLib.titleTxt(TitleData.WIND);
         _loc2_["lbl_fire"].text = Central.main.langLib.titleTxt(TitleData.FIRE);
         _loc2_["lbl_thunder"].text = Central.main.langLib.titleTxt(TitleData.THUNDER);
         _loc2_["lbl_water"].text = Central.main.langLib.titleTxt(TitleData.WATER);
         _loc2_["lbl_earth"].text = Central.main.langLib.titleTxt(TitleData.EARTH);
         _loc2_["profileBtn"].visible = false;
         _loc2_["upgradeBtn"].visible = false;
         if(this.targetCharAccount == Account.PREMIUM)
         {
            _loc2_["emblemMC"].gotoAndStop("premium");
            this.disableButton(_loc2_["emblemMC"]["emble"],this.gotoEmblem,null);
            _loc2_["emblemMC"]["emble"].filters = null;
            _loc2_["emblemMC"].removeEventListener(MouseEvent.CLICK,this.gotoEmblem);
            Central.main.showDynamicTooltip(_loc2_["emblemMC"],String("<font size=\'16\'>" + Central.main.langLib.get(1582) + "</font>"));
            _loc2_["userTxt"].text = Central.main.langLib.titleTxt(TitleData.PREMIMUSER);
         }
         else
         {
            _loc2_["emblemMC"].gotoAndStop(Timeline.IDLE);
            Central.main.initButton(_loc2_["emblemMC"]["emble"],this.gotoEmblem,null);
            Central.main.showDynamicTooltip(_loc2_["emblemMC"],String("<font size=\'16\'>" + Central.main.langLib.get(1581) + "</font>"));
            _loc2_["userTxt"].text = Central.main.langLib.titleTxt(TitleData.FREEUSER);
         }
         this.refreshAP();
      }
      
      public function refreshAP() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         if(this["profileMC"] == null)
         {
            return;
         }
         var _loc6_:MovieClip = this["profileMC"];
         var _loc7_:* = this.targetChar;
         _loc6_["hpTxt"].text = _loc7_.maxHP + " / " + _loc7_.maxHP;
         _loc6_["hpBar"].scaleX *= _loc7_.maxHP / _loc7_.maxHP;
         _loc6_["cpTxt"].text = _loc7_.maxCP + " / " + _loc7_.maxCP;
         _loc6_["cpBar"].scaleX *= _loc7_.maxCP / _loc7_.maxCP;
         _loc6_["agilityTxt"].text = _loc7_.agility;
         var _loc8_:Number = _loc7_.critical * 100 + this.ActiveWeaponBonus("CRITICAL");
         _loc6_["criticalTxt"].text = _loc8_.toFixed(1) + "%";
         var _loc9_:Number = _loc7_.dodge * 100 + this.ActiveWeaponBonus("DODGE");
         _loc6_["dodgeTxt"].text = _loc9_.toFixed(1) + "%";
         _loc6_["windTxt"].text = _loc7_.getData(DBCharacterData.WIND);
         _loc6_["fireTxt"].text = _loc7_.getData(DBCharacterData.FIRE);
         _loc6_["lightningTxt"].text = _loc7_.getData(DBCharacterData.LIGHTNING);
         _loc6_["waterTxt"].text = _loc7_.getData(DBCharacterData.WATER);
         _loc6_["earthTxt"].text = _loc7_.getData(DBCharacterData.EARTH);
         Central.main.showDynamicTooltip(_loc6_["ninjutsuIcon"],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[5] + "</font>"));
         Central.main.showDynamicTooltip(_loc6_["talentIcon"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[8] + "</font>"));
         var _loc10_:int = 1;
         _loc1_ = 0;
         while(_loc1_ < 6)
         {
            _loc5_ = String(this.SKILL_TYPE_BUTTONS[_loc1_]).substr(3,String(this.SKILL_TYPE_BUTTONS[_loc1_]).length).toLowerCase();
            if(Boolean(_loc7_.hasSkillType(_loc5_)) && _loc5_ != "taijutsu")
            {
               _loc6_["skillBtn" + _loc10_].gotoAndStop(_loc5_);
               switch(_loc5_)
               {
                  case "wind":
                     Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[0] + "</font>"));
                     break;
                  case "fire":
                     Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[1] + "</font>"));
                     break;
                  case "lightning":
                     Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[2] + "</font>"));
                     break;
                  case "water":
                     Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[3] + "</font>"));
                     break;
                  case "earth":
                     Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[4] + "</font>"));
               }
               _loc10_++;
            }
            _loc1_++;
         }
         if(_loc10_ <= 3)
         {
            if(this.targetCharAccount == Account.PREMIUM)
            {
               _loc6_["skillBtn" + _loc10_].gotoAndStop(this.skillProfileBtn[1]);
               _loc6_["skillBtn" + _loc10_]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[6] + "</font>"));
               _loc6_["skillBtn" + _loc10_].visible = false;
               _loc10_++;
            }
            else if(_loc10_ == 3)
            {
               _loc6_["skillBtn" + _loc10_].gotoAndStop(this.skillProfileBtn[1]);
               _loc6_["skillBtn" + _loc10_]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[6] + "</font>"));
               _loc6_["skillBtn" + _loc10_].visible = false;
               _loc10_++;
            }
            else
            {
               _loc6_["skillBtn" + _loc10_].gotoAndStop(this.skillProfileBtn[1]);
               _loc6_["skillBtn" + _loc10_]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["skillBtn" + _loc10_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[6] + "</font>"));
               _loc6_["skillBtn" + _loc10_].visible = false;
               _loc10_++;
            }
         }
         _loc1_ = uint(_loc10_);
         while(_loc1_ <= 3)
         {
            _loc6_["skillBtn" + _loc1_].gotoAndStop(1);
            _loc1_++;
         }
         _loc6_["telent1"].gotoAndStop(this.telentBtn[2]);
         _loc6_["telent2"].gotoAndStop(this.telentBtn[3]);
         _loc6_["telent3"].gotoAndStop(this.telentBtn[3]);
         var _loc11_:Array = [];
         var _loc12_:uint = 0;
         var _loc13_:Array = [];
         var _loc14_:Array = [];
         for each(_loc2_ in Central.main.BLOODLINE_DATA)
         {
            _loc11_.push(_loc2_);
         }
         for each(_loc3_ in _loc7_.bloodline)
         {
            if(_loc3_.bloodline_id >= 1 && _loc3_.bloodline_id <= 4)
            {
               if(_loc13_.indexOf(_loc3_.bloodline_id) == -1)
               {
                  _loc13_.push(_loc3_.bloodline_id);
               }
            }
            else if(_loc3_.bloodline_id >= 5 && _loc3_.bloodline_id <= 8)
            {
               if(_loc14_.indexOf(_loc3_.bloodline_id) == -1)
               {
                  _loc14_.push(_loc3_.bloodline_id);
               }
            }
         }
         _loc4_ = 0;
         if(_loc13_.length > 0)
         {
            _loc4_ = int(_loc13_[0]);
            _loc6_["telent1"].gotoAndStop(this.telentBtn[_loc4_ + 3]);
            _loc12_ = 0;
            while(_loc12_ < _loc11_.length)
            {
               if(_loc11_[_loc12_].id == "bloodline" + _loc4_)
               {
                  Central.main.showDynamicTooltip(_loc6_["telent1"],String("<font size=\'16\'>" + _loc11_[_loc12_].name + "</font>"));
               }
               _loc12_++;
            }
         }
         else if(_loc7_.getData(DBCharacterData.RANK) >= 4 && _loc7_.getLevel() >= 40)
         {
            _loc6_["telent1"].gotoAndStop(this.telentBtn[0]);
            _loc6_["telent1"].visible = false;
            _loc6_["telent1"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
            Central.main.showDynamicTooltip(_loc6_["telent1"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
         }
         else
         {
            _loc6_["telent1"].gotoAndStop(this.telentBtn[2]);
            _loc6_["telent1"].visible = false;
            Central.main.showDynamicTooltip(_loc6_["telent1"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[10] + "</font>"));
         }
         if(_loc14_.length == 0)
         {
            _loc6_["telent2"].visible = false;
            _loc6_["telent3"].visible = false;
            if(_loc7_.getData(DBCharacterData.RANK) >= 6 && _loc7_.getLevel() >= 60)
            {
               _loc6_["telent2"].gotoAndStop(this.telentBtn[1]);
               _loc6_["telent2"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
               _loc6_["telent3"].gotoAndStop(this.telentBtn[1]);
               _loc6_["telent3"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
            }
            else if(_loc7_.getData(DBCharacterData.RANK) >= 4 && _loc7_.getLevel() >= 50)
            {
               _loc6_["telent2"].gotoAndStop(this.telentBtn[1]);
               _loc6_["telent2"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
               _loc6_["telent3"].gotoAndStop(this.telentBtn[3]);
               Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
            }
            else
            {
               _loc6_["telent2"].gotoAndStop(this.telentBtn[3]);
               Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[11] + "</font>"));
               _loc6_["telent3"].gotoAndStop(this.telentBtn[3]);
               Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
            }
         }
         else if(_loc14_.length == 1)
         {
            _loc6_["telent3"].visible = false;
            if(_loc7_.getData(DBCharacterData.RANK) >= 6 && _loc7_.getLevel() >= 60)
            {
               _loc4_ = int(_loc14_[0]);
               _loc6_["telent2"].gotoAndStop(this.telentBtn[_loc4_ + 3]);
               _loc12_ = 0;
               while(_loc12_ < _loc11_.length)
               {
                  if(_loc11_[_loc12_].id == "bloodline" + _loc4_)
                  {
                     Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + _loc11_[_loc12_].name + "</font>"));
                  }
                  _loc12_++;
               }
               _loc6_["telent3"].gotoAndStop(this.telentBtn[1]);
               _loc6_["telent3"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
            }
            else if(_loc7_.getData(DBCharacterData.RANK) >= 4 && _loc7_.getLevel() >= 50)
            {
               _loc4_ = int(_loc14_[0]);
               _loc6_["telent2"].gotoAndStop(this.telentBtn[_loc4_ + 3]);
               _loc12_ = 0;
               while(_loc12_ < _loc11_.length)
               {
                  if(_loc11_[_loc12_].id == "bloodline" + _loc4_)
                  {
                     Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + _loc11_[_loc12_].name + "</font>"));
                  }
                  _loc12_++;
               }
               _loc6_["telent3"].gotoAndStop(this.telentBtn[3]);
               Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
            }
         }
         else if(_loc14_.length == 2)
         {
            _loc4_ = int(_loc14_[0]);
            _loc6_["telent2"].gotoAndStop(this.telentBtn[_loc4_ + 3]);
            _loc12_ = 0;
            while(_loc12_ < _loc11_.length)
            {
               if(_loc11_[_loc12_].id == "bloodline" + _loc4_)
               {
                  Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + _loc11_[_loc12_].name + "</font>"));
               }
               _loc12_++;
            }
            _loc4_ = int(_loc14_[1]);
            _loc6_["telent3"].gotoAndStop(this.telentBtn[_loc4_ + 3]);
            _loc12_ = 0;
            while(_loc12_ < _loc11_.length)
            {
               if(_loc11_[_loc12_].id == "bloodline" + _loc4_)
               {
                  Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + _loc11_[_loc12_].name + "</font>"));
               }
               _loc12_++;
            }
         }
         else
         {
            _loc6_["telent2"].visible = false;
            _loc6_["telent3"].visible = false;
            _loc6_["telent2"].gotoAndStop(this.telentBtn[3]);
            Central.main.showDynamicTooltip(_loc6_["telent2"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[11] + "</font>"));
            _loc6_["telent3"].gotoAndStop(this.telentBtn[3]);
            Central.main.showDynamicTooltip(_loc6_["telent3"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
         }
      }
      
      private function ActiveWeaponBonus(param1:String) : Number
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         if(param1 == "" || param1 == null)
         {
            return 0;
         }
         var _loc5_:Number = 0;
         var _loc6_:String = this.targetChar.getWeapon();
         var _loc7_:String = this.targetChar.getBackItem();
         switch(param1)
         {
            case "CRITICAL":
               if(_loc6_)
               {
                  _loc3_ = Central.main.WEAPON_DATA.find(_loc6_);
                  if(_loc3_)
                  {
                     for each(_loc2_ in _loc3_.effect)
                     {
                        switch(_loc2_.type)
                        {
                           case BattleData.EFFECT_ADD_CRITICAL_CHANCE:
                              _loc5_ += _loc2_.amount;
                        }
                     }
                  }
               }
               if(_loc7_)
               {
                  _loc4_ = Central.main.BACK_ITEM_DATA.find(_loc7_);
                  if(_loc4_)
                  {
                     for each(_loc2_ in _loc4_.effect)
                     {
                        switch(_loc2_.type)
                        {
                           case BattleData.EFFECT_ADD_CRITICAL_CHANCE:
                              _loc5_ += _loc2_.amount;
                        }
                     }
                  }
               }
               break;
            case "DODGE":
               if(_loc6_)
               {
                  _loc3_ = Central.main.WEAPON_DATA.find(_loc6_);
                  if(_loc3_)
                  {
                     for each(_loc2_ in _loc3_.effect)
                     {
                        switch(_loc2_.type)
                        {
                           case BattleData.EFFECT_ADD_DODGE_RANDOM:
                              _loc5_ += _loc2_.amount;
                        }
                     }
                  }
               }
               if(_loc7_)
               {
                  _loc4_ = Central.main.BACK_ITEM_DATA.find(_loc7_);
                  if(_loc4_)
                  {
                     for each(_loc2_ in _loc4_.effect)
                     {
                        switch(_loc2_.type)
                        {
                           case BattleData.EFFECT_ADD_DODGE_RANDOM:
                              _loc5_ += _loc2_.amount;
                        }
                     }
                  }
               }
         }
         return _loc5_;
      }
      
      private function gotoEmblem(param1:MouseEvent) : *
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1452),"CreateChar");
      }
      
      private function onPanelToLeft(param1:MouseEvent) : void
      {
         --this.panelPosition;
         TweenLite.to(this["panelMC"],0.6,{
            "x":-(this.panelPosition * 480),
            "alpha":1,
            "onComplete":null
         });
         this.updateArrowBtn();
      }
      
      private function onPanelToRight(param1:MouseEvent) : void
      {
         ++this.panelPosition;
         TweenLite.to(this["panelMC"],0.6,{
            "x":-(this.panelPosition * 480),
            "alpha":1,
            "onComplete":null
         });
         this.updateArrowBtn();
      }
      
      private function updateArrowBtn() : void
      {
         this["leftBtn"].visible = true;
         this["rightBtn"].visible = true;
         if(this.panelPosition == 0)
         {
            this["leftBtn"].visible = false;
         }
         if(this.panelPosition == 2)
         {
            this["rightBtn"].visible = false;
         }
      }
      
      private function showLeftChar() : void
      {
         this["panelMC"]["charMC"].x = 50;
         this["panelMC"]["charMC"].y = 0;
         TweenLite.to(this["panelMC"]["charMC"],0.6,{
            "alpha":1,
            "onComplete":null
         });
      }
      
      private function showRightChar() : void
      {
         this["panelMC"]["charMC"].x = 800;
         this["panelMC"]["charMC"].y = 0;
         TweenLite.to(this["panelMC"]["charMC"],0.6,{
            "alpha":1,
            "onComplete":null
         });
      }
      
      public function onShow() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:Object = null;
         var _loc4_:uint = 0;
         var _loc5_:Array = null;
         var _loc6_:MovieClip = this["panelMC"];
         var _loc7_:* = Central.main.getMainChar();
         this.stop();
         if(this.visitCharacterId == Central.main.getMainChar().getCharacterId())
         {
            this["menuMC"].visible = false;
         }
         else
         {
            Central.main.initButton(this["menuMC"]["profileBtn"],this.onBtnProfile,ButtonData.CHARACTERPROFILE);
            Central.main.initButton(this["menuMC"]["learnBtn"],this.onBtnLearn,ButtonData.VISITFRIENDLEARNSKILL);
            this["menuMC"]["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
            this["menuMC"]["btnHelp"].visible = false;
         }
         this["leftBtn"].visible = false;
         this["rightBtn"].visible = false;
         this["backBtn"].addEventListener(MouseEvent.CLICK,this.onBtnBack);
         this.updateBadgeBoard();
         this.updateAdPoster();
         _loc3_ = this.targetChar.getInventory(InventoryData.TYPE_WEAPON);
         if(_loc3_.length >= 3)
         {
            Item.getWeaponModel(String(_loc3_[0]),_loc6_["weaponHolder1"],this.loadWeaponFinish);
            Item.getWeaponModel(String(_loc3_[1]),_loc6_["weaponHolder2"],this.loadWeaponFinish);
            Item.getWeaponModel(String(_loc3_[2]),_loc6_["weaponHolder3"],this.loadWeaponFinish);
         }
         _loc3_ = this.targetChar.getInventory(InventoryData.TYPE_BODY_SET);
         this.modelCharClothingArr = [String(_loc3_[0]),String(_loc3_[1]),String(_loc3_[2])];
         _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
         if(_loc3_.length >= 3)
         {
            Item.getBackItemModel(String(_loc3_[0]),_loc6_["backItemHolder1"],this.loadBackItemFinish);
            Item.getBackItemModel(String(_loc3_[1]),_loc6_["backItemHolder2"],this.loadBackItemFinish);
            Item.getBackItemModel(String(_loc3_[2]),_loc6_["backItemHolder3"],this.loadBackItemFinish);
         }
         this.clothingHolderArr = ["clothingHolder1","clothingHolder2","clothingHolder3"];
         this.targetChar.playStand();
         var _loc8_:MovieClip = new MovieClip();
         _loc8_ = this.targetChar.getSwf();
         _loc6_["charHolder"].addChild(_loc8_);
         Item.getBodySetModel(Central.main.getMainChar().getGender(),this.modelCharClothingArr[0],_loc6_[this.clothingHolderArr[0]],this.loadBodySetFinish);
         Item.getBodySetModel(Central.main.getMainChar().getGender(),this.modelCharClothingArr[1],_loc6_[this.clothingHolderArr[1]],this.loadBodySetFinish);
         Item.getBodySetModel(Central.main.getMainChar().getGender(),this.modelCharClothingArr[2],_loc6_[this.clothingHolderArr[2]],this.loadBodySetFinish);
         if(this.targetCharPet != null)
         {
            _loc5_ = Central.main.PET_DATA.toArray();
            _loc4_ = 0;
            while(_loc4_ < _loc5_.length)
            {
               if(_loc5_[_loc4_].swfName == this.targetCharPet.swfName)
               {
                  Item.getPetModel(String(_loc5_[_loc4_].id),_loc6_["petHolder"],this.loadPetFinish);
                  break;
               }
               _loc4_++;
            }
         }
         if(!this.localTestMode)
         {
            this["progressMc"].startTrainSkillModule(this.refreshSkillPanel);
         }
      }
      
      public function finalizeInstantTrain() : void
      {
         var _loc1_:MovieClip = this["progressMc"]["skillTimerMC"]["barMC"];
         _loc1_["timeTxt"].text = "00:00:00";
         _loc1_["percentBar"].scaleX = 1;
         Central.main.getMainChar().trainingSkill.time = 0;
         this["progressMc"].updateProgress();
      }
      
      public function refreshSkillPanel() : void
      {
         if(this["learnMC"].currentFrame != 1)
         {
            this.updateSkillList();
            this.updateCharSchool(this["learnMC"]);
         }
      }
      
      private function removeMask() : void
      {
         this["maskMC"].visible = false;
      }
      
      private function loadWeaponFinish(param1:MovieClip, param2:MovieClip, param3:String) : void
      {
         param1 = GF.getAsset(param1,"weapon");
         param2.addChild(param1);
      }
      
      private function loadBackItemFinish(param1:MovieClip, param2:MovieClip, param3:String) : void
      {
         param1 = GF.getAsset(param1,"back_item");
         param2.addChild(param1);
      }
      
      private function loadPetFinish(param1:MovieClip, param2:MovieClip, param3:String) : void
      {
         var _loc4_:Object = Central.main.PET_DATA.find("pet" + String(param3));
         if(_loc4_)
         {
            param1 = GF.getAsset(param1,_loc4_.clsName);
            param1.scaleX = 0.8;
            param1.scaleY = 0.8;
            param2.addChild(param1);
         }
      }
      
      private function loadBodySetFinish(param1:MovieClip, param2:MovieClip, param3:String) : void
      {
         var _loc4_:uint = 0;
         var _loc5_:MovieClip = null;
         var _loc6_:MovieClip = null;
         var _loc7_:MovieClip = new MovieClip();
         _loc7_ = Central.main.getMainChar().getStaticFullBody();
         var _loc8_:Array = Data.getBodyPartArr();
         var _loc9_:Object = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
         _loc4_ = 0;
         while(_loc4_ < _loc8_.length)
         {
            _loc5_ = GF.getAsset(param1,_loc8_[_loc4_]);
            if(_loc5_ != null)
            {
               if(_loc8_[_loc4_] != "lower_body")
               {
                  if(_loc5_["skin_color"] != null)
                  {
                     GF.changeColor(_loc5_["skin_color"],Central.main.getMainChar().getSkinColor());
                  }
                  else
                  {
                     Out.error(this,"CLONE: cannot clone " + _loc8_[_loc4_] + " skin color");
                  }
               }
               if(_loc7_[_loc8_[_loc4_]] != null)
               {
                  GF.removeAllChild(_loc7_[_loc8_[_loc4_]]);
                  _loc7_[_loc8_[_loc4_]].addChild(_loc5_);
               }
               else
               {
                  Out.error(this,"CLONE: cannot clone " + _loc8_[_loc4_]);
               }
            }
            else
            {
               Out.error(this,"CLONE: " + _loc8_[_loc4_] + " doesn\'t exists");
            }
            _loc4_++;
         }
         if(Central.main.getMainChar().getGender() == 1)
         {
            _loc6_ = GF.getAsset(param1,"skirt");
            if(_loc6_ != null)
            {
               if(_loc7_["skirt"])
               {
                  GF.removeAllChild(_loc7_["skirt"]);
                  _loc7_["skirt"].addChild(_loc6_);
               }
               else
               {
                  Out.error(this,"CLONE: cannot clone skirt");
               }
            }
            else
            {
               Out.error(this,"CLONE: skirt doesn\'t exist");
            }
         }
         param2.addChild(_loc7_);
      }
      
      private function loadingCharFinish() : void
      {
         this.myChar = Central.main.getMainChar();
         var _loc1_:MovieClip = this.myChar.getSwf();
         _loc1_.scaleX = -1.2;
         _loc1_.scaleY = 1.2;
         this.myChar.playStand();
         var _loc2_:MovieClip = this.targetChar.getSwf();
         _loc2_.scaleX = 1.2;
         _loc2_.scaleY = 1.2;
         this.targetChar.playStand();
         GF.removeAllChild(this["panelMC"]["charMC"]);
         this["panelMC"]["charMC"].addChild(_loc2_);
      }
      
      private function updateAdPoster() : void
      {
         var _loc1_:int = 0;
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:Array = [];
         var _loc5_:uint = 0;
         while(_loc5_ < 2)
         {
            if(Central.main.adsArr.length > 0)
            {
               _loc1_ = NumberUtil.randomInt(0,Central.main.adsArr.length - 1);
               _loc4_[_loc5_] = Central.main.adsArr[_loc1_];
               _loc2_ = 0;
               while(_loc2_ < _loc5_)
               {
                  if(_loc4_[_loc2_] == Central.main.adsArr[_loc1_])
                  {
                     if(_loc1_ < Central.main.adsArr.length - 1)
                     {
                        _loc1_++;
                     }
                     else
                     {
                        _loc1_ = 0;
                     }
                  }
                  _loc2_++;
               }
               _loc3_ = new MovieClip();
               _loc3_.scaleX = 0.3;
               _loc3_.scaleY = 0.3;
               this["panelMC"]["bgMC"]["posterHolder" + (_loc5_ + 1)].addChild(_loc3_);
               Central.main.proc.loadAd(Central.main.adsArr[_loc1_],_loc3_,Central.main.adsArr[_loc1_]);
               this["panelMC"]["bgMC"]["posterHolder" + (_loc5_ + 1)].addEventListener(MouseEvent.CLICK,this.trackVisitFriend);
            }
            _loc5_++;
         }
      }
      
      private function trackVisitFriend(param1:MouseEvent) : void
      {
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_VISIT_FRIEND,Central.main.tracking.TRACK_VISIT_CLICK,Central.main.tracking.TRACK_VISIT_ADVERTISEMENT);
      }
      
      private function updateBadgeBoard() : void
      {
         var _loc1_:Object = null;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:MovieClip = this["panelMC"]["bgMC"]["boardMC"];
         var _loc5_:* = this.targetChar;
         var _loc6_:* = _loc5_.recentAchievement;
         if(_loc6_ == null)
         {
            _loc6_ = [];
         }
         Central.main.showDynamicTooltip(_loc4_,String("<font size=\'16\'>" + _loc5_.getCharacterName() + " " + Central.main.langLib.get(1592) + " " + Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT) + "</font>"),true);
         var _loc7_:uint = 0;
         while(_loc7_ < _loc6_.length)
         {
            _loc1_ = Central.main.ACHIEVEMENT_DATA.find(_loc6_[_loc7_]);
            if(_loc1_ != null)
            {
               _loc2_ = Central.main.getLib("LoadingMc");
               _loc3_ = "ach_" + _loc1_.id;
               Central.main.proc.loadIcon(_loc3_,_loc2_,_loc3_,null);
               _loc4_["ach_" + (_loc7_ + 1)].addChild(_loc2_);
               Central.main.showDynamicTooltip(_loc4_["ach_" + (_loc7_ + 1)],String("<font size=\'16\'>" + _loc1_.description + "</font>"),true);
            }
            _loc7_++;
         }
         if(_loc4_.hasEventListener(MouseEvent.CLICK))
         {
         }
         _loc4_["rankIcon"].gotoAndStop(_loc5_.getData(DBCharacterData.RANK));
         switch(_loc5_.getData(DBCharacterData.RANK))
         {
            case 1:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
               break;
            case 2:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
               break;
            case 3:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
               break;
            case 4:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
               break;
            case 5:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
               break;
            case 6:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
               break;
            case 7:
               Central.main.showDynamicTooltip(_loc4_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
         }
      }
      
      public function onLearn(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_VISIT_FRIEND,Central.main.tracking.TRACK_VISIT_CLICK,Central.main.tracking.TRACK_VISIT_LEARNSKILLS);
         param1.stop();
         param1["lbl_ninjutsu"].text = Central.main.langLib.titleTxt(TitleData.NINJUTSU);
         param1["lbl_taijutsu"].text = Central.main.langLib.btnTxt(ButtonData.TAIJUTSU);
         param1["lbl_genjutsu"].text = Central.main.langLib.btnTxt(ButtonData.GENJUTSU);
         this.updateCharSchool(param1);
         param1["titleTxt2"].text = Central.main.langLib.get(1415);
         param1["charLevelMC"]["levelTxt"].text = Central.main.getMainChar().getLevel();
         param1["learnedTxt"].text = Central.main.langLib.get(80).replace("(","").replace(")","");
         Central.main.initButton(param1["btnEquip"],this.gotoEquip,ButtonData.EQUIP);
         param1["btnResetSkill"].visible = false;
         _loc2_ = 1;
         this.isSelectBtn = true;
         this.isSelectBtnPress = false;
         var _loc6_:uint = 0;
         while(_loc6_ < this.SKILL_TYPE_BUTTON_ARR.length)
         {
            _loc3_ = String(this.SKILL_TYPE_BUTTON_ARR[_loc6_]).substr(3,String(this.SKILL_TYPE_BUTTON_ARR[_loc6_]).length).toLowerCase();
            if(this.targetChar.hasSkillType(_loc3_))
            {
               if(this.isSelectBtn)
               {
                  this.selectedSkillType = _loc3_;
                  this.isSelectBtn = false;
               }
               if(_loc3_ == "taijutsu")
               {
                  _loc2_ = 4;
               }
               else if(_loc3_ == "genjutsu")
               {
                  _loc2_ = 5;
               }
               _loc4_ = param1["btnTab" + _loc2_];
               _loc2_++;
               switch(_loc3_)
               {
                  case "fire":
                     _loc5_ = new fire();
                     break;
                  case "earth":
                     _loc5_ = new earth();
                     break;
                  case "lightning":
                     _loc5_ = new lightning();
                     break;
                  case "water":
                     _loc5_ = new water();
                     break;
                  case "wind":
                     _loc5_ = new wind();
                     break;
                  case "taijutsu":
                     _loc5_ = new taijutsu();
                     break;
                  case "genjutsu":
                     _loc5_ = new genjutsu();
               }
               _loc4_.addChild(_loc5_);
               _loc4_.visible = true;
               _loc4_.skillType = _loc3_;
               MovieClip(_loc4_.getChildAt(0)).skillType = _loc3_;
               MovieClip(_loc4_.getChildAt(0)).gotoAndStop("unselect");
            }
            _loc6_++;
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.onBtnClose);
         if(Central.main.getMainChar().trainingFdSkill)
         {
            this.disableLearnBtn();
         }
         else
         {
            this.enableLearnBtn();
         }
         if(param1["btnGame"])
         {
            if(!param1["btnGame"].hasEventListener(MouseEvent.CLICK))
            {
               param1["btnGame"].addEventListener(MouseEvent.CLICK,this.hide);
            }
         }
         this.clearSkillDetail();
         this.updateSkillList();
      }
      
      private function updateCharSchool(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:HashMap = null;
         var _loc9_:uint = 0;
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            _loc7_ = Central.main.getMainChar().trainingFdSkill.skillType;
         }
         _loc3_ = 1;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc4_ = param1["schoolHolder" + _loc3_];
            GF.removeAllChild(_loc4_);
            _loc3_++;
            _loc2_++;
         }
         _loc3_ = 1;
         _loc2_ = 0;
         while(_loc2_ < this.SKILL_TYPE.length)
         {
            if(_loc3_ <= 3)
            {
               _loc4_ = param1["schoolHolder" + _loc3_];
               if(Boolean(Central.main.getMainChar().hasSkillType(this.SKILL_TYPE[_loc2_])) || _loc7_ == this.SKILL_TYPE[_loc2_])
               {
                  switch(this.SKILL_TYPE[_loc2_])
                  {
                     case "fire":
                        _loc5_ = new fire_tab();
                        _loc6_ = Central.main.langLib.btnTxt(ButtonData.FIRE);
                        break;
                     case "earth":
                        _loc5_ = new earth_tab();
                        _loc6_ = Central.main.langLib.btnTxt(ButtonData.EARTH);
                        break;
                     case "lightning":
                        _loc5_ = new lightning_tab();
                        _loc6_ = Central.main.langLib.btnTxt(ButtonData.THUNDER);
                        break;
                     case "water":
                        _loc5_ = new water_tab();
                        _loc6_ = Central.main.langLib.btnTxt(ButtonData.WATER);
                        break;
                     case "wind":
                        _loc5_ = new wind_tab();
                        _loc6_ = Central.main.langLib.btnTxt(ButtonData.WIND);
                  }
                  Central.main.showDynamicTooltip(_loc4_,String("<font size=\'16\'>" + _loc6_ + "</font>"));
                  _loc5_.stop();
                  _loc4_.addChild(_loc5_);
                  _loc3_++;
               }
            }
            _loc2_++;
         }
         _loc8_ = Central.main.getMainChar().getSkillTypes(true);
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            if(_loc8_.find(Central.main.getMainChar().trainingFdSkill.skillType) == null)
            {
               switch(Central.main.getMainChar().trainingFdSkill.skillType)
               {
                  case "fire":
                  case "earth":
                  case "lightning":
                  case "water":
                  case "wind":
                     _loc9_ = _loc8_.find(Central.main.getMainChar().trainingFdSkill.skillType);
                     _loc9_ = _loc9_ + 1;
                     _loc8_.insert(Central.main.getMainChar().trainingFdSkill.skillType,_loc9_);
               }
            }
         }
         _loc2_ = _loc8_.toArray().length + 1;
         while(_loc2_ <= 3)
         {
            _loc4_ = param1["schoolHolder" + _loc2_];
            switch(_loc2_)
            {
               case 1:
                  _loc5_ = new element_1();
                  _loc6_ = Central.main.langLib.get(1399);
                  break;
               case 2:
                  _loc5_ = new element_2();
                  _loc6_ = Central.main.langLib.get(1400);
                  break;
               case 3:
                  _loc5_ = new element_3();
                  _loc6_ = Central.main.langLib.get(1401);
                  if(Central.main.account.getAccountType() == Central.main.account.FREE)
                  {
                     if(_loc8_.toArray().length + 1 == 3)
                     {
                        Central.main.initButton(_loc5_,this.showUpgradePage,null);
                     }
                  }
            }
            Central.main.showDynamicTooltip(_loc4_,String("<font size=\'16\'>" + _loc6_ + "</font>"));
            _loc5_.stop();
            _loc4_.addChild(_loc5_);
            _loc2_++;
         }
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1450),"Academy");
      }
      
      public function onSkillTab(param1:MovieClip) : void
      {
         var _loc2_:String = null;
         param1.stop();
         param1["btn"].gotoAndStop(1);
         param1["clickMask"].buttonMode = true;
         if(!param1["clickMask"].hasEventListener(MouseEvent.CLICK))
         {
            param1["clickMask"].addEventListener(MouseEvent.CLICK,this.changeSkillType);
            param1["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
            param1["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
            _loc2_ = Central.main.langLib.btnTxt(this.SKILL_TYPE_BUTTON_NAME_ARR[this.ALL_NINJUTSU_TYPES.indexOf(param1.skillType)]);
            Central.main.showDynamicTooltip(param1,String("<font size=\'16\'>" + _loc2_ + "</font>"));
         }
         if(!this.isSelectBtnPress)
         {
            this.isSelectBtnPress = true;
            param1["clickMask"].dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         }
      }
      
      public function onElement1Tab(param1:MovieClip) : void
      {
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.stop();
            Central.main.showDynamicTooltip(param1,String("<font size=\'16\'>" + Central.main.langLib.get(1399) + "</font>"));
         }
      }
      
      public function onElement2Tab(param1:MovieClip) : void
      {
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.stop();
         }
      }
      
      public function onElement3Tab(param1:MovieClip) : void
      {
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.stop();
         }
      }
      
      public function onDimGenTab(param1:MovieClip) : void
      {
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.stop();
            Central.main.showDynamicTooltip(param1,String("<font size=\'16\'>" + Central.main.langLib.get(1402) + "</font>"));
         }
      }
      
      public function onDimTaiTab(param1:MovieClip) : void
      {
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.stop();
            Central.main.showDynamicTooltip(param1,String("<font size=\'16\'>" + Central.main.langLib.get(1403) + "</font>"));
         }
      }
      
      public function onPreview(param1:MovieClip) : void
      {
         param1.stop();
         param1["skillHolderMc"].addChild(this.loadedSkill);
         Central.main.initButton(param1["btnReplay"],this.playSkill,ButtonData.REPLAY);
         this.playSkill(null);
      }
      
      private function onBtnBack(param1:MouseEvent) : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer = null;
         }
         this.hide();
      }
      
      private function onBtnClose(param1:MouseEvent) : void
      {
         MovieClip(param1.currentTarget.parent).gotoAndStop(Timeline.IDLE);
      }
      
      private function onBtnCloseProfile(param1:MouseEvent) : void
      {
         MovieClip(param1.currentTarget.parent).gotoAndStop(Timeline.IDLE);
         var _loc2_:* = this.targetChar;
         _loc2_.playStand();
         var _loc3_:MovieClip = new MovieClip();
         _loc3_ = _loc2_.getSwf();
         this["panelMC"]["charHolder"].addChild(_loc3_);
      }
      
      private function onBtnLearn(param1:MouseEvent) : void
      {
         this["learnMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function onBtnProfile(param1:MouseEvent) : void
      {
         this["profileMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function onBtnAchievement(param1:MouseEvent) : void
      {
         this["achievementMC"].show("visit_friend",this.targetChar);
      }
      
      private function onBtnHome(param1:MouseEvent) : void
      {
         Central.main.visitFriend(Central.main.getMainChar().getCharacterId());
      }
      
      private function overBtnAchievement(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panelMC"]["bgMC"]["boardMC"];
         _loc2_.gotoAndStop("mover");
      }
      
      private function outBtnAchievement(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panelMC"]["bgMC"]["boardMC"];
         _loc2_.gotoAndStop("normal");
      }
      
      private function showSkillDetail() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:MovieClip = this["learnMC"];
         var _loc5_:MovieClip = Central.main.getLib(this.selectedSkill.swfName);
         _loc5_.scaleX = this.ICON_SCALE;
         _loc5_.scaleY = this.ICON_SCALE;
         _loc4_["iconMC"].visible = true;
         _loc4_["iconMC"]["iconHolder"].addChild(_loc5_);
         Central.main.showDynamicTooltip(_loc4_["iconLv"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + "</font>"));
         _loc4_["iconLv"].visible = true;
         _loc4_["levelTxt"].text = this.selectedSkill.level;
         _loc4_["lvAlert"].visible = false;
         _loc4_["lvTick"].visible = true;
         _loc4_["skillTypeIcon"].gotoAndStop(this.selectedSkill.type);
         _loc4_["nameTxt"].text = this.selectedSkill.name;
         _loc4_["descriptionTxt"].text = this.selectedSkill.description;
         _loc4_["iconChakra"].visible = true;
         Central.main.showDynamicTooltip(_loc4_["iconChakra"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + "</font>"));
         _loc4_["cpTxt"].text = this.selectedSkill.cp;
         _loc4_["damageTxt"].text = Central.main.langLib.get(71) + " -";
         _loc4_["healTxt"].text = "";
         _loc4_["iconCooldown"].visible = true;
         Central.main.showDynamicTooltip(_loc4_["iconCooldown"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + "</font>"));
         _loc4_["cooldownTxt"].text = this.selectedSkill.cooldown;
         _loc4_["btnPreview"].visible = true;
         _loc4_["btnBuy"].visible = true;
         _loc4_["cloudMC"].visible = true;
         _loc4_["requireTxt"].visible = true;
         _loc4_["requireTxt"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         if(this.selectedSkill.premium)
         {
            _loc4_["ninjaEmblem"].visible = true;
            if(Account.getAccountType() != Account.PREMIUM)
            {
               _loc4_["embAlert"].visible = true;
               _loc4_["embTick"].visible = false;
               _loc4_["ninjaEmblem"].filters = [this.dimFilter];
            }
            else
            {
               _loc4_["embAlert"].visible = false;
               _loc4_["embTick"].visible = true;
               _loc4_["ninjaEmblem"].filters = null;
            }
         }
         else
         {
            _loc4_["ninjaEmblem"].visible = false;
            _loc4_["embAlert"].visible = false;
            _loc4_["embTick"].visible = false;
         }
         var _loc6_:uint = uint(this.selectedSkill.depend_skill);
         _loc4_["iconMC2"].visible = true;
         if(_loc6_ != 0)
         {
            _loc2_ = "skill" + _loc6_;
            _loc3_ = this.skillIDtoSwfName(_loc2_);
            _loc1_ = Central.main.getLib(_loc3_);
            _loc1_.scaleX = this.ICON_SCALE;
            _loc1_.scaleY = this.ICON_SCALE;
            _loc4_["iconMC2"]["iconHolder"].addChild(_loc1_);
            Central.main.showDynamicTooltip(_loc4_["iconMC2"],String("<font size=\'16\'>" + Central.main.langLib.get(1414) + "<br><b>" + Central.main.SKILL_DATA[_loc2_].name + "</b></font>"));
            if(Central.main.getMainChar().hasSkill(_loc2_))
            {
               _loc4_["iconMC2"].filters = null;
               _loc4_["depTick"].visible = true;
               _loc4_["depAlert"].visible = false;
            }
            else
            {
               _loc4_["iconMC2"].filters = [this.dimFilter];
               _loc4_["depAlert"].visible = true;
               _loc4_["depTick"].visible = false;
            }
         }
         else
         {
            _loc4_["iconMC2"].gotoAndStop(Timeline.DISABLE);
            _loc4_["depAlert"].visible = false;
            _loc4_["depTick"].visible = false;
         }
         _loc4_["levelMC"].visible = true;
         _loc4_["levelMC"]["levelTxt"].text = this.selectedSkill.level;
         _loc4_["trainingIcon"].visible = true;
         var _loc7_:Object = this.selectedSkill;
         var _loc8_:uint = this.selectedSkill.train_time * 2;
         if(_loc8_ == 0)
         {
            _loc8_ = 1;
         }
         _loc4_["trainTimeTxt"].text = String(Central.main.langLib.get(87)).replace("[valhours]",_loc8_);
         var _loc9_:int = int(_loc7_.damage);
         if(_loc7_.skill_hit_num >= 2)
         {
            _loc9_ = Math.round(_loc7_.damage * _loc7_.skill_hit_num);
         }
         if(_loc7_.effect)
         {
            if(_loc7_.effect.type == SkillData.EFFECT_TYPE_HEAL)
            {
               _loc4_["damageIcon"].visible = false;
               _loc4_["damageTxt"].text = "";
               _loc4_["healTxt"].text = String(_loc9_);
               _loc4_["healIcon"].visible = true;
               Central.main.showDynamicTooltip(_loc4_["healIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + "</font>"));
            }
            else
            {
               Central.main.showDynamicTooltip(_loc4_["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
               _loc4_["damageIcon"].visible = true;
               _loc4_["damageTxt"].text = String(_loc9_);
               _loc4_["healTxt"].text = "";
               _loc4_["healIcon"].visible = false;
            }
         }
         else
         {
            if(this.selectedSkill.skill_hit_num >= 2)
            {
               _loc4_["damageTxt"].text = String(int(this.selectedSkill.damage) * int(this.selectedSkill.skill_hit_num));
            }
            else
            {
               _loc4_["damageTxt"].text = this.selectedSkill.damage;
            }
            Central.main.showDynamicTooltip(_loc4_["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
            _loc4_["damageIcon"].visible = true;
            _loc4_["healTxt"].text = "";
            _loc4_["healIcon"].visible = false;
         }
         if(!_loc4_["btnPreview"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(_loc4_["btnPreview"],this.viewSkill,ButtonData.PREVIEW);
         }
         if(!(Boolean(this.selectedSkill.premium) && Account.getAccountType() == Account.FREE || !Central.main.getMainChar().hasSkill(_loc2_) && _loc6_ != 0))
         {
            if(!Central.main.getMainChar().hasSkill(this.selectedSkill.id))
            {
               if(this.selectedSkill.crystal)
               {
                  _loc4_["warnIcon"].visible = true;
                  _loc4_["warnTxt"].text = "";
                  _loc4_["warnTxt"].visible = true;
                  _loc4_["cloudMC"].visible = false;
                  _loc4_["requireTxt"].visible = false;
                  _loc4_["embAlert"].visible = false;
                  _loc4_["embTick"].visible = false;
                  _loc4_["iconMC2"].visible = false;
                  _loc4_["depTick"].visible = false;
                  _loc4_["depAlert"].visible = false;
                  _loc4_["levelMC"].visible = false;
                  _loc4_["lvTick"].visible = false;
                  _loc4_["lvAlert"].visible = false;
                  _loc4_["cloudMC"].visible = false;
                  _loc4_["requireTxt"].visible = false;
               }
            }
         }
         if(this.timer)
         {
            if(this.timer.running)
            {
               this.enableLearnBtn();
            }
            else
            {
               this.disableLearnBtn();
            }
         }
         else
         {
            this.disableLearnBtn();
         }
         var _loc10_:Boolean = false;
         if(Boolean(this.selectedSkill.premium) && Boolean(Account.getAccountType() == Account.FREE) || !Central.main.getMainChar().hasSkill(_loc2_) && _loc6_ != 0)
         {
            _loc10_ = false;
         }
         else if(Central.main.getMainChar().hasSkill(this.selectedSkill.id))
         {
            _loc10_ = false;
         }
         else if(Central.main.getMainChar().trainingFdSkill != null)
         {
            _loc10_ = false;
         }
         else if(Central.main.getMainChar().trainingSkill != null)
         {
            if(Central.main.getMainChar().trainingSkill.id == this.selectedSkill.id)
            {
               _loc10_ = false;
            }
            else
            {
               _loc10_ = true;
            }
         }
         else
         {
            _loc10_ = true;
         }
         if(_loc10_)
         {
            this.enableLearnBtn();
         }
         else
         {
            this.disableLearnBtn();
         }
      }
      
      private function changeSkillType(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         this.selectedSkillType = param1.currentTarget.parent.skillType;
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            _loc3_ = this["learnMC"]["btnTab" + (_loc2_ + 1)];
            if(_loc3_.skillType != null)
            {
               if(_loc3_.skillType != this.selectedSkillType)
               {
                  MovieClip(_loc3_.getChildAt(0)).gotoAndStop("unselect");
               }
            }
            _loc2_++;
         }
         param1.currentTarget.parent.gotoAndStop("select");
         this.selectedSkillTypeButton = MovieClip(param1.currentTarget.parent);
         this.curPage = 1;
         this.updateSkillList();
         this.clearSkillDetail();
      }
      
      private function updateSkillList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:String = null;
         var _loc6_:uint = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:Boolean = false;
         this.clearSkillList();
         var _loc10_:uint = 0;
         var _loc11_:uint = 1;
         var _loc12_:Array = Central.main.SKILL_DATA_ARR;
         var _loc13_:Array = [];
         _loc10_ = 0;
         while(_loc10_ < _loc12_.length)
         {
            if((_loc12_[_loc10_].type == this.selectedSkillType || this.selectedSkillType == "all") && this.targetChar.getInventory("skill").indexOf(_loc12_[_loc10_].id) >= 0)
            {
               _loc13_.push(_loc12_[_loc10_]);
            }
            _loc10_++;
         }
         this.totalPage = Math.ceil(_loc13_.length / this.SKILL_PER_PAGE);
         _loc1_ = this.curPage * this.SKILL_PER_PAGE;
         if(_loc13_.length < _loc1_)
         {
            _loc1_ = _loc13_.length;
         }
         _loc11_ = 1;
         _loc10_ = (this.curPage - 1) * this.SKILL_PER_PAGE;
         while(_loc10_ < _loc1_)
         {
            _loc2_ = this["learnMC"]["skill_" + _loc11_];
            _loc2_.visible = true;
            _loc2_.skill = _loc13_[_loc10_];
            _loc2_["nameTxt"].text = _loc13_[_loc10_].name;
            _loc2_["levelMC"].visible = true;
            _loc2_["levelMC"]["levelTxt"].text = _loc13_[_loc10_].level;
            _loc3_ = Central.main.getLib(_loc13_[_loc10_].swfName);
            _loc3_.scaleX = this.ICON_SCALE;
            _loc3_.scaleY = this.ICON_SCALE;
            _loc2_["iconMC"]["iconHolder"].addChild(_loc3_);
            _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc13_[_loc10_].id);
            Central.main.showDynamicTooltip(_loc2_["iconMC"],String("<font size=\'16\'>" + _loc5_ + "</font>"));
            _loc2_["embTick"].visible = true;
            _loc2_["depTick"].visible = true;
            _loc2_["lvTick"].visible = true;
            _loc2_["warnIcon"].visible = false;
            _loc2_["warnTxt"].visible = false;
            Central.main.hideDynamicTooltip(_loc2_);
            _loc6_ = uint(_loc13_[_loc10_].depend_skill);
            _loc2_["iconMC2"].visible = true;
            if(_loc6_ != 0)
            {
               _loc7_ = "skill" + _loc6_;
               _loc8_ = this.skillIDtoSwfName(_loc7_);
               _loc4_ = Central.main.getLib(_loc8_);
               _loc4_.scaleX = this.ICON_SCALE;
               _loc4_.scaleY = this.ICON_SCALE;
               _loc2_["iconMC2"]["iconHolder"].addChild(_loc4_);
               Central.main.showDynamicTooltip(_loc2_["iconMC2"],String("<font size=\'16\'>" + Central.main.langLib.get(1414) + "<br><b>" + Central.main.SKILL_DATA[_loc7_].name + "</b></font>"));
               if(Central.main.getMainChar().hasSkill(_loc7_))
               {
                  _loc2_["depAlert"].visible = false;
                  _loc2_["depTick"].visible = true;
                  _loc2_["iconMC2"].filters = null;
               }
               else
               {
                  _loc2_["depAlert"].visible = true;
                  _loc2_["depTick"].visible = false;
                  _loc2_["iconMC2"].filters = [this.dimFilter];
               }
            }
            else
            {
               _loc2_["iconMC2"].gotoAndStop(Timeline.DISABLE);
               _loc2_["depAlert"].visible = false;
               _loc2_["depTick"].visible = false;
            }
            if(_loc13_[_loc10_].premium)
            {
               _loc2_["ninjaEmblem"].visible = true;
               if(Account.getAccountType() != Account.PREMIUM)
               {
                  _loc2_["embAlert"].visible = true;
                  _loc2_["embTick"].visible = false;
                  _loc2_["ninjaEmblem"].filters = [this.dimFilter];
               }
               else
               {
                  _loc2_["embAlert"].visible = false;
                  _loc2_["embTick"].visible = true;
                  _loc2_["ninjaEmblem"].filters = null;
               }
            }
            else
            {
               _loc2_["ninjaEmblem"].visible = false;
               _loc2_["embTick"].visible = false;
               _loc2_["embAlert"].visible = false;
            }
            if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < _loc13_[_loc10_].level)
            {
               _loc2_.gotoAndStop("dim");
               _loc2_["msgTxt"].text = "";
               _loc2_["msgTxt2"].text = "";
               _loc2_["levelMC"].filters = [this.dimFilter];
               _loc2_["lvAlert"].visible = true;
               _loc2_["lvTick"].visible = false;
            }
            else if(_loc13_[_loc10_].crystal)
            {
               _loc2_.gotoAndStop("dim");
               _loc2_["warnIcon"].visible = true;
               _loc2_["warnTxt"].text = "";
               if(_loc13_[_loc10_].vendor)
               {
                  Central.main.showDynamicTooltip(_loc2_,String("<font size=\'16\'>" + Central.main.langLib.get(1395) + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc2_,String("<font size=\'16\'>" + Central.main.langLib.get(1396) + "</font>"));
               }
               _loc2_["warnTxt"].visible = true;
               _loc2_["levelMC"].visible = false;
               _loc2_["iconMC2"].visible = false;
               _loc2_["ninjaEmblem"].visible = false;
               _loc2_["embTick"].visible = false;
               _loc2_["depTick"].visible = false;
               _loc2_["lvTick"].visible = false;
               _loc2_["embAlert"].visible = false;
               _loc2_["depAlert"].visible = false;
               _loc2_["lvAlert"].visible = false;
               _loc2_["newMc"].visible = false;
            }
            else if(!Central.main.getMainChar().hasSkill(_loc7_) && _loc6_ != 0)
            {
               _loc2_.gotoAndStop("dim");
               _loc2_["msgTxt"].text = "";
               _loc2_["msgTxt2"].text = "";
            }
            else if(Central.main.getMainChar().hasSkill(_loc13_[_loc10_].id))
            {
               _loc2_.gotoAndStop(Timeline.ENABLE);
               _loc2_["msgTxt"].text = "";
               _loc2_["msgTxt2"].text = Central.main.langLib.get(80);
               _loc2_["levelMC"].visible = false;
               _loc2_["iconMC2"].visible = false;
               _loc2_["ninjaEmblem"].visible = false;
               _loc2_["embTick"].visible = false;
               _loc2_["depTick"].visible = false;
               _loc2_["lvTick"].visible = false;
               _loc2_["embAlert"].visible = false;
               _loc2_["depAlert"].visible = false;
               _loc2_["lvAlert"].visible = false;
            }
            else
            {
               _loc2_.gotoAndStop(Timeline.ENABLE);
               _loc2_["msgTxt"].text = "";
               _loc2_["msgTxt2"].text = "";
            }
            _loc9_ = false;
            if(Central.main.getMainChar().trainingSkill != null)
            {
               if(Central.main.getMainChar().trainingSkill.id == _loc13_[_loc10_].id)
               {
                  _loc9_ = true;
               }
            }
            if(Central.main.getMainChar().trainingFdSkill != null)
            {
               if(Central.main.SKILL_DATA[Central.main.getMainChar().trainingFdSkill.skill].id == _loc13_[_loc10_].id)
               {
                  _loc9_ = true;
               }
            }
            if(_loc9_)
            {
               _loc2_.gotoAndStop(Timeline.ENABLE);
               _loc2_["trainingMc"].gotoAndPlay(Timeline.SHOW);
               _loc2_["msgTxt"].htmlText = "<font color=\'#00CC66\'>" + Central.main.langLib.get(82) + "</font>";
               _loc2_["msgTxt2"].text = "";
               _loc2_["levelMC"].visible = false;
               _loc2_["iconMC2"].visible = false;
               _loc2_["ninjaEmblem"].visible = false;
               _loc2_["embTick"].visible = false;
               _loc2_["depTick"].visible = false;
               _loc2_["lvTick"].visible = false;
               _loc2_["embAlert"].visible = false;
               _loc2_["depAlert"].visible = false;
               _loc2_["lvAlert"].visible = false;
               _loc2_["newMc"].visible = false;
            }
            if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < _loc13_[_loc10_].level || !Central.main.getMainChar().hasSkill(_loc7_) && _loc6_ != 0 || Boolean(_loc13_[_loc10_].crystal))
            {
               _loc2_.removeEventListener(MouseEvent.CLICK,this.showDetail);
            }
            else
            {
               MovieClipButton.enableButton(_loc2_);
               _loc2_.addEventListener(MouseEvent.CLICK,this.showDetail);
            }
            _loc11_++;
            _loc10_++;
         }
         _loc10_ = _loc11_;
         while(_loc10_ < this.SKILL_PER_PAGE + 1)
         {
            _loc2_ = this["learnMC"]["skill_" + _loc11_];
            _loc2_.visible = false;
            _loc11_++;
            _loc10_++;
         }
         if(this.totalPage == 0)
         {
            this["learnMC"]["pageTxt"].text = "";
         }
         else
         {
            this["learnMC"]["pageTxt"].text = this.curPage + "/" + this.totalPage;
         }
         this["learnMC"]["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["learnMC"]["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function clearSkillDetail() : void
      {
         var _loc1_:MovieClip = this["learnMC"];
         _loc1_["iconLv"].visible = false;
         _loc1_["levelTxt"].text = "";
         _loc1_["skillTypeIcon"].gotoAndStop(Timeline.IDLE);
         _loc1_["nameTxt"].text = "";
         _loc1_["descriptionTxt"].text = "";
         _loc1_["iconChakra"].visible = false;
         _loc1_["cpTxt"].text = "";
         _loc1_["healIcon"].visible = false;
         _loc1_["healTxt"].text = "";
         _loc1_["damageIcon"].visible = false;
         _loc1_["damageTxt"].text = "";
         _loc1_["iconCooldown"].visible = false;
         _loc1_["cooldownTxt"].text = "";
         _loc1_["btnPreview"].visible = false;
         _loc1_["btnBuy"].visible = false;
         _loc1_["cloudMC"].visible = false;
         _loc1_["requireTxt"].visible = false;
         _loc1_["trainingIcon"].visible = false;
         _loc1_["trainTimeTxt"].text = "";
         _loc1_["levelMC"].filters = null;
         _loc1_["levelMC"].visible = false;
         _loc1_["levelMC"]["levelTxt"].text = "";
         _loc1_["embTick"].visible = false;
         _loc1_["depTick"].visible = false;
         _loc1_["lvTick"].visible = false;
         _loc1_["embAlert"].visible = false;
         _loc1_["depAlert"].visible = false;
         _loc1_["lvAlert"].visible = false;
         _loc1_["ninjaEmblem"].visible = false;
         _loc1_["warnIcon"].visible = false;
         _loc1_["warnTxt"].visible = false;
         _loc1_["iconMC2"].visible = false;
         _loc1_["iconMC2"].filters = null;
         _loc1_["iconMC2"].gotoAndStop(Timeline.ENABLE);
         GF.removeAllChild(_loc1_["iconMC"]["iconHolder"]);
         GF.removeAllChild(_loc1_["iconMC2"]["iconHolder"]);
         _loc1_["iconMC"].visible = false;
         Central.main.hideDynamicTooltip(_loc1_["iconLv"]);
         Central.main.hideDynamicTooltip(_loc1_["iconChakra"]);
         Central.main.hideDynamicTooltip(_loc1_["iconCooldown"]);
         Central.main.hideDynamicTooltip(_loc1_["damageIcon"]);
         Central.main.hideDynamicTooltip(_loc1_["healIcon"]);
         Central.main.hideDynamicTooltip(_loc1_["iconMC2"]);
      }
      
      private function clearSkillList() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:uint = 0;
         _loc2_ = 1;
         while(_loc2_ <= this.SKILL_PER_PAGE)
         {
            _loc1_ = this["learnMC"]["skill_" + _loc2_];
            MovieClipButton.highlight(this["learnMC"]["skill_" + _loc2_],false);
            _loc1_.gotoAndStop(Timeline.ENABLE);
            _loc1_["nameTxt"].text = "";
            _loc1_["levelMC"].filters = null;
            _loc1_["levelMC"].visible = false;
            _loc1_["levelMC"]["levelTxt"].text = "";
            _loc1_["trainingMc"].gotoAndStop(Timeline.IDLE);
            _loc1_["msgTxt"].text = "";
            _loc1_["msgTxt2"].text = "";
            _loc1_["ninjaEmblem"].filters = null;
            _loc1_["ninjaEmblem"].visible = false;
            _loc1_["embTick"].visible = false;
            _loc1_["depTick"].visible = false;
            _loc1_["lvTick"].visible = false;
            _loc1_["embAlert"].visible = false;
            _loc1_["depAlert"].visible = false;
            _loc1_["lvAlert"].visible = false;
            _loc1_["newMc"].visible = false;
            _loc1_["iconMC2"].visible = false;
            _loc1_["iconMC2"].filters = null;
            _loc1_["iconMC2"].gotoAndStop(Timeline.ENABLE);
            GF.removeAllChild(_loc1_["iconMC"]["iconHolder"]);
            GF.removeAllChild(_loc1_["iconMC2"]["iconHolder"]);
            MovieClipButton.disableButton(_loc1_);
            if(_loc1_.hasEventListener(MouseEvent.CLICK))
            {
               _loc1_.removeEventListener(MouseEvent.CLICK,this.showDetail);
            }
            Central.main.hideDynamicTooltip(_loc1_["iconMC2"]);
            _loc2_++;
         }
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnNextPage":
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
               }
               this.updateSkillList();
               break;
            case "btnPrevPage":
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
               }
               this.updateSkillList();
         }
      }
      
      private function showDetail(param1:MouseEvent) : void
      {
         MovieClipButton.highlight(this.selectedSkillButton,false);
         this.selectedSkillButton = MovieClip(param1.currentTarget);
         MovieClipButton.highlight(this.selectedSkillButton);
         this.selectedSkill = param1.currentTarget.skill;
         this.showSkillDetail();
      }
      
      private function buySkill(param1:MouseEvent) : void
      {
         var _loc2_:HashMap = null;
         var _loc3_:uint = 0;
         var _loc4_:String = null;
         if(Central.main.getMainChar().trainingFdSkill)
         {
            Central.main.showAmfLoading();
            Central.main.amfClient.service("VisitFriendService.learn",[Account.getAccountSessionKey(),Central.main.getMainChar().trainingFdSkill.target,Central.main.getMainChar().trainingFdSkill.skill],this.onBuySkillResult);
            return;
         }
         if(this.selectedSkill == null)
         {
            Central.main.showInfo(Central.main.langLib.get(570));
            return;
         }
         if(Central.main.SKILL_DATA[this.selectedSkill.id].crystal > 0)
         {
            Central.main.showInfo(Central.main.langLib.get(566));
            return;
         }
         if(!Central.main.SKILL_DATA[this.selectedSkill.id].vendor)
         {
            Central.main.showInfo(Central.main.langLib.get(567));
            return;
         }
         if(this.myChar.getData("character_level") < Central.main.SKILL_DATA[this.selectedSkill.id].level)
         {
            Central.main.showInfo(Central.main.langLib.get(266));
            return;
         }
         if(this.myChar.hasSkill(this.selectedSkill.id))
         {
            Central.main.showInfo(Central.main.langLib.get(92));
            return;
         }
         _loc2_ = this.myChar.getSkillTypes(true);
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            if(_loc2_.find(Central.main.getMainChar().trainingFdSkill.skillType) == null)
            {
               switch(Central.main.getMainChar().trainingFdSkill.skillType)
               {
                  case "fire":
                  case "earth":
                  case "lightning":
                  case "water":
                  case "wind":
                     _loc3_ = _loc2_.find(Central.main.getMainChar().trainingFdSkill.skillType);
                     _loc3_++;
                     _loc2_.insert(Central.main.getMainChar().trainingFdSkill.skillType,_loc3_);
               }
            }
         }
         if(Account.getAccountType() == 1 && _loc2_.toArray().length >= 2 && _loc2_.find(this.selectedSkill.type) == null && SkillData.ALL_NINJUTSU_TYPES.indexOf(this.selectedSkill.type) >= 0)
         {
            Central.main.showInfo(Central.main.langLib.get(568));
            return;
         }
         if(Account.getAccountType() == 2 && _loc2_.toArray().length >= 3 && _loc2_.find(this.selectedSkill.type) == null && SkillData.ALL_NINJUTSU_TYPES.indexOf(this.selectedSkill.type) >= 0)
         {
            Central.main.showInfo(Central.main.langLib.get(90));
            return;
         }
         if(!Central.main.getMainChar().hasSkill("skill" + this.selectedSkill.depend_skill) && this.selectedSkill.depend_skill != 0)
         {
            _loc4_ = "skill" + this.selectedSkill.depend_skill;
            Central.main.showInfo(Central.main.langLib.get(1371).replace("[dependence]",Central.main.SKILL_DATA[_loc4_].name));
            return;
         }
         if(this.selectedSkill == null)
         {
            this.disableLearnBtn();
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("VisitFriendService.learnSkillFromFriend",[Account.getAccountSessionKey(),this.visitCharacterId,this.selectedSkill.id],this.onBuySkillResult);
      }
      
      private function skillIDtoName(param1:String) : String
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = Central.main.SKILL_DATA_ARR;
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            if(_loc3_[_loc2_].id == param1)
            {
               return _loc3_[_loc2_].name;
            }
            _loc2_++;
         }
         return null;
      }
      
      private function onBuySkillResult(param1:Object) : void
      {
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onBuySkillResult :: error code " + String(param1.error));
            return;
         }
         Central.main.hideAmfLoading();
         var _loc2_:Array = param1.result as Array;
         if(_loc2_)
         {
            this.disableLearnBtn();
            Central.main.getMainChar().trainingFdSkill = {};
            this["progressMc"].startTrainSkillModule(this.refreshSkillPanel);
         }
      }
      
      private function disableLearnBtn() : void
      {
         if(this["learnMC"]["btnBuy"])
         {
            this["learnMC"]["btnBuy"].filters = [this.dimFilter];
            this.disableButton(this["learnMC"]["btnBuy"],this.buySkill,ButtonData.VISITFRIENDLEARN);
         }
      }
      
      private function enableLearnBtn() : void
      {
         if(this["learnMC"]["btnBuy"])
         {
            this["learnMC"]["btnBuy"].filters = null;
            Central.main.initButton(this["learnMC"]["btnBuy"],this.buySkill,ButtonData.VISITFRIENDLEARN);
         }
      }
      
      private function viewSkill(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         if(!Skill.hasSkill(this.selectedSkill.id))
         {
            Central.main.loadSwf(["swf/skills/" + this.selectedSkill.swfName + ".swf"],this.gotoPreview);
         }
         else
         {
            _loc2_ = new Object();
            _loc2_["swf/skills/" + this.selectedSkill.swfName + ".swf"] = Skill.getSkill(this.selectedSkill.id);
            this.gotoPreview(_loc2_);
         }
      }
      
      private function gotoPreview(param1:Object) : void
      {
         if(!Skill.hasSkill(this.selectedSkill.id))
         {
            Skill.setSkill(this.selectedSkill.id,param1["swf/skills/" + this.selectedSkill.swfName + ".swf"]);
         }
         this.loadedSkill = Skill.getSkill(this.selectedSkill.id);
         this.loadedSkill.setActionFinishCB(this.enableBackBtn);
         Central.main.getMainChar().cloneCustomization(this.loadedSkill);
         this["learnMC"].gotoAndPlay("preview");
      }
      
      private function playSkill(param1:MouseEvent) : void
      {
         this["learnMC"]["btnClosePreview"].visible = false;
         if(this["learnMC"]["btnClosePreview"].hasEventListener(MouseEvent.CLICK))
         {
            this["learnMC"]["btnClosePreview"].removeEventListener(MouseEvent.CLICK,this.gotoLearn2);
         }
         this.loadedSkill.isPlaySpecialEffect = false;
         this.loadedSkill.gotoAndPlay(2);
      }
      
      private function enableBackBtn() : void
      {
         if(!this["learnMC"]["btnClosePreview"].hasEventListener(MouseEvent.CLICK))
         {
            this["learnMC"]["btnClosePreview"].addEventListener(MouseEvent.CLICK,this.gotoLearn2);
         }
         this["learnMC"]["btnClosePreview"].visible = true;
      }
      
      private function gotoLearn(param1:MouseEvent) : void
      {
         this["learnMC"].gotoAndPlay("learn");
      }
      
      private function gotoLearn2(param1:MouseEvent) : void
      {
         this["learnMC"].gotoAndStop(Timeline.SHOW);
      }
      
      private function amfGetCharacter(param1:uint) : void
      {
         Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),param1,true],this.onAmfGetCharacterResult);
      }
      
      private function onAmfGetCharacterResult(param1:Object) : void
      {
         var _loc2_:uint = 0;
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onAmfGetCharacterResult :: error code " + String(param1.error));
            return;
         }
         var _loc3_:DBCharacter = Central.main.dataParser.parseRawCharacter(param1.result,true);
         if(this.visitCharacterId == _loc3_.character_id)
         {
            this.targetChar = Central.main.createCharacter(_loc3_);
            this.targetCharPet = param1.pet_data;
            if(param1.pumpkin_power_level)
            {
               this.targetPumpkinPower = param1.pumpkin_power_level;
            }
            if(param1.achievement)
            {
               this.targetChar.achievement = param1.achievement as Array;
               _loc2_ = 0;
               while(_loc2_ < this.targetChar.achievement.length)
               {
                  this.targetChar.achievement[_loc2_] = int(this.targetChar.achievement[_loc2_]);
                  _loc2_++;
               }
            }
            if(param1.achievement_point != null)
            {
               this.targetChar.achievementPoint = param1.achievement_point;
            }
            if(param1.recent_achievement)
            {
               this.targetChar.recentAchievement = param1.recent_achievement as Array;
               _loc2_ = 0;
               while(_loc2_ < this.targetChar.recentAchievement.length)
               {
                  this.targetChar.recentAchievement[_loc2_] = int(this.targetChar.recentAchievement[_loc2_]);
                  _loc2_++;
               }
            }
            if(param1.statistic_battle)
            {
               this.targetChar.statisticBattle = param1.statistic_battle as Object;
            }
            if(param1.char_statistic)
            {
               this.targetChar.statisticChar = param1.char_statistic as Object;
            }
            this.targetCharAccount = param1.account_type;
            Central.main.loadCharacterSwf([this.targetChar],this.gotoShow);
         }
      }
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         var _loc4_:* = param1;
         var _loc5_:Function = param2;
         var _loc6_:String = param3;
         _loc4_.stop();
         _loc4_["clickMask"].buttonMode = false;
         _loc4_.gotoAndStop(1);
         _loc4_.removeEventListener(MouseEvent.MOUSE_OUT,this.onDisableButtonHover);
         _loc4_.addEventListener(MouseEvent.MOUSE_OUT,this.onDisableButtonHover);
         _loc4_.removeEventListener(MouseEvent.MOUSE_OVER,this.onDisableButtonHover);
         _loc4_.addEventListener(MouseEvent.MOUSE_OVER,this.onDisableButtonHover);
         if(_loc4_.hasEventListener(MouseEvent.CLICK))
         {
            _loc4_.removeEventListener(MouseEvent.CLICK,_loc5_);
         }
         if(_loc6_ != null && _loc6_ != "")
         {
            _loc4_["txt"].text = Central.main.langLib.btnTxt(_loc6_);
         }
         if(_loc6_ == "")
         {
            _loc4_["txt"].text = "";
         }
         _loc4_.filters = [this.dimFilter];
      }
      
      private function onDisableButtonHover(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      private function gotoHelpPage(param1:MouseEvent) : void
      {
         Central.main.gotoURL(Data.FAQ_URL_LEARNSKILLFROMFRIEND,"_blank");
      }
      
      private function skillIDtoSwfName(param1:String) : String
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = Central.main.SKILL_DATA_ARR;
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            if(_loc3_[_loc2_].id == param1)
            {
               return _loc3_[_loc2_].swfName;
            }
            _loc2_++;
         }
         return null;
      }
      
      private function btnOverEffect(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget.parent);
         _loc2_["btn"].gotoAndStop(2);
      }
      
      private function btnOutEffect(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget.parent);
         _loc2_["btn"].gotoAndStop(1);
      }
      
      private function getHalloRequestFd() : void
      {
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.getHash(this.visitCharacterId);
         Central.main.amfClient.service("Halloween.checkRequestSent",[Account.getAccountSessionKey(),this.visitCharacterId,_loc1_],this.onAmfGetHalloRequestFdResult);
      }
      
      private function onAmfGetHalloRequestFdResult(param1:Object) : void
      {
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onAmfGetHalloRequestFdResult :: error code " + String(param1.error));
            return;
         }
         var _loc2_:Boolean = param1.aldready_sent as Boolean;
         this.isRequestToday = _loc2_;
         if(this.localTestMode)
         {
            this.gotoShow();
         }
         else
         {
            this.amfGetCharacter(this.visitCharacterId);
         }
         Central.main.hideAmfLoading();
      }
      
      private function onBtnRequest(param1:MouseEvent) : *
      {
         Central.main.disableButton(this["menuMC"]["requestBtn"],this.onBtnRequest,ButtonData.ASK_FOR);
         this["menuMC"]["requestBtn"].filters = [this.dimFilter];
         this.isRequestToday = true;
         Central.sns.sendRequestNotification(this.visitFacebookId,Central.main.langLib.get(1604)[13],"");
      }
      
      private function onAmfSendHalloRequestResult(param1:Object) : void
      {
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onAmfSendHalloRequestResult :: error code " + String(param1.error));
            return;
         }
         Central.main.disableButton(this["menuMC"]["requestBtn"],this.onBtnRequest,ButtonData.ASK_FOR);
         this["menuMC"]["requestBtn"].filters = [this.dimFilter];
         this.isRequestToday = true;
         Central.main.hideAmfLoading();
      }
      
      internal function frame1() : *
      {
         this.onIdle();
      }
      
      internal function frame7() : *
      {
         trace("start show Frame");
         this.onShow();
      }
      
      internal function frame26() : *
      {
         gotoAndStop(1);
      }
   }
}

