package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.*;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Point;
   import flash.media.Sound;
   import gs.TweenLite;
   import gs.TweenMax;
   import gs.easing.*;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.TitleData;
   
   [SWF(width="480", height="320", backgroundColor="#ffffff", frameRate="24")]
   public class MissionResult extends MovieClip
   {
      
      public var skin_1:MovieClip;
      
      public var skin_2:MovieClip;
      
      public var skin_1_reward:MovieClip;
      
      public var skin_0_reward:MovieClip;
      
      public var skin_0:MovieClip;
      
      private var MissionResultList:Array;
      
      private var callBack:Function;
      
      private var missionData:Object;
      
      private var effectData:Object;
      
      private var rewardList:Array;
      
      private var isComplete:Boolean;
      
      private var isLevelUp:Boolean = false;
      
      private var isListening:Boolean = false;
      
      private var rewardGetList:Array = [];
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var inUseSkin:MovieClip;
      
      private var rewardGraphicList:Array = [];
      
      private var countSFX:Sound;
      
      private var introSFX:Sound;
      
      private var bonusSFX:Sound;
      
      private var knifeSFX:Sound;
      
      private var okamiSFX:Sound;
      
      private var attentionSFX:Sound;
      
      private var throwSFX:Sound;
      
      private var shareTailBoss:Boolean = false;
      
      private var Anni3ShareItem:String = "";
      
      private var eventShareItem:String = "";
      
      private var eventId:int = -1;
      
      private var eventBattleReward:Array = [["pet104","pet105","pet106","pet107","pet108","item775","item776","item777","item778","item779","item780","item781","item782","item783","item784","item785","item786","item787","item788","item789","item790","item791","item792","item793","item794","item795","item796","item797","item798","item799","item800","item801","item802","item803","item804","item805","item806","item807","item808","item809"]];
      
      private var eventWallfeed:Array = ["wf_119"];
      
      private var eventWallfeedSnsData:Array = [SNSData.FEED_28];
      
      private var showShare:Boolean = false;
      
      public function MissionResult()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,12,this.frame13,16,this.frame17,28,this.frame29,30,this.frame31,58,this.frame59,65,this.frame66);
      }
      
      public function init(param1:Boolean, param2:Boolean, param3:*, param4:*, param5:Array, param6:Array, param7:Function) : void
      {
         var _loc10_:int = 0;
         this.callBack = param7;
         this.isComplete = param1;
         this.effectData = param4;
         this.missionData = param3;
         this.rewardGraphicList = [];
         this.rewardGetList = param6;
         this.rewardList = param5;
         this.shareTailBoss = false;
         if(this.rewardList.indexOf("item637") >= 0)
         {
            this.Anni3ShareItem = "item637";
         }
         else if(this.rewardList.indexOf("item638") >= 0)
         {
            this.Anni3ShareItem = "item638";
         }
         else if(this.rewardList.indexOf("item639") >= 0)
         {
            this.Anni3ShareItem = "item639";
         }
         else if(this.rewardList.indexOf("item640") >= 0)
         {
            this.Anni3ShareItem = "item640";
         }
         else
         {
            this.Anni3ShareItem = "";
         }
         var _loc8_:* = false;
         this.eventId = -1;
         var _loc9_:int = 0;
         while(_loc9_ < this.eventBattleReward.length)
         {
            _loc10_ = 0;
            while(_loc10_ < this.eventBattleReward[_loc9_].length)
            {
               if(this.rewardList.indexOf(this.eventBattleReward[_loc9_][_loc10_]) >= 0)
               {
                  _loc8_ = true;
                  break;
               }
               _loc10_++;
            }
            if(_loc8_)
            {
               this.eventId = _loc9_;
               break;
            }
            _loc9_++;
         }
         if(_loc8_)
         {
            this.eventShareItem = this.eventWallfeed[this.eventId];
         }
         else
         {
            this.eventShareItem = "";
         }
         this.showShare = false;
         Central.main.langLib.titleTxt(TitleData.MISSIONSUCCESS);
         gotoAndStop("standby");
         this.isListening = true;
         if(param2)
         {
            this.Show(param5);
         }
      }
      
      public function Show(param1:Array) : void
      {
         if(!this.isListening)
         {
            Out.debug(this,"mission result error!");
            return;
         }
         this.isListening = false;
         this.rewardList = param1;
         if(this.isComplete)
         {
            gotoAndPlay("show");
         }
         else
         {
            gotoAndPlay("show02");
         }
      }
      
      public function onShowMissionResult() : void
      {
         var _baseXP:Number;
         var _baseGOLD:Number;
         var _xp:Number;
         var _gold:Number;
         var _tp:Number;
         var _crewDmg:int;
         var _delay:Number;
         var i:int = 0;
         var mc01:MovieClip = null;
         var arr:Array = null;
         var mc02:MovieClip = null;
         var mc03:MovieClip = null;
         this.MissionResultList = new Array();
         this.stop();
         _baseXP = Number(this.missionData.xp);
         _baseGOLD = Number(this.missionData.gold);
         _xp = Math.floor(this.effectData.xp_effect * _baseXP);
         _gold = Math.floor(this.effectData.gold_effect * _baseGOLD);
         _tp = Number(this.missionData.tp);
         _crewDmg = int(Central.main.crewDamage);
         this.skin_0.visible = false;
         this.skin_0_reward.visible = false;
         this.skin_1.visible = false;
         this.skin_1_reward.visible = false;
         this.skin_2.visible = false;
         this.inUseSkin = this.skin_0_reward;
         this.inUseSkin["crewDmg"].visible = false;
         this.inUseSkin.visible = true;
         this.inUseSkin.MissionTxt.text = "";
         this.inUseSkin.lbl_ninjaemblem_title.text = "";
         this.inUseSkin["okBtn"].visible = false;
         Central.main.initButton(this.inUseSkin["okBtn"],this.onCloseMissionResult,ButtonData.OK);
         if(this.inUseSkin["shareBtn"])
         {
            this.inUseSkin["shareBtn"].visible = false;
            Central.main.initButton(this.inUseSkin["shareBtn"],this.shareFeed,Central.main.langLib.titleTxt(TitleData.SHARE));
         }
         this.gotoAndStop("resultPage");
         if(this.isComplete)
         {
            this.inUseSkin.MissionTxt.text = this.missionData.name;
            this.inUseSkin.lbl_ninjaemblem_title.text = Central.main.langLib.titleTxt(TitleData.MISSIONSUCCESS) + "!";
            if(this.missionData.name == "")
            {
               this.inUseSkin.lbl_ninjaemblem_title.text = "";
            }
         }
         else
         {
            this.inUseSkin.MissionTxt.text = "";
            this.inUseSkin.lbl_ninjaemblem_title.text = Central.main.langLib.titleTxt(TitleData.WIN) + "!";
         }
         if(this.inUseSkin["MissionTxt"])
         {
            this.inUseSkin["MissionTxt"].text = Central.main.langLib.get(1658)[36];
         }
         if(this.inUseSkin["nameTxt"])
         {
            if(this.inUseSkin == this.skin_0)
            {
               this.inUseSkin["nameTxt"].text = "";
            }
            else
            {
               this.inUseSkin["nameTxt"].text = Central.main.langLib.get(1658)[37];
            }
         }
         switch(Central.main.eventWallFeed)
         {
            case "fifthAnni":
            case "xmas2014":
            case "vday2015":
            case "sakura2015":
            case "easter2015":
            case "mothersDay2015":
            case "fathersDay2015":
            case "InternationalChildrenDay2015":
            case "6thanniversary2015":
            case "halloween2015":
            case "thanksgiving2015":
            case "oldHuntinghouse":
            case "crewwar":
            case "christmas2015":
            case "vday2016":
            case "2016EasterEgg":
            case "2016MothersDay":
            case "2016sakura":
            case "InternationalChildrenDay2016":
            case "Fatherday2016":
            case "7th":
            case "7thDailyToken":
            case "halloween2016":
            case "christmas2016":
            case "kojima2016":
            case "ninjaDay2016":
            case "vday2017battle":
            case "Anni8th":
            case "Thanksgiving2017":
            case "Christmas2017":
            case "ValentinesDay2018":
            case "Easter2018":
            case "Anni9th":
            case "vday2019":
               this.inUseSkin["feedTxt"].text = Central.main.langLib.get(1658)[40];
               break;
            default:
               this.inUseSkin["feedTxt"].text = Central.main.langLib.get(1658)[38];
         }
         if(_xp != 0)
         {
            this.MissionResultList.push({
               "type":"xp",
               "start":Number(_baseXP),
               "end":Number(_xp),
               "effect":this.effectData.xp_effect * 100,
               "icon":"XPIcon",
               "display":"XpDisplay",
               "endPoint":new Point(180,70),
               "scale":1,
               "alpha":1,
               "time":1.2,
               "TweenLites":new Array()
            });
         }
         if(_gold != 0)
         {
            this.MissionResultList.push({
               "type":"gold",
               "start":Number(_baseGOLD),
               "end":Number(_gold),
               "effect":this.effectData.gold_effect * 100,
               "icon":"GoldIcon",
               "display":"GoldDisplay",
               "endPoint":new Point(750,30),
               "scale":1,
               "alpha":1,
               "time":1.2,
               "TweenLites":new Array()
            });
         }
         if(_tp != 0)
         {
            this.MissionResultList.push({
               "type":"tp",
               "start":Number(_tp),
               "end":Number(_tp),
               "effect":1 * 100,
               "icon":"TpIcon",
               "display":"TpDisplay",
               "endPoint":new Point(50,0),
               "scale":1,
               "alpha":0,
               "time":0.3,
               "TweenLites":new Array()
            });
         }
         if(_crewDmg != 0)
         {
            trace("Central.main.crewDamage " + Central.main.crewDamage);
            this.inUseSkin["crewDmg"].visible = false;
            this.inUseSkin["crewDmg"]["doubleMc"].visible = false;
            if(Central.main.showDoubleCrewWarReward)
            {
               this.inUseSkin["crewDmg"]["doubleMc"].visible = true;
               Central.main.showDoubleCrewWarReward = false;
            }
            this.inUseSkin["crewDmg"].visible = true;
            this.inUseSkin["crewDmg"]["crewDmgTxt"].text = (AppData.lang == AppData.ZH ? "己造成傷害: " : "Attack Damage: ") + _crewDmg;
            Central.main.crewDamage = 0;
         }
         _delay = 0;
         i = 0;
         while(i < this.MissionResultList.length)
         {
            if(this.MissionResultList[i].effect != 100)
            {
               _delay += 0.8;
            }
            this.MissionResultList[i].delay = _delay;
            i++;
         }
         this.rewardDisplay();
         i = 0;
         while(i < this.MissionResultList.length)
         {
            if(this.isComplete)
            {
               mc02 = MovieClip(Central.main.getLib(this.MissionResultList[i].icon));
               if(this.MissionResultList[i].effect != 100)
               {
                  this.inUseSkin["effect" + (i + 1)].addChild(mc02);
               }
            }
            mc01 = MovieClip(Central.main.getLib(this.MissionResultList[i].display));
            this.MissionResultList[i].mc = mc01;
            this.inUseSkin["reward" + (i + 1)].rewardHolder.addChild(mc01);
            this.inUseSkin["reward" + (i + 1)].gotoAndStop(7);
            mc01.txt.text = "0";
            mc01.x = 20;
            mc01.y = -8;
            arr = [0];
            TweenLite.to(arr,0.55,{
               "delay":i * 0.1,
               "endArray":[this.MissionResultList[i].start],
               "onStart":function():*
               {
               },
               "onUpdate":this.intNum,
               "onUpdateParams":[mc01.txt,arr],
               "ease":Linear.easeNone
            });
            if(this.isComplete)
            {
               TweenLite.to(mc01,0,{
                  "delay":this.MissionResultList[i].delay,
                  "onComplete":this.MissionResultAnimate,
                  "onCompleteParams":[this.inUseSkin["reward" + (i + 1)],this.MissionResultList[i],mc01]
               });
            }
            else
            {
               _delay = 0;
            }
            i++;
         }
         if(this.isComplete && this.inUseSkin != this.skin_0)
         {
            i = 10;
            while(i < 16)
            {
               this.inUseSkin["rewardIcon_" + i].visible = false;
               i++;
            }
            if(this.Anni3ShareItem != "")
            {
               i = 10;
               while(i < this.rewardList.length + 10)
               {
                  switch(this.Anni3ShareItem)
                  {
                     case "item637":
                        mc03 = MovieClip(Central.main.getLib("item_637"));
                        break;
                     case "item638":
                        mc03 = MovieClip(Central.main.getLib("item_638"));
                        break;
                     case "item639":
                        mc03 = MovieClip(Central.main.getLib("item_639"));
                        break;
                     case "item640":
                        mc03 = MovieClip(Central.main.getLib("item_640"));
                  }
                  this.inUseSkin["rewardIcon_" + i].visible = true;
                  this.inUseSkin["rewardIcon_" + i]["rewardIcon"]["iconHolder"].addChild(mc03);
                  i++;
               }
            }
            else if(this.eventShareItem != "")
            {
               mc03 = MovieClip(Central.main.getLib(this.eventWallfeed[this.eventId]));
               this.inUseSkin["rewardIcon_10"].visible = true;
               this.inUseSkin["rewardIcon_10"]["rewardIcon"]["iconHolder"].addChild(mc03);
            }
            else
            {
               switch(Central.main.eventWallFeed)
               {
                  case "fifthAnni":
                  case "xmas2014":
                  case "vday2015":
                  case "sakura2015":
                  case "easter2015":
                  case "mothersDay2015":
                  case "fathersDay2015":
                  case "InternationalChildrenDay2015":
                  case "6thanniversary2015":
                  case "oldHuntinghouse":
                  case "halloween2015":
                  case "thanksgiving2015":
                  case "crewwar":
                  case "christmas2015":
                  case "vday2016":
                  case "vday2017battle":
                  case "2016EasterEgg":
                  case "2016MothersDay":
                  case "2016sakura":
                  case "InternationalChildrenDay2016":
                  case "Fatherday2016":
                  case "7th":
                  case "7thDailyToken":
                  case "halloween2016":
                  case "christmas2016":
                  case "kojima2016":
                  case "ninjaDay2016":
                  case "Anni8th":
                  case "Thanksgiving2017":
                  case "Christmas2017":
                  case "ValentinesDay2018":
                  case "Easter2018":
                  case "Anni9th":
                  case "vday2019":
                     break;
                  default:
                     if(this.rewardList.length > 5)
                     {
                        i = 10;
                        while(i < 16)
                        {
                           mc03 = MovieClip(Central.main.getLib("wf_107"));
                           this.inUseSkin["rewardIcon_" + i].visible = true;
                           this.inUseSkin["rewardIcon_" + i]["rewardIcon"]["iconHolder"].addChild(mc03);
                           i++;
                        }
                     }
                     else
                     {
                        i = 10;
                        while(i < 13)
                        {
                           mc03 = MovieClip(Central.main.getLib("wf_107"));
                           this.inUseSkin["rewardIcon_" + i].visible = true;
                           this.inUseSkin["rewardIcon_" + i]["rewardIcon"]["iconHolder"].addChild(mc03);
                           i++;
                        }
                     }
               }
            }
         }
         TweenLite.to(this,_delay + 0.9,{"onComplete":this.showButton});
      }
      
      private function bonusAnimate(param1:*, param2:*, param3:*) : void
      {
         var mc:* = param1;
         var Data:* = param2;
         var mc01:* = param3;
         mc.effectNum.txt.text = Data.effect + "%";
         mc.effectNum.visible = true;
         if(Data.effect == 100)
         {
            mc.effectNum.visible = false;
         }
         else
         {
            mc.gotoAndPlay("active02");
            TweenLite.to(mc01,0.8,{"onComplete":function():*
            {
               mc01.txt.text = Data.end;
            }});
         }
      }
      
      private function showButton() : void
      {
         if(this.inUseSkin["shareBtn"])
         {
            this.inUseSkin["shareBtn"].visible = true;
            this.inUseSkin["okBtn"].filters = [];
         }
         else
         {
            this.inUseSkin["okBtn"].filters = [];
         }
         if(this.inUseSkin == this.skin_0)
         {
            this.inUseSkin["shareBtn"].visible = false;
            this.inUseSkin["okBtn"].x = 194;
            this.inUseSkin["okBtn"].filters = [];
         }
         if(this.missionData.type == BattleData.SUBTYPE_FRIENDBATTLE)
         {
            if(this.inUseSkin["shareBtn"])
            {
               this.inUseSkin["shareBtn"].visible = false;
            }
            this.inUseSkin["okBtn"].filters = [];
            this.inUseSkin["okBtn"].x = 194;
         }
         this.inUseSkin["okBtn"].visible = true;
      }
      
      private function onCloseMissionResult(param1:MouseEvent = null) : void
      {
         var evt:MouseEvent = param1;
         Central.main.disableButton(this.inUseSkin["okBtn"],this.onCloseMissionResult,null);
         this.inUseSkin["okBtn"].visible = false;
         if(this.inUseSkin["shareBtn"])
         {
            Central.main.disableButton(this.inUseSkin["shareBtn"],this.shareFeed);
            this.inUseSkin["shareBtn"].visible = false;
         }
         try
         {
            if(evt != null)
            {
               if(Central.main.account.getAccountType() == Central.main.account.FREE)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,"Free","close feed");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,"Premium","close feed");
               }
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACK_HUNT_BOSS_SHARE_FEED >> " + err.message);
         }
         this.hide();
         Central.main.showMapCoin(true);
      }
      
      private function rePlace() : void
      {
         var _loc1_:Point = null;
         var _loc7_:Object = null;
         var _loc8_:MovieClip = null;
         var _loc9_:int = 0;
         var _loc10_:Number = NaN;
         var _loc2_:MovieClip = Central.main.getMainMc();
         var _loc3_:int = 50;
         var _loc4_:int = 50;
         var _loc5_:int = 0;
         while(_loc5_ < this.MissionResultList.length)
         {
            _loc7_ = this.MissionResultList[_loc5_];
            _loc8_ = _loc7_.mc;
            _loc1_ = _loc8_.parent.localToGlobal(new Point(_loc8_.x,_loc8_.y));
            _loc8_.x = _loc1_.x;
            _loc8_.y = _loc1_.y;
            addChild(_loc8_);
            _loc9_ = 0.3;
            if(this.MissionResultList[_loc5_].display == "TpDisplay")
            {
               this.MissionResultList[_loc5_].endPoint = new Point(_loc8_.x + this.MissionResultList[_loc5_].endPoint.x,_loc8_.y + this.MissionResultList[_loc5_].endPoint.y);
               _loc9_ = 0.2;
            }
            else
            {
               TweenMax.to(_loc8_,_loc7_.time,{
                  "delay":_loc5_ * 0.2,
                  "alpha":_loc7_.alpha,
                  "bezier":[{"y":300},{
                     "x":_loc7_.endPoint.x,
                     "y":_loc7_.endPoint.y
                  }],
                  "scaleX":_loc7_.scale,
                  "scaleY":_loc7_.scale,
                  "ease":Quad.easeInOut,
                  "onComplete":this.RemoveIcon,
                  "onCompleteParams":[this.MissionResultList[_loc5_].display,_loc8_]
               });
            }
            _loc5_++;
         }
         var _loc6_:Array = [];
         _loc5_ = 0;
         while(_loc5_ < this.rewardGraphicList.length)
         {
            _loc8_ = this.rewardGraphicList[_loc5_].mc;
            _loc1_ = _loc8_.parent.localToGlobal(new Point(_loc8_.x,_loc8_.y));
            _loc8_.x = _loc1_.x;
            _loc8_.y = _loc1_.y;
            _loc8_.scaleX = _loc8_.scaleY = 1 * _loc8_.scaleX * _loc8_.parent.scaleX;
            _loc6_.push({
               "mc":_loc8_,
               "pos":_loc1_.x * _loc1_.y,
               "itemName":this.rewardGraphicList[_loc5_].itemName
            });
            addChild(_loc8_);
            _loc5_++;
         }
         _loc6_.sortOn("pos");
         _loc5_ = 0;
         while(_loc5_ < _loc6_.length)
         {
            _loc10_ = 550;
            if(_loc6_[_loc5_].itemName == "gashaponCoin1")
            {
               TweenMax.to(_loc6_[_loc5_].mc,_loc7_.time,{
                  "delay":_loc5_ * 0.2,
                  "bezier":[{"y":_loc10_},{
                     "y":_loc4_,
                     "x":_loc3_
                  }],
                  "alpha":_loc7_.alpha,
                  "scaleX":0.5,
                  "scaleY":0.5,
                  "ease":Quad.easeInOut,
                  "onComplete":this.RemoveIcon,
                  "onCompleteParams":["",_loc6_[_loc5_].mc]
               });
            }
            else
            {
               TweenMax.to(_loc6_[_loc5_].mc,_loc7_.time,{
                  "delay":_loc5_ * 0.2,
                  "bezier":[{"y":_loc10_},{
                     "y":510,
                     "x":750
                  }],
                  "alpha":_loc7_.alpha,
                  "scaleX":0.5,
                  "scaleY":0.5,
                  "ease":Quad.easeInOut,
                  "onComplete":this.RemoveIcon,
                  "onCompleteParams":["",_loc6_[_loc5_].mc]
               });
            }
            _loc5_++;
         }
         TweenLite.to(this,0,{
            "delay":0.5,
            "onComplete":this.hide
         });
      }
      
      private function hide() : void
      {
         gotoAndPlay("exit");
         var _loc1_:String = "";
         var _loc2_:String = "";
         if(this.showShare)
         {
            if(this.Anni3ShareItem != "")
            {
               _loc1_ = String(Central.main.account.getAccountSessionKey()) + "8";
               _loc2_ = Central.main.updateSequence();
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"8","","","",Central.main.getHash(String(_loc1_)),_loc2_],this.popFeedResponse);
            }
            else if(this.eventShareItem != "")
            {
               _loc1_ = String(Central.main.account.getAccountSessionKey()) + "30";
               _loc2_ = Central.main.updateSequence();
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"30","","","",Central.main.getHash(String(_loc1_)),_loc2_],this.popFeedResponse);
            }
            else if(Central.main.eventWallFeed == "oldHuntinghouse")
            {
               _loc1_ = String(Central.main.account.getAccountSessionKey()) + "30";
               _loc2_ = Central.main.updateSequence();
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"30","","","",Central.main.getHash(String(_loc1_)),_loc2_],this.popFeedResponse);
            }
            else if(Central.main.eventWallFeed == "vday2017battle")
            {
               _loc1_ = String(Central.main.account.getAccountSessionKey()) + "30";
               _loc2_ = Central.main.updateSequence();
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"30","","","",Central.main.getHash(String(_loc1_)),_loc2_],this.popFeedResponse);
            }
            else if(Central.main.eventWallFeed == "crewwar")
            {
               _loc1_ = String(Central.main.account.getAccountSessionKey()) + "30";
               _loc2_ = Central.main.updateSequence();
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"30","","","",Central.main.getHash(String(_loc1_)),_loc2_],this.popFeedResponse);
            }
            else
            {
               _loc1_ = String(Central.main.account.getAccountSessionKey()) + "10";
               _loc2_ = Central.main.updateSequence();
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"10","","","",Central.main.getHash(String(_loc1_)),_loc2_],this.popFeedResponse);
            }
         }
         if(this.callBack != null)
         {
            if(Boolean(Central.main.getMainChar().isLevelUp) && this.isComplete)
            {
               Central.main.getMainChar().isLevelUp = false;
               this.isLevelUp = true;
               Central.main.showLevelUp(this.callBack);
            }
            else
            {
               this.callBack();
            }
         }
         Central.main.getMainChar().restoreOriginalStatus();
         Central.main.updateMenu();
         Out.debug(this,"Hank missionresult :: bossid >> " + Central.battle.bossId);
         if(Central.main.getMainChar().getLevel() > 20)
         {
            if(!this.isLevelUp)
            {
               Central.main.amfClient.service("RouletteService.randomAddScatchCard",[Central.main.account.getAccountSessionKey()],this.ScratchAddAmfGetResult);
            }
         }
         else if(Central.main.battleToPage != "" && Central.panel.getInstance().getCurPanelName() == Central.main.battleToPage)
         {
            Central.panel.getInstance().show(Central.main.battleToPage);
         }
      }
      
      private function ScratchAddAmfGetResult(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.bango)
            {
               Central.main.loadPopupPanel("daily_login_4","ninjasaga.linkage.daily_login4");
            }
            else if(Central.main.battleToPage != "" && Central.panel.getInstance().getCurPanelName() == Central.main.battleToPage)
            {
               Central.panel.getInstance().show(Central.main.battleToPage);
            }
         }
      }
      
      private function popFeedResponse(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = param1;
            _loc3_ = Central.main.getHash(String(String(_loc2_.status) + String(_loc2_.reward_type) + String(_loc2_.reward_amount) + String(_loc2_.reward_id) + String(_loc2_.wallfeed_id)));
            Out.debug(this,"popFeedResponse :: response.reward_type >> " + param1.reward_type);
            if(int(_loc2_.status) > 0)
            {
               if(_loc3_ == _loc2_.hash_str)
               {
                  Out.debug(this,"popFeedResponse :: wallfeed id >> " + _loc2_.wallfeed_id);
                  if(AppData.type != AppData.RR)
                  {
                     if(this.Anni3ShareItem != "")
                     {
                        switch(this.Anni3ShareItem)
                        {
                           case "item637":
                              Central.sns.publishFeedById(SNSData.FEED_6,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "item638":
                              Central.sns.publishFeedById(SNSData.FEED_7,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "item639":
                              Central.sns.publishFeedById(SNSData.FEED_8,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "item640":
                              Central.sns.publishFeedById(SNSData.FEED_9,String(_loc2_.wallfeed_id),"","",true);
                        }
                     }
                     else if(Central.main.eventWallFeed != "")
                     {
                        switch(Central.main.eventWallFeed)
                        {
                           case "fifthAnni":
                              Central.sns.publishFeedById(SNSData.FEED_29,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "xmas2014":
                              Central.sns.publishFeedById(SNSData.FEED_30,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "vday2015":
                              Central.sns.publishFeedById(SNSData.FEED_31,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "sakura2015":
                              Central.sns.publishFeedById(SNSData.FEED_32,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "easter2015":
                              Central.sns.publishFeedById(SNSData.FEED_33,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "mothersDay2015":
                              Central.sns.publishFeedById(SNSData.FEED_34,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "fathersDay2015":
                              Central.sns.publishFeedById(SNSData.FEED_35,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "InternationalChildrenDay2015":
                              Central.sns.publishFeedById(SNSData.FEED_36,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "6thanniversary2015":
                              Central.sns.publishFeedById(SNSData.FEED_37,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "oldHuntinghouse":
                              Central.sns.publishFeedById(SNSData.FEED_39,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "halloween2015":
                              Central.sns.publishFeedById(SNSData.FEED_40,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "thanksgiving2015":
                              Central.sns.publishFeedById(SNSData.FEED_41,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "crewwar":
                              Central.sns.publishFeedById(SNSData.FEED_42,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "christmas2015":
                              Central.sns.publishFeedById(SNSData.FEED_43,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "vday2016":
                              Central.sns.publishFeedById(SNSData.FEED_44,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "2016EasterEgg":
                              Central.sns.publishFeedById(SNSData.FEED_45,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "2016MothersDay":
                              Central.sns.publishFeedById(SNSData.FEED_46,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "2016sakura":
                              Central.sns.publishFeedById(SNSData.FEED_47,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "InternationalChildrenDay2016":
                              Central.sns.publishFeedById(SNSData.FEED_48,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "Fatherday2016":
                              Central.sns.publishFeedById(SNSData.FEED_49,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "7th":
                              Central.sns.publishFeedById(SNSData.FEED_50,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "7thDailyToken":
                              Central.sns.publishFeedById(SNSData.FEED_51,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "halloween2016":
                              Central.sns.publishFeedById(SNSData.FEED_52,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "kojima2016":
                              Central.sns.publishFeedById(SNSData.FEED_53,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "ninjaDay2016":
                              Central.sns.publishFeedById(SNSData.FEED_54,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "christmas2016":
                              Central.sns.publishFeedById(SNSData.FEED_55,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "vday2017battle":
                              Central.sns.publishFeedById(SNSData.FEED_60,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "Anni8th":
                              Central.sns.publishFeedById(SNSData.FEED_61,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "Thanksgiving2017":
                              Central.sns.publishFeedById(SNSData.FEED_62,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "Christmas2017":
                              Central.sns.publishFeedById(SNSData.FEED_63,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "ValentinesDay2018":
                              Central.sns.publishFeedById(SNSData.FEED_64,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "Easter2018":
                              Central.sns.publishFeedById(SNSData.FEED_65,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "Anni9th":
                              Central.sns.publishFeedById(SNSData.FEED_66,String(_loc2_.wallfeed_id),"","",true);
                              break;
                           case "vday2019":
                              Central.sns.publishFeedById(SNSData.FEED_31,String(_loc2_.wallfeed_id),"","",true);
                        }
                        Central.main.eventWallFeed = "";
                     }
                     else if(this.eventShareItem != "")
                     {
                        Central.sns.publishFeedById(this.eventWallfeedSnsData[this.eventId],String(_loc2_.wallfeed_id),"","",true);
                     }
                     else if(_loc2_.reward_type == 41)
                     {
                        Central.sns.publishFeedById(SNSData.FEED_10,String(_loc2_.wallfeed_id),"","",true);
                     }
                     else if(_loc2_.reward_type == 42)
                     {
                        Central.sns.publishFeedById(SNSData.FEED_11,String(_loc2_.wallfeed_id),"","",true);
                     }
                     else
                     {
                        Central.sns.publishFeedById(SNSData.FEED_2,String(_loc2_.wallfeed_id),"","",true);
                     }
                  }
                  else
                  {
                     Central.sns.publishShareFeed(SNSData.FEED_HUNTING_BOSS_MATERIAL,_loc2_.wallfeed_id);
                  }
               }
               else
               {
                  Central.main.onError("120","");
               }
            }
         }
      }
      
      public function RemoveIcon(param1:*, param2:*) : void
      {
         if(param1 == "TpDisplay")
         {
            this.RemoveMySelf(param2);
         }
         else
         {
            this.playSound(this.bonusSFX);
            TweenLite.to(param2,0.5,{
               "alpha":0,
               "scaleX":1.5,
               "scaleY":1.5,
               "onComplete":this.RemoveMySelf,
               "onCompleteParams":[param2]
            });
         }
      }
      
      public function RemoveMySelf(param1:*) : void
      {
         if(!Central.main.mapMenu.real)
         {
            Central.main.mapMenu.display();
         }
         if(param1.parent != null)
         {
            param1.parent.removeChild(param1);
         }
      }
      
      public function MissionResultAnimate(param1:*, param2:*, param3:*) : void
      {
         var mc:* = param1;
         var Data:* = param2;
         var mc01:* = param3;
         mc.effectNum.txt.text = Data.effect + "%";
         mc.effectNum.visible = true;
         if(Data.effect == 100)
         {
            mc.effectNum.visible = false;
         }
         else
         {
            mc.gotoAndPlay("active02");
            TweenLite.to(mc01,0.8,{"onComplete":function():*
            {
               mc01.txt.text = Data.end;
            }});
         }
      }
      
      public function intNum(param1:*, param2:*) : void
      {
         param1.text = int(param2);
      }
      
      public function playSound(param1:Sound) : void
      {
      }
      
      private function shareFeed(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         try
         {
            if(Central.main.account.getAccountType() == Central.main.account.FREE)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,"Free","share feed");
            }
            else
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,"Premium","share feed");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACK_HUNT_BOSS_SHARE_FEED >> " + err.message);
         }
         switch(this.missionData.type)
         {
            case BattleData.SUBTYPE_BOSS:
               this.showShare = true;
               this.onCloseMissionResult();
         }
      }
      
      public function ShowShareBonus(param1:*) : void
      {
         var _loc3_:Object = null;
         this.inUseSkin["shareBtn"].visible = false;
         this.inUseSkin["okBtn"].visible = false;
         var _loc2_:int = 0;
         while(_loc2_ < this.MissionResultList.length)
         {
            if(this.MissionResultList[_loc2_].type == param1.itemData.id)
            {
               _loc3_ = {
                  "effect":200,
                  "end":this.MissionResultList[_loc2_].end + Number(param1.amount)
               };
               TweenLite.to(this.inUseSkin["reward" + (1 + _loc2_)],0,{
                  "delay":0,
                  "onComplete":this.bonusAnimate,
                  "onCompleteParams":[this.inUseSkin["reward" + (_loc2_ + 1)],_loc3_,this.MissionResultList[_loc2_].mc]
               });
               TweenLite.to(this,2,{"onComplete":this.onCloseMissionResult});
            }
            _loc2_++;
         }
      }
      
      public function rewardDisplay() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < 10)
         {
            this.inUseSkin["rewardIcon_" + _loc1_].visible = false;
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.rewardList.length)
         {
            Out.debug(this,"rewardDisplay :: rewardList[i] >> " + this.rewardList[_loc1_]);
            this.rewardIcon(this.rewardList[_loc1_],this.inUseSkin["rewardIcon_" + _loc1_]);
            _loc1_++;
         }
      }
      
      public function rewardIcon(param1:String, param2:MovieClip) : void
      {
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         var _loc3_:Object = Central.main.toolkit.getDisplayData(param1);
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         param2["skillIcon"].visible = false;
         param2["rewardIcon"].visible = false;
         if(_loc3_.type == "skill")
         {
            param2["skillIcon"].visible = true;
            _loc4_ = param2["skillIcon"]["iconHolder"];
         }
         else
         {
            param2["rewardIcon"].visible = true;
            _loc4_ = param2["rewardIcon"]["iconHolder"];
         }
         _loc4_.addChild(_loc3_.mc);
         _loc5_ = this.rewardGetList.indexOf(param1);
         if(_loc5_ >= 0)
         {
            _loc7_ = {
               "mc":_loc4_.parent.parent,
               "itemName":param1
            };
            this.rewardGraphicList.push(_loc7_);
            if(param1.indexOf("pet") >= 0)
            {
               if(Central.main.petData)
               {
                  _loc3_.petdata = Central.main.petData[_loc6_];
                  Central.main.petData[_loc6_] = null;
                  _loc6_++;
               }
            }
            Central.main.toolkit.DisplayDataAddInventory(_loc3_);
            this.rewardGetList.splice(_loc5_,1);
         }
         param2.visible = true;
         Central.main.showDynamicTooltip(param2["clickMask"],String("<font size=\'16\'>" + _loc3_.tooltip + "</font>"));
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.playSound(this.introSFX);
      }
      
      internal function frame13() : *
      {
         this.playSound(this.knifeSFX);
      }
      
      internal function frame17() : *
      {
         this.playSound(this.knifeSFX);
      }
      
      internal function frame29() : *
      {
         this.playSound(this.throwSFX);
      }
      
      internal function frame31() : *
      {
         this.onShowMissionResult();
      }
      
      internal function frame59() : *
      {
         this.playSound(this.throwSFX);
      }
      
      internal function frame66() : *
      {
         this.stop();
      }
   }
}

