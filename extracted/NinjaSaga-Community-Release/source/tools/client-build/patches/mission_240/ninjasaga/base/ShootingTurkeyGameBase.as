package ninjasaga.base
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.ui.Mouse;
   import flash.utils.Timer;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.TooltipData;
   
   public class ShootingTurkeyGameBase extends MovieClip
   {
      
      protected var PRICE_OF_TOKEN:uint = 30;
      
      protected var HEAD_ICON_START_X:uint = 85;
      
      protected var HEAD_ICON_END_X:uint = 560;
      
      protected var OBSTACLE_NAME_LIST:Array = ["enemy1","enemy2","enemy3","enemy4","enemy5","enemy6","enemy7","enemy8","enemy9","enemy10"];
      
      protected var OBSTACLE_STATE_LIST:Array = ["idle","idle","idle","idle","idle","idle","idle","idle","idle","idle"];
      
      protected var FULL_HEART_MAX:uint = 5;
      
      protected var numFullHeart:* = this.FULL_HEART_MAX;
      
      protected var numCurrentHeart:* = this.FULL_HEART_MAX;
      
      protected var gameStage:uint = 0;
      
      protected var gameStagePass:uint = 0;
      
      protected var curPathPnt:uint = 0;
      
      protected var timeRequest:uint;
      
      protected var langMsnLib:Array = new Array();
      
      protected var mainScore:uint = 0;
      
      protected var mainCombo:uint = 0;
      
      protected var SCORE_HIT:uint = 1;
      
      protected var SCORE_COMBO:uint = 0;
      
      protected var SCORE_PENALTY:uint = 100;
      
      protected var PATH_LIST_L1:Array = [10,1,100,20,1,75,30,1,75,40,1,75,60,2,75,70,1,75,80,2,75,90,1,100,100,2,50,130,1,100,140,2,100,150,2,50];
      
      protected var PATH_LIST_L2:Array = [10,3,75,20,1,75,30,2,25,40,2,25,60,1,100,70,2,50,80,2,50,90,2,50,100,2,50,130,2,75,140,4,75,150,3,50];
      
      protected var PATH_LIST_L3:Array = [10,3,75,20,1,75,30,2,50,40,2,50,60,2,100,70,3,50,80,2,50,90,3,50,100,2,50,130,4,100,140,5,25,150,2,75];
      
      protected var PATH_LIST_L4:Array = [10,4,70,20,3,75,30,2,70,40,4,75,60,1,75,70,1,75,80,5,50,90,2,75,100,2,50,130,5,100,140,6,25,150,5,75];
      
      protected var PATH_LIST_L5:Array = [10,3,70,20,4,75,30,3,70,40,2,75,60,3,75,70,5,75,80,3,50,90,4,75,100,4,50,130,7,50,140,6,50,150,7,50];
      
      protected var PATH_LIST_ARR:Array = [this.PATH_LIST_L1,this.PATH_LIST_L2,this.PATH_LIST_L3,this.PATH_LIST_L4,this.PATH_LIST_L5];
      
      private var ResultTimer:Timer;
      
      private var Timer_icon:Timer;
      
      protected var Timer_Tick:uint = 0;
      
      protected var Timer_Second:uint = 100;
      
      protected var Timer_Max_Tick:uint = 190;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var TimeUp:Boolean = false;
      
      public function ShootingTurkeyGameBase()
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
      
      private function gotoHelp(evt:MouseEvent) : void
      {
         var mc:MovieClip = this["panelMC"]["instMC"];
         mc.gotoAndPlay("page1");
         this.onPause();
      }
      
      private function overHelp(evt:MouseEvent) : void
      {
         Mouse.show();
      }
      
      public function onCount() : void
      {
         var panelMC:MovieClip = this["panelMC"];
         panelMC.stop();
         panelMC["countMC"].play();
      }
      
      public function onExam() : void
      {
         var panelMC:MovieClip = this["panelMC"];
         panelMC.stop();
         this.initGameTimer();
         Mouse.hide();
         var i:uint = 0;
         while(i < this.OBSTACLE_STATE_LIST.length)
         {
            this.OBSTACLE_STATE_LIST[i] = "idle";
            i++;
         }
         if(!stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.addEventListener(MouseEvent.CLICK,this.handleHitTest);
            stage.addEventListener(MouseEvent.MOUSE_MOVE,this.replaceCursor);
         }
      }
      
      private function handleHitTest(evt:MouseEvent) : void
      {
         var i:uint = 0;
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
         var panelMC:MovieClip = this["panelMC"];
         for(i = 0; i < this.OBSTACLE_STATE_LIST.length; i++)
         {
            if(this.OBSTACLE_STATE_LIST[i] == "wait")
            {
               if(panelMC[this.OBSTACLE_NAME_LIST[i]].hitTestPoint(this.gjStageX(),this.gjStageY()))
               {
                  this.hitTarget(i);
                  break;
               }
            }
         }
         stage.addEventListener(MouseEvent.CLICK,this.handleHitTest);
      }
      
      private function replaceCursor(evt:MouseEvent) : void
      {
         var panelMC:MovieClip = this["panelMC"];
         panelMC["cursorMC"].x = mouseX - panelMC["cursorMC"].width / 2;
         panelMC["cursorMC"].y = mouseY - panelMC["cursorMC"].height / 2;
         for(var i:uint = 0; i < this.OBSTACLE_STATE_LIST.length; i++)
         {
            if(panelMC[this.OBSTACLE_NAME_LIST[i]].hitTestPoint(this.gjStageX(),this.gjStageY()))
            {
               if(this.OBSTACLE_STATE_LIST[i] == "wait")
               {
                  panelMC["cursorMC"].gotoAndStop(2);
                  return;
               }
            }
         }
         panelMC["cursorMC"].gotoAndStop(1);
      }
      
      public function onIdle() : void
      {
         Out.debug(this,"HANK_+++++++++===================================+++++++++++++++");
         this.stop();
         this.gameStage = 1;
         this.gameStagePass = 0;
         this.langMsnLib = Central.main.langLib.get(1616);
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
         var i:uint = 0;
         var panelMC:MovieClip = this["panelMC"];
         panelMC.stop();
         panelMC["instMC"].gotoAndPlay("page1");
      }
      
      public function onInst01(mc:MovieClip) : void
      {
         var iconMc:MovieClip = null;
         mc.stop();
         if(!mc["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            mc["btnClose"].addEventListener(MouseEvent.CLICK,this.pressPlayGame);
         }
         mc["instructionTxt"].text = this.langMsnLib[53];
         mc["btnLeft"].visible = false;
         mc["btnRight"].visible = true;
         mc["btnGo"].visible = false;
         if(mc["btnLeft"].hasEventListener(MouseEvent.CLICK))
         {
            this.disableButton(mc["btnLeft"],this.goPrevPage);
         }
         if(!mc["btnRight"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(mc["btnRight"],this.goNextPage);
         }
         if(mc["btnGo"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.disableButton(mc["btnGo"],this.pressPlayGame,ButtonData.GO);
         }
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("XPIcon");
         iconMc["txt"].text = "5%";
         mc["reward1"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward1"],String("<font size=\'16\'>" + "5%" + Central.main.langLib.get(1616)[38] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("GoldIcon");
         iconMc["txt"].text = "500";
         mc["reward2"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward2"],String("<font size=\'16\'>" + "500" + Central.main.langLib.get(1616)[40] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("XPIcon");
         iconMc["txt"].text = "10%";
         mc["reward3"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward3"],String("<font size=\'16\'>" + "10%" + Central.main.langLib.get(1616)[38] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("GoldIcon");
         iconMc["txt"].text = "500";
         mc["reward4"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward4"],String("<font size=\'16\'>" + "500" + Central.main.langLib.get(1616)[40] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("TPIcon");
         iconMc["txt"].text = "5";
         mc["reward5"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward5"],String("<font size=\'16\'>" + "5" + Central.main.langLib.get(1616)[39] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("XPIcon");
         iconMc["txt"].text = "15%";
         mc["reward6"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward6"],String("<font size=\'16\'>" + "15%" + Central.main.langLib.get(1616)[38] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("GoldIcon");
         iconMc["txt"].text = "2500";
         mc["reward7"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward7"],String("<font size=\'16\'>" + "2500" + Central.main.langLib.get(1616)[40] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("TPIcon");
         iconMc["txt"].text = "5";
         mc["reward8"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward8"],String("<font size=\'16\'>" + "5" + Central.main.langLib.get(1616)[39] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("XPIcon");
         iconMc["txt"].text = "20%";
         mc["reward9"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward9"],String("<font size=\'16\'>" + "20%" + Central.main.langLib.get(1616)[38] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("GoldIcon");
         iconMc["txt"].text = "2500";
         mc["reward10"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward10"],String("<font size=\'16\'>" + "2500" + Central.main.langLib.get(1616)[40] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("TPIcon");
         iconMc["txt"].text = "5";
         mc["reward11"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward11"],String("<font size=\'16\'>" + "5" + Central.main.langLib.get(1616)[39] + "</font>"));
         iconMc = new MovieClip();
         Item.getItemIcon("item49",iconMc);
         mc["reward12"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward12"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,"item49") + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("XPIcon");
         iconMc["txt"].text = "25%";
         mc["reward13"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward13"],String("<font size=\'16\'>" + "25%" + Central.main.langLib.get(1616)[38] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("GoldIcon");
         iconMc["txt"].text = "2500";
         mc["reward14"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward14"],String("<font size=\'16\'>" + "2500" + Central.main.langLib.get(1616)[40] + "</font>"));
         iconMc = new MovieClip();
         iconMc = Central.main.getLib("TPIcon");
         iconMc["txt"].text = "25";
         mc["reward15"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward15"],String("<font size=\'16\'>" + "25" + Central.main.langLib.get(1616)[39] + "</font>"));
         iconMc = new MovieClip();
         Item.getItemIcon("item49",iconMc);
         mc["reward16"].addChild(iconMc);
         Central.main.showDynamicTooltip(mc["reward16"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,"item49") + "</font>"));
      }
      
      public function onInst02(mc:MovieClip) : void
      {
         mc.stop();
         if(!mc["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            mc["btnClose"].addEventListener(MouseEvent.CLICK,this.pressPlayGame);
         }
         mc["instructionTxt"].text = this.langMsnLib[53];
         mc["btnLeft"].visible = true;
         mc["btnRight"].visible = false;
         mc["btnGo"].visible = true;
         if(!mc["btnLeft"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(mc["btnLeft"],this.goPrevPage);
         }
         if(mc["btnRight"].hasEventListener(MouseEvent.CLICK))
         {
            this.disableButton(mc["btnRight"],this.goNextPage);
         }
         if(!mc["btnGo"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(mc["btnGo"],this.pressPlayGame,ButtonData.GO);
         }
      }
      
      private function disableButton(btn:*, fn:Function) : void
      {
         btn.stop();
         btn.buttonMode = false;
         btn.visible = false;
         if(btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.removeEventListener(MouseEvent.CLICK,fn);
         }
      }
      
      private function enableButton(btn:*, fn:Function) : void
      {
         btn.stop();
         btn.buttonMode = true;
         btn.visible = true;
         btn.gotoAndStop(1);
         if(!btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.addEventListener(MouseEvent.CLICK,fn);
         }
      }
      
      private function goNextPage(evt:MouseEvent) : void
      {
         this["panelMC"]["instMC"].gotoAndPlay("page2");
      }
      
      private function goPrevPage(evt:MouseEvent) : void
      {
         this["panelMC"]["instMC"].gotoAndPlay("page1");
      }
      
      protected function pressPlayGame(evt:MouseEvent) : void
      {
         this["panelMC"]["instMC"].gotoAndStop("idle");
         this["panelMC"].gotoAndPlay("ready");
      }
      
      public function onReady() : void
      {
         var i:uint = 0;
         var panelMC:MovieClip = this["panelMC"];
         panelMC["instMC"].gotoAndStop("idle");
         panelMC.stop();
         for(i = 0; i < 10; i++)
         {
            panelMC[this.OBSTACLE_NAME_LIST[i]].enemyID = i;
         }
         for(i = 0; i < 5; i++)
         {
            if(i + 1 == this.gameStage)
            {
               panelMC["stageReady" + (i + 1)].play();
               panelMC["stageReady" + (i + 1)].visible = true;
            }
            else
            {
               panelMC["stageReady" + (i + 1)].stop();
               panelMC["stageReady" + (i + 1)].visible = false;
            }
         }
         panelMC["runBarMC"]["iconMC"].x = this.HEAD_ICON_START_X;
         this.updateMainChanage(0);
         this.numCurrentHeart = this.numFullHeart;
         this.setHeartBar(this.numCurrentHeart);
         this.resetAllEnemy();
         this.mainScore = 0;
         this.mainCombo = 0;
         this.mainScore = 0;
         this.curPathPnt = 0;
         trace(this.gameStage + " ========================");
         panelMC["skyMC"].gotoAndStop("stage" + this.gameStage);
         panelMC["skyMC"].buttonMode = true;
         if(!panelMC["skyMC"].hasEventListener(MouseEvent.CLICK))
         {
            panelMC["skyMC"].addEventListener(MouseEvent.CLICK,this.clickMissResult);
         }
      }
      
      private function clickMissResult(evt:MouseEvent) : void
      {
         var panelMC:MovieClip = this["panelMC"];
         if(panelMC["missAni"].currentFrame == 1)
         {
            panelMC["missAni"].x = mouseX;
            panelMC["missAni"].y = mouseY;
            if(this.getRandom(2) == 1)
            {
               panelMC["missAni"].gotoAndPlay("dummy_hit_left");
            }
            else
            {
               panelMC["missAni"].gotoAndPlay("dummy_hit_right");
            }
         }
      }
      
      protected function ExitMission(evt:MouseEvent) : void
      {
         this.onPause();
         Central.mission.curMission.examSuccess = true;
         Central.mission.finishCinematics();
      }
      
      private function quitMission(evt:MouseEvent) : void
      {
         Out.debug(this,"gotoNextGame :: gameStage >> " + this.gameStage);
         Out.debug(this,"gotoNextGame :: gameStagePass >> " + this.gameStagePass);
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
         Central.main.Mission240_Level = this.gameStagePass;
         Central.mission.curMission.examSuccess = true;
         Central.mission.finishCinematics();
      }
      
      public function checkWinLose() : void
      {
         var targetScore:uint = 0;
         if(this.gameStage == 5)
         {
            ++this.gameStagePass;
            Out.debug(this,"gotoNextGame :: gameStage >> " + this.gameStage);
            Out.debug(this,"gotoNextGame :: gameStagePass >> " + this.gameStagePass);
            this.gotoComplete();
         }
         else
         {
            ++this.gameStagePass;
            Out.debug(this,"gotoNextGame :: gameStage >> " + this.gameStage);
            Out.debug(this,"gotoNextGame :: gameStagePass >> " + this.gameStagePass);
            trace("4");
            this.gotoClear();
         }
      }
      
      public function onCheckResult(mc:MovieClip) : void
      {
         mc.stop();
         Out.debug(this,"gotoNextGame :: gameStage >> " + this.gameStage);
         Out.debug(this,"gotoNextGame :: gameStagePass >> " + this.gameStagePass);
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
         Central.main.Mission240_Level = this.gameStagePass;
         Central.mission.curMission.examSuccess = true;
         Central.mission.finishCinematics();
      }
      
      public function onWinInit() : void
      {
         trace("onWinInit-1");
         var mc:MovieClip = this["panelMC"];
         mc.stop();
         mc["titleTxt"].text = this.langMsnLib[32];
         mc["stageTxt"].text = this.langMsnLib[27 + this.gameStage];
         Central.main.initButton(mc["btnNext"],this.gotoNextGame,this.langMsnLib[25]);
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.gotoNextGame);
         this.showMouse();
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
      }
      
      public function onLoseInit() : void
      {
         trace("onLoseInit-1");
         var mc:MovieClip = this["panelMC"];
         mc.stop();
         mc["titleTxt"].text = this.langMsnLib[36];
         mc["detailTxt"].text = this.langMsnLib[26 + this.gameStage - 1];
         Central.main.initButton(mc["btnQuit"],this.quitMission,this.langMsnLib[37]);
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.quitMission);
         this.showMouse();
         if(stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.removeEventListener(MouseEvent.CLICK,this.handleHitTest);
         }
      }
      
      protected function gotoPlayAgain(evt:MouseEvent) : void
      {
         this.gotoAndPlay("opening");
      }
      
      protected function gotoNextGame(evt:MouseEvent) : void
      {
         if(this.gameStage <= 5)
         {
            ++this.gameStage;
            Out.debug(this,"gotoNextGame :: gameStage >> " + this.gameStage);
            this.gotoReady();
         }
         else if(this.gameStage == 5)
         {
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
      
      private function refreshGameTimer(evt:TimerEvent) : void
      {
         var enemyName:String = null;
         var enemyMC:MovieClip = null;
         var seconds:* = undefined;
         var seq:uint = 0;
         var percent:uint = 0;
         var panelMC:MovieClip = this["panelMC"];
         var i:uint = 0;
         if(this.Timer_icon != null)
         {
            ++this.Timer_Tick;
            panelMC["runBarMC"]["iconMC"].x = this.HEAD_ICON_START_X + (this.HEAD_ICON_END_X - this.HEAD_ICON_START_X) * (this.Timer_Tick / this.Timer_Max_Tick);
            seconds = this.Timer_Tick / 10;
            seconds %= 60;
            if(this.curPathPnt * 3 < this.PATH_LIST_ARR[this.gameStage - 1].length - 1)
            {
               if(this.PATH_LIST_ARR[this.gameStage - 1][this.curPathPnt * 3] == this.Timer_Tick)
               {
                  seq = uint(this.PATH_LIST_ARR[this.gameStage - 1][this.curPathPnt * 3 + 1]);
                  percent = uint(this.PATH_LIST_ARR[this.gameStage - 1][this.curPathPnt * 3 + 2]);
                  while(seq)
                  {
                     if(!this.allEnemyLoaded())
                     {
                        do
                        {
                           enemyName = this.OBSTACLE_NAME_LIST[this.getRandom(this.OBSTACLE_NAME_LIST.length)];
                           enemyMC = this["panelMC"][enemyName];
                        }
                        while(enemyMC.currentLabel != "idle");
                        if(seq == 100)
                        {
                           enemyMC.gotoAndStop("heart");
                           seq = 0;
                        }
                        else
                        {
                           if(this.getRandom(10) <= percent / 10)
                           {
                              enemyMC.gotoAndStop("enemy");
                           }
                           else
                           {
                              enemyMC.gotoAndStop("trap");
                           }
                           seq--;
                        }
                     }
                     else
                     {
                        trace("All Enmey Loaded");
                        seq = 0;
                     }
                  }
                  ++this.curPathPnt;
               }
            }
         }
      }
      
      private function runTimerFinish(evt:TimerEvent) : void
      {
         Mouse.show();
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.replaceCursor);
         this["panelMC"]["skyMC"].removeEventListener(MouseEvent.CLICK,this.clickMissResult);
         this.stopGameTimer();
         this["panelMC"]["timeUpMC"].gotoAndPlay(2);
         this.allEnemyClean();
      }
      
      private function checkDigits(value:int) : String
      {
         if(value.toString().length < 2)
         {
            return "0" + value.toString();
         }
         return value.toString();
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
         var instMC:MovieClip = this["panelMC"]["instructionMC"];
         instMC.stop();
         instMC["titleTxt"].text = this.langMsnLib[17];
         instMC["instructionTxt"].text = this.langMsnLib[35];
         instMC["lifeTxt"].text = this.langMsnLib[33];
         instMC["lifeNum"].text = this.FULL_HEART_MAX;
         instMC["timeTxt"].text = this.langMsnLib[23];
         instMC["timeCountTxt"].text = this.Timer_Max_Tick / 10 + "s";
         Central.main.initButton(instMC["btnClose"],this.closehelp,null);
      }
      
      public function closehelp(evt:MouseEvent) : void
      {
         this["panelMC"]["instructionMC"].gotoAndStop(1);
         this.onUnpause();
      }
      
      public function initEnemy(mc:MovieClip) : void
      {
         mc["objectMC"].gotoAndPlay("dummy_start");
      }
      
      public function initTrap(mc:MovieClip) : void
      {
         mc["objectMC"].gotoAndPlay("dummy_start");
      }
      
      public function initHeart(mc:MovieClip) : void
      {
         mc["objectMC"].gotoAndPlay("dummy_start");
      }
      
      public function initEnemySetting(mc:MovieClip) : void
      {
         var enemy_id:uint = 0;
         var enemyMC:MovieClip = MovieClip(mc.parent);
         enemy_id = uint(enemyMC.enemyID);
         this.OBSTACLE_STATE_LIST[enemy_id] = "wait";
      }
      
      private function enemyTimeUp(evt:TimerEvent) : void
      {
      }
      
      public function initTrapSetting(mc:MovieClip) : void
      {
         var enemy_id:uint = 0;
         var enemyMC:MovieClip = MovieClip(mc.parent);
         enemy_id = uint(enemyMC.enemyID);
         this.OBSTACLE_STATE_LIST[enemy_id] = "wait";
      }
      
      public function initHeartSetting(mc:MovieClip) : void
      {
         var enemy_id:uint = 0;
         var enemyMC:MovieClip = MovieClip(mc.parent);
         enemy_id = uint(enemyMC.enemyID);
         this.OBSTACLE_STATE_LIST[enemy_id] = "wait";
      }
      
      private function overTarget(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["panelMC"]["cursorMC"];
         if(mc.currentFrame != 2)
         {
            mc.gotoAndStop(2);
         }
      }
      
      private function outTarget(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["panelMC"]["cursorMC"];
         if(mc.currentFrame != 1)
         {
            mc.gotoAndStop(1);
         }
      }
      
      public function hitTarget(enemy_id:uint) : void
      {
         var objectMC:MovieClip = this["panelMC"][this.OBSTACLE_NAME_LIST[enemy_id]]["objectMC"];
         var mc:MovieClip = this["panelMC"]["cursorMC"];
         mc.gotoAndPlay(3);
         if(this.getRandom(2) == 1)
         {
            objectMC.gotoAndPlay("dummy_hit_left");
         }
         else
         {
            objectMC.gotoAndPlay("dummy_hit_right");
         }
         this.OBSTACLE_STATE_LIST[enemy_id] = "idle";
         if(objectMC.timer != null)
         {
            if(objectMC.timer.hasEventListener(TimerEvent.TIMER_COMPLETE))
            {
               objectMC.timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.enemyTimeUp);
               objectMC.timer.stop();
               objectMC.timer.reset();
               objectMC.timer = null;
            }
         }
      }
      
      public function enemyHitEffect(mc:MovieClip) : void
      {
         mc.gotoAndStop(1);
         MovieClip(mc.parent).gotoAndStop(1);
      }
      
      public function heartHitEffect(mc:MovieClip) : void
      {
         mc.gotoAndStop(1);
         mc["heartMC"].play();
      }
      
      public function heartMissEffect(mc:MovieClip) : void
      {
         mc.gotoAndStop(1);
         MovieClip(mc.parent).gotoAndStop(1);
      }
      
      public function enemyMissEffect(mc:MovieClip) : void
      {
         this.mainCombo = 0;
         if(this.numCurrentHeart > 0)
         {
            mc["penaltyMC"].play();
         }
         mc.gotoAndStop(1);
         if(this.numCurrentHeart > 0)
         {
            this.decHeartBar(--this.numCurrentHeart);
         }
         if(this.numCurrentHeart == 0)
         {
            this.checkHeartBar();
         }
      }
      
      public function removeHitArea(mc:MovieClip) : void
      {
         var enemy_id:uint = uint(MovieClip(mc.parent).enemyID);
         this.OBSTACLE_STATE_LIST[enemy_id] = "idle";
      }
      
      public function trapHitEffect(mc:MovieClip) : void
      {
         if(this.numCurrentHeart > 0)
         {
            mc["penaltyMC"].play();
         }
         mc.stop();
         if(this.numCurrentHeart > 0)
         {
            this.decHeartBar(--this.numCurrentHeart);
         }
         if(this.numCurrentHeart == 0)
         {
            this.checkHeartBar();
         }
      }
      
      public function trapMissEffect(mc:MovieClip) : void
      {
         mc.gotoAndStop(1);
         MovieClip(mc.parent).gotoAndStop(1);
      }
      
      private function getRandom(t_num:uint) : uint
      {
         return Math.floor(Math.random() * t_num);
      }
      
      private function allEnemyLoaded() : Boolean
      {
         var enemyName:String = null;
         var enemyMC:MovieClip = null;
         var t_result:Boolean = true;
         for(var i:uint = 0; i < this.OBSTACLE_NAME_LIST.length; i++)
         {
            enemyName = this.OBSTACLE_NAME_LIST[i];
            enemyMC = this["panelMC"][enemyName];
            if(enemyMC.currentLabel == "idle")
            {
               t_result = false;
            }
         }
         return t_result;
      }
      
      public function getScoreTxt(mc:MovieClip) : void
      {
         this.mainScore += this.SCORE_HIT;
         this.updateMainScore();
      }
      
      public function getComboTxt(mc:MovieClip) : void
      {
         if(this.mainCombo != 0)
         {
            mc["comboTxt"]["txt"].text = this.mainCombo + 1 + " hit";
            this.mainScore += this.mainCombo * this.SCORE_COMBO;
            this.updateMainScore();
         }
         else
         {
            mc["comboTxt"]["txt"].text = "";
         }
         this.updateMainChanage(this.mainCombo * this.SCORE_COMBO + this.SCORE_HIT);
         ++this.mainCombo;
      }
      
      public function getHeartTxt(mc:MovieClip) : void
      {
         if(this.numCurrentHeart != this.numFullHeart)
         {
            ++this.numCurrentHeart;
            this.addHeartBar(this.numCurrentHeart);
         }
      }
      
      public function getPenaltyTxt(mc:MovieClip) : void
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
      
      private function updateMainChanage(num:int) : void
      {
      }
      
      public function resetEnemy(mc:MovieClip) : void
      {
         Out.debug(this,"resetEnemy :: Hank");
         if(this.numCurrentHeart > 0)
         {
            MovieClip(mc.parent.parent).gotoAndStop(1);
         }
      }
      
      private function resetAllEnemy() : void
      {
         var enemyName:String = null;
         var enemyMC:MovieClip = null;
         for(var i:uint = 0; i < this.OBSTACLE_NAME_LIST.length; i++)
         {
            enemyName = this.OBSTACLE_NAME_LIST[i];
            enemyMC = this["panelMC"][enemyName];
            enemyMC.gotoAndStop("idle");
         }
      }
      
      private function stopAllEnmey() : void
      {
         var enemyName:String = null;
         var enemyMC:MovieClip = null;
         for(var i:uint = 0; i < this.OBSTACLE_NAME_LIST.length; i++)
         {
            enemyName = this.OBSTACLE_NAME_LIST[i];
            enemyMC = this["panelMC"][enemyName];
            if(enemyMC.currentLabel != "idle")
            {
               if(enemyMC["objectMC"].currentLabel != "idle")
               {
                  if(enemyMC["objectMC"].timer != null)
                  {
                     enemyMC["objectMC"].timer.stop();
                  }
                  enemyMC["objectMC"].stop();
               }
            }
         }
      }
      
      private function runAllEnmey() : void
      {
         var enemyName:String = null;
         var enemyMC:MovieClip = null;
         for(var i:uint = 0; i < this.OBSTACLE_NAME_LIST.length; i++)
         {
            enemyName = this.OBSTACLE_NAME_LIST[i];
            enemyMC = this["panelMC"][enemyName];
            if(enemyMC.currentLabel != "idle")
            {
               if(enemyMC["objectMC"].currentLabel != "idle")
               {
                  if(enemyMC["objectMC"].timer != null)
                  {
                     enemyMC["objectMC"].timer.start();
                  }
                  else
                  {
                     enemyMC["objectMC"].play();
                  }
               }
            }
         }
      }
      
      private function setHeartBar(numHeart:uint) : void
      {
         var barMC:MovieClip = MovieClip(this["panelMC"]["heartBarMC"]);
         barMC.gotoAndStop(this.FULL_HEART_MAX - numHeart + 1);
      }
      
      private function addHeartBar(numHeart:uint) : void
      {
         var barMC:MovieClip = MovieClip(this["panelMC"]["heartBarMC"]);
         barMC.gotoAndStop(this.FULL_HEART_MAX - numHeart + 1);
         if(numHeart != this.FULL_HEART_MAX)
         {
            barMC["flashMC"].gotoAndStop(1);
         }
      }
      
      private function decHeartBar(numHeart:uint) : void
      {
         var barMC:MovieClip = MovieClip(this["panelMC"]["heartBarMC"]);
         barMC.gotoAndStop(this.FULL_HEART_MAX - numHeart + 1);
         barMC["flashMC"].gotoAndPlay(2);
      }
      
      private function checkHeartBar() : void
      {
         if(this.numCurrentHeart == 0)
         {
            Mouse.show();
            if(stage.hasEventListener(MouseEvent.MOUSE_MOVE))
            {
               stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.replaceCursor);
            }
            this.setResultTimer();
            this.stopGameTimer();
         }
      }
      
      private function setResultTimer() : void
      {
         this.ResultTimer = new Timer(this.Timer_Second,10);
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
      
      private function loseTimerEnd(evt:TimerEvent) : void
      {
         this.stopResultTimer();
         this.resetAllEnemy();
         this["panelMC"]["skyMC"].removeEventListener(MouseEvent.CLICK,this.clickMissResult);
         this.gotoLose();
         this.numCurrentHeart = -1;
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
         var enemyName:String = null;
         var enemyMC:MovieClip = null;
         for(var i:uint = 0; i < this.OBSTACLE_NAME_LIST.length; i++)
         {
            enemyName = this.OBSTACLE_NAME_LIST[i];
            enemyMC = this["panelMC"][enemyName];
            enemyMC.gotoAndStop("idle");
         }
      }
      
      public function onShowPayPanel(mc:MovieClip) : void
      {
         Central.main.initButton(mc["confirmBtn"],this.confirmBuyTime,Central.main.langLib.get(1317));
         mc["costLabel"].text = Central.main.langLib.btnTxt(ButtonData.REQUIRE);
         mc["costTxt"].text = this.PRICE_OF_TOKEN;
         mc["myTokenTxt"].text = Central.main.account.getAccountBalance();
      }
      
      private function showMouse(evt:MouseEvent = null) : void
      {
         Mouse.show();
      }
      
      private function hideMouse(evt:MouseEvent = null) : void
      {
         Mouse.hide();
      }
      
      private function confirmBuyTime(evt:MouseEvent) : void
      {
         var mid:String = null;
         var accountToken:int = int(Central.main.account.getAccountBalance());
         if(accountToken < this.PRICE_OF_TOKEN)
         {
            Central.main.showInfo(Central.main.langLib.get(166));
            return;
         }
         this["panelMC"]["bombMC"].play();
         Central.main.account.balance = accountToken - this.PRICE_OF_TOKEN;
         this["panelMC"]["payPanel"]["myTokenTxt"].text = Central.main.account.getAccountBalance();
         if(Central.mission.curMissionID == "msn240")
         {
            mid = String(Central.mission.curMissionID).slice(3);
            Central.main.amfClient.service("CharacterDAO.payMinigame",[Central.main.account.getAccountSessionKey(),mid],this.confirmBuyTimeResponse);
         }
         else
         {
            Central.main.onError("516","");
         }
      }
      
      private function confirmBuyTimeResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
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

