package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import fl.containers.UILoader;
   import flash.display.MovieClip;
   import flash.events.*;
   import flash.filters.ColorMatrixFilter;
   import flash.system.LoaderContext;
   import flash.utils.Timer;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol121")]
   public class IngameNoticeMenu2014 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public var littleBtnArr:Array = [8,9];
      
      public var maxNewsPages:int = 4;
      
      public var currGroupMcId:int = 0;
      
      public var currPage:int = 0;
      
      public var alphaC:Array = [0.4,0.9];
      
      private var langData:int;
      
      private const maxBigGreenButton:int = 4;
      
      private var maxLayoutPages:int = 3;
      
      private const MAX_BIGNEWS_PAGES:int = 9;
      
      private const TIME_TO_NEXT_PAGE:int = 3000;
      
      private const DELAY_TIME_DEFAULT:int = 3000;
      
      private const BIG_NEWS_WIDTH:int = 750;
      
      private const BIG_NEWS_HEIGTH:int = 375;
      
      private const LAYOUT_WIDTH:int = 252;
      
      private const LAYOUT_HEIGHT:int = 126;
      
      private const BUTTON_MIN_X:int = 3;
      
      private const BUTTON_MIN_Y:int = 3;
      
      private var nextPage:Boolean = false;
      
      private var timeToNext:Timer;
      
      private var initLittleBlueBtnMouseOver:Boolean = true;
      
      private var context:LoaderContext = new LoaderContext();
      
      private var loader:UILoader = new UILoader();
      
      public var testLayout:Array = ["https://fbcdn-sphotos-h-a.akamaihd.net/hphotos-ak-ash4/t1/1517429_659743550734526_1442957377_n.jpg","https://fbcdn-sphotos-h-a.akamaihd.net/hphotos-ak-ash4/t1/1517429_659743550734526_1442957377_n.jpg","https://fbcdn-sphotos-h-a.akamaihd.net/hphotos-ak-ash4/t1/1517429_659743550734526_1442957377_n.jpg"];
      
      public function IngameNoticeMenu2014()
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         super();
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,30,this.frame31);
         this.langArr = Central.main.langLib.get(1803);
      }
      
      public function show(param1:String = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         param1 = param1["panel"];
         param1["titleTxt"].text = this.langArr[0];
         if(!param1["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         if(Central.main.ingamePopupBigNewsArr.length > 1)
         {
            param1["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.updateButton);
            param1["btnNextPage"].addEventListener(MouseEvent.CLICK,this.updateButton);
            param1["btnPrevPage"].visible = true;
            param1["btnNextPage"].visible = true;
         }
         else
         {
            param1["btnPrevPage"].visible = false;
            param1["btnNextPage"].visible = false;
         }
         switch(AppData.lang)
         {
            case AppData.ZH:
            case AppData.CN:
               this.langData = 1;
               break;
            case AppData.ES:
               this.langData = 2;
               break;
            default:
               this.langData = 0;
         }
         if(Central.main.ingamePopupBigNewsArr.length % 2 == 0)
         {
            param1["groupMc_0"].visible = true;
            param1["groupMc_1"].visible = false;
            this.currGroupMcId = 0;
         }
         else
         {
            param1["groupMc_1"].visible = true;
            param1["groupMc_0"].visible = false;
            this.currGroupMcId = 1;
         }
         _loc2_ = 0;
         while(_loc2_ < this.MAX_BIGNEWS_PAGES)
         {
            if(_loc2_ < Central.main.ingamePopupBigNewsArr.length)
            {
               param1["loaderBigMc_" + _loc2_].visible = true;
               this.loader = new UILoader();
               this.loader.autoLoad = true;
               this.loader.scaleContent = true;
               this.loader.setSize(this.BIG_NEWS_WIDTH,this.BIG_NEWS_HEIGTH);
               this.loader.addEventListener(Event.COMPLETE,this.smoothing);
               this.loader.addEventListener(AsyncErrorEvent.ASYNC_ERROR,this.asyncErrorCatch);
               this.loader.addEventListener(ProgressEvent.PROGRESS,this.progressListener);
               this.loader.source = String(Central.main.ingamePopupBigNewsArr[_loc2_].bg[this.langData]);
               param1["loaderBigMc_" + _loc2_].addChild(this.loader);
            }
            else
            {
               param1["loaderBigMc_" + _loc2_].visible = false;
            }
            _loc2_++;
         }
         this.updateBigNewsPage();
         this.initAndResetTimer();
         this.updateButton();
         this.updatePage();
         this.updateLayout();
      }
      
      private function initAndResetTimer(param1:MouseEvent = null) : void
      {
         if(this.timeToNext)
         {
            this.timeToNext.stop();
            this.timeToNext.reset();
         }
         if(Central.main.ingamePopupBigNewsArr[this.currPage].duration)
         {
            this.timeToNext = new Timer(Central.main.ingamePopupBigNewsArr[this.currPage].duration * 1000);
         }
         else
         {
            this.timeToNext = new Timer(this.DELAY_TIME_DEFAULT);
         }
         this.timeToNext.start();
         this.timeToNext.addEventListener(TimerEvent.TIMER,this.timerNextPage);
      }
      
      private function stopTimer(param1:MouseEvent = null) : void
      {
         this.timeToNext.stop();
         this.timeToNext.reset();
      }
      
      private function onClickBackground(param1:MouseEvent) : void
      {
         if(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb)
         {
            if(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.type == "1")
            {
               if(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.data.length == 1)
               {
                  Central.panel.getInstance().show(String(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.data[0]));
               }
               else
               {
                  Central.main.loadPopupPanel(String(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.data[0]),String(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.data[1]));
               }
            }
            else if(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.type == "2")
            {
               Central.main.gotoURL(String(Central.main.ingamePopupBigNewsArr[this.currPage].click_bg.cb.data[0]),"_blank");
            }
         }
      }
      
      private function asyncErrorCatch(param1:AsyncErrorEvent) : void
      {
      }
      
      private function progressListener(param1:ProgressEvent) : void
      {
      }
      
      private function timerNextPage(param1:TimerEvent) : void
      {
         this.nextPage = true;
         this.updateButton();
      }
      
      private function updateButton(param1:MouseEvent = null) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc2_:MovieClip = this["panel"];
         if(param1)
         {
            if(param1.target.name == "btnPrevPage")
            {
               if(this.currPage > 0)
               {
                  --this.currPage;
                  this.updateBigNewsPage();
               }
               else
               {
                  this.currPage = Central.main.ingamePopupBigNewsArr.length - 1;
                  this.updateBigNewsPage();
               }
            }
            else if(param1.target.name == "btnNextPage")
            {
               if(this.currPage < Central.main.ingamePopupBigNewsArr.length - 1)
               {
                  this.currPage += 1;
                  this.updateBigNewsPage();
               }
               else
               {
                  this.currPage = 0;
                  this.updateBigNewsPage();
               }
            }
         }
         else if(this.nextPage == true && Central.main.ingamePopupBigNewsArr.length > 1)
         {
            this.nextPage = false;
            if(this.currPage < Central.main.ingamePopupBigNewsArr.length - 1)
            {
               this.currPage += 1;
               this.updateBigNewsPage();
            }
            else
            {
               this.currPage = 0;
               this.updateBigNewsPage();
            }
         }
         _loc3_ = 0;
         while(_loc3_ < this.maxBigGreenButton)
         {
            if(Boolean(Central.main.ingamePopupBigNewsArr[this.currPage].buttons) && Boolean(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc3_]))
            {
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].visible = true;
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].x = Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc3_].x;
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].y = Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc3_].y;
               if(_loc2_["bigGreenBtn_" + _loc3_]["btn"].x < this.BUTTON_MIN_X)
               {
                  _loc2_["bigGreenBtn_" + _loc3_]["btn"].x = this.BUTTON_MIN_X;
               }
               if(_loc2_["bigGreenBtn_" + _loc3_]["btn"].y < this.BUTTON_MIN_Y)
               {
                  _loc2_["bigGreenBtn_" + _loc3_]["btn"].y = this.BUTTON_MIN_Y;
               }
               Central.main.initButton(_loc2_["bigGreenBtn_" + _loc3_]["btn"],this.onClickBigBtn,Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc3_].text[this.langData]);
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].addEventListener(MouseEvent.MOUSE_OVER,this.stopTimer);
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].addEventListener(MouseEvent.MOUSE_OUT,this.initAndResetTimer);
            }
            else
            {
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].visible = false;
               Central.main.disableButton(_loc2_["bigGreenBtn_" + _loc3_]["btn"],this.onClickBigBtn,null);
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].removeEventListener(MouseEvent.MOUSE_OVER,this.stopTimer);
               _loc2_["bigGreenBtn_" + _loc3_]["btn"].removeEventListener(MouseEvent.MOUSE_OUT,this.initAndResetTimer);
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this.littleBtnArr[this.currGroupMcId])
         {
            if(_loc3_ < Central.main.ingamePopupBigNewsArr.length)
            {
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].visible = true;
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].page = _loc3_;
               if(_loc3_ > 0)
               {
                  if(_loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].x < _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + (_loc3_ - 1)].x && _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].page > _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + (_loc3_ - 1)].page)
                  {
                     _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].page = 0;
                     _loc4_ = 0;
                     while(_loc4_ < _loc3_)
                     {
                        _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc4_].page += 1;
                        _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc4_].alpha = this.alphaC[0];
                        _loc4_++;
                     }
                  }
               }
               Central.main.initButton(_loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_],this.onClickLittleBtn,"");
            }
            else
            {
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].visible = false;
               Central.main.disableButton(_loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_],this.onClickLittleBtn,"");
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < Central.main.ingamePopupBigNewsArr.length)
         {
            if(this.initLittleBlueBtnMouseOver == true)
            {
               this.initLittleBlueBtnMouseOver = false;
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].addEventListener(MouseEvent.MOUSE_OVER,this.stopTimer);
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].addEventListener(MouseEvent.MOUSE_OUT,this.initAndResetTimer);
            }
            if(_loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].page == this.currPage)
            {
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].alpha = this.alphaC[1];
            }
            else
            {
               _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_" + _loc3_].alpha = this.alphaC[0];
            }
            _loc3_++;
         }
         if(Boolean(Central.main.ingamePopupBigNewsArr) && Central.main.ingamePopupBigNewsArr.length == 1)
         {
            _loc2_["groupMc_" + this.currGroupMcId]["littleBtn_0"].visible = false;
         }
      }
      
      private function updatePage() : void
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc1_:MovieClip = this["panel"];
         this.updateBigNewsPage();
      }
      
      public function updateBigNewsPage(param1:MouseEvent = null) : void
      {
         var _loc3_:int = 0;
         var _loc2_:MovieClip = this["panel"];
         _loc3_ = 0;
         while(_loc3_ < Central.main.ingamePopupBigNewsArr.length)
         {
            if(_loc3_ == this.currPage)
            {
               if(Central.main.ingamePopupBigNewsArr[_loc3_].click_bg)
               {
                  _loc2_["loaderBigMc_" + _loc3_].addEventListener(MouseEvent.CLICK,this.onClickBackground);
                  _loc2_["loaderBigMc_" + _loc3_].buttonMode = true;
               }
               _loc2_["loaderBigMc_" + _loc3_].visible = true;
               _loc2_["loaderBigMc_" + _loc3_].addEventListener(MouseEvent.MOUSE_OVER,this.stopTimer);
               _loc2_["loaderBigMc_" + _loc3_].addEventListener(MouseEvent.MOUSE_OUT,this.initAndResetTimer);
            }
            else
            {
               _loc2_["loaderBigMc_" + _loc3_].visible = false;
               _loc2_["loaderBigMc_" + _loc3_].buttonMode = false;
               _loc2_["loaderBigMc_" + _loc3_].removeEventListener(MouseEvent.MOUSE_OVER,this.stopTimer);
               _loc2_["loaderBigMc_" + _loc3_].removeEventListener(MouseEvent.MOUSE_OUT,this.initAndResetTimer);
               _loc2_["loaderBigMc_" + _loc3_].removeEventListener(MouseEvent.CLICK,this.onClickBackground);
            }
            _loc3_++;
         }
         this.initAndResetTimer();
      }
      
      public function onClickBigBtn(param1:MouseEvent = null) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = param1.currentTarget.parent.name.split("_");
         var _loc4_:Number = Number(_loc3_[1]);
         if(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb)
         {
            if(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.type == "1")
            {
               if(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.data.length == 1)
               {
                  Central.panel.getInstance().show(String(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.data[0]));
               }
               else
               {
                  Central.main.loadPopupPanel(String(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.data[0]),String(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.data[1]));
               }
            }
            else if(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.type == "2")
            {
               Central.main.gotoURL(String(Central.main.ingamePopupBigNewsArr[this.currPage].buttons[_loc4_].cb.data[0]),"_blank");
            }
         }
      }
      
      public function onClickLittleBtn(param1:MouseEvent = null) : void
      {
         if(param1)
         {
            this.currPage = param1.currentTarget.page;
         }
         this.updateBigNewsPage();
         this.updateButton();
      }
      
      public function updateLayout(param1:MouseEvent = null) : void
      {
         var _loc3_:int = 0;
         var _loc2_:MovieClip = this["panel"];
         _loc3_ = 0;
         while(_loc3_ < this.maxLayoutPages)
         {
            if(Central.main.ingamepopupLayoutArr[_loc3_])
            {
               _loc2_["loaderMc_" + _loc3_].visible = true;
               this.loader = new UILoader();
               this.loader.autoLoad = true;
               this.loader.scaleContent = true;
               this.loader.setSize(this.LAYOUT_WIDTH,this.LAYOUT_HEIGHT);
               this.loader.addEventListener(Event.COMPLETE,this.smoothing);
               this.loader.addEventListener(AsyncErrorEvent.ASYNC_ERROR,this.asyncErrorCatch);
               this.loader.addEventListener(ProgressEvent.PROGRESS,this.progressListener);
               this.loader.source = String(Central.main.ingamepopupLayoutArr[_loc3_].bg[this.langData]);
               _loc2_["loaderMc_" + _loc3_].addChild(this.loader);
               if(Central.main.ingamepopupLayoutArr[_loc3_].buttons)
               {
                  _loc2_["littleGreenBtn_" + _loc3_].visible = true;
                  _loc2_["littleGreenBtn_" + _loc3_]["btn"].x = Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].x;
                  _loc2_["littleGreenBtn_" + _loc3_]["btn"].y = Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].y;
                  Central.main.initButton(_loc2_["littleGreenBtn_" + _loc3_]["btn"],this.onClickLayoutBtn,Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].text[this.langData]);
               }
               else
               {
                  _loc2_["littleGreenBtn_" + _loc3_].visible = false;
                  Central.main.disableButton(_loc2_["littleGreenBtn_" + _loc3_]["btn"],this.onClickLayoutBtn,"");
               }
               if(Central.main.ingamepopupLayoutArr[_loc3_].click_bg)
               {
                  _loc2_["loaderMc_" + _loc3_].addEventListener(MouseEvent.CLICK,this.onClickLayoutBg);
                  _loc2_["loaderMc_" + _loc3_].buttonMode = true;
               }
               else
               {
                  _loc2_["loaderMc_" + _loc3_].removeEventListener(MouseEvent.CLICK,this.onClickLayoutBg);
                  _loc2_["loaderMc_" + _loc3_].buttonMode = false;
               }
            }
            else
            {
               _loc2_["loaderMc_" + _loc3_].visible = false;
               _loc2_["littleGreenBtn_" + _loc3_].visible = false;
               Central.main.disableButton(_loc2_["littleGreenBtn_" + _loc3_]["btn"],this.onClickLayoutBtn,"");
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this.maxLayoutPages)
         {
            if(Central.main.ingamepopupLayoutArr[_loc3_])
            {
               _loc2_["littleGreenBtn_" + _loc3_]["btn"].visible = true;
            }
            else
            {
               _loc2_["littleGreenBtn_" + _loc3_]["btn"].visible = false;
            }
            _loc3_++;
         }
      }
      
      private function onClickLayoutBg(param1:MouseEvent) : void
      {
         var _loc2_:Array = param1.currentTarget.name.split("_");
         var _loc3_:int = int(_loc2_[1]);
         if(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb)
         {
            if(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.type == "1")
            {
               if(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.data.length == 1)
               {
                  Central.panel.getInstance().show(String(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.data[0]));
               }
               else
               {
                  Central.main.loadPopupPanel(String(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.data[0]),String(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.data[1]));
               }
            }
            else if(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.type == "2")
            {
               Central.main.gotoURL(String(Central.main.ingamepopupLayoutArr[_loc3_].click_bg.cb.data[0]),"_blank");
            }
         }
      }
      
      public function onClickLayoutBtn(param1:MouseEvent = null) : void
      {
         var _loc2_:Array = param1.currentTarget.parent.name.split("_");
         var _loc3_:Number = Number(_loc2_[1]);
         if(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb)
         {
            if(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.type == "1")
            {
               if(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.data.length == 1)
               {
                  Central.panel.getInstance().show(String(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.data[0]));
               }
               else
               {
                  Central.main.loadPopupPanel(String(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.data[0]),String(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.data[1]));
               }
            }
            else if(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.type == "2")
            {
               Central.main.gotoURL(String(Central.main.ingamepopupLayoutArr[_loc3_].buttons[0].cb.data[0]),"_blank");
            }
         }
      }
      
      public function smoothing(param1:Event) : void
      {
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.timeToNext.removeEventListener(TimerEvent.TIMER,this.timerNextPage);
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.proc.streamStartEvents();
      }
      
      public function calTick() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni6th.recodeGreenTicket",[Central.main.account.getAccountSessionKey()],this.calTickResponse);
      }
      
      public function calTickResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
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

