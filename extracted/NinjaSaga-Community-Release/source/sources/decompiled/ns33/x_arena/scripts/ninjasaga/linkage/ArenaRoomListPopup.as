package ninjasaga.linkage
{
   import com.utils.LoadPhoto;
   import de.polygonal.ds.HashMap;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   import ninjasaga.Central;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol158")]
   public class ArenaRoomListPopup extends MovieClip
   {
      
      public static var DEBUG_FORCE_ROOM_HAS_NO_PASSWORD:Boolean = false;
      
      public static var ANTI_FREQUENT_CLICK_REFRESH:int = 5000;
      
      public static var FB_GRAPH_API:String = "https://graph.facebook.com/";
      
      public static var ROOM_LIST_PAGE_SLOT_COUNT:int = 8;
      
      public static var ROOM_LIST_CHAR_ELEMENT_MAX:int = 3;
      
      public static var ROOM_LIST_ELEMENT_COUNT:int = 5;
      
      public var loadingwheel:MovieClip;
      
      public var panel:MovieClip;
      
      private var cachedRoomSummaryRoomList:Array;
      
      private var cachedRoomSummaryCharMap:HashMap;
      
      private var cachedRoomSummaryCharLoadSucceeded:Boolean;
      
      private var roomSummaryUsersMap:HashMap;
      
      private var selectedRoomPos:int = -1;
      
      private var hoverSlotButtonUpState:DisplayObject;
      
      private var hoverSlotButtonOverState:DisplayObject;
      
      private var lastRefreshClickTime:Date;
      
      private var listDataManager:ListDisplayDataManager;
      
      private var loadingTimeoutController:Timer;
      
      public function ArenaRoomListPopup()
      {
         addFrameScript(0,this.frame1,8,this.frame9,9,this.frame10,14,this.frame15,30,this.frame31);
         this.roomSummaryUsersMap = new HashMap();
         this.lastRefreshClickTime = new Date();
         this.listDataManager = new ListDisplayDataManager(ROOM_LIST_PAGE_SLOT_COUNT);
         super();
      }
      
      private function onExit(param1:MouseEvent = null) : void
      {
         if(Central.panel.getInstance().getCurPanelName() != "arena")
         {
            return;
         }
         var _loc2_:* = Central.panel.getInstance().curPanel;
         _loc2_["mcRoomList"].gotoAndPlay("exit");
      }
      
      private function onRoomMenuShowPanelTweenBegin(param1:MovieClip) : void
      {
         this.hideUnshownComponentsOnInit();
      }
      
      private function hideUnshownComponentsOnInit() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:TextField = null;
         var _loc3_:MovieClip = this;
         if(_loc3_["panel"] == null)
         {
            return;
         }
         var _loc4_:TextField = _loc3_["panel"]["titleTxt"];
         if(_loc4_ != null)
         {
            _loc4_.text = Central.main.langLib.get(1799)[0];
         }
         var _loc5_:int = 0;
         while(_loc5_ < ROOM_LIST_PAGE_SLOT_COUNT)
         {
            _loc1_ = _loc3_["panel"]["mcRoomSlot0" + (_loc5_ + 1)];
            if(_loc1_ != null)
            {
               _loc2_ = _loc1_["lbl_room_name"];
               if(_loc2_ != null)
               {
                  _loc2_.text = "";
               }
            }
            _loc5_++;
         }
      }
      
      public function onRoomMenuShow(param1:MovieClip) : void
      {
         var _loc2_:SimpleButton = this["panel"]["btnClose"];
         if(!_loc2_.hasEventListener(MouseEvent.CLICK))
         {
            _loc2_.addEventListener(MouseEvent.CLICK,this.onExit);
         }
         var _loc3_:SimpleButton = this["panel"]["btnPrevPage"];
         if(!_loc3_.hasEventListener(MouseEvent.CLICK))
         {
            _loc3_.addEventListener(MouseEvent.CLICK,this.onPrevPage);
         }
         var _loc4_:SimpleButton = this["panel"]["btnNextPage"];
         if(!_loc4_.hasEventListener(MouseEvent.CLICK))
         {
            _loc4_.addEventListener(MouseEvent.CLICK,this.onNextPage);
         }
         var _loc5_:String = Central.main.langLib.get(1799)[1];
         Central.main.initButton(this["panel"]["btnRefresh"],this.onRefreshPage,_loc5_);
         this.updateRoomSummaryListMenu();
      }
      
      public function updateRoomSummaryPanel(param1:Array, param2:HashMap, param3:Boolean) : void
      {
         this.cachedRoomSummaryRoomList = param1;
         this.listDataManager.setListLength(this.cachedRoomSummaryRoomList.length);
         this.cachedRoomSummaryCharMap = param2;
         this.cachedRoomSummaryCharLoadSucceeded = param3;
         this.listDataManager.setMenuPageIdZero();
         this.selectedRoomPos = -1;
         this.stopLoadingAnimation();
         if(this.currentLabel == "idle")
         {
            this.gotoAndPlay("show");
         }
         else if(this.currentLabel == "detail")
         {
            this.updateRoomSummaryListMenu();
         }
      }
      
      private function updateRoomSummaryListMenu() : void
      {
         var _loc1_:int = 0;
         var _loc2_:SimpleButton = null;
         if(this.cachedRoomSummaryRoomList == null)
         {
            return;
         }
         if(this.currentLabel != "detail")
         {
            return;
         }
         var _loc3_:MovieClip = this;
         var _loc4_:TextField = _loc3_["panel"]["titleTxt"];
         _loc4_.text = Central.main.langLib.get(1799)[0];
         this.refreshPageDisplay();
         this.refreshSelectedSlotDisplay();
         var _loc5_:Array = [];
         var _loc6_:Array = [];
         _loc1_ = 0;
         while(_loc1_ < ROOM_LIST_PAGE_SLOT_COUNT)
         {
            _loc6_.push(_loc3_["panel"]["mcRoomSlot0" + (_loc1_ + 1)]);
            _loc5_.push(_loc3_["panel"]["mcRoomSlot0" + (_loc1_ + 1)]["hover_button"]);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc5_.length)
         {
            _loc2_ = _loc5_[_loc1_];
            if(!_loc2_.hasEventListener(MouseEvent.CLICK))
            {
               _loc2_.addEventListener(MouseEvent.CLICK,this.onClickRoomSlot);
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc6_.length)
         {
            this.updateRoomSummaryListRoomSlots(_loc6_[_loc1_],_loc1_);
            _loc1_++;
         }
      }
      
      private function updateRoomSummaryListRoomSlots(param1:MovieClip, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         var _loc7_:MovieClip = param1["mcCharRow"];
         var _loc8_:TextField = param1["lbl_room_name"];
         var _loc9_:int = this.listDataManager.getListIndexOnCurrentPage(param2);
         if(_loc9_ >= this.cachedRoomSummaryRoomList.length)
         {
            _loc8_.text = "";
            _loc7_.gotoAndStop(1);
            return;
         }
         var _loc10_:Object = this.cachedRoomSummaryRoomList[_loc9_];
         if(_loc10_ == null)
         {
            _loc8_.text = "";
            _loc7_.gotoAndStop(1);
            return;
         }
         var _loc11_:int = int(_loc10_.roomType);
         if(_loc7_.currentFrame != _loc11_ + 1)
         {
            _loc7_.gotoAndStop(_loc11_ + 1);
            return;
         }
         var _loc12_:String = _loc10_.roomName;
         var _loc13_:Array = _loc12_.split(/:/);
         var _loc14_:String = "Room -- " + (_loc13_.length >= 2 ? _loc13_[1] : _loc12_);
         _loc8_.text = _loc14_;
         var _loc15_:Array = [];
         var _loc16_:Array = [];
         var _loc17_:Array = [];
         var _loc18_:Array = [];
         var _loc19_:Array = [];
         var _loc20_:int = _loc11_;
         _loc3_ = 0;
         while(_loc3_ < _loc20_)
         {
            _loc15_.push(_loc7_["display_left" + _loc11_ + "" + (_loc3_ + 1)]);
            _loc17_.push(_loc7_["display_left" + _loc11_ + "" + (_loc3_ + 1)]);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc20_)
         {
            _loc16_.push(_loc7_["display_right" + _loc11_ + "" + (_loc3_ + 1)]);
            _loc17_.push(_loc7_["display_right" + _loc11_ + "" + (_loc3_ + 1)]);
            _loc3_++;
         }
         var _loc21_:int = 0;
         while(_loc21_ < 2)
         {
            switch(_loc21_)
            {
               case 0:
                  _loc4_ = _loc15_;
                  _loc5_ = _loc10_.teamA;
                  break;
               case 1:
                  _loc4_ = _loc16_;
                  _loc5_ = _loc10_.teamB;
            }
            _loc3_ = 0;
            while(_loc3_ < _loc4_.length)
            {
               _loc6_ = _loc5_ != null && _loc3_ < _loc5_.length ? _loc5_[_loc3_] : null;
               this.updateRoomSummaryListCharDisplay(_loc4_[_loc3_],_loc6_,_loc10_.bPasswordLocked);
               _loc4_[_loc3_].photoCharId = _loc6_ != null && _loc6_ != "" ? _loc6_ : null;
               _loc3_++;
            }
            _loc21_++;
         }
      }
      
      private function updateRoomSummaryListCharDisplay(param1:MovieClip, param2:String, param3:Boolean) : void
      {
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:* = false;
         var _loc8_:MovieClip = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:TextField = param1["levelTxt"];
         var _loc12_:TextField = param1["nameTxt"];
         var _loc13_:MovieClip = param1["mcLock"];
         var _loc14_:MovieClip = param1["photoHolder"];
         var _loc15_:MovieClip = param1["mcElementList"];
         var _loc16_:Array = [_loc15_["element_wind"],_loc15_["element_fire"],_loc15_["element_lightning"],_loc15_["element_earth"],_loc15_["element_water"]];
         if(param2 == null || param2 == "")
         {
            this.hideRoomSummaryListCharDisplay(_loc14_,_loc11_,_loc12_,_loc13_,_loc15_,param3);
            return;
         }
         var _loc17_:Object = this.cachedRoomSummaryCharMap.find(param2);
         if(_loc17_ == null)
         {
            this.hideRoomSummaryListCharDisplay(_loc14_,_loc11_,_loc12_,_loc13_,_loc15_,param3);
            return;
         }
         _loc13_.visible = false;
         _loc11_.visible = true;
         _loc12_.visible = true;
         _loc15_.visible = true;
         _loc11_.text = "" + _loc17_.charLevel;
         _loc12_.text = _loc17_.charName;
         _loc5_ = 0;
         while(_loc5_ < ROOM_LIST_ELEMENT_COUNT)
         {
            _loc4_ = _loc16_[_loc5_];
            _loc4_.visible = false;
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < ROOM_LIST_CHAR_ELEMENT_MAX)
         {
            switch(_loc5_)
            {
               case 0:
                  _loc6_ = int(_loc17_.charElement1);
                  break;
               case 1:
                  _loc6_ = int(_loc17_.charElement2);
                  break;
               case 2:
                  _loc6_ = int(_loc17_.charElement3);
            }
            if(_loc6_ > 0)
            {
               _loc4_ = _loc16_[_loc6_ - 1];
               _loc4_.x = _loc5_ * 19 + 0;
               _loc4_.visible = true;
            }
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < ROOM_LIST_ELEMENT_COUNT)
         {
            _loc4_ = _loc16_[_loc5_];
            _loc5_++;
         }
         var _loc18_:Boolean = param1.photoCharId != null && param1.photoCharId != param2;
         var _loc19_:* = param1.photoCharId == null;
         if(_loc18_)
         {
            if(Boolean(_loc14_.photo) && _loc14_.contains(_loc14_.photo))
            {
               _loc14_.removeChild(_loc14_.photo);
               _loc14_.photo = null;
            }
         }
         if(Boolean(_loc19_) || _loc18_)
         {
            _loc7_ = _loc17_.source == "facebook";
            if(_loc7_)
            {
               _loc8_ = new MovieClip();
               _loc9_ = _loc17_.sourceId;
               _loc14_.photo = _loc14_.addChild(_loc8_);
               _loc10_ = FB_GRAPH_API + _loc9_ + "/picture?access_token=" + Central.main.ACCESS_TOKEN;
               LoadPhoto.getInstance().load(_loc10_,_loc8_);
            }
         }
      }
      
      private function hideRoomSummaryListCharDisplay(param1:MovieClip, param2:TextField, param3:TextField, param4:MovieClip, param5:MovieClip, param6:Boolean) : *
      {
         if(Boolean(param1.photo) && param1.contains(param1.photo))
         {
            param1.removeChild(param1.photo);
            param1.photo = null;
         }
         param2.visible = false;
         param3.visible = false;
         param4.visible = param6;
         param5.visible = false;
      }
      
      public function on1vs1(param1:MovieClip) : void
      {
         this.onRoomMovieClipMoved(param1);
      }
      
      public function on2vs2(param1:MovieClip) : void
      {
         this.onRoomMovieClipMoved(param1);
      }
      
      public function on3vs3(param1:MovieClip) : void
      {
         this.onRoomMovieClipMoved(param1);
      }
      
      private function onRoomMovieClipMoved(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = this;
         var _loc4_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < ROOM_LIST_PAGE_SLOT_COUNT)
         {
            _loc4_.push(_loc3_["panel"]["mcRoomSlot0" + (_loc2_ + 1)]);
            _loc2_++;
         }
         var _loc5_:int = int(_loc4_.indexOf(param1));
         if(_loc5_ >= 0)
         {
            this.updateRoomSummaryListRoomSlots(param1,_loc5_);
         }
      }
      
      private function onPrevPage(param1:MouseEvent = null) : void
      {
         if(this.listDataManager.canPrevPage())
         {
            return;
         }
         this.listDataManager.prevOnePage();
         this.updateRoomSummaryListMenu();
      }
      
      private function onNextPage(param1:MouseEvent = null) : void
      {
         if(this.listDataManager.canNextPage())
         {
            return;
         }
         this.listDataManager.nextOnePage();
         this.updateRoomSummaryListMenu();
      }
      
      private function onRefreshPage(param1:MouseEvent = null) : void
      {
         var _loc2_:Date = new Date();
         if(_loc2_.valueOf() - this.lastRefreshClickTime.valueOf() < ANTI_FREQUENT_CLICK_REFRESH)
         {
            this.startLoadingAnimation(2000);
            return;
         }
         this.lastRefreshClickTime = _loc2_;
         this.startLoadingAnimation(5000);
         Central.main.socket.getRoomSummary();
      }
      
      private function startLoadingAnimation(param1:int) : void
      {
         if(this["loadingwheel"] == null)
         {
            return;
         }
         var _loc2_:MovieClip = this["loadingwheel"];
         _loc2_.gotoAndStop("show");
         this.clearLoadingTimeout();
         this.loadingTimeoutController = new Timer(param1,1);
         this.loadingTimeoutController.addEventListener(TimerEvent.TIMER,this.loadingAnimationTimeout);
         this.loadingTimeoutController.start();
      }
      
      private function loadingAnimationTimeout(param1:TimerEvent) : void
      {
         this.stopLoadingAnimation();
      }
      
      private function clearLoadingTimeout() : void
      {
         if(this.loadingTimeoutController != null)
         {
            this.loadingTimeoutController.stop();
            this.loadingTimeoutController.removeEventListener(TimerEvent.TIMER,this.loadingAnimationTimeout);
            this.loadingTimeoutController = null;
         }
      }
      
      private function stopLoadingAnimation() : void
      {
         this.clearLoadingTimeout();
         if(this["loadingwheel"] == null)
         {
            return;
         }
         var _loc1_:MovieClip = this["loadingwheel"];
         _loc1_.gotoAndStop("idle");
      }
      
      private function refreshPageDisplay() : void
      {
         var _loc1_:TextField = this["panel"]["pageTxt"];
         if(this.listDataManager.getTotalPageCount() == 0)
         {
            _loc1_.text = "1/1";
            return;
         }
         _loc1_.text = "" + (this.listDataManager.getMenuPageId() + 1) + "/" + this.listDataManager.getTotalPageCount();
      }
      
      private function onClickRoomSlot(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < ROOM_LIST_PAGE_SLOT_COUNT)
         {
            _loc3_.push(_loc2_["panel"]["mcRoomSlot0" + (_loc4_ + 1)]["hover_button"]);
            _loc4_++;
         }
         var _loc5_:int = int(_loc3_.indexOf(param1.target));
         if(_loc5_ < 0)
         {
            return;
         }
         var _loc6_:Object = this.cachedRoomSummaryRoomList[this.listDataManager.getListIndexOnCurrentPage(_loc5_)];
         if(_loc6_ == null)
         {
            return;
         }
         var _loc7_:String = _loc6_.roomName;
         var _loc8_:Array = _loc7_.split(/:/);
         var _loc9_:String = _loc8_.length >= 2 ? _loc8_[1] : "";
         this.selectedRoomPos = this.listDataManager.getListIndexOnCurrentPage(_loc5_);
         this.refreshSelectedSlotDisplay();
         this.knockRoomDoor(_loc9_,_loc6_.bPasswordLocked);
      }
      
      private function knockRoomDoor(param1:String, param2:Boolean) : void
      {
         var _loc3_:* = Central.panel.getInstance().curPanel;
         if(!_loc3_)
         {
            return;
         }
         if(!_loc3_.changePvpAnyState("usingRoomList",true))
         {
            return;
         }
         Central.main.pvpSelectedRoomIdFromRoomList = parseInt(param1);
         Central.main.pvpSelectedRoomLockedFromRoomList = param2;
         _loc3_.enterJoinRoomPanelStage();
      }
      
      private function refreshSelectedSlotDisplay() : void
      {
         var _loc1_:int = 0;
         var _loc2_:DisplayObject = null;
         var _loc3_:SimpleButton = null;
         var _loc4_:MovieClip = this;
         var _loc5_:Array = [];
         if(this.hoverSlotButtonUpState == null)
         {
            this.hoverSlotButtonUpState = _loc4_["panel"]["mcRoomSlot0" + (_loc1_ + 1)]["hover_button"].upState;
            this.hoverSlotButtonOverState = _loc4_["panel"]["mcRoomSlot0" + (_loc1_ + 1)]["hover_button"].overState;
         }
         _loc1_ = 0;
         while(_loc1_ < ROOM_LIST_PAGE_SLOT_COUNT)
         {
            _loc5_.push(_loc4_["panel"]["mcRoomSlot0" + (_loc1_ + 1)]["hover_button"]);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc5_.length)
         {
            _loc3_ = _loc5_[_loc1_];
            this.lockButtonOnEFfect(_loc3_,false);
            _loc1_++;
         }
         var _loc6_:int = this.listDataManager.indexOfListPosOnCurrentPage(this.selectedRoomPos);
         if(_loc6_ == -1)
         {
            return;
         }
         this.lockButtonOnEFfect(_loc5_[_loc6_],true);
      }
      
      private function lockButtonOnEFfect(param1:SimpleButton, param2:Boolean) : *
      {
         param1.upState = param2 ? this.hoverSlotButtonOverState : this.hoverSlotButtonUpState;
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onRoomMenuShowPanelTweenBegin(this);
      }
      
      internal function frame10() : *
      {
         this.onRoomMenuShow(this);
         stop();
      }
      
      internal function frame15() : *
      {
         this.stop();
      }
      
      internal function frame31() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

