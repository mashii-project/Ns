package Panels
{
   import Managers.NinjaSage;
   import Storage.Character;
   import com.hurlant.crypto.Crypto;
   import com.hurlant.util.Hex;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.utils.setTimeout;
   import id.ninjasage.EventHandler;
   import id.ninjasage.features.ChristmasMenu;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol8634")]
   public dynamic class PetFrenzy extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      public var christmasMenu:ChristmasMenu;
      
      public var win:Boolean = false;
      
      public var foes:Array = [];
      
      public var score:int = 0;
      
      public var ySpeed:Number = 0;
      
      public var xSpeed:Number = 0;
      
      public var main:*;
      
      public var eventHandler:EventHandler;
      
      public var timerHandler:TimerHandler = new TimerHandler();
      
      public var remainingTime:int = 60;
      
      public var destroyed:Boolean = false;
      
      public var maxScore:int = 120;
      
      public function PetFrenzy(param1:*, param2:ChristmasMenu)
      {
         super();
         this.main = param1;
         this.eventHandler = new EventHandler();
         this.christmasMenu = param2;
         this.init();
      }
      
      public function getRank() : String
      {
         var _loc1_:int = this.score;
         if(_loc1_ <= 20)
         {
            return "E";
         }
         if(_loc1_ <= 40)
         {
            return "D";
         }
         if(_loc1_ <= 60)
         {
            return "C";
         }
         if(_loc1_ <= 80)
         {
            return "B";
         }
         if(_loc1_ <= 120)
         {
            return "A";
         }
         return "S";
      }
      
      public function init() : void
      {
         var _loc3_:MovieClip = null;
         this.destroyed = false;
         this.panelMC.winPopupMC.visible = false;
         this.panelMC.bg.bg.totem.gotoAndStop(1);
         this.panelMC.pointBar.bar.scaleX = Math.max(Math.min(this.score / this.maxScore,1),0);
         var _loc1_:int = NumberUtil.randomInt(8,15);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.life();
            _loc2_++;
         }
         this.scheduleNextLife();
         this.timerHandler.startTimer(this.panelMC,this.remainingTime,this.isWin,this.updateTimer,"[time]s");
         _loc2_ = 0;
         while(_loc2_ < 4)
         {
            _loc3_ = this.panelMC.bg["particle" + _loc2_];
            _loc3_.visible = false;
            _loc3_.mc.gotoAndStop(_loc2_ + 1);
            _loc2_++;
         }
      }
      
      public function updateTimer() : void
      {
         --this.remainingTime;
      }
      
      public function scheduleNextLife() : void
      {
         if(this.win)
         {
            return;
         }
         var _loc1_:int = 2000 + Math.random() * 1000;
         setTimeout(this.onLifeTimer,_loc1_);
      }
      
      public function onLifeTimer() : void
      {
         this.life();
         this.scheduleNextLife();
      }
      
      public function death(param1:MovieClip) : void
      {
         var slimeStandbyLabel:Object = null;
         var slimeDeadLabel:Object = null;
         var slimeEyesIdleLabel:Object = null;
         var slimeEyesHitLabel:Object = null;
         var slimeEyesOhLabel:Object = null;
         var slimeEyesPhewLabel:Object = null;
         var f:MovieClip = param1;
         var i:int = 0;
         while(i < this.foes.length)
         {
            if(this.foes[i] == f)
            {
               GF.removeAllChild(this.foes[i]);
               slimeStandbyLabel = NinjaSage.getLabelFrames(f,"stand");
               slimeDeadLabel = NinjaSage.getLabelFrames(f,"die");
               slimeEyesIdleLabel = NinjaSage.getLabelFrames(f.body.eyes,"idle");
               slimeEyesHitLabel = NinjaSage.getLabelFrames(f.body.eyes,"hit");
               slimeEyesOhLabel = NinjaSage.getLabelFrames(f.body.eyes,"oh");
               slimeEyesPhewLabel = NinjaSage.getLabelFrames(f.body.eyes,"phew");
               f.addFrameScript(slimeStandbyLabel.end - 1,null);
               f.addFrameScript(slimeDeadLabel.end - 1,null);
               f.addFrameScript(0,null);
               f.body.eyes.addFrameScript(slimeEyesIdleLabel.end - 1,null);
               f.body.eyes.addFrameScript(slimeEyesOhLabel.end - 1,null);
               f.body.eyes.addFrameScript(slimeEyesPhewLabel.end - 1,null);
               this.foes[i] = null;
               break;
            }
            i++;
         }
         try
         {
            this.scheduleNextLife();
         }
         catch(e:Error)
         {
         }
      }
      
      public function addScore() : void
      {
         ++this.score;
         this.panelMC.t.t.t.text = "" + this.score;
         this.panelMC.pointBar.bar.scaleX = Math.max(Math.min(this.score / this.maxScore,1),0);
      }
      
      public function isWin() : void
      {
         this.main.loading(true);
         var _loc1_:String = Hex.fromArray(Crypto.getHash("sha256").hash(Crypto.bytesArray(String(Character.char_id) + "|" + String(Character.sessionkey) + "|" + String(this.score) + "|" + String(Character.battle_code))));
         this.main.amf_manager.service("ChristmasEvent2025.finishMinigame",[Character.char_id,Character.sessionkey,this.score,_loc1_],this.onWinResult);
      }
      
      public function onWinResult(param1:Object) : void
      {
         var _loc2_:int = 0;
         this.main.loading(false);
         if(param1.status == 1)
         {
            this.win = true;
            this.panelMC.winPopupMC.visible = true;
            this.christmasMenu.minigameResponse.energy = param1.current_energy;
            this.panelMC.winPopupMC.rankMC.gotoAndStop(this.getRank().toLowerCase());
            this.panelMC.winPopupMC.scoreTxt.text = this.score;
            this.eventHandler.addListener(this.panelMC.winPopupMC.btn_claim,MouseEvent.CLICK,this.closePanel);
            Character.addRewards(param1.rewards);
            this.main.HUD.setBasicData();
            _loc2_ = 0;
            while(_loc2_ < 5)
            {
               this.panelMC.winPopupMC["iconMc" + _loc2_].visible = false;
               if(_loc2_ < param1.rewards.length)
               {
                  this.panelMC.winPopupMC["iconMc" + _loc2_].visible = true;
                  NinjaSage.loadItemIcon(this.panelMC.winPopupMC["iconMc" + _loc2_],param1.rewards[_loc2_]);
                  this.panelMC.winPopupMC["iconMc" + _loc2_].amountTxt.text = "";
                  this.panelMC.winPopupMC["iconMc" + _loc2_].ownedTxt.visible = false;
                  this.panelMC.winPopupMC["iconMc" + _loc2_].btn_preview.visible = false;
                  if(Character.hasSkill(param1.rewards[_loc2_]) > 0)
                  {
                     this.panelMC.winPopupMC["iconMc" + _loc2_].ownedTxt.visible = true;
                     this.panelMC.winPopupMC["iconMc" + _loc2_].ownedTxt.text = "Owned";
                  }
                  if(Character.isItemOwned(param1.rewards[_loc2_]) > 0)
                  {
                     this.panelMC.winPopupMC["iconMc" + _loc2_].ownedTxt.visible = true;
                     this.panelMC.winPopupMC["iconMc" + _loc2_].ownedTxt.text = "Owned";
                  }
               }
               _loc2_++;
            }
            this.timerHandler.stopTimer();
            this.timerHandler.destroy();
         }
         else
         {
            this.main.showMessage(param1.hasOwnProperty("result") ? param1.result : "Unknown Error");
            this.closePanel(null);
         }
      }
      
      public function life() : void
      {
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(this.win)
         {
            return;
         }
         var _loc1_:int = -1;
         var _loc2_:int = 0;
         while(_loc2_ < 15)
         {
            _loc3_ = NumberUtil.randomInt(0,15);
            if(!this.foes[_loc3_])
            {
               _loc1_ = _loc3_;
               _loc4_ = new Slimes();
               this.handleSlimeAnimation(_loc4_);
               this.panelMC.addChild(_loc4_);
               _loc5_ = 1280;
               _loc6_ = NumberUtil.randomInt(200,400);
               _loc4_.x = Math.max(0,Math.min(1920,240 + _loc5_ * Math.random()));
               _loc4_.y = Math.max(_loc6_,Math.min(900,-500 + _loc1_ * 100));
               this.foes[_loc1_] = _loc4_;
               this.sortLayers();
               break;
            }
            _loc2_++;
         }
      }
      
      public function handleSlimeAnimation(param1:MovieClip) : void
      {
         var randomFrame:int = 0;
         var slime:MovieClip = param1;
         var slimeStandbyLabel:Object = NinjaSage.getLabelFrames(slime,"stand");
         var slimeDeadLabel:Object = NinjaSage.getLabelFrames(slime,"die");
         var slimeEyesIdleLabel:Object = NinjaSage.getLabelFrames(slime.body.eyes,"idle");
         var slimeEyesHitLabel:Object = NinjaSage.getLabelFrames(slime.body.eyes,"hit");
         var slimeEyesOhLabel:Object = NinjaSage.getLabelFrames(slime.body.eyes,"oh");
         var slimeEyesPhewLabel:Object = NinjaSage.getLabelFrames(slime.body.eyes,"phew");
         randomFrame = NumberUtil.randomInt(1,24);
         slime.addFrameScript(slimeStandbyLabel.end - 1,function():void
         {
            slime.gotoAndPlay("stand");
         });
         slime.addFrameScript(slimeDeadLabel.end - 1,function():void
         {
            death(slime);
         });
         slime.addFrameScript(0,function():void
         {
            slime.body.gotoAndStop(randomFrame);
            slime.body.eyes.color.gotoAndStop(randomFrame);
         });
         slime.body.eyes.addFrameScript(slimeEyesIdleLabel.end - 1,function():void
         {
            slime.body.eyes.gotoAndPlay("idle");
         });
         slime.body.eyes.addFrameScript(slimeEyesOhLabel.end - 1,function():void
         {
            slime.body.eyes.gotoAndPlay("oh");
         });
         slime.body.eyes.addFrameScript(slimeEyesPhewLabel.end - 1,function():void
         {
            slime.body.eyes.gotoAndPlay("idle");
         });
         this.eventHandler.addListener(slime.body,MouseEvent.MOUSE_OVER,function():void
         {
            slime.body.eyes.gotoAndPlay("oh");
         });
         this.eventHandler.addListener(slime.body,MouseEvent.MOUSE_OUT,function():void
         {
            slime.body.eyes.gotoAndPlay("phew");
         });
         this.eventHandler.addListener(slime.body,MouseEvent.CLICK,function():void
         {
            slime.body.eyes.gotoAndPlay("hit");
            slime.gotoAndPlay("die");
            addScore();
            var _loc1_:int = 0;
            while(_loc1_ < 8)
            {
               if(slime["bubble" + _loc1_])
               {
                  slime["bubble" + _loc1_].color.gotoAndStop(randomFrame);
               }
               _loc1_++;
            }
         });
      }
      
      public function sortLayers() : void
      {
         var _loc1_:int = 0;
         var _loc2_:* = int(this.foes.length - 1);
         while(_loc2_ >= 0)
         {
            if(this.foes[_loc2_])
            {
               this.panelMC.setChildIndex(this.foes[_loc2_],this.panelMC.numChildren - 3 - _loc1_);
               _loc1_++;
            }
            _loc2_--;
         }
      }
      
      public function particleDropSpeed(param1:MovieClip) : void
      {
         this.ySpeed += Math.random() - 0.5;
         this.xSpeed += Math.random() - 0.5;
         if(param1.y > this.panelMC.y + 30)
         {
            this.ySpeed *= 0.9;
            this.ySpeed -= 0.2;
         }
         if(param1.y < this.panelMC.y - 30)
         {
            this.ySpeed *= 0.9;
            this.ySpeed += 0.2;
         }
         if(param1.x > this.panelMC.x + 50)
         {
            this.xSpeed *= 0.9;
            this.xSpeed -= 0.2;
         }
         if(param1.x < this.panelMC.x - 50)
         {
            this.xSpeed *= 0.9;
            this.xSpeed += 0.2;
         }
         param1.y += this.ySpeed;
         param1.x += this.xSpeed;
      }
      
      public function closePanel(param1:MouseEvent) : void
      {
         this.christmasMenu.showThisPanel();
         this.destroy();
      }
      
      public function destroy() : void
      {
         if(this.destroyed)
         {
            return;
         }
         this.destroyed = true;
         this.eventHandler.removeAllEventListeners();
         this.eventHandler = null;
         this.timerHandler = null;
         this.main = null;
         this.foes = null;
         this.christmasMenu = null;
         GF.removeAllChild(this);
      }
   }
}

