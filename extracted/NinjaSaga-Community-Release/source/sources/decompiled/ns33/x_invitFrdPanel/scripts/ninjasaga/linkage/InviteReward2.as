package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class InviteReward2 extends MovieClip
   {
      
      public var normalBG:MovieClip;
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var CLAIM_REWARD_ARR:Array = new Array();
      
      private var langArr:Array = [];
      
      private const InviteFri_PER_PAGE:int = 9;
      
      private var pet_id:int;
      
      private var pet_swfName:String;
      
      private var currentPageNum:uint;
      
      private var Maxpage:uint;
      
      private var selectedRewardObj:Object;
      
      public function InviteReward2()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,9,this.frame10,19,this.frame20);
         this.langArr = Central.main.langLib.get(1587);
      }
      
      public function show() : void
      {
         switch(AppData.type)
         {
            case AppData.RR:
               break;
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FacebookService.getInviteRecord",[Central.main.account.getAccountSessionKey()],this.gotInviteRecord);
               break;
            default:
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FacebookService.getInviteRecord",[Central.main.account.getAccountSessionKey()],this.gotInviteRecord);
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function gotInviteRecord(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            Central.main.friendship_kunai = param1.friendship_kunai;
            this.CLAIM_REWARD_ARR = param1.reward_list;
            this.Maxpage = Math.ceil((this.CLAIM_REWARD_ARR.length - 1) / this.InviteFri_PER_PAGE);
            this.currentPageNum = 1;
            this.removeInactiveReward();
            this.gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function removeInactiveReward() : void
      {
         var _loc1_:uint = 0;
         if(this.CLAIM_REWARD_ARR != null)
         {
            _loc1_ = 0;
            while(_loc1_ < this.CLAIM_REWARD_ARR.length)
            {
               if(!this.CLAIM_REWARD_ARR[_loc1_].active)
               {
                  this.CLAIM_REWARD_ARR.splice(_loc1_,1);
                  _loc1_--;
               }
               _loc1_++;
            }
         }
         this.CLAIM_REWARD_ARR.sortOn(["priority","price"],[Array.NUMERIC,Array.NUMERIC]);
      }
      
      public function onIdle(param1:MovieClip) : void
      {
         this.stop();
         if(Central.main.Features.THEME_CNY)
         {
            this["normalBG"].visible = false;
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = param1["panel"];
         if(Central.main.Features.THEME_CNY)
         {
            _loc3_.gotoAndStop(2);
         }
         else if(Central.main.Features.EVENT_RR_PROMOTE_EVENT)
         {
            _loc3_.gotoAndStop(3);
         }
         _loc3_["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         this.updateGoldDisplay();
         Central.main.initButton(_loc3_["convertBtn"],this.showConvertGold,ButtonData.BUYGOLD);
         Central.main.initButton(_loc3_["getMoreBtn"],this.showPaymentGateway,ButtonData.GETMORE);
         _loc3_["titletxt"].text = this.langArr[0];
         _loc3_["noticeTxt"].htmlText = "<font color=\'#FFFFFF\'>" + this.langArr[1] + "</font>";
         _loc3_["requirement"].text = this.langArr[2];
         Central.main.showDynamicTooltip(_loc3_["kunaiIcon"],String("<font size=\'16\'>" + this.langArr[25] + "</font>"),true);
         _loc3_["kunaiTxt"].text = Central.main.friendship_kunai;
         if(AppData.type == AppData.RR)
         {
            _loc3_["featureTxt"].text = this.langArr[17];
            _loc3_["dateTxt"].text = this.langArr[18];
         }
         else
         {
            _loc3_["featureTxt"].text = this.langArr[19];
            _loc3_["dateTxt"].text = "";
            _loc3_["dateTxt"].visible = false;
         }
         switch(AppData.lang)
         {
            case AppData.ZH:
               _loc3_["returnTitletxt_" + AppData.EN].visible = false;
               _loc3_["returnDectxt_" + AppData.EN].visible = false;
               break;
            default:
               _loc3_["returnTitletxt_" + AppData.ZH].visible = false;
               _loc3_["returnDectxt_" + AppData.ZH].visible = false;
         }
         Central.main.initButton(_loc3_["recruitBtn"],this.gotoInvitePage,ButtonData.INVITEFRIENDS);
         this.updateRewardList();
      }
      
      private function clearRewardList() : void
      {
         var _loc2_:uint = 0;
         var _loc1_:MovieClip = this["panel"];
         _loc2_ = 0;
         while(_loc2_ < 10)
         {
            GF.removeAllChild(_loc1_["item" + _loc2_]["holder"]);
            GF.removeAllChild(_loc1_["item" + _loc2_]["skillIcon"]["iconHolder"]);
            _loc1_["item" + _loc2_].visible = false;
            _loc1_["item" + _loc2_]["holder"].filters = null;
            _loc2_++;
         }
      }
      
      private function updateRewardList() : void
      {
         var _loc1_:uint = 0;
         var _loc3_:Object = null;
         this.clearRewardList();
         var _loc2_:MovieClip = this["panel"];
         this.LoadRewardItem(0,this.CLAIM_REWARD_ARR[0]);
         _loc1_ = 0;
         while(_loc1_ < this.InviteFri_PER_PAGE)
         {
            if((this.currentPageNum - 1) * this.InviteFri_PER_PAGE + _loc1_ + 1 < this.CLAIM_REWARD_ARR.length)
            {
               _loc3_ = this.CLAIM_REWARD_ARR[(this.currentPageNum - 1) * this.InviteFri_PER_PAGE + _loc1_ + 1];
               this.LoadRewardItem(_loc1_ + 1,_loc3_);
            }
            _loc1_++;
         }
         if(this.Maxpage == 1)
         {
            _loc2_["pageMc"].visible = false;
         }
         _loc2_["pageMc"]["pageTxt"].text = this.currentPageNum + " / " + this.Maxpage;
         _loc2_["pageMc"]["btnNextPage"].addEventListener(MouseEvent.CLICK,this.gotoNextPage);
         _loc2_["pageMc"]["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.gotoPrevPage);
      }
      
      private function gotoNextPage(param1:MouseEvent) : void
      {
         if(this.currentPageNum < this.Maxpage)
         {
            ++this.currentPageNum;
            this.updateRewardList();
         }
      }
      
      private function gotoPrevPage(param1:MouseEvent) : void
      {
         if(this.currentPageNum > 1)
         {
            --this.currentPageNum;
            this.updateRewardList();
         }
      }
      
      private function LoadRewardItem(param1:uint, param2:Object) : void
      {
         var _loc5_:MovieClip = null;
         var _loc6_:String = null;
         var _loc3_:MovieClip = this["panel"];
         var _loc4_:uint = 1;
         var _loc7_:String = "";
         var _loc8_:Object = null;
         _loc3_["item" + param1].visible = true;
         _loc5_ = new MovieClip();
         _loc3_["item" + param1]["claimBtn"].numToClaim = param2.price;
         _loc3_["item" + param1]["claimBtn"].rewardObj = param2;
         Central.main.initButton(_loc3_["item" + param1]["claimBtn"],this.claimReward,String(param2.price));
         _loc3_["item" + param1]["claimBtn"].filters = null;
         _loc3_["item" + param1]["holder"].filters = null;
         _loc3_["item" + param1]["skillIcon"].filters = null;
         _loc3_["item" + param1]["lockMc"].visible = false;
         _loc3_["item" + param1]["claim"].visible = false;
         var _loc9_:String = Central.main.itemPrototype(String(param2.rewardId));
         var _loc10_:Boolean = false;
         if(param2.amount > 1 && param2.type != "gold" && param2.type != "token")
         {
            _loc3_["item" + param1]["num1"].text = "x" + param2.amount;
            _loc3_["item" + param1]["num1"].visible = true;
         }
         else
         {
            _loc3_["item" + param1]["num1"].visible = false;
         }
         _loc3_["item" + param1]["skillIcon"].visible = false;
         if(param2.priority < 3)
         {
            _loc3_["item" + param1]["newMc"].visible = false;
         }
         else
         {
            _loc3_["item" + param1]["newMc"].visible = false;
         }
         switch(param2.type)
         {
            case "gold":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData("gold" + _loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               break;
            case "token":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               break;
            case "skill":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["skillIcon"].visible = true;
               _loc3_["item" + param1]["skillIcon"]["iconHolder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               if(Central.main.getMainChar().hasSkill(_loc9_))
               {
                  _loc10_ = true;
               }
               break;
            case "wpn":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               break;
            case "set":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,_loc9_)) || Central.main.getMainChar().getBodySet() == _loc9_)
               {
                  _loc10_ = true;
               }
               break;
            case "back":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               break;
            case "hair":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = this.langArr[23];
               if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_HAIR,_loc9_)) || Central.main.getMainChar().getHair() == _loc9_)
               {
                  _loc10_ = true;
               }
               break;
            case "item":
            case "material":
            case "essence":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData(_loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
               break;
            case "pet":
               _loc5_ = Central.main.getLib("LoadingMc");
               _loc8_ = Central.main.toolkit.getDisplayData("pet" + _loc9_);
               _loc5_ = _loc8_.mc;
               _loc3_["item" + param1]["holder"].addChild(_loc5_);
               _loc7_ = _loc8_.tooltip;
         }
         Central.main.showDynamicTooltip(_loc3_["item" + param1]["clickMask"],String("<font size=\'16\'>" + _loc7_ + "</font>"),true);
         if(_loc10_)
         {
            Central.main.disableButton(_loc3_["item" + param1]["claimBtn"],this.claimReward,String(param2.price));
            _loc3_["item" + param1]["claimBtn"].filters = [this.dimFilter];
            _loc3_["item" + param1]["holder"].filters = [this.dimFilter];
            _loc3_["item" + param1]["skillIcon"].filters = [this.dimFilter];
            _loc3_["item" + param1]["lockMc"].visible = false;
            _loc3_["item" + param1]["claim"].visible = true;
            _loc3_["item" + param1]["claim"].text = this.langArr[3];
         }
      }
      
      private function loadPetFinish(param1:MovieClip, param2:MovieClip, param3:String) : void
      {
         var _loc4_:Object = Central.main.PET_DATA.find("pet" + String(param3));
         if(_loc4_)
         {
            param1 = GF.getAsset(param1,"StaticFullBody");
            param1.scaleX = 1;
            param1.scaleY = 1;
            param2.addChild(param1);
         }
      }
      
      private function claimReward(param1:MouseEvent) : void
      {
         this.selectedRewardObj = param1.currentTarget.rewardObj;
         if(this.checkInventoryFull())
         {
            Central.main.showInfo(this.langArr[27]);
            return;
         }
         if(Central.main.friendship_kunai < this.selectedRewardObj.price)
         {
            Central.main.proc.showInviteFriendReminderPopup();
         }
         else
         {
            Central.main.showConfirmation(Central.main.langLib.get(1590),this.claimRewardConfirm,new Function());
         }
      }
      
      private function claimRewardConfirm(param1:MouseEvent = null) : void
      {
         switch(AppData.type)
         {
            case AppData.RR:
               break;
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FacebookService.claimInviteReward",[Central.main.account.getAccountSessionKey(),Central.main.getHash(this.selectedRewardObj.rewardId),this.selectedRewardObj.rewardId,AppData.lang],this.claimRewardResponse);
               break;
            default:
               Central.main.showAmfLoading();
               Central.main.amfClient.service("FacebookService.claimInviteReward",[Central.main.account.getAccountSessionKey(),Central.main.getHash(this.selectedRewardObj.rewardId),this.selectedRewardObj.rewardId,AppData.lang],this.claimRewardResponse);
         }
      }
      
      private function claimRewardResponse(param1:Object) : void
      {
         var i:uint = 0;
         var rewardId:String = null;
         var swfToLoad:Array = null;
         var petData:Object = null;
         var bodySetObj:Object = null;
         var playerPet:* = undefined;
         var response:Object = param1;
         rewardId = "";
         var Warnmsg:String = Central.main.langLib.get(696);
         var morespace:int = 0;
         var iconData:Object = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.friendship_kunai -= this.selectedRewardObj.price;
            rewardId = Central.main.itemPrototype(this.selectedRewardObj.rewardId);
            switch(this.selectedRewardObj.type)
            {
               case "gold":
                  Central.main.getMainChar().updateGold(this.selectedRewardObj.amount);
                  Central.main.updateMenu();
                  Central.main.showInfo(this.langArr[24] + " " + this.selectedRewardObj.amount + " " + this.langArr[21]);
                  break;
               case "token":
                  Central.main.account.balance = Central.main.account.getAccountBalance() + this.selectedRewardObj.amount;
                  Central.main.updateMenu();
                  Central.main.showInfo(this.langArr[24] + " " + this.selectedRewardObj.amount + " " + this.langArr[22]);
                  try
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_TOKEN_SOURCE,this.selectedRewardObj.amount,Central.main.tracking.TRACK_FRIENDSHIP_KUNAI);
                  }
                  catch(err:Error)
                  {
                     Out.error(this,"TRACKING :: TRACK_TOKEN_SOURCE >> " + err.message);
                  }
                  break;
               case "skill":
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,rewardId);
                  Central.main.showInfo(this.langArr[24] + " " + Central.main.SKILL_DATA[rewardId].name);
                  break;
               case "wpn":
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,rewardId);
                  Central.main.showInfo(this.langArr[24] + " " + Central.main.WEAPON_DATA.find(rewardId).name);
                  break;
               case "set":
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,rewardId);
                  bodySetObj = Central.main.BODY_SET_BOY[rewardId];
                  bodySetObj = bodySetObj != null ? bodySetObj : Central.main.BODY_SET_GIRL[rewardId];
                  Central.main.showInfo(this.langArr[24] + " " + bodySetObj.name);
                  break;
               case "back":
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,rewardId);
                  Central.main.showInfo(this.langArr[24] + " " + Central.main.BACK_ITEM_DATA.find(rewardId).name);
                  break;
               case "hair":
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,rewardId);
                  Central.main.showInfo(this.langArr[24] + " " + this.langArr[23]);
                  break;
               case "material":
                  iconData = Central.main.toolkit.getDisplayData(rewardId);
                  iconData.amount = this.selectedRewardObj.amount;
                  Central.main.toolkit.DisplayDataAddInventory(iconData);
                  Central.main.showInfo(this.langArr[24] + " " + iconData.itemData.name);
                  break;
               case "pet":
                  break;
               case "cny_cake":
                  Central.main.cny_cake += 3;
                  Central.main.showNoticeBoard(Central.main.langLib.get(1635)[2],Central.main.langLib.get(1635)[3],new Function(),new Function(),"cny_cake",{
                     "type":"cny_cake",
                     "id":"",
                     "amount":3
                  });
                  break;
               default:
                  return;
            }
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.SA_INVITE_REWARD,rewardId);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING :: SA_INVITE_REWARD >> " + err.message);
            }
            this.panel["kunaiTxt"].text = Central.main.friendship_kunai;
            this.updateGoldDisplay();
            this.updateRewardList();
            petData = response.pet_data as Object;
            if(petData)
            {
               if(petData.equipped)
               {
                  playerPet = Central.main.dataParser.parsePetData(petData);
                  Central.main.getMainChar().initStandbyPet(playerPet,petData.swfName,petData.clsName);
                  swfToLoad = [];
                  swfToLoad.push("swf/pets/" + petData.swfName + ".swf");
                  this.pet_id = petData.id;
                  this.pet_swfName = petData.swfName;
                  Central.sns.publishFeed(SNSData.FEED_PET,petData.name,petData.swfName);
                  if(swfToLoad)
                  {
                     Central.main.loadSwf(swfToLoad,this.loadPetFinish2,null,Central.main.langLib.get(102));
                  }
                  else
                  {
                     this.loadPetFinish2();
                  }
               }
               Central.main.showInfo(Central.main.langLib.get(55) + petData.name);
            }
         }
      }
      
      private function loadPetFinish2(param1:Object = null) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(param1)
         {
            _loc2_ = Central.main.getMainChar().pets;
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               if(_loc2_[_loc3_].getPetId() == this.pet_id)
               {
                  _loc2_[_loc3_].loadedSwf = param1["swf/pets/" + this.pet_swfName + ".swf"];
               }
               _loc3_++;
            }
         }
         Central.main.updateMenu();
      }
      
      private function gotoInvitePage(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         try
         {
            Central.main.tracking.trackClick(Central.main.tracking.TRACK_INVITE,Central.main.tracking.SA_INVITE_REWARD);
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: TRACK_INVITE >> " + err.message);
         }
         Central.main.showInviteFriend();
      }
      
      private function updateGoldDisplay() : void
      {
         var _loc1_:MovieClip = this["panel"];
         _loc1_["goldTxt"].text = String(Central.main.getMainChar().getGold());
         _loc1_["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      private function showConvertGold(param1:MouseEvent) : *
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function checkInventoryFull() : Boolean
      {
         switch(this.selectedRewardObj.type)
         {
            case "wpn":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + this.selectedRewardObj.amount > Data.INV_SPACE_WEAPON)
               {
                  return true;
               }
               break;
            case "set":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + this.selectedRewardObj.amount > Data.INV_SPACE_BODYSET)
               {
                  return true;
               }
               break;
            case "back":
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + this.selectedRewardObj.amount > Data.INV_SPACE_BACKITEM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 + this.selectedRewardObj.amount > Data.INV_SPACE_BACKITEM)
               {
                  return true;
               }
               break;
            case "material":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + this.selectedRewardObj.amount > Data.INV_SPACE_MATERIAL_PREMIUM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + this.selectedRewardObj.amount > Data.INV_SPACE_MATERIAL_FREE)
               {
                  return true;
               }
               break;
            case "essence":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + this.selectedRewardObj.amount > Data.INV_SPACE_ESSENCE)
               {
                  return true;
               }
               break;
            case "item":
               if(Account.getAccountType() == Account.FREE)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + this.selectedRewardObj.amount > Data.INV_SPACE_FREE)
                  {
                     return true;
                  }
               }
               else if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + this.selectedRewardObj.amount > Data.INV_SPACE_PREMIUM)
                  {
                     return true;
                  }
               }
               break;
            case "pet":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().pets.length + 1 > Data.INV_SPACE_PET_PREMIUM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().pets.length + 1 > Data.INV_SPACE_PET_FREE)
               {
                  return true;
               }
               break;
            default:
               return false;
         }
         return false;
      }
      
      internal function frame1() : *
      {
         this.onIdle(this);
      }
      
      internal function frame6() : *
      {
         this.onShow(this);
      }
      
      internal function frame10() : *
      {
         this.stop();
      }
      
      internal function frame20() : *
      {
         this.onExit();
         stop();
      }
   }
}

