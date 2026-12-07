package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.SenjutsuData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class SenjutsuProfile extends MovieClip
   {
      
      private static const TIME_LINE:Object = {
         "TOAD":"toad",
         "SNAKE":"snake",
         "OTHER":"other",
         "UPGRADE":"upgrade",
         "INSTALL_TOAD_SNAKE":"install_toad_snake",
         "GETSS":"GetSs"
      };
      
      private static var skillTreeObj:Object = {
         "toadSkillLine":["3001","3002","3003","3004","3005","3006","3007","3008","3009","3010"],
         "maximumToadSkill":10,
         "snakeSkillLine":["3101","3102","3103","3104","3105","3106","3107","3108","3109","3110"],
         "maximumSnakeSkill":10
      };
      
      public var learnedSenjutsu_6:MovieClip;
      
      public var tagBackgroundMc:MovieClip;
      
      public var arrowMc_10:MovieClip;
      
      public var shareBox:MovieClip;
      
      public var learnedSenjutsu_7:MovieClip;
      
      public var txtLearnedDesc:TextField;
      
      public var learnedSenjutsu_4:MovieClip;
      
      public var pageTxt:TextField;
      
      public var btnPrevPage:SimpleButton;
      
      public var btnHelp:SimpleButton;
      
      public var learnedSenjutsu_5:MovieClip;
      
      public var txtSkillDesc:TextField;
      
      public var learnedSenjutsu_2:MovieClip;
      
      public var btnNextPage:SimpleButton;
      
      public var skill_0:MovieClip;
      
      public var txtRequestDesc:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var learnedSenjutsu_3:MovieClip;
      
      public var skill_1:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var noClanMc:MovieClip;
      
      public var learnedSenjutsu_0:MovieClip;
      
      public var btnClearSkill_6:SimpleButton;
      
      public var skill_2:MovieClip;
      
      public var btnLearnPad:MovieClip;
      
      public var txtToken:TextField;
      
      public var learnedSenjutsu_1:MovieClip;
      
      public var btnClearSkill_7:SimpleButton;
      
      public var skill_3:MovieClip;
      
      public var confirmBox:MovieClip;
      
      public var btnClearSkill_4:SimpleButton;
      
      public var tagOther:MovieClip;
      
      public var lbl_BLSkillName:TextField;
      
      public var skill_4:MovieClip;
      
      public var toadType:MovieClip;
      
      public var btnClearSkill_5:SimpleButton;
      
      public var skill_5:MovieClip;
      
      public var btnClearSkill_2:SimpleButton;
      
      public var holder:MovieClip;
      
      public var resetHolder:MovieClip;
      
      public var skill_6:MovieClip;
      
      public var txtTypeDesc:TextField;
      
      public var btnReset:MovieClip;
      
      public var txtTitle:TextField;
      
      public var btnClearSkill_3:SimpleButton;
      
      public var tagToad:MovieClip;
      
      public var skill_7:MovieClip;
      
      public var txtRequest:TextField;
      
      public var btnClearSkill_0:SimpleButton;
      
      public var skill_8:MovieClip;
      
      public var txtTypeName:TextField;
      
      public var btnToad:MovieClip;
      
      public var btnClearSkill_1:SimpleButton;
      
      public var tagSnake:MovieClip;
      
      public var skill_9:MovieClip;
      
      public var snakeType:MovieClip;
      
      public var btnSnake:MovieClip;
      
      public var txtSkillName:TextField;
      
      public var txtSs:TextField;
      
      public var popupPillFullMc:MovieClip;
      
      private var connectingAmf:Boolean = false;
      
      private var needSave:Boolean = false;
      
      private var learnType:String = "";
      
      private var confirmBoxLabel:String = "";
      
      private var langArr:Array = Central.main.langLib.get(1864);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      internal var getMainChar:* = Central.main.getMainChar();
      
      private var char_LV:int = Central.main.getMainChar().getLevel();
      
      internal var SenjutsuData_Arr:Object = {};
      
      internal var SenjutsuSkill_Arr:Object = {};
      
      internal var char_arr:Object = {};
      
      private var current_tag_senjutsu_list:Array = [];
      
      private const TOTAL_PACKAGE:uint = 4;
      
      private const packageArr:Array = ["p1","p2","p3","p4"];
      
      private const packageTokenArr:Array = ["20","100","200","400"];
      
      private const packageDisplaySSArr:Array = ["10","50 + 5","100 + 20","200 + 50"];
      
      private const packageSSArr:Array = ["10","55","120","250"];
      
      private const ssbylvArr:Array = ["5","10","25","50","100","200","300","450","600","800"];
      
      private var SSPackage:uint = 0;
      
      private var tokenPackage:uint = 0;
      
      private const SENJUTSU_SKILLID_RANGE_TOAD:Array = [3001,3010];
      
      private const SENJUTSU_SKILLID_RANGE_SNAKE:Array = [3101,3110];
      
      private const SENJUTSU_SKILLID_RANGE_OTHER:Array = [3500,3999];
      
      private const LEARN_TOAD_MODE_GOLD:int = 2000000;
      
      private const LEARN_SNAKE_MODE_GOLD:int = 2000000;
      
      private var learn_mode_payment:int = 0;
      
      private const SENJUTSU_TAG_OTHER:String = "tagOther";
      
      private const SENJUTSU_TAG_SNAKE:String = "tagSnake";
      
      private const SENJUTSU_TAG_TOAD:String = "tagToad";
      
      private const SAGE_MODE_TOAD:String = "toad_type";
      
      private const SAGE_MODE_SNAKE:String = "snake_type";
      
      private const SENJUTSU_DISPLAY_PER_PAGE:int = 8;
      
      private var senjutsu_tag_list:Array = [];
      
      private var senjutsu_tag_background_list:Array = [];
      
      private var current_tag_id:int = 0;
      
      private var current_skillList_index:int = 1;
      
      private var current_skillList_maxIndex:int = 0;
      
      private var char_equipped_senjutsu:Array = [];
      
      public function SenjutsuProfile()
      {
         addFrameScript(0,this.frame1,9,this.frame10,14,this.frame15,19,this.frame20,24,this.frame25);
         super();
      }
      
      public function show(param1:String = null) : void
      {
         if(param1 != null)
         {
            this.gotoAndStop(param1);
         }
         else
         {
            this.gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShow() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:MovieClip = this;
         _loc4_["btnHelp"].addEventListener(MouseEvent.CLICK,this.onClickHelp);
         _loc4_["btnClose"].addEventListener(MouseEvent.CLICK,this.onClickClose);
         Central.main.initButton(_loc4_["btnToad"],this.onClickToad,this.langArr[2]);
         Central.main.initButton(_loc4_["btnSnake"],this.onClickSnake,this.langArr[3]);
         _loc4_["txtTitle"].text = this.langArr[0];
         this.char_arr = {};
         this.SenjutsuData_Arr = {};
         this.SenjutsuSkill_Arr = {};
         for each(_loc1_ in Central.main.SENJUTSU_DATA)
         {
            this.SenjutsuData_Arr[_loc1_.id] = _loc1_;
         }
         for each(_loc2_ in Central.main.SENJUTSU_SKILL_DATA)
         {
            this.SenjutsuSkill_Arr["senjutsu_" + _loc2_.skill_id] = _loc2_;
         }
         for each(_loc3_ in Central.main.getMainChar().senjutsu)
         {
            this.char_arr[_loc3_.skill_id] = _loc3_;
         }
      }
      
      public function showLocalOk(param1:String) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
         this.stop();
         this["confirmBox"]["displayTxt"].text = param1;
         this["confirmBox"]["yesBtn"].visible = false;
         this["confirmBox"]["noBtn"].visible = false;
         this["confirmBox"]["okBtn"].visible = true;
         this["confirmBox"]["okBtn"].addEventListener(MouseEvent.CLICK,this.onClickConfirmIdle);
      }
      
      public function initSenjutsuTreePage() : void
      {
         var _loc1_:MovieClip = this;
         var _loc2_:Object = {};
         _loc1_["btnHelp"].addEventListener(MouseEvent.CLICK,this.onClickHelp);
         _loc1_["btnClose"].addEventListener(MouseEvent.CLICK,this.onClickClose);
         _loc1_["txtSs"].text = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS);
         _loc1_["txtToken"].text = Account.getAccountBalance();
         if(Central.main.senjutsuSystem > 1)
         {
            _loc1_["btnReset"].visible = true;
            Central.main.initButton(_loc1_["btnReset"],this.onClickReset,ButtonData.RESET_JUTSU);
         }
         else
         {
            _loc1_["btnReset"].visible = false;
         }
         switch(_loc1_.currentFrameLabel)
         {
            case TIME_LINE.TOAD:
               _loc2_ = Central.main.SENJUTSU_DATA["senjutsu2"];
               _loc1_["txtTypeName"].text = _loc2_.name;
               _loc1_["txtTypeDesc"].text = _loc2_.description;
               _loc1_["txtRequest"].text = Central.main.langLib.titleTxt(TitleData.REQUIREMENT);
               _loc1_["txtRequestDesc"].text = this.langArr[7].replace("[valgold]",this.LEARN_TOAD_MODE_GOLD);
               if(Central.main.senjutsuSystem > 1)
               {
                  _loc1_["txtLearnedDesc"].text = this.langArr[6];
                  _loc1_["btnLearnPad"].visible = true;
                  _loc1_["btnToad"].visible = false;
                  Central.main.disableButton(_loc1_["btnToad"],this.onClickLearnToad,ButtonData.LEARN);
               }
               else
               {
                  _loc1_["txtLearnedDesc"].text = "";
                  _loc1_["btnLearnPad"].visible = false;
                  _loc1_["btnToad"].visible = true;
                  Central.main.initButton(_loc1_["btnToad"],this.onClickLearnToad,ButtonData.LEARN);
               }
               this.initSenjutsuTree();
               break;
            case TIME_LINE.SNAKE:
               _loc2_ = Central.main.SENJUTSU_DATA["senjutsu3"];
               _loc1_["txtTypeName"].text = _loc2_.name;
               _loc1_["txtTypeDesc"].text = _loc2_.description;
               _loc1_["txtRequest"].text = Central.main.langLib.titleTxt(TitleData.REQUIREMENT);
               _loc1_["txtRequestDesc"].text = this.langArr[7].replace("[valgold]",this.LEARN_TOAD_MODE_GOLD);
               if(Central.main.senjutsuSystem > 1)
               {
                  _loc1_["txtLearnedDesc"].text = this.langArr[6];
                  _loc1_["btnLearnPad"].visible = true;
                  _loc1_["btnSnake"].visible = false;
                  Central.main.disableButton(_loc1_["btnSnake"],this.onClickLearnSnake,ButtonData.LEARN);
               }
               else
               {
                  _loc1_["txtLearnedDesc"].text = "";
                  _loc1_["btnLearnPad"].visible = false;
                  _loc1_["btnSnake"].visible = true;
                  Central.main.initButton(_loc1_["btnSnake"],this.onClickLearnSnake,ButtonData.LEARN);
               }
               this.initSenjutsuTree();
         }
      }
      
      private function initSenjutsuTree() : void
      {
         var _loc1_:Object = null;
         var _loc2_:MovieClip = this;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         switch(_loc2_.currentFrameLabel)
         {
            case TIME_LINE.TOAD:
               _loc3_ = skillTreeObj.toadSkillLine;
               _loc4_ = 0;
               while(_loc4_ < skillTreeObj.maximumToadSkill)
               {
                  GF.removeAllChild(_loc2_["skill_" + _loc4_]["holder"]);
                  if(_loc4_ < _loc3_.length)
                  {
                     _loc1_ = null;
                     if(Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc3_[_loc4_]])
                     {
                        _loc1_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc3_[_loc4_]];
                        _loc2_["skill_" + _loc4_]["holder"].addChild(Central.main.getLib(_loc1_.swf_name));
                        this.addDynamicTooltip(_loc2_["skill_" + _loc4_],_loc1_);
                     }
                     if(_loc1_ != null)
                     {
                        _loc2_["skill_" + _loc4_].gotoAndStop("enable");
                     }
                     else
                     {
                        _loc2_["skill_" + _loc4_].gotoAndStop("question_mark");
                     }
                  }
                  else
                  {
                     _loc2_["skill_" + _loc4_].gotoAndStop("disable");
                  }
                  _loc4_++;
               }
               break;
            case TIME_LINE.SNAKE:
               _loc3_ = skillTreeObj.snakeSkillLine;
               _loc4_ = 0;
               while(true)
               {
                  if(_loc4_ < skillTreeObj.maximumSnakeSkill)
                  {
                     GF.removeAllChild(_loc2_["skill_" + _loc4_]["holder"]);
                     if(_loc4_ < _loc3_.length)
                     {
                        _loc1_ = null;
                        if(Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc3_[_loc4_]])
                        {
                           _loc1_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc3_[_loc4_]];
                           _loc2_["skill_" + _loc4_]["holder"].addChild(Central.main.getLib(_loc1_.swf_name));
                           this.addDynamicTooltip(_loc2_["skill_" + _loc4_],_loc1_);
                        }
                        if(_loc1_ != null)
                        {
                           _loc2_["skill_" + _loc4_].gotoAndStop("enable");
                        }
                        else
                        {
                           _loc2_["skill_" + _loc4_].gotoAndStop("question_mark");
                        }
                     }
                     else
                     {
                        _loc2_["skill_" + _loc4_].gotoAndStop("disable");
                     }
                     _loc4_++;
                     continue;
                  }
               }
         }
      }
      
      public function initEquippedSenjutsu() : void
      {
         var _loc1_:String = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:MovieClip = this;
         _loc6_["btnHelp"].addEventListener(MouseEvent.CLICK,this.onClickHelp);
         _loc6_["btnClose"].addEventListener(MouseEvent.CLICK,this.onClickClose);
         if(Central.main.senjutsuSystem > 1)
         {
            _loc6_["btnReset"].visible = true;
            Central.main.initButton(_loc6_["btnReset"],this.onClickReset,ButtonData.RESET_JUTSU);
         }
         else
         {
            _loc6_["btnReset"].visible = false;
         }
         this.char_equipped_senjutsu = [];
         var _loc7_:Array = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU);
         for each(_loc1_ in _loc7_)
         {
            if(_loc1_ != "senjutsu_skill3000")
            {
               this.char_equipped_senjutsu.push(_loc1_);
            }
         }
         this.senjutsu_tag_list = [];
         this.senjutsu_tag_background_list = [];
         switch(Central.main.senjutsuSystem)
         {
            case 2:
               this.senjutsu_tag_list.push(_loc6_[this.SENJUTSU_TAG_TOAD]);
               this.senjutsu_tag_background_list.push(TIME_LINE.TOAD);
               break;
            case 3:
               this.senjutsu_tag_list.push(_loc6_[this.SENJUTSU_TAG_SNAKE]);
               this.senjutsu_tag_background_list.push(TIME_LINE.SNAKE);
         }
         this.senjutsu_tag_list.push(_loc6_[this.SENJUTSU_TAG_OTHER]);
         this.senjutsu_tag_background_list.push(TIME_LINE.OTHER);
         if(this.senjutsu_tag_list.indexOf(_loc6_[this.SENJUTSU_TAG_OTHER]) < 0)
         {
            _loc6_[this.SENJUTSU_TAG_OTHER].visible = false;
         }
         else
         {
            _loc6_[this.SENJUTSU_TAG_OTHER].visible = true;
         }
         if(this.senjutsu_tag_list.indexOf(_loc6_[this.SENJUTSU_TAG_SNAKE]) < 0)
         {
            _loc6_[this.SENJUTSU_TAG_SNAKE].visible = false;
         }
         else
         {
            _loc6_[this.SENJUTSU_TAG_SNAKE].visible = true;
         }
         if(this.senjutsu_tag_list.indexOf(_loc6_[this.SENJUTSU_TAG_TOAD]) < 0)
         {
            _loc6_[this.SENJUTSU_TAG_TOAD].visible = false;
         }
         else
         {
            _loc6_[this.SENJUTSU_TAG_TOAD].visible = true;
         }
         _loc6_["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.onClickEquipmentPrePage);
         _loc6_["btnNextPage"].addEventListener(MouseEvent.CLICK,this.onClickEquipmentNextPage);
         _loc6_["txtTitle"].text = this.langArr[0];
         _loc6_["txtSkillName"].text = "";
         _loc6_["txtSkillDesc"].text = "";
         this.SenjutsuSkill_Arr = {};
         this.SenjutsuData_Arr = {};
         this.char_arr = {};
         for each(_loc2_ in Central.main.SENJUTSU_DATA)
         {
            this.SenjutsuData_Arr[_loc2_.id] = _loc2_;
         }
         for each(_loc3_ in Central.main.SENJUTSU_SKILL_DATA)
         {
            this.SenjutsuSkill_Arr["senjutsu_" + _loc3_.skill_id] = _loc3_;
         }
         for each(_loc4_ in Central.main.getMainChar().senjutsu)
         {
            this.char_arr[_loc4_.skill_id] = _loc4_;
         }
         _loc5_ = 0;
         while(_loc5_ < this.SENJUTSU_DISPLAY_PER_PAGE)
         {
            _loc6_["learnedSenjutsu_" + _loc5_]["btnEquip"].visible = false;
            Central.main.initButton(_loc6_["learnedSenjutsu_" + _loc5_]["btnEquip"],this.onClickDisplaySkill,ButtonData.EQUIP);
            if(!_loc6_["learnedSenjutsu_" + _loc5_]["Senjutsu"].hasEventListener(MouseEvent.CLICK))
            {
               _loc6_["learnedSenjutsu_" + _loc5_]["Senjutsu"].addEventListener(MouseEvent.CLICK,this.onClickDisplaySkillDetail);
            }
            if(!_loc6_["learnedSenjutsu_" + _loc5_].hasEventListener(MouseEvent.MOUSE_OVER))
            {
               _loc6_["learnedSenjutsu_" + _loc5_].addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverSkillBG);
            }
            if(!_loc6_["learnedSenjutsu_" + _loc5_].hasEventListener(MouseEvent.MOUSE_OUT))
            {
               _loc6_["learnedSenjutsu_" + _loc5_].addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutSkillBG);
            }
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < SenjutsuData.SENJUTSU_MAX_SLOT)
         {
            if(!_loc6_["btnClearSkill_" + _loc5_].hasEventListener(MouseEvent.CLICK))
            {
               _loc6_["btnClearSkill_" + _loc5_].addEventListener(MouseEvent.CLICK,this.onClickSkillClear);
            }
            _loc5_++;
         }
         this.updateEquipmentSenjutsuTagList();
         this.updateEquipmentSenjutsuList();
         this.updateEquippedSenjutsu();
      }
      
      public function initConfirmBox() : void
      {
         var _loc1_:MovieClip = this["confirmBox"];
         var _loc2_:String = "";
         switch(this.confirmBoxLabel)
         {
            case this.SAGE_MODE_TOAD:
               _loc2_ = this.langArr[2];
               this.learn_mode_payment = this.LEARN_TOAD_MODE_GOLD;
               break;
            case this.SAGE_MODE_SNAKE:
               _loc2_ = this.langArr[3];
               this.learn_mode_payment = this.LEARN_SNAKE_MODE_GOLD;
         }
         this.confirmBoxLabel = "";
         _loc1_["displayTxt"].text = this.langArr[1].replace("[valgold]",this.learn_mode_payment).replace("[valmode]",_loc2_);
         _loc1_["okBtn"].visible = false;
         _loc1_["yesBtn"].visible = true;
         _loc1_["noBtn"].visible = true;
         _loc1_["yesBtn"].addEventListener(MouseEvent.CLICK,this.onClickConfirmBoxYes);
         _loc1_["noBtn"].addEventListener(MouseEvent.CLICK,this.onClickConfirmBoxNo);
      }
      
      private function onMouseOverSkillBG(param1:MouseEvent) : void
      {
         var _loc2_:Object = param1.currentTarget["Senjutsu"].senjutsuData;
         trace(GF.printObject(_loc2_));
         if(_loc2_.effect[0].duration_1 == 999)
         {
            return;
         }
         param1.currentTarget["skill_bg"].gotoAndStop("mouse_over");
         if(param1.currentTarget["txtSkillEquipped"].visible == true)
         {
            param1.currentTarget["btnEquip"].visible = false;
         }
         else
         {
            param1.currentTarget["btnEquip"].visible = true;
         }
      }
      
      private function onMouseOutSkillBG(param1:MouseEvent) : void
      {
         param1.currentTarget["skill_bg"].gotoAndStop("mouse_out");
         param1.currentTarget["btnEquip"].visible = false;
      }
      
      private function onClickToad(param1:MouseEvent) : void
      {
         this.gotoAndStop(TIME_LINE.TOAD);
      }
      
      private function onClickSnake(param1:MouseEvent) : void
      {
         this.gotoAndStop(TIME_LINE.SNAKE);
      }
      
      private function onClickConfirmBoxYes(param1:MouseEvent) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
         this.amfClientLearnSageMode();
      }
      
      private function onClickConfirmBoxNo(param1:MouseEvent) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
      }
      
      private function onClickLearnToad(param1:MouseEvent) : void
      {
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) < 8)
         {
            this.showLocalOk(this.langArr[4]);
            return;
         }
         if(Central.main.senjutsuSystem > 1)
         {
            this.showLocalOk(this.langArr[6]);
            return;
         }
         this.learnType = this.SAGE_MODE_TOAD;
         this.confirmBoxLabel = this.SAGE_MODE_TOAD;
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
      }
      
      private function onClickLearnSnake(param1:MouseEvent) : void
      {
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) < 8)
         {
            this.showLocalOk(this.langArr[4]);
            return;
         }
         if(Central.main.senjutsuSystem > 1)
         {
            this.showLocalOk(this.langArr[6]);
            return;
         }
         this.learnType = this.SAGE_MODE_SNAKE;
         this.confirmBoxLabel = this.SAGE_MODE_SNAKE;
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
      }
      
      private function onClickHelp(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.com/game-info/sage_mode-tutorial.php","_blank");
      }
      
      private function onClickReset(param1:MouseEvent) : void
      {
         if(!Item.hasItem("popup_reset_skill"))
         {
            Central.main.loadPopupPanel("popup_reset_skill","ninjasaga.linkage.ResetTalent_Skill",this.resetSenjutsuProgress);
         }
         else
         {
            this.resetSenjutsuProgress();
         }
      }
      
      private function onClickClose(param1:MouseEvent = null) : void
      {
         if(this.needSave == true)
         {
            this.updateEquippedSenjutsuSwfList();
            Central.main.getMainChar().equipCharacter();
         }
         Central.panel.getInstance().hide(this);
      }
      
      private function onClickConfirmIdle(param1:MouseEvent) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
      }
      
      private function onClickEquipmentTag(param1:MouseEvent) : void
      {
         this.current_tag_id = this.senjutsu_tag_list.indexOf(param1.currentTarget);
         this.updateEquipmentSenjutsuTagList();
         this.updateEquipmentSenjutsuList();
      }
      
      private function onClickEquipmentNextPage(param1:MouseEvent) : void
      {
         if(this.current_skillList_index < this.current_skillList_maxIndex)
         {
            this.current_skillList_index += 1;
         }
         this.updateEquipmentSenjutsuList();
      }
      
      private function onClickEquipmentPrePage(param1:MouseEvent) : void
      {
         if(this.current_skillList_index > 1)
         {
            --this.current_skillList_index;
         }
         this.updateEquipmentSenjutsuList();
      }
      
      private function onClickDisplaySkillDetail(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this;
         var _loc3_:Object = param1.currentTarget.senjutsuData;
         _loc2_["txtSkillName"].text = String(_loc3_.name.replace("Senjutsu: ",""));
         _loc2_["txtSkillDesc"].text = String(_loc3_.description);
      }
      
      private function onClickDisplaySkill(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:MovieClip = this;
         var _loc4_:Object = param1.currentTarget.parent["Senjutsu"].senjutsuData;
         _loc3_["txtSkillName"].text = String(_loc4_.name.replace("Senjutsu: ",""));
         _loc3_["txtSkillDesc"].text = String(_loc4_.description);
         param1.currentTarget.visible = false;
         if(this.char_equipped_senjutsu.length < Central.main.senjutsuSlot)
         {
            if(this.char_equipped_senjutsu.indexOf(String("senjutsu_" + _loc4_.skill_id)) < 0)
            {
               _loc2_ = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU);
               _loc2_.push("senjutsu_" + _loc4_.skill_id);
               this.needSave = true;
               Central.main.getMainChar().setEquippedSenjutsuList(_loc2_,this.updateModifySenjutsuEquipment);
            }
         }
      }
      
      private function onClickSkillClear(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:MovieClip = this;
         var _loc6_:MovieClip = _loc5_["skill_" + param1.currentTarget.name.substr(-1,1)];
         var _loc7_:String = _loc6_.skill_id;
         var _loc8_:Object = Central.main.SENJUTSU_SKILL_DATA[_loc7_];
         if(_loc8_)
         {
            if(this.char_equipped_senjutsu.indexOf(String("senjutsu_" + _loc8_.skill_id)) >= 0)
            {
               _loc2_ = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU);
               _loc3_ = [];
               for each(_loc4_ in _loc2_)
               {
                  if(_loc4_ != String("senjutsu_" + _loc8_.skill_id))
                  {
                     _loc3_.push(_loc4_);
                  }
               }
               this.needSave = true;
               Central.main.getMainChar().setEquippedSenjutsuList(_loc3_,this.updateModifySenjutsuEquipment);
            }
         }
      }
      
      private function update(param1:MovieClip, param2:String, param3:String) : void
      {
         param1[param2].text = "" + String(int(param1[param3]));
      }
      
      private function updateEquippedSenjutsuSwfList() : void
      {
         var _loc1_:Array = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU);
         var _loc2_:Array = new Array();
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.length)
         {
            if(!Central.skill.hasSkill(_loc1_[_loc3_].replace("senjutsu_","")))
            {
               _loc2_.push("swf/skills/" + Central.main.SENJUTSU_SKILL_DATA[_loc1_[_loc3_]].swf_name + ".swf");
            }
            _loc3_++;
         }
         if(_loc2_.length > 0)
         {
            Central.main.loadSwf(_loc2_,Central.main.getMainChar().updateEquippedSenjutsuSwf);
         }
      }
      
      public function reset_cb() : void
      {
         var _loc1_:MovieClip = this;
         switch(_loc1_.currentFrameLabel)
         {
            case TIME_LINE.TOAD:
               if(Central.main.senjutsuSystem > 1)
               {
                  _loc1_["txtLearnedDesc"].text = this.langArr[6];
                  _loc1_["btnLearnPad"].visible = true;
                  _loc1_["btnToad"].visible = false;
                  Central.main.disableButton(_loc1_["btnToad"],this.onClickLearnToad,ButtonData.LEARN);
                  _loc1_["btnReset"].visible = true;
                  Central.main.initButton(_loc1_["btnReset"],this.onClickReset,ButtonData.RESET_JUTSU);
               }
               else
               {
                  _loc1_["txtLearnedDesc"].text = "";
                  _loc1_["btnLearnPad"].visible = false;
                  _loc1_["btnToad"].visible = true;
                  _loc1_["btnReset"].visible = false;
                  Central.main.initButton(_loc1_["btnToad"],this.onClickLearnToad,ButtonData.LEARN);
               }
               break;
            case TIME_LINE.SNAKE:
               if(Central.main.senjutsuSystem > 1)
               {
                  _loc1_["txtLearnedDesc"].text = this.langArr[6];
                  _loc1_["btnLearnPad"].visible = true;
                  _loc1_["btnSnake"].visible = false;
                  Central.main.disableButton(_loc1_["btnSnake"],this.onClickLearnSnake,ButtonData.LEARN);
                  _loc1_["btnReset"].visible = true;
                  Central.main.initButton(_loc1_["btnReset"],this.onClickReset,ButtonData.RESET_JUTSU);
               }
               else
               {
                  _loc1_["txtLearnedDesc"].text = "";
                  _loc1_["btnLearnPad"].visible = false;
                  _loc1_["btnSnake"].visible = true;
                  _loc1_["btnReset"].visible = false;
                  Central.main.initButton(_loc1_["btnSnake"],this.onClickLearnSnake,ButtonData.LEARN);
               }
            case TIME_LINE.INSTALL_TOAD_SNAKE:
               Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU,["senjutsu_skill3000","senjutsu_skill3500"]);
               Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU_SKILL,[{
                  "senjutsu_id":1,
                  "skill_id":3000,
                  "level":0
               },{
                  "senjutsu_id":1,
                  "skill_id":3500,
                  "level":0
               }]);
               Central.main.senjutsuSystem = 1;
               this.current_tag_id = 0;
               this.initEquippedSenjutsu();
         }
      }
      
      public function resetSenjutsuProgress() : void
      {
         var _loc1_:Item = null;
         _loc1_ = Item.getItem("popup_reset_skill");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.ResetTalent_Skill");
         GF.removeAllChild(this["resetHolder"]);
         this["resetHolder"].addChild(_loc2_);
         _loc2_.show("SenjutsuProfile");
      }
      
      private function clearSkillTree() : void
      {
         var _loc1_:MovieClip = this;
         var _loc2_:int = 0;
         switch(_loc1_.currentFrameLabel)
         {
            case TIME_LINE.TOAD:
               _loc2_ = 0;
               while(_loc2_ < skillTreeObj.toadSkillLine.length)
               {
                  _loc1_["skill_" + _loc2_].filters = [this.dimFilter];
                  _loc1_["skill_" + _loc2_]["clickMask"].buttonMode = false;
                  _loc1_["skill_" + _loc2_].gotoAndStop("question_mark");
                  _loc2_++;
               }
               break;
            case TIME_LINE.SNAKE:
               _loc2_ = 0;
               while(true)
               {
                  if(_loc2_ < skillTreeObj.snakeSkillLine.length)
                  {
                     _loc1_["skill_" + _loc2_].filters = [this.dimFilter];
                     _loc1_["skill_" + _loc2_]["clickMask"].buttonMode = false;
                     _loc1_["skill_" + _loc2_].gotoAndStop("question_mark");
                     _loc2_++;
                     continue;
                  }
               }
         }
      }
      
      private function updateEquipmentSenjutsuList() : void
      {
         var _loc1_:Object = null;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:String = null;
         var _loc11_:MovieClip = this;
         var _loc12_:int = 0;
         this.char_equipped_senjutsu = [];
         var _loc13_:Array = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU);
         for each(_loc3_ in _loc13_)
         {
            if(_loc3_ != "senjutsu_skill3000")
            {
               this.char_equipped_senjutsu.push(_loc3_);
            }
         }
         _loc11_["pageTxt"].text = String(this.current_skillList_index + " / " + this.current_skillList_maxIndex);
         if(this.current_skillList_index < this.current_skillList_maxIndex)
         {
            _loc11_["btnNextPage"].visible = true;
         }
         else
         {
            _loc11_["btnNextPage"].visible = false;
         }
         if(this.current_skillList_index > 1)
         {
            _loc11_["btnPrevPage"].visible = true;
         }
         else
         {
            _loc11_["btnPrevPage"].visible = false;
         }
         _loc12_ = 0;
         while(_loc12_ < this.SENJUTSU_DISPLAY_PER_PAGE)
         {
            _loc2_ = _loc11_["learnedSenjutsu_" + _loc12_];
            _loc2_["txtSkillEquipped"].visible = false;
            _loc2_["txtSkillEquipped"].text = "";
            GF.removeAllChild(_loc2_["Senjutsu"]["holder"]);
            Central.main.hideDynamicTooltip(_loc2_["Senjutsu"]);
            if(this.current_tag_senjutsu_list[_loc12_ + (this.current_skillList_index - 1) * this.SENJUTSU_DISPLAY_PER_PAGE])
            {
               _loc2_["Senjutsu"].visible = true;
               _loc2_["skill_bg"].visible = true;
               _loc2_["Senjutsu"].filters = null;
               _loc1_ = this.current_tag_senjutsu_list[_loc12_ + (this.current_skillList_index - 1) * this.SENJUTSU_DISPLAY_PER_PAGE];
               _loc2_["Senjutsu"]["holder"].addChild(Central.main.getLib(_loc1_.swf_name));
               _loc2_["Senjutsu"].senjutsuData = _loc1_;
               _loc4_ = {};
               _loc5_ = null;
               _loc5_ = this.char_arr[_loc1_.skill_id.replace("skill","")];
               _loc6_ = 0;
               while(_loc6_ < 10)
               {
                  if(Boolean(_loc1_.effect[_loc6_]) && _loc1_.effect[_loc6_].skill_level == _loc5_.level)
                  {
                     _loc4_ = _loc1_.effect[_loc6_];
                     break;
                  }
                  _loc6_++;
               }
               _loc7_ = 0;
               while(_loc7_ < this.char_equipped_senjutsu.length)
               {
                  if(this.char_equipped_senjutsu[_loc7_].replace("senjutsu_","") == _loc1_.skill_id)
                  {
                     _loc2_["txtSkillEquipped"].visible = true;
                     _loc2_["txtSkillEquipped"].text = Central.main.langLib.titleTxt(TitleData.EQUIPPED);
                     _loc2_["Senjutsu"].filters = [this.dimFilter];
                     break;
                  }
                  _loc7_++;
               }
               _loc2_["txtSkillName"].text = String(_loc1_.name).replace("Senjutsu: ","");
               _loc2_["txtSkillName"].visible = true;
               _loc2_["lvMc"]["txtLevel"].text = String(_loc4_.skill_level);
               _loc2_["lvMc"].visible = true;
               _loc8_ = 0;
               _loc8_ = int(_loc4_.skill_sp);
               _loc9_ = 0;
               _loc9_ = int(_loc4_.skill_damage);
               _loc10_ = "";
               _loc10_ = this.GetSenjutsuSkillTooltips(_loc1_,_loc4_,_loc9_,_loc8_);
               Central.main.showDynamicTooltip(_loc2_["Senjutsu"],String("<font size=\'16\'>" + _loc10_ + "</font>"));
            }
            else
            {
               _loc2_["Senjutsu"].senjutsuData = null;
               _loc2_["Senjutsu"].filters = [this.dimFilter];
               _loc2_["Senjutsu"].visible = false;
               _loc2_["skill_bg"].visible = false;
               _loc2_["txtSkillName"].text = "";
               _loc2_["txtSkillName"].visible = false;
               _loc2_["lvMc"]["txtLevel"].text = "";
               _loc2_["lvMc"].visible = false;
            }
            _loc12_++;
         }
      }
      
      private function updateEquipmentSenjutsuTagList() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:MovieClip = this;
         var _loc4_:int = 0;
         this.current_tag_senjutsu_list = [];
         switch(this.senjutsu_tag_list[this.current_tag_id].name)
         {
            case this.SENJUTSU_TAG_OTHER:
               for each(_loc1_ in this.char_arr)
               {
                  if(int(_loc1_.skill_id) >= this.SENJUTSU_SKILLID_RANGE_OTHER[0] && int(_loc1_.skill_id) <= this.SENJUTSU_SKILLID_RANGE_OTHER[1])
                  {
                     this.current_tag_senjutsu_list.push(this.SenjutsuSkill_Arr["senjutsu_skill" + _loc1_.skill_id]);
                  }
               }
               _loc3_["tagBackgroundMc"].gotoAndStop(TIME_LINE.OTHER);
               break;
            case this.SENJUTSU_TAG_TOAD:
               for each(_loc1_ in this.char_arr)
               {
                  if(int(_loc1_.skill_id) >= this.SENJUTSU_SKILLID_RANGE_TOAD[0] && int(_loc1_.skill_id) <= this.SENJUTSU_SKILLID_RANGE_TOAD[1])
                  {
                     this.current_tag_senjutsu_list.push(this.SenjutsuSkill_Arr["senjutsu_skill" + _loc1_.skill_id]);
                  }
               }
               _loc3_["tagBackgroundMc"].gotoAndStop(TIME_LINE.TOAD);
               break;
            case this.SENJUTSU_TAG_SNAKE:
               for each(_loc1_ in this.char_arr)
               {
                  if(int(_loc1_.skill_id) >= this.SENJUTSU_SKILLID_RANGE_SNAKE[0] && int(_loc1_.skill_id) <= this.SENJUTSU_SKILLID_RANGE_SNAKE[1])
                  {
                     this.current_tag_senjutsu_list.push(this.SenjutsuSkill_Arr["senjutsu_skill" + _loc1_.skill_id]);
                  }
               }
               _loc3_["tagBackgroundMc"].gotoAndStop(TIME_LINE.SNAKE);
         }
         this.current_skillList_maxIndex = Math.ceil(this.current_tag_senjutsu_list.length / this.SENJUTSU_DISPLAY_PER_PAGE);
         this.current_skillList_maxIndex = this.current_skillList_maxIndex == 0 ? 1 : this.current_skillList_maxIndex;
         _loc4_ = 0;
         while(_loc4_ < this.senjutsu_tag_list.length)
         {
            if(this.current_tag_id == _loc4_)
            {
               this.senjutsu_tag_list[_loc4_].gotoAndStop("select");
               if(this.senjutsu_tag_list[_loc4_].hasEventListener(MouseEvent.CLICK))
               {
                  this.senjutsu_tag_list[_loc4_].removeEventListener(MouseEvent.CLICK,this.onClickEquipmentTag);
               }
            }
            else
            {
               this.senjutsu_tag_list[_loc4_].gotoAndStop("unselect");
               if(!this.senjutsu_tag_list[_loc4_].hasEventListener(MouseEvent.CLICK))
               {
                  this.senjutsu_tag_list[_loc4_].addEventListener(MouseEvent.CLICK,this.onClickEquipmentTag);
               }
            }
            _loc4_++;
         }
      }
      
      private function updateEquippedSenjutsu() : void
      {
         var _loc1_:Object = null;
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc10_:MovieClip = this;
         this.char_equipped_senjutsu = [];
         var _loc11_:Array = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU);
         for each(_loc2_ in _loc11_)
         {
            if(_loc2_ != "senjutsu_skill3000")
            {
               this.char_equipped_senjutsu.push(_loc2_);
            }
         }
         _loc3_ = 0;
         while(_loc3_ < SenjutsuData.SENJUTSU_MAX_SLOT)
         {
            _loc10_["btnClearSkill_" + _loc3_].visible = false;
            GF.removeAllChild(_loc10_["skill_" + _loc3_]["holder"]);
            Central.main.hideDynamicTooltip(_loc10_["skill_" + _loc3_]);
            if(_loc3_ < Central.main.senjutsuSlot)
            {
               _loc10_["skill_" + _loc3_].gotoAndStop("enable");
               if(_loc3_ < this.char_equipped_senjutsu.length)
               {
                  _loc10_["skill_" + _loc3_].filters = null;
                  _loc10_["btnClearSkill_" + _loc3_].visible = true;
                  _loc1_ = this.SenjutsuSkill_Arr[this.char_equipped_senjutsu[_loc3_]];
                  _loc10_["skill_" + _loc3_]["holder"].addChild(Central.main.getLib(_loc1_.swf_name));
                  _loc10_["skill_" + _loc3_].skill_id = this.char_equipped_senjutsu[_loc3_];
                  _loc4_ = {};
                  _loc5_ = null;
                  _loc5_ = this.char_arr[_loc1_.skill_id.replace("skill","")];
                  _loc6_ = 0;
                  while(_loc6_ < 10)
                  {
                     if(Boolean(_loc1_.effect[_loc6_]) && _loc1_.effect[_loc6_].skill_level == _loc5_.level)
                     {
                        _loc4_ = _loc1_.effect[_loc6_];
                        break;
                     }
                     _loc6_++;
                  }
                  _loc7_ = 0;
                  _loc7_ = int(_loc4_.skill_sp);
                  _loc8_ = 0;
                  _loc8_ = int(_loc4_.skill_damage);
                  _loc9_ = "";
                  _loc9_ = this.GetSenjutsuSkillTooltips(_loc1_,_loc4_,_loc8_,_loc7_);
                  Central.main.showDynamicTooltip(_loc10_["skill_" + _loc3_],String("<font size=\'16\'>" + _loc9_ + "</font>"));
               }
               else
               {
                  _loc10_["skill_" + _loc3_].filters = [this.dimFilter];
               }
            }
            else
            {
               _loc10_["skill_" + _loc3_].gotoAndStop("disable");
            }
            _loc3_++;
         }
      }
      
      private function addDynamicTooltip(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:String = String("<font size=\'12\'><b>" + param2.name + "</b><br>" + param2.description + "</font>");
         Central.main.showDynamicTooltip(param1,_loc3_);
      }
      
      private function GetSenjutsuSkillTooltips(param1:Object, param2:Object, param3:int, param4:int) : String
      {
         var _loc5_:* = "";
         var _loc6_:String = "";
         var _loc7_:String = "";
         var _loc8_:Array = [];
         var _loc9_:Array = [];
         var _loc10_:Array = [];
         _loc5_ = String("<b>" + param1.name + "</b>");
         if(param1.senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
         {
            _loc5_ = _loc5_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
            _loc5_ = _loc5_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
            _loc5_ = _loc5_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
            _loc5_ = _loc5_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
         }
         else
         {
            if(param2.skill_damage == 0)
            {
               _loc5_ = _loc5_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
            }
            else
            {
               _loc5_ = _loc5_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(param3) + "</font>";
            }
            if(param2.skill_cp == 0)
            {
               _loc5_ = _loc5_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
            }
            else
            {
               _loc5_ = _loc5_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": " + String(param4) + "</font>";
            }
            _loc5_ = _loc5_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(param1.cooldown) + "</font>";
         }
         _loc6_ = param1.tooltip;
         if(String(param2.effect_requirement_1).length > 0)
         {
            _loc8_ = param2.effect_requirement_1.split("|");
         }
         if(String(param2.effect_requirement_2).length > 0)
         {
            _loc9_ = param2.effect_requirement_2.split("|");
         }
         if(String(param2.effect_requirement_3).length > 0)
         {
            _loc10_ = param2.effect_requirement_3.split("|");
         }
         _loc6_ = String(_loc6_).replace("[valCHANCETOEFFECT_1]",Math.abs(param2.effect_chancetoeffect_1));
         _loc6_ = String(_loc6_).replace("[valCHANCETOEFFECT_2]",Math.abs(param2.effect_chancetoeffect_2));
         _loc6_ = String(_loc6_).replace("[valCHANCETOEFFECT_3]",Math.abs(param2.effect_chancetoeffect_3));
         _loc6_ = String(_loc6_).replace("[valCHANCETOHIT_1]",Math.abs(param2.effect_chancetohit_1));
         _loc6_ = String(_loc6_).replace("[valCHANCETOHIT_2]",Math.abs(param2.effect_chancetohit_2));
         _loc6_ = String(_loc6_).replace("[valCHANCETOHIT_3]",Math.abs(param2.effect_chancetohit_3));
         _loc6_ = String(_loc6_).replace("[valAMOUNT_1]",Math.abs(param2.effect_amount_1));
         _loc6_ = String(_loc6_).replace("[valAMOUNT_2]",Math.abs(param2.effect_amount_2));
         _loc6_ = String(_loc6_).replace("[valAMOUNT_3]",Math.abs(param2.effect_amount_3));
         _loc6_ = String(_loc6_).replace("[val100minusAMOUNT_1]",String(100 - Number(param2.effect_amount_1)));
         _loc6_ = String(_loc6_).replace("[val100minusAMOUNT_2]",String(100 - Number(param2.effect_amount_2)));
         _loc6_ = String(_loc6_).replace("[val100minusAMOUNT_3]",String(100 - Number(param2.effect_amount_3)));
         _loc6_ = String(_loc6_).replace("[val100plusAMOUNT_1]",String(100 + Number(param2.effect_amount_1)));
         _loc6_ = String(_loc6_).replace("[val100plusAMOUNT_2]",String(100 + Number(param2.effect_amount_2)));
         _loc6_ = String(_loc6_).replace("[val100plusAMOUNT_3]",String(100 + Number(param2.effect_amount_3)));
         _loc6_ = String(_loc6_).replace("[valTURN_1]",Math.abs(int(param2.duration_1) - 1));
         _loc6_ = String(_loc6_).replace("[valTURN_2]",Math.abs(int(param2.duration_2) - 1));
         _loc6_ = String(_loc6_).replace("[valTURN_3]",Math.abs(int(param2.duration_3) - 1));
         _loc6_ = String(_loc6_).replace("[valDAMAGE]",Math.abs(param2.skill_damage));
         _loc6_ = String(_loc6_).replace("[valLEVEL]",Math.abs(param2.skill_level));
         if(_loc8_.length > 0)
         {
            _loc6_ = String(_loc6_).replace("[valreqAMOUNT_1]",Math.abs(_loc8_[3]));
         }
         if(_loc9_.length > 0)
         {
            _loc6_ = String(_loc6_).replace("[valreqAMOUNT_2]",Math.abs(_loc9_[3]));
         }
         if(_loc10_.length > 0)
         {
            _loc6_ = String(_loc6_).replace("[valreqAMOUNT_3]",Math.abs(_loc10_[3]));
         }
         if(_loc6_ == "")
         {
            _loc7_ = String("<font size=\'13\'>" + _loc5_ + "</font>");
         }
         else
         {
            _loc7_ = String("<font size=\'13\'>" + _loc5_ + "<br>" + _loc6_ + "</font>");
         }
         return _loc7_;
      }
      
      private function amfClientLearnSageMode() : void
      {
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.account.getAccountSessionKey();
         var _loc2_:String = "";
         switch(this.learnType)
         {
            case this.SAGE_MODE_TOAD:
               _loc2_ = "2";
               break;
            case this.SAGE_MODE_SNAKE:
               _loc2_ = "3";
         }
         var _loc3_:String = Central.main.updateSequence();
         var _loc4_:String = _loc1_ + _loc2_;
         var _loc5_:String = Central.main.getHash(_loc4_);
         Central.main.amfClient.service("SenjutsuService.discoverSenjutsu",[_loc1_,_loc2_,_loc3_,_loc5_],this.amfClientLearnSageModeResponse);
      }
      
      private function amfClientLearnSageModeResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.senjutsuSystem = param1.senjutsu_system_id;
            Central.main.getMainChar().updateData(DBCharacterData.GOLD,Central.main.getMainChar().getGold() - this.learn_mode_payment);
            this.learn_mode_payment = 0;
            this.learnType = "";
         }
         this.initSenjutsuTreePage();
         Central.main.getMainMc().mapMc.initSenjutsuHillButton();
         Central.main.hideAmfLoading();
      }
      
      public function updateModifySenjutsuEquipment() : void
      {
         this.updateEquipmentSenjutsuList();
         this.updateEquippedSenjutsu();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         stop();
         this.onShow();
      }
      
      internal function frame15() : *
      {
         stop();
         this.initSenjutsuTreePage();
      }
      
      internal function frame20() : *
      {
         stop();
         this.initSenjutsuTreePage();
      }
      
      internal function frame25() : *
      {
         stop();
         this.initEquippedSenjutsu();
      }
   }
}

