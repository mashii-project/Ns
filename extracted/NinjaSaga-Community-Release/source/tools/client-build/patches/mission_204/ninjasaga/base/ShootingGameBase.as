package ninjasaga.base
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.ui.Mouse;
   import flash.utils.Timer;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   
   public class ShootingGameBase extends MovieClip
   {
      
      protected var mainScore:uint = 0;
      
      protected var mainCombo:uint = 0;
      
      protected var SCORE_HIT:uint = 1;
      
      protected var SCORE_COMBO:uint = 0;
      
      protected var SCORE_PENALTY:uint = 100;
      
      protected var PRICE_OF_TOKEN:uint = 30;
      
      protected var HEAD_ICON_START_X:uint = 85;
      
      protected var HEAD_ICON_END_X:uint = 560;
      
      protected var OBSTACLE_NAME_LIST:Array = ["enemy1","enemy2","enemy3","enemy4","enemy5","enemy6","enemy7","enemy8","enemy9","enemy10"];
      
      protected var OBSTACLE_STATE_LIST:Array = ["idle","idle","idle","idle","idle","idle","idle","idle","idle","idle"];
      
      protected var FULL_HEART_MAX:uint = 6;
      
      protected var FULL_HEART_NORMAL:uint = 4;
      
      protected var numFullHeart:* = this.FULL_HEART_NORMAL;
      
      protected var numCurrentHeart:* = this.FULL_HEART_NORMAL;
      
      protected var gameStage:uint = 0;
      
      protected var curPathPnt:uint = 0;
      
      protected var timeRequest:uint;
      
      protected var langMsnLib:Array = new Array();
      
      protected var checkingHit:* = false;
      
      protected var PATH_LIST_L1:Array = [10,1,100,20,1,75,30,1,75,40,1,75,60,2,75,70,1,75,80,2,75,90,1,100,100,3,50,110,1,100,120,2,100,150,100,1000,160,3,50,170,1,100,200,3,25,220,3,50,240,2,75,260,4,75,290,3,50];
      
      protected var PATH_LIST_L2:Array = [10,4,100,20,2,75,30,3,50,40,2,50,60,2,50,70,2,100,80,2,75,90,2,75,100,3,75,110,4,80,120,3,75,150,100,1000,160,3,50,170,2,40,200,4,100,220,6,25,240,2,75,260,4,75,290,5,50];
      
      protected var PATH_LIST_L3:Array = [10,8,60,20,4,75,30,3,100,40,2,75,60,3,75,70,3,75,80,3,75,90,4,75,100,4,75,110,5,100,120,2,100,130,3,50,140,3,750,149,100,1000,150,4,75,160,3,75,170,4,75,180,5,50,190,4,60,230,6,90,240,4,50,260,6,75,280,7,100];
      
      protected var PATH_LIST_ARR:Array = [this.PATH_LIST_L1,this.PATH_LIST_L2,this.PATH_LIST_L3];
      
      protected var numOfPass:uint = 0;
      
      protected var runningFlag:Boolean;
      
      protected var Path_Counter:uint = 0;
      
      private var ResultTimer:Timer;
      
      private var Timer_icon:Timer;
      
      protected var Timer_Tick:uint = 0;
      
      protected var Timer_Second:uint = 100;
      
      protected var Timer_Max_Tick:uint = 320;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var TimeUp:Boolean = false;
      
      public function ShootingGameBase()
      {
         super();
      }
      
      private function gotoShow() : void
      {
         this.gotoAndPlay("show");
      }
      
      public function gotoCount() : void
      {
         this["panelMC"].gotoAndPlay("count");
      }
      
      private function gotoExam() : void
      {
         this["panelMC"].gotoAndPlay("exam");
      }
      
      private function gotoReady() : void
      {
         this["panelMC"].gotoAndPlay("ready");
      }
      
      private function gotoComplete() : void
      {
         this["panelMC"].gotoAndPlay("complete");
      }
      
      public function gotoClear() : void
      {
         this["panelMC"].gotoAndPlay("clear");
      }
      
      private function gotoWin() : void
      {
         this["panelMC"].gotoAndPlay("win");
      }
      
      private function gotoLose() : void
      {
         this["panelMC"].gotoAndPlay("lose");
      }
      
      private function gotoHelp(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panelMC"]["instructionMC"];
         _loc2_.gotoAndPlay(2);
         this.onPause();
      }
      
      private function overHelp(param1:MouseEvent) : void
      {
         Mouse.show();
      }
      
      public function onCount() : void
      {
         var _loc1_:MovieClip = this["panelMC"];
         _loc1_.stop();
         _loc1_["countMC"].play();
      }
      
      public function onExam() : void
      {
         var _loc1_:MovieClip = this["panelMC"];
         _loc1_.stop();
         this.Path_Counter = 0;
         this.initGameTimer();
         Mouse.hide();
         var _loc2_:uint = 0;
         while(_loc2_ < this.OBSTACLE_STATE_LIST.length)
         {
            this.OBSTACLE_STATE_LIST[_loc2_] = "idle";
            _loc2_++;
         }
         if(!stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.addEventListener(MouseEvent.CLICK,this.handleHitTest);
            stage.addEventListener(MouseEvent.MOUSE_MOVE,this.replaceCursor);
         }
      }
      
      private function handleHitTest(param1:MouseEvent) : void
      {
         var _loc3_:uint = 0;
         if(stage != null)
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
         var _loc2_:MovieClip = this["panelMC"];
         _loc3_ = 0;
         while(_loc3_ < this.OBSTACLE_STATE_LIST.length)
         {
            if(this.OBSTACLE_STATE_LIST[_loc3_] == "wait")
            {
               if(_loc2_[this.OBSTACLE_NAME_LIST[_loc3_]].hitTestPoint(this.gjStageX(),this.gjStageY()))
               {
                  this.hitTarget(_loc3_);
                  break;
               }
            }
            _loc3_++;
         }
         if(stage != null)
         {
            stage.addEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
      }
      
      private function replaceCursor(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panelMC"];
         _loc2_["cursorMC"].x = mouseX - _loc2_["cursorMC"].width / 2;
         _loc2_["cursorMC"].y = mouseY - _loc2_["cursorMC"].height / 2;
         var _loc3_:uint = 0;
         while(_loc3_ < this.OBSTACLE_STATE_LIST.length)
         {
            if(_loc2_[this.OBSTACLE_NAME_LIST[_loc3_]].hitTestPoint(this.gjStageX(),this.gjStageY()))
            {
               if(this.OBSTACLE_STATE_LIST[_loc3_] == "wait")
               {
                  _loc2_["cursorMC"].gotoAndStop(2);
                  return;
               }
            }
            _loc3_++;
         }
         _loc2_["cursorMC"].gotoAndStop(1);
      }
      
      public function onIdle() : void
      {
         this.stop();
         this.gameStage = 1;
         this.langMsnLib = Central.main.langLib.get(1386);
         this.gotoShow();
      }
      
      public function onShow() : void
      {
         this.stop();
      }
      
      public function onExit() : void
      {
         this.stop();
      }
      
      public function onIntro() : void
      {
         var _loc2_:uint = 0;
         var _loc1_:MovieClip = this["panelMC"];
         _loc1_.stop();
         _loc1_["titleTxt"].text = this.langMsnLib[0];
         if(!_loc1_["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnClose"].addEventListener(MouseEvent.CLICK,this.pressPlayGame);
         }
         if(!_loc1_["btnHelp"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelp);
            _loc1_["btnHelp"].addEventListener(MouseEvent.MOUSE_OVER,this.overHelp);
         }
      }
      
      public function onInst01(param1:MovieClip) : void
      {
         param1.stop();
         param1["instructionTxt"].text = this.langMsnLib[16];
         param1["btnLeft"].visible = false;
         if(param1["btnLeft"].hasEventListener(MouseEvent.CLICK))
         {
            this.disableButton(param1["btnLeft"],this.goPrevPage);
         }
         if(!param1["btnRight"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnRight"],this.goNextPage);
         }
      }
      
      public function onInst02(param1:MovieClip) : void
      {
         param1.stop();
         if(!param1["btnLeft"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnLeft"],this.goPrevPage);
         }
         if(!param1["btnRight"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnRight"],this.goNextPage);
         }
      }
      
      public function onInst03(param1:MovieClip) : void
      {
         param1.stop();
         if(!param1["btnLeft"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnLeft"],this.goPrevPage);
         }
         if(!param1["btnRight"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnRight"],this.goNextPage);
         }
      }
      
      public function onInst04(param1:MovieClip) : void
      {
         param1.stop();
         param1["requireTxt"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         param1["confirmTxt"].text = Central.main.langLib.get(1317);
         if(!param1["btnLeft"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnLeft"],this.goPrevPage);
         }
         if(param1["btnRight"].hasEventListener(MouseEvent.CLICK))
         {
            this.disableButton(param1["btnRight"],this.goNextPage);
         }
         if(!param1["btnGo"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(param1["btnGo"],this.pressPlayGame,this.langMsnLib[15]);
         }
      }
      
      public function onHelp01(param1:MovieClip) : void
      {
         param1.stop();
         param1["titleTxt"].text = this.langMsnLib[0];
         param1["instructionTxt"].text = this.langMsnLib[16];
         trace(param1);
         trace(param1["btnLeft2"]);
         param1["btnLeft2"].visible = false;
         Central.main.initButton(param1["btnClose"],this.closehelp,null);
         if(param1["btnLeft2"].hasEventListener(MouseEvent.CLICK))
         {
            this.disableButton(param1["btnLeft2"],this.goPrevHelp);
         }
         if(!param1["btnRight2"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnRight2"],this.goNextHelp);
         }
      }
      
      public function onHelp02(param1:MovieClip) : void
      {
         param1.stop();
         if(!param1["btnLeft2"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnLeft2"],this.goPrevHelp);
         }
         if(!param1["btnRight2"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnRight2"],this.goNextHelp);
         }
      }
      
      public function onHelp03(param1:MovieClip) : void
      {
         param1.stop();
         if(!param1["btnLeft2"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(param1["btnLeft2"],this.goPrevHelp);
         }
         if(param1["btnRight2"].hasEventListener(MouseEvent.CLICK))
         {
            this.disableButton(param1["btnRight2"],this.goNextHelp);
         }
         param1["confirmTxt"].text = Central.main.langLib.get(1317);
      }
      
      private function goNextHelp(param1:MouseEvent) : void
      {
         this["panelMC"]["instructionMC"].nextFrame();
      }
      
      private function goPrevHelp(param1:MouseEvent) : void
      {
         this["panelMC"]["instructionMC"].prevFrame();
      }
      
      private function disableButton(param1:*, param2:Function) : void
      {
         param1.stop();
         param1.buttonMode = false;
         param1.visible = false;
         if(param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
         }
      }
      
      private function enableButton(param1:*, param2:Function) : void
      {
         param1.stop();
         param1.buttonMode = true;
         param1.visible = true;
         param1.gotoAndStop(1);
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.addEventListener(MouseEvent.CLICK,param2);
         }
      }
      
      private function goNextPage(param1:MouseEvent) : void
      {
         this["panelMC"]["instMC"].nextFrame();
      }
      
      private function goPrevPage(param1:MouseEvent) : void
      {
         this["panelMC"]["instMC"].prevFrame();
      }
      
      protected function pressPlayGame(param1:MouseEvent) : void
      {
         this["panelMC"].gotoAndPlay("ready");
      }
      
      public function onReady() : void
      {
         var _loc1_:uint = 0;
         if(Central.mission.curMissionID == "msn204" || Central.mission.curMissionID == "msn232")
         {
            Central.main.tracking.trackExamPart(Central.mission.curMissionID,this.gameStage,Central.main.tracking.TRACK_START);
         }
         var _loc2_:MovieClip = this["panelMC"];
         _loc2_.stop();
         _loc1_ = 0;
         while(_loc1_ < 10)
         {
            _loc2_[this.OBSTACLE_NAME_LIST[_loc1_]].enemyID = _loc1_;
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < 3)
         {
            if(_loc1_ + 1 == this.gameStage)
            {
               _loc2_["stageReady" + (_loc1_ + 1)].play();
               _loc2_["stageReady" + (_loc1_ + 1)].visible = true;
            }
            else
            {
               _loc2_["stageReady" + (_loc1_ + 1)].stop();
               _loc2_["stageReady" + (_loc1_ + 1)].visible = false;
            }
            _loc1_++;
         }
         _loc2_["runBarMC"]["iconMC"].x = this.HEAD_ICON_START_X;
         this.updateMainChanage(0);
         this.numCurrentHeart = this.numFullHeart;
         this.setHeartBar(this.numCurrentHeart);
         this.resetAllEnemy();
         this.mainScore = 0;
         this.mainCombo = 0;
         this.mainScore = 0;
         this.numOfPass = 0;
         this.curPathPnt = 0;
         trace(this.gameStage + " ========================");
         _loc2_["skyMC"]["stage1"].visible = false;
         _loc2_["skyMC"]["stage2"].visible = false;
         _loc2_["skyMC"]["stage3"].visible = false;
         _loc2_["skyMC"]["stage" + this.gameStage].visible = true;
         _loc2_["skyMC"].buttonMode = true;
         if(!_loc2_["skyMC"].hasEventListener(MouseEvent.CLICK))
         {
            _loc2_["skyMC"].addEventListener(MouseEvent.CLICK,this.clickMissResult);
         }
         if(!_loc2_["payPanel"]["confirmBtn"].hasEventListener(MouseEvent.CLICK))
         {
            _loc2_["payPanel"]["confirmBtn"].addEventListener(MouseEvent.CLICK,this.confirmBuyTime);
         }
      }
      
      private function clickMissResult(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panelMC"];
         if(_loc2_["missAni"].currentFrame == 1)
         {
            _loc2_["missAni"].x = mouseX;
            _loc2_["missAni"].y = mouseY;
            if(this.getRandom(2) == 1)
            {
               _loc2_["missAni"].gotoAndPlay("dummy_hit_left");
            }
            else
            {
               _loc2_["missAni"].gotoAndPlay("dummy_hit_right");
            }
         }
      }
      
      protected function ExitMission(param1:MouseEvent) : void
      {
         this.onPause();
         Central.mission.curMission.examSuccess = false;
         Central.mission.finishCinematics();
      }
      
      private function quitMission(param1:MouseEvent) : void
      {
         Central.mission.curMission.examSuccess = false;
         Central.mission.finishCinematics();
      }
      
      public function checkWinLose() : void
      {
         var _loc1_:uint = 0;
         if(this.gameStage == 3)
         {
            this["panelMC"]["payPanel"].visible = false;
            if(Central.mission.curMissionID == "msn204" || Central.mission.curMissionID == "msn232")
            {
               Central.main.tracking.trackExamPart(Central.mission.curMissionID,this.gameStage,Central.main.tracking.TRACK_PASS);
            }
            this.gotoComplete();
         }
         else
         {
            trace("4");
            this.gotoClear();
         }
      }
      
      public function onCheckResult(param1:MovieClip) : void
      {
         param1.stop();
         Central.mission.curMission.examSuccess = true;
         Central.mission.finishCinematics();
      }
      
      public function onWinInit() : void
      {
         trace("onWinInit-1");
         var _loc1_:MovieClip = this["panelMC"];
         _loc1_.stop();
         _loc1_["titleTxt"].text = this.langMsnLib[13];
         _loc1_["stageTxt"].text = this.langMsnLib[10 + this.gameStage];
         Central.main.initButton(_loc1_["btnNext"],this.gotoNextGame,this.langMsnLib[8]);
         _loc1_["btnClose"].addEventListener(MouseEvent.CLICK,this.gotoNextGame);
         this.showMouse();
         _loc1_["payPanel"]["confirmBtn"].removeEventListener(MouseEvent.CLICK,this.confirmBuyTime);
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
         if(Central.mission.curMissionID == "msn204" || Central.mission.curMissionID == "msn232")
         {
            Central.main.tracking.trackExamPart(Central.mission.curMissionID,this.gameStage,Central.main.tracking.TRACK_PASS);
         }
      }
      
      public function onLoseInit() : void
      {
         trace("onLoseInit-1");
         var _loc1_:MovieClip = this["panelMC"];
         _loc1_.stop();
         _loc1_["titleTxt"].text = this.langMsnLib[2];
         _loc1_["detailTxt"].text = this.langMsnLib[10 + this.gameStage - 1];
         Central.main.initButton(_loc1_["btnQuit"],this.quitMission,ButtonData.EXIT);
         _loc1_["btnClose"].addEventListener(MouseEvent.CLICK,this.quitMission);
         this.showMouse();
         _loc1_["payPanel"]["confirmBtn"].removeEventListener(MouseEvent.CLICK,this.confirmBuyTime);
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
         if(Central.mission.curMissionID == "msn204" || Central.mission.curMissionID == "msn232")
         {
            Central.main.tracking.trackExamPart(Central.mission.curMissionID,this.gameStage,Central.main.tracking.TRACK_FAIL);
         }
      }
      
      protected function gotoPlayAgain(param1:MouseEvent) : void
      {
         this.gotoAndPlay("opening");
      }
      
      protected function gotoNextGame(param1:MouseEvent) : void
      {
         if(this.gameStage < 3)
         {
            ++this.gameStage;
            this.gotoReady();
         }
         else if(this.gameStage == 3)
         {
            if(Central.mission.curMissionID == "msn204" || Central.mission.curMissionID == "msn232")
            {
               Central.main.tracking.trackExamPart(Central.mission.curMissionID,this.gameStage,Central.main.tracking.TRACK_PASS);
            }
            this.gotoComplete();
         }
      }
      
      private function stopGameTimer() : void
      {
         if(this.Timer_icon)
         {
            this.Timer_icon.removeEventListener(TimerEvent.TIMER,this.refreshGameTimer);
            this.Timer_icon.removeEventListener(TimerEvent.TIMER_COMPLETE,this.runTimerFinish);
            this.Timer_icon.stop();
            this.Timer_icon.reset();
            this.Timer_icon = null;
         }
      }
      
      private function initGameTimer() : void
      {
         if(this.Timer_icon == null)
         {
            this.Timer_Tick = 0;
            this.Timer_icon = new Timer(this.Timer_Second,this.Timer_Max_Tick);
            this.Timer_icon.addEventListener(TimerEvent.TIMER,this.refreshGameTimer);
            this.Timer_icon.addEventListener(TimerEvent.TIMER_COMPLETE,this.runTimerFinish);
            this.Timer_icon.start();
         }
      }
      
      private function refreshGameTimer(param1:TimerEvent) : void
      {
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         var _loc6_:* = undefined;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc2_:MovieClip = this["panelMC"];
         var _loc5_:uint = 0;
         if(this.Timer_icon != null)
         {
            ++this.Timer_Tick;
            _loc2_["runBarMC"]["iconMC"].x = this.HEAD_ICON_START_X + (this.HEAD_ICON_END_X - this.HEAD_ICON_START_X) * (this.Timer_Tick / this.Timer_Max_Tick);
            _loc6_ = this.Timer_Tick / 10;
            _loc6_ = _loc6_ % 60;
            if(this.curPathPnt * 3 < this.PATH_LIST_ARR[this.gameStage - 1].length - 1)
            {
               if(this.PATH_LIST_ARR[this.gameStage - 1][this.curPathPnt * 3] == this.Timer_Tick)
               {
                  _loc7_ = uint(this.PATH_LIST_ARR[this.gameStage - 1][this.curPathPnt * 3 + 1]);
                  _loc8_ = uint(this.PATH_LIST_ARR[this.gameStage - 1][this.curPathPnt * 3 + 2]);
                  while(_loc7_)
                  {
                     if(!this.allEnemyLoaded())
                     {
                        do
                        {
                           _loc3_ = this.OBSTACLE_NAME_LIST[this.getRandom(this.OBSTACLE_NAME_LIST.length)];
                        }
                        while(_loc4_ = this["panelMC"][_loc3_], _loc4_.currentLabel != "idle");
                        if(_loc7_ == 100)
                        {
                           _loc4_.gotoAndStop("heart");
                           _loc7_ = 0;
                        }
                        else
                        {
                           if(this.getRandom(10) <= _loc8_ / 10)
                           {
                              _loc4_.gotoAndStop("enemy");
                           }
                           else
                           {
                              _loc4_.gotoAndStop("trap");
                           }
                           _loc7_--;
                        }
                     }
                     else
                     {
                        trace("All Enmey Loaded");
                        _loc7_ = 0;
                     }
                  }
                  ++this.curPathPnt;
               }
            }
         }
      }
      
      private function runTimerFinish(param1:TimerEvent) : void
      {
         Mouse.show();
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.replaceCursor);
         this["panelMC"]["skyMC"].removeEventListener(MouseEvent.CLICK,this.clickMissResult);
         this.stopGameTimer();
         this["panelMC"]["timeUpMC"].gotoAndPlay(2);
         this.allEnemyClean();
      }
      
      private function checkDigits(param1:int) : String
      {
         if(param1.toString().length < 2)
         {
            return "0" + param1.toString();
         }
         return param1.toString();
      }
      
      public function onPause() : void
      {
         Mouse.show();
         this.Timer_icon.stop();
         this.stopAllEnmey();
      }
      
      public function onUnpause() : void
      {
         Mouse.hide();
         this.Timer_icon.start();
         this.runAllEnmey();
      }
      
      public function onInstructionInit() : void
      {
         var _loc1_:MovieClip = this["panelMC"]["instructionMC"];
         _loc1_.stop();
         _loc1_["titleTxt"].text = this.langMsnLib[0];
         _loc1_["instructionTxt"].text = this.langMsnLib[16];
         _loc1_["lifeTxt"].text = this.langMsnLib[14];
         _loc1_["lifeNum"].text = this.FULL_HEART_NORMAL;
         _loc1_["timeTxt"].text = this.langMsnLib[6];
         _loc1_["timeCountTxt"].text = this.Timer_Max_Tick / 10 + "s";
         Central.main.initButton(_loc1_["btnClose"],this.closehelp,null);
      }
      
      public function closehelp(param1:MouseEvent) : void
      {
         this["panelMC"]["instructionMC"].gotoAndStop(1);
         this.onUnpause();
      }
      
      public function initEnemy(param1:MovieClip) : void
      {
         param1["objectMC"].gotoAndPlay("dummy_start");
      }
      
      public function initTrap(param1:MovieClip) : void
      {
         param1["objectMC"].gotoAndPlay("dummy_start");
      }
      
      public function initHeart(param1:MovieClip) : void
      {
         param1["objectMC"].gotoAndPlay("dummy_start");
      }
      
      public function initEnemySetting(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = MovieClip(param1.parent);
         _loc2_ = uint(_loc3_.enemyID);
         this.OBSTACLE_STATE_LIST[_loc2_] = "wait";
      }
      
      private function enemyTimeUp(param1:TimerEvent) : void
      {
      }
      
      public function initTrapSetting(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = MovieClip(param1.parent);
         _loc2_ = uint(_loc3_.enemyID);
         this.OBSTACLE_STATE_LIST[_loc2_] = "wait";
      }
      
      public function initHeartSetting(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = MovieClip(param1.parent);
         _loc2_ = uint(_loc3_.enemyID);
         this.OBSTACLE_STATE_LIST[_loc2_] = "wait";
      }
      
      private function overTarget(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["panelMC"]["cursorMC"];
         if(_loc2_.currentFrame != 2)
         {
            _loc2_.gotoAndStop(2);
         }
      }
      
      private function outTarget(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["panelMC"]["cursorMC"];
         if(_loc2_.currentFrame != 1)
         {
            _loc2_.gotoAndStop(1);
         }
      }
      
      public function hitTarget(param1:uint) : void
      {
         var _loc2_:MovieClip = this["panelMC"][this.OBSTACLE_NAME_LIST[param1]]["objectMC"];
         var _loc3_:MovieClip = this["panelMC"]["cursorMC"];
         _loc3_.gotoAndPlay(3);
         if(this.getRandom(2) == 1)
         {
            _loc2_.gotoAndPlay("dummy_hit_left");
         }
         else
         {
            _loc2_.gotoAndPlay("dummy_hit_right");
         }
         this.OBSTACLE_STATE_LIST[param1] = "idle";
         if(_loc2_.timer != null)
         {
            if(_loc2_.timer.hasEventListener(TimerEvent.TIMER_COMPLETE))
            {
               _loc2_.timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.enemyTimeUp);
               _loc2_.timer.stop();
               _loc2_.timer.reset();
               _loc2_.timer = null;
            }
         }
      }
      
      public function enemyHitEffect(param1:MovieClip) : void
      {
         param1.gotoAndStop(1);
         MovieClip(param1.parent).gotoAndStop(1);
      }
      
      public function heartHitEffect(param1:MovieClip) : void
      {
         param1.gotoAndStop(1);
         param1["heartMC"].play();
      }
      
      public function heartMissEffect(param1:MovieClip) : void
      {
         param1.gotoAndStop(1);
         MovieClip(param1.parent).gotoAndStop(1);
      }
      
      public function enemyMissEffect(param1:MovieClip) : void
      {
         this.mainCombo = 0;
         param1["penaltyMC"].play();
         param1.gotoAndStop(1);
         if(this.numCurrentHeart)
         {
            this.decHeartBar(--this.numCurrentHeart);
         }
         this.checkHeartBar();
      }
      
      public function removeHitArea(param1:MovieClip) : void
      {
         var _loc2_:uint = uint(MovieClip(param1.parent).enemyID);
         this.OBSTACLE_STATE_LIST[_loc2_] = "idle";
      }
      
      public function trapHitEffect(param1:MovieClip) : void
      {
         param1["penaltyMC"].play();
         param1.stop();
         if(this.numCurrentHeart)
         {
            this.decHeartBar(--this.numCurrentHeart);
         }
         this.checkHeartBar();
      }
      
      public function trapMissEffect(param1:MovieClip) : void
      {
         param1.gotoAndStop(1);
         MovieClip(param1.parent).gotoAndStop(1);
      }
      
      private function getRandom(param1:uint) : uint
      {
         return Math.floor(Math.random() * param1);
      }
      
      private function allEnemyLoaded() : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:MovieClip = null;
         var _loc1_:Boolean = true;
         var _loc4_:uint = 0;
         while(_loc4_ < this.OBSTACLE_NAME_LIST.length)
         {
            _loc2_ = this.OBSTACLE_NAME_LIST[_loc4_];
            _loc3_ = this["panelMC"][_loc2_];
            if(_loc3_.currentLabel == "idle")
            {
               _loc1_ = false;
            }
            _loc4_++;
         }
         return _loc1_;
      }
      
      public function getScoreTxt(param1:MovieClip) : void
      {
         this.mainScore += this.SCORE_HIT;
         this.updateMainScore();
      }
      
      public function getComboTxt(param1:MovieClip) : void
      {
         if(this.mainCombo != 0)
         {
            param1["comboTxt"]["txt"].text = this.mainCombo + 1 + " hit";
            this.mainScore += this.mainCombo * this.SCORE_COMBO;
            this.updateMainScore();
         }
         else
         {
            param1["comboTxt"]["txt"].text = "";
         }
         this.updateMainChanage(this.mainCombo * this.SCORE_COMBO + this.SCORE_HIT);
         ++this.mainCombo;
      }
      
      public function getHeartTxt(param1:MovieClip) : void
      {
         if(this.numCurrentHeart != this.numFullHeart)
         {
            ++this.numCurrentHeart;
            this.addHeartBar(this.numCurrentHeart);
         }
      }
      
      public function getPenaltyTxt(param1:MovieClip) : void
      {
         if(this.mainScore < this.SCORE_PENALTY)
         {
            this.mainScore = 0;
         }
         else
         {
            this.mainScore -= this.SCORE_PENALTY;
         }
         this.updateMainChanage(-this.SCORE_PENALTY);
         this.mainCombo = 0;
         this.updateMainScore();
      }
      
      private function updateMainScore() : void
      {
      }
      
      private function updateMainChanage(param1:int) : void
      {
      }
      
      public function resetEnemy(param1:MovieClip) : void
      {
         MovieClip(param1.parent.parent).gotoAndStop(1);
      }
      
      private function resetAllEnemy() : void
      {
         var _loc1_:String = null;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this.OBSTACLE_NAME_LIST.length)
         {
            _loc1_ = this.OBSTACLE_NAME_LIST[_loc3_];
            _loc2_ = this["panelMC"][_loc1_];
            _loc2_.gotoAndStop("idle");
            _loc3_++;
         }
      }
      
      private function stopAllEnmey() : void
      {
         var _loc1_:String = null;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this.OBSTACLE_NAME_LIST.length)
         {
            _loc1_ = this.OBSTACLE_NAME_LIST[_loc3_];
            _loc2_ = this["panelMC"][_loc1_];
            if(_loc2_.currentLabel != "idle")
            {
               if(_loc2_["objectMC"].currentLabel != "idle")
               {
                  if(_loc2_["objectMC"].timer != null)
                  {
                     _loc2_["objectMC"].timer.stop();
                  }
                  _loc2_["objectMC"].stop();
               }
            }
            _loc3_++;
         }
      }
      
      private function runAllEnmey() : void
      {
         var _loc1_:String = null;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this.OBSTACLE_NAME_LIST.length)
         {
            _loc1_ = this.OBSTACLE_NAME_LIST[_loc3_];
            _loc2_ = this["panelMC"][_loc1_];
            if(_loc2_.currentLabel != "idle")
            {
               if(_loc2_["objectMC"].currentLabel != "idle")
               {
                  if(_loc2_["objectMC"].timer != null)
                  {
                     _loc2_["objectMC"].timer.start();
                  }
                  else
                  {
                     _loc2_["objectMC"].play();
                  }
               }
            }
            _loc3_++;
         }
      }
      
      private function setHeartBar(param1:uint) : void
      {
         var _loc2_:MovieClip = MovieClip(this["panelMC"]["heartBarMC"]);
         _loc2_.gotoAndStop(this.FULL_HEART_MAX - param1 + 1);
      }
      
      private function addHeartBar(param1:uint) : void
      {
         var _loc2_:MovieClip = MovieClip(this["panelMC"]["heartBarMC"]);
         _loc2_.gotoAndStop(this.FULL_HEART_MAX - param1 + 1);
         if(param1 != this.FULL_HEART_NORMAL)
         {
            _loc2_["flashMC"].gotoAndStop(1);
         }
      }
      
      private function decHeartBar(param1:uint) : void
      {
         var _loc2_:MovieClip = MovieClip(this["panelMC"]["heartBarMC"]);
         _loc2_.gotoAndStop(this.FULL_HEART_MAX - param1 + 1);
         _loc2_["flashMC"].gotoAndPlay(2);
      }
      
      private function checkHeartBar() : void
      {
         if(this.numCurrentHeart == 0)
         {
            Mouse.show();
            stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.replaceCursor);
            this.setResultTimer();
            this.stopGameTimer();
         }
      }
      
      private function setResultTimer() : void
      {
         this.ResultTimer = new Timer(this.Timer_Second,7);
         this.ResultTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.loseTimerEnd);
         this.ResultTimer.start();
      }
      
      private function stopResultTimer() : void
      {
         if(this.ResultTimer)
         {
            this.ResultTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.loseTimerEnd);
            this.ResultTimer.stop();
            this.ResultTimer.reset();
            this.ResultTimer = null;
         }
      }
      
      private function loseTimerEnd(param1:TimerEvent) : void
      {
         this.stopResultTimer();
         this.resetAllEnemy();
         this["panelMC"]["skyMC"].removeEventListener(MouseEvent.CLICK,this.clickMissResult);
         this.gotoLose();
      }
      
      public function onBombEffectStart() : void
      {
         this.stopAllEnmey();
      }
      
      public function onBombEffectEnd() : void
      {
         this.allEnemyClean();
      }
      
      private function allEnemyClean() : void
      {
         var _loc1_:String = null;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this.OBSTACLE_NAME_LIST.length)
         {
            _loc1_ = this.OBSTACLE_NAME_LIST[_loc3_];
            _loc2_ = this["panelMC"][_loc1_];
            _loc2_.gotoAndStop("idle");
            _loc3_++;
         }
      }
      
      public function onShowPayPanel(param1:MovieClip) : void
      {
         Central.main.initButton(param1["confirmBtn"],this.confirmBuyTime,Central.main.langLib.get(1317));
         param1["costLabel"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         param1["costTxt"].text = this.PRICE_OF_TOKEN;
         param1["myTokenTxt"].text = Central.main.account.getAccountBalance();
      }
      
      private function showMouse(param1:MouseEvent = null) : void
      {
         Mouse.show();
      }
      
      private function hideMouse(param1:MouseEvent = null) : void
      {
         Mouse.hide();
      }
      
      private function confirmBuyTime(param1:MouseEvent) : void
      {
         var _loc3_:String = null;
         var _loc2_:int = int(Central.main.account.getAccountBalance());
         if(_loc2_ < this.PRICE_OF_TOKEN)
         {
            Central.main.showInfo(Central.main.langLib.get(166));
            return;
         }
         this["panelMC"]["bombMC"].play();
         Central.main.account.balance = _loc2_ - this.PRICE_OF_TOKEN;
         this["panelMC"]["payPanel"]["myTokenTxt"].text = Central.main.account.getAccountBalance();
         if(Central.mission.curMissionID == "msn204" || Central.mission.curMissionID == "msn232")
         {
            _loc3_ = String(Central.mission.curMissionID).slice(3);
            Central.main.amfClient.service("CharacterDAO.payMinigame",[Central.main.account.getAccountSessionKey(),_loc3_],this.confirmBuyTimeResponse);
         }
         else
         {
            Central.main.onError("516","");
         }
      }
      
      private function confirmBuyTimeResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.tracking.trackExamPay(Central.mission.curMissionID,this.gameStage);
         }
      }
         // GENJUTSU: hitTestPoint takes stage coordinates, mouseX/mouseY are this screen's own. 3.3 showed
      // the game at 0,0 unscaled, where both are the same; Panel.gjFit scales the screen to the window,
      // so taps on a target missed it (the hearts ran out on their own, most of all on phones).
      private function gjStageX() : Number
      {
         return this.localToGlobal(new Point(mouseX,mouseY)).x;
      }
      
      private function gjStageY() : Number
      {
         return this.localToGlobal(new Point(mouseX,mouseY)).y;
      }
   }
}

