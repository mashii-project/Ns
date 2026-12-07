package ninjasaga.linkage
{
   import com.adobe.utils.StringUtil;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.LoadPhoto;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import flash.utils.Timer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.DailyTaskData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.NPCData;
   import ninjasaga.data.RankData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.dbclass.DBCharacter;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class MissionPanel_2 extends MovieClip
   {
      
      public var getMoreBtn:MovieClip;
      
      public var missionPanel:MovieClip;
      
      public var gold_tooltip:MovieClip;
      
      public var recruitPanel:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var recruitList:MovieClip;
      
      public var popUpLock:MovieClip;
      
      public var crystalTxt:TextField;
      
      private const MISSION_LIST_NUMBER:uint = 3;
      
      private var selectedMissionData:Array;
      
      private var selectedMission:Object;
      
      private var totalPage:uint;
      
      private var curPage:uint = 1;
      
      private var currentMissionGrade:String;
      
      private var ANN_MISSION_ARR:Array = ["msn153","msn154","msn155","msn156"];
      
      private var EXAM_CHUNIN_ARR:Array;
      
      private var EXAM_JOUNIN_ARR:Array;
      
      public var missionColor:String;
      
      private var frameName:String;
      
      private var btnName:String;
      
      private var friendsData:Array = [];
      
      private const NUM_OF_FRIENDS:uint = 8;
      
      private var curPos:int = 0;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var usersMap:HashMap = new HashMap();
      
      private var photoHash:HashMap = new HashMap();
      
      private const CHARACTER_SCALE:Number = 1;
      
      private var serverTime:int = 0;
      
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
      
      private var friendsDataCached:Array = [];
      
      private var searchName:String;
      
      private const SKILL_TYPE_BUTTONS:Array = ["btnWind","btnFire","btnLightning","btnEarth","btnWater","btnTaijutsu","btnGenjutsu"];
      
      private var selectedRecruitFdMc:MovieClip;
      
      private var doubleXPTimerEnd:Timer = new Timer(1000);
      
      private var SsMission:Array;
      
      private var SsMissionStatus:int = 1;
      
      private var missionlist:Array = [{
         "id":"mission0",
         "name":(AppData.lang == AppData.ZH ? "導師的任務" : "Tutor Mission")
      }];
      
      private var maxMissionPage:int = Math.ceil(this.missionlist.length / 4);
      
      public function MissionPanel_2()
      {
         this.EXAM_CHUNIN_ARR = Data.EXAM_CHUNIN_ARR;
         this.EXAM_JOUNIN_ARR = Data.EXAM_JOUNIN_ARR;
         super();
         addFrameScript(0,this.frame1,8,this.frame9);
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      public function show(param1:String = null) : void
      {
         this.curPage = 1;
         this.frameName = param1;
         this.gotoAndPlay(Timeline.SHOW);
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) > 7)
         {
            this.getSagaMissionStatus();
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.doubleXPTimerEnd.stop();
         Central.panel.getInstance().hide(this);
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
         this["missionPanel"].gotoAndPlay(Timeline.SHOW);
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
         var _loc2_:MovieClip = this["missionPanel"];
         if(param1.name == "story")
         {
            param1["txt"].text = AppData.lang == AppData.ZH ? "故事" : "Story";
            _loc2_["other"].gotoAndPlay("unselect");
            _loc2_["story"].gotoAndStop("select");
         }
         if(param1.name == "other")
         {
            param1["txt"].text = AppData.lang == AppData.ZH ? "其他任務" : "Special";
            _loc2_["story"].gotoAndPlay("unselect");
            _loc2_["other"].gotoAndStop("select");
         }
         param1["clickMask"].removeEventListener(MouseEvent.CLICK,this.btnClickEffect);
         param1["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
         param1["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
      }
      
      public function onTab(param1:MovieClip) : void
      {
         param1.stop();
         param1["btn"].gotoAndStop(1);
         param1["clickMask"].buttonMode = true;
         if(param1.name == "story")
         {
            param1["txt"].text = AppData.lang == AppData.ZH ? "故事" : "Story";
         }
         if(param1.name == "other")
         {
            param1["txt"].text = AppData.lang == AppData.ZH ? "其他任務" : "Special";
         }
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
         var _loc4_:MovieClip = this["missionPanel"];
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
               break;
            case "story":
               _loc4_["other"].gotoAndPlay("unselect");
               _loc4_["story"].gotoAndStop("select");
               this.updateDisplay();
               break;
            case "other":
               _loc4_["story"].gotoAndPlay("unselect");
               _loc4_["other"].gotoAndStop("select");
               this.updateDisplay();
         }
      }
      
      private function gotoGradeList(param1:MouseEvent) : void
      {
         if(param1.currentTarget.name == "")
         {
         }
         this["popUpLock"].gotoAndStop("idle");
         this["missionPanel"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoMissionList(param1:MouseEvent = null) : void
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Array = null;
         var _loc8_:Boolean = false;
         var _loc9_:String = null;
         var _loc11_:Object = null;
         this.stop();
         if(param1.currentTarget.name == "btnBack")
         {
            this["missionPanel"].gotoAndPlay(Timeline.MISSION_LIST);
            return;
         }
         this.selectedMissionData = [];
         var _loc2_:Array = Central.main.MISSION_DATA_AA.arr;
         var _loc10_:Array = [];
         if(Central.main.getMainChar().bp_mission_id)
         {
            _loc10_ = Central.main.getMainChar().bp_mission_id;
         }
         else
         {
            _loc10_ = [];
         }
         switch(param1.currentTarget.name)
         {
            case "btnGrade_special":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  _loc5_ = _loc2_[_loc3_];
                  _loc6_ = Central.main.getMainChar().checkMissionRecord(_loc5_.id);
                  if(_loc5_.level <= Central.main.getMainChar().getLevel() && _loc5_.tp == 0)
                  {
                     if(Boolean(_loc5_.special && _loc5_.vendor) && Boolean(!_loc5_.daily) && !_loc5_.event)
                     {
                        if(_loc6_.success == 0)
                        {
                           _loc11_ = _loc5_.requirements;
                           if(_loc11_)
                           {
                              if(_loc11_.quests)
                              {
                                 _loc7_ = _loc11_.quests;
                                 _loc8_ = true;
                                 _loc4_ = 0;
                                 while(_loc4_ < _loc7_.length)
                                 {
                                    if(Central.main.getMainChar().checkMissionRecord(_loc7_[_loc4_]).success <= 0)
                                    {
                                       _loc8_ = false;
                                    }
                                    _loc4_++;
                                 }
                                 if(_loc8_ && _loc5_.tp == 0)
                                 {
                                    this.selectedMissionData.push(_loc2_[_loc3_]);
                                 }
                              }
                           }
                           else
                           {
                              this.selectedMissionData.push(_loc2_[_loc3_]);
                           }
                        }
                     }
                  }
                  _loc3_++;
               }
               this.currentMissionGrade = "btnGrade_special";
               this.missionColor = "red";
               break;
            case "btnGrade_0":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  _loc5_ = _loc2_[_loc3_];
                  _loc6_ = Central.main.getMainChar().checkMissionRecord(_loc5_.id);
                  if(this.frameName != null)
                  {
                     if(_loc5_.level <= Central.main.getMainChar().getLevel() && _loc5_.tp == 0)
                     {
                        if(Boolean(_loc5_.vendor) && Boolean(_loc5_.special) && Boolean(_loc5_.daily) && Boolean(_loc5_.event))
                        {
                           if(_loc6_.success == 0 || Boolean(_loc5_.daily) && Boolean(_loc6_.time < Central.main.currentDate))
                           {
                              _loc11_ = _loc5_.requirements;
                              if(_loc11_)
                              {
                                 if(_loc11_.quests)
                                 {
                                    _loc7_ = _loc11_.quests;
                                    _loc8_ = true;
                                    _loc4_ = 0;
                                    while(_loc4_ < _loc7_.length)
                                    {
                                       if(Central.main.getMainChar().checkMissionRecord(_loc7_[_loc4_]).success <= 0)
                                       {
                                          _loc8_ = false;
                                       }
                                       _loc4_++;
                                    }
                                    if(_loc8_)
                                    {
                                       this.selectedMissionData.push(_loc2_[_loc3_]);
                                    }
                                 }
                              }
                              else
                              {
                                 this.selectedMissionData.push(_loc2_[_loc3_]);
                              }
                           }
                        }
                     }
                  }
                  else if(_loc5_.level <= Central.main.getMainChar().getLevel() && _loc5_.tp == 0)
                  {
                     if(Boolean(_loc5_.special) && Boolean(_loc5_.vendor) && Boolean(_loc5_.daily) && !_loc5_.event)
                     {
                        if(_loc6_.success == 0 || Boolean(_loc5_.daily) && Boolean(_loc6_.time < Central.main.currentDate))
                        {
                           _loc11_ = _loc5_.requirements;
                           if(_loc11_)
                           {
                              if(_loc11_.quests)
                              {
                                 _loc7_ = _loc11_.quests;
                                 _loc8_ = true;
                                 _loc4_ = 0;
                                 while(_loc4_ < _loc7_.length)
                                 {
                                    if(Central.main.getMainChar().checkMissionRecord(_loc7_[_loc4_]).success <= 0)
                                    {
                                       _loc8_ = false;
                                    }
                                    _loc4_++;
                                 }
                                 if(_loc8_)
                                 {
                                    this.selectedMissionData.push(_loc2_[_loc3_]);
                                 }
                              }
                           }
                           else
                           {
                              this.selectedMissionData.push(_loc2_[_loc3_]);
                           }
                        }
                     }
                  }
                  _loc3_++;
               }
               this.missionColor = "yellow";
               break;
            case "btnGrade_1":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  _loc5_ = _loc2_[_loc3_];
                  _loc6_ = Central.main.getMainChar().checkMissionRecord(_loc5_.id);
                  if(_loc5_.level <= Central.main.getMainChar().getLevel() && _loc5_.tp > 0 && _loc10_.indexOf(int(String(_loc5_.id).replace("msn",""))) >= 0)
                  {
                     if(Boolean(_loc5_.vendor) && Boolean(_loc5_.daily))
                     {
                        if(_loc6_.success == 0 || Boolean(_loc5_.daily) && Boolean(_loc6_.time < Central.main.currentDate))
                        {
                           _loc11_ = _loc5_.requirements;
                           if(_loc11_)
                           {
                              if(_loc11_.quests)
                              {
                                 _loc7_ = _loc11_.quests;
                                 _loc8_ = true;
                                 _loc4_ = 0;
                                 while(_loc4_ < _loc7_.length)
                                 {
                                    if(Central.main.getMainChar().checkMissionRecord(_loc7_[_loc4_]).success <= 0)
                                    {
                                       _loc8_ = false;
                                    }
                                    _loc4_++;
                                 }
                                 if(_loc8_)
                                 {
                                    this.selectedMissionData.push(_loc2_[_loc3_]);
                                 }
                              }
                           }
                           else
                           {
                              this.selectedMissionData.push(_loc2_[_loc3_]);
                           }
                        }
                     }
                  }
                  _loc3_++;
               }
               this.missionColor = "orange";
               break;
            case "btnGrade_2":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  if(Boolean(_loc2_[_loc3_].vendor && _loc2_[_loc3_].grade == "C") && Boolean(_loc2_[_loc3_].special == false) && _loc2_[_loc3_].tp == 0)
                  {
                     this.selectedMissionData.push(_loc2_[_loc3_]);
                  }
                  _loc3_++;
               }
               this.missionColor = "blue";
               break;
            case "btnGrade_3":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  if(Boolean(_loc2_[_loc3_].vendor && _loc2_[_loc3_].grade == "D") && Boolean(_loc2_[_loc3_].special == false) && _loc2_[_loc3_].tp == 0)
                  {
                     this.selectedMissionData.push(_loc2_[_loc3_]);
                  }
                  _loc3_++;
               }
               this.missionColor = "green";
               break;
            case "btnGrade_4":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  if(Boolean(_loc2_[_loc3_].vendor && _loc2_[_loc3_].grade == "E") && Boolean(_loc2_[_loc3_].special == false) && _loc2_[_loc3_].tp == 0)
                  {
                     this.selectedMissionData.push(_loc2_[_loc3_]);
                  }
                  _loc3_++;
               }
               this.missionColor = "purple";
               break;
            case "btnGrade_6":
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  _loc5_ = _loc2_[_loc3_];
                  if(_loc5_.level <= Central.main.getMainChar().getLevel() && this.SsMission.indexOf(String(_loc5_.id)) >= 0)
                  {
                     this.selectedMissionData.push(_loc2_[_loc3_]);
                  }
                  _loc3_++;
               }
               this.missionColor = "pink";
         }
         this.doubleXPTimerEnd.stop();
         this["missionPanel"].gotoAndPlay(Timeline.MISSION_LIST);
      }
      
      private function backToMissionList(param1:MouseEvent) : void
      {
         this.gotoMissionList(param1);
      }
      
      private function gotoDetail() : void
      {
         this["missionPanel"].gotoAndPlay(Timeline.DETAIL);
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
               if(_loc3_[_loc2_].character_level > Central.main.getMainChar().getLevel())
               {
                  _loc3_[_loc2_].priority = 0;
                  this.friendsData.push(_loc3_[_loc2_]);
               }
               else if(_loc3_[_loc2_].recruit_last_time == null)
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
         Central.main.showPayTokenConfirm(_loc2_,this.npcDataCache.token,this.recruitNpcConfirm,"mission_2");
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
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_INVITE,Central.main.tracking.TRACK_RECRUIT_FROM_MISSION);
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
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = false;
         param1.filters = [this.dimFilter];
         if(param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
            param1.removeEventListener(MouseEvent.MOUSE_OUT,param2);
            param1.removeEventListener(MouseEvent.MOUSE_OVER,param2);
         }
         param1.gotoAndStop(1);
         if(param3 != null)
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
      }
      
      private function btnOver(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         _loc2_.gotoAndStop(Timeline.MOUSE_OVER);
      }
      
      private function btnOut(param1:MouseEvent) : *
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         _loc2_.gotoAndStop(Timeline.ENABLE);
      }
      
      public function onGradeList() : void
      {
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:MovieClip = null;
         var _loc9_:Object = null;
         var _loc13_:Object = null;
         var _loc14_:Array = null;
         var _loc15_:Boolean = false;
         var _loc17_:MovieClip = null;
         var _loc18_:MovieClip = null;
         var _loc19_:Object = null;
         var _loc1_:MovieClip = this["missionPanel"];
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.stop();
         _loc1_["btnExit"].addEventListener(MouseEvent.CLICK,this.hide);
         _loc1_["story"].addEventListener(MouseEvent.CLICK,this.changePageList);
         _loc1_["other"].addEventListener(MouseEvent.CLICK,this.changePageList);
         _loc1_["menu2"]["btnGrade_6"].removeEventListener(MouseEvent.CLICK,this.buySsMission);
         _loc1_["menu2"]["btnGrade_6"].removeEventListener(MouseEvent.CLICK,this.gotoMissionList);
         _loc1_["menu2"]["btnGrade_6"].removeEventListener(MouseEvent.MOUSE_OVER,this.btnOver);
         _loc1_["menu2"]["btnGrade_6"].removeEventListener(MouseEvent.MOUSE_OUT,this.btnOut);
         _loc1_["menu2"]["btnGrade_6"]["txt"].text = AppData.lang == AppData.ZH ? "仙人修行" : (AppData.lang == AppData.EN ? "SS Training" : "Entrenamiento SS");
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) > 7)
         {
            if(this.SsMissionStatus == 0)
            {
               _loc1_["menu2"]["btnGrade_6"].gotoAndStop(Timeline.ENABLE);
               if(AppData.lang == AppData.ZH)
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "仙人修行任務" + "</font>"));
               }
               else if(AppData.lang == AppData.EN)
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "SS Training" + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "Entrenamiento SS" + "</font>"));
               }
               _loc1_["menu2"]["btnGrade_6"].filters = null;
               _loc1_["menu2"]["btnGrade_6"].addEventListener(MouseEvent.CLICK,this.gotoMissionList);
               _loc1_["menu2"]["btnGrade_6"].addEventListener(MouseEvent.MOUSE_OVER,this.btnOver);
               _loc1_["menu2"]["btnGrade_6"].addEventListener(MouseEvent.MOUSE_OUT,this.btnOut);
               _loc1_["menu2"]["btnGrade_6"].buttonMode = true;
            }
            else if(Central.main.toolkit.getItemCount("item825") >= 5)
            {
               _loc1_["menu2"]["btnGrade_6"].gotoAndStop(Timeline.DISABLE);
               if(AppData.lang == AppData.ZH)
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "你有" + Central.main.toolkit.getItemCount("item825") + "個仙術圖章" + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "You have " + Central.main.toolkit.getItemCount("item825") + " Sage Stamp" + "</font>"));
               }
               _loc1_["menu2"]["btnGrade_6"].addEventListener(MouseEvent.CLICK,this.buySsMission);
               _loc1_["menu2"]["btnGrade_6"]["stampTxt"]["txt"].text = "5/5";
               _loc1_["menu2"]["btnGrade_6"].buttonMode = true;
            }
            else
            {
               _loc1_["menu2"]["btnGrade_6"].gotoAndStop(Timeline.DISABLE);
               if(AppData.lang == AppData.ZH)
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "仙術圖章不足，你還需要" + (5 - Central.main.toolkit.getItemCount("item825")) + "個仙術証書,\n仙術証書可以透過擊敗狩獵屋怪物獲得" + "</font>"));
               }
               else
               {
                  Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "Not enough Sage Stamp ，you need " + (5 - Central.main.toolkit.getItemCount("item825")) + " more Sage Stamp,\nSage Stamp can earn by Challenging Hunting House Boss" + "</font>"));
               }
               _loc1_["menu2"]["btnGrade_6"]["stampTxt"]["txt"].text = Central.main.toolkit.getItemCount("item825") + "/5";
            }
         }
         else
         {
            _loc1_["menu2"]["btnGrade_6"].gotoAndStop(Timeline.ENABLE);
            if(AppData.lang == AppData.ZH)
            {
               Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "80等級以上及考試合格後開放" + "</font>"));
            }
            else
            {
               Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_6"],String("<font size=\'16\'>" + "Open for 80 level above and passed the exam" + "</font>"));
            }
            _loc1_["menu2"]["btnGrade_6"].filters = [this.dimFilter];
         }
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) > 7)
         {
            _loc1_["menu1"]["btnGrade_5"].addEventListener(MouseEvent.CLICK,this.gotoMissionMap);
            _loc1_["menu1"]["btnGrade_5"].addEventListener(MouseEvent.MOUSE_OVER,this.btnOver);
            _loc1_["menu1"]["btnGrade_5"].addEventListener(MouseEvent.MOUSE_OUT,this.btnOut);
            _loc1_["menu1"]["btnGrade_5"].buttonMode = true;
         }
         else
         {
            _loc1_["menu1"]["btnGrade_5"].gotoAndStop(Timeline.DISABLE);
         }
         _loc1_["menu1"]["btnGrade_5"]["txt"].text = AppData.lang == AppData.ZH ? "S 級任務" : "Grade S Mission";
         if(this.curPage <= 1)
         {
            _loc1_["menu2"].visible = false;
            _loc1_["specialQuestIcon"].visible = false;
            _loc1_["specialQuestTabIcon"].visible = true;
         }
         else
         {
            _loc1_["specialQuestIcon"].visible = true;
            _loc1_["specialQuestTabIcon"].visible = true;
         }
         if(Central.main.getMainChar().getLevel() == 1 && this.curPage == 1)
         {
            _loc1_["arrowMc"].visible = false;
            _loc1_["arrowMc1"].visible = true;
         }
         else if(Central.main.getMainChar().getLevel() == 2 && this.curPage == 2)
         {
            _loc1_["arrowMc"].visible = true;
            _loc1_["arrowMc1"].visible = false;
         }
         else
         {
            _loc1_["arrowMc"].visible = false;
            _loc1_["arrowMc1"].visible = false;
         }
         _loc1_["doubleXPMc"].visible = false;
         _loc1_["doubleXPTxt"].visible = false;
         if(Central.main.doubleXPArr.length > 0)
         {
            this.doubleXPTimerEnd.addEventListener(TimerEvent.TIMER,this.eTimer);
            this.doubleXPTimerEnd.start();
         }
         Central.main.showDynamicTooltip(_loc1_["menu1"]["btnGrade_5"],String("<font size=\'16\'>" + (AppData.lang == AppData.ZH ? "完成80級考試後才可" : "Only Ninja Tutor passers can accept this mission") + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["menu1"]["btnGrade_4"],String("<font size=\'16\'>" + Central.main.langLib.get(1533) + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["menu1"]["btnGrade_3"],String("<font size=\'16\'>" + Central.main.langLib.get(1534) + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["menu1"]["btnGrade_2"],String("<font size=\'16\'>" + Central.main.langLib.get(1535) + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_1"],String("<font size=\'16\'>" + Central.main.langLib.get(1536) + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_0"],String("<font size=\'16\'>" + Central.main.langLib.get(1537) + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["menu2"]["btnGrade_special"],String("<font size=\'16\'>" + Central.main.langLib.get(1538) + "</font>"));
         var _loc4_:Array = [];
         if(Central.main.getMainChar().bp_mission_id)
         {
            _loc4_ = Central.main.getMainChar().bp_mission_id;
         }
         else
         {
            _loc4_ = [];
         }
         var _loc5_:Array = Central.main.MISSION_DATA_AA.arr;
         _loc8_ = _loc1_["menu2"]["btnGrade_special"];
         _loc8_["txt"].text = Central.main.langLib.btnTxt(ButtonData.SPECIALEVENTS);
         _loc8_.buttonMode = true;
         _loc8_.gotoAndStop(Timeline.DISABLE);
         _loc8_.addEventListener(MouseEvent.CLICK,this.onGradeLock);
         _loc1_["specialQuestIcon"].gotoAndStop(Timeline.IDLE);
         _loc1_["specialQuestTabIcon"].gotoAndStop(Timeline.IDLE);
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc19_ = _loc5_[_loc6_];
            _loc9_ = Central.main.getMainChar().checkMissionRecord(_loc19_.id);
            if(_loc19_.level <= Central.main.getMainChar().getLevel() && _loc19_.tp == 0)
            {
               if(Boolean(_loc19_.special && _loc19_.vendor) && Boolean(!_loc19_.daily) && !_loc19_.event)
               {
                  if(_loc9_.success == 0)
                  {
                     _loc13_ = _loc19_.requirements;
                     if(_loc13_)
                     {
                        if(_loc13_.quests)
                        {
                           _loc14_ = _loc13_.quests;
                           _loc15_ = true;
                           _loc7_ = 0;
                           while(_loc7_ < _loc14_.length)
                           {
                              if(Central.main.getMainChar().checkMissionRecord(_loc14_[_loc7_]).success <= 0)
                              {
                                 _loc15_ = false;
                              }
                              _loc7_++;
                           }
                           if(_loc15_)
                           {
                              _loc1_["specialQuestIcon"].gotoAndStop(Timeline.SHOW);
                              _loc1_["specialQuestTabIcon"].gotoAndStop(Timeline.SHOW);
                              _loc8_.gotoAndStop(Timeline.ENABLE);
                              MovieClipButton.enableButton(_loc8_);
                              _loc8_.removeEventListener(MouseEvent.CLICK,this.onGradeLock);
                              _loc8_.addEventListener(MouseEvent.CLICK,this.gotoMissionList);
                           }
                        }
                     }
                     else
                     {
                        _loc1_["specialQuestIcon"].gotoAndStop(Timeline.SHOW);
                        _loc1_["specialQuestTabIcon"].gotoAndStop(Timeline.SHOW);
                        _loc8_.gotoAndStop(Timeline.ENABLE);
                        MovieClipButton.enableButton(_loc8_);
                        _loc8_.removeEventListener(MouseEvent.CLICK,this.onGradeLock);
                        _loc8_.addEventListener(MouseEvent.CLICK,this.gotoMissionList);
                     }
                  }
               }
            }
            if(_loc19_.level <= Central.main.getMainChar().getLevel() && _loc19_.tp == 0)
            {
               if(Boolean(_loc19_.special) && Boolean(_loc19_.vendor) && Boolean(_loc19_.daily) && !_loc19_.event)
               {
                  if(_loc9_.success == 0 || Boolean(_loc19_.daily) && Boolean(_loc9_.time < Central.main.currentDate))
                  {
                     _loc13_ = _loc19_.requirements;
                     if(_loc13_)
                     {
                        if(_loc13_.quests)
                        {
                           _loc14_ = _loc13_.quests;
                           _loc15_ = true;
                           _loc7_ = 0;
                           while(_loc7_ < _loc14_.length)
                           {
                              if(Central.main.getMainChar().checkMissionRecord(_loc14_[_loc7_]).success <= 0)
                              {
                                 _loc15_ = false;
                              }
                              _loc7_++;
                           }
                           if(_loc15_)
                           {
                              _loc11_++;
                           }
                        }
                     }
                     else
                     {
                        _loc11_++;
                     }
                  }
               }
               if(Boolean(_loc19_.vendor) && Boolean(_loc19_.special) && Boolean(_loc19_.daily) && Boolean(_loc19_.event))
               {
                  if(_loc9_.success == 0 || Boolean(_loc19_.daily) && Boolean(_loc9_.time < Central.main.currentDate))
                  {
                     _loc13_ = _loc19_.requirements;
                     if(_loc13_)
                     {
                        if(_loc13_.quests)
                        {
                           _loc14_ = _loc13_.quests;
                           _loc15_ = true;
                           _loc7_ = 0;
                           while(_loc7_ < _loc14_.length)
                           {
                              if(Central.main.getMainChar().checkMissionRecord(_loc14_[_loc7_]).success <= 0)
                              {
                                 _loc15_ = false;
                              }
                              _loc7_++;
                           }
                           if(_loc15_)
                           {
                              _loc10_++;
                           }
                        }
                     }
                     else
                     {
                        _loc10_++;
                     }
                  }
               }
            }
            if(_loc19_.level <= Central.main.getMainChar().getLevel() && _loc19_.tp > 0 && _loc4_.indexOf(int(String(_loc19_.id).replace("msn",""))) >= 0)
            {
               if(_loc9_.success == 0 || Boolean(_loc19_.daily) && Boolean(_loc9_.time < Central.main.currentDate))
               {
                  _loc13_ = _loc19_.requirements;
                  if(_loc13_)
                  {
                     if(_loc13_.quests)
                     {
                        _loc14_ = _loc13_.quests;
                        _loc15_ = true;
                        _loc7_ = 0;
                        while(_loc7_ < _loc14_.length)
                        {
                           if(Central.main.getMainChar().checkMissionRecord(_loc14_[_loc7_]).success <= 0)
                           {
                              _loc15_ = false;
                           }
                           _loc7_++;
                        }
                        if(_loc15_)
                        {
                           _loc12_++;
                        }
                     }
                  }
                  else
                  {
                     _loc12_++;
                  }
               }
            }
            _loc6_++;
         }
         var _loc16_:Array = Data.getMissionGradeArr();
         _loc6_ = 0;
         while(_loc6_ < _loc16_.length)
         {
            _loc8_ = _loc1_["menu2"]["btnGrade_" + _loc6_];
            if(_loc6_ == 2 || _loc6_ == 3 || _loc6_ == 4 || _loc6_ == 5)
            {
               _loc8_ = _loc1_["menu1"]["btnGrade_" + _loc6_];
            }
            switch(_loc16_[_loc6_].name)
            {
               case "Grade A":
                  _loc8_["txt"].text = Central.main.langLib.get(458);
                  break;
               case "Grade B":
                  _loc8_["txt"].text = Central.main.langLib.get(459);
                  break;
               case "Grade C":
                  _loc8_["txt"].text = Central.main.langLib.get(460);
                  break;
               case "Grade D":
                  _loc8_["txt"].text = Central.main.langLib.get(461);
                  break;
               case "Grade E":
                  _loc8_["txt"].text = Central.main.langLib.get(462);
            }
            _loc8_.buttonMode = true;
            if(_loc16_[_loc6_].name == "Grade C" && !Central.main.Features.MISSION_GRADE_A)
            {
               _loc8_.gotoAndStop(Timeline.DISABLE);
               _loc8_.addEventListener(MouseEvent.CLICK,this.onGradeLock);
            }
            else if(_loc16_[_loc6_].level <= Central.main.getMainChar().getLevel())
            {
               MovieClipButton.enableButton(_loc8_);
               _loc8_.addEventListener(MouseEvent.CLICK,this.gotoMissionList);
            }
            else
            {
               _loc8_.gotoAndStop(Timeline.DISABLE);
               _loc8_.addEventListener(MouseEvent.CLICK,this.onGradeLock);
            }
            _loc6_++;
         }
         _loc17_ = _loc1_["menu2"]["btnGrade_0"];
         _loc18_ = _loc1_["menu2"]["btnGrade_1"];
         _loc18_.buttonMode = true;
         _loc18_.gotoAndStop(Timeline.DISABLE);
         _loc18_.removeEventListener(MouseEvent.CLICK,this.gotoMissionList);
         _loc18_.addEventListener(MouseEvent.CLICK,this.onGradeLock);
         MovieClipButton.disableButton(_loc18_);
         if(_loc12_ > 0 && Boolean(Central.main.Features.FEATURE_TALENT))
         {
            _loc18_.gotoAndStop(Timeline.ENABLE);
            MovieClipButton.enableButton(_loc18_);
            _loc18_.removeEventListener(MouseEvent.CLICK,this.onGradeLock);
            _loc18_.addEventListener(MouseEvent.CLICK,this.gotoMissionList);
         }
         if(this.frameName)
         {
            _loc17_.buttonMode = true;
            _loc17_.gotoAndStop(Timeline.DISABLE);
            _loc17_.removeEventListener(MouseEvent.CLICK,this.gotoMissionList);
            _loc17_.addEventListener(MouseEvent.CLICK,this.onGradeLock);
            MovieClipButton.disableButton(_loc17_);
            if(_loc10_ > 0)
            {
               _loc17_.gotoAndStop(Timeline.ENABLE);
               MovieClipButton.enableButton(_loc17_);
               _loc17_.removeEventListener(MouseEvent.CLICK,this.onGradeLock);
               _loc17_.addEventListener(MouseEvent.CLICK,this.gotoMissionList);
            }
            _loc17_.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            this.frameName = null;
         }
         else
         {
            _loc17_.buttonMode = true;
            _loc17_.gotoAndStop(Timeline.DISABLE);
            _loc17_.removeEventListener(MouseEvent.CLICK,this.gotoMissionList);
            _loc17_.addEventListener(MouseEvent.CLICK,this.onGradeLock);
            MovieClipButton.disableButton(_loc17_);
            if(_loc11_ > 0)
            {
               _loc17_.gotoAndStop(Timeline.ENABLE);
               MovieClipButton.enableButton(_loc17_);
               _loc17_.removeEventListener(MouseEvent.CLICK,this.onGradeLock);
               _loc17_.addEventListener(MouseEvent.CLICK,this.gotoMissionList);
            }
         }
      }
      
      private function eTimer(param1:TimerEvent) : void
      {
         var _loc3_:int = 0;
         var _loc2_:MovieClip = this["missionPanel"];
         if(Central.main.isDoubleXP() > 0)
         {
            _loc2_["doubleXPMc"].visible = true;
            _loc2_["doubleXPTxt"].visible = true;
            _loc3_ = 0;
            while(_loc3_ < 3)
            {
               _loc2_["doubleXPTxt"]["doubleTime_" + _loc3_].text = this.showTime(Central.main.isDoubleXP());
               _loc3_++;
            }
         }
         else if(Central.main.isDoubleXP() < 0)
         {
            _loc2_["doubleXPMc"].visible = false;
            _loc2_["doubleXPTxt"].visible = false;
         }
      }
      
      private function showTime(param1:int) : String
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = "";
         _loc2_ = Central.main.isDoubleXP() / 3600;
         _loc3_ = (Central.main.isDoubleXP() - _loc2_ * 3600) / 60;
         _loc4_ = Central.main.isDoubleXP() - _loc2_ * 3600 - _loc3_ * 60;
         if(_loc2_ < 10)
         {
            _loc5_ = "0" + String(_loc2_) + ":";
         }
         else
         {
            _loc5_ = String(_loc2_) + ":";
         }
         if(_loc3_ < 10)
         {
            _loc5_ = _loc5_ + "0" + String(_loc3_) + ":";
         }
         else
         {
            _loc5_ = _loc5_ + String(_loc3_) + ":";
         }
         if(_loc4_ < 10)
         {
            _loc5_ = _loc5_ + "0" + String(_loc4_);
         }
         else
         {
            _loc5_ += String(_loc4_);
         }
         return _loc5_;
      }
      
      public function onGradeLock(param1:MouseEvent) : void
      {
         switch(this.btnName)
         {
            case "btnGrade_special":
               Central.main.showInfo(Central.main.langLib.get(812));
               break;
            case "btnGrade_0":
               Central.main.showInfo(Central.main.langLib.get(1686));
               break;
            case "btnGrade_1":
               Central.main.showInfo(Central.main.langLib.get(813));
               break;
            default:
               Central.main.showInfo(Central.main.langLib.get(187));
         }
      }
      
      public function initList(param1:MovieClip) : void
      {
         param1["rollMC"].gotoAndPlay(this.missionColor);
      }
      
      private function changePageList(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["missionPanel"];
         var _loc3_:int = 2;
         switch(param1.currentTarget.name)
         {
            case "other":
               ++this.curPage;
               this.onGradeList();
               if(this.curPage >= _loc3_)
               {
                  this.curPage = 2;
               }
               _loc2_["menu2"].visible = true;
               _loc2_["menu1"].visible = false;
               break;
            case "story":
               --this.curPage;
               this.onGradeList();
               if(this.curPage == 1)
               {
               }
               this.curPage = 1;
               _loc2_["menu2"].visible = false;
               _loc2_["menu1"].visible = true;
               break;
            case "btnEightyNextPage":
               ++this.curPage;
               if(this.curPage == this.maxMissionPage)
               {
                  _loc2_["btnEightyNextPage"].visible = false;
               }
               _loc2_["btnEightyPrevPage"].visible = true;
               Central.main.showAmfLoading();
               Central.main.amfClient.service("SLevelMission.getChapterStatus",[Account.getAccountSessionKey()],this.updateEightyMissionList);
               break;
            case "btnEightyPrevPage":
               --this.curPage;
               if(this.curPage == 1)
               {
                  _loc2_["btnEightyPrevPage"].visible = false;
               }
               _loc2_["btnEightyNextPage"].visible = true;
               Central.main.showAmfLoading();
               Central.main.amfClient.service("SLevelMission.getChapterStatus",[Account.getAccountSessionKey()],this.updateEightyMissionList);
         }
      }
      
      private function updateEightyMissionList(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            trace("mission page " + this.curPage);
         }
      }
      
      private function gotoMissionMap(param1:MouseEvent) : void
      {
         trace(param1.currentTarget.name);
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("Panel_80level_mission_map");
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SLevelMission.getChapterStatus",[Account.getAccountSessionKey()],this.updateEightyMissionList);
      }
      
      private function gotoEightyLevelMission(param1:MouseEvent) : void
      {
         trace("grade S");
         var _loc2_:MovieClip = this["missionPanel"];
         this.curPage = 1;
         _loc2_.gotoAndPlay(Timeline.MISSION);
         _loc2_["btnExit"].addEventListener(MouseEvent.CLICK,this.hide);
         _loc2_["backBtn"].addEventListener(MouseEvent.CLICK,this.gotoGradeList);
         _loc2_["btnEightyNextPage"].addEventListener(MouseEvent.CLICK,this.changePageList);
         _loc2_["btnEightyPrevPage"].addEventListener(MouseEvent.CLICK,this.changePageList);
         _loc2_["btnEightyPrevPage"].visible = false;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SLevelMission.getChapterStatus",[Account.getAccountSessionKey()],this.updateEightyMissionList);
         if(this.maxMissionPage == 1)
         {
            _loc2_["btnEightyNextPage"].visible = false;
            _loc2_["btnEightyPrevPage"].visible = false;
         }
      }
      
      public function onMissionList() : void
      {
         this.stop();
         this["missionPanel"]["btnExit"].addEventListener(MouseEvent.CLICK,this.hide);
         this.curPage = 1;
         this.updateMissionList();
         this["missionPanel"]["txt_misssionselect"].text = "";
         switch(this.missionColor)
         {
            case "yellow":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(458);
               break;
            case "orange":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(459);
               break;
            case "blue":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(460);
               break;
            case "green":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(461);
               break;
            case "purple":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(462);
               break;
            case "red":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.btnTxt(ButtonData.SPECIALEVENTS);
               break;
            case "pink":
               this["missionPanel"]["txt_misssionselect"].text = AppData.lang == AppData.ZH ? "仙人修行" : (AppData.lang == AppData.EN ? "SS Training" : "Entrenamiento SS");
               break;
            default:
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.titleTxt(TitleData.MISSIONSELECT);
         }
      }
      
      public function onDetail() : void
      {
         var _loc1_:* = Central.main.getMainChar();
         var _loc2_:MovieClip = this["missionPanel"]["detailMc"];
         this["missionPanel"]["txt_misssionselect"].text = "";
         switch(this.missionColor)
         {
            case "yellow":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(458);
               break;
            case "orange":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(459);
               break;
            case "blue":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(460);
               break;
            case "green":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(461);
               break;
            case "purple":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.get(462);
               break;
            case "red":
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.btnTxt(ButtonData.SPECIALEVENTS);
               break;
            case "pink":
               this["missionPanel"]["txt_misssionselect"].text = AppData.lang == AppData.ZH ? "仙人修行" : "SS Training";
               break;
            default:
               this["missionPanel"]["txt_misssionselect"].text = Central.main.langLib.titleTxt(TitleData.MISSIONSELECT);
         }
         _loc2_["levelTxt"].text = this.selectedMission.level;
         _loc2_["nameTxt"].text = this.selectedMission.name;
         _loc2_["goldTxt"].text = this.selectedMission.gold;
         if(Central.main.Features.FEATURE_DOUBLE_GOLD)
         {
            _loc2_["goldTxt"].text = int(_loc2_["goldTxt"].text) * 2;
         }
         if(_loc1_.getData(DBCharacterData.RANK) >= RankData.CHUNIN)
         {
            _loc2_["xpTxt"].text = String(Formula.calcXpPenalty(_loc1_.getLevel() - int(this.selectedMission.level),this.selectedMission.xp));
         }
         else
         {
            _loc2_["xpTxt"].text = this.selectedMission.xp;
         }
         _loc2_["doubleXPMc"].visible = false;
         if(Data.GRADE_A_MISSION_ARR.indexOf(this.selectedMission.id) >= 0 || Data.GRADE_B_MISSION_ARR.indexOf(this.selectedMission.id) >= 0 || Data.GRADE_C_MISSION_ARR.indexOf(this.selectedMission.id) >= 0)
         {
            if(Central.main.isDoubleXP() > 0)
            {
               _loc2_["doubleXPMc"].visible = true;
            }
            else if(Central.main.isDoubleXP() < 0)
            {
               _loc2_["doubleXPMc"].visible = false;
            }
         }
         if(Central.main.Features.FEATURE_DOUBLE_XP)
         {
            switch(this.selectedMission.id)
            {
               case "msn0":
               case "msn46":
               case "msn54":
               case "msn105":
               case "msn106":
               case "msn107":
                  break;
               default:
                  _loc2_["xpTxt"].text = int(_loc2_["xpTxt"].text) * 2;
            }
         }
         if(this.selectedMission.tp == 0)
         {
            _loc2_["tpTxt"].text = "-";
         }
         else if(this.selectedMission.tp > 0)
         {
            _loc2_["tpTxt"].text = this.selectedMission.tp;
         }
         if(this.selectedMission.sp == 0)
         {
            _loc2_["sp"].visible = false;
         }
         else
         {
            _loc2_["tp"].visible = false;
            _loc2_["tpTxt"].text = this.selectedMission.sp;
         }
         _loc2_["descriptionTxt"].text = this.selectedMission.description;
         var _loc3_:Object = Central.main.getMainChar().getInventory(InventoryData.TYPE_MISSION);
         if(_loc3_[this.selectedMission.id] != null)
         {
            _loc2_["successTxt"].text = _loc3_[this.selectedMission.id].success;
         }
         else
         {
            _loc2_["successTxt"].text = "0";
         }
         Central.main.initButton(_loc2_["btnAccept"],this.acceptMission,null);
         _loc2_["btnBack"].addEventListener(MouseEvent.CLICK,this.backToMissionList);
         _loc2_["lbl_xp_detail"].text = Central.main.langLib.titleTxt(TitleData.XP) + ":";
         _loc2_["lbl_completed_detail"].text = Central.main.langLib.titleTxt(TitleData.COMPLETED) + ":";
      }
      
      private function onUpgrade() : void
      {
         this["btnBack"].addEventListener(MouseEvent.CLICK,this.gotoDetail);
         this["txt_upgrade"].text = Central.main.langLib.get(188);
      }
      
      private function updateMissionList() : void
      {
         var _loc2_:uint = 0;
         var _loc4_:uint = 0;
         var _loc7_:MovieClip = null;
         this.clearMissionList();
         var _loc1_:* = Central.main.getMainChar();
         var _loc3_:uint = 1;
         var _loc5_:Array = this.selectedMissionData;
         var _loc6_:uint = _loc5_.length;
         this.totalPage = Math.ceil(_loc6_ / this.MISSION_LIST_NUMBER);
         _loc4_ = this.curPage * this.MISSION_LIST_NUMBER;
         if(_loc6_ < _loc4_)
         {
            _loc4_ = _loc6_;
         }
         _loc2_ = (this.curPage - 1) * this.MISSION_LIST_NUMBER;
         while(_loc2_ < _loc4_)
         {
            _loc7_ = this["missionPanel"]["missionListMc"]["btnMission_" + _loc3_];
            _loc7_.mission = _loc5_[_loc2_];
            _loc7_["nameTxt"].text = _loc7_.mission.name;
            _loc7_["doubleXPMc"].visible = false;
            if(Data.GRADE_A_MISSION_ARR.indexOf(_loc5_[_loc2_].id) >= 0 || Data.GRADE_B_MISSION_ARR.indexOf(_loc5_[_loc2_].id) >= 0 || Data.GRADE_C_MISSION_ARR.indexOf(_loc5_[_loc2_].id) >= 0)
            {
               if(Central.main.isDoubleXP() > 0)
               {
                  _loc7_["doubleXPMc"].visible = true;
               }
               else if(Central.main.isDoubleXP() < 0)
               {
                  _loc7_["doubleXPMc"].visible = false;
               }
            }
            _loc7_["levelTxt"].text = _loc7_.mission.level;
            _loc7_["goldTxt"].text = _loc7_.mission.gold;
            if(Central.main.Features.FEATURE_DOUBLE_GOLD)
            {
               _loc7_["goldTxt"].text = int(_loc7_["goldTxt"].text) * 2;
            }
            if(_loc1_.getData(DBCharacterData.RANK) >= RankData.CHUNIN)
            {
               _loc7_["xpTxt"].text = String(Formula.calcXpPenalty(_loc1_.getLevel() - int(_loc7_.mission.level),int(_loc7_.mission.xp)));
            }
            else
            {
               _loc7_["xpTxt"].text = _loc7_.mission.xp;
            }
            if(Central.main.Features.FEATURE_DOUBLE_XP)
            {
               switch(_loc7_.mission.id)
               {
                  case "msn0":
                  case "msn46":
                  case "msn54":
                  case "msn105":
                  case "msn106":
                  case "msn107":
                     break;
                  default:
                     _loc7_["xpTxt"].text = int(_loc7_["xpTxt"].text) * 2;
               }
            }
            if(_loc7_.mission.tp == 0)
            {
               _loc7_["tpTxt"].text = "-";
            }
            else if(_loc7_.mission.tp > 0)
            {
               _loc7_["tpTxt"].text = _loc7_.mission.tp;
            }
            if(_loc7_.mission.sp == 0)
            {
               _loc7_["sp"].visible = false;
            }
            else
            {
               _loc7_["tp"].visible = false;
               _loc7_["tpTxt"].text = _loc7_.mission.sp;
            }
            if(Central.main.getMainChar().getLevel() >= _loc7_.mission.level)
            {
               if(_loc7_.mission.premium)
               {
                  _loc7_["lockMc"].gotoAndStop(3);
                  if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                  {
                     MovieClipButton.enableButton(_loc7_);
                     _loc7_.gotoAndStop(Timeline.ENABLE);
                     _loc7_.addEventListener(MouseEvent.CLICK,this.selectMission);
                  }
                  else
                  {
                     _loc7_.gotoAndStop(Timeline.DISABLE);
                  }
               }
               else
               {
                  MovieClipButton.enableButton(_loc7_);
                  _loc7_.gotoAndStop(Timeline.ENABLE);
                  _loc7_["lockMc"].gotoAndStop(1);
                  _loc7_.addEventListener(MouseEvent.CLICK,this.selectMission);
               }
            }
            else
            {
               _loc7_["lockMc"].gotoAndStop(2);
               _loc7_.gotoAndStop(Timeline.DISABLE);
            }
            _loc7_.visible = true;
            _loc3_++;
            _loc2_++;
         }
         this["missionPanel"]["missionListMc"]["backBtn"].addEventListener(MouseEvent.CLICK,this.gotoGradeList);
         this["missionPanel"]["missionListMc"]["pageTxt"].text = this.curPage + " / " + this.totalPage;
         this["missionPanel"]["missionListMc"]["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["missionPanel"]["missionListMc"]["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function clearMissionList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         _loc1_ = 1;
         while(_loc1_ <= this.MISSION_LIST_NUMBER)
         {
            _loc2_ = this["missionPanel"]["missionListMc"]["btnMission_" + _loc1_];
            _loc2_.visible = false;
            _loc2_["nameTxt"].text = "";
            _loc2_["levelTxt"].text = "";
            _loc2_["goldTxt"].text = "";
            _loc2_["xpTxt"].text = "";
            _loc2_["tpTxt"].text = "";
            MovieClipButton.disableButton(_loc2_);
            if(_loc2_.hasEventListener(MouseEvent.CLICK))
            {
               _loc2_.removeEventListener(MouseEvent.CLICK,this.selectMission);
            }
            _loc1_++;
         }
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               --this.curPage;
               if(this.curPage < 1)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateMissionList();
      }
      
      private function selectMission(param1:MouseEvent) : void
      {
         this.selectedMission = param1.currentTarget.mission;
         trace(GF.printObject(this.selectedMission));
         if(this.EXAM_CHUNIN_ARR.indexOf(this.selectedMission.id) >= 0)
         {
            this.hide();
            Central.panel.getInstance().show("chuninPanel_exam");
            return;
         }
         if(this.EXAM_JOUNIN_ARR.indexOf(this.selectedMission.id) >= 0)
         {
            this.hide();
            Central.panel.getInstance().show("jouninPanel_exam");
            return;
         }
         this.gotoDetail();
      }
      
      private function acceptMission(param1:MouseEvent) : void
      {
         if(this.selectedMission.id == "msn135" || this.selectedMission.id == "msn136")
         {
            if(!(Boolean(Central.main.getPartyNpc()) && Boolean(Central.main.getPartyNpc().length > 0) || Central.main.partyMembers.length > 0))
            {
               Central.main.showConfirmation(Central.main.langLib.get(1583),this.gotoRecruitFriend,this.acceptMissionAgain);
               return;
            }
            Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
         }
         this.hide();
         Central.main.stopMusic();
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
      }
      
      private function startMission(param1:Object) : void
      {
         Central.mission.setMission(this.selectedMission.id,param1["swf/mission/" + this.selectedMission.swfName + ".swf"]);
         Central.mission.start();
         this.doubleXPTimerEnd.stop();
      }
      
      private function gotoRecruitFriend() : void
      {
         this.hide();
         Central.main.tracking.trackBuildingSelect("RecruitFriend");
         if(Central.main.Features.PANEL_RECRUIT_FRIEND_1)
         {
            Central.panel.getInstance().show("recruit_friends");
         }
         else if(Central.main.Features.PANEL_RECRUIT_FRIEND_2)
         {
            Central.panel.getInstance().show("recruit_friends_2");
         }
      }
      
      private function acceptMissionAgain() : void
      {
         this.hide();
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
      }
      
      private function getSagaMissionStatus() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SSTraining.getMissionStatus",[Account.getAccountSessionKey()],this.sageMissionResponse);
      }
      
      private function sageMissionResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         this.SsMission = [];
         if(Central.main.validateAmfResponse(param1))
         {
            this.SsMissionStatus = param1.result.status;
            if(this.SsMissionStatus == 0)
            {
               _loc2_ = 0;
               while(_loc2_ < param1.result.mission.length)
               {
                  if(param1.result.mission[_loc2_].status == 0)
                  {
                     this.SsMission.push(param1.result.mission[_loc2_].id);
                  }
                  _loc2_++;
               }
            }
            Central.main.hideAmfLoading();
         }
      }
      
      private function buySsMission(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         Central.main.showConfirmation(AppData.lang == AppData.ZH ? "你要使用5個仙術証書開啟仙人修練任務嗎?" : "Are you sure to use 5 Sage Stamp to open the SS Training?",this.buySsMissionConfirm,function():*
         {
         });
      }
      
      private function buySsMissionConfirm() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SSTraining.refreshMission",[Account.getAccountSessionKey()],this.buySsMissionResponse);
      }
      
      private function buySsMissionResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.SsMissionStatus = 0;
            _loc2_ = 0;
            while(_loc2_ < param1.result.mission.length)
            {
               this.SsMission.push(param1.result.mission[_loc2_].id);
               _loc2_++;
            }
            this.onGradeList();
         }
         Central.main.hideAmfLoading();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.stop();
         this.onShow(this);
      }
   }
}

