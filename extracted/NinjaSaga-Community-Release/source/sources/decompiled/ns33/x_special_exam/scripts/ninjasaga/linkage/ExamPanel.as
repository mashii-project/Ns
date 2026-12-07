package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.system.Capabilities;
   import gs.TweenLite;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="960", height="780", backgroundColor="#333333", frameRate="24")]
   public class ExamPanel extends MovieClip
   {
      
      private static var CLASS_SKILL_ARR:Array = ["skill2002","skill2004","skill2001","skill2003","skill2000"];
      
      private static var EASY_MODE:uint = 0;
      
      private static var HARD_MODE:uint = 1;
      
      private static var HARD_MODE_LIMIT_DAY:uint = 14;
      
      public var panel:MovieClip;
      
      private var selectSPClassFlag:Boolean = false;
      
      private var spClass:uint = 0;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.1);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var blueFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":65535,
         "strength":100
      });
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      private const msnArr:Array = Central.main.MISSION_DATA_AA.arr;
      
      private const STAGE1_DATE_ARR:Array = ["22/6/2011","24/6/2011"];
      
      private const STAGE2_DATE_ARR:Array = ["28/6/2011","30/6/2011"];
      
      private const STAGE3_DATE_ARR:Array = ["7/7/2011","12/7/2011"];
      
      private const STAGE4_DATE_ARR:Array = ["15/7/2011","19/7/2011"];
      
      private const STAGE5_DATE_ARR:Array = ["22/7/2011","26/7/2011"];
      
      private const STAGE6_DATE_ARR:Array = ["28/7/2011","2/8/2011","5/8/2011"];
      
      private const ALL_STAGE_DATE_ARR:Array = [this.STAGE1_DATE_ARR,this.STAGE2_DATE_ARR,this.STAGE3_DATE_ARR,this.STAGE4_DATE_ARR,this.STAGE5_DATE_ARR,this.STAGE6_DATE_ARR];
      
      private const STAGE1_NEW_ARR:Array = [false,false];
      
      private const STAGE2_NEW_ARR:Array = [false,false];
      
      private const STAGE3_NEW_ARR:Array = [false,false];
      
      private const STAGE4_NEW_ARR:Array = [false,false];
      
      private const STAGE5_NEW_ARR:Array = [false,false];
      
      private const STAGE6_NEW_ARR:Array = [false,false,false];
      
      private const ALL_STAGE_NEW_ARR:Array = [this.STAGE1_NEW_ARR,this.STAGE2_NEW_ARR,this.STAGE3_NEW_ARR,this.STAGE4_NEW_ARR,this.STAGE5_NEW_ARR,this.STAGE6_NEW_ARR];
      
      private const STAGE1_COMING_ARR:Array = [false,false];
      
      private const STAGE2_COMING_ARR:Array = [false,false];
      
      private const STAGE3_COMING_ARR:Array = [false,false];
      
      private const STAGE4_COMING_ARR:Array = [false,false];
      
      private const STAGE5_COMING_ARR:Array = [false,false];
      
      private const STAGE6_COMING_ARR:Array = [false,false,false];
      
      private const ALL_STAGE_COMING_ARR:Array = [this.STAGE1_COMING_ARR,this.STAGE2_COMING_ARR,this.STAGE3_COMING_ARR,this.STAGE4_COMING_ARR,this.STAGE5_COMING_ARR,this.STAGE6_COMING_ARR];
      
      private var easyExamReq1:Object = [0,0];
      
      private var easyExamReq2:Object = [0,0];
      
      private var easyExamReq3:Object = [0,0];
      
      private var easyExamReq4:Object = [0,0];
      
      private var easyExamReq5:Object = [0,0];
      
      private var easyExamReq6:Object = [0,0,0];
      
      private var easyExamReqArr:Array = [this.easyExamReq1,this.easyExamReq2,this.easyExamReq3,this.easyExamReq4,this.easyExamReq5,this.easyExamReq6];
      
      private var hardExamReq1:Object = [0,0];
      
      private var hardExamReq2:Object = [0,0];
      
      private var hardExamReq3:Object = [0,0];
      
      private var hardExamReq4:Object = [0,0];
      
      private var hardExamReq5:Object = [0,0];
      
      private var hardExamReq6:Object = [0,0,0];
      
      private var hardExamReqArr:Array = [this.hardExamReq1,this.hardExamReq2,this.hardExamReq3,this.hardExamReq4,this.hardExamReq5,this.hardExamReq6];
      
      private var examReqArr:Array = [this.easyExamReqArr,this.hardExamReqArr];
      
      private var easyExamComplete1:Object = [0,0];
      
      private var easyExamComplete2:Object = [0,0];
      
      private var easyExamComplete3:Object = [0,0];
      
      private var easyExamComplete4:Object = [0,0];
      
      private var easyExamComplete5:Object = [0,0];
      
      private var easyExamComplete6:Object = [0,0,0];
      
      private var easyExamCompleteArr:Array = [this.easyExamComplete1,this.easyExamComplete2,this.easyExamComplete3,this.easyExamComplete4,this.easyExamComplete5,this.easyExamComplete6];
      
      private var hardExamComplete1:Object = [0,0];
      
      private var hardExamComplete2:Object = [0,0];
      
      private var hardExamComplete3:Object = [0,0];
      
      private var hardExamComplete4:Object = [0,0];
      
      private var hardExamComplete5:Object = [0,0];
      
      private var hardExamComplete6:Object = [0,0,0];
      
      private var hardExamCompleteArr:Array = [this.hardExamComplete1,this.hardExamComplete2,this.hardExamComplete3,this.hardExamComplete4,this.hardExamComplete5,this.hardExamComplete6];
      
      private var examCompleteArr:Array = [this.easyExamCompleteArr,this.hardExamCompleteArr];
      
      private var EXAM_SPECIAL_JOUNIN_ARR:Array;
      
      private var examStatus:Object = {};
      
      private var curMode:uint = EASY_MODE;
      
      private var curStage:int;
      
      private var curPart:int;
      
      private var lastEasyStage:int;
      
      private var lastEasyPart:int;
      
      private var lastHardStage:int;
      
      private var lastHardPart:int;
      
      private var curCharpter:int;
      
      private var selectedMission:Object;
      
      internal var langChapterArr:Array = new Array();
      
      internal var langStageArr:Array = new Array();
      
      internal var langLibArr:Array = new Array();
      
      private var finishEasyFlag:Boolean;
      
      private var finishHardFlag:Boolean;
      
      private var TestMode:Boolean = false;
      
      private var EasyMode:Boolean = true;
      
      private var HardMode:Boolean = false;
      
      private var HardModePopUp:Boolean = false;
      
      private var HardModeDeadline:Boolean = false;
      
      private var enoughLv:Boolean = true;
      
      private var _pendingMissionSwf:Object;
      
      public function ExamPanel()
      {
         this.EXAM_SPECIAL_JOUNIN_ARR = [Data.EXAM_SPECIAL_JOUNIN_ARR_EASY,Data.EXAM_SPECIAL_JOUNIN_ARR];
         addFrameScript(0,this.frame1,47,this.frame48,79,this.frame80,80,this.frame81);
         super();
         this.langChapterArr = Central.main.langLib.get(1432);
         this.langStageArr = Central.main.langLib.get(1424);
         this.langLibArr = Central.main.langLib.get(1437);
         this.checkExamStatus();
         this.checkModeStatus();
         if(this.HardMode)
         {
            this.curMode = HARD_MODE;
         }
         this.show();
      }
      
      private static function SJENoticeOk() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.watchSJENotice",[Central.main.account.getAccountSessionKey()],Central.main.onSJENoticeResult);
      }
      
      public function show() : void
      {
         if(this.selectSPClassFlag)
         {
            this.gotoSkipShow();
         }
         else
         {
            this.gotoShow();
         }
      }
      
      private function mouseOverModeBtn(param1:MouseEvent = null) : void
      {
         if(this.EasyMode)
         {
            param1.currentTarget.parent.filters = [this.blueFilter];
         }
      }
      
      private function mouseOutModeBtn(param1:MouseEvent = null) : void
      {
         param1.currentTarget.parent.filters = null;
      }
      
      private function confirmActivateHM() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterService.startSJExam",[Central.main.account.getAccountSessionKey()],this.onAmfSJExamResult);
      }
      
      private function notConfirmActivateHM() : void
      {
      }
      
      private function onAmfSJExamResult(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.dayleft = param1.sje_end_date as int;
            this.HardMode = true;
            this.gotoHardMode();
         }
      }
      
      private function gotoHardMode(param1:MouseEvent = null) : void
      {
         this.curMode = HARD_MODE;
         this.curStage = this.lastHardStage;
         this.curPart = this.lastHardPart;
         this.updateTabDetail();
         this["panel"]["timerMC"].visible = false;
         this["panel"]["rightPanel"].alpha = 0;
         if(!this.finishHardFlag)
         {
            this["panel"]["stageMc"]["maskMC"].visible = false;
            TweenLite.to(this["panel"]["rightPanel"],0.6,{
               "x":450,
               "alpha":1,
               "onComplete":null
            });
         }
         else
         {
            this["panel"]["stageMc"]["maskMC"].visible = true;
            this["panel"]["stageMc"]["maskMC"].gotoAndStop(Timeline.SHOW);
         }
         this.stageMcInit(this["panel"]["stageMc"]);
         this.changeStage();
      }
      
      private function gotoEasyMode(param1:MouseEvent = null) : void
      {
         this.curMode = EASY_MODE;
         this.curStage = this.lastEasyStage;
         this.curPart = this.lastEasyPart;
         this.updateTabDetail();
         this["panel"]["timerMC"].visible = false;
         this["panel"]["rightPanel"].alpha = 0;
         if(!this.finishEasyFlag)
         {
            this["panel"]["stageMc"]["maskMC"].visible = false;
            TweenLite.to(this["panel"]["rightPanel"],0.6,{
               "x":450,
               "alpha":1,
               "onComplete":null
            });
         }
         else
         {
            this["panel"]["stageMc"]["maskMC"].visible = true;
            this["panel"]["stageMc"]["maskMC"].gotoAndStop(Timeline.SHOW);
         }
         this.stageMcInit(this["panel"]["stageMc"]);
         this.changeStage();
      }
      
      private function goBackMode(param1:MouseEvent = null) : void
      {
         this["panel"]["stageMc"].visible = true;
         this["panel"]["stageMc2"].visible = true;
         this["panel"]["timerMC"].visible = true;
         this["panel"]["rightPanel"].alpha = 0;
         this["panel"]["btnClose"].removeEventListener(MouseEvent.CLICK,this.goBackMode);
         this.stageMcCreateBtn(this["panel"]);
         if(this.curMode == EASY_MODE)
         {
            this["panel"]["stageMc"].alpha = 0;
            TweenLite.to(this["panel"]["stageMc"],0.8,{
               "alpha":1,
               "onComplete":null
            });
         }
         else
         {
            this["panel"]["stageMc2"].alpha = 0;
            TweenLite.to(this["panel"]["stageMc2"],0.8,{
               "alpha":1,
               "onComplete":null
            });
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function gotoShow() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoSkipShow() : void
      {
         this.gotoAndPlay("skip_show");
      }
      
      public function gotoDetail() : void
      {
         this.gotoAndPlay(Timeline.DETAIL);
      }
      
      private function showConvertGold(param1:MouseEvent) : void
      {
         Central.main.showNinjaAssociation(Timeline.NA_EXCHANGE);
      }
      
      private function showUpgradeAccount(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(13));
      }
      
      private function gotoRecruitFrd(param1:MouseEvent) : void
      {
         if(Central.main.Features.PANEL_RECRUIT_FRIEND_1)
         {
            Central.panel.getInstance().show("recruit_friends");
         }
         else if(Central.main.Features.PANEL_RECRUIT_FRIEND_2)
         {
            Central.panel.getInstance().show("recruit_friends_2");
         }
      }
      
      private function gotoHelp(param1:MouseEvent = null) : void
      {
         this["panel"]["helpPanel"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function showHelp(param1:MovieClip) : void
      {
         var mc:MovieClip = null;
         mc = param1;
         mc.stop();
         mc["titleTxt"].text = Central.main.langLib.get(1433);
         mc["displayTxt"].text = Central.main.langLib.get(1434);
         if(!mc["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            mc["btnClose"].addEventListener(MouseEvent.CLICK,function fn():void
            {
               mc.gotoAndStop(Timeline.IDLE);
            });
         }
         if(!mc["btnGo"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(mc["btnGo"],function fn():void
            {
               mc.gotoAndStop(Timeline.IDLE);
            },ButtonData.GO);
         }
      }
      
      private function checkModeStatus() : void
      {
         if(Central.main.getMainChar().getLevel() < 60)
         {
            this.HardMode = true;
            this.HardModePopUp = false;
            this.enoughLv = false;
            return;
         }
         if(Central.main.dayleft > 0)
         {
            this.HardMode = true;
         }
         else if(Central.main.dayleft == -1)
         {
            this.HardModePopUp = true;
         }
         else if(Central.main.dayleft == 0 && Central.main.sje_notice == 0)
         {
            this.HardModeDeadline = true;
         }
      }
      
      private function checkExamStatus() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:* = 0;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         this.finishEasyFlag = true;
         this.finishHardFlag = true;
         _loc3_ = 1;
         while(_loc3_ >= 0)
         {
            _loc1_ = 0;
            while(_loc1_ < this.EXAM_SPECIAL_JOUNIN_ARR[_loc3_].length)
            {
               this.examStatus[this.EXAM_SPECIAL_JOUNIN_ARR[_loc3_][_loc1_]] = Central.main.MISSION_DATA[this.EXAM_SPECIAL_JOUNIN_ARR[_loc3_][_loc1_]];
               _loc1_++;
            }
            _loc1_ = 0;
            while(_loc1_ < this.examReqArr[_loc3_].length)
            {
               _loc2_ = 0;
               while(_loc2_ < this.examReqArr[_loc3_][_loc1_].length)
               {
                  _loc4_ = this.examStatus[this.EXAM_SPECIAL_JOUNIN_ARR[_loc3_][_loc1_ * 2 + _loc2_]];
                  _loc5_ = _loc4_["requirements"];
                  _loc7_ = 1;
                  if(_loc5_)
                  {
                     _loc6_ = _loc5_["quests"];
                     _loc7_ = int(Central.main.getMainChar().checkMissionRecord(_loc6_).success);
                  }
                  this.examReqArr[_loc3_][_loc1_][_loc2_] = _loc7_;
                  if(Central.main.getMainChar().checkMissionRecord(this.EXAM_SPECIAL_JOUNIN_ARR[_loc3_][_loc1_ * 2 + _loc2_]).success > 0)
                  {
                     this.examCompleteArr[_loc3_][_loc1_][_loc2_] = 1;
                  }
                  else
                  {
                     this.examCompleteArr[_loc3_][_loc1_][_loc2_] = 0;
                  }
                  _loc2_++;
               }
               _loc1_++;
            }
            _loc3_--;
         }
         _loc1_ = 0;
         while(_loc1_ < this.examReqArr[0].length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.examReqArr[0][_loc1_].length)
            {
               if(this.examReqArr[1][_loc1_][_loc2_] > this.examReqArr[0][_loc1_][_loc2_])
               {
                  this.examReqArr[0][_loc1_][_loc2_] = this.examReqArr[1][_loc1_][_loc2_];
               }
               if(this.examCompleteArr[0][_loc1_][_loc2_] == 0)
               {
                  this.finishEasyFlag = false;
               }
               if(this.examCompleteArr[1][_loc1_][_loc2_] == 0)
               {
                  this.finishHardFlag = false;
               }
               _loc2_++;
            }
            _loc1_++;
         }
         if((this.finishHardFlag || this.finishEasyFlag) && Central.main.getMainChar().getData(DBCharacterData.CONTROL) == 0)
         {
            this.selectSPClassFlag = true;
         }
         else if(this.finishEasyFlag && Central.main.getMainChar().getData(DBCharacterData.RANK) < 6)
         {
            this.selectSPClassFlag = true;
         }
         else if(this.finishHardFlag && Central.main.getMainChar().getData(DBCharacterData.RANK) < 7)
         {
            this.selectSPClassFlag = true;
         }
      }
      
      private function onShow(param1:MovieClip) : void
      {
         param1.stop();
         param1 = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleX = 0.75;
            param1.scaleY = 0.75;
            param1.x += 115;
         }
         if(this.selectSPClassFlag)
         {
            this["panel"]["finishAni"].play();
         }
         this.getLastStage();
         this.updateTabDetail();
         param1["titleTxt1"].text = Central.main.langLib.get(1422);
         param1["titleTxt2"].text = Central.main.langLib.get(1423);
         param1["titleTxt3"].text = this.langLibArr[34];
         if(!this.HardMode)
         {
            param1["titleTxt3"].visible = false;
            param1["symbolMC3"].visible = false;
         }
         param1["timerMC"].visible = false;
         this["panel"]["rightPanel"].alpha = 0;
         TweenLite.to(this["panel"]["rightPanel"],0.6,{
            "x":450,
            "alpha":1,
            "onComplete":null
         });
         param1["stageMc"].play();
         if(uint(Central.main.getMainChar().checkMissionRecord(this.selectedMission.id).success) > 0)
         {
            this.disableButton(param1["rightPanel"]["tabMc"]["btnClaim"],this.acceptMission,ButtonData.START);
            Central.main.showDynamicTooltip(param1["rightPanel"]["tabMc"]["btnClaim"],String("<font size=\'16\'>" + Central.main.langLib.get(1435) + "</font>"),true);
         }
         else if(Central.main.getMainChar().getLevel() < 60)
         {
            this.disableButton(param1["rightPanel"]["tabMc"]["btnClaim"],this.acceptMission,ButtonData.START);
            Central.main.showDynamicTooltip(param1["rightPanel"]["tabMc"]["btnClaim"],String("<font size=\'16\'>" + Central.main.langLib.get(187) + "</font>"),true);
         }
         else
         {
            param1["rightPanel"]["tabMc"]["btnClaim"].filters = null;
            this.enableButton(param1["rightPanel"]["tabMc"]["btnClaim"],this.acceptMission,ButtonData.START);
            param1["rightPanel"]["tabMc"]["btnClaim"].removeEventListener(MouseEvent.CLICK,this.acceptMission);
         }
      }
      
      public function initEasyModeTab(param1:MovieClip) : void
      {
         param1["titleTxt"].htmlText = this.langLibArr[3];
         param1["dateTxt"].text = "";
         param1["tabMC"]["titleTxt"].htmlText = this.langLibArr[2];
         if(this.HardMode && this.enoughLv)
         {
            param1["tabMC"]["dateTxt"].text = String(this.langLibArr[6]).replace("32",Central.main.dayleft.toString());
         }
         else
         {
            param1["tabMC"]["dateTxt"].text = "";
         }
         if(this.HardMode)
         {
            if(!param1["tabMC"].hasEventListener(MouseEvent.CLICK))
            {
               this.enableButton(param1["tabMC"],this.gotoHardMode,null);
            }
         }
         else
         {
            param1["tabMC"]["bgMC"].filters = [this.dimFilter];
            param1["tabMC"]["dateTxt"].text = "";
         }
      }
      
      public function initHardModeTab(param1:MovieClip) : void
      {
         param1["titleTxt"].htmlText = this.langLibArr[2];
         if(this.HardMode && this.enoughLv)
         {
            param1["dateTxt"].text = String(this.langLibArr[6]).replace("32",Central.main.dayleft.toString());
         }
         else
         {
            param1["dateTxt"].text = "";
         }
         param1["tabMC"]["titleTxt"].htmlText = this.langLibArr[3];
         param1["tabMC"]["dateTxt"].text = "";
         if(!param1["tabMC"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["tabMC"],this.gotoEasyMode,null);
         }
      }
      
      public function stageMcInit(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         if(this.curMode == HARD_MODE)
         {
            param1["titleMC"].gotoAndStop("hard1");
            param1["hintMC"].visible = false;
            param1["hintMC2"].visible = true;
            param1["hintMC2"].gotoAndStop("hard");
            param1["hintMC2"]["getTxt"].text = this.langLibArr[7];
            param1["hintMC2"]["hintTxt"].text = this.langLibArr[30];
            param1["hintMC2"]["iconMC1"].gotoAndStop("tensai");
            Central.main.showDynamicTooltip(param1["hintMC2"]["iconMC1"],String("<font size=\'16\'>" + this.langLibArr[24] + "</font>"),true);
            Central.main.showDynamicTooltip(param1["hintMC2"]["iconMC2"],String("<font size=\'16\'>" + this.langLibArr[25] + "</font>"),true);
            Central.main.showDynamicTooltip(param1["hintMC2"]["iconMC3"],String("<font size=\'16\'>" + this.langLibArr[26] + "</font>"),true);
            Central.main.showDynamicTooltip(param1["hintMC2"]["iconMC4"],String("<font size=\'16\'>" + this.langLibArr[29] + "</font>"),true);
            _loc2_ = 0;
            while(_loc2_ < this.ALL_STAGE_COMING_ARR.length)
            {
               _loc4_ = true;
               _loc5_ = false;
               _loc6_ = true;
               _loc3_ = 0;
               while(_loc3_ < this.ALL_STAGE_COMING_ARR[_loc2_].length)
               {
                  if(!this.ALL_STAGE_COMING_ARR[_loc2_][_loc3_])
                  {
                     _loc4_ = false;
                  }
                  _loc3_++;
               }
               param1["stage" + (_loc2_ + 1)].curStage = _loc2_ + 1;
               param1["stage" + (_loc2_ + 1)]["descTxt"].text = this.langStageArr[_loc2_];
               if(_loc4_)
               {
                  param1["stage" + (_loc2_ + 1)]["comeTxt"].text = this.ALL_STAGE_DATE_ARR[_loc2_][0];
                  param1["stage" + (_loc2_ + 1)].gotoAndStop("locked");
               }
               else
               {
                  if(this.checkStageProgress(this.curMode,_loc2_ + 1) == 100)
                  {
                     param1["stage" + (_loc2_ + 1)]["comeTxt"].htmlText = this.langLibArr[22];
                  }
                  else
                  {
                     param1["stage" + (_loc2_ + 1)]["comeTxt"].htmlText = "<font color=\'#00CCFF\'>" + this.langLibArr[23].replace("[percentage]",this.checkStageProgress(this.curMode,_loc2_ + 1)) + "</font>";
                  }
                  if(this.examReqArr[this.curMode][_loc2_][0] != 0)
                  {
                     param1["stage" + (_loc2_ + 1)]["bgMC"].gotoAndStop(_loc2_ + 2);
                  }
                  else
                  {
                     param1["stage" + (_loc2_ + 1)].gotoAndStop("locked");
                  }
               }
               _loc3_ = 0;
               while(_loc3_ < this.ALL_STAGE_NEW_ARR[_loc2_].length)
               {
                  if(this.ALL_STAGE_NEW_ARR[_loc2_][_loc3_])
                  {
                     _loc5_ = true;
                  }
                  if(this.examCompleteArr[this.curMode][_loc2_][_loc3_] == 0)
                  {
                     _loc6_ = false;
                  }
                  _loc3_++;
               }
               if(_loc6_)
               {
                  param1["stage" + (_loc2_ + 1)]["tickMC"].visible = true;
               }
               else
               {
                  param1["stage" + (_loc2_ + 1)]["tickMC"].visible = false;
               }
               if(_loc5_)
               {
                  param1["stage" + (_loc2_ + 1)]["newMC"].visible = true;
               }
               else
               {
                  param1["stage" + (_loc2_ + 1)]["newMC"].visible = false;
               }
               _loc2_++;
            }
         }
         else
         {
            param1["titleMC"].gotoAndStop("easy1");
            param1["hintMC"].visible = true;
            param1["hintMC2"].visible = false;
            param1["hintMC"]["getTxt"].text = this.langLibArr[7];
            param1["hintMC"]["iconMC1"].gotoAndStop("normal");
            Central.main.showDynamicTooltip(param1["hintMC"]["iconMC1"],String("<font size=\'16\'>" + this.langLibArr[27] + "</font>"),true);
            Central.main.showDynamicTooltip(param1["hintMC"]["iconMC2"],String("<font size=\'16\'>" + this.langLibArr[28] + "</font>"),true);
            if(!this.EasyMode)
            {
               param1["maskMC"].gotoAndStop("show");
               _loc2_ = 0;
               while(_loc2_ < this.ALL_STAGE_COMING_ARR.length)
               {
                  _loc4_ = false;
                  _loc5_ = false;
                  _loc6_ = false;
                  param1["stage" + (_loc2_ + 1)].curStage = _loc2_ + 1;
                  param1["stage" + (_loc2_ + 1)]["descTxt"].text = this.langStageArr[_loc2_];
                  param1["stage" + (_loc2_ + 1)]["comeTxt"].text = this.ALL_STAGE_DATE_ARR[_loc2_][0];
                  param1["stage" + (_loc2_ + 1)]["comeTxt"].visible = false;
                  param1["stage" + (_loc2_ + 1)].gotoAndStop("locked");
                  param1["stage" + (_loc2_ + 1)]["tickMC"].visible = false;
                  param1["stage" + (_loc2_ + 1)]["newMC"].visible = false;
                  _loc2_++;
               }
            }
            else
            {
               _loc2_ = 0;
               while(_loc2_ < this.ALL_STAGE_COMING_ARR.length)
               {
                  _loc4_ = false;
                  _loc5_ = false;
                  _loc6_ = true;
                  param1["stage" + (_loc2_ + 1)].curStage = _loc2_ + 1;
                  param1["stage" + (_loc2_ + 1)]["descTxt"].text = this.langStageArr[_loc2_];
                  if(_loc4_)
                  {
                     param1["stage" + (_loc2_ + 1)]["comeTxt"].text = this.ALL_STAGE_DATE_ARR[_loc2_][0];
                     param1["stage" + (_loc2_ + 1)].gotoAndStop("locked");
                  }
                  else
                  {
                     if(this.checkStageProgress(this.curMode,_loc2_ + 1) == 100)
                     {
                        param1["stage" + (_loc2_ + 1)]["comeTxt"].htmlText = this.langLibArr[22];
                     }
                     else
                     {
                        param1["stage" + (_loc2_ + 1)]["comeTxt"].htmlText = "<font color=\'#00CCFF\'>" + this.langLibArr[23].replace("[percentage]",this.checkStageProgress(this.curMode,_loc2_ + 1)) + "</font>";
                     }
                     if(Boolean(this.examReqArr[0][_loc2_][0]) || Boolean(this.examReqArr[1][_loc2_][0]))
                     {
                        param1["stage" + (_loc2_ + 1)]["bgMC"].gotoAndStop(_loc2_ + 2);
                     }
                     else
                     {
                        param1["stage" + (_loc2_ + 1)].gotoAndStop("locked");
                     }
                  }
                  _loc3_ = 0;
                  while(_loc3_ < this.ALL_STAGE_NEW_ARR[_loc2_].length)
                  {
                     if(this.examCompleteArr[this.curMode][_loc2_][_loc3_] == 0)
                     {
                        _loc6_ = false;
                     }
                     _loc3_++;
                  }
                  if(_loc6_)
                  {
                     param1["stage" + (_loc2_ + 1)]["tickMC"].visible = true;
                  }
                  else
                  {
                     param1["stage" + (_loc2_ + 1)]["tickMC"].visible = false;
                  }
                  param1["stage" + (_loc2_ + 1)]["newMC"].visible = false;
                  _loc2_++;
               }
            }
         }
      }
      
      private function checkStageProgress(param1:uint, param2:uint) : uint
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         _loc3_ = 0;
         while(_loc3_ < this.examCompleteArr[param1][param2 - 1].length)
         {
            _loc4_++;
            if(this.examCompleteArr[param1][param2 - 1][_loc3_])
            {
               _loc5_++;
            }
            _loc3_++;
         }
         return uint(_loc5_ * 100 / _loc4_);
      }
      
      public function stageMcCreateBtn(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:Boolean = false;
         var _loc5_:String = null;
         param1.stop();
         this.updateStageBtn(this.curMode,this.curStage);
         this.updateDetail();
         this["panel"]["stageMc"].filters = null;
         this["panel"]["stageMc"]["maskMC"].visible = true;
         this["panel"]["stageMc"]["maskMC"].buttonMode = true;
         if(this.HardMode)
         {
            if(this.finishHardFlag)
            {
               this["panel"]["stageMc"]["maskMC"].buttonMode = false;
               this["panel"]["stageMc"]["maskMC"].gotoAndStop(Timeline.SHOW);
            }
            else
            {
               this["panel"]["stageMc"]["maskMC"].addEventListener(MouseEvent.CLICK,this.gotoHardMode);
            }
         }
         else if(this.finishEasyFlag)
         {
            this["panel"]["stageMc"]["maskMC"].buttonMode = false;
            this["panel"]["stageMc"]["maskMC"].gotoAndStop(Timeline.SHOW);
         }
         else
         {
            this["panel"]["stageMc"]["maskMC"].addEventListener(MouseEvent.CLICK,this.gotoEasyMode);
         }
         this["panel"]["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         if(this.examCompleteArr[HARD_MODE][0][0] != 0 && !this.HardMode && !this.finishHardFlag && Central.main.dayleft == -1)
         {
            _loc5_ = this.langLibArr[32];
            Central.main.showOk(_loc5_,this.confirmActivateHM);
         }
         else if(this.HardModePopUp && !this.selectSPClassFlag)
         {
            this.HardModePopUp = false;
            _loc5_ = this.langLibArr[31];
            Central.main.showConfirmation(_loc5_,this.confirmActivateHM,this.notConfirmActivateHM);
         }
         else if(this.HardModeDeadline && !this.selectSPClassFlag)
         {
            _loc5_ = this.langLibArr[33];
            Central.main.showOk(_loc5_,SJENoticeOk);
         }
      }
      
      private function changeStage(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = null;
         if(param1 == null)
         {
            if(this.curMode == EASY_MODE)
            {
               _loc2_ = this["panel"]["stageMc"]["stage" + this.lastEasyStage];
            }
            else
            {
               _loc2_ = this["panel"]["stageMc"]["stage" + this.lastHardStage];
            }
         }
         else
         {
            _loc2_ = param1.currentTarget.parent;
         }
         _loc2_.gotoAndStop("selected");
         this.curStage = _loc2_.curStage;
         this.curPart = 1;
         var _loc3_:uint = 0;
         while(_loc3_ < this.examCompleteArr[this.curMode][this.curStage - 1].length)
         {
            if(this.examCompleteArr[this.curMode][this.curStage - 1][_loc3_] == 0 && !this.ALL_STAGE_COMING_ARR[this.curStage - 1][_loc3_])
            {
               this.curPart = _loc3_ + 1;
               break;
            }
            _loc3_++;
         }
         this.updateStageBtn(this.curMode,this.curStage);
         this.cleanTabDetail();
         this.updateTabDetail();
      }
      
      private function updateStageBtn(param1:uint, param2:uint) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         var _loc6_:String = null;
         var _loc7_:Boolean = false;
         _loc5_ = this["panel"]["stageMc"];
         _loc3_ = 0;
         while(_loc3_ < this.ALL_STAGE_COMING_ARR.length)
         {
            _loc7_ = true;
            _loc4_ = 0;
            while(_loc4_ < this.ALL_STAGE_COMING_ARR[_loc3_].length)
            {
               if(!this.ALL_STAGE_COMING_ARR[_loc3_][_loc4_])
               {
                  _loc7_ = false;
               }
               _loc4_++;
            }
            if(param1 == EASY_MODE && !this.EasyMode)
            {
               _loc6_ = "disable";
            }
            else if(this.TestMode && param2 - 1 != _loc3_)
            {
               _loc6_ = "enable";
            }
            else if(!_loc7_ && this.examReqArr[this.curMode][_loc3_][0] == 0)
            {
               _loc6_ = "disable";
            }
            else if(!_loc7_ && param2 - 1 != _loc3_)
            {
               _loc6_ = "enable";
            }
            else if(_loc7_)
            {
               _loc6_ = "disable";
            }
            else
            {
               _loc6_ = "selected";
            }
            if(_loc6_ == "enable")
            {
               if(!_loc5_["stage" + String(_loc3_ + 1)]["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].buttonMode = true;
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].addEventListener(MouseEvent.CLICK,this.changeStage);
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.stageOverEffect);
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.stageOutEffect);
               }
               _loc5_["stage" + String(_loc3_ + 1)].gotoAndStop("enable");
            }
            else if(_loc6_ == "disable" || _loc6_ == "selected")
            {
               if(_loc5_["stage" + String(_loc3_ + 1)]["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].buttonMode = false;
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].removeEventListener(MouseEvent.CLICK,this.changeStage);
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.stageOverEffect);
                  _loc5_["stage" + String(_loc3_ + 1)]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.stageOutEffect);
               }
               if(_loc6_ == "selected")
               {
                  _loc5_["stage" + String(_loc3_ + 1)].gotoAndStop("selected");
               }
            }
            _loc3_++;
         }
      }
      
      private function cleanTabDetail() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = this["panel"]["rightPanel"]["tabMc"];
         _loc1_ = 0;
         while(_loc1_ < 5)
         {
            _loc2_["tab" + (_loc1_ + 1)].visible = false;
            _loc1_++;
         }
         _loc2_["titleTxt"].text = "";
         _loc2_["completeMC"].visible = false;
         _loc2_["msgTxt"].text = "";
      }
      
      private function cleanTab(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         param1["newMC"].visible = false;
         param1["dateTxt"].visible = false;
         param1["lockMC"].visible = false;
         param1["tickMC"].visible = false;
      }
      
      private function updateTabDetail() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = this["panel"]["rightPanel"]["tabMc"];
         _loc1_ = 0;
         while(_loc1_ < 5)
         {
            _loc2_["tab" + (_loc1_ + 1)].visible = false;
            _loc1_++;
         }
         _loc2_["tab1"].curPart = 1;
         _loc2_["tab2"].curPart = 2;
         _loc2_["tab3"].curPart = 1;
         _loc2_["tab4"].curPart = 2;
         _loc2_["tab5"].curPart = 3;
         this.updateTab();
         this.updateDetail();
      }
      
      private function changeTab(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = param1.currentTarget.parent;
         this.curPart = _loc2_.curPart;
         this.curCharpter = (this.curStage - 1) * 2 + this.curPart - 1;
         this.updateTab();
         this.updateDetail();
      }
      
      private function updateTab() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 0;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:uint = uint(this.ALL_STAGE_NEW_ARR[this.curStage - 1].length);
         var _loc8_:MovieClip = this["panel"]["rightPanel"]["tabMc"];
         if(_loc7_ == 2)
         {
            _loc8_["tab1"].visible = true;
            _loc8_["tab2"].visible = true;
            _loc2_ = 1;
         }
         else if(_loc7_ == 3)
         {
            _loc8_["tab3"].visible = true;
            _loc8_["tab4"].visible = true;
            _loc8_["tab5"].visible = true;
            _loc2_ = 3;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc7_)
         {
            _loc3_ = this["panel"]["rightPanel"]["tabMc"]["tab" + (_loc1_ + _loc2_)];
            _loc4_ = uint(_loc3_.curCharpter);
            _loc5_ = Boolean(this.ALL_STAGE_COMING_ARR[this.curStage - 1][_loc1_]);
            _loc6_ = Boolean(this.ALL_STAGE_NEW_ARR[this.curStage - 1][_loc1_]);
            if(this.ALL_STAGE_COMING_ARR[this.curStage - 1][_loc1_])
            {
               _loc3_["newMC"].visible = true;
            }
            else
            {
               _loc3_["newMC"].visible = false;
            }
            if(_loc5_ && !this.TestMode)
            {
               _loc3_.gotoAndStop("unselect");
               _loc3_["clickMask"].buttonMode = false;
               if(_loc3_["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_["clickMask"].removeEventListener(MouseEvent.CLICK,this.changeTab);
               }
            }
            else if(this.curPart == _loc1_ + 1)
            {
               _loc3_.gotoAndStop("select");
               _loc3_["clickMask"].buttonMode = false;
               if(_loc3_["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_["clickMask"].removeEventListener(MouseEvent.CLICK,this.changeTab);
               }
            }
            else
            {
               _loc3_.gotoAndStop("unselect");
               _loc3_["clickMask"].buttonMode = true;
               if(!_loc3_["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_["clickMask"].addEventListener(MouseEvent.CLICK,this.changeTab);
               }
            }
            this.cleanTab(_loc3_);
            _loc3_["dateTxt"].text = this.ALL_STAGE_DATE_ARR[this.curStage - 1][_loc1_];
            _loc3_["chapTxt"].text = this.langChapterArr[(this.curStage - 1) * 2 + _loc1_];
            if(_loc6_)
            {
               _loc3_["newMC"].visible = true;
            }
            if(_loc5_)
            {
               _loc3_["dateTxt"].visible = true;
               _loc3_["lockMC"].visible = true;
               _loc3_["chapTxt"].visible = true;
            }
            else if(Central.main.getMainChar().getLevel() >= 60 && Boolean(this.examReqArr[this.curMode][this.curStage - 1][_loc1_]))
            {
               _loc3_["chapTxt"].visible = true;
            }
            if(this.examCompleteArr[this.curMode][this.curStage - 1][_loc1_])
            {
               _loc3_["tickMC"].visible = true;
            }
            _loc1_++;
         }
      }
      
      private function updateDetail() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:MovieClip = this["panel"]["rightPanel"]["tabMc"];
         this.selectedMission = Central.main.MISSION_DATA[this.EXAM_SPECIAL_JOUNIN_ARR[this.curMode][(this.curStage - 1) * 2 + this.curPart - 1]];
         this.curCharpter = (this.curStage - 1) * 2 + this.curPart;
         _loc4_.gotoAndStop("stage" + this.curCharpter);
         _loc4_["titleTxt"].text = "curStage:  " + this.curStage + "   curPart  " + this.curPart;
         _loc4_["titleTxt"].text = this.selectedMission.name;
         _loc4_["completeMC"].visible = false;
         _loc4_["msgTxt"].text = this.selectedMission.description;
         Central.main.hideDynamicTooltip(_loc4_["ttMC"]);
         Central.main.hideDynamicTooltip(_loc4_["btnClaim"]);
         Central.main.showDynamicTooltip(_loc4_["ttMC"],String("<font size=\'16\'>" + this.selectedMission.description + "</font>"),true);
         _loc4_["requireMC"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         _loc4_["lvMC"]["txt"].text = 60;
         _loc4_["stageTick"].visible = false;
         _loc4_["stageAlert"].visible = false;
         _loc4_["stageTick"].visible = false;
         var _loc5_:Object = this.examStatus[this.selectedMission.id];
         var _loc6_:Object = _loc5_["requirements"];
         if(_loc6_ != null)
         {
            _loc2_ = _loc6_["quests"];
            if(this.curPart == 2)
            {
               _loc3_ = this.langChapterArr[this.curPart - 2];
            }
            else if(this.curStage != 1)
            {
               _loc3_ = this.langStageArr[this.curStage - 2];
            }
            _loc3_ = this.langLibArr[7 + this.curCharpter - 1];
            if(this.examReqArr[this.curMode][this.curStage - 1][this.curPart - 1])
            {
               _loc4_["stageAlert"].visible = false;
               _loc4_["stageTick"].visible = true;
               _loc4_["stageMC"].htmlText = "<font color=\'#00FF99\'>" + _loc3_ + "</font>";
            }
            else
            {
               _loc4_["stageAlert"].visible = true;
               _loc4_["stageTick"].visible = false;
               _loc4_["stageMC"].htmlText = "<font color=\'#FF0000\'>" + _loc3_ + "</font>";
            }
         }
         else
         {
            _loc4_["stageMC"].text = "";
         }
         if(Central.main.getMainChar().getLevel() >= 60)
         {
            _loc4_["lvTick"].visible = true;
            _loc4_["lvAlert"].visible = false;
         }
         else
         {
            _loc4_["lvTick"].visible = false;
            _loc4_["lvAlert"].visible = true;
         }
         if(this.examCompleteArr[this.curMode][this.curStage - 1][this.curPart - 1])
         {
            _loc4_["completeMC"].visible = true;
         }
         if(this.TestMode)
         {
            this.enableButton(_loc4_["btnClaim"],this.acceptMission,ButtonData.START);
         }
         else if(this.curMode == EASY_MODE && this.finishEasyFlag || this.curMode == HARD_MODE && this.finishHardFlag)
         {
            this.disableButton(_loc4_["btnClaim"],this.acceptMission,ButtonData.START);
            Central.main.showDynamicTooltip(_loc4_["btnClaim"],String("<font size=\'16\'>" + Central.main.langLib.get(1435) + "</font>"),true);
         }
         else if(Central.main.getMainChar().getLevel() < 60)
         {
            this.disableButton(_loc4_["btnClaim"],this.acceptMission,ButtonData.START);
            Central.main.showDynamicTooltip(_loc4_["btnClaim"],String("<font size=\'16\'>" + Central.main.langLib.get(187) + "</font>"),true);
         }
         else if(!this.examReqArr[this.curMode][this.curStage - 1][this.curPart - 1])
         {
            this.disableButton(_loc4_["btnClaim"],this.acceptMission,ButtonData.START);
         }
         else
         {
            this.enableButton(_loc4_["btnClaim"],this.acceptMission,ButtonData.START);
         }
      }
      
      private function stageOverEffect(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget.parent;
         _loc2_.gotoAndStop("mover");
      }
      
      private function stageOutEffect(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget.parent;
         _loc2_.gotoAndStop("enable");
      }
      
      private function acceptMission(param1:MouseEvent) : void
      {
         if(this.TestMode)
         {
            Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
            this.onExit();
            return;
         }
         if(Central.main.getMainChar().getLevel() < 60)
         {
            Central.main.showInfo(Central.main.langLib.get(187));
            return;
         }
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
         this.onExit();
         Central.main.stopMusic();
      }
      
      private function startMission(param1:Object) : void
      {
         this._pendingMissionSwf = param1;
         if(Central.skillProfiles != null && Central.skillProfiles["hunting"] != null)
         {
            Central.main.getMainChar().setSkillList((Central.skillProfiles["hunting"] as Array).concat(),this.applyMissionPartyProfile);
         }
         else
         {
            this.applyMissionPartyProfile();
         }
      }
      
      private function applyMissionPartyProfile() : void
      {
         Central.main.applyProfileToParty("hunting",this.launchMissionBattle);
      }
      
      private function launchMissionBattle() : void
      {
         Central.mission.setMission(this.selectedMission.id,this._pendingMissionSwf["swf/mission/" + this.selectedMission.swfName + ".swf"]);
         Central.mission.start();
      }
      
      private function clearStageMc() : void
      {
      }
      
      private function updateExamList() : void
      {
      }
      
      private function getLastStage() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         var _loc5_:uint = 0;
         this.curStage = 1;
         this.curPart = 1;
         this.lastEasyStage = 1;
         this.lastEasyPart = 1;
         this.lastHardStage = 1;
         this.lastHardPart = 1;
         _loc1_ = 0;
         while(_loc1_ < 2)
         {
            _loc4_ = false;
            _loc2_ = 0;
            while(_loc2_ < 6)
            {
               if(_loc2_ == 5)
               {
                  _loc5_ = 3;
               }
               else
               {
                  _loc5_ = 2;
               }
               _loc3_ = 0;
               while(_loc3_ < _loc5_)
               {
                  if(!_loc4_)
                  {
                     this.selectedMission = Central.main.MISSION_DATA[this.EXAM_SPECIAL_JOUNIN_ARR[_loc1_][_loc2_ * 2 + _loc3_]];
                     if(!this.ALL_STAGE_COMING_ARR[_loc2_][_loc3_])
                     {
                        if(_loc1_ == EASY_MODE)
                        {
                           this.lastEasyStage = _loc2_ + 1;
                           this.lastEasyPart = _loc3_ + 1;
                        }
                        else
                        {
                           this.lastHardStage = _loc2_ + 1;
                           this.lastHardPart = _loc3_ + 1;
                        }
                     }
                     else
                     {
                        _loc4_ = true;
                     }
                     if(uint(Central.main.getMainChar().checkMissionRecord(this.selectedMission.id).success) == 0 && !_loc4_)
                     {
                        _loc4_ = true;
                        if(_loc1_ == EASY_MODE)
                        {
                           this.lastEasyStage = _loc2_ + 1;
                           this.lastEasyPart = _loc3_ + 1;
                        }
                        else
                        {
                           this.lastHardStage = _loc2_ + 1;
                           this.lastHardPart = _loc3_ + 1;
                        }
                     }
                  }
                  _loc3_++;
               }
               _loc2_++;
            }
            _loc1_++;
         }
         if(this.lastHardStage > this.lastEasyStage)
         {
            this.lastEasyStage = this.lastHardStage;
            this.lastEasyPart = this.lastHardPart;
         }
         else if(this.lastHardStage == this.lastEasyStage)
         {
            if(this.lastHardPart > this.lastEasyPart)
            {
               this.lastEasyPart = this.lastHardPart;
            }
         }
         if(this.finishEasyFlag)
         {
            this.lastEasyStage = 6;
            this.lastEasyPart = 3;
         }
         if(this.finishHardFlag)
         {
            this.lastHardStage = 6;
            this.lastHardPart = 3;
         }
      }
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = false;
         param1.gotoAndStop(1);
         if(param1.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            param1.removeEventListener(MouseEvent.MOUSE_OUT,this.mouseOutEffect);
         }
         if(param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.removeEventListener(MouseEvent.MOUSE_OVER,this.mouseOverEffect);
         }
         if(param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
         }
         if(param3 != null && param3 != "")
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
         param1.filters = [this.dimFilter];
      }
      
      private function enableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = true;
         param1.gotoAndStop(1);
         if(!param1.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            param1.addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutEffect);
         }
         if(!param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverEffect);
         }
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.addEventListener(MouseEvent.CLICK,param2);
         }
         if(param3 != null && param3 != "")
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
         param1.filters = null;
      }
      
      private function mouseOutEffect(param1:MouseEvent = null) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      private function mouseOverEffect(param1:MouseEvent = null) : void
      {
         param1.currentTarget.gotoAndStop(2);
      }
      
      public function onShowGetReward(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:String = null;
         this.spClass = param1.thisType;
         param1["panelMC"]["titleTxt"].text = Central.main.langLib.get(1433);
         param1["panelMC"]["displayTxt"].text = Central.main.langLib.get(1393);
         param1["panelMC"]["iconMC1"].gotoAndStop(this.spClass);
         _loc2_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,CLASS_SKILL_ARR[this.spClass - 1]);
         _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,"skill345");
         Out.debug("JN Class: ",String(_loc2_));
         Out.debug("JN Skill: ",String(_loc3_));
         if(Central.main.getMainChar().getGender() == 1)
         {
            param1["panelMC"]["iconMC3"].gotoAndStop(2);
            _loc4_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,"set1091");
            Out.debug("JN Set 1091: ",String(_loc4_));
         }
         else
         {
            _loc4_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,"set1090");
            Out.debug("JN Set 1090: ",String(_loc4_));
         }
         Central.main.showDynamicTooltip(param1["panelMC"]["iconMC1"],String("<font size=\'16\'>" + _loc2_ + "</font>"),true);
         Central.main.showDynamicTooltip(param1["panelMC"]["iconMC2"],String("<font size=\'16\'>" + _loc3_ + "</font>"),true);
         Central.main.showDynamicTooltip(param1["panelMC"]["iconMC3"],String("<font size=\'16\'>" + _loc4_ + "</font>"),true);
         if(!this.finishHardFlag)
         {
            param1["panelMC"]["iconMC2"].visible = false;
            param1["panelMC"]["iconMC3"].visible = false;
            param1["panelMC"]["addMC1"].visible = false;
            param1["panelMC"]["addMC2"].visible = false;
            param1["panelMC"]["iconMC1"].x = param1["panelMC"]["iconMC2"].x;
         }
         else if(this.finishHardFlag && Central.main.getMainChar().getData(DBCharacterData.CONTROL) != 0)
         {
            param1["panelMC"]["iconMC1"].visible = false;
            param1["panelMC"]["addMC2"].visible = false;
            param1["panelMC"]["iconMC2"].x = param1["panelMC"]["iconMC1"].x;
            param1["panelMC"]["iconMC2"].x += 40;
            param1["panelMC"]["iconMC3"].x -= 40;
            param1["panelMC"]["addMC1"].x += (param1["panelMC"]["addMC2"].x - param1["panelMC"]["addMC1"].x) / 2;
         }
         Central.main.initButton(param1["panelMC"]["btnGo"],this.gotoGetReward,ButtonData.CONFIRM);
         param1["panelMC"]["btnClose"].addEventListener(MouseEvent.CLICK,this.gotoGetReward);
      }
      
      private function gotoGetReward(param1:MouseEvent = null) : void
      {
         var _loc2_:uint = this.spClass;
         this["panel"]["rewardAni"].gotoAndStop(Timeline.IDLE);
         if(Central.main.getMainChar().getData(DBCharacterData.CONTROL) != 0)
         {
            _loc2_ = 0;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.SJClassSelect",[Central.main.account.getAccountSessionKey(),_loc2_],this.onAmfSPClassResult);
      }
      
      private function onAmfSPClassResult(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            if(!this.finishHardFlag)
            {
               Central.main.getMainChar().updateData(DBCharacterData.RANK,6);
               Central.sns.publishFeed(SNSData.FEED_SJ_NORMAL);
            }
            else
            {
               Central.main.getMainChar().updateData(DBCharacterData.RANK,7);
               Central.sns.publishFeed(SNSData.FEED_SJ_TENSAI);
               Central.main.getMainChar().addNewSkill("skill345");
               if(Central.main.getMainChar().getGender() == 0)
               {
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,"set1090");
               }
               else
               {
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,"set1091");
               }
            }
            if(Central.main.getMainChar().getData(DBCharacterData.CONTROL) == 0)
            {
               _loc2_ = new Array();
               Central.main.getMainChar().updateData(DBCharacterData.CONTROL,this.spClass);
               Central.main.getMainChar().setClassSkillListArr(CLASS_SKILL_ARR[this.spClass - 1]);
               Central.main.getMainChar().setSkillList(Central.main.getMainChar().getClassSkillListArr());
               _loc2_.push("swf/skills/" + Central.main.SKILL_DATA[CLASS_SKILL_ARR[this.spClass - 1]].swfName + ".swf");
               Out.debug(this,"getBuyResponse :: swf path >> " + "swf/skills/" + Central.main.SKILL_DATA[CLASS_SKILL_ARR[this.spClass - 1]].swfName + ".swf");
               Central.main.loadSwf(_loc2_,this.updateSkillSwf);
            }
            if(this.HardModePopUp)
            {
               this.HardModePopUp = false;
               _loc3_ = _loc3_ = this.langLibArr[31];
               Central.main.showConfirmation(_loc3_,this.confirmActivateHM,this.notConfirmActivateHM);
            }
         }
      }
      
      public function updateSkillSwf(param1:Object = null, param2:Object = null) : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         Central.main.getMainChar().clearClassSkillSwfArr();
         _loc4_ = Central.main.getMainChar().getClassSkillListArr();
         _loc5_ = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(param1 != null)
            {
               if(!Central.skill.hasClassSkill(_loc4_[_loc5_]))
               {
                  Central.skill.setClassSkill(_loc4_[_loc5_],param1["swf/skills/" + Central.main.SKILL_DATA[_loc4_[_loc5_]].swfName + ".swf"]);
               }
            }
            _loc3_ = Central.skill.getClassSkill(_loc4_[_loc5_]);
            Central.main.getMainChar().setClassSkillSwf(_loc3_);
            _loc5_++;
         }
         Central.main.getMainChar().customizeCharacter();
      }
      
      private function onSPClassResult() : void
      {
         if(Central.main.MISSION_DATA[this.EXAM_SPECIAL_JOUNIN_ARR[1][12]].success)
         {
            Central.main.getMainChar().updateData(DBCharacterData.RANK,7);
            Central.main.getMainChar().addNewSkill("skill345");
            if(Central.main.getMainChar().getGender() == 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,"set1090");
            }
            else
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,"set1091");
            }
         }
         else
         {
            Central.main.getMainChar().updateData(DBCharacterData.RANK,6);
         }
         Central.main.getMainChar().updateData(DBCharacterData.CONTROL,this.spClass);
         Central.main.getMainChar().setClassSkillListArr(CLASS_SKILL_ARR[this.spClass - 1]);
         Central.main.getMainChar().setSkillList(Central.main.getMainChar().getClassSkillListArr());
         Central.main.tracking.trackClick("Lv60Class",this.spClass);
         Central.main.callJS("publishFeed",SNSData.FEED_SJ_TENSAI);
         Central.main.MISSION_DATA[this.EXAM_SPECIAL_JOUNIN_ARR[1][12]].success = 1;
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame48() : *
      {
         this.onShow(this);
      }
      
      internal function frame80() : *
      {
         this.onExit();
      }
      
      internal function frame81() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

