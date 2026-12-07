package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="5")]
   public class SoccerFever2018 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.1);
      
      private var langArr:Array;
      
      private var charLevel:int = Central.main.getMainChar().getLevel();
      
      private var gashaponIcon:int = 0;
      
      private const IconForOne:int = 1;
      
      private const IconForFive:int = 5;
      
      private const TokenPerIcon:int = 30;
      
      private var TotalCost:int = 0;
      
      private var drawType:String = "";
      
      private var drawTimes:int = 0;
      
      private var RewardList:Array = [];
      
      private var RewardGetList:Array = [];
      
      private var PetData:Object = null;
      
      private var PetDataArr:Array = [];
      
      private var PetDataSeq:int = 0;
      
      private var AddSeq:int = 0;
      
      private var rewardAddArr:Array = [];
      
      private var WorldHistoryList:Array = [];
      
      private var ITEM_PER_PAGE:int = 5;
      
      private var curFrame:String = "";
      
      private var selectedFlag:Array = [0,0];
      
      private var FlagCanSelect:Array = [];
      
      private var SoccerPrice:int = 20;
      
      private var totalPage:int = 0;
      
      private var curPage:int = 0;
      
      private var curFlatPage:int = 1;
      
      private var Flag_Combination:Array = [];
      
      private var PlayAgain:Boolean = false;
      
      private var EventOver:Boolean = true;
      
      private var Card_ID:String = "";
      
      private var winner_1:int = 0;
      
      private var winner_2:int = 0;
      
      private var isInvFull:Boolean = false;
      
      private var eventEndClaimReward:int = Central.main.WC2018ClaimReward;
      
      private var gjDateText:String = null;
      
      private var PrizeList:Array = ["pet_190","wpn_1572","set_2537","gold_100000","wpn_1572","set_2537","wpn_1572"];
      
      public function SoccerFever2018()
      {
         super();
         this.langArr = Central.main.langLib.get(1841);
         // Genjutsu: this panel is newer than the English texts, whose last lines sit 24 places
         // earlier (Voting Period ... History, dates, closing line).
         this.langArr = this.langArr != null ? this.langArr.concat() : [];
         if(this.langArr.length < 123)
         {
            var gjI:int = 110;
            while(gjI <= 122)
            {
               this.langArr[gjI] = this.langArr[gjI - 24] != null ? this.langArr[gjI - 24] : "";
               gjI++;
            }
            this.langArr[122] = "Congratulations! Enjoy your prize, and see you at the next Soccer Fever!";
         }
         this.curPage = 1;
         if(int(Central.main.getMainChar().getGender()) == 1)
         {
            this.PrizeList = ["skill_868","wpn_1587","set_1287","gold_100000","wpn_1587","set_1287","wpn_1587"];
         }
         else
         {
            this.PrizeList = ["skill_868","wpn_1587","set_1286","gold_100000","wpn_1587","set_1286","wpn_1587"];
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
         Central.main.amfClient.service("Football2018.getFootballData",[Account.getAccountSessionKey()],this.getEventResponse);
      }
      
      private function getEventResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = "";
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.SoccerPrice = param1.price;
            this.FlagCanSelect = param1.available_country;
            this.Flag_Combination = param1.selected_combination;
            if(param1.winner_1)
            {
               this.winner_1 = param1.winner_1;
            }
            if(param1.winner_2)
            {
               this.winner_2 = param1.winner_2;
            }
            _loc3_ = param1.available_country.join(",") + String(this.SoccerPrice) + param1.selected_combination.join(",");
            if(Boolean(this.winner_1) && Boolean(this.winner_2))
            {
               _loc3_ += String(this.winner_1) + String(this.winner_2);
            }
            _loc3_ += String(param1.event_end);
            this.EventOver = param1.event_end != 0 ? true : false;
            if(Central.main.getHash(String(_loc3_)) != param1.hash)
            {
               Out.debug(this,"getEventResponse :: hash error");
               Central.main.onError("1300","");
               return;
            }
            // Genjutsu: the prize to claim comes with the data (the login value goes stale).
            if(param1.date_text)
            {
               this.gjDateText = String(param1.date_text);
            }
            if(param1.vote_periods)
            {
               _loc2_ = 0;
               while(_loc2_ < 3 && _loc2_ < param1.vote_periods.length)
               {
                  this.langArr[118 + _loc2_] = String(param1.vote_periods[_loc2_].date);
                  this.langArr[111 + _loc2_] = String(param1.vote_periods[_loc2_].price) + " Tokens";
                  _loc2_++;
               }
            }
            if(param1.claim !== undefined)
            {
               this.eventEndClaimReward = int(param1.claim);
               Central.main.WC2018ClaimReward = this.eventEndClaimReward;
            }
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         param1 = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.8;
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["titleTxt"].text = this.langArr[0];
         param1["dateTxt"].text = this.gjDateText != null ? this.gjDateText : this.langArr[1];
         param1["decTxt"].text = this.langArr[3];
         param1["warningTxt"].text = this.langArr[4];
         param1["warningTxt"].visible = false;
         param1["firstTxt"].text = this.langArr[5];
         param1["secondTxt"].text = this.langArr[6];
         param1["guessTxt"].text = this.langArr[48];
         this.updateCountryFlagMc();
         this.updateGoldDisplay();
         this.initPanelButton();
         if(this.eventEndClaimReward > 0)
         {
            this.claimReward();
         }
      }
      
      private function updateCountryFlagMc() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = this["panelMC"]["panelMC"];
         _loc1_ = 0;
         while(_loc1_ < this.selectedFlag.length)
         {
            _loc2_["FlagMc" + (_loc1_ + 1)].gotoAndStop(this.selectedFlag[_loc1_] + 1);
            if(this.EventOver)
            {
               _loc2_["FlagMc" + (_loc1_ + 1)].removeEventListener(MouseEvent.CLICK,this.SelectCountryFlag);
               _loc2_["FlagMc" + (_loc1_ + 1)].buttonMode = false;
               _loc2_["black_BG"].visible = true;
               _loc2_["black_BG"]["decTxt"].text = this.langArr[49];
            }
            else
            {
               _loc2_["FlagMc" + (_loc1_ + 1)].addEventListener(MouseEvent.CLICK,this.SelectCountryFlag);
               _loc2_["FlagMc" + (_loc1_ + 1)].buttonMode = true;
               _loc2_["black_BG"].visible = false;
               _loc2_["black_BG"]["decTxt"].text = this.langArr[49];
            }
            _loc1_++;
         }
         if(this.selectedFlag[0] > 0 || this.selectedFlag[1] > 0)
         {
            Central.main.initButton(_loc2_["resetBtn"],this.gotoReset,this.langArr[9]);
            _loc2_["resetBtn"].visible = true;
         }
         else
         {
            Central.main.disableButton(_loc2_["resetBtn"],this.gotoReset,this.langArr[9]);
            _loc2_["resetBtn"].visible = false;
         }
         if(this.selectedFlag[0] > 0 && this.selectedFlag[1] > 0)
         {
            Central.main.initButton(_loc2_["voteBtn"],this.gotoConfirm,this.langArr[47]);
            _loc2_["voteBtn"].visible = true;
            _loc2_["voteBtn"]["tokenCostTxt"].text = this.SoccerPrice;
         }
         else
         {
            Central.main.disableButton(_loc2_["voteBtn"],this.gotoConfirm,this.langArr[47]);
            _loc2_["voteBtn"].visible = false;
         }
         if(this.PlayAgain)
         {
            _loc2_["guessTxt"].visible = true;
         }
         else
         {
            _loc2_["guessTxt"].visible = false;
         }
      }
      
      private function initPanelButton() : void
      {
         var _loc1_:MovieClip = this["panelMC"]["panelMC"];
         Central.main.initButton(_loc1_["getMoreBtn"],Central.main.gotoPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(_loc1_["historyBtn"],this.gotoWorldHistory,this.langArr[117]);
         Central.main.initButton(_loc1_["prizelistBtn"],this.gotoPrizeList,this.langArr[29]);
         Central.main.initButton(_loc1_["voteListBtn"],this.gotoVoteList,this.langArr[110]);
         _loc1_["confirmBtn"].visible = false;
         Central.main.initButton(_loc1_["voteBtn"],this.gotoConfirm,this.langArr[50]);
      }
      
      private function SelectCountryFlag(param1:MouseEvent) : void
      {
         this.curFrame = param1.currentTarget.name;
         this["panelMC"]["panelMC"]["popupSelectCountryFlagMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideSelectCountryFlag(param1:MouseEvent = null) : void
      {
         this["panelMC"]["panelMC"]["popupSelectCountryFlagMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onShowSelectCountryFlag(param1:MovieClip) : void
      {
         var _loc13_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Array = [];
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideSelectCountryFlag);
         param1["titleTxt"].text = this.langArr[41];
         param1["subTitleTxt"].text = this.langArr[42];
         var _loc8_:int = this.FlagCanSelect ? int(this.FlagCanSelect.length) : 0;
         if(_loc8_ <= 0)
         {
            _loc8_ = 0;
         }
         var _loc9_:int = 16;
         var _loc10_:int = Math.ceil(_loc8_ / _loc9_);
         if(_loc10_ < 1)
         {
            _loc10_ = 1;
         }
         var _loc11_:int = this.curFlatPage * _loc9_;
         if(_loc11_ > _loc8_)
         {
            _loc11_ = _loc8_;
         }
         _loc4_ = (this.curFlatPage - 1) * _loc9_;
         while(_loc4_ < _loc11_)
         {
            _loc13_ = int(this.FlagCanSelect[_loc4_]);
            param1["item_" + _loc6_]["CountryFlag"].gotoAndStop(_loc13_ + 1);
            param1["item_" + _loc6_]["CountryFlag"].FlagNum = _loc13_;
            param1["item_" + _loc6_].visible = true;
            Central.main.showDynamicTooltip(param1["item_" + _loc6_]["CountryFlag"],String("<font size=\'16\'>" + this.langArr[51 + _loc13_] + "</font>"));
            _loc5_ = int(this.selectedFlag.indexOf(_loc13_));
            if(_loc5_ >= 0)
            {
               param1["item_" + _loc6_]["CountryFlag"].removeEventListener(MouseEvent.CLICK,this.SelectFlag);
               param1["item_" + _loc6_]["CountryFlag"].buttonMode = false;
               param1["item_" + _loc6_]["CountryFlag"].filters = [this.dimFilter];
               param1["item_" + _loc6_]["txt"].text = this.langArr[5 + _loc5_];
               param1["item_" + _loc6_]["txt"].visible = true;
            }
            else
            {
               param1["item_" + _loc6_]["CountryFlag"].addEventListener(MouseEvent.CLICK,this.SelectFlag);
               param1["item_" + _loc6_]["CountryFlag"].buttonMode = true;
               param1["item_" + _loc6_]["CountryFlag"].filters = null;
               param1["item_" + _loc6_]["txt"].text = "";
               param1["item_" + _loc6_]["txt"].visible = false;
            }
            _loc6_++;
            _loc4_++;
         }
         var _loc12_:int = _loc6_;
         while(_loc12_ < _loc9_)
         {
            if(param1["item_" + _loc12_])
            {
               param1["item_" + _loc12_].visible = false;
            }
            _loc12_++;
         }
         _loc6_ = 0;
         param1["pageTxt"].text = this.curFlatPage + "/" + _loc10_;
         param1["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changeFlatPage);
         param1["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changeFlatPage);
      }
      
      private function SelectFlag(param1:MouseEvent) : void
      {
         Out.debug(this,"this.curFrame = " + this.curFrame);
         if(this.curFrame == "FlagMc1")
         {
            this.selectedFlag[0] = int(param1.currentTarget.FlagNum);
         }
         else if(this.curFrame == "FlagMc2")
         {
            this.selectedFlag[1] = int(param1.currentTarget.FlagNum);
         }
         this.hideSelectCountryFlag();
         this.PlayAgain = false;
         this.updateCountryFlagMc();
      }
      
      private function gotoReset(param1:MouseEvent) : void
      {
         this.selectedFlag = [0,0];
         this.updateCountryFlagMc();
      }
      
      private function gotoConfirm(param1:MouseEvent) : void
      {
         var _loc2_:String = "";
         var _loc3_:String = "";
         _loc3_ = String(this.selectedFlag[0]) + "," + String(this.selectedFlag[1]);
         if(this.Flag_Combination.indexOf(_loc3_) >= 0)
         {
            Central.main.showOk(this.langArr[40],new Function());
            return;
         }
         _loc2_ = String(this.langArr[28]).replace("[token]",String(this.SoccerPrice));
         if(Account.getAccountBalance() < this.SoccerPrice)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         Central.main.showPayTokenConfirm(_loc2_,this.SoccerPrice,this.confirmBuySoccerTicket,"SoccerFever_2012");
      }
      
      private function confirmBuySoccerTicket() : void
      {
         var _loc1_:String = String(this.selectedFlag[0]) + String(this.selectedFlag[1] + String(this.SoccerPrice));
         var _loc2_:String = Central.main.getHash(_loc1_);
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Football2018.buyFootballCard",[Account.getAccountSessionKey(),String(this.selectedFlag[0]),String(this.selectedFlag[1]),this.SoccerPrice,_loc2_],this.confirmBuySoccerTicketResponse);
      }
      
      private function confirmBuySoccerTicketResponse(param1:Object) : void
      {
         var response:Object = param1;
         var i:int = 0;
         var combination:String = "";
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            combination = combination = String(this.selectedFlag[0]) + "," + String(this.selectedFlag[1]);
            this.Flag_Combination.push(combination);
            this.selectedFlag = [0,0];
            this.PlayAgain = true;
            this.updateCountryFlagMc();
            Account.balance = Account.getAccountBalance() - this.SoccerPrice;
            Central.main.extraData.totalToken -= this.SoccerPrice;
            this.updateGoldDisplay();
            Central.main.updateMenu();
            try
            {
               if(Account.getAccountType() == Account.FREE)
               {
                  Central.main.tracking.generalTrack("Soccer Ferver 2014","Free","Card","",this.SoccerPrice);
               }
               else
               {
                  Central.main.tracking.generalTrack("Soccer Ferver 2014","Premium","Card","",this.SoccerPrice);
               }
            }
            catch(err:Error)
            {
               Out.error("Main","TRACK_SOCCER_FERVER >> " + err.message);
            }
         }
      }
      
      private function gotoWorldHistory(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Football2018.getFootballCardHistory",[Account.getAccountSessionKey()],this.responseWorldHistory);
      }
      
      private function responseWorldHistory(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.WorldHistoryList = param1.card_data as Array;
            this["panelMC"]["panelMC"]["popupWorldHistoryMC"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function hideWorldHistory(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupWorldHistoryMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function clearWorldHistoryList() : void
      {
         var _loc1_:MovieClip = this["panelMC"]["panelMC"]["popupWorldHistoryMC"]["panel"];
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.ITEM_PER_PAGE)
         {
            _loc1_["item" + _loc2_].visible = false;
            _loc1_["item" + _loc2_]["no"].text = "";
            _loc1_["item" + _loc2_]["rDate"].text = "";
            _loc1_["item" + _loc2_]["txt_token"].text = "";
            _loc1_["item" + _loc2_]["FlagMc1"].gotoAndStop(1);
            _loc1_["item" + _loc2_]["FlagMc2"].gotoAndStop(1);
            _loc2_++;
         }
         _loc1_["pageTxt"].visible = false;
         _loc1_["btnPrevPage"].visible = false;
         _loc1_["btnNextPage"].visible = false;
         _loc1_["pageShadow"].visible = false;
      }
      
      public function onShowWorldHistory(param1:MovieClip) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideWorldHistory);
         param1["titleTxt"].text = this.langArr[117];
         this.clearWorldHistoryList();
         this.totalPage = Math.ceil(this.WorldHistoryList.length / this.ITEM_PER_PAGE);
         _loc4_ = this.curPage * this.ITEM_PER_PAGE;
         if(this.WorldHistoryList.length < _loc4_)
         {
            _loc4_ = int(this.WorldHistoryList.length);
         }
         _loc6_ = 0;
         _loc5_ = (this.curPage - 1) * this.ITEM_PER_PAGE;
         while(_loc5_ < _loc4_)
         {
            param1["item" + _loc6_].visible = true;
            param1["item" + _loc6_]["no"].text = _loc5_ + 1;
            param1["item" + _loc6_]["txt_token"].text = this.WorldHistoryList[_loc5_].COST;
            param1["item" + _loc6_]["rDate"].text = this.WorldHistoryList[_loc5_].DATE;
            param1["item" + _loc6_]["FlagMc1"].gotoAndStop(int(this.WorldHistoryList[_loc5_].COUNTRY_1ST) + 1);
            param1["item" + _loc6_]["FlagMc2"].gotoAndStop(int(this.WorldHistoryList[_loc5_].COUNTRY_2ND) + 1);
            if(this.WorldHistoryList[_loc5_].CLAIMED == "0")
            {
               param1["item" + _loc6_]["claimBtn"].visible = false;
               Central.main.initButton(param1["item" + _loc6_]["claimBtn"],this.claimReward,ButtonData.CLAIM);
               param1["item" + _loc6_]["claimBtn"].filters = null;
               param1["item" + _loc6_]["starMC"].visible = false;
            }
            else if(this.WorldHistoryList[_loc5_].CLAIMED == "1")
            {
               param1["item" + _loc6_]["claimBtn"].visible = false;
               Central.main.disableButton(param1["item" + _loc6_]["claimBtn"],this.claimReward,this.langArr[51]);
               param1["item" + _loc6_]["claimBtn"].filters = [this.dimFilter];
               param1["item" + _loc6_]["claimBtn"]["mc"].gotoAndStop(1);
               param1["item" + _loc6_]["starMC"].visible = false;
            }
            else
            {
               param1["item" + _loc6_]["claimBtn"].visible = false;
               param1["item" + _loc6_]["starMC"].visible = false;
            }
            _loc2_ = this.WorldHistoryList[_loc5_].COUNTRY_1ST;
            _loc3_ = this.WorldHistoryList[_loc5_].COUNTRY_2ND;
            param1["item" + _loc6_]["claimBtn"].selectFlag = [_loc2_,_loc3_];
            param1["item" + _loc6_]["claimBtn"].selectID = this.WorldHistoryList[_loc5_].ID;
            _loc6_++;
            _loc5_++;
         }
         _loc5_ = _loc6_;
         while(_loc5_ < this.ITEM_PER_PAGE)
         {
            param1["item" + _loc6_].visible = false;
            _loc6_++;
            _loc5_++;
         }
         if(this.totalPage > 0)
         {
            param1["pageTxt"].visible = true;
            param1["btnPrevPage"].visible = true;
            param1["btnNextPage"].visible = true;
            param1["pageShadow"].visible = true;
            param1["pageTxt"].text = this.curPage + "/" + this.totalPage;
            param1["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
            param1["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
            param1["emptyTxt"].visible = false;
            param1["emptyTxt"].text = "";
         }
         else
         {
            param1["emptyTxt"].visible = true;
            param1["emptyTxt"].text = this.langArr[43];
         }
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnNextPage":
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
               break;
            case "btnPrevPage":
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
         }
         var _loc2_:MovieClip = this["panelMC"]["panelMC"]["popupWorldHistoryMC"];
         this.onShowWorldHistory(_loc2_);
      }
      
      private function changeFlatPage(param1:MouseEvent) : void
      {
         Out.debug(this,"changeFlatPage");
         var _loc2_:int = this.FlagCanSelect ? int(this.FlagCanSelect.length) : 0;
         var _loc3_:int = Math.ceil(_loc2_ / 16);
         if(_loc3_ < 1)
         {
            _loc3_ = 1;
         }
         switch(param1.currentTarget.name)
         {
            case "btnNextPage":
               ++this.curFlatPage;
               if(this.curFlatPage > _loc3_)
               {
                  this.curFlatPage = _loc3_;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
               break;
            case "btnPrevPage":
               --this.curFlatPage;
               if(this.curFlatPage <= 0)
               {
                  this.curFlatPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
         }
         var _loc4_:MovieClip = this["panelMC"]["panelMC"]["popupSelectCountryFlagMC"];
         this.onShowSelectCountryFlag(_loc4_);
      }
      
      private function gotoPrizeList(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupPrizeListMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoVoteList(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupVotingCostMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hidePrizeList(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupPrizeListMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function hideVoteList(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupVotingCostMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onShowVoteList(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = param1["panel"];
         _loc2_["btnClose"].addEventListener(MouseEvent.CLICK,this.hideVoteList);
         _loc2_["titleTxt"].text = this.langArr[110];
         var _loc3_:int = 0;
         while(_loc3_ < 3)
         {
            _loc2_["date_" + _loc3_].text = this.langArr[118 + _loc3_];
            _loc2_["period_" + _loc3_].text = this.langArr[111 + _loc3_];
            _loc2_["periodTxt_" + _loc3_].text = this.langArr[115];
            _loc3_++;
         }
      }
      
      public function onShowPrizeList(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hidePrizeList);
         param1["titleTxt"].text = this.langArr[29];
         param1["dec1Txt"].text = this.langArr[31];
         param1["dec2Txt"].text = this.langArr[32];
         param1["dec3Txt"].text = this.langArr[33];
         param1["dec4Txt"].text = this.langArr[34];
         param1["dec5Txt"].text = this.langArr[35];
         param1["dec6Txt"].text = this.langArr[36];
         param1["voteDecTxt"].text = this.langArr[116];
         var _loc5_:Object = this.PrizeList[0];
         _loc4_ = this.PrizeList[0].split("_");
         _loc2_ = Central.main.toolkit.getDisplayData(String(_loc4_[0] + _loc4_[1]));
         Central.main.showDynamicTooltip(param1["Icon0"],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
         _loc3_ = 1;
         while(_loc3_ < this.PrizeList.length)
         {
            GF.removeAllChild(param1["Icon" + _loc3_]["iconHolder"]);
            _loc4_ = this.PrizeList[_loc3_].split("_");
            _loc2_ = Central.main.toolkit.getDisplayData(String(_loc4_[0] + _loc4_[1]));
            if(_loc4_[0] == "gold")
            {
               _loc2_.mc.scaleX = 0.9;
               _loc2_.mc.scaleY = 0.9;
            }
            param1["Icon" + _loc3_]["iconHolder"].addChild(_loc2_.mc);
            Central.main.showDynamicTooltip(param1["Icon" + _loc3_],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
            _loc3_++;
         }
      }
      
      private function claimReward(param1:MouseEvent = null) : void
      {
         if(this.eventEndClaimReward == 1)
         {
            Out.debug("Alex","IN 1");
            this.RewardList = [this.PrizeList[0],this.PrizeList[1],this.PrizeList[2],this.PrizeList[3]];
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 >= Data.INV_SPACE_BODYSET)
            {
               this.isInvFull = true;
            }
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
            {
               this.isInvFull = true;
            }
            if(Account.getAccountType() == Account.PREMIUM)
            {
               if(Central.main.getMainChar().pets.length + 1 >= Data.INV_SPACE_PET_PREMIUM)
               {
                  this.isInvFull = true;
               }
            }
            else if(Central.main.getMainChar().pets.length + 1 >= Data.INV_SPACE_PET_FREE)
            {
               this.isInvFull = true;
            }
         }
         else if(this.eventEndClaimReward == 2)
         {
            this.RewardList = [this.PrizeList[4],this.PrizeList[5]];
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 >= Data.INV_SPACE_BODYSET)
            {
               this.isInvFull = true;
            }
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
            {
               this.isInvFull = true;
            }
         }
         else
         {
            if(this.eventEndClaimReward != 3)
            {
               return;
            }
            this.RewardList = [this.PrizeList[6]];
            if(Central.main.getMainChar().getWeapon() != "")
            {
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
               {
                  this.isInvFull = true;
               }
            }
         }
         if(this.isInvFull)
         {
            this.showGetReward();
         }
         else
         {
            Central.main.showAmfLoading();
            Central.main.amfClient.service("Football2018.claimCard",[Account.getAccountSessionKey()],this.getRewardResponse);
         }
      }
      
      private function getRewardResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = 0;
            while(_loc2_ < this.WorldHistoryList.length)
            {
               _loc2_++;
            }
            this.AddSeq = 0;
            this.PetDataArr = [];
            if(this.eventEndClaimReward == 1)
            {
               this.PetData = param1.player_pet;
            }
            Central.main.WC2018ClaimReward = 0;
            this.showGetReward();
         }
      }
      
      public function showGetReward() : void
      {
         this["panelMC"]["panelMC"]["popUpGetReward"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideGetReward(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popUpGetReward"].gotoAndPlay(Timeline.EXIT);
         this.updateGoldDisplay();
         Central.main.updateMapSideBtn();
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onShowGetReward(param1:MovieClip) : void
      {
         param1 = param1["panelMC"];
         switch(this.RewardList.length)
         {
            case 1:
               param1.gotoAndPlay("one");
               break;
            case 2:
               param1.gotoAndPlay("two");
               break;
            case 4:
               param1.gotoAndPlay("four");
         }
      }
      
      public function onShowChangeFrameReward(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Array = [];
         var _loc7_:Array = [];
         if(this.isInvFull)
         {
            param1["decTxt"].text = this.langArr[45];
            Central.main.initButton(param1["btnOk"],this.hideGetReward,ButtonData.BACK);
         }
         else
         {
            param1["decTxt"].visible = false;
            Central.main.WC2014ClaimReward = 0;
            Central.main.initButton(param1["btnOk"],this.hideGetReward,ButtonData.CONFIRM);
         }
         param1["btnRefresh"].visible = false;
         param1["titleTxt"].text = this.langArr[44];
         param1["winDecTxt"].text = this.langArr[122];
         _loc2_ = 0;
         while(_loc2_ < this.RewardList.length)
         {
            GF.removeAllChild(param1["IconMC" + _loc2_]["skillIcon"]["iconHolder"]);
            GF.removeAllChild(param1["IconMC" + _loc2_]["rewardIcon"]["iconHolder"]);
            _loc6_ = this.RewardList[_loc2_].split("_");
            Central.main.showIconData(param1["IconMC" + _loc2_],String(_loc6_[0] + _loc6_[1]),1,false);
            _loc2_++;
         }
      }
      
      private function addPetReward() : void
      {
      }
      
      private function loadPetFinish(param1:Object = null, param2:Object = null) : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(param1)
         {
            _loc3_ = Central.main.getMainChar().pets;
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               if(_loc3_[_loc4_].getPetId() == param2.petdata.id)
               {
                  _loc3_[_loc4_].loadedSwf = param1["swf/pets/" + param2.petdata.swfName + ".swf"];
               }
               _loc4_++;
            }
            Central.main.updateMenu();
         }
         ++this.AddSeq;
         if(this.AddSeq < this.PetDataArr.length)
         {
            this.addPetReward();
         }
      }
      
      private function updateGoldDisplay() : void
      {
         this["panelMC"]["panelMC"]["tokenTxt"].text = String(Central.main.extraData.totalToken);
      }
   }
}

