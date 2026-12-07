package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="960", height="550", backgroundColor="#333333", frameRate="17")]
   public class AcademyPanel extends MovieClip
   {
      
      public var btnClosePreview:SimpleButton;
      
      public var lvTick:MovieClip;
      
      public var btnTaijutsu:MovieClip;
      
      public var lvAlert:MovieClip;
      
      public var depTick:MovieClip;
      
      public var priceMC:MovieClip;
      
      public var levelMC:MovieClip;
      
      public var cooldownTxt:TextField;
      
      public var descriptionTxt:TextField;
      
      public var btnPreview:MovieClip;
      
      public var kunaiIcon:MovieClip;
      
      public var getMoreBtn:MovieClip;
      
      public var btnPremium:MovieClip;
      
      public var lbl_genjutsu:TextField;
      
      public var btnEarth:MovieClip;
      
      public var btnWind:MovieClip;
      
      public var cpTxt:TextField;
      
      public var skillTypeIcon:MovieClip;
      
      public var kunaiTxt:TextField;
      
      public var convertBtn:MovieClip;
      
      public var pageTxt:TextField;
      
      public var btnPrevPage:SimpleButton;
      
      public var btnWater:MovieClip;
      
      public var iconChakra:MovieClip;
      
      public var requireTxt:TextField;
      
      public var goldTxt:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var btnNextPage:SimpleButton;
      
      public var lbl_taijutsu:TextField;
      
      public var cloudMC:MovieClip;
      
      public var btnBuy:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var skill_1:MovieClip;
      
      public var btnFire:MovieClip;
      
      public var btnReplay:MovieClip;
      
      public var skill_2:MovieClip;
      
      public var popConfirmMC:MovieClip;
      
      public var skill_3:MovieClip;
      
      public var titleTxt2:TextField;
      
      public var trainingIcon:MovieClip;
      
      public var iconMC:MovieClip;
      
      public var skill_4:MovieClip;
      
      public var btnUpgradeTab:MovieClip;
      
      public var btnLightning:MovieClip;
      
      public var skillHolderMc:MovieClip;
      
      public var depAlert:MovieClip;
      
      public var iconLv:MovieClip;
      
      public var skill_5:MovieClip;
      
      public var priTick:MovieClip;
      
      public var levelTxt:TextField;
      
      public var skill_6:MovieClip;
      
      public var titleTxt:TextField;
      
      public var skill_7:MovieClip;
      
      public var schoolHolder2:MovieClip;
      
      public var embTick:MovieClip;
      
      public var trainTimeTxt:TextField;
      
      public var ninjaEmblem:MovieClip;
      
      public var healTxt:TextField;
      
      public var charLevelMC:MovieClip;
      
      public var learnedTxt:TextField;
      
      public var btnEquip:MovieClip;
      
      public var schoolHolder3:MovieClip;
      
      public var healIcon:MovieClip;
      
      public var iconCooldown:MovieClip;
      
      public var resetskillHolder:MovieClip;
      
      public var lbl_ninjutsu:TextField;
      
      public var iconMC2:MovieClip;
      
      public var progressMc:UIModule_TrainTimer;
      
      public var schoolHolder1:MovieClip;
      
      public var btnGenjutsu:MovieClip;
      
      public var priAlert:MovieClip;
      
      public var embAlert:MovieClip;
      
      public var damageTxt:TextField;
      
      public var nameTxt:TextField;
      
      public var crystalTxt:TextField;
      
      public var unlockPage:MovieClip;
      
      public var damageIcon:MovieClip;
      
      public var btnUpgrade:MovieClip;
      
      public var btnResetSkill:MovieClip;
      
      private const TOKEN_FDKUNAI_RATE:* = 10;
      
      private var firstUpdateProgress:Boolean = true;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const SKILL_PER_PAGE:uint = 7;
      
      private const SKILL_TYPE:Array = ["wind","fire","lightning","earth","water"];
      
      private const ALL_NINJUTSU_TYPES:Array = ["wind","fire","lightning","earth","water","taijutsu","genjutsu"];
      
      private const SKILL_TYPE_BUTTON_ARR:Array = ["btnWind","btnFire","btnLightning","btnEarth","btnWater","btnTaijutsu","btnGenjutsu"];
      
      private const SKILL_TYPE_BUTTON_NAME_ARR:Array = [ButtonData.WIND,ButtonData.FIRE,ButtonData.THUNDER,ButtonData.EARTH,ButtonData.WATER,ButtonData.TAIJUTSU,ButtonData.GENJUTSU];
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var selectedSkill:Object = null;
      
      private var selectedSkillButton:MovieClip;
      
      private var selectedSkillType:String;
      
      private var selectedSkillTypeButton:MovieClip;
      
      private var loadedSwf:MovieClip;
      
      private const ICON_SCALE:Number = 1;
      
      private var welcomeText:String = "";
      
      private var connectingAmf:Boolean = false;
      
      private var confirmedSkillId:String;
      
      private const CHAR_LV:int = int(Central.main.getMainChar().getLevel());
      
      private var maxLvShow:int = 0;
      
      private var LimitedIronMan2011Arr:Array = ["skill368","skill392"];
      
      private var LimitedArr:Array = [LimitedIronMan2011Arr];
      
      private var LimitedItemArr:Array = [];
      
      private var SkipSkillArr:Array = [392];
      
      public function AcademyPanel()
      {
         var _loc2_:int = 0;
         super();
         addFrameScript(0,frame1,22,frame23,26,frame27,31,frame32,36,frame37);
         var _loc1_:int = 0;
         while(_loc1_ < this.LimitedArr.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.LimitedArr[_loc1_].length)
            {
               this.LimitedItemArr.push(this.LimitedArr[_loc1_][_loc2_]);
               _loc2_++;
            }
            _loc1_++;
         }
         switch(Central.main.mainMapStatus)
         {
            case 0:
            case 2:
               Central.main.mainMapStatus = 1;
               break;
            case 1:
               Central.main.mainMapStatus = 0;
         }
         Central.main.mainMapChange = true;
         Out.debug(this,"Central.main.mainMapChange >> " + Central.main.mainMapChange);
         Out.debug(this,"Central.main.mainMapStatus >> " + Central.main.mainMapStatus);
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
         this["progressMc"].stopTrainSkillModule();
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
         if(!Central.skill.hasSkill(this.selectedSkill.id))
         {
            Central.skill.setSkill(this.selectedSkill.id,param1["swf/skills/" + this.selectedSkill.swfName + ".swf"]);
         }
         this.loadedSwf = Central.skill.getSkill(this.selectedSkill.id);
         this.loadedSwf.setActionFinishCB(this.enableBackBtn);
         Central.main.getMainChar().cloneCustomization(this.loadedSwf);
         this.gotoAndStop(Timeline.ACADEMY_VIEW);
      }
      
      private function gotoEquip(param1:MouseEvent) : void
      {
         this.hide();
         Central.main.mapMenu.gotoAndPlay(Timeline.SKILL);
      }
      
      private function gotoUpgradeSkill(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("upgrade_skill");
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
         this["btnUpgrade"].visible = false;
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
      
      private function onShow() : void
      {
         var _loc1_:uint = 0;
         this.stop();
         this.updateGoldDisplay();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         this["titleTxt"].text = Central.main.langLib.titleTxt(TitleData.ACADEMY);
         this["lbl_ninjutsu"].text = Central.main.langLib.titleTxt(TitleData.NINJUTSU);
         this["lbl_taijutsu"].text = Central.main.langLib.btnTxt(ButtonData.TAIJUTSU);
         this["lbl_genjutsu"].text = Central.main.langLib.btnTxt(ButtonData.GENJUTSU);
         this.updateCharSchool();
         this["titleTxt2"].text = Central.main.langLib.get(1415);
         this["charLevelMC"]["levelTxt"].text = Central.main.getMainChar().getLevel();
         this["learnedTxt"].text = Central.main.langLib.get(80).replace("(","").replace(")","");
         Central.main.initButton(this["btnEquip"],this.gotoEquip,ButtonData.EQUIP);
         Central.main.initButton(this["btnUpgradeTab"],this.gotoUpgradeSkill,ButtonData.UPGRADE);
         Central.main.initButton(this["convertBtn"],this.showConvertGold);
         Central.main.initButton(this["getMoreBtn"],this.showPaymentGateway);
         if(!this["btnResetSkill"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(this["btnResetSkill"],this.resetSkill,ButtonData.RESET_JUTSU);
         }
         _loc1_ = 0;
         while(_loc1_ < this.SKILL_TYPE_BUTTON_ARR.length)
         {
            this[this.SKILL_TYPE_BUTTON_ARR[_loc1_]]["clickMask"].buttonMode = true;
            this[this.SKILL_TYPE_BUTTON_ARR[_loc1_]]["clickMask"].addEventListener(MouseEvent.CLICK,this.changeSkillType);
            this[this.SKILL_TYPE_BUTTON_ARR[_loc1_]]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
            this[this.SKILL_TYPE_BUTTON_ARR[_loc1_]]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
            this[this.SKILL_TYPE_BUTTON_ARR[_loc1_]].gotoAndStop("unselect");
            Central.main.showDynamicTooltip(this[this.SKILL_TYPE_BUTTON_ARR[_loc1_]],String("<font size=\'16\'>" + Central.main.langLib.btnTxt(SKILL_TYPE_BUTTON_NAME_ARR[_loc1_]) + "</font>"));
            _loc1_++;
         }
         if(this.selectedSkillType == null)
         {
            this.selectedSkillType = "wind";
         }
         if(Central.main.tokenskill != null)
         {
            this.selectedSkill = Central.main.tokenskill;
            this.selectedSkillType = this.selectedSkill.type;
         }
         this.selectedSkillTypeButton = this[SKILL_TYPE_BUTTON_ARR[ALL_NINJUTSU_TYPES.indexOf(selectedSkillType)]];
         this.selectedSkillTypeButton.gotoAndStop("select");
         this.showUnlockPage();
         this["progressMc"].startTrainSkillModule(this.refreshAcademy);
      }
      
      public function refreshAcademy() : void
      {
         this.updateGoldDisplay();
         this.updateCharSchool();
         this.updateSkillList();
         if(this.currentLabel == Timeline.DETAIL)
         {
            this.onDetail();
         }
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
         if(!Item.hasItem("popup_reset_skill"))
         {
            Central.main.loadPopupPanel("popup_reset_skill","ninjasaga.linkage.ResetTalent_Skill",this.popupProgress);
         }
         else
         {
            this.popupProgress();
         }
      }
      
      public function popupProgress() : void
      {
         var _loc1_:Item = null;
         _loc1_ = Item.getItem("popup_reset_skill");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.ResetTalent_Skill");
         GF.removeAllChild(this["resetskillHolder"]);
         this["resetskillHolder"].addChild(_loc2_);
         _loc2_.show("Academy");
      }
      
      public function reset_cb() : void
      {
         this.updateGoldDisplay();
         this.updateCharSchool();
         this.showUnlockPage();
         this.updateSkillList();
      }
      
      private function clearDetail() : void
      {
         this["iconLv"].visible = false;
         this["levelTxt"].text = "";
         this["skillTypeIcon"].gotoAndStop(Timeline.IDLE);
         this["nameTxt"].text = "";
         this["descriptionTxt"].text = "";
         this["iconChakra"].visible = false;
         this["cpTxt"].text = "";
         this["healIcon"].visible = false;
         this["healTxt"].text = "";
         this["damageIcon"].visible = false;
         this["damageTxt"].text = "";
         this["iconCooldown"].visible = false;
         this["cooldownTxt"].text = "";
         this["btnPreview"].visible = false;
         this["btnBuy"].visible = false;
         this["cloudMC"].visible = false;
         this["requireTxt"].visible = false;
         this["trainingIcon"].visible = false;
         this["trainTimeTxt"].text = "";
         this["levelMC"].filters = null;
         this["levelMC"].visible = false;
         this["levelMC"]["levelTxt"].text = "";
         this["priceMC"].visible = false;
         this["priceMC"]["goldTxt"].text = "";
         this["priceMC"]["tokenTxt"].text = "";
         this["embTick"].visible = false;
         this["depTick"].visible = false;
         this["lvTick"].visible = false;
         this["priTick"].visible = false;
         this["embAlert"].visible = false;
         this["depAlert"].visible = false;
         this["lvAlert"].visible = false;
         this["priAlert"].visible = false;
         this["ninjaEmblem"].visible = false;
         this["btnUpgrade"].visible = false;
         this["iconMC2"].visible = false;
         this["iconMC2"].filters = null;
         this["iconMC2"].gotoAndStop(Timeline.ENABLE);
         GF.removeAllChild(this["iconMC"]["iconHolder"]);
         GF.removeAllChild(this["iconMC2"]["iconHolder"]);
         this["iconMC"].visible = false;
         Central.main.hideDynamicTooltip(this["iconLv"]);
         Central.main.hideDynamicTooltip(this["iconChakra"]);
         Central.main.hideDynamicTooltip(this["iconCooldown"]);
         Central.main.hideDynamicTooltip(this["damageIcon"]);
         Central.main.hideDynamicTooltip(this["healIcon"]);
         Central.main.hideDynamicTooltip(this["iconMC2"]);
         Central.main.hideDynamicTooltip(this["trainingIcon"]);
         Central.main.hideDynamicTooltip(this["levelMC"]);
         Central.main.hideDynamicTooltip(this["priceMC"]);
         Central.main.hideDynamicTooltip(this["ninjaEmblem"]);
         Central.main.hideDynamicTooltip(this["btnBuy"]);
      }
      
      private function onDetail() : void
      {
         var _loc2_:MovieClip = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc9_:String = null;
         this.clearDetail();
         var _loc1_:MovieClip = Central.main.getLib(selectedSkill.swfName);
         _loc1_.scaleX = this.ICON_SCALE;
         _loc1_.scaleY = this.ICON_SCALE;
         this["iconMC"].visible = true;
         this["iconMC"]["iconHolder"].addChild(_loc1_);
         Central.main.showDynamicTooltip(this["iconLv"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + "</font>"));
         this["iconLv"].visible = true;
         this["levelTxt"].text = this.selectedSkill.level;
         this["lvAlert"].visible = false;
         this["lvTick"].visible = true;
         this["skillTypeIcon"].gotoAndStop(selectedSkill.type);
         this["nameTxt"].text = this.selectedSkill.name;
         this["descriptionTxt"].htmlText = this.selectedSkill.description;
         this["iconChakra"].visible = true;
         Central.main.showDynamicTooltip(this["iconChakra"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + "</font>"));
         this["cpTxt"].text = this.selectedSkill.cp;
         this["damageTxt"].text = Central.main.langLib.get(71) + " -";
         this["healTxt"].text = "";
         this["iconCooldown"].visible = true;
         Central.main.showDynamicTooltip(this["iconCooldown"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + "</font>"));
         this["cooldownTxt"].text = this.selectedSkill.cooldown;
         this["btnPreview"].visible = true;
         this["btnBuy"].visible = true;
         this["cloudMC"].visible = true;
         this["requireTxt"].visible = true;
         this["requireTxt"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         if(selectedSkill.premium)
         {
            this["ninjaEmblem"].gotoAndStop(1);
            this["ninjaEmblem"].stop();
            this["ninjaEmblem"].visible = true;
            if(Account.getAccountType() != Account.PREMIUM)
            {
               this["embAlert"].visible = true;
               this["embTick"].visible = false;
               this["ninjaEmblem"].filters = [dimFilter];
            }
            else
            {
               this["embAlert"].visible = false;
               this["embTick"].visible = true;
               this["ninjaEmblem"].filters = null;
            }
            Central.main.showDynamicTooltip(this["ninjaEmblem"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.NINJAEMBLEM) + " " + Central.main.langLib.get(1414) + "</font>"));
         }
         else
         {
            this["ninjaEmblem"].visible = false;
            this["embAlert"].visible = false;
            this["embTick"].visible = false;
         }
         var _loc3_:uint = uint(this.selectedSkill.depend_skill);
         this["iconMC2"].visible = true;
         if(_loc3_ != 0)
         {
            _loc4_ = "skill" + _loc3_;
            _loc5_ = this.skillIDtoSwfName(_loc4_);
            _loc2_ = Central.main.getLib(_loc5_);
            _loc2_.scaleX = this.ICON_SCALE;
            _loc2_.scaleY = this.ICON_SCALE;
            this["iconMC2"]["iconHolder"].addChild(_loc2_);
            Central.main.showDynamicTooltip(this["iconMC2"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.SKILL) + " " + Central.main.langLib.get(1414) + ":<br><b>" + Central.main.SKILL_DATA[_loc4_].name + "</b></font>"));
            if(Central.main.getMainChar().hasSkill(_loc4_))
            {
               this["iconMC2"].filters = null;
               this["depTick"].visible = true;
               this["depAlert"].visible = false;
            }
            else
            {
               this["iconMC2"].filters = [dimFilter];
               this["depAlert"].visible = true;
               this["depTick"].visible = false;
            }
         }
         else
         {
            this["iconMC2"].gotoAndStop(Timeline.DISABLE);
            this["depAlert"].visible = false;
            this["depTick"].visible = false;
         }
         this["levelMC"].visible = true;
         this["levelMC"]["levelTxt"].text = this.selectedSkill.level;
         Central.main.showDynamicTooltip(this["levelMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.level + "</font>"));
         this["priceMC"].visible = true;
         if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
         {
            this["priceMC"]["goldTxt"].text = this.selectedSkill.gold / 2;
         }
         else
         {
            this["priceMC"]["goldTxt"].text = this.selectedSkill.gold;
         }
         this["priceMC"]["tokenTxt"].text = this.selectedSkill.crystal;
         this["priceMC"]["goldTxt"].visible = false;
         this["priceMC"]["tokenTxt"].visible = false;
         this["priceMC"]["kunaiTxt"].visible = false;
         if(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
         {
            this["priceMC"]["kunaiTxt"].text = this.selectedSkill.crystal / TOKEN_FDKUNAI_RATE;
         }
         this["priceMC"].filters = null;
         if(this.selectedSkill.gold)
         {
            this["priceMC"].gotoAndStop("goldIcon");
            this["priceMC"]["goldTxt"].visible = true;
            if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
            {
               if(!Central.main.getMainChar().hasEnoughGold(this.selectedSkill.gold / 2))
               {
                  this["priAlert"].visible = true;
                  this["priTick"].visible = false;
                  this["priceMC"].filters = [dimFilter];
               }
               else
               {
                  this["priAlert"].visible = false;
                  this["priTick"].visible = true;
                  this["priceMC"].filters = null;
               }
               Central.main.showDynamicTooltip(this["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.GOLD) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.gold / 2 + "</font>"));
            }
            else
            {
               if(!Central.main.getMainChar().hasEnoughGold(this.selectedSkill.gold))
               {
                  this["priAlert"].visible = true;
                  this["priTick"].visible = false;
                  this["priceMC"].filters = [dimFilter];
               }
               else
               {
                  this["priAlert"].visible = false;
                  this["priTick"].visible = true;
                  this["priceMC"].filters = null;
               }
               Central.main.showDynamicTooltip(this["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.GOLD) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.gold + "</font>"));
            }
         }
         else if(this.selectedSkill.crystal)
         {
            this["priceMC"]["tokenTxt"].visible = true;
            if(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
            {
               this["priceMC"].gotoAndStop("kunaiIcon");
               this["priceMC"]["kunaiTxt"].visible = true;
               this["priceMC"]["tokenTxt"].y = 10.5;
            }
            else
            {
               this["priceMC"].gotoAndStop("tokenIcon");
               this["priceMC"]["tokenTxt"].y = -2.6;
            }
            if(Account.getAccountBalance() < this.selectedSkill.crystal && (Boolean(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY) && Boolean(Central.main.friendship_kunai < this.selectedSkill.crystal / TOKEN_FDKUNAI_RATE)))
            {
               this["priAlert"].visible = true;
               this["priTick"].visible = false;
               this["priceMC"].filters = [dimFilter];
            }
            else
            {
               this["priAlert"].visible = false;
               this["priTick"].visible = true;
               this["priceMC"].filters = null;
            }
            Central.main.showDynamicTooltip(this["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.TOKENS) + " " + Central.main.langLib.get(1414) + ":<br><b>" + this.selectedSkill.crystal + "</font>"));
         }
         else
         {
            this["priceMC"]["tokenTxt"].visible = false;
         }
         var _loc6_:Object = this.selectedSkill;
         this["trainingIcon"].visible = true;
         Central.main.showDynamicTooltip(this["trainingIcon"],String("<font size=\'16\'>" + Central.main.langLib.get(1416) + "</font>"));
         if(Account.getAccountType() == Account.FREE && _loc6_.train_time > 0)
         {
            if(Central.main.Features.FEATURE_HALF_TRAIN_TIME)
            {
               _loc9_ = "";
               if(_loc6_.train_time / 2 >= 1)
               {
                  _loc9_ = Math.floor(_loc6_.train_time / 2) + " " + Central.main.langLib.get(1418) + " ";
               }
               if(_loc6_.train_time % 2)
               {
                  _loc9_ += "30" + Central.main.langLib.get(1419);
               }
               this["trainTimeTxt"].text = _loc9_;
            }
            else
            {
               this["trainTimeTxt"].text = _loc6_.train_time + " " + Central.main.langLib.get(1418);
            }
         }
         else
         {
            this["trainTimeTxt"].text = Central.main.langLib.get(1417);
         }
         if(Central.main.Features.FEATURE_TRAIN_TIME_INSTANCE)
         {
            this["trainTimeTxt"].text = Central.main.langLib.get(1417);
         }
         var _loc7_:int = int(_loc6_.damage);
         if(_loc6_.skill_hit_num >= 2)
         {
            _loc7_ = Math.round(_loc6_.damage * _loc6_.skill_hit_num);
         }
         if(_loc6_.effect)
         {
            if(_loc6_.effect.type == SkillData.EFFECT_TYPE_HEAL)
            {
               this["damageIcon"].visible = false;
               this["damageTxt"].text = "";
               this["healTxt"].text = _loc7_;
               this["healIcon"].visible = true;
               Central.main.showDynamicTooltip(this["healIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + "</font>"));
            }
            else
            {
               Central.main.showDynamicTooltip(this["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
               this["damageIcon"].visible = true;
               this["damageTxt"].text = _loc7_;
               this["healTxt"].text = "";
               this["healIcon"].visible = false;
            }
         }
         else
         {
            this["damageTxt"].text = _loc7_;
            Central.main.showDynamicTooltip(this["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
            this["damageIcon"].visible = true;
            this["healTxt"].text = "";
            this["healIcon"].visible = false;
         }
         if(!this["btnPreview"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(this["btnPreview"],this.viewSkill,ButtonData.PREVIEW);
         }
         var _loc8_:Boolean = false;
         if(Central.main.getMainChar().trainingSkill != null || Boolean(Central.main.getMainChar().hasSkill(this.selectedSkill.id)))
         {
            _loc8_ = false;
         }
         else if(Central.main.getMainChar().trainingFdSkill != null)
         {
            if(Central.main.SKILL_DATA[Central.main.getMainChar().trainingFdSkill.skill].id == this.selectedSkill.id)
            {
               _loc8_ = false;
            }
            else
            {
               _loc8_ = true;
            }
         }
         else
         {
            _loc8_ = true;
         }
         if(this.LimitedItemArr.indexOf(this.selectedSkill.id) >= 0)
         {
            Central.main.disableButton(this["btnBuy"],this.trainSkill,ButtonData.LEARN);
            this["btnBuy"].filters = [dimFilter];
            Central.main.showDynamicTooltip(this["btnBuy"],String("<font size=\'16\'>" + String(Central.main.langLib.get(1605)[0]) + "</font>"));
         }
         else if(_loc8_)
         {
            if(!this["btnBuy"].hasEventListener(MouseEvent.CLICK))
            {
               Central.main.initButton(this["btnBuy"],this.trainSkill,ButtonData.LEARN);
            }
            this["btnBuy"].filters = null;
         }
         else
         {
            Central.main.disableButton(this["btnBuy"],this.trainSkill,ButtonData.LEARN);
            this["btnBuy"].filters = [dimFilter];
         }
         if(this.selectedSkill.upgrade_group > 0 && this.hasUpgradedSkill(this.selectedSkill.upgrade_group))
         {
            this["btnUpgrade"].visible = true;
            this["btnUpgrade"].groupID = this.selectedSkill.upgrade_group;
            this["btnBuy"].visible = false;
            if(!this["btnUpgrade"].hasEventListener(MouseEvent.CLICK))
            {
               Central.main.initButton(this["btnUpgrade"],this.upgradeSkill,ButtonData.UPGRADE);
               this["btnUpgrade"].filters = null;
            }
            if(this.SkipSkillArr.indexOf(this.selectedSkill.upgrade_group) > 0)
            {
               this["btnUpgrade"].visible = false;
               Central.main.disableButton(this["btnUpgrade"],this.upgradeSkill,ButtonData.UPGRADE);
            }
         }
         else
         {
            this["btnUpgrade"].visible = false;
            Central.main.disableButton(this["btnUpgrade"],this.upgradeSkill,ButtonData.UPGRADE);
            this["btnBuy"].visible = true;
         }
      }
      
      private function upgradeSkill(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         Central.main.upgradeGroupID = _loc2_.groupID;
         this.hide();
         Central.panel.getInstance().show("upgrade_skill");
      }
      
      private function onView() : void
      {
         GF.removeAllChild(this["skillHolderMc"]);
         this["skillHolderMc"].addChild(this.loadedSwf);
         Central.main.initButton(this["btnReplay"],this.playSkill,ButtonData.REPLAY);
         this.playSkill(null);
      }
      
      private function showConvertGold(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.main.gotoTokenExGold();
      }
      
      public function updateSkillList() : void
      {
         var _loc5_:uint = 0;
         var _loc7_:MovieClip = null;
         var _loc10_:MovieClip = null;
         var _loc11_:MovieClip = null;
         var _loc12_:MovieClip = null;
         var _loc13_:String = null;
         var _loc14_:uint = 0;
         var _loc15_:String = null;
         var _loc16_:String = null;
         var _loc17_:Boolean = false;
         var _loc18_:String = null;
         this.clearSkillList();
         maxLvShow = int(this.CHAR_LV + 9);
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:uint = 1;
         var _loc4_:Array = Central.main.SKILL_DATA_ARR;
         var _loc6_:Array = [];
         var _loc8_:Array = [];
         _loc1_ = 0;
         while(_loc1_ < _loc4_.length)
         {
            if((Boolean(_loc4_[_loc1_].type == this.selectedSkillType || this.selectedSkillType == "all")) && Boolean(_loc4_[_loc1_].vendor) && _loc4_[_loc1_].upgrade_skill == 0)
            {
               if(_loc4_[_loc1_].level <= this.maxLvShow)
               {
                  _loc6_.push(_loc4_[_loc1_]);
               }
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc6_.length)
         {
            _loc6_[_loc1_].learned = false;
            if(Central.main.getMainChar().hasSkill(_loc6_[_loc1_].id))
            {
               _loc6_[_loc1_].learned = true;
            }
            if(_loc6_[_loc1_].upgrade_group > 0)
            {
               if(this.hasUpgradedSkill(_loc6_[_loc1_].upgrade_group))
               {
                  _loc6_[_loc1_].learned = true;
               }
            }
            _loc1_++;
         }
         _loc6_.sortOn(["learned","level","crystal","gold"],Array.NUMERIC);
         this.totalPage = Math.ceil(_loc6_.length / this.SKILL_PER_PAGE);
         if(Central.main.tokenskill != null)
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
               _loc7_ = this["skill_" + _loc2_];
               MovieClipButton.highlight(_loc7_);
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
            _loc10_ = this["skill_" + _loc3_];
            _loc10_.visible = true;
            _loc10_.skill = _loc6_[_loc1_];
            _loc10_["nameTxt"].text = _loc6_[_loc1_].name;
            _loc10_["levelMC"].visible = true;
            _loc10_["levelMC"]["levelTxt"].text = _loc6_[_loc1_].level;
            Central.main.showDynamicTooltip(_loc10_["levelMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + " " + Central.main.langLib.get(1414) + ":<br><b>" + _loc6_[_loc1_].level + "</font>"));
            _loc11_ = Central.main.getLib(_loc6_[_loc1_].swfName);
            _loc11_.scaleX = this.ICON_SCALE;
            _loc11_.scaleY = this.ICON_SCALE;
            _loc10_["iconMC"]["iconHolder"].addChild(_loc11_);
            _loc13_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc6_[_loc1_].id);
            Central.main.showDynamicTooltip(_loc10_["iconMC"],String("<font size=\'16\'>" + _loc13_ + "</font>"));
            _loc10_["embTick"].visible = true;
            _loc10_["depTick"].visible = true;
            _loc10_["lvTick"].visible = true;
            _loc10_["priTick"].visible = true;
            _loc14_ = uint(_loc6_[_loc1_].depend_skill);
            _loc10_["iconMC2"].visible = true;
            if(_loc14_ != 0)
            {
               _loc15_ = "skill" + _loc14_;
               _loc16_ = this.skillIDtoSwfName(_loc15_);
               _loc12_ = Central.main.getLib(_loc16_);
               _loc12_.scaleX = this.ICON_SCALE;
               _loc12_.scaleY = this.ICON_SCALE;
               _loc10_["iconMC2"]["iconHolder"].addChild(_loc12_);
               Central.main.showDynamicTooltip(_loc10_["iconMC2"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.SKILL) + " " + Central.main.langLib.get(1414) + ":<br><b>" + Central.main.SKILL_DATA[_loc15_].name + "</b></font>"));
               if(Central.main.getMainChar().hasSkill(_loc15_))
               {
                  _loc10_["depAlert"].visible = false;
                  _loc10_["depTick"].visible = true;
                  _loc10_["iconMC2"].filters = null;
               }
               else
               {
                  _loc10_["depAlert"].visible = true;
                  _loc10_["depTick"].visible = false;
                  _loc10_["iconMC2"].filters = [dimFilter];
               }
            }
            else
            {
               _loc10_["iconMC2"].gotoAndStop(Timeline.DISABLE);
               _loc10_["depAlert"].visible = false;
               _loc10_["depTick"].visible = false;
            }
            if(_loc6_[_loc1_].premium)
            {
               _loc10_["ninjaEmblem"].visible = true;
               if(Account.getAccountType() != Account.PREMIUM)
               {
                  _loc10_["embAlert"].visible = true;
                  _loc10_["embTick"].visible = false;
                  _loc10_["ninjaEmblem"].filters = [dimFilter];
               }
               else
               {
                  _loc10_["embAlert"].visible = false;
                  _loc10_["embTick"].visible = true;
                  _loc10_["ninjaEmblem"].filters = null;
               }
               Central.main.showDynamicTooltip(_loc10_["ninjaEmblem"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.NINJAEMBLEM) + " " + Central.main.langLib.get(1414) + "</font>"));
            }
            else
            {
               _loc10_["ninjaEmblem"].visible = false;
               _loc10_["embTick"].visible = false;
               _loc10_["embAlert"].visible = false;
            }
            _loc10_["priceMC"]["kunaiTxt"].text = "";
            if(this.LimitedItemArr.indexOf(_loc6_[_loc1_].id) >= 0)
            {
               _loc10_.gotoAndStop(Timeline.ENABLE);
               _loc10_["msgTxt"].text = "";
               _loc10_["msgTxt2"].text = "(N/A)";
               _loc10_["priceMC"].visible = false;
               _loc10_["priceMC"]["goldTxt"].text = "";
               _loc10_["priceMC"]["tokenTxt"].text = "";
               _loc10_["levelMC"].visible = false;
               _loc10_["iconMC2"].visible = false;
               _loc10_["ninjaEmblem"].visible = false;
               _loc10_["embTick"].visible = false;
               _loc10_["depTick"].visible = false;
               _loc10_["lvTick"].visible = false;
               _loc10_["priTick"].visible = false;
               _loc10_["embAlert"].visible = false;
               _loc10_["depAlert"].visible = false;
               _loc10_["lvAlert"].visible = false;
               _loc10_["priAlert"].visible = false;
               _loc18_ = "";
               if(this.LimitedIronMan2011Arr.indexOf(_loc6_[_loc1_].id) >= 0)
               {
                  _loc18_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc6_[_loc1_].id,String(Central.main.langLib.get(1605)[0]));
               }
               Central.main.hideDynamicTooltip(_loc10_["iconMC"]);
               Central.main.showDynamicTooltip(_loc10_["iconMC"],String("<font size=\'16\'>" + _loc18_ + "</font>"));
               Central.main.hideDynamicTooltip(_loc10_);
               Central.main.showDynamicTooltip(_loc10_,String("<font size=\'16\'>" + _loc18_ + "</font>"));
            }
            else if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < _loc6_[_loc1_].level)
            {
               _loc10_.gotoAndStop("dim");
               _loc10_["msgTxt"].text = "";
               _loc10_["msgTxt2"].text = "";
               _loc10_["levelMC"].filters = [dimFilter];
               _loc10_["lvAlert"].visible = true;
               _loc10_["lvTick"].visible = false;
               _loc10_["priceMC"].visible = false;
               _loc10_["priceMC"]["tokenTxt"].text = "";
               _loc10_["priTick"].visible = false;
               _loc10_["priAlert"].visible = false;
            }
            else if(!Central.main.getMainChar().hasSkill(_loc15_) && _loc14_ != 0)
            {
               _loc10_.gotoAndStop("dim");
               _loc10_["msgTxt"].text = "";
               _loc10_["msgTxt2"].text = "";
               _loc10_["priceMC"].visible = false;
               _loc10_["priceMC"]["tokenTxt"].text = "";
               _loc10_["priTick"].visible = false;
               _loc10_["priAlert"].visible = false;
            }
            else if(Boolean(Central.main.getMainChar().hasSkill(_loc6_[_loc1_].id)) || Boolean(_loc6_[_loc1_].learned))
            {
               _loc10_.gotoAndStop(Timeline.ENABLE);
               _loc10_["msgTxt"].text = "";
               _loc10_["msgTxt2"].text = Central.main.langLib.get(80);
               _loc10_["priceMC"].visible = false;
               _loc10_["priceMC"]["goldTxt"].text = "";
               _loc10_["priceMC"]["tokenTxt"].text = "";
               _loc10_["levelMC"].visible = false;
               _loc10_["iconMC2"].visible = false;
               _loc10_["ninjaEmblem"].visible = false;
               _loc10_["embTick"].visible = false;
               _loc10_["depTick"].visible = false;
               _loc10_["lvTick"].visible = false;
               _loc10_["priTick"].visible = false;
               _loc10_["embAlert"].visible = false;
               _loc10_["depAlert"].visible = false;
               _loc10_["lvAlert"].visible = false;
               _loc10_["priAlert"].visible = false;
               if(_loc6_[_loc1_].upgrade_group > 0 && this.hasUpgradedSkill(_loc6_[_loc1_].upgrade_group))
               {
                  _loc10_["upgradeIcon"].visible = true;
               }
               else
               {
                  _loc10_["upgradeIcon"].visible = false;
               }
            }
            else
            {
               _loc10_.gotoAndStop(Timeline.ENABLE);
               _loc10_["msgTxt"].text = "";
               _loc10_["msgTxt2"].text = "";
               _loc10_["priceMC"].visible = true;
               if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
               {
                  _loc10_["priceMC"]["goldTxt"].text = _loc6_[_loc1_].gold / 2;
               }
               else
               {
                  _loc10_["priceMC"]["goldTxt"].text = _loc6_[_loc1_].gold;
               }
               _loc10_["priceMC"]["tokenTxt"].text = _loc6_[_loc1_].crystal;
               _loc10_["priceMC"]["goldTxt"].visible = false;
               _loc10_["priceMC"]["tokenTxt"].visible = false;
               if(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
               {
                  _loc10_["priceMC"]["kunaiTxt"].text = _loc6_[_loc1_].crystal / this.TOKEN_FDKUNAI_RATE;
                  _loc10_["priceMC"]["kunaiTxt"].visible = false;
               }
               _loc10_["priceMC"].filters = null;
               if(_loc6_[_loc1_].gold)
               {
                  _loc10_["priceMC"].gotoAndStop("goldIcon");
                  _loc10_["priceMC"]["goldTxt"].visible = true;
                  if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
                  {
                     if(!Central.main.getMainChar().hasEnoughGold(_loc6_[_loc1_].gold / 2))
                     {
                        _loc10_["priceMC"].filters = [dimFilter];
                        _loc10_["priAlert"].visible = true;
                        _loc10_["priTick"].visible = false;
                     }
                     else
                     {
                        _loc10_["priceMC"].filters = null;
                        _loc10_["priAlert"].visible = false;
                        _loc10_["priTick"].visible = true;
                     }
                     Central.main.showDynamicTooltip(_loc10_["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.GOLD) + " " + Central.main.langLib.get(1414) + ":<br><b>" + _loc6_[_loc1_].gold / 2 + "</font>"));
                  }
                  else
                  {
                     if(!Central.main.getMainChar().hasEnoughGold(_loc6_[_loc1_].gold))
                     {
                        _loc10_["priceMC"].filters = [dimFilter];
                        _loc10_["priAlert"].visible = true;
                        _loc10_["priTick"].visible = false;
                     }
                     else
                     {
                        _loc10_["priceMC"].filters = null;
                        _loc10_["priAlert"].visible = false;
                        _loc10_["priTick"].visible = true;
                     }
                     Central.main.showDynamicTooltip(_loc10_["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.GOLD) + " " + Central.main.langLib.get(1414) + ":<br><b>" + _loc6_[_loc1_].gold + "</font>"));
                  }
               }
               else if(_loc6_[_loc1_].crystal)
               {
                  _loc10_["priceMC"]["tokenTxt"].visible = true;
                  if(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
                  {
                     _loc10_["priceMC"].gotoAndStop("kunaiIcon");
                     _loc10_["priceMC"]["kunaiTxt"].visible = true;
                     _loc10_["priceMC"]["tokenTxt"].y = 10.5;
                  }
                  else
                  {
                     _loc10_["priceMC"].gotoAndStop("tokenIcon");
                     _loc10_["priceMC"]["tokenTxt"].y = -2.6;
                  }
                  if(Account.getAccountBalance() < _loc6_[_loc1_].crystal && (Boolean(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY) && Boolean(Central.main.friendship_kunai < _loc6_[_loc1_].crystal / TOKEN_FDKUNAI_RATE)))
                  {
                     _loc10_["priceMC"].filters = [dimFilter];
                     _loc10_["priAlert"].visible = true;
                     _loc10_["priTick"].visible = false;
                  }
                  else
                  {
                     _loc10_["priceMC"].filters = null;
                     _loc10_["priAlert"].visible = false;
                     _loc10_["priTick"].visible = true;
                  }
                  Central.main.showDynamicTooltip(_loc10_["priceMC"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.TOKENS) + " " + Central.main.langLib.get(1414) + ":<br><b>" + _loc6_[_loc1_].crystal + "</font>"));
               }
            }
            _loc17_ = false;
            if(Central.main.getMainChar().trainingSkill != null)
            {
               if(Central.main.getMainChar().trainingSkill.id == _loc6_[_loc1_].id)
               {
                  _loc17_ = true;
               }
            }
            if(Central.main.getMainChar().trainingFdSkill != null)
            {
               if(Central.main.SKILL_DATA[Central.main.getMainChar().trainingFdSkill.skill].id == _loc6_[_loc1_].id)
               {
                  _loc17_ = true;
               }
            }
            if(_loc17_)
            {
               _loc10_.gotoAndStop(Timeline.ENABLE);
               _loc10_["trainingMc"].gotoAndPlay(Timeline.SHOW);
               _loc10_["msgTxt"].htmlText = "<font color=\'#00CC66\'>" + Central.main.langLib.get(82) + "</font>";
               _loc10_["msgTxt2"].text = "";
               _loc10_["priceMC"].visible = false;
               _loc10_["priceMC"]["goldTxt"].text = "";
               _loc10_["priceMC"]["tokenTxt"].text = "";
               _loc10_["levelMC"].visible = false;
               _loc10_["iconMC2"].visible = false;
               _loc10_["ninjaEmblem"].visible = false;
               _loc10_["embTick"].visible = false;
               _loc10_["depTick"].visible = false;
               _loc10_["lvTick"].visible = false;
               _loc10_["priTick"].visible = false;
               _loc10_["embAlert"].visible = false;
               _loc10_["depAlert"].visible = false;
               _loc10_["lvAlert"].visible = false;
               _loc10_["priAlert"].visible = false;
               _loc10_["newMc"].visible = false;
               _loc10_["saleMc"].visible = false;
            }
            if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) < _loc6_[_loc1_].level || !Central.main.getMainChar().hasSkill(_loc15_) && _loc14_ != 0 || this.LimitedItemArr.indexOf(_loc6_[_loc1_].id) >= 0)
            {
               _loc10_.removeEventListener(MouseEvent.CLICK,this.showDetail);
            }
            else
            {
               MovieClipButton.enableButton(_loc10_);
               _loc10_.addEventListener(MouseEvent.CLICK,this.showDetail);
            }
            _loc3_++;
            _loc1_++;
         }
         _loc1_ = _loc3_;
         while(_loc1_ < SKILL_PER_PAGE + 1)
         {
            _loc10_ = this["skill_" + _loc3_];
            _loc10_.visible = false;
            _loc3_++;
            _loc1_++;
         }
         if(this.totalPage == 0)
         {
            this["pageTxt"].text = "";
         }
         else
         {
            this["pageTxt"].text = this.curPage + "/" + this.totalPage;
         }
         this["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         var _loc9_:HashMap = Central.main.getMainChar().getSkillTypes(true);
         if(this.selectedSkillType != SkillData.TYPE_TAIJUTSU && this.selectedSkillType != SkillData.TYPE_GENJUTSU && _loc9_.toArray().length >= 1)
         {
            this["btnResetSkill"].visible = true;
         }
         else
         {
            this["btnResetSkill"].visible = false;
         }
         if(Central.main.tokenskill != null)
         {
            Central.main.tokenskill = null;
            this.gotoDetail();
         }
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
            _loc2_ = this["skill_" + _loc1_];
            MovieClipButton.highlight(this["skill_" + _loc1_],false);
            _loc2_.gotoAndStop(Timeline.ENABLE);
            _loc2_["nameTxt"].text = "";
            _loc2_["levelMC"].filters = null;
            _loc2_["levelMC"].visible = false;
            _loc2_["levelMC"]["levelTxt"].text = "";
            _loc2_["trainingMc"].gotoAndStop(Timeline.IDLE);
            _loc2_["msgTxt"].text = "";
            _loc2_["msgTxt2"].text = "";
            _loc2_["priceMC"].visible = false;
            _loc2_["priceMC"]["goldTxt"].text = "";
            _loc2_["priceMC"]["tokenTxt"].text = "";
            _loc2_["ninjaEmblem"].stop();
            _loc2_["ninjaEmblem"].filters = null;
            _loc2_["ninjaEmblem"].visible = false;
            _loc2_["upgradeIcon"].visible = false;
            _loc2_["embTick"].visible = false;
            _loc2_["depTick"].visible = false;
            _loc2_["lvTick"].visible = false;
            _loc2_["priTick"].visible = false;
            _loc2_["embAlert"].visible = false;
            _loc2_["depAlert"].visible = false;
            _loc2_["lvAlert"].visible = false;
            _loc2_["priAlert"].visible = false;
            _loc2_["newMc"].visible = false;
            _loc2_["iconMC2"].visible = false;
            _loc2_["iconMC2"].filters = null;
            _loc2_["iconMC2"].gotoAndStop(Timeline.ENABLE);
            _loc2_["saleMc"].visible = false;
            GF.removeAllChild(_loc2_["iconMC"]["iconHolder"]);
            GF.removeAllChild(_loc2_["iconMC2"]["iconHolder"]);
            MovieClipButton.disableButton(_loc2_);
            if(_loc2_.hasEventListener(MouseEvent.CLICK))
            {
               _loc2_.removeEventListener(MouseEvent.CLICK,this.showDetail);
            }
            Central.main.hideDynamicTooltip(_loc2_["iconMC2"]);
            Central.main.hideDynamicTooltip(_loc2_["levelMC"]);
            Central.main.hideDynamicTooltip(_loc2_["priceMC"]);
            Central.main.hideDynamicTooltip(_loc2_["ninjaEmblem"]);
            Central.main.hideDynamicTooltip(_loc2_);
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
      
      private function changeSkillType(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         _loc2_ = 0;
         while(_loc2_ < this.SKILL_TYPE_BUTTON_ARR.length)
         {
            this[this.SKILL_TYPE_BUTTON_ARR[_loc2_]].gotoAndStop("unselect");
            _loc2_++;
         }
         this[param1.currentTarget.parent.name].gotoAndStop("select");
         var _loc3_:String = String(param1.currentTarget.parent.name).substr(3,String(param1.currentTarget.parent.name).length).toLowerCase();
         if(_loc3_ != this.selectedSkillType)
         {
         }
         this.selectedSkillType = _loc3_;
         this.selectedSkillTypeButton = MovieClip(param1.currentTarget.parent);
         this.showUnlockPage();
         this.curPage = 1;
         this.updateSkillList();
         if(this.currentLabel == Timeline.ACADEMY_DETAIL || this.currentLabel == Timeline.ACADEMY_VIEW || this.currentLabel == Timeline.ACADEMY_UNLOCK)
         {
            this.clearDetail();
         }
      }
      
      private function showDetail(param1:MouseEvent) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:int = 0;
         _loc2_ = 1;
         while(_loc2_ <= this.SKILL_PER_PAGE)
         {
            _loc3_ = this["skill_" + _loc2_];
            MovieClipButton.highlight(this["skill_" + _loc2_],false);
            _loc2_++;
         }
         this.selectedSkillButton = MovieClip(param1.currentTarget);
         MovieClipButton.highlight(this.selectedSkillButton);
         this.selectedSkill = param1.currentTarget.skill;
         if(this.currentLabel == Timeline.DETAIL)
         {
            this.onDetail();
         }
         else
         {
            this.gotoDetail();
         }
      }
      
      private function viewSkill(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         if(!Central.skill.hasSkill(this.selectedSkill.id))
         {
            Central.main.loadSwf(["swf/skills/" + this.selectedSkill.swfName + ".swf"],this.gotoView);
         }
         else
         {
            _loc2_ = new Object();
            _loc2_["swf/skills/" + this.selectedSkill.swfName + ".swf"] = Central.skill.getSkill(this.selectedSkill.id);
            this.gotoView(_loc2_);
         }
      }
      
      private function confirmTrainSkillExit(param1:MouseEvent) : void
      {
         this["popConfirmMC"].gotoAndPlay(Timeline.IDLE);
      }
      
      public function confirmTrainSkill(param1:MovieClip) : void
      {
         param1["title"].text = this.selectedSkill.name;
         param1["nameTxt"].text = this.selectedSkill.name;
         param1["levelTxt"].text = this.selectedSkill.level;
         param1["cpTxt"].text = this.selectedSkill.cp;
         param1["cooldownTxt"].text = this.selectedSkill.cooldown;
         Central.main.showDynamicTooltip(param1["iconLv"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + "</font>"));
         Central.main.showDynamicTooltip(param1["iconChakra"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + "</font>"));
         Central.main.showDynamicTooltip(param1["iconCooldown"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + "</font>"));
         var _loc2_:MovieClip = Central.main.getLib(this.selectedSkill.swfName);
         _loc2_.scaleX = this.ICON_SCALE;
         _loc2_.scaleY = this.ICON_SCALE;
         param1["iconMC"].visible = true;
         param1["iconMC"]["iconHolder"].addChild(_loc2_);
         param1["noBtn"].addEventListener(MouseEvent.CLICK,this.confirmTrainSkillExit);
         param1["box_layer"].gotoAndStop("free");
         var _loc3_:int = int(this.selectedSkill.damage);
         if(this.selectedSkill.skill_hit_num >= 2)
         {
            _loc3_ = Math.round(this.selectedSkill.damage * this.selectedSkill.skill_hit_num);
         }
         if(this.selectedSkill.effect)
         {
            if(this.selectedSkill.effect.type == this.selectedSkill.EFFECT_TYPE_HEAL)
            {
               param1["damageIcon"].visible = false;
               param1["damageTxt"].text = "";
               param1["healTxt"].text = _loc3_;
               param1["healIcon"].visible = true;
               Central.main.showDynamicTooltip(param1["healIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + "</font>"));
            }
            else
            {
               Central.main.showDynamicTooltip(param1["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
               param1["damageIcon"].visible = true;
               param1["damageTxt"].text = _loc3_;
               param1["healTxt"].text = "";
               param1["healIcon"].visible = false;
            }
         }
         else
         {
            param1["damageTxt"].text = _loc3_;
            Central.main.showDynamicTooltip(param1["damageIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + "</font>"));
            param1["damageIcon"].visible = true;
            param1["healTxt"].text = "";
            param1["healIcon"].visible = false;
         }
      }
      
      public function initConfirmTrainSkill(param1:MovieClip) : void
      {
         param1["kunaiMc"]["txt"].text = this.selectedSkill.crystal / TOKEN_FDKUNAI_RATE;
         param1["tokenMc"]["txt"].text = this.selectedSkill.crystal;
         Central.main.initButton(param1["tokenBtn"],this.amfTrainSkillToken,ButtonData.LEARN);
         Central.main.initButton(param1["kunaiBtn"],this.amfTrainSkillFdKunai,ButtonData.LEARN);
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
         if(this.LimitedItemArr.indexOf(this.selectedSkill.id) >= 0)
         {
            Central.main.showOk(String(Central.main.langLib.get(1605)[0]),new Function());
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
         if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
         {
            if(!Central.main.getMainChar().hasEnoughGold(this.selectedSkill.gold / 2))
            {
               Central.main.getGoldToken(Central.main.langLib.get(1406),Central.main.gotoPaymentGateway,"gold");
               return;
            }
         }
         else if(!Central.main.getMainChar().hasEnoughGold(this.selectedSkill.gold))
         {
            Central.main.getGoldToken(Central.main.langLib.get(1406),Central.main.gotoPaymentGateway,"gold");
            return;
         }
         if(!Central.main.getMainChar().hasSkill("skill" + this.selectedSkill.depend_skill) && this.selectedSkill.depend_skill != 0)
         {
            _loc4_ = "skill" + this.selectedSkill.depend_skill;
            Central.main.showInfo(Central.main.langLib.get(1371).replace("[dependence]",Central.main.SKILL_DATA[_loc4_].name));
            return;
         }
         if(Account.getAccountBalance() < this.selectedSkill.crystal && !Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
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
            if(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
            {
               this.confirmedSkillId = this.selectedSkill.id;
               if(this.selectedSkill.crystal > 0)
               {
                  this["popConfirmMC"].gotoAndPlay(Timeline.SHOW);
               }
               else
               {
                  this.amfTrainSkill(this.selectedSkill.id);
               }
            }
            else
            {
               this.amfTrainSkill(this.selectedSkill.id);
            }
         }
      }
      
      private function trainSkillSuccess() : void
      {
         this.updateGoldDisplay();
         Central.main.getMainChar().addNewSkill(this.confirmedSkillId,this.updateSkillList);
         Central.main.getMainChar().trainingSkill = null;
         this.updateCharSchool();
         this.onDetail();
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
            if(AppData.type == AppData.RR)
            {
               Central.main.amfClient.service("CharacterDAO.trainSkill",[Account.getAccountSessionKey(),param1,Central.main.updateSequence(),""],this.onAmfTrainSkillResult);
            }
            else
            {
               Central.main.amfClient.service("CharacterDAO.trainSkill",[Account.getAccountSessionKey(),param1,Central.main.updateSequence()],this.onAmfTrainSkillResult);
            }
         }
      }
      
      private function amfTrainSkillFdKunai(param1:MouseEvent = null) : void
      {
         if(Central.main.friendship_kunai < this.selectedSkill.crystal / TOKEN_FDKUNAI_RATE)
         {
            Central.main.proc.showInviteFriendReminderPopup();
         }
         else
         {
            this["popConfirmMC"].gotoAndPlay(Timeline.IDLE);
            if(!this.connectingAmf)
            {
               this.connectingAmf = true;
               Central.main.showAmfLoading();
               Central.main.amfClient.service("CharacterDAO.trainSkill",[Account.getAccountSessionKey(),this.confirmedSkillId,Central.main.updateSequence(),"fk"],this.onAmfTrainSkillResult);
            }
         }
      }
      
      private function amfTrainSkillToken(param1:MouseEvent = null) : void
      {
         if(Account.getAccountBalance() < this.selectedSkill.crystal)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
         }
         else
         {
            this["popConfirmMC"].gotoAndPlay(Timeline.IDLE);
            if(!this.connectingAmf)
            {
               this.connectingAmf = true;
               Central.main.showAmfLoading();
               Central.main.amfClient.service("CharacterDAO.trainSkill",[Account.getAccountSessionKey(),this.confirmedSkillId,Central.main.updateSequence(),null],this.onAmfTrainSkillResult);
            }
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
         if(_loc2_ >= 0)
         {
            if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
            {
               Central.main.getMainChar().updateGold(0 - this.selectedSkill.gold / 2);
            }
            else
            {
               Central.main.getMainChar().updateGold(0 - this.selectedSkill.gold);
            }
            if(Boolean(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY) && param1.type == "fk")
            {
               Central.main.friendship_kunai -= this.selectedSkill.crystal / TOKEN_FDKUNAI_RATE;
            }
            else
            {
               Account.balance = Account.getAccountBalance() - this.selectedSkill.crystal;
            }
            if(this.selectedSkill.crystal > 0)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedSkill.id,Central.main.tracking.SALE_SKILL,"",this.selectedSkill.crystal);
            }
            if(this.selectedSkill.gold > 0)
            {
               if(Central.main.Features.FEATURE_SKILL_HALF_GOLD)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE_GOLD,this.selectedSkill.id,Central.main.tracking.SALE_SKILL,"",this.selectedSkill.gold / 2);
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE_GOLD,this.selectedSkill.id,Central.main.tracking.SALE_SKILL,"",this.selectedSkill.gold);
               }
            }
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
         Out.debug(this,"stopTrainingTimer");
         this["progressMc"].stopTrainSkillModule();
      }
      
      private function updateGoldDisplay() : void
      {
         this["goldTxt"].text = String(Central.main.getMainChar().getGold());
         this["crystalTxt"].text = Account.getAccountBalance();
         if(Central.main.Features.FEATURE_FD_KUNAI_CURRENCY)
         {
            this["kunaiTxt"].text = Central.main.friendship_kunai;
         }
         else if(this["kunaiTxt"])
         {
            this["kunaiTxt"].text = "";
            this["kunaiIcon"].visible = false;
         }
         if(!this["getMoreBtn"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(this["getMoreBtn"],Central.main.buyCrystal);
         }
      }
      
      private function playSkill(param1:MouseEvent) : void
      {
         this["btnClosePreview"].visible = false;
         if(this["btnClosePreview"].hasEventListener(MouseEvent.CLICK))
         {
            this["btnClosePreview"].removeEventListener(MouseEvent.CLICK,this.gotoDetail);
         }
         this.loadedSwf.gotoAndPlay(2);
      }
      
      private function enableBackBtn() : void
      {
         if(!this["btnClosePreview"].hasEventListener(MouseEvent.CLICK))
         {
            this["btnClosePreview"].addEventListener(MouseEvent.CLICK,this.gotoDetail);
         }
         this["btnClosePreview"].visible = true;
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
         btn["clickMask"].buttonMode = false;
         btn.gotoAndStop(1);
         if(btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):*
            {
               param1.currentTarget.gotoAndStop(1);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):*
         {
            param1.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):*
            {
               param1.currentTarget.gotoAndStop(2);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):*
         {
            param1.currentTarget.gotoAndStop(1);
         });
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
         btn.filters = [dimFilter];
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
      
      internal function frame23() : *
      {
         this.onShow();
      }
      
      internal function frame27() : *
      {
         this.onDetail();
      }
      
      internal function frame32() : *
      {
         this.onUnlock();
      }
      
      internal function frame37() : *
      {
         this.onView();
      }
   }
}