import flash.display.MovieClip;
import flash.events.TimerEvent;
import flash.utils.Timer;
import id.ninjasage.EventHandler;

class TimerHandler
{
   
   private var timer:Timer = null;
   
   private var slotHolder:MovieClip;
   
   private var time:uint;
   
   private var remainingTime:int;
   
   private var cbFnComplete:Function;
   
   private var cbFnUpdate:Function;
   
   private var desText:String;
   
   public var updateSlot:Boolean = true;
   
   public var eventHandler:*;
   
   public function TimerHandler()
   {
      super();
      this.eventHandler = new EventHandler();
   }
   
   public function startTimer(param1:MovieClip, param2:int, param3:Function, param4:Function, param5:String) : *
   {
      var _loc6_:int = 0;
      var _loc7_:int = 0;
      var _loc8_:String = null;
      this.slotHolder = param1;
      this.remainingTime = param2;
      this.cbFnComplete = param3;
      this.cbFnUpdate = param4;
      this.desText = param5;
      if(this.remainingTime == 0)
      {
         this.cbFnComplete();
         return;
      }
      if(this.timer == null)
      {
         this.slotHolder["timer"].visible = true;
         _loc6_ = int(this.remainingTime);
         if(_loc6_ < 0)
         {
            _loc6_ = 0;
         }
         _loc7_ = Math.floor(_loc6_ / 60);
         _loc6_ %= 60;
         _loc7_ %= 60;
         _loc8_ = String(_loc7_ * 60 + _loc6_);
         if(this.updateSlot)
         {
            this.slotHolder["timer"].text = this.desText.replace("[time]",_loc8_);
         }
         this.timer = new Timer(1000,this.remainingTime);
         this.eventHandler.addListener(this.timer,TimerEvent.TIMER,this.onUpdateProgress);
         this.eventHandler.addListener(this.timer,TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
         this.timer.start();
      }
   }
   
   private function onUpdateProgress(param1:TimerEvent) : void
   {
      var _loc2_:int = 0;
      var _loc3_:int = 0;
      var _loc4_:String = null;
      if(this.remainingTime > 0)
      {
         this.cbFnUpdate();
         --this.remainingTime;
      }
      if(this.slotHolder["timer"])
      {
         _loc2_ = int(this.remainingTime);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         _loc3_ = Math.floor(_loc2_ / 60);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc4_ = String(_loc3_ * 60 + _loc2_);
         if(this.updateSlot)
         {
            this.slotHolder["timer"].text = this.desText.replace("[time]",_loc4_);
         }
      }
   }
   
   private function onTimerComplete(param1:TimerEvent) : void
   {
      if(this.cbFnComplete != null)
      {
         this.stopTimer();
         this.cbFnComplete();
      }
   }
   
   public function stopTimer() : *
   {
      if(this.timer != null)
      {
         this.timer.reset();
         this.timer.stop();
         this.timer = null;
      }
   }
   
   public function destroy() : void
   {
      this.stopTimer();
      this.slotHolder = null;
      this.cbFnComplete = null;
      this.cbFnUpdate = null;
      this.desText = null;
      if(this.eventHandler)
      {
         this.eventHandler.removeAllEventListeners();
      }
      this.eventHandler = null;
   }
   
   private function checkDigits(param1:int) : String
   {
      if(param1.toString().length < 2)
      {
         return "0" + param1.toString();
      }
      return param1.toString();
   }
}
