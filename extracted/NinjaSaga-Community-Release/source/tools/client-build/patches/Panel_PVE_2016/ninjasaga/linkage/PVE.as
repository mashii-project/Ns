package ninjasaga.linkage
{
   import com.dynamicflash.util.Base64;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.LoadPhoto;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.system.Capabilities;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.ui.Keyboard;
   import flash.utils.Timer;
   import flash.utils.getDefinitionByName;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.TitleData;
   import ninjasaga.dbclass.DBCharacter;
   
   [SWF(width="960", height="780", backgroundColor="#000000", frameRate="24")]
   public class PVE extends PanelBase
   {
      
      public static const PVE_VERSION:String = "3";
      
      public var lobbyMC:MovieClip;
      
      public var waitingRoomPanel:MovieClip;
      
      public var loading:MovieClip;
      
      public var choosePanel:MovieClip;
      
      private var _chooseWired:Boolean = false;
      
      private var _choosePollFrames:int = 0;
      
      private var selectedServerIndex:int = 0;
      
      private var pveServerList:Array;
      
      private const SERVER_CONNECT_TIMEOUT:int = 60;
      
      private const RANK_PER_PAGE:int = 10;
      
      private const REWARD_PER_PAGE:int = 3;
      
      private const REWRAD_PER_RANK:int = 5;
      
      private const BOSS_PER_PAGE:int = 5;
      
      private const yellowFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":16776960,
         "strength":7,
         "blurX":6,
         "blurY":6,
         "alpha":0.5
      });
      
      private const MAX_LEVEL_LENGTH:int = 4;
      
      private const EXCHANGE_REWARD_PER_PAGE:int = 3;
      
      private const ITEM_TYPE:Array = ["wpn","set","back","acsy","hair","skill","pet","item"];
      
      private const CANT_REPEAT_ITEM_TYPE:Array = ["skill","set","hair"];
      
      private const LEVEL_INDEX:Array = [20,40,60,80];
      
      private const MATERIAL_BOX_PER_PAGE:int = 10;
      
      private const TAB_WIDTH:uint = 61;
      
      private const ROOM_PER_PAGE:int = 8;
      
      private const FB_GRAPH_API:String = "https://graph.facebook.com/";
      
      private const ENEGRY_REFILL_TIME:int = 3600;
      
      private const ENEGRY_PER_REFILL:int = 10;
      
      private const MAX_ENERGY_FREE:int = 50;
      
      private const MAX_ENEGRY_EMBLEM:int = 100;
      
      private const ENERGY_BAR_WIDTH:uint = 351;
      
      private const ENERGY_FEE:int = 70;
      
      private const PLAYER_PER_ROOM:int = 3;
      
      private const NOTIFICATION_ZH:String = "通知:\n\n排行榜獎勵將會發放到你遊戲中的郵箱。\n\n條款及細則:\n1.如參加者以任何不正當方式進行遊戲, 本公司將保留任何追究權利\n2.本公司保留所有修改條款及條件之權利, 如對存有任何爭議或疑問，本公司將保留最終之決定權\n3.玩家無法重複獲得同一件排名獎勵。";
      
      // Genjutsu: the season's own rules, short enough for the box (the old text ran out of it)
      private const NOTIFICATION_EN:String = "Notification:\n\nRanking rewards are sent to your in-game mailbox after the 24 hour season check.\n\nRules:\n1. An account that breaks the rules loses its place and its reward.\n2. One ranking reward per player each season.";
      
      private var connectionTimer:Timer;
      
      private var energyRefillTimer:Timer;
      
      private var roomHost:String;
      
      private var password:String;
      
      private var currRoomName:String;
      
      private var currTab:String;
      
      private var latestRankingData:Object;
      
      private var pastRankingData:Object;
      
      private var seasonData:Object;
      
      private var pveServerData:Object;
      
      private var exchangeRewardList:Object;
      
      private var currEnemySwfObj:Object;
      
      private var currConnectedTime:int;
      
      private var currLatestRankingPage:int;
      
      private var currRewardsListPage:int;
      
      private var currPastRankingPage:int;
      
      private var currBossPage:int;
      
      private var request:int;
      
      private var currSelectedBoss:int;
      
      private var currSelectedLevel:int;
      
      private var currRoomPage:int;
      
      private var currExchangePage:int;
      
      private var currMaterialPage:int;
      
      private var currCharEnergy:int;
      
      private var maxCharEnergy:int;
      
      private var currRemainTime:int;
      
      private var leavePlayerID:int = -1;
      
      private var pveStatus:int;
      
      private var currSelectedRoom:int;
      
      private var currMC:Array;
      
      private var enemyList:Array;
      
      private var swfPath:Array;
      
      private var teamMemberList:Array;
      
      private var charMaterial:Array;
      
      private var isNewItem:Array;
      
      private var validTab:Array;
      
      private var roomList:Array;
      
      private var loadingEnemySwfArr:Array;
      
      private var teamEnemyList:Array;
      
      private var isJoinRoom:Boolean;
      
      private var isReady:Boolean;
      
      private var isAllReady:Boolean;
      
      private var isSelect:Boolean;
      
      private var isRefresh:Boolean;
      
      private var isEmblem:Boolean = Central.main.account.getAccountType() != Central.main.account.FREE;
      
      private var isQuickJoin:Boolean;
      
      private var isPassword:Boolean;
      
      private var isFirstLogin:Boolean;
      
      private var isStartBattle:Boolean = false;
      
      private var charHashMap:HashMap;
      
      private var readyPlayerArr:Array = [];
      
      internal var waittingToLoadChar:Array = [];
      
      private var pendingEnemyLoad:Boolean = false;
      
      private var _pveServerArg:Array;
      
      public function PVE()
      {
         addFrameScript(0,this.frame1,10,this.frame11,11,this.frame12,30,this.frame31,33,this.frame34,39,this.frame40,44,this.frame45,45,this.frame46,51,this.frame52,67,this.frame68);
         super();
         this.teamMemberList = [];
         Central.main.PvpPlayerPlace = "PVE";
         Central.main.PvpBattleType = "PVE";
         Central.main.pvpPlayerStatus = "waiting";
         Central.main.PvpPlayerPost = "PVE";
         Central.main.PvpPVMode = 3;
         Central.main.PvpOnArena = true;
         Central.main.closePanel = true;
         Out.debug("PVE","INIT");
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.scaleY = 0.75;
         }
      }
      
      override public function loadPanelContent() : void
      {
         super.loadPanelContent();
         this.gjBossNameColor();
         this.gjTidy();
      }
      
      // Genjutsu: a window opened over the lobby comes to the front (the lobby's own bars, texts
      // and buttons sat above it), and the two that cover the lobby (Enemy List, Reward Upgrade)
      // hide what would show beside them. Texts that ran out of their place are fitted.
      private var gjWatching:Boolean = false;

      private var gjBigOpen:Boolean = false;

      private var gjHidden:Array = [];

      private var gjFittedTxt:Object = null;

      private function gjTidy() : void
      {
         if(!this.gjWatching)
         {
            this.gjWatching = true;
            this.addEventListener(Event.ENTER_FRAME,this.gjTidyFrame);
         }
         this.gjTidyFrame(null);
         this.gjFitTexts();
      }

      private function gjTidyFrame(param1:Event) : void
      {
         var _loc2_:Array = ["rankingListMC","popupEnemyListMC","mcExchange","popUpJoinRoom","mcRoomList"];
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:Boolean = false;
         var _loc7_:int = 0;
         try
         {
            _loc3_ = this["lobbyMC"] as MovieClip;
            if(_loc3_ == null || _loc3_.stage == null)
            {
               return;
            }
            _loc7_ = 0;
            while(_loc7_ < _loc2_.length)
            {
               _loc4_ = _loc3_[_loc2_[_loc7_]] as MovieClip;
               if(_loc4_ != null && _loc4_.parent == _loc3_ && _loc4_.currentLabel != null && _loc4_.currentLabel != "idle")
               {
                  if(_loc7_ == 1 || _loc7_ == 2)
                  {
                     _loc6_ = true;
                  }
                  if(_loc3_.getChildIndex(_loc4_) != _loc3_.numChildren - 1)
                  {
                     _loc3_.setChildIndex(_loc4_,_loc3_.numChildren - 1);
                  }
               }
               _loc7_++;
            }
            if(_loc6_ == this.gjBigOpen)
            {
               return;
            }
            this.gjBigOpen = _loc6_;
            if(_loc6_)
            {
               _loc7_ = 0;
               while(_loc7_ < _loc3_.numChildren)
               {
                  _loc5_ = _loc3_.getChildAt(_loc7_);
                  if(_loc5_.visible && _loc5_.width < 500 && _loc2_.indexOf(_loc5_.name) < 0)
                  {
                     _loc5_.visible = false;
                     this.gjHidden.push(_loc5_);
                  }
                  _loc7_++;
               }
            }
            else
            {
               for each(_loc5_ in this.gjHidden)
               {
                  _loc5_.visible = true;
               }
               this.gjHidden = [];
            }
         }
         catch(e:Error)
         {
         }
      }

      private function gjFitTexts() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:TextField = null;
         var _loc4_:String = this.currMC != null && this.currMC.length > 0 ? String(this.currMC[this.currMC.length - 1]) : "";
         try
         {
            if(_loc4_ == "mcRoomList")
            {
               _loc1_ = 0;
               while(_loc1_ < this.ROOM_PER_PAGE)
               {
                  _loc2_ = 0;
                  while(_loc2_ < 3)
                  {
                     this.gjFitText(this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_]["roomDetailMC"]["playerMC_" + _loc2_]["nameTxt"] as TextField,36);
                     _loc2_++;
                  }
                  _loc1_++;
               }
            }
            else if(_loc4_ == "popupRewardList")
            {
               _loc3_ = this.mc["rankingListMC"]["panelMC"]["popupRewardList"]["panelMC"]["detailTxt_0"] as TextField;
               if(_loc3_ != null && this.gjFittedTxt != _loc3_)
               {
                  this.gjFittedTxt = _loc3_;
                  _loc3_.width -= 16;
                  _loc3_.wordWrap = true;
               }
            }
         }
         catch(e:Error)
         {
         }
      }

      // a text cut to the width it has (two dots mark the cut)
      private function gjFitText(param1:TextField, param2:Number) : void
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         if(param1 == null)
         {
            return;
         }
         _loc3_ = param1.text;
         _loc4_ = _loc3_.length;
         while(_loc4_ > 3 && param1.textWidth > param2)
         {
            _loc4_--;
            param1.text = _loc3_.substr(0,_loc4_) + "..";
         }
      }

      // Genjutsu: the boss names sit on white plates; the white label text was unreadable.
      private function gjBossNameColor() : void
      {
         var _loc1_:int = 0;
         var _loc2_:* = null;
         _loc1_ = 0;
         while(_loc1_ <= this.BOSS_PER_PAGE)
         {
            try
            {
               _loc2_ = _loc1_ < this.BOSS_PER_PAGE ? this.mc["popupEnemyListMC"]["panelMC"]["enemyDisplay_" + _loc1_]["btn"]["txt"] : this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["upperBtn"]["btn"]["txt"];
               if(_loc2_)
               {
                  _loc2_.textColor = 5904504;
               }
            }
            catch(e:Error)
            {
            }
            _loc1_++;
         }
      }
      
      override protected function setPanelContent() : void
      {
         Out.debug("PVE","setPanelContent");
         this.panelContent.arrA = [["lbl_name"],this.isZh ? "名稱 :" : "Name :",["nameTxt"],Central.main.getMainChar().getCharacterName(),["lbl_lv"],this.isZh ? "等級 :" : "Level :",["levelTxt"],Central.main.getMainChar().getLevel(),["tokenTxt"],Central.main.account.getAccountBalance(),["popUpJoinRoom","joinRoomPanel","titleTxt"],this.isZh ? "加入房間" : "Join Room",["popUpJoinRoom","joinRoomPanel","roomIdTxt"],this.isZh ? "房間號碼" : "Room ID",["popUpJoinRoom","joinRoomPanel","pwTxt"],this.isZh ? "房間密碼" : "Password",["popupEnemyListMC","panelMC","popUpOpenRoom","openRoomPanel","titleTxt"],this.isZh ? "開設房間" : "Create Room",["popupEnemyListMC","panelMC","popUpOpenRoom","openRoomPanel","publicTxt"],this.isZh ? "公開房間" : "Public Room",["popupEnemyListMC","panelMC","popUpOpenRoom","openRoomPanel","privateTxt"],this.isZh ? "私人房間" : "Private Room",["rankingListMC","panelMC","titleTxt"],this.isZh ? "排行榜" : "Ranking List",["rankingListMC","panelMC","dataTitle"],this.isZh ? "日期" : "Date",["rankingListMC","panelMC","displayTxt0"]
         ,this.isZh ? "你的排名 :" : "Your Rank :",["rankingListMC","panelMC","user_rank"],Boolean(this.latestRankingData) && this.latestRankingData.player_own_ranking > 0 ? this.latestRankingData.player_own_ranking : "-",["rankingListMC","panelMC","rDate0"],this.isZh ? "名次" : "Rank",["rankingListMC","panelMC","rDate1"],this.isZh ? "名稱" : "Name",["rankingListMC","panelMC","rDate2"],this.isZh ? "分數" : "Score",["rankingListMC","panelMC","dateTxt"],this.seasonData ? this.seasonData.date : "",["rankingListMC","panelMC","displayTxt2"],this.isZh ? "你現在的分數" : "Your Score",["rankingListMC","panelMC","txt1"],Boolean(this.latestRankingData) && this.latestRankingData.player_own_ranking > 0 ? "" : (this.isZh ? "你還沒有進入排行榜。" : "Win Cooperative Hunting battles to enter the ranking."),["rankingListMC","panelMC","user_point"],Boolean(this.latestRankingData) && Boolean(this.latestRankingData.player_score) ? this.latestRankingData.player_score : 0,["rankingListMC","panelMC","pageContralMC","pageTxt"],this.latestRankingData ? this.currLatestRankingPage + 1 + "/" + (int((this.latestRankingData
         .ranking_list.length - 1) / this.RANK_PER_PAGE) + 1) : "",["rankingListMC","panelMC","popupOthersRank","panelMC","titleTxt"],this.isZh ? "上期排行" : "Past Ranking",["rankingListMC","panelMC","popupOthersRank","panelMC","rDate0"],this.isZh ? "名次" : "Rank",["rankingListMC","panelMC","popupOthersRank","panelMC","rDate1"],this.isZh ? "名稱" : "Name",["rankingListMC","panelMC","popupOthersRank","panelMC","rDate2"],this.isZh ? "分數" : "Score",["rankingListMC","panelMC","popupOthersRank","panelMC","pageContralMC","pageTxt"],this.pastRankingData ? this.currPastRankingPage + 1 + "/" + (int((this.pastRankingData.ranking_list.length - 1) / this.RANK_PER_PAGE) + 1) : "",["rankingListMC","panelMC","popupRewardList","panelMC","titleTxt"],this.isZh ? "排名獎勵" : "Ranking Rewards",["rankingListMC","panelMC","popupRewardList","panelMC","detailTxt_0"],this.isZh ? this.NOTIFICATION_ZH : this.NOTIFICATION_EN,["rankingListMC","panelMC","popupRewardList","panelMC","pageContralMC","pageTxt"],Boolean(this.seasonData) && Boolean(this
         .seasonData.rewardsList) ? this.currRewardsListPage + 1 + "/" + (int((this.seasonData.rewardsList.length - 1) / this.REWARD_PER_PAGE) + 1) : "",["detailBox","roomId"],this.isZh ? "房間號碼 :" : "Room ID :",["detailBox","roomPassword"],this.isZh ? "房間密碼 :" : "Password :",["detailBox","roomIdTxt"],this.currRoomName,["detailBox","roomPwTxt"],this.password ? this.password : (this.isZh ? "(無)" : "(None)"),["detailBox","startBtn","createText"],this.getScoreByQuest(this.request,"create"),["detailBox","startBtn","joinText"],this.getScoreByQuest(this.request,"join"),["detailBox","startBtn","host_btn","Txt"],this.getEnergyByQuestStr(this.request,"create"),["detailBox","startBtn","join_btn","Txt"],this.getEnergyByQuestStr(this.request,"join"),["popupEnemyListMC","panelMC","titleTxt"],this.isZh ? "怪物列表" : "Enemy List",["popupEnemyListMC","panelMC","pageContralMC","pageTxt"],Boolean(this.enemyList) ? this.currBossPage + 1 + "/" + (int((this.enemyList.length - 1) / this.BOSS_PER_PAGE) + 1) : "",["popupEnemyListMC"
         ,"panelMC","rewardsMC","rewardTitle"],this.isZh ? "獎勵" : "Rewards",["mcRoomList","panelMC","titleTxt"],this.isZh ? "房間列表" : "Room List",["mcRoomList","panelMC","pageContralMC","pageTxt"],this.roomList ? this.currRoomPage + 1 + "/" + (int((this.roomList.length - 1) / this.ROOM_PER_PAGE) + 1) : "",["mcExchange","panel","titleTxt"],this.isZh ? "獎勵升級" : "Reward Upgrade",["mcExchange","panel","goldTxt"],Central.main.getMainChar().getGold(),["mcExchange","panel","goldTxt"],Central.main.getMainChar().getGold(),["mcExchange","panel","pageContralMC","pageTxt"],Boolean(this.exchangeRewardList) && Boolean(this.exchangeRewardList[this.currTab]) ? this.currExchangePage + 1 + "/" + (int((this.exchangeRewardList[this.currTab].length - 1) / this.EXCHANGE_REWARD_PER_PAGE) + 1) : "",["mcExchange","panel","charMaterialBox","panelMC","titleTxt"],this.isZh ? "素材背包" : "Material Box",["mcExchange","panel","charMaterialBox","panelMC","pageContralMC","pageTxt"],this.charMaterial ? this.currExchangePage + 1 + "/" + (int((this
         .charMaterial.length - 1) / this.MATERIAL_BOX_PER_PAGE) + 1) : "",["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","titleTxt"],this.isZh ? "加入房間" : "Join Room",["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","pwTxt"],this.isZh ? "房間密碼 :" : "password :",["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","roomIdTxt"],this.isZh ? "房間號碼 :" : "Room ID :",["popupEnemyListMC","panelMC","tokenTxt"],Central.main.account.getAccountBalance()];
         this.panelContent.arrB = [["btnRanking"],this.onClickRankingList,this.isZh ? "排行榜" : "Ranking List",true,["btnExchange"],this.onClickExchange,this.isZh ? "獎勵升級　" : "Upgrade",true,["roomContralMC","btnEnemyList"],this.onClickEnemyList,this.isZh ? "創建房間" : "Create Room",true,["bntRecover"],this.onClickBuyEnergy,this.ENERGY_FEE,true,["popupEnemyListMC","panelMC","popUpOpenRoom","openRoomPanel","btnCreatePublic"],this.onClickCreate,this.isZh ? "創建" : "Create",true,["popupEnemyListMC","panelMC","popUpOpenRoom","openRoomPanel","btnCreatePrivate"],this.onClickCreate,this.isZh ? "創建" : "Create",true,["popUpJoinRoom","joinRoomPanel","btnJoin"],this.onClickJoin,this.isZh ? "加入" : "Join",true,["rankingListMC","panelMC","pastRankingBtn"],this.onClickPastRanking,this.isZh ? "上期排行" : "Past Ranking",this.pastRankingData,["rankingListMC","panelMC","rewardsListBtn"],this.onClickReward,this.isZh ? "排名獎勵" : "Rewards",this.seasonData && this.seasonData.rewardsList,["detailBox","startBtn","host_btn","btnStart"]
         ,this.onClickStartBattle,this.isZh ? "開始" : "Start",this.isAllReady,["detailBox","startBtn","join_btn","btnReady"],this.onClickStartBattle,this.isReady ? (this.isZh ? "取消" : "Cancel") : (this.isZh ? "準備" : "Ready"),true,["roomContralMC","btnQuickMatch"],this.onClickQuickJoin,this.isZh ? "快速加入" : "Quick Join",true,["roomContralMC","btnJoinRoom"],this.onClickJoinRoom,this.isZh ? "加入房間" : "Join Room",true,["popupEnemyListMC","panelMC","btnOpenRoom"],this.onClickCreateRoom,this.isZh ? "挑戰" : "Challenge",true,["roomContralMC","buttonRoomList"],this.onClickRoomList,this.isZh ? "房間列表" : "Room List",true,["mcExchange","panel","materialBoxBtn"],this.onClickMaterialBox,this.isZh ? "素材背包" : "Material Box",true,["mcRoomList","panelMC","btnRefresh"],this.onClickRefreshRoom,this.isZh ? "重新整理" : "Refresh",true,["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","btnJoin"],this.onClickJoin,this.isZh ? "加入" : "Join",true,["popupEnemyListMC","panelMC","bntRecover"],this.onClickBuyEnergy,this.ENERGY_FEE,true];
         this.panelContent.arrC = [["btnClose"],this.onClickHide,!this.isStartBattle,["getMoreBtn"],Central.main.gotoPaymentGateway,true,["rankingListMC","panelMC","btnClose"],this.onClickHidePopup,true,["rankingListMC","panelMC","popupRewardList","panelMC","btnClose"],this.onClickHidePopup,true,["rankingListMC","panelMC","popupOthersRank","panelMC","btnClose"],this.onClickHidePopup,true,["popupEnemyListMC","panelMC","popUpOpenRoom","openRoomPanel","btnClose"],this.onClickHidePopup,true,["popUpJoinRoom","joinRoomPanel","btnClose"],this.onClickHidePopup,true,["popupEnemyListMC","panelMC","btnClose"],this.onClickHidePopup,true,["mcExchange","panel","btnClose"],this.onClickHidePopup,true,["mcExchange","panel","btnConvert"],Central.main.gotoPaymentGateway,true,["mcExchange","panel","charMaterialBox","panelMC","openCancelBtn"],this.onClickHidePopup,true,["mcRoomList","panelMC","btnClose"],this.onClickHidePopup,true,["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","btnClose"],this.onClickHidePopup
         ,true,["popupEnemyListMC","panelMC","getMoreBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrE = [["detailBox","startBtn","host_btn"],this.roomHost == Central.main.getMainChar().getCharacterId(),["detailBox","startBtn","join_btn"],this.roomHost != Central.main.getMainChar().getCharacterId(),["popupEnemyListMC","panelMC","rewardsMC"],this.isSelect,["detailBox","roomPwTxt"],this.roomHost == Central.main.getMainChar().getCharacterId(),["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","pwTxt"],this.isPassword,["mcRoomList","panelMC","joinRoomMC","joinRoomPanel","password"],this.isPassword];
         this.panelContent.arrF = [["detailBox","startBtn","createIcon"],"<font size = \'16\'>" + (this.isZh ? "創建房間所獲的分數" : "Create Room\'s Score") + "</font>",["detailBox","startBtn","JoinIcon"],"<font size = \'16\'>" + (this.isZh ? "加入房間所獲的分數" : "Join Room\'s Score") + "</font>"];
         if(Boolean(this.currMC) && this.currMC.length > 0)
         {
            switch(this.currMC[this.currMC.length - 1])
            {
               case "rankingListMC":
                  this.initRankingList(["rankingListMC","panelMC"],this.latestRankingData,this.currLatestRankingPage);
                  this.setupPageChangeFunction(["rankingListMC","panelMC"],this.currLatestRankingPage,this.latestRankingData.ranking_list.length,this.RANK_PER_PAGE);
                  break;
               case "popupRewardList":
                  this.initSeasonReward();
                  this.setupPageChangeFunction(["rankingListMC","panelMC","popupRewardList","panelMC"],this.currRewardsListPage,this.seasonData.rewardsList.length,this.REWARD_PER_PAGE);
                  break;
               case "popupOthersRank":
                  this.initRankingList(["rankingListMC","panelMC","popupOthersRank","panelMC"],this.pastRankingData,this.currPastRankingPage);
                  this.setupPageChangeFunction(["rankingListMC","panelMC","popupOthersRank","panelMC"],this.currPastRankingPage,this.pastRankingData.ranking_list.length,this.RANK_PER_PAGE);
                  break;
               case "popupEnemyListMC":
                  this.setEnemyDisplay();
                  this.setupPageChangeFunction(["popupEnemyListMC","panelMC"],this.currBossPage,this.enemyList.length,this.BOSS_PER_PAGE);
                  if(this.isSelect)
                  {
                     this.initLevelData();
                  }
                  break;
               case "mcExchange":
                  this.setupPageChangeFunction(["mcExchange","panel"],this.currExchangePage,this.exchangeRewardList[this.currTab].length,this.EXCHANGE_REWARD_PER_PAGE);
                  this.initExchangeRewardList();
                  this.initExchangeTab();
                  break;
               case "charMaterialBox":
                  this.initCharMaterialBox();
                  this.setupPageChangeFunction(["mcExchange","panel","charMaterialBox","panelMC"],this.currExchangePage,this.charMaterial.length,this.MATERIAL_BOX_PER_PAGE);
                  break;
               case "mcRoomList":
                  this.initRoomList();
                  this.setupPageChangeFunction(["mcRoomList","panelMC"],this.currRoomPage,this.roomList.length,this.ROOM_PER_PAGE);
            }
         }
      }
      
      private function initLevelData() : void
      {
         Out.debug("PVE","initLevelData");
         var _loc1_:int = 0;
         var _loc2_:int = 5;
         Out.debug("ENE",String(this.currSelectedBoss));
         var _loc3_:Object = this.getQuestObjByLevel(this.enemyList[this.currSelectedBoss].quest_obj,this.currSelectedLevel);
         var _loc4_:Array = ["popupEnemyListMC","panelMC","rewardsMC"];
         this.panelContent.arrA.push(this.concetArr(_loc4_,["xpTxt"]),_loc3_.xp);
         this.panelContent.arrA.push(this.concetArr(_loc4_,["goldTxt"]),_loc3_.gold);
         this.panelContent.arrA.push(this.concetArr(_loc4_,["chanceTxt"]),this.isZh ? "有機會取得以下獎勵" : "Chance to get the following reward(s)");
         this.panelContent.arrA.push(this.concetArr(_loc4_,["createScoreTxt"]),"~" + _loc3_.score[0]);
         this.panelContent.arrF.push(this.concetArr(_loc4_,["createIcon"]),"<font size = \'16\'>" + (this.isZh ? "創建房間所獲的分數" : "Create Room\'s Score") + "</font>");
         this.panelContent.arrA.push(this.concetArr(_loc4_,["joinScoreTxt"]),"~" + _loc3_.score[1]);
         this.panelContent.arrF.push(this.concetArr(_loc4_,["joinIcon"]),"<font size = \'16\'>" + (this.isZh ? "加入房間所獲的分數" : "Join Room\'s Score") + "</font>");
         this.panelContent.arrF.push(this.concetArr(_loc4_,["extraBonus"]),"<font size = \'16\'>" + (this.isZh ? "與等級差距大於或等於40的玩家組隊擁有額外的金幣, 經驗, 獎勵掉落及分數的加成。" : "Gold, XP, Reward Drop Rate & Score Bonus is offered when level gap equal or greater than 40.") + "</font>");
         this.panelContent.arrB.push(this.concetArr(_loc4_,["btnConditRefresh"]),this.onClickNextCreateStep,this.isZh ? "選擇" : "Select",true);
         _loc1_ = 0;
         while(_loc1_ < _loc2_)
         {
            if(_loc1_ < _loc3_.reward.length)
            {
               this.panelContent.arrE.push(this.concetArr(_loc4_,["itemMc_" + _loc1_]),true);
               this.panelContent.arrG.push(this.concetArr(_loc4_,["itemMc_" + _loc1_,"iconMc_0"]),_loc3_.reward[_loc1_],"1",false);
            }
            else
            {
               this.panelContent.arrE.push(this.concetArr(_loc4_,["itemMc_" + _loc1_]),false);
            }
            _loc1_++;
         }
      }
      
      private function initSeasonReward() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Array = null;
         if(Boolean(this.seasonData) && Boolean(this.seasonData.rewardsList))
         {
            _loc1_ = 0;
            while(_loc1_ < this.REWARD_PER_PAGE)
            {
               _loc3_ = this.REWARD_PER_PAGE * this.currRewardsListPage + _loc1_;
               _loc5_ = ["rankingListMC","panelMC","popupRewardList","panelMC","ranking_" + _loc1_];
               if(_loc3_ < this.seasonData.rewardsList.length)
               {
                  this.panelContent.arrA.push(this.concetArr(_loc5_,["ranking"]),this.seasonData.rewardsList[_loc3_].ranking);
                  this.panelContent.arrE.push(_loc5_,true);
                  _loc2_ = 0;
                  while(_loc2_ < this.REWRAD_PER_RANK)
                  {
                     if(_loc2_ < this.seasonData.rewardsList[_loc3_].reward_list.length)
                     {
                        this.panelContent.arrE.push(this.concetArr(_loc5_,["itemMc_" + _loc2_]),true);
                        this.panelContent.arrG.push(this.concetArr(_loc5_,["itemMc_" + _loc2_,"iconMc_0"]),this.seasonData.rewardsList[_loc3_].reward_list[_loc2_],"1",true);
                     }
                     else
                     {
                        this.panelContent.arrE.push(this.concetArr(_loc5_,["itemMc_" + _loc2_]),false);
                     }
                     _loc2_++;
                  }
               }
               else
               {
                  this.panelContent.arrE.push(_loc5_,false);
               }
               _loc1_++;
            }
         }
      }
      
      private function initRankingList(param1:Array, param2:Object, param3:int) : void
      {
         Out.debug("PVE","initRankingList");
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc8_:MovieClip = null;
         _loc4_ = 0;
         while(_loc4_ < this.RANK_PER_PAGE)
         {
            _loc6_ = this.RANK_PER_PAGE * param3 + _loc4_;
            if(this.checkMCStatus(this.concetArr(param1,["rData_" + _loc4_,"bg"])))
            {
               _loc8_ = this.getTargetMC(this.concetArr(param1,["rData_" + _loc4_,"bg"]));
               if(_loc6_ < param2.ranking_list.length)
               {
                  _loc7_ = param2.ranking_list[_loc6_];
                  this.panelContent.arrA.push(this.concetArr(param1,["rData_" + _loc4_,"rank"]),_loc6_ + 1);
                  this.panelContent.arrA.push(this.concetArr(param1,["rData_" + _loc4_,"player"]),_loc7_.character_name);
                  this.panelContent.arrA.push(this.concetArr(param1,["rData_" + _loc4_,"point"]),_loc7_.score);
                  this.panelContent.arrE.push(this.concetArr(param1,["rData_" + _loc4_]),true);
                  if(_loc7_.character_id == Central.main.getMainChar().getCharacterId())
                  {
                     _loc8_.filters = [this.yellowFilter];
                  }
                  else
                  {
                     _loc8_.filters = null;
                  }
               }
               else
               {
                  this.panelContent.arrE.push(this.concetArr(param1,["rData_" + _loc4_]),false);
                  _loc8_.filters = null;
               }
            }
            _loc4_++;
         }
      }
      
      private function initExchangeTab() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:uint = 61.5;
         var _loc5_:uint = 160.5;
         this.validTab = [];
         _loc1_ = 0;
         while(_loc1_ < this.ITEM_TYPE.length)
         {
            if(this.exchangeRewardList[this.ITEM_TYPE[_loc1_]])
            {
               _loc2_ = this.getTabClassByName(this.ITEM_TYPE[_loc1_]);
               _loc2_.name = "tab";
               this.validTab.push(this.ITEM_TYPE[_loc1_]);
               this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].x = _loc5_ + _loc4_ * _loc3_;
               GF.removeAllChild(this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_]);
               this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].addChild(_loc2_);
               this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].buttonMode = true;
               this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].getChildByName("tab").removeEventListener(MouseEvent.CLICK,this.onClickChangeTab);
               this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].getChildByName("tab").addEventListener(MouseEvent.CLICK,this.onClickChangeTab);
               if(this.currTab == this.ITEM_TYPE[_loc1_])
               {
                  this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].getChildByName("tab").gotoAndPlay("select");
               }
               else
               {
                  this.mc["mcExchange"]["panel"]["tabLocation_" + _loc3_].getChildByName("tab").gotoAndPlay("unselect");
               }
               _loc3_++;
            }
            _loc1_++;
         }
      }
      
      private function initExchangeRewardList() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:int = 6;
         _loc1_ = 0;
         while(_loc1_ < this.EXCHANGE_REWARD_PER_PAGE)
         {
            _loc3_ = this.exchangeRewardList[this.currTab];
            _loc6_ = ["mcExchange","panel","rewardDetail_" + _loc1_];
            if(_loc3_)
            {
               _loc5_ = this.EXCHANGE_REWARD_PER_PAGE * this.currExchangePage + _loc1_;
               if(_loc5_ < _loc3_.length)
               {
                  this.panelContent.arrE.push(_loc6_,true);
                  _loc4_ = _loc3_[_loc5_];
                  if(_loc4_.base)
                  {
                     if(Central.main.toolkit.getItemCount(_loc4_.base.id) < _loc4_.base.require)
                     {
                        this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["baseGroup"]["txt1"].textColor = 16711680;
                     }
                     else
                     {
                        this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["baseGroup"]["txt1"].textColor = 65433;
                     }
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["baseGroup","txt1"]),Central.main.toolkit.getItemCount(_loc4_.base.id));
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["baseGroup","txt2"]),_loc4_.base.require);
                     this.panelContent.arrE.push(this.concetArr(_loc6_,["baseGroup","crossMC"]),false);
                     this.panelContent.arrG.push(this.concetArr(_loc6_,["baseGroup","itemMc_0","iconMc_0"]),_loc4_.base.id,_loc4_.base.require,this.isNewItem.indexOf(_loc4_.base.id) >= 0);
                  }
                  else
                  {
                     this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["baseGroup"]["txt1"].textColor = 65433;
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["baseGroup","txt1"]),"-");
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["baseGroup","txt2"]),"-");
                     this.panelContent.arrE.push(this.concetArr(_loc6_,["baseGroup","crossMC"]),true);
                     GF.removeAllChild(this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["baseGroup"]["itemMc_0"]["iconMc_0"]["rewardIcon"]["iconHolder"]);
                     this.panelContent.arrE.push(this.concetArr(_loc6_,["baseGroup","itemMc_0","iconMc_0","skillIcon"]),false);
                     this.panelContent.arrE.push(this.concetArr(_loc6_,["baseGroup","itemMc_0","iconMc_0","newMc"]),false);
                     this.panelContent.arrE.push(this.concetArr(_loc6_,["baseGroup","itemMc_0","iconMc_0","amountTxt"]),false);
                     this.destroyPanelContent(this.concetArr(_loc6_,["baseGroup","itemMc_0","iconMc_0"]));
                  }
                  this.panelContent.arrG.push(this.concetArr(_loc6_,["itemMc_1","iconMc_0"]),_loc4_.target.id,_loc4_.target.require,this.isNewItem.indexOf(_loc4_.target.id) >= 0);
                  _loc2_ = 0;
                  while(_loc2_ < _loc7_)
                  {
                     if(_loc2_ < _loc4_.material.length)
                     {
                        if(this.getMaterialNum(_loc4_.material[_loc2_].id) < _loc4_.material[_loc2_].require)
                        {
                           this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["item_" + _loc2_]["txt1"].textColor = 16711680;
                        }
                        else
                        {
                           this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["item_" + _loc2_]["txt1"].textColor = 65433;
                        }
                        this.panelContent.arrA.push(this.concetArr(_loc6_,["item_" + _loc2_,"txt1"]),this.getMaterialNum(_loc4_.material[_loc2_].id));
                        this.panelContent.arrA.push(this.concetArr(_loc6_,["item_" + _loc2_,"txt2"]),_loc4_.material[_loc2_].require);
                        this.panelContent.arrE.push(this.concetArr(_loc6_,["item_" + _loc2_]),true);
                        this.panelContent.arrG.push(this.concetArr(_loc6_,["item_" + _loc2_,"itemMc","iconMc_0"]),_loc4_.material[_loc2_].id,"1",false);
                     }
                     else
                     {
                        this.panelContent.arrE.push(this.concetArr(_loc6_,["item_" + _loc2_]),false);
                     }
                     _loc2_++;
                  }
                  if(Central.main.getMainChar().getGold() < _loc4_.gold)
                  {
                     this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["goldTxt"].textColor = 16711680;
                  }
                  else
                  {
                     this.mc["mcExchange"]["panel"]["rewardDetail_" + _loc1_]["goldTxt"].textColor = 16632845;
                  }
                  this.panelContent.arrA.push(this.concetArr(_loc6_,["goldTxt"]),_loc4_.gold);
                  this.panelContent.arrB.push(this.concetArr(_loc6_,["buyBtn"]),this.onClickBuy,this.isZh ? "升級" : "Upgrade",this.checkMaterialNum(_loc4_.material) && Central.main.getMainChar().getGold() >= _loc4_.gold && (_loc4_.base ? Central.main.toolkit.hasItem(_loc4_.base.id) : true));
               }
               else
               {
                  this.panelContent.arrE.push(_loc6_,false);
               }
            }
            else
            {
               this.panelContent.arrE.push(_loc6_,false);
            }
            _loc1_++;
         }
      }
      
      private function initCharMaterialBox() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         _loc1_ = 0;
         while(_loc1_ < this.MATERIAL_BOX_PER_PAGE)
         {
            _loc3_ = ["mcExchange","panel","charMaterialBox","panelMC","item_" + _loc1_];
            _loc2_ = this.MATERIAL_BOX_PER_PAGE * this.currMaterialPage + _loc1_;
            if(_loc2_ < this.charMaterial.length)
            {
               _loc4_ = this.convertItemData(this.charMaterial[_loc1_]);
               this.panelContent.arrE.push(_loc3_,true);
               this.panelContent.arrG.push(_loc3_,_loc4_.id,_loc4_.require,false);
            }
            else
            {
               this.panelContent.arrE.push(_loc3_,false);
            }
            _loc1_++;
         }
      }
      
      private function initRoomList() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc7_:Object = null;
         var _loc8_:String = null;
         var _loc9_:MovieClip = null;
         var _loc10_:MovieClip = null;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         var _loc13_:String = null;
         var _loc14_:int = 3;
         _loc1_ = 0;
         while(_loc1_ < this.ROOM_PER_PAGE)
         {
            _loc4_ = this.ROOM_PER_PAGE * this.currRoomPage + _loc1_;
            _loc6_ = ["mcRoomList","panelMC","roomMC_" + _loc1_,"roomDetailMC"];
            this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].removeEventListener(MouseEvent.CLICK,this.onClickJoinRoomAsRoomList);
            this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].removeEventListener(MouseEvent.MOUSE_OVER,this.onClickRoomOver);
            this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].removeEventListener(MouseEvent.MOUSE_OUT,this.onClickRoomExit);
            if(_loc4_ < this.roomList.length)
            {
               _loc5_ = this.roomList[_loc4_];
               this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].addEventListener(MouseEvent.MOUSE_OVER,this.onClickRoomOver);
               this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].addEventListener(MouseEvent.MOUSE_OUT,this.onClickRoomExit);
               this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].addEventListener(MouseEvent.CLICK,this.onClickJoinRoomAsRoomList);
               this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_].buttonMode = true;
               this.panelContent.arrE.push(_loc6_,true);
               this.panelContent.arrA.push(this.concetArr(_loc6_,["lbl_room_name"]),_loc5_.roomName);
               this.panelContent.arrE.push(this.concetArr(_loc6_,["lockMC"]),_loc5_.bPasswordLocked);
               _loc2_ = 0;
               while(_loc2_ < _loc14_)
               {
                  _loc9_ = this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_]["roomDetailMC"]["playerMC_" + _loc2_]["photoHolder"];
                  GF.removeAllChild(_loc9_);
                  if(_loc2_ < _loc5_.teamA.length)
                  {
                     _loc7_ = this.charHashMap.find(_loc5_.teamA[_loc2_]);
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["playerMC_" + _loc2_,"levelTxt"]),"LV." + _loc7_.charLevel);
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["playerMC_" + _loc2_,"nameTxt"]),_loc7_.charName);
                     if(_loc7_.source == "facebook")
                     {
                        LoadPhoto.getInstance().load(this.FB_GRAPH_API + _loc7_.sourceId + "/picture?access_token=" + Central.main.ACCESS_TOKEN,_loc9_);
                     }
                     else
                     {
                        _loc9_.addChild(new DummyPhoto());
                     }
                  }
                  else
                  {
                     _loc9_.addChild(new noPhoto());
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["playerMC_" + _loc2_,"levelTxt"]),"---");
                     this.panelContent.arrA.push(this.concetArr(_loc6_,["playerMC_" + _loc2_,"nameTxt"]),"---");
                  }
                  _loc2_++;
               }
               _loc2_ = 0;
               while(_loc2_ < _loc14_)
               {
                  GF.removeAllChild(this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_]["roomDetailMC"]["enemyMC_" + _loc2_]);
                  if(_loc2_ < _loc5_.teamB.length)
                  {
                     _loc3_ = 0;
                     while(_loc3_ < _loc5_.teamB.length)
                     {
                        _loc5_.teamB[_loc3_] = _loc5_.teamB[_loc3_].replace("ene_","enemy");
                        _loc3_++;
                     }
                     _loc11_ = this.getEnemyIndexByEnemies(_loc5_.teamB);
                     if(_loc11_ >= 0)
                     {
                        _loc12_ = [];
                        _loc3_ = 0;
                        while(_loc3_ < this.enemyList[_loc11_].swfArr.length)
                        {
                           _loc13_ = this.enemyList[_loc11_].swfArr[_loc3_];
                           this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_]["roomDetailMC"]["enemyMC_" + _loc2_].addChild(MovieClip(Item.getItem(_loc13_).getAsset("StatichuntingHouse")));
                           _loc3_++;
                        }
                     }
                  }
                  _loc2_++;
               }
               this.panelContent.arrE.push(["mcRoomList","panelMC","roomMC_" + _loc1_,"btnCreate"],false);
               this.mc["mcRoomList"]["panelMC"]["roomMC_" + _loc1_]["roomDetailMC"]["level"].gotoAndStop(this.getIndexByQuest(_loc5_.quest) + 1);
            }
            else
            {
               this.panelContent.arrE.push(_loc6_,false);
               this.panelContent.arrB.push(["mcRoomList","panelMC","roomMC_" + _loc1_,"btnCreate"],this.onClickCreateFromRoomList,this.isZh ? "開設房間" : "Create Room",true);
               this.panelContent.arrE.push(["mcRoomList","panelMC","roomMC_" + _loc1_,"btnCreate"],true);
            }
            _loc1_++;
         }
      }
      
      private function getEnemyIndexByEnemies(param1:Array) : int
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.enemyList.length)
         {
            if(this.enemyList[_loc2_].display_boss.length == param1.length)
            {
               if(this.checkContent(this.enemyList[_loc2_].display_boss,param1))
               {
                  return _loc2_;
               }
            }
            _loc2_++;
         }
         return -1;
      }
      
      private function checkContent(param1:Array, param2:Array) : Boolean
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            if(param1.indexOf(param2[_loc3_]) >= 0)
            {
               _loc4_++;
            }
            _loc3_++;
         }
         return _loc4_ == param1.length;
      }
      
      private function getIndexByQuest(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = 0;
         loop0:
         while(_loc2_ < this.enemyList.length)
         {
            _loc3_ = 0;
            while(true)
            {
               if(_loc3_ >= this.enemyList[_loc2_].quest_obj.length)
               {
                  _loc2_++;
                  continue loop0;
               }
               if(param1 == this.enemyList[_loc2_].quest_obj[_loc3_].quest)
               {
                  break;
               }
               _loc3_++;
            }
            return _loc3_;
         }
         return -1;
      }
      
      private function getEnergyByQuestStr(param1:int, param2:String) : String
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.enemyList.length)
         {
            _loc4_ = 0;
            for(; _loc4_ < this.enemyList[_loc3_].quest_obj.length; _loc4_++)
            {
               if(param1 != this.enemyList[_loc3_].quest_obj[_loc4_].quest)
               {
                  continue;
               }
               switch(param2)
               {
                  case "create":
                     return "-" + this.enemyList[_loc3_].quest_obj[_loc4_].energy[0];
                  case "join":
                     return "-" + this.enemyList[_loc3_].quest_obj[_loc4_].energy[1];
               }
            }
            _loc3_++;
         }
         return "";
      }
      
      private function getEnergyByQuest(param1:int, param2:String) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.enemyList.length)
         {
            _loc4_ = 0;
            for(; _loc4_ < this.enemyList[_loc3_].quest_obj.length; _loc4_++)
            {
               if(param1 != this.enemyList[_loc3_].quest_obj[_loc4_].quest)
               {
                  continue;
               }
               switch(param2)
               {
                  case "create":
                     return this.enemyList[_loc3_].quest_obj[_loc4_].energy[0];
                  case "join":
                     return this.enemyList[_loc3_].quest_obj[_loc4_].energy[1];
               }
            }
            _loc3_++;
         }
         return 0;
      }
      
      private function getScoreByQuest(param1:int, param2:String) : String
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.enemyList.length)
         {
            _loc4_ = 0;
            for(; _loc4_ < this.enemyList[_loc3_].quest_obj.length; _loc4_++)
            {
               if(param1 != this.enemyList[_loc3_].quest_obj[_loc4_].quest)
               {
                  continue;
               }
               switch(param2)
               {
                  case "create":
                     return "~" + this.enemyList[_loc3_].quest_obj[_loc4_].score[0];
                  case "join":
                     return "~" + this.enemyList[_loc3_].quest_obj[_loc4_].score[1];
               }
            }
            _loc3_++;
         }
         return "";
      }
      
      private function setupPageChangeFunction(param1:Array, param2:int, param3:int, param4:int) : void
      {
         this.panelContent.arrC.push(this.concetArr(param1,["pageContralMC","btnPrevPage"]),this.onClickPrev,true);
         this.panelContent.arrC.push(this.concetArr(param1,["pageContralMC","btnNextPage"]),this.onClickNext,true);
         this.panelContent.arrE.push(this.concetArr(param1,["pageContralMC","btnPrevPage"]),param2 > 0);
         this.panelContent.arrE.push(this.concetArr(param1,["pageContralMC","btnNextPage"]),param2 < int((param3 - 1) / param4));
         this.panelContent.arrE.push(this.concetArr(param1,["pageContralMC"]),param3 > param4);
      }
      
      private function concetArr(param1:Array, param2:Array) : Array
      {
         var _loc3_:Array = [];
         return _loc3_.concat(param1,param2);
      }
      
      private function getTargetMC(param1:Array) : MovieClip
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = this.mc;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = _loc3_[param1[_loc2_]];
            _loc2_++;
         }
         return _loc3_;
      }
      
      private function setConnectTimeout() : void
      {
         this.currConnectedTime = 0;
         this.connectionTimer = new Timer(1000);
         this.connectionTimer.removeEventListener(TimerEvent.TIMER,this.checkConnectTimeout);
         this.connectionTimer.addEventListener(TimerEvent.TIMER,this.checkConnectTimeout);
         this.connectionTimer.start();
      }
      
      private function checkConnectTimeout(param1:TimerEvent) : void
      {
         ++this.currConnectedTime;
         if(this.currConnectedTime >= this.SERVER_CONNECT_TIMEOUT)
         {
            this.showConnectionTimeout();
         }
      }
      
      private function showConnectionTimeout() : void
      {
         this.removeConnectTimeout();
         this.hide();
      }
      
      private function removeConnectTimeout() : void
      {
         this.connectionTimer.stop();
         this.connectionTimer.removeEventListener(TimerEvent.TIMER,this.checkConnectTimeout);
         this.connectionTimer = null;
      }
      
      private function hide() : void
      {
         if(this.connectionTimer != null)
         {
            this.connectionTimer.stop();
         }
         if(this.energyRefillTimer != null)
         {
            this.energyRefillTimer.stop();
         }
         Central.panel.getInstance().hide(this);
      }
      
      private function setPVEServer(param1:Array) : void
      {
         var _loc2_:Object = null;
         if(param1 != null && this.selectedServerIndex > 0 && this.selectedServerIndex < param1.length)
         {
            _loc2_ = param1[this.selectedServerIndex];
            param1.splice(this.selectedServerIndex,1);
            param1.unshift(_loc2_);
         }
         this._pveServerArg = param1;
         if(Central.skillProfiles != null && Central.skillProfiles["pve"] != null)
         {
            Central.main.getMainChar().setSkillList((Central.skillProfiles["pve"] as Array).concat());
         }
         Central.main.amfClient.service("CharacterDAO.applySkillProfile",[Central.main.account.getAccountSessionKey(),"pve"],this.onPveProfileApplied);
      }
      
      private function onPveProfileApplied(param1:Object) : void
      {
         Central.main.validateAmfResponse(param1);
         Central.main.socket.setUpServer(this._pveServerArg,Central.main.getMainChar().getData(DBCharacterData.ID),this.setPVEServerCallback);
      }
      
      private function stopAllPopup() : void
      {
         this.mc["rankingListMC"].gotoAndStop("idle");
         this.mc["popupEnemyListMC"].gotoAndStop("idle");
         this.mc["mcExchange"].gotoAndStop("idle");
         this.mc["popUpJoinRoom"].gotoAndStop("idle");
         this.mc["mcRoomList"].gotoAndStop("idle");
      }
      
      public function creatRoom(param1:String, param2:Array) : void
      {
         Central.main.hideAmfLoading();
         this.currMC = [];
         this.currRoomName = param1.replace("room:","");
         this.gotoAndPlay("waitingRoom");
         this.isReady = false;
         this.isStartBattle = false;
         this.isJoinRoom = true;
         this.isAllReady = false;
         Central.main.pveCurrEnemyLevel = this.LEVEL_INDEX[this.getIndexByQuest(this.request)];
         this.roomHost = Central.main.getMainChar().getCharacterId();
         this.teamEnemyList = [];
         this.teamEnemyList.push(this.enemyList[this.currSelectedBoss].swfArr);
         this.pendingEnemyLoad = false;
         this.teamMemberList = [];
         this.teamMemberList.push(Central.main.getMainChar());
         this.readyPlayerArr = [];
         this.isAllReady = true;
         this.gotoAndPlay("roomMC");
      }
      
      public function joinRoom(param1:String, param2:String, param3:Array, param4:Array, param5:Array, param6:String, param7:int) : void
      {
         Out.debug("PVE","JOIN ROOM");
         var _loc8_:int = 0;
         Central.main.hideAmfLoading();
         this.currMC = [];
         this.currRoomName = param1.replace("room:","");
         this.isJoinRoom = true;
         this.isReady = false;
         this.isStartBattle = false;
         this.isAllReady = false;
         this.roomHost = param6;
         if(param6 == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            Out.debug("PVE","onConfirmSetPost");
            Central.main.socket.onConfirmSetPost([param2],[]);
         }
         if(this.teamMemberList.indexOf(param2) >= 0)
         {
            Out.debug("PVE","teamMemberList bigger than 0");
            return;
         }
         Out.debug("PVE","getPlayerDataByID");
         this.getPlayerDataByID(param2);
      }
      
      public function onConfirmSetPostEvent(param1:Array, param2:Array) : void
      {
      }
      
      public function selfJoinRoom(param1:String, param2:String, param3:Array, param4:Array, param5:Array, param6:String, param7:int, param8:int) : void
      {
         var _loc9_:int = 0;
         var _loc10_:Object = null;
         Central.main.hideAmfLoading();
         this.currMC = [];
         this.gotoAndPlay("waitingRoom");
         this.currRoomName = param1.replace("room:","");
         this.isJoinRoom = true;
         this.isReady = false;
         this.isStartBattle = false;
         this.isAllReady = false;
         this.roomHost = param6;
         this.teamMemberList = [];
         this.teamEnemyList = [];
         this.pendingEnemyLoad = false;
         this.request = param8;
         Central.main.pveCurrEnemyLevel = this.LEVEL_INDEX[this.getIndexByQuest(this.request)];
         _loc9_ = 0;
         while(_loc9_ < param5.length)
         {
            _loc10_ = this.getEnemyData(param5[_loc9_].replace("ene_","enemy"));
            if(_loc10_ != null && _loc10_.swfName != null)
            {
               this.teamEnemyList.push(_loc10_.swfName);
            }
            _loc9_++;
         }
         this.teamMemberList.push(Central.main.getMainChar());
         this.gotoAndPlay("roomMC");
         _loc9_ = 0;
         while(_loc9_ < param3.length)
         {
            if(param3[_loc9_] != "" + Central.main.getMainChar().getCharacterId())
            {
               this.getPlayerDataByID(param3[_loc9_]);
            }
            _loc9_++;
         }
      }
      
      private function updateTeamMemberInfo(param1:int) : void
      {
         Out.debug("updateTeamMemberInfo","start");
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:Array = ["wind","fire","lightning","earth","water"];
         var _loc6_:int = 3;
         var _loc7_:int = 0;
         _loc2_ = 0;
         Out.debug("updateTeamMemberInfo","1");
         Out.debug("teamMemberList",String(this.teamMemberList.length));
         while(_loc2_ < this.teamMemberList.length)
         {
            if(this.teamMemberList[_loc2_].getCharacterId() == param1)
            {
               _loc3_ = this.teamMemberList[_loc2_];
               break;
            }
            _loc2_++;
         }
         Out.debug("updateTeamMemberInfo","2");
         _loc2_ = 0;
         while(_loc2_ < this.PLAYER_PER_ROOM)
         {
            if(this.mc["teamA_" + _loc2_].charID == "" + param1)
            {
               _loc4_ = _loc2_;
               break;
            }
            _loc2_++;
         }
         Out.debug("updateTeamMemberInfo","3");
         var _loc8_:MovieClip = this.mc["teamA_" + _loc4_]["playerMC"]["pofileMc"];
         Out.debug("updateTeamMemberInfo","4");
         _loc8_["readyTxt"].text = this.isZh ? "準備" : "Ready";
         Out.debug("updateTeamMemberInfo","5");
         Out.debug("readyPlayerArr",String(this.readyPlayerArr.length));
         Out.debug("readyPlayerArr",GF.printObject(this.readyPlayerArr));
         Out.debug("updateTeamMemberInfo","6");
         if(this.readyPlayerArr.indexOf("" + _loc3_.getCharacterId()) >= 0)
         {
            _loc8_["readyTxt"].visible = true;
         }
         else
         {
            _loc8_["readyTxt"].visible = false;
         }
         Out.debug("updateTeamMemberInfo","7");
         _loc8_["hostMc"].visible = this.roomHost == _loc3_.getCharacterId();
         _loc8_["hostMc"]["lbl_loginnotice"].text = this.isZh ? "房主" : "Host";
         _loc8_["userInfoMc"]["char_name"].text = _loc3_.getCharacterName();
         _loc8_["userInfoMc"]["emblemIcon"].visible = Central.main.account.getAccountType() == Central.main.account.PREMIUM;
         _loc8_["userInfoMc"]["charLevelMC"]["levelTxt"].text = _loc3_.getLevel();
         _loc8_["userInfoMc"]["rankIcon"].gotoAndPlay(_loc3_.getData(DBCharacterData.RANK));
         _loc2_ = 0;
         Out.debug("updateTeamMemberInfo","8");
         while(_loc2_ < _loc5_.length)
         {
            if(_loc3_.hasSkillType(_loc5_[_loc2_]))
            {
               _loc7_++;
               _loc8_["userInfoMc"]["skillBtn" + _loc7_].visible = true;
               _loc8_["userInfoMc"]["skillBtn" + _loc7_].gotoAndPlay(_loc5_[_loc2_]);
            }
            _loc2_++;
         }
         Out.debug("updateTeamMemberInfo","9");
         _loc2_ = _loc7_ + 1;
         Out.debug("updateTeamMemberInfo","10");
         while(_loc2_ <= _loc6_)
         {
            _loc8_["userInfoMc"]["skillBtn" + _loc2_].visible = false;
            _loc2_++;
         }
         Out.debug("updateTeamMemberInfo","11");
         Central.main.disableButton(_loc8_["userInfoMc"]["kickBtn"],this.onClickKickPlayer);
         Out.debug("updateTeamMemberInfo","12");
         Central.main.initButton(_loc8_["userInfoMc"]["kickBtn"],this.onClickKickPlayer,this.isZh ? "踢除" : "Kick");
         Out.debug("updateTeamMemberInfo","13");
         if(this.roomHost == Central.main.getMainChar().getCharacterId())
         {
            if(_loc3_.getCharacterId() == Central.main.getMainChar().getCharacterId())
            {
               _loc8_["userInfoMc"]["kickBtn"].visible = false;
            }
            else
            {
               _loc8_["userInfoMc"]["kickBtn"].visible = true;
            }
         }
         else
         {
            _loc8_["userInfoMc"]["kickBtn"].visible = false;
         }
         Out.debug("updateTeamMemberInfo","14");
         GF.removeAllChild(_loc8_["holder"]);
         Out.debug("updateTeamMemberInfo","15");
         _loc3_.playStand();
         Out.debug("updateTeamMemberInfo","16");
         _loc8_["holder"].addChild(_loc3_.getSwf());
         Out.debug("updateTeamMemberInfo","17");
      }
      
      public function playerLeave(param1:String) : void
      {
         var _loc2_:int = 0;
         if(param1 == this.roomHost || param1 == Central.main.getMainChar().getCharacterId())
         {
            this.leaveRoom();
            return;
         }
         if(this.waittingToLoadChar)
         {
            if(this.waittingToLoadChar.indexOf(param1) >= 0)
            {
               this.waittingToLoadChar.splice(this.waittingToLoadChar.indexOf(param1),1);
            }
         }
         _loc2_ = 0;
         while(_loc2_ < this.teamMemberList.length)
         {
            if(this.teamMemberList[_loc2_].getCharacterId() == int(param1))
            {
               this.leavePlayerID = int(param1);
               this.teamMemberList.splice(_loc2_,1);
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.PLAYER_PER_ROOM)
         {
            if(Boolean(this.mc["teamA_" + _loc2_]) && this.mc["teamA_" + _loc2_].charID == param1)
            {
               this.mc["teamA_" + _loc2_].charID = "";
               this.mc["teamA_" + _loc2_].gotoAndPlay("hide");
            }
            _loc2_++;
         }
         this.gjCheckAllReady();
         this.loadPanelContent();
      }
      
      private function setPVEServerCallback() : void
      {
         Central.main.connect();
      }
      
      // Genjutsu: Start opens when everyone else in the room is ready (also alone or as two).
      private function gjCheckAllReady() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:String = String(Central.main.getMainChar().getCharacterId());
         _loc1_ = 0;
         while(_loc1_ < this.PLAYER_PER_ROOM)
         {
            if(this.mc != null && this.mc["teamA_" + _loc1_] != null && this.mc["teamA_" + _loc1_].charID != "" && String(this.mc["teamA_" + _loc1_].charID) != _loc3_)
            {
               if(this.readyPlayerArr == null || this.readyPlayerArr.indexOf(String(this.mc["teamA_" + _loc1_].charID)) < 0)
               {
                  this.isAllReady = false;
                  return;
               }
               _loc2_++;
            }
            _loc1_++;
         }
         this.isAllReady = this.waittingToLoadChar == null || this.waittingToLoadChar.length == 0;
      }

      public function ClickReadyResponse(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.readyPlayerArr = param1;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(int(param1[_loc2_]) == this.leavePlayerID)
            {
               this.leavePlayerID = -1;
            }
            else
            {
               _loc3_ = 0;
               while(_loc3_ < this.PLAYER_PER_ROOM)
               {
                  if(this.mc["teamA_" + _loc3_].charID == param1[_loc2_])
                  {
                     this.mc["teamA_" + _loc3_]["playerMC"]["pofileMc"]["readyTxt"].visible = true;
                     break;
                  }
                  _loc3_++;
               }
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(param1[_loc2_] == Central.main.getMainChar().getCharacterId())
            {
               this.isReady = true;
               break;
            }
            _loc2_++;
         }
         this.gjCheckAllReady();
         this.loadPanelContent();
      }
      
      public function cancelReadyResponse(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < Central.main.PvpPVMode)
         {
            this.mc["teamA_" + _loc2_]["playerMC"]["pofileMc"]["readyTxt"].visible = false;
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = 0;
            while(_loc3_ < this.PLAYER_PER_ROOM)
            {
               if(this.mc["teamA_" + _loc3_].charID == param1[_loc2_])
               {
                  this.mc["teamA_" + _loc3_]["playerMC"]["pofileMc"]["readyTxt"].visible = true;
                  break;
               }
               _loc3_++;
            }
            _loc2_++;
         }
         if(param1.indexOf("" + Central.main.getMainChar().getCharacterId()) < 0)
         {
            this.isReady = false;
            this.isStartBattle = false;
         }
         this.readyPlayerArr = param1;
         this.gjCheckAllReady();
         this.loadPanelContent();
      }
      
      private function getCharacterIndexByID(param1:int) : int
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.teamMemberList.length)
         {
            if(this.teamMemberList[_loc2_].getCharacterId() == param1)
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      private function onResetReady() : void
      {
      }
      
      public function onKickEvent(param1:String) : void
      {
         this.playerLeave(param1);
      }
      
      private function loadEnemy(param1:Array) : void
      {
         var _loc2_:int = 0;
         this.swfPath = [];
         this.loadingEnemySwfArr = param1;
         _loc2_ = 0;
         while(_loc2_ < this.loadingEnemySwfArr.length)
         {
            this.swfPath.push("swf/enemies/" + this.loadingEnemySwfArr[_loc2_] + ".swf");
            _loc2_++;
         }
         this.loadEnemySwf(this.swfPath);
      }
      
      private function getEnemyData(param1:String) : Object
      {
         return Central.main.ENEMY_DATA.find(param1);
      }
      
      private function loadEnemySwf(param1:Array) : void
      {
         Central.main.loadSwf(param1,this.setEnemy);
      }
      
      private function convertEnemyData() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         _loc1_ = 0;
         while(_loc1_ < this.enemyList.length)
         {
            _loc3_ = this.enemyList[_loc1_].display_boss;
            this.enemyList[_loc1_].name = "";
            this.enemyList[_loc1_].swfArr = [];
            _loc2_ = 0;
            while(_loc2_ < _loc3_.length)
            {
               _loc4_ = this.getEnemyData(_loc3_[_loc2_]);
               if(this.enemyList[_loc1_].name.length > 0)
               {
                  this.enemyList[_loc1_].name += "&" + _loc4_.name;
               }
               else
               {
                  this.enemyList[_loc1_].name += _loc4_.name;
               }
               this.enemyList[_loc1_].swfArr.push(_loc4_.swfName);
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      private function setEnemy(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:Item = null;
         var _loc5_:String = null;
         var _loc6_:MovieClip = null;
         var _loc7_:Array = [];
         this.currEnemySwfObj = param1;
         _loc2_ = 0;
         while(_loc2_ < this.loadingEnemySwfArr.length)
         {
            _loc5_ = this.loadingEnemySwfArr[_loc2_];
            _loc4_ = new Item(_loc5_);
            _loc4_.setSwf(param1["swf/enemies/" + _loc5_ + ".swf"]);
            Item.setItem(_loc4_);
            _loc2_++;
         }
         if(Boolean(this.currMC) && this.currMC.length > 0)
         {
            if(this.currMC[this.currMC.length - 1] == "mcRoomList")
            {
               return;
            }
         }
         if(this.mc.name == "lobbyMC" && this.currMC.length == 0)
         {
            return;
         }
         if(this.mc.name == "waitingRoomPanel")
         {
            _loc3_ = this.mc["teamBMC"]["teamB"];
         }
         else
         {
            _loc3_ = this.mc["popupEnemyListMC"]["panelMC"];
         }
         _loc2_ = 0;
         while(_loc2_ < this.loadingEnemySwfArr.length)
         {
            _loc5_ = this.loadingEnemySwfArr[_loc2_];
            GF.removeAllChild(_loc3_["previewMc_" + _loc2_]);
            _loc6_ = MovieClip(Item.getItem(_loc5_).getAsset("StatichuntingHouse"));
            if(_loc6_ != null)
            {
               _loc3_["previewMc_" + _loc2_].addChild(_loc6_);
            }
            _loc2_++;
         }
         this.loadingEnemySwfArr = [];
      }
      
      private function setEnemyDisplay() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         _loc1_ = 0;
         while(_loc1_ < this.BOSS_PER_PAGE)
         {
            _loc2_ = this.BOSS_PER_PAGE * this.currBossPage + _loc1_;
            _loc4_ = ["popupEnemyListMC","panelMC","enemyDisplay_" + _loc1_];
            if(this.checkMCStatus(_loc4_))
            {
               if(_loc2_ < this.enemyList.length)
               {
                  _loc3_ = this.enemyList[_loc2_];
                  this.panelContent.arrB.push(this.concetArr(_loc4_,["btn"]),this.onClickSelectBoss,_loc3_.name,true);
                  this.panelContent.arrE.push(_loc4_,true);
               }
               else
               {
                  this.panelContent.arrE.push(_loc4_,false);
               }
            }
            _loc1_++;
         }
      }
      
      private function leaveRoom() : void
      {
         this.isJoinRoom = false;
         this.gotoAndPlay("backToInfo");
         Central.main.socket.joinLobby();
      }
      
      public function joinLobby() : void
      {
         Out.debug("PVE","joinLobby");
         if(this.isFirstLogin)
         {
            this.isFirstLogin = false;
            return;
         }
         this.gotoAndPlay("backToInfo");
      }
      
      public function joinRoomFail(param1:int) : void
      {
         var _loc2_:String = null;
         if(this.isQuickJoin)
         {
            if(this.roomList.length > 1)
            {
               this.currRoomName = this.getNextRoomID();
               if(this.currRoomName == "")
               {
                  Central.main.showInfo(this.isZh ? "沒有有效房間!" : "Room Not Found!");
                  Central.main.hideAmfLoading();
                  return;
               }
               Central.main.socket.joinRoom(this.currRoomName,"");
            }
            else
            {
               Central.main.showInfo(this.isZh ? "沒有有效房間!" : "Room Not Found!");
               Central.main.hideAmfLoading();
            }
            return;
         }
         Central.main.hideAmfLoading();
         switch(param1)
         {
            case 0:
               _loc2_ = Central.main.langLib.get(1636)[27];
               break;
            case 2:
               _loc2_ = Central.main.langLib.get(1636)[49];
               break;
            case 3:
               _loc2_ = Central.main.langLib.get(1636)[50];
               break;
            default:
               _loc2_ = Central.main.langLib.get(1636)[27];
         }
         Central.main.showInfo(_loc2_);
      }
      
      private function initChatBox() : void
      {
         var _loc1_:MovieClip = null;
         switch(this.mc.name)
         {
            case "lobbyMC":
               _loc1_ = this.mc["chatBoxMc"];
               break;
            case "waitingRoomPanel":
               _loc1_ = this.mc["detailBox"]["chatBoxMc"];
         }
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.font = "Arial";
         _loc2_.size = 14;
         _loc1_["chatDisplayMc"].setStyle("textFormat",_loc2_);
         _loc1_["chatInputMc"].removeEventListener(KeyboardEvent.KEY_UP,this.chatInputHandler);
         _loc1_["chatInputMc"].addEventListener(KeyboardEvent.KEY_UP,this.chatInputHandler);
      }
      
      private function chatInputHandler(param1:KeyboardEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:MovieClip = null;
         if(KeyboardEvent(param1).keyCode == Keyboard.ENTER)
         {
            switch(this.mc.name)
            {
               case "lobbyMC":
                  _loc3_ = this.mc["chatBoxMc"];
                  break;
               case "waitingRoomPanel":
                  _loc3_ = this.mc["detailBox"]["chatBoxMc"];
            }
            _loc2_ = _loc3_["chatInputMc"].text;
            _loc2_ = Central.main.verifyChatInput(_loc2_);
            if(_loc2_.length > 0)
            {
               Central.main.socket.sendLobbyMessage(_loc2_);
               _loc3_["chatInputMc"].text = "";
            }
         }
      }
      
      public function onIncomingRoomMessage(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         param1 = Base64.decode(param1);
         var _loc3_:RegExp = /</g;
         param1 = param1.replace(_loc3_,"&lt;");
         switch(this.mc.name)
         {
            case "lobbyMC":
               return;
            case "waitingRoomPanel":
               _loc2_ = this.mc["detailBox"]["chatBoxMc"];
         }
         _loc2_["chatDisplayMc"].htmlText += param1;
         _loc2_["chatDisplayMc"].verticalScrollPosition = _loc2_["chatDisplayMc"].maxVerticalScrollPosition;
      }
      
      public function onIncomingLobbyMessage(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         param1 = Base64.decode(param1);
         var _loc3_:RegExp = /</g;
         param1 = param1.replace(_loc3_,"&lt;");
         switch(this.mc.name)
         {
            case "lobbyMC":
               _loc2_ = this.mc["chatBoxMc"];
               break;
            case "waitingRoomPanel":
               return;
         }
         _loc2_["chatDisplayMc"].htmlText += param1;
         _loc2_["chatDisplayMc"].verticalScrollPosition = _loc2_["chatDisplayMc"].maxVerticalScrollPosition;
      }
      
      private function finishLoadCharacterSwf() : void
      {
         var _loc1_:* = 0;
         Central.main.hideAmfLoading();
         var _loc2_:String = "" + this.waittingToLoadChar[0];
         this.waittingToLoadChar.splice(0,1);
         if(this.waittingToLoadChar.length > 0)
         {
            this.getPlayerDataByID(this.waittingToLoadChar[0]);
         }
         else if(this.pendingEnemyLoad)
         {
            this.pendingEnemyLoad = false;
            this.loadEnemy(this.teamEnemyList);
         }
         _loc1_ = 0;
         while(_loc1_ < this.PLAYER_PER_ROOM)
         {
            if(this.mc["teamA_" + _loc1_].charID == _loc2_)
            {
               this.mc["teamA_" + _loc1_].gotoAndPlay("show");
               break;
            }
            _loc1_++;
         }
         // Genjutsu: a ninja who pressed Ready before this screen had loaded them left the
         // host's Start button locked: the room is counted again once they are in.
         this.gjCheckAllReady();
         this.loadPanelContent();
      }
      
      private function getScoreByID(param1:String, param2:Array) : String
      {
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < param2.length)
         {
            if(param2[_loc3_].character_id == param1)
            {
               return param2[_loc3_].score;
            }
            _loc3_++;
         }
         return "-";
      }
      
      private function checkMCStatus(param1:Array) : Boolean
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         if(!this.mc)
         {
            return false;
         }
         _loc2_ = this.mc;
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_ = _loc2_[param1[_loc3_]];
            if(!_loc2_)
            {
               return false;
            }
            _loc3_++;
         }
         return true;
      }
      
      private function showSelectedEnemyLevel(param1:Object) : void
      {
         this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["upperBtn"]["btn"]["txt"].text = param1.name;
         this.gjBossNameColor();
         this.mc["popupEnemyListMC"]["panelMC"]["rollMC"].visible = true;
         this.initLevelButton(param1.quest_obj);
         this.mc["popupEnemyListMC"]["panelMC"]["rollMC"].gotoAndPlay("show");
      }
      
      private function initLevelButton(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.MAX_LEVEL_LENGTH)
         {
            this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc2_].visible = false;
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc4_ = int(param1[_loc2_].quest) % 10;
            _loc3_ = param1[_loc2_].energy;
            this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc4_].removeEventListener(MouseEvent.CLICK,this.onClickSelectLevel);
            this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc4_].addEventListener(MouseEvent.CLICK,this.onClickSelectLevel);
            this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc4_].buttonMode = true;
            this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc4_]["createTxt"].text = "-" + _loc3_[0];
            _loc2_++;
         }
         this.currSelectedLevel = int(param1[0].quest) % 10;
      }
      
      private function getQuestObjByLevel(param1:Array, param2:int) : Object
      {
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(int(param1[_loc3_].quest) % 10 == param2)
            {
               return param1[_loc3_];
            }
            _loc3_++;
         }
         return param1.length > 0 ? param1[0] : null;
      }
      
      private function setLevelFilter(param1:int) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.MAX_LEVEL_LENGTH)
         {
            if(_loc2_ == param1)
            {
               this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc2_].filters = [this.yellowFilter];
            }
            else
            {
               this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc2_].filters = null;
            }
            _loc2_++;
         }
      }
      
      public function updateRoomSummaryPanel(param1:Array, param2:HashMap, param3:Boolean) : void
      {
         var _loc4_:int = 0;
         this.roomList = [];
         this.charHashMap = param2;
         _loc4_ = 0;
         while(_loc4_ < param1.length)
         {
            if(this.isQuickJoin)
            {
               if(!param1[_loc4_].bPasswordLocked)
               {
                  this.roomList.push(param1[_loc4_]);
               }
            }
            else
            {
               this.roomList.push(param1[_loc4_]);
            }
            _loc4_++;
         }
         if(this.isQuickJoin)
         {
            if(this.roomList.length > 0)
            {
               this.currRoomName = this.roomList[this.random(0,this.roomList.length)].roomName.replace("room:","");
               Central.main.socket.joinRoom(this.currRoomName,"");
            }
            else
            {
               Central.main.showInfo(this.isZh ? "沒有有效房間!" : "Room Not Found!");
               Central.main.hideAmfLoading();
            }
            return;
         }
         Central.main.hideAmfLoading();
         if(this.isRefresh)
         {
            this.onShowInitRoomList();
         }
         else
         {
            this.mc["mcRoomList"].gotoAndPlay("show");
         }
      }
      
      private function convertRewardData(param1:Array) : Object
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Object = {};
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc4_ = this.getTypeByID(param1[_loc2_].target);
            if(!_loc6_[_loc4_])
            {
               _loc6_[_loc4_] = [];
            }
            if(param1[_loc2_].target.indexOf("_cs") < 0)
            {
               _loc5_ = [];
               _loc3_ = 0;
               while(_loc3_ < param1[_loc2_].material.length)
               {
                  _loc5_.push(this.convertItemData(param1[_loc2_].material[_loc3_]));
                  _loc3_++;
               }
               _loc6_[_loc4_].push({
                  "base":(param1[_loc2_].base ? this.convertItemData(param1[_loc2_].base) : null),
                  "target":this.convertItemData(param1[_loc2_].target),
                  "material":_loc5_,
                  "gold":param1[_loc2_].gold
               });
            }
            _loc2_++;
         }
         return _loc6_;
      }
      
      private function getTabClassByName(param1:String) : MovieClip
      {
         switch(param1)
         {
            case "wpn":
               return new btnTabWpn();
            case "item":
               return new btnTabItem();
            case "skill":
               return new btnTabSkill();
            case "back":
               return new btnTabBack();
            case "set":
               return new btnTabSet();
            case "acsy":
               return new btnTabAcsy();
            case "pet":
               return new btnTabPet();
            case "hair":
               return new btnTabHair();
            default:
               return null;
         }
      }
      
      private function getTypeByID(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.ITEM_TYPE.length)
         {
            if(param1.indexOf(this.ITEM_TYPE[_loc3_]) >= 0)
            {
               return this.ITEM_TYPE[_loc3_];
            }
            _loc3_++;
         }
         return "";
      }
      
      private function convertItemData(param1:String) : Object
      {
         var _loc2_:int = 0;
         var _loc3_:Array = param1.split(":");
         return {
            "id":_loc3_[0].replace("_",""),
            "require":int(_loc3_[1])
         };
      }
      
      private function getMaterialNum(param1:String) : int
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         _loc2_ = 0;
         while(_loc2_ < this.charMaterial.length)
         {
            _loc3_ = this.convertItemData(this.charMaterial[_loc2_]);
            if(_loc3_.id == param1)
            {
               return int(_loc3_.require);
            }
            _loc2_++;
         }
         return 0;
      }
      
      private function checkMaterialNum(param1:Array) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(this.getMaterialNum(param1[_loc2_].id) < param1[_loc2_].require)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      private function countEnergyTime(param1:TimerEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         --this.currRemainTime;
         if(this.currRemainTime <= 0)
         {
            this.currCharEnergy += this.ENEGRY_PER_REFILL;
            if(this.currCharEnergy >= this.maxCharEnergy)
            {
               this.currCharEnergy = this.maxCharEnergy;
               this.currRemainTime = 0;
            }
            else
            {
               this.currRemainTime = this.ENEGRY_REFILL_TIME;
            }
            this.updateEnemyBar(this.currCharEnergy);
         }
         else
         {
            _loc2_ = int(this.currRemainTime / 60);
            _loc3_ = int(this.currRemainTime % 60);
            if(this.checkMCStatus(["popupEnemyListMC","panelMC","energyBar"]))
            {
               this.mc["popupEnemyListMC"]["panelMC"]["energyBar"]["timerTxt"].text = _loc2_ + " : " + _loc3_ + "/" + "+" + this.ENEGRY_PER_REFILL;
               this.mc["energyBar"]["timerTxt"].text = _loc2_ + " : " + _loc3_ + "/" + "+" + this.ENEGRY_PER_REFILL;
            }
            else if(this.checkMCStatus(["energyBar"]))
            {
               this.mc["energyBar"]["timerTxt"].text = _loc2_ + " : " + _loc3_ + "/" + "+" + this.ENEGRY_PER_REFILL;
            }
         }
      }
      
      private function updateEnemyBar(param1:int) : void
      {
         if(this.checkMCStatus(["popupEnemyListMC","panelMC","energyBar"]))
         {
            this.mc["popupEnemyListMC"]["panelMC"]["energyBar"]["txt"].text = this.currCharEnergy + "/" + this.maxCharEnergy;
            this.mc["popupEnemyListMC"]["panelMC"]["energyBar"]["bar"].width = this.ENERGY_BAR_WIDTH * (this.currCharEnergy / this.maxCharEnergy);
            this.mc["energyBar"]["txt"].text = this.currCharEnergy + "/" + this.maxCharEnergy;
            this.mc["energyBar"]["bar"].width = this.ENERGY_BAR_WIDTH * (this.currCharEnergy / this.maxCharEnergy);
         }
         else if(this.checkMCStatus(["energyBar"]))
         {
            this.mc["energyBar"]["txt"].text = this.currCharEnergy + "/" + this.maxCharEnergy;
            this.mc["energyBar"]["bar"].width = this.ENERGY_BAR_WIDTH * (this.currCharEnergy / this.maxCharEnergy);
         }
         if(param1 >= this.maxCharEnergy)
         {
            if(this.checkMCStatus(["popupEnemyListMC","panelMC","energyBar"]))
            {
               this.mc["popupEnemyListMC"]["panelMC"]["energyBar"]["timerTxt"].text = this.isZh ? "已滿" : "full";
               this.mc["energyBar"]["timerTxt"].text = this.isZh ? "已滿" : "full";
            }
            else if(this.checkMCStatus(["energyBar"]))
            {
               this.mc["energyBar"]["timerTxt"].text = this.isZh ? "已滿" : "full";
            }
            this.energyRefillTimer.stop();
         }
      }
      
      private function getNextRoomID() : String
      {
         var _loc1_:int = 0;
         var _loc2_:int = this.getIndexByRoomID("room:" + this.currRoomName);
         if(_loc2_ < 0)
         {
            return "";
         }
         this.roomList.splice(_loc2_,1);
         var _loc3_:int = this.random(0,this.roomList.length);
         return this.roomList[_loc3_].roomName.replace("room:","");
      }
      
      private function getIndexByRoomID(param1:String) : int
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.roomList.length)
         {
            if(this.roomList[_loc2_].roomName == param1)
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      private function random(param1:int, param2:int) : int
      {
         var _loc3_:int = param2 - param1;
         return param1 + Math.random() * _loc3_;
      }
      
      public function show() : void
      {
         this.gotoAndPlay("show");
      }
      
      public function onShowConnectPVEServer() : void
      {
         this.isFirstLogin = true;
         this["loading"]["dateTxt"].text = String(Central.main.langLib.get(100));
         this.stop();
         this.getPVEServerStatus();
      }
      
      public function showChooseServer() : void
      {
         var _loc1_:Class = null;
         if(this.choosePanel != null)
         {
            return;
         }
         try
         {
            _loc1_ = Class(getDefinitionByName("Panel_PVE_2016_fla.popup_choose_server_ani_1"));
         }
         catch(e:Error)
         {
            try
            {
               _loc1_ = Class(getDefinitionByName("popup_choose_server_ani_1"));
            }
            catch(e2:Error)
            {
               _loc1_ = null;
            }
         }
         if(_loc1_ == null)
         {
            this.getPVEServerStatus();
            return;
         }
         this.choosePanel = new _loc1_() as MovieClip;
         this.choosePanel.x = 0;
         this.choosePanel.y = 0;
         this._chooseWired = false;
         this._choosePollFrames = 0;
         this.addChild(this.choosePanel);
         this.choosePanel.gotoAndPlay(2);
         this.choosePanel.addEventListener(Event.ENTER_FRAME,this.onChoosePanelFrame);
      }
      
      private function onChoosePanelFrame(param1:Event) : void
      {
         if(this.choosePanel == null)
         {
            return;
         }
         if(this.choosePanel["panelMc"] == null)
         {
            ++this._choosePollFrames;
            if(this._choosePollFrames > 90)
            {
               this.choosePanel.removeEventListener(Event.ENTER_FRAME,this.onChoosePanelFrame);
               this.onCloseChooseServer();
               this.getPVEServerStatus();
            }
            return;
         }
         this.choosePanel.removeEventListener(Event.ENTER_FRAME,this.onChoosePanelFrame);
         this.onChooseWorld(this.choosePanel);
      }
      
      public function onChooseWorld(param1:MovieClip) : void
      {
         if(this._chooseWired)
         {
            return;
         }
         this._chooseWired = true;
         param1.stop();
         param1["panelMc"]["lbl_select_server"].text = Central.main.langLib.titleTxt(TitleData.SELECTASERVER);
         param1["panelMc"]["btnClose"].addEventListener(MouseEvent.CLICK,this.pveCloseServerToVillage);
         Central.main.initButton(param1["panelMc"]["serverBtn1"],this.onClickChooseServer,this.pveServerList != null && this.pveServerList.length > 0 ? this.pveServerList[0].name : "Server 1");
         Central.main.initButton(param1["panelMc"]["serverBtn2"],this.onClickChooseServer,this.pveServerList != null && this.pveServerList.length > 1 ? this.pveServerList[1].name : "Server 2");
      }
      
      public function onCloseChooseServer(param1:MouseEvent = null) : void
      {
         if(this.choosePanel != null)
         {
            this.choosePanel.removeEventListener(Event.ENTER_FRAME,this.onChoosePanelFrame);
            if(this.choosePanel.parent != null)
            {
               this.choosePanel.parent.removeChild(this.choosePanel);
            }
            this.choosePanel = null;
         }
      }
      
      public function pveCloseServerToVillage(param1:MouseEvent = null) : void
      {
         this.onCloseChooseServer();
         this.onClickHide(null);
      }
      
      public function onClickChooseServer(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "serverBtn1":
               this.selectedServerIndex = 0;
               break;
            case "serverBtn2":
               this.selectedServerIndex = 1;
         }
         Central.main.pveChosenServerIndex = this.selectedServerIndex;
         this.onCloseChooseServer();
         this.setPVEServer(this.pveServerList);
      }
      
      public function onPlayerCount(param1:String) : void
      {
         if(Boolean(this["lobbyMC"]) && Boolean(this["lobbyMC"]["userCountTxt"]))
         {
            this["lobbyMC"]["userCountTxt"].text = param1;
         }
         else if(Boolean(this.mc) && Boolean(this.mc["userCountTxt"]))
         {
            this.mc["userCountTxt"].text = param1;
         }
      }
      
      public function onShowInitLobby() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         this.mc = this["lobbyMC"];
         this.currMC = [];
         Central.main.getMainChar().playStand();
         GF.removeAllChild(this.mc["charHolder"]);
         this.mc["charHolder"].addChild(Central.main.getMainChar().getSwf());
         this.updateEnemyBar(this.currCharEnergy);
         this.energyRefillTimer.start();
         Central.main.socket.getUserCount();
         this.stopAllPopup();
         this.initChatBox();
         var _loc3_:Array = [];
         for(_loc1_ in this.enemyList)
         {
            for(_loc2_ in this.enemyList[_loc1_].swfArr)
            {
               _loc3_.push(this.enemyList[_loc1_].swfArr[_loc2_]);
            }
         }
         this.loadEnemy(_loc3_);
         this.loadPanelContent();
      }
      
      public function onShowInitCreateRoom() : void
      {
         this.currMC = ["popupEnemyListMC","panelMC","popUpOpenRoom"];
         this.mc["popupEnemyListMC"]["panelMC"]["popUpOpenRoom"]["openRoomPanel"]["password"].restrict = "0-9a-zA-Z";
         this.mc["popupEnemyListMC"]["panelMC"]["popUpOpenRoom"]["openRoomPanel"]["password"].maxChars = 8;
         this.loadPanelContent();
      }
      
      public function onShowInitJoinRoom() : void
      {
         this.currMC = ["popUpJoinRoom"];
         this.mc["popUpJoinRoom"]["joinRoomPanel"]["roomId"].restrict = "0-9";
         this.mc["popUpJoinRoom"]["joinRoomPanel"]["password"].restrict = "0-9a-zA-Z";
         this.mc["popUpJoinRoom"]["joinRoomPanel"]["password"].maxChars = 8;
         this.loadPanelContent();
      }
      
      public function onShowInitWaittingRoom() : void
      {
         this.readyPlayerArr = [];
         this.mc = this["waitingRoomPanel"];
         this.mc.gotoAndPlay("show");
      }
      
      public function onReadyWaitingRoom() : void
      {
         var _loc1_:int = 0;
         this.loadPanelContent();
         this.initChatBox();
         this.mc["detailBox"]["chatBoxMc"]["chatDisplayMc"].htmlText = "";
         _loc1_ = 0;
         while(_loc1_ < this.PLAYER_PER_ROOM)
         {
            this.mc["teamA_" + _loc1_].charID = "";
            _loc1_++;
         }
         this.mc["teamA_0"].charID = Central.main.getMainChar().getCharacterId();
         this.mc["teamA_0"].gotoAndPlay("show");
         this.mc["teamBMC"].gotoAndPlay("show");
      }
      
      public function onExit() : void
      {
         if(this.pveStatus != 0)
         {
            Central.main.socket.logout();
         }
         Central.panel.getInstance().hide(this);
      }
      
      public function onInitPlayerInfo(param1:MovieClip) : void
      {
         Out.debug("onInitPlayerInfo","start");
         Out.debug("onInitPlayerInfo ID",String(param1.charID));
         this.updateTeamMemberInfo(int(param1.charID));
      }
      
      public function onShowInitRankingList() : void
      {
         this.currMC = ["rankingListMC"];
         this.currLatestRankingPage = 0;
         this.loadPanelContent();
      }
      
      public function onShowInitRewardList() : void
      {
         this.currMC = ["rankingListMC","panelMC","popupRewardList"];
         this.loadPanelContent();
      }
      
      public function onShowOthersRank() : void
      {
         this.currMC = ["rankingListMC","panelMC","popupOthersRank"];
         this.currPastRankingPage = 0;
         this.loadPanelContent();
      }
      
      public function onShowEnemyList() : void
      {
         this.currMC = ["popupEnemyListMC"];
         this.mc["popupEnemyListMC"]["panelMC"]["rollMC"].visible = false;
         this.updateEnemyBar(this.currCharEnergy);
         this.currBossPage = 0;
         this.loadPanelContent();
      }
      
      public function onShowReturnButton() : void
      {
      }
      
      public function onShowLevelButton(param1:int) : void
      {
         var _loc2_:int = 0;
         if(param1 < this.enemyList[this.currSelectedBoss].quest_obj.length)
         {
            _loc2_ = int(this.enemyList[this.currSelectedBoss].quest_obj[param1].quest) % 10;
            this.mc["popupEnemyListMC"]["panelMC"]["rollMC"]["missionListMc"]["btnLevel_" + _loc2_].visible = true;
         }
      }
      
      public function onShowInitRoomList() : void
      {
         this.currMC = ["mcRoomList"];
         this.isRefresh = false;
         this.currRoomPage = 0;
         this.loadPanelContent();
      }
      
      public function onShowExchangeList() : void
      {
         this.currMC = ["mcExchange"];
         this.currExchangePage = 0;
         this.currTab = "wpn";
         this.loadPanelContent();
      }
      
      public function onShowInitMaterialBox() : void
      {
         this.currMC = ["mcExchange","panel","charMaterialBox"];
         this.currMaterialPage = 0;
         this.loadPanelContent();
      }
      
      public function onShowInitInputPw() : void
      {
         this.currMC = ["mcRoomList","panelMC","joinRoomMC"];
         this.mc["mcRoomList"]["panelMC"]["joinRoomMC"]["joinRoomPanel"]["password"].restrict = "0-9a-zA-Z";
         this.mc["mcRoomList"]["panelMC"]["joinRoomMC"]["joinRoomPanel"]["password"].maxChars = 8;
         this.mc["mcRoomList"]["panelMC"]["joinRoomMC"]["joinRoomPanel"]["roomId"].text = this.currRoomName;
         this.loadPanelContent();
      }
      
      public function onInitEnemyInfo() : void
      {
         this.mc["teamBMC"]["teamB"]["level"].gotoAndStop(this.getIndexByQuest(this.request) + 1);
         if(this.waittingToLoadChar.length > 0)
         {
            this.pendingEnemyLoad = true;
         }
         else
         {
            this.loadEnemy(this.teamEnemyList);
         }
      }
      
      private function onClickJoinRoom(param1:MouseEvent) : void
      {
         if(this.currCharEnergy < 5)
         {
            Central.main.showInfo(this.isZh ? "你的能量不足" : "Not enough Energy");
            return;
         }
         this.mc["popUpJoinRoom"].gotoAndPlay("show");
      }
      
      private function onClickQuickJoin(param1:MouseEvent) : void
      {
         if(this.currCharEnergy < 5)
         {
            Central.main.showInfo(this.isZh ? "你的能量不足" : "Not enough Energy");
            return;
         }
         this.isQuickJoin = true;
         Central.main.showAmfLoading();
         Central.main.socket.getRoomSummary();
      }
      
      private function onClickCreateRoom(param1:MouseEvent) : void
      {
         if(this.currCharEnergy < int(this.getQuestObjByLevel(this.enemyList[this.currSelectedBoss].quest_obj,this.currSelectedLevel).energy[0]))
         {
            Central.main.showInfo(this.isZh ? "你的能量不足" : "Not enough Energy");
            return;
         }
         this.onClickHidePopup(null);
         this.mc["popupEnemyListMC"]["panelMC"]["popUpOpenRoom"].gotoAndPlay("show");
      }
      
      private function onClickRoomList(param1:MouseEvent) : void
      {
         if(this.currCharEnergy < 5)
         {
            Central.main.showInfo(this.isZh ? "你的能量不足" : "Not enough Energy");
            return;
         }
         this.isRefresh = false;
         this.isQuickJoin = false;
         Central.main.showAmfLoading();
         Central.main.socket.getRoomSummary();
      }
      
      private function onClickEnemyList(param1:MouseEvent) : void
      {
         this.isSelect = false;
         this.mc["popupEnemyListMC"].gotoAndPlay("show");
      }
      
      private function onClickBuyEnergy(param1:MouseEvent) : void
      {
         if(this.currCharEnergy == this.maxCharEnergy)
         {
            Central.main.showInfo(this.isZh ? "能量已滿" : "Energy Full");
            return;
         }
         if(Central.main.account.getAccountBalance() < this.ENERGY_FEE)
         {
            Central.main.showInfo(this.isZh ? "你的藍幣不足" : "Not enough Token(s)");
            return;
         }
         Central.main.showConfirmation(this.isZh ? "你要以" + this.ENERGY_FEE + "藍幣回復全部能量嗎?" : "Are you sure to refill all energy by using " + this.ENERGY_FEE + " Token(s)?",this.buyEnergy,new Function());
      }
      
      private function onClickExchange(param1:MouseEvent) : void
      {
         this.getExchangeRewardStatus();
      }
      
      private function onClickCreate(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         this.password = this.mc["popupEnemyListMC"]["panelMC"]["popUpOpenRoom"]["openRoomPanel"]["password"].text;
         Central.main.socket.createRoom(this.password,this.request);
      }
      
      private function onClickJoin(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         this.isQuickJoin = false;
         Central.main.showAmfLoading();
         if(Boolean(this.currMC) && this.currMC.length > 0)
         {
            switch(this.currMC[this.currMC.length - 1])
            {
               case "joinRoomMC":
                  _loc3_ = this.currRoomName;
                  this.password = this.mc["mcRoomList"]["panelMC"]["joinRoomMC"]["joinRoomPanel"]["password"].text;
                  break;
               case "popUpJoinRoom":
                  _loc3_ = this.mc["popUpJoinRoom"]["joinRoomPanel"]["roomId"].text;
                  this.password = this.mc["popUpJoinRoom"]["joinRoomPanel"]["password"].text;
            }
         }
         Central.main.socket.joinRoom(_loc3_,this.password);
      }
      
      private function onClickHidePopup(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = this.mc;
         _loc2_ = 0;
         while(_loc2_ < this.currMC.length)
         {
            _loc3_ = _loc3_[this.currMC[_loc2_]];
            _loc2_++;
         }
         if(this.currMC.length >= 3)
         {
            this.currMC.pop();
            this.currMC.pop();
         }
         _loc3_.gotoAndPlay("exit");
      }
      
      private function onClickStartBattle(param1:MouseEvent) : void
      {
         Out.debug("onClickStartBattle","Begin");
         Out.debug("roomHost",String(this.roomHost));
         Out.debug("getMainChar",String(Central.main.getMainChar().getCharacterId()));
         Out.debug("isReady",String(this.isReady));
         if(this.roomHost == Central.main.getMainChar().getCharacterId())
         {
            this.isStartBattle = true;
            this.isAllReady = false;
            Central.main.socket.startGame();
            this.loadPanelContent();
         }
         else if(this.isReady)
         {
            Central.main.socket.cancelPlayerReady(Central.main.getMainChar().getData(DBCharacterData.ID));
         }
         else
         {
            Central.main.socket.playerReady(Central.main.getMainChar().getCharacterId());
         }
      }
      
      private function onClickHide(param1:MouseEvent) : void
      {
         if(this.isJoinRoom)
         {
            this.leaveRoom();
         }
         else
         {
            Central.main.pveChosenServerIndex = -1;
            this.gotoAndPlay("close_door");
         }
      }
      
      private function onClickKickPlayer(param1:MouseEvent) : void
      {
         Central.main.socket.kickPlayer(param1.currentTarget.parent.parent.parent.parent.charID);
      }
      
      private function onClickRankingList(param1:MouseEvent) : void
      {
         this.getRankingData();
      }
      
      private function onClickPastRanking(param1:MouseEvent) : void
      {
         this.mc["rankingListMC"]["panelMC"]["popupOthersRank"].gotoAndPlay("show");
      }
      
      private function onClickPrev(param1:MouseEvent) : void
      {
         if(Boolean(this.currMC) && this.currMC.length > 0)
         {
            switch(this.currMC[this.currMC.length - 1])
            {
               case "rankingListMC":
                  --this.currLatestRankingPage;
                  break;
               case "popupRewardList":
                  --this.currRewardsListPage;
                  break;
               case "popupOthersRank":
                  --this.currPastRankingPage;
                  break;
               case "mcExchange":
                  --this.currExchangePage;
                  break;
               case "mcRoomList":
                  --this.currRoomPage;
                  break;
               case "popupEnemyListMC":
                  --this.currBossPage;
            }
         }
         this.loadPanelContent();
      }
      
      private function onClickNext(param1:MouseEvent) : void
      {
         if(Boolean(this.currMC) && this.currMC.length > 0)
         {
            switch(this.currMC[this.currMC.length - 1])
            {
               case "rankingListMC":
                  ++this.currLatestRankingPage;
                  break;
               case "popupRewardList":
                  ++this.currRewardsListPage;
                  break;
               case "popupOthersRank":
                  ++this.currPastRankingPage;
                  break;
               case "mcExchange":
                  ++this.currExchangePage;
                  break;
               case "mcRoomList":
                  ++this.currRoomPage;
                  break;
               case "popupEnemyListMC":
                  ++this.currBossPage;
            }
         }
         this.loadPanelContent();
      }
      
      private function onClickReward(param1:MouseEvent) : void
      {
         this.mc["rankingListMC"]["panelMC"]["popupRewardList"].gotoAndPlay("show");
      }
      
      private function onClickSelectBoss(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.BOSS_PER_PAGE)
         {
            this.mc["popupEnemyListMC"]["panelMC"]["enemyDisplay_" + _loc2_].visible = false;
            _loc2_++;
         }
         this.currSelectedBoss = this.BOSS_PER_PAGE * this.currBossPage + int(param1.currentTarget.parent.name.replace("enemyDisplay_",""));
         this.loadEnemy(this.enemyList[this.currSelectedBoss].swfArr);
         this.showSelectedEnemyLevel(this.enemyList[this.currSelectedBoss]);
      }
      
      private function onClickSelectLevel(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         this.currSelectedLevel = int(param1.currentTarget.name.replace("btnLevel_",""));
         this.setLevelFilter(this.currSelectedLevel);
         this.isSelect = true;
         this.loadPanelContent();
         _loc2_ = 0;
         while(_loc2_ < this.BOSS_PER_PAGE)
         {
            this.mc["popupEnemyListMC"]["panelMC"]["enemyDisplay_" + _loc2_].visible = false;
            _loc2_++;
         }
      }
      
      private function onClickBackToSelectEnemy(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 3;
         this.mc["popupEnemyListMC"]["panelMC"]["rollMC"].visible = false;
         this.mc["popupEnemyListMC"]["panelMC"]["rewardsMC"].visible = false;
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            GF.removeAllChild(this.mc["popupEnemyListMC"]["panelMC"]["previewMc_" + _loc2_]);
            _loc2_++;
         }
         this.isSelect = false;
      }
      
      private function onClickNextCreateStep(param1:MouseEvent) : void
      {
         var _loc2_:* = this.getQuestObjByLevel(this.enemyList[this.currSelectedBoss].quest_obj,this.currSelectedLevel).quest;
         if(this.getEnergyByQuest(_loc2_,"create") > this.currCharEnergy)
         {
            Central.main.showInfo(this.isZh ? "能量不足!" : "Energy not enough!");
            Central.main.showConfirmation(this.isZh ? "你要以" + this.ENERGY_FEE + "藍幣回復全部能量嗎?" : "Are you sure to refill all energy by using " + this.ENERGY_FEE + " Token(s)?",this.buyEnergy,new Function());
            return;
         }
         this.request = _loc2_;
         this.teamEnemyList = this.enemyList[this.currSelectedBoss].swfArr;
         this.mc["popupEnemyListMC"]["panelMC"]["popUpOpenRoom"].gotoAndPlay("show");
      }
      
      private function onClickBuy(param1:MouseEvent) : void
      {
         var _loc2_:Object = this.exchangeRewardList[this.currTab][int(param1.currentTarget.parent.name.replace("rewardDetail_","")) + this.REWARD_PER_PAGE * this.currExchangePage].target;
         if(Boolean(Central.main.toolkit.hasItem(_loc2_.id)) && this.CANT_REPEAT_ITEM_TYPE.indexOf(this.getTypeByID(_loc2_.id)) >= 0)
         {
            Central.main.showInfo(this.isZh ? "你已經擁有以上物品!" : "You exchange that already!");
            return;
         }
         if(!Central.main.toolkit.checkInventory(_loc2_.id + "_" + _loc2_.require))
         {
            Central.main.showInfo(this.isZh ? "你的背包已滿!" : "Inventory full!");
            return;
         }
         this.exchangeItem(_loc2_);
      }
      
      private function onClickMaterialBox(param1:MouseEvent) : void
      {
         this.mc["mcExchange"]["panel"]["charMaterialBox"].gotoAndPlay("show");
      }
      
      private function onClickChangeTab(param1:MouseEvent) : void
      {
         var _loc2_:int = int(param1.currentTarget.parent.name.replace("tabLocation_",""));
         this.currTab = this.validTab[_loc2_];
         this.currExchangePage = 0;
         this.loadPanelContent();
      }
      
      private function onClickRefreshRoom(param1:MouseEvent) : void
      {
         this.isRefresh = true;
         Central.main.showAmfLoading();
         Central.main.socket.getRoomSummary();
      }
      
      private function onClickJoinRoomAsRoomList(param1:MouseEvent) : void
      {
         this.currSelectedRoom = this.ROOM_PER_PAGE * this.currRoomPage + int(param1.currentTarget.name.replace("roomMC_",""));
         var _loc2_:Object = this.roomList[this.currSelectedRoom];
         this.isPassword = _loc2_.bPasswordLocked;
         this.currRoomName = _loc2_.roomName.replace("room:","");
         this.isQuickJoin = false;
         this.mc["mcRoomList"]["panelMC"]["joinRoomMC"].gotoAndPlay("show");
      }
      
      private function onClickRoomOver(param1:MouseEvent) : void
      {
         param1.currentTarget.filters = [this.yellowFilter];
      }
      
      private function onClickRoomExit(param1:MouseEvent) : void
      {
         param1.currentTarget.filters = null;
      }
      
      private function onClickCreateFromRoomList(param1:MouseEvent) : void
      {
         this.onClickHidePopup(null);
         this.onClickEnemyList(null);
      }
      
      private function getPVEServerStatus() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SystemData.getPvEServerInit",[Account.getAccountSessionKey(),AppData.lang],this.getPVEServerStatusResponse);
      }
      
      private function getPlayerDataByID(param1:String) : *
      {
         if(this.waittingToLoadChar.indexOf(param1) < 0)
         {
            this.waittingToLoadChar.push(param1);
         }
         if(this.waittingToLoadChar.length > 1)
         {
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),param1,true],this.getPlayerDataByIDResponse);
      }
      
      private function getRankingData() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("PVEService.getRankingList",[Account.getAccountSessionKey()],this.getRankingDataResponse);
      }
      
      private function getExchangeRewardStatus() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("PVEService.getForgeHouseStatus",[Account.getAccountSessionKey()],this.getExchangeRewardStatusResponse);
      }
      
      private function exchangeItem(param1:Object) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:String = param1.id.replace(this.getTypeByID(param1.id),this.getTypeByID(param1.id) + "_");
         Central.main.amfClient.service("PVEService.claimPVEForgeHouseReward",[Account.getAccountSessionKey(),_loc2_ + ":" + param1.require],this.exchangeItemResponse);
      }
      
      private function buyEnergy() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("PVEService.buyEnergy",[Account.getAccountSessionKey()],this.buyEnergyResponse);
      }
      
      private function getPVEServerStatusResponse(param1:Object) : void
      {
         Out.debug("PVE","getPVEServerStatusResponse");
         var _loc2_:Array = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Out.debug("PVE","validateAmfResponse");
            Central.main.hideAmfLoading();
            if(Central.main.pveServerVersion != null && Central.main.pveServerVersion != "" && Central.main.pveServerVersion != PVE.PVE_VERSION)
            {
               Central.main.onError("100","Please clear your browser cache and reload the game to get the latest update.");
               return;
            }
            Central.main.socket.stx(param1.handoff_token);
            Central.main.socket.stn(param1.handoff_nonce);
            Central.main.socket.setVer(PVE.PVE_VERSION);
            _loc2_ = param1.pvp_server;
            this.enemyList = param1.quest_list;
            this.energyRefillTimer = new Timer(1000);
            this.energyRefillTimer.removeEventListener(TimerEvent.TIMER,this.countEnergyTime);
            this.energyRefillTimer.addEventListener(TimerEvent.TIMER,this.countEnergyTime);
            this.currCharEnergy = param1.character_energy;
            this.currRemainTime = param1.remain_time;
            this.maxCharEnergy = this.isEmblem ? this.MAX_ENEGRY_EMBLEM : this.MAX_ENERGY_FREE;
            this.pveStatus = param1.pve_status;
            if(this.pveStatus == 0)
            {
               Central.main.showInfo(this.isZh ? "協作狩獵暫時關閉!" : "Cooperative Hunting is temporarily closed.");
               this.onClickHide(null);
               return;
            }
            this.convertEnemyData();
            this.pveServerList = _loc2_;
            if(Boolean(param1.server_select && _loc2_ != null) && Boolean(_loc2_.length > 1) && Central.main.pveChosenServerIndex < 0)
            {
               this.showChooseServer();
            }
            else
            {
               if(Central.main.pveChosenServerIndex >= 0 && _loc2_ != null && Central.main.pveChosenServerIndex < _loc2_.length)
               {
                  this.selectedServerIndex = Central.main.pveChosenServerIndex;
               }
               this.setPVEServer(_loc2_);
            }
         }
      }
      
      private function getPlayerDataByIDResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DBCharacter = null;
         var _loc4_:* = undefined;
         Out.debug("PVE getPlayerDataByIDResponse","Start");
         if(Central.main.validateAmfResponse(param1))
         {
            Out.debug("PVE getPlayerDataByIDResponse","Valid");
            _loc3_ = Central.main.dataParser.parseRawCharacter(param1.result,true);
            Central.main.applyProfileFromRaw(_loc3_,param1.result.character_skill_profiles,"pve");
            _loc4_ = Central.main.createCharacter(_loc3_);
            this.teamMemberList.push(_loc4_);
            Out.debug("PVE Members",String(this.teamMemberList.length));
            Out.debug("PVE Members",GF.printObject(this.teamMemberList));
            _loc2_ = 0;
            Out.debug("PVE PLAYER_PER_ROOM",String(this.PLAYER_PER_ROOM));
            while(_loc2_ < this.PLAYER_PER_ROOM)
            {
               Out.debug("PVE teamA_","start");
               Out.debug("PVE teamA_",String(_loc2_));
               Out.debug("PVE TeamA",GF.printObject(this.mc["teamA_" + _loc2_]));
               Out.debug("PVE teamA_ ID Exist",String(this.mc["teamA_" + _loc2_].charID));
               if(this.mc["teamA_" + _loc2_].charID == "")
               {
                  Out.debug("PVE teamA_","set");
                  Out.debug("PVE set",String(_loc4_.getCharacterId()));
                  this.mc["teamA_" + _loc2_].charID = _loc4_.getCharacterId();
                  break;
               }
               _loc2_++;
            }
            Out.debug("PVE final","loadCharacterSwf");
            Central.main.loadCharacterSwf([_loc4_],this.finishLoadCharacterSwf);
         }
      }
      
      private function getRankingDataResponse(param1:Object) : void
      {
         var _loc2_:Object = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            _loc2_ = param1;
            this.seasonData = {};
            this.latestRankingData = _loc2_.latest_ranking_data;
            this.pastRankingData = _loc2_.past_ranking_data;
            this.seasonData.rewardsList = _loc2_.reward_list;
            this.seasonData.date = _loc2_.season_date;
            this.mc["rankingListMC"].gotoAndPlay("show");
         }
      }
      
      private function getExchangeRewardStatusResponse(param1:Object) : void
      {
         var _loc2_:Object = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            _loc2_ = param1.result;
            this.exchangeRewardList = this.convertRewardData(_loc2_.reward_list);
            this.charMaterial = _loc2_.character_material;
            this.isNewItem = _loc2_.is_new;
            this.mc["mcExchange"].gotoAndPlay("show");
         }
      }
      
      private function exchangeItemResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.charMaterial = param1.result.character_material;
            this.loadPanelContent();
         }
      }
      
      private function buyEnergyResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.currCharEnergy = this.maxCharEnergy;
            this.loadPanelContent();
            this.updateEnemyBar(this.currCharEnergy);
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame11() : *
      {
         this.onShowConnectPVEServer();
      }
      
      internal function frame12() : *
      {
         this.onShowInitLobby();
      }
      
      internal function frame31() : *
      {
         this.stop();
      }
      
      internal function frame34() : *
      {
         this.stop();
      }
      
      internal function frame40() : *
      {
         this.onShowInitWaittingRoom();
      }
      
      internal function frame45() : *
      {
         this.stop();
      }
      
      internal function frame46() : *
      {
         this.onShowInitLobby();
      }
      
      internal function frame52() : *
      {
         this.gotoAndStop("init");
      }
      
      internal function frame68() : *
      {
         this.onExit();
      }
   }
}

