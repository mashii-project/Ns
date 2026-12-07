package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.Toolkit;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol188")]
   public class popup_sendGift extends MovieClip
   {
      
      private static const MAX_GIFT_LIST:int = 15;
      
      public var panelMc:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var giftArr:Array = new Array();
      
      private var setGiftArr:Array = new Array();
      
      private var setGift:int = 1;
      
      private var remainTime:int;
      
      private var selectBtn:String;
      
      private var testMode:Boolean = false;
      
      private var langArr:Array = Central.main.langLib.get(1623);
      
      public function popup_sendGift()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,9,this.frame10,28,this.frame29);
      }
      
      public function show() : void
      {
         this.stop();
         if(!this.testMode)
         {
            this.giftArr = Central.main.popup_SendGiftList;
            Central.main.showAmfLoading();
            Central.main.amfClient.service("FriendReward.getDailygiftStatus",[Central.main.account.getAccountSessionKey()],this.onShowAmf);
         }
      }
      
      private function onShowAmf(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function onShow() : void
      {
         var _loc1_:String = null;
         this["panelMc"]["titleTxt"].text = this.langArr[0];
         this["panelMc"]["lbl_loginnotice"].text = this.langArr[1];
         this.stop();
         if(!this["panelMc"]["closeBtn"].hasEventListener(MouseEvent.CLICK))
         {
            this["panelMc"]["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         this.setUpBtn();
         _loc1_ = this.langArr[11];
         this["panelMc"]["gift1"]["iconHolder"].addChild(new secretGift());
         Central.main.showDynamicTooltip(this["panelMc"]["gift1"],String("<font size=\'16\'>" + _loc1_ + "</font>"));
         this.setGiftArr.push(0);
         var _loc2_:int = 0;
         while(_loc2_ < this.giftArr.length)
         {
            this.setupGift(this.giftArr[_loc2_],_loc2_);
            _loc2_++;
         }
      }
      
      private function setupGift(param1:String, param2:int) : void
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc7_:MovieClip = null;
         var _loc3_:MovieClip = this["panelMc"];
         var _loc6_:Object = null;
         this.setGiftArr.push(param1);
         _loc7_ = new LoadingMc();
         this.setGift += 1;
         _loc4_ = this.findRewardList(int(param1));
         var _loc8_:Array = _loc4_.split("_");
         var _loc9_:String = _loc8_[0];
         var _loc10_:String = _loc8_[1];
         var _loc11_:Object = {
            "Type":_loc9_,
            "Amount":_loc10_
         };
         switch(_loc9_)
         {
            case "GOLD":
               _loc7_ = Central.main.getLib("GoldIcon");
               _loc7_["txt"].text = _loc10_;
               _loc5_ = _loc10_ + Central.main.langLib.titleTxt(TitleData.GOLD);
               break;
            case "XP":
               _loc7_ = Central.main.getLib("XPIcon");
               _loc7_["txt"].text = _loc10_ + "%";
               _loc5_ = _loc10_ + "%" + Central.main.langLib.titleTxt(TitleData.XP);
               break;
            case "TP":
               _loc7_ = Central.main.getLib("TPIcon");
               _loc7_["txt"].text = _loc10_;
               _loc5_ = _loc10_ + Central.main.langLib.titleTxt(TitleData.BP);
               break;
            case "TOKEN":
               _loc7_ = Central.main.getLib("TokenIcon");
               _loc7_["txt"].text = _loc10_;
               _loc5_ = _loc10_ + Central.main.langLib.titleTxt(TitleData.TOKEN);
               break;
            case "WEAPON":
               Item.getWeaponIcon(String(_loc10_),_loc7_);
               _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(_loc10_));
               break;
            case "SET":
               Item.getClothIcon(String(_loc10_),_loc7_);
               _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(_loc10_));
               break;
            case "ITEM":
               _loc6_ = Toolkit.getDisplayData(String(_loc10_));
               _loc7_ = _loc6_.mc;
               _loc5_ = _loc6_.tooltip;
               break;
            case "ESSENCE":
               _loc6_ = Toolkit.getDisplayData(String(_loc10_));
               _loc7_ = _loc6_.mc;
               _loc5_ = _loc6_.tooltip;
         }
         _loc3_["gift" + this.setGift]["iconHolder"].addChild(_loc7_);
         Central.main.showDynamicTooltip(_loc3_["gift" + this.setGift],String("<font size=\'16\'>" + _loc5_ + "</font>"));
      }
      
      private function setUpBtn() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < MAX_GIFT_LIST)
         {
            if(_loc1_ <= this.giftArr.length)
            {
               Central.main.initButton(this["panelMc"]["gift" + (_loc1_ + 1)]["sendBtn"],this.sendGiftAmf,ButtonData.GIFTSEND);
            }
            else
            {
               Central.main.disableButton(this["panelMc"]["gift" + (_loc1_ + 1)]["sendBtn"],this.sendGiftAmf,ButtonData.GIFTSEND);
               this["panelMc"]["gift" + (_loc1_ + 1)].visible = false;
            }
            _loc1_++;
         }
      }
      
      private function sendGiftAmf(param1:MouseEvent) : void
      {
         Central.main.chrismasEventPage = true;
         this.hide();
         this.selectBtn = param1.currentTarget.parent.name;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FriendReward.getDailygiftStatus",[Central.main.account.getAccountSessionKey()],this.sendGift);
      }
      
      private function sendGift(param1:Object) : void
      {
         var _loc2_:int = 0;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            switch(this.selectBtn)
            {
               case "gift1":
                  _loc2_ = 0;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift2":
                  _loc2_ = 1;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift3":
                  _loc2_ = 2;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift4":
                  _loc2_ = 3;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift5":
                  _loc2_ = 4;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift6":
                  _loc2_ = 5;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift7":
                  _loc2_ = 6;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift8":
                  _loc2_ = 7;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift9":
                  _loc2_ = 8;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift10":
                  _loc2_ = 9;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift11":
                  _loc2_ = 10;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift12":
                  _loc2_ = 11;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift13":
                  _loc2_ = 12;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift14":
                  _loc2_ = 13;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
                  break;
               case "gift15":
                  _loc2_ = 14;
                  this.confirmGiftSend(this.setGiftArr[_loc2_]);
            }
            Central.main.achievement.updateCharStat(Central.main.achievementData.GIFT_SHARED,1);
         }
      }
      
      private function confirmGiftSend(param1:int) : void
      {
         Central.main.amfClient.service("GiftService.createGiftRecord",[Central.main.account.getAccountSessionKey(),"daily_gift_bag",param1],this.callSnsRequest);
      }
      
      private function callSnsRequest(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.sns.sendRequestNotify(this.langArr[5],this.langArr[4],"daily_gift_bag",param1.record_id);
         }
      }
      
      private function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      private function findRewardList(param1:int) : String
      {
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc7_:String = null;
         var _loc2_:int = int(Central.main.getMainChar().getGender());
         var _loc5_:Object = {};
         _loc5_["0"] = this.langArr[11];
         _loc5_["1"] = "ESSENCE_item549";
         _loc5_["2"] = "GOLD_500";
         _loc5_["3"] = "ESSENCE_item635";
         _loc5_["4"] = "ESSENCE_item500";
         _loc5_["5"] = "ESSENCE_item513";
         _loc5_["6"] = "";
         _loc5_["7"] = "";
         _loc5_["8"] = "";
         _loc5_["9"] = "";
         _loc5_["10"] = "ESSENCE_item509";
         _loc5_["11"] = "ITEM_item64";
         _loc5_["12"] = "ITEM_item66";
         _loc5_["13"] = "ITEM_item41";
         _loc5_["14"] = "ITEM_item45";
         _loc5_["15"] = "";
         _loc5_["16"] = "";
         _loc5_["17"] = "";
         _loc5_["18"] = "";
         _loc5_["19"] = "";
         _loc5_["20"] = "TOKEN_1";
         _loc5_["21"] = "TOKEN_5";
         _loc5_["22"] = "GOLD_100";
         _loc5_["23"] = "GOLD_500";
         _loc5_["24"] = "GOLD_1000";
         _loc5_["25"] = "ITEM_item41";
         _loc5_["26"] = "ITEM_item45";
         _loc5_["27"] = "ITEM_item49";
         _loc5_["28"] = "ITEM_item64";
         _loc5_["29"] = "ITEM_item66";
         _loc5_["30"] = "ITEM_item69";
         _loc5_["31"] = "ITEM_item71";
         _loc5_["32"] = "ITEM_item79";
         _loc5_["33"] = "ESSENCE_item513";
         _loc5_["34"] = "ESSENCE_item514";
         _loc5_["35"] = "ESSENCE_item515";
         _loc5_["36"] = "ESSENCE_item509";
         _loc5_["37"] = "ESSENCE_item500";
         _loc5_["38"] = "";
         _loc5_["39"] = "";
         _loc5_["40"] = "GOLD_100";
         _loc5_["41"] = "XP_1";
         _loc5_["42"] = "TOKEN_1";
         _loc5_["43"] = "TP_1";
         _loc5_["44"] = "ITEM_item815";
         _loc5_["45"] = "";
         _loc5_["46"] = "";
         _loc5_["47"] = "";
         _loc5_["48"] = "";
         _loc5_["49"] = "";
         _loc5_["50"] = "";
         _loc5_["51"] = "";
         _loc5_["52"] = "";
         _loc5_["53"] = "";
         _loc5_["54"] = "";
         var _loc6_:Array = [];
         if(_loc6_.indexOf(int(param1)) >= 0)
         {
            _loc7_ = param1 + "_" + _loc2_;
         }
         else
         {
            _loc7_ = String(param1);
         }
         return _loc5_[String(_loc7_)];
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
      }
      
      internal function frame10() : *
      {
         this.onShow();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

