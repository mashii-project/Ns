package ninjasaga.linkage
{
   import CPMStar.*;
   import bitemycode.facebook.FBUser;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Point;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.RankData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TokenData;
   import ninjasaga.data.TooltipData;
   import ninjasaga.linkage.popup.Achievement;
   
   [SWF(width="960", height="780", backgroundColor="#999999", frameRate="24")]
   public class Popup extends MovieClip
   {
      
      public var mailboxMc:MovieClip;
      
      public var InviteFrdDailyLoginMC:MovieClip;
      
      public var popupMaskMc:MovieClip;
      
      public var tutorial:MovieClip;
      
      public var adBox:MovieClip;
      
      public var inviteFriendMC:MovieClip;
      
      public var tokenEmblemMc:MovieClip;
      
      public var newsfeedRewardMC:MovieClip;
      
      public var missionComplete:MovieClip;
      
      public var adMc:MovieClip;
      
      public var cpmHolder:MovieClip;
      
      public var inviteReminderMC:MovieClip;
      
      public var achievementMc:Achievement;
      
      public var upgradeAccountMc:MovieClip;
      
      public var dynamicTip:MovieClip;
      
      public var info:MovieClip;
      
      public var bonusRewardMc:MovieClip;
      
      public var levelupMc:MovieClip;
      
      public var newsMc:MovieClip;
      
      private var connectingAmf:Boolean = false;
      
      private var infoMessage:String;
      
      private var upgradeMessage:String;
      
      private var buyHairId:String;
      
      private var messsage:String;
      
      private var tooltipPoint:Point;
      
      private var fullHeight:Boolean = false;
      
      private var xOffset:Number = 15;
      
      private var yOffset:Number = 15;
      
      private var skillData:Object;
      
      private var missionData:Object;
      
      private var isShowLevelUp:Boolean = false;
      
      private var doublexpgoldTime:int;
      
      private var news:String;
      
      private var bugMsg:String = "";
      
      private var levelup_CB:Function;
      
      private var tutorialStep:uint = 0;
      
      private var tokenEmblemType:uint;
      
      private var ads:Array;
      
      private var ad:Object;
      
      private var mailData:Array;
      
      private var selectedMail:Object;
      
      private var mailPage:uint = 1;
      
      private var mailTotalPage:uint = 0;
      
      private var saturationFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var reward:Object;
      
      private var which_panel:String = "";
      
      private var feedP1:String;
      
      private var feedP2:String;
      
      private var feedP3:String;
      
      public var invite_accepted:int = 0;
      
      public var veteran_return_fd_accepted:int = 0;
      
      public var panelTimer:Timer;
      
      public var serverTime:int;
      
      public var rewardalert:MovieClip;
      
      public var missionComplete02:MovieClip;
      
      public function Popup()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      public function showInfo(_msg:String) : void
      {
         this.infoMessage = _msg;
         this["info"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function showMissionComplete(_data:Object, _levelup:Boolean) : void
      {
         this.missionData = _data;
         this.isShowLevelUp = _levelup;
         var mc:MovieClip = this["missionComplete"];
         mc.gotoAndPlay(Timeline.SHOW);
      }
      
      private function trackingResponse(obj:Object = null) : void
      {
      }
      
      private function hideMissionComplete(evt:MouseEvent = null) : void
      {
         this["missionComplete"].gotoAndStop(Timeline.IDLE);
         if(this.missionData.id == "msn0" && Boolean(Central.main.isNewAccount))
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CREATE_CHAR,"CLICK_SUCCESS","Step12");
            Central.main.amfClient.service("Tracking.tutTracking",[Central.main.account.getAccountSessionKey(),"STEP12"],this.trackingResponse);
         }
         Out.debug(this,"hideMissionComplete :: showAds >> " + Central.main.showAds + " :: ads >> " + Central.main.ads);
         this.feedP1 = "";
         this.feedP2 = "";
         this.feedP3 = "";
         if(this.isShowLevelUp)
         {
            this.isShowLevelUp = false;
            this.showLevelUp(this.showGuidePage);
         }
         else
         {
            this.showGuidePage();
            if(Central.main.ads != null && Boolean(Central.main.showAds))
            {
               if(!Item.hasItem("cpmstar_ads"))
               {
                  Central.main.loadPopupPanel("cpmstar_ads","ninjasaga.linkage.LoadCPMStarAd",this.loadCPMStarAds);
               }
               else
               {
                  this.loadCPMStarAds();
               }
            }
            if(Boolean(Central.main.isShowMsnADs) && Boolean(Central.main.Features.FEATURE_INVITE_REWARD))
            {
               switch(AppData.type)
               {
                  case AppData.YM:
                     break;
                  default:
                     Central.main.proc.showInviteReward();
                     Central.main.isShowMsnADs = false;
               }
            }
            if(Central.main.showSJExamPanel)
            {
               Central.main.proc.showExam();
               Central.main.showSJExamPanel = false;
            }
         }
         if(Central.main.exitFromTutorial)
         {
            Central.main.exitFromTutorial = false;
            Central.main.proc.streamStartEvents();
         }
         if(Central.main.showSMissionReward)
         {
            Central.main.loadPopupPanel("popup_Mission_Reward","ninjasaga.linkage.popupMissionReward");
            Central.main.showSMissionReward = false;
         }
         if(Central.main.showHalloween2015Reward)
         {
            Central.main.loadPopupPanel("popup_Halloween2015_Reward","ninjasaga.linkage.popupHalloween2015Reward");
            Central.main.showHalloween2015Reward = false;
         }
      }
      
      private function showGuidePage() : void
      {
         Central.main.getMainChar().checkLvUpReward();
         if(Central.main.getMainChar().getLevel() >= 3 && Central.main.getMainChar().getLevel() <= 5)
         {
            Central.mission.getDailyTask();
         }
      }
      
      public function showNews(_news:String) : void
      {
         this.news = _news;
         if(this.news)
         {
            this["newsMc"].gotoAndStop(Timeline.SHOW);
         }
      }
      
      public function showUpgradeAccount(msg:String, place:String) : void
      {
         this.upgradeMessage = msg;
         this.which_panel = place;
         this["upgradeAccountMc"].gotoAndPlay(Timeline.NEWSHOW);
      }
      
      private function hideUpgradeAccount(evt:MouseEvent = null) : void
      {
         if(evt != null)
         {
            Central.main.tracking.trackClick(Central.main.tracking.TRACK_EMBLEM_PAGE,Central.main.tracking.TRACK_CLOSE);
         }
         this["upgradeAccountMc"].gotoAndStop(Timeline.IDLE);
      }
      
      public function showDynamicTooltip(mc:MovieClip, msg:String, _fullHeight:Boolean = false) : void
      {
         this.fullHeight = _fullHeight;
         this["dynamicTip"]["dynamicTxt"].autoSize = TextFieldAutoSize.LEFT;
         this["dynamicTip"]["dynamicTxt"].selectable = false;
         this["dynamicTip"]["dynamicTxt"].multiline = true;
         this["dynamicTip"]["dynamicTxt"].wordWrap = true;
         this["dynamicTip"]["dynamicTxt"].defaultTextFormat = new TextFormat("Tahoma",18,6710886);
         this["dynamicTip"]["dynamicTxt"].width = 300;
         this["dynamicTip"]["dynamicTxt"].visible = false;
         mc.customMsg = msg;
         this["dynamicTip"]["dynamicTxt"].htmlText = mc.customMsg;
         mc.addEventListener(MouseEvent.ROLL_OVER,this.handler);
         mc.addEventListener(MouseEvent.MOUSE_MOVE,this.handler);
         mc.addEventListener(MouseEvent.ROLL_OUT,this.handler);
         mc.addEventListener(MouseEvent.MOUSE_DOWN,this.handler);
         mc.addEventListener(MouseEvent.MOUSE_UP,this.handler);
      }
      
      public function hideDynamicTooltip(mc:MovieClip) : void
      {
         this.hideTooltip();
         this["dynamicTip"]["dynamicTxt"].htmlText = "";
         mc.customMsg = null;
         if(mc.hasEventListener(MouseEvent.ROLL_OVER))
         {
            mc.removeEventListener(MouseEvent.MOUSE_OVER,this.handler);
            mc.removeEventListener(MouseEvent.ROLL_OVER,this.handler);
         }
         if(mc.hasEventListener(MouseEvent.MOUSE_MOVE))
         {
            mc.removeEventListener(MouseEvent.MOUSE_MOVE,this.handler);
         }
         if(mc.hasEventListener(MouseEvent.ROLL_OUT))
         {
            mc.removeEventListener(MouseEvent.MOUSE_OUT,this.handler);
            mc.removeEventListener(MouseEvent.ROLL_OUT,this.handler);
         }
         if(mc.hasEventListener(MouseEvent.MOUSE_DOWN))
         {
            mc.removeEventListener(MouseEvent.MOUSE_DOWN,this.handler);
         }
         if(mc.hasEventListener(MouseEvent.MOUSE_UP))
         {
            mc.removeEventListener(MouseEvent.MOUSE_UP,this.handler);
         }
      }
      
      private function handler(evt:MouseEvent) : void
      {
         this["dynamicTip"]["dynamicTxt"].htmlText = evt.currentTarget.customMsg;
         switch(evt.type)
         {
            case MouseEvent.ROLL_OUT:
               this.hideTooltip();
               break;
            case MouseEvent.MOUSE_MOVE:
               this.show(evt.currentTarget,this.movePoint(new Point(mouseX,mouseY)));
               break;
            case MouseEvent.ROLL_OVER:
               this.show(evt.currentTarget,this.movePoint(new Point(mouseX,mouseY)));
               break;
            case MouseEvent.MOUSE_DOWN:
               this.hideTooltip();
               break;
            case MouseEvent.MOUSE_UP:
               this.hideTooltip();
         }
      }
      
      private function movePoint(point:Point) : Point
      {
         var w:Number = 15 + this["dynamicTip"]["dynamicTxt"].textWidth;
         var h:Number = 6 + this["dynamicTip"]["dynamicTxt"].height;
         if(point.x > Data.GAME_WIDTH - this.xOffset - w)
         {
            point.x = point.x - this.xOffset * 2 - w;
         }
         if(this.fullHeight)
         {
            if(point.y > Data.GAME_HEIGTH_FULL - this.yOffset - h)
            {
               point.y = point.y - this.yOffset * 2 - h;
            }
         }
         else if(point.y > Data.GAME_HEIGTH - this.yOffset - h)
         {
            point.y = point.y - this.yOffset * 2 - h;
         }
         return point;
      }
      
      public function show(mc:*, _point:Point) : void
      {
         this["dynamicTip"]["dynamicTxt"].x = _point.x + this.xOffset + 4;
         this["dynamicTip"]["dynamicTxt"].y = _point.y + this.yOffset + 3;
         this["dynamicTip"]["dynamicTxt"].visible = true;
         this.redraw(_point);
      }
      
      public function hideTooltip() : void
      {
         this["dynamicTip"]["dynamicTxt"].visible = false;
         this["dynamicTip"].graphics.clear();
      }
      
      private function redraw(_point:Point) : *
      {
         var w:Number = 15 + this["dynamicTip"]["dynamicTxt"].textWidth;
         var h:Number = 6 + this["dynamicTip"]["dynamicTxt"].height;
         this["dynamicTip"].graphics.clear();
         this["dynamicTip"].graphics.beginFill(0,0.4);
         this["dynamicTip"].graphics.drawRoundRect(_point.x + this.xOffset + 3,_point.y + this.yOffset + 3,w,h,5,5);
         this["dynamicTip"].graphics.moveTo(6 + this.xOffset,3 + this.yOffset + h);
         this["dynamicTip"].graphics.endFill();
         this["dynamicTip"].graphics.beginFill(16777215);
         this["dynamicTip"].graphics.drawRoundRect(_point.x + this.xOffset,_point.y + this.yOffset,w,h,5,5);
         this["dynamicTip"].graphics.moveTo(3 + this.xOffset,this.yOffset + h);
         this["dynamicTip"].graphics.endFill();
      }
      
      public function showLevelUp(cbFn:Function = null) : void
      {
         this["levelupMc"].gotoAndPlay(Timeline.SHOW);
         this.levelup_CB = cbFn;
      }
      
      public function hideLevelUp(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["levelupMc"];
         mc.gotoAndPlay(Timeline.IDLE);
         Central.main.updateMenu();
         if(this.levelup_CB != null)
         {
            this.levelup_CB();
            this.levelup_CB = null;
         }
         if(Central.main.ads != null && Boolean(Central.main.showAds))
         {
            if(!Item.hasItem("cpmstar_ads"))
            {
               Central.main.loadPopupPanel("cpmstar_ads","ninjasaga.linkage.LoadCPMStarAd",this.loadCPMStarAds);
            }
            else
            {
               this.loadCPMStarAds();
            }
         }
         if(Central.main.isShowMsnADs)
         {
            switch(AppData.type)
            {
               case AppData.FB:
               case AppData.MP:
               case AppData.OK:
                  Central.main.proc.showInviteReward();
                  Central.main.isShowMsnADs = false;
                  break;
               case AppData.YM:
               case AppData.RR:
            }
         }
      }
      
      public function showInviteFriendPopup() : void
      {
         this["inviteFriendMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function hideInviteFriendPopup(evt:MouseEvent = null) : void
      {
         this["inviteFriendMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function showNewsfeedRewardPopup() : void
      {
         this["newsfeedRewardMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowNewsfeedRewardPopup() : void
      {
         this.panelTimer = new Timer(1000,4);
         this.panelTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.panelTimerFinish);
         this.panelTimer.start();
      }
      
      private function panelTimerFinish(evt:TimerEvent) : void
      {
         if(this.panelTimer)
         {
            this.panelTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.panelTimerFinish);
            this.panelTimer.stop();
            this.panelTimer.reset();
            this.panelTimer = null;
         }
      }
      
      public function hideNewsfeedRewardPopup() : void
      {
         this["newsfeedRewardMC"].gotoAndPlay(Timeline.IDLE);
      }
      
      public function showInviteFriendReminderPopup() : void
      {
         this["inviteReminderMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function hideInviteFriendReminderPopup(evt:MouseEvent = null) : void
      {
         this["inviteReminderMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onShowInviteFriendReminder(mc:MovieClip) : void
      {
         mc["panel"]["titleTxt"].text = Central.main.langLib.get(1626)[4];
         mc["panel"]["displayTxt"].text = Central.main.langLib.get(1626)[5];
         Central.main.initButton(mc["panel"]["inviteBtn"],this.inviteFriendReminderResponse,ButtonData.INVITE);
         mc["panel"]["btnClose"].addEventListener(MouseEvent.CLICK,this.hideInviteFriendReminderPopup);
      }
      
      private function inviteFriendReminderResponse(evt:MouseEvent) : void
      {
         this.hideInviteFriendReminderPopup();
         Central.main.showInviteFriend();
      }
      
      public function onShowInviteFriend() : void
      {
         var mc:MovieClip = this["inviteFriendMC"]["panel"];
         Out.debug(this,"onShowInviteFriend :: Level >> " + Central.main.getMainChar().getLevel());
         mc["titleTxt"].text = Central.main.langLib.get(1618)[0];
         mc["lbl_loginnotice"].text = Central.main.langLib.get(1618)[1];
         Central.main.initButton(mc["inviteBtn"],this.inviteFriendResponse,ButtonData.INVITEFRIENDS);
         mc["btnClose"].visible = true;
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hideInviteFriendPopup);
      }
      
      private function inviteFriendResponse(evt:MouseEvent) : void
      {
         this["inviteFriendMC"].gotoAndPlay(Timeline.EXIT);
         Central.main.showInviteFriend();
      }
      
      public function showTutorial() : void
      {
         this.tutorialStep = 0;
         this["tutorial"].gotoAndStop(Timeline.SHOW);
      }
      
      public function showTokenEmblemSelection(type:uint, hairId:String = null) : void
      {
         this.buyHairId = hairId;
         this.tokenEmblemType = type;
         this["tokenEmblemMc"].gotoAndStop(Timeline.SHOW);
      }
      
      private function hideTokenEmblemSelection(evt:MouseEvent = null) : void
      {
         this["tokenEmblemMc"].gotoAndStop(Timeline.IDLE);
      }
      
      public function onPopupMask() : void
      {
         Out.debug(this,"onPopupMask");
         this["popupMaskMc"]["closeBtn"].addEventListener(MouseEvent.CLICK,this.closeCPMStarAd);
      }
      
      public function showCPMStarAd() : void
      {
         Out.debug(this,"showCPMStarAd");
         this["popupMaskMc"].gotoAndStop(2);
         this["adBox"].gotoAndStop(2);
      }
      
      public function onCPMStarAd() : void
      {
         Out.debug(this,"onCPMStarAd");
         this["adBox"].stop();
         this["adBox"]["closeButton"].addEventListener(MouseEvent.CLICK,this.closeCPMStarAd);
         var CPMStarPoolID:int = 41372;
         var CPMStarSubPoolID:int = 1;
         var ad:DisplayObject = AdLoader.LoadAd(CPMStarPoolID,CPMStarSubPoolID);
         this["adBox"].addChild(ad);
      }
      
      private function closeCPMStarAd(e:MouseEvent) : void
      {
         GF.removeAllChild(this["adBox"]);
         this["adBox"].gotoAndStop(1);
         this["popupMaskMc"].gotoAndStop(1);
      }
      
      public function showAds(_ads:Array) : void
      {
         var i:uint = 0;
         var adData:Object = null;
         Out.debug(this,"showAds :: _ads >> " + this.ads);
         try
         {
            this.ads = [];
            for(i = 0; i < _ads.length; i++)
            {
               adData = _ads[i];
               if(adData.free)
               {
                  if(Central.main.account.getAccountType() == 1)
                  {
                     this.ads.push(_ads[i]);
                  }
               }
               else if(adData.premium)
               {
                  if(Central.main.account.getAccountType() == 2)
                  {
                     this.ads.push(_ads[i]);
                  }
               }
               else
               {
                  this.ads.push(_ads[i]);
               }
            }
            if(this.ads == null)
            {
               return;
            }
            if(this.ads.length == 0)
            {
               return;
            }
            this["adMc"].gotoAndStop(Timeline.SHOW);
         }
         catch(e:Error)
         {
            Out.error(this,"showAds :: e >> " + e);
         }
      }
      
      public function onShowAds() : void
      {
         var mc:MovieClip = null;
         try
         {
            if(this.ads.length > 0)
            {
               mc = this["adMc"];
               mc["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideAds);
               this.ad = this.ads.shift();
               Central.main.loadSwf([this.ad.url],this.loadAdFinish);
            }
            else
            {
               this.hideAds(null);
            }
         }
         catch(e:Error)
         {
            Out.error(this,"onShowAds :: e >> " + e);
            this.hideAds(null);
         }
      }
      
      public function loadAdFinish(swfObj:Object) : void
      {
         var mc:MovieClip = null;
         try
         {
            mc = this["adMc"];
            mc["holder"].addChild(swfObj[this.ad.url]);
            swfObj[this.ad.url].play();
            mc["clickMask"].adData = this.ad;
            Out.debug(this,"loadAdFinish :: this.ad.link >> " + this.ad.link);
            if(this.ad.link == null)
            {
               mc["clickMask"].visible = false;
               mc["clickMask"].removeEventListener(MouseEvent.CLICK,this.gotoAdURL);
               mc["clickMask"].buttonMode = false;
            }
            else
            {
               mc["clickMask"].gotoAndStop(Timeline.SHOW);
               mc["clickMask"].addEventListener(MouseEvent.CLICK,this.gotoAdURL);
               mc["clickMask"].buttonMode = true;
            }
         }
         catch(e:Error)
         {
            Out.error(this,"loadAdFinish :: e >> " + e);
            this.hideAds(null);
         }
      }
      
      private function hideAds(evt:MouseEvent) : void
      {
         var mc:MovieClip = null;
         var soundTransform:* = undefined;
         Out.debug(this,"hideAds");
         mc = this["adMc"];
         try
         {
            if(this.ads.length == 0)
            {
               mc["clickMask"].removeEventListener(MouseEvent.CLICK,this.gotoAdURL);
               mc["clickMask"].buttonMode = false;
               if(mc["holder"].length > 0)
               {
                  mc["holder"].getChildAt(0).stop();
                  soundTransform = mc["holder"].getChildAt(0).soundTransform;
                  soundTransform.volume = 0;
                  mc["holder"].getChildAt(0).soundTransform = soundTransform;
                  GF.removeAllChild(mc["holder"]);
               }
               this.ads = null;
               this.ad = null;
               mc.gotoAndStop(Timeline.IDLE);
            }
            else
            {
               GF.removeAllChild(mc["holder"]);
               this.onShowAds();
            }
         }
         catch(e:Error)
         {
            Out.error(this,"hideAds :: e >> " + e);
            if(mc)
            {
               mc.gotoAndStop(Timeline.IDLE);
            }
         }
      }
      
      private function gotoAdURL(evt:MouseEvent) : void
      {
         var link:String = null;
         Out.debug(this,"gotoAdURL");
         try
         {
            link = evt.currentTarget.adData.link;
            link = link.replace("[app_type]",AppData.type);
            link = link.replace("[sns_id]",FBUser.uid);
            Central.main.gotoURL(link,"_blank");
         }
         catch(e:Error)
         {
            Out.error(this,"gotoAdURL :: e >> " + e);
         }
         this.hideAds(null);
      }
      
      public function onInfo() : void
      {
         var mc:MovieClip = this["info"];
         if(this.infoMessage != null)
         {
            mc["msgTxt"].text = this.infoMessage;
            this.infoMessage = null;
         }
         else
         {
            mc.gotoAndStop(Timeline.IDLE);
         }
      }
      
      public function readyMissionComplete() : void
      {
         var hash:String = null;
         var seqHash:String = null;
         var typeStr:String = null;
         var key:String = null;
         var done:Boolean = false;
         var record:Object = null;
         var mc:MovieClip = this["missionComplete"];
         mc.stop();
         var session_key:String = Central.main.account.getAccountSessionKey();
         this.reward = {"status":"0"};
         Central.main.showAmfLoading();
         if(this.missionData.id == "msn2" && AppData.type == AppData.FB)
         {
            done = false;
            record = Central.main.getMainChar().getData(DBCharacterData.INVENTORY)[InventoryData.TYPE_MISSION];
            for(key in record)
            {
               if(key == "msn2")
               {
                  done = true;
                  break;
               }
            }
            if(done)
            {
               Central.main.hideAmfLoading();
               mc.play();
            }
            else
            {
               hash = session_key + String("1") + this.missionData.id + "" + "";
               seqHash = Central.main.updateSequence();
               Central.main.amfClient.service("FriendReward.getFriendReward",[session_key,"1",this.missionData.id,"","",Central.main.getHash(String(hash)),seqHash],this.onFriendReward);
            }
         }
         else if(Boolean(this.missionData.special && this.missionData.level >= 5 && this.missionData.premium != true && this.missionData.daily != true) && Boolean(this.missionData.event != true) && AppData.type == AppData.FB)
         {
            hash = session_key + "2" + this.missionData.id + "" + "";
            seqHash = Central.main.updateSequence();
            Central.main.amfClient.service("FriendReward.getFriendReward",[session_key,"2",this.missionData.id,"","",Central.main.getHash(String(hash)),seqHash],this.onFriendReward);
         }
         else
         {
            Central.main.hideAmfLoading();
            mc.play();
         }
      }
      
      private function onFriendReward(response:Object) : void
      {
         var mc:MovieClip = this["missionComplete"];
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            this.reward = response;
         }
         Central.main.hideAmfLoading();
         mc.play();
      }
      
      public function onshowmissiontitle() : void
      {
         var mc:MovieClip = this["missionComplete"];
         mc["lbl_success_title"].text = Central.main.langLib.titleTxt(TitleData.MISSIONSUCCESS) + "!";
      }
      
      public function onMissionComplete() : void
      {
         var i:uint = 0;
         var emptyMc:MovieClip = null;
         var xp:int = 0;
         var goldBonus:int = 0;
         var doublexpgoldTime:int = 0;
         var chkHash:String = null;
         var dispalyP1:String = null;
         var dispalyP2:String = null;
         var dispalyP3:String = null;
         var sjeArr:Array = null;
         var tmpEffect:Object = null;
         var mainCharWeapon:Object = null;
         var mainCharBackItem:Object = null;
         var tmpEffectB:Object = null;
         var level:int = 0;
         var mc:MovieClip = this["missionComplete"];
         mc.stop();
         mc["feedBase"].visible = false;
         mc["iconHolder"].visible = false;
         mc["feedTitleTxt"].visible = false;
         mc["feedCaptionTxt"].visible = false;
         mc["skipBtn"].visible = false;
         mc["shareBtn"].visible = false;
         mc["feedStar"].visible = false;
         mc["okBtn"].visible = false;
         mc["forumBanner"].visible = false;
         this.feedP1 = "";
         this.feedP2 = "";
         this.feedP3 = "";
         if(int(this.reward.status) > 0)
         {
            chkHash = Central.main.getHash(String(String(this.reward.status) + String(this.reward.reward_type) + String(this.reward.reward_amount) + String(this.reward.reward_id) + String(this.reward.wallfeed_id)));
            if(chkHash == this.reward.hash_str)
            {
               switch(this.reward.reward_id)
               {
                  case "1050":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_FIRST_SP,this.reward.wallfeed_id);
                     break;
                  case "1060":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_SP_XP,this.reward.wallfeed_id,this.reward.reward_amount);
                     break;
                  case "1070":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_SP_GOLD,this.reward.wallfeed_id,this.reward.reward_amount);
                     break;
                  case "1080":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_SP_TOKEN,this.reward.wallfeed_id,this.reward.reward_amount);
                     break;
                  case "1090":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_SP_CLOTHING,this.reward.wallfeed_id);
                     break;
                  case "1100":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_SP_WEAPON,this.reward.wallfeed_id);
                     break;
                  case "1110":
                     Central.sns.publishShareFeed(SNSData.FEED_FR_SP_BACKITEM,this.reward.wallfeed_id);
               }
            }
            else
            {
               Central.main.onError("120","");
            }
         }
         if(Boolean(this.missionData.special) && Boolean(AppData.type == AppData.FB) && !this.missionData.event)
         {
            this.feedP1 = this.missionData.name;
            mc["feedBase"].visible = true;
            mc["iconHolder"].visible = true;
            mc["feedTitleTxt"].visible = true;
            mc["feedCaptionTxt"].visible = true;
            mc["skipBtn"].visible = true;
            mc["shareBtn"].visible = true;
            mc["feedStar"].visible = true;
            emptyMc = new MovieClip();
            mc["iconHolder"].addChild(emptyMc);
            emptyMc.scaleX = 0.7;
            emptyMc.scaleY = 0.7;
            switch(this.missionData.id)
            {
               case "msn0":
                  break;
               case "msn153":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.FeedDataText(SNSData.FEED_MISSION_MEMORY_GAME).confirmmsg;
                  break;
               case "msn154":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.FeedDataText(SNSData.FEED_MISSION_MEMORY_GAME).confirmmsg;
                  break;
               case "msn155":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.FeedDataText(SNSData.FEED_MISSION_MEMORY_GAME).confirmmsg;
                  break;
               case "msn156":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.FeedDataText(SNSData.FEED_MISSION_MEMORY_GAME).confirmmsg;
                  break;
               case "msn132":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.get(572);
                  break;
               case "msn133":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.get(573);
                  break;
               case "msn134":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.get(574);
                  break;
               case "msn135":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.get(575);
                  break;
               case "msn136":
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.get(576);
                  break;
               default:
                  Central.main.proc.loadIcon("wf_15",emptyMc,"wf_15",null);
                  mc["feedTitleTxt"].htmlText = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
                  mc["feedCaptionTxt"].htmlText = Central.main.langLib.get(390);
            }
            Central.main.initButton(mc["shareBtn"],this.shareMessage,ButtonData.SHARE);
            Central.main.initButton(mc["skipBtn"],this.hideMissionComplete,ButtonData.EMPTY);
            mc["okBtn"].visible = false;
         }
         else if(Boolean(this.missionData.event) && Boolean(AppData.type == AppData.FB) && (Data.EXAM_CHUNIN_ARR.indexOf(this.missionData.id) >= 0 || Data.EXAM_JOUNIN_ARR.indexOf(this.missionData.id) >= 0 || Data.EXAM_SPECIAL_JOUNIN_ARR.indexOf(this.missionData.id) >= 0 || Data.EXAM_SPECIAL_JOUNIN_ARR_EASY.indexOf(this.missionData.id) >= 0))
         {
            dispalyP1 = "";
            dispalyP2 = "";
            dispalyP3 = "";
            sjeArr = Central.main.langLib.get(1439);
            emptyMc = new MovieClip();
            emptyMc.scaleX = 0.7;
            emptyMc.scaleY = 0.7;
            switch(this.missionData.id)
            {
               case "msn132":
                  dispalyP2 = Central.main.langLib.get(572);
                  break;
               case "msn133":
                  dispalyP2 = Central.main.langLib.get(573);
                  break;
               case "msn134":
                  dispalyP2 = Central.main.langLib.get(574);
                  break;
               case "msn135":
                  dispalyP2 = Central.main.langLib.get(575);
                  break;
               case "msn136":
                  dispalyP2 = Central.main.langLib.get(576);
                  break;
               case "msn200":
               case "msn226":
                  dispalyP2 = String(sjeArr[0]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[0]).replace("[playername]","");
                  break;
               case "msn205":
               case "msn227":
                  dispalyP2 = String(sjeArr[1]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[1]).replace("[playername]","");
                  break;
               case "msn202":
               case "msn228":
                  dispalyP2 = String(sjeArr[2]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[2]).replace("[playername]","");
                  break;
               case "msn206":
               case "msn229":
                  dispalyP2 = String(sjeArr[3]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[3]).replace("[playername]","");
                  break;
               case "msn203":
               case "msn230":
                  dispalyP2 = String(sjeArr[4]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[4]).replace("[playername]","");
                  break;
               case "msn207":
               case "msn231":
                  dispalyP2 = String(sjeArr[5]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[5]).replace("[playername]","");
                  break;
               case "msn204":
               case "msn232":
                  dispalyP2 = String(sjeArr[6]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[6]).replace("[playername]","");
                  break;
               case "msn208":
               case "msn233":
                  dispalyP2 = String(sjeArr[7]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[7]).replace("[playername]","");
                  break;
               case "msn201":
               case "msn234":
                  dispalyP2 = String(sjeArr[8]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[8]).replace("[playername]","");
                  break;
               case "msn209":
               case "msn235":
                  dispalyP2 = String(sjeArr[9]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[9]).replace("[playername]","");
                  break;
               case "msn210":
               case "msn236":
                  dispalyP2 = String(sjeArr[10]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[10]).replace("[playername]","");
                  break;
               case "msn211":
               case "msn237":
                  dispalyP2 = String(sjeArr[11]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[11]).replace("[playername]","");
                  break;
               case "msn212":
               case "msn238":
                  dispalyP2 = String(sjeArr[12]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[12]).replace("[playername]","");
                  break;
               case "msn247":
                  dispalyP2 = String(sjeArr[13]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[13]).replace("[playername]","");
                  break;
               case "msn248":
                  dispalyP2 = String(sjeArr[14]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[14]).replace("[playername]","");
                  break;
               case "msn249":
                  dispalyP2 = String(sjeArr[15]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[15]).replace("[playername]","");
                  break;
               case "msn250":
                  dispalyP2 = String(sjeArr[16]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[16]).replace("[playername]","");
                  break;
               case "msn251":
                  dispalyP2 = String(sjeArr[17]).replace("[playername]",Central.main.getMainChar().getCharacterName());
                  this.feedP2 = String(sjeArr[17]).replace("[playername]","");
            }
            if(Data.EXAM_CHUNIN_ARR.indexOf(this.missionData.id) >= 0)
            {
               dispalyP1 = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
               this.feedP1 = this.missionData.name;
               dispalyP2 = Central.main.langLib.get(390);
               dispalyP3 = "wf_15";
            }
            if(Data.EXAM_JOUNIN_ARR.indexOf(this.missionData.id) >= 0)
            {
               dispalyP1 = Central.main.langLib.titleTxt(TitleData.SHARETOFRIEND);
               this.feedP1 = this.missionData.name;
               dispalyP3 = "wf_15";
            }
            if(Data.EXAM_SPECIAL_JOUNIN_ARR.indexOf(this.missionData.id) >= 0 || Data.EXAM_SPECIAL_JOUNIN_ARR_EASY.indexOf(this.missionData.id) >= 0)
            {
               dispalyP1 = String(Central.main.langLib.get(1438)).replace("[playername]",Central.main.getMainChar().getCharacterName());
               this.feedP1 = String(Central.main.langLib.get(1438)).replace("[playername]","");
               dispalyP3 = "wf_77";
               this.feedP3 = "wf_77";
            }
            Central.main.proc.loadIcon(dispalyP3,emptyMc,dispalyP3,null);
            mc["feedTitleTxt"].htmlText = dispalyP1;
            mc["feedCaptionTxt"].htmlText = dispalyP2;
            mc["iconHolder"].addChild(emptyMc);
            mc["okBtn"].visible = false;
            mc["forumBanner"].visible = false;
            mc["feedBase"].visible = true;
            mc["iconHolder"].visible = true;
            mc["feedTitleTxt"].visible = true;
            mc["feedCaptionTxt"].visible = true;
            mc["feedStar"].visible = true;
            mc["shareBtn"].visible = true;
            mc["skipBtn"].visible = true;
            Central.main.initButton(mc["shareBtn"],this.shareMessage,ButtonData.SHARE);
            Central.main.initButton(mc["skipBtn"],this.hideMissionComplete,ButtonData.EMPTY);
         }
         else
         {
            mc["okBtn"].visible = true;
            mc["okBtn"].addEventListener(MouseEvent.CLICK,this.hideMissionComplete);
            mc["forumBanner"].visible = true;
            mc["feedBase"].visible = false;
            mc["iconHolder"].visible = false;
            mc["feedTitleTxt"].visible = false;
            mc["feedCaptionTxt"].visible = false;
            mc["skipBtn"].visible = false;
            mc["shareBtn"].visible = false;
            mc["feedStar"].visible = false;
         }
         if(this.missionData.id == "msn59")
         {
            Central.sns.publishRankup(2);
         }
         if(this.missionData.id == "msn59")
         {
            Central.main.loadPopupPanel("Popup_Password_2014","ninjasaga.linkage.AccRegNotice");
         }
         mc["nameTxt"].text = this.missionData.name;
         var xpBonus:int = 0;
         var baseMissionGold:int = int(this.missionData.gold);
         var tp:int = 0;
         var sp:int = 0;
         if(Central.main.Features.FEATURE_DOUBLE_GOLD)
         {
            baseMissionGold *= 2;
         }
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) >= RankData.CHUNIN)
         {
            xp = Formula.calcXpPenalty(Central.main.getMainChar().getLevel() - int(this.missionData.level),this.missionData.xp);
         }
         else
         {
            xp = int(this.missionData.xp);
         }
         if(Central.main.extraData.emblem_xp_bonus_times > 0 && this.missionData.grade != "S")
         {
            xpBonus += xp * Central.main.emblem_xp_bonus_amount;
            Central.main.emblem_xp_bonus_amount = 0;
         }
         if(Central.main.Features.FEATURE_DOUBLE_XP)
         {
            switch(this.missionData.id)
            {
               case "msn0":
               case "msn46":
               case "msn54":
               case "msn105":
               case "msn106":
               case "msn107":
                  break;
               default:
                  xpBonus += xp;
            }
         }
         if(Central.main.getMainChar().getWeapon())
         {
            mainCharWeapon = Central.main.WEAPON_DATA.find(Central.main.getMainChar().getWeapon());
            if(mainCharWeapon)
            {
               for each(tmpEffect in mainCharWeapon.effect)
               {
                  switch(tmpEffect.type)
                  {
                     case "xp_bouns":
                        xpBonus += tmpEffect.amount;
                        break;
                     case "gold_bouns":
                        goldBonus += tmpEffect.amount;
                  }
               }
            }
         }
         var tpMultiplierBonus:Number = 1;
         if(Central.main.getMainChar().getBackItem())
         {
            mainCharBackItem = Central.main.BACK_ITEM_DATA.find(Central.main.getMainChar().getBackItem());
            if(mainCharBackItem)
            {
               for each(tmpEffectB in mainCharBackItem.effect)
               {
                  switch(tmpEffectB.type)
                  {
                     case "xp_bouns":
                        xpBonus += tmpEffectB.amount;
                        break;
                     case "gold_bouns":
                        goldBonus += tmpEffectB.amount;
                        break;
                     case "tp_double":
                        tpMultiplierBonus = 2;
                        break;
                     case "gold_bonus_percent":
                        goldBonus += int(baseMissionGold * tmpEffectB.amount / 100);
                        break;
                     case "xp_bonus_percent":
                        xpBonus += int(xp * tmpEffectB.amount / 100);
                        break;
                     case "xp_double":
                        level = int(Central.main.getMainChar().getLevel());
                        switch(Central.main.getMainChar().getBackItem())
                        {
                           case "back459":
                              if(level >= 1 && level <= 10)
                              {
                                 xpBonus += xp;
                              }
                              break;
                           case "back460":
                              if(level >= 11 && level <= 20)
                              {
                                 xpBonus += xp;
                              }
                              break;
                           case "back461":
                              if(level >= 1 && level <= 20)
                              {
                                 xpBonus += xp;
                              }
                              break;
                           default:
                              xpBonus += xp;
                              Out.debug(this,"xpBonus6" + xpBonus);
                        }
                  }
               }
            }
         }
         mc["doubleXPMc"].visible = false;
         if(Data.GRADE_A_MISSION_ARR.indexOf(this.missionData.id) >= 0 || Data.GRADE_B_MISSION_ARR.indexOf(this.missionData.id) >= 0 || Data.GRADE_C_MISSION_ARR.indexOf(this.missionData.id) >= 0)
         {
            if(Central.main.isDoubleXP() > 0)
            {
               xpBonus += xp;
            }
         }
         if(this.missionData.grade == "S")
         {
            xpBonus = 0;
            goldBonus = 0;
         }
         doublexpgoldTime = Central.main.doublexpTime - (getTimer() / 1000 - Central.main.doublexpLastUpdateTime);
         if(doublexpgoldTime > 0)
         {
            xpBonus = xp;
            goldBonus = baseMissionGold;
         }
         mc["xpTxt"].text = String(xp + xpBonus);
         mc["goldTxt"].text = String(baseMissionGold + goldBonus);
         tp = this.missionData.tp * tpMultiplierBonus;
         sp = int(this.missionData.sp);
         if(tp == 0)
         {
            mc["tpTxt"].text = "-";
         }
         else if(tp > 0)
         {
            mc["tpTxt"].text = String(tp);
         }
         if(sp == 0)
         {
            mc["sp"].visible = false;
         }
         else
         {
            mc["tp"].visible = false;
            mc["tpTxt"].text = String(sp);
         }
         var mainMc:MovieClip = Central.main.getMainMc();
         if(Central.main.getMainChar().getLevel() <= 2)
         {
            mainMc["mapMc"]["btnMission"]["missionBtn1"].visible = false;
            mainMc["mapMc"]["btnMission"]["missionBtn2"].visible = true;
         }
         else
         {
            mainMc["mapMc"]["btnMission"]["missionBtn1"].visible = true;
            mainMc["mapMc"]["btnMission"]["missionBtn2"].visible = false;
         }
      }
      
      private function shareMessage(evt:MouseEvent = null) : void
      {
         switch(this.missionData.id)
         {
            case "msn0":
               Central.sns.publishFeed(SNSData.FEED_GENIN,Central.main.getMainChar().getCharacterName());
               break;
            case "msn132":
               Central.sns.publishFeed(SNSData.FEED_JOUNIN_EXAM_PART_1,this.feedP1,this.feedP2,this.feedP3);
               break;
            case "msn133":
               Central.sns.publishFeed(SNSData.FEED_JOUNIN_EXAM_PART_2,this.feedP1,this.feedP2,this.feedP3);
               break;
            case "msn134":
               Central.sns.publishFeed(SNSData.FEED_JOUNIN_EXAM_PART_3,this.feedP1,this.feedP2,this.feedP3);
               break;
            case "msn135":
               Central.sns.publishFeed(SNSData.FEED_JOUNIN_EXAM_PART_4,this.feedP1,this.feedP2,this.feedP3);
               break;
            case "msn136":
               Central.sns.publishFeed(SNSData.FEED_JOUNIN_EXAM_PART_5,this.feedP1,this.feedP2,this.feedP3);
               break;
            case "msn153":
               Central.sns.publishFeed(SNSData.FEED_MISSION_SPEED,this.missionData.name);
               break;
            case "msn154":
               Central.sns.publishFeed(SNSData.FEED_MISSION_TREASURE_BOX,this.missionData.name);
               break;
            case "msn155":
               Central.sns.publishFeed(SNSData.FEED_MISSION_PHOTO_HUNT,this.missionData.name);
               break;
            case "msn156":
               Central.sns.publishFeed(SNSData.FEED_MISSION_MEMORY_GAME,this.missionData.name);
               break;
            default:
               if(this.missionData.id)
               {
                  if(Data.EXAM_SPECIAL_JOUNIN_ARR.indexOf(this.missionData.id) >= 0 || Data.EXAM_SPECIAL_JOUNIN_ARR_EASY.indexOf(this.missionData.id) >= 0)
                  {
                     Central.sns.publishFeed(SNSData.FEED_SPECIAL_JOUNIN_EXAM,this.feedP1,this.feedP2,this.feedP3);
                  }
                  else
                  {
                     Central.sns.publishFeed(SNSData.FEED_SPECIAL_MISSION,this.feedP1,this.feedP2,this.feedP3);
                  }
               }
         }
         this.hideMissionComplete(evt);
      }
      
      public function onShowNews() : void
      {
         var holder:MovieClip = null;
         var _newsId:int = 0;
         var loadGraphic:Boolean = false;
         var mc:MovieClip = this["newsMc"];
         mc["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideNews);
         mc["lbl_news_title"].text = Central.main.langLib.titleTxt(TitleData.NEWS);
         if(AppData.type == AppData.RR)
         {
            mc["newsTxt"].htmlText = String(this.news).replace("[playername]",Central.main.getMainChar().getData(DBCharacterData.NAME));
         }
         else
         {
            mc["newsTxt"].htmlText = "";
            mc["graphicMc"].visible = false;
            GF.removeAllChild(mc["graphicMc"]["adsholder"]);
            if(Central.main.ShowMainAlertMessage != "")
            {
               mc["newsTxt"].htmlText = String(this.news).replace("[playername]",Central.main.getMainChar().getData(DBCharacterData.NAME));
               Central.main.ShowMainAlertMessage = "";
            }
            else
            {
               holder = Central.main.getLib("LoadingMc");
               _newsId = 0;
               loadGraphic = false;
               if(Central.main.newsId > -1)
               {
                  if(Central.main.newsArr.length > 0)
                  {
                     if(Central.main.newsArr[Central.main.newsId] != null)
                     {
                        _newsId = int(Central.main.newsId);
                        loadGraphic = true;
                     }
                  }
               }
               else if(Central.main.isGraphic)
               {
                  if(Central.main.newsArr.length > 0)
                  {
                     _newsId = NumberUtil.randomInt(0,Central.main.newsArr.length - 1);
                     loadGraphic = true;
                  }
               }
               Out.debug(this,"news loading :: main.newsId >> " + Central.main.newsId + " :: _newsId >> " + _newsId + " :: loadGraphic >> " + loadGraphic);
               loadGraphic = false;
               if(loadGraphic)
               {
                  mc["graphicMc"].visible = true;
                  GF.removeAllChild(mc["graphicMc"]["adsholder"]);
                  mc["graphicMc"]["adsholder"].addChild(holder);
                  Central.main.proc.loadAd(Central.main.newsArr[_newsId],holder,Central.main.newsArr[_newsId]);
                  loadGraphic = false;
               }
               else
               {
                  mc["newsTxt"].htmlText = String(this.news).replace("[playername]",Central.main.getMainChar().getData(DBCharacterData.NAME));
               }
            }
         }
      }
      
      public function onShowTutorial() : void
      {
         var mc:MovieClip = this["tutorial"];
         mc["newsTxt"].text = String(Central.main.tutorialArr[this.tutorialStep]).replace("[playername]",Central.main.getMainChar().getData(DBCharacterData.NAME));
         mc["pageTxt"].text = String(int(this.tutorialStep + 1) + "/" + Central.main.tutorialArr.length);
         Central.main.initButton(mc["nextBtn"],this.nextTutorial,ButtonData.NEXT);
         Central.main.initButton(mc["skipBtn"],this.skipTutorial,ButtonData.SKIP);
      }
      
      public function onUpgradeAccount(mc:MovieClip) : void
      {
         var arr_phrase:Array;
         var arrAllContent:Array;
         var i:int = 0;
         this.stop();
         arr_phrase = [];
         arrAllContent = Central.main.langLib.get(1455);
         mc["backBtn"].addEventListener(MouseEvent.CLICK,this.hideUpgradeAccount);
         Central.main.initButton(mc["getNowBtn"],this.upgradePremiuim,ButtonData.GETNOW);
         if(AppData.type == AppData.RR)
         {
            mc["goBtn"].visible = false;
         }
         else
         {
            Central.main.initButton(mc["goBtn"],function():*
            {
               Central.main.gotoURL("http://www.ninjasaga.com/ninja-emblem/comparsion.php","_blank");
            },ButtonData.AND_MORE);
         }
         mc["lbl_ninjaemblem_title"].text = Central.main.langLib.titleTxt(TitleData.NINJAEMBLEM);
         for(i = 1; i <= 9; i++)
         {
            mc["mc" + i].visible = false;
         }
         if(this.upgradeMessage)
         {
            mc["contentTxt"].text = this.upgradeMessage;
            this.upgradeMessage = null;
         }
         else
         {
            mc["contentTxt"].text = Central.main.langLib.get(1447);
            this.upgradeMessage = null;
         }
         if(this.which_panel)
         {
            switch(this.which_panel)
            {
               case "Shop":
                  mc["iconMc"].gotoAndStop("weapon");
                  arr_phrase = new Array(arrAllContent[0],arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[5],arrAllContent[6],arrAllContent[9],arrAllContent[10]);
                  break;
               case "Talent":
                  mc["iconMc"].gotoAndStop("talent");
                  arr_phrase = new Array(arrAllContent[0],arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[5],arrAllContent[6],arrAllContent[8],arrAllContent[9],arrAllContent[10]);
                  break;
               case "Pet":
                  mc["iconMc"].gotoAndStop("pet");
                  arr_phrase = new Array(arrAllContent[0],arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[6],arrAllContent[8],arrAllContent[9],arrAllContent[10]);
                  break;
               case "Academy":
                  mc["iconMc"].gotoAndStop("skill");
                  arr_phrase = new Array(arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[5],arrAllContent[6],arrAllContent[8],arrAllContent[9],arrAllContent[10]);
                  break;
               case "Profile":
                  mc["iconMc"].gotoAndStop("profile");
                  arr_phrase = new Array(arrAllContent[0],arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[5],arrAllContent[6],arrAllContent[8],arrAllContent[10]);
                  break;
               case "CreateChar":
                  mc["iconMc"].gotoAndStop("profile");
                  arr_phrase = new Array(arrAllContent[0],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[5],arrAllContent[6],arrAllContent[8],arrAllContent[9],arrAllContent[10]);
                  break;
               case "ResetSkill":
                  mc["iconMc"].gotoAndStop("reset_skill");
                  arr_phrase = new Array(arrAllContent[0],arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[5],arrAllContent[6],arrAllContent[8],arrAllContent[10]);
            }
         }
         else
         {
            mc["iconMc"].gotoAndStop("weapon");
            arr_phrase = new Array(arrAllContent[0],arrAllContent[1],arrAllContent[2],arrAllContent[3],arrAllContent[4],arrAllContent[5],arrAllContent[6],arrAllContent[9],arrAllContent[10]);
         }
         for(i = 0; i < arr_phrase.length; i++)
         {
            mc["mc" + (i + 1)].visible = true;
            mc["mc" + (i + 1)]["lbl_ninjaemblem_desc"].text = arr_phrase[i];
         }
      }
      
      public function onShowLevelUpFinish() : void
      {
         var tempPetArr:Array = null;
         var mc:MovieClip = this["levelupMc"];
         mc["okBtn"].addEventListener(MouseEvent.CLICK,this.hideLevelUp);
         Central.sns.publishLevelupFeed();
         mc["lbl_nextlevel"].text = Central.main.langLib.titleTxt(TitleData.NEXTLEVEL) + ":";
         try
         {
            if(Central.main.getMainChar().getLevel() == 20)
            {
               tempPetArr = [];
               tempPetArr = Central.main.getMainChar().pets;
               if(tempPetArr.length > 0)
               {
                  Central.main.tracking.generalTrack("Level20WithPet","1","LevelUp");
               }
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACK_PET :: " + err.message);
         }
      }
      
      public function onTokenEmblemSelection() : void
      {
         var mainTitle:* = undefined;
         var tokenTitle:* = undefined;
         var tokenContent:* = undefined;
         var emblemTitle:* = undefined;
         var emblemContent:String = null;
         var tokenRequired:int = 0;
         var hairObj:Object = null;
         var mc:MovieClip = this["tokenEmblemMc"];
         mc.stop();
         mc["backBtn"].addEventListener(MouseEvent.CLICK,this.hideTokenEmblemSelection);
         switch(this.tokenEmblemType)
         {
            case TokenData.TYPE_RESET_AP:
               tokenRequired = int(TokenData.TOKEN_FOR_RESET_AP);
               tokenContent = Central.main.langLib.get(335);
               emblemContent = Central.main.langLib.get(337);
               Central.main.initButton(mc["payTokenBtn"],this.onPayToken,ButtonData.RESET_TOKEN_EMBLEM);
               break;
            case TokenData.TYPE_RECUSTOMIZATION:
               tokenRequired = int(TokenData.TOKEN_FOR_RECUSTOMIZATION);
               tokenContent = Central.main.langLib.get(342);
               emblemContent = Central.main.langLib.get(907);
               Central.main.initButton(mc["payTokenBtn"],this.onPayToken,ButtonData.CHANGE_TOKEN_EMBLEM_COLOR);
               break;
            case TokenData.TYPE_INSTANT_TRAINING:
               tokenRequired = int(TokenData.TOKEN_FOR_INSTANT_TRAINING);
               tokenContent = Central.main.langLib.get(340);
               emblemContent = Central.main.langLib.get(341);
               Central.main.initButton(mc["payTokenBtn"],this.onPayToken,ButtonData.LEARN_TOKEN_EMBLEM);
               break;
            case TokenData.TYPE_BUY_HAIR:
               hairObj = Central.main.HAIR_DATA.find(this.buyHairId);
               tokenRequired = int(hairObj.token);
               tokenContent = Central.main.langLib.get(908);
               emblemContent = Central.main.langLib.get(909);
               Central.main.initButton(mc["payTokenBtn"],this.onPayToken,ButtonData.CHANGE_TOKEN_EMBLEM_HAIR);
         }
         mc["titleTxt"].text = Central.main.langLib.get(334);
         mc["lbl_require"].text = Central.main.langLib.titleTxt(TitleData.REQUIRE);
         mc["contentTxt"].text = tokenContent;
         mc["tokenTxt"].text = String(tokenRequired);
         mc["emblemTxt"].text = emblemContent;
         mc["lbl_youhave"].text = Central.main.langLib.get(911);
         mc["acBalanceTxt"].text = String(Account.getAccountBalance());
         Central.main.initButton(mc["getEmblemBtn"],this.upgradePremiuim,ButtonData.GETNOW_TOKEN_EMBLEM);
         if(Account.getAccountBalance() >= tokenRequired)
         {
            mc["tokenWarningTxt"].text = "";
         }
         else
         {
            this.disableButton(mc["payTokenBtn"],this.onPayToken,null);
            mc["payTokenBtn"].removeEventListener(MouseEvent.CLICK,this.onPayToken);
            mc["payTokenBtn"].filters = [this.saturationFilter];
            mc["payTokenBtn"].enabled = false;
            mc["tokenWarningTxt"].text = Central.main.langLib.get(910);
         }
      }
      
      private function disableButton(btn:*, fn:Function, txt:String = null) : void
      {
         btn.stop();
         btn["clickMask"].buttonMode = false;
         btn.gotoAndStop(1);
         if(btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OUT,function(e:MouseEvent):*
            {
               e.currentTarget.gotoAndStop(1);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OUT,function(e:MouseEvent):*
         {
            e.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OVER,function(e:MouseEvent):*
            {
               e.currentTarget.gotoAndStop(2);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OVER,function(e:MouseEvent):*
         {
            e.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.removeEventListener(MouseEvent.CLICK,fn);
         }
         if(txt != null)
         {
            btn["txt"].text = Central.main.langLib.btnTxt(txt);
         }
      }
      
      private function skipTutorial(evt:MouseEvent) : void
      {
         this.endTutorial();
      }
      
      private function nextTutorial(evt:MouseEvent) : void
      {
         ++this.tutorialStep;
         this["tutorial"]["pageTxt"].text = String(int(this.tutorialStep + 1) + "/" + Central.main.tutorialArr.length);
         if(this.tutorialStep >= Central.main.tutorialArr.length)
         {
            this.endTutorial();
         }
         else
         {
            this["tutorial"]["newsTxt"].text = String(Central.main.tutorialArr[this.tutorialStep]).replace("[playername]",Central.main.getMainChar().getData(DBCharacterData.NAME));
            Central.main.highlightMap(this.tutorialStep + 1);
         }
      }
      
      private function endTutorial() : void
      {
         Central.main.tutorialArr = null;
         Central.main.highlightMap(0);
         this["tutorial"].gotoAndStop(Timeline.IDLE);
         var mainMc:MovieClip = Central.main.getMainMc();
         mainMc["mapMc"]["btnMission"]["missionBtn1"].visible = false;
         mainMc["mapMc"]["btnMission"]["missionBtn2"].visible = true;
         Central.main.updateMapSideBtn();
         mainMc["rouletteHolder"].visible = true;
      }
      
      private function hideNews(evt:MouseEvent) : void
      {
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"Close_NEWS");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         this["newsMc"].gotoAndStop(Timeline.IDLE);
         Central.main.proc.streamStartEvents();
      }
      
      private function upgradePremiuim(evt:MouseEvent = null) : void
      {
         if(evt != null)
         {
            if(MovieClip(evt.currentTarget).name == "getNowBtn")
            {
               Central.main.tracking.trackClick(Central.main.tracking.TRACK_EMBLEM_PAGE,Central.main.tracking.TRACK_GO);
            }
         }
         Central.main.gotoPaymentGateway();
      }
      
      public function onshowLevelUptitle() : void
      {
         var mc:MovieClip = this["levelupMc"];
         mc["lbl_levelup_title"].text = Central.main.langLib.titleTxt(TitleData.LEVELUP) + "!";
      }
      
      public function showLevelUpText(type:String) : void
      {
         var mc:MovieClip = this["levelupMc"];
         var mainChar:* = Central.main.getMainChar();
         switch(type)
         {
            case "lv":
               mc[type + "Txt"].text = mainChar.getLevel();
               break;
            case "hp":
               mc[type + "Txt"].text = mainChar.maxHP;
               break;
            case "cp":
               mc[type + "Txt"].text = mainChar.maxCP;
               break;
            case "agi":
               mc[type + "Txt"].text = mainChar.agility;
               break;
            case "xp":
               mc[type + "Txt"].text = Formula.getXpByLv(mainChar.getLevel() + 1) - Formula.getXpByLv(mainChar.getLevel());
         }
      }
      
      private function onPayToken(evt:MouseEvent) : void
      {
         switch(this.tokenEmblemType)
         {
            case TokenData.TYPE_RESET_AP:
               Central.token.getInstance().resetAP();
               break;
            case TokenData.TYPE_RECUSTOMIZATION:
               Central.token.getInstance().recustomization();
               break;
            case TokenData.TYPE_INSTANT_TRAINING:
               Central.token.getInstance().instantTrain();
               break;
            case TokenData.TYPE_BUY_HAIR:
               Central.token.getInstance().buyHair(this.buyHairId);
         }
         this.hideTokenEmblemSelection();
      }
      
      public function showMailbox(evt:MouseEvent = null) : void
      {
         Central.main.mapMenu["mailboxBtn"].gotoAndStop(1);
         Central.main.proc.newMail = false;
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("MailService.getMail",[Account.getAccountSessionKey()],this.procMailData);
      }
      
      private function hideMailbox(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["mailboxMc"];
         Central.main.updateMapSideBtn();
         mc.gotoAndStop(Timeline.IDLE);
      }
      
      private function gotoMailList(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["mailboxMc"];
         mc.gotoAndStop("mail_list");
      }
      
      private function procMailData(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            this.mailData = response.result as Array;
            this.serverTime = response.now_time;
            if(this.mailData == null)
            {
               Central.main.showInfo(Central.main.langLib.get(344));
               Central.main.currMail = 0;
               this.hideMailbox();
            }
            else
            {
               Central.main.currMail = this.mailData.length;
               this.gotoMailList();
            }
            this.connectingAmf = false;
         }
      }
      
      public function onMailList() : void
      {
         var mc:MovieClip = this["mailboxMc"];
         mc.stop();
         mc["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideMailbox);
         var listMc:MovieClip = mc["listMc"];
         listMc["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changeMailPage);
         listMc["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changeMailPage);
         mc["lbl_mailBox_title"].text = Central.main.langLib.titleTxt(TitleData.MAILBOX);
         mc["lbl_mailBox_desc"].text = Central.main.langLib.get(1858)[0];
         this.updateMailList();
      }
      
      private function updateMailList() : void
      {
         var i:uint = 0;
         var seq:uint = 0;
         var mailMc:MovieClip = null;
         var mc:MovieClip = this["mailboxMc"];
         mc.stop();
         var listMc:MovieClip = mc["listMc"];
         var dispPerPage:uint = 4;
         this.mailTotalPage = Math.ceil(this.mailData.length / dispPerPage);
         var finalItemNumber:int = this.mailPage * dispPerPage;
         if(this.mailData.length < finalItemNumber)
         {
            finalItemNumber = int(this.mailData.length);
         }
         for(i = 0; i < dispPerPage; i++)
         {
            mailMc = listMc["mail_" + String(i + 1)];
            mailMc.visible = false;
         }
         for(i = (this.mailPage - 1) * dispPerPage; i < finalItemNumber; i++)
         {
            mailMc = listMc["mail_" + String(seq + 1)];
            seq++;
            if(this.mailData[i])
            {
               mailMc.mailData = this.mailData[i];
               mailMc.visible = true;
               mailMc["titleTxt"].text = this.mailData[i].title;
               mailMc["senderTxt"].text = this.mailData[i].sender_name;
               mailMc["dateTxt"].text = this.mailData[i].date;
               mailMc.addEventListener(MouseEvent.CLICK,this.openMail);
               mailMc.buttonMode = true;
            }
         }
         listMc["pageTxt"].text = this.mailPage + " / " + this.mailTotalPage;
      }
      
      private function changeMailPage(evt:MouseEvent) : void
      {
         switch(evt.currentTarget.name)
         {
            case "prevPageBtn":
               --this.mailPage;
               if(this.mailPage <= 0)
               {
                  this.mailPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.mailPage;
               if(this.mailPage > this.mailTotalPage)
               {
                  this.mailPage = this.mailTotalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateMailList();
      }
      
      private function openMail(evt:MouseEvent) : void
      {
         this.selectedMail = evt.currentTarget.mailData;
         var mc:MovieClip = this["mailboxMc"];
         mc.gotoAndStop("mail_content");
      }
      
      public function onMailContent() : void
      {
         var mc:MovieClip = this["mailboxMc"];
         mc.stop();
         var contentMc:MovieClip = mc["contentMc"];
         Central.main.initButton(contentMc["backBtn"],this.gotoMailList,"");
         contentMc["titleTxt"].text = this.selectedMail.title;
         contentMc["senderTxt"].text = this.selectedMail.sender_name;
         contentMc["dateTxt"].text = this.selectedMail.date;
         contentMc["bodyTxt"].htmlText = this.selectedMail.body;
         if(contentMc["bodyTxt"].maxScrollV == 1)
         {
            contentMc["scrollBar"].visible = false;
         }
         else
         {
            contentMc["scrollBar"].visible = true;
         }
         Central.main.initButton(contentMc["deleteBtn"],this.deleteMail,ButtonData.DELETE);
         var mailType:int = int(this.selectedMail.type);
         switch(mailType)
         {
            case 1:
               contentMc["actionHolder"].gotoAndPlay("clan_invite");
               break;
            case 2:
               contentMc["actionHolder"].gotoAndPlay("clan_reward");
               break;
            case 3:
               contentMc["actionHolder"].gotoAndPlay("claim_skill");
               break;
            case 4:
               contentMc["actionHolder"].gotoAndPlay("claim_clothing");
               break;
            case 5:
               contentMc["actionHolder"].gotoAndPlay("claim_weapon");
               break;
            case 6:
               contentMc["actionHolder"].gotoAndPlay("claim_magatama");
               break;
            case 7:
               contentMc["actionHolder"].gotoAndPlay("claim_weapon");
               break;
            case 8:
               contentMc["actionHolder"].gotoAndPlay("claim_weapon");
               break;
            case 9:
               contentMc["actionHolder"].gotoAndPlay("claim_rewards");
               break;
            case 10:
               contentMc["actionHolder"].gotoAndPlay("clan_invite");
         }
      }
      
      public function checkMailData() : Boolean
      {
         var EXPIRE_TIME:int = 259200;
         var tmpArr:Array = this.selectedMail.date.split("-");
         var tmpDate:Date = new Date(int(tmpArr[0]),int(tmpArr[1]) - 1,int(tmpArr[2]));
         if(tmpDate.getTime() / 1000 + EXPIRE_TIME < this.serverTime)
         {
            return false;
         }
         return true;
      }
      
      public function initMailAction() : void
      {
         var displayMc:MovieClip = null;
         var skillId:String = null;
         var skillData:Object = null;
         var clothingId:String = null;
         var clothingData:Object = null;
         var clothingSetData:Object = null;
         var weaponId:String = null;
         var weaponData:Object = null;
         var mgtLevel:int = 0;
         var backItemId:String = null;
         var backItemData:Object = null;
         var itemId:String = null;
         var itemData:Object = null;
         var rewards:Array = null;
         var skillIcon:MovieClip = null;
         var mgtDisplay:MovieClip = null;
         var tooltip:String = null;
         var i:int = 0;
         var j:int = 0;
         var tmpArr:Array = null;
         var contentMc:MovieClip = this["mailboxMc"]["contentMc"];
         var mailType:int = int(this.selectedMail.type);
         Out.debug(this,"initMailAction :: mailType >> " + mailType);
         switch(mailType)
         {
            case 1:
               contentMc["actionHolder"]["btn_acceptinvite"].visible = this.checkMailData();
               Central.main.initButton(contentMc["actionHolder"]["btn_acceptinvite"],this.acceptClanInvite,ButtonData.ACCEPTINVITE);
               break;
            case 2:
               Central.main.initButton(contentMc["actionHolder"]["clanRewardBtn"],this.showClanReward,ButtonData.CLAIMREWARD);
               break;
            case 3:
               skillId = "skill" + this.selectedMail.type_data;
               skillData = Central.main.SKILL_DATA[skillId];
               if(skillData)
               {
                  skillIcon = Central.main.getLib(skillData.swfName);
                  contentMc["actionHolder"]["iconHolder"].addChild(skillIcon);
                  contentMc["actionHolder"]["iconHolder"].addEventListener(MouseEvent.CLICK,this.claimSkill);
                  contentMc["actionHolder"]["iconHolder"].buttonMode = true;
               }
               break;
            case 4:
               clothingId = "set" + this.selectedMail.type_data;
               clothingData = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               clothingSetData = clothingData[clothingId];
               if(clothingSetData)
               {
                  displayMc = Central.main.getLib("LoadingMc");
                  Item.getClothIcon(clothingId,displayMc);
                  contentMc["actionHolder"]["clothingIconHolder"].addChild(displayMc);
                  contentMc["actionHolder"].addEventListener(MouseEvent.CLICK,this.claimClothing);
                  contentMc["actionHolder"]["clothingIconHolder"].buttonMode = true;
               }
               break;
            case 5:
               weaponId = "wpn" + this.selectedMail.type_data;
               weaponData = Central.main.WEAPON_DATA.find(weaponId);
               if(weaponData)
               {
                  displayMc = Central.main.getLib("LoadingMc");
                  Item.getWeaponIcon(weaponId,displayMc);
                  contentMc["actionHolder"]["iconHolder"].addChild(displayMc);
                  contentMc["actionHolder"].addEventListener(MouseEvent.CLICK,this.claimWeapon);
                  contentMc["actionHolder"]["iconHolder"].buttonMode = true;
               }
               else
               {
                  Out.error(this,"initMailAction :: weapon data not found");
               }
               break;
            case 6:
               mgtLevel = int(this.selectedMail.type_data);
               Out.debug(this,"initMailAction :: mgtLevel >> " + mgtLevel);
               if(mgtLevel > 0)
               {
                  mgtDisplay = Central.main.getLib("MGT_" + String(mgtLevel));
                  mgtDisplay.width = 65;
                  mgtDisplay.height = 65;
                  Out.debug(this,"initMailAction :: mgtDisplay >> " + mgtDisplay);
                  contentMc["actionHolder"]["iconHolder"].addChild(mgtDisplay);
                  contentMc["actionHolder"].addEventListener(MouseEvent.CLICK,this.claimMagatama);
                  contentMc["actionHolder"]["iconHolder"].buttonMode = true;
               }
               break;
            case 7:
               backItemId = "back" + this.selectedMail.type_data;
               backItemData = Central.main.BACK_ITEM_DATA.find(backItemId);
               if(backItemData)
               {
                  displayMc = Central.main.getLib("LoadingMc");
                  Item.getBackItemIcon(backItemId,displayMc);
                  contentMc["actionHolder"]["iconHolder"].addChild(displayMc);
                  contentMc["actionHolder"].addEventListener(MouseEvent.CLICK,this.claimBackItem);
                  contentMc["actionHolder"]["iconHolder"].buttonMode = true;
               }
               else
               {
                  Out.error(this,"initMailAction :: back item data not found");
               }
               break;
            case 8:
               itemId = "item" + this.selectedMail.type_data;
               itemData = Central.main.ITEM_DATA.find(itemId);
               if(itemData)
               {
                  displayMc = Central.main.getLib("LoadingMc");
                  Item.getItemIcon(String(itemData.id),displayMc);
                  tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,itemData.id);
                  contentMc["actionHolder"]["iconHolder"].addChild(displayMc);
                  contentMc["actionHolder"].addEventListener(MouseEvent.CLICK,this.claimMail);
                  contentMc["actionHolder"]["iconHolder"].buttonMode = true;
                  Central.main.showDynamicTooltip(displayMc,String("<font size=\'16\'>" + tooltip + "</font>"));
               }
               else
               {
                  Out.error(this,"initMailAction :: back item data not found");
               }
               break;
            case 9:
               i = 0;
               while(contentMc["actionHolder"]["rewardIcon_" + i])
               {
                  contentMc["actionHolder"]["rewardIcon_" + i].visible = false;
                  i++;
               }
               rewards = this.selectedMail.type_data.split(",");
               for(j = 0; j < rewards.length; j++)
               {
                  contentMc["actionHolder"]["rewardIcon_" + j].visible = true;
                  tmpArr = rewards[j].split("_");
                  Central.main.showIconData(contentMc["actionHolder"]["rewardIcon_" + j],tmpArr[0],tmpArr[1] ? tmpArr[1] : "1");
                  contentMc["actionHolder"]["rewardIcon_" + j].buttonMode = true;
                  contentMc["actionHolder"]["rewardIcon_" + j].addEventListener(MouseEvent.CLICK,this.claimRewards);
               }
               break;
            case 10:
               contentMc["actionHolder"]["btn_acceptinvite"].visible = this.checkMailData();
               Central.main.initButton(contentMc["actionHolder"]["btn_acceptinvite"],this.acceptCrewInvite,ButtonData.ACCEPTINVITE);
         }
      }
      
      private function claimRewards(evt:MouseEvent) : void
      {
         trace(Central.main.toolkit.checkInventoryByArray(this.selectedMail.type_data.split(",")));
         if(!Central.main.toolkit.checkInventoryByArray(this.selectedMail.type_data.split(",")))
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "空間不足!" : "Inventory Full!");
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("MailService.claimRewards",[Central.main.account.getAccountSessionKey(),Central.main.getHash(this.selectedMail.id + this.selectedMail.type),this.selectedMail.id],this.claimRewardsResponse);
      }
      
      private function claimRewardsResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            Central.main.showInfo(AppData.lang == AppData.ZH ? "取得獎勵" : "Get Reward");
            this.connectingAmf = false;
            this.clearMail();
         }
      }
      
      private function claimMail(evt:MouseEvent) : void
      {
         if(Account.getAccountType() == Account.PREMIUM)
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length >= Data.INV_SPACE_PREMIUM)
            {
               Central.main.showOk(Central.main.langLib.get(1575)[11],new Function());
               return;
            }
         }
         else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length >= Data.INV_SPACE_FREE)
         {
            Central.main.showOk(Central.main.langLib.get(1575)[12],new Function());
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = "";
         Central.main.amfClient.service("MailService.claimMail",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.claimMailResponse);
      }
      
      private function claimMailResponse(response:Object) : void
      {
         var i:int = 0;
         var itemArr:Array = null;
         var itemId:String = null;
         var itemData:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            itemArr = response.item;
            if(itemArr)
            {
               for(i = 0; i < itemArr.length; i++)
               {
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,"item" + itemArr[i]);
                  itemId = "item" + itemArr[i];
                  itemData = Central.main.ITEM_DATA.find(itemId);
                  if(itemData)
                  {
                     Central.main.showInfo(Central.main.langLib.get(55) + " " + itemData.name);
                  }
               }
            }
            this.clearMail();
         }
      }
      
      private function claimMagatama(evt:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "6");
         Central.main.amfClient.service("MailService.claimMagatama",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.claimMagatamaResponse);
      }
      
      private function claimMagatamaResponse(response:Object) : void
      {
         var mgtLevel:int = 0;
         var RewardText:* = undefined;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            mgtLevel = int(response.magatama_level);
            Central.main.getMainChar().addMagatama(mgtLevel);
            RewardText = "lv" + String(mgtLevel) + " " + Central.main.langLib.titleTxt(TitleData.MAGATAMA);
            Central.main.showInfo(String(Central.main.langLib.get(556)).replace("[valreward]",RewardText));
            this.clearMail();
         }
      }
      
      private function claimWeapon(evt:MouseEvent) : void
      {
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
         {
            Central.main.showOk(Central.main.langLib.get(1575)[8],new Function());
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "5");
         Central.main.amfClient.service("MailService.claimWeapon",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.claimWeaponResponse);
      }
      
      private function claimWeaponResponse(response:Object) : void
      {
         var weaponId:String = null;
         var weaponData:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            weaponId = "wpn" + response.weapon_id;
            weaponData = Central.main.WEAPON_DATA.find(weaponId);
            Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,weaponId);
            Central.main.showInfo(Central.main.langLib.get(55) + " " + weaponData.name);
            this.clearMail();
         }
      }
      
      private function claimClothing(evt:MouseEvent) : void
      {
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 >= Data.INV_SPACE_BODYSET)
         {
            Central.main.showOk(Central.main.langLib.get(1575)[9],new Function());
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "4");
         Central.main.amfClient.service("MailService.claimClothing",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.claimClothingResponse);
      }
      
      private function claimClothingResponse(response:Object) : void
      {
         var clothingId:String = null;
         var clothingData:Object = null;
         var clothingSetData:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            clothingId = "set" + response.clothing_id;
            clothingData = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
            clothingSetData = clothingData[clothingId];
            Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,clothingId);
            Central.main.showInfo(Central.main.langLib.get(55) + " " + clothingSetData.name);
            this.clearMail();
         }
      }
      
      private function claimSkill(evt:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "3");
         Central.main.amfClient.service("MailService.claimSkill",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.claimSkillResponse);
      }
      
      private function claimSkillResponse(response:Object) : void
      {
         var skillId:String = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            skillId = "skill" + response.skill_id;
            Central.main.getMainChar().addNewSkill(skillId,this.clearMail);
         }
      }
      
      private function claimBackItem(evt:MouseEvent) : void
      {
         if(Central.main.getMainChar().getBackItem() != "")
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 >= Data.INV_SPACE_BACKITEM)
            {
               Central.main.showOk(Central.main.langLib.get(1575)[10],new Function());
               return;
            }
         }
         else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length >= Data.INV_SPACE_BACKITEM)
         {
            Central.main.showOk(Central.main.langLib.get(1575)[10],new Function());
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "7");
         Central.main.amfClient.service("MailService.claimBackItem",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.claimBackItemResponse);
      }
      
      private function claimBackItemResponse(response:Object) : void
      {
         var backItemId:String = null;
         var backItemData:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            backItemId = "back" + response.back_item_id;
            backItemData = Central.main.BACK_ITEM_DATA.find(backItemId);
            Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,backItemId);
            Central.main.showInfo(Central.main.langLib.get(55) + " " + backItemData.name);
            this.clearMail();
         }
      }
      
      private function clearMail() : void
      {
         var i:uint = 0;
         for(i = 0; i < this.mailData.length; i++)
         {
            if(this.mailData[i].id == this.selectedMail.id)
            {
               this.mailData.splice(i,1);
               break;
            }
         }
         this.selectedMail = null;
         Central.main.currMail = this.mailData.length;
         if(this.mailData.length == 0)
         {
            this.hideMailbox();
         }
         else
         {
            this.gotoMailList();
         }
      }
      
      private function showClanReward(e:MouseEvent) : void
      {
         this.hideMailbox();
         Central.panel.getInstance().show("clan_rewardv2");
      }
      
      private function acceptClanInvite(evt:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "1");
         Central.main.amfClient.service("ClanManagement.acceptClanInvite",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.acceptClanInviteResponse);
      }
      
      private function acceptCrewInvite(evt:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id) + "10");
         Central.main.amfClient.service("CrewManagement.acceptCrewInvite",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.acceptClanInviteResponse);
      }
      
      private function acceptClanInviteResponse(response:Object) : void
      {
         var result:int = 0;
         var clanData:Object = null;
         var i:uint = 0;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            result = int(response.result);
            if(result == 0)
            {
               clanData = response.clan_data as Object;
               for(i = 0; i < this.mailData.length; i++)
               {
                  if(this.mailData[i].id == this.selectedMail.id)
                  {
                     this.mailData.splice(i,1);
                     break;
                  }
               }
               this.selectedMail = null;
               Central.main.currMail = this.mailData.length;
               if(this.mailData.length == 0)
               {
                  this.hideMailbox();
               }
               else
               {
                  this.gotoMailList();
               }
            }
            if(result == 1)
            {
               Central.main.showInfo(Central.main.langLib.get(290));
            }
            if(result == 2)
            {
               Central.main.showInfo(Central.main.langLib.get(346));
            }
            if(result == 3)
            {
               Central.main.showInfo(Central.main.langLib.get(1792)[15]);
            }
         }
      }
      
      private function deleteMail(evt:MouseEvent) : void
      {
         Central.main.showConfirmation(Central.main.langLib.get(284),this.confirmDeleteMail,new Function());
      }
      
      private function confirmDeleteMail() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var signature:String = Central.main.getHash(String(this.selectedMail.id));
         Central.main.amfClient.service("MailService.deleteMail",[Central.main.account.getAccountSessionKey(),signature,this.selectedMail.id],this.deleteMailResponse);
      }
      
      private function deleteMailResponse(response:Object) : void
      {
         var i:uint = 0;
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            for(i = 0; i < this.mailData.length; i++)
            {
               if(this.mailData[i].id == this.selectedMail.id)
               {
                  this.mailData.splice(i,1);
                  break;
               }
            }
            this.selectedMail = null;
            Central.main.showInfo(Central.main.langLib.get(315));
            Central.main.currMail = this.mailData.length;
            if(this.mailData.length == 0)
            {
               this.hideMailbox();
            }
            else
            {
               this.gotoMailList();
            }
         }
      }
      
      public function showAchievement() : void
      {
         this["achievementMc"].show();
      }
      
      public function showBonusReward(rewardItems:Array) : void
      {
         this["bonusRewardMc"].rewardItems = rewardItems;
         this["bonusRewardMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideBonusReward(evt:MouseEvent) : void
      {
         if(this.missionData.id == "msn0" && Boolean(Central.main.isNewAccount))
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CREATE_CHAR,"CLICK_BONUS","Step11");
            Central.main.amfClient.service("Tracking.tutTracking",[Central.main.account.getAccountSessionKey(),"STEP11"],this.trackingResponse);
         }
         Central.main.updateMenu();
         this["bonusRewardMc"].gotoAndPlay("exit");
      }
      
      public function onShowBonusReward() : void
      {
         var t_xp:* = undefined;
         var t_percent:* = undefined;
         var t_gold:* = undefined;
         var t_tp:uint = 0;
         var i:int = 0;
         var iconMc2:MovieClip = null;
         var item:String = null;
         var displayMc:MovieClip = null;
         var itemData:Object = null;
         var tooltip:String = null;
         var iconMc:MovieClip = null;
         var mc:MovieClip = this["bonusRewardMc"];
         var j:int = 0;
         mc.stop();
         mc["panel"]["okBtn"].addEventListener(MouseEvent.CLICK,this.hideBonusReward);
         var rewardItems:Array = mc.rewardItems;
         var iconWidth:int = 100;
         mc["panel"]["titleTxt"].text = Central.main.langLib.titleTxt(TitleData.BONUS);
         for(i = 0; i < rewardItems.length; i++)
         {
            item = rewardItems[i];
            displayMc = Central.main.getLib("LoadingMc");
            itemData = null;
            tooltip = null;
            if(item.indexOf("wpn") >= 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,item);
               itemData = Central.main.WEAPON_DATA.find(item);
               Item.getWeaponIcon(String(itemData.id),displayMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,itemData.id);
            }
            else if(item.indexOf("back") >= 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,item);
               itemData = Central.main.BACK_ITEM_DATA.find(item);
               Item.getBackItemIcon(String(itemData.id),displayMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,itemData.id);
            }
            else if(item.indexOf("set") >= 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,item);
               itemData = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY.find(item) : Central.main.BODY_SET_GIRL.find(item);
               Item.getClothIcon(String(itemData.id),displayMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,itemData.id);
            }
            else if(item.indexOf("acsy") >= 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_ACCESSORY,item);
               itemData = Central.main.ACCESSORY_DATA.find(item);
               Item.getAccessoryIcon(String(itemData.id),displayMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,itemData.id);
            }
            else if(item.indexOf("pet") >= 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_PET,item);
               itemData = Central.main.PET_DATA.find(item);
               Item.getPetIcon(String(itemData.id),displayMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_PET,itemData.id);
            }
            else if(item.indexOf("item_723") >= 0)
            {
               item = item.replace("item_","item");
               Central.main.getMainChar().addInventory(InventoryData.TYPE_MATERIAL,item);
               itemData = Central.main.MATERIAL_DATA.find(item);
               Item.getMaterialIcon(String(itemData.id),displayMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,itemData.id);
            }
            else if(item.indexOf("item") >= 0)
            {
               if(item.indexOf("item_") >= 0)
               {
                  item = item.replace("item_","item");
               }
               itemData = Central.main.ITEM_DATA.find(item);
               if(itemData != null)
               {
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,item);
                  Item.getItemIcon(String(itemData.id),displayMc);
                  tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,itemData.id);
               }
               if(itemData == null)
               {
                  itemData = Central.main.MATERIAL_DATA.find(item);
                  if(itemData != null)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_MATERIAL,item);
                     Item.getMaterialIcon(String(itemData.id),displayMc);
                     tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,itemData.id);
                  }
               }
               if(itemData == null)
               {
                  itemData = Central.main.CURRENCY_DATA.find(item);
                  if(itemData != null)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_CURRENCY,item);
                     Item.getCurrencyIcon(String(itemData.id),displayMc);
                     tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,itemData.id);
                  }
               }
            }
            else if(item.indexOf("skill") >= 0)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,item);
               itemData = Central.main.SKILL_DATA[item];
               iconMc = Central.main.getLib(itemData.swfName);
               iconMc.scaleX = 2;
               iconMc.scaleY = 2;
               iconMc.x = -50;
               iconMc.y = -100;
               displayMc.addChild(iconMc);
               tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,itemData.id);
            }
            else if(item.indexOf("badge") >= 0)
            {
               trace("Go into badge");
               iconMc2 = new MovieClip();
               iconMc2.width = iconWidth;
               iconMc2.height = iconWidth;
               iconMc2.x = 0 - iconMc2.width / 2;
               iconMc2.y = 0 - iconMc2.height;
               displayMc.addChild(iconMc2);
               if(Central.main.badgeRemain < 999)
               {
                  ++Central.main.badgeRemain;
               }
               tooltip = Central.main.langLib.get(1387)[19];
            }
            else if(item.indexOf("thanksGiving") >= 0)
            {
               iconMc2 = new MovieClip();
               iconMc2 = Central.main.getLib("feather");
               GF.removeAllChild(displayMc);
               displayMc.addChild(iconMc2);
               tooltip = Central.main.langLib.get(1616)[41];
            }
            else if(item.indexOf("xp") >= 0)
            {
               if(Central.main.getMainChar().getLevel() == RankData.GENIN_LEVEL_CAP && Central.main.getMainChar().getData(DBCharacterData.RANK) >= RankData.GENIN || Central.main.getMainChar().getLevel() == RankData.CHUNIN_LEVEL_CAP && Central.main.getMainChar().getData(DBCharacterData.RANK) >= RankData.CHUNIN || Central.main.getMainChar().getLevel() == RankData.JOUNIN_LEVEL_CAP && Central.main.getMainChar().getData(DBCharacterData.RANK) >= RankData.JOUNIN || Central.main.getMainChar().getLevel() == RankData.SPECIAL_JOUNIN_LEVEL_CAP && Central.main.getMainChar().getData(DBCharacterData.RANK) >= RankData.SPECIAL_JOUNIN || Central.main.getMainChar().getLevel() == RankData.TUTOR_LEVEL_CAP && Central.main.getMainChar().getData(DBCharacterData.RANK) >= RankData.TUTOR)
               {
                  continue;
               }
               iconMc2 = new MovieClip();
               iconMc2 = Central.main.getLib("XPIcon");
               t_xp = Formula.getXpByLv(Central.main.getMainChar().getLevel() + 1) - Formula.getXpByLv(Central.main.getMainChar().getLevel());
               t_percent = 0;
               iconMc2["txt"].text = t_percent + "%";
               t_xp = Math.round(t_xp * t_percent / 100);
               Central.main.getMainChar().updateXP(t_xp);
               GF.removeAllChild(displayMc);
               displayMc.addChild(iconMc2);
               tooltip = t_percent + "%" + Central.main.langLib.get(1616)[38];
            }
            else if(item.indexOf("gold") >= 0)
            {
               iconMc2 = new MovieClip();
               iconMc2 = Central.main.getLib("GoldIcon");
               t_gold = 0;
               iconMc2["txt"].text = t_gold;
               Central.main.getMainChar().updateGold(t_gold);
               GF.removeAllChild(displayMc);
               displayMc.addChild(iconMc2);
               tooltip = t_gold + Central.main.langLib.get(1616)[40];
            }
            else if(item.indexOf("tp") >= 0)
            {
               iconMc2 = new MovieClip();
               iconMc2 = Central.main.getLib("TPIcon");
               t_tp = 0;
               iconMc2["txt"].text = t_tp;
               Central.main.getMainChar().updateData(DBCharacterData.BLOODLINE,t_tp + int(Central.main.getMainChar().getData("character_bloodline")));
               GF.removeAllChild(displayMc);
               displayMc.addChild(iconMc2);
               tooltip = t_tp + Central.main.langLib.get(1616)[39];
            }
            else if(item.indexOf("consumable") >= 0)
            {
               GF.removeAllChild(displayMc);
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length >= Data.INV_SPACE_PREMIUM)
                  {
                     continue;
                  }
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,"item49");
                  displayMc = Central.main.getLib(Data.TEXT_ITEM_MC_NAME);
                  Item.getItemIcon("item49",displayMc);
                  tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,"item49");
               }
               else
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length >= Data.INV_SPACE_FREE)
                  {
                     continue;
                  }
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,"item49");
                  displayMc = Central.main.getLib(Data.TEXT_ITEM_MC_NAME);
                  Item.getItemIcon("item49",displayMc);
                  tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,"item49");
               }
            }
            mc["panel"]["displayHolder_" + (j + 1)].addChild(displayMc);
            j++;
            Central.main.showDynamicTooltip(displayMc,String("<font size=\'16\'>" + tooltip + "</font>"));
         }
      }
      
      public function show2ndAnnDailyLogin() : void
      {
         this["AnnDailyLoginMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hide2ndAnnDailyLogin(evt:MouseEvent) : void
      {
         this["AnnDailyLoginMC"].gotoAndPlay("exit");
         if(evt.currentTarget.name == "btnOk")
         {
            Central.panel.getInstance().show("2nd_ann_luckydraw");
         }
      }
      
      public function onShow2ndAnnDailyLogin(mc:MovieClip) : void
      {
         var langLibArr:Array = Central.main.langLib.get(1394);
         var panelMC:MovieClip = mc["panelMC"];
         panelMC["titleTxt"].text = langLibArr[42];
         panelMC["displayTxt"].text = langLibArr[66];
         Central.main.showDynamicTooltip(panelMC["iconMC1"],String("<font size=\'16\'>" + langLibArr[44] + "</font>"));
         panelMC["btnClose"].addEventListener(MouseEvent.CLICK,this.hide2ndAnnDailyLogin);
         Central.main.initButton(panelMC["btnOk"],this.hide2ndAnnDailyLogin,ButtonData.OK);
      }
      
      public function showInviteFrdDailyLogin(_inviteAccepted:int) : void
      {
         this.invite_accepted = _inviteAccepted;
         this.veteran_return_fd_accepted = 0;
         this["InviteFrdDailyLoginMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function showVeteranReturnDailyLogin(_veteranReturnFKAccepted:int) : void
      {
         this.veteran_return_fd_accepted = _veteranReturnFKAccepted;
         this.invite_accepted = 0;
         this["InviteFrdDailyLoginMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideInviteFrdDailyLogin(evt:MouseEvent) : void
      {
         Central.main.proc.streamStartEvents();
         this["InviteFrdDailyLoginMC"].gotoAndPlay("exit");
      }
      
      public function onShowInviteFrdDailyLogin(mc:MovieClip) : void
      {
         var langLibArr:Array = Central.main.langLib.get(1591);
         var panelMC:MovieClip = mc["panelMC"];
         panelMC["titleTxt"].text = langLibArr[0];
         if(this.veteran_return_fd_accepted > 0)
         {
            panelMC["titleTxt"].text = langLibArr[3];
         }
         panelMC["displayTxt"].text = langLibArr[1];
         if(this.veteran_return_fd_accepted > 0)
         {
            panelMC["displayTxt"].text = langLibArr[4];
         }
         panelMC["rewardTxt"].text = langLibArr[2];
         if(this.veteran_return_fd_accepted > 0)
         {
            panelMC["reward"]["goldTxt"].text = this.veteran_return_fd_accepted;
         }
         else if(this.invite_accepted > 0)
         {
            panelMC["reward"]["goldTxt"].text = this.invite_accepted;
         }
         Central.main.initButton(panelMC["btnOk"],this.hideInviteFrdDailyLogin,ButtonData.OK);
      }
      
      public function showHalloweenTutorial() : void
      {
         this["halloweenTutorialMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideHalloweenTutorial(evt:MouseEvent) : void
      {
         this["halloweenTutorialMC"].gotoAndPlay("exit");
      }
      
      public function onShowHalloweenTutorial(mc:MovieClip) : void
      {
         var langLibArr:Array = Central.main.langLib.get(1600);
         var panelMC:MovieClip = mc["panelMC"];
         panelMC["title1"].text = langLibArr[3];
         panelMC["title2"].text = langLibArr[4];
         panelMC["title3"].text = langLibArr[5];
         panelMC["dec1"].text = langLibArr[6];
         panelMC["dec2"].text = langLibArr[7];
         panelMC["dec3"].text = langLibArr[8];
         panelMC["dec4"].text = langLibArr[9];
         panelMC["btnClose"].addEventListener(MouseEvent.CLICK,this.hideHalloweenTutorial);
      }
      
      public function mcToPopup(mc:MovieClip, id:String, afterMovieClip:String = null, index:int = 0) : *
      {
         var i:int = 0;
         this[id] = mc;
         if(afterMovieClip)
         {
            for(i = 0; i < this.numChildren; i++)
            {
               if(this.getChildAt(i).name == afterMovieClip)
               {
                  this.addChildAt(mc,i);
                  break;
               }
            }
         }
         else
         {
            this.addChildAt(mc,index);
         }
         if(!mc || !mc.parent)
         {
            Out.error(this,"mcToPopup :: Error ");
         }
      }
      
      public function showRewardAlert(userData:Object, titleTxt:String, callBack:Function) : void
      {
         this["rewardalert"].show(userData,titleTxt,callBack);
      }
      
      public function loadCPMStarAds() : void
      {
         var adsItem:Item = Item.getItem("cpmstar_ads");
         var adsMC:MovieClip = adsItem.getAsset("ninjasaga.linkage.LoadCPMStarAd");
         GF.removeAllChild(this["cpmHolder"]);
         this["cpmHolder"].addChild(adsMC);
         adsMC.show("Type_300_250",43723,true);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
   }
}

