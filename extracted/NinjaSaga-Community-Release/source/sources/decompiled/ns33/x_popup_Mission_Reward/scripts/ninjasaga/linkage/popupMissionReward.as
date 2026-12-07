package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.system.Capabilities;
   import flash.utils.Timer;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol35")]
   public class popupMissionReward extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var itemArr:Array = ["wpn1","wpn2","wpn3","wpn4","wpn5","wpn6"];
      
      private var itemGet:String = "wpn3";
      
      private var timeArray:Array;
      
      private var loopPosition:int;
      
      private var loopPositionMax:int = 6;
      
      private var timer:Timer;
      
      public function popupMissionReward()
      {
         addFrameScript(0,this.frame1,9,this.frame10,15,this.frame16,28,this.frame29);
         super();
         this.itemArr = Central.main.sMissionRewardList.toString().split(",");
         var _loc1_:int = 0;
         while(_loc1_ < this.itemArr.length)
         {
            trace(this.itemArr);
            trace("this.itemArr[i] " + this.itemArr[_loc1_]);
            this.itemArr[_loc1_] = this.itemArr[_loc1_].replace("_","");
            _loc1_++;
         }
         this.itemGet = Central.main.sMissionRewardItem;
         this.show();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "S級任務獎勵" : "Grade S Mission Reward"];
         this.panelContent.arrB = [];
         this.panelContent.arrC = [["btnSpin"],this.spin,!this.timeArray];
         this.panelContent.arrD = [];
         this.panelContent.arrE = [["btnSpin"],!this.timeArray];
         this.panelContent.arrF = [];
         this.panelContent.arrG = [["iconMc2_0"],this.itemArr[0].split("_")[0],this.itemArr[0].split("_")[1] ? this.itemArr[0].split("_")[1] : "1",["iconMc2_1"],this.itemArr[1].split("_")[0],this.itemArr[1].split("_")[1] ? this.itemArr[1].split("_")[1] : "1",["iconMc2_2"],this.itemArr[2].split("_")[0],this.itemArr[2].split("_")[1] ? this.itemArr[2].split("_")[1] : "1",["iconMc2_3"],this.itemArr[3].split("_")[0],this.itemArr[3].split("_")[1] ? this.itemArr[3].split("_")[1] : "1",["iconMc2_4"],this.itemArr[4].split("_")[0],this.itemArr[4].split("_")[1] ? this.itemArr[4].split("_")[1] : "1",["iconMc2_5"],this.itemArr[5].split("_")[0],this.itemArr[5].split("_")[1] ? this.itemArr[5].split("_")[1] : "1"];
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleX = 0.75;
            this.mc.scaleY = 0.75;
            this.mc.x += 125;
         }
         this.loadPanelContent();
      }
      
      private function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
      }
      
      public function spin(param1:MouseEvent) : void
      {
         this.timeArray = this.getTimeArray(this.itemArr.indexOf(this.itemGet));
         trace(this.timeArray);
         this.loopPosition = -1;
         this.timeUp();
         this.loadPanelContent();
      }
      
      private function timeUp(param1:TimerEvent = null) : void
      {
         var _loc2_:int = 0;
         if(this.timer)
         {
            this.timer.stop();
            this.timer.removeEventListener(TimerEvent.TIMER,this.timeUp);
            this.timer = null;
         }
         _loc2_ = 0;
         while(_loc2_ < this.loopPositionMax)
         {
            this.mc["iconMc2_" + _loc2_].gotoAndStop(1);
            _loc2_++;
         }
         if(this.loopPosition >= 0)
         {
            this.mc["iconMc2_" + this.loopPosition].gotoAndStop(2);
         }
         if(this.timeArray.length > 0)
         {
            ++this.loopPosition;
            if(this.loopPosition >= this.loopPositionMax)
            {
               this.loopPosition = 0;
            }
            this.timer = new Timer(this.timeArray.shift());
            this.timer.addEventListener(TimerEvent.TIMER,this.timeUp);
            this.timer.start();
         }
         else
         {
            this.hide();
            Central.main.validateAmfResponse({
               "status":1,
               "error":0,
               "update_inventory":{
                  "add_item_id":[this.itemGet],
                  "remove_item_id":[this.itemGet]
               }
            });
         }
      }
      
      private function getTimeArray(param1:int) : Array
      {
         var _loc2_:int = 0;
         var _loc3_:Number = 0;
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         _loc2_ = 0;
         while((_loc2_ - 2) % 6 != param1 || Math.random() > 0.1 || _loc5_ < 10)
         {
            if((_loc2_ - 2) % 6 == param1)
            {
               _loc5_++;
            }
            _loc3_ += 0.001;
            _loc4_.push(int(1 / _loc3_));
            _loc2_++;
         }
         return _loc4_.reverse();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         MovieClip(this).onShow(this);
      }
      
      internal function frame16() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

