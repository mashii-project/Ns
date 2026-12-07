package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#333333", frameRate="24")]
   public class JouninExamPanel extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var EXAM_JOUNIN_ARR:Array;
      
      private var EXAM_JOUNIN_FINISH_ARR:Array = [0,0,0,0,0];
      
      private var comingsoon:Array = [0,0,0,0,0];
      
      private var curStage:int;
      
      private var selectedMission:Object;
      
      private var langStageArr:Array = new Array();
      
      private var langDecArr:Array = new Array();
      
      private var _pendingMissionSwf:Object;
      
      public function JouninExamPanel()
      {
         this.EXAM_JOUNIN_ARR = Data.EXAM_JOUNIN_ARR;
         addFrameScript(0,this.frame1,7,this.frame8,33,this.frame34,42,this.frame43,43,this.frame44);
         super();
         this.langStageArr = Central.main.langLib.get(1424);
         this.langDecArr = Central.main.langLib.get(1593);
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_EVENT,"Level " + Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_EXAM_JOUNIN);
         this.show();
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function onShow(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleX = 0.75;
            param1.scaleY = 0.75;
            param1.x += 115;
         }
         this.getLastStage();
         this.updateDetail();
         param1["titleTxt1"].text = this.langDecArr[0];
         param1["stageMc"].gotoAndPlay("idle");
      }
      
      private function getLastStage() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.EXAM_JOUNIN_ARR.length)
         {
            this.selectedMission = Central.main.MISSION_DATA[this.EXAM_JOUNIN_ARR[_loc1_]];
            if(uint(Central.main.getMainChar().checkMissionRecord(this.selectedMission.id).success) == 1)
            {
               this.EXAM_JOUNIN_FINISH_ARR[_loc1_] = 1;
            }
            _loc1_++;
         }
         this.curStage = this.EXAM_JOUNIN_FINISH_ARR.indexOf(0);
         _loc1_ = this.curStage + 1;
         while(_loc1_ < this.EXAM_JOUNIN_FINISH_ARR.length)
         {
            this.comingsoon[_loc1_] = 1;
            _loc1_++;
         }
      }
      
      public function stageMcInit(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:int = int(this.EXAM_JOUNIN_FINISH_ARR.indexOf(0));
         _loc2_ = 0;
         while(_loc2_ < this.EXAM_JOUNIN_FINISH_ARR.length)
         {
            param1["stage" + (_loc2_ + 1)].curStage = _loc2_;
            param1["stage" + (_loc2_ + 1)]["descTxt"].text = this.langStageArr[_loc2_];
            param1["stage" + (_loc2_ + 1)]["bgMC"].gotoAndStop(_loc2_ + 2);
            if(this.EXAM_JOUNIN_FINISH_ARR[_loc2_] == 1)
            {
               param1["stage" + (_loc2_ + 1)]["tickMC"].visible = true;
            }
            else
            {
               param1["stage" + (_loc2_ + 1)]["tickMC"].visible = false;
            }
            _loc2_++;
         }
         _loc3_ = uint(_loc4_ + 1);
         while(_loc3_ < this.EXAM_JOUNIN_FINISH_ARR.length)
         {
            param1["stage" + (_loc3_ + 1)]["bgMC"].gotoAndStop(1);
            param1["stage" + (_loc3_ + 1)].gotoAndStop("locked");
            _loc3_++;
         }
         param1["hintMC"]["getTxt"].text = this.langDecArr[2];
         Central.main.showDynamicTooltip(param1["hintMC"]["iconMC1"],String("<font size=\'16\'>" + this.langDecArr[1] + "</font>"));
         Central.main.showDynamicTooltip(param1["hintMC"]["iconMC2"],String("<font size=\'16\'>" + this.langDecArr[3] + "</font>"));
      }
      
      public function stageMcCreateBtn(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         param1.stop();
         this["panel"]["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         this.updateStageBtn();
      }
      
      private function changeStage(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = param1.currentTarget.parent;
         _loc2_.gotoAndStop("selected");
         this.curStage = _loc2_.curStage;
         this.updateStageBtn();
         this.cleanDetail();
         this.updateDetail();
      }
      
      private function updateStageBtn() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = this["panel"]["stageMc"];
         _loc1_ = 0;
         while(_loc1_ < 5)
         {
            if(_loc1_ == this.curStage)
            {
               if(_loc3_["stage" + (_loc1_ + 1)]["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].buttonMode = false;
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].removeEventListener(MouseEvent.CLICK,this.changeStage);
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.stageOverEffect);
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.stageOutEffect);
               }
               _loc3_["stage" + (_loc1_ + 1)].gotoAndStop("selected");
            }
            else if(this.comingsoon[_loc1_] == 1)
            {
               _loc3_["stage" + (_loc1_ + 1)]["clickMask"].buttonMode = false;
               _loc3_["stage" + (_loc1_ + 1)]["clickMask"].removeEventListener(MouseEvent.CLICK,this.changeStage);
               _loc3_["stage" + (_loc1_ + 1)]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.stageOverEffect);
               _loc3_["stage" + (_loc1_ + 1)]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.stageOutEffect);
            }
            else
            {
               if(!_loc3_["stage" + (_loc1_ + 1)]["clickMask"].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].buttonMode = true;
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].addEventListener(MouseEvent.CLICK,this.changeStage);
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.stageOverEffect);
                  _loc3_["stage" + (_loc1_ + 1)]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.stageOutEffect);
               }
               _loc3_["stage" + (_loc1_ + 1)].gotoAndStop("enable");
            }
            _loc1_++;
         }
      }
      
      private function cleanDetail() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = this["panel"]["rightPanel"]["tabMc"];
         _loc2_["titleTxt"].text = "";
         _loc2_["completeMC"].visible = false;
         _loc2_["msgTxt"].text = "";
      }
      
      private function updateDetail() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = this["panel"]["rightPanel"]["tabMc"];
         _loc2_.gotoAndStop("stage" + (this.curStage + 1));
         this.selectedMission = Central.main.MISSION_DATA[this.EXAM_JOUNIN_ARR[this.curStage]];
         _loc2_["titleTxt"].text = this.selectedMission.name;
         _loc2_["completeMC"].visible = false;
         _loc2_["msgTxt"].text = this.selectedMission.description;
         Central.main.hideDynamicTooltip(_loc2_["ttMC"]);
         Central.main.hideDynamicTooltip(_loc2_["btnClaim"]);
         Central.main.showDynamicTooltip(_loc2_["ttMC"],String("<font size=\'16\'>" + this.selectedMission.description + "</font>"),true);
         _loc2_["requireMC"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         _loc2_["lvMC"]["txt"].text = 40;
         if(Central.main.getMainChar().getLevel() >= 40)
         {
            _loc2_["lvTick"].visible = true;
            _loc2_["lvAlert"].visible = false;
         }
         else
         {
            _loc2_["lvTick"].visible = false;
            _loc2_["lvAlert"].visible = true;
         }
         if(this.EXAM_JOUNIN_FINISH_ARR[this.curStage])
         {
            _loc2_["completeMC"].visible = true;
            this.disableButton(_loc2_["btnClaim"],this.acceptMission,ButtonData.START);
            Central.main.showDynamicTooltip(_loc2_["btnClaim"],String("<font size=\'16\'>" + Central.main.langLib.get(1435) + "</font>"),true);
         }
         else if(Central.main.getMainChar().getLevel() < 40)
         {
            this.disableButton(_loc2_["btnClaim"],this.acceptMission,ButtonData.START);
            Central.main.showDynamicTooltip(_loc2_["btnClaim"],String("<font size=\'16\'>" + Central.main.langLib.get(187) + "</font>"),true);
         }
         else
         {
            this.enableButton(_loc2_["btnClaim"],this.acceptMission,ButtonData.START);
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
         if(Central.main.getMainChar().getLevel() < 40)
         {
            Central.main.showInfo(Central.main.langLib.get(187));
            return;
         }
         if(this.selectedMission.id == "msn135" || this.selectedMission.id == "msn136")
         {
            if(!(Boolean(Central.main.getPartyNpc()) && Central.main.getPartyNpc().length > 0 || Central.main.partyMembers.length > 0))
            {
               Central.main.showConfirmation(Central.main.langLib.get(1583),this.gotoRecruitFriend,this.acceptMissionAgain);
               return;
            }
         }
         this.onExit();
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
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
      
      private function gotoRecruitFriend() : void
      {
         this.onExit();
         Central.main.tracking.trackBuildingSelect("RecruitFriend");
         if(Central.main.Features.PANEL_RECRUIT_FRIEND_1)
         {
            Central.panel.getInstance().show("recruit_friends");
         }
         else if(Central.main.Features.PANEL_RECRUIT_FRIEND_2)
         {
            Central.panel.getInstance().show("recruit_friends_2");
         }
      }
      
      private function acceptMissionAgain() : void
      {
         this.onExit();
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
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
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame8() : *
      {
         this.onShow(this);
      }
      
      internal function frame34() : *
      {
         this.stop();
      }
      
      internal function frame43() : *
      {
         this.onExit();
      }
      
      internal function frame44() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

