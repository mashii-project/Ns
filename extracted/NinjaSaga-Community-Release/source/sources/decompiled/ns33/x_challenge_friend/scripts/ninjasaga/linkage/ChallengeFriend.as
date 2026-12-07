package ninjasaga.linkage
{
   import com.adobe.utils.StringUtil;
   import com.utils.CreateFilter;
   import com.utils.LoadPhoto;
   import de.polygonal.ds.HashMap;
   import fl.containers.ScrollPane;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.dbclass.DBCharacter;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class ChallengeFriend extends MovieClip
   {
      
      public var lbl_challengefriends_title:TextField;
      
      public var friendListPanel:ScrollPane;
      
      public var noFriendTxt:TextField;
      
      public var btnPrevPage:SimpleButton;
      
      public var maskMc:MovieClip;
      
      public var searchTxt:TextField;
      
      public var btnNextPage:SimpleButton;
      
      public var totalTxt:TextField;
      
      public var searchLabel:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var clear_btn:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var appFriends:HashMap = new HashMap();
      
      private var appUserOnly:Boolean = false;
      
      private var searchText:String;
      
      private var dataCount:int = 0;
      
      private var peopleOfEachPage:int = 500;
      
      private var recruitedFriend:Array = new Array();
      
      private var targetName:String;
      
      public function ChallengeFriend()
      {
         super();
         addFrameScript(0,frame1,4,frame5);
         recruitedFriend = Central.main.partyMembers;
         Central.main.battleFlowLog.battles = [];
         Central.main.battleFlowLogenemy = [];
      }
      
      public function show() : void
      {
         Central.main.battleFlowLog.battles = [];
         this.gotoAndStop(Timeline.SHOW);
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function onShow() : void
      {
         this["maskMc"].visible = false;
         this["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         this["lbl_challengefriends_title"].text = Central.main.langLib.titleTxt(TitleData.CHALLENGEFRIENDS);
         this["searchLabel"].text = Central.main.langLib.btnTxt(ButtonData.SEARCH);
         this["searchTxt"].visible = true;
         Central.main.initButton(this["clear_btn"],this.clearNameSearch,ButtonData.CLEAR);
         this["searchTxt"].addEventListener(Event.CHANGE,this.searchByName);
         Central.main.battleFlowLog.battles = [];
         Central.main.showAmfLoading();
         switch(AppData.type)
         {
            case AppData.FB:
               Central.main.getAppFBFriends(this.gotAppFriends);
               break;
            case AppData.OK:
               Central.sns.okConnector.conn.getFriends(this.gotAppFriends);
               break;
            case AppData.MP:
               Central.sns.mpConnector.conn.getFriends(this.gotAppFriends);
               break;
            case AppData.RR:
               Central.main.hideAmfLoading();
               this.appFriends = Central.sns.friendListHash;
               this.selectFriendType();
               break;
            default:
               Central.sns.getFriendList(this.gotAppFriends);
         }
      }
      
      private function clearNameSearch(evt:MouseEvent) : void
      {
         this["searchTxt"].text = "";
         this.targetName = null;
         this.updateFriendList(this.appFriends.toArray());
      }
      
      private function searchByName(evt:Event) : void
      {
         this.targetName = StringUtil.trim(this["searchTxt"].text).toUpperCase();
         this.updateFriendList(this.appFriends.toArray());
      }
      
      private function selectFriendType(evt:MouseEvent = null) : void
      {
         var chars:Array = null;
         var i:uint = 0;
         var fbFd:Array = null;
         var btnName:String = null;
         var friendCharCache:HashMap = null;
         var friendCounter:uint = 0;
         if(evt == null)
         {
            btnName = "nsPlayers";
         }
         else
         {
            btnName = evt.currentTarget.name as String;
         }
         switch(btnName)
         {
            case "nsPlayers":
               this.appUserOnly = true;
               fbFd = this.appFriends.toArray();
               friendCharCache = Central.panel.getInstance().challengeCharCache;
               for(i = 0; i < fbFd.length; i++)
               {
                  if(friendCharCache.containsKey(fbFd[i].uid))
                  {
                     chars = friendCharCache.find(fbFd[i].uid);
                     friendCounter += chars.length;
                  }
                  else
                  {
                     friendCounter++;
                  }
               }
               this["totalTxt"].text = Central.main.langLib.titleTxt(TitleData.TOTAL) + ": " + (friendCounter - recruitedFriend.length);
               this.refreshPaging(friendCounter);
               this.dataCount = 0;
         }
         if(appUserOnly)
         {
            this.updateFriendList(this.appFriends.toArray());
         }
      }
      
      private function gotAppFriends(friends:Array) : void
      {
         var i:uint = 0;
         var uidStr:String = null;
         var friendCharacterData:HashMap = null;
         if(friends)
         {
            if(friends.length == 0)
            {
               Central.main.hideAmfLoading();
               Central.main.showOk(Central.main.langLib.get(41),this.hide);
               return;
            }
            this.appFriends = new HashMap();
            friendCharacterData = Central.panel.getInstance().challengeCharCache;
            for(i = 0; i < friends.length; i++)
            {
               this.appFriends.insert(friends[i].uid,friends[i]);
               if(!friendCharacterData.containsKey(String(friends[i].uid)))
               {
                  if(uidStr == null)
                  {
                     uidStr = "\'" + friends[i].uid + "\'";
                  }
                  else
                  {
                     uidStr += ",\'" + friends[i].uid + "\'";
                  }
               }
            }
            if(uidStr == null)
            {
               this.selectFriendType();
               Central.main.hideAmfLoading();
            }
            else
            {
               Central.main.amfClient.service("FacebookService.getChallengeRecord",[Account.getAccountSessionKey(),uidStr],this.gotAppFriendData);
            }
         }
         else
         {
            Central.main.onError();
         }
      }
      
      public function gotAppFriendData(result:Object) : void
      {
         var i:uint = 0;
         var k:uint = 0;
         var uid:String = null;
         var charArr:Array = null;
         if(String(result.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(result.error));
            return;
         }
         var chars:Array = result.result as Array;
         var friendCounter:int = 0;
         var appFriendsKeys:Array = this.appFriends.getKeySet();
         var characterCache:HashMap = new HashMap();
         for(i = 0; i < appFriendsKeys.length; i++)
         {
            uid = String(appFriendsKeys[i]);
            charArr = [];
            for(k = 0; k < chars.length; k++)
            {
               if(String(chars[k].source_id) == uid)
               {
                  charArr.push(chars[k]);
                  friendCounter++;
               }
            }
            characterCache.insert(uid,charArr);
         }
         Central.panel.getInstance().addChallengeCharCache(characterCache);
         this.selectFriendType();
         Central.main.hideAmfLoading();
      }
      
      private function updateFriendList(friends:Array) : void
      {
         var i:uint = 0;
         var j:uint = 0;
         var mc:MovieClip = null;
         var chars:Array = null;
         var charExist:Boolean = false;
         var kIndex:uint = 0;
         var challengedCharacters:Array = null;
         var seq:uint = 0;
         var currentRow:int = 0;
         var holderMc:MovieClip = new MovieClip();
         var friendCounter:int = 0;
         var isRecruited:Boolean = false;
         var friendCharCache:HashMap = Central.panel.getInstance().challengeCharCache;
         if(Account.getAccountType() == Account.PREMIUM)
         {
            Central.main.provision();
         }
         friends.sortOn("name");
         if(this.appUserOnly)
         {
            if(friends.length == 0)
            {
               this["noFriendTxt"].text = Central.main.langLib.get(61);
            }
            else
            {
               for(i = uint(dataCount); i < friends.length; i++)
               {
                  if(friends[i] == null)
                  {
                     break;
                  }
                  charExist = false;
                  if(friendCharCache.containsKey(friends[i].uid))
                  {
                     if(friendCharCache.find(String(friends[i].uid)).length > 0)
                     {
                        charExist = true;
                     }
                  }
                  if(charExist)
                  {
                     chars = friendCharCache.find(friends[i].uid);
                     for(j = 0; j < chars.length; j++)
                     {
                        isRecruited = false;
                        if(this.targetName != null)
                        {
                           if(this.targetName.length > 0 && friends[i].name.toUpperCase().match(this.targetName) == null)
                           {
                              continue;
                           }
                        }
                        for(kIndex = 0; kIndex < recruitedFriend.length; kIndex++)
                        {
                           if(recruitedFriend[kIndex].getData("character_id") == chars[j].character_id)
                           {
                              isRecruited = true;
                              break;
                           }
                        }
                        if(!isRecruited)
                        {
                           mc = new sampleFriend();
                           mc.gotoAndStop("init");
                           if(friends[i].pic_square == "" || !friends[i].pic_square)
                           {
                              mc["photo"].addChild(new DummyPhoto_Monkigame());
                           }
                           else
                           {
                              LoadPhoto.getInstance().load(friends[i].pic_square,mc["photo"]);
                           }
                           mc["friendNameTxt"].text = friends[i].name;
                           mc.y = currentRow * 100 + 10;
                           mc.x = seq % 7 * 115;
                           if(seq % 7 == 6)
                           {
                              currentRow++;
                           }
                           seq++;
                           if(chars[j].character_id > 0)
                           {
                              mc.charId = chars[j].character_id;
                           }
                           mc.fbData = friends[i];
                           challengedCharacters = Central.panel.getInstance().challengedCharacters;
                           mc["borderMC"].filters = null;
                           mc["photo"].filters = null;
                           mc["levelTxt"].filters = null;
                           mc["restTxt"].visible = false;
                           mc["removeBtn"].visible = false;
                           mc["lockMC"].visible = false;
                           if((chars[j].server_time <= int(chars[j].challenge_last_time) + 60 * 60 * 24 || challengedCharacters.indexOf(int(chars[j].character_id)) >= 0) && Account.getAccountType() == Account.FREE)
                           {
                              mc.addEventListener(MouseEvent.CLICK,this.challengeCooldown);
                              mc.buttonMode = false;
                              mc.alpha = 0.5;
                              mc["levelTxt"]["txt"].text = chars[j].character_level;
                              mc["restTxt"].visible = true;
                              mc["restTxt"].text = Central.main.langLib.get(34);
                              mc["borderMC"].filters = [dimFilter];
                              mc["photo"].filters = [dimFilter];
                           }
                           else
                           {
                              mc.addEventListener(MouseEvent.CLICK,this.challenge);
                              mc.buttonMode = true;
                              mc.alpha = 1;
                              mc["levelTxt"]["txt"].text = chars[j].character_level;
                           }
                           holderMc.addChild(mc);
                           if(++friendCounter > peopleOfEachPage)
                           {
                              break;
                           }
                        }
                     }
                  }
               }
            }
         }
         this["friendListPanel"].source = holderMc;
         this["friendListPanel"].update();
         this["friendListPanel"].refreshPane();
      }
      
      private function challenge(evt:MouseEvent) : void
      {
         var _dbChar:DBCharacter = null;
         Central.main.showAmfLoading();
         Central.main.battleFlowLog.battles = [];
         Central.main.challengeFriendUID = String(evt.currentTarget.fbData.uid);
         Central.sns.challengeFriendName = evt.currentTarget["friendNameTxt"].text;
         var charId:int = int(evt.currentTarget.charId);
         if(evt.currentTarget.charId)
         {
            Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),charId],this.gotCharacterProfile);
         }
         else
         {
            _dbChar = new DBCharacter();
            _dbChar.character_name = evt.currentTarget["friendNameTxt"].text;
            _dbChar[DBCharacterData.GENDER] = evt.currentTarget.fbData.sex == "female" ? 1 : 0;
            _dbChar[DBCharacterData.FACE] = Data.DEFAULT_FACE + "_" + _dbChar[DBCharacterData.GENDER];
            _dbChar[DBCharacterData.HAIR] = Data.DEFAULT_HAIR + "_" + _dbChar[DBCharacterData.GENDER];
            this.gotCharacterProfile({
               "status":AMFData.STATUS_SUCCESS,
               "result":_dbChar
            });
         }
      }
      
      private function gotCharacterProfile(result:Object) : void
      {
         if(String(result.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(result.error));
            return;
         }
         Central.main.battleFlowLog.battles = [];
         Central.main.hideAmfLoading();
         this.hide();
         Central.main.stopMusic();
         var dbChar:DBCharacter = Central.main.dataParser.parseRawCharacter(result.result,true);
         var petData:Object = result.pet_data as Object;
         var obj:Object = {};
         obj.dbChar = dbChar;
         obj.petData = petData;
         Central.main.initChallenge([obj]);
      }
      
      private function nextPage(evt:MouseEvent) : void
      {
         var friends:Array = null;
         if(this.appUserOnly)
         {
            friends = this.appFriends.toArray();
         }
         if(dataCount + peopleOfEachPage < friends.toArray().length)
         {
            dataCount += peopleOfEachPage;
         }
         this.updateFriendList(friends);
      }
      
      private function previousPage(evt:MouseEvent) : void
      {
         var friends:Array = null;
         if(this.appUserOnly)
         {
            friends = this.appFriends.toArray();
         }
         dataCount -= peopleOfEachPage;
         if(dataCount < 0)
         {
            dataCount = 0;
         }
         this.updateFriendList(friends);
      }
      
      private function refreshPaging(friendCounter:int) : *
      {
         if(friendCounter >= peopleOfEachPage)
         {
            this["btnNextPage"].visible = true;
            this["btnPrevPage"].visible = true;
            this["btnNextPage"].addEventListener(MouseEvent.CLICK,this.nextPage);
            this["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.previousPage);
         }
         else
         {
            this["btnNextPage"].removeEventListener(MouseEvent.CLICK,this.nextPage);
            this["btnPrevPage"].removeEventListener(MouseEvent.CLICK,this.previousPage);
            this["btnNextPage"].visible = false;
            this["btnPrevPage"].visible = false;
         }
      }
      
      private function challengeCooldown(evt:MouseEvent) : void
      {
         Central.main.showInfo(Central.main.langLib.get(62));
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame5() : *
      {
         stop();
         this.onShow();
      }
   }
}

