package ninjasaga.linkage
{
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Central;
   import ninjasaga.Toolkit;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class rewardAlert extends MovieClip
   {
      
      public var popUpPanelMc:MovieClip;
      
      private var RewardList:Array;
      
      private var TitleText:String = "";
      
      private var CallBack:Function;
      
      public function rewardAlert()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,24,this.frame25,28,this.frame29);
      }
      
      public function show(param1:Array, param2:String = "", param3:Function = null) : void
      {
         this.TitleText = param2;
         this.RewardList = param1;
         this.CallBack = param3;
         this.play();
      }
      
      public function onShow() : void
      {
         var _loc2_:Object = null;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:Object = null;
         var _loc1_:int = 0;
         this.stop();
         if(this.RewardList.length < 4)
         {
            this["popUpPanelMc"].gotoAndStop(this.RewardList.length);
            _loc1_ = 0;
            while(_loc1_ < 3)
            {
               this["popUpPanelMc"]["Icon_" + _loc1_].visible = false;
               _loc1_++;
            }
            this["popUpPanelMc"]["lbl_draw_title"].text = this.TitleText;
            _loc1_ = 0;
            while(_loc1_ < this.RewardList.length)
            {
               if(this.RewardList[_loc1_].itemData.id == "cny_cake")
               {
                  _loc5_ = MovieClip(Central.main.getLib("cny_cake"));
                  _loc6_ = {
                     "id":"cny_cake",
                     "crystal":10
                  };
                  _loc2_ = {
                     "type":"event",
                     "itemData":_loc6_,
                     "mc":_loc5_,
                     "amount":this.RewardList[_loc1_].amount,
                     "tooltip":"使用年糕可以与年兽对战，\n战胜年兽后，可获得随机掉落物"
                  };
               }
               else
               {
                  if(this.RewardList[_loc1_].type == "pet")
                  {
                     _loc2_ = Toolkit.getDisplayData("pet" + this.RewardList[_loc1_].itemData.id);
                  }
                  else
                  {
                     _loc2_ = Toolkit.getDisplayData(this.RewardList[_loc1_].itemData.id);
                  }
                  _loc2_.amount = this.RewardList[_loc1_].amount;
               }
               _loc3_ = this["popUpPanelMc"]["Icon_" + _loc1_];
               _loc3_.visible = true;
               if(this.TitleText != "")
               {
                  this["popUpPanelMc"]["lbl_draw_title"].visible = true;
               }
               else
               {
                  this["popUpPanelMc"]["lbl_draw_title"].visible = false;
               }
               _loc3_["AmountTxt"].visible = false;
               _loc3_["rewardIcon"].visible = false;
               _loc3_["skillIconMC"].visible = false;
               _loc3_["AmountTxt"].text = "";
               if(_loc2_.amount != null && _loc2_.amount > 1)
               {
                  _loc3_["AmountTxt"].text = "x" + _loc2_.amount;
                  _loc3_["AmountTxt"].visible = true;
               }
               if(_loc2_.type == "skill")
               {
                  _loc3_["skillIconMC"].visible = true;
                  _loc4_ = _loc3_["skillIconMC"]["iconHolder"];
               }
               else
               {
                  _loc3_["rewardIcon"].visible = true;
                  _loc4_ = _loc3_["rewardIcon"]["iconHolder"];
               }
               _loc4_.addChild(_loc2_.mc);
               Central.main.showDynamicTooltip(_loc3_["clickMask"],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
               _loc1_++;
            }
         }
         else
         {
            this["popUpPanelMc"].gotoAndStop(4);
            this["popUpPanelMc"]["lbl_content"].text = "";
            this["popUpPanelMc"]["lbl_draw_title"].text = this.TitleText;
            _loc1_ = 0;
            while(_loc1_ < this.RewardList.length)
            {
               if(_loc1_ != 0)
               {
                  this["popUpPanelMc"]["lbl_content"].text += "、";
               }
               this["popUpPanelMc"]["lbl_content"].text += this.RewardList[_loc1_].itemData.name;
               _loc1_++;
            }
         }
         Central.main.initButton(this["popUpPanelMc"]["confirmBtn"],this.onConfirm,ButtonData.CONFIRM);
      }
      
      private function onConfirm(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         if(this.RewardList.length < 4)
         {
            _loc2_ = 0;
            while(_loc2_ < 3)
            {
               _loc3_ = this["popUpPanelMc"]["Icon_" + _loc2_];
               GF.removeAllChild(_loc3_["rewardIcon"]["iconHolder"]);
               GF.removeAllChild(_loc3_["skillIconMC"]["iconHolder"]);
               _loc2_++;
            }
         }
         if(this.CallBack != null)
         {
            this.CallBack();
         }
         this.CallBack = null;
         this.RewardList = null;
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         this.gotoAndStop("idle");
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.stop();
         this.onShow();
      }
      
      internal function frame25() : *
      {
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

