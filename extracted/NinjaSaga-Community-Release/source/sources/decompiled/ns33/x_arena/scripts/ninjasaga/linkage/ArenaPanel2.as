package ninjasaga.linkage
{
   import com.dynamicflash.util.Base64;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import fl.containers.UILoader;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.AsyncErrorEvent;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.ProgressEvent;
   import flash.events.TextEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import flash.text.TextFormat;
   import flash.ui.Keyboard;
   import flash.utils.ByteArray;
   import flash.utils.Timer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.PvPData;
   import ninjasaga.data.RankData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.dbclass.DBCharacter;
   
   [SWF(width="960", height="780", backgroundColor="#bfe3e8", frameRate="24")]
   public class ArenaPanel2 extends MovieClip
   {
      
      public static const ARENA_VERSION:String = "1";
      
      public var bgimage:MovieClip;
      
      public var doorleft:MovieClip;
      
      public var doorright:MovieClip;
      
      public var popUpJoinRoom:MovieClip;
      
      public var waitingRoomPanel:MovieClip;
      
      public var userInfoPanel:MovieClip;
      
      public var chooseWorldPanel:MovieClip;
      
      public var loading:MovieClip;
      
      public var mcRoomList:ArenaRoomListPopup;
      
      public var chatPlace:String;
      
      private var dimFilter:ColorMatrixFilter;
      
      private var roomId:String;
      
      private var target:*;
      
      private var targetId:String;
      
      private var clickQuickMatch:Boolean = false;
      
      private var clickTournament:Boolean = false;
      
      private var langArr:Array;
      
      private var backFormBattle:Boolean = false;
      
      private var showWaitingList:Boolean = false;
      
      private var connectTimeoutTimer:Timer;
      
      private var pvpServerList:Array;
      
      private var pvpSelectedIndex:int = 0;
      
      private var serverMessageTimer:Timer;
      
      private var serverMessageTimeOut:int = 10000;
      
      private var connectTimeOut:int = 60000;
      
      private var time:int = 0;
      
      private var swf:MovieClip;
      
      private var otherPvpPlayer:Object;
      
      private var waitingList:Array;
      
      private var setAlready:Array;
      
      private var otherPvpPlayerNum:int = 1;
      
      private var hostId:String;
      
      private var isShowWaiting:int = 0;
      
      private var readyToPushA:String;
      
      private var readyToPushB:String;
      
      private var nowPushId:int;
      
      private var selectMode:String;
      
      private var waitingSetPost:Boolean = false;
      
      private var setPostAlready:Boolean = true;
      
      private var loadingChar:int = 0;
      
      private var loadCharArr:Array;
      
      private var backUpTeamA:Object;
      
      private var backUpTeamB:Object;
      
      private var characterList:Array;
      
      private var finalTeamACharObj:Object;
      
      private var finalTeamBCharObj:Object;
      
      private var readyedPlayers:int;
      
      private var clickManal:Boolean = false;
      
      private var havePushBackFormAlreadySet:Boolean = false;
      
      private var waitingToLoadArr:Array;
      
      private var startLoading:Boolean = false;
      
      private var setUpWaitingListModifyPrivateRoom:Boolean = false;
      
      private var willKickByHostArr:Array;
      
      private var joinAlready:Boolean = false;
      
      private var confirmSetobj:Object;
      
      private var loadingMcShow:Boolean = false;
      
      private var roomPW:String = "";
      
      private var debugArr:Array;
      
      private var canConnectServer:Boolean = true;
      
      private var hostCloseAlready:Boolean = false;
      
      private var errorMode:Boolean = false;
      
      private var haveLog:Boolean = false;
      
      private var oneVsOne:Boolean = false;
      
      private var twoVsTwo:Boolean = false;
      
      private var threeVsThree:Boolean = false;
      
      private var openRoomAccept:Boolean = false;
      
      private var joinRoomAccept:Boolean = false;
      
      private var trackLobby:Boolean = true;
      
      internal var currentVersion:int = 2;
      
      internal var isTournamentEnable:Boolean = false;
      
      public var buyTicketNum:int = 0;
      
      internal var myRanking:int = 0;
      
      internal var pvpRankingList_currentPage:uint = 1;
      
      internal var pvpRankingList_totalPage:uint = 10;
      
      internal var advertisementUrlArr:Array;
      
      internal var adminMessage:String = "";
      
      private var openModeObj:Object;
      
      private var serverMessage:String = "";
      
      private var chooseRoomMessage:String = "";
      
      private var _pvpServerArg:Array;
      
      public function ArenaPanel2()
      {
         var targetScale:Number = NaN;
         addFrameScript(0,this.frame1,10,this.frame11,11,this.frame12,30,this.frame31,39,this.frame40,45,this.frame46,51,this.frame52,61,this.frame62,62,this.frame63,68,this.frame69);
         this.dimFilter = CreateFilter.getSaturationFilter(0);
         this.langArr = Central.main.langLib.get(1636);
         this.otherPvpPlayer = {};
         this.waitingList = [];
         this.setAlready = [];
         this.loadCharArr = [];
         this.backUpTeamA = {};
         this.backUpTeamB = {};
         this.characterList = [];
         this.finalTeamACharObj = {};
         this.finalTeamBCharObj = {};
         this.waitingToLoadArr = [];
         this.willKickByHostArr = [];
         this.confirmSetobj = {"confirm":false};
         this.debugArr = [];
         this.advertisementUrlArr = [];
         this.openModeObj = {};
         super();
         this.trackLobby = true;
         Central.main.socket.debug_arr = [];
         Central.main.pvpDebugTime = 0;
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            targetScale = 0.7;
            this.scaleY = targetScale;
            if(this.stage)
            {
               this.x -= 50;
               this.y = 0;
               if(this["bgimage"])
               {
                  this["bgimage"].scaleX = 1;
                  this["bgimage"].scaleY = 1 / targetScale;
                  this["bgimage"].x = 0;
                  this["bgimage"].y = 0;
               }
            }
            else
            {
               this.addEventListener(Event.ADDED_TO_STAGE,function(param1:Event):void
               {
                  removeEventListener(Event.ADDED_TO_STAGE,arguments.callee);
                  x = 0;
                  y = 0;
                  if(param1.currentTarget["bgimage"])
                  {
                     param1.currentTarget["bgimage"].scaleX = 1;
                     param1.currentTarget["bgimage"].scaleY = 1 / targetScale;
                     param1.currentTarget["bgimage"].x = 0;
                     param1.currentTarget["bgimage"].y = 0;
                  }
               });
            }
         }
         switch(AppData.type)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               this.oneVsOne = true;
               this.twoVsTwo = true;
               this.threeVsThree = false;
               this.openRoomAccept = true;
               this.joinRoomAccept = true;
               break;
            case AppData.YM:
               break;
            case AppData.RR:
               this.oneVsOne = false;
               this.twoVsTwo = false;
               this.threeVsThree = false;
               this.openRoomAccept = false;
               this.joinRoomAccept = false;
               break;
            default:
               this.oneVsOne = true;
               this.twoVsTwo = true;
               this.threeVsThree = true;
               this.openRoomAccept = true;
               this.joinRoomAccept = true;
         }
         this.openModeObj[1] = this.oneVsOne;
         this.openModeObj[2] = this.twoVsTwo;
         this.openModeObj[3] = this.threeVsThree;
         Central.battle.setBattleBg();
      }
      
      private function initButtonClick(param1:SimpleButton, param2:Function) : *
      {
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.addEventListener(MouseEvent.CLICK,param2);
         }
      }
      
      private function changePVPServer() : void
      {
         this.stop();
         Central.main.closePanel = true;
      }
      
      public function connectPVPServer() : void
      {
         this["loading"]["dateTxt"].text = String(Central.main.langLib.get(100));
         this.stop();
         Central.main.amfClient.service("SystemData.getPvpServerInit",[Account.getAccountSessionKey(),AppData.lang],this.setPvpServer);
      }
      
      public function setPvpServer(param1:Object = null) : void
      {
         Out.debug("setPvpServer","#1");
         if(param1 == null || param1.pvpstatus.status == null || param1.pvpstatus.status == false)
         {
            Central.main.pvpstatus = {};
            Central.main.pvpstatus = param1.pvpstatus;
            Central.main.checkPVPinvite();
            this.hide();
            return;
         }
         Out.debug("setPvpServer","#2");
         if(Central.main.arenaServerVersion != null && Central.main.arenaServerVersion != "" && Central.main.arenaServerVersion != ArenaPanel2.ARENA_VERSION)
         {
            Central.main.onError("100","Please clear your browser cache and reload the game to get the latest update.");
            return;
         }
         Central.main.socket.stx(param1.handoff_token);
         Central.main.socket.stn(param1.handoff_nonce);
         Central.main.socket.setVer(ArenaPanel2.ARENA_VERSION);
         Central.main.pvpTimeList = param1.time_list;
         Out.debug("setPvpServer","#3");
         this.oneVsOne = param1.pvpstatus.mode[0];
         Out.debug("setPvpServer","#4");
         this.twoVsTwo = param1.pvpstatus.mode[1];
         Out.debug("setPvpServer","#5");
         this.threeVsThree = param1.pvpstatus.mode[2];
         Out.debug("setPvpServer","#6");
         this.openModeObj[1] = this.oneVsOne;
         Out.debug("setPvpServer","#7");
         this.openModeObj[2] = this.twoVsTwo;
         Out.debug("setPvpServer","#8");
         this.openModeObj[3] = this.threeVsThree;
         Out.debug("setPvpServer","#9");
         this.debugArr = [];
         Out.debug("setPvpServer","#11");
         if(this.connectTimeoutTimer == null)
         {
            Out.debug("setPvpServer","#12");
            this.connectTimeoutTimer = new Timer(1000,this.connectTimeOut);
            Out.debug("setPvpServer","#13");
            this.connectTimeoutTimer.addEventListener(TimerEvent.TIMER,this.refreshGameTimer);
            Out.debug("setPvpServer","#14");
            this.connectTimeoutTimer.start();
            Out.debug("setPvpServer","#15");
         }
         Out.debug("setPvpServer","#16");
         this.pvpServerList = param1.pvp_server;
         if(Boolean(param1.server_select && this.pvpServerList != null) && Boolean(this.pvpServerList.length > 1) && Central.main.pvpChosenServerIndex < 0)
         {
            this.pvpShowServerSelect();
         }
         else
         {
            if(Central.main.pvpChosenServerIndex >= 0 && this.pvpServerList != null && Central.main.pvpChosenServerIndex < this.pvpServerList.length)
            {
               this.pvpSelectedIndex = Central.main.pvpChosenServerIndex;
            }
            this.pvpApplyServer(this.pvpServerList);
         }
         Out.debug("setPvpServer","#17");
         this.advertisementUrlArr = param1.ads;
         Out.debug("setPvpServer","#18");
         this.currentVersion = param1.pvp_layout;
         Out.debug("setPvpServer","#19");
         Central.battle.isCompletedDailyFirstBonus = param1.daily_first_bonus == 1;
         Out.debug("setPvpServer","#20");
         Out.debug(""," Central.battle.isCompletedDailyFirstBonus" + Central.battle.isCompletedDailyFirstBonus);
         Out.debug(""," result.daily_first_bonus" + param1.daily_first_bonus);
         Out.debug("","choose_room_message = " + param1.choose_room_message);
         Out.debug("setPvpServer","#21");
         this.chooseRoomMessage = param1.choose_room_message;
         Out.debug("setPvpServer","#22");
      }
      
      public function problemPlayerGetin() : void
      {
         this.errorMode = true;
      }
      
      public function refreshGameTimer(param1:TimerEvent) : void
      {
         ++Central.main.pvpDebugTime;
         this.time = Central.main.pvpDebugTime;
         if(this.time >= this.connectTimeOut / 1000)
         {
            this.debugArr.push(" timer > 60 >> ");
            this.runTimerFinish();
         }
      }
      
      public function runTimerFinish() : void
      {
         this.debugArr.push(" runTimerFinish >> ");
         Central.main.hideAmfLoading();
         this.canConnectServer = false;
         this.connectTimeoutTimer.stop();
         this.connectTimeoutTimer.removeEventListener(TimerEvent.TIMER,this.refreshGameTimer);
         this.connectTimeoutTimer = null;
         Central.main.showInfo(Central.main.langLib.get(212));
         Out.debug("runTimerFinish :: ","getHandShakeArr " + Central.main.socket.getHandShakeArr());
         this.timeOuthide();
      }
      
      public function onServerMessage(param1:String) : void
      {
         try
         {
            this.serverMessage = param1;
            if(this.serverMessage != "" || this.serverMessage != null)
            {
               if(Central.main.pvpPlayerStatus == "normal")
               {
                  this["userInfoPanel"]["serverMessage_mc"].gotoAndPlay("show");
               }
               else if(Central.main.pvpPlayerStatus == "waiting")
               {
                  this["waitingRoomPanel"]["serverMessage_mc"].gotoAndPlay("show");
               }
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function onShowServerMessage(param1:MovieClip) : void
      {
      }
      
      private function closeServerMessage(param1:TimerEvent) : void
      {
         this.serverMessageTimer.stop();
         this.serverMessageTimer = null;
         this["userInfoPanel"]["serverMessage_mc"].gotoAndPlay("leave");
      }
      
      public function startConnectPVPServer() : void
      {
         this.debugArr.push("connectPVPServer");
         if(this["loading"])
         {
            this["loading"]["dateTxt"].text = String(Central.main.langLib.get(100));
         }
         this.stop();
         if(Central.main.selectedPvpServer == null)
         {
            Central.main.firstInPvP = true;
            Central.main.selectServer(0);
            Central.main.connect();
         }
         else if(Central.main.closePanel == false)
         {
            if(Central.main.PvpBattleType == "quickMatch")
            {
               Central.main.pvpPlayerStatus = "normal";
               Central.main.PvpPlayerPlace = "lobby";
               this.gotoAndPlay("init");
               return;
            }
            if(Central.main.PvpBattleType == "tournament")
            {
               Central.main.pvpPlayerStatus = "normal";
               Central.main.PvpPlayerPlace = "lobby";
               this.gotoAndPlay("init");
               return;
            }
            if(Central.main.PvpBattleType == "private")
            {
               if(Central.main.pvpPlayerStatus == "custerDown")
               {
                  Central.main.pvpPlayerStatus = "normal";
                  Central.main.PvpPlayerPlace = "lobby";
                  this.gotoAndPlay("init");
                  return;
               }
               if(Central.main.pvpPlayerStatus == "kicked")
               {
                  Central.main.showInfo(this.langArr[28]);
                  this.kickBacnkInfo();
                  return;
               }
               Central.main.pvpPlayerStatus = "waiting";
               Central.main.PvpPlayerPlace = "private";
               this.gotoAndStop("privateRm");
               this.backFormBattle = true;
               return;
            }
         }
         else
         {
            Central.main.firstInPvP = true;
            Central.main.connect();
         }
      }
      
      private function pvpApplyServer(param1:Array) : void
      {
         var _loc2_:Object = null;
         if(param1 != null && this.pvpSelectedIndex > 0 && this.pvpSelectedIndex < param1.length)
         {
            _loc2_ = param1[this.pvpSelectedIndex];
            param1.splice(this.pvpSelectedIndex,1);
            param1.unshift(_loc2_);
         }
         this._pvpServerArg = param1;
         if(Central.skillProfiles != null && Central.skillProfiles["pvp"] != null)
         {
            Central.main.getMainChar().setSkillList((Central.skillProfiles["pvp"] as Array).concat());
         }
         Central.main.amfClient.service("CharacterDAO.applySkillProfile",[Central.main.account.getAccountSessionKey(),"pvp"],this.onPvpProfileApplied);
      }
      
      private function onPvpProfileApplied(param1:Object) : void
      {
         Central.main.validateAmfResponse(param1);
         Central.main.socket.setUpServer(this._pvpServerArg,Central.main.getMainChar().getData(DBCharacterData.ID),this.startConnectPVPServer);
      }
      
      public function pvpShowServerSelect() : void
      {
         var _loc1_:MovieClip = this["chooseWorldPanel"];
         if(_loc1_ == null)
         {
            this.pvpApplyServer(this.pvpServerList);
            return;
         }
         _loc1_.visible = true;
         if(_loc1_.parent == this)
         {
            this.setChildIndex(_loc1_,this.numChildren - 1);
         }
         _loc1_.gotoAndPlay(2);
      }
      
      public function pvpCloseServerToVillage(param1:MouseEvent = null) : void
      {
         this.onCloseChooseWorld();
         this.hide();
      }
      
      public function show() : void
      {
         if(Central.main.gameLockout)
         {
            return;
         }
         try
         {
            if(Central.main.ShowMainAlertMessage != "" && Central.main.isShowMainAlert == true)
            {
               Central.main.getMainMc()["popupMc"].showNews(Central.main.ShowMainAlertMessage);
               Central.main.isShowMainAlert = false;
            }
         }
         catch(err:Error)
         {
            Out.error(this,"MAINTENANCE MESSAGE :: " + err.getStackTrace());
         }
         Central.main.PvpOnArena = true;
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function versionControl() : void
      {
         Out.debug("","this.currentVersion = " + this.currentVersion);
         if(this.currentVersion != 0)
         {
            if(this.currentVersion == 1)
            {
               this["userInfoPanel"]["pvp_point_box"].visible = false;
               this["userInfoPanel"]["pvp_tournament_ticket_box"].visible = false;
               this["userInfoPanel"]["btnPanel"]["btnTournamentMc"].visible = false;
               this["userInfoPanel"]["buttonRankingList"].visible = true;
               this["userInfoPanel"]["pvpShopButton"].visible = true;
            }
            else if(this.currentVersion == 2)
            {
               this["userInfoPanel"]["pvp_point_box"].visible = false;
               this["userInfoPanel"]["pvp_tournament_ticket_box"].visible = false;
               this["userInfoPanel"]["btnPanel"]["btnTournamentMc"].visible = false;
               this["userInfoPanel"]["buttonRankingList"].visible = true;
            }
         }
      }
      
      private function onShowUserInfo() : void
      {
         this.setUpPanel();
         this.versionControl();
      }
      
      public function onShowInfoStop() : void
      {
         if(this.connectTimeoutTimer != null)
         {
            this.connectTimeoutTimer.stop();
            this.connectTimeoutTimer.removeEventListener(TimerEvent.TIMER,this.refreshGameTimer);
            this.connectTimeoutTimer = null;
         }
         if(this.trackLobby)
         {
            Central.main.tracking.trackBuildingSelect("Arena-LivePvP-Exact-Lobby");
            this.trackLobby = false;
         }
         Out.debug("onShowInfoStop :: ","getHandShakeArr " + Central.main.socket.getHandShakeArr());
         Central.main.PvpOnArena = true;
         this.stop();
         this.resetAll();
         var _loc1_:MovieClip = this["userInfoPanel"];
         if(!_loc1_["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         Central.main.socket.getUserCount();
         Central.main.PvpPlayerPost = "lobby";
         Central.main.PvpPlayerPlace = "lobby";
         Central.main.pvpPlayerStatus = "normal";
         this.setUpPanel();
         Central.main.PvphavePlayerDisconnect = false;
         this.chatPlace = "info";
         _loc1_["chatBoxMc"]["chatInputMc"].addEventListener(KeyboardEvent.KEY_UP,this.chatInputHandler);
         _loc1_["chatBoxMc"]["chatInputMc"].addEventListener(TextEvent.TEXT_INPUT,this.changecallback);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.font = "Arial";
         _loc2_.size = 14;
         _loc1_["chatBoxMc"]["chatDisplayMc"].setStyle("textFormat",_loc2_);
      }
      
      public function changecallback(param1:TextEvent) : void
      {
         if(param1.text.length != 1)
         {
            param1.preventDefault();
         }
      }
      
      public function getEmblem(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function setUpPanel() : void
      {
         Central.main.closePanel = false;
         this.setUpButtons();
         var _loc1_:MovieClip = this["userInfoPanel"];
         _loc1_["instructionBtn"].addEventListener(MouseEvent.CLICK,this.gotoInstruction);
         _loc1_["instructionBtn"].visible = false;
         _loc1_["timetableBtn"].addEventListener(MouseEvent.CLICK,this.gotoTimetable);
         Out.debug("","Central.main.enterPvpFromMap = " + Central.main.enterPvpFromMap);
         if(Central.main.enterPvpFromMap == true && this.advertisementUrlArr[0] != null)
         {
            _loc1_["popup_advertisement"].gotoAndStop("show");
            _loc1_["popup_advertisement"]["titleTxt"].text = this.langArr[55];
            Central.main.enterPvpFromMap = false;
         }
         _loc1_["buttonRoomList"].visible = true;
         Central.main.initButton(_loc1_["buttonRoomList"],this.onClickChangeWorld,String(Central.main.langLib.get(1799)[2]));
         var _loc2_:Object = Central.main.getMainChar().pvpRecord;
         var _loc3_:* = Central.main.getMainChar();
         _loc3_.playStand();
         _loc1_["charHolder"].addChild(_loc3_.getSwf());
         _loc1_["nameTxt"].text = Central.main.getMainChar().getDBChar().character_name;
         _loc1_["levelTxt"].text = Central.main.getMainChar().getDBChar().character_level;
         _loc1_["playedTxt"].text = _loc2_[PvPData.PLAY];
         _loc1_["winTxt"].text = _loc2_[PvPData.WIN];
         _loc1_["loseTxt"].text = _loc2_[PvPData.LOSE];
         _loc1_["disconnectTxt"].text = _loc2_[PvPData.DISCONNECT];
         _loc1_["winpectTxt"].text = String(Math.floor(_loc2_[PvPData.WIN] / _loc2_[PvPData.PLAY] * 100)) + "%";
         _loc1_["avgLvDiffTxt"].text = Number(_loc2_[PvPData.AVERAGE_LEVEL_DIFFERENCE]).toFixed(2);
         _loc1_["lbl_name"].text = Central.main.langLib.titleTxt(TitleData.NAME) + ":";
         _loc1_["lbl_lv"].text = Central.main.langLib.titleTxt(TitleData.LV) + ":";
         _loc1_["lbl_played"].text = Central.main.langLib.titleTxt(TitleData.PLAYED) + ":";
         _loc1_["lbl_win"].text = Central.main.langLib.titleTxt(TitleData.WIN) + ":";
         _loc1_["lbl_lose"].text = Central.main.langLib.titleTxt(TitleData.LOSE) + ":";
         _loc1_["lbl_disconnect"].text = Central.main.langLib.titleTxt(TitleData.DISCONNECT) + ":";
         _loc1_["lbl_win_percentage"].text = Central.main.langLib.titleTxt(TitleData.WINPERCENTAGE);
         _loc1_["lbl_avg_lv_diff"].text = Central.main.langLib.titleTxt(TitleData.AVGLVDIFF) + ":";
         _loc1_["lbl_account_type"].text = Central.main.langLib.titleTxt(TitleData.ACCOUNTTYPE);
         _loc1_["lbl_current_users"].text = Central.main.langLib.titleTxt(TitleData.CURRENTUSER) + ":";
         _loc1_["pvpTxt"].text = Central.main.langLib.get(1733)[0];
         _loc1_["pvp_currency_box"]["pvpCurrencyText"].text = String(_loc2_[PvPData.PVP_CURRENCY]);
         _loc1_["pvp_point_box"]["pvpPointText"].text = String(_loc2_[PvPData.PVP_POINT]);
         _loc1_["pvp_tournament_ticket_box"]["pvpTournamentTicket"].text = String(_loc2_[PvPData.PVP_TOURNAMENT_TICKET]);
         _loc1_["rankIcon"].gotoAndStop(Central.main.getMainChar().getData(DBCharacterData.RANK));
         _loc1_["popup_buy_ticket"].gotoAndStop("idle");
         Out.debug("","Central.battle.isCompletedDailyFirstBonus = " + Central.battle.isCompletedDailyFirstBonus);
         if(Central.battle.isCompletedDailyFirstBonus)
         {
            _loc1_["iconDailyFirstBonus"].gotoAndStop("completed");
            _loc1_["iconDailyFirstBonus"]["completedText"].text = AppData.lang == "zh" ? "完成" : "Completed";
         }
         else
         {
            _loc1_["iconDailyFirstBonus"].gotoAndStop("active");
         }
         _loc1_["iconDailyFirstBonus"]["title"].text = this.langArr[58];
         _loc1_["iconDailyFirstBonus"]["doubleText"].text = AppData.lang == "zh" ? "雙倍" : "Double";
         _loc1_["iconDailyFirstBonus"].visible = false;
      }
      
      public function onClickChangeWorld(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["mcRoomList"];
         Out.debug(this,"this=" + this + ", mcRoomList=" + _loc2_);
         _loc2_.gotoAndPlay("show");
         Central.main.socket.getRoomSummary();
      }
      
      public function onChooseWorld(param1:MovieClip) : void
      {
         param1.stop();
         param1["panelMc"]["lbl_select_server"].text = Central.main.langLib.titleTxt(TitleData.SELECTASERVER);
         param1["panelMc"]["btnClose"].addEventListener(MouseEvent.CLICK,this.pvpCloseServerToVillage);
         Central.main.initButton(param1["panelMc"]["serverBtn1"],this.onclickChooseServer,this.pvpServerList != null && this.pvpServerList.length > 0 ? this.pvpServerList[0].name : ButtonData.SERVER1);
         Central.main.initButton(param1["panelMc"]["serverBtn2"],this.onclickChooseServer,this.pvpServerList != null && this.pvpServerList.length > 1 ? this.pvpServerList[1].name : ButtonData.SERVER2);
      }
      
      public function onCloseChooseWorld(param1:MouseEvent = null) : void
      {
         this["chooseWorldPanel"].gotoAndPlay("exit");
      }
      
      public function onCommandChangeServer() : void
      {
         Central.main.pvpChosenServerIndex = -1;
         this.gotoAndPlay("close_door");
         Central.main.socket.changeServerStart = true;
         Central.main.socket.logout();
      }
      
      public function onclickChooseServer(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "serverBtn1":
               this.pvpSelectedIndex = 0;
               break;
            case "serverBtn2":
               this.pvpSelectedIndex = 1;
         }
         Central.main.pvpChosenServerIndex = this.pvpSelectedIndex;
         this.onCloseChooseWorld();
         this.pvpApplyServer(this.pvpServerList);
      }
      
      public function onShowBtnComming(param1:MovieClip) : void
      {
         param1.stop();
         param1["comminSoon"].text = Central.main.langLib.titleTxt(TitleData.COMMINGSOON);
      }
      
      private function setUpButtons() : void
      {
         Out.debug(this,"setUpButtons");
         var _loc1_:MovieClip = this["userInfoPanel"];
         if(this.openModeObj[3] == true)
         {
            Out.debug(this,"setUpButtons >> 3");
            Central.main.initButton(_loc1_["btnPanel"]["btnQuickMatch"],this.showSelectMode,ButtonData.QUICKMATCH);
            if(this.openRoomAccept == true)
            {
               Out.debug(this,"setUpButtons >> 31");
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("show");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],this.showSelectMode,this.langArr[1]);
            }
            else
            {
               Out.debug(this,"setUpButtons >> 32");
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("soon");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
               Central.main.disableButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
            }
         }
         else if(this.openModeObj[2] == true)
         {
            Out.debug(this,"setUpButtons >> 2");
            Central.main.initButton(_loc1_["btnPanel"]["btnQuickMatch"],this.showSelectMode,ButtonData.QUICKMATCH);
            if(this.openRoomAccept == true)
            {
               Out.debug(this,"setUpButtons >> 21");
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("show");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],this.showSelectMode,this.langArr[1]);
            }
            else
            {
               Out.debug(this,"setUpButtons >> 22");
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("soon");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
               Central.main.disableButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
            }
         }
         else if(this.openModeObj[1] == true)
         {
            Out.debug(this,"hank :: setUpButtons >> this.oneOnOneOnly");
            Central.main.initButton(_loc1_["btnPanel"]["btnQuickMatch"],this.oneOnOneOnly,ButtonData.QUICKMATCH);
            if(this.openRoomAccept == true)
            {
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("show");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],this.oneOnOneOnly,this.langArr[1]);
            }
            else
            {
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("soon");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
               Central.main.disableButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
            }
         }
         if(this.joinRoomAccept == true)
         {
            _loc1_["btnPanel"]["btnJoinRoomMc"].gotoAndStop("show");
            Central.main.initButton(_loc1_["btnPanel"]["btnJoinRoomMc"]["btnJoinRoom"],this.onClickBtn,this.langArr[0]);
         }
         else
         {
            _loc1_["btnPanel"]["btnJoinRoomMc"].gotoAndStop("soon");
            Central.main.initButton(_loc1_["btnPanel"]["btnJoinRoomMc"]["btnJoinRoom"],new Function(),this.langArr[0]);
            Central.main.disableButton(_loc1_["btnPanel"]["btnJoinRoomMc"]["btnJoinRoom"],new Function(),this.langArr[0]);
         }
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            _loc1_["btnPanel"]["emblemField"].visible = false;
            _loc1_["accountType"].gotoAndStop("emblem");
            _loc1_["accountType"]["userTxt"].text = Central.main.langLib.titleTxt(TitleData.PREMIUM);
         }
         else
         {
            _loc1_["btnPanel"]["emblemField"].visible = true;
            _loc1_["btnPanel"]["emblemField"]["lbl_loginnotice2"].text = this.langArr[2];
            if(this.openRoomAccept == true)
            {
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("show");
               _loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"].filters = [this.dimFilter];
            }
            else
            {
               _loc1_["btnPanel"]["btnOpenRoomMc"].gotoAndStop("soon");
               Central.main.initButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
               Central.main.disableButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],new Function(),this.langArr[1]);
            }
            _loc1_["accountType"].gotoAndStop("free");
            _loc1_["accountType"]["userTxt"].text = Central.main.langLib.titleTxt(TitleData.FREEUSER);
            Central.main.disableButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],this.showSelectMode);
            Central.main.disableButton(_loc1_["btnPanel"]["btnOpenRoomMc"]["btnOpenRoom"],this.oneOnOneOnly);
            Central.main.initButton(_loc1_["btnPanel"]["emblemField"]["getElblem"],this.getEmblem,ButtonData.GET_NOW);
            Central.main.initButton(_loc1_["accountType"]["getElblem2"],this.getEmblem,ButtonData.GET_NOW);
         }
         if(this.isTournamentEnable == true)
         {
            if(Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET] > 0)
            {
               _loc1_["btnPanel"]["btnTournamentMc"].gotoAndStop("show");
               Central.main.initButton(_loc1_["btnPanel"]["btnTournamentMc"]["btnTournament"],this.showSelectMode,this.langArr[51]);
            }
            else if(Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET] <= 0)
            {
               _loc1_["btnPanel"]["btnTournamentMc"].gotoAndStop("noticket");
               _loc1_["btnPanel"]["btnTournamentMc"]["textNoTicket"].text = this.langArr[56];
               Central.main.initButton(_loc1_["btnPanel"]["btnTournamentMc"]["btnTournament"],this.showSelectMode,this.langArr[51]);
               Central.main.disableButton(_loc1_["btnPanel"]["btnTournamentMc"]["btnTournament"],this.showSelectMode,this.langArr[51]);
            }
            else
            {
               _loc1_["btnPanel"]["btnTournamentMc"].gotoAndStop("soon");
               Central.main.initButton(_loc1_["btnPanel"]["btnTournamentMc"]["btnTournament"],this.showSelectMode,this.langArr[51]);
               Central.main.disableButton(_loc1_["btnPanel"]["btnTournamentMc"]["btnTournament"],this.showSelectMode,this.langArr[51]);
            }
         }
         else
         {
            this.versionControl();
         }
         Central.main.initButton(_loc1_["pvpShopButton"],this.onClickPVPShop,ButtonData.SHOP);
         _loc1_["pvpShopButton"].visible = true;
         Central.main.initButton(_loc1_["buttonRankingList"],this.onClickRankingList,this.langArr[52]);
         Central.main.initButton(_loc1_["bugBtn"],this.gotoSupport);
         _loc1_["bugBtn"].visible = false;
         Central.main.initButton(_loc1_["buttonAdvertisement"],this.onClickAdvertisement,null);
         _loc1_["buttonAdvertisement"].visible = false;
         Central.main.initButton(_loc1_["pvp_tournament_ticket_box"]["buttonBuyTicket"],this.onClickBuyTicket);
         this.buyTicketNum = 1;
         _loc1_["buttonPvpGarden"].addEventListener(MouseEvent.CLICK,this.onClickPvpGarden);
         _loc1_["btnPanel"]["btnQuickMatch"].getChildAt(3).visible = false;
      }
      
      private function onClickAdvertisement(param1:MouseEvent) : void
      {
         this["userInfoPanel"]["popup_advertisement"].gotoAndStop("show");
      }
      
      private function onClickBuyTicket(param1:MouseEvent) : void
      {
         Out.debug("","Rex: Show buy ticket panel");
         this["userInfoPanel"]["popup_buy_ticket"].gotoAndStop("show");
         this["userInfoPanel"]["popup_buy_ticket"]["panel"]["titleTxt"].text = Central.main.langLib.get(1804)[10];
         this["userInfoPanel"]["popup_buy_ticket"]["panel"]["buttonBuy"]["txt"].text = Central.main.langLib.get(1804)[10];
      }
      
      private function onClickPvpGarden(param1:MouseEvent) : void
      {
         Out.debug("","enter pvp garden");
         this.timeOuthide();
         Central.panel.getInstance().show("pvp_garden");
      }
      
      private function onClickPVPShop(param1:MouseEvent) : void
      {
         Central.main.closePanel = true;
         this.hide(param1);
         switch(param1.currentTarget.name)
         {
            case "pvpShopButton":
               if(Central.main.Features.PANEL_TUTORIAL_2)
               {
                  Central.main.tutorial.module.updateTutorial();
               }
               Central.main.tracking.trackBuildingSelect("Shop-Shop");
               Central.panel.getInstance().show("pvp_shop");
         }
      }
      
      public function setupRankingList() : void
      {
         var _loc1_:MovieClip = this["userInfoPanel"]["popupRankingList"];
         _loc1_["buttonClose"].addEventListener(MouseEvent.CLICK,this.hideRankingList);
         _loc1_["buttonPreviousPage"].addEventListener(MouseEvent.CLICK,this.changeRankingListPage);
         _loc1_["buttonNextPage"].addEventListener(MouseEvent.CLICK,this.changeRankingListPage);
         _loc1_["labelTitle"].text = "PvP " + this.langArr[52];
         _loc1_["labelRemark"].text = this.langArr[53];
         _loc1_["labelRanking"].text = Central.main.langLib.titleTxt(TitleData.RANKING);
         _loc1_["labelId"].text = "ID";
         _loc1_["labelName"].text = Central.main.langLib.titleTxt(TitleData.NAME);
         _loc1_["labelLevel"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc1_["labelPvpPoint"].text = "PVP Point";
         _loc1_["pageTxt"].text = "01 / " + this.pvpRankingList_totalPage;
         _loc1_["myRankingTitle"].text = this.langArr[54];
         _loc1_["myRanking"].text = this.myRanking > 0 ? String(this.myRanking) : "-";
      }
      
      private function onClickRankingList(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("PVPService.getRankingList",[Central.main.account.getAccountSessionKey(),this.pvpRankingList_currentPage],this.readRankingListResponse);
         Central.main.amfClient.service("PVPService.getMyRanking",[Central.main.account.getAccountSessionKey(),Central.main.getMainChar().getDBChar().character_id],this.readMyRankingResponse);
      }
      
      private function readMyRankingResponse(param1:Object) : *
      {
         Out.debug("","rex PVPService.getMyRanking = " + GF.printObject(param1));
         if(this.pvpRankingList_currentPage != 1)
         {
            return;
         }
         this.myRanking = param1 != null && param1.my_ranking_num != null ? int(param1.my_ranking_num) : -1;
         var _loc2_:* = this["userInfoPanel"] != null ? this["userInfoPanel"]["popupRankingList"] : null;
         if(_loc2_ != null && _loc2_["myRanking"] != null)
         {
            _loc2_["myRanking"].text = this.myRanking > 0 ? String(this.myRanking) : "-";
         }
      }
      
      private function readRankingListResponse(param1:Object) : *
      {
         var _loc2_:* = undefined;
         if(Central.main.validateAmfResponse(param1))
         {
            Out.debug("","temp response = " + GF.printObject(param1));
            if(param1.size != null)
            {
               _loc2_ = Math.ceil(param1.size / 10);
               Out.debug("","all page = " + _loc2_);
               this.pvpRankingList_totalPage = _loc2_;
            }
            this.userInfoPanel.popupRankingList.gotoAndStop(Timeline.SHOW);
            this.updateRankingList(param1.ranking_list);
            Central.main.hideAmfLoading();
         }
      }
      
      public function onRankingList() : void
      {
         this.stop();
         this.setupRankingList();
         var _loc1_:MovieClip = this["userInfoPanel"]["popupRankingList"];
         _loc1_.pvp_point_box.pvpPointText.text = String(Central.main.getMainChar().pvpRecord[PvPData.PVP_POINT]);
         _loc1_["searchTxt"].restrict = "0-9";
         if(Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET] <= 0 || Central.main.PvpPlayerPlace == "private" || Central.main.PvpPlayerPlace == "quick" || Central.main.PvpPlayerPlace == "tournament")
         {
            _loc1_["buttonRankingListTournament"].gotoAndStop("disable");
            Central.main.disableButton(_loc1_["buttonRankingListTournament"]["btnTournament"],this.onClickRankingListTournament,this.langArr[51]);
            return;
         }
         _loc1_["buttonRankingListTournament"].gotoAndStop("enable");
         Central.main.initButton(_loc1_["buttonRankingListTournament"]["btnTournament"],this.onClickRankingListTournament,this.langArr[51]);
         _loc1_["buttonRankingListTournament"].visible = false;
      }
      
      private function onClickRankingListTournament(param1:MouseEvent) : void
      {
         this.showSelectMode(param1);
         this["userInfoPanel"]["popupRankingList"].gotoAndStop("idle");
      }
      
      private function hideRankingList(param1:MouseEvent) : void
      {
         this["userInfoPanel"]["popupRankingList"].gotoAndStop(Timeline.IDLE);
      }
      
      private function updateRankingList(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = this["userInfoPanel"]["popupRankingList"];
         var _loc4_:* = 10;
         var _loc5_:int = 0;
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc2_ = _loc3_["pvp_" + String(_loc5_ + 1)];
            _loc2_["textCharRanking"].text = "";
            _loc2_["textCharId"].text = "";
            _loc2_["textCharName"].text = "";
            _loc2_["textCharLevel"].text = "";
            _loc2_["textCharPvpPoint"].text = "";
            _loc5_++;
         }
         if(param1 == null || param1.length > 10)
         {
            return;
         }
         Out.debug("","rex check this.pvpRankingList" + param1);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            if(param1[_loc5_] == null || param1[_loc5_].id == null || param1[_loc5_].id == "")
            {
               break;
            }
            _loc2_ = _loc3_["pvp_" + String(_loc5_ + 1)];
            _loc2_["textCharRanking"].text = (this.pvpRankingList_currentPage - 1) * 10 + 1 + _loc5_;
            _loc2_["textCharId"].text = param1[_loc5_]["id"];
            _loc2_["textCharName"].text = param1[_loc5_]["name"];
            _loc2_["textCharLevel"].text = param1[_loc5_]["level"];
            _loc2_["textCharPvpPoint"].text = param1[_loc5_]["pvp_points"];
            _loc5_++;
         }
         _loc3_["pageTxt"].text = (this.pvpRankingList_currentPage < 10 ? "0" : "") + this.pvpRankingList_currentPage + " / " + (this.pvpRankingList_totalPage < 10 ? "0" : "") + this.pvpRankingList_totalPage;
      }
      
      private function changeRankingListPage(param1:MouseEvent) : void
      {
         if(param1.currentTarget.name == "buttonPreviousPage")
         {
            --this.pvpRankingList_currentPage;
            Out.debug("","current page = " + this.pvpRankingList_currentPage);
            if(this.pvpRankingList_currentPage <= 0)
            {
               this.pvpRankingList_currentPage = 1;
               Central.main.showInfo(Central.main.langLib.get(57));
               return;
            }
            Central.main.amfClient.service("PVPService.getRankingList",[Central.main.account.getAccountSessionKey(),this.pvpRankingList_currentPage],this.readRankingListResponse);
            Central.main.showAmfLoading();
         }
         else if(param1.currentTarget.name == "buttonNextPage")
         {
            ++this.pvpRankingList_currentPage;
            Out.debug("","current page = " + this.pvpRankingList_currentPage);
            if(this.pvpRankingList_currentPage > this.pvpRankingList_totalPage)
            {
               this.pvpRankingList_currentPage = this.pvpRankingList_totalPage;
               Central.main.showInfo(Central.main.langLib.get(58));
               return;
            }
            Central.main.amfClient.service("PVPService.getRankingList",[Central.main.account.getAccountSessionKey(),this.pvpRankingList_currentPage],this.readRankingListResponse);
            Central.main.showAmfLoading();
         }
      }
      
      private function showSelectMode(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnQuickMatch":
               this.selectMode = "quick";
               Central.main.amfClient.service("SystemData.getPvpServer",[Account.getAccountSessionKey()],this.checkPvpServerResponse1);
               break;
            case "btnOpenRoom":
               this["userInfoPanel"]["popUpSelectMode"].gotoAndPlay("show");
               this.selectMode = "create";
               break;
            case "btnTournament":
               this.selectMode = "tournament";
               Central.main.amfClient.service("SystemData.getPvpServer",[Account.getAccountSessionKey()],this.checkPvpServerResponse1);
         }
      }
      
      public function checkPvpServerResponse1(param1:Object = null) : void
      {
         if(param1.pvpstatus == null)
         {
            return;
         }
         if(param1.pvpstatus.status == false)
         {
            Central.main.pvpstatus = {};
            Central.main.pvpstatus = param1.pvpstatus;
            Central.main.checkPVPinvite();
            return;
         }
         this["userInfoPanel"]["popUpSelectMode"].gotoAndPlay("show");
      }
      
      public function onShowSelectMode(param1:MovieClip) : void
      {
         param1.stop();
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.closeSelectMode);
         param1["panelMc"]["selectModeTxt"].text = this.langArr[36];
         var _loc2_:int = 1;
         while(_loc2_ <= 3)
         {
            if(this.openModeObj[_loc2_] == true)
            {
               Out.debug(this,"onShowSelectMode :: i >> " + _loc2_);
               param1["panelMc"]["mode_" + String(_loc2_)].gotoAndStop("mode_" + String(_loc2_));
               param1["panelMc"]["mode_" + String(_loc2_)]["txt"].text = String(_loc2_) + " vs " + String(_loc2_);
               param1["panelMc"]["mode_" + String(_loc2_)]["lockMc"].visible = false;
               param1["panelMc"]["mode_" + String(_loc2_)]["shadowMc"].visible = false;
               param1["panelMc"]["mode_" + String(_loc2_)]["comingSoonTxt"].text = "";
               param1["panelMc"]["mode_" + String(_loc2_)]["comingSoonTxt"].visible = false;
               Central.main.initButton(param1["panelMc"]["mode_" + String(_loc2_)]["modeBtn"],this.onClickSelectMode,ButtonData.CONFIRM);
            }
            else
            {
               param1["panelMc"]["mode_" + String(_loc2_)].gotoAndStop("mode_" + String(_loc2_));
               param1["panelMc"]["mode_" + String(_loc2_)]["txt"].text = String(_loc2_) + " vs " + String(_loc2_);
               Central.main.disableButton(param1["panelMc"]["mode_" + String(_loc2_)]["modeBtn"],this.onClickSelectMode,ButtonData.CONFIRM);
               param1["panelMc"]["mode_" + String(_loc2_)]["lockMc"].visible = true;
               param1["panelMc"]["mode_" + String(_loc2_)]["shadowMc"].visible = true;
               param1["panelMc"]["mode_" + String(_loc2_)]["comingSoonTxt"].visible = true;
               param1["panelMc"]["mode_" + String(_loc2_)]["comingSoonTxt"].text = this.langArr[44];
            }
            _loc2_++;
         }
      }
      
      private function closeSelectMode(param1:MouseEvent = null) : void
      {
         this["userInfoPanel"]["popUpSelectMode"].gotoAndPlay("exit");
      }
      
      private function oneOnOneOnly(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnQuickMatch":
               this.selectMode = "quick";
               Central.main.amfClient.service("SystemData.getPvpServer",[Account.getAccountSessionKey()],this.checkPvpServerResponse);
               break;
            case "btnOpenRoom":
               this.selectMode = "create";
               this.onOneOnOneSelected();
               break;
            case "btnTournament":
               this.selectMode = "tournament";
               Central.main.amfClient.service("SystemData.getPvpServer",[Account.getAccountSessionKey()],this.checkPvpServerResponse);
         }
      }
      
      private function checkPvpServerResponse(param1:Object = null) : void
      {
         if(param1.pvpstatus.status == false)
         {
            Central.main.pvpstatus = {};
            Central.main.pvpstatus = param1.pvpstatus;
            Central.main.checkPVPinvite();
            return;
         }
         this.onOneOnOneSelected();
      }
      
      private function onOneOnOneSelected() : void
      {
         switch(this.selectMode)
         {
            case "quick":
               Central.main.PvpQMMode = 1;
               Central.main.PvpPlayerPost = "quick";
               Central.main.PvpPlayerPlace = "quick";
               this.clickQuickMatch = true;
               this["userInfoPanel"]["btnPanel"].gotoAndStop("waiting");
               this["userInfoPanel"]["btnPanel"]["dateTxt"].text = this.langArr[20];
               this["userInfoPanel"]["btnPanel"]["messageText"].text = this.chooseRoomMessage;
               Central.main.initButton(this["userInfoPanel"]["btnPanel"]["btnCancel"],this.cancelQM,this.langArr[4]);
               Central.main.PvpBattleType = "quickMatch";
               this.onQuickMatchBtn();
               break;
            case "create":
               Central.main.PvpPVMode = 1;
               Central.main.PvpBattleType = "private";
               this["userInfoPanel"]["popUpOpenRoom"].gotoAndPlay("show");
               break;
            case "tournament":
               Central.main.PvpTournamentMode = 1;
               Central.main.PvpPlayerPost = "tournament";
               Central.main.PvpPlayerPlace = "tournament";
               this.clickQuickMatch = true;
               this["userInfoPanel"]["btnPanel"].gotoAndStop("waiting");
               this["userInfoPanel"]["btnPanel"]["dateTxt"].text = this.langArr[20];
               Central.main.initButton(this["userInfoPanel"]["btnPanel"]["btnCancel"],this.cancelTournament,this.langArr[4]);
               Central.main.PvpBattleType = "tournament";
               this.onTournamentBtn();
         }
      }
      
      private function onClickSelectMode(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         var mode:String = evt.currentTarget.parent.name.split("_")[1];
         switch(this.selectMode)
         {
            case "quick":
               Central.main.PvpQMMode = int(mode);
               Central.main.PvpPlayerPost = "quick";
               Central.main.PvpPlayerPlace = "quick";
               this.clickQuickMatch = true;
               this["userInfoPanel"]["btnPanel"].gotoAndStop("waiting");
               this["userInfoPanel"]["btnPanel"]["dateTxt"].text = this.langArr[20];
               this["userInfoPanel"]["btnPanel"]["messageText"].text = this.chooseRoomMessage;
               Central.main.initButton(this["userInfoPanel"]["btnPanel"]["btnCancel"],this.cancelQM,this.langArr[4]);
               Central.main.PvpBattleType = "quickMatch";
               try
               {
                  Out.debug(this,"" + Central.main.tracking.TRACK_PVP_QUICK_MATCH_JOIN);
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.PvpQMMode,Central.main.tracking.TRACK_PVP_QUICK_MATCH_JOIN);
               }
               catch(err:Error)
               {
                  Out.error(this,"Tracking - Quick Match Join");
               }
               this.onQuickMatchBtn();
               this.closeSelectMode();
               break;
            case "create":
               Central.main.PvpPVMode = int(mode);
               this.closeSelectMode();
               Central.main.PvpBattleType = "private";
               this["userInfoPanel"]["popUpOpenRoom"].gotoAndPlay("show");
               break;
            case "tournament":
               Out.debug("","on click 1vs1 mode tournament");
               Central.main.PvpTournamentMode = int(mode);
               Central.main.PvpPlayerPost = "tournament";
               Central.main.PvpPlayerPlace = "tournament";
               this.clickTournament = true;
               this["userInfoPanel"]["btnPanel"].gotoAndStop("waiting");
               this["userInfoPanel"]["btnPanel"]["dateTxt"].text = this.langArr[20];
               Central.main.initButton(this["userInfoPanel"]["btnPanel"]["btnCancel"],this.cancelTournament,this.langArr[4]);
               Central.main.PvpBattleType = "tournament";
               try
               {
               }
               catch(err:Error)
               {
               }
               this.onTournamentBtn();
               this.closeSelectMode();
         }
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnJoinRoom":
               this.enterJoinRoomPanelStage();
         }
      }
      
      public function enterJoinRoomPanelStage() : void
      {
         Central.main.PvpPlayerPost = "join";
         Central.main.PvpBattleType = "private";
         this["popUpJoinRoom"].gotoAndPlay("show");
      }
      
      public function changePvpAnyState(param1:String, param2:Object) : Boolean
      {
         if(param1 == "usingRoomList")
         {
            Central.main.bPvpUsingRoomList = Boolean(param2);
            return true;
         }
         return false;
      }
      
      private function cancelQM(param1:MouseEvent = null) : void
      {
         Central.main.socket.leaveQMQueue();
         this.clickQuickMatch = false;
         Central.main.PvpPlayerPost = "lobby";
         Central.main.PvpPlayerPlace = "lobby";
         this["userInfoPanel"]["btnPanel"].gotoAndStop("normal");
         this.setUpButtons();
      }
      
      private function cancelTournament(param1:MouseEvent = null) : void
      {
         Central.main.socket.leaveTournamentQueue();
         this.clickTournament = false;
         Central.main.PvpPlayerPost = "lobby";
         Central.main.PvpPlayerPlace = "lobby";
         this["userInfoPanel"]["btnPanel"].gotoAndStop("normal");
         this.setUpButtons();
      }
      
      private function onQuickMatchBtn(param1:MouseEvent = null) : void
      {
         this.debugArr.push("onQuickMatchBtn");
         if(this.checkInvalidPlayer())
         {
            return;
         }
         this.readyPvpVer();
         Central.main.socket.joinQMQueue();
      }
      
      private function onTournamentBtn(param1:MouseEvent = null) : void
      {
         var _loc2_:* = ["67537700","67537701"];
         if(Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET] <= 0)
         {
            if(_loc2_.indexOf(Central.main.getMainChar().getData(DBCharacterData.ID) + "") < 0)
            {
               Out.debug("","rex not enough pvp tournament ticket");
               return;
            }
            Out.debug("","rex: admin ac no need ticket~");
         }
         Out.debug("","on click tournament button, enter to tnm queue");
         if(this.checkInvalidPlayer())
         {
            return;
         }
         this.readyPvpVer();
         Central.main.socket.joinTournamentQueue();
      }
      
      private function checkInvalidPlayer() : Boolean
      {
         var _loc1_:* = Central.main.getMainChar();
         if((_loc1_.getData(DBCharacterData.RANK) == 1 && _loc1_.getLevel() > RankData.GENIN_LEVEL_CAP || _loc1_.getData(DBCharacterData.RANK) == 2 && _loc1_.getLevel() > RankData.CHUNIN_LEVEL_CAP) && _loc1_.getData(DBCharacterData.ID) != 16 && _loc1_.getData(DBCharacterData.ID) != 813)
         {
            this.stop();
            Central.main.onError();
            return true;
         }
         return false;
      }
      
      public function onShowPopUpJoinRoom(param1:MovieClip) : void
      {
         param1.stop();
         this.setUpJoinRoomPopUpLayout(param1);
      }
      
      private function setUpJoinRoomPopUpLayout(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = param1["joinRoomPanel"];
         Central.main.initButton(_loc2_["joinOkBtn"],this.onClickConfirm,this.langArr[11]);
         Central.main.initButton(_loc2_["joinCancelBtn"],this.onClickCanel,this.langArr[4]);
         _loc2_["titleTxt"].text = this.langArr[8];
         _loc2_["roomIdTxt"].text = this.langArr[9];
         _loc2_["pwTxt"].text = this.langArr[10];
         _loc2_["joinOkBtn"].filters = null;
         this["popUpJoinRoom"]["joinRoomPanel"]["roomId"].restrict = "0-9";
         this["popUpJoinRoom"]["joinRoomPanel"]["roomId"].maxChars = 10;
         this["popUpJoinRoom"]["joinRoomPanel"]["password"].restrict = "0-9 a-z A-Z";
         this["popUpJoinRoom"]["joinRoomPanel"]["password"].maxChars = 8;
         var _loc3_:int = int(Central.main.pvpSelectedRoomIdFromRoomList);
         var _loc4_:* = _loc3_ != 0;
         _loc2_["pwTxt"].visible = !_loc4_ || Central.main.pvpSelectedRoomLockedFromRoomList;
         this["popUpJoinRoom"]["joinRoomPanel"]["password"].visible = !_loc4_ || Central.main.pvpSelectedRoomLockedFromRoomList;
         this["popUpJoinRoom"]["joinRoomPanel"]["roomId"].text = "" + (_loc4_ ? String(_loc3_) : "");
      }
      
      public function onKickEvent(param1:String) : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Boolean = false;
         if(Central.main.getMainChar().getDBChar().character_id == param1)
         {
            if(Central.main.getMainChar().getDBChar().character_id == param1)
            {
               if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
               {
                  this.willKickByHostArr.push(param1);
               }
               else
               {
                  Central.main.showInfo(this.langArr[28]);
                  this.kickBacnkInfo();
               }
            }
         }
         else
         {
            Central.main.showInfo(Central.main.PvpBackUpCharObj[param1].getCharacterName() + " " + this.langArr[23]);
            if(Central.main.PvpBackUpCharObj[param1])
            {
               Central.main.PvpBackUpCharObj[param1] = null;
            }
            _loc4_ = 1;
            while(_loc4_ <= Central.main.PvpPVMode)
            {
               if(Central.main.PvpPRTeamA[_loc4_] == param1)
               {
                  _loc2_ = "A";
                  _loc3_ = _loc4_;
                  _loc6_ = true;
                  Central.main.PvpPRTeamA[_loc4_] = "";
               }
               if(Central.main.PvpPRTeamB[_loc4_] == param1)
               {
                  _loc2_ = "B";
                  _loc3_ = _loc4_;
                  _loc6_ = true;
                  Central.main.PvpPRTeamB[_loc4_] = "";
               }
               if(Boolean(this.backUpTeamA[_loc4_]) && this.backUpTeamA[_loc4_] == param1)
               {
                  this.backUpTeamA[_loc4_] = "";
               }
               if(Boolean(this.backUpTeamB[_loc4_]) && this.backUpTeamB[_loc4_] == param1)
               {
                  this.backUpTeamB[_loc4_] = "";
               }
               if(this.finalTeamACharObj[_loc4_] == param1)
               {
                  this.finalTeamACharObj[_loc4_] = null;
               }
               if(this.finalTeamBCharObj[_loc4_] == param1)
               {
                  this.finalTeamBCharObj[_loc4_] = null;
               }
               _loc4_++;
            }
            if(_loc6_)
            {
               GF.removeAllChild(this["waitingRoomPanel"]["team" + _loc2_ + "_" + _loc3_]["pofileMc"]["holder"]);
               this["waitingRoomPanel"]["team" + _loc2_ + "_" + _loc3_]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
               if(_loc2_ == "A")
               {
                  this["waitingRoomPanel"]["team" + _loc2_ + "_" + _loc3_]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[42];
               }
               else if(_loc2_ == "B")
               {
                  this["waitingRoomPanel"]["team" + _loc2_ + "_" + _loc3_]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[20];
               }
               this["waitingRoomPanel"]["team" + _loc2_ + "_" + _loc3_]["pofileMc"]["noPlayer"].visible = true;
            }
            _loc4_ = 0;
            while(_loc4_ < this.characterList.length)
            {
               if(this.characterList[_loc4_] == param1)
               {
                  this.characterList.splice(_loc4_);
               }
               _loc4_++;
            }
            this.setUpPvpAllPlayers();
            this.otherPvpPlayer = {};
            this.otherPvpPlayerNum = 1;
            _loc5_ = 0;
            while(_loc5_ < Central.main.PvpAllPlayer.length)
            {
               if(Central.main.PvpAllPlayer[_loc5_] != "" && Central.main.PvpAllPlayer[_loc5_] != Central.main.getMainChar().getDBChar().character_id)
               {
                  this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[Central.main.PvpAllPlayer[_loc5_]];
                  ++this.otherPvpPlayerNum;
               }
               _loc5_++;
            }
            this.setUpTeamPost();
         }
      }
      
      public function onKickByHost(param1:String) : void
      {
         if(Central.main.getMainChar().getDBChar().character_id == param1)
         {
            if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
            {
               this.willKickByHostArr.push(param1);
            }
            else
            {
               Central.main.showInfo(this.langArr[28]);
               this.kickBacnkInfo();
            }
         }
      }
      
      public function onShowPopUpOpenRoom(param1:MovieClip) : void
      {
         param1.stop();
         var _loc2_:MovieClip = param1["openRoomPanel"];
         _loc2_["titleTxt"].text = this.langArr[5];
         _loc2_["label_no_pw_title"].text = this.langArr[60];
         _loc2_["lbl_loginnotice"].text = this.langArr[6];
         _loc2_["chatInputMc"].restrict = "0-9 a-z A-Z";
         _loc2_["chatInputMc"].maxChars = 8;
         _loc2_["openOkBtn"].filters = null;
         Central.main.initButton(_loc2_["openOkBtn"],this.onClickConfirm,this.langArr[7]);
         Central.main.initButton(_loc2_["openOkBtnNoPw"],this.onClickConfirm,this.langArr[7]);
         _loc2_["openCancelBtn"].addEventListener(MouseEvent.CLICK,this.onClickCanel);
      }
      
      private function onClickConfirm(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         var inputRoomId:String = null;
         var inputPassword:String = null;
         this.debugArr.push("onClickConfirm");
         Central.main.pvpSelectedRoomIdFromRoomList = 0;
         Central.main.pvpSelectedRoomLockedFromRoomList = false;
         this.readyPvpVer();
         switch(evt.currentTarget.name)
         {
            case "joinOkBtn":
               inputRoomId = this["popUpJoinRoom"]["joinRoomPanel"]["roomId"].text;
               inputPassword = this["popUpJoinRoom"]["joinRoomPanel"]["password"].text;
               if(inputRoomId != null && inputRoomId != "")
               {
                  Central.main.PvpGameId = inputRoomId;
                  Central.main.socket.joinRoom(inputRoomId,inputPassword);
                  Central.main.PvpPassword = inputPassword;
                  this["popUpJoinRoom"]["joinRoomPanel"]["joinOkBtn"].filters = [this.dimFilter];
                  Central.main.disableButton(this["popUpJoinRoom"]["joinRoomPanel"]["joinOkBtn"],this.onClickConfirm,this.langArr[11]);
               }
               break;
            case "openOkBtn":
            case "openOkBtnNoPw":
               inputPassword = this["userInfoPanel"]["popUpOpenRoom"]["openRoomPanel"]["chatInputMc"].text;
               this["userInfoPanel"]["popUpOpenRoom"]["openRoomPanel"]["openOkBtn"].filters = [this.dimFilter];
               Central.main.disableButton(this["userInfoPanel"]["popUpOpenRoom"]["openRoomPanel"]["openOkBtn"],this.onClickConfirm,this.langArr[7]);
               Central.main.PvpPassword = inputPassword;
               try
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.PvpPVMode,Central.main.tracking.TRACK_PVP_CREATE_ROOM);
               }
               catch(err:Error)
               {
                  Out.error(this,"Tracking - Create Room");
               }
               this["userInfoPanel"]["popUpOpenRoom"].gotoAndPlay(Timeline.EXIT);
               Central.main.socket.createRoom(inputPassword);
         }
      }
      
      private function setUpPrivateRoomTeam() : void
      {
         Central.main.PvpPRTeamA[1] = Central.main.getMainChar().getDBChar().character_id;
         Central.main.PvpPRTeamA[2] = "";
         Central.main.PvpPRTeamA[3] = "";
         Central.main.PvpPRTeamB[1] = "";
         Central.main.PvpPRTeamB[2] = "";
         Central.main.PvpPRTeamB[3] = "";
         this.setUpPvpAllPlayers();
      }
      
      public function creatRoom(param1:String, param2:Array) : void
      {
         var roomName:String = param1;
         var characterArr:Array = param2;
         this.debugArr.push("creatRoom");
         this.setupAlreadySetArr();
         Central.main.PvpGameId = roomName.replace("room:","");
         Central.main.showInfo(this.langArr[24]);
         Central.main.PvpPlayerPost = "host";
         this.setUpPrivateRoomTeam();
         Central.main.PvpPlayerPlace = "private";
         Central.main.pvpPlayerStatus = "waiting";
         this.gotoAndPlay("waitingRoom");
         try
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_PVP,Central.main.tracking.TRACK_PREMIUM,Central.main.tracking.TRACK_PVP_PRIVATE_ROOM);
         }
         catch(err:Error)
         {
            Out.error(this,"Tracking - Create Room");
         }
      }
      
      private function setupAlreadySetArr() : void
      {
         var _loc1_:int = 0;
         this.setAlready = [];
         var _loc2_:int = 0;
         while(_loc2_ < Central.main.PvpPVMode * 2)
         {
            this.setAlready.push(_loc1_);
            _loc2_++;
         }
      }
      
      private function perpareTeam() : void
      {
         Central.main.PvpPRTeamA[1] = "";
         Central.main.PvpPRTeamA[2] = "";
         Central.main.PvpPRTeamA[3] = "";
         Central.main.PvpPRTeamB[1] = "";
         Central.main.PvpPRTeamB[2] = "";
         Central.main.PvpPRTeamB[3] = "";
         this.setUpPvpAllPlayers();
      }
      
      public function selfJoinRoom(param1:String, param2:String, param3:Array, param4:Array, param5:Array, param6:String, param7:int) : void
      {
         var _loc8_:int = 0;
         if(this.startLoading == false)
         {
            this.startLoading = true;
            if(this.clickManal == false)
            {
               if(Central.main.PvpPlayerPost == "join")
               {
                  this.hostCloseAlready = false;
                  this.perpareTeam();
                  Central.main.showInfo(this.langArr[26]);
                  Central.main.PvpPlayerPost = "join";
                  Central.main.PvpPlayerPlace = "private";
                  Central.main.pvpPlayerStatus = "waiting";
                  Central.main.PvpPVMode = param7;
                  this.gotoAndPlay("waitingRoom");
                  _loc8_ = 1;
                  while(_loc8_ <= param4.length)
                  {
                     Central.main.PvpPRTeamA[_loc8_] = param4[_loc8_ - 1];
                     _loc8_++;
                  }
                  _loc8_ = 1;
                  while(_loc8_ <= param5.length)
                  {
                     Central.main.PvpPRTeamB[_loc8_] = param5[_loc8_ - 1];
                     _loc8_++;
                  }
                  this.loadingChar = 0;
                  Central.main.showAmfLoading();
                  if(Central.main.getMainChar().getDBChar().character_id == param2)
                  {
                     this.otherPvpPlayer = {};
                     this.waitingSetPost = true;
                     this.setPostAlready = false;
                     this.characterList = [];
                  }
                  Central.main.PvpPRHostId = param6;
                  this.loadingChar = param3.length - 1;
                  _loc8_ = 0;
                  while(_loc8_ < param3.length)
                  {
                     if(param3[_loc8_] != Central.main.getMainChar().getDBChar().character_id)
                     {
                        Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),param3[_loc8_],true],this.onAmfGetCharacterResult);
                     }
                     _loc8_++;
                  }
               }
            }
         }
      }
      
      public function joinRoom(param1:String, param2:String, param3:Array, param4:Array, param5:Array, param6:String, param7:int) : void
      {
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         this.debugArr.push("havePlayerJoin");
         if(this.startLoading == false)
         {
            this.startLoading = true;
            if(this.clickManal == false)
            {
               _loc8_ = 1;
               while(_loc8_ <= param4.length)
               {
                  if(!this.havePushBackFormAlreadySet)
                  {
                     Central.main.PvpPRTeamA[_loc8_] = param4[_loc8_ - 1];
                  }
                  _loc8_++;
               }
               _loc8_ = 1;
               while(_loc8_ <= param5.length)
               {
                  if(!this.havePushBackFormAlreadySet)
                  {
                     Central.main.PvpPRTeamB[_loc8_] = param5[_loc8_ - 1];
                  }
                  _loc8_++;
               }
               _loc8_ = 1;
               while(_loc8_ <= Central.main.PvpPVMode)
               {
                  if(this.backUpTeamA[_loc8_])
                  {
                     if(this.backUpTeamA[_loc8_] != "" && param4[_loc8_] == "")
                     {
                        Central.main.PvpPRTeamA[_loc8_] = this.backUpTeamA[_loc8_];
                     }
                  }
                  if(this.backUpTeamB[_loc8_])
                  {
                     if(this.backUpTeamB[_loc8_] != "" && param5[_loc8_] == "")
                     {
                        Central.main.PvpPRTeamB[_loc8_] = this.backUpTeamB[_loc8_];
                     }
                  }
                  _loc8_++;
               }
               this.setUpPvpAllPlayers();
               Out.debug("new joinRoom :: ","Central.main.PvpAllPlayer >> " + Central.main.PvpAllPlayer);
            }
            if(Central.main.PvpPlayerPost == "host")
            {
               this.waitingList.push(param2);
               if(!this.showWaitingList && !this.clickManal)
               {
                  this.resetOtherPlayerDetail();
                  Out.debug("havePlayerJoin :: ","this.otherPvpPlayerNum after reset>> " + this.otherPvpPlayerNum);
                  this["waitingRoomPanel"].gotoAndPlay("choose");
                  this.showWaitingList = true;
               }
               else
               {
                  this.setUpWaitingList();
               }
               Central.main.showAmfLoading();
               Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),param2,true],this.onAmfGetCharacterResult);
            }
            else if(Central.main.PvpPlayerPost == "join")
            {
               this.hostStartSetTeam();
               this.loadingChar = 0;
               Central.main.showAmfLoading();
               if(Central.main.getMainChar().getDBChar().character_id == param2)
               {
                  this.otherPvpPlayer = {};
                  this.waitingSetPost = true;
                  this.setPostAlready = false;
                  this.characterList = [];
               }
               Central.main.PvpPRHostId = param6;
               this.loadingChar = param3.length - 1;
               _loc8_ = 0;
               while(_loc8_ < param3.length)
               {
                  if(param3[_loc8_] != Central.main.getMainChar().getDBChar().character_id)
                  {
                     Central.main.PvPTargetId = param3[_loc8_];
                     Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),param3[_loc8_],true],this.onAmfGetCharacterResult);
                  }
                  _loc8_++;
               }
            }
         }
         else
         {
            _loc9_ = {};
            _loc9_["roomName"] = param1;
            _loc9_["PlayerId"] = param2;
            _loc9_["allPlayer"] = param3;
            _loc9_["teamA"] = param4;
            _loc9_["teamB"] = param5;
            _loc9_["hostId"] = param6;
            _loc9_["roomType"] = param7;
            this.waitingToLoadArr.push(_loc9_);
         }
      }
      
      public function joinRoomFail(param1:int) : void
      {
         Central.main.PvpGameId = "";
         Central.main.PvpPassword = "";
         var _loc2_:String = "";
         switch(param1)
         {
            case 0:
               _loc2_ = this.langArr[27];
               break;
            case 2:
               _loc2_ = this.langArr[49];
               break;
            case 3:
               _loc2_ = this.langArr[50];
               break;
            default:
               _loc2_ = this.langArr[27];
         }
         Central.main.showInfo(_loc2_);
         this["popUpJoinRoom"]["joinRoomPanel"]["joinOkBtn"].filters = null;
         Central.main.initButton(this["popUpJoinRoom"]["joinRoomPanel"]["joinOkBtn"],this.onClickConfirm,this.langArr[11]);
      }
      
      private function onClickCanel(param1:MouseEvent) : void
      {
         Central.main.pvpSelectedRoomIdFromRoomList = 0;
         Central.main.pvpSelectedRoomLockedFromRoomList = false;
         switch(param1.currentTarget.name)
         {
            case "joinCancelBtn":
               this["popUpJoinRoom"].gotoAndPlay(Timeline.EXIT);
               break;
            case "openCancelBtn":
               this["userInfoPanel"]["popUpOpenRoom"].gotoAndPlay(Timeline.EXIT);
         }
      }
      
      public function onShowWaitingRoom() : void
      {
         if(this.connectTimeoutTimer != null)
         {
            this.connectTimeoutTimer.stop();
            this.connectTimeoutTimer.removeEventListener(TimerEvent.TIMER,this.refreshGameTimer);
            this.connectTimeoutTimer = null;
         }
         this.stop();
         this["waitingRoomPanel"].gotoAndPlay("show");
      }
      
      private function closeWaitingRoom(param1:MouseEvent = null) : void
      {
         this["waitingRoomPanel"].gotoAndPlay("exit");
      }
      
      public function onCloseWaiting() : void
      {
         if(Central.main.PvpPlayerPost == "host")
         {
            this.resetOtherPlayerDetail();
         }
         this.resetWaitingListVar();
         this.backToInfo();
      }
      
      public function onReadyWaitingRoom(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         this.modifyPrivateRoom();
         this.setUpWaitingRoom(param1);
         if(Central.main.PvpPlayerPost == "host")
         {
            _loc2_ = 0;
            while(_loc2_ < Central.main.PvpAllPlayer.length)
            {
               if(Central.main.PvpAllPlayer[_loc2_] != "")
               {
                  if(Central.main.PvpAllPlayer[_loc2_] == Central.main.getMainChar().getDBChar().character_id)
                  {
                     this.loadSelfSwfForPrivate(Central.main.PvpAllPlayer[_loc2_]);
                  }
               }
               _loc2_++;
            }
         }
         if(!this.backFormBattle)
         {
            this.resetPublicVar();
         }
         else
         {
            if(Central.main.PvpPlayerPost == "join")
            {
               if(Central.main.PvpPRHostId == "")
               {
                  this.hostCloseRoom(true);
                  return;
               }
            }
            this.reSetUpPrivateRoom(param1);
         }
      }
      
      public function onShowWaitintList(param1:MovieClip) : void
      {
      }
      
      public function reSetUpPrivateRoom(param1:MovieClip) : void
      {
         this.debugArr.push("reSetUpPrivateRoom");
         this.onConfirmSet();
      }
      
      private function modifyPrivateRoom() : void
      {
         var _loc1_:* = 0;
         this.debugArr.push("modifyPrivateRoom");
         var _loc2_:MovieClip = this["waitingRoomPanel"];
         _loc1_ = 3;
         while(_loc1_ > Central.main.PvpPVMode)
         {
            _loc2_["teamA_" + _loc1_].gotoAndStop("dim");
            _loc2_["teamA_" + _loc1_]["pofileMc"]["noPlayer"].visible = false;
            _loc2_["teamA_" + _loc1_]["pofileMc"]["readyTxt"].visible = false;
            _loc2_["teamA_" + _loc1_]["pofileMc"]["userInfoMc"].visible = false;
            _loc2_["teamA_" + _loc1_]["pofileMc"]["hostMc"].visible = false;
            _loc2_["teamB_" + _loc1_].gotoAndStop("dim");
            _loc2_["teamB_" + _loc1_]["pofileMc"]["noPlayer"].visible = false;
            _loc2_["teamB_" + _loc1_]["pofileMc"]["readyTxt"].visible = false;
            _loc2_["teamB_" + _loc1_]["pofileMc"]["userInfoMc"].visible = false;
            _loc2_["teamB_" + _loc1_]["pofileMc"]["hostMc"].visible = false;
            _loc1_--;
         }
         var _loc3_:int = 1;
         while(_loc3_ <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[_loc3_] != "")
            {
               _loc2_["teamA_" + _loc3_].gotoAndStop("normal");
               _loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"].gotoAndStop("normal");
               _loc2_["teamA_" + _loc3_]["pofileMc"]["noPlayer"].visible = false;
               _loc2_["teamA_" + _loc3_]["pofileMc"]["hostMc"].visible = false;
               _loc2_["teamA_" + _loc3_]["pofileMc"]["readyTxt"].visible = false;
               if(Central.main.PvpPlayerPost == "host")
               {
                  if(Central.main.PvpPRTeamA[_loc3_] != Central.main.getMainChar().getDBChar().character_id)
                  {
                     _loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = true;
                     Central.main.initButton(_loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"],this.onClickKickPlayer,this.langArr[13]);
                  }
                  else
                  {
                     _loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = false;
                  }
               }
               else
               {
                  _loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = false;
               }
            }
            else
            {
               _loc2_["teamA_" + _loc3_].gotoAndStop("normal");
               _loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
               _loc2_["teamA_" + _loc3_]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[42];
               _loc2_["teamA_" + _loc3_]["pofileMc"]["noPlayer"].visible = true;
               _loc2_["teamA_" + _loc3_]["pofileMc"]["hostMc"].visible = false;
               _loc2_["teamA_" + _loc3_]["pofileMc"]["readyTxt"].visible = false;
            }
            if(Central.main.PvpPRTeamB[_loc3_] != "")
            {
               _loc2_["teamB_" + _loc3_].gotoAndStop("normal");
               _loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"].gotoAndStop("normal");
               _loc2_["teamB_" + _loc3_]["pofileMc"]["noPlayer"].visible = false;
               _loc2_["teamB_" + _loc3_]["pofileMc"]["hostMc"].visible = false;
               _loc2_["teamB_" + _loc3_]["pofileMc"]["readyTxt"].visible = false;
               if(Central.main.PvpPlayerPost == "host")
               {
                  if(Central.main.PvpPRTeamB[_loc3_] != Central.main.getMainChar().getDBChar().character_id)
                  {
                     _loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = true;
                     Central.main.initButton(_loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"],this.onClickKickPlayer,this.langArr[13]);
                  }
                  else
                  {
                     _loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = false;
                  }
               }
               else
               {
                  _loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = false;
               }
            }
            else
            {
               _loc2_["teamB_" + _loc3_].gotoAndStop("normal");
               _loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
               _loc2_["teamB_" + _loc3_]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[20];
               _loc2_["teamB_" + _loc3_]["pofileMc"]["noPlayer"].visible = true;
               _loc2_["teamB_" + _loc3_]["pofileMc"]["hostMc"].visible = false;
               _loc2_["teamB_" + _loc3_]["pofileMc"]["readyTxt"].visible = false;
            }
            _loc3_++;
         }
      }
      
      private function setUpWaitingRoom(param1:MovieClip) : void
      {
         this.debugArr.push("setUpWaitingRoom");
         param1["detailBox"]["roomId"].text = this.langArr[34];
         param1["detailBox"]["roomIdTxt"].text = Central.main.PvpGameId;
         Central.main.PvpPVMode;
         if(Central.main.PvpPlayerPost == "join")
         {
            param1["detailBox"]["roomPassword"].visible = false;
            param1["detailBox"]["roomPwTxt"].visible = false;
            param1["detailBox"]["startBtn"]["join_btn"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"].visible = false;
            param1["detailBox"]["startBtn"]["join_btn"]["team_mode"].visible = true;
            param1["detailBox"]["startBtn"]["join_btn"]["team_mode"].text = this.langArr[38];
            param1["detailBox"]["startBtn"]["join_btn"]["btnReady"].visible = true;
            param1["detailBox"]["startBtn"]["join_btn"]["team_mode_txt"].visible = true;
            param1["detailBox"]["startBtn"]["join_btn"]["team_mode_txt"].text = Central.main.PvpPVMode + " VS " + Central.main.PvpPVMode;
            param1["detailBox"]["startBtn"]["join_btn"]["team_shuffle"].visible = false;
            Central.main.initButton(param1["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onClickReady,this.langArr[14]);
         }
         if(Central.main.PvpPlayerPost == "host")
         {
            param1["detailBox"]["roomPassword"].text = this.langArr[35];
            if(Central.main.PvpPassword == "")
            {
               param1["detailBox"]["roomPwTxt"].text = this.langArr[37];
            }
            else
            {
               param1["detailBox"]["roomPwTxt"].text = Central.main.PvpPassword;
            }
            param1["detailBox"]["startBtn"]["join_btn"].visible = false;
            param1["detailBox"]["startBtn"]["host_btn"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"]["btnStart"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"]["team_option"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"]["team_option"].text = this.langArr[32];
            param1["detailBox"]["startBtn"]["host_btn"]["team_mode"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"]["team_mode"].text = this.langArr[31];
            param1["detailBox"]["startBtn"]["host_btn"]["manualBtn"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"]["team_mode_txt"].visible = true;
            param1["detailBox"]["startBtn"]["host_btn"]["team_mode_txt"].text = Central.main.PvpPVMode + " VS " + Central.main.PvpPVMode;
            param1["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_off"].visible = false;
            param1["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_on"].visible = false;
            param1["detailBox"]["startBtn"]["host_btn"]["btnStart"].filters = [this.dimFilter];
            this.updateManualBtn();
            Central.main.initButton(param1["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
            Central.main.disableButton(param1["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
         }
      }
      
      private function updateManualBtn() : void
      {
         if(this.checkcanManualOrNot())
         {
            this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["manualBtn"].filters = null;
            Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["manualBtn"],this.onClickManual,this.langArr[33]);
         }
         else
         {
            this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["manualBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["manualBtn"],this.onClickManual,this.langArr[33]);
         }
      }
      
      private function onClickOnShuffle(param1:MouseEvent) : void
      {
         this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_off"].visible = false;
         this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_on"].visible = true;
         Central.main.PvpShuffleMode = true;
         var _loc2_:int = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            this["waitingRoomPanel"]["teamA_" + String(_loc2_)]["pofileMc"]["shuffle_mc"].gotoAndStop("shuffleOn");
            this["waitingRoomPanel"]["teamB_" + String(_loc2_)]["pofileMc"]["shuffle_mc"].gotoAndStop("shuffleOn");
            _loc2_++;
         }
         Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_off"],this.onClickOnShuffle,this.langArr[40]);
         Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_on"],this.onClickOffShuffle,this.langArr[39]);
      }
      
      private function onClickOffShuffle(param1:MouseEvent) : void
      {
         this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_off"].visible = true;
         this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_on"].visible = false;
         Central.main.PvpShuffleMode = false;
         var _loc2_:int = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            this["waitingRoomPanel"]["teamA_" + String(_loc2_)]["pofileMc"]["shuffle_mc"].gotoAndStop("shuffleOff");
            this["waitingRoomPanel"]["teamB_" + String(_loc2_)]["pofileMc"]["shuffle_mc"].gotoAndStop("shuffleOff");
            _loc2_++;
         }
         Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_on"],this.onClickOffShuffle,this.langArr[39]);
         Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["shuffleBtn_off"],this.onClickOnShuffle,this.langArr[40]);
      }
      
      private function onClickManual(param1:MouseEvent) : void
      {
         if(this.checkcanManualOrNot())
         {
            Central.main.socket.startSetTeam();
            this.clickManal = true;
            this.showWaitingList = true;
            this.manualWaitingList();
            this["waitingRoomPanel"].gotoAndPlay("choose");
         }
      }
      
      public function hostStartSetTeam() : void
      {
         this.debugArr.push("hostStartSetTeam");
         if(Central.main.PvpPlayerPost == "join")
         {
            this.loadingMcShow = true;
            this["waitingRoomPanel"]["loadingShuffleMc"].gotoAndPlay("show");
         }
      }
      
      private function manualWaitingList() : void
      {
         this.debugArr.push("manualWaitingList");
         var _loc1_:String = Central.main.getMainChar().getDBChar().character_id;
         var _loc2_:Object = {};
         this.waitingList = [];
         this.otherPvpPlayer = {};
         this.otherPvpPlayerNum = 1;
         var _loc3_:int = 0;
         while(_loc3_ < Central.main.PvpAllPlayer.length)
         {
            if(Boolean(Central.main.PvpAllPlayer[_loc3_] && Central.main.PvpAllPlayer[_loc3_] != null) && Boolean(Central.main.PvpAllPlayer[_loc3_] != "") && Central.main.PvpAllPlayer[_loc3_] != _loc1_)
            {
               this.waitingList.push(Central.main.PvpAllPlayer[_loc3_]);
               this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[Central.main.PvpAllPlayer[_loc3_]];
               ++this.otherPvpPlayerNum;
            }
            _loc3_++;
         }
         var _loc4_:int = 1;
         while(_loc4_ <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[_loc4_] != _loc1_)
            {
               Central.main.PvpPRTeamA[_loc4_] = "";
            }
            if(Central.main.PvpPRTeamB[_loc4_] != _loc1_)
            {
               Central.main.PvpPRTeamB[_loc4_] = "";
            }
            if(Boolean(this.finalTeamACharObj[_loc4_]) && this.finalTeamACharObj[_loc4_].getData(DBCharacterData.ID) != _loc1_)
            {
               this.finalTeamACharObj[_loc4_] = null;
            }
            if(Boolean(this.finalTeamBCharObj[_loc4_]) && this.finalTeamBCharObj[_loc4_].getData(DBCharacterData.ID) != _loc1_)
            {
               this.finalTeamBCharObj[_loc4_] = null;
            }
            _loc4_++;
         }
         this.setUpPvpAllPlayers();
      }
      
      private function checkcanManualOrNot() : Boolean
      {
         this.debugArr.push("checkcanManualOrNot");
         var _loc1_:int = 1;
         while(_loc1_ <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[_loc1_] != "" && Central.main.PvpPRTeamA[_loc1_] != Central.main.getMainChar().getDBChar().character_id)
            {
               return true;
            }
            if(Central.main.PvpPRTeamB[_loc1_] != "" && Central.main.PvpPRTeamB[_loc1_] != Central.main.getMainChar().getDBChar().character_id)
            {
               Out.debug("checkcanManualOrNot :: ","return true");
               return true;
            }
            _loc1_++;
         }
         Out.debug("checkcanManualOrNot :: ","return false");
         return false;
      }
      
      private function loadSelfSwfForPrivate(param1:String = null) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         this.debugArr.push("loadSelfSwfForPrivate");
         var _loc6_:* = Central.main.getMainChar();
         var _loc7_:MovieClip = this["waitingRoomPanel"];
         var _loc8_:Boolean = false;
         var _loc9_:Array = ["wind","fire","lightning","earth","water"];
         var _loc10_:Array = new Array();
         if(Central.main.PvpPlayerPost == "join")
         {
            _loc6_.playStand();
            _loc4_ = 1;
            while(_loc4_ <= Central.main.PvpPVMode)
            {
               if(Central.main.PvpPRTeamA[_loc4_] == Central.main.getMainChar().getDBChar().character_id)
               {
                  _loc5_ = "A";
                  _loc8_ = true;
               }
               else if(Central.main.PvpPRTeamB[_loc4_] == Central.main.getMainChar().getDBChar().character_id)
               {
                  _loc5_ = "B";
                  _loc8_ = true;
               }
               if(_loc8_)
               {
                  GF.removeAllChild(this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["holder"]);
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["noPlayer"].visible = false;
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"].gotoAndStop("normal");
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_].gotoAndStop("selected");
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["hostMc"].visible = false;
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["holder"].addChild(_loc6_.getSwf());
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["char_name"].text = Central.main.getMainChar().getDBChar().character_name;
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["charLevelMC"]["levelTxt"].text = Central.main.getMainChar().getDBChar().character_level;
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["rankIcon"].gotoAndStop(Central.main.getMainChar().getData(DBCharacterData.RANK));
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["kickBtn"].visible = false;
                  if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                  {
                     this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["emblemIcon"].visible = true;
                  }
                  else
                  {
                     this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["emblemIcon"].visible = false;
                  }
                  _loc2_ = 0;
                  for(; _loc2_ < _loc9_.length; _loc2_++)
                  {
                     if(!Central.main.getMainChar().hasSkillType(_loc9_[_loc2_]))
                     {
                        continue;
                     }
                     switch(_loc9_[_loc2_])
                     {
                        case "wind":
                           _loc10_.push(_loc9_[_loc2_]);
                           break;
                        case "fire":
                           _loc10_.push(_loc9_[_loc2_]);
                           break;
                        case "lightning":
                           _loc10_.push(_loc9_[_loc2_]);
                           break;
                        case "earth":
                           _loc10_.push(_loc9_[_loc2_]);
                           break;
                        case "water":
                           _loc10_.push(_loc9_[_loc2_]);
                     }
                  }
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn1"].visible = true;
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = true;
                  this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = true;
                  _loc3_ = 0;
                  while(_loc3_ < _loc10_.length)
                  {
                     this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn" + (_loc3_ + 1)].gotoAndStop(_loc10_[_loc3_]);
                     _loc3_++;
                  }
                  switch(_loc10_.length)
                  {
                     case 0:
                        this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn1"].visible = false;
                        this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = false;
                        this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = false;
                        break;
                     case 1:
                        this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = false;
                        this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = false;
                        break;
                     case 2:
                        this["waitingRoomPanel"]["team" + _loc5_ + "_" + _loc4_]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = false;
                  }
                  _loc8_ = false;
               }
               _loc4_++;
            }
         }
         else if(Central.main.PvpPlayerPost == "host")
         {
            _loc6_.playStand();
            _loc7_["teamA_1"]["pofileMc"]["holder"].addChild(_loc6_.getSwf());
            _loc7_["teamA_1"]["pofileMc"]["hostMc"].visible = true;
            _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["char_name"].text = Central.main.getMainChar().getDBChar().character_name;
            _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["charLevelMC"]["levelTxt"].text = Central.main.getMainChar().getDBChar().character_level;
            _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["rankIcon"].gotoAndStop(Central.main.getMainChar().getData(DBCharacterData.RANK));
            _loc7_["teamA_1"].gotoAndStop("selected");
            if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
            {
               this["waitingRoomPanel"]["teamA_1"]["pofileMc"]["userInfoMc"]["emblemIcon"].visible = true;
            }
            else
            {
               this["waitingRoomPanel"]["teamA_1"]["pofileMc"]["userInfoMc"]["emblemIcon"].visible = false;
            }
            _loc2_ = 0;
            for(; _loc2_ < _loc9_.length; _loc2_++)
            {
               if(!Central.main.getMainChar().hasSkillType(_loc9_[_loc2_]))
               {
                  continue;
               }
               switch(_loc9_[_loc2_])
               {
                  case "wind":
                     _loc10_.push(_loc9_[_loc2_]);
                     break;
                  case "fire":
                     _loc10_.push(_loc9_[_loc2_]);
                     break;
                  case "lightning":
                     _loc10_.push(_loc9_[_loc2_]);
                     break;
                  case "earth":
                     _loc10_.push(_loc9_[_loc2_]);
                     break;
                  case "water":
                     _loc10_.push(_loc9_[_loc2_]);
               }
            }
            _loc3_ = 0;
            while(_loc3_ < _loc10_.length)
            {
               _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn" + (_loc3_ + 1)].gotoAndStop(_loc10_[_loc3_]);
               _loc3_++;
            }
            _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn1"].visible = true;
            _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = true;
            _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = true;
            switch(_loc10_.length)
            {
               case 0:
                  _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn1"].visible = false;
                  _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = false;
                  _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = false;
                  break;
               case 1:
                  _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = false;
                  _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = false;
                  break;
               case 2:
                  _loc7_["teamA_1"]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = false;
            }
         }
      }
      
      private function loadOtherCharSwfForPrivate(param1:String) : void
      {
         this.debugArr.push("loadOtherCharSwfForPrivate");
         Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),param1,true],this.onAmfGetCharacterResult);
      }
      
      private function setUpTeamPost() : void
      {
         var swf:MovieClip = null;
         var i:int = 0;
         var p:int = 0;
         i = 0;
         p = 0;
         var haveUser:Boolean = false;
         var team:String = null;
         var char:* = undefined;
         var bAccountTypePremium:Boolean = false;
         var bCharIsHost:Boolean = false;
         var SKILL_TYPE:Array = null;
         var ramArr:Array = null;
         var r:int = 0;
         var j:int = 0;
         var kickId:String = null;
         if(this["waitingRoomPanel"] == null)
         {
            return;
         }
         this.debugArr.push("setUpTeamPost");
         swf = null;
         try
         {
            Central.main.pvpPlayerStatus = "waiting";
            Out.debug(this,"PvpPvMode >> " + Central.main.PvpPvMode);
            i = 1;
            while(i <= Central.main.PvpPVMode)
            {
               this["waitingRoomPanel"]["teamA_" + String(i)].gotoAndStop("normal");
               this["waitingRoomPanel"]["teamB_" + String(i)].gotoAndStop("normal");
               i++;
            }
            this.loadSelfSwfForPrivate();
            Out.debug(this,"otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer) + ", this.otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
            i = 1;
            while(i < this.otherPvpPlayerNum)
            {
               p = 1;
               while(p <= Central.main.PvpPVMode)
               {
                  if(this.otherPvpPlayer[i] != null)
                  {
                     haveUser = false;
                     team = "";
                     Out.debug("setUpTeamPost :: ","this.otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer));
                     Out.debug("setUpTeamPost :: ","i >> " + i);
                     Out.debug("setUpTeamPost :: ","p >> " + p);
                     if(Boolean(Central.main.PvpPRTeamA[p]) && this.otherPvpPlayer[i].getData(DBCharacterData.ID) == Central.main.PvpPRTeamA[p])
                     {
                        team = "A";
                        haveUser = true;
                     }
                     else if(Central.main.PvpPRTeamA[p] == "")
                     {
                        GF.removeAllChild(this["waitingRoomPanel"]["teamA_" + p]["pofileMc"]["holder"]);
                        Out.debug("setupTeamPost :: ","remove teamA ");
                        this["waitingRoomPanel"]["teamA_" + p]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
                        this["waitingRoomPanel"]["teamA_" + p]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[42];
                        this["waitingRoomPanel"]["teamA_" + p]["pofileMc"]["noPlayer"].visible = true;
                     }
                     if(Boolean(Central.main.PvpPRTeamB[p]) && this.otherPvpPlayer[i].getData(DBCharacterData.ID) == Central.main.PvpPRTeamB[p])
                     {
                        team = "B";
                        haveUser = true;
                     }
                     else if(Central.main.PvpPRTeamB[p] == "")
                     {
                        GF.removeAllChild(this["waitingRoomPanel"]["teamB_" + p]["pofileMc"]["holder"]);
                        this["waitingRoomPanel"]["teamB_" + p]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
                        this["waitingRoomPanel"]["teamB_" + p]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[20];
                        this["waitingRoomPanel"]["teamB_" + p]["pofileMc"]["noPlayer"].visible = true;
                     }
                     if(haveUser)
                     {
                        Out.debug("setUpTeamPost :: ","this.otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer));
                        char = this.otherPvpPlayer[i];
                        Out.debug("setUpTeamPost :: ","i >> " + i);
                        Out.debug("setUpTeamPost :: ","this.otherPvpPlayer[i] >> " + this.otherPvpPlayer[i]);
                        Out.debug("setUpTeamPost :: ","char.getCharacterName >> " + char.getCharacterName());
                        char.playStand();
                        swf = char.getSwf();
                        GF.removeAllChild(this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["holder"]);
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"].gotoAndStop("normal");
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["noPlayer"].visible = false;
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["holder"].addChild(swf);
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["char_name"].text = char.getCharacterName();
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["charLevelMC"]["levelTxt"].text = char.getData("character_level");
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["rankIcon"].gotoAndStop(char.getData(DBCharacterData.RANK));
                        bAccountTypePremium = Central.main.charAccountType[char.getData(DBCharacterData.ID)] == Central.main.account.PREMIUM;
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["emblemIcon"].visible = bAccountTypePremium;
                        bCharIsHost = char.getData(DBCharacterData.ID) == Central.main.PvpPRHostId;
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["hostMc"].visible = bCharIsHost;
                        if(Central.main.PvpPlayerPost == "host")
                        {
                           kickId = this.otherPvpPlayer[i].getData(DBCharacterData.ID);
                           this["waitingRoomPanel"]["team" + team + "_" + p].kickId = "";
                           this["waitingRoomPanel"]["team" + team + "_" + p].kickId = kickId;
                           this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["kickBtn"].visible = true;
                           Central.main.initButton(this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["kickBtn"],this.onClickKickPlayer,this.langArr[13]);
                        }
                        else if(Central.main.PvpPlayerPost == "join")
                        {
                           this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["kickBtn"].visible = false;
                        }
                        SKILL_TYPE = ["wind","fire","lightning","earth","water"];
                        ramArr = [];
                        r = 0;
                        while(r < SKILL_TYPE.length)
                        {
                           if(char.hasSkillType(SKILL_TYPE[r]))
                           {
                              ramArr.push(SKILL_TYPE[r]);
                           }
                           r++;
                        }
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["skillBtn1"].visible = ramArr.length > 0;
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["skillBtn2"].visible = ramArr.length > 1;
                        this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["skillBtn3"].visible = ramArr.length > 2;
                        j = 0;
                        while(j < ramArr.length)
                        {
                           this["waitingRoomPanel"]["team" + team + "_" + p]["pofileMc"]["userInfoMc"]["skillBtn" + (j + 1)].gotoAndStop(ramArr[j]);
                           j++;
                        }
                     }
                  }
                  p++;
               }
               i++;
            }
            this.setUpTeamPostFinish();
         }
         catch(e:Error)
         {
            Central.main.hideAmfLoading();
            Central.main.showOk("You have Disconnect from room, Please try again",hostCloseRoom(false));
            Out.debug(this,"DebugArr >> " + debugArr);
            Out.debug(this,"onAmfGetCharacterResult >> " + e.getStackTrace());
            Out.debug(this,"otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer) + ", this.otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
            Out.debug(this,"this.frame >> " + this.currentFrame);
            debugArr.push(" /stack/ " + e.getStackTrace() + " // ");
            debugArr.push(" /otherplayer/ " + GF.printObject(this.otherPvpPlayer) + " // ");
            debugArr.push(" /i/ " + i + " // ");
            debugArr.push(" /p/ " + p + " // ");
         }
      }
      
      private function setUpTeamPostFinish() : void
      {
         Out.debug(this,"setUpTeamPostFinish >> ");
         this.debugArr.push("setUpTeamPostFinish");
         this.updateManualBtn();
         var _loc1_:MovieClip = this["waitingRoomPanel"];
         if(Central.main.PvpPlayerPost == "host")
         {
            _loc1_.gotoAndPlay("closeChoose");
         }
         if(Central.main.PvpPlayerPost == "join")
         {
            if(this.waitingSetPost)
            {
               this.waitingSetPost = false;
            }
            else if(this.setPostAlready)
            {
               this.resetOtherPlayerDetail();
               if(this.loadingMcShow == false)
               {
                  _loc1_["loadingShuffleMc"].gotoAndPlay("close");
               }
            }
         }
      }
      
      public function onWaitingRoom(param1:MovieClip = null) : void
      {
         this.debugArr.push("onWaitingRoom");
         param1.stop();
         if(Central.main.PvpPlayerPost == "join")
         {
            if(this.backFormBattle != true)
            {
               this.loadingMcShow = true;
               this["waitingRoomPanel"]["loadingShuffleMc"].gotoAndPlay("show");
            }
            else
            {
               this.backFormBattle = false;
            }
         }
         if(!param1["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            param1["btnClose"].addEventListener(MouseEvent.CLICK,this.closeWaitingRoom);
         }
         Central.main.initButton(param1["bugBtn"],this.gotoSupport,null);
         param1["bugBtn"].visible = false;
         this.chatPlace = "waiting";
         param1["detailBox"]["chatBoxMc"]["chatInputMc"].addEventListener(KeyboardEvent.KEY_UP,this.chatInputHandler);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.font = "Arial";
         _loc2_.size = 14;
         param1["detailBox"]["chatBoxMc"]["chatDisplayMc"].setStyle("textFormat",_loc2_);
      }
      
      private function resetOtherPlayerDetail() : void
      {
         this.debugArr.push("resetOtherPlayerDetail");
         this.setCharIntoFinal();
         this.otherPvpPlayer = {};
         this.otherPvpPlayerNum = 1;
      }
      
      private function setCharIntoFinal() : void
      {
         var _loc1_:int = 0;
         this.debugArr.push("setCharIntoFinal");
         Out.debug("setCharIntoFinal B4:: ","this.otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer));
         Out.debug("setCharIntoFinal B4:: ","this.otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
         Out.debug("setCharIntoFinal B4:: ","Central.main.PvpBackUpCharObj >> " + GF.printObject(Central.main.PvpBackUpCharObj));
         Out.debug("setCharIntoFinal B4:: ","Central.main.PvpPRTeamA >> " + GF.printObject(Central.main.PvpPRTeamA));
         Out.debug("setCharIntoFinal B4:: ","Central.main.PvpPRTeamB >> " + GF.printObject(Central.main.PvpPRTeamB));
         var _loc2_:int = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            _loc1_ = 1;
            while(_loc1_ <= this.otherPvpPlayerNum)
            {
               if(Boolean(this.otherPvpPlayer[_loc1_]) && this.otherPvpPlayer[_loc1_] != null)
               {
                  Out.debug(" :: ","this.otherPvpPlayer[k].getData(DBCharacterData.ID) >> " + this.otherPvpPlayer[_loc1_].getData(DBCharacterData.ID));
                  Out.debug(" :: ","k >> " + _loc1_);
                  Central.main.PvpBackUpCharObj[this.otherPvpPlayer[_loc1_].getData(DBCharacterData.ID)] = this.otherPvpPlayer[_loc1_];
                  if(this.otherPvpPlayer[_loc1_].getData(DBCharacterData.ID) == Central.main.PvpPRTeamA[_loc2_])
                  {
                     this.finalTeamACharObj[_loc2_] = this.otherPvpPlayer[_loc1_];
                  }
                  if(this.otherPvpPlayer[_loc1_].getData(DBCharacterData.ID) == Central.main.PvpPRTeamB[_loc2_])
                  {
                     this.finalTeamBCharObj[_loc2_] = this.otherPvpPlayer[_loc1_];
                  }
                  Out.debug(" :: ","Central.main.PvpBackUpCharObj[this.otherPvpPlayer[k].getData(DBCharacterData.ID)] >> " + Central.main.PvpBackUpCharObj[this.otherPvpPlayer[_loc1_].getData(DBCharacterData.ID)]);
               }
               _loc1_++;
            }
            _loc2_++;
         }
         Out.debug("setCharIntoFinal after:: ","Central.main.PvpPRTeamA >> " + GF.printObject(Central.main.PvpBackUpCharObj));
      }
      
      public function onShowLoadingShuffle(param1:MovieClip) : void
      {
         Out.debug(this,"onShowLoadingShuffle");
         this["popUpJoinRoom"].gotoAndPlay(Timeline.EXIT);
         this["mcRoomList"].gotoAndPlay(Timeline.EXIT);
         this.debugArr.push("onShowLoadingShuffle");
         param1.stop();
         Central.main.initButton(param1["panelMc"]["BackToLobbyBtn"],this.onCloseLoadingShuffle,this.langArr[41]);
         param1["panelMc"]["waitingHost"].text = this.langArr[30];
      }
      
      private function onCloseLoadingShuffle(param1:MouseEvent) : void
      {
         this.debugArr.push("onCloseLoadingShuffle");
         this["waitingRoomPanel"]["loadingShuffleMc"].gotoAndPlay("close");
         this.onCloseWaiting();
      }
      
      public function onWaitingList(param1:MovieClip) : void
      {
         this.debugArr.push("onWaitingList");
         param1.stop();
         this.checkCanConfirm();
      }
      
      private function showCharOnWaitingList() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         this.debugArr.push("showCharOnWaitingList");
         var _loc7_:MovieClip = new MovieClip();
         this.isShowWaiting = 0;
         Out.debug("showCharOnWaitingList ::","waitingList >> " + this.waitingList);
         var _loc8_:int = 0;
         while(_loc8_ < this.waitingList.length)
         {
            Out.debug("showCharOnWaitingList :: ","waitingList[i] >> " + this.waitingList[_loc8_]);
            Out.debug("showCharOnWaitingList :: ","this.otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
            _loc2_ = 1;
            for(; _loc2_ < this.otherPvpPlayerNum; _loc2_++)
            {
               Out.debug("showCharOnWaitingList :: ","this.otherPvpPlayer[c].getData(DBCharacterData.ID) >> " + this.otherPvpPlayer[_loc2_].getData(DBCharacterData.ID));
               if(this.waitingList[_loc8_] != this.otherPvpPlayer[_loc2_].getData(DBCharacterData.ID))
               {
                  continue;
               }
               ++this.isShowWaiting;
               if(this.checkCharaInTeamAlready(this.waitingList[_loc8_]))
               {
                  continue;
               }
               Out.debug("showCharOnWaitingList :: ","i >> " + _loc8_);
               Out.debug("showCharOnWaitingList :: ","c >> " + _loc2_);
               Out.debug("showCharOnWaitingList :: ","otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
               _loc1_ = this.otherPvpPlayer[_loc2_];
               _loc1_.playStand();
               _loc7_ = new MovieClip();
               _loc7_ = _loc1_.getSwf();
               GF.removeAllChild(this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["holder"]);
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["holder"].addChild(_loc7_);
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["char_name"].text = _loc1_.getCharacterName();
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["charLevelMC"]["levelTxt"].text = _loc1_.getData("character_level");
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["rankIcon"].gotoAndStop(_loc1_.getData(DBCharacterData.RANK));
               if(Central.main.charAccountType[_loc1_.getData(DBCharacterData.ID)] == Central.main.account.PREMIUM)
               {
                  this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["emblemIcon"].visible = true;
               }
               else
               {
                  this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["emblemIcon"].visible = false;
               }
               _loc3_ = ["wind","fire","lightning","earth","water"];
               _loc4_ = new Array();
               _loc5_ = 0;
               for(; _loc5_ < _loc3_.length; _loc5_++)
               {
                  if(!_loc1_.hasSkillType(_loc3_[_loc5_]))
                  {
                     continue;
                  }
                  switch(_loc3_[_loc5_])
                  {
                     case "wind":
                        _loc4_.push(_loc3_[_loc5_]);
                        break;
                     case "fire":
                        _loc4_.push(_loc3_[_loc5_]);
                        break;
                     case "lightning":
                        _loc4_.push(_loc3_[_loc5_]);
                        break;
                     case "earth":
                        _loc4_.push(_loc3_[_loc5_]);
                        break;
                     case "water":
                        _loc4_.push(_loc3_[_loc5_]);
                  }
               }
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn1"].visible = true;
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn2"].visible = true;
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn3"].visible = true;
               _loc6_ = 0;
               while(_loc6_ < _loc4_.length)
               {
                  this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn" + (_loc6_ + 1)].gotoAndStop(_loc4_[_loc6_]);
                  _loc6_++;
               }
               switch(_loc4_.length)
               {
                  case 0:
                     this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn1"].visible = false;
                     this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn2"].visible = false;
                     this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn3"].visible = false;
                     break;
                  case 1:
                     this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn2"].visible = false;
                     this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn3"].visible = false;
                     break;
                  case 2:
                     this["waitingRoomPanel"]["waitingList"]["waiting_" + String(this.isShowWaiting)]["skillBtn3"].visible = false;
               }
            }
            _loc8_++;
         }
         this.checkCanPutWaitingChar();
      }
      
      private function checkCharInCharacterListAlready(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         this.debugArr.push("checkCharInCharacterListAlready");
         Out.debug("checkCharInCharacterListAlready :: ","check charId >> " + param1);
         Out.debug("checkCharInCharacterListAlready :: ","check characterList >> " + this.characterList);
         _loc2_ = 0;
         while(_loc2_ < this.characterList.length)
         {
            if(this.characterList[_loc2_] == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      private function checkCharaInTeamAlready(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         this.debugArr.push("checkCharaInTeamAlready");
         _loc2_ = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[_loc2_] == param1)
            {
               return true;
            }
            if(Central.main.PvpPRTeamB[_loc2_] == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      private function updateWaitingList() : void
      {
         this.debugArr.push("updateWaitingList");
         var _loc1_:Array = [];
         var _loc2_:Object = {};
         var _loc3_:int = 1;
         var _loc4_:int = 1;
         while(_loc4_ <= this.otherPvpPlayerNum)
         {
            if(this.otherPvpPlayer[_loc4_] != null)
            {
               _loc2_[_loc3_] = this.otherPvpPlayer[_loc4_];
               _loc1_.push(_loc2_[_loc3_].getData(DBCharacterData.ID));
               _loc3_++;
            }
            _loc4_++;
         }
         this.waitingList = [];
         this.otherPvpPlayer = {};
         this.otherPvpPlayerNum = 1;
         this.waitingList = _loc1_;
         this.otherPvpPlayer = _loc2_;
         this.otherPvpPlayerNum = _loc3_;
         this.setUpWaitingList();
         this.showCharOnWaitingList();
      }
      
      public function setUpWaitingList(param1:MovieClip = null) : void
      {
         var _loc2_:* = 0;
         this.debugArr.push("setUpWaitingList");
         if(this.setUpWaitingListModifyPrivateRoom == false)
         {
            this.modifyPrivateRoom();
            this.setUpWaitingListModifyPrivateRoom = true;
         }
         _loc2_ = 0;
         while(_loc2_ < Central.main.PvpPVMode * 2 - 1)
         {
            this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_ + 1)].visible = true;
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.waitingList.length)
         {
            if(this.checkCharaInTeamAlready(this.waitingList[_loc2_]) == true)
            {
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_ + 1)].visible = false;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < Central.main.PvpPVMode * 2 - 1)
         {
            if(!(!this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_ + 1)].nowPushId || this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_ + 1)].nowPushId == null))
            {
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_ + 1)].nowPushId = null;
            }
            _loc2_++;
         }
         this["waitingRoomPanel"]["waitingList"]["confirmBtn"].visible = true;
         Central.main.initButton(this["waitingRoomPanel"]["waitingList"]["confirmBtn"],this.onConfirmSet,ButtonData.CONFIRM);
         this["waitingRoomPanel"]["waitingList"]["confirmBtn"].visible = false;
         if(this.waitingList.length > 0)
         {
            Out.debug("setUpWaitingList :: ","waitingList.length >> " + this.waitingList.length);
            _loc2_ = 5;
            while(_loc2_ > this.waitingList.length)
            {
               Out.debug("setUpWaitingList :: ","i >> " + _loc2_);
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_)].visible = false;
               _loc2_--;
            }
            _loc2_ = 1;
            while(_loc2_ <= 3)
            {
               if(!this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].side || this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].side == null)
               {
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].visible = false;
               }
               else if(Boolean(this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].side) || this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].side == "A")
               {
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].visible = true;
               }
               if(!this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].side || this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].side == null)
               {
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].visible = false;
               }
               else if(Boolean(this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].side) || this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].side == "B")
               {
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].visible = true;
               }
               _loc2_++;
            }
            _loc2_ = 1;
            while(_loc2_ <= Central.main.PvpPVMode)
            {
               if(Central.main.PvpPRTeamA[_loc2_] == "")
               {
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc2_].visible = false;
               }
               if(Central.main.PvpPRTeamB[_loc2_] == "")
               {
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc2_].visible = false;
               }
               _loc2_++;
            }
            if(this.clickManal == true)
            {
               this.showCharOnWaitingList();
            }
            this.checkCanPutWaitingChar();
            this.checkCanConfirm();
            return;
         }
         _loc2_ = 5;
         while(_loc2_ > this.waitingList.length)
         {
            this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc2_)].visible = false;
            _loc2_--;
         }
         this.resetWaitingListVar();
         this.checkCanPutWaitingChar();
         this.onConfirmSet();
         this["waitingRoomPanel"].gotoAndPlay("closeChoose");
      }
      
      private function checkCanPutWaitingChar() : void
      {
         var teamAUser:int = 0;
         var teamBUser:int = 0;
         var AalreadyHaveUser:Boolean = false;
         var BalreadyHaveUser:Boolean = false;
         var mainCharId:String = null;
         var ApushBackListID:String = null;
         var BpushBackListID:String = null;
         var i:int = 0;
         ApushBackListID = null;
         BpushBackListID = null;
         this.debugArr.push("checkCanPutWaitingChar");
         teamAUser = 0;
         teamBUser = 0;
         AalreadyHaveUser = false;
         BalreadyHaveUser = false;
         mainCharId = Central.main.getMainChar().getDBChar().character_id;
         i = 1;
         while(i <= Central.main.PvpPVMode)
         {
            this["waitingRoomPanel"]["teamA_" + String(i)].gotoAndStop("normal");
            this["waitingRoomPanel"]["teamB_" + String(i)].gotoAndStop("normal");
            i++;
         }
         i = 1;
         while(i <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[i] != "")
            {
               teamAUser++;
               if(Central.main.PvpPRTeamA[i] != mainCharId)
               {
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + i].visible = true;
                  ApushBackListID = Central.main.PvpPRTeamA[i];
                  if(!this["waitingRoomPanel"]["waitingList"]["teamABack_" + i]["backBtn"].hasEventListener(MouseEvent.CLICK))
                  {
                     this["waitingRoomPanel"]["waitingList"]["teamABack_" + i]["backBtn"].addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):*
                     {
                        pushAlreadySetToWaitingList(ApushBackListID);
                     });
                  }
               }
            }
            else
            {
               GF.removeAllChild(this["waitingRoomPanel"]["teamA_" + String(i)]["pofileMc"]["holder"]);
               Out.debug("checkCanPutWaitingChar :: ","remove teamA ");
               this["waitingRoomPanel"]["teamA_" + String(i)]["pofileMc"]["noPlayer"].visible = true;
               if(!AalreadyHaveUser)
               {
                  this["waitingRoomPanel"]["teamA_" + String(i)].gotoAndStop("choose_team");
                  this.readyToPushA = String(i);
                  AalreadyHaveUser = true;
               }
               else
               {
                  this["waitingRoomPanel"]["teamA_" + String(i)].gotoAndStop("normal");
               }
            }
            if(Central.main.PvpPRTeamB[i] != "")
            {
               teamBUser++;
               if(Central.main.PvpPRTeamB[i] != mainCharId)
               {
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + i].visible = true;
                  Out.debug(" :: ","Central.main.PvpPRTeamB[i] >> " + Central.main.PvpPRTeamB[i]);
                  BpushBackListID = Central.main.PvpPRTeamB[i];
                  if(!this["waitingRoomPanel"]["waitingList"]["teamBBack_" + i]["backBtn"].hasEventListener(MouseEvent.CLICK))
                  {
                     this["waitingRoomPanel"]["waitingList"]["teamBBack_" + i]["backBtn"].addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):*
                     {
                        pushAlreadySetToWaitingList(BpushBackListID);
                     });
                  }
               }
            }
            else
            {
               GF.removeAllChild(this["waitingRoomPanel"]["teamB_" + String(i)]["pofileMc"]["holder"]);
               this["waitingRoomPanel"]["teamB_" + String(i)]["pofileMc"]["noPlayer"].visible = true;
               if(!BalreadyHaveUser)
               {
                  this["waitingRoomPanel"]["teamB_" + String(i)].gotoAndStop("choose_team");
                  this.readyToPushB = String(i);
                  BalreadyHaveUser = true;
               }
               else
               {
                  this["waitingRoomPanel"]["teamB_" + String(i)].gotoAndStop("normal");
               }
            }
            i++;
         }
         i = 1;
         while(i <= this.waitingList.length)
         {
            if(teamAUser < Central.main.PvpPVMode)
            {
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)].nowPushId = i;
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)]["pushTeamA"].visible = true;
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)]["pushTeamA"].addEventListener(MouseEvent.CLICK,this.onPushA);
            }
            else
            {
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)]["pushTeamA"].visible = false;
            }
            if(teamBUser < Central.main.PvpPVMode)
            {
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)].nowPushId = i;
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)]["pushTeamB"].visible = true;
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)]["pushTeamB"].addEventListener(MouseEvent.CLICK,this.onPushB);
            }
            else
            {
               this["waitingRoomPanel"]["waitingList"]["waiting_" + String(i)]["pushTeamB"].visible = false;
            }
            i++;
         }
         this.checkCanConfirm();
      }
      
      private function onPushA(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         this.debugArr.push("onPushA");
         var _loc3_:MovieClip = new MovieClip();
         var _loc4_:int = int(param1.currentTarget.parent.nowPushId);
         this.setAlready[_loc4_] = 1;
         this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc4_)].visible = false;
         _loc2_ = this.otherPvpPlayer[_loc4_];
         _loc2_.playStand();
         _loc3_ = _loc2_.getSwf();
         this["waitingRoomPanel"]["teamA_" + this.readyToPushA]["pofileMc"]["holder"].addChild(_loc3_);
         this["waitingRoomPanel"]["teamA_" + this.readyToPushA]["pofileMc"]["noPlayer"].visible = false;
         this["waitingRoomPanel"]["teamA_" + this.readyToPushA].gotoAndStop("normal");
         this["waitingRoomPanel"]["waitingList"]["teamABack_" + this.readyToPushA].visible = true;
         this["waitingRoomPanel"]["waitingList"]["teamABack_" + this.readyToPushA].pushBack = this.readyToPushA;
         this["waitingRoomPanel"]["waitingList"]["teamABack_" + this.readyToPushA].id = this.readyToPushA;
         this["waitingRoomPanel"]["waitingList"]["teamABack_" + this.readyToPushA].waitingSetId = _loc4_;
         this["waitingRoomPanel"]["waitingList"]["teamABack_" + this.readyToPushA].side = "A";
         this["waitingRoomPanel"]["waitingList"]["teamABack_" + this.readyToPushA]["backBtn"].addEventListener(MouseEvent.CLICK,this.onPushBack);
         Central.main.PvpPRTeamA[this.readyToPushA] = _loc2_.getData(DBCharacterData.ID);
         this.backUpTeamA[this.readyToPushA] = _loc2_.getData(DBCharacterData.ID);
         this.checkCanConfirm();
         this.checkCanPutWaitingChar();
      }
      
      private function onPushB(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         this.debugArr.push("onPushB");
         var _loc3_:MovieClip = new MovieClip();
         var _loc4_:int = int(param1.currentTarget.parent.nowPushId);
         this.setAlready[_loc4_] = 1;
         this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc4_)].visible = false;
         _loc2_ = this.otherPvpPlayer[_loc4_];
         _loc2_.playStand();
         _loc3_ = _loc2_.getSwf();
         this["waitingRoomPanel"]["teamB_" + this.readyToPushB]["pofileMc"]["holder"].addChild(_loc3_);
         this["waitingRoomPanel"]["teamB_" + this.readyToPushB]["pofileMc"]["noPlayer"].visible = false;
         this["waitingRoomPanel"]["teamB_" + this.readyToPushB].gotoAndStop("normal");
         this["waitingRoomPanel"]["waitingList"]["teamBBack_" + this.readyToPushB].visible = true;
         this["waitingRoomPanel"]["waitingList"]["teamBBack_" + this.readyToPushB].pushBack = this.readyToPushB;
         this["waitingRoomPanel"]["waitingList"]["teamBBack_" + this.readyToPushB].id = this.readyToPushB;
         this["waitingRoomPanel"]["waitingList"]["teamBBack_" + this.readyToPushB].waitingSetId = _loc4_;
         this["waitingRoomPanel"]["waitingList"]["teamBBack_" + this.readyToPushB].side = "B";
         this["waitingRoomPanel"]["waitingList"]["teamBBack_" + this.readyToPushB]["backBtn"].addEventListener(MouseEvent.CLICK,this.onPushBack);
         Central.main.PvpPRTeamB[this.readyToPushB] = _loc2_.getData(DBCharacterData.ID);
         this.backUpTeamB[this.readyToPushB] = _loc2_.getData(DBCharacterData.ID);
         this.checkCanConfirm();
         this.checkCanPutWaitingChar();
      }
      
      private function onPushBack(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         this.debugArr.push("onPushBack");
         var _loc4_:MovieClip = new MovieClip();
         var _loc5_:int = int(param1.currentTarget.parent.pushBack);
         Out.debug("onPushBack :: ","evt.currentTarget.parent.waitingSetId >> " + param1.currentTarget.parent.waitingSetId);
         Out.debug("onPushBack :: ","confirmId >> " + _loc3_);
         Out.debug("onPushBack :: ","this.otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer));
         if(param1.currentTarget.parent.side == "A")
         {
            _loc3_ = this.confirmPushBackId(param1.currentTarget.parent.waitingSetId,param1.currentTarget.parent.id,"A");
            Central.main.PvpPRTeamA[param1.currentTarget.parent.id] = "";
            this.backUpTeamA[param1.currentTarget.parent.id] = "";
            GF.removeAllChild(this["waitingRoomPanel"]["teamA_" + _loc5_]["pofileMc"]["holder"]);
            this["waitingRoomPanel"]["teamA_" + _loc5_]["pofileMc"]["noPlayer"].visible = true;
            this["waitingRoomPanel"]["waitingList"]["teamABack_" + _loc5_].visible = false;
            this["waitingRoomPanel"]["teamA_" + _loc5_].gotoAndStop("normal");
         }
         else if(param1.currentTarget.parent.side == "B")
         {
            _loc3_ = this.confirmPushBackId(param1.currentTarget.parent.waitingSetId,param1.currentTarget.parent.id,"B");
            Central.main.PvpPRTeamB[param1.currentTarget.parent.id] = "";
            this.backUpTeamB[param1.currentTarget.parent.id] = "";
            GF.removeAllChild(this["waitingRoomPanel"]["teamB_" + _loc5_]["pofileMc"]["holder"]);
            this["waitingRoomPanel"]["waitingList"]["teamBBack_" + _loc5_].visible = false;
            this["waitingRoomPanel"]["teamB_" + _loc5_]["pofileMc"]["noPlayer"].visible = true;
            this["waitingRoomPanel"]["teamB_" + _loc5_].gotoAndStop("normal");
         }
         _loc2_ = this.otherPvpPlayer[_loc3_];
         _loc2_.playStand();
         _loc4_ = _loc2_.getSwf();
         var _loc6_:int = _loc3_;
         this.setAlready[_loc6_] = 0;
         this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc6_)].visible = true;
         this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc6_)].nowPushId = null;
         this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc6_)]["holder"].addChild(_loc4_);
         this.showCharOnWaitingList();
         this.checkCanConfirm();
      }
      
      private function pushAlreadySetToWaitingList(param1:String) : void
      {
         var _loc2_:int = 0;
         this.debugArr.push("pushAlreadySetToWaitingList");
         this.havePushBackFormAlreadySet = true;
         _loc2_ = 0;
         while(_loc2_ < this.waitingList.length)
         {
            if(this.waitingList.indexOf(param1) < 0)
            {
               this.waitingList.push(param1);
               this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[param1];
               ++this.otherPvpPlayerNum;
            }
            _loc2_++;
         }
         _loc2_ = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[_loc2_] == param1)
            {
               Central.main.PvpPRTeamA[_loc2_] = "";
            }
            if(Central.main.PvpPRTeamB[_loc2_] == param1)
            {
               Central.main.PvpPRTeamB[_loc2_] = "";
            }
            _loc2_++;
         }
         this.setUpPvpAllPlayers();
         this.setUpWaitingList();
         this.showCharOnWaitingList();
      }
      
      private function setUpPvpAllPlayers() : void
      {
         Central.main.PvpAllPlayer = [Central.main.PvpPRTeamA[1],Central.main.PvpPRTeamA[2],Central.main.PvpPRTeamA[3],Central.main.PvpPRTeamB[1],Central.main.PvpPRTeamB[2],Central.main.PvpPRTeamB[3]];
      }
      
      private function confirmPushBackId(param1:int, param2:int, param3:String) : int
      {
         Out.debug("confirmPushBackId :: ","postId >> " + param2);
         Out.debug("confirmPushBackId :: ","Central.main.PvpPRTeamA[postId] >> " + Central.main.PvpPRTeamA[param2]);
         Out.debug("confirmPushBackId :: ","Central.main.PvpPRTeamB[postId] >> " + Central.main.PvpPRTeamB[param2]);
         Out.debug("confirmPushBackId :: ","this.waitingList >> " + this.waitingList);
         var _loc4_:int = 0;
         while(_loc4_ < this.waitingList.length)
         {
            if(param3 == "A")
            {
               if(this.waitingList[_loc4_] == Central.main.PvpPRTeamA[param2])
               {
                  param1 = _loc4_ + 1;
               }
            }
            if(param3 == "B")
            {
               if(this.waitingList[_loc4_] == Central.main.PvpPRTeamB[param2])
               {
                  param1 = _loc4_ + 1;
               }
            }
            _loc4_++;
         }
         return param1;
      }
      
      public function checkCanConfirm() : void
      {
         var _loc1_:int = 0;
         this.debugArr.push("checkCanConfirm");
         var _loc2_:* = int(this.waitingList.length);
         Out.debug("checkCanConfirm :: ","waitingList >> " + this.waitingList);
         Out.debug("checkCanConfirm :: ","checkNum >> " + _loc2_);
         var _loc3_:int = 0;
         while(_loc3_ < this.waitingList.length)
         {
            _loc1_ = 1;
            while(_loc1_ <= Central.main.PvpPVMode)
            {
               if(Central.main.PvpPRTeamA[_loc1_] == this.waitingList[_loc3_])
               {
                  Out.debug("checkCanConfirm :: ","checkNum--A B4 >> " + _loc2_);
                  _loc2_--;
                  Out.debug("checkCanConfirm :: ","checkNum--A After>> " + _loc2_);
               }
               if(Central.main.PvpPRTeamB[_loc1_] == this.waitingList[_loc3_])
               {
                  Out.debug("checkCanConfirm :: ","checkNum--B B4>> " + _loc2_);
                  _loc2_--;
                  Out.debug("checkCanConfirm :: ","checkNum--B After>> " + _loc2_);
               }
               _loc1_++;
            }
            _loc3_++;
         }
         try
         {
            if(_loc2_ == 0)
            {
               _loc3_ = 1;
               while(_loc3_ <= Central.main.PvpPVMode)
               {
                  this["waitingRoomPanel"]["teamA_" + String(_loc3_)].gotoAndStop("normal");
                  this["waitingRoomPanel"]["teamB_" + String(_loc3_)].gotoAndStop("normal");
                  _loc3_++;
               }
               this["waitingRoomPanel"]["waitingList"]["confirmBtn"].visible = true;
               Central.main.initButton(this["waitingRoomPanel"]["waitingList"]["confirmBtn"],this.onConfirmSet,ButtonData.CONFIRM);
            }
            else
            {
               this["waitingRoomPanel"]["waitingList"]["confirmBtn"].visible = false;
               Central.main.disableButton(this["waitingRoomPanel"]["waitingList"]["confirmBtn"],this.onConfirmSet,ButtonData.CONFIRM);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      private function onConfirmSet(param1:MouseEvent = null) : void
      {
         this.debugArr.push("onConfirmSet");
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:int = 1;
         while(_loc4_ <= Central.main.PvpPVMode)
         {
            _loc2_.push(Central.main.PvpPRTeamA[_loc4_]);
            _loc3_.push(Central.main.PvpPRTeamB[_loc4_]);
            _loc4_++;
         }
         Central.main.socket.onConfirmSetPost(_loc2_,_loc3_);
      }
      
      public function onConfirmSetPostEvent(param1:Array, param2:Array) : void
      {
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:String = null;
         this.debugArr.push("onConfirmSetPostEvent");
         if(Central.main.PvpPlayerPost == "join")
         {
            this.loadingMcShow = false;
            if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
            {
               this.confirmSetobj.confirm = true;
               this.confirmSetobj["teamA"] = param1;
               this.confirmSetobj["teamB"] = param2;
               return;
            }
         }
         this.cancelAllReady();
         Out.debug("onConfirmSetPostEvent :: "," getIn ");
         _loc3_ = 1;
         while(_loc3_ <= param1.length)
         {
            Central.main.PvpPRTeamA[_loc3_] = param1[_loc3_ - 1];
            _loc3_++;
         }
         _loc3_ = 1;
         while(_loc3_ <= param2.length)
         {
            Central.main.PvpPRTeamB[_loc3_] = param2[_loc3_ - 1];
            _loc3_++;
         }
         this.setUpPvpAllPlayers();
         if(this.backFormBattle == true)
         {
            _loc3_ = 1;
            while(_loc3_ <= Central.main.PvpPVMode)
            {
               _loc4_ = "";
               _loc5_ = "";
               _loc4_ = Central.main.PvpPRTeamA[_loc3_];
               _loc5_ = Central.main.getMainChar().getDBChar().character_id;
               if(_loc4_ != "" && _loc4_ != _loc5_)
               {
                  if(this.checkHaveOtherPlayer(_loc4_) == false)
                  {
                     this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[Central.main.PvpPRTeamA[_loc3_]];
                     ++this.otherPvpPlayerNum;
                  }
               }
               _loc4_ = Central.main.PvpPRTeamB[_loc3_];
               if(_loc4_ != "" && _loc4_ != _loc5_)
               {
                  if(this.checkHaveOtherPlayer(_loc4_) == false)
                  {
                     this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[Central.main.PvpPRTeamB[_loc3_]];
                     ++this.otherPvpPlayerNum;
                  }
               }
               _loc3_++;
            }
         }
         else
         {
            if(Central.main.PvpPlayerPost == "host")
            {
               this.backFormBattle = false;
            }
            if(Central.main.PvpPlayerPost == "join")
            {
               this.resetOtherPlayerDetail();
               _loc3_ = 1;
               while(_loc3_ <= Central.main.PvpPVMode)
               {
                  _loc4_ = "";
                  _loc5_ = "";
                  _loc4_ = Central.main.PvpPRTeamA[_loc3_];
                  _loc5_ = Central.main.getMainChar().getDBChar().character_id;
                  if(_loc4_ != "" && _loc4_ != _loc5_)
                  {
                     if(this.checkHaveOtherPlayer(_loc4_) == false)
                     {
                        this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[Central.main.PvpPRTeamA[_loc3_]];
                        ++this.otherPvpPlayerNum;
                     }
                  }
                  _loc4_ = Central.main.PvpPRTeamB[_loc3_];
                  if(_loc4_ != "" && _loc4_ != _loc5_)
                  {
                     if(this.checkHaveOtherPlayer(_loc4_) == false)
                     {
                        this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.PvpBackUpCharObj[Central.main.PvpPRTeamB[_loc3_]];
                        ++this.otherPvpPlayerNum;
                     }
                  }
                  _loc3_++;
               }
            }
         }
         this.checkCanSet();
      }
      
      private function checkHaveOtherPlayer(param1:String) : Boolean
      {
         var _loc2_:int = 1;
         while(_loc2_ <= this.otherPvpPlayerNum)
         {
            if(this.otherPvpPlayer[_loc2_])
            {
               if(this.otherPvpPlayer[_loc2_].getData(DBCharacterData.ID) == param1)
               {
                  return true;
               }
            }
            _loc2_++;
         }
         return false;
      }
      
      private function checkCanSet() : void
      {
         this.debugArr.push("checkCanSet");
         Out.debug("checkCanSet :: ","this.otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer));
         Out.debug("checkCanSet :: ","this.otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
         Out.debug("checkCanSet :: ","Central.main.PvpPRTeamA >> " + Central.main.PvpPRTeamA);
         Out.debug("checkCanSet :: ","Central.main.PvpPRTeamB >> " + Central.main.PvpPRTeamB);
         if(Central.main.PvpPlayerPost == "join")
         {
            if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
            {
               return;
            }
         }
         this.setPostAlready = true;
         this.setCharIntoFinal();
         this.resetWaitingListVar();
         if(this.startLoading == false)
         {
            this.setUpTeamPost();
         }
      }
      
      private function resetPublicVar() : void
      {
         this.debugArr.push("resetPublicVar");
         this.characterList = [];
         this.finalTeamACharObj = {};
         this.finalTeamBCharObj = {};
      }
      
      private function resetWaitingListVar() : void
      {
         var _loc1_:int = 0;
         this.debugArr.push("resetWaitingListVar");
         this.waitingList = [];
         this.backUpTeamA = {};
         this.backUpTeamB = {};
         this.isShowWaiting = 0;
         this.readyToPushA = "";
         this.readyToPushB = "";
         this.nowPushId = 0;
         this.clickManal = false;
         this.waitingSetPost = false;
         this.showWaitingList = false;
         this.setPostAlready = true;
         this.havePushBackFormAlreadySet = false;
         this.setupAlreadySetArr();
         if(Central.main.PvpPlayerPost == "host")
         {
            if(this.isShowWaiting)
            {
               _loc1_ = 1;
               while(_loc1_ <= Central.main.PvpPVMode)
               {
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + String(_loc1_)].pushBack = null;
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + String(_loc1_)].id = null;
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + String(_loc1_)].waitingSetId = null;
                  this["waitingRoomPanel"]["waitingList"]["teamABack_" + String(_loc1_)].side = null;
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + String(_loc1_)].pushBack = null;
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + String(_loc1_)].id = null;
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + String(_loc1_)].waitingSetId = null;
                  this["waitingRoomPanel"]["waitingList"]["teamBBack_" + String(_loc1_)].side = null;
                  _loc1_++;
               }
               _loc1_ = 1;
               while(_loc1_ <= Central.main.PvpPVMode * 2 - 1)
               {
                  this["waitingRoomPanel"]["waitingList"]["waiting_" + String(_loc1_)].nowPushId = null;
                  _loc1_++;
               }
            }
         }
      }
      
      private function onAmfGetCharacterResult(param1:Object) : void
      {
         var _dbChar:Array = null;
         var result:Object = param1;
         var msg:String = null;
         var member:Object = null;
         var dbChar:DBCharacter = null;
         var loadChar:* = undefined;
         var checkChar:* = undefined;
         this.debugArr.push("onAmfGetCharacterResult");
         _dbChar = [];
         try
         {
            if(String(result.status) == AMFData.STATUS_ERROR)
            {
               Central.main.hideAmfLoading();
               this.hostCloseRoom(false);
               Out.error(this,"onAmfGetCharacterResult :: error code " + String(result.error));
               return;
            }
            dbChar = Central.main.dataParser.parseRawCharacter(result.result,true);
            Central.main.applyProfileFromRaw(dbChar,result.result.character_skill_profiles,"pvp");
            checkChar = Central.main.createCharacter(dbChar);
            if(this.checkHaveOtherPlayer(checkChar.getData(DBCharacterData.ID)) == false)
            {
               this.otherPvpPlayer[this.otherPvpPlayerNum] = Central.main.createCharacter(dbChar);
               loadChar = this.otherPvpPlayer[this.otherPvpPlayerNum];
               Central.main.charAccountType[loadChar.getData(DBCharacterData.ID)] = result.account_type;
               Out.debug("onAmfGetCharacterResult :: ","this.otherPvpPlayerNum >> " + this.otherPvpPlayerNum);
               Out.debug("onAmfGetCharacterResult ::","this.otherPvpPlayer >> " + GF.printObject(this.otherPvpPlayer));
               if(Central.main.PvpPlayerPost == "host")
               {
                  Central.main.hideAmfLoading();
                  Out.debug("onAmfGetCharacterResult :: ","otherPvpPlayer[this.otherPvpPlayerNum].getCharacterName() >> " + this.otherPvpPlayer[this.otherPvpPlayerNum].getCharacterName());
                  if(!this.checkCharInCharacterListAlready(loadChar.getData(DBCharacterData.ID)))
                  {
                     ++this.otherPvpPlayerNum;
                     this.characterList.push(loadChar.getData(DBCharacterData.ID));
                     Out.debug("onAmfGetCharacterResult :: ","characterList after push>> " + this.characterList);
                  }
                  Central.main.loadCharacterSwf([loadChar],this.finishLoadCharacterSwf);
               }
               else if(Central.main.PvpPlayerPost == "join")
               {
                  loadChar = this.otherPvpPlayer[this.otherPvpPlayerNum];
                  Out.debug("onAmfGetCharacterResult :: ","loadChar.getCharacterName() >> " + loadChar.getCharacterName());
                  if(this.loadingChar == 1)
                  {
                     this.loadCharArr.push(loadChar);
                     Central.main.hideAmfLoading();
                     if(this.checkCharInCharacterListAlready(loadChar.getData(DBCharacterData.ID)) == false)
                     {
                        ++this.otherPvpPlayerNum;
                        this.characterList.push(loadChar.getData(DBCharacterData.ID));
                        Out.debug("onAmfGetCharacterResult :: ","characterList after push>> " + this.characterList);
                     }
                     Central.main.loadCharacterSwf(this.loadCharArr,this.finishLoadCharacterSwf);
                  }
                  else
                  {
                     this.loadCharArr.push(loadChar);
                     --this.loadingChar;
                     if(this.checkCharInCharacterListAlready(loadChar.getData(DBCharacterData.ID)) == false)
                     {
                        ++this.otherPvpPlayerNum;
                        this.characterList.push(loadChar.getData(DBCharacterData.ID));
                        Out.debug("onAmfGetCharacterResult :: ","characterList after push>> " + this.characterList);
                     }
                  }
               }
            }
            else if(this.loadingChar == 1)
            {
               if(this.loadCharArr.length > 0)
               {
                  Central.main.hideAmfLoading();
                  Central.main.loadCharacterSwf(this.loadCharArr,this.finishLoadCharacterSwf);
               }
               else
               {
                  Central.main.hideAmfLoading();
                  this.finishLoadCharacterSwf();
               }
            }
            else
            {
               --this.loadingChar;
            }
         }
         catch(e:Error)
         {
            Central.main.hideAmfLoading();
            Central.main.showOk("You have Disconnect from room, Please try again",hostCloseRoom(false));
            Out.debug(this,"DebugArr >> " + debugArr);
            Out.debug(this,"onAmfGetCharacterResult >> " + e.getStackTrace());
            debugArr.push(" // " + e.getStackTrace() + " // ");
         }
      }
      
      private function finishLoadCharacterSwf() : void
      {
         this.debugArr.push("finishLoadCharacterSwf");
         this.startLoading = false;
         this.checkWaitingToload();
      }
      
      private function checkWaitingToload() : void
      {
         var _loc1_:Object = null;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         this.debugArr.push("checkWaitingToload");
         var _loc8_:Array = [];
         var _loc9_:Array = [];
         if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
         {
            _loc1_ = this.waitingToLoadArr.pop();
            _loc2_ = _loc1_.roomName;
            _loc3_ = _loc1_.PlayerId;
            _loc4_ = _loc1_.allPlayer;
            _loc8_ = _loc1_.teamA;
            _loc9_ = _loc1_.teamB;
            _loc5_ = _loc1_.hostId;
            _loc6_ = int(_loc1_.roomType);
            Out.debug("checkWaitingToload :: "," PlayerId >>  " + _loc3_);
            this.joinRoom(_loc2_,_loc3_,_loc4_,_loc8_,_loc9_,_loc5_,_loc6_);
         }
         else
         {
            if(Central.main.PvpPlayerPost == "host")
            {
               this.showCharOnWaitingList();
            }
            if(Central.main.PvpPlayerPost == "join")
            {
               if(this.confirmSetobj.confirm == true)
               {
                  _loc8_ = this.confirmSetobj.teamA;
                  _loc9_ = this.confirmSetobj.teamB;
                  this.onConfirmSetPostEvent(_loc8_,_loc9_);
                  this.confirmSetobj.confirm = false;
               }
               else
               {
                  this.setUpTeamPost();
               }
            }
            if(this.willKickByHostArr.length > 0)
            {
               _loc7_ = 0;
               while(_loc7_ < this.willKickByHostArr.length)
               {
                  this.onKickByHost(this.willKickByHostArr.pop());
                  _loc7_++;
               }
            }
         }
      }
      
      public function clearWaitingSlotData(param1:int) : void
      {
         this.debugArr.push("clearWaitingSlotData");
         this["waitingRoomPanel"]["waitingList"]["waiting_" + String(param1)].nowPushId = null;
         GF.removeAllChild(this["waitingRoomPanel"]["waitingList"]["waiting_" + String(param1)]["holder"]);
      }
      
      public function playerLeave(param1:String) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1 == Central.main.PvpPRHostId)
         {
            this.hostCloseRoom(true);
            this.hostCloseAlready = true;
            return;
         }
         if(Central.main.PvpPlayerPost != "quick" && Central.main.PvpPlayerPost != "tournament" && this.hostCloseAlready == true)
         {
            return;
         }
         this.debugArr.push("playerLeave");
         _loc2_ = 0;
         while(_loc2_ < this.characterList.length)
         {
            if(this.characterList[_loc2_] == param1)
            {
               Out.debug("playerLeave :: ","characterList delete b4 >> " + this.characterList);
               this.characterList.splice(_loc2_);
               Out.debug("playerLeave :: ","characterList delete after >> " + this.characterList);
            }
            if(Central.main.PvpBackUpCharObj[param1])
            {
            }
            _loc2_++;
         }
         if(this.showWaitingList == true)
         {
            _loc3_ = 1;
            while(_loc3_ <= this.otherPvpPlayerNum)
            {
               if(Boolean(this.otherPvpPlayer[_loc3_]) && this.otherPvpPlayer[_loc3_].getData(DBCharacterData.ID) == param1)
               {
                  Central.main.showInfo(this.otherPvpPlayer[_loc3_].getCharacterName() + " " + this.langArr[22]);
                  _loc2_ = 1;
                  while(_loc2_ <= Central.main.PvpPVMode)
                  {
                     if(Central.main.PvpPRTeamA[_loc2_] == param1)
                     {
                        Central.main.PvpPRTeamA[_loc2_] = "";
                        this.backUpTeamA[_loc2_] = "";
                     }
                     if(Central.main.PvpPRTeamB[_loc2_] == param1)
                     {
                        Central.main.PvpPRTeamB[_loc2_] = "";
                        this.backUpTeamB[_loc2_] = "";
                     }
                     _loc2_++;
                  }
                  this.otherPvpPlayer[_loc3_] = null;
               }
               _loc3_++;
            }
            this.updateWaitingList();
         }
         _loc2_ = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            if(Boolean(this.finalTeamACharObj[_loc2_]) && this.finalTeamACharObj[_loc2_].getData(DBCharacterData.ID) == param1)
            {
               Central.main.showInfo(this.finalTeamACharObj[_loc2_].getCharacterName() + " " + this.langArr[22]);
               Central.main.PvpPRTeamA[_loc2_] = "";
               if(this.finalTeamACharObj[_loc2_])
               {
                  this.finalTeamACharObj[_loc2_] = null;
               }
               if(this["waitingRoomPanel"] != null && this["waitingRoomPanel"]["teamA_" + _loc2_] != null)
               {
                  this["waitingRoomPanel"]["teamA_" + _loc2_]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
                  this["waitingRoomPanel"]["teamA_" + _loc2_]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[42];
                  this["waitingRoomPanel"]["teamA_" + _loc2_]["pofileMc"]["noPlayer"].visible = true;
                  GF.removeAllChild(this["waitingRoomPanel"]["teamA_" + _loc2_]["pofileMc"]["holder"]);
               }
               Out.debug("playerLeave :: ","remove teamA ");
            }
            if(Boolean(this.finalTeamBCharObj[_loc2_]) && this.finalTeamBCharObj[_loc2_].getData(DBCharacterData.ID) == param1)
            {
               Central.main.showInfo(this.finalTeamBCharObj[_loc2_].getCharacterName() + " " + this.langArr[22]);
               Central.main.PvpPRTeamB[_loc2_] = "";
               if(this.finalTeamBCharObj[_loc2_])
               {
                  this.finalTeamBCharObj[_loc2_] = null;
               }
               if(this["waitingRoomPanel"] != null && this["waitingRoomPanel"]["teamB_" + _loc2_] != null)
               {
                  this["waitingRoomPanel"]["teamB_" + _loc2_]["pofileMc"]["userInfoMc"].gotoAndStop("waiting");
                  this["waitingRoomPanel"]["teamB_" + _loc2_]["pofileMc"]["userInfoMc"]["waiting_txt"].text = this.langArr[20];
                  this["waitingRoomPanel"]["teamB_" + _loc2_]["pofileMc"]["noPlayer"].visible = true;
                  GF.removeAllChild(this["waitingRoomPanel"]["teamB_" + _loc2_]["pofileMc"]["holder"]);
               }
            }
            _loc2_++;
         }
      }
      
      public function onLoadingPlayerQuit() : void
      {
         this.debugArr.push("onLoadingPlayerQuit");
         Out.debug("","onLoadingPlayerQuit");
         if(Central.main.PvpPlayerPlace == "quick")
         {
            this.cancelQM();
         }
         else if(Central.main.PvpPlayerPlace == "tournament")
         {
            Out.debug("","cancelTournament");
            this.cancelTournament();
         }
         else if(Central.main.PvpPlayerPlace == "private")
         {
            this.cancelAllReady();
         }
         Central.main.showOk(this.langArr[29],new Function());
      }
      
      private function hostCloseRoom(param1:Boolean = true) : void
      {
         if(param1 == true)
         {
            Central.main.showInfo(this.langArr[43]);
         }
         this.debugArr.push("hostCloseRoom");
         Central.main.PvpPRHostId = "";
         this.resetWaitingListVar();
         if(Central.main.PvpPlayerPost == "join")
         {
            this.backToInfo();
         }
      }
      
      public function havePlayerLeave() : void
      {
      }
      
      private function onClickKickPlayer(param1:MouseEvent) : void
      {
         this.debugArr.push("onClickKickPlayer");
         var _loc2_:String = param1.currentTarget.parent.parent.parent.kickId;
         Central.main.socket.kickPlayer(_loc2_);
      }
      
      public function debugUseKickUser() : void
      {
      }
      
      private function onClickReady(param1:MouseEvent) : void
      {
         this.debugArr.push("onClickReady");
         Central.main.socket.playerReady(Central.main.getMainChar().getData(DBCharacterData.ID));
         if(Central.main.PvpPlayerPost == "join")
         {
            Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onClickReady,this.langArr[14]);
         }
      }
      
      public function ClickReadyResponse(param1:Array) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(Central.main.PvpPlayerPost == "quick")
         {
            Out.debug(this,"quickmatch ClickReadyResponse");
            return;
         }
         if(Central.main.PvpPlayerPost == "")
         {
            return;
         }
         this.debugArr.push("ClickReadyResponse");
         if(Central.main.PvpPlayerPost == "join")
         {
            if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
            {
               return;
            }
         }
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc2_ = this.checkCharTeamPost(param1[_loc5_]);
            _loc3_ = _loc2_.side;
            _loc4_ = _loc2_.post;
            this["waitingRoomPanel"]["team" + _loc3_ + "_" + _loc4_]["pofileMc"]["readyTxt"].visible = true;
            this["waitingRoomPanel"]["team" + _loc3_ + "_" + _loc4_]["pofileMc"]["readyTxt"].text = this.langArr[17];
            if(param1[_loc5_] == Central.main.getMainChar().getDBChar().character_id)
            {
               Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onCancelReady,this.langArr[4]);
            }
            _loc5_++;
         }
         this.readyedPlayers = param1.length;
         if(this.readyedPlayers > Central.main.PvpPVMode * 2 - 1)
         {
            this.readyedPlayers = Central.main.PvpPVMode * 2 - 1;
         }
         if(Central.main.PvpPlayerPost == "host")
         {
            if(this.readyedPlayers == Central.main.PvpPVMode * 2 - 1)
            {
               this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].visible = true;
               this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].filters = null;
               this["waitingRoomPanel"]["detailBox"]["startBtn"].filters = null;
               Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
            }
            else
            {
               this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].filters = [this.dimFilter];
               Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
            }
         }
      }
      
      private function checkCharTeamPost(param1:String) : Object
      {
         this.debugArr.push("checkCharTeamPost");
         var _loc2_:Object = {};
         var _loc3_:int = 1;
         while(_loc3_ <= Central.main.PvpPVMode)
         {
            if(Central.main.PvpPRTeamA[_loc3_] == param1)
            {
               _loc2_.side = "A";
               _loc2_.post = _loc3_;
            }
            if(Central.main.PvpPRTeamB[_loc3_] == param1)
            {
               _loc2_.side = "B";
               _loc2_.post = _loc3_;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function onCancelReady(param1:MouseEvent) : void
      {
         this.debugArr.push("onCancelReady");
         Central.main.socket.cancelPlayerReady(Central.main.getMainChar().getData(DBCharacterData.ID));
         if(Central.main.PvpPlayerPost == "join")
         {
            Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onCancelReady,this.langArr[4]);
         }
      }
      
      public function onResetReady() : void
      {
         Central.main.hideAmfLoading();
         Central.main.showInfo("Battle system busy. Please try again.");
      }
      
      private function cancelAllReady() : void
      {
         if(this["waitingRoomPanel"] == null)
         {
            return;
         }
         this.debugArr.push("cancelAllReady");
         var _loc1_:int = 1;
         while(_loc1_ <= Central.main.PvpPVMode)
         {
            if(this["waitingRoomPanel"]["teamA_" + _loc1_] != null)
            {
               this["waitingRoomPanel"]["teamA_" + _loc1_]["pofileMc"]["readyTxt"].visible = false;
               this["waitingRoomPanel"]["teamA_" + _loc1_]["pofileMc"]["readyTxt"].text = "";
            }
            if(this["waitingRoomPanel"]["teamB_" + _loc1_] != null)
            {
               this["waitingRoomPanel"]["teamB_" + _loc1_]["pofileMc"]["readyTxt"].visible = false;
               this["waitingRoomPanel"]["teamB_" + _loc1_]["pofileMc"]["readyTxt"].text = "";
            }
            _loc1_++;
         }
         if(Central.main.PvpPlayerPost == "join")
         {
            Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onCancelReady,this.langArr[4]);
            Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onClickReady,this.langArr[14]);
         }
         if(Central.main.PvpPlayerPost == "host")
         {
            this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].filters = [this.dimFilter];
            Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
         }
      }
      
      public function cancelReadyResponse(param1:Array) : void
      {
         if(Central.main.PvpPlayerPost == "")
         {
            Out.debug("","Rex check: exception cancelReadyResponse");
            return;
         }
         if(Central.main.PvpPlayerPost == "quick")
         {
            Out.debug("","Rex check: exception cancelReadyResponse 2");
            return;
         }
         this.debugArr.push("cancelReadyResponse");
         if(Central.main.PvpPlayerPost == "join")
         {
            if(this.waitingToLoadArr.length > 0 || this.startLoading == true)
            {
               return;
            }
         }
         if(this.hostCloseAlready == true)
         {
            return;
         }
         var _loc2_:int = 1;
         while(_loc2_ <= Central.main.PvpPVMode)
         {
            if(param1.indexOf(Central.main.PvpPRTeamA[_loc2_]) < 0)
            {
               this["waitingRoomPanel"]["teamA_" + _loc2_]["pofileMc"]["readyTxt"].visible = false;
               this["waitingRoomPanel"]["teamA_" + _loc2_]["pofileMc"]["readyTxt"].text = "";
            }
            if(param1.indexOf(Central.main.PvpPRTeamB[_loc2_]) < 0)
            {
               this["waitingRoomPanel"]["teamB_" + _loc2_]["pofileMc"]["readyTxt"].visible = false;
               this["waitingRoomPanel"]["teamB_" + _loc2_]["pofileMc"]["readyTxt"].text = "";
            }
            if(Central.main.PvpPlayerPost == "join")
            {
               if(param1.indexOf(Central.main.getMainChar().getDBChar().character_id) < 0)
               {
                  Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onCancelReady,this.langArr[4]);
                  Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["join_btn"]["btnReady"],this.onClickReady,this.langArr[14]);
               }
            }
            _loc2_++;
         }
         if(Central.main.PvpPlayerPost == "host")
         {
            if(param1.length == Central.main.PvpPVMode * 2 - 1)
            {
               this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].visible = true;
               this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].filters = null;
               this["waitingRoomPanel"]["detailBox"]["startBtn"].filters = null;
               Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
            }
            else
            {
               this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"].filters = [this.dimFilter];
               Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
            }
         }
         else if(Central.main.PvpPlayerPost == "quick")
         {
            Central.battle.onPlayerLeaveQuickMatch();
         }
         else if(Central.main.PvpPlayerPost == "tournament")
         {
            Central.battle.onPlayerLeaveTournament();
         }
      }
      
      private function onStartBattle(param1:MouseEvent) : void
      {
         Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[16]);
         this["waitingRoomPanel"]["detailBox"]["startBtn"].filters = [this.dimFilter];
         Central.main.initButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[19]);
         Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["btnStart"],this.onStartBattle,this.langArr[19]);
         Central.main.disableButton(this["waitingRoomPanel"]["detailBox"]["startBtn"]["host_btn"]["manualBtn"],this.onClickManual,this.langArr[33]);
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:int = 1;
         while(_loc4_ <= Central.main.PvpPVMode)
         {
            _loc2_.push(Central.main.PvpPRTeamA[_loc4_]);
            _loc3_.push(Central.main.PvpPRTeamB[_loc4_]);
            _loc4_++;
         }
         Central.main.socket.startGame(Central.main.getMainChar().getData(DBCharacterData.ID),_loc2_,_loc3_);
      }
      
      private function chatInputHandler(param1:KeyboardEvent) : void
      {
         var _loc2_:String = null;
         if(KeyboardEvent(param1).keyCode == Keyboard.ENTER)
         {
            if(this.chatPlace == "info")
            {
               _loc2_ = this["userInfoPanel"]["chatBoxMc"]["chatInputMc"].text;
            }
            else
            {
               _loc2_ = this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatInputMc"].text;
            }
            if(_loc2_.indexOf("/") == 0)
            {
               Central.main.socket.secretCommand(String(_loc2_));
               if(this.chatPlace == "info")
               {
                  this["userInfoPanel"]["chatBoxMc"]["chatInputMc"].text = "/";
               }
               else
               {
                  this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatInputMc"].text = "/";
               }
               return;
            }
            _loc2_ = Central.main.verifyChatInput(_loc2_);
            if(_loc2_.length > 0)
            {
               Central.main.socket.sendLobbyMessage(_loc2_);
               if(this.chatPlace == "info")
               {
                  this["userInfoPanel"]["chatBoxMc"]["chatInputMc"].text = "";
               }
               else
               {
                  this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatInputMc"].text = "";
               }
            }
         }
      }
      
      public function onAdminMessage(param1:String) : void
      {
         Out.debug("","Rex: testing onAdminMessage");
         this.adminMessage = param1;
         this["userInfoPanel"]["popupAdminMessage"].gotoAndPlay("show");
      }
      
      public function onShowAdminMessage() : *
      {
         this["userInfoPanel"]["popupAdminMessage"]["text"].text = this.adminMessage;
      }
      
      public function onIncomingRoomMessage(param1:String) : void
      {
         param1 = Base64.decode(param1);
         var _loc2_:RegExp = /</g;
         param1 = param1.replace(_loc2_,"&lt;");
         if(this.chatPlace == "info")
         {
            if(this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"])
            {
               if(String(this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].htmlText).length >= Data.CHAT_MAX_DISPLAY_CHARACTERS)
               {
                  this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].htmlText = String(this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].htmlText).substr(200,String(this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].htmlText).length - 200);
               }
               this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].htmlText += param1;
               this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].verticalScrollPosition = this["userInfoPanel"]["chatBoxMc"]["chatDisplayMc"].maxVerticalScrollPosition;
            }
         }
         else
         {
            if(String(this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].htmlText).length >= Data.CHAT_MAX_DISPLAY_CHARACTERS)
            {
               this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].htmlText = String(this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].htmlText).substr(200,String(this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].htmlText).length - 200);
            }
            this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].htmlText += param1;
            this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].verticalScrollPosition = this["waitingRoomPanel"]["detailBox"]["chatBoxMc"]["chatDisplayMc"].maxVerticalScrollPosition;
         }
      }
      
      public function onPlayerCount(param1:String) : void
      {
         if(this["userInfoPanel"]["userCountTxt"])
         {
            this["userInfoPanel"]["userCountTxt"].text = param1;
         }
      }
      
      private function resetAll() : void
      {
         this.debugArr.push("resetAll");
         this.loadingMcShow = false;
         Central.main.PvpPRHostId = "";
         this.resetWaitingListVar();
         this.joinAlready = false;
         Central.main.PvpPRHostId = "";
         Central.main.pvpPlayerStatus = "normal";
         this.backFormBattle = false;
         this.otherPvpPlayer = {};
         this.otherPvpPlayerNum = 1;
      }
      
      private function backToInfo(param1:MouseEvent = null) : void
      {
         this.debugArr.push("backToInfo");
         this.resetAll();
         if(Central.main.gameLockout)
         {
            this.hide();
            return;
         }
         Central.main.socket.leaveRoom("backBtn");
         this.gotoAndPlay("backToInfo");
      }
      
      private function kickBacnkInfo() : void
      {
         this.debugArr.push("kickBacnkInfo");
         this.joinAlready = false;
         this.resetWaitingListVar();
         Central.main.PvpPRHostId = "";
         Central.main.pvpPlayerStatus = "normal";
         this.otherPvpPlayer = {};
         this.otherPvpPlayerNum = 1;
         this.backFormBattle = false;
         this.gotoAndPlay("backToInfo");
      }
      
      public function connectionEnd() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function readyPvpVer() : void
      {
         this.debugArr.push("readyPvpVer");
         Central.main.PvpTeamA = [];
         Central.main.PvpTeamB = [];
         Central.main.PvpTeamAPost = [];
         Central.main.PvpTeamBPost = [];
         Central.main.PvpAllPlayer = [];
         Central.main.loadedPvpCharacter = 0;
      }
      
      private function timeOuthide() : void
      {
         Central.main.closePanel = true;
         this.debugArr.push(" hide >> ");
         if(this.errorMode == false)
         {
            this.debugArr.push(" log >> ");
            this.haveLog = true;
         }
         else if(this.errorMode == true)
         {
            this.haveLog = true;
            this.debugArr.push(" errorMode log >> ");
         }
         Central.main.callJS("connectSocketIoServer",Central.main.getMainChar().getData(DBCharacterData.ID));
         if(Central.main.pvpstatus.status == false)
         {
            Central.main.pvpstatus.status = true;
            Central.panel.getInstance().hide(this);
            this.debugArr.push(" hide status = false >> ");
            return;
         }
         Central.panel.getInstance().hide(this);
         if(this.canConnectServer == true)
         {
            this.debugArr.push(" hide logout >> ");
            Central.main.socket.logout();
         }
         Central.main.checkExpiryItem();
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.debugArr.push("hide");
         if(Central.main.pvpstatus.status == false)
         {
            Central.main.pvpstatus.status = true;
            Central.panel.getInstance().hide(this);
            return;
         }
         if(this.clickQuickMatch)
         {
            Central.main.socket.leaveQMQueue();
            Out.debug("","Rex actively remove self from quick match queue");
         }
         if(this.clickTournament)
         {
            Central.main.socket.leaveTournamentQueue();
            Out.debug("","Rex actively remove self from tournament queue");
         }
         if(param1 != null)
         {
            Out.debug("PVP","Rex not only btnClose, button also pvpShopButton");
            Central.main.pvpChosenServerIndex = -1;
            this.resetPvpVariable();
            if(Central.main.getMainChar().getLevel() > 20)
            {
            }
         }
         Central.panel.getInstance().hide(this);
         if(this.canConnectServer == true)
         {
            Central.main.socket.logout();
         }
         Central.main.checkExpiryItem();
      }
      
      private function resetPvpVariable() : *
      {
         Central.main.PvpPlayerPost = null;
         Central.main.PvpGameId = "";
         Central.main.PvpPassword = "";
         Central.main.PvpRoomId = "";
         Central.main.PvpZoneId = "";
         Central.main.PvPTargetId = "";
         Central.main.closePanel = true;
         Central.main.PvpBattleType = "";
         Central.main.PvpPlayerPlace = "";
         Central.main.PvpTeamA = [];
         Central.main.PvpTeamB = [];
         Central.main.PvpTeamAPost = [];
         Central.main.PvpTeamBPost = [];
         Central.main.PvpAllPlayer = [];
         Central.main.loadedPvpCharacter = 0;
      }
      
      private function ScratchAddAmfGetResult(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.bango)
            {
               Central.main.loadPopupPanel("daily_login_4","ninjasaga.linkage.daily_login4");
            }
         }
      }
      
      private function gotoInstruction(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.cc/game-info/pvp-instructions.html","_blank");
      }
      
      private function gotoTimetable(param1:MouseEvent) : void
      {
         if(!Item.hasItem("pvp_timetable"))
         {
            Central.main.loadPopupPanel("pvp_timetable","ninjasaga.linkage.PVPTimetable",this.popupTimetable);
         }
         else
         {
            this.popupTimetable();
         }
      }
      
      private function popupTimetable() : void
      {
         var _loc1_:Item = null;
         _loc1_ = Item.getItem("pvp_timetable");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.PVPTimetable");
         GF.removeAllChild(this["userInfoPanel"]["pvpTimetableHolder"]);
         this["userInfoPanel"]["pvpTimetableHolder"].addChild(_loc2_);
         _loc2_.show();
      }
      
      private function gotoSupport(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         switch(AppData.lang)
         {
            case AppData.EN:
               Central.main.gotoURL("http://apps.facebook.com/ninjasaga/support_form/","_blank");
               break;
            case AppData.ZH:
               Central.main.gotoURL("http://apps.facebook.com/ninjasaga_zh/support_form/","_blank");
               break;
            case AppData.ES:
               Central.main.gotoURL("http://apps.facebook.com/ninjasaga_es/support_form/","_blank");
               break;
            default:
               Central.main.gotoURL("http://apps.facebook.com/ninjasaga/support_form/","_blank");
         }
         try
         {
            Central.main.tracking.trackClick("PvP","ReportBug");
         }
         catch(err:Error)
         {
            Out.error(this,"Tracking - ReportBug Button");
         }
      }
      
      private function EncodeUtf8(param1:String) : String
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeUTFBytes(param1);
         var _loc3_:ByteArray = new ByteArray();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            if(_loc2_[_loc4_] == 194)
            {
               _loc3_.writeByte(_loc2_[_loc4_ + 1]);
               _loc4_++;
            }
            else if(_loc2_[_loc4_] == 195)
            {
               _loc3_.writeByte(_loc2_[_loc4_ + 1] + 64);
               _loc4_++;
            }
            else
            {
               _loc3_.writeByte(_loc2_[_loc4_]);
            }
            _loc4_++;
         }
         _loc3_.position = 0;
         return _loc3_.readMultiByte(_loc3_.bytesAvailable,"chinese");
      }
      
      public function updateRoomSummaryPanel(param1:Array, param2:HashMap, param3:Boolean) : void
      {
         this["mcRoomList"].updateRoomSummaryPanel(param1,param2,param3);
      }
      
      public function onPopupAdvertisement() : *
      {
         this["userInfoPanel"]["popup_advertisement"]["titleTxt"].text = this.langArr[55];
         this["userInfoPanel"]["popup_advertisement"]["btnClose"].addEventListener(MouseEvent.CLICK,this.closePopupAdvertisement);
         this["userInfoPanel"]["popup_advertisement"]["textAdvertisementMessage"].text = this.langArr[57];
         Out.debug("","onPopupAdvertisement");
         var _loc1_:* = new UILoader();
         _loc1_.autoLoad = true;
         _loc1_.scaleContent = true;
         _loc1_.setSize(600,300);
         _loc1_.addEventListener(Event.COMPLETE,this.smoothing);
         _loc1_.addEventListener(AsyncErrorEvent.ASYNC_ERROR,this.asyncErrorCatch);
         _loc1_.addEventListener(ProgressEvent.PROGRESS,this.progressListener);
         if(this.advertisementUrlArr[0] != null)
         {
            _loc1_.source = String(this.advertisementUrlArr[0].url);
            this["userInfoPanel"]["popup_advertisement"]["textAdvertisementMessage"].text = this.advertisementUrlArr[0].msg;
         }
         else
         {
            Out.debug("","Rex: cant get advertisement url");
         }
         this["userInfoPanel"]["popup_advertisement"]["loaderAdvertisement"].addChild(_loc1_);
      }
      
      public function onPopupBuyTicket() : *
      {
         var popupBuyTicketMc:MovieClip = null;
         var self:* = undefined;
         popupBuyTicketMc = null;
         self = undefined;
         popupBuyTicketMc = this["userInfoPanel"]["popup_buy_ticket"];
         var popupBuyTicketPanelMc:MovieClip = popupBuyTicketMc["panel"];
         self = this;
         popupBuyTicketMc["panel"]["textAmount"].text = this.buyTicketNum + "/10";
         popupBuyTicketMc["panel"]["textToken"].text = String(this.buyTicketNum * 10);
         this.initButtonClick(popupBuyTicketPanelMc["buttonClose"],function(param1:Event):*
         {
            popupBuyTicketMc.gotoAndStop("idle");
         });
         this.initButtonClick(popupBuyTicketPanelMc["buttonPrevPage"],function(param1:Event):*
         {
            if(self.buyTicketNum <= 1)
            {
               return;
            }
            --self.buyTicketNum;
            Out.debug("","self.buyTicketNum = " + self.buyTicketNum);
            popupBuyTicketMc["panel"]["textAmount"].text = self.buyTicketNum + "/10";
            popupBuyTicketMc["panel"]["textToken"].text = String(10 * self.buyTicketNum);
         });
         this.initButtonClick(popupBuyTicketPanelMc["buttonNextPage"],function(param1:Event):*
         {
            if(self.buyTicketNum >= 10)
            {
               return;
            }
            self.buyTicketNum += 1;
            Out.debug("","self.buyTicketNum = " + self.buyTicketNum);
            popupBuyTicketMc["panel"]["textAmount"].text = self.buyTicketNum + "/10";
            popupBuyTicketMc["panel"]["textToken"].text = String(10 * self.buyTicketNum);
         });
         Out.debug("","this.buyTicketNum = " + this.buyTicketNum);
         Out.debug("","Central.main.getMainChar().getGold() = " + Central.main.getMainChar().getGold());
         Out.debug("","Account.getAccountBalance() = " + Account.getAccountBalance());
         if(Account.getAccountBalance() > 0)
         {
            Central.main.initButton(popupBuyTicketMc["panel"]["buttonBuy"],this.onClickConfirmBuyTicket);
         }
         else
         {
            Out.debug("","no enough token.");
         }
      }
      
      public function onClickConfirmBuyTicket(param1:Event) : void
      {
         Central.main.showAmfLoading();
         Out.debug("","onClickConfirmBuyTicket");
         Central.main.amfClient.service("PVPService.buyTournamentTicket",[Account.getAccountSessionKey(),this.buyTicketNum],this.buyTicketResponse);
      }
      
      public function buyTicketResponse(param1:Object) : *
      {
         var _loc2_:* = undefined;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            Out.debug("","php > buyTicketResponse = " + GF.printObject(param1));
            _loc2_ = Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET] + this.buyTicketNum;
            Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET] = _loc2_;
            this["userInfoPanel"]["pvp_tournament_ticket_box"]["pvpTournamentTicket"].text = String(_loc2_);
            this["userInfoPanel"]["popup_buy_ticket"].gotoAndStop("idle");
            if(_loc2_ > 0)
            {
               if(this["userInfoPanel"]["btnPanel"]["btnTournamentMc"] != null)
               {
                  this["userInfoPanel"]["btnPanel"]["btnTournamentMc"].gotoAndStop("show");
                  Central.main.initButton(this["userInfoPanel"]["btnPanel"]["btnTournamentMc"]["btnTournament"],this.showSelectMode,this.langArr[51]);
               }
               else
               {
                  Out.debug("","player matching...");
               }
            }
         }
      }
      
      public function smoothing(param1:Event) : void
      {
      }
      
      private function closePopupAdvertisement(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = this["userInfoPanel"]["popup_advertisement"];
         _loc2_.gotoAndStop("idle");
      }
      
      private function asyncErrorCatch(param1:AsyncErrorEvent) : void
      {
      }
      
      private function progressListener(param1:ProgressEvent) : void
      {
      }
      
      public function onActive_showDailyGift() : void
      {
      }
      
      public function updateTournamentDisplayNum() : void
      {
         this["userInfoPanel"]["pvp_tournament_ticket_box"]["pvpTournamentTicket"].text = Central.main.getMainChar().pvpRecord[PvPData.PVP_TOURNAMENT_TICKET];
         this["userInfoPanel"]["btnPanel"]["btnTournamentMc"].gotoAndStop("noticket");
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame11() : *
      {
         this.connectPVPServer();
      }
      
      internal function frame12() : *
      {
         this.onShowUserInfo();
      }
      
      internal function frame31() : *
      {
         this.stop();
         this.onShowInfoStop();
         this.onActive_showDailyGift();
      }
      
      internal function frame40() : *
      {
         this.onShowWaitingRoom();
      }
      
      internal function frame46() : *
      {
         this.onShowUserInfo();
      }
      
      internal function frame52() : *
      {
         this.gotoAndStop("init");
      }
      
      internal function frame62() : *
      {
         this.stop();
         this.changePVPServer();
      }
      
      internal function frame63() : *
      {
         this.gotoAndPlay("finishChooseServer");
      }
      
      internal function frame69() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

