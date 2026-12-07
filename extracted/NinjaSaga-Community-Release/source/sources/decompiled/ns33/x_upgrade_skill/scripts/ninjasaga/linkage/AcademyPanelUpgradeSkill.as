package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Skill;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="960", height="550", backgroundColor="#333333", frameRate="17")]
   public class AcademyPanelUpgradeSkill extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var firstUpdateProgress:Boolean = true;
      
      private var langArr:Array = [];
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var yellowFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":16776960,
         "strength":5,
         "blurX":6,
         "blurY":6,
         "alpha":0.5
      });
      
      private const SKILL_PER_PAGE:uint = 12;
      
      private const SKILL_TYPE:Array = ["wind","fire","lightning","earth","water"];
      
      private const ALL_NINJUTSU_TYPES:Array = ["wind","fire","lightning","earth","water","taijutsu","genjutsu"];
      
      private const SKILL_TYPE_BUTTON_ARR:Array = ["btnWind","btnFire","btnLightning","btnEarth","btnWater","btnTaijutsu","btnGenjutsu"];
      
      private const SKILL_TYPE_BUTTON_NAME_ARR:Array = [ButtonData.WIND,ButtonData.FIRE,ButtonData.THUNDER,ButtonData.EARTH,ButtonData.WATER,ButtonData.TAIJUTSU,ButtonData.GENJUTSU];
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var selectedSkill:Object = null;
      
      private var selectedLowerSkill:Object = null;
      
      private var selectedSkillButton:MovieClip;
      
      private var selectedSkillType:String;
      
      private var selectedSkillTypeButton:MovieClip;
      
      private var loadedSwf:MovieClip;
      
      private const ICON_SCALE:Number = 1;
      
      private var welcomeText:String = "";
      
      private var connectingAmf:Boolean = false;
      
      private var confirmedSkillId:String;
      
      private var isSelectBtn:Boolean;
      
      private var isSelectBtnPress:Boolean;
      
      private var totalSkillNum:int = 0;
      
      private var viewedSkill:Object = [];
      
      private var nextLvSkillMc:MovieClip;
      
      private var LimitedIronMan2011Arr:Array = ["skill368"];
      
      private var LimitedArr:Array = [LimitedIronMan2011Arr];
      
      private var LimitedItemArr:Array = [];
      
      private var SkipSkillArr:Array = [392];
      
      public function AcademyPanelUpgradeSkill()
      {
         super();
         addFrameScript(0,frame1,9,frame10,16,frame17,27,frame28,28,frame29);
         this.langArr = Central.main.langLib.get(1632);
      }
      
      public function show(param1:String = null) : void
      {
         var _loc2_:int = 0;
         if(param1)
         {
            this.selectedSkillType = param1;
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < SKILL_TYPE.length)
            {
               if(Central.main.getMainChar().hasSkillType(SKILL_TYPE[_loc2_]))
               {
                  this.selectedSkillType = SKILL_TYPE[_loc2_];
                  break;
               }
               _loc2_++;
            }
         }
         this.gotoShow();
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function gotoHide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit(param1:MovieClip = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function gotoShow(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoDetail(param1:MouseEvent = null) : void
      {
         this.gotoAndStop(Timeline.ACADEMY_DETAIL);
      }
      
      private function gotoView(param1:Object) : void
      {
         if(!Skill.hasSkill(this.viewedSkill.id))
         {
            Skill.setSkill(this.viewedSkill.id,param1["swf/skills/" + this.viewedSkill.swfName + ".swf"]);
         }
         this.loadedSwf = Skill.getSkill(this.viewedSkill.id);
         this.loadedSwf.setActionFinishCB(this.enableBackBtn);
         Central.main.getMainChar().cloneCustomization(this.loadedSwf);
         this["panel"]["skillViewMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoEquip(param1:MouseEvent) : void
      {
         this.hide();
         Central.main.mapMenu.gotoAndPlay(Timeline.SKILL);
      }
      
      private function onUnlock() : void
      {
      }
      
      private function updateCharSchool() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:HashMap = null;
         var _loc8_:uint = 0;
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            _loc6_ = Central.main.getMainChar().trainingFdSkill.skillType;
         }
         _loc2_ = 1;
         _loc1_ = 0;
         while(_loc1_ < 3)
         {
            _loc3_ = this["schoolHolder" + _loc2_];
            GF.removeAllChild(_loc3_);
            _loc2_++;
            _loc1_++;
         }
         _loc2_ = 1;
         _loc1_ = 0;
         while(_loc1_ < SKILL_TYPE.length)
         {
            if(_loc2_ <= 3)
            {
               _loc3_ = this["schoolHolder" + _loc2_];
               if(Boolean(Central.main.getMainChar().hasSkillType(SKILL_TYPE[_loc1_])) || _loc6_ == SKILL_TYPE[_loc1_])
               {
                  switch(SKILL_TYPE[_loc1_])
                  {
                     case "fire":
                        _loc4_ = new fire_tab();
                        _loc5_ = Central.main.langLib.btnTxt(ButtonData.FIRE);
                        break;
                     case "earth":
                        _loc4_ = new earth_tab();
                        _loc5_ = Central.main.langLib.btnTxt(ButtonData.EARTH);
                        break;
                     case "lightning":
                        _loc4_ = new lightning_tab();
                        _loc5_ = Central.main.langLib.btnTxt(ButtonData.THUNDER);
                        break;
                     case "water":
                        _loc4_ = new water_tab();
                        _loc5_ = Central.main.langLib.btnTxt(ButtonData.WATER);
                        break;
                     case "wind":
                        _loc4_ = new wind_tab();
                        _loc5_ = Central.main.langLib.btnTxt(ButtonData.WIND);
                  }
                  Central.main.showDynamicTooltip(_loc3_,String("<font size=\'16\'>" + _loc5_ + "</font>"));
                  _loc4_.stop();
                  _loc3_.addChild(_loc4_);
                  _loc2_++;
               }
            }
            _loc1_++;
         }
         _loc7_ = Central.main.getMainChar().getSkillTypes(true);
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            if(_loc7_.find(Central.main.getMainChar().trainingFdSkill.skillType) == null)
            {
               switch(Central.main.getMainChar().trainingFdSkill.skillType)
               {
                  case "fire":
                  case "earth":
                  case "lightning":
                  case "water":
                  case "wind":
                     _loc8_ = _loc7_.find(Central.main.getMainChar().trainingFdSkill.skillType);
                     _loc8_ = _loc8_ + 1;
                     _loc7_.insert(Central.main.getMainChar().trainingFdSkill.skillType,_loc8_);
               }
            }
         }
         _loc1_ = _loc7_.toArray().length + 1;
         while(_loc1_ <= 3)
         {
            _loc3_ = this["schoolHolder" + _loc1_];
            switch(_loc1_)
            {
               case 1:
                  _loc4_ = new element_1();
                  _loc5_ = Central.main.langLib.get(1399);
                  break;
               case 2:
                  _loc4_ = new element_2();
                  _loc5_ = Central.main.langLib.get(1400);
                  break;
               case 3:
                  _loc4_ = new element_3();
                  _loc5_ = Central.main.langLib.get(1401);
                  if(Central.main.account.getAccountType() == Central.main.account.FREE)
                  {
                     if(_loc7_.toArray().length + 1 == 3)
                     {
                        Central.main.initButton(_loc4_,this.showUpgradePage,null);
                     }
                  }
            }
            Central.main.showDynamicTooltip(_loc3_,String("<font size=\'16\'>" + _loc5_ + "</font>"));
            _loc4_.stop();
            _loc3_.addChild(_loc4_);
            _loc1_++;
         }
      }
      
      private function showUnlockPage() : void
      {
         var _loc1_:HashMap = null;
         this["btnPremium"].visible = false;
         this["unlockPage"].visible = false;
         this["unlockPage"]["txt"].text = "";
         this["unlockPage"]["emblemIcon"].visible = false;
         this["unlockPage"]["premiumTxt"].text = "";
         this["unlockPage"]["premiumAlert"].visible = false;
         if(this.selectedSkillType != null)
         {
            _loc1_ = Central.main.getMainChar().getSkillTypes(true);
            if(Central.main.account.getAccountType() == Central.main.account.FREE)
            {
               if(this.selectedSkillType != SkillData.TYPE_TAIJUTSU && this.selectedSkillType != SkillData.TYPE_GENJUTSU)
               {
                  if(_loc1_.toArray().length == 2 && _loc1_.find(this.selectedSkillType) == null)
                  {
                     this["unlockPage"].visible = true;
                     this["unlockPage"]["txt"].text = Central.main.langLib.get(1380);
                     this["unlockPage"]["emblemIcon"].visible = true;
                     this["btnPremium"].visible = true;
                     if(!this["btnPremium"].hasEventListener(MouseEvent.CLICK))
                     {
                        Central.main.initButton(this["btnPremium"],this.showUpgradePage,ButtonData.GET_EMBLEM);
                     }
                  }
               }
            }
            else if(this.selectedSkillType != SkillData.TYPE_TAIJUTSU && this.selectedSkillType != SkillData.TYPE_GENJUTSU)
            {
               if(_loc1_.toArray().length == 3 && _loc1_.find(this.selectedSkillType) == null)
               {
                  this["unlockPage"].visible = true;
                  this["unlockPage"]["premiumTxt"].text = Central.main.langLib.get(1381);
                  this["unlockPage"]["premiumAlert"].visible = true;
               }
            }
         }
      }
      
      private function onShow(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         param1 = param1["panel"];
         this.clearDetail();
         this.clearSkillList();
         this.updateGoldDisplay();
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.gotoHide);
         param1["titleTxt"].text = this.langArr[0];
         Central.main.initButton(param1["convertBtn"],this.showConvertGold);
         Central.main.initButton(param1["getMoreBtn"],this.showPaymentGateway);
         param1["titleTxt_2"].visible = false;
         param1["titleTxt_2"].text = "";
         param1["academyBtn"].visible = false;
         Central.main.disableButton(param1["academyBtn"],this.goToLearnJustu,ButtonData.ACADEMY);
         param1["progressMc"].visible = false;
         param1["progressMc2"].visible = false;
         if(Central.main.upgradeGroupID != 0)
         {
            _loc3_ = Central.main.SKILL_DATA_ARR;
            _loc4_ = [];
            _loc2_ = 0;
            while(_loc2_ < _loc3_.length)
            {
               if(_loc3_[_loc2_].upgrade_group == Central.main.upgradeGroupID)
               {
                  _loc4_.push(_loc3_[_loc2_]);
               }
               _loc2_++;
            }
            _loc4_.sortOn(["level","crystal"],[Array.NUMERIC,Array.CASEINSENSITIVE]);
            _loc2_ = 0;
            while(_loc2_ < _loc4_.length)
            {
               if(Central.main.getMainChar().hasSkill(_loc4_[_loc2_].id))
               {
                  if(_loc2_ != _loc4_.length - 1)
                  {
                     this.selectedSkill = _loc4_[_loc2_ + 1];
                     this.selectedSkill.Max = 0;
                  }
                  else
                  {
                     this.selectedSkill = _loc4_[_loc2_];
                     this.selectedSkill.Max = 1;
                  }
               }
               _loc2_++;
            }
            this.selectedSkillType = this.selectedSkill.type;
         }
         this.updateTabBtn();
      }
      
      private function updateTabBtn() : void
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:String = null;
         var _loc6_:MovieClip = null;
         var _loc7_:MovieClip = null;
         var _loc1_:MovieClip = this["panel"];
         var _loc2_:Boolean = true;
         _loc3_ = 1;
         this.isSelectBtn = true;
         this.isSelectBtnPress = false;
         _loc4_ = 0;
         while(_loc4_ < 5)
         {
            _loc5_ = String(this.SKILL_TYPE_BUTTON_ARR[_loc4_]).substr(3,String(this.SKILL_TYPE_BUTTON_ARR[_loc4_]).length).toLowerCase();
            if(Central.main.getMainChar().hasSkillType(_loc5_))
            {
               _loc6_ = _loc1_["btnTab" + _loc3_];
               _loc7_ = new MovieClip();
               switch(_loc5_)
               {
                  case "fire":
                     _loc7_ = new fire();
                     break;
                  case "earth":
                     _loc7_ = new earth();
                     break;
                  case "lightning":
                     _loc7_ = new lightning();
                     break;
                  case "water":
                     _loc7_ = new water();
                     break;
                  case "wind":
                     _loc7_ = new wind();
               }
               _loc6_.addChild(_loc7_);
               _loc6_.visible = true;
               _loc6_.skillType = _loc5_;
               MovieClip(_loc6_.getChildAt(0)).skillType = _loc5_;
               MovieClip(_loc6_.getChildAt(0)).gotoAndStop("unselect");
               _loc3_++;
            }
            _loc4_++;
         }
         _loc3_ = 4;
         _loc4_ = 6;
         while(_loc4_ < 7)
         {
            _loc5_ = String(this.SKILL_TYPE_BUTTON_ARR[_loc4_]).substr(3,String(this.SKILL_TYPE_BUTTON_ARR[_loc4_]).length).toLowerCase();
            if(Central.main.getMainChar().hasSkillType(_loc5_))
            {
               _loc6_ = _loc1_["btnTab" + _loc3_];
               _loc7_ = new MovieClip();
               switch(_loc5_)
               {
                  case "taijutsu":
                     _loc7_ = new taijutsu();
                     break;
                  case "genjutsu":
                     _loc7_ = new genjutsu();
               }
               _loc6_.addChild(_loc7_);
               _loc6_.visible = true;
               _loc6_.skillType = _loc5_;
               MovieClip(_loc6_.getChildAt(0)).skillType = _loc5_;
               MovieClip(_loc6_.getChildAt(0)).gotoAndStop("unselect");
               _loc3_++;
            }
            _loc4_++;
         }
         var _loc8_:HashMap = Central.main.getMainChar().getSkillTypes(true);
         _loc4_ = int(_loc8_.size) + 1;
         while(_loc4_ <= 3)
         {
            _loc6_ = _loc1_["btnTab" + _loc4_];
            switch(_loc4_)
            {
               case 1:
                  _loc7_ = new element_1();
                  this.onElement1Tab(_loc7_);
                  this["panel"]["academyBtn"].visible = true;
                  this["panel"]["titleTxt_2"].visible = true;
                  Central.main.initButton(this["panel"]["academyBtn"],this.goToLearnJustu,ButtonData.ACADEMY);
                  this["panel"]["titleTxt_2"].text = this.langArr[4];
                  this["panel"]["pageTxt"].text = "";
                  _loc2_ = false;
                  break;
               case 2:
                  _loc7_ = new element_2();
                  this.onElement2Tab(_loc7_);
                  break;
               case 3:
                  _loc7_ = new element_3();
                  this.onElement3Tab(_loc7_);
            }
            _loc7_.stop();
            _loc6_.addChild(_loc7_);
            _loc6_.visible = true;
            MovieClip(_loc6_.getChildAt(0)).skillType = null;
            _loc4_++;
         }
         if(_loc2_)
         {
            this["panel"]["pageTxt"].visible = true;
            this["panel"]["btnPrevPage"].visible = true;
            this["panel"]["btnNextPage"].visible = true;
            this["panel"]["PageShadow"].visible = true;
         }
      }
      
      public function onElement1Tab(param1:MovieClip) : void
      {
         var btn:MovieClip = param1;
         if(!btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.stop();
            btn.addEventListener(MouseEvent.CLICK,this.goToLearnJustu);
            btn.addEventListener(MouseEvent.MOUSE_OVER,function fn():void
            {
               btn.gotoAndStop(2);
            });
            btn.addEventListener(MouseEvent.MOUSE_OUT,function fn():void
            {
               btn.gotoAndStop(1);
            });
            Central.main.showDynamicTooltip(btn,String("<font size=\'16\'>" + Central.main.langLib.get(1399) + "</font>"));
         }
      }
      
      public function onElement2Tab(param1:MovieClip) : void
      {
         var skillTypes:HashMap = null;
         var btn:MovieClip = param1;
         if(!btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.stop();
            skillTypes = Central.main.getMainChar().getSkillTypes(true);
            switch(skillTypes.toArray().length)
            {
               case 0:
                  Central.main.showDynamicTooltip(btn,String("<font size=\'16\'>" + Central.main.langLib.get(1399) + "</font>"));
                  break;
               case 1:
                  Central.main.showDynamicTooltip(btn,String("<font size=\'16\'>" + Central.main.langLib.get(1400) + "</font>"));
            }
            btn.addEventListener(MouseEvent.CLICK,this.goToLearnJustu);
            btn.addEventListener(MouseEvent.MOUSE_OVER,function fn():void
            {
               btn.gotoAndStop(2);
            });
            btn.addEventListener(MouseEvent.MOUSE_OUT,function fn():void
            {
               btn.gotoAndStop(1);
            });
         }
      }
      
      public function onElement3Tab(param1:MovieClip) : void
      {
         var skillTypes:HashMap = null;
         var btn:MovieClip = param1;
         if(!btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.stop();
            btn.addEventListener(MouseEvent.MOUSE_OVER,function fn():void
            {
               btn.gotoAndStop(2);
            });
            btn.addEventListener(MouseEvent.MOUSE_OUT,function fn():void
            {
               btn.gotoAndStop(1);
            });
            skillTypes = Central.main.getMainChar().getSkillTypes(true);
            switch(skillTypes.toArray().length)
            {
               case 0:
                  Central.main.showDynamicTooltip(btn,String("<font size=\'16\'>" + Central.main.langLib.get(1399) + "</font>"));
                  btn.addEventListener(MouseEvent.CLICK,this.goToLearnJustu);
                  break;
               case 1:
                  Central.main.showDynamicTooltip(btn,String("<font size=\'16\'>" + Central.main.langLib.get(1400) + "</font>"));
                  btn.addEventListener(MouseEvent.CLICK,this.goToLearnJustu);
                  break;
               case 2:
                  Central.main.showDynamicTooltip(btn,String("<font size=\'16\'>" + Central.main.langLib.get(1401) + "</font>"));
                  if(Account.getAccountType() == Account.FREE)
                  {
                     btn.addEventListener(MouseEvent.CLICK,this.showUpgradePage);
                  }
                  else
                  {
                     btn.addEventListener(MouseEvent.CLICK,this.goToLearnJustu);
                  }
            }
         }
      }
      
      public function goToLearnJustu(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("academy");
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
            _loc2_ = Central.main.langLib.btnTxt(SKILL_TYPE_BUTTON_NAME_ARR[ALL_NINJUTSU_TYPES.indexOf(param1.skillType)]);
            Central.main.showDynamicTooltip(param1,String("<font size=\'16\'>" + _loc2_ + "</font>"));
         }
         if(!isSelectBtnPress)
         {
            isSelectBtnPress = true;
            param1["clickMask"].dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         }
      }
      
      private function changeSkillType(param1:MouseEvent = null) : void
      {
         var _loc2_:uint = 0;
         var _loc4_:MovieClip = null;
         var _loc3_:MovieClip = this["panel"];
         if(Central.main.upgradeGroupID == 0)
         {
            this.selectedSkillType = param1.currentTarget.parent.skillType;
         }
         this["panel"]["skillTypeBg"].gotoAndStop(this.selectedSkillType);
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            _loc4_ = _loc3_["btnTab" + (_loc2_ + 1)];
            if(_loc4_.skillType != null)
            {
               if(_loc4_.skillType != this.selectedSkillType)
               {
                  MovieClip(_loc4_.getChildAt(0)).gotoAndStop("unselect");
               }
               else
               {
                  MovieClip(_loc4_.getChildAt(0)).gotoAndStop("select");
               }
            }
            _loc2_++;
         }
         this.selectedSkillTypeButton = MovieClip(param1.currentTarget.parent);
         this.curPage = 1;
         this.clearDetail();
         this.updateSkillList();
      }
      
      public function refreshAcademy() : void
      {
         this.updateGoldDisplay();
         this.updateSkillList();
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1450),"Academy");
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
      
      private function resetSkill(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = Central.main.getMainMc();
         var _loc3_:MovieClip = _loc2_.getAsset("ninjasaga.linkage.ResetSkill");
         this["resetskillHolder"].addChild(_loc3_);
         _loc3_.show("academy");
      }
      
      public function reset_cb(param1:String) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = Central.main.SKILL_DATA_ARR;
         var _loc4_:Object = Central.main.getMainChar().trainingSkill;
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            if(_loc3_[_loc2_].type != "taijutsu" && _loc3_[_loc2_].type != "genjutsu" && Boolean(Central.main.getMainChar().hasSkill(_loc3_[_loc2_].id)))
            {
               Central.main.getMainChar().resetSkill(_loc3_[_loc2_].id);
            }
            _loc2_++;
         }
         var _loc5_:Array = Central.main.getMainChar().getSkillListArr();
         var _loc6_:Array = new Array();
         Central.main.getMainChar().setSkillList(_loc6_);
         if(Central.main.getMainChar().trainingSkill != null)
         {
            if(Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id].type != "taijutsu" && Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id].type != "genjutsu")
            {
               Central.main.getMainChar().trainingSkill = null;
               this["progressMc"].visible = false;
            }
         }
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            switch(Central.main.getMainChar().trainingFdSkill.skillType)
            {
               case "fire":
               case "earth":
               case "lightning":
               case "water":
               case "wind":
                  Central.main.getMainChar().trainingFdSkill = null;
            }
         }
         this.updateGoldDisplay();
         this.showUnlockPage();
         this.updateSkillList();
      }
      
      private function clearDetail() : void
      {
         var _loc1_:MovieClip = this["panel"];
         _loc1_["nameTxt"].visible = false;
         _loc1_["skillTypeIcon"].visible = false;
         _loc1_["curSkill"].visible = false;
         _loc1_["Arrow_mc"].visible = false;
         _loc1_["upgrSkill"].visible = false;
         _loc1_["skilldetail"].visible = false;
         _loc1_["trainingIcon"].visible = false;
         _loc1_["trainTimeTxt"].visible = false;
         _loc1_["lbl_loginnotice2"].visible = false;
         Central.main.hideDynamicTooltip(_loc1_["curSkill"]["tooltipMask"]);
         Central.main.hideDynamicTooltip(_loc1_["upgrSkill"]["tooltipMask"]);
      }
      
      private function onDetail() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:MovieClip = null;
         var _loc7_:uint = 0;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:Boolean = false;
         this.clearDetail();
         var _loc3_:MovieClip = this["panel"];
         if(this.selectedSkill.Max == 1)
         {
            _loc5_ = Central.main.getLib(this.selectedSkill.swfName);
            _loc5_.scaleX = this.ICON_SCALE;
            _loc5_.scaleY = this.ICON_SCALE;
            _loc3_["nameTxt"].visible = true;
            _loc3_["skillTypeIcon"].visible = true;
            _loc3_["curSkill"].visible = true;
            _loc3_["Arrow_mc"].visible = true;
            _loc3_["lbl_loginnotice2"].visible = true;
            _loc3_["nameTxt"].text = this.selectedSkill.name;
            _loc3_["skillTypeIcon"].gotoAndStop(this.selectedSkill.type);
            GF.removeAllChild(_loc3_["curSkill"]["iconMC"]["iconHolder"]);
            _loc3_["curSkill"]["iconMC"]["iconHolder"].addChild(_loc5_);
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["iconLv"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + "</font>"));
            _loc3_["curSkill"]["levelTxt"].text = this.selectedSkill.level;
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["iconChakra"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + "</font>"));
            _loc3_["curSkill"]["cpTxt"].text = this.selectedSkill.cp;
            _loc2_ = uint(this.selectedSkill.damage);
            if(this.selectedSkill.skill_hit_num >= 2)
            {
               _loc2_ = Math.round(this.selectedSkill.damage * this.selectedSkill.skill_hit_num);
            }
            if(this.selectedSkill.effect)
            {
               if(this.selectedSkill.effect.type == SkillData.EFFECT_TYPE_HEAL)
               {
                  _loc3_["curSkill"]["damageIcon"].visible = false;
                  _loc3_["curSkill"]["damageTxt"].text = "";
                  _loc3_["curSkill"]["healTxt"].text = _loc2_;
                  _loc3_["curSkill"]["healIcon"].visible = true;
                  Central.main.showDynamicTooltip(_loc3_["curSkill"]["healIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc3_["curSkill"]["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
                  _loc3_["curSkill"]["damageIcon"].visible = true;
                  _loc3_["curSkill"]["damageTxt"].text = _loc2_;
                  _loc3_["curSkill"]["healIcon"].visible = false;
                  _loc3_["curSkill"]["healTxt"].text = "";
               }
            }
            else
            {
               _loc3_["curSkill"]["damageIcon"].visible = true;
               _loc3_["curSkill"]["damageTxt"].text = _loc2_;
               Central.main.showDynamicTooltip(_loc3_["curSkill"]["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
               _loc3_["curSkill"]["healIcon"].visible = false;
               _loc3_["curSkill"]["healTxt"].text = "";
            }
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["iconCooldown"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + "</font>"));
            _loc3_["curSkill"]["cooldownTxt"].text = this.selectedSkill.cooldown;
            _loc3_["curSkill"]["btnPreview"].visible = true;
            _loc3_["curSkill"]["btnPreview"].skill = this.selectedSkill;
            if(!_loc3_["curSkill"]["btnPreview"].hasEventListener(MouseEvent.CLICK))
            {
               Central.main.initButton(_loc3_["curSkill"]["btnPreview"],this.viewSkill,ButtonData.PREVIEW);
            }
            _loc3_["curSkill"]["descriptionTxt"].htmlText = this.selectedSkill.description;
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["tooltipMask"],String("<font size=\'16\'>" + this.selectedSkill.description + "</font>"));
            _loc3_["lbl_loginnotice2"].text = this.langArr[3];
         }
         else
         {
            _loc5_ = Central.main.getLib(this.selectedSkill.swfName);
            this.selectedLowerSkill = this.selectedSkill.lowerSkill;
            _loc4_ = Central.main.getLib(this.selectedLowerSkill.swfName);
            _loc5_.scaleX = this.ICON_SCALE;
            _loc5_.scaleY = this.ICON_SCALE;
            _loc4_.scaleX = this.ICON_SCALE;
            _loc4_.scaleY = this.ICON_SCALE;
            _loc3_["nameTxt"].visible = true;
            _loc3_["skillTypeIcon"].visible = true;
            _loc3_["curSkill"].visible = true;
            _loc3_["Arrow_mc"].visible = true;
            _loc3_["upgrSkill"].visible = true;
            _loc3_["skilldetail"].visible = true;
            _loc3_["trainingIcon"].visible = true;
            _loc3_["trainTimeTxt"].visible = true;
            _loc3_["lbl_loginnotice2"].visible = false;
            _loc3_["nameTxt"].text = this.selectedSkill.name;
            _loc3_["skillTypeIcon"].gotoAndStop(this.selectedSkill.type);
            GF.removeAllChild(_loc3_["curSkill"]["iconMC"]["iconHolder"]);
            _loc3_["curSkill"]["iconMC"]["iconHolder"].addChild(_loc4_);
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["iconLv"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + "</font>"));
            _loc3_["curSkill"]["levelTxt"].text = this.selectedLowerSkill.level;
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["iconChakra"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + "</font>"));
            _loc3_["curSkill"]["cpTxt"].text = this.selectedLowerSkill.cp;
            _loc2_ = uint(this.selectedLowerSkill.damage);
            if(this.selectedLowerSkill.skill_hit_num >= 2)
            {
               _loc2_ = Math.round(this.selectedLowerSkill.damage * this.selectedLowerSkill.skill_hit_num);
            }
            if(this.selectedLowerSkill.effect)
            {
               if(this.selectedLowerSkill.effect.type == SkillData.EFFECT_TYPE_HEAL)
               {
                  _loc3_["curSkill"]["damageIcon"].visible = false;
                  _loc3_["curSkill"]["damageTxt"].text = "";
                  _loc3_["curSkill"]["healTxt"].text = _loc2_;
                  _loc3_["curSkill"]["healIcon"].visible = true;
                  Central.main.showDynamicTooltip(_loc3_["curSkill"]["healIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc3_["curSkill"]["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
                  _loc3_["curSkill"]["damageIcon"].visible = true;
                  _loc3_["curSkill"]["damageTxt"].text = _loc2_;
                  _loc3_["curSkill"]["healIcon"].visible = false;
                  _loc3_["curSkill"]["healTxt"].text = "";
               }
            }
            else
            {
               _loc3_["curSkill"]["damageIcon"].visible = true;
               _loc3_["curSkill"]["damageTxt"].text = _loc2_;
               Central.main.showDynamicTooltip(_loc3_["curSkill"]["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
               _loc3_["curSkill"]["healIcon"].visible = false;
               _loc3_["curSkill"]["healTxt"].text = "";
            }
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["iconCooldown"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + "</font>"));
            _loc3_["curSkill"]["cooldownTxt"].text = this.selectedLowerSkill.cooldown;
            _loc3_["curSkill"]["btnPreview"].visible = true;
            _loc3_["curSkill"]["btnPreview"].skill = this.selectedLowerSkill;
            if(!_loc3_["curSkill"]["btnPreview"].hasEventListener(MouseEvent.CLICK))
            {
               Central.main.initButton(_loc3_["curSkill"]["btnPreview"],this.viewSkill,ButtonData.PREVIEW);
            }
            _loc3_["curSkill"]["descriptionTxt"].htmlText = this.selectedLowerSkill.description;
            Central.main.showDynamicTooltip(_loc3_["curSkill"]["tooltipMask"],String("<font size=\'16\'>" + this.selectedLowerSkill.description + "</font>"));
            GF.removeAllChild(_loc3_["upgrSkill"]["iconMC"]["iconHolder"]);
            _loc3_["upgrSkill"]["iconMC"]["iconHolder"].addChild(_loc5_);
            Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["iconLv"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + "</font>"));
            _loc3_["upgrSkill"]["levelTxt"].text = this.selectedSkill.level;
            Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["iconChakra"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + "</font>"));
            _loc3_["upgrSkill"]["cpTxt"].text = this.selectedSkill.cp;
            _loc2_ = uint(this.selectedSkill.damage);
            if(this.selectedSkill.skill_hit_num >= 2)
            {
               _loc2_ = Math.round(this.selectedSkill.damage * this.selectedSkill.skill_hit_num);
            }
            if(this.selectedSkill.effect)
            {
               if(this.selectedSkill.effect.type == SkillData.EFFECT_TYPE_HEAL)
               {
                  _loc3_["upgrSkill"]["damageIcon"].visible = false;
                  _loc3_["upgrSkill"]["damageTxt"].text = "";
                  _loc3_["upgrSkill"]["healTxt"].text = _loc2_;
                  _loc3_["upgrSkill"]["healIcon"].visible = true;
                  Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["healIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
                  _loc3_["upgrSkill"]["damageIcon"].visible = true;
                  _loc3_["upgrSkill"]["damageTxt"].text = _loc2_;
                  _loc3_["upgrSkill"]["healIcon"].visible = false;
                  _loc3_["upgrSkill"]["healTxt"].text = "";
               }
            }
            else
            {
               _loc3_["upgrSkill"]["damageIcon"].visible = true;
               _loc3_["upgrSkill"]["damageTxt"].text = _loc2_;
               Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
               _loc3_["upgrSkill"]["healIcon"].visible = false;
               _loc3_["upgrSkill"]["healTxt"].text = "";
            }
            Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["iconCooldown"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + "</font>"));
            _loc3_["upgrSkill"]["cooldownTxt"].text = this.selectedSkill.cooldown;
            _loc3_["upgrSkill"]["btnPreview"].visible = true;
            _loc3_["upgrSkill"]["btnPreview"].skill = this.selectedSkill;
            if(!_loc3_["upgrSkill"]["btnPreview"].hasEventListener(MouseEvent.CLICK))
            {
               Central.main.initButton(_loc3_["upgrSkill"]["btnPreview"],this.viewSkill,ButtonData.PREVIEW);
            }
            _loc3_["upgrSkill"]["descriptionTxt"].htmlText = this.selectedSkill.description;
            Central.main.showDynamicTooltip(_loc3_["upgrSkill"]["tooltipMask"],String("<font size=\'16\'>" + this.selectedSkill.description + "</font>"));
            Central.main.showDynamicTooltip(_loc3_["trainingIcon"],String("<font size=\'16\'>" + Central.main.langLib.get(1416) + "</font>"));
            if(Account.getAccountType() == Account.FREE && this.selectedSkill.train_time > 0)
            {
               _loc3_["trainTimeTxt"].text = selectedSkill.train_time + " " + Central.main.langLib.get(1418);
            }
            else
            {
               _loc3_["trainTimeTxt"].text = Central.main.langLib.get(1417);
            }
            _loc3_["skilldetail"]["requireTxt"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
            _loc7_ = uint(this.selectedSkill.upgrade_skill);
            _loc3_["skilldetail"]["iconMC2"].visible = true;
            if(_loc7_ != 0)
            {
               _loc8_ = "skill" + _loc7_;
               _loc9_ = this.skillIDtoSwfName(_loc8_);
               _loc6_ = Central.main.getLib(_loc9_);
               _loc6_.scaleX = this.ICON_SCALE;
               _loc6_.scaleY = this.ICON_SCALE;
               _loc3_["skilldetail"]["iconMC2"]["iconHolder"].addChild(_loc6_);
               Central.main.showDynamicTooltip(_loc3_["skilldetail"]["iconMC2"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.SKILL) + " " + Central.main.langLib.get(1414) + ":<br><b>" + Central.main.SKILL_DATA[_loc8_].name + "</b></font>"));
               if(Central.main.getMainChar().hasSkill(_loc8_))
               {
                  _loc3_["skilldetail"]["iconMC2"].filters = null;
                  _loc3_["skilldetail"]["depTick"].visible = true;
                  _loc3_["skilldetail"]["depAlert"].visible = false;
               }
               else
               {
                  _loc3_["skilldetail"]["iconMC2"].filters = [dimFilter];
                  _loc3_["skilldetail"]["depAlert"].visible = true;
                  _loc3_["skilldetail"]["depTick"].visible = false;
               }
            }
            else
            {
               _loc3_["skilldetail"]["iconMC2"].gotoAndStop(Timeline.DISABLE);
               _loc3_["skilldetail"]["depAlert"].visible = false;
               _loc3_["skilldetail"]["depTick"].visible = false;
            }
            _loc3_["skilldetail"]["levelMC"].visible = true;
            _loc3_["skilldetail"]["levelMC"]["levelTxt"].text = this.selectedSkill.level;
            Central.main.showDynamicTooltip(_loc3_["skilldetail"]["levelMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.level + "</font>"));
            if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < this.selectedSkill.level)
            {
               _loc3_["skilldetail"]["lvAlert"].visible = true;
               _loc3_["skilldetail"]["lvTick"].visible = false;
            }
            else
            {
               _loc3_["skilldetail"]["lvAlert"].visible = false;
               _loc3_["skilldetail"]["lvTick"].visible = true;
            }
            _loc3_["skilldetail"]["priceMC"].visible = true;
            _loc3_["skilldetail"]["priceMC"]["goldTxt"].text = this.selectedSkill.gold;
            _loc3_["skilldetail"]["priceMC"]["tokenTxt"].text = this.selectedSkill.crystal;
            _loc3_["skilldetail"]["priceMC"].filters = null;
            if(this.selectedSkill.gold)
            {
               _loc3_["skilldetail"]["priceMC"].gotoAndStop("goldIcon");
               _loc3_["skilldetail"]["priceMC"]["goldTxt"].visible = true;
               if(!Central.main.getMainChar().hasEnoughGold(this.selectedSkill.gold))
               {
                  _loc3_["skilldetail"]["priAlert"].visible = true;
                  _loc3_["skilldetail"]["priTick"].visible = false;
                  _loc3_["skilldetail"]["priceMC"].filters = [dimFilter];
               }
               else
               {
                  _loc3_["skilldetail"]["priAlert"].visible = false;
                  _loc3_["skilldetail"]["priTick"].visible = true;
                  _loc3_["skilldetail"]["priceMC"].filters = null;
               }
               Central.main.showDynamicTooltip(_loc3_["skilldetail"]["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.GOLD) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.gold + "</font>"));
            }
            else
            {
               _loc3_["skilldetail"]["priceMC"]["goldTxt"].visible = false;
            }
            if(this.selectedSkill.crystal)
            {
               _loc3_["skilldetail"]["priceMC"].gotoAndStop("tokenIcon");
               _loc3_["skilldetail"]["priceMC"]["tokenTxt"].visible = true;
               if(Account.getAccountBalance() < this.selectedSkill.crystal)
               {
                  _loc3_["skilldetail"]["priAlert"].visible = true;
                  _loc3_["skilldetail"]["priTick"].visible = false;
                  _loc3_["skilldetail"]["priceMC"].filters = [dimFilter];
               }
               else
               {
                  _loc3_["skilldetail"]["priAlert"].visible = false;
                  _loc3_["skilldetail"]["priTick"].visible = true;
                  _loc3_["skilldetail"]["priceMC"].filters = null;
               }
               Central.main.showDynamicTooltip(_loc3_["skilldetail"]["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.TOKENS) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.crystal + "</font>"));
            }
            else
            {
               _loc3_["skilldetail"]["priceMC"]["tokenTxt"].visible = false;
            }
            _loc10_ = false;
            if(Boolean(Central.main.getMainChar().hasSkill(this.selectedSkill.id)) || Central.main.getMainChar().getData(DBCharacterData.LEVEL) < this.selectedSkill.level)
            {
               _loc10_ = false;
            }
            else
            {
               _loc10_ = true;
            }
            if(_loc10_)
            {
               if(!_loc3_["skilldetail"]["btnBuy"].hasEventListener(MouseEvent.CLICK))
               {
                  Central.main.initButton(_loc3_["skilldetail"]["btnBuy"],this.trainSkill,ButtonData.UPGRADE);
               }
               _loc3_["skilldetail"]["btnBuy"].filters = null;
            }
            else
            {
               Central.main.disableButton(_loc3_["skilldetail"]["btnBuy"],this.trainSkill,ButtonData.UPGRADE);
               _loc3_["skilldetail"]["btnBuy"].filters = [dimFilter];
            }
         }
      }
      
      public function onView(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         GF.removeAllChild(param1["skillHolderMc"]);
         param1["skillHolderMc"].addChild(this.loadedSwf);
         Central.main.initButton(param1["btnReplay"],this.playSkill,ButtonData.REPLAY);
         this.playSkill(null);
      }
      
      private function showConvertGold(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      public function updateSkillList() : void
      {
         var _loc5_:uint = 0;
         var _loc7_:MovieClip = null;
         var _loc13_:MovieClip = null;
         var _loc14_:MovieClip = null;
         var _loc15_:String = null;
         this.clearSkillList();
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:uint = 1;
         var _loc4_:Array = Central.main.SKILL_DATA_ARR;
         var _loc6_:Array = [];
         var _loc8_:Array = [];
         var _loc9_:Array = [];
         var _loc10_:Boolean = false;
         var _loc11_:Array = [];
         var _loc12_:Array = [];
         _loc1_ = 0;
         while(_loc1_ < _loc4_.length)
         {
            if((Boolean(_loc4_[_loc1_].type == this.selectedSkillType || this.selectedSkillType == "all")) && Boolean(_loc4_[_loc1_].vendor) && _loc4_[_loc1_].upgrade_group > 0)
            {
               if(this.SkipSkillArr.indexOf(_loc4_[_loc1_].upgrade_group) < 0)
               {
                  _loc8_.push(_loc4_[_loc1_]);
               }
            }
            _loc1_++;
         }
         _loc8_.sortOn(["level"],Array.NUMERIC);
         _loc1_ = 0;
         while(_loc1_ < _loc8_.length)
         {
            if(_loc11_.indexOf(_loc8_[_loc1_].upgrade_group) < 0)
            {
               _loc11_.push(_loc8_[_loc1_].upgrade_group);
            }
            _loc1_++;
         }
         this.totalSkillNum = _loc11_.length;
         _loc1_ = 0;
         while(_loc1_ < this.totalSkillNum)
         {
            _loc9_ = [];
            _loc10_ = false;
            _loc2_ = 0;
            while(_loc2_ < _loc8_.length)
            {
               if(_loc11_[_loc1_] == _loc8_[_loc2_].upgrade_group)
               {
                  _loc9_.push(_loc8_[_loc2_]);
               }
               _loc2_++;
            }
            _loc9_.sortOn(["level","crystal"],[Array.NUMERIC,Array.CASEINSENSITIVE]);
            _loc2_ = 0;
            while(_loc2_ < _loc9_.length)
            {
               if(Central.main.getMainChar().hasSkill(_loc9_[_loc2_].id))
               {
                  if(_loc2_ != _loc9_.length - 1)
                  {
                     _loc9_[_loc2_ + 1].setLength = _loc9_.length;
                     _loc9_[_loc2_ + 1].curLength = _loc2_ + 2;
                     _loc9_[_loc2_ + 1].lowerSkill = _loc9_[_loc2_];
                     _loc9_[_loc2_ + 1].Max = 0;
                     _loc6_.push(_loc9_[_loc2_ + 1]);
                     _loc10_ = true;
                     break;
                  }
                  _loc9_[_loc2_].setLength = _loc9_.length;
                  _loc9_[_loc2_].curLength = _loc9_.length;
                  _loc9_[_loc2_].lowerSkill = _loc9_[_loc2_ - 1];
                  _loc9_[_loc2_].Max = 1;
                  _loc6_.push(_loc9_[_loc2_]);
                  _loc10_ = true;
                  break;
               }
               _loc2_++;
            }
            if(!_loc10_)
            {
               _loc9_[0].setLength = _loc9_.length;
               _loc9_[0].curLength = 1;
               _loc6_.push(_loc9_[0]);
            }
            _loc1_++;
         }
         this.totalPage = Math.ceil(_loc6_.length / this.SKILL_PER_PAGE);
         if(Central.main.upgradeGroupID != 0)
         {
            _loc1_ = uint(_loc6_.indexOf(this.selectedSkill));
            _loc1_++;
            if(_loc1_ >= 1)
            {
               if(_loc1_ % this.SKILL_PER_PAGE != 0)
               {
                  this.curPage = _loc1_ / this.SKILL_PER_PAGE + 1;
                  _loc2_ = _loc1_ % this.SKILL_PER_PAGE;
               }
               else
               {
                  this.curPage = _loc1_ / this.SKILL_PER_PAGE;
                  _loc2_ = this.SKILL_PER_PAGE;
               }
               _loc7_ = this["panel"]["skill_" + _loc2_];
               this.selectedSkillButton = _loc7_["Icon"];
               this.nextLvSkillMc = _loc7_;
            }
         }
         _loc5_ = this.curPage * this.SKILL_PER_PAGE;
         if(_loc6_.length < _loc5_)
         {
            _loc5_ = _loc6_.length;
         }
         _loc3_ = 1;
         _loc1_ = (this.curPage - 1) * this.SKILL_PER_PAGE;
         while(_loc1_ < _loc5_)
         {
            _loc13_ = this["panel"]["skill_" + _loc3_];
            _loc13_.visible = true;
            _loc13_.skill = _loc6_[_loc1_];
            _loc14_ = Central.main.getLib(_loc6_[_loc1_].swfName);
            _loc14_.scaleX = this.ICON_SCALE;
            _loc14_.scaleY = this.ICON_SCALE;
            if(_loc6_[_loc1_].upgrade_skill == 0)
            {
               _loc13_["lvTxt"].visible = false;
               _loc13_["maxTxt"].visible = false;
               _loc13_["percentBar"].visible = false;
               _loc13_["percentIcon"].visible = false;
               _loc13_["Icon"]["iconMC"].gotoAndStop(1);
               _loc13_["Icon"]["iconMC"]["iconMC"]["iconHolder"].addChild(_loc14_);
               _loc13_["Icon"].filters = [dimFilter];
               _loc13_["learnBtn"].visible = true;
               _loc13_["learnBtn"].skill = _loc6_[_loc1_];
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < _loc6_[_loc1_].level)
               {
                  Central.main.disableButton(_loc13_["learnBtn"],this.goAcademyPanel,ButtonData.LEARN);
                  _loc13_["learnBtn"].filters = [dimFilter];
               }
               else
               {
                  Central.main.initButton(_loc13_["learnBtn"],this.goAcademyPanel,ButtonData.LEARN);
                  _loc13_["learnBtn"].filters = null;
               }
            }
            else
            {
               _loc13_["lvTxt"].visible = false;
               _loc13_["maxTxt"].visible = false;
               if(_loc6_[_loc1_].Max == 1)
               {
                  _loc13_["lvTxt"].text = "";
                  _loc13_["lvTxt"].visible = false;
                  _loc13_["maxTxt"].text = this.langArr[2];
                  _loc13_["maxTxt"].visible = true;
                  _loc13_["percentBar"].scaleX = 1;
               }
               else
               {
                  _loc13_["maxTxt"].text = "";
                  _loc13_["maxTxt"].visible = false;
                  _loc13_["lvTxt"].visible = true;
                  _loc13_["lvTxt"].text = _loc6_[_loc1_].curLength - 1 + "/" + _loc6_[_loc1_].setLength;
                  _loc13_["percentBar"].scaleX = (_loc6_[_loc1_].curLength - 1) / _loc6_[_loc1_].setLength;
               }
               _loc13_["percentBar"].visible = true;
               _loc13_["percentIcon"].visible = true;
               _loc13_["Icon"]["iconMC"].gotoAndStop(1);
               _loc13_["Icon"]["iconMC"]["iconMC"]["iconHolder"].addChild(_loc14_);
               _loc13_["Icon"].filters = null;
               _loc13_["learnBtn"].visible = false;
               MovieClipButton.enableButton(_loc13_["Icon"]);
               _loc13_["Icon"].addEventListener(MouseEvent.CLICK,this.showDetail);
            }
            _loc15_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc6_[_loc1_].id);
            Central.main.showDynamicTooltip(_loc13_["Icon"],String("<font size=\'16\'>" + _loc15_ + "</font>"));
            _loc3_++;
            _loc1_++;
         }
         _loc1_ = _loc3_;
         while(_loc1_ < SKILL_PER_PAGE + 1)
         {
            _loc13_ = this["panel"]["skill_" + _loc3_];
            _loc13_.visible = false;
            _loc3_++;
            _loc1_++;
         }
         if(this.totalPage == 0)
         {
            this["panel"]["pageTxt"].text = "";
         }
         else
         {
            this["panel"]["pageTxt"].text = this.curPage + "/" + this.totalPage;
         }
         this["panel"]["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["panel"]["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         if(Central.main.upgradeGroupID != 0)
         {
            this.selectedSkillButton.filters = [yellowFilter];
            MovieClipButton.disableButton(this.selectedSkillButton);
            this.selectedSkillButton.removeEventListener(MouseEvent.CLICK,this.showDetail);
            Central.main.upgradeGroupID = 0;
            this.onDetail();
         }
      }
      
      private function goAcademyPanel(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         Central.main.tokenskill = _loc2_.skill;
         this.hide();
         Central.panel.getInstance().show("academy");
      }
      
      private function getDepSkillSwfName(param1:String) : String
      {
         var _loc3_:uint = 0;
         var _loc2_:Array = Central.main.SKILL_DATA_ARR;
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].id == param1)
            {
               return _loc2_[_loc3_].swfName;
            }
            _loc3_++;
         }
         return null;
      }
      
      private function skillIDtoName(param1:String) : String
      {
         var _loc3_:uint = 0;
         var _loc2_:Array = Central.main.SKILL_DATA_ARR;
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].id == param1)
            {
               return _loc2_[_loc3_].name;
            }
            _loc3_++;
         }
         return null;
      }
      
      private function skillIDtoSwfName(param1:String) : String
      {
         var _loc3_:uint = 0;
         var _loc2_:Array = Central.main.SKILL_DATA_ARR;
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].id == param1)
            {
               return _loc2_[_loc3_].swfName;
            }
            _loc3_++;
         }
         return null;
      }
      
      private function clearSkillList() : void
      {
         var _loc2_:MovieClip = null;
         var _loc1_:uint = 0;
         _loc1_ = 1;
         while(_loc1_ <= this.SKILL_PER_PAGE)
         {
            _loc2_ = this["panel"]["skill_" + _loc1_];
            _loc2_.visible = false;
            MovieClipButton.disableButton(_loc2_["Icon"]);
            if(_loc2_["Icon"].hasEventListener(MouseEvent.CLICK))
            {
               _loc2_["Icon"].removeEventListener(MouseEvent.CLICK,this.showDetail);
            }
            Central.main.hideDynamicTooltip(_loc2_["Icon"]);
            _loc1_++;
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
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
               break;
            case "btnPrevPage":
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
         }
         this.updateSkillList();
      }
      
      private function showDetail(param1:MouseEvent) : void
      {
         if(this.selectedSkillButton != null)
         {
            this.selectedSkillButton.filters = null;
            MovieClipButton.enableButton(this.selectedSkillButton);
            this.selectedSkillButton.addEventListener(MouseEvent.CLICK,this.showDetail);
            this.selectedSkillButton.gotoAndStop(1);
         }
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         var _loc3_:MovieClip = MovieClip(param1.currentTarget.parent);
         MovieClipButton.disableButton(_loc2_);
         _loc2_.removeEventListener(MouseEvent.CLICK,this.showDetail);
         this.selectedSkillButton = _loc2_;
         this.selectedSkillButton.filters = [yellowFilter];
         this.selectedSkillButton.gotoAndStop(1);
         this.nextLvSkillMc = _loc3_;
         this.selectedSkill = _loc3_.skill;
         this.onDetail();
      }
      
      private function viewSkill(param1:MouseEvent) : void
      {
         var _loc3_:Object = null;
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         this.viewedSkill = _loc2_.skill;
         if(!Skill.hasSkill(this.viewedSkill.id))
         {
            Central.main.loadSwf(["swf/skills/" + this.viewedSkill.swfName + ".swf"],this.gotoView);
         }
         else
         {
            _loc3_ = new Object();
            _loc3_["swf/skills/" + this.viewedSkill.swfName + ".swf"] = Skill.getSkill(this.viewedSkill.id);
            this.gotoView(_loc3_);
         }
      }
      
      private function trainSkill(param1:MouseEvent) : void
      {
         var _loc3_:HashMap = null;
         var _loc4_:String = null;
         var _loc5_:uint = 0;
         if(this.connectingAmf)
         {
            return;
         }
         var _loc2_:Object = Central.main.getMainChar().trainingSkill;
         if(Account.getAccountType() == Account.PREMIUM)
         {
            Central.main.provision();
         }
         if(_loc2_ != null)
         {
            Central.main.showInfo(String(Central.main.langLib.get(89)).replace("[valskillname]",Central.main.SKILL_DATA[_loc2_.id].name));
            return;
         }
         if(Account.getAccountType() == Account.FREE && Boolean(Central.main.SKILL_DATA[this.selectedSkill.id].premium))
         {
            Central.main.showUpgradeAccount(Central.main.langLib.get(93),"Academy");
            return;
         }
         if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < Central.main.SKILL_DATA[this.selectedSkill.id].level)
         {
            Central.main.showInfo(Central.main.langLib.get(94));
            return;
         }
         if(Central.main.getMainChar().hasItem("skill",this.selectedSkill.id))
         {
            Central.main.showInfo(Central.main.langLib.get(92));
            return;
         }
         if(!Central.main.getMainChar().hasEnoughGold(this.selectedSkill.gold))
         {
            Central.main.getGoldToken(Central.main.langLib.get(1406),Central.main.gotoPaymentGateway,"gold");
            return;
         }
         if(!Central.main.getMainChar().hasSkill("skill" + this.selectedSkill.upgrade_skill) && this.selectedSkill.upgrade_skill != 0)
         {
            _loc4_ = "skill" + this.selectedSkill.upgrade_skill;
            Central.main.showInfo(Central.main.langLib.get(1371).replace("[dependence]",Central.main.SKILL_DATA[_loc4_].name));
            return;
         }
         if(Account.getAccountBalance() < this.selectedSkill.crystal)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         _loc3_ = Central.main.getMainChar().getSkillTypes(true);
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            if(_loc3_.find(Central.main.getMainChar().trainingFdSkill.skillType) == null)
            {
               switch(Central.main.getMainChar().trainingFdSkill.skillType)
               {
                  case "fire":
                  case "earth":
                  case "lightning":
                  case "water":
                  case "wind":
                     _loc5_ = _loc3_.find(Central.main.getMainChar().trainingFdSkill.skillType);
                     _loc5_ = _loc5_ + 1;
                     _loc3_.insert(Central.main.getMainChar().trainingFdSkill.skillType,_loc5_);
               }
            }
         }
         if(this.selectedSkill.type != SkillData.TYPE_TAIJUTSU && this.selectedSkill.type != SkillData.TYPE_GENJUTSU)
         {
            if(Account.getAccountType() == Account.FREE && _loc3_.toArray().length >= 2 && _loc3_.find(this.selectedSkill.type) == null)
            {
               Central.main.showUpgradeAccount(Central.main.langLib.get(84),"Academy");
               return;
            }
            if(Account.getAccountType() == Account.PREMIUM && _loc3_.toArray().length >= Data.PREMIUM_JUTSU_NUMBER && _loc3_.find(this.selectedSkill.type) == null)
            {
               Central.main.showInfo(Central.main.langLib.get(90));
               return;
            }
         }
         if(!this.connectingAmf)
         {
            this.amfTrainSkill(this.selectedSkill.id);
         }
      }
      
      private function trainSkillSuccess() : void
      {
         var upgradeskillName:String;
         Central.main.getMainChar().updateGold(0 - this.selectedSkill.gold);
         Account.balance = Account.getAccountBalance() - this.selectedSkill.crystal;
         try
         {
            if(this.selectedSkill.crystal > 0)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedSkill.id,Central.main.tracking.TRACK_SKILL_UPGRADE,"",this.selectedSkill.crystal);
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SKILL_UPGRADE,this.selectedSkill.id,"Level_" + Central.main.getMainChar().getLevel(),"",this.selectedSkill.crystal);
               if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SKILL_UPGRADE,this.selectedSkill.id,Central.main.tracking.TRACK_PREMIUM,"",this.selectedSkill.crystal);
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SKILL_UPGRADE,this.selectedSkill.id,Central.main.tracking.TRACK_FREE,"",this.selectedSkill.crystal);
               }
            }
            if(this.selectedSkill.gold > 0)
            {
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING - SKILL_UPGRADE :: " + err.message);
         }
         this.updateGoldDisplay();
         upgradeskillName = "skill" + this.selectedSkill.upgrade_skill;
         if(Central.main.getMainChar().hasSkill(upgradeskillName))
         {
            Central.main.getMainChar().removeEquippedSkill(upgradeskillName);
            Central.main.getMainChar().removeInventory(InventoryData.TYPE_SKILL,upgradeskillName);
         }
         Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,this.confirmedSkillId);
         Central.main.showInfo(String(Central.main.langLib.get(383)).replace("[valskillname]",Central.main.SKILL_DATA[this.confirmedSkillId].name));
         this.updateSkillList();
         this.selectedSkillButton.filters = [yellowFilter];
         this.selectedSkill = this.nextLvSkillMc.skill;
         this.onDetail();
         Central.main.getMainChar().trainingSkill = null;
      }
      
      private function trainSkillFailure() : void
      {
         Central.main.onError();
      }
      
      private function amfTrainSkill(param1:String) : void
      {
         if(!this.connectingAmf)
         {
            this.connectingAmf = true;
            this.confirmedSkillId = param1;
            Central.main.showAmfLoading();
            Central.main.amfClient.service("CharacterDAO.trainSkill",[Account.getAccountSessionKey(),param1,Central.main.updateSequence()],this.onAmfTrainSkillResult);
         }
      }
      
      private function onAmfTrainSkillResult(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(param1.error));
            return;
         }
         var _loc2_:int = param1.result as int;
         if(_loc2_ < 0)
         {
            this.trainSkillFailure();
            return;
         }
         if(_loc2_ == 0)
         {
            this.trainSkillSuccess();
            this.connectingAmf = false;
            return;
         }
         if(_loc2_ > 0)
         {
            Central.main.getMainChar().trainingSkill = {
               "id":this.confirmedSkillId,
               "time":_loc2_
            };
            Central.main.getMainChar().updateGold(0 - this.selectedSkill.gold);
            Account.balance = Account.getAccountBalance() - this.selectedSkill.crystal;
            this.updateGoldDisplay();
            String(String(Central.main.langLib.get(88)).replace("[valskillname]",this.selectedSkill.name)).replace("[valhours]",String(_loc2_ / 60 / 60));
            this["progressMc"].updateProgress();
            this.connectingAmf = false;
            return;
         }
      }
      
      public function finalizeInstantTrain() : void
      {
         var _loc1_:MovieClip = this["progressMc"]["skillTimerMC"]["barMC"];
         _loc1_["timeTxt"].text = "00:00:00";
         _loc1_["percentBar"].scaleX = 1;
         Central.main.getMainChar().setUpdateTrainingSkill(0);
         this["progressMc"].updateProgress();
         this.updateGoldDisplay();
         if(this.currentLabel == Timeline.DETAIL)
         {
            this.onDetail();
         }
      }
      
      public function stopTrainingTimer() : void
      {
      }
      
      private function updateGoldDisplay() : void
      {
         var _loc1_:MovieClip = this["panel"];
         _loc1_["goldTxt"].text = String(Central.main.getMainChar().getGold());
         _loc1_["crystalTxt"].text = Account.getAccountBalance();
      }
      
      private function playSkill(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panel"]["skillViewMc"]["panel"];
         _loc2_["btnClosePreview"].visible = false;
         if(_loc2_["btnClosePreview"].hasEventListener(MouseEvent.CLICK))
         {
            _loc2_["btnClosePreview"].removeEventListener(MouseEvent.CLICK,this.hidePreview);
         }
         this.loadedSwf.gotoAndPlay(2);
      }
      
      private function enableBackBtn() : void
      {
         var _loc1_:MovieClip = this["panel"]["skillViewMc"]["panel"];
         if(!_loc1_["btnClosePreview"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnClosePreview"].addEventListener(MouseEvent.CLICK,this.hidePreview);
         }
         _loc1_["btnClosePreview"].visible = true;
      }
      
      private function hidePreview(param1:MouseEvent) : void
      {
         this["panel"]["skillViewMc"].gotoAndPlay("exit");
      }
      
      public function getSkillTypeName(param1:String) : String
      {
         var _loc2_:* = 0;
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
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         var btn:* = param1;
         var fn:Function = param2;
         var txt:String = param3;
         btn.stop();
         btn.buttonMode = false;
         btn.gotoAndStop(1);
         if(btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):*
            {
               param1.currentTarget.gotoAndStop(1);
            });
         }
         if(btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):*
            {
               param1.currentTarget.gotoAndStop(7);
            });
         }
         if(btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.removeEventListener(MouseEvent.CLICK,fn);
         }
         if(txt != null && txt != "")
         {
            btn["txt"].text = Central.main.langLib.btnTxt(txt);
         }
         if(txt == "")
         {
            btn["txt"].text = "";
         }
      }
      
      private function enableButton(param1:*, param2:Function, param3:String = null) : void
      {
         var btnTxt:String = null;
         var btn:* = param1;
         var fn:Function = param2;
         var txt:String = param3;
         if(btn == null)
         {
            return;
         }
         if(fn == null)
         {
            return;
         }
         btn.stop();
         btn.gotoAndStop(1);
         btn.buttonMode = true;
         btn.addEventListener(MouseEvent.CLICK,fn);
         btn.addEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):*
         {
            param1.currentTarget.gotoAndStop(1);
         });
         btn.addEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):*
         {
            param1.currentTarget.gotoAndStop(7);
         });
         if(txt != null)
         {
            btnTxt = Central.main.langLib.btnTxt(txt);
            if(btnTxt != null)
            {
               btn["txt"].text = btnTxt;
            }
            else
            {
               btn["txt"].text = txt;
            }
         }
      }
      
      private function hasUpgradedSkill(param1:String) : Boolean
      {
         var _loc2_:Array = Central.main.SKILL_DATA_ARR;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < _loc2_.length)
         {
            if(_loc2_[_loc4_].upgrade_group == param1)
            {
               _loc3_.push(_loc2_[_loc4_]);
            }
            _loc4_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(Central.main.getMainChar().hasSkill(_loc3_[_loc4_].id))
            {
               return true;
            }
            _loc4_++;
         }
         return false;
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.onShow(this);
      }
      
      internal function frame17() : *
      {
         this.stop();
      }
      
      internal function frame28() : *
      {
         this.onExit(this);
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

