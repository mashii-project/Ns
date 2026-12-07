package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.utils.Timer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol103")]
   public class SkillReduceProgress extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var frame:String;
      
      private const ICON_SCALE:Number = 1;
      
      private var instant_price:int = 200;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      private var itemName:String = "item500";
      
      private var trainingTimer:Timer;
      
      public function SkillReduceProgress()
      {
         addFrameScript(0,this.frame1,9,this.frame10,29,this.frame30);
         super();
         this.langArr = Central.main.langLib.get(1615);
      }
      
      public function show(param1:String = null) : void
      {
         Central.main.isPopupType = new String();
         this.frame = param1;
         this.gotoAndPlay("show");
         if(this.frame == "gear")
         {
            Central.main.isPopupType = "gear";
         }
         else if(this.frame == null)
         {
            Central.main.isPopupType = "village";
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         if(Central.main.isPopupType == "gear")
         {
            Central.main.mapMenu.updateEquipmentListEssence();
         }
         if(Central.main.isPopupType == "skill")
         {
            Central.main.isPopupType = "clear";
         }
         this.stopTrainingTimer();
         this.gotoAndPlay("exit");
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = null;
         param1.stop();
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         var _loc3_:Object = Central.main.getMainChar().trainingSkill;
         GF.removeAllChild(param1["iconMC"]["iconHolder"]);
         param1["iconMC"].visible = false;
         var _loc4_:MovieClip = Central.main.getLib(Central.main.SKILL_DATA[_loc3_.id].swfName);
         _loc4_.scaleX = this.ICON_SCALE;
         _loc4_.scaleY = this.ICON_SCALE;
         param1["iconMC"].visible = true;
         param1["iconMC"]["iconHolder"].addChild(_loc4_);
         var _loc5_:String = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc3_.id);
         Central.main.showDynamicTooltip(param1["iconMC"],String("<font size=\'16\'>" + _loc5_ + "</font>"));
         param1["titleTxt"].text = Central.main.SKILL_DATA[_loc3_.id].name;
         param1["percentBar"].visible = false;
         if(this.frame == "skill")
         {
            this.updateSkillTimerProgress();
            Central.main.isPopupType = "skill";
         }
         else
         {
            this.updateSkillTimerProgress();
            if(this.trainingTimer == null)
            {
               this.trainingTimer = new Timer(1000,_loc3_.time);
               this.trainingTimer.addEventListener(TimerEvent.TIMER,this.onUpdateProgress);
               this.trainingTimer.start();
            }
         }
         param1["descrcipt1"].text = this.langArr[3];
         param1["descrcipt2"].text = this.langArr[4];
         param1["descrcipt0"].text = this.langArr[12];
         param1["trainTxt"].text = this.langArr[16];
         this.updateInventory();
         param1["lbl_loginnotice2"].text = this.langArr[2];
         _loc2_ = new MovieClip();
         _loc2_ = Central.main.getLib("Pill_1");
         param1["MC1"]["iconHolder"].addChild(_loc2_);
         Central.main.showDynamicTooltip(param1["MC1"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item500") + "</font>"));
         _loc2_ = new MovieClip();
         _loc2_ = Central.main.getLib("Pill_5");
         param1["MC2"]["iconHolder"].addChild(_loc2_);
         Central.main.showDynamicTooltip(param1["MC2"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item501") + "</font>"));
         param1["MC1"]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         param1["MC1"]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         param1["MC1"]["clickMask"].buttonMode = true;
         param1["MC2"]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         param1["MC2"]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         param1["MC2"]["clickMask"].buttonMode = true;
         param1["useBtn"]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         param1["useBtn"]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         Central.main.initButton(param1["upgradeBtn"],this.gotoEmblem,ButtonData.GET_NOW);
         Central.main.initButton(param1["announceBtn"],this.showRequestPage,this.langArr[6]);
         Out.debug("TMR: ",String(Central.main.getMainChar().trainingSkill.time));
      }
      
      private function onUpdateProgress(param1:TimerEvent) : void
      {
         if(Central.main.getMainChar().trainingSkill != null)
         {
            --Central.main.getMainChar().trainingSkill.time;
         }
         this.gotoUpdateTimerProgress();
      }
      
      private function gotoUpdateTimerProgress() : void
      {
         if(Central.main.getMainChar().trainingSkill == null)
         {
            this.stopTrainingTimer();
            this.hide();
            return;
         }
         if(Central.main.getMainChar().trainingSkill.time <= 0)
         {
            this.stopTrainingTimer();
            this["panel"]["MC1"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["MC1"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["MC2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["MC2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["useBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["useBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            if(Central.main.isPopupType == "village" || Central.main.isPopupType == "gear")
            {
               Out.debug(this,"SkillReduceProcess >> gotoUpdateTimerProgress");
               Central.main.getMainChar().verifyTrainingSkill(this.callback);
            }
         }
         else
         {
            this.updateSkillTimerProgress();
         }
      }
      
      public function stopTrainingTimer() : void
      {
         if(this.trainingTimer != null)
         {
            this.trainingTimer.reset();
            this.trainingTimer.stop();
            this.trainingTimer.removeEventListener(TimerEvent.TIMER,this.onUpdateProgress);
            this.trainingTimer = null;
         }
      }
      
      private function updateInventory() : *
      {
         var _loc1_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc1_.length)
         {
            if(_loc1_[_loc4_] == "item500")
            {
               _loc2_++;
            }
            else if(_loc1_[_loc4_] == "item501")
            {
               _loc3_++;
            }
            _loc4_++;
         }
         this["panel"]["ownTxt_1"].text = this.langArr[5] + _loc2_;
         if(_loc2_ <= 0)
         {
            Central.main.disableButton(this["panel"]["useBtn"],this.gotoUse,ButtonData.USE);
            this["panel"]["useBtn"].filters = [this.dimFilter];
         }
         else
         {
            Central.main.initButton(this["panel"]["useBtn"],this.gotoUse,ButtonData.USE);
            this["panel"]["useBtn"].itemName = "item500";
            this["panel"]["useBtn"].filters = null;
         }
         if(_loc3_ <= 0)
         {
            this["panel"]["ownTxt_2"].text = "";
            this["panel"]["useBtn2"].visible = false;
            Central.main.disableButton(this["panel"]["useBtn2"],this.gotoUse,ButtonData.USE);
            this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["buyBtn"].visible = true;
            Central.main.initButton(this["panel"]["buyBtn"],this.gotoBuy,this.instant_price);
            this["panel"]["buyBtn"]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["buyBtn"]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         }
         else
         {
            this["panel"]["ownTxt_2"].text = this.langArr[5] + _loc3_;
            this["panel"]["useBtn2"].visible = true;
            Central.main.initButton(this["panel"]["useBtn2"],this.gotoUse,ButtonData.USE);
            this["panel"]["useBtn2"]["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["useBtn2"]["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["useBtn2"].itemName = "item501";
            this["panel"]["buyBtn"].visible = false;
            Central.main.disableButton(this["panel"]["buyBtn"],this.gotoBuy,this.instant_price);
            this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         }
      }
      
      private function checkDigits(param1:int) : String
      {
         if(param1.toString().length < 2)
         {
            return "0" + param1.toString();
         }
         return param1.toString();
      }
      
      public function updateSkillTimerProgress() : void
      {
         var _loc1_:MovieClip = this["panel"];
         if(Central.main.getMainChar().trainingSkill.time <= 0)
         {
            _loc1_["timeTxt"].text = "00:00:00";
            _loc1_["percentBarNow"].scaleX = 1;
            return;
         }
         var _loc2_:* = Central.main.getMainChar().trainingSkill.time;
         var _loc3_:* = Math.floor(Central.main.getMainChar().trainingSkill.time / 60);
         var _loc4_:* = Math.floor(_loc3_ / 60);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc1_["timeTxt"].text = this.checkDigits(_loc4_) + ":" + this.checkDigits(_loc3_) + ":" + this.checkDigits(_loc2_);
         _loc1_["percentBarNow"].visible = true;
         _loc1_["percentBarNow"].scaleX = (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600 - Central.main.getMainChar().trainingSkill.time) / (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600);
      }
      
      private function moveOver(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.parent.name)
         {
            case "MC1":
            case "useBtn":
               this["panel"]["percentBar"].visible = true;
               this["panel"]["percentBar"].scaleX = (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600 - Central.main.getMainChar().trainingSkill.time + 30 * 60) / (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600);
               if(this["panel"]["percentBar"].scaleX >= 1)
               {
                  this["panel"]["percentBar"].scaleX = 1;
               }
               break;
            case "MC2":
            case "buyBtn":
            case "useBtn2":
               this["panel"]["percentBar"].visible = true;
               this["panel"]["percentBar"].scaleX = 1;
         }
      }
      
      private function moveOut(param1:MouseEvent) : void
      {
         this["panel"]["percentBar"].visible = false;
         this["panel"]["percentBar"].scaleX = 0;
      }
      
      private function gotoUse(param1:MouseEvent) : void
      {
         if(Central.main.getMainChar().trainingSkill.time < 60)
         {
            return;
         }
         this.itemName = String(MovieClip(param1.currentTarget).itemName);
         Out.debug(this,"gotoUse :: itemName >> " + this.itemName);
         var _loc2_:String = Central.main.getHash(this.itemName);
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.reduceTrainTime",[Account.getAccountSessionKey(),this.itemName,_loc2_],this.onAmfreduceTrainTime);
      }
      
      private function onAmfreduceTrainTime(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         Central.main.hideAmfLoading();
         var _loc3_:Object = Central.main.getMainChar().trainingSkill;
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(param1.error));
            return;
         }
         Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,this.itemName);
         this.updateInventory();
         var _loc4_:int = param1.result as int;
         if(_loc4_ < 0)
         {
            this.trainSkillFailure();
         }
         else if(_loc4_ == 0)
         {
            Central.main.getMainChar().addNewSkill(_loc3_.id);
            Central.main.getMainChar().trainingSkill = null;
            this["panel"]["MC1"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["MC1"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["MC2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["MC2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["useBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["useBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
            this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
            if(Central.main.isPopupType == "village" || Central.main.isPopupType == "gear")
            {
               Central.main.updateMapSideBtn();
            }
            else if(Central.main.checkGameStatus() == Timeline.PANEL)
            {
               _loc2_ = Central.panel.getInstance().curPanel;
               _loc2_.updateSkillList();
            }
            else
            {
               Central.main.mapMenu.updateSkillList();
               Central.main.updateMapSideBtn();
            }
            this.hide();
         }
         else if(_loc4_ > 0)
         {
            Central.main.getMainChar().trainingSkill.time = _loc4_;
            this.updateSkillTimerProgress();
         }
      }
      
      private function callback() : void
      {
         this.hide();
         Central.main.updateMapSideBtn();
      }
      
      private function trainSkillFailure() : void
      {
         Central.main.onError();
      }
      
      private function gotoBuy(param1:MouseEvent) : void
      {
         var _loc2_:String = new String();
         if(Central.main.getMainChar().trainingSkill.time < 60)
         {
            return;
         }
         if(Account.getAccountBalance() < this.instant_price)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         Central.token.getInstance().instantTrain();
         this["panel"]["MC1"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         this["panel"]["MC1"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         this["panel"]["MC2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         this["panel"]["MC2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         this["panel"]["useBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         this["panel"]["useBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         this["panel"]["buyBtn"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.moveOver);
         this["panel"]["useBtn2"]["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.moveOut);
         this.hide();
      }
      
      private function gotoEmblem(param1:MouseEvent) : *
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1452),"CreateChar");
      }
      
      private function showRequestPage(param1:MouseEvent) : *
      {
         Central.sns.sendRequestNotify(this.langArr[10],"","reduce_train",Central.main.getMainChar().trainingSkill.id);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.onShow(this);
         this.stop();
      }
      
      internal function frame30() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

