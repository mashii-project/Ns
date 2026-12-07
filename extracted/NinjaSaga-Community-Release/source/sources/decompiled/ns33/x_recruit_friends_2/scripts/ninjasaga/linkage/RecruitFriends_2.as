package ninjasaga.linkage
{
   import com.adobe.utils.StringUtil;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.LoadPhoto;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.DailyTaskData;
   import ninjasaga.data.Data;
   import ninjasaga.data.NPCData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.dbclass.DBCharacter;
   
   [SWF(width="960", height="550", backgroundColor="#333333", frameRate="24")]
   public class RecruitFriends_2 extends MovieClip
   {
      
      public var goMission:MovieClip;
      
      public var displayTxt:TextField;
      
      public var getMoreBtn:MovieClip;
      
      public var goBoss:MovieClip;
      
      public var gold_tooltip:MovieClip;
      
      public var warningTxt:TextField;
      
      public var recruitPanel:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var goChallenge:MovieClip;
      
      public var recruitList:MovieClip;
      
      public var hintAni:MovieClip;
      
      public var crystalTxt:TextField;
      
      public var backBtn:SimpleButton;
      
      private var friendsData:Array = [];
      
      private var friendsDataCached:Array = [];
      
      private var searchName:String;
      
      private var restingData:Array = [];
      
      private const NUM_OF_FRIENDS:uint = 8;
      
      private var curPos:int = 0;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var usersMap:HashMap = new HashMap();
      
      private var photoHash:HashMap = new HashMap();
      
      private const CHARACTER_SCALE:Number = 1;
      
      private var recruitedNpc:Array = [];
      
      private var recruitedFri:Array = [];
      
      private var recruitedFriID:String = "";
      
      private var recruitedNpcID:int = 0;
      
      private var sourceID:*;
      
      private var recruitmentUID:Array;
      
      private var rest_time:int = 0;
      
      private var npcDataCache:Object;
      
      private var npcArr:Array = [];
      
      private var curRecruitType:String = "";
      
      private const SKILL_TYPE_BUTTONS:Array = ["btnWind","btnFire","btnLightning","btnEarth","btnWater","btnTaijutsu","btnGenjutsu"];
      
      private var selectedRecruitFdMc:MovieClip;
      
      public function RecruitFriends_2()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,8,this.frame9,27,this.frame28);
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
         if(Central.main.backToEventPanelArr[0] != "" && Central.main.backToEventPanelArr[1] == "")
         {
            Central.panel.getInstance().show(Central.main.backToEventPanelArr[0]);
            Central.main.backToEventPanelArr[0] = "";
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc3_:* = 0;
         this.stop();
         var _loc2_:Array = Central.main.partyMembers;
         this.npcArr = NPCData.npcArr;
         var _loc4_:int = 0;
         if(Central.main.getMainChar().getLevel() > 80)
         {
            _loc4_ = 80;
         }
         else if(Central.main.getMainChar().getLevel() > 60 && Central.main.getMainChar().getLevel() <= 80)
         {
            _loc4_ = 80;
         }
         else if(Central.main.getMainChar().getLevel() > 40 && Central.main.getMainChar().getLevel() <= 60)
         {
            _loc4_ = 60;
         }
         else if(Central.main.getMainChar().getLevel() > 20 && Central.main.getMainChar().getLevel() <= 40)
         {
            _loc4_ = 40;
         }
         else if(Central.main.getMainChar().getLevel() <= 20)
         {
            _loc4_ = 20;
         }
         _loc3_ = 0;
         while(_loc3_ < this.npcArr.length)
         {
            if(this.npcArr[_loc3_].level > _loc4_)
            {
               this.npcArr.splice(_loc3_,1);
               _loc3_--;
            }
            _loc3_++;
         }
         this.npcArr.sortOn(["character_level","character_xp"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
         this.updateGoldDisplay();
         Central.main.initButton(this["getMoreBtn"],this.showPaymentGateway);
         if(_loc2_ != null && _loc2_.length > 0)
         {
            this.curRecruitType = "friend";
         }
         else
         {
            this.curRecruitType = "npc";
         }
         this["recruitList"].gotoAndPlay(Timeline.SHOW);
         this.onRecruitFriend();
      }
      
      private function onFriendList() : void
      {
         var _loc1_:MovieClip = null;
         this.stop();
         var _loc2_:int = 0;
         this["recruitList"]["nextBtn"].gotoAndStop(1);
         this["recruitList"]["nextPageBtn"].gotoAndStop(1);
         this["recruitList"]["nextMax"].gotoAndStop(1);
         this["recruitList"]["prevBtn"].gotoAndStop(1);
         this["recruitList"]["prevPageBtn"].gotoAndStop(1);
         this["recruitList"]["prevMax"].gotoAndStop(1);
         this.clearDisplay();
         switch(AppData.type)
         {
            case AppData.FB:
               Central.main.getAppFBFriends(this.gotFacebookAppFriends);
               break;
            case AppData.OK:
               Central.sns.okConnector.conn.getFriends(this.gotFacebookAppFriends);
               break;
            case AppData.MP:
               Central.sns.mpConnector.conn.getFriends(this.gotFacebookAppFriends);
               break;
            case AppData.RR:
               this.gotRenRenCharacterList();
               break;
            default:
               Central.sns.getFriendList(this.gotFacebookAppFriends);
         }
      }
      
      public function initTabBtn(param1:MovieClip) : void
      {
         this.stop();
         switch(this.curRecruitType)
         {
            case "friend":
               param1["friend"].gotoAndStop("select");
               param1["npc"].gotoAndPlay("unselect");
               this.friendsData = Central.main.friendData;
               this["recruitList"]["popUpSearch"].gotoAndPlay(Timeline.SHOW);
               this.onFriendList();
               break;
            case "npc":
               param1["friend"].gotoAndPlay("unselect");
               param1["npc"].gotoAndStop("select");
               this.friendsData = this.npcArr;
               this.updateDisplay();
         }
      }
      
      public function onRemoveTab(param1:MovieClip) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = false;
         param1["clickMask"].removeEventListener(MouseEvent.CLICK,this.btnClickEffect);
         param1["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
         param1["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
      }
      
      public function onTab(param1:MovieClip) : void
      {
         param1.stop();
         param1["btn"].gotoAndStop(1);
         param1["clickMask"].buttonMode = true;
         param1["clickMask"].addEventListener(MouseEvent.CLICK,this.btnClickEffect);
         param1["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
         param1["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
      }
      
      private function btnOverEffect(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget.parent);
         _loc2_["btn"].gotoAndStop(2);
      }
      
      private function btnOutEffect(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget.parent);
         _loc2_["btn"].gotoAndStop(1);
      }
      
      private function btnClickEffect(param1:MouseEvent) : void
      {
         var _loc2_:String = String(param1.currentTarget.parent.name);
         var _loc3_:MovieClip = this["recruitList"];
         switch(_loc2_)
         {
            case "friend":
               this.curRecruitType = "friend";
               _loc3_["friend"].gotoAndStop("select");
               _loc3_["npc"].gotoAndPlay("unselect");
               this.friendsData = Central.main.friendData;
               this["recruitList"]["popUpSearch"].gotoAndPlay(Timeline.SHOW);
               this.onFriendList();
               break;
            case "npc":
               this.curRecruitType = "npc";
               _loc3_["friend"].gotoAndPlay("unselect");
               _loc3_["npc"].gotoAndStop("select");
               this.friendsData = this.npcArr;
               this["recruitList"]["popUpSearch"].gotoAndPlay("exit");
               this.updateDisplay();
         }
      }
      
      private function initBtn() : void
      {
         this["backBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         this.updateGoldDisplay();
         Central.main.initButton(this["getMoreBtn"],this.showPaymentGateway);
         this["displayTxt"].text = Central.main.langLib.get(1598)[16];
         this["warningTxt"].text = Central.main.langLib.get(1598)[17];
         if(Central.main.getMainChar().getLevel() >= 5)
         {
            Central.main.initButton(this["goBoss"],this.showGoto,Central.main.langLib.get(1598)[9]);
            this["goBoss"].filters = [];
            Central.main.showDynamicTooltip(this["goBoss"],String("<font size=\'16\'>" + Central.main.langLib.get(1658)[19] + "</font>"));
         }
         else
         {
            Central.main.disableButton(this["goBoss"],this.showGoto,Central.main.langLib.get(1598)[9]);
            this["goBoss"].filters = [this.dimFilter];
            Central.main.showDynamicTooltip(this["goBoss"],String("<font size=\'16\'>" + Central.main.langLib.get(1526) + "</font>"));
         }
         Central.main.initButton(this["goMission"],this.showGoto,ButtonData.MISSION);
         Central.main.initButton(this["goChallenge"],this.showGoto,Central.main.langLib.get(1598)[10]);
      }
      
      public function initSearchBtn(param1:MovieClip) : void
      {
         param1["search"]["searchLabel"].text = Central.main.langLib.btnTxt(ButtonData.SEARCH);
         Central.main.initButton(param1["search"]["clear_btn"],this.clearNameSearch,ButtonData.CLEAR);
         param1["search"]["searchTxt"].addEventListener(Event.CHANGE,this.searchByName);
      }
      
      private function clearNameSearch(param1:MouseEvent) : void
      {
         this["recruitList"]["popUpSearch"]["search"]["searchTxt"].text = "";
         this.searchName = null;
         this.friendsData = Central.main.friendData;
         this.curPos = 0;
         this.updateDisplay();
      }
      
      private function searchByName(param1:Event) : void
      {
         var _loc2_:int = 0;
         this.searchName = StringUtil.trim(this["recruitList"]["popUpSearch"]["search"]["searchTxt"].text).toUpperCase();
         this.friendsData = [];
         _loc2_ = 0;
         while(_loc2_ < this.friendsDataCached.length)
         {
            if(this.searchName != null)
            {
               if(this.friendsDataCached[_loc2_].id != null || this.searchName.length > 0 && this.usersMap.find(this.friendsDataCached[_loc2_].source_id).name.toUpperCase().match(this.searchName) != null)
               {
                  this.friendsData.push(this.friendsDataCached[_loc2_]);
               }
            }
            _loc2_++;
         }
         if(this.searchName == "")
         {
            this.searchName = null;
            this.friendsData = Central.main.friendData;
         }
         this.curPos = 0;
         this.updateDisplay();
      }
      
      private function showGoto(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "goMission":
               Central.panel.getInstance().show("mission_2");
               break;
            case "goBoss":
               Central.panel.getInstance().show("hunting_house2");
               break;
            case "goChallenge":
               Central.main.tracking.trackBuildingSelect("Battle-ChallengeFriends");
               Central.panel.getInstance().show("challenge_friend");
         }
         Central.main.backToEventPanelArr[0] = "";
      }
      
      internal function gotRenRenCharacterList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:Array = new Array();
         this.friendsDataCached = this.friendsData;
         this.friendsData = [];
         this.friendsDataCached = [];
         this.usersMap = Central.sns.friendListHash;
         _loc2_ = Central.panel.getInstance().recruitCharCache.toArray();
         _loc1_ = 0;
         while(_loc1_ < _loc2_.length)
         {
            if(_loc2_[_loc1_].character_level > Central.main.getMainChar().getLevel())
            {
               _loc2_[_loc1_].priority = 0;
            }
            else if(Account.getAccountType() != Account.FREE)
            {
               _loc2_[_loc1_].priority = 2;
            }
            else if(_loc2_[_loc1_].recruit_last_time == null)
            {
               _loc2_[_loc1_].priority = 2;
            }
            else
            {
               _loc2_[_loc1_].priority = 1;
            }
            this.friendsData.push(_loc2_[_loc1_]);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.npcArr.length)
         {
            if(_loc1_ < 2)
            {
               this.npcArr[_loc1_].priority = 3;
            }
            else
            {
               this.npcArr[_loc1_].priority = 2;
            }
            this.friendsData.push(this.npcArr[_loc1_]);
            _loc1_++;
         }
         this.friendsData.sortOn(["priority","character_level","character_xp"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
         this.friendsDataCached = this.friendsData;
         this.updateDisplay();
      }
      
      private function gotFacebookAppFriends(param1:Array) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:String = null;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(_loc3_ == null)
            {
               _loc3_ = "\'" + param1[_loc2_].uid + "\'";
            }
            else
            {
               _loc3_ += ",\'" + param1[_loc2_].uid + "\'";
            }
            this.usersMap.insert(param1[_loc2_].uid,param1[_loc2_]);
            _loc2_++;
         }
         if(Central.main.friendData.length > 0)
         {
            this.friendsData = Central.main.friendData;
            this.friendsDataCached = Central.main.friendData;
            this.updateDisplay();
            this.onRecruitFriend();
            return;
         }
         if(param1 == null || param1.length <= 0)
         {
            this["recruitList"]["nextBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["nextBtn"],this.next,null);
            this["recruitList"]["nextBtn"].gotoAndStop(4);
            this["recruitList"]["nextPageBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["nextPageBtn"],this.next,null);
            this["recruitList"]["nextPageBtn"].gotoAndStop(4);
            this["recruitList"]["nextMax"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["nextMax"],this.next,null);
            this["recruitList"]["nextMax"].gotoAndStop(4);
            this["recruitList"]["prevBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["prevBtn"],this.next,null);
            this["recruitList"]["prevBtn"].gotoAndStop(4);
            this["recruitList"]["prevPageBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["prevPageBtn"],this.next,null);
            this["recruitList"]["prevPageBtn"].gotoAndStop(4);
            this["recruitList"]["prevMax"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["prevMax"],this.next,null);
            this["recruitList"]["prevMax"].gotoAndStop(4);
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FacebookService.getRecruitRecord",[Account.getAccountSessionKey(),_loc3_],this.gotAppFriendData);
      }
      
      public function gotAppFriendData(param1:Object = null) : void
      {
         var _loc2_:uint = 0;
         Central.main.hideAmfLoading();
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(param1.error));
            return;
         }
         var _loc3_:Array = param1.result as Array;
         this.friendsData = [];
         this.friendsDataCached = [];
         if(Account.getAccountType() == Account.FREE)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc3_.length)
            {
               if(_loc3_[_loc2_].recruit_last_time == null)
               {
                  _loc3_[_loc2_].priority = 2;
                  this.friendsData.push(_loc3_[_loc2_]);
               }
               else if(_loc3_[_loc2_].recruit_last_time != null)
               {
                  _loc3_[_loc2_].priority = 1;
                  this.friendsData.push(_loc3_[_loc2_]);
               }
               _loc2_++;
            }
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < _loc3_.length)
            {
               if(_loc3_[_loc2_].character_level > Central.main.getMainChar().getLevel())
               {
                  _loc3_[_loc2_].priority = 0;
                  this.friendsData.push(_loc3_[_loc2_]);
               }
               else
               {
                  _loc3_[_loc2_].priority = 2;
                  this.friendsData.push(_loc3_[_loc2_]);
               }
               _loc2_++;
            }
         }
         _loc2_ = 0;
         while(_loc2_ < this.npcArr.length)
         {
            if(_loc2_ < 2)
            {
               this.npcArr[_loc2_].priority = 3;
            }
            else
            {
               this.npcArr[_loc2_].priority = 2;
            }
            this.friendsData.push(this.npcArr[_loc2_]);
            _loc2_++;
         }
         this.friendsData.sortOn(["priority","character_level","character_xp"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
         Central.main.friendData = this.friendsData;
         this.friendsDataCached = Central.main.friendData;
         this.updateDisplay();
      }
      
      private function clearDisplay() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         _loc1_ = 0;
         while(_loc1_ < this.NUM_OF_FRIENDS)
         {
            _loc2_ = this["recruitList"]["display_" + (_loc1_ + 1)];
            _loc2_.gotoAndStop("idle");
            _loc2_["nameTxt"].text = "";
            _loc2_["fbNameTxt"].text = "";
            _loc2_["lv"]["txt"].text = "";
            if(_loc2_["photoHolder"].photo)
            {
               GF.removeAllChild(_loc2_["photoHolder"]);
            }
            _loc2_["token"].visible = false;
            _loc2_["gender"].gotoAndStop("male");
            _loc2_["btnRecruit"].visible = false;
            _loc2_["btnHire"].visible = false;
            _loc2_["recruitTxt"].visible = false;
            _loc2_["emblemIcon"].visible = false;
            _loc2_["restDim"].visible = false;
            _loc2_["btnInvite"].visible = true;
            _loc2_["newMc"].visible = false;
            Central.main.initButton(_loc2_["btnInvite"],this.onClickInvite,ButtonData.INVITEFRIENDS);
            _loc1_++;
         }
      }
      
      private function updateDisplay() : void
      {
         var _loc1_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         var _loc6_:int = 0;
         var _loc12_:Object = null;
         var _loc2_:uint = 0;
         var _loc7_:Array = Central.main.getPartyNpc();
         var _loc8_:Array = Central.main.partyMembers;
         var _loc9_:Array = [];
         var _loc10_:Array = [];
         var _loc11_:int = int(Central.main.getMainChar().getLevel());
         if(_loc7_)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc7_.length)
            {
               _loc9_.push(_loc7_[_loc4_].getCharacterName());
               _loc4_++;
            }
         }
         if(_loc8_ != null)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc8_.length)
            {
               _loc10_.push(_loc8_[_loc4_].getData("character_id"));
               _loc4_++;
            }
         }
         this.clearDisplay();
         if(this.friendsData.length < this.NUM_OF_FRIENDS)
         {
            _loc1_ = 0;
         }
         else
         {
            _loc1_ = this.curPos + this.NUM_OF_FRIENDS > this.friendsData.length ? uint(this.friendsData.length - this.NUM_OF_FRIENDS) : uint(this.curPos);
         }
         _loc4_ = int(_loc1_);
         while(_loc4_ < _loc1_ + this.NUM_OF_FRIENDS)
         {
            _loc3_ = this["recruitList"]["display_" + (_loc2_ + 1)];
            if(_loc4_ < this.friendsData.length)
            {
               if(this.friendsData[_loc4_].id != null)
               {
                  _loc3_.seq = _loc4_;
                  _loc3_.id = this.friendsData[_loc4_].id;
                  _loc3_["fbNameTxt"].text = "NPC";
                  _loc3_["nameTxt"].text = this.friendsData[_loc4_].name;
                  _loc3_["lv"]["txt"].text = this.friendsData[_loc4_].character_level;
                  _loc3_["token"].visible = true;
                  _loc3_["token"]["txt_token"].text = this.friendsData[_loc4_].token;
                  _loc3_["emblemIcon"].visible = false;
                  _loc3_["rankIcon"].gotoAndStop(this.friendsData[_loc4_].character_rank);
                  if(this.friendsData[_loc4_].is_new === true)
                  {
                     _loc3_["newMc"].visible = true;
                  }
                  switch(this.friendsData[_loc4_].character_rank)
                  {
                     case 1:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
                        break;
                     case 2:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
                        break;
                     case 3:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
                        break;
                     case 4:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
                        break;
                     case 5:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
                        break;
                     case 6:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
                        break;
                     case 7:
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
                  }
                  _loc3_["photoHolder"].addChild(GF.getAsset(this,this.friendsData[_loc4_].icon));
                  if(Boolean(_loc7_ && _loc8_) && Boolean(_loc7_.length + _loc8_.length >= 2) || Boolean(_loc7_) && Boolean(_loc7_.length >= 2) || Boolean(_loc8_) && Boolean(_loc8_.length >= 2))
                  {
                     Central.main.disableButton(_loc3_["btnHire"],this.showHire,null);
                     Central.main.showDynamicTooltip(_loc3_["btnHire"],String("<font size=\'16\'>" + Central.main.langLib.get(1598)[14] + "</font>"));
                     _loc3_["btnHire"].filters = [this.dimFilter];
                     _loc3_["btnHire"].gotoAndStop(4);
                     _loc3_["btnHire"].visible = true;
                     _loc3_["btnRecruit"].visible = false;
                     _loc3_["recruitTxt"].visible = false;
                     _loc3_["restDim"].visible = false;
                     _loc3_["btnInvite"].visible = false;
                  }
                  else
                  {
                     Central.main.initButton(_loc3_["btnHire"],this.showHire,null);
                     _loc3_["btnHire"].filters = null;
                     _loc3_["btnHire"].visible = true;
                     _loc3_["btnRecruit"].visible = false;
                     _loc3_["recruitTxt"].visible = false;
                     _loc3_["restDim"].visible = false;
                     _loc3_["btnInvite"].visible = false;
                  }
                  if(_loc9_.indexOf(this.friendsData[_loc4_].name) >= 0)
                  {
                     _loc3_["btnHire"].visible = false;
                     _loc3_["btnRecruit"].visible = false;
                     _loc3_["recruitTxt"].visible = true;
                     _loc3_["recruitTxt"].text = Central.main.langLib.get(1598)[12];
                     _loc3_["restDim"].visible = true;
                     _loc3_["btnInvite"].visible = false;
                  }
               }
               else
               {
                  _loc3_.charId = this.friendsData[_loc4_].character_id;
                  _loc3_.sourceId = this.friendsData[_loc4_].source_id;
                  _loc3_.seq = _loc4_;
                  _loc12_ = Central.main.recruitFriendPrice(this.friendsData[_loc4_].character_level);
                  _loc3_.payType = _loc12_.payType;
                  _loc3_.recruitPrice = _loc12_.recruitPrice;
                  _loc3_["fbNameTxt"].text = this.usersMap.find(this.friendsData[_loc4_].source_id).name;
                  _loc3_["nameTxt"].text = this.friendsData[_loc4_].character_name;
                  _loc3_["lv"]["txt"].text = this.friendsData[_loc4_].character_level;
                  _loc3_["token"].visible = false;
                  _loc3_["rankIcon"].gotoAndStop(this.friendsData[_loc4_].character_rank);
                  _loc3_["newMc"].visible = false;
                  switch(this.friendsData[_loc4_].character_rank)
                  {
                     case "1":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
                        break;
                     case "2":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
                        break;
                     case "3":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
                        break;
                     case "4":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
                        break;
                     case "5":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
                        break;
                     case "6":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
                        break;
                     case "7":
                        Central.main.showDynamicTooltip(_loc3_["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
                  }
                  if(this.friendsData[_loc4_].account_type == 2)
                  {
                     _loc3_["emblemIcon"].visible = true;
                     if(Account.getAccountType() == Account.FREE)
                     {
                        Central.main.initButton(_loc3_["emblemIcon"],this.gotoEmblem,null);
                        _loc3_["emblemIcon"].buttonMode = true;
                     }
                  }
                  else if(this.friendsData[_loc4_].account_type == 1)
                  {
                     _loc3_["emblemIcon"].visible = false;
                  }
                  if(this.photoHash.containsKey(this.friendsData[_loc4_].source_id))
                  {
                     _loc5_ = this.photoHash.find(this.friendsData[_loc4_].source_id);
                  }
                  else
                  {
                     _loc5_ = new MovieClip();
                     if(this.usersMap.find(this.friendsData[_loc4_].source_id).pic_square == "")
                     {
                        _loc5_.addChild(new DummyPhoto());
                     }
                     else
                     {
                        LoadPhoto.getInstance().load(this.usersMap.find(this.friendsData[_loc4_].source_id).pic_square,_loc5_);
                     }
                  }
                  _loc3_["photoHolder"].photo = _loc3_["photoHolder"].addChild(_loc5_);
                  if(Boolean(_loc7_ && _loc8_) && Boolean(_loc7_.length + _loc8_.length >= 2) || Boolean(_loc7_) && Boolean(_loc7_.length >= 2) || Boolean(_loc8_) && Boolean(_loc8_.length >= 2))
                  {
                     Central.main.disableButton(_loc3_["btnRecruit"],this.showRecruit,null);
                     Central.main.showDynamicTooltip(_loc3_["btnRecruit"],String("<font size=\'16\'>" + Central.main.langLib.get(1598)[14] + "</font>"));
                     _loc3_["btnRecruit"].filters = [this.dimFilter];
                     _loc3_["btnRecruit"].gotoAndStop(4);
                     _loc3_["btnRecruit"].visible = true;
                     _loc3_["btnHire"].visible = false;
                     _loc3_["recruitTxt"].visible = false;
                     _loc3_["restDim"].visible = false;
                     _loc3_["btnInvite"].visible = false;
                  }
                  else
                  {
                     Central.main.initButton(_loc3_["btnRecruit"],this.showRecruit,null);
                     _loc3_["btnRecruit"].filters = null;
                     _loc3_["btnRecruit"].visible = true;
                     _loc3_["btnHire"].visible = false;
                     _loc3_["recruitTxt"].visible = false;
                     _loc3_["restDim"].visible = false;
                     _loc3_["btnInvite"].visible = false;
                  }
                  if(_loc10_.indexOf(this.friendsData[_loc4_].character_id) >= 0)
                  {
                     _loc3_["btnHire"].visible = false;
                     _loc3_["btnRecruit"].visible = false;
                     _loc3_["recruitTxt"].visible = true;
                     _loc3_["recruitTxt"].text = Central.main.langLib.get(1598)[12];
                     _loc3_["restDim"].visible = true;
                     _loc3_["btnInvite"].visible = false;
                  }
                  if(Account.getAccountType() == Account.FREE)
                  {
                     if(this.friendsData[_loc4_].priority == 1)
                     {
                        _loc3_.gotoAndPlay("rest");
                     }
                  }
               }
               if(this.friendsData[_loc4_].character_gender == 1)
               {
                  _loc3_["gender"].gotoAndStop("female");
               }
               else
               {
                  _loc3_["gender"].gotoAndStop("male");
               }
            }
            _loc2_++;
            _loc4_++;
         }
         _loc3_ = this["recruitList"]["display_10"];
         Central.main.initButton(_loc3_,this.onClickInvite,ButtonData.INVITEFRIENDS);
         this.initPageBtn();
      }
      
      public function initInvite(param1:MovieClip) : void
      {
         Central.main.initButton(param1["btnInvite"],this.onClickInvite,ButtonData.INVITEFRIENDS);
      }
      
      public function initRest(param1:MovieClip) : void
      {
         param1["timeTxt"].text = Central.main.langLib.get(1598)[15];
         param1["btnRecruit"].filters = null;
         param1["btnRecruit"].visible = true;
         Central.main.disableButton(param1["btnRecruit"],this.showRecruit,null);
         Central.main.hideDynamicTooltip(param1["btnRecruit"]);
         param1["recruitTxt"].visible = false;
         param1["restDim"].visible = false;
         param1["btnInvite"].visible = false;
      }
      
      public function initLvBlock(param1:MovieClip) : void
      {
         param1["levelTxt"].text = Central.main.langLib.get(1598)[18];
         param1["btnRecruit"].filters = null;
         param1["btnRecruit"].visible = true;
         Central.main.disableButton(param1["btnRecruit"],this.showRecruit,null);
         Central.main.hideDynamicTooltip(param1["btnRecruit"]);
         param1["recruitTxt"].visible = false;
         param1["restDim"].visible = false;
         param1["btnInvite"].visible = false;
      }
      
      private function gotoEmblem(param1:MouseEvent) : *
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1452),"CreateChar");
      }
      
      private function showRecruit(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget.parent);
         this.recruitedFriID = _loc2_.charId;
         this.sourceID = _loc2_.sourceId;
         this.selectedRecruitFdMc = _loc2_;
         switch(_loc2_.payType)
         {
            case Central.main.PAY_TOKEN:
               if(Account.getAccountBalance() < _loc2_.recruitPrice)
               {
                  Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
                  return;
               }
               Central.main.showPayTokenConfirm(Central.main.langLib.get(1777)[0],_loc2_.recruitPrice,this.payToRecruit,"recruit_friends_2");
               break;
            case Central.main.PAY_GOLD:
               this.payToRecruit();
         }
      }
      
      private function payToRecruit() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FacebookService.payToRecruit",[Account.getAccountSessionKey(),this.selectedRecruitFdMc.charId],this.getRecruitResponse);
      }
      
      private function getRecruitResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.hasOwnProperty("failreason"))
            {
               Central.main.showInfo(Central.main.langLib.get(1843));
               Central.main.hideAmfLoading();
               return;
            }
            switch(this.selectedRecruitFdMc.payType)
            {
               case Central.main.PAY_TOKEN:
                  Account.balance = Account.getAccountBalance() - this.selectedRecruitFdMc.recruitPrice;
                  break;
               case Central.main.PAY_GOLD:
            }
            Central.main.updateMenu();
            this.updateGoldDisplay();
            this.recruitFriendConfirm();
         }
      }
      
      private function recruitFriendConfirm() : void
      {
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_RECRUIT,Central.main.tracking.TRACK_RECRUIT_FROM_MISSION);
         this.recruitmentUID = [];
         this.recruitmentUID.push(this.sourceID);
         var _loc1_:String = "";
         switch(AppData.type)
         {
            case AppData.FB:
               break;
            case AppData.OK:
               Central.sns.sendNotification(String(Central.main.langLib.get(28)).replace("[val_application_url]",String(Data.APPLICATION_URL)),this.recruitmentUID);
               break;
            case AppData.MP:
               Central.sns.sendNotification(String(Central.main.langLib.get(60)).replace("[val_application_url]",String(Data.APPLICATION_URL)),this.recruitmentUID);
         }
         _loc1_ = this.sourceID + "_";
         if(this.recruitedFriID != null)
         {
            _loc1_ += this.recruitedFriID;
         }
         Central.main.setRecruitedFriends(_loc1_);
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),this.recruitedFriID,true],this.onAmfGetCharacterResult);
      }
      
      private function onAmfGetCharacterResult(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc4_:Object = null;
         var _loc6_:int = 0;
         var _loc3_:Array = [];
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Out.error(this,"onAmfGetCharacterResult :: error code " + String(param1.error));
            return;
         }
         var _loc5_:DBCharacter = Central.main.dataParser.parseRawCharacter(param1.result,true);
         _loc3_.push(_loc5_);
         Central.main.saveRecruitRecord(String(this.recruitmentUID[0]),this.recruitedFriID,_loc5_.character_level);
         _loc2_ = _loc5_.character_name;
         Central.mission.updateDailyTask(DailyTaskData.TYPE_RECRUIT,1);
         Central.main.tracking.trackStartAction(Central.main.tracking.SA_RECRUIT_FRIEND);
         Central.main.showInfo(_loc2_ + " " + Central.main.langLib.get(59));
         Central.main.recruitFriends(_loc3_,this.onRecruitFriend);
         this.recruitedFri.push(_loc5_.character_id);
         if(Account.getAccountType() == Account.FREE)
         {
            _loc6_ = 0;
            while(_loc6_ < this.friendsData.length)
            {
               if(this.friendsData[_loc6_].character_id == _loc5_.character_id)
               {
                  this.friendsData[_loc6_].priority = 1;
               }
               _loc6_++;
            }
            this.friendsData.sortOn(["priority","character_level","character_xp"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
            Central.main.friendData = this.friendsData;
         }
         this.updateDisplay();
         Central.main.hideAmfLoading();
      }
      
      private function showHire(param1:MouseEvent) : void
      {
         var _loc2_:String = new String();
         var _loc3_:MovieClip = MovieClip(param1.currentTarget.parent);
         this.recruitedNpcID = _loc3_.id;
         this.npcDataCache = NPCData.npcData[String(_loc3_.id)];
         if(Account.getAccountBalance() < this.npcDataCache.token)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         _loc2_ = Central.main.langLib.get(1598)[3].replace("[token]",String(this.npcDataCache.token));
         Central.main.showPayTokenConfirm(_loc2_,this.npcDataCache.token,this.recruitNpcConfirm,"recruit_friends_2");
      }
      
      private function recruitNpcConfirm() : void
      {
         Central.main.showAmfLoading();
         this.recruitedNpc = [];
         this.recruitedNpc.push(this.npcDataCache);
         Central.main.amfClient.service("CharacterDAO.recruitNpc",[Account.getAccountSessionKey(),this.recruitedNpcID,Account.getAccountBalance()],this.recruitNpcResult);
         Central.main.tracking.trackRecruitNpc(1);
      }
      
      private function recruitNpcResult(param1:Object) : void
      {
         Central.main.setNpcParty(this.recruitedNpc,this.loadNpcFinish,param1);
      }
      
      private function loadNpcFinish() : void
      {
         Central.main.hideAmfLoading();
         this.updateGoldDisplay();
         Central.main.showInfo(String(Central.main.langLib.get(45)).replace("[valnoofnpc]",String(this.recruitedNpc.length)));
         this.onRecruitFriend();
         this.updateDisplay();
      }
      
      private function updateGoldDisplay() : void
      {
         this["crystalTxt"].text = String(Account.getAccountBalance());
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function initPageBtn() : void
      {
         if(this.curPos + this.NUM_OF_FRIENDS >= this.friendsData.length)
         {
            this["recruitList"]["nextBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["nextBtn"],this.next,null);
            this["recruitList"]["nextBtn"].gotoAndStop(4);
            this["recruitList"]["nextPageBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["nextPageBtn"],this.nextPage,null);
            this["recruitList"]["nextPageBtn"].gotoAndStop(4);
            this["recruitList"]["nextMax"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["nextMax"],this.nextPageMax,null);
            this["recruitList"]["nextMax"].gotoAndStop(4);
         }
         else
         {
            Central.main.initButton(this["recruitList"]["nextBtn"],this.next,null);
            this["recruitList"]["nextBtn"].filters = null;
            Central.main.initButton(this["recruitList"]["nextPageBtn"],this.nextPage,null);
            this["recruitList"]["nextPageBtn"].filters = null;
            Central.main.initButton(this["recruitList"]["nextMax"],this.nextPageMax,null);
            this["recruitList"]["nextMax"].filters = null;
         }
         if(this.curPos == 0)
         {
            this["recruitList"]["prevBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["prevBtn"],this.prev,null);
            this["recruitList"]["prevBtn"].gotoAndStop(4);
            this["recruitList"]["prevPageBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["prevPageBtn"],this.prevPage,null);
            this["recruitList"]["prevPageBtn"].gotoAndStop(4);
            this["recruitList"]["prevMax"].filters = [this.dimFilter];
            Central.main.disableButton(this["recruitList"]["prevMax"],this.prevPageMax,null);
            this["recruitList"]["prevMax"].gotoAndStop(4);
         }
         else
         {
            Central.main.initButton(this["recruitList"]["prevBtn"],this.prev,null);
            this["recruitList"]["prevBtn"].filters = null;
            Central.main.initButton(this["recruitList"]["prevPageBtn"],this.prevPage,null);
            this["recruitList"]["prevPageBtn"].filters = null;
            Central.main.initButton(this["recruitList"]["prevMax"],this.prevPageMax,null);
            this["recruitList"]["prevMax"].filters = null;
         }
      }
      
      private function next(param1:MouseEvent) : void
      {
         ++this.curPos;
         this.curPos = this.curPos + this.NUM_OF_FRIENDS > this.friendsData.length ? int(this.friendsData.length - this.NUM_OF_FRIENDS) : this.curPos;
         this.updateDisplay();
      }
      
      private function prev(param1:MouseEvent) : void
      {
         --this.curPos;
         if(this.curPos < 0)
         {
            this.curPos = 0;
         }
         this.updateDisplay();
      }
      
      private function nextPage(param1:MouseEvent) : void
      {
         this.curPos += this.NUM_OF_FRIENDS;
         this.curPos = this.curPos + this.NUM_OF_FRIENDS > this.friendsData.length ? int(this.friendsData.length - this.NUM_OF_FRIENDS) : this.curPos;
         this.updateDisplay();
      }
      
      private function prevPage(param1:MouseEvent) : void
      {
         this.curPos -= this.NUM_OF_FRIENDS;
         if(this.curPos < 0)
         {
            this.curPos = 0;
         }
         this.updateDisplay();
      }
      
      private function nextPageMax(param1:MouseEvent) : void
      {
         this.curPos = this.friendsData.length - this.NUM_OF_FRIENDS;
         this.updateDisplay();
      }
      
      private function prevPageMax(param1:MouseEvent) : void
      {
         this.curPos = 0;
         this.updateDisplay();
      }
      
      private function onClickInvite(param1:MouseEvent) : void
      {
         Central.main.tracking.trackClick(Central.main.tracking.TRACK_INVITE,Central.main.tracking.SA_INVITE_REWARD);
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_INVITE,Central.main.tracking.TRACK_RECRUIT_FROM_RECRUIT);
         Central.main.showInviteFriend();
      }
      
      private function onRecruitFriend() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc7_:MovieClip = null;
         var _loc4_:String = "";
         var _loc5_:int = 1;
         var _loc6_:MovieClip = this["recruitPanel"];
         _loc6_["title"].text = Central.main.langLib.get(1598)[0];
         _loc6_["recruit0"]["char_name"].text = Central.main.getMainChar().getCharacterName() + Central.main.langLib.get(1598)[7];
         _loc6_["recruit0"]["charLevelMC"]["levelTxt"].text = Central.main.getMainChar().getLevel();
         if(Account.getAccountType() == Account.FREE)
         {
            _loc6_["recruit0"]["emblemIcon"].visible = false;
         }
         else
         {
            _loc6_["recruit0"]["emblemIcon"].visible = true;
         }
         _loc6_["recruit0"]["rankIcon"].gotoAndStop(Central.main.getMainChar().getData(DBCharacterData.RANK));
         switch(Central.main.getMainChar().getData(DBCharacterData.RANK))
         {
            case 1:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
               break;
            case 2:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
               break;
            case 3:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
               break;
            case 4:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
               break;
            case 5:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
               break;
            case 6:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
               break;
            case 7:
               Central.main.showDynamicTooltip(_loc6_["recruit0"]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
         }
         _loc5_ = 1;
         _loc1_ = 0;
         while(_loc1_ < 6)
         {
            _loc4_ = String(this.SKILL_TYPE_BUTTONS[_loc1_]).substr(3,String(this.SKILL_TYPE_BUTTONS[_loc1_]).length).toLowerCase();
            if(Boolean(Central.main.getMainChar().hasSkillType(_loc4_)) && _loc4_ != "taijutsu")
            {
               _loc6_["recruit0"]["skillBtn" + _loc5_].gotoAndStop(_loc4_);
               switch(_loc4_)
               {
                  case "wind":
                     Central.main.showDynamicTooltip(_loc6_["recruit0"]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[0] + "</font>"));
                     break;
                  case "fire":
                     Central.main.showDynamicTooltip(_loc6_["recruit0"]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[1] + "</font>"));
                     break;
                  case "lightning":
                     Central.main.showDynamicTooltip(_loc6_["recruit0"]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[2] + "</font>"));
                     break;
                  case "water":
                     Central.main.showDynamicTooltip(_loc6_["recruit0"]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[3] + "</font>"));
                     break;
                  case "earth":
                     Central.main.showDynamicTooltip(_loc6_["recruit0"]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[4] + "</font>"));
               }
               _loc5_++;
            }
            _loc1_++;
         }
         while(_loc5_ < 4)
         {
            _loc6_["recruit0"]["skillBtn" + _loc5_].gotoAndStop("idle");
            _loc5_++;
         }
         Central.main.getMainChar().playStandby();
         _loc7_ = new MovieClip();
         _loc7_ = Central.main.getMainChar().getSwf();
         _loc7_.scaleX *= this.CHARACTER_SCALE;
         _loc7_.scaleY *= this.CHARACTER_SCALE;
         GF.removeAllChild(_loc6_["recruit0"]["holder"]);
         _loc6_["recruit0"]["holder"].addChild(_loc7_);
         var _loc8_:Array = Central.main.getPartyNpc();
         var _loc9_:Array = Central.main.partyMembers;
         if(_loc9_.length == 0 && (_loc8_ == null || _loc8_.length == 0))
         {
            _loc2_ = 1;
            _loc1_ = 0;
            while(_loc1_ < 2)
            {
               _loc6_["recruit" + _loc2_]["holder"].visible = false;
               _loc6_["recruit" + _loc2_]["char_name"].visible = false;
               _loc6_["recruit" + _loc2_]["charLevelMC"].visible = false;
               _loc6_["recruit" + _loc2_]["emblemIcon"].visible = false;
               _loc6_["recruit" + _loc2_]["rankIcon"].visible = false;
               _loc3_ = 1;
               while(_loc3_ < 4)
               {
                  _loc6_["recruit" + _loc2_]["skillBtn" + _loc3_].gotoAndStop("idle");
                  _loc3_++;
               }
               _loc6_["recruit" + _loc2_]["noPlayer"].visible = true;
               _loc6_["recruit" + _loc2_]["recruitTeam"].visible = true;
               _loc6_["recruit" + _loc2_]["recruitTeam"]["recruit_txt"].text = Central.main.langLib.get(1598)[13];
               _loc2_++;
               _loc1_++;
            }
         }
         else
         {
            _loc2_ = 1;
            if(_loc8_ != null)
            {
               _loc1_ = 0;
               while(_loc1_ < _loc8_.length)
               {
                  _loc8_[_loc1_].playStandby();
                  _loc7_ = new MovieClip();
                  _loc7_ = _loc8_[_loc1_].getSwf();
                  _loc7_.scaleX *= this.CHARACTER_SCALE;
                  _loc7_.scaleY *= this.CHARACTER_SCALE;
                  _loc6_["recruit" + _loc2_]["holder"].visible = true;
                  GF.removeAllChild(_loc6_["recruit" + _loc2_]["holder"]);
                  _loc6_["recruit" + _loc2_]["holder"].addChild(_loc7_);
                  _loc6_["recruit" + _loc2_]["char_name"].visible = true;
                  _loc6_["recruit" + _loc2_]["char_name"].text = _loc8_[_loc1_].getCharacterName();
                  _loc6_["recruit" + _loc2_]["charLevelMC"].visible = true;
                  _loc6_["recruit" + _loc2_]["charLevelMC"]["levelTxt"].text = _loc8_[_loc1_].getData("character_level");
                  _loc6_["recruit" + _loc2_]["rankIcon"].visible = true;
                  _loc6_["recruit" + _loc2_]["rankIcon"].gotoAndStop(_loc8_[_loc1_].getData(DBCharacterData.RANK));
                  switch(_loc8_[_loc1_].getData(DBCharacterData.RANK))
                  {
                     case 1:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
                        break;
                     case 2:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
                        break;
                     case 3:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
                        break;
                     case 4:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
                        break;
                     case 5:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
                        break;
                     case 6:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
                        break;
                     case 7:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
                  }
                  _loc3_ = 1;
                  while(_loc3_ < 4)
                  {
                     _loc6_["recruit" + _loc2_]["skillBtn" + _loc3_].gotoAndStop("idle");
                     _loc3_++;
                  }
                  _loc6_["recruit" + _loc2_]["recruitTeam"].visible = false;
                  _loc6_["recruit" + _loc2_]["noPlayer"].visible = false;
                  _loc6_["recruit" + _loc2_]["emblemIcon"].visible = false;
                  _loc2_++;
                  _loc1_++;
               }
            }
            if(_loc9_ != null)
            {
               _loc1_ = 0;
               while(_loc1_ < _loc9_.length)
               {
                  _loc3_ = 0;
                  while(_loc3_ < this.friendsDataCached.length)
                  {
                     if(_loc9_[_loc1_].getCharacterId() == this.friendsDataCached[_loc3_].character_id)
                     {
                        if(this.friendsDataCached[_loc3_].account_type == 2)
                        {
                           _loc6_["recruit" + _loc2_]["emblemIcon"].visible = true;
                           if(Account.getAccountType() == Account.FREE)
                           {
                              Central.main.initButton(_loc6_["recruit" + _loc2_]["emblemIcon"],this.gotoEmblem,null);
                              _loc6_["recruit" + _loc2_]["emblemIcon"].buttonMode = true;
                           }
                        }
                        else if(this.friendsDataCached[_loc3_].account_type == 1)
                        {
                           _loc6_["recruit" + _loc2_]["emblemIcon"].visible = false;
                        }
                        break;
                     }
                     _loc3_++;
                  }
                  _loc6_["recruit" + _loc2_]["rankIcon"].visible = true;
                  _loc6_["recruit" + _loc2_]["rankIcon"].gotoAndStop(_loc9_[_loc1_].getData(DBCharacterData.RANK));
                  switch(_loc9_[_loc1_].getData(DBCharacterData.RANK))
                  {
                     case 1:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_GENIN) + "</font>"));
                        break;
                     case 2:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_CHUNIN) + "</font>"));
                        break;
                     case 3:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_CHUNIN) + "</font>"));
                        break;
                     case 4:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_JOUNIN) + "</font>"));
                        break;
                     case 5:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_JOUNIN) + "</font>"));
                        break;
                     case 6:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_SPECIAL_JOUNIN) + "</font>"));
                        break;
                     case 7:
                        Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["rankIcon"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.RANK_TENSAI_SPECIAL_JOUNIN) + "</font>"));
                  }
                  _loc5_ = 1;
                  _loc3_ = 0;
                  while(_loc3_ < 6)
                  {
                     _loc4_ = String(this.SKILL_TYPE_BUTTONS[_loc3_]).substr(3,String(this.SKILL_TYPE_BUTTONS[_loc3_]).length).toLowerCase();
                     if(Boolean(_loc9_[_loc1_].hasSkillType(_loc4_)) && _loc4_ != "taijutsu")
                     {
                        _loc6_["recruit" + _loc2_]["skillBtn" + _loc5_].gotoAndStop(_loc4_);
                        switch(_loc4_)
                        {
                           case "wind":
                              Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[0] + "</font>"));
                              break;
                           case "fire":
                              Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[1] + "</font>"));
                              break;
                           case "lightning":
                              Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[2] + "</font>"));
                              break;
                           case "water":
                              Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[3] + "</font>"));
                              break;
                           case "earth":
                              Central.main.showDynamicTooltip(_loc6_["recruit" + _loc2_]["skillBtn" + _loc5_],String("<font size=\'16\'>" + Central.main.langLib.get(1578)[4] + "</font>"));
                        }
                        _loc5_++;
                     }
                     _loc3_++;
                  }
                  while(_loc5_ < 4)
                  {
                     _loc6_["recruit" + _loc2_]["skillBtn" + _loc5_].gotoAndStop("idle");
                     _loc5_++;
                  }
                  _loc9_[_loc1_].playStandby();
                  _loc7_ = new MovieClip();
                  _loc7_ = _loc9_[_loc1_].getSwf();
                  _loc7_.scaleX *= this.CHARACTER_SCALE;
                  _loc7_.scaleY *= this.CHARACTER_SCALE;
                  _loc6_["recruit" + _loc2_]["holder"].visible = true;
                  GF.removeAllChild(_loc6_["recruit" + _loc2_]["holder"]);
                  _loc6_["recruit" + _loc2_]["holder"].addChild(_loc7_);
                  _loc6_["recruit" + _loc2_]["char_name"].visible = true;
                  _loc6_["recruit" + _loc2_]["char_name"].text = _loc9_[_loc1_].getCharacterName();
                  _loc6_["recruit" + _loc2_]["charLevelMC"].visible = true;
                  _loc6_["recruit" + _loc2_]["charLevelMC"]["levelTxt"].text = _loc9_[_loc1_].getData("character_level");
                  _loc6_["recruit" + _loc2_]["recruitTeam"].visible = false;
                  _loc6_["recruit" + _loc2_]["noPlayer"].visible = false;
                  _loc2_++;
                  _loc1_++;
               }
            }
         }
         while(_loc2_ < 3)
         {
            _loc6_["recruit" + _loc2_]["holder"].visible = false;
            _loc6_["recruit" + _loc2_]["char_name"].visible = false;
            _loc6_["recruit" + _loc2_]["charLevelMC"].visible = false;
            _loc6_["recruit" + _loc2_]["emblemIcon"].visible = false;
            _loc6_["recruit" + _loc2_]["rankIcon"].visible = false;
            _loc3_ = 1;
            while(_loc3_ < 4)
            {
               _loc6_["recruit" + _loc2_]["skillBtn" + _loc3_].gotoAndStop("idle");
               _loc3_++;
            }
            _loc6_["recruit" + _loc2_]["noPlayer"].visible = true;
            _loc6_["recruit" + _loc2_]["recruitTeam"].visible = true;
            _loc6_["recruit" + _loc2_]["recruitTeam"]["recruit_txt"].text = Central.main.langLib.get(1598)[13];
            _loc2_++;
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.stop();
         this.onShow(this);
         this.initBtn();
      }
      
      internal function frame9() : *
      {
      }
      
      internal function frame28() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

