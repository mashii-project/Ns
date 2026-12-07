package ninjasaga.linkage
{
   import com.adobe.utils.StringUtil;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.LoadPhoto;
   import com.utils.Out;
   import com.utils.TextFilter;
   import de.polygonal.ds.HashMap;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.external.ExternalInterface;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.system.Capabilities;
   import flash.system.TouchscreenType;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.ui.Multitouch;
   import flash.utils.Timer;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.ClanData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class ClanPanel extends MovieClip
   {
      
      public static const CLAN_VERSION:String = "11";
      
      private static const CLAN_NAME_FILTERS:Array = [];
      
      private var clanGetKey:String = "";
      
      public var stamin_panel:MovieClip;
      
      public var lbl_fees:TextField;
      
      public var battleSelectMc:MovieClip;
      
      public var howtoMc:MovieClip;
      
      public var lbl_clanranking_description:TextField;
      
      public var getMoreBtn:MovieClip;
      
      public var buildingUpgradeMc:MovieClip;
      
      public var clanNameInput:TextField;
      
      public var clanStatusMc:MovieClip;
      
      public var lbl_create:TextField;
      
      public var requestMemberListMc:MovieClip;
      
      public var lbl_enter:TextField;
      
      public var noClanMc:MovieClip;
      
      public var tournamentMc:MovieClip;
      
      public var bonusBoardMc:MovieClip;
      
      public var lbl_clanShop:TextField;
      
      public var warListMc:MovieClip;
      
      public var faqBtn:MovieClip;
      
      public var rewardBtn:MovieClip;
      
      public var lbl_requestclan_description:TextField;
      
      public var detail:TextField;
      
      public var clanHallMc:MovieClip;
      
      public var btnRequestMemberhelp:SimpleButton;
      
      public var lbl_clanranking:TextField;
      
      public var lbl_token:TextField;
      
      public var btnOk:MovieClip;
      
      public var rewardMc:MovieClip;
      
      public var cpmHolder:MovieClip;
      
      public var titleTxt:TextField;
      
      public var groupIcon:MovieClip;
      
      public var mapMc:MovieClip;
      
      public var btn_clanshop:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var btn_clanlist:MovieClip;
      
      public var createClanBtn:MovieClip;
      
      public var btn_requestmembership:MovieClip;
      
      public var battleResultMc:MovieClip;
      
      public var lbl_requestclan:TextField;
      
      private var connectingAmf:Boolean = false;
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":26214,
         "strength":1,
         "alpha":0.5
      });
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var selectedBuilding:Object;
      
      private var warList:Array;
      
      private var battleListPage:uint = 1;
      
      private var battleListTotalPage:uint = 0;
      
      private var battleClanId:int;
      
      private var battleMemberList:Array;
      
      private var selectedBattleMembers:Array = [];
      
      private var selectedBattleMembersName:Array = [];
      
      private var selectedMemberStr:String;
      
      private var dbChars:Array = [];
      
      private var recruitQueue:Array = [];
      
      private var quickBattle:Boolean;
      
      private var fightBtnClickX:Number = -1;
      
      private var fightBtnClickY:Number = -1;
      
      private var battleBtnClickX:Number = -1;
      
      private var battleBtnClickY:Number = -1;
      
      private var mvTotalSamples:int = 0;
      
      private var mvTotalDist:Number = 0;
      
      private var mvLastX:Number = -1;
      
      private var mvLastY:Number = -1;
      
      private var mvBase1S:int = 0;
      
      private var mvBase1D:Number = 0;
      
      private var mvBase2S:int = 0;
      
      private var mvBase2D:Number = 0;
      
      private var mvSeg1S:int = 0;
      
      private var mvSeg1D:Number = 0;
      
      private var mvSeg2S:int = 0;
      
      private var mvSeg2D:Number = 0;
      
      private var moveTrackStr:String = "";
      
      private var repGain:int;
      
      private var prestigeGain:int;
      
      private var ClanList:Array;
      
      private var ClanListPage:uint = 1;
      
      private var ClanListTotalPage:uint = 0;
      
      private var requestClanId:int;
      
      private var requestClanName:String;
      
      private var RequestList:Array;
      
      private var RequestListPage:uint = 1;
      
      private var RequestListTotalPage:uint = 0;
      
      private var ObjAcceptMember:Object;
      
      private var ObjRejectMember:Object;
      
      private var memberListPage:uint = 1;
      
      private var memberListTotalPage:uint = 0;
      
      private var selectedCHTab:MovieClip;
      
      private var defenders:Array;
      
      private var defenderData:Array;
      
      private var memberList:Array = [];
      
      private var selectedMemberMc:MovieClip;
      
      private var appFriends:HashMap = new HashMap();
      
      private var characterCache:HashMap = new HashMap();
      
      private var invitationSent:Array = [];
      
      private var goldToDonate:int = 0;
      
      private var tokenToDonate:int = 0;
      
      private var charHead:MovieClip;
      
      private var refreshTimer:Timer;
      
      private var Timer_Sta:Timer;
      
      private var Server_Time:uint;
      
      private const NO_CLAN_TL:String = "no_clan";
      
      private const BASE_TL:String = "base";
      
      private const WAR_LIST_TL:String = "war_list";
      
      private const CLAN_HALL_TL:String = "clan_hall";
      
      private const TL_FRIEND_LIST:String = "friend_list";
      
      private const TL_MEMBER_LIST:String = "member_list";
      
      private const TL_ACCEPT_REQUEST_LIST:String = "accept_request_list";
      
      private const GROUP_ASSIGNMENT:String = "assign";
      
      private const NEW_CLAN_LV_LIMIT:int = 10;
      
      private var isNewRequest:Boolean;
      
      private var timerTick:int;
      
      private var timerStaBonus:int;
      
      private var tournamentUnitCost:int = 100;
      
      private const Restore_Sta_Amt:int = 50;
      
      private const Restore_Sta_requiretoken:int = 20;
      
      private const Upgrade_Sta_Amt:int = 50;
      
      private const Upgrade_Sta_requiretoken:int = 500;
      
      private const Upgrade_Sta_Max:int = 200;
      
      private const Restore_Sta_barratio:Number = 1.6192;
      
      private var remainingTime:int = 0;
      
      private var lastSyncTime:int = 0;
      
      private const SYNC_INTERVAL:int = 300;
      
      private var intervalTime:int = 300;
      
      private var BattleWin:Boolean = true;
      
      private var clanDate:String;
      
      private var groupId:int = -1;
      
      private var newClanLangArr:Array;
      
      private var itemOnigiri:int = 0;
      
      private const ORIGIRI_NEED:int = 1;
      
      private var selectedCharObj:Object = null;
      
      private var clickInviteFrom:String;
      
      private var donateTokenMessage:String;
      
      private var log_A:String = "0";
      
      private var log_B:String = "0";
      
      private var log_C:String = "0";
      
      private var log_D:String = "0";
      
      private var saveTextClanId:String = "";
      
      private var bonusBoardReputationArr:Array = [100000,100000,10000];
      
      private var showBonusBoard:Boolean = true;
      
      private var newClanName:String = "";
      
      private var changeFree:int = 3000;
      
      public function ClanPanel()
      {
         addFrameScript(0,this.frame1,6,this.frame7,12,this.frame13,16,this.frame17,21,this.frame22,26,this.frame27);
         super();
         this.tabEnabled = false;
         this.charHead = Central.main.getMainChar().getHead();
         this.newClanLangArr = Central.main.langLib.get(1792);
         this.addEventListener(Event.ADDED_TO_STAGE,this.onMoveTrackAdded,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onMoveTrackRemoved,false,0,true);
      }
      
      private function onMoveTrackAdded(param1:Event) : void
      {
         if(this.stage != null)
         {
            this.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMoveTrackMove,false,0,true);
         }
      }
      
      private function onMoveTrackRemoved(param1:Event) : void
      {
         if(this.stage != null)
         {
            this.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveTrackMove);
         }
      }
      
      private function onMoveTrackMove(param1:MouseEvent) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         if(this.mvLastX >= 0)
         {
            _loc2_ = param1.stageX - this.mvLastX;
            _loc3_ = param1.stageY - this.mvLastY;
            this.mvTotalDist += Math.sqrt(_loc2_ * _loc2_ + _loc3_ * _loc3_);
         }
         this.mvLastX = param1.stageX;
         this.mvLastY = param1.stageY;
         ++this.mvTotalSamples;
      }
      
      private function mvQ() : int
      {
         var a:int = 0;
         var b:int = 0;
         try
         {
            b = int(Multitouch.maxTouchPoints);
            if(b < 0)
            {
               b = 0;
            }
            if(b > 15)
            {
               b = 15;
            }
            if(b > 0)
            {
               a = 1;
            }
            if(Capabilities.touchscreenType != TouchscreenType.NONE)
            {
               a = 1;
            }
         }
         catch(e:Error)
         {
            a = 0;
            b = 0;
         }
         return 384 + (b << 1) + a;
      }
      
      private function finalizeMoveTrack() : void
      {
         this.mvSeg2S = this.mvTotalSamples - this.mvBase2S;
         this.mvSeg2D = this.mvTotalDist - this.mvBase2D;
         this.moveTrackStr = this.mvSeg1S + "," + Math.round(this.mvSeg1D) + "," + this.mvSeg2S + "," + Math.round(this.mvSeg2D) + "," + this.mvQ();
      }
      
      public function show() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.getClan",[Central.main.account.getAccountSessionKey()],this.getClanResponse);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.main.endLatencySample();
         this.gotoAndStop(Timeline.IDLE);
         this.stop_Sta_Refresh();
         Central.panel.getInstance().hide(this);
         Central.main.getInstance().updateClanTimer = null;
      }
      
      private function gotoBase(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(this.BASE_TL);
      }
      
      private function hasFrameLabel(param1:MovieClip, param2:String) : Boolean
      {
         var _loc3_:FrameLabel = null;
         if(param1 == null)
         {
            return false;
         }
         for each(_loc3_ in param1.currentLabels)
         {
            if(_loc3_.name == param2)
            {
               return true;
            }
         }
         return false;
      }
      
      private function gotoLabelSafe(param1:MovieClip, param2:String) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(this.hasFrameLabel(param1,param2))
         {
            param1.gotoAndStop(param2);
         }
         else
         {
            param1.gotoAndStop(1);
         }
      }
      
      private function gotoWarList(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(this.WAR_LIST_TL);
      }
      
      private function gotoClanHall(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(this.CLAN_HALL_TL);
      }
      
      private function gotoClanShop(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("clan_shop");
      }
      
      private function backToVillage(param1:MouseEvent = null) : void
      {
         this.stop_Sta_Refresh();
         Central.panel.getInstance().hide(this);
         Central.main.getInstance().updateClanTimer = null;
      }
      
      private function onNoClan() : void
      {
         this.stop();
         this["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         this["clanNameInput"].maxChars = 20;
         Central.main.initButton(this["createClanBtn"],this.createClan,ButtonData.CREATECLAN);
         Central.main.initButton(this["getMoreBtn"],Central.main.gotoPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(this["btn_clanlist"],this.gotoAllClan,ButtonData.CLANLIST);
         Central.main.initButton(this["btn_clanshop"],this.gotoClanShop,ButtonData.CLANSHOP);
         this["btn_clanshop"].filters = [this.dimFilter];
         Central.main.disableButton(this["btn_clanshop"],this.gotoClanShop,ButtonData.CLANSHOP);
         Central.main.initButton(this["rewardBtn"],this.showReward,ButtonData.REWARD);
         Central.main.initButton(this["faqBtn"],this.gotoFAQ,ButtonData.FAQ);
         this["faqBtn"].visible = false;
         this["lbl_token"].text = Central.main.langLib.titleTxt(TitleData.CREATECLANFEE);
         this["lbl_fees"].text = Central.main.langLib.titleTxt(TitleData.FEE);
         this["lbl_create"].text = Central.main.langLib.get(106);
         this["lbl_enter"].text = Central.main.langLib.get(109);
         this["lbl_requestclan"].text = Central.main.langLib.titleTxt(TitleData.REQUESTCLAN);
         this["lbl_requestclan_description"].text = Central.main.langLib.get(500);
         this["lbl_clanranking"].text = Central.main.langLib.titleTxt(TitleData.CLANRANKING);
         this["lbl_clanranking_description"].text = Central.main.langLib.get(107);
         this["lbl_clanShop"].text = ButtonData.CLANSHOP.replace("clan shop","Clan Shop");
         this["btnRequestMemberhelp"].addEventListener(MouseEvent.CLICK,this.gotoRequestMemberhelp);
         Central.main.initButton(this["btn_requestmembership"],this.searchRequestClan,ButtonData.REQUESTMEMBERSHIP);
      }
      
      public function loadCPMStarAds() : void
      {
         var _loc1_:Item = Item.getItem("cpmstar_ads");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.LoadCPMStarAd");
         GF.removeAllChild(this["cpmHolder"]);
         this["cpmHolder"].addChild(_loc2_);
         _loc2_.show("Type_300_250",41372,true);
      }
      
      private function onBase() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         this.stop();
         if(Central.main.account.getAccountType() == Central.main.account.FREE && Boolean(Central.main.isShowCPMStarAds))
         {
            Central.main.isShowCPMStarAds = false;
            if(Item.hasItem("cpmstar_ads"))
            {
            }
         }
         this.updateClanStatus();
         var _loc6_:Object = Central.clan.getInstance().clanData;
         var _loc7_:Array = Central.clan.getInstance().buildingData;
         var _loc8_:MovieClip = this["mapMc"];
         Central.main.initButton(_loc8_["villageBtn"],this.backToVillage,ButtonData.VILLAGE);
         Central.main.initButton(_loc8_["battleBtn"],this.loadWarList,ButtonData.CLANBATTLE);
         Central.main.initButton(_loc8_["clanHallBtn"],this.gotoClanHall,ButtonData.CLANHALL);
         Central.main.initButton(_loc8_["clanShopBtn"],this.gotoClanShop,ButtonData.CLANSHOP);
         _loc8_["clanShopBtn"].filters = [this.dimFilter];
         Central.main.disableButton(_loc8_["clanShopBtn"],this.gotoClanShop,ButtonData.CLANSHOP);
         var _loc9_:Array = ["ramen","hotSpring","temple","trainingHall"];
         _loc1_ = 0;
         while(_loc1_ < _loc9_.length)
         {
            _loc8_[_loc9_[_loc1_] + "Mc"].addEventListener(MouseEvent.CLICK,this.onBuilding);
            switch(_loc9_[_loc1_] + "Mc")
            {
               case "ramenMc":
                  _loc2_ = Central.main.langLib.get(155);
                  break;
               case "hotSpringMc":
                  _loc2_ = Central.main.langLib.get(154);
                  break;
               case "templeMc":
                  _loc2_ = Central.main.langLib.get(156);
                  break;
               case "trainingHallMc":
                  _loc2_ = Central.main.langLib.get(157);
            }
            Central.main.showDynamicTooltip(_loc8_[_loc9_[_loc1_] + "Mc"],String("<font size=\'16\'>" + _loc2_ + "</font>"));
            _loc1_++;
         }
         if(_loc7_)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc7_.length)
            {
               _loc3_ = int(_loc7_[_loc1_].id);
               _loc4_ = int(_loc7_[_loc1_].level);
               _loc5_ = _loc8_[ClanData.BUILDING_DATA[_loc3_].mc];
               _loc5_.gotoAndStop(_loc4_ + 1);
               _loc1_++;
            }
         }
         this.isNewRequest = _loc6_[ClanData.HAVE_NEW_MEMBER_REQUEST];
         if(_loc6_[ClanData.MASTER_ID] == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            if(this.isNewRequest == true)
            {
               this.gotoClanHall(null);
               Central.main.showInfo(Central.main.langLib.get(517));
            }
         }
         this.updateBonusBoard();
      }
      
      private function onBuilding(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = Central.clan.getInstance().clanData;
         var _loc6_:Array = Central.clan.getInstance().buildingData;
         switch(param1.currentTarget.name)
         {
            case "ramenMc":
               this.selectedBuilding = ClanData.BUILDING_DATA[1];
               break;
            case "hotSpringMc":
               this.selectedBuilding = ClanData.BUILDING_DATA[2];
               break;
            case "templeMc":
               this.selectedBuilding = ClanData.BUILDING_DATA[3];
               break;
            case "trainingHallMc":
               this.selectedBuilding = ClanData.BUILDING_DATA[4];
               break;
            default:
               this.selectedBuilding = null;
         }
         if(this.selectedBuilding)
         {
            if(_loc6_)
            {
               _loc2_ = 0;
               while(_loc2_ < _loc6_.length)
               {
                  if(this.selectedBuilding.id == int(_loc6_[_loc2_].id))
                  {
                     _loc3_ = int(_loc6_[_loc2_].level);
                     _loc4_ = int(this.selectedBuilding.gold[_loc3_]);
                     break;
                  }
                  _loc2_++;
               }
            }
            else
            {
               _loc3_ = 1;
               _loc4_ = int(this.selectedBuilding.gold[0]);
            }
            this["buildingUpgradeMc"].gotoAndPlay(this.selectedBuilding.mc);
         }
      }
      
      public function onBuildingUpgrade() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = this["buildingUpgradeMc"];
         _loc5_.stop();
         _loc5_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideBulidingUpgrade);
         _loc5_["lbl_curr_level"].text = Central.main.langLib.titleTxt(TitleData.CURRENTLEVEL) + ":";
         _loc5_["lbl_next_level"].text = Central.main.langLib.titleTxt(TitleData.NEXTLEVEL) + ":";
         var _loc6_:Object = Central.clan.getInstance().clanData;
         var _loc7_:Array = Central.clan.getInstance().buildingData;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         if(_loc7_)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc7_.length)
            {
               if(this.selectedBuilding.id == int(_loc7_[_loc1_].id))
               {
                  _loc8_ = int(_loc7_[_loc1_].level);
                  _loc9_ = int(this.selectedBuilding.gold[_loc8_]);
                  _loc10_ = int(this.selectedBuilding.token[_loc8_]);
                  break;
               }
               _loc1_++;
            }
         }
         switch(this.selectedBuilding.id)
         {
            case 1:
               _loc5_["lbl_ramen"].text = Central.main.langLib.titleTxt(TitleData.RAMEN);
               _loc4_ = _loc8_ * 10;
               _loc2_ = String(Central.main.langLib.get(131)).replace("[valamount]",String(_loc4_));
               _loc4_ = (_loc8_ + 1) * 10;
               _loc3_ = String(Central.main.langLib.get(131)).replace("[valamount]",String(_loc4_));
               break;
            case 2:
               _loc5_["lbl_hot_spring"].text = Central.main.langLib.titleTxt(TitleData.HOTSPRING);
               _loc4_ = _loc8_ * 30;
               _loc2_ = String(Central.main.langLib.get(134)).replace("[valamount]",String(_loc4_));
               _loc4_ = (_loc8_ + 1) * 30;
               _loc3_ = String(Central.main.langLib.get(134)).replace("[valamount]",String(_loc4_));
               break;
            case 3:
               _loc5_["lbl_temple"].text = Central.main.langLib.titleTxt(TitleData.TEMPLE);
               _loc4_ = _loc8_ * 30;
               _loc2_ = String(Central.main.langLib.get(132)).replace("[valamount]",String(_loc4_));
               _loc4_ = (_loc8_ + 1) * 30;
               _loc3_ = String(Central.main.langLib.get(132)).replace("[valamount]",String(_loc4_));
               break;
            case 4:
               _loc5_["lbl_training_hall"].text = Central.main.langLib.titleTxt(TitleData.TRAININGHALL);
               _loc4_ = _loc8_ * 30;
               _loc2_ = String(Central.main.langLib.get(133)).replace("[valamount]",String(_loc4_));
               _loc4_ = (_loc8_ + 1) * 30;
               _loc3_ = String(Central.main.langLib.get(133)).replace("[valamount]",String(_loc4_));
               break;
            default:
               return;
         }
         if(_loc8_ == 0)
         {
            _loc5_["curLevelTxt"].text = "-";
            _loc2_ = "-";
            _loc9_ = int(this.selectedBuilding.gold[0]);
            _loc10_ = int(this.selectedBuilding.token[0]);
         }
         else
         {
            _loc5_["curLevelTxt"].text = String(_loc8_);
         }
         if(_loc8_ == int(this.selectedBuilding.maxLevel))
         {
            _loc5_["curLevelTxt"].text = Central.main.langLib.get(159);
            _loc3_ = _loc2_;
            _loc5_["nextLevelTxt"].text = Central.main.langLib.get(159);
            _loc5_["nextBuildingMc"].gotoAndStop(_loc8_ + 2);
            _loc5_["currencyIcon"].visible = false;
            _loc5_["lbl_cost"].text = "";
            _loc5_["upgradeGoldTxt"].text = "";
            _loc5_["goldTxt"].text = "";
            _loc5_["lbl_token"].text = "";
            _loc5_["upgradeTokenTxt"].text = "";
            _loc5_["tokenTxt"].text = "";
         }
         else
         {
            _loc5_["nextLevelTxt"].text = String(_loc8_ + 1);
            _loc5_["nextBuildingMc"].gotoAndStop(_loc8_ + 3);
         }
         _loc5_["curFunctionTxt"].text = _loc2_;
         _loc5_["curBuildingMc"].gotoAndStop(_loc8_ + 2);
         _loc5_["nextFunctionTxt"].text = _loc3_;
         if(_loc9_ > 0)
         {
            _loc5_["lbl_cost"].text = Central.main.langLib.titleTxt(TitleData.UPGRADECOST) + ":";
            _loc5_["upgradeGoldTxt"].text = String(_loc9_);
            _loc5_["goldTxt"].text = Central.main.langLib.titleTxt(TitleData.CLANGOLD);
            _loc5_["lbl_token"].text = "";
            _loc5_["upgradeTokenTxt"].text = "";
            _loc5_["tokenTxt"].text = "";
            _loc5_["currencyIcon"].gotoAndStop(1);
         }
         if(_loc10_ > 0)
         {
            _loc5_["lbl_token"].text = Central.main.langLib.titleTxt(TitleData.TOKENREQUIRED) + ":";
            _loc5_["upgradeTokenTxt"].text = String(_loc10_);
            _loc5_["tokenTxt"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOKEN);
            _loc5_["lbl_cost"].text = "";
            _loc5_["upgradeGoldTxt"].text = "";
            _loc5_["goldTxt"].text = "";
            _loc5_["currencyIcon"].gotoAndStop(2);
         }
         if(_loc6_[ClanData.MASTER_ID] == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            if(_loc6_.gold >= _loc9_ && _loc6_.token >= _loc10_)
            {
               if(_loc8_ < int(this.selectedBuilding.maxLevel))
               {
                  Central.main.initButton(_loc5_["upgradeBtn"],this.buildConfirmBox,ButtonData.UPGRADE);
               }
               else
               {
                  Central.main.showInfo(String(Central.main.langLib.get(130)).replace("[valuildingname]",this.selectedBuilding.name));
                  _loc5_["upgradeBtn"].visible = false;
               }
            }
            else
            {
               if(_loc6_.gold < _loc9_)
               {
                  Central.main.initButton(_loc5_["upgradeBtn"],this.buildFailureGold,ButtonData.UPGRADE);
               }
               if(_loc6_.token < _loc10_)
               {
                  Central.main.initButton(_loc5_["upgradeBtn"],this.buildFailureToken,ButtonData.UPGRADE);
               }
            }
         }
         else
         {
            _loc5_["upgradeBtn"].visible = false;
            Central.main.showInfo(Central.main.langLib.get(167));
         }
      }
      
      private function hideBulidingUpgrade(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["buildingUpgradeMc"];
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      private function buildFailureGold(param1:MouseEvent) : void
      {
         Central.main.showOk(Central.main.langLib.get(165),new Function());
      }
      
      private function buildFailureToken(param1:MouseEvent) : void
      {
         Central.main.showOk(Central.main.langLib.get(470),new Function());
      }
      
      private function buildConfirmBox(param1:MouseEvent) : void
      {
         Central.main.showConfirmation(Central.main.langLib.get(764),this.confirmBuild,new Function());
      }
      
      private function confirmBuild() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.getHash(this.selectedBuilding.id);
         Central.main.amfClient.service("ClanManagement.constructBuilding",[Central.main.account.getAccountSessionKey(),_loc1_,this.selectedBuilding.id],this.constructBuildingResponse);
      }
      
      private function constructBuildingResponse(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:uint = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(param1.result)
            {
               _loc5_ = param1.result as int;
               if(_loc5_ == 9)
               {
                  Central.main.showOk(Central.main.langLib.get(501),new Function());
                  return;
               }
            }
            _loc2_ = param1.building_data as Object;
            _loc3_ = Central.clan.getInstance().buildingData;
            Central.clan.getInstance().clanData[ClanData.GOLD] = int(Central.clan.getInstance().clanData[ClanData.GOLD]) - int(this.selectedBuilding.gold[_loc2_.level - 1]);
            Central.clan.getInstance().clanData[ClanData.TOKEN] = int(Central.clan.getInstance().clanData[ClanData.TOKEN]) - int(this.selectedBuilding.token[_loc2_.level - 1]);
            if(_loc3_)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc3_.length)
               {
                  if(int(_loc2_.id) == int(_loc3_[_loc4_].id))
                  {
                     _loc6_ = _loc3_[_loc4_];
                     break;
                  }
                  _loc4_++;
               }
               if(_loc6_)
               {
                  _loc6_.level = int(_loc2_.level);
               }
               else
               {
                  _loc3_.push(_loc2_);
               }
            }
            else
            {
               _loc3_ = [];
               _loc3_.push(_loc2_);
            }
            Central.clan.getInstance().buildingData = _loc3_;
            this.hideBulidingUpgrade();
            this.onBase();
            Central.main.showInfo(Central.main.langLib.get(146));
         }
      }
      
      private function updateClanStatus() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:MovieClip = this["clanStatusMc"];
         var _loc4_:Object = Central.clan.getInstance().clanData;
         var _loc5_:* = Central.main.getMainChar();
         _loc3_["lbl_level"].text = Central.main.langLib.titleTxt(TitleData.LV);
         _loc3_["lbl_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION);
         _loc3_["lbl_member"].text = Central.main.langLib.titleTxt(TitleData.MEMBERS);
         _loc3_["clanNameTxt"].text = _loc4_[ClanData.NAME];
         _loc3_["clanGoldTxt"].text = _loc4_[ClanData.GOLD];
         _loc3_["clanTokenTxt"].text = _loc4_[ClanData.TOKEN];
         _loc3_["reputationTxt"].text = _loc4_[ClanData.REPUTATION];
         var _loc6_:int = int(_loc4_[ClanData.CHARACTER_MAX_STAMINA]);
         _loc3_["memberSlotTxt"].text = _loc4_[ClanData.MEMBER_NUMBER] + " / " + _loc4_[ClanData.MEMBER_SLOTS];
         _loc3_["staminaTxt"].text = _loc4_[ClanData.CHARACTER_STAMINA] + "/" + _loc6_;
         Central.main.initButton(_loc3_["Btn_Mail"],Central.main.popup.showMailbox,ButtonData.MAIL);
         Central.main.initButton(_loc3_["Btn_Rank"],this.gotoAllClan,ButtonData.RANK);
         _loc3_["tickTxt"].text = "+" + String(Central.main.langLib.get(135)).replace("[valamount]",String(30 + int(Central.clan.proc.getAttackerBonus(ClanData.CLAN_STAMINA_BONUS))));
         _loc5_.cloneHead(this.charHead);
         _loc3_["nameTxt"].text = _loc5_.getName();
         _loc3_["headHolder"].addChild(this.charHead);
         _loc1_ = Central.clan.proc.getAttackerBonus(ClanData.CLAN_HP_BONUS) / 100;
         _loc2_ = Central.clan.proc.getAttackerBonus(ClanData.CLAN_CP_BONUS) / 100;
         var _loc7_:int = _loc5_.hp + Math.round(_loc5_.hp * _loc1_);
         var _loc8_:int = _loc5_.maxHP + Math.round(_loc5_.maxHP * _loc1_);
         var _loc9_:int = _loc5_.cp + Math.round(_loc5_.cp * _loc2_);
         var _loc10_:int = _loc5_.maxCP + Math.round(_loc5_.maxCP * _loc2_);
         _loc3_["hpTxt"].text = String(_loc7_) + " / " + String(_loc8_);
         _loc3_["hpBar"].scaleX = 1;
         _loc3_["cpTxt"].text = String(_loc9_) + " / " + String(_loc10_);
         _loc3_["cpBar"].scaleX = 1;
         _loc3_["staminaBar"].scaleX = _loc4_[ClanData.CHARACTER_STAMINA] / _loc6_;
         _loc3_["levelTxt"].text = _loc5_.getLevel();
         _loc3_["goldTxt"].text = _loc5_.getGold();
         _loc3_["tokenTxt"].text = Central.main.account.getAccountBalance();
         _loc3_["prestige"].text = Central.main.clanPrestige;
         _loc3_["prestigeTxt"].text = Central.main.langLib.titleTxt(TitleData.PRESTIGE);
         this.start_Sta_Refresh();
         this.Sta_refreshTimerDisplay_int();
         Central.main.initButton(_loc3_["btn_buystamina"],this.showBuyStamin,null);
      }
      
      private function getClanResponse(param1:Object) : *
      {
         var _loc2_:String = null;
         Central.main.hideAmfLoading();
         if(!Central.main.validateAmfResponse(param1))
         {
            return;
         }
         this.connectingAmf = false;
         if(param1.getclan_key != null)
         {
            this.clanGetKey = String(param1.getclan_key);
         }
         this.Server_Time = param1.server_time;
         var _loc3_:int = param1.result as int;
         if(AppData.lang == AppData.ZH)
         {
            this.clanDate = param1.clan_lang[1];
         }
         else
         {
            this.clanDate = param1.clan_lang[0];
         }
         switch(_loc3_)
         {
            case 0:
               this.gotoAndPlay(this.NO_CLAN_TL);
               break;
            case 1:
               Central.clan.getInstance().clanData = param1.clan_data as Object;
               Central.clan.getInstance().buildingData = param1.building_data as Array;
               if(param1.group_id != null)
               {
                  this.groupId = param1.group_id;
               }
               if(param1.stamina_item != null)
               {
                  this.itemOnigiri = int(param1.stamina_item);
               }
               this.gotoBase();
               break;
            case 2:
               _loc2_ = param1.message;
               Central.main.showOk(_loc2_,this.hide);
               break;
            case 3:
               Central.clan.getInstance().clanData = param1.clan_data as Object;
               Central.clan.getInstance().buildingData = param1.building_data as Array;
               if(param1.group_id != null)
               {
                  this.groupId = param1.group_id;
               }
               if(param1.stamina_item != null)
               {
                  this.itemOnigiri = int(param1.stamina_item);
               }
               this.gotoBase();
         }
         this.remainingTime = param1.remaining_time;
         var _loc4_:Date = new Date();
         this.lastSyncTime = _loc4_.time / 1000;
         Central.main.getInstance().updateClanTimer = this.updateSeasonTimer;
         this.bonusBoardReputationArr[0] = param1.today_reputation;
         this.bonusBoardReputationArr[1] = param1.target_reputation;
         this.bonusBoardReputationArr[2] = param1.extra_reputation;
         this.showBonusBoard = param1.daily_reputation_show;
         Out.debug(this,"this.bonusBoardReputationArr[0]=" + this.bonusBoardReputationArr[0] + ", this.bonusBoardReputationArr[1]=" + this.bonusBoardReputationArr[1] + ", this.bonusBoardReputationArr[2]=" + this.bonusBoardReputationArr[2] + ", this.showBonusBoard=" + this.showBonusBoard);
      }
      
      private function onShowGroupAssignment() : void
      {
         this.stop();
         var _loc1_:String = this.newClanLangArr[this.groupId + 17];
         this["titleTxt"].text = this.newClanLangArr[0];
         this["detail"].htmlText = this.newClanLangArr[1].replace("• " + _loc1_,"<font color=\'#ff0000\'>• " + _loc1_ + "</font>").replace("[division name]",_loc1_);
         this["groupIcon"].gotoAndStop(this.groupId + 1);
         Central.main.showDynamicTooltip(this["groupIcon"],"<font size =\'16\'> " + _loc1_ + " </font>");
         Central.main.initButton(this["btnOk"],this.gotoBase,ButtonData.OK);
      }
      
      private function createClan(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:String = StringUtil.trim(this["clanNameInput"].text);
         if(_loc3_ == null)
         {
            Central.main.showInfo(Central.main.langLib.get(171));
            return;
         }
         if(_loc3_ == "")
         {
            Central.main.showInfo(Central.main.langLib.get(171));
            return;
         }
         if(_loc3_.length > 20)
         {
            Central.main.showInfo(Central.main.langLib.get(150));
            return;
         }
         if(Central.main.account.getAccountBalance() < 400)
         {
            Central.main.showInfo(Central.main.langLib.get(179));
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < CLAN_NAME_FILTERS.length)
         {
            if(TextFilter.regexCheck(CLAN_NAME_FILTERS[_loc2_],_loc3_))
            {
               Central.main.showInfo(String(Central.main.langLib.get(173)).replace("[valclannamefilter]",CLAN_NAME_FILTERS[_loc2_].exec(_loc3_)));
               return;
            }
            _loc2_++;
         }
         Central.main.showConfirmation(Central.main.langLib.get(886),this.confirmCreateClan,new Function());
      }
      
      private function confirmCreateClan() : void
      {
         var _loc1_:String = StringUtil.trim(this["clanNameInput"].text);
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.updateSequence();
         var _loc3_:String = Central.main.getHash(String(Central.main.account.getAccountBalance()));
         Central.main.amfClient.service("ClanManagement.createClan",[Central.main.account.getAccountSessionKey(),_loc2_,_loc3_,_loc1_,Central.main.account.getAccountBalance()],this.createClanResponse);
      }
      
      private function createClanResponse(param1:Object) : *
      {
         Central.main.hideAmfLoading();
         if(!Central.main.validateAmfResponse(param1))
         {
            return;
         }
         this.connectingAmf = false;
         this.itemOnigiri = param1.stamina_item;
         var _loc2_:int = param1.result as int;
         if(_loc2_ == 1)
         {
            Central.main.showInfo(Central.main.langLib.get(172));
            return;
         }
         if(_loc2_ == 2)
         {
            Central.main.showOk(Central.main.langLib.get(1792)[8],this.hide);
            return;
         }
         if(_loc2_ == 0)
         {
            Central.main.account.balance = Central.main.account.getAccountBalance() - 400;
            Central.clan.getInstance().clanData = param1.clan_data as Object;
            Central.clan.getInstance().buildingData = null;
            if(param1.group_id != null)
            {
               this.groupId = param1.group_id;
               this.gotoBase();
            }
            else
            {
               this.gotoAndPlay(this.BASE_TL);
            }
            this.Server_Time = param1.server_time;
            return;
         }
      }
      
      private function onBattleList() : void
      {
         this.stop();
         var _loc1_:MovieClip = this["warListMc"];
         this.updateWarList();
         Central.main.initButton(_loc1_["searchBtn"],this.searchClan,ButtonData.SEARCH);
         Central.main.initButton(_loc1_["backBtn"],this.backButton2,ButtonData.CLEAR);
         _loc1_["backBtn"].visible = false;
         _loc1_["searchTxt"].restrict = "0-9";
      }
      
      private function backButton2(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["warListMc"];
         _loc2_["searchBtn"].visible = true;
         _loc2_["backBtn"].visible = false;
         _loc2_["searchTxt"].text = "";
         this.loadWarList(param1);
      }
      
      private function searchClan(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["warListMc"];
         var _loc3_:String = StringUtil.trim(_loc2_["searchTxt"].text);
         if(_loc3_ == null)
         {
            Central.main.showInfo(Central.main.langLib.get(169));
            return;
         }
         if(_loc3_.length == 0)
         {
            Central.main.showInfo(Central.main.langLib.get(169));
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc4_:String = Central.main.getHash(_loc3_);
         Central.main.amfClient.service("ClanWar.searchClan",[Central.main.account.getAccountSessionKey(),_loc4_,_loc3_],this.searchClanResponse);
      }
      
      private function searchClanResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            if(param1.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            _loc2_ = param1.result as int;
            _loc3_ = this["warListMc"];
            switch(_loc2_)
            {
               case 0:
                  Central.main.showInfo(Central.main.langLib.get(149));
                  break;
               case 1:
                  this.warList = param1.war_list as Array;
                  this.battleListPage = 1;
                  this.onBattleList();
                  _loc3_["searchBtn"].visible = false;
                  _loc3_["backBtn"].visible = true;
                  break;
               case 2:
                  _loc4_ = int(param1.clan_id);
                  _loc5_ = param1.clan_name;
                  Central.main.showInfo(String(String(Central.main.langLib.get(175)).replace("[valclanname]",_loc5_)).replace("[valclanid]",_loc4_));
            }
         }
      }
      
      private function loadWarList(param1:MouseEvent = null) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.getWarList",[Central.main.account.getAccountSessionKey()],this.getWarListResponse);
      }
      
      private function getWarListResponse(param1:Object) : *
      {
         Central.main.hideAmfLoading();
         if(!Central.main.validateAmfResponse(param1))
         {
            return;
         }
         this.connectingAmf = false;
         if(param1.quit_clan)
         {
            this.membershipRemoved();
            return;
         }
         var _loc2_:int = param1.result as int;
         switch(_loc2_)
         {
            case 0:
               break;
            case 1:
               this.warList = param1.war_list as Array;
               this.warList.sortOn("reputation",Array.NUMERIC | Array.DESCENDING);
               Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] = int(param1.character_stamina);
               if(int(Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA]) < 10)
               {
                  Central.main.showInfo(Central.main.langLib.get(178));
               }
               this.battleListPage = 1;
               this.gotoWarList();
         }
      }
      
      private function updateWarList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         this.stop();
         var _loc3_:MovieClip = this["warListMc"];
         _loc3_.gotoAndStop(Timeline.SHOW);
         var _loc4_:uint = 0;
         var _loc5_:uint = 9;
         _loc3_["closeBtn"].addEventListener(MouseEvent.CLICK,this.gotoBase);
         _loc3_["lbl_clan_battle"].text = Central.main.langLib.titleTxt(TitleData.CLANBATTLE);
         _loc3_["totalTxt"].text = Central.main.langLib.titleTxt(TitleData.CLANIDSEARCH) + ": ";
         _loc3_["lbl_clan_fight"].text = Central.main.langLib.get(104);
         _loc3_["lbl_id"].text = Central.main.langLib.titleTxt(TitleData.CLANID);
         _loc3_["lbl_name"].text = Central.main.langLib.titleTxt(TitleData.CLANNAME);
         _loc3_["lbl_master"].text = Central.main.langLib.titleTxt(TitleData.CLANMASTER);
         _loc3_["lbl_member"].text = Central.main.langLib.titleTxt(TitleData.TOTALMEMBER);
         _loc3_["lbl_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION);
         this.updateClanStatus();
         this.battleListTotalPage = Math.ceil(this.warList.length / _loc5_);
         var _loc6_:int = int(this.battleListPage * _loc5_);
         if(this.warList.length < _loc6_)
         {
            _loc6_ = int(this.warList.length);
         }
         _loc1_ = 0;
         while(_loc1_ < _loc5_)
         {
            _loc2_ = _loc3_["clan_" + String(_loc1_ + 1)];
            _loc2_.visible = false;
            _loc2_.buttonMode = false;
            _loc2_.gotoAndStop(Timeline.IDLE);
            _loc2_.removeEventListener(MouseEvent.CLICK,this.selectClanMember);
            _loc2_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            _loc2_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            _loc1_++;
         }
         _loc1_ = (this.battleListPage - 1) * _loc5_;
         while(_loc1_ < _loc6_)
         {
            _loc2_ = _loc3_["clan_" + String(_loc4_ + 1)];
            _loc4_++;
            if(this.warList[_loc1_])
            {
               _loc2_.clanId = this.warList[_loc1_].id;
               _loc2_.clanData = this.warList[_loc1_];
               _loc2_["idTxt"].text = this.warList[_loc1_][ClanData.ID];
               _loc2_["nameTxt"].text = this.warList[_loc1_][ClanData.NAME];
               _loc2_["masterNameTxt"].text = this.warList[_loc1_][ClanData.MASTER_NAME];
               _loc2_["totalMemberTxt"].text = this.warList[_loc1_][ClanData.MEMBER_NUMBER] + " / " + this.warList[_loc1_][ClanData.MEMBER_SLOTS];
               _loc2_["reputationTxt"].text = this.warList[_loc1_][ClanData.REPUTATION];
               _loc2_.visible = true;
               if(int(Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA]) >= 10)
               {
                  _loc2_.buttonMode = true;
                  _loc2_.addEventListener(MouseEvent.CLICK,this.selectClanMember);
                  _loc2_.addEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
                  _loc2_.addEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
               }
            }
            _loc1_++;
         }
         _loc3_["pageTxt"].text = this.battleListPage + " / " + this.battleListTotalPage;
         _loc3_["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changeBattleListPage);
         _loc3_["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changeBattleListPage);
         Central.main.initButton(_loc3_["fightBtn"],this.onClickWar,ButtonData.FIGHT);
      }
      
      private function MouseOverClanMember(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         _loc2_.gotoAndStop("selected");
      }
      
      private function MouseOutClanMember(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      private function selectClanMember(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 0;
         var _loc5_:uint = 9;
         var _loc6_:MovieClip = this["warListMc"];
         _loc2_ = 0;
         while(_loc2_ < _loc5_)
         {
            _loc3_ = _loc6_["clan_" + String(_loc2_ + 1)];
            _loc3_.gotoAndStop(Timeline.IDLE);
            if(!_loc3_.hasEventListener(MouseEvent.MOUSE_OVER))
            {
               _loc3_.addEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            }
            if(!_loc3_.hasEventListener(MouseEvent.MOUSE_OUT))
            {
               _loc3_.addEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            }
            _loc2_++;
         }
         var _loc7_:MovieClip = MovieClip(param1.currentTarget);
         if(_loc7_.currentLabel == Timeline.IDLE)
         {
            _loc7_.gotoAndStop("selected");
            _loc7_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            _loc7_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
         }
         else
         {
            _loc7_.gotoAndStop(Timeline.IDLE);
         }
      }
      
      private function changeBattleListPage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               --this.battleListPage;
               if(this.battleListPage <= 0)
               {
                  this.battleListPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.battleListPage;
               if(this.battleListPage > this.battleListTotalPage)
               {
                  this.battleListPage = this.battleListTotalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateWarList();
      }
      
      private function onClickWar(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 9;
         var _loc5_:MovieClip = this["warListMc"];
         var _loc6_:uint = 0;
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc3_ = _loc5_["clan_" + String(_loc2_ + 1)];
            if(_loc3_.currentLabel != Timeline.IDLE)
            {
               Central.clan.getInstance().battleClanData = _loc3_.clanData;
               this.battleClanId = _loc3_.clanId;
               this.mvBase1S = this.mvTotalSamples;
               this.mvBase1D = this.mvTotalDist;
               this.mvSeg1S = 0;
               this.mvSeg1D = 0;
               this.mvBase2S = this.mvTotalSamples;
               this.mvBase2D = this.mvTotalDist;
               _loc6_++;
               this.loadBattleMemberList();
            }
            _loc2_++;
         }
         if(_loc6_ == 0)
         {
            Central.main.showInfo(Central.main.langLib.get(162));
         }
      }
      
      private function loadBattleMemberList() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanWar.getMemberList",[Central.main.account.getAccountSessionKey()],this.gotBattleMemberList);
      }
      
      private function gotBattleMemberList(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            if(param1.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            _loc2_ = int(param1.result);
            switch(_loc2_)
            {
               case 0:
                  Central.main.showInfo(Central.main.langLib.get(161));
                  this.battleMemberList = [];
                  break;
               case 1:
                  this.battleMemberList = GF.objectToArray(param1.clan_members as Object);
            }
            _loc3_ = this["warListMc"];
            _loc3_.gotoAndPlay(this.TL_MEMBER_LIST);
         }
      }
      
      public function onBattleMemberList() : void
      {
         var _loc1_:MovieClip = this["warListMc"];
         _loc1_.stop();
         this.selectedBattleMembers = [];
         this.selectedBattleMembersName = [];
         this.memberListPage = 1;
         this.updateBattleMemberList();
         Central.main.initButton(_loc1_["fightBtn"],this.showBattleSelect,ButtonData.TEAMUP);
         _loc1_["lbl_recruit_message"].text = Central.main.langLib.get(114);
         _loc1_["lbl_recruited"].text = Central.main.langLib.titleTxt(TitleData.MEMBERRECRUITED) + ":";
         _loc1_["lbl_recruit"].text = Central.main.langLib.titleTxt(TitleData.RECRUITCLANMEMBER);
         _loc1_["lbl_recruit_name"].text = Central.main.langLib.titleTxt(TitleData.NAME);
         _loc1_["lbl_recruit_level"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc1_["lbl_recruit_stamina"].text = Central.main.langLib.titleTxt(TitleData.STAMINA);
         _loc1_["lbl_recruit_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION);
         if(this.battleMemberList.length == 0)
         {
            this.showBattleSelect();
         }
         Central.main.initButton(_loc1_["backPageBtn"],this.backPage,ButtonData.BACK);
      }
      
      private function backPage(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["warListMc"];
         _loc2_.gotoAndStop(1);
         _loc2_["fightBtn"].gotoAndStop(1);
         _loc2_["backBtn"].gotoAndStop(1);
         _loc2_["searchBtn"].gotoAndStop(1);
         this.loadWarList(param1);
      }
      
      private function updateBattleMemberList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = this["warListMc"];
         var _loc5_:uint = 10;
         this.memberListTotalPage = Math.ceil(this.battleMemberList.length / _loc5_);
         var _loc6_:int = int(this.memberListPage * _loc5_);
         _loc4_["lbl_recruit_name"].text = Central.main.langLib.titleTxt(TitleData.NAME);
         _loc4_["lbl_recruit_level"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc4_["lbl_recruit_stamina"].text = Central.main.langLib.titleTxt(TitleData.STAMINA);
         _loc4_["lbl_recruit_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION);
         if(this.battleMemberList.length < _loc6_)
         {
            _loc6_ = int(this.battleMemberList.length);
         }
         _loc1_ = 0;
         while(_loc1_ < _loc5_)
         {
            _loc3_ = _loc4_["member_" + String(_loc1_ + 1)];
            _loc3_.visible = false;
            _loc3_.removeEventListener(MouseEvent.CLICK,this.selectBattleMember);
            _loc3_["nameTxt"].text = "";
            _loc3_["levelTxt"].text = "";
            _loc3_["staminaTxt"].text = "";
            _loc3_["reputationTxt"].text = "";
            _loc1_++;
         }
         _loc1_ = (this.memberListPage - 1) * _loc5_;
         while(_loc1_ < _loc6_)
         {
            _loc3_ = _loc4_["member_" + String(_loc2_ + 1)];
            _loc2_++;
            if(this.battleMemberList[_loc1_])
            {
               _loc3_.memberId = this.battleMemberList[_loc1_].id;
               _loc3_.memberData = this.battleMemberList[_loc1_];
               _loc3_["nameTxt"].text = String(this.battleMemberList[_loc1_].name);
               _loc3_["levelTxt"].text = String(this.battleMemberList[_loc1_].level);
               _loc3_["staminaTxt"].text = String(this.battleMemberList[_loc1_].stamina);
               _loc3_["reputationTxt"].text = String(this.battleMemberList[_loc1_].reputation_gain);
               _loc3_.buttonMode = true;
               _loc3_.addEventListener(MouseEvent.CLICK,this.selectBattleMember);
               _loc3_.visible = true;
               if(this.selectedBattleMembers.indexOf(this.battleMemberList[_loc1_].id) >= 0)
               {
                  _loc3_.gotoAndStop("selected");
               }
               else
               {
                  _loc3_.gotoAndStop(Timeline.IDLE);
               }
            }
            _loc1_++;
         }
         _loc4_["pageTxt"].text = this.memberListPage + " / " + this.memberListTotalPage;
         _loc4_["prevPageBtn"].removeEventListener(MouseEvent.CLICK,this.changeBattleListPage);
         _loc4_["nextPageBtn"].removeEventListener(MouseEvent.CLICK,this.changeBattleListPage);
         _loc4_["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changeBattleMemberPage);
         _loc4_["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changeBattleMemberPage);
         _loc4_["txt_memberRecruited"].text = this.selectedBattleMembers.length;
      }
      
      private function changeBattleMemberPage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               --this.memberListPage;
               if(this.memberListPage <= 0)
               {
                  this.memberListPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.memberListPage;
               if(this.memberListPage > this.memberListTotalPage)
               {
                  this.memberListPage = this.memberListTotalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateBattleMemberList();
      }
      
      private function selectBattleMember(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = MovieClip(param1.currentTarget);
         var _loc4_:MovieClip = this["warListMc"];
         if(_loc3_.currentLabel == Timeline.IDLE)
         {
            if(this.selectedBattleMembers.length >= 2)
            {
               Central.main.showInfo(Central.main.langLib.get(174));
               return;
            }
            this.selectedBattleMembers.push(_loc3_.memberId);
            this.selectedBattleMembersName.push(_loc3_.memberId + "," + _loc3_["nameTxt"].text);
            _loc3_.gotoAndStop("selected");
            _loc4_["txt_memberRecruited"].text = this.selectedBattleMembers.length;
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < this.selectedBattleMembers.length)
            {
               if(this.selectedBattleMembers[_loc2_] == _loc3_.memberId)
               {
                  this.selectedBattleMembers.splice(_loc2_,1);
                  break;
               }
               _loc2_++;
            }
            _loc2_ = 0;
            while(_loc2_ < this.selectedBattleMembersName.length)
            {
               if(this.selectedBattleMembersName[_loc2_] == _loc3_.memberId + "," + _loc3_["nameTxt"].text)
               {
                  this.selectedBattleMembersName.splice(_loc2_,1);
                  break;
               }
               _loc2_++;
            }
            _loc3_.gotoAndStop(Timeline.IDLE);
            _loc4_["txt_memberRecruited"].text = this.selectedBattleMembers.length;
         }
      }
      
      private function showBattleSelect(param1:MouseEvent = null) : void
      {
         if(param1 != null)
         {
            this.fightBtnClickX = param1.stageX;
            this.fightBtnClickY = param1.stageY;
            this.mvSeg1S = this.mvTotalSamples - this.mvBase1S;
            this.mvSeg1D = this.mvTotalDist - this.mvBase1D;
            this.mvBase2S = this.mvTotalSamples;
            this.mvBase2D = this.mvTotalDist;
         }
         var _loc2_:MovieClip = this["battleSelectMc"];
         _loc2_.gotoAndStop(Timeline.SHOW);
         _loc2_["txt_OpponentClanName"].text = String(Central.clan.proc.battleClanData[ClanData.NAME]);
         _loc2_["lbl_battle_select"].text = Central.main.langLib.titleTxt(TitleData.BATTLESELECT);
         _loc2_["lbl_control"].text = Central.main.langLib.get(105);
         _loc2_["lbl_system"].text = Central.main.langLib.get(113);
         var _loc3_:String = "";
         var _loc4_:String = "";
         if(this.selectedBattleMembers[0] != null)
         {
            _loc3_ = this.selectedBattleMembersName[0];
            _loc3_ = _loc3_.replace(this.selectedBattleMembers[0] + ",","");
         }
         if(this.selectedBattleMembers[1] != null)
         {
            _loc4_ = this.selectedBattleMembersName[1];
            _loc4_ = _loc4_.replace(this.selectedBattleMembers[1] + ",","");
         }
         _loc2_["txt_MemberName1"].text = _loc3_;
         _loc2_["txt_MemberName2"].text = _loc4_;
         Central.main.initButton(_loc2_["manualBtn"],this.startManualBattle,ButtonData.MANUALBATTLE);
         _loc2_["manualBtn"].visible = true;
         Central.main.initButton(_loc2_["quickBtn"],this.startQuickBattle,ButtonData.QUICKBATTLE);
         if(this.battleMemberList.length == 0)
         {
            Central.main.initButton(_loc2_["btn_backtoRecruitmember"],this.gotoBase,ButtonData.BACKTORECRUITMEMBER);
         }
         else
         {
            Central.main.initButton(_loc2_["btn_backtoRecruitmember"],this.hideBattleSelect,ButtonData.BACKTORECRUITMEMBER);
         }
         Central.main.beginLatencySample();
      }
      
      private function hideBattleSelect(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["battleSelectMc"];
         Central.main.endLatencySample();
         _loc2_.gotoAndPlay(Timeline.IDLE);
      }
      
      public function onBattleSelect() : void
      {
         var _loc1_:MovieClip = this["battleSelectMc"];
         _loc1_.stop();
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.gotoBase);
         Central.main.initButton(_loc1_["manualBtn"],this.startManualBattle,ButtonData.MANUALBATTLE);
         _loc1_["manualBtn"].visible = true;
         Central.main.initButton(_loc1_["quickBtn"],this.startQuickBattle,ButtonData.QUICKBATTLE);
         Central.main.beginLatencySample();
      }
      
      private function latencyBegin() : void
      {
         try
         {
            Central.main.beginLatencySample();
         }
         catch(e:Error)
         {
         }
      }
      
      private function latencyEnd() : void
      {
         try
         {
            Central.main.endLatencySample();
         }
         catch(e:Error)
         {
         }
      }
      
      private function latencyBlock() : Boolean
      {
         try
         {
            return Central.main.applyLatencyGrade();
         }
         catch(e:Error)
         {
         }
         return false;
      }
      
      private function latencyTag() : int
      {
         try
         {
            return Central.main.latencyToken();
         }
         catch(e:Error)
         {
         }
         return 0;
      }
      
      private function startManualBattle(param1:MouseEvent) : void
      {
         var bg:MovieClip = null;
         var evt:MouseEvent = param1;
         if(evt != null)
         {
            this.battleBtnClickX = evt.stageX;
            this.battleBtnClickY = evt.stageY;
            this.finalizeMoveTrack();
         }
         if(this.latencyBlock())
         {
            return;
         }
         this.latencyEnd();
         this.quickBattle = false;
         this.recruitCharacters();
         try
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CLAN,"Manual","Fight");
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING - CLAN FIGHT :: " + err.message);
         }
         bg = Central.main.getLib("MC_Clan_Battle_BG");
         bg.name = "";
         Central.battle.setBattleBg(bg);
      }
      
      private function startQuickBattle(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         if(evt != null)
         {
            this.battleBtnClickX = evt.stageX;
            this.battleBtnClickY = evt.stageY;
            this.finalizeMoveTrack();
         }
         if(this.latencyBlock())
         {
            return;
         }
         this.latencyEnd();
         try
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CLAN,"Quick","Fight");
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING - CLAN FIGHT :: " + err.message);
         }
         this.quickBattle = true;
         this.recruitCharacters();
      }
      
      private function recruitCharacters() : void
      {
         var _loc1_:uint = 0;
         if(Central.main.clanServerVersion != null && Central.main.clanServerVersion != "" && Central.main.clanServerVersion != ClanPanel.CLAN_VERSION)
         {
            Central.main.onError("100","Please clear your browser cache and reload the game to get the latest update.");
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         this.selectedMemberStr = null;
         _loc1_ = 0;
         while(_loc1_ < this.selectedBattleMembers.length)
         {
            if(this.selectedMemberStr == null)
            {
               this.selectedMemberStr = String(this.selectedBattleMembers[_loc1_]);
            }
            else
            {
               this.selectedMemberStr += "," + String(this.selectedBattleMembers[_loc1_]);
            }
            _loc1_++;
         }
         this.dbChars = [];
         this.recruitQueue = this.selectedBattleMembers.slice();
         this.getRecruitedCharacters();
      }
      
      private function getRecruitedCharacters() : void
      {
         var _loc1_:int = 0;
         if(this.recruitQueue.length > 0)
         {
            _loc1_ = int(this.recruitQueue.shift());
            Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Central.main.account.getAccountSessionKey(),_loc1_],this.gotRecruitedCharacters);
         }
         else
         {
            Central.main.partyMembers = null;
            if(this.dbChars.length > 0)
            {
               Central.main.recruitFriends(this.dbChars,this.getDefender);
            }
            else
            {
               this.getDefender();
            }
         }
      }
      
      private function gotRecruitedCharacters(param1:Object) : void
      {
         var _loc2_:* = undefined;
         if(!Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            return;
         }
         _loc2_ = Central.main.dataParser.parseRawCharacter(param1.result,true);
         Central.main.applyProfileFromRaw(_loc2_,param1.result.character_skill_profiles,"clan");
         this.dbChars.push(_loc2_);
         this.getRecruitedCharacters();
      }
      
      private function getDefender() : void
      {
         if(this.selectedMemberStr == null)
         {
            this.selectedMemberStr = "";
         }
         var _loc1_:String = String(this.battleClanId) + this.selectedMemberStr + Central.main.account.getAccountSessionKey();
         this.getDefenderHash(Central.main.getHash(_loc1_));
      }
      
      private function getDefenderHash(param1:String) : void
      {
         var _loc2_:String = this.memberSig();
         var _loc3_:int = this.battleMemberList != null && this.battleMemberList.length > 0 ? 0 : 1;
         Central.main.amfClient.service("ClanWar.getBattleDefender",[Central.main.account.getAccountSessionKey(),Central.main.updateSequence(),param1,this.battleClanId,Central.clan.proc.battleClanData[ClanData.NAME],this.selectedMemberStr,this.quickBattle,Central.main.latencyToken(),_loc2_,ClanPanel.CLAN_VERSION,Central.main.clanChainKey,this.clanGetKey,this.fightBtnClickX,this.fightBtnClickY,this.battleBtnClickX,this.battleBtnClickY,_loc3_,this.moveTrackStr],this.gotDefender);
         this.fightBtnClickX = -1;
         this.fightBtnClickY = -1;
         this.battleBtnClickX = -1;
         this.battleBtnClickY = -1;
         this.moveTrackStr = "";
      }
      
      private function memberSig() : String
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         try
         {
            _loc1_ = Central.main.crv;
            _loc2_ = Central.main.crn;
            if(_loc1_ == null || _loc1_.length == 0 || _loc2_ == null || _loc2_.length == 0)
            {
               return "";
            }
            _loc1_ = Central.main.uiTrim(_loc1_,_loc2_);
            _loc1_ = Central.main.uiScaleC(_loc1_,_loc2_);
            _loc1_ = Central.main.getMainMc().emuMixC(_loc1_,_loc2_);
            return this.memberHex(_loc1_);
         }
         catch(e:Error)
         {
         }
         return "";
      }
      
      private function memberHex(param1:String) : String
      {
         var _loc2_:String = "";
         var _loc3_:String = null;
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc3_ = param1.charCodeAt(_loc4_).toString(16);
            if(_loc3_.length < 2)
            {
               _loc3_ = "0" + _loc3_;
            }
            _loc2_ += _loc3_;
            _loc4_++;
         }
         return _loc2_;
      }
      
      private function gotDefender(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(!Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            return;
         }
         if(param1.clan_chain != null)
         {
            Central.main.clanChainKey = Central.main.decChain(String(param1.clan_chain));
         }
         if(param1.village)
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            this.backToVillage();
            return;
         }
         if(param1.quit_clan)
         {
            Central.main.hideAmfLoading();
            this.membershipRemoved();
            return;
         }
         if(param1.defender_dismiss)
         {
            Central.main.hideAmfLoading();
            Central.main.showOk(Central.main.langLib.get(1792)[10],this.clanRemoved);
            return;
         }
         if(param1.recruiter_quit)
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            Central.main.showOk(Central.main.langLib.get(1792)[13],this.recruitMemberQuit);
            return;
         }
         if(param1.captcha_required)
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
            {
               Central.main.getMainMc().showWebView({"action":"show_captcha"});
            }
            else
            {
               ExternalInterface.call("eval","parent.postMessage({action: \'show_captcha\'}, \'*\');");
            }
            return;
         }
         this.defenderData = [];
         Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] = int(Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA]) - 10;
         var _loc3_:int = int(param1.result);
         this.prestigeGain = param1.prestige_gain;
         this.BattleWin = false;
         if(param1.show_captcha)
         {
            if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
            {
               Central.main.getMainMc().showWebView({"action":"show_captcha"});
            }
            else
            {
               ExternalInterface.call("eval","parent.postMessage({action: \'show_captcha\'}, \'*\');");
            }
         }
         switch(_loc3_)
         {
            case 0:
               Central.main.hideAmfLoading();
               this.connectingAmf = false;
               this.repGain = int(param1.rep_gain);
               this.BattleWin = true;
               Central.clan.proc.clanData[ClanData.REPUTATION] = int(Central.clan.proc.clanData[ClanData.REPUTATION]) + this.repGain;
               String(Central.main.langLib.get(163)).replace("[valrepgain]",String(this.repGain));
               this.showBattleResult();
               this.gotoBase();
               break;
            case 1:
               Central.main.startBattleId = String(param1.battle_id);
               this.defenders = param1.defenders as Array;
               Central.clan.proc.battleBuildingData = param1.building_data as Array;
               this.getDefenderProfile();
               break;
            case 2:
               Central.main.hideAmfLoading();
               this.connectingAmf = false;
               _loc2_ = int(param1.battle_result);
               switch(_loc2_)
               {
                  case 1:
                     this.BattleWin = true;
                     this.repGain = int(param1.rep_gain);
                     Central.clan.proc.clanData[ClanData.REPUTATION] = int(Central.clan.proc.clanData[ClanData.REPUTATION]) + this.repGain;
                     Central.main.showInfo(Central.main.langLib.get(183));
                     break;
                  case 2:
                     this.repGain = 0;
                     Central.main.showInfo(Central.main.langLib.get(180));
               }
               this.showBattleResult();
               this.gotoBase();
         }
      }
      
      private function getDefenderProfile() : void
      {
         var _loc1_:String = null;
         if(this.defenders.length > 0)
         {
            _loc1_ = this.defenders.shift();
            Central.main.amfClient.service("CharacterDAO.getCharacterProfileById",[Central.main.account.getAccountSessionKey(),_loc1_],this.procDefenderProfile);
         }
         else
         {
            this.connectingAmf = false;
            Central.battle.subType = BattleData.SUBTYPE_CLAN;
            if(Central.skillProfiles != null && Central.skillProfiles["clan"] != null)
            {
               Central.main.getMainChar().setSkillList((Central.skillProfiles["clan"] as Array).concat());
            }
            Central.main.initChallenge(this.defenderData);
            Central.main.getInstance().updateClanTimer = null;
         }
      }
      
      private function procDefenderProfile(param1:Object) : void
      {
         if(!Central.main.validateAmfResponse(param1))
         {
            return;
         }
         var _loc2_:* = Central.main.dataParser.parseRawCharacter(param1.result,true);
         Central.main.applyProfileFromRaw(_loc2_,param1.result.character_skill_profiles,"clan");
         var _loc3_:Object = param1.pet_data as Object;
         var _loc4_:Object = {};
         _loc4_.dbChar = _loc2_;
         _loc4_.petData = _loc3_;
         this.defenderData.push(_loc4_);
         this.getDefenderProfile();
      }
      
      private function showBattleResult() : void
      {
         var _loc1_:MovieClip = this["battleResultMc"];
         _loc1_.gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideBattleResult(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["battleResultMc"];
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      public function onBattleResult() : void
      {
         var _loc1_:MovieClip = this["battleResultMc"];
         _loc1_.stop();
         _loc1_["lbl_battle_result"].text = Central.main.langLib.titleTxt(TitleData.BATTLERESULT);
         _loc1_["lbl_win"].text = Central.main.langLib.titleTxt(TitleData.WIN);
         _loc1_["lbl_lose"].text = Central.main.langLib.titleTxt(TitleData.LOSE);
         _loc1_["lbl_win_repu"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION) + ":";
         _loc1_["lbl_lose_repu"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION) + ":";
         Central.main.partyMembers = null;
         if(this.BattleWin)
         {
            _loc1_["winClanTxt"].text = Central.clan.proc.clanData.name;
            _loc1_["loseClanTxt"].text = Central.clan.proc.battleClanData.name;
            _loc1_["winRepTxt"].text = String(this.repGain);
            _loc1_["SelfWinRepTxt"].text = String(this.prestigeGain);
            Central.main.clanPrestige += this.prestigeGain;
            _loc1_["loseRepTxt"].text = "-";
            _loc1_["selfLoseRepTxt"].text = "-";
            _loc1_["winTotalRepTxt"].text = String(Central.clan.proc.clanData.reputation);
            _loc1_["loseTotalRepTxt"].text = String(Central.clan.proc.battleClanData.reputation);
         }
         else
         {
            _loc1_["winClanTxt"].text = Central.clan.proc.battleClanData.name;
            _loc1_["loseClanTxt"].text = Central.clan.proc.clanData.name;
            _loc1_["winRepTxt"].text = "0";
            _loc1_["SelfWinRepTxt"].text = "-";
            Central.main.clanPrestige += this.prestigeGain;
            _loc1_["loseRepTxt"].text = "-";
            _loc1_["selfLoseRepTxt"].text = String(this.prestigeGain);
            _loc1_["winTotalRepTxt"].text = String(Central.clan.proc.battleClanData.reputation);
            _loc1_["loseTotalRepTxt"].text = String(Central.clan.proc.clanData.reputation);
         }
         _loc1_["okBtn"].addEventListener(MouseEvent.CLICK,this.hideBattleResult);
      }
      
      private function gotoCHProfile(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:MovieClip = this["clanHallMc"];
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.amfClient.service("ClanService.getClanHallData",[Central.main.account.getAccountSessionKey()],this.getClanHallDataResponse);
      }
      
      private function getClanHallDataResponse(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            if(param1.status == 1)
            {
               Central.clan.getInstance().clanData[ClanData.GOLD] = param1.result.clan_gold;
               Central.clan.getInstance().clanData[ClanData.TOKEN] = param1.result.clan_token;
               Central.clan.getInstance().clanData[ClanData.MEMBER_NUMBER] = param1.result.member_number;
               _loc2_ = this["clanHallMc"];
               _loc2_.gotoAndStop("profile");
               if(this.selectedCHTab)
               {
                  this.selectedCHTab.gotoAndStop("unselect");
               }
               this.selectedCHTab = _loc2_["profileBtn"];
               this.setTab();
               this.selectedCHTab.gotoAndStop("select");
               Central.main.hideAmfLoading();
            }
         }
      }
      
      private function gotoCHAnnouncement(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"];
         _loc2_.gotoAndStop("announcement");
         if(this.selectedCHTab)
         {
            this.selectedCHTab.gotoAndStop("unselect");
         }
         this.selectedCHTab = _loc2_["announcementBtn"];
         this.setTab();
         this.selectedCHTab.gotoAndStop("select");
      }
      
      private function gotoCHMemberList(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"];
         _loc2_.gotoAndPlay(this.TL_MEMBER_LIST);
         if(this.selectedCHTab)
         {
            this.selectedCHTab.gotoAndStop("unselect");
         }
         this.selectedCHTab = _loc2_["memberListBtn"];
         this.setTab();
         this.selectedCHTab.gotoAndStop("select");
      }
      
      private function gotoCHHistory() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"];
         _loc1_.gotoAndStop("history");
         if(this.selectedCHTab)
         {
            this.selectedCHTab.gotoAndStop("unselect");
         }
         this.selectedCHTab = _loc1_["logBtn"];
         this.setTab();
         this.selectedCHTab.gotoAndStop("select");
      }
      
      private function onClanHall() : void
      {
         this.stop();
         this.gotoCHProfile();
      }
      
      public function onClanProfile() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"];
         var _loc2_:Object = Central.clan.getInstance().clanData;
         this.clickInviteFrom = this.CLAN_HALL_TL;
         _loc1_.stop();
         _loc1_["groupIcon"].visible = false;
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideClanHall);
         _loc1_["lbl_clan_id"].text = Central.main.langLib.titleTxt(TitleData.CLANID) + ":";
         _loc1_["lbl_clan_name"].text = Central.main.langLib.titleTxt(TitleData.CLANNAME) + ":";
         _loc1_["lbl_clan_gold"].text = Central.main.langLib.titleTxt(TitleData.CLANGOLD) + ":";
         _loc1_["lbl_clan_master"].text = Central.main.langLib.titleTxt(TitleData.CLANMASTER) + ":";
         _loc1_["lbl_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION) + ":";
         _loc1_["lbl_total_member"].text = Central.main.langLib.titleTxt(TitleData.TOTALMEMBER) + ":";
         _loc1_["clanTokenTitle"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOKEN) + ":";
         _loc1_["lbl_ramen"].text = Central.main.langLib.titleTxt(TitleData.RAMEN);
         _loc1_["lbl_temple"].text = Central.main.langLib.titleTxt(TitleData.TRAININGHALL);
         _loc1_["lbl_hot_spring"].text = Central.main.langLib.titleTxt(TitleData.HOTSPRING);
         _loc1_["lbl_training_hall"].text = Central.main.langLib.titleTxt(TitleData.TEMPLE);
         _loc1_["nameTxt"].text = _loc2_[ClanData.NAME];
         _loc1_["idTxt"].text = _loc2_[ClanData.ID];
         _loc1_["masterNameTxt"].text = _loc2_[ClanData.MASTER_NAME];
         _loc1_["goldTxt"].text = _loc2_[ClanData.GOLD];
         _loc1_["reputationTxt"].text = _loc2_[ClanData.REPUTATION];
         _loc1_["memberTxt"].text = _loc2_[ClanData.MEMBER_NUMBER] + " / " + _loc2_[ClanData.MEMBER_SLOTS];
         _loc1_["tokenTxt"].text = _loc2_[ClanData.TOKEN];
         Central.main.initButton(_loc1_["donateBtn"],this.showDonateGold,ButtonData.DONATE);
         Central.main.initButton(_loc1_["donateTokenBtn"],this.showDonateToken,ButtonData.DONATETOKEN);
         _loc1_["profileBtn"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.PROFILE);
         this.selectedCHTab = _loc1_["profileBtn"];
         this.setTab();
         _loc1_["announcementBtn"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.ANNOUNCEMENT);
         _loc1_["announcementBtn"].gotoAndStop("unselect");
         _loc1_["memberListBtn"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.MEMBERLIST);
         _loc1_["memberListBtn"].gotoAndStop("unselect");
         _loc1_["logBtn"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.HISTORY);
         _loc1_["logBtn"].gotoAndStop("unselect");
         Central.main.initButton(_loc1_["rewardBtn"],this.showReward,ButtonData.REWARD);
         Central.main.initButton(_loc1_["faqBtn"],this.gotoFAQ,ButtonData.FAQ);
         _loc1_["faqBtn"].visible = false;
         Central.main.showDynamicTooltip(_loc1_["MC_ClanGold_ToolTip"],String("<font size=\'16\'>" + Central.main.langLib.get(152) + "</font>"));
         Central.main.showDynamicTooltip(_loc1_["clanTokenTooltip"],String("<font size=\'16\'>" + Central.main.langLib.get(479) + "</font>"));
         if(_loc2_[ClanData.MASTER_ID] == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            Central.main.initButton(_loc1_["inviteBtn"],this.showRecruit,ButtonData.INVITEMEMBER);
            Central.main.initButton(_loc1_["dismissBtn"],this.dismissClan,ButtonData.DISMISSCLAN);
            Central.main.initButton(_loc1_["changeNameBtn"],this.onClickShowChange,AppData.lang == AppData.ZH ? "更改" : "Change");
            _loc1_["quitBtn"].visible = false;
            _loc1_["changeNameBtn"].visible = false;
            Central.main.initButton(_loc1_["memberSlotBtn"],this.showMemberSlot,ButtonData.MORESLOT);
         }
         else
         {
            _loc1_["inviteBtn"].visible = false;
            _loc1_["dismissBtn"].visible = false;
            _loc1_["changeNameBtn"].visible = false;
            Central.main.initButton(_loc1_["quitBtn"],this.quitClan,ButtonData.QUITCLAN);
            _loc1_["memberSlotBtn"].visible = false;
         }
         this.onClanProfile_Building();
         if(this.isNewRequest == true)
         {
            this.requestlist(null);
            Central.clan.proc.clanData[ClanData.HAVE_NEW_MEMBER_REQUEST] = false;
            this.isNewRequest = false;
         }
      }
      
      private function hideClanHall(param1:MouseEvent) : void
      {
         this.gotoLabelSafe(this["clanHallMc"],Timeline.IDLE);
         this.gotoBase();
      }
      
      private function setTab() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"];
         _loc1_["profileBtn"].addEventListener(MouseEvent.CLICK,this.gotoCHProfile);
         _loc1_["announcementBtn"].addEventListener(MouseEvent.CLICK,this.gotoCHAnnouncement);
         _loc1_["memberListBtn"].addEventListener(MouseEvent.CLICK,this.loadMemberList);
         _loc1_["logBtn"].addEventListener(MouseEvent.CLICK,this.loadClanHistory);
         switch(this.selectedCHTab)
         {
            case _loc1_["profileBtn"]:
               _loc1_["profileBtn"].removeEventListener(MouseEvent.CLICK,this.gotoCHProfile);
               break;
            case _loc1_["announcementBtn"]:
               _loc1_["announcementBtn"].removeEventListener(MouseEvent.CLICK,this.gotoCHAnnouncement);
               break;
            case _loc1_["memberListBtn"]:
               _loc1_["memberListBtn"].removeEventListener(MouseEvent.CLICK,this.loadMemberList);
               break;
            case _loc1_["logBtn"]:
               _loc1_["logBtn"].removeEventListener(MouseEvent.CLICK,this.loadClanHistory);
         }
      }
      
      public function onClanProfile_Building() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:uint = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:int = 0;
         var _loc11_:MovieClip = this["clanHallMc"];
         var _loc12_:Object = Central.clan.getInstance().clanData;
         var _loc13_:Array = Central.clan.getInstance().buildingData;
         _loc1_ = ClanData.BUILDING_DATA[1];
         _loc2_ = ClanData.BUILDING_DATA[2];
         _loc3_ = ClanData.BUILDING_DATA[3];
         _loc4_ = ClanData.BUILDING_DATA[4];
         _loc11_["txt_Ramen_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc11_["txt_Ramen_Description"].text = "";
         _loc11_["Mc_Ramen"].gotoAndStop("level_0");
         _loc11_["txt_HotSpring_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc11_["txt_HotSpring_Description"].text = "";
         _loc11_["Mc_HotSpring"].gotoAndStop("level_0");
         _loc11_["txt_Temple_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc11_["txt_Temple_Description"].text = "";
         _loc11_["Mc_Temple"].gotoAndStop("level_0");
         _loc11_["txt_TraniningHall_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc11_["txt_TraniningHall_Description"].text = "";
         _loc11_["Mc_TraniningHall"].gotoAndStop("level_0");
         if(_loc13_ != null)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc13_.length)
            {
               if(_loc1_.id == int(_loc13_[_loc5_].id))
               {
                  _loc11_["txt_Ramen_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL) + _loc13_[_loc5_].level;
                  _loc6_ = int(_loc13_[_loc5_].level);
                  _loc10_ = _loc6_ * 10;
                  _loc8_ = String(Central.main.langLib.get(131)).replace("[valamount]",String(_loc10_));
                  _loc11_["txt_Ramen_Description"].text = _loc8_;
                  _loc11_["Mc_Ramen"].gotoAndStop("level_" + _loc6_);
               }
               if(_loc2_.id == int(_loc13_[_loc5_].id))
               {
                  _loc11_["txt_HotSpring_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL) + _loc13_[_loc5_].level;
                  _loc6_ = int(_loc13_[_loc5_].level);
                  _loc10_ = _loc6_ * 30;
                  _loc8_ = String(Central.main.langLib.get(134)).replace("[valamount]",String(_loc10_));
                  _loc11_["txt_HotSpring_Description"].text = _loc8_;
                  _loc11_["Mc_HotSpring"].gotoAndStop("level_" + _loc6_);
               }
               if(_loc3_.id == int(_loc13_[_loc5_].id))
               {
                  _loc11_["txt_Temple_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL) + _loc13_[_loc5_].level;
                  _loc6_ = int(_loc13_[_loc5_].level);
                  _loc10_ = _loc6_ * 30;
                  _loc8_ = String(Central.main.langLib.get(132)).replace("[valamount]",String(_loc10_));
                  _loc11_["txt_Temple_Description"].text = _loc8_;
                  _loc11_["Mc_Temple"].gotoAndStop("level_" + _loc6_);
               }
               if(_loc4_.id == int(_loc13_[_loc5_].id))
               {
                  _loc11_["txt_TraniningHall_Lv"].text = Central.main.langLib.titleTxt(TitleData.LEVEL) + _loc13_[_loc5_].level;
                  _loc6_ = int(_loc13_[_loc5_].level);
                  _loc10_ = _loc6_ * 30;
                  _loc8_ = String(Central.main.langLib.get(133)).replace("[valamount]",String(_loc10_));
                  _loc11_["txt_TraniningHall_Description"].text = _loc8_;
                  _loc11_["Mc_TraniningHall"].gotoAndStop("level_" + _loc6_);
               }
               _loc5_++;
            }
         }
      }
      
      public function onAddMemberSlot() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"]["addMemberMc"];
         _loc1_.stop();
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideMemberSlot);
         var _loc2_:Object = Central.clan.proc.clanData;
         var _loc3_:int = int(_loc2_[ClanData.MEMBER_SLOTS]);
         var _loc4_:int = (_loc3_ + 10) * 10;
         var _loc5_:int = int(_loc2_[ClanData.TOKEN]);
         _loc1_["lbl_more_slot"].text = Central.main.langLib.titleTxt(TitleData.MOREMEMBERSLOTS) + ":";
         _loc1_["lbl_member_slot"].text = Central.main.langLib.titleTxt(TitleData.MEMBERSLOTUPGRADE) + ":";
         _loc1_["lbl_token_required"].text = Central.main.langLib.titleTxt(TitleData.TOKENREQUIRED) + ":";
         _loc1_["lbl_your_token"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOKEN) + ":";
         _loc1_["txt_MemberSlotUpgrade"].text = String(_loc3_ + 10);
         _loc1_["txt_TokenRequired"].text = String(_loc4_);
         _loc1_["txt_YourToken"].text = String(_loc5_);
         Central.main.initButton(_loc1_["getMoreBtn"],Central.main.gotoPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(_loc1_["btn_BuyMemberSlot"],this.buyMemberSlot,ButtonData.BUYSLOTS);
      }
      
      private function showMemberSlot(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["addMemberMc"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideMemberSlot(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["addMemberMc"];
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      private function buyMemberSlot(param1:MouseEvent) : void
      {
         var _loc2_:Object = Central.clan.proc.clanData;
         var _loc3_:int = int(_loc2_[ClanData.MEMBER_SLOTS]);
         var _loc4_:int = (_loc3_ + 10) * 10;
         var _loc5_:int = int(_loc2_[ClanData.TOKEN]);
         if(_loc3_ >= 40)
         {
            Central.main.showOk(Central.main.langLib.get(471),new Function());
            return;
         }
         if(_loc5_ < _loc4_)
         {
            Central.main.showInfo(Central.main.langLib.get(166));
         }
         else
         {
            Central.main.showConfirmation(String(Central.main.langLib.get(141)).replace("[valtokenrequired]",String(_loc4_)),this.confirmBuyMemberSlot,new Function());
         }
      }
      
      private function confirmBuyMemberSlot() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanManagement.buyMemberSlot",[Central.main.account.getAccountSessionKey()],this.buyMemberSlotResponse);
      }
      
      private function buyMemberSlotResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            _loc2_ = int(param1.member_slots);
            Central.clan.proc.clanData[ClanData.MEMBER_SLOTS] = _loc2_;
            Central.clan.proc.clanData[ClanData.TOKEN] = int(Central.clan.proc.clanData[ClanData.TOKEN]) - _loc2_ * 10;
            Central.main.showOk(String(Central.main.langLib.get(160)).replace("[valmemberslotupgraded]",_loc2_),new Function());
            _loc3_ = this["clanHallMc"]["addMemberMc"];
            _loc3_.gotoAndStop(Timeline.IDLE);
            this.onClanProfile();
         }
      }
      
      private function loadClanHistory(param1:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc2_:String = Central.clan.proc.clanData[ClanData.ID];
         var _loc3_:String = Central.main.getHash(_loc2_);
         Central.main.amfClient.service("ClanService.getHistory",[Central.main.account.getAccountSessionKey(),_loc3_,_loc2_],this.loadClanHistoryResponse);
      }
      
      private function loadClanHistoryResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(param1.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            _loc2_ = int(param1.result);
            switch(_loc2_)
            {
               case 0:
                  _loc3_ = [];
                  _loc3_.push({
                     "type":1000,
                     "type_data":Central.main.langLib.get(128)
                  });
                  Central.clan.proc.history = _loc3_;
                  break;
               case 1:
                  Central.clan.proc.history = param1.clan_history as Array;
            }
            this.gotoCHHistory();
         }
      }
      
      public function onClanHistory() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:Array = null;
         var _loc3_:MovieClip = this["clanHallMc"];
         _loc3_.stop();
         var _loc4_:Array = Central.clan.proc.history;
         var _loc5_:String = "";
         _loc1_ = 0;
         while(_loc1_ < _loc4_.length)
         {
            switch(int(_loc4_[_loc1_].type))
            {
               case 0:
                  _loc2_ = String(_loc4_[_loc1_].type_data).split(":");
                  switch(int(_loc2_[0]))
                  {
                     case 1:
                        _loc5_ += _loc4_[_loc1_].time + "<br>" + String(String(String(Central.main.langLib.get(145)).replace("[valdata1]",_loc2_[1])).replace("[valdata2]",_loc2_[2])).replace("[valdata3]",_loc2_[3]) + "<br><br>";
                        break;
                     case 2:
                        _loc5_ += _loc4_[_loc1_].time + "<br>" + String(String(String(Central.main.langLib.get(144)).replace("[valdata1]",_loc2_[1])).replace("[valdata2]",_loc2_[2])).replace("[valdata3]",_loc2_[3]) + "<br><br>";
                  }
                  break;
               case 2:
                  _loc2_ = String(_loc4_[_loc1_].type_data).split(":");
                  if(int(_loc2_[3]) >= 0)
                  {
                     _loc5_ += _loc4_[_loc1_].time + "<br>" + String(String(String(String(Central.main.langLib.get(136)).replace("[valdata1]",_loc2_[1])).replace("[valdata2]",_loc2_[2])).replace("[valdata3]",_loc2_[3])).replace("[valdata0]",_loc2_[0]) + "<br><br>";
                  }
                  else
                  {
                     _loc5_ += _loc4_[_loc1_].time + "<br>" + String(String(String(String(Central.main.langLib.get(137)).replace("[valdata1]",_loc2_[1])).replace("[valdata2]",_loc2_[2])).replace("[valdata3]",_loc2_[3])).replace("[valdata0]",_loc2_[0]) + "<br><br>";
                  }
                  break;
               default:
                  _loc5_ += String(_loc4_[_loc1_].type_data);
            }
            _loc1_++;
         }
         _loc3_["historyTxt"].bgAlpha = 0;
         _loc3_["historyTxt"].useFocusRectangle = false;
         _loc3_["historyTxt"].bgOpaqueColor = 0;
         _loc3_["historyTxt"].showBackground = false;
         _loc3_["historyTxt"].htmlText = "<font color=\'#FFFFFF\'>" + _loc5_ + "</font>";
      }
      
      private function dismissClan(param1:MouseEvent) : void
      {
         this.log_A = "1";
         if(Central.main.getMainChar().getLevel() < this.NEW_CLAN_LV_LIMIT)
         {
            Central.main.showConfirmation(Central.main.langLib.get(1792)[2],this.dismissClanPromptSecurity,new Function());
         }
         else
         {
            Central.main.showConfirmation(Central.main.langLib.get(139),this.dismissClanPromptSecurity,new Function());
         }
      }
      
      private function dismissClanPromptSecurity() : void
      {
         if(Central.main.accRegActiveStatus == Central.main.ACC_REG_ACTIVE_STATUS_ACTIVE)
         {
            Central.main.showSecurityPasswordConfirmation(Central.main.langLib.get(1815),this.confirmDismissClan,this.hideClanPanel,true);
         }
         else
         {
            Central.main.showSecurityPasswordSignupInvitation(Central.main.langLib.get(1812),this.confirmDismissClan,this.hideClanPanel,true,true);
         }
      }
      
      private function hideClanPanel() : void
      {
         this.hide();
         Central.clan.getInstance().buildingData = null;
      }
      
      private function confirmDismissClan(param1:String = null) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         this.log_B = "1";
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanManagement.dismissClan",[Central.main.account.getAccountSessionKey(),param1,String(this.log_A + this.log_B),Central.main.getHash(String(this.log_A + this.log_B))],this.dismissClanResponse);
      }
      
      private function dismissClanResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.message)
            {
               this.connectingAmf = false;
               Central.main.hideAmfLoading();
               Central.main.showOk(param1.message);
               return;
            }
            if(param1.msg)
            {
               switch(param1.msg)
               {
                  case "wrong_password":
                     Central.main.showInfo(Central.main.langLib.get(1823));
                     Central.clan.getInstance().buildingData = null;
                     this.connectingAmf = false;
                     Central.main.hideAmfLoading();
                     this.hide();
                     return;
                  case "not_registered":
                     Central.main.showInfo("Not Registered");
                     Central.clan.getInstance().buildingData = null;
                     this.connectingAmf = false;
                     Central.main.hideAmfLoading();
                     this.hide();
                     return;
               }
            }
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            this.hide();
            Central.main.showInfo(Central.main.langLib.get(185));
            Central.clan.getInstance().buildingData = null;
         }
      }
      
      private function quitClan(param1:MouseEvent) : void
      {
         if(Central.main.getMainChar().getLevel() < this.NEW_CLAN_LV_LIMIT)
         {
            Central.main.showConfirmation(Central.main.langLib.get(1792)[3],this.confirmQuitClan,new Function());
         }
         else
         {
            Central.main.showConfirmation(Central.main.langLib.get(142),this.confirmQuitClan,new Function());
         }
      }
      
      private function confirmQuitClan() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanManagement.quitClan",[Central.main.account.getAccountSessionKey()],this.quitClanResponse);
      }
      
      private function quitClanResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(param1.message)
            {
               Central.main.showOk(param1.message);
               return;
            }
            Central.clan.getInstance().buildingData = null;
            this.hide();
            Central.main.showInfo(Central.main.langLib.get(182));
         }
      }
      
      public function onAnnouncement() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"];
         _loc1_.stop();
         var _loc2_:Object = Central.clan.getInstance().clanData;
         _loc1_["chatDisplayMc"].text = _loc2_[ClanData.ANNOUNCEMENT];
         if(_loc2_[ClanData.MASTER_ID] == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            _loc1_["chatDisplayMc"].editable = true;
            Central.main.initButton(_loc1_["saveBtn"],this.saveAnnouncement,ButtonData.SAVE);
         }
         else
         {
            _loc1_["chatDisplayMc"].editable = false;
            _loc1_["saveBtn"].visible = false;
         }
      }
      
      private function saveAnnouncement(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"];
         _loc2_["chatDisplayMc"].text = StringUtil.trim(String(_loc2_["chatDisplayMc"].text));
         var _loc3_:String = String(_loc2_["chatDisplayMc"].text);
         if(_loc3_.length <= 0)
         {
            Central.main.showInfo(Central.main.langLib.get(176));
            return;
         }
         if(_loc3_.length > 1000)
         {
            Central.main.showInfo(Central.main.langLib.get(138));
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc4_:String = Central.main.getHash(_loc3_);
         Central.main.amfClient.service("ClanManagement.saveAnnouncement",[Central.main.account.getAccountSessionKey(),_loc3_,_loc4_],this.saveAnnouncementResponse);
      }
      
      private function saveAnnouncementResponse(param1:Object) : void
      {
         var _loc2_:Object = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            _loc2_ = Central.clan.getInstance().clanData;
            _loc2_[ClanData.ANNOUNCEMENT] = String(param1.result);
            Central.main.showInfo(Central.main.langLib.get(455));
         }
      }
      
      private function loadMemberList(param1:MouseEvent = null) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.getMemberList",[Central.main.account.getAccountSessionKey()],this.gotMemberList);
      }
      
      private function gotMemberList(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            if(param1.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            this.memberList = GF.objectToArray(param1.result as Object);
            this.memberList.sortOn("level",Array.NUMERIC | Array.DESCENDING);
            Central.clan.getInstance().clanData[ClanData.MEMBER_NUMBER] = int(param1.member_number);
            this.gotoCHMemberList();
         }
      }
      
      public function onMemberList() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"];
         var _loc2_:Object = Central.clan.getInstance().clanData;
         this.clickInviteFrom = this.TL_MEMBER_LIST;
         _loc1_.stop();
         _loc1_["lbl_stamina"].text = Central.main.langLib.titleTxt(TitleData.STAMINA);
         _loc1_["lbl_donation"].text = Central.main.langLib.titleTxt(TitleData.DONATION);
         _loc1_["lbl_donation_token"].text = Central.main.langLib.titleTxt(TitleData.DONATION);
         _loc1_["lbl_level"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc1_["lbl_name"].text = Central.main.langLib.titleTxt(TitleData.NAME);
         _loc1_["lbl_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION);
         _loc1_["lbl_total"].text = Central.main.langLib.titleTxt(TitleData.TOTAL) + ":";
         if(_loc2_[ClanData.MASTER_ID] == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            Central.main.initButton(_loc1_["inviteBtn"],this.showRecruit,ButtonData.INVITEMEMBER);
            Central.main.initButton(_loc1_["removeBtn"],this.removeMember,ButtonData.REMOVEMEMBER);
         }
         else
         {
            _loc1_["inviteBtn"].visible = false;
            _loc1_["removeBtn"].visible = false;
         }
         this.memberListPage = 1;
         this.updateMemberList();
         _loc1_["totalMemberTxt"].text = this.memberList.length;
      }
      
      private function updateMemberList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 12;
         this["clanHallMc"]["totalMemberTxt"].text = this.memberList.length;
         this.memberListTotalPage = Math.ceil(this.memberList.length / _loc4_);
         var _loc5_:int = int(this.memberListPage * _loc4_);
         if(this.memberList.length < _loc5_)
         {
            _loc5_ = int(this.memberList.length);
         }
         _loc1_ = 0;
         while(_loc1_ < _loc4_)
         {
            _loc3_ = this["clanHallMc"]["member_" + String(_loc1_ + 1)];
            _loc3_.visible = false;
            _loc3_.removeEventListener(MouseEvent.CLICK,this.selectMember);
            _loc3_["nameTxt"].text = "";
            _loc3_["levelTxt"].text = "";
            _loc3_["staminaTxt"].text = "";
            _loc3_["reputationTxt"].text = "";
            _loc3_["donationGoldTxt"].text = "";
            _loc3_["donationTokenTxt"].text = "";
            _loc1_++;
         }
         _loc1_ = (this.memberListPage - 1) * _loc4_;
         while(_loc1_ < _loc5_)
         {
            _loc3_ = this["clanHallMc"]["member_" + String(_loc2_ + 1)];
            _loc2_++;
            if(this.memberList[_loc1_])
            {
               _loc3_.memberId = this.memberList[_loc1_].id;
               _loc3_.memberData = this.memberList[_loc1_];
               _loc3_["nameTxt"].text = String(this.memberList[_loc1_].name);
               _loc3_["levelTxt"].text = String(this.memberList[_loc1_].level);
               if(this.memberList[_loc1_].level < 10)
               {
                  _loc3_["levelTxt"].filters = [this.dimFilter];
                  Central.main.showDynamicTooltip(_loc3_,String("<font size=\'16\' color=\'#FF0000\'>" + Central.main.langLib.get(1792)[16] + "</font>"));
               }
               else
               {
                  _loc3_["levelTxt"].filters = null;
                  Central.main.hideDynamicTooltip(_loc3_);
               }
               _loc3_["staminaTxt"].text = String(this.memberList[_loc1_].stamina);
               _loc3_["reputationTxt"].text = String(this.memberList[_loc1_].reputation_gain);
               _loc3_["donationGoldTxt"].text = String(this.memberList[_loc1_].donated_gold);
               _loc3_["donationTokenTxt"].text = String(this.memberList[_loc1_].donated_token);
               _loc3_.buttonMode = true;
               _loc3_.addEventListener(MouseEvent.CLICK,this.selectMember);
               _loc3_.visible = true;
            }
            _loc1_++;
         }
         this["clanHallMc"]["pageTxt"].text = this.memberListPage + " / " + this.memberListTotalPage;
         this["clanHallMc"]["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changeMemberList);
         this["clanHallMc"]["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changeMemberList);
      }
      
      private function changeMemberList(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               --this.memberListPage;
               if(this.memberListPage <= 0)
               {
                  this.memberListPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.memberListPage;
               if(this.memberListPage > this.memberListTotalPage)
               {
                  this.memberListPage = this.memberListTotalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateMemberList();
      }
      
      private function selectMember(param1:MouseEvent) : void
      {
         if(this.selectedMemberMc)
         {
            this.selectedMemberMc.gotoAndStop(Timeline.IDLE);
         }
         this.selectedMemberMc = MovieClip(param1.currentTarget);
         this.selectedMemberMc.gotoAndStop("selected");
      }
      
      private function removeMember(param1:MouseEvent) : void
      {
         if(this.selectedMemberMc)
         {
            if(String(Central.clan.getInstance().clanData[ClanData.MASTER_ID]) == String(this.selectedMemberMc.memberData.id))
            {
               Central.main.showInfo(Central.main.langLib.get(184));
               return;
            }
            Central.main.showConfirmation(String(Central.main.langLib.get(143)).replace("[valclanmembername]",this.selectedMemberMc.memberData.name),this.confirmRemoveMember,new Function(),false);
         }
         else
         {
            Central.main.showInfo(Central.main.langLib.get(170));
         }
      }
      
      private function confirmRemoveMember() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.getHash(this.selectedMemberMc.memberId);
         Central.main.amfClient.service("ClanManagement.removeMember",[Central.main.account.getAccountSessionKey(),_loc1_,this.selectedMemberMc.memberId],this.removeMemberResponse);
      }
      
      private function removeMemberResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:uint = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            if(param1.message)
            {
               Central.main.showOk(param1.message);
               return;
            }
            if(param1.quitted_clan != null)
            {
               this.selectedMemberMc.gotoAndStop(Timeline.IDLE);
               this.selectedMemberMc = null;
               Central.main.showOk(Central.main.langLib.get(1792)[9],this.loadMemberList);
               return;
            }
            _loc2_ = param1.result;
            _loc3_ = 0;
            while(_loc3_ < this.memberList.length)
            {
               if(String(this.memberList[_loc3_].id) == _loc2_)
               {
                  this.memberList.splice(_loc3_,1);
                  Central.clan.getInstance().clanData[ClanData.MEMBER_NUMBER] = String(int(Central.clan.getInstance().clanData[ClanData.MEMBER_NUMBER]) - 1);
                  break;
               }
               _loc3_++;
            }
            this.selectedMemberMc.gotoAndStop(Timeline.IDLE);
            this.selectedMemberMc = null;
            this.updateMemberList();
         }
      }
      
      private function showRecruit(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["recruitMc"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideRecruit(param1:MouseEvent = null) : void
      {
         stage.focus = null;
         var _loc2_:MovieClip = this["clanHallMc"]["recruitMc"];
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      public function onShowRecruit() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"]["recruitMc"];
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideRecruit);
         _loc1_["lbl_invite_from"].text = Central.main.langLib.get(110);
         _loc1_["lbl_invite_by"].text = Central.main.langLib.get(111);
         _loc1_["lbl_enter"].text = Central.main.langLib.get(108);
         _loc1_["lbl_find_member"].text = Central.main.langLib.get(112);
         Central.main.initButton(_loc1_["friendListBtn"],this.gotoFriendList,ButtonData.GOTOFRIENDLIST);
         Central.main.initButton(_loc1_["inviteBtn"],this.inviteById,ButtonData.SENDINVITATION);
         _loc1_["charIdTxt"].restrict = "0-9";
         Central.main.showDynamicTooltip(_loc1_["inviteHelp_btn"],String("<font size=\'16\'>" + Central.main.langLib.get(646) + "</font>"));
         _loc1_["lbl_request"].text = Central.main.langLib.titleTxt(TitleData.REQUESTLIST);
         Central.main.initButton(_loc1_["btn_requestlist"],this.requestlist,ButtonData.REQUESTLIST);
      }
      
      private function inviteById(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["recruitMc"];
         var _loc3_:String = StringUtil.trim(_loc2_["charIdTxt"].text);
         if(_loc3_ == null)
         {
            Central.main.showInfo(Central.main.langLib.get(168));
            return;
         }
         if(_loc3_.length == 0)
         {
            Central.main.showInfo(Central.main.langLib.get(168));
            return;
         }
         if(this.invitationSent.indexOf(int(_loc3_)) >= 0)
         {
            Central.main.showOk(Central.main.langLib.get(1792)[5]);
            return;
         }
         this.invitationSent.push(int(_loc3_));
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc4_:String = Central.main.getHash(_loc3_);
         Central.main.amfClient.service("MailService.sendClanInviteById",[Central.main.account.getAccountSessionKey(),_loc4_,_loc3_],this.inviteByIdResponse);
      }
      
      private function inviteByIdResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(param1.message)
            {
               Central.main.showOk(param1.message);
               return;
            }
            _loc2_ = int(param1.result);
            switch(_loc2_)
            {
               case 0:
                  Central.main.showOk(Central.main.langLib.get(147));
                  break;
               case 1:
                  _loc3_ = param1.char_name;
                  Central.main.showOk(String(Central.main.langLib.get(158)).replace("[valcharactername]",_loc3_),null,false);
                  break;
               case 2:
                  _loc3_ = param1.char_name;
                  Central.main.showOk(String(Central.main.langLib.get(129)).replace("[valcharactername]",_loc3_),null,false);
                  break;
               case 3:
                  _loc3_ = param1.char_name;
                  Central.main.showOk(String(Central.main.langLib.get(1792)[4]).replace("[valcharactername]",_loc3_),null,false);
            }
         }
      }
      
      private function showDonateGold(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["donateMc"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideDonateGold(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["donateMc"];
         stage.focus = null;
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      public function onDonateGold() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"]["donateMc"];
         _loc1_.stop();
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideDonateGold);
         _loc1_["lbl_donate_gold"].text = Central.main.langLib.titleTxt(TitleData.DONATEGOLD);
         _loc1_["lbl_clan_gold"].text = Central.main.langLib.titleTxt(TitleData.CLANGOLD) + ":";
         _loc1_["lbl_your_gold"].text = Central.main.langLib.titleTxt(TitleData.YOURGOLD) + ":";
         _loc1_["lbl_gold_to_donate"].text = Central.main.langLib.titleTxt(TitleData.GOLDTODONATE) + ":";
         var _loc2_:Object = Central.clan.proc.clanData;
         _loc1_["clanGoldTxt"].text = String(_loc2_[ClanData.GOLD]);
         _loc1_["goldTxt"].text = String(Central.main.getMainChar().getGold());
         _loc1_["donateGoldTxt"].restrict = "0-9";
         Central.main.initButton(_loc1_["donateBtn"],this.donateGold,ButtonData.DONATE);
      }
      
      private function donateGold(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["donateMc"];
         this.goldToDonate = int(_loc2_["donateGoldTxt"].text);
         if(this.goldToDonate <= 0)
         {
            Central.main.showInfo(Central.main.langLib.get(181));
            return;
         }
         if(this.goldToDonate > Central.main.getMainChar().getGold())
         {
            Central.main.showInfo(Central.main.langLib.get(177));
            return;
         }
         Central.main.showConfirmation(String(Central.main.langLib.get(140)).replace("[valgoldtodonate]",String(this.goldToDonate)),this.confirmDonateGold,new Function());
      }
      
      private function confirmDonateGold() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.updateSequence();
         var _loc2_:String = Central.main.getHash(this.goldToDonate);
         Central.main.amfClient.service("ClanManagement.donateGold",[Central.main.account.getAccountSessionKey(),_loc1_,_loc2_,this.goldToDonate],this.donateGoldResult);
      }
      
      private function donateGoldResult(param1:Object) : void
      {
         var response:Object = param1;
         var donatedGold:int = 0;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(response.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            donatedGold = int(response.result);
            Central.clan.proc.clanData[ClanData.GOLD] = int(Central.clan.proc.clanData[ClanData.GOLD]) + donatedGold;
            Central.main.getMainChar().saveGold(0 - donatedGold);
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CLAN,"Gold","Donation","",donatedGold);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING - CLAN DONATION GOLD :: " + err.message);
            }
            Central.main.showInfo(String(Central.main.langLib.get(151)).replace("[valgoldtodonate]",donatedGold));
            this.hideDonateGold();
            this.onClanProfile();
         }
      }
      
      private function showDonateToken(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["donateTokenMc"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideDonateToken(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["donateTokenMc"];
         stage.focus = null;
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      public function onDonateToken() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"]["donateTokenMc"];
         _loc1_.stop();
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideDonateToken);
         _loc1_["lbl_donate_gold"].text = Central.main.langLib.titleTxt(TitleData.DONATETOKEN);
         _loc1_["lbl_clan_gold"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOKEN) + ":";
         _loc1_["lbl_your_gold"].text = Central.main.langLib.titleTxt(TitleData.DONATABLETOKEN) + ":";
         _loc1_["lbl_gold_to_donate"].text = Central.main.langLib.titleTxt(TitleData.DONATETOKEN) + ":";
         var _loc2_:Object = Central.clan.proc.clanData;
         _loc1_["clanGoldTxt"].text = String(_loc2_[ClanData.TOKEN]);
         _loc1_["goldTxt"].text = String(Central.main.account.getAccountBalance() - 100);
         if(Central.main.account.getAccountBalance() - 100 < 0)
         {
            _loc1_["goldTxt"].text = "0";
         }
         _loc1_["donateGoldTxt"].restrict = "0-9";
         Central.main.initButton(_loc1_["donateBtn"],this.donateToken,ButtonData.DONATETOKEN);
      }
      
      private function donateToken(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["donateTokenMc"];
         this.tokenToDonate = int(_loc2_["donateGoldTxt"].text);
         if(this.tokenToDonate <= 0)
         {
            Central.main.showInfo(Central.main.langLib.get(466));
            return;
         }
         if(this.tokenToDonate > int(Central.main.account.getAccountBalance()) - 100)
         {
            Central.main.showInfo(Central.main.langLib.get(467));
            return;
         }
         var _loc3_:String = String(Central.main.langLib.get(468)).replace("[valtokentodonate]",String(this.tokenToDonate));
         if(this.tokenToDonate < 2)
         {
            _loc3_ = _loc3_.replace("Tokens","Token");
         }
         this.log_C = "1";
         this.donateTokenMessage = _loc3_;
         Central.main.showConfirmation(_loc3_,this.confirmDonateTokenPromptSecurity,new Function());
      }
      
      private function confirmDonateTokenPromptSecurity() : void
      {
         if(Central.main.accRegActiveStatus == Central.main.ACC_REG_ACTIVE_STATUS_ACTIVE)
         {
            Central.main.showSecurityPasswordConfirmation(Central.main.langLib.get(1816),this.confirmDonateToken,this.hideDonateTokenPanel,true);
         }
         else
         {
            Central.main.showSecurityPasswordSignupInvitation(Central.main.langLib.get(1812),this.confirmDonateToken,this.hideDonateTokenPanel,true,false);
         }
      }
      
      private function hideDonateTokenPanel() : void
      {
         this.hideDonateToken();
         this.onClanProfile();
      }
      
      private function confirmDonateToken(param1:String = "") : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         this.log_D = "1";
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.updateSequence();
         var _loc3_:String = Central.main.getHash(this.tokenToDonate);
         Central.main.amfClient.service("ClanManagement.donateToken",[Central.main.account.getAccountSessionKey(),param1,_loc2_,_loc3_,this.tokenToDonate,String(this.log_C + this.log_D),Central.main.getHash(String(this.log_C + this.log_D))],this.donateTokenResult);
      }
      
      private function donateTokenResult(param1:Object) : void
      {
         var response:Object = param1;
         var donateToken:int = 0;
         var tokenAmount:String = null;
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(response.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            if(response.msg)
            {
               switch(response.msg)
               {
                  case "wrong_password":
                     Central.main.showInfo(Central.main.langLib.get(1823));
                     this.hideDonateToken();
                     this.onClanProfile();
                     return;
                  case "not_registered":
                     Central.main.showInfo("Not Registered");
                     this.hideDonateToken();
                     this.onClanProfile();
                     return;
               }
            }
            donateToken = int(response.result);
            Central.clan.proc.clanData[ClanData.TOKEN] = int(Central.clan.proc.clanData[ClanData.TOKEN]) + donateToken;
            Central.main.account.balance = int(Central.main.account.getAccountBalance()) - donateToken;
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_CLAN,"Token","Donation","",donateToken);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING - CLAN DONATION TOKEN :: " + err.message);
            }
            tokenAmount = String(Central.main.langLib.get(469)).replace("[valtokentodonate]",donateToken);
            if(donateToken < 2)
            {
               tokenAmount = tokenAmount.replace("Tokens","Token");
            }
            Central.main.showOk(tokenAmount,new Function());
            this.hideDonateToken();
            this.onClanProfile();
         }
      }
      
      private function gotoFriendList(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["clanHallMc"]["recruitMc"];
         _loc2_.gotoAndStop(this.TL_FRIEND_LIST);
      }
      
      public function onShowFriendList() : void
      {
         var _loc1_:MovieClip = this["clanHallMc"]["recruitMc"];
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideRecruit);
         _loc1_["lbl_invite_clan_member"].text = Central.main.langLib.titleTxt(TitleData.INVITECLANMEMBER);
         _loc1_["lbl_recruit_friend"].text = Central.main.langLib.get(454);
         _loc1_["friendBtn"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.FRIENDS);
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
         }
      }
      
      private function gotAppFriends(param1:Array) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:* = null;
         var _loc4_:String = null;
         if(param1)
         {
            this.appFriends = new HashMap();
            param1.sortOn(["uid"],[Array.NUMERIC]);
            _loc2_ = 0;
            while(_loc2_ < param1.length)
            {
               this.appFriends.insert(param1[_loc2_].uid,param1[_loc2_]);
               switch(AppData.type)
               {
                  case AppData.FB:
                     if(_loc3_ == null)
                     {
                        _loc3_ = param1[_loc2_].uid;
                     }
                     else
                     {
                        _loc3_ += "," + param1[_loc2_].uid;
                     }
                     break;
                  case AppData.MP:
                     if(_loc3_ == null)
                     {
                        _loc3_ = "\'" + param1[_loc2_].uid + "\'";
                     }
                     else
                     {
                        _loc3_ += ",\'" + param1[_loc2_].uid + "\'";
                     }
                     break;
                  case AppData.OK:
                     if(_loc3_ == null)
                     {
                        _loc3_ = "\'" + param1[_loc2_].uid + "\'";
                     }
                     else
                     {
                        _loc3_ += ",\'" + param1[_loc2_].uid + "\'";
                     }
               }
               _loc2_++;
            }
            if(this.connectingAmf)
            {
               return;
            }
            this.connectingAmf = true;
            _loc4_ = Central.main.getHash(_loc3_);
            Central.main.amfClient.service("ClanService.getCharacterByUIDs",[Central.main.account.getAccountSessionKey(),_loc4_,_loc3_],this.gotAppFriendData);
         }
         else
         {
            Central.main.onError("0",Central.main.langLib.get(153));
         }
      }
      
      public function gotAppFriendData(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:* = undefined;
         var _loc4_:uint = 0;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         var _loc7_:Array = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.characterCache = new HashMap();
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            _loc2_ = param1.result as Array;
            if(_loc2_ == null)
            {
               Central.main.showInfo(Central.main.langLib.get(164));
               this.hideRecruit();
               return;
            }
            _loc5_ = this.appFriends.getKeySet();
            _loc3_ = 0;
            while(_loc3_ < _loc5_.length)
            {
               _loc6_ = String(_loc5_[_loc3_]);
               _loc7_ = [];
               _loc4_ = 0;
               while(_loc4_ < _loc2_.length)
               {
                  if(String(_loc2_[_loc4_].source_id) == _loc6_)
                  {
                     if(_loc7_ == null)
                     {
                        _loc7_ = [];
                     }
                     _loc7_.push(_loc2_[_loc4_]);
                  }
                  _loc4_++;
               }
               this.characterCache.insert(_loc6_,_loc7_);
               _loc3_++;
            }
            this.updateFriendList();
         }
      }
      
      private function updateFriendList() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:MovieClip = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:Boolean = false;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc9_:int = 0;
         var _loc10_:MovieClip = new MovieClip();
         var _loc11_:int = 0;
         var _loc12_:Array = this.appFriends.toArray();
         var _loc13_:HashMap = this.characterCache;
         _loc1_ = 0;
         while(_loc1_ < _loc12_.length)
         {
            if(_loc12_[_loc1_] == null)
            {
               break;
            }
            _loc6_ = false;
            if(_loc13_.containsKey(_loc12_[_loc1_].uid))
            {
               if(_loc13_.find(_loc12_[_loc1_].uid).length > 0)
               {
                  _loc6_ = true;
               }
            }
            if(_loc6_)
            {
               _loc4_ = _loc13_.find(_loc12_[_loc1_].uid);
               _loc2_ = 0;
               while(_loc2_ < _loc4_.length)
               {
                  _loc3_ = new sampleFriend();
                  if(_loc12_[_loc1_].pic_square == "" || !_loc12_[_loc1_].pic_square)
                  {
                     _loc3_["photo"].addChild(new DummyPhoto_Monkigame());
                  }
                  else
                  {
                     LoadPhoto.getInstance().load(_loc12_[_loc1_].pic_square,_loc3_["photo"]);
                  }
                  _loc3_["friendNameTxt"].text = _loc12_[_loc1_].name;
                  _loc3_.y = _loc9_ * 101 + 10;
                  _loc3_.x = _loc8_ % 7 * 115;
                  if(_loc8_ % 7 == 6)
                  {
                     _loc9_++;
                  }
                  _loc8_++;
                  if(_loc4_[_loc2_].character_id > 0)
                  {
                     _loc3_.charId = _loc4_[_loc2_].character_id;
                  }
                  if(_loc4_[_loc2_].character_level > 0)
                  {
                     _loc3_.charLevel = _loc4_[_loc2_].character_level;
                  }
                  else
                  {
                     _loc3_.charLevel = 1;
                  }
                  _loc3_.fbData = _loc12_[_loc1_];
                  _loc3_.addEventListener(MouseEvent.CLICK,this.confirmSelectChar);
                  _loc3_.buttonMode = true;
                  _loc3_.alpha = 1;
                  _loc3_["levelTxt"].text = Central.main.langLib.titleTxt(TitleData.LEVEL) + _loc4_[_loc2_].character_level;
                  _loc10_.addChild(_loc3_);
                  _loc2_++;
               }
            }
            _loc1_++;
         }
         var _loc14_:MovieClip = this["clanHallMc"]["recruitMc"];
         _loc14_["friendListPanel"].source = _loc10_;
         _loc14_["friendListPanel"].update();
         _loc14_["friendListPanel"].refreshPane();
         _loc14_["totalTxt"].visible = false;
      }
      
      private function confirmSelectChar(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         this.selectedCharObj = evt.currentTarget;
         Central.main.showConfirmation(String(Central.main.langLib.get(1792)[7]).replace("[valcharactername]",evt.currentTarget["friendNameTxt"].text),this.confirmInvite,function():*
         {
         },false);
      }
      
      private function confirmInvite() : void
      {
         this.selectChar();
      }
      
      private function selectChar(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:String = String(this.selectedCharObj.charId);
         var _loc3_:String = Central.main.getHash(_loc2_);
         Central.main.amfClient.service("MailService.sendClanInvite",[Central.main.account.getAccountSessionKey(),_loc3_,_loc2_],this.sendClanInviteResponse);
      }
      
      private function sendClanInviteResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:MovieClip = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(param1.message)
            {
               Central.main.showOk(param1.message);
               return;
            }
            switch(param1.result)
            {
               case 2:
                  Central.main.showOk(String(Central.main.langLib.get(1792)[14]).replace("[valcharactername]",this.selectedCharObj["friendNameTxt"].text),null,false);
                  break;
               case 3:
                  Central.main.showOk(String(Central.main.langLib.get(1792)[4]).replace("[valcharactername]",this.selectedCharObj["friendNameTxt"].text),null,false);
                  break;
               default:
                  _loc2_ = String(this.selectedCharObj.charId);
                  _loc3_ = MovieClip(this.selectedCharObj);
                  this.invitationSent.push(_loc2_);
                  _loc3_.gotoAndStop("selected");
                  _loc3_.removeEventListener(MouseEvent.CLICK,this.confirmSelectChar);
                  _loc3_.buttonMode = false;
                  _loc3_.alpha = 0.5;
                  Central.main.showInfo(String(Central.main.langLib.get(148)).replace("[valfriendname]",this.selectedCharObj["friendNameTxt"].text));
            }
         }
      }
      
      private function showReward(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["rewardMc"];
         _loc2_.gotoAndStop(Timeline.SHOW);
      }
      
      private function hideReward(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["rewardMc"];
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      public function onReward() : void
      {
         var _loc1_:Array = null;
         var _loc2_:MovieClip = this["rewardMc"];
         _loc2_.stop();
         _loc2_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideReward);
         _loc2_["lbl_date"].text = this.clanDate;
         _loc2_["lbl_tournament"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_LABEL_TITLE);
         _loc2_["lbl_reputation"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_REPUTATION_DESCRIPTION);
         _loc2_["lbl_RankingReward"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_REWARD_LABEL_TITLE);
         _loc2_["lbl_ReputationReward"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_REWARD_LABEL_TITLE_1);
         _loc2_["lbl_first"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_TITLE);
         _loc2_["lbl_first_prize_1"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_REWARD_1);
         _loc2_["lbl_first_prize_2"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_REWARD_2);
         _loc2_["lbl_first_prize_3"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_REWARD_3);
         _loc2_["lbl_first_prize_4"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_REWARD_4);
         _loc2_["lbl_second"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_1ST_RUNNER_UP_TITLE);
         _loc2_["lbl_second_prize_1"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_1ST_RUNNER_UP_REWARD_1);
         _loc2_["lbl_second_prize_2"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_1ST_RUNNER_UP_REWARD_2);
         _loc2_["lbl_second_prize_3"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_1ST_RUNNER_UP_REWARD_3);
         _loc2_["lbl_second_prize_4"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_1ST_RUNNER_UP_REWARD_4);
         _loc2_["lbl_third"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_2ND_RUNNER_UP_TITLE);
         _loc2_["lbl_third_prize_1"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_2ND_RUNNER_UP_REWARD_1);
         _loc2_["lbl_third_prize_2"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_2ND_RUNNER_UP_REWARD_2);
         _loc2_["lbl_third_prize_3"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_2ND_RUNNER_UP_REWARD_3);
         _loc2_["lbl_third_prize_4"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_2ND_RUNNER_UP_REWARD_4);
         _loc2_["lbl_forth"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_3TH_RUNNER_UP_TITLE);
         _loc2_["lbl_forth_prize_1"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_3TH_RUNNER_UP_REWARD_1);
         _loc2_["lbl_forth_prize_2"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_3TH_RUNNER_UP_REWARD_2);
         _loc2_["lbl_forth_prize_3"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_3TH_RUNNER_UP_REWARD_3);
         _loc1_ = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_3TH_RUNNER_UP_REWARD_4).split("_");
         _loc2_["lbl_forth_prize_4_1"].text = String(_loc1_[0]);
         _loc2_["lbl_forth_prize_4"].text = String(_loc1_[1]);
         _loc2_["lbl_last"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_4TH_RUNNER_UP_TITLE);
         _loc2_["lbl_last_prize_1"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_4TH_RUNNER_UP_REWARD_1);
         _loc2_["lbl_last_prize_2"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_4TH_RUNNER_UP_REWARD_2);
         _loc2_["lbl_last_prize_3"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_4TH_RUNNER_UP_REWARD_3);
         _loc1_ = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_4TH_RUNNER_UP_REWARD_4).split("_");
         _loc2_["lbl_last_prize_4_1"].text = String(_loc1_[0]);
         _loc2_["lbl_last_prize_4"].text = String(_loc1_[1]);
         Central.main.showDynamicTooltip(_loc2_["championMc"],String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_REWARD_8) + "</font>"));
         _loc2_["championMc"]["lbl_first_prize_7"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOURNAMENT_CHAMPION_REWARD_7);
         Central.main.initButton(_loc2_["detailBtn"],this.gotoRewardWeb,ButtonData.DETAIL);
         _loc2_["detailBtn"].visible = false;
      }
      
      private function gotoRewardWeb(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.com/game-info/clan-reward.php","_blank");
      }
      
      private function gotoAllClan(param1:MouseEvent) : void
      {
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            Central.main.getMainMc().showWebView({"action":"show_clans"});
            return;
         }
         if(!ExternalInterface.available)
         {
            return;
         }
         ExternalInterface.call("eval","parent.postMessage({action: \'show_clans\'}, \'*\');");
      }
      
      private function gotoFAQ(param1:MouseEvent) : void
      {
         Central.main.gotoURL(Data.FAQ_URL_CLAN,"_blank");
      }
      
      private function startRefresh() : void
      {
         if(this.refreshTimer == null)
         {
            this.refreshTimer = new Timer(1000,15 * 60);
            this.refreshTimer.addEventListener(TimerEvent.TIMER,this.refreshTimerDisplay);
            this.refreshTimer.start();
         }
      }
      
      private function stopRefresh() : void
      {
         if(this.refreshTimer)
         {
            this.refreshTimer.reset();
            this.refreshTimer.stop();
            this.refreshTimer.removeEventListener(TimerEvent.TIMER,this.refreshTimerDisplay);
            this.refreshTimer = null;
         }
      }
      
      private function refreshTimerDisplay(param1:TimerEvent) : void
      {
      }
      
      private function start_Sta_Refresh() : void
      {
         var _loc1_:Date = null;
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         _loc1_ = null;
         _loc2_ = 0;
         _loc3_ = undefined;
         if(this.Timer_Sta == null)
         {
            this.timerTick = 1;
            _loc1_ = new Date(this.Server_Time * 1000);
            _loc2_ = _loc1_.getMinutes() % 30;
            _loc3_ = 30 - _loc2_;
            this.timerTick += _loc2_;
            this.Timer_Sta = new Timer(60000,_loc3_);
            this.Timer_Sta.addEventListener(TimerEvent.TIMER,this.Sta_refreshTimerDisplay);
            this.Timer_Sta.addEventListener(TimerEvent.TIMER_COMPLETE,this.sta_timerFinish);
            this.Timer_Sta.start();
            this.Server_Time += _loc3_ * 60;
         }
      }
      
      private function stop_Sta_Refresh() : void
      {
         if(this.Timer_Sta != null)
         {
            this.Timer_Sta.reset();
            this.Timer_Sta.stop();
            this.Timer_Sta.removeEventListener(TimerEvent.TIMER,this.Sta_refreshTimerDisplay);
            this.Timer_Sta.removeEventListener(TimerEvent.TIMER_COMPLETE,this.sta_timerFinish);
            this.Timer_Sta = null;
         }
      }
      
      private function Sta_refreshTimerDisplay_int() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         _loc1_ = 0;
         _loc2_ = 0;
         _loc3_ = this["clanStatusMc"];
         if(_loc3_["timer_StaRecover"])
         {
            _loc3_["timer_StaRecover"].gotoAndStop(this.timerTick);
            _loc1_ = int(Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA]);
            _loc2_ = int(Central.clan.proc.clanData[ClanData.CHARACTER_MAX_STAMINA]);
            _loc1_ += this.timerStaBonus;
            if(_loc1_ > _loc2_)
            {
               _loc1_ = _loc2_;
            }
            Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] = _loc1_;
            _loc3_["staminaBar"].scaleX = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] / _loc2_;
            _loc3_["staminaTxt"].text = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] + "/" + _loc2_;
            this.timerStaBonus = 0;
         }
         else
         {
            this.stop_Sta_Refresh();
         }
      }
      
      private function Sta_refreshTimerDisplay(param1:TimerEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["clanStatusMc"];
         if(this["clanStatusMc"])
         {
            ++this.timerTick;
            _loc2_["timer_StaRecover"].gotoAndStop(this.timerTick);
         }
         else
         {
            ++this.timerTick;
         }
      }
      
      private function sta_timerFinish(param1:TimerEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = 30 + int(Central.clan.proc.getAttackerBonus(ClanData.CLAN_STAMINA_BONUS));
         this.timerStaBonus += _loc4_;
         _loc5_ = this["clanStatusMc"];
         if(_loc5_ != null)
         {
            _loc5_["timer_StaRecover"].gotoAndStop(this.timerTick);
            _loc2_ = int(Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA]);
            _loc3_ = int(Central.clan.proc.clanData[ClanData.CHARACTER_MAX_STAMINA]);
            _loc2_ += this.timerStaBonus;
            if(_loc2_ > _loc3_)
            {
               _loc2_ = _loc3_;
            }
            Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] = _loc2_;
            _loc5_["staminaBar"].scaleX = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] / _loc3_;
            _loc5_["staminaTxt"].text = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] + "/" + _loc3_;
            this.timerStaBonus = 0;
            this.timerTick = 0;
            _loc5_["timer_StaRecover"].gotoAndStop(this.timerTick);
         }
         this.stop_Sta_Refresh();
         this.start_Sta_Refresh();
      }
      
      public function initBuildingButton(param1:MovieClip) : void
      {
         var _loc2_:String = null;
         _loc2_ = param1.name;
         switch(_loc2_)
         {
            case "ramenMc":
               param1["txt"].text = Central.main.langLib.btnTxt(ButtonData.RAMEN);
               param1["ramenMC2"].stop();
               param1["ramenMC2"].removeEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["ramenMC2"].addEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["ramenMC2"].removeEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               param1["ramenMC2"].addEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               break;
            case "hotSpringMc":
               param1["txt"].text = Central.main.langLib.btnTxt(ButtonData.HOTSPRING);
               param1["hotSpringMc2"].stop();
               param1["hotSpringMc2"].removeEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["hotSpringMc2"].addEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["hotSpringMc2"].removeEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               param1["hotSpringMc2"].addEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               break;
            case "templeMc":
               param1["txt"].text = Central.main.langLib.btnTxt(ButtonData.TEMPLE);
               param1["templeMc2"].stop();
               param1["templeMc2"].removeEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["templeMc2"].addEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["templeMc2"].removeEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               param1["templeMc2"].addEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               break;
            case "trainingHallMc":
               param1["txt"].text = Central.main.langLib.btnTxt(ButtonData.TRAININGHALL);
               param1["trainingHallMc"].stop();
               param1["trainingHallMc"].removeEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["trainingHallMc"].addEventListener(MouseEvent.MOUSE_OUT,this.onBuildingHoverOut);
               param1["trainingHallMc"].removeEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
               param1["trainingHallMc"].addEventListener(MouseEvent.MOUSE_OVER,this.onBuildingHoverOver);
         }
      }
      
      private function showTournament(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["tournamentMc"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      private function hideTournament(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["tournamentMc"];
         _loc2_.gotoAndPlay(Timeline.IDLE);
      }
      
      public function onTournament() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Object = null;
         _loc1_ = this["tournamentMc"];
         _loc1_.stop();
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideTournament);
         _loc2_ = Central.clan.getInstance().clanData;
         _loc1_["tournamentTitle"].text = Central.main.langLib.titleTxt(TitleData.TOURNAMENT);
         _loc1_["clanTokenTitle"].text = Central.main.langLib.titleTxt(TitleData.CLAN_TOKEN) + " :";
         _loc1_["clanTokenTxt"].text = _loc2_[ClanData.TOKEN];
         _loc1_["reqTokenTitle"].text = Central.main.langLib.titleTxt(TitleData.TOKENREQUIRED) + " :";
         _loc1_["reqTokenTxt"].text = int(_loc2_[ClanData.MEMBER_SLOTS]) * this.tournamentUnitCost;
         _loc1_["formulaTxt"].text = String(Central.main.langLib.get(463).replace("[tm]",_loc2_[ClanData.MEMBER_SLOTS])).replace("[cost]",this.tournamentUnitCost);
         Central.main.initButton(_loc1_["confirmBtn"],this.joinTournament,ButtonData.CONFIRM);
      }
      
      private function joinTournament(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         _loc2_ = Central.clan.getInstance().clanData;
         if(_loc2_[ClanData.MASTER_ID] == Central.main.getMainChar().getData(DBCharacterData.ID))
         {
            if(_loc2_[ClanData.TOKEN] < int(int(_loc2_[ClanData.MEMBER_SLOTS]) * this.tournamentUnitCost))
            {
               Central.main.showOk(Central.main.langLib.get(465),new Function());
               return;
            }
            if(this.connectingAmf)
            {
               return;
            }
            this.connectingAmf = true;
            Central.main.showAmfLoading();
            Central.main.amfClient.service("ClanService.joinTournament",[Central.main.account.getAccountSessionKey()],this.joinTournamentResposne);
         }
         else
         {
            Central.main.showOk(Central.main.langLib.get(464),new Function());
         }
      }
      
      private function joinTournamentResposne(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
         }
      }
      
      private function searchRequestClan(param1:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.getClanList",[Central.main.account.getAccountSessionKey()],this.searchRequestClanResponse);
      }
      
      private function searchRequestClanResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            _loc2_ = param1.result as int;
            switch(_loc2_)
            {
               case 0:
                  break;
               case 1:
                  this.ClanList = param1.clan_list as Array;
                  this["requestMemberListMc"].gotoAndStop(Timeline.SHOW);
                  this.ClanListPage = 1;
                  this.updateClanList();
            }
         }
      }
      
      public function onClanList() : void
      {
         var _loc1_:MovieClip = null;
         this.stop();
         _loc1_ = this["requestMemberListMc"];
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideSearchMemberList);
         Central.main.initButton(_loc1_["searchBtn"],this.searchRequestClanByID,ButtonData.SEARCH);
         Central.main.initButton(_loc1_["backBtn"],this.backButton,ButtonData.BACK);
         _loc1_["backBtn"].visible = false;
         _loc1_["searchTxt"].restrict = "0-9";
         this.onFocusOut();
         _loc1_["searchTxt"].addEventListener(FocusEvent.FOCUS_OUT,this.onFocusOut);
         _loc1_["searchTxt"].addEventListener(MouseEvent.CLICK,this.onClickSearchClanId);
      }
      
      private function onClickSearchClanId(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["requestMemberListMc"];
         _loc2_["searchTxt"].restrict = "0-9";
         _loc2_["searchTxt"].filters = null;
         _loc2_["searchTxt"].htmlText = String("<font color=\'#000000\'>" + this.saveTextClanId + "</font>");
         _loc2_["searchTxt"].type = TextFieldType.INPUT;
      }
      
      private function onFocusOut(param1:FocusEvent = null) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["requestMemberListMc"];
         if(_loc2_["searchTxt"].text == Central.main.langLib.get(1836))
         {
            this.saveTextClanId = "";
         }
         else
         {
            this.saveTextClanId = _loc2_["searchTxt"].text;
         }
         _loc2_["searchTxt"].htmlText = Central.main.langLib.get(1836);
         _loc2_["searchTxt"].filters = [this.dimFilter];
         _loc2_["searchTxt"].type = TextFieldType.DYNAMIC;
      }
      
      private function hideSearchMemberList(param1:MouseEvent) : void
      {
         stage.focus = null;
         this.gotoLabelSafe(this["requestMemberListMc"],Timeline.IDLE);
      }
      
      private function backButton(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["requestMemberListMc"];
         _loc2_["backBtn"].visible = false;
         this.searchRequestClan(param1);
      }
      
      private function searchRequestClanByID(param1:MouseEvent) : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc2_:MovieClip = this["requestMemberListMc"];
         this.onFocusOut();
         _loc3_ = StringUtil.trim(this.saveTextClanId);
         if(_loc3_ == null)
         {
            Central.main.showInfo(Central.main.langLib.get(169));
            return;
         }
         if(_loc3_.length == 0)
         {
            Central.main.showInfo(Central.main.langLib.get(169));
            return;
         }
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         _loc4_ = Central.main.getHash(_loc3_);
         Central.main.amfClient.service("ClanService.searchClan",[Central.main.account.getAccountSessionKey(),_loc4_,_loc3_],this.searchRequestClanByIDResponse);
      }
      
      private function searchRequestClanByIDResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:Object = null;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = null;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
            _loc2_ = param1.result as int;
            _loc3_ = this["requestMemberListMc"];
            switch(_loc2_)
            {
               case 0:
                  Central.main.showInfo(Central.main.langLib.get(149));
                  break;
               case 1:
                  _loc4_ = param1.clan_data;
                  if(int(_loc4_[ClanData.MEMBER_NUMBER]) >= int(_loc4_[ClanData.MEMBER_SLOTS]))
                  {
                     Central.main.showOk(String(Central.main.langLib.get(507)).replace("[valclanname]",_loc4_[ClanData.NAME]),new Function());
                  }
                  else
                  {
                     this.ClanList = [];
                     this.ClanList[0] = _loc4_;
                     this.ClanListPage = 1;
                     this.updateClanList();
                  }
                  _loc3_["backBtn"].visible = true;
            }
         }
      }
      
      private function updateClanList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:int = 0;
         _loc1_ = 0;
         _loc2_ = null;
         this.stop();
         _loc3_ = this["requestMemberListMc"];
         _loc3_.stop();
         _loc4_ = 0;
         _loc5_ = 8;
         _loc3_["closeBtn"].addEventListener(MouseEvent.CLICK,this.gotoNoClan);
         _loc3_["lbl_request_membership"].text = Central.main.langLib.titleTxt(TitleData.REQUESTMEMBERSHIP);
         _loc3_["lbl_request_remark"].text = Central.main.langLib.get(501);
         _loc3_["lbl_ranking"].text = Central.main.langLib.titleTxt(TitleData.RANKING);
         _loc3_["lbl_id"].text = Central.main.langLib.titleTxt(TitleData.CLANID);
         _loc3_["lbl_name"].text = Central.main.langLib.titleTxt(TitleData.CLANNAME);
         _loc3_["lbl_master"].text = Central.main.langLib.titleTxt(TitleData.CLANMASTER);
         _loc3_["lbl_member"].text = Central.main.langLib.titleTxt(TitleData.TOTALMEMBER);
         _loc3_["lbl_reputation"].text = Central.main.langLib.titleTxt(TitleData.REPUTATION);
         this.ClanListTotalPage = Math.ceil(this.ClanList.length / _loc5_);
         _loc6_ = int(this.ClanListPage * _loc5_);
         if(this.ClanList.length < _loc6_)
         {
            _loc6_ = int(this.ClanList.length);
         }
         _loc1_ = 0;
         while(_loc1_ < _loc5_)
         {
            _loc2_ = _loc3_["clan_" + String(_loc1_ + 1)];
            _loc2_.visible = false;
            _loc2_.buttonMode = false;
            _loc2_.gotoAndStop(Timeline.IDLE);
            _loc2_.removeEventListener(MouseEvent.CLICK,this.selectRequestClan);
            _loc2_.removeEventListener(MouseEvent.CLICK,this.selectRequestClanWarnig);
            _loc2_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            _loc2_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            _loc2_.alpha = 1;
            _loc1_++;
         }
         _loc1_ = (this.ClanListPage - 1) * _loc5_;
         while(_loc1_ < _loc6_)
         {
            _loc2_ = _loc3_["clan_" + String(_loc4_ + 1)];
            _loc4_++;
            if(this.ClanList[_loc1_])
            {
               _loc2_.clanId = this.ClanList[_loc1_].id;
               _loc2_.clanData = this.ClanList[_loc1_];
               if(this.ClanList.length > 1)
               {
                  _loc2_["rankingTxt"].text = _loc1_ + 1;
               }
               else
               {
                  _loc2_["rankingTxt"].text = "-";
               }
               _loc2_["idTxt"].text = this.ClanList[_loc1_][ClanData.ID];
               _loc2_["nameTxt"].text = this.ClanList[_loc1_][ClanData.NAME];
               _loc2_["masterNameTxt"].text = this.ClanList[_loc1_][ClanData.MASTER_NAME];
               _loc2_["totalMemberTxt"].text = this.ClanList[_loc1_][ClanData.MEMBER_NUMBER] + " / " + this.ClanList[_loc1_][ClanData.MEMBER_SLOTS];
               _loc2_["reputationTxt"].text = this.ClanList[_loc1_][ClanData.REPUTATION];
               _loc2_.visible = true;
               if(int(this.ClanList[_loc1_][ClanData.MEMBER_NUMBER]) >= int(this.ClanList[_loc1_][ClanData.MEMBER_SLOTS]))
               {
                  _loc2_.buttonMode = false;
                  _loc2_.filters = [this.glowFilter];
                  _loc2_.alpha = 0.5;
                  _loc2_.addEventListener(MouseEvent.CLICK,this.selectRequestClanWarnig);
                  _loc2_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
                  _loc2_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
               }
               else
               {
                  _loc2_.buttonMode = true;
                  _loc2_.addEventListener(MouseEvent.CLICK,this.selectRequestClan);
                  _loc2_.addEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
                  _loc2_.addEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
                  _loc2_.filters = null;
                  _loc2_.alpha = 1;
               }
            }
            _loc1_++;
         }
         _loc3_["pageTxt"].text = this.ClanListPage + " / " + this.ClanListTotalPage;
         _loc3_["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changeClanListPage);
         _loc3_["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changeClanListPage);
         Central.main.initButton(_loc3_["btn_sendrequest"],this.onClickRequest,ButtonData.SENDREQUEST);
      }
      
      private function selectRequestClanWarnig(param1:MouseEvent) : void
      {
         Central.main.showOk(Central.main.langLib.get(290),new Function());
      }
      
      private function onClickRequest(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:uint = 0;
         var _loc5_:MovieClip = null;
         var _loc6_:uint = 0;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = 8;
         _loc5_ = this["requestMemberListMc"];
         _loc6_ = 0;
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc3_ = _loc5_["clan_" + String(_loc2_ + 1)];
            if(_loc3_.currentLabel != Timeline.IDLE)
            {
               this.requestClanId = _loc3_.clanId;
               this.requestClanName = _loc3_.clanData[ClanData.NAME];
               _loc6_++;
            }
            _loc2_++;
         }
         if(_loc6_ == 0)
         {
            Central.main.showInfo(Central.main.langLib.get(162));
         }
         else
         {
            Central.main.showConfirmation(String(Central.main.langLib.get(502)).replace("[valclanname]",this.requestClanName),this.requestMembership,new Function(),false);
         }
      }
      
      private function requestMembership() : void
      {
         var _loc1_:String = null;
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         _loc1_ = Central.main.getHash(this.requestClanId);
         Central.main.amfClient.service("ClanService.requestMembership",[Central.main.account.getAccountSessionKey(),_loc1_,this.requestClanId],this.requestMembershipResponse);
      }
      
      private function requestMembershipResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(param1.message)
            {
               Central.main.showOk(param1.message,this.hide);
               return;
            }
            if(param1.has_clan)
            {
               Central.main.showOk(Central.main.langLib.get(1792)[11],this.hide);
               return;
            }
            Central.main.showOk(String(Central.main.langLib.get(506)).replace("[valclanname]",this.requestClanName),new Function());
         }
      }
      
      private function changeClanListPage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               --this.ClanListPage;
               if(this.ClanListPage <= 0)
               {
                  this.ClanListPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.ClanListPage;
               if(this.ClanListPage > this.ClanListTotalPage)
               {
                  this.ClanListPage = this.ClanListTotalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateClanList();
      }
      
      private function selectRequestClan(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         var _loc5_:uint = 0;
         var _loc6_:MovieClip = null;
         var _loc7_:MovieClip = null;
         _loc2_ = 0;
         _loc3_ = null;
         var _loc4_:uint = 0;
         _loc5_ = 8;
         _loc6_ = this["requestMemberListMc"];
         _loc2_ = 0;
         while(_loc2_ < _loc5_)
         {
            _loc3_ = _loc6_["clan_" + String(_loc2_ + 1)];
            _loc3_.gotoAndStop(Timeline.IDLE);
            if(!_loc3_.hasEventListener(MouseEvent.MOUSE_OVER))
            {
               _loc3_.addEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            }
            if(!_loc3_.hasEventListener(MouseEvent.MOUSE_OUT))
            {
               _loc3_.addEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            }
            _loc2_++;
         }
         _loc7_ = MovieClip(param1.currentTarget);
         if(_loc7_.currentLabel == Timeline.IDLE)
         {
            _loc7_.gotoAndStop("selected");
            _loc7_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            _loc7_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
         }
         else
         {
            _loc7_.gotoAndStop(Timeline.IDLE);
         }
      }
      
      private function gotoRequestMemberhelp(param1:MouseEvent = null) : void
      {
         this["howtoMc"].gotoAndStop(Timeline.SHOW);
      }
      
      public function onRequestMemberhelp() : void
      {
         var _loc1_:MovieClip = null;
         this.stop();
         _loc1_ = this["howtoMc"];
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.gotoNoClan);
         _loc1_["lbl_howto_title"].text = Central.main.langLib.get(503);
         _loc1_["lbl_howto_detail"].text = Central.main.langLib.get(504);
      }
      
      private function gotoNoClan(param1:MouseEvent) : void
      {
         this.gotoLabelSafe(this["howtoMc"],Timeline.IDLE);
         this.gotoLabelSafe(this["requestMemberListMc"],Timeline.IDLE);
         this.clearItemList();
         this.gotoAndPlay(this.NO_CLAN_TL);
      }
      
      private function clearItemList() : void
      {
         this.ClanList = [];
         this.ClanListPage = 1;
         this.ClanListTotalPage = 0;
         this.requestClanId = 0;
         this.requestClanName = "";
      }
      
      private function requestlist(param1:MouseEvent = null) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.getMemberRequest",[Central.main.account.getAccountSessionKey()],this.requestlistResponse);
      }
      
      private function requestlistResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         var _loc3_:String = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            _loc2_ = int(param1.result);
            switch(_loc2_)
            {
               case 0:
                  Central.main.showInfo(Central.main.langLib.get(505));
                  this.gotoLabelSafe(this["clanHallMc"]["recruitMc"],Timeline.IDLE);
                  break;
               case 1:
                  this.RequestList = param1.request_list as Array;
                  this.gotoAcceptRequestList(null);
            }
         }
      }
      
      private function gotoAcceptRequestList(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["clanHallMc"]["recruitMc"];
         _loc2_.gotoAndPlay(this.TL_ACCEPT_REQUEST_LIST);
      }
      
      private function HideAcceptRequestList(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["clanHallMc"]["recruitMc"];
         _loc2_.gotoAndStop(Timeline.IDLE);
      }
      
      public function onShowAcceptRequestList() : void
      {
         var _loc1_:MovieClip = null;
         this.stop();
         _loc1_ = this["clanHallMc"]["recruitMc"];
         _loc1_["closeBtn"].addEventListener(MouseEvent.CLICK,this.HideAcceptRequestList);
         _loc1_["lbl_acceptmembetrequest"].text = Central.main.langLib.titleTxt(TitleData.ACCEPTREQUESTMEMBERSHIP);
         _loc1_["lbl_id"].text = Central.main.langLib.titleTxt(TitleData.CHARACTERID);
         _loc1_["lbl_level"].text = Central.main.langLib.titleTxt(TitleData.LEVEL);
         _loc1_["lbl_name"].text = Central.main.langLib.titleTxt(TitleData.CHARACTERNAME);
         _loc1_["lbl_skill"].text = Central.main.langLib.titleTxt(TitleData.SKILLS);
         Central.main.initButton(_loc1_["btn_accept"],this.onClickAccept,ButtonData.ACCEPT);
         Central.main.initButton(_loc1_["btn_reject"],this.onClickReject,ButtonData.REJECT);
         Central.main.initButton(_loc1_["btn_rejectall"],this.onClickRejectAll,ButtonData.REJECTALL);
         this.updateAcceptRequestList();
      }
      
      private function updateAcceptRequestList() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:MovieClip = null;
         var _loc7_:String = null;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         _loc1_ = null;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc6_ = null;
         _loc7_ = null;
         _loc8_ = null;
         _loc9_ = 0;
         this.stop();
         _loc1_ = this["clanHallMc"]["recruitMc"];
         _loc1_.stop();
         _loc4_ = 0;
         _loc5_ = 8;
         this.RequestListTotalPage = Math.ceil(this.RequestList.length / _loc5_);
         if(this.RequestListTotalPage <= 0)
         {
            this.RequestListTotalPage = 1;
         }
         if(this.RequestListTotalPage < this.RequestListPage)
         {
            this.RequestListPage = this.RequestListTotalPage;
         }
         _loc9_ = int(this.RequestListPage * _loc5_);
         if(this.RequestList.length < _loc9_)
         {
            _loc9_ = int(this.RequestList.length);
         }
         _loc2_ = 0;
         while(_loc2_ < _loc5_)
         {
            _loc6_ = _loc1_["request_" + String(_loc2_ + 1)];
            _loc6_.visible = false;
            _loc6_.buttonMode = false;
            _loc6_.gotoAndStop(Timeline.IDLE);
            _loc6_.removeEventListener(MouseEvent.CLICK,this.selectAcceptRequestMember);
            _loc6_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            _loc6_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            _loc6_["idTxt"].text = "";
            _loc6_["lvTxt"].text = "";
            _loc6_["NameTxt"].text = "";
            _loc6_["icon_emblemMc"].gotoAndStop(1);
            _loc6_["iconWindMc"].gotoAndStop(1);
            _loc6_["iconLightingMc"].gotoAndStop(1);
            _loc6_["iconWaterMc"].gotoAndStop(1);
            _loc6_["iconFireMc"].gotoAndStop(1);
            _loc6_["iconEarthMc"].gotoAndStop(1);
            _loc6_.RequestData = null;
            _loc6_.Id = null;
            _loc2_++;
         }
         _loc2_ = (this.RequestListPage - 1) * _loc5_;
         while(_loc2_ < _loc9_)
         {
            _loc6_ = _loc1_["request_" + String(_loc4_ + 1)];
            _loc4_++;
            if(this.RequestList[_loc2_])
            {
               _loc6_.Id = this.RequestList[_loc2_].id;
               _loc6_.RequestData = this.RequestList[_loc2_];
               _loc6_["idTxt"].text = this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_ID];
               _loc6_["lvTxt"].text = this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_LEVEL];
               _loc6_["NameTxt"].text = this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_NAME];
               if(this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_ACCOUNT_TYPE] == 1)
               {
                  _loc6_["icon_emblemMc"].gotoAndStop(1);
               }
               else
               {
                  _loc6_["icon_emblemMc"].gotoAndStop(2);
               }
               _loc7_ = this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_SKILL_TYPE];
               _loc8_ = _loc7_.split(",");
               _loc3_ = 0;
               while(_loc3_ < _loc8_.length)
               {
                  switch(_loc8_[_loc3_])
                  {
                     case "wind":
                        _loc6_["iconWindMc"].gotoAndStop(2);
                        break;
                     case "lightning":
                        _loc6_["iconLightingMc"].gotoAndStop(2);
                        break;
                     case "water":
                        _loc6_["iconWaterMc"].gotoAndStop(2);
                        break;
                     case "fire":
                        _loc6_["iconFireMc"].gotoAndStop(2);
                        break;
                     case "earth":
                        _loc6_["iconEarthMc"].gotoAndStop(2);
                  }
                  _loc3_++;
               }
               _loc6_.visible = true;
               _loc6_.buttonMode = true;
               _loc6_.addEventListener(MouseEvent.CLICK,this.selectAcceptRequestMember);
               _loc6_.addEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
               _loc6_.addEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            }
            _loc2_++;
         }
         _loc1_["pageTxt"].text = this.RequestListPage + " / " + this.RequestListTotalPage;
         _loc1_["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changeAcceptRequestPage);
         _loc1_["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changeAcceptRequestPage);
      }
      
      private function changeAcceptRequestPage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               --this.RequestListPage;
               if(this.RequestListPage <= 0)
               {
                  this.RequestListPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "nextPageBtn":
               ++this.RequestListPage;
               if(this.RequestListPage > this.RequestListTotalPage)
               {
                  this.RequestListPage = this.RequestListTotalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateAcceptRequestList();
      }
      
      private function selectAcceptRequestMember(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:MovieClip = null;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = null;
         var _loc7_:uint = 0;
         _loc3_ = 8;
         _loc4_ = this["clanHallMc"]["recruitMc"];
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = _loc4_["request_" + String(_loc2_ + 1)];
            _loc5_.gotoAndStop(Timeline.IDLE);
            if(!_loc5_.hasEventListener(MouseEvent.MOUSE_OVER))
            {
               _loc5_.addEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            }
            if(!_loc5_.hasEventListener(MouseEvent.MOUSE_OUT))
            {
               _loc5_.addEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
            }
            _loc2_++;
         }
         _loc6_ = MovieClip(param1.currentTarget);
         if(_loc6_.currentLabel == Timeline.IDLE)
         {
            _loc6_.gotoAndStop("selected");
            _loc6_.removeEventListener(MouseEvent.MOUSE_OVER,this.MouseOverClanMember);
            _loc6_.removeEventListener(MouseEvent.MOUSE_OUT,this.MouseOutClanMember);
         }
         else
         {
            _loc6_.gotoAndStop(Timeline.IDLE);
         }
      }
      
      private function onClickAccept(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:uint = 0;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = 0;
         _loc3_ = 8;
         _loc4_ = this["clanHallMc"]["recruitMc"];
         _loc6_ = 0;
         this.ObjAcceptMember = null;
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = _loc4_["request_" + String(_loc2_ + 1)];
            if(_loc5_.currentLabel != Timeline.IDLE)
            {
               this.ObjAcceptMember = _loc5_.RequestData;
               _loc6_++;
            }
            _loc2_++;
         }
         if(_loc6_ != 1)
         {
            Central.main.showInfo(Central.main.langLib.get(508));
         }
         else
         {
            Central.main.showConfirmation(String(Central.main.langLib.get(509)).replace("[valplayername]",this.ObjAcceptMember[ClanData.REQUEST_MAMBER_NAME]),this.AcceptMembership,new Function(),false);
         }
      }
      
      private function AcceptMembership() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         _loc1_ = null;
         _loc2_ = null;
         if(this.connectingAmf)
         {
            return;
         }
         if(this.ObjAcceptMember == null)
         {
            return;
         }
         _loc1_ = this.ObjAcceptMember[ClanData.REQUEST_MAMBER_ID];
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         _loc2_ = Central.main.getHash(_loc1_);
         Central.main.amfClient.service("ClanManagement.acceptMemberRequest",[Central.main.account.getAccountSessionKey(),_loc2_,_loc1_],this.AcceptMembershipResponse);
      }
      
      private function AcceptMembershipResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         _loc2_ = null;
         _loc3_ = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            _loc2_ = this.ObjAcceptMember[ClanData.REQUEST_MAMBER_NAME];
            _loc3_ = param1.result as int;
            switch(_loc3_)
            {
               case 0:
                  Central.main.showInfo(String(Central.main.langLib.get(511)).replace("[valplayername]",_loc2_));
                  this.ClearMembership("ObjAcceptMember");
                  Central.clan.getInstance().clanData[ClanData.MEMBER_NUMBER] = String(int(Central.clan.getInstance().clanData[ClanData.MEMBER_NUMBER]) + 1);
                  if(this.clickInviteFrom == this.TL_MEMBER_LIST)
                  {
                     this.memberList = this.memberList.concat(GF.objectToArray(param1.accept_member as Object));
                     this.updateMemberList();
                  }
                  else
                  {
                     this.onClanProfile();
                  }
                  break;
               case 1:
                  Central.main.showInfo(String(Central.main.langLib.get(513)).replace("[valplayername]",_loc2_));
                  this.ClearMembership("ObjAcceptMember");
                  break;
               case 2:
                  Central.main.showInfo(Central.main.langLib.get(512));
                  break;
               case 3:
                  Central.main.showOk(Central.main.langLib.get(1792)[12],this.requestlist);
            }
            this.updateAcceptRequestList();
         }
      }
      
      private function onClickReject(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:uint = 0;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = null;
         _loc6_ = 0;
         _loc3_ = 8;
         _loc4_ = this["clanHallMc"]["recruitMc"];
         _loc6_ = 0;
         this.ObjRejectMember = null;
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = _loc4_["request_" + String(_loc2_ + 1)];
            if(_loc5_.currentLabel != Timeline.IDLE)
            {
               this.ObjRejectMember = _loc5_.RequestData;
               _loc6_++;
            }
            _loc2_++;
         }
         if(_loc6_ != 1)
         {
            Central.main.showInfo(Central.main.langLib.get(508));
         }
         else
         {
            Central.main.showConfirmation(String(Central.main.langLib.get(514)).replace("[valplayername]",this.ObjRejectMember[ClanData.REQUEST_MAMBER_NAME]),this.RejectMembership,new Function(),false);
         }
      }
      
      private function RejectMembership() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         _loc1_ = null;
         _loc2_ = null;
         if(this.connectingAmf)
         {
            return;
         }
         if(this.ObjRejectMember == null)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         _loc1_ = this.ObjRejectMember[ClanData.REQUEST_MAMBER_ID];
         _loc2_ = Central.main.getHash(_loc1_);
         Central.main.amfClient.service("ClanManagement.rejectMemberRequest",[Central.main.account.getAccountSessionKey(),_loc2_,_loc1_],this.RejectMembershipResponse);
      }
      
      private function RejectMembershipResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         _loc2_ = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            _loc2_ = this.ObjRejectMember[ClanData.REQUEST_MAMBER_NAME];
            Central.main.showInfo(String(Central.main.langLib.get(510)).replace("[valplayername]",_loc2_));
            this.ClearMembership("ObjRejectMember");
            this.updateAcceptRequestList();
         }
      }
      
      private function ClearMembership(param1:String) : void
      {
         var _loc2_:uint = 0;
         _loc2_ = 0;
         switch(param1)
         {
            case "ObjRejectMember":
               _loc2_ = 0;
               while(_loc2_ < this.RequestList.length)
               {
                  if(this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_ID] == this.ObjRejectMember[ClanData.REQUEST_MAMBER_ID])
                  {
                     this.RequestList.splice(_loc2_,1);
                     _loc2_--;
                  }
                  _loc2_++;
               }
               this.ObjRejectMember = null;
               this.updateAcceptRequestList();
               break;
            case "ObjAcceptMember":
               _loc2_ = 0;
               while(_loc2_ < this.RequestList.length)
               {
                  if(this.RequestList[_loc2_][ClanData.REQUEST_MAMBER_ID] == this.ObjAcceptMember[ClanData.REQUEST_MAMBER_ID])
                  {
                     this.RequestList.splice(_loc2_,1);
                     _loc2_--;
                  }
                  _loc2_++;
               }
               this.ObjAcceptMember = null;
               this.updateAcceptRequestList();
               break;
            case "ALL":
               this.ObjAcceptMember = null;
               this.ObjRejectMember = null;
               this.RequestList = [];
               this.updateAcceptRequestList();
         }
      }
      
      private function onClickRejectAll(param1:MouseEvent) : void
      {
         if(this.RequestList.length > 0)
         {
            Central.main.showConfirmation(Central.main.langLib.get(515),this.RejectAllMembership,new Function());
         }
         else
         {
            Central.main.showOk(Central.main.langLib.get(505),new Function());
         }
      }
      
      private function RejectAllMembership() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanManagement.rejectAllMemberRequest",[Central.main.account.getAccountSessionKey()],this.RejectAllMembershipResponse);
      }
      
      private function RejectAllMembershipResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            Central.main.showInfo(Central.main.langLib.get(516));
            this.ClearMembership("ALL");
            this.updateAcceptRequestList();
         }
      }
      
      private function showBuyStamin(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = null;
         _loc2_ = this["stamin_panel"];
         _loc2_.gotoAndStop(Timeline.SHOW);
      }
      
      private function hideBuyStamin(param1:MouseEvent = null) : void
      {
         this.gotoLabelSafe(this["stamin_panel"],Timeline.IDLE);
      }
      
      public function onShowBuyStamina() : void
      {
         var _loc1_:Object = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc1_ = null;
         _loc2_ = null;
         _loc3_ = 0;
         _loc4_ = 0;
         _loc1_ = Central.clan.getInstance().clanData;
         var _loc5_:* = Central.main.getMainChar();
         _loc2_ = this["stamin_panel"];
         _loc2_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideBuyStamin);
         _loc2_["lbl_title_buystamina"].text = Central.main.langLib.titleTxt(TitleData.BUYSTAMINA);
         _loc2_["lbl_title_restoresta"].text = Central.main.langLib.titleTxt(TitleData.RESTORATION);
         _loc2_["lbl_title_increasemaxsta"].text = Central.main.langLib.titleTxt(TitleData.INCREASEMAXSTAMINA);
         _loc2_["lbl_title_restoresta_cost"].text = Central.main.langLib.titleTxt(TitleData.COST) + ":";
         _loc2_["lbl_title_increasemaxsta_cost"].text = Central.main.langLib.titleTxt(TitleData.COST) + ":";
         _loc2_["txt_upgrade_maxsta_cost"].text = this.Upgrade_Sta_requiretoken;
         _loc2_["staRollTxt"].text = this.itemOnigiri;
         Central.main.showDynamicTooltip(_loc2_["staRollIconMc"],String("<font size=\'16\'>" + Central.main.langLib.get(1792)[22] + "</font>"));
         if(this.itemOnigiri > 0)
         {
            _loc2_["tokenMc"].visible = false;
            _loc2_["txt_restore_sta_cost"].visible = false;
            _loc2_["staRollMc"].visible = true;
            _loc2_["txt_restore_sta_roll"].visible = true;
            _loc2_["txt_restore_sta_roll"].text = this.ORIGIRI_NEED;
         }
         else
         {
            _loc2_["tokenMc"].visible = true;
            _loc2_["txt_restore_sta_cost"].visible = true;
            _loc2_["staRollMc"].visible = false;
            _loc2_["txt_restore_sta_roll"].visible = false;
            _loc2_["txt_restore_sta_cost"].text = this.Restore_Sta_requiretoken;
         }
         _loc2_["txt_restore_sta_description"].text = Central.main.langLib.get(518);
         _loc2_["txt_upgrade_maxsta_description"].text = Central.main.langLib.get(519);
         _loc3_ = int(_loc1_[ClanData.CHARACTER_STAMINA]);
         _loc4_ = int(_loc1_[ClanData.CHARACTER_MAX_STAMINA]);
         _loc2_["staminaBar"].scaleX = this.Restore_Sta_barratio * (_loc3_ / _loc4_);
         _loc2_["txt_stamina_cur"].text = String(_loc3_) + "/" + String(_loc4_);
         if(_loc4_ + this.Upgrade_Sta_Amt > this.Upgrade_Sta_Max)
         {
            _loc2_["lbl_title_max"].text = "";
            _loc2_["lbl_title_max_upgradeto"].text = Central.main.langLib.get(159) + ":";
            _loc2_["txt_maxsta_cur"].text = "";
            _loc2_["txt_maxsta_upgradeto"].text = String(this.Upgrade_Sta_Max);
            _loc2_["btn_upgrade"].filters = [this.dimFilter];
            this.disableButton(_loc2_["btn_upgrade"],this.UpgradeStamina,ButtonData.UPGRADESTA);
            _loc2_["btn_upgrade"].addEventListener(MouseEvent.CLICK,this.OverMaxStaAlertmsg);
         }
         else
         {
            _loc2_["lbl_title_max"].text = Central.main.langLib.get(159) + ":";
            _loc2_["lbl_title_max_upgradeto"].text = Central.main.langLib.get(159) + ":";
            _loc2_["txt_maxsta_cur"].text = String(_loc4_);
            _loc2_["txt_maxsta_upgradeto"].text = String(_loc4_ + this.Upgrade_Sta_Amt);
            _loc2_["btn_upgrade"].filters = null;
            Central.main.initButton(_loc2_["btn_upgrade"],this.UpgradeStamina,ButtonData.UPGRADESTA);
            _loc2_["btn_upgrade"].removeEventListener(MouseEvent.CLICK,this.OverMaxStaAlertmsg);
         }
         Central.main.initButton(_loc2_["btn_restore"],this.RestoreStamina,ButtonData.RESTORESTA);
      }
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = false;
         param1.gotoAndStop(1);
         param1.removeEventListener(MouseEvent.MOUSE_OUT,this.onDisableButtonHover);
         param1.addEventListener(MouseEvent.MOUSE_OUT,this.onDisableButtonHover);
         param1.removeEventListener(MouseEvent.MOUSE_OVER,this.onDisableButtonHover);
         param1.addEventListener(MouseEvent.MOUSE_OVER,this.onDisableButtonHover);
         if(param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
         }
         if(param3 != null)
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
      }
      
      private function onDisableButtonHover(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      private function onBuildingHoverOut(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      private function onBuildingHoverOver(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(2);
      }
      
      private function OverMaxStaAlertmsg(param1:MouseEvent) : void
      {
         Central.main.showOk(String(Central.main.langLib.get(524)).replace("[valstaamt]",this.Upgrade_Sta_Max),new Function());
      }
      
      private function RestoreStamina(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = 0;
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = 0;
         _loc8_ = null;
         _loc2_ = int(Central.main.account.getAccountBalance());
         _loc3_ = Central.clan.getInstance().clanData;
         _loc4_ = int(_loc3_[ClanData.CHARACTER_STAMINA]);
         _loc5_ = int(_loc3_[ClanData.CHARACTER_MAX_STAMINA]);
         _loc6_ = Math.abs(_loc5_ - (_loc4_ + this.Restore_Sta_Amt));
         _loc7_ = Math.abs(_loc5_ - _loc4_);
         if(this.itemOnigiri > 0)
         {
            if(_loc4_ + this.Restore_Sta_Amt > _loc5_)
            {
               _loc8_ = Central.main.langLib.get(522);
               _loc8_ = String(_loc8_).replace("[valmaxsta]",_loc5_);
               _loc8_ = String(_loc8_).replace("[valstacanrestore]",String(_loc7_));
               _loc8_ = String(_loc8_).replace("[valstaremain]",String(_loc6_));
               Central.main.showConfirmation(_loc8_,this.ConfirmRestoreStamina,new Function());
               return;
            }
            _loc8_ = Central.main.langLib.get(520);
            _loc8_ = String(_loc8_).replace("[valtokenrequired]",String(this.ORIGIRI_NEED));
            _loc8_ = String(_loc8_).replace("[valstaamt]",String(this.Restore_Sta_Amt));
            _loc8_ = String(_loc8_).replace("[valname]",Central.main.langLib.get(1792)[22]);
            Central.main.showConfirmation(_loc8_,this.ConfirmRestoreStamina,new Function());
         }
         else if(_loc2_ < this.Restore_Sta_requiretoken)
         {
            Central.main.showInfo(Central.main.langLib.get(166));
         }
         else
         {
            if(_loc4_ + this.Restore_Sta_Amt > _loc5_)
            {
               _loc8_ = Central.main.langLib.get(522);
               _loc8_ = String(_loc8_).replace("[valmaxsta]",_loc5_);
               _loc8_ = String(_loc8_).replace("[valstacanrestore]",String(_loc7_));
               _loc8_ = String(_loc8_).replace("[valstaremain]",String(_loc6_));
               Central.main.showConfirmation(_loc8_,this.ConfirmRestoreStamina,new Function());
               return;
            }
            _loc8_ = Central.main.langLib.get(520);
            _loc8_ = String(_loc8_).replace("[valtokenrequired]",String(this.Restore_Sta_requiretoken));
            _loc8_ = String(_loc8_).replace("[valstaamt]",String(this.Restore_Sta_Amt));
            _loc8_ = String(_loc8_).replace("[valname]",Central.main.langLib.get(1390));
            Central.main.showConfirmation(_loc8_,this.ConfirmRestoreStamina,new Function());
         }
      }
      
      private function ConfirmRestoreStamina() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.buyStamina",[Central.main.account.getAccountSessionKey()],this.RestoreStaminaResponse);
      }
      
      private function RestoreStaminaResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            if(param1.show_captcha)
            {
               if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
               {
                  Central.main.getMainMc().showWebView({"action":"show_captcha"});
               }
               else
               {
                  ExternalInterface.call("eval","parent.postMessage({action: \'show_captcha\'}, \'*\');");
               }
            }
            if(param1.quit_clan)
            {
               this.membershipRemoved();
               return;
            }
            Central.main.tracking.trackClanStamina(Central.main.tracking.TRACK_REFILL,this.Restore_Sta_requiretoken);
            if(param1.result)
            {
               _loc5_ = param1.result as int;
               if(_loc5_ == 9)
               {
                  Central.main.showOk(Central.main.langLib.get(501),new Function());
                  return;
               }
            }
            if(this.itemOnigiri > 0)
            {
               this.itemOnigiri -= this.ORIGIRI_NEED;
            }
            else
            {
               Central.main.account.balance = int(Central.main.account.getAccountBalance()) - this.Restore_Sta_requiretoken;
            }
            Central.main.showOk(String(Central.main.langLib.get(521)).replace("[valstaamt]",String(this.Restore_Sta_Amt)),new Function());
            _loc2_ = int(Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA]);
            _loc3_ = int(Central.clan.proc.clanData[ClanData.CHARACTER_MAX_STAMINA]);
            _loc2_ += this.Restore_Sta_Amt;
            if(_loc2_ > _loc3_)
            {
               _loc2_ = _loc3_;
            }
            Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] = _loc2_;
            _loc4_ = this["clanStatusMc"];
            _loc4_["staminaBar"].scaleX = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] / _loc3_;
            _loc4_["staminaTxt"].text = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] + "/" + _loc3_;
            this.hideBuyStamin(null);
            this.gotoBase(null);
         }
      }
      
      private function UpgradeStamina(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         _loc2_ = 0;
         _loc3_ = null;
         _loc4_ = 0;
         _loc5_ = null;
         _loc2_ = int(Central.main.account.getAccountBalance());
         _loc3_ = Central.clan.getInstance().clanData;
         _loc4_ = int(_loc3_[ClanData.CHARACTER_MAX_STAMINA]);
         if(_loc4_ + this.Upgrade_Sta_Amt > this.Upgrade_Sta_Max)
         {
            Central.main.showInfo(String(Central.main.langLib.get(524)).replace("[valstaamt]",this.Upgrade_Sta_Max));
            return;
         }
         if(_loc2_ < this.Upgrade_Sta_requiretoken)
         {
            Central.main.showInfo(Central.main.langLib.get(166));
         }
         else
         {
            _loc5_ = Central.main.langLib.get(523);
            _loc5_ = String(_loc5_).replace("[valtokenrequired]",String(this.Upgrade_Sta_requiretoken));
            _loc5_ = String(_loc5_).replace("[valstaamt]",String(this.Upgrade_Sta_Amt + _loc4_));
            Central.main.showConfirmation(_loc5_,this.ConfirmUpgradeStamina,new Function());
         }
      }
      
      private function ConfirmUpgradeStamina() : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ClanService.upgradeStamina",[Central.main.account.getAccountSessionKey()],this.UpgradeStaminaResponse);
      }
      
      private function UpgradeStaminaResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            Central.main.tracking.trackClanStamina(Central.main.tracking.TRACK_UPGRADE,this.Upgrade_Sta_requiretoken);
            if(param1.result)
            {
               _loc5_ = param1.result as int;
               if(_loc5_ == 9)
               {
                  Central.main.showOk(Central.main.langLib.get(501),new Function());
                  return;
               }
            }
            _loc2_ = param1.max_stamina as int;
            Central.main.account.balance = int(Central.main.account.getAccountBalance()) - this.Upgrade_Sta_requiretoken;
            Central.main.showOk(String(Central.main.langLib.get(525)).replace("[valstaamt]",String(_loc2_)),new Function());
            _loc3_ = int(_loc2_);
            Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] = _loc3_;
            Central.clan.proc.clanData[ClanData.CHARACTER_MAX_STAMINA] = _loc3_;
            _loc4_ = this["clanStatusMc"];
            _loc4_["staminaBar"].scaleX = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] / _loc3_;
            _loc4_["staminaTxt"].text = Central.clan.proc.clanData[ClanData.CHARACTER_STAMINA] + "/" + _loc3_;
            this.hideBuyStamin(null);
            this.gotoBase(null);
         }
      }
      
      private function updateBonusBoard() : void
      {
         var _loc1_:* = undefined;
         _loc1_ = undefined;
         _loc1_ = this["bonusBoardMc"];
         if(this.showBonusBoard)
         {
            _loc1_.gotoAndStop(Timeline.SHOW);
            _loc1_["bonusBoardTxt_0"].text = this.newClanLangArr[23].replace("[valreputation]",this.bonusBoardReputationArr[0]);
            _loc1_["bonusBoardTxt_1"].text = this.newClanLangArr[24].replace("[valreputation]",this.bonusBoardReputationArr[1]);
            _loc1_["bonusBoardTxt_2"].text = this.newClanLangArr[25].replace("[valreputation]",this.bonusBoardReputationArr[2]);
            _loc1_["btnQuestion"].addEventListener(MouseEvent.CLICK,this.bbGotoHelp);
            if(this.bonusBoardReputationArr[0] >= this.bonusBoardReputationArr[1])
            {
               _loc1_["tick_0"].visible = true;
               _loc1_["tick_0"].alpha = 0.7;
            }
            else
            {
               _loc1_["tick_0"].visible = false;
            }
         }
         else
         {
            _loc1_.gotoAndStop(Timeline.IDLE);
         }
      }
      
      private function bbGotoHelp(param1:MouseEvent) : void
      {
         if(AppData.lang == AppData.ZH)
         {
            Central.main.gotoURL("http://www.ninjasaga.com/support/clan_daily_reward.php?lang=zh","_blank");
         }
         else
         {
            Central.main.gotoURL("http://www.ninjasaga.com/support/clan_daily_reward.php?lang=en","_blank");
         }
      }
      
      private function updateSeasonTimer() : void
      {
         var _loc1_:Date = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:Object = null;
         _loc1_ = null;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = null;
         _loc5_ = null;
         _loc1_ = new Date();
         _loc2_ = _loc1_.time / 1000 - this.lastSyncTime;
         if(_loc2_ <= 0)
         {
            return;
         }
         Out.debug(this,"updateSeasonTimer :: timeDiff >> " + _loc2_);
         _loc3_ = this.remainingTime - _loc2_;
         this.intervalTime -= 15;
         if(this.intervalTime <= 0)
         {
            this.intervalTime = this.SYNC_INTERVAL;
            this.syncRemainingTime();
         }
         _loc4_ = this["clanStatusMc"];
         if(_loc4_ == null)
         {
            Out.error(this,"updateSeasonTimer :: statusMc is null");
            return;
         }
         _loc4_["extraTimeMc"].visible = false;
         Central.main.showDynamicTooltip(_loc4_["timerMask"],String("<font size=\'16\'>" + Central.main.langLib.get(1121) + "</font>"));
         _loc5_ = this.convertTimeToDate(_loc3_);
         _loc4_["dayTxt"].text = _loc5_.day;
         _loc4_["hourTxt"].text = this.convertToDigit(_loc5_.hour,2);
         _loc4_["minTxt"].text = this.convertToDigit(_loc5_.minute,2);
         _loc4_["dayNameTxt"].text = "D";
         _loc4_["hourNameTxt"].text = "H";
         _loc4_["minNameTxt"].text = "M";
      }
      
      private function convertTimeToDate(param1:int) : Object
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         _loc2_ = 0;
         _loc3_ = 0;
         _loc4_ = 0;
         _loc5_ = null;
         _loc2_ = Math.floor(param1 / (60 * 60 * 24));
         param1 -= _loc2_ * 60 * 60 * 24;
         _loc3_ = Math.floor(param1 / (60 * 60));
         param1 -= _loc3_ * 60 * 60;
         _loc4_ = Math.floor(param1 / 60);
         param1 -= _loc4_ * 60;
         _loc5_ = {};
         _loc5_.day = _loc2_;
         _loc5_.hour = _loc3_;
         _loc5_.minute = _loc4_;
         _loc5_.second = param1;
         return _loc5_;
      }
      
      private function convertToDigit(param1:String, param2:int) : String
      {
         if(param1 == null)
         {
            param1 = "";
         }
         while(param1.length < param2)
         {
            param1 = "0" + param1;
         }
         return param1;
      }
      
      private function syncRemainingTime() : void
      {
         Central.main.amfClient.service("ClanService.getRemainingTime",[Central.main.account.getAccountSessionKey()],this.syncRemainingTimeResponse);
      }
      
      private function syncRemainingTimeResponse(param1:Object) : void
      {
         var _loc2_:Date = null;
         _loc2_ = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.remainingTime = param1.remaining_time;
            _loc2_ = new Date();
            this.lastSyncTime = _loc2_.time / 1000;
         }
      }
      
      private function membershipRemoved() : void
      {
         Central.main.showOk(Central.main.langLib.get(1792)[6],this.membershipRemovedHidePanel);
      }
      
      private function membershipRemovedHidePanel() : void
      {
         Central.clan.getInstance().buildingData = null;
         this.hide();
      }
      
      private function clanRemoved() : void
      {
         this.hideBattleSelect();
         this.connectingAmf = false;
         this.loadWarList();
      }
      
      private function recruitMemberQuit() : void
      {
         this.gotoLabelSafe(this["battleSelectMc"],Timeline.IDLE);
         this.loadBattleMemberList();
      }
      
      public function onChangeName() : void
      {
         this["clanHallMc"]["changeNameMc"]["lbl_changeTxt"].text = AppData.lang == AppData.ZH ? "家族更改名稱" : "Clan Rename";
         this["clanHallMc"]["changeNameMc"]["lbl_changeNameWarn"].text = AppData.lang == AppData.ZH ? "請於下方空白攔輸入您新的家族名稱" : "Please enter your new clan name";
         this["clanHallMc"]["changeNameMc"]["changeNameTxt"].restrict = "A-Z a-z";
         this["clanHallMc"]["changeNameMc"]["changeNameTxt"].maxChars = 16;
         this["clanHallMc"]["changeNameMc"]["tokenTxt"].text = this.changeFree;
         this["clanHallMc"]["changeNameMc"]["closeBtn"].removeEventListener(MouseEvent.CLICK,this.hideChangeName);
         this["clanHallMc"]["changeNameMc"]["closeBtn"].addEventListener(MouseEvent.CLICK,this.hideChangeName);
         Central.main.initButton(this["clanHallMc"]["changeNameMc"]["changeBtn"],this.onClickChangeName,AppData.lang == AppData.ZH ? "重新命名" : "Rename");
      }
      
      private function onClickShowChange(param1:MouseEvent) : void
      {
         this["clanHallMc"]["changeNameMc"].gotoAndPlay("show");
      }
      
      private function hideChangeName(param1:MouseEvent) : void
      {
         stage.focus = null;
         this["clanHallMc"]["changeNameMc"].gotoAndPlay("idle");
      }
      
      private function onClickChangeName(param1:MouseEvent) : void
      {
         if(int(Central.clan.getInstance().clanData[ClanData.TOKEN]) < this.changeFree)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "你的家族藍幣不足" : "Your clan token is not enough");
            return;
         }
         if(this["clanHallMc"]["changeNameMc"]["changeNameTxt"].text.length == 0 || this["clanHallMc"]["changeNameMc"]["changeNameTxt"].text.indexOf(" ") == 0)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "名稱不能空白" : "Name mush not be empty");
            return;
         }
         Central.main.showConfirmation(AppData.lang == AppData.ZH ? "您確定要使用3000家族藍幣來更改家族名稱嗎?" : "Are you sure rename your clan name by using 3000 clan tokens?",this.confirmChange,new Function());
      }
      
      private function confirmChange() : void
      {
         var _loc1_:String = null;
         _loc1_ = null;
         Central.main.showAmfLoading();
         this.newClanName = this["clanHallMc"]["changeNameMc"]["changeNameTxt"].text;
         _loc1_ = Central.main.getHash(this.newClanName);
         Central.main.amfClient.service("ClanManagement.changeClanName",[Central.main.account.getAccountSessionKey(),this.newClanName,_loc1_],this.confirmChangeRrsponse);
      }
      
      private function confirmChangeRrsponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(param1.same_name)
            {
               Central.main.showInfo(AppData.lang == AppData.ZH ? "家稱名稱已被使用" : "This name is used");
               return;
            }
            this.hideChangeName(null);
            Central.clan.getInstance().clanData[ClanData.NAME] = this.newClanName;
            Central.clan.getInstance().clanData[ClanData.TOKEN] = int(Central.clan.getInstance().clanData[ClanData.TOKEN]) - this.changeFree;
            this["clanHallMc"]["tokenTxt"].text = Central.clan.getInstance().clanData[ClanData.TOKEN];
            this["clanHallMc"]["nameTxt"].text = Central.clan.getInstance().clanData[ClanData.NAME];
            Central.main.showInfo(AppData.lang == AppData.ZH ? "更改成功" : "Changed");
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         this.onNoClan();
      }
      
      internal function frame13() : *
      {
         this.onBase();
      }
      
      internal function frame17() : *
      {
         this.onBattleList();
      }
      
      internal function frame22() : *
      {
         this.onClanHall();
      }
      
      internal function frame27() : *
      {
         this.onShowGroupAssignment();
      }
   }
}

