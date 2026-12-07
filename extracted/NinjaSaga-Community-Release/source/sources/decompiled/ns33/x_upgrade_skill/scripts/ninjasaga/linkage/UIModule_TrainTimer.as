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
   import gs.TweenLite;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TokenData;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol123")]
   public class UIModule_TrainTimer extends MovieClip
   {
      
      public var skillTimerMC:MovieClip;
      
      public var progressHolder:MovieClip;
      
      public var skillFdTimerMC:MovieClip;
      
      private var cb_fn:Function;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var firstUpdateProgress:Boolean = true;
      
      private var trainingTimer:Timer;
      
      private var packageMC:MovieClip;
      
      public function UIModule_TrainTimer()
      {
         super();
         addFrameScript(0,frame1);
      }
      
      public function setInterceptCallback(param1:Function) : void
      {
         this.cb_fn = param1;
      }
      
      public function startTrainSkillModule(param1:Function = null) : void
      {
         this.visible = false;
         this.cb_fn = param1;
         Central.main.getMainChar().verifyTrainingSkill(this.verifyTrainingFdSkill);
      }
      
      public function verifyTrainingFdSkill() : void
      {
         Central.main.getMainChar().verifyTrainingFdSkill(this.updateProgress);
      }
      
      public function updateProgress() : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 0;
         this.visible = true;
         var _loc1_:Object = Central.main.getMainChar().trainingSkill;
         var _loc2_:Object = Central.main.getMainChar().trainingFdSkill;
         if(_loc1_ == null && _loc2_ == null)
         {
            this.visible = false;
            Central.main.mapMenu.trainSuccess = true;
         }
         else
         {
            _loc3_ = this;
            _loc3_.visible = true;
            if(_loc3_["skillTimerMC"]["iconMC"].hasEventListener(MouseEvent.CLICK))
            {
               Central.main.disableButton(_loc3_["skillTimerMC"]["iconMC"],this.onShowSkillTimer,null);
            }
            if(_loc3_["skillFdTimerMC"]["iconMC"])
            {
               Central.main.disableButton(_loc3_["skillFdTimerMC"]["iconMC"],this.onShowFdSkillTimer,null);
            }
            if(_loc1_ == null)
            {
               _loc3_["skillTimerMC"].visible = false;
               _loc3_["skillFdTimerMC"].visible = true;
               _loc3_["skillFdTimerMC"]["barMC"].x = 14;
               _loc3_["skillFdTimerMC"]["iconMC"]["timeTxt"].visible = false;
               _loc3_["skillFdTimerMC"].x = -14;
               this.updateFdSkillTimerInfo();
            }
            else if(_loc2_ == null)
            {
               _loc3_["skillFdTimerMC"].visible = false;
               _loc3_["skillTimerMC"].visible = true;
               _loc3_["skillTimerMC"]["barMC"].x = 14;
               _loc3_["skillTimerMC"]["iconMC"]["timeTxt"].visible = false;
               _loc3_["skillTimerMC"].x = -14;
               this.updateSkillTimerInfo();
            }
            else
            {
               if(this.firstUpdateProgress)
               {
                  _loc3_["skillTimerMC"].x = 88;
                  _loc3_["skillFdTimerMC"].x = 175;
               }
               else
               {
                  _loc3_["skillTimerMC"].x = -14;
                  _loc3_["skillFdTimerMC"].x = 45;
               }
               _loc3_["skillTimerMC"]["barMC"].x = -224;
               _loc3_["skillTimerMC"].visible = true;
               _loc3_["skillFdTimerMC"].visible = true;
               this.updateSkillTimerInfo();
               this.updateFdSkillTimerInfo();
               Central.main.initButton(_loc3_["skillTimerMC"]["iconMC"],this.onShowSkillTimer,null);
               Central.main.initButton(_loc3_["skillFdTimerMC"]["iconMC"],this.onShowFdSkillTimer,null);
            }
            this.gotoUpdateTimerProgress();
            _loc4_ = 0;
            if(_loc1_ != null)
            {
               _loc4_ = uint(Central.main.getMainChar().getTrainingSkillRemaining());
            }
            if(_loc2_ != null)
            {
               if(_loc2_.remainingTime > _loc4_)
               {
                  _loc4_ = uint(_loc2_.remainingTime);
               }
            }
            if(trainingTimer == null && _loc4_ > 0)
            {
               this.trainingTimer = new Timer(1000,_loc4_);
               this.trainingTimer.addEventListener(TimerEvent.TIMER,this.onUpdateProgress);
               this.trainingTimer.start();
            }
         }
         this.firstUpdateProgress = false;
         if(this.cb_fn != null)
         {
            this.cb_fn();
         }
      }
      
      private function onUpdateProgress(param1:TimerEvent) : void
      {
         var _loc2_:Object = Central.main.getMainChar().trainingSkill;
         var _loc3_:Object = Central.main.getMainChar().trainingFdSkill;
         if(_loc3_ != null)
         {
            --_loc3_.remainingTime;
         }
         this.gotoUpdateTimerProgress();
      }
      
      private function gotoUpdateTimerProgress() : void
      {
         var _loc1_:Object = Central.main.getMainChar().trainingSkill;
         var _loc2_:Object = Central.main.getMainChar().trainingFdSkill;
         if(_loc1_ == null && _loc2_ == null)
         {
            this.stopTrainingTimer();
            if(Central.main.isPopupType == "skill")
            {
               this.packageMC.hide();
               GF.removeAllChild(this["progressHolder"]);
            }
            this.visible = false;
         }
         else
         {
            if(Central.main.isPopupType == "skill")
            {
               this.packageMC.updateSkillTimerProgress();
            }
            this.updateSkillTimerProgress();
            this.updateFdSkillTimerProgress();
         }
      }
      
      private function updateSkillTimerProgress() : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:Object = Central.main.getMainChar().trainingSkill;
         var _loc2_:MovieClip = this["skillTimerMC"]["barMC"];
         var _loc3_:MovieClip = this["skillTimerMC"]["iconMC"];
         if(_loc1_ == null)
         {
            if(this["skillTimerMC"].visible == true)
            {
               this["skillTimerMC"].visible = false;
            }
            return;
         }
         _loc4_ = int(Central.main.getMainChar().getTrainingSkillRemaining());
         if(_loc4_ <= 0)
         {
            if(Central.main.isPopupType == "skill")
            {
               this.packageMC.hide();
               GF.removeAllChild(this["progressHolder"]);
            }
            _loc2_["timeTxt"].text = "00:00:00";
            _loc2_["percentBar"].scaleX = 1;
         }
         if(_loc4_ == 0)
         {
            Central.main.getMainChar().verifyTrainingSkill(this.updateProgress);
         }
         if(_loc4_ <= 0)
         {
            return;
         }
         _loc5_ = _loc4_;
         _loc6_ = Math.floor(_loc5_ / 60);
         _loc7_ = Math.floor(_loc6_ / 60);
         _loc5_ %= 60;
         _loc6_ %= 60;
         _loc2_["timeTxt"].text = this.checkDigits(_loc7_) + ":" + this.checkDigits(_loc6_) + ":" + this.checkDigits(_loc5_);
         _loc3_["timeTxt"].text = this.checkDigits(_loc7_) + ":" + this.checkDigits(_loc6_) + ":" + this.checkDigits(_loc5_);
         if(Central.main.Features.FEATURE_HALF_TRAIN_TIME)
         {
            _loc2_["percentBar"].scaleX = (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600 / 2 - _loc4_) / (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600) / 2;
         }
         else
         {
            _loc2_["percentBar"].scaleX = (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600 - _loc4_) / (Central.main.SKILL_DATA[Central.main.getMainChar().trainingSkill.id]["train_time"] * 3600);
         }
      }
      
      private function updateFdSkillTimerProgress() : void
      {
         var _loc7_:Array = null;
         var _loc1_:Object = Central.main.getMainChar().trainingFdSkill;
         var _loc2_:MovieClip = this["skillFdTimerMC"]["barMC"];
         var _loc3_:MovieClip = this["skillFdTimerMC"]["iconMC"];
         if(_loc1_ == null)
         {
            if(this["skillFdTimerMC"].visible == true)
            {
               this["skillFdTimerMC"].visible = false;
            }
            return;
         }
         var _loc4_:int = int(_loc1_.remainingTime);
         if(_loc4_ < 0)
         {
            _loc4_ = 0;
         }
         var _loc5_:int = Math.floor(_loc4_ / 60);
         var _loc6_:int = Math.floor(_loc5_ / 60);
         _loc4_ %= 60;
         _loc5_ %= 60;
         if(!_loc2_["btnUnlearn"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(_loc2_["btnUnlearn"],this.confirmUnlearnSkill,ButtonData.VISITFRIENDSTOP);
         }
         if(_loc2_["percentBar"])
         {
            _loc2_["percentBar"].scaleX = (_loc1_.trainingTime * 60 * 60 - (_loc4_ + _loc5_ * 60 + _loc6_ * 60 * 60)) / (_loc1_.trainingTime * 60 * 60);
         }
         if(_loc2_["timeTxt"])
         {
            _loc2_["timeTxt"].text = this.checkDigits(_loc6_) + ":" + this.checkDigits(_loc5_) + ":" + this.checkDigits(_loc4_);
         }
         _loc3_["timeTxt"].text = this.checkDigits(_loc6_) + ":" + this.checkDigits(_loc5_) + ":" + this.checkDigits(_loc4_);
         if(_loc1_.remainingTime > 0 && Boolean(_loc2_["btnPractice"]))
         {
            Central.main.disableButton(_loc2_["btnPractice"],this.practiceFdSkill,"");
            _loc2_["btnPractice"].filters = [dimFilter];
         }
         else if(_loc6_ == 0 && _loc5_ == 0 && _loc4_ == 0 && Boolean(_loc2_["btnPractice"]))
         {
            Central.main.initButton(_loc2_["btnPractice"],this.practiceFdSkill,ButtonData.PRACTICE);
            _loc2_["btnPractice"].filters = null;
            _loc2_["timeTxt"].text = "";
            if(_loc1_.progress >= 80)
            {
               _loc7_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_SKILL) as Array;
               if(_loc7_.indexOf(_loc1_.skill) < 0)
               {
                  if(_loc7_)
                  {
                     _loc7_.push(_loc1_.skill);
                  }
                  else
                  {
                     _loc7_ = [_loc1_.skill];
                  }
               }
            }
         }
         if(_loc1_.remainingTime <= -(48 * 60 * 60))
         {
            Central.main.disableButton(_loc2_["btnPractice"],this.practiceFdSkill,"");
            _loc2_["btnPractice"].filters = [dimFilter];
            _loc2_["timeTxt"].text = Central.main.langLib.titleTxt(TitleData.VISITFRIENDEXPIRED);
            _loc3_["timeTxt"].text = Central.main.langLib.titleTxt(TitleData.VISITFRIENDEXPIRED);
         }
      }
      
      private function updateSkillTimerInfo() : void
      {
         var _loc1_:Object = Central.main.getMainChar().trainingSkill;
         var _loc2_:MovieClip = this["skillTimerMC"];
         _loc2_["barMC"]["skillTypeIcon"].gotoAndStop(Central.main.SKILL_DATA[_loc1_.id].type);
         _loc2_["barMC"]["skillNameTxt"].text = Central.main.SKILL_DATA[_loc1_.id].name;
         Central.main.hideDynamicTooltip(_loc2_["iconMC"]);
         var _loc3_:String = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc1_.id);
         Central.main.showDynamicTooltip(_loc2_["iconMC"],String("<font size=\'16\'>" + _loc3_ + "</font>"));
      }
      
      private function updateFdSkillTimerInfo() : void
      {
         var _loc1_:Object = Central.main.getMainChar().trainingFdSkill;
         var _loc2_:MovieClip = this["skillFdTimerMC"];
         _loc2_["barMC"]["skillTypeIcon"].gotoAndStop(Central.main.SKILL_DATA[_loc1_.skill].type);
         _loc2_["barMC"]["skillNameTxt"].text = Central.main.SKILL_DATA[_loc1_.skill].name;
         Central.main.hideDynamicTooltip(_loc2_["iconMC"]);
         var _loc3_:String = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc1_.skill);
         Central.main.showDynamicTooltip(_loc2_["iconMC"],String("<font size=\'16\'>" + _loc3_ + "</font>"));
      }
      
      private function onShowSkillTimer(param1:MouseEvent = null) : void
      {
         this["skillTimerMC"]["iconMC"]["timeTxt"].visible = false;
         this["skillFdTimerMC"]["iconMC"]["timeTxt"].visible = true;
         TweenLite.to(this["skillTimerMC"],0.6,{
            "x":-14,
            "onComplete":null
         });
         TweenLite.to(this["skillFdTimerMC"],0.6,{
            "x":258,
            "onComplete":null
         });
         TweenLite.to(this["skillTimerMC"]["barMC"],0.6,{
            "x":14,
            "onComplete":null
         });
         TweenLite.to(this["skillFdTimerMC"]["barMC"],0.6,{
            "x":-224,
            "onComplete":null
         });
      }
      
      private function onShowFdSkillTimer(param1:MouseEvent = null) : void
      {
         this["skillTimerMC"]["iconMC"]["timeTxt"].visible = true;
         this["skillFdTimerMC"]["iconMC"]["timeTxt"].visible = false;
         TweenLite.to(this["skillTimerMC"],0.6,{
            "x":-14,
            "onComplete":null
         });
         TweenLite.to(this["skillFdTimerMC"],0.6,{
            "x":45,
            "onComplete":null
         });
         TweenLite.to(this["skillTimerMC"]["barMC"],0.6,{
            "x":-224,
            "onComplete":null
         });
         TweenLite.to(this["skillFdTimerMC"]["barMC"],0.6,{
            "x":14,
            "onComplete":null
         });
      }
      
      private function practiceFdSkillconfirm() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("VisitFriendService.getLearnedSkill",[Account.getAccountSessionKey()],onPracticeFdSkill);
      }
      
      private function practiceFdSkill(param1:MouseEvent) : void
      {
         this.practiceFdSkillconfirm();
      }
      
      private function onPracticeFdSkill(param1:Object) : void
      {
         var _loc3_:Array = null;
         var _loc4_:MovieClip = null;
         var _loc2_:Object = Central.main.getMainChar().trainingFdSkill;
         Central.main.hideAmfLoading();
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onAmfUnlearnSkillResult :: error code " + String(param1.error));
            return;
         }
         if(String(param1.status) == AMFData.STATUS_SUCCESS)
         {
            _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_SKILL) as Array;
            if(_loc3_.indexOf(_loc2_.skill) < 0)
            {
               if(_loc3_)
               {
                  _loc3_.push(_loc2_.skill);
               }
               else
               {
                  _loc3_ = [_loc2_.skill];
               }
            }
            Central.main.showInfo(Central.main.langLib.get(569));
            _loc4_ = this["skillFdTimerMC"]["barMC"];
            _loc4_["btnUnlearn"].visible = false;
            _loc4_["percentBar"].scaleX = 0;
            Central.main.disableButton(_loc4_["btnPractice"],this.practiceFdSkill,"");
            _loc4_["btnPractice"].filters = [dimFilter];
            Central.main.getMainChar().trainingFdSkill = null;
            _loc4_["skillNameTxt"].text = "";
            _loc4_["skillTypeIcon"].gotoAndStop("idle");
            _loc4_.visible = false;
         }
         this.cb_fn();
      }
      
      private function confirmUnlearnSkill(param1:MouseEvent = null) : void
      {
         Central.main.showConfirmation(Central.main.langLib.get(1626)[0],this.amfUnlearnSkill,new Function());
      }
      
      private function amfUnlearnSkill(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("VisitFriendService.unlearn",[Account.getAccountSessionKey()],onAmfUnlearnSkillResult);
      }
      
      private function onAmfUnlearnSkillResult(param1:Object) : void
      {
         var _loc2_:Object = Central.main.getMainChar().trainingFdSkill;
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onAmfUnlearnSkillResult :: error code " + String(param1.error));
            return;
         }
         if(String(param1.status) == AMFData.STATUS_SUCCESS)
         {
            Central.main.getMainChar().trainingFdSkill = null;
            this.updateProgress();
            Central.main.hideAmfLoading();
         }
      }
      
      public function initinstantLearnBtn() : void
      {
         var _loc1_:MovieClip = this["skillTimerMC"]["barMC"];
         Central.main.initButton(_loc1_["instantLearnBtn"],this.instantTrain,ButtonData.INSTANTLEARN);
         _loc1_["instantLearnBtn"].visible = true;
      }
      
      private function instantTrain(param1:MouseEvent) : void
      {
         if(Central.main.Features.FEATURE_ESSENCE)
         {
            if(!Item.hasItem("popup_skill_progress"))
            {
               Central.main.loadPopupPanel("popup_skill_progress","ninjasaga.linkage.SkillReduceProgress",this.popupProgress);
            }
            else
            {
               this.popupProgress();
            }
         }
         else
         {
            Central.main.showTokenEmblemSelection(TokenData.TYPE_INSTANT_TRAINING);
         }
      }
      
      public function popupProgress() : void
      {
         var _loc1_:Item = null;
         _loc1_ = Item.getItem("popup_skill_progress");
         this.packageMC = _loc1_.getAsset("ninjasaga.linkage.SkillReduceProgress");
         GF.removeAllChild(this["progressHolder"]);
         this["progressHolder"].addChild(this.packageMC);
         this.packageMC.show("skill");
      }
      
      public function finalizeInstantTrain() : void
      {
         var _loc1_:MovieClip = this["progressMc"]["skillTimerMC"]["barMC"];
         _loc1_["timeTxt"].text = "00:00:00";
         _loc1_["percentBar"].scaleX = 1;
         Central.main.getMainChar().setUpdateTrainingSkill(0);
         Central.main.getMainChar().verifyTrainingSkill(this.updateProgress);
      }
      
      public function stopTrainSkillModule() : void
      {
         stopTrainingTimer();
      }
      
      public function stopTrainingTimer() : void
      {
         if(this.trainingTimer != null)
         {
            this.trainingTimer.reset();
            this.trainingTimer.stop();
            this.trainingTimer = null;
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
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

