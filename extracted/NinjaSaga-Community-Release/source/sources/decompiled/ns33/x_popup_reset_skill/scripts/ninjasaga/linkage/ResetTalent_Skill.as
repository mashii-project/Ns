package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.system.Capabilities;
   import flash.utils.Timer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol348")]
   public class ResetTalent_Skill extends MovieClip
   {
      
      public static const ALL_NINJUTSU_TYPES:Array = ["wind","fire","lightning","earth","water"];
      
      public var panel:MovieClip;
      
      private var frame:String;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var yellowFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":16776960,
         "strength":50,
         "blurX":7,
         "blurY":7,
         "alpha":1
      });
      
      private const talentBtn:Array = ["learnExTalent","learnSecretTalent","extremeTalent","secretTalent","mirrorEye","eight","darkEye","deadBone","demonSound","lava","shadow","forest","ice","bl10","bl11"];
      
      private const SKILL_TYPE_BUTTON_NAME_ARR:Array = [ButtonData.WIND,ButtonData.FIRE,ButtonData.THUNDER,ButtonData.EARTH,ButtonData.WATER];
      
      private const PRICER_RESET_SKILL_FREE:uint = 5;
      
      private const PRICER_RESET_SKILL_PREM:uint = 1;
      
      private const PRICER_RESET_EXTREME_FREE:uint = 3;
      
      private const PRICER_RESET_EXTREME_PREM:uint = 1;
      
      private const PRICER_RESET_SECRET_FREE:uint = 3;
      
      private const PRICER_RESET_SECRET_PREM:uint = 1;
      
      private const senjutsuBtn:Array = ["learnSenjutsu","senjutsu","toad","snake"];
      
      private const PRICER_RESET_SENJUTSU_FREE:uint = 6;
      
      private const PRICER_RESET_SENJUTSU_PREM:uint = 2;
      
      private var systemSenjutsu:int;
      
      private var currentSenjutsu:int = 1;
      
      private const limitedBuyNum:uint = 5;
      
      private const SkillItemPrice:uint = 200;
      
      private const ExtremeItemPrice:uint = 200;
      
      private const SecretItemPrice:uint = 200;
      
      private var priceResetSkill:uint;
      
      private var extremeItem:int = 0;
      
      private var secretItem:int = 0;
      
      private var skillItem:int = 0;
      
      private var blArr:Array = [];
      
      private var seArr:Array = [];
      
      private var selectSkillType:String = "";
      
      private var selectedItem:String;
      
      private var selectBuyItemType:String;
      
      private var selectedSkillTypeButton:MovieClip;
      
      private var sub_type:String = "";
      
      private var select_type:String = "";
      
      private var token_pay:uint;
      
      private var token_num:uint;
      
      private var BloodlineData_Arr:Array = [];
      
      private var langArr:Array;
      
      private var selectedElement:Array = [];
      
      private var selectedSkillButton:Array = [];
      
      public function ResetTalent_Skill()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,30,this.frame31);
         super();
         this.langArr = Central.main.langLib.get(1654);
      }
      
      public function show(param1:String = null) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         this.systemSenjutsu = Central.main.senjutsuSystem;
         for each(_loc2_ in Central.main.getMainChar().bloodline)
         {
            if(_loc2_.bloodline_id >= 1 && _loc2_.bloodline_id <= 4 || _loc2_.bloodline_id >= 10 && _loc2_.bloodline_id <= 12)
            {
               if(this.blArr.indexOf(_loc2_.bloodline_id) == -1)
               {
                  this.blArr.push(_loc2_.bloodline_id);
               }
            }
            else if(_loc2_.bloodline_id >= 5 && _loc2_.bloodline_id <= 9)
            {
               if(this.seArr.indexOf(_loc2_.bloodline_id) == -1)
               {
                  this.seArr.push(_loc2_.bloodline_id);
               }
            }
         }
         this.BloodlineData_Arr = [];
         for each(_loc3_ in Central.main.BLOODLINE_DATA)
         {
            this.BloodlineData_Arr.push(_loc3_);
         }
         this.frame = param1;
         this.gotoAndPlay("show");
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay("exit");
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var timer:Timer = null;
         param1 = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            timer = new Timer(100,1);
            timer.addEventListener(TimerEvent.TIMER_COMPLETE,function(param1:TimerEvent):void
            {
               param1.scaleX = 0.75;
               param1.scaleY = 0.75;
               param1.x += 120;
               param1.y += 35;
            });
            timer.start();
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["academyBtn"].visible = false;
         Central.main.disableButton(param1["academyBtn"],this.goAcademy,ButtonData.ACADEMY);
         param1["titleTxt"].text = this.langArr[0];
         Central.main.showDynamicTooltip(param1["essenceSkillIcon"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item505") + "</font>"));
         Central.main.initButton(param1["getMoreBtn"],this.showPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(param1["getMoreItemBtn"],this.gotoBuyItem,ButtonData.GETMORE);
         this.updateGoldDisplay();
         this.updateInventory();
         switch(this.frame)
         {
            case "Academy":
            case "SkillProfile":
            case "MapmenuSkill":
               this.selectSkillType = "Skill";
               param1["subTitle"].text = this.langArr[1];
               param1["descTxt"].text = this.langArr[2];
               param1["warnTxt"].htmlText = this.langArr[7];
               param1["panelIcon"].gotoAndStop("jutsu");
               break;
            case "BloodlineProfile":
            case "BloodlineShop":
            case "MapmenuTalent":
               param1["subTitle"].text = this.langArr[11];
               param1["descTxt"].text = this.langArr[16];
               param1["warnTxt"].htmlText = this.langArr[13];
               param1["panelIcon"].gotoAndStop("talent");
               break;
            case "SenjutsuProfile":
            case "SenjutsuShop":
               this.selectSkillType = "Senjutsu";
               param1["subTitle"].text = this.langArr[22];
               param1["descTxt"].text = this.langArr[23];
               param1["warnTxt"].htmlText = this.langArr[24];
               param1["panelIcon"].gotoAndStop("senjutsu");
         }
         param1["secretMc"].gotoAndPlay("show");
         param1["ResetTypeMc"].gotoAndStop("normal");
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            param1["panelMC"].gotoAndPlay("premiumUser");
         }
      }
      
      private function gotoBuyItem(param1:MouseEvent) : void
      {
         this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
      }
      
      public function updateResetType(param1:MovieClip) : void
      {
         switch(this.selectSkillType)
         {
            case "Skill":
               param1["resetTypeIcon"].gotoAndStop("jutsu");
               break;
            case "Extreme":
            case "Secret1":
            case "Secret2":
               param1["resetTypeIcon"].gotoAndPlay("talent");
               break;
            case "Senjutsu":
               param1["resetTypeIcon"].gotoAndPlay("senjutsu");
               break;
            default:
               param1["resetTypeIcon"].gotoAndPlay("talent");
         }
      }
      
      public function updateSkillTypeIcon(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            param1["btnLearnSkill" + (_loc2_ + 1)].gotoAndStop("unlearn");
            _loc2_++;
         }
      }
      
      public function onFreeUser() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:MovieClip = this["panel"]["panelMC"];
         _loc2_["userTxt1"].text = Central.main.langLib.titleTxt(TitleData.FREEUSER);
         _loc2_["userTxt2"].text = Central.main.langLib.titleTxt(TitleData.PREMIMUSER);
         switch(this.selectSkillType)
         {
            case "Skill":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_SKILL_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_SKILL_PREM;
               _loc1_ = Central.main.getMainChar().getSkillTypes(true);
               if(_loc1_.toArray().length >= 1)
               {
                  Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = null;
                  break;
               }
               Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = [this.dimFilter];
               Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[6] + "</font>"));
               this["panel"]["academyBtn"].visible = true;
               Central.main.initButton(this["panel"]["academyBtn"],this.goAcademy,ButtonData.ACADEMY);
               break;
            case "Extreme":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_PREM;
               if(this.blArr.length == 0 && this.seArr.length == 0)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[12] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
               break;
            case "Secret1":
            case "Secret2":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_SECRET_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_SECRET_PREM;
               if(this.blArr.length == 0 && this.seArr.length == 0)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[12] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
               break;
            case "Senjutsu":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_SENJUTSU_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_SENJUTSU_PREM;
               if(this.systemSenjutsu <= 1)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[25] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
               break;
            default:
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_PREM;
               if(this.blArr.length == 0 && this.seArr.length == 0)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[12] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
         }
         Central.main.initButton(_loc2_["emblemBtn2"],this.showUpgradePage,ButtonData.GET_EMBLEM);
      }
      
      public function onPremiumUser() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:MovieClip = this["panel"]["panelMC"];
         _loc2_["userTxt1"].text = Central.main.langLib.titleTxt(TitleData.FREEUSER);
         _loc2_["userTxt2"].text = Central.main.langLib.titleTxt(TitleData.PREMIMUSER);
         switch(this.selectSkillType)
         {
            case "Skill":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_SKILL_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_SKILL_PREM;
               _loc1_ = Central.main.getMainChar().getSkillTypes(true);
               if(_loc1_.toArray().length >= 1)
               {
                  Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = null;
                  break;
               }
               Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = [this.dimFilter];
               Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[6] + "</font>"));
               this["panel"]["academyBtn"].visible = true;
               Central.main.initButton(this["panel"]["academyBtn"],this.goAcademy,ButtonData.ACADEMY);
               break;
            case "Extreme":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_PREM;
               if(this.blArr.length == 0 && this.seArr.length == 0)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[12] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
               break;
            case "Secret1":
            case "Secret2":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_SECRET_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_SECRET_PREM;
               if(this.blArr.length == 0 && this.seArr.length == 0)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[12] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
               break;
            case "Senjutsu":
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_SENJUTSU_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_SENJUTSU_PREM;
               if(this.systemSenjutsu <= 1)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[25] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
               break;
            default:
               _loc2_["freeuserMc"].gotoAndStop("jutsu");
               _loc2_["freeuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_FREE;
               _loc2_["emblemuserMc"].gotoAndStop("jutsu");
               _loc2_["emblemuserMc"]["extremeTxt"].text = this.PRICER_RESET_EXTREME_PREM;
               if(this.blArr.length == 0 && this.seArr.length == 0)
               {
                  Central.main.disableButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
                  _loc2_["btnResetSkill"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc2_["btnResetSkill"],String("<font size=\'16\'>" + this.langArr[12] + "</font>"));
                  break;
               }
               Central.main.initButton(_loc2_["btnResetSkill"],this.showConfirm,ButtonData.RESET_JUTSU);
               _loc2_["btnResetSkill"].filters = null;
         }
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1453),"ResetSkill");
      }
      
      private function showUpgradePage_Academy(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1450),"Academy");
      }
      
      public function updateSenjutsuTypeIcon(param1:MovieClip = null) : void
      {
         switch(this.selectSkillType)
         {
            case "Senjutsu":
               if(this.systemSenjutsu > 1)
               {
                  param1["senjutsu"].gotoAndStop(this.senjutsuBtn[this.currentSenjutsu]);
                  break;
               }
               if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 8 && Central.main.getMainChar().getLevel() >= 80)
               {
                  param1["senjutsu"].gotoAndStop(this.senjutsuBtn[0]);
                  Central.main.initButton(param1["senjutsu"]["learn"],this.goSenjutsu,null);
                  param1["senjutsu"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  break;
               }
               param1["senjutsu"].gotoAndStop(this.senjutsuBtn[1]);
               Central.main.showDynamicTooltip(param1["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[13] + "</font>"));
         }
      }
      
      public function updateTalentTypeIcon(param1:MovieClip = null) : void
      {
         var _loc2_:int = 0;
         switch(this.selectSkillType)
         {
            case "Extreme":
               if(this.blArr.length > 0)
               {
                  _loc2_ = int(this.blArr[0]);
                  param1["talent"].gotoAndStop(this.talentBtn[_loc2_ + 3]);
                  break;
               }
               if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4 && Central.main.getMainChar().getLevel() >= 40)
               {
                  param1["talent"].gotoAndStop(this.talentBtn[0]);
                  Central.main.initButton(param1["talent"]["learn"],this.goTelent,null);
                  param1["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  break;
               }
               param1["talent"].gotoAndStop(this.talentBtn[2]);
               Central.main.showDynamicTooltip(param1["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[10] + "</font>"));
               break;
            case "Secret1":
               if(this.seArr.length > 0)
               {
                  _loc2_ = int(this.seArr[0]);
                  param1["talent"].gotoAndStop(this.talentBtn[_loc2_ + 3]);
                  break;
               }
               if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4 && Central.main.getMainChar().getLevel() >= 50)
               {
                  param1["talent"].gotoAndStop(this.talentBtn[1]);
                  Central.main.initButton(param1["talent"]["learn"],this.goTelent,null);
                  param1["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  break;
               }
               param1["talent"].gotoAndStop(this.talentBtn[3]);
               Central.main.showDynamicTooltip(param1["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[11] + "</font>"));
               break;
            case "Secret2":
               if(this.seArr.length == 2)
               {
                  _loc2_ = int(this.seArr[1]);
                  param1["talent"].gotoAndStop(this.talentBtn[_loc2_ + 3]);
                  break;
               }
               if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6 && Central.main.getMainChar().getLevel() >= 60)
               {
                  param1["talent"].gotoAndStop(this.talentBtn[1]);
                  Central.main.initButton(param1["talent"]["learn"],this.goTelent,null);
                  param1["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  break;
               }
               param1["talent"].gotoAndStop(this.talentBtn[3]);
               Central.main.showDynamicTooltip(param1["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
               break;
            default:
               param1["talent"].gotoAndStop("extremeTalent");
         }
      }
      
      private function goSenjutsu(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("Panel_2014_Sage_Profile");
      }
      
      private function goTelent(param1:MouseEvent) : *
      {
         this.hide();
         Central.panel.getInstance().show("bloodline_shop");
      }
      
      private function goAcademy(param1:MouseEvent) : *
      {
         this.hide();
         Central.panel.getInstance().show("academy");
      }
      
      public function updateTalentTypeIconMC(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:uint = 0;
         if(this.selectSkillType == "Skill")
         {
            _loc6_ = 0;
            while(_loc6_ < 3)
            {
               param1["skill_" + (_loc6_ + 1)]["talent"].visible = false;
               param1["skill_" + (_loc6_ + 1)]["senjutsu"].visible = false;
               param1["arrow" + (_loc6_ + 1)].visible = false;
               _loc6_++;
            }
            _loc3_ = 0;
            _loc6_ = 0;
            while(_loc6_ < ALL_NINJUTSU_TYPES.length)
            {
               if(Central.main.getMainChar().hasSkillType(ALL_NINJUTSU_TYPES[_loc6_]))
               {
                  if(_loc3_ <= 3)
                  {
                     param1["skill_" + (_loc3_ + 1)]["skill"].gotoAndStop(ALL_NINJUTSU_TYPES[_loc6_]);
                     MovieClipButton.enableButton(param1["skill_" + (_loc3_ + 1)]);
                     param1["skill_" + (_loc3_ + 1)].addEventListener(MouseEvent.CLICK,this.goUpdateSkillInfo);
                     param1["skill_" + (_loc3_ + 1)].ninjutsuType = ALL_NINJUTSU_TYPES[_loc6_];
                     param1["arrow" + (_loc3_ + 1)].visible = true;
                     _loc3_++;
                  }
               }
               _loc6_++;
            }
            switch(_loc3_)
            {
               case 0:
                  param1["skill_1"]["skill"].gotoAndStop("idle");
                  MovieClipButton.enableButton(param1["skill_1"]);
                  param1["skill_1"].addEventListener(MouseEvent.CLICK,this.goAcademy);
                  param1["skill_1"]["skill"]["learn"].gotoAndStop(1);
                  param1["skill_1"]["skill"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               case 1:
                  param1["skill_2"]["skill"].gotoAndStop("idle");
                  MovieClipButton.enableButton(param1["skill_2"]);
                  param1["skill_2"].addEventListener(MouseEvent.CLICK,this.goAcademy);
                  param1["skill_2"]["skill"]["learn"].gotoAndStop(1);
                  param1["skill_2"]["skill"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               case 2:
                  param1["skill_3"]["skill"].gotoAndStop("idle");
                  MovieClipButton.enableButton(param1["skill_3"]);
                  param1["skill_3"]["skill"]["learn"].gotoAndStop(1);
                  param1["skill_3"]["skill"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                  {
                     param1["skill_3"].addEventListener(MouseEvent.CLICK,this.goAcademy);
                     break;
                  }
                  param1["skill_3"].addEventListener(MouseEvent.CLICK,this.showUpgradePage_Academy);
                  break;
               case 3:
                  break;
               default:
                  _loc6_ = 0;
                  while(_loc6_ < 3)
                  {
                     param1["skill_" + (_loc6_ + 1)]["skill"].gotoAndStop("idle");
                     MovieClipButton.enableButton(param1["skill_" + (_loc6_ + 1)]);
                     param1["skill_" + (_loc6_ + 1)].addEventListener(MouseEvent.CLICK,this.goAcademy);
                     param1["skill_" + (_loc6_ + 1)]["skill"]["learn"].gotoAndStop(1);
                     param1["skill_" + (_loc6_ + 1)]["skill"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                     _loc6_++;
                  }
            }
         }
         else if(this.selectSkillType == "Senjutsu")
         {
            _loc4_ = 0;
            _loc6_ = 0;
            while(_loc6_ < 3)
            {
               param1["skill_" + (_loc6_ + 1)].visible = false;
               param1["skill_" + (_loc6_ + 1)]["skill"].visible = false;
               param1["skill_" + (_loc6_ + 1)]["talent"].visible = false;
               param1["skill_" + (_loc6_ + 1)]["senjutsu"].visible = false;
               param1["arrow" + (_loc6_ + 1)].visible = false;
               _loc6_++;
            }
            param1["skill_1"]["senjutsu"].visible = true;
            param1["skill_1"].visible = true;
            if(this.systemSenjutsu > 1)
            {
               param1["arrow1"].visible = true;
               _loc4_ = this.systemSenjutsu;
               param1["skill_1"]["senjutsu"].gotoAndStop(this.senjutsuBtn[_loc4_]);
               MovieClipButton.enableButton(param1["skill_1"]);
               param1["skill_1"].addEventListener(MouseEvent.CLICK,this.goUpdateSenjutsuInfo);
               if(Central.main.SENJUTSU_DATA["senjutsu" + this.systemSenjutsu])
               {
                  Central.main.showDynamicTooltip(param1["skill_1"]["senjutsu"],String("<font size=\'16\'>" + Central.main.SENJUTSU_DATA["senjutsu" + this.systemSenjutsu].name + "</font>"));
               }
            }
            else if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 8 && Central.main.getMainChar().getLevel() >= 80)
            {
               param1["skill_1"]["senjutsu"].gotoAndStop(this.senjutsuBtn[0]);
               Central.main.initButton(param1["skill_1"]["senjutsu"]["learn"],this.goSenjutsu,null);
               param1["skill_1"]["senjutsu"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(param1["skill_1"]["senjutsu"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
            }
            else
            {
               param1["skill_1"]["senjutsu"].gotoAndStop(this.senjutsuBtn[2]);
               Central.main.showDynamicTooltip(param1["skill_1"]["senjutsu"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[13] + "</font>"));
            }
         }
         else
         {
            _loc5_ = 0;
            _loc6_ = 0;
            while(_loc6_ < 3)
            {
               param1["skill_" + (_loc6_ + 1)]["skill"].visible = false;
               param1["skill_" + (_loc6_ + 1)]["senjutsu"].visible = false;
               param1["arrow" + (_loc6_ + 1)].visible = false;
               _loc6_++;
            }
            if(this.blArr.length > 0)
            {
               param1["arrow1"].visible = true;
               _loc5_ = int(this.blArr[0]);
               param1["skill_1"]["talent"].gotoAndStop(this.talentBtn[_loc5_ + 3]);
               MovieClipButton.enableButton(param1["skill_1"]);
               param1["skill_1"].addEventListener(MouseEvent.CLICK,this.goUpdateTalentInfo);
               _loc2_ = 0;
               while(_loc2_ < this.BloodlineData_Arr.length)
               {
                  if(this.BloodlineData_Arr[_loc2_].id == "bloodline" + _loc5_)
                  {
                     Central.main.showDynamicTooltip(param1["skill_1"]["talent"],String("<font size=\'16\'>" + this.BloodlineData_Arr[_loc2_].name + "</font>"));
                  }
                  _loc2_++;
               }
            }
            else if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4 && Central.main.getMainChar().getLevel() >= 40)
            {
               param1["skill_1"]["talent"].gotoAndStop(this.talentBtn[0]);
               Central.main.initButton(param1["skill_1"]["talent"]["learn"],this.goTelent,null);
               param1["skill_1"]["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
               Central.main.showDynamicTooltip(param1["skill_1"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
            }
            else
            {
               param1["skill_1"]["talent"].gotoAndStop(this.talentBtn[2]);
               Central.main.showDynamicTooltip(param1["skill_1"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[10] + "</font>"));
            }
            if(this.seArr.length == 0)
            {
               if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6 && Central.main.getMainChar().getLevel() >= 60)
               {
                  param1["skill_2"]["talent"].gotoAndStop(this.talentBtn[1]);
                  Central.main.initButton(param1["skill_2"]["talent"]["learn"],this.goTelent,null);
                  param1["skill_2"]["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  Central.main.showDynamicTooltip(param1["skill_2"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
                  param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[1]);
                  Central.main.initButton(param1["skill_3"]["talent"]["learn"],this.goTelent,null);
                  param1["skill_3"]["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
               }
               else if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4 && Central.main.getMainChar().getLevel() >= 50)
               {
                  param1["skill_2"]["talent"].gotoAndStop(this.talentBtn[1]);
                  Central.main.initButton(param1["skill_2"]["talent"]["learn"],this.goTelent,null);
                  param1["skill_2"]["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  Central.main.showDynamicTooltip(param1["skill_2"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
                  param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[3]);
                  Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
               }
               else
               {
                  param1["skill_2"]["talent"].gotoAndStop(this.talentBtn[3]);
                  Central.main.showDynamicTooltip(param1["skill_2"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[11] + "</font>"));
                  param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[3]);
                  Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
               }
            }
            else if(this.seArr.length == 1)
            {
               param1["arrow2"].visible = true;
               _loc5_ = int(this.seArr[0]);
               param1["skill_2"]["talent"].gotoAndStop(this.talentBtn[_loc5_ + 3]);
               MovieClipButton.enableButton(param1["skill_2"]);
               param1["skill_2"].addEventListener(MouseEvent.CLICK,this.goUpdateTalentInfo);
               _loc2_ = 0;
               while(_loc2_ < this.BloodlineData_Arr.length)
               {
                  if(this.BloodlineData_Arr[_loc2_].id == "bloodline" + _loc5_)
                  {
                     Central.main.showDynamicTooltip(param1["skill_2"]["talent"],String("<font size=\'16\'>" + this.BloodlineData_Arr[_loc2_].name + "</font>"));
                  }
                  _loc2_++;
               }
               if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6 && Central.main.getMainChar().getLevel() >= 60)
               {
                  param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[1]);
                  Central.main.initButton(param1["skill_3"]["talent"]["learn"],this.goTelent,null);
                  param1["skill_3"]["talent"]["learn"]["learnIcon"].text = Central.main.langLib.get(1584);
                  Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[9] + "</font>"));
               }
               else if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4 && Central.main.getMainChar().getLevel() >= 50)
               {
                  param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[3]);
                  Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
               }
            }
            else if(this.seArr.length == 2)
            {
               param1["arrow2"].visible = true;
               param1["arrow3"].visible = true;
               _loc5_ = int(this.seArr[0]);
               param1["skill_2"]["talent"].gotoAndStop(this.talentBtn[_loc5_ + 3]);
               MovieClipButton.enableButton(param1["skill_2"]);
               param1["skill_2"].addEventListener(MouseEvent.CLICK,this.goUpdateTalentInfo);
               _loc2_ = 0;
               while(_loc2_ < this.BloodlineData_Arr.length)
               {
                  if(this.BloodlineData_Arr[_loc2_].id == "bloodline" + _loc5_)
                  {
                     Central.main.showDynamicTooltip(param1["skill_2"]["talent"],String("<font size=\'16\'>" + this.BloodlineData_Arr[_loc2_].name + "</font>"));
                  }
                  _loc2_++;
               }
               _loc5_ = int(this.seArr[1]);
               param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[_loc5_ + 3]);
               MovieClipButton.enableButton(param1["skill_3"]);
               param1["skill_3"].addEventListener(MouseEvent.CLICK,this.goUpdateTalentInfo);
               _loc2_ = 0;
               while(_loc2_ < this.BloodlineData_Arr.length)
               {
                  if(this.BloodlineData_Arr[_loc2_].id == "bloodline" + _loc5_)
                  {
                     Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + this.BloodlineData_Arr[_loc2_].name + "</font>"));
                  }
                  _loc2_++;
               }
            }
            else
            {
               param1["skill_2"]["talent"].gotoAndStop(this.talentBtn[3]);
               Central.main.showDynamicTooltip(param1["skill_2"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[11] + "</font>"));
               param1["skill_3"]["talent"].gotoAndStop(this.talentBtn[3]);
               Central.main.showDynamicTooltip(param1["skill_3"]["talent"],String("<font size=\'16\'>" + Central.main.langLib.get(1579)[12] + "</font>"));
            }
         }
      }
      
      private function goUpdateSkillInfo(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = MovieClip(param1.currentTarget);
         var _loc5_:MovieClip = this["panel"]["ResetTypeMc"]["resetTypeIcon"];
         var _loc6_:Boolean = true;
         var _loc7_:int = int(this.selectedSkillButton.indexOf(_loc4_));
         if(_loc7_ >= 0)
         {
            _loc4_.filters = null;
            this.selectedSkillButton.splice(_loc7_,1);
         }
         else
         {
            _loc4_.filters = [this.yellowFilter];
            this.selectedSkillButton.push(_loc4_);
         }
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            if(_loc5_["btnLearnSkill" + (_loc2_ + 1)].currentLabel == _loc4_.ninjutsuType)
            {
               _loc5_["btnLearnSkill" + (_loc2_ + 1)].gotoAndStop("unlearn");
               _loc3_ = int(this.selectedElement.indexOf(_loc4_.ninjutsuType));
               if(_loc3_ >= 0)
               {
                  this.selectedElement.splice(_loc3_,1);
               }
               _loc6_ = false;
               break;
            }
            _loc2_++;
         }
         if(_loc6_)
         {
            _loc2_ = 0;
            while(_loc2_ < 3)
            {
               if(_loc5_["btnLearnSkill" + (_loc2_ + 1)].currentLabel == "unlearn")
               {
                  _loc5_["btnLearnSkill" + (_loc2_ + 1)].gotoAndStop(_loc4_.ninjutsuType);
                  this.selectedElement.push(_loc4_.ninjutsuType);
                  break;
               }
               _loc2_++;
            }
         }
      }
      
      private function goUpdateSenjutsuInfo(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = MovieClip(param1.currentTarget);
         var _loc4_:MovieClip = this["panel"]["ResetTypeMc"];
         var _loc5_:MovieClip = this["panel"]["secretMc"];
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc5_["arrow" + (_loc2_ + 1)].visible = false;
            _loc2_++;
         }
         if(this.selectedSkillTypeButton != null)
         {
            this.selectedSkillTypeButton.filters = null;
            MovieClipButton.enableButton(this.selectedSkillTypeButton);
            this.selectedSkillTypeButton.addEventListener(MouseEvent.CLICK,this.goUpdateSenjutsuInfo);
            this.selectedSkillTypeButton.gotoAndStop(1);
         }
         MovieClipButton.disableButton(_loc3_);
         _loc3_.removeEventListener(MouseEvent.CLICK,this.goUpdateSenjutsuInfo);
         this.selectedSkillTypeButton = _loc3_;
         this.selectedSkillTypeButton.filters = [this.yellowFilter];
         this.selectedSkillTypeButton.gotoAndStop(1);
         this.currentSenjutsu = this.systemSenjutsu;
         switch(this.selectSkillType)
         {
            case "Senjutsu":
               switch(_loc3_.name)
               {
                  case "skill_1":
                     this.selectSkillType = "Senjutsu";
                     _loc4_.gotoAndPlay("switchLeft");
               }
         }
      }
      
      private function goUpdateTalentInfo(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = MovieClip(param1.currentTarget);
         var _loc4_:MovieClip = this["panel"]["ResetTypeMc"];
         var _loc5_:MovieClip = this["panel"]["secretMc"];
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc5_["arrow" + (_loc2_ + 1)].visible = false;
            _loc2_++;
         }
         if(this.selectedSkillTypeButton != null)
         {
            this.selectedSkillTypeButton.filters = null;
            MovieClipButton.enableButton(this.selectedSkillTypeButton);
            this.selectedSkillTypeButton.addEventListener(MouseEvent.CLICK,this.goUpdateTalentInfo);
            this.selectedSkillTypeButton.gotoAndStop(1);
         }
         MovieClipButton.disableButton(_loc3_);
         _loc3_.removeEventListener(MouseEvent.CLICK,this.goUpdateTalentInfo);
         this.selectedSkillTypeButton = _loc3_;
         this.selectedSkillTypeButton.filters = [this.yellowFilter];
         this.selectedSkillTypeButton.gotoAndStop(1);
         switch(this.selectSkillType)
         {
            case "Extreme":
               switch(_loc3_.name)
               {
                  case "skill_2":
                     this.selectSkillType = "Secret1";
                     _loc4_.gotoAndPlay("switchLeft");
                     break;
                  case "skill_3":
                     this.selectSkillType = "Secret2";
                     _loc4_.gotoAndPlay("switchRight");
               }
               break;
            case "Secret1":
               switch(_loc3_.name)
               {
                  case "skill_3":
                     this.selectSkillType = "Secret2";
                     _loc4_.gotoAndPlay("switchLeft");
                     break;
                  case "skill_1":
                     this.selectSkillType = "Extreme";
                     _loc4_.gotoAndPlay("switchRight");
               }
               break;
            case "Secret2":
               switch(_loc3_.name)
               {
                  case "skill_1":
                     this.selectSkillType = "Extreme";
                     _loc4_.gotoAndPlay("switchLeft");
                     break;
                  case "skill_2":
                     this.selectSkillType = "Secret1";
                     _loc4_.gotoAndPlay("switchRight");
               }
               break;
            default:
               switch(_loc3_.name)
               {
                  case "skill_1":
                     this.selectSkillType = "Extreme";
                     _loc4_.gotoAndPlay("switchLeft");
                     break;
                  case "skill_2":
                     this.selectSkillType = "Secret1";
                     _loc4_.gotoAndPlay("switchRight");
                     break;
                  case "skill_3":
                     this.selectSkillType = "Secret2";
                     _loc4_.gotoAndPlay("switchRight");
               }
         }
      }
      
      private function showConfirm(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         var _loc4_:String = null;
         var _loc5_:String = new String();
         switch(this.selectSkillType)
         {
            case "Skill":
               if(this.selectedElement.length <= 0)
               {
                  Central.main.showOk(String(this.langArr[21]),new Function());
                  return;
               }
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_SKILL_PREM)
                  {
                     this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                     return;
                  }
               }
               else if(this.skillItem < this.PRICER_RESET_SKILL_FREE)
               {
                  this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                  return;
               }
               _loc3_ = "";
               _loc2_ = 0;
               while(_loc2_ < this.selectedElement.length)
               {
                  if(_loc3_ == "")
                  {
                     _loc3_ = this.getSkillTypeName(this.selectedElement[_loc2_]);
                  }
                  else
                  {
                     _loc3_ = _loc3_ + "," + this.getSkillTypeName(this.selectedElement[_loc2_]);
                  }
                  _loc2_++;
               }
               _loc4_ = String(this.langArr[19]).replace("[valName]",_loc3_);
               _loc5_ = this.langArr[18] + "<br><p align=\'left\'><font color=\'#FF0000\'>" + _loc4_ + "</font>" + this.langArr[20] + Central.main.langLib.get(1411);
               break;
            case "Extreme":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_EXTREME_PREM)
                  {
                     this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                     return;
                  }
               }
               else if(this.skillItem < this.PRICER_RESET_EXTREME_FREE)
               {
                  this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                  return;
               }
               _loc5_ = this.langArr[13] + Central.main.langLib.get(1411);
               break;
            case "Secret1":
            case "Secret2":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_SECRET_PREM)
                  {
                     this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                     return;
                  }
               }
               else if(this.skillItem < this.PRICER_RESET_SECRET_FREE)
               {
                  this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                  return;
               }
               _loc5_ = this.langArr[13] + Central.main.langLib.get(1411);
               break;
            case "Senjutsu":
               if(this.currentSenjutsu <= 1)
               {
                  Central.main.showOk(String(this.langArr[17]),new Function());
                  return;
               }
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_SENJUTSU_PREM)
                  {
                     this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                     return;
                  }
               }
               else if(this.skillItem < this.PRICER_RESET_SENJUTSU_FREE)
               {
                  this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                  return;
               }
               _loc5_ = this.langArr[24] + Central.main.langLib.get(1411);
               break;
            default:
               Central.main.showOk(String(this.langArr[17]),new Function());
               return;
         }
         Central.main.showDeleteConfirmation(_loc5_,this.confirmResetSkill,new Function(),"resetSkill");
      }
      
      private function confirmResetSkill(param1:MouseEvent = null) : void
      {
         var _loc2_:int = 0;
         switch(this.selectSkillType)
         {
            case "Senjutsu":
               Central.main.amfClient.service("CharacterManagement.resetSkillSenjutsu",[Central.main.account.getAccountSessionKey()],this.callReset_cb);
               return;
            case "Extreme":
               this.select_type = "EXTREME";
               this.sub_type = this.blArr[0];
               break;
            case "Secret1":
               this.select_type = "SECRET";
               this.sub_type = this.seArr[0];
               break;
            case "Secret2":
               this.select_type = "SECRET";
               this.sub_type = this.seArr[1];
               break;
            case "Skill":
               this.select_type = "SKILL";
               this.sub_type = "";
               _loc2_ = 0;
               while(true)
               {
                  if(_loc2_ < this.selectedElement.length)
                  {
                     if(this.sub_type == "")
                     {
                        this.sub_type = this.selectedElement[_loc2_];
                     }
                     else
                     {
                        this.sub_type = this.sub_type + "," + this.selectedElement[_loc2_];
                     }
                     _loc2_++;
                     continue;
                  }
               }
         }
         var _loc3_:String = Central.main.getHash(this.select_type + this.sub_type);
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterManagement.resetSkillTalent",[Central.main.account.getAccountSessionKey(),this.select_type,this.sub_type,_loc3_],this.callReset_cb);
      }
      
      private function callReset_cb(param1:Object) : void
      {
         var tempBloodline:Array = null;
         var panel:MovieClip = null;
         var i:uint = 0;
         var skillDataArr:Array = null;
         var trainingSkill:Object = null;
         var skillArray:Array = null;
         var updatedSkillArray:Array = null;
         var trackPrice:int = 0;
         var tempSenjutsu:Array = null;
         var value:Object = null;
         var value3:Object = null;
         var response:Object = param1;
         Out.debug(this,"callReset_cb, response = " + GF.printObject(response));
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            tempBloodline = [];
            skillDataArr = [];
            trainingSkill = null;
            skillArray = [];
            updatedSkillArray = [];
            trackPrice = 0;
            tempSenjutsu = [];
            if(this.selectSkillType != "Skill")
            {
               if(this.selectSkillType == "Senjutsu")
               {
                  for each(value in Central.main.getMainChar().senjutsu)
                  {
                     if(value.senjutsu_id == "1")
                     {
                        tempSenjutsu.push(value);
                     }
                  }
                  Central.main.senjutsuSystem = 1;
                  Central.main.getMainChar().senjutsu = tempSenjutsu;
               }
               else
               {
                  for each(value3 in Central.main.getMainChar().bloodline)
                  {
                     Out.debug(this,"value3.skill_id--" + value3.skill_id + "::value3.bloodline_id--" + value3.bloodline_id + "::value3.level--" + value3.level);
                     if(value3.bloodline_id != this.sub_type)
                     {
                        tempBloodline.push(value3);
                     }
                  }
                  Central.main.getMainChar().bloodline = tempBloodline;
                  Central.main.getMainChar().updateData("bloodline",tempBloodline);
               }
            }
            switch(this.selectSkillType)
            {
               case "Extreme":
                  if(Account.getAccountType() == Account.PREMIUM)
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_EXTREME_PREM)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.ExtremeItemPrice * this.PRICER_RESET_EXTREME_PREM);
                  }
                  else
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_EXTREME_FREE)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.ExtremeItemPrice * this.PRICER_RESET_EXTREME_FREE);
                  }
                  break;
               case "Secret1":
               case "Secret2":
                  if(Account.getAccountType() == Account.PREMIUM)
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_SECRET_PREM)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.SecretItemPrice * this.PRICER_RESET_SECRET_PREM);
                  }
                  else
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_SECRET_FREE)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.SecretItemPrice * this.PRICER_RESET_SECRET_FREE);
                  }
                  break;
               case "Senjutsu":
                  if(Account.getAccountType() == Account.PREMIUM)
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_SENJUTSU_PREM)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.SecretItemPrice * this.PRICER_RESET_SENJUTSU_PREM);
                  }
                  else
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_SENJUTSU_FREE)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.SecretItemPrice * this.PRICER_RESET_SENJUTSU_FREE);
                  }
                  break;
               case "Skill":
                  if(Account.getAccountType() == Account.PREMIUM)
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_SKILL_PREM)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.SkillItemPrice * this.PRICER_RESET_SKILL_PREM);
                  }
                  else
                  {
                     i = 0;
                     while(i < this.PRICER_RESET_SKILL_FREE)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item505");
                        i++;
                     }
                     trackPrice = int(this.SkillItemPrice * this.PRICER_RESET_SKILL_FREE);
                  }
            }
            try
            {
               Central.main.tracking.generalTrack("Reset_Talent_and_Skill",trackPrice,this.sub_type,"",trackPrice);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_RESET :: " + err.message);
            }
            switch(this.frame)
            {
               case "Academy":
                  this.resetFn(this.sub_type,this.frame);
                  panel = Central.panel.getInstance().curPanel;
                  panel.reset_cb();
                  this.hide();
                  break;
               case "BloodlineProfile":
                  panel = Central.panel.getInstance().curPanel;
                  panel.reset_cb();
                  this.hide();
                  break;
               case "SkillProfile":
                  this.resetFn(this.sub_type,this.frame);
                  Central.main.updateMenu();
                  Central.main.mapMenu.gotoAndPlay(Timeline.SKILL);
                  this.hide();
                  break;
               case "MapmenuSkill":
                  this.resetFn(this.sub_type,this.frame);
                  Central.main.mapMenu.updateEquipmentListEssence();
                  this.hide();
                  break;
               case "MapmenuTalent":
                  Central.main.mapMenu.updateEquipmentListEssence();
                  this.hide();
                  break;
               case "BloodlineShop":
                  panel = Central.panel.getInstance().curPanel;
                  panel.reset_cb(this.select_type);
                  this.hide();
                  break;
               case "SenjutsuProfile":
                  panel = Central.panel.getInstance().curPanel;
                  panel.reset_cb();
                  this.hide();
                  break;
               case "SenjutsuShop":
                  panel = Central.panel.getInstance().curPanel;
                  panel.reset_cb();
                  this.hide();
            }
         }
      }
      
      public function onShowBuyItem(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideBuyItem);
         param1["titleTxt"].text = this.langArr[8];
         param1["qualityTxt"].text = this.langArr[9];
         param1["costTxt"].text = this.langArr[10];
         param1["prevBtn"].visible = false;
         param1["nextBtn"].visible = false;
         this.selectBuyItemType = this.selectSkillType;
         param1["itemMC"].gotoAndStop("normal");
      }
      
      public function hideBuyItem(param1:MouseEvent = null) : void
      {
         this["panel"]["popupBuyItemMc"].gotoAndPlay("exit");
      }
      
      public function updateBuyItemDisplay() : void
      {
         var _loc1_:MovieClip = this["panel"]["popupBuyItemMc"]["panel"];
         _loc1_["prevBtn"].visible = false;
         _loc1_["nextBtn"].visible = false;
         _loc1_["itemNameTxt"].text = this.langArr[15];
         _loc1_["itemMC"]["IconMc"]["itemMC"].gotoAndStop("jutsu");
         Central.main.showDynamicTooltip(_loc1_["itemMC"]["IconMc"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item505") + "</font>"));
         switch(this.selectSkillType)
         {
            case "Skill":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_SKILL_PREM)
                  {
                     this.token_num = this.PRICER_RESET_SKILL_PREM - this.skillItem;
                  }
                  else
                  {
                     this.token_num = 1;
                  }
                  _loc1_["numTxt"].text = this.token_num;
                  this.token_pay = this.SkillItemPrice * this.token_num;
                  _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
                  break;
               }
               if(this.skillItem < this.PRICER_RESET_SKILL_FREE)
               {
                  this.token_num = this.PRICER_RESET_SKILL_FREE - this.skillItem;
               }
               else
               {
                  this.token_num = 1;
               }
               _loc1_["numTxt"].text = this.token_num;
               this.token_pay = this.SkillItemPrice * this.token_num;
               _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
               break;
            case "Extreme":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_EXTREME_PREM)
                  {
                     this.token_num = this.PRICER_RESET_EXTREME_PREM - this.skillItem;
                  }
                  else
                  {
                     this.token_num = 1;
                  }
                  _loc1_["numTxt"].text = this.token_num;
                  this.token_pay = this.ExtremeItemPrice * this.token_num;
                  _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
                  break;
               }
               if(this.skillItem < this.PRICER_RESET_EXTREME_FREE)
               {
                  this.token_num = this.PRICER_RESET_EXTREME_FREE - this.skillItem;
               }
               else
               {
                  this.token_num = 1;
               }
               _loc1_["numTxt"].text = this.token_num;
               this.token_pay = this.ExtremeItemPrice * this.token_num;
               _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
               break;
            case "Secret1":
            case "Secret2":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_SECRET_PREM)
                  {
                     this.token_num = this.PRICER_RESET_SECRET_PREM - this.skillItem;
                  }
                  else
                  {
                     this.token_num = 1;
                  }
                  _loc1_["numTxt"].text = this.token_num;
                  this.token_pay = this.SecretItemPrice * this.token_num;
                  _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
                  break;
               }
               if(this.skillItem < this.PRICER_RESET_SECRET_FREE)
               {
                  this.token_num = this.PRICER_RESET_SECRET_FREE - this.skillItem;
               }
               else
               {
                  this.token_num = 1;
               }
               _loc1_["numTxt"].text = this.token_num;
               this.token_pay = this.SecretItemPrice * this.token_num;
               _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
               break;
            case "Senjutsu":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(this.skillItem < this.PRICER_RESET_SENJUTSU_PREM)
                  {
                     this.token_num = this.PRICER_RESET_SENJUTSU_PREM - this.skillItem;
                  }
                  else
                  {
                     this.token_num = 1;
                  }
                  _loc1_["numTxt"].text = this.token_num;
                  this.token_pay = this.SecretItemPrice * this.token_num;
                  _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
                  break;
               }
               if(this.skillItem < this.PRICER_RESET_SENJUTSU_FREE)
               {
                  this.token_num = this.PRICER_RESET_SENJUTSU_FREE - this.skillItem;
               }
               else
               {
                  this.token_num = 1;
               }
               _loc1_["numTxt"].text = this.token_num;
               this.token_pay = this.SecretItemPrice * this.token_num;
               _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
               break;
            default:
               this.token_num = 1;
               _loc1_["numTxt"].text = this.token_num;
               this.token_pay = this.SkillItemPrice * this.token_num;
               _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
         }
         _loc1_["btnPrev"].addEventListener(MouseEvent.CLICK,this.decBadge);
         _loc1_["btnNext"].addEventListener(MouseEvent.CLICK,this.incBadge);
         Central.main.initButton(_loc1_["buyBtn"],this.gotoConfirmBuyItem,ButtonData.BUY);
      }
      
      private function changeItemType(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["panel"]["popupBuyItemMc"]["panel"];
         switch(this.selectBuyItemType)
         {
            case "Skill":
               this.selectBuyItemType = "Extreme";
               _loc2_["itemMC"].gotoAndPlay("switchLeft");
               break;
            case "Extreme":
               switch(param1.currentTarget.name)
               {
                  case "prevBtn":
                     this.selectBuyItemType = "Skill";
                     _loc2_["itemMC"].gotoAndPlay("switchRight");
                     break;
                  case "nextBtn":
                     this.selectBuyItemType = "Secret1";
                     _loc2_["itemMC"].gotoAndPlay("switchLeft");
               }
               break;
            case "Secret1":
            case "Secret2":
               this.selectBuyItemType = "Extreme";
               _loc2_["itemMC"].gotoAndPlay("switchRight");
         }
      }
      
      private function decBadge(param1:MouseEvent = null) : void
      {
         if(this.token_num > 1)
         {
            --this.token_num;
         }
         this.updateBuyItemDetail();
      }
      
      private function incBadge(param1:MouseEvent = null) : void
      {
         if(this.token_num < this.limitedBuyNum)
         {
            ++this.token_num;
         }
         this.updateBuyItemDetail();
      }
      
      private function updateBuyItemDetail() : void
      {
         var _loc1_:MovieClip = this["panel"]["popupBuyItemMc"]["panel"];
         _loc1_["numTxt"].text = this.token_num;
         switch(this.selectBuyItemType)
         {
            case "Skill":
               this.token_pay = this.SkillItemPrice * this.token_num;
               break;
            case "Extreme":
               this.token_pay = this.ExtremeItemPrice * this.token_num;
               break;
            case "Secret1":
            case "Secret2":
               this.token_pay = this.SecretItemPrice * this.token_num;
               break;
            default:
               this.token_pay = this.SkillItemPrice * this.token_num;
         }
         _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
      }
      
      private function gotoConfirmBuyItem(param1:MouseEvent = null) : void
      {
         var _loc2_:String = new String();
         _loc2_ = String(this.langArr[14]).replace("[token]",String(this.token_pay));
         if(Account.getAccountBalance() < this.token_pay)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + this.token_num > Data.INV_SPACE_ESSENCE)
         {
            Central.main.showInfo(Central.main.langLib.get(1679)[12]);
         }
         else
         {
            Central.main.showPayTokenConfirm(_loc2_,this.token_pay,this.confirmBuyItem);
         }
      }
      
      private function confirmBuyItem() : void
      {
         Central.main.showAmfLoading();
         this.selectedItem = "item505";
         Central.main.amfClient.service("CharacterDAO.buyItem",[Account.getAccountSessionKey(),String(this.selectedItem),this.token_num],this.buyItemResponse);
      }
      
      private function buyItemResponse(param1:Object) : void
      {
         var i:int = 0;
         var response:Object = param1;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            i = 0;
            while(i < this.token_num)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(this.selectedItem));
               i++;
            }
            Account.balance = Account.getAccountBalance() - this.token_pay;
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.token_pay,this.selectedItem,"",this.token_pay);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_SALE >> " + err.message);
            }
            this.hideBuyItem();
            this.updateInventory();
            this.updateGoldDisplay();
            if(this.frame == "MapmenuTalent" || this.frame == "MapmenuSkill")
            {
               Central.main.mapMenu.updateEquipmentListEssence();
            }
         }
      }
      
      private function updateInventory() : void
      {
         var _loc1_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         this.extremeItem = 0;
         this.secretItem = 0;
         this.skillItem = 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(_loc1_[_loc2_] == "item505")
            {
               ++this.skillItem;
            }
            _loc2_++;
         }
         this["panel"]["essenceSkillTxt"].text = this.skillItem;
      }
      
      private function updateGoldDisplay() : void
      {
         this["panel"]["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function resetFn(param1:String, param2:String) : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 0;
         var _loc5_:Array = Central.main.SKILL_DATA_ARR;
         var _loc6_:Object = Central.main.getMainChar().trainingSkill;
         var _loc7_:Array = param1.split(",");
         var _loc8_:String = "";
         var _loc9_:String = "";
         var _loc10_:String = "";
         switch(_loc7_.length)
         {
            case 3:
               _loc10_ = _loc7_[2];
            case 2:
               _loc9_ = _loc7_[1];
            case 1:
               _loc8_ = _loc7_[0];
         }
         var _loc11_:Array = Central.main.getMainChar().getSkillListArr();
         var _loc12_:Array = [];
         _loc4_ = 0;
         while(_loc4_ < _loc11_.length)
         {
            if(!(Central.main.SKILL_DATA[_loc11_[_loc4_]].type == _loc8_ || Central.main.SKILL_DATA[_loc11_[_loc4_]].type == _loc9_ || Central.main.SKILL_DATA[_loc11_[_loc4_]].type == _loc10_))
            {
               _loc12_.push(_loc11_[_loc4_]);
            }
            _loc4_++;
         }
         Central.main.getMainChar().setSkillList(_loc12_);
         _loc4_ = 0;
         while(_loc4_ < _loc5_.length)
         {
            if((_loc5_[_loc4_].type == _loc8_ || _loc5_[_loc4_].type == _loc9_ || _loc5_[_loc4_].type == _loc10_) && _loc5_[_loc4_].type != "taijutsu" && _loc5_[_loc4_].type != "genjutsu" && Boolean(Central.main.getMainChar().hasSkill(_loc5_[_loc4_].id)))
            {
               Central.main.getMainChar().resetSkill(_loc5_[_loc4_].id);
            }
            _loc4_++;
         }
         if(Central.main.getMainChar().trainingSkill != null)
         {
            if(Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id].type == _loc8_ || Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id].type == _loc9_ || Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id].type == _loc10_)
            {
               Central.main.getMainChar().trainingSkill = null;
               if(param2 == "Academy")
               {
                  _loc3_ = Central.panel.getInstance().curPanel;
                  _loc3_["progressMc"].visible = false;
               }
            }
         }
         if(Central.main.getMainChar().trainingFdSkill != null)
         {
            if(Central.main.getMainChar().trainingFdSkill.skillType == _loc8_ || Central.main.getMainChar().trainingFdSkill.skillType == _loc9_ || Central.main.getMainChar().trainingFdSkill.skillType == _loc10_)
            {
               Central.main.getMainChar().trainingFdSkill = null;
            }
         }
      }
      
      private function getSkillTypeName(param1:String) : String
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < ALL_NINJUTSU_TYPES.length)
         {
            if(ALL_NINJUTSU_TYPES[_loc2_] == param1)
            {
               return Central.main.langLib.btnTxt(this.SKILL_TYPE_BUTTON_NAME_ARR[_loc2_]);
            }
            _loc2_++;
         }
         return null;
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame15() : *
      {
         this.stop();
      }
      
      internal function frame31() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

