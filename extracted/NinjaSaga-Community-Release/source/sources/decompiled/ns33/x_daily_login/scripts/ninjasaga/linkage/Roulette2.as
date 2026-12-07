package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol97")]
   public class Roulette2 extends MovieClip
   {
      
      private static const SLOT_ICON_SIZE:Number = 115;
      
      public var ShareBtn:MovieClip;
      
      public var rewardIcon:MovieClip;
      
      public var lbl_loginnotice:TextField;
      
      public var lbl_draw_title:TextField;
      
      public var lbl_loginnotice2:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var typeIcon:MovieClip;
      
      public var dayBar:MovieClip;
      
      private var claimResponse:Object;
      
      internal var session_key:String = Central.main.account.getAccountSessionKey();
      
      private var langArr:Array;
      
      private var claimXP:Boolean = false;
      
      public function Roulette2()
      {
         addFrameScript(0,this.frame1,8,this.frame9,12,this.frame13);
         super();
         this.langArr = Central.main.langLib.get(1611);
      }
      
      public function show() : void
      {
         this.claimResponse = Central.main.DailyLoginResponse;
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onRun(param1:MovieClip) : void
      {
         var _loc2_:int = int(this.claimResponse.claimed_times);
         var _loc3_:Array = this.claimResponse.items;
         if(!param1["closeBtn"].hasEventListener(MouseEvent.CLICK))
         {
            param1["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         param1.stop();
         param1["dayBar"].gotoAndPlay("day" + Math.min(_loc2_,_loc3_.length - 1));
         if(Boolean(this.claimResponse.allow_to_claim) && _loc2_ < _loc3_.length)
         {
            param1["dayBar"]["GiftBtn"].visible = true;
            Central.main.initButton(param1["dayBar"]["GiftBtn"],this.checkResult,ButtonData.DAILY_CLAIM);
         }
         else
         {
            Central.main.disableButton(param1["dayBar"]["GiftBtn"],this.checkResult,ButtonData.DAILY_CLAIM);
            param1["dayBar"]["GiftBtn"].visible = false;
         }
         param1["lbl_draw_title"].text = Central.main.langLib.titleTxt(TitleData.DAILY_LOGIN_TITLE);
         param1["lbl_loginnotice"].text = this.langArr[6];
         param1["dayBar"]["Day_1"].text = this.langArr[0];
         param1["dayBar"]["Day_2"].text = this.langArr[1];
         param1["dayBar"]["Day_3"].text = this.langArr[2];
         param1["dayBar"]["Day_4"].text = this.langArr[3];
         param1["dayBar"]["Day_5"].text = this.langArr[4];
         param1["lbl_loginnotice2"].text = this.langArr[5];
         param1["lbl_loginnotice2"].visible = false;
         if(param1["dayBar"]["XPMC"])
         {
            param1["dayBar"]["XPMC"].visible = false;
         }
         this.renderSlot(param1["dayBar"],"goldMc",_loc3_[0]);
         this.renderSlot(param1["dayBar"],"item1Mc",_loc3_[1]);
         this.renderSlot(param1["dayBar"],"item2Mc",_loc3_[2]);
         this.renderSlot(param1["dayBar"],"item3Mc",_loc3_[3]);
         this.renderSlot(param1["dayBar"],"tokenMc",_loc3_[4]);
      }
      
      private function getRewardDisplay(param1:String) : Object
      {
         return Central.main.getDisplayData(param1);
      }
      
      private function getDisplayStr(param1:Object) : String
      {
         var _loc2_:String = String(param1.item_type);
         var _loc3_:int = int(param1.amount);
         switch(_loc2_)
         {
            case "GOLD":
               return "gold" + _loc3_;
            case "TOKEN":
               return "token" + _loc3_;
            case "TP":
               return "tp" + _loc3_;
            case "SP":
               return "sp" + _loc3_;
            case "XP":
               return "xp" + _loc3_;
            default:
               return _loc2_ + "_" + _loc3_;
         }
      }
      
      private function renderSlot(param1:MovieClip, param2:String, param3:Object) : void
      {
         var _loc4_:MovieClip = param1[param2] as MovieClip;
         if(_loc4_ == null || param3 == null)
         {
            return;
         }
         var _loc5_:Array = this.getDisplayStr(param3).split("_");
         var _loc6_:Object = this.getRewardDisplay(_loc5_[0]);
         if(_loc6_ == null || _loc6_.mc == null)
         {
            return;
         }
         var _loc7_:MovieClip = _loc6_.mc as MovieClip;
         var _loc8_:Rectangle = _loc4_.getBounds(param1);
         _loc4_.visible = false;
         param1.addChild(_loc7_);
         _loc7_.scaleX = _loc7_.scaleY = 1;
         var _loc9_:Rectangle = _loc7_.getBounds(param1);
         var _loc10_:Number = Math.max(_loc9_.width,_loc9_.height);
         if(_loc10_ > 0)
         {
            _loc7_.scaleX = _loc7_.scaleY = SLOT_ICON_SIZE / _loc10_;
         }
         _loc9_ = _loc7_.getBounds(param1);
         _loc7_.x += _loc8_.x + _loc8_.width / 2 - (_loc9_.x + _loc9_.width / 2);
         _loc7_.y += _loc8_.y + _loc8_.height / 2 - (_loc9_.y + _loc9_.height / 2);
         var _loc11_:int = _loc5_.length > 1 ? int(_loc5_[1]) : 1;
         if(_loc11_ > 1)
         {
            this.addQtyBadge(param1,_loc8_,_loc11_);
         }
         Central.main.showDynamicTooltip(_loc7_,String("<font size=\'16\'>" + _loc6_.tooltip + "</font>"));
      }
      
      private function addQtyBadge(param1:MovieClip, param2:Rectangle, param3:int) : void
      {
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.size = 18;
         _loc4_.bold = true;
         _loc4_.color = 16776960;
         _loc4_.font = "Arial";
         var _loc5_:TextField = new TextField();
         _loc5_.defaultTextFormat = _loc4_;
         _loc5_.selectable = false;
         _loc5_.mouseEnabled = false;
         _loc5_.autoSize = TextFieldAutoSize.CENTER;
         _loc5_.text = "x" + param3;
         _loc5_.filters = [new GlowFilter(0,1,3,3,6,2)];
         _loc5_.x = param2.x + param2.width / 2 - _loc5_.width / 2;
         _loc5_.y = param2.y + param2.height - _loc5_.height - 2;
         param1.addChild(_loc5_);
      }
      
      public function checkResult(param1:MouseEvent) : void
      {
         var _loc2_:int = int(this.claimResponse.claimed_times);
         var _loc3_:Object = this.claimResponse.items[_loc2_];
         var _loc4_:Object = this.getRewardDisplay(this.getDisplayStr(_loc3_).split("_")[0]);
         var _loc5_:Boolean = _loc4_ != null && (_loc4_.type == "item" || _loc4_.type == "material" || _loc4_.type == "essence");
         if(_loc5_)
         {
            if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
            {
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length >= Data.INV_SPACE_PREMIUM)
               {
                  Central.main.showOk(Central.main.langLib.get(1575)[11]);
                  return;
               }
            }
            else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length >= Data.INV_SPACE_FREE)
            {
               Central.main.showOk(Central.main.langLib.get(1575)[12]);
               return;
            }
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("GiftService.confirmDailyItemReward",[this.session_key],this.getGiftResponse);
      }
      
      public function getGiftResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.gotoAndPlay("result");
         }
      }
      
      public function onResult() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         this.stop();
         var _loc3_:int = int(this.claimResponse.claimed_times);
         var _loc4_:Object = this.claimResponse.items[_loc3_];
         var _loc5_:String = String(_loc4_.item_type);
         var _loc6_:int = int(_loc4_.amount);
         var _loc7_:Array = this.getDisplayStr(_loc4_).split("_");
         var _loc8_:int = _loc7_.length > 1 ? int(_loc7_[1]) : 1;
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_DAILY_LOGIN,Central.main.tracking.TRACK_DAY + _loc3_);
         Central.main.initButton(this["ShareBtn"],this.confirmClose,ButtonData.DAILY_CONFIRM);
         this["lbl_draw_title"].text = Central.main.langLib.titleTxt(TitleData.DAILY_LOGIN_CONFIRM_TITLE);
         var _loc9_:Object = this.getRewardDisplay(_loc7_[0]);
         if(_loc9_ != null && _loc9_.mc != null)
         {
            this["rewardIcon"]["iconHolder"].addChild(_loc9_.mc);
            if(_loc8_ > 1)
            {
               this.addQtyBadge(this["rewardIcon"] as MovieClip,(_loc9_.mc as MovieClip).getBounds(this["rewardIcon"]),_loc8_);
            }
            Central.main.showDynamicTooltip(this["rewardIcon"],String("<font size=\'16\'>" + _loc9_.tooltip + "</font>"));
         }
         switch(_loc5_)
         {
            case "GOLD":
               Central.main.getMainChar().updateGold(_loc6_);
               break;
            case "TOKEN":
               Central.main.account.balance = Central.main.account.getAccountBalance() + _loc6_;
               break;
            case "TP":
               Central.main.getMainChar().updateTP(_loc6_);
               break;
            case "SP":
               Central.main.getMainChar().updateData("character_sp",int(Central.main.getMainChar().getData("character_sp")) + _loc6_);
               break;
            case "XP":
               _loc1_ = Formula.getXpByLv(Central.main.getMainChar().getLevel() + 1) - Formula.getXpByLv(Central.main.getMainChar().getLevel());
               _loc1_ = Math.round(_loc1_ * _loc6_);
               Central.main.getMainChar().updateXP(_loc1_);
               this.claimXP = true;
               break;
            default:
               if(_loc9_ != null && _loc9_.type == "currency")
               {
                  Central.main.getMainChar().addInventory("currency",_loc7_[0]);
               }
               else
               {
                  _loc2_ = 0;
                  while(_loc2_ < _loc8_)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,_loc7_[0]);
                     _loc2_++;
                  }
               }
         }
         Central.main.updateMenu();
         this.claimResponse.claimed_times = int(this.claimResponse.claimed_times) + 1;
         this.claimResponse.allow_to_claim = false;
         Central.main.dailyLogin = false;
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndStop(Timeline.IDLE);
         Central.main.removeEventPopupPanel();
         if(Central.main.checkGameStatus() == Timeline.MAP)
         {
            Central.main.updateMapSideBtn();
         }
         Central.main.proc.streamStartEvents();
      }
      
      public function confirmClose(param1:MouseEvent) : void
      {
         Central.main.dailyLogin = false;
         this.hide();
         if(this.claimXP)
         {
            this.claimXP = false;
            Central.main.getMainChar().checkLvUpReward();
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame9() : *
      {
         this.onRun(this);
      }
      
      internal function frame13() : *
      {
         this.onResult();
      }
   }
}

