package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import libs.greensock.TweenMax;
   import libs.greensock.easing.*;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Toolkit;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol255")]
   public class LuckyRoulette2014 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const JACKPOT:String = "token_100";
      
      private const prizeListArr:Array = ["token_5","itemrock",this.JACKPOT,"gold_500","token_7","gold_2000","token_1","gold_10000","token_3","gold_5000"];
      
      private var reward:String = null;
      
      private var truereward:Array = [];
      
      private var allreward:int = 0;
      
      private var spinChance:uint = 100;
      
      private const rewardBonus:Array = Central.main.dailyRouletteMultiplyArr;
      
      private var totalReward:uint = 0;
      
      private var rewardType:String = "";
      
      private var langArr:Array;
      
      public function LuckyRoulette2014()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,8,this.frame9,28,this.frame29);
         this.langArr = Central.main.langLib.get(1859);
      }
      
      public function onInit() : void
      {
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip = null) : void
      {
         var _loc5_:Array = null;
         var _loc2_:MovieClip = this["panel"];
         _loc2_["btnClose"].addEventListener(MouseEvent.CLICK,this.onExit);
         _loc2_["extraSpinMc"]["lbl_loginnotice"].text = this.langArr[3];
         _loc2_["titleTxt"].text = this.langArr[0];
         this.updateSpinButton();
         if(Account.getAccountType() == Account.PREMIUM)
         {
            _loc2_["extraSpinMc"].mouseEnabled = false;
            _loc2_["extraSpinMc"]["lbl_loginnotice"].y = 14;
            _loc2_["extraSpinMc"]["extraSpinBtn"].visible = false;
         }
         else
         {
            _loc2_["extraSpinMc"].mouseEnabled = true;
            _loc2_["extraSpinMc"]["lbl_loginnotice"].y = 3;
            _loc2_["extraSpinMc"]["extraSpinBtn"].visible = true;
            Central.main.initButton(_loc2_["extraSpinMc"]["extraSpinBtn"],this.gotoGetEmblem,ButtonData.BUY);
         }
         _loc2_["descTxt1"].text = this.langArr[5];
         _loc2_["descTxt2"].text = this.langArr[6];
         var _loc3_:MovieClip = _loc2_["greenBoardMc"];
         if(AppData.lang == AppData.ZH)
         {
            _loc2_["dayTxtMc"].gotoAndStop("zh");
            _loc3_["dayLoginMc_zh"].visible = true;
            _loc3_["dayLoginMc_en"].visible = false;
            _loc5_ = this.langArr[2].split("_");
            _loc3_["dayLoginMc_zh"]["txt1"].text = _loc5_[0];
            _loc3_["dayLoginMc_zh"]["txt2"].text = _loc5_[1];
            if(Central.main.currentLoginDay > 15)
            {
               _loc3_["dayLoginMc_zh"]["num"].text = "15+";
            }
            else
            {
               _loc3_["dayLoginMc_zh"]["num"].text = Central.main.currentLoginDay;
            }
         }
         else if(AppData.lang == AppData.ES)
         {
            _loc2_["dayTxtMc"].gotoAndStop("es");
            _loc3_["dayLoginMc_zh"].visible = false;
            _loc3_["dayLoginMc_en"].visible = true;
            _loc3_["dayLoginMc_en"]["txt"].text = this.langArr[2];
            if(Central.main.currentLoginDay > 15)
            {
               _loc3_["dayLoginMc_en"]["num"].text = "15+";
            }
            else
            {
               _loc3_["dayLoginMc_en"]["num"].text = Central.main.currentLoginDay;
            }
         }
         else
         {
            _loc2_["dayTxtMc"].gotoAndStop("en");
            _loc3_["dayLoginMc_zh"].visible = false;
            _loc3_["dayLoginMc_en"].visible = true;
            _loc3_["dayLoginMc_en"]["txt"].text = this.langArr[2];
            if(Central.main.currentLoginDay > 15)
            {
               _loc3_["dayLoginMc_en"]["num"].text = "15+";
            }
            else
            {
               _loc3_["dayLoginMc_en"]["num"].text = Central.main.currentLoginDay;
            }
         }
         _loc3_["titleTxt"].text = this.langArr[1];
         var _loc4_:int = 1;
         while(_loc4_ <= this.rewardBonus.length)
         {
            _loc3_["xtxt" + _loc4_].text = "x" + this.rewardBonus[_loc4_ - 1];
            _loc3_["day_" + _loc4_]["txt"].text = "x" + this.rewardBonus[_loc4_ - 1];
            if(_loc4_ > Central.main.currentLoginDay)
            {
               _loc3_["day_" + _loc4_].visible = false;
            }
            else if(_loc4_ == Central.main.currentLoginDay)
            {
               _loc3_["day_" + _loc4_].gotoAndStop(2);
            }
            else
            {
               _loc3_["day_" + _loc4_].gotoAndStop(1);
            }
            _loc4_++;
         }
         if(Central.main.currentLoginDay > 15)
         {
            _loc3_["day_15"].gotoAndStop(2);
         }
      }
      
      private function updateSpinButton() : void
      {
         this["panel"]["fullMaskMc"].gotoAndStop(Timeline.IDLE);
         if(Central.main.spinChance > 0)
         {
            this["panel"]["spinBtn"].mouseEnabled = true;
            this["panel"]["spinBtn"].addEventListener(MouseEvent.CLICK,this.onSpin);
            this["panel"]["spinBtn"].filters = null;
            this["panel"]["cbtMc"].visible = false;
            this["panel"]["cbtMc"]["cbtTxt"].text = "";
         }
         else
         {
            this["panel"]["spinBtn"].mouseEnabled = false;
            this["panel"]["spinBtn"].filters = [this.dimFilter];
            this["panel"]["cbtMc"].visible = true;
            this["panel"]["cbtMc"]["cbtTxt"].text = this.langArr[9];
         }
      }
      
      private function gotoGetEmblem(param1:MouseEvent = null) : void
      {
         Central.main.showUpgradeAccount(this.langArr[4],"Academy");
      }
      
      private function onSpin(param1:MouseEvent) : void
      {
         this["panel"]["spinBtn"].mouseEnabled = false;
         this["panel"]["fullMaskMc"].gotoAndStop(Timeline.SHOW);
         this["panel"]["spinBtn"].filters = [this.dimFilter];
         TweenMax.fromTo(this["panel"]["rouletteMc"],3,{"rotation":0},{
            "rotation":718,
            "onComplete":this.rotationComplete,
            "ease":Linear.easeNone
         });
         TweenMax.fromTo(this["panel"]["pickerMc"],0.075,{"rotation":-30},{
            "rotation":-55,
            "repeat":-1,
            "ease":Linear.easeNone
         });
         Central.main.amfClient.service("RouletteService.luckySpin",[Central.main.account.getAccountSessionKey()],this.getRewardPackageResponse);
      }
      
      public function rotationComplete() : void
      {
         if(this.reward != null)
         {
            TweenMax.killAll(true,true,true);
            TweenMax.fromTo(this["panel"]["rouletteMc"],4,{"rotation":0},{
               "rotation":358 + Math.round(360 * (this.prizeListArr.indexOf(this.reward) / this.prizeListArr.length)),
               "onComplete":this.showReward,
               "ease":Sine.easeOut
            });
            TweenMax.fromTo(this["panel"]["pickerMc"],0.2,{"rotation":-30},{
               "rotation":-55,
               "reversed":true,
               "onReverseComplete":this.pickerMotion1,
               "onReverseCompleteParams":[0.2,30,55],
               "ease":Linear.easeNone
            });
         }
         else
         {
            TweenMax.fromTo(this["panel"]["rouletteMc"],2,{"rotation":0},{
               "rotation":358,
               "repeat":-1,
               "onUpdate":this.checkUpdateReward,
               "onComplete":this.rotationComplete,
               "ease":Linear.easeNone
            });
         }
      }
      
      private function pickerMotion1(param1:Number, param2:Number, param3:Number) : void
      {
         var _loc4_:* = param1 * (1 + 0.15);
         var _loc5_:* = Math.abs(param2) * (1 - 0.15);
         var _loc6_:* = Math.abs(param3) * (1 - 0.15);
         TweenMax.fromTo(this["panel"]["pickerMc"],_loc4_,{"rotation":-_loc5_},{
            "rotation":-_loc6_,
            "reversed":true,
            "onReverseComplete":this.pickerMotion1,
            "onReverseCompleteParams":[_loc4_,_loc5_,_loc6_],
            "ease":Linear.easeNone
         });
      }
      
      private function checkUpdateReward() : void
      {
         if(this.reward != null)
         {
            TweenMax.killAll(true,true,true);
         }
      }
      
      private function amfGetRewardPackage() : void
      {
         TweenMax.delayedCall(5,this.getRewardPackageResponse);
      }
      
      private function getRewardPackageResponse(param1:Object = null) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.reward = param1.reward[0];
            this.truereward = param1.reward;
            if(param1.reward[0] == "item_1144" || param1.reward[0] == "item_1145" || param1.reward[0] == "item_1146" || param1.reward[0] == "item_1147" || param1.reward[0] == "item_1148" || param1.reward[0] == "item_1150")
            {
               this.reward = "itemrock";
            }
            else
            {
               _loc2_ = this.reward.split("_");
               _loc3_ = int(_loc2_[1]);
               this.allreward = int(_loc2_[1]);
               if(Central.main.currentLoginDay > 15)
               {
                  _loc3_ /= this.rewardBonus[14];
               }
               else
               {
                  _loc3_ /= this.rewardBonus[Central.main.currentLoginDay - 1];
               }
               this.reward = String(_loc2_[0] + "_" + _loc3_);
            }
            Central.main.spinChance = param1.remaining_spin;
         }
      }
      
      private function showReward() : void
      {
         var _loc1_:MovieClip = this["panel"];
         var _loc2_:Array = [];
         var _loc3_:Array = this.reward.split("_");
         this.rewardType = _loc3_[0];
         var _loc4_:int = 0;
         while(_loc4_ < this.truereward.length)
         {
            _loc2_ = this.truereward[_loc4_].split("_");
            this.truereward[_loc4_] = _loc2_[0] + _loc2_[1];
            _loc4_++;
         }
         trace("this.truereward" + this.truereward[0]);
         if(this.rewardType == "itemrock")
         {
            trace("rockrock");
            Toolkit.addInventoryByArray(this.truereward,null);
         }
         if(this.rewardType == TitleData.TOKEN)
         {
            Central.main.account.balance = Central.main.extraData.totalToken + this.allreward;
         }
         else if(this.rewardType != "itemrock")
         {
            Central.main.getMainChar().updateGold(this.allreward);
         }
         Central.main.newgetitem(this.truereward);
         TweenMax.killAll(false,true,true);
         this.allreward = 0;
         this.truereward = [];
         Central.main.updateMenu();
         Central.main.updateMapSideBtn();
         this.updateSpinButton();
      }
      
      private function claimReward(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         this.reward = null;
         if(this.rewardType == TitleData.TOKEN)
         {
            Central.main.account.balance = Central.main.account.getAccountBalance() + this.totalReward;
            _loc2_ = this.langArr[7].replace("[value]",this.totalReward).replace("[type]",Central.main.langLib.get(1390));
            if(this.totalReward <= 1)
            {
               _loc2_ = _loc2_.replace("Tokens","Token");
            }
            Central.main.showInfo(_loc2_);
         }
         else
         {
            Central.main.getMainChar().updateGold(this.totalReward);
            Central.main.showInfo(this.langArr[7].replace("[value]",this.totalReward).replace("[type]",Central.main.langLib.get(1389)));
         }
         this.rewardType = "";
         this.totalReward = 0;
         Central.main.updateMenu();
         Central.main.updateMapSideBtn();
         this["panel"]["rewardMc"].visible = false;
         this.updateSpinButton();
      }
      
      private function onExit(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.onShow();
      }
      
      internal function frame9() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

