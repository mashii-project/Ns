package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import com.utils.TextFilter;
   import flash.display.MovieClip;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.Toolkit;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol122")]
   public class ResetNamePanel extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var frame:String;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const CHARACTER_HEAD_SCALING:Number = 1;
      
      private const limitedBuyNum:uint = 5;
      
      private const RenameItemPrice:uint = 200;
      
      private const MAX_NAME_CHAR:uint = 15;
      
      private var PRICE_RENAME_FREE:uint = 5;
      
      private var PRICE_RENAME_PREM:uint = 3;
      
      private var renameItem:int = 0;
      
      private var TargetID:int = 0;
      
      private var tempNameSpace:String = "";
      
      private var selectedItem:String;
      
      private var token_pay:uint;
      
      private var token_num:uint;
      
      private var langArr:Array;
      
      private var purchaseMode:int = 0;
      
      public function ResetNamePanel()
      {
         addFrameScript(0,this.frame1,8,this.frame9,16,this.frame17,28,this.frame29);
         super();
         this.langArr = Central.main.langLib.get(1679);
      }
      
      public function show(param1:String = null) : void
      {
         Out.debug(this,"show");
         var _loc2_:Array = [];
         this.frame = param1;
         if(this.frame.indexOf("Pet") >= 0)
         {
            _loc2_ = this.frame.split("_");
            this.frame = _loc2_[0];
            this.TargetID = int(_loc2_[1]);
            this.PRICE_RENAME_PREM = 2;
            this.PRICE_RENAME_FREE = 4;
         }
         else
         {
            this.TargetID = int(Central.main.getMainChar().getData(DBCharacterData.ID));
            this.PRICE_RENAME_PREM = 3;
            this.PRICE_RENAME_FREE = 5;
         }
         this.gotoAndPlay("show");
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hide");
         this.gotoAndPlay("exit");
      }
      
      public function onShow(param1:MovieClip) : void
      {
         Out.debug(this,"onShow");
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.initButton(param1["getMoreBtn"],this.showPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(param1["getMoreItemBtn"],this.gotoBuyItem,this.langArr[11]);
         this.updateGoldDisplay();
         this.updateInventory();
         this.updatePanelInfo();
      }
      
      private function updatePanelInfo() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:* = undefined;
         Out.debug(this,"updatePanelInfo");
         var _loc5_:MovieClip = this["panel"];
         GF.removeAllChild(_loc5_["petHolder"]);
         GF.removeAllChild(_loc5_["charHolder"]);
         var _loc6_:Array = Central.main.PET_DATA.toArray();
         switch(this.frame)
         {
            case "Character":
               _loc5_["titleTxt"].text = this.langArr[0];
               _loc5_["decTxt"].htmlText = this.langArr[1];
               _loc3_ = Central.main.getMainChar().getHead();
               _loc3_.scaleX = this.CHARACTER_HEAD_SCALING;
               _loc3_.scaleY = this.CHARACTER_HEAD_SCALING;
               _loc5_["charHolder"].addChild(_loc3_);
               break;
            case "Pet":
               _loc5_["titleTxt"].text = this.langArr[10];
               _loc5_["decTxt"].htmlText = this.langArr[2];
               _loc4_ = Central.main.getMainChar().getPetById(this.TargetID);
               _loc2_ = 0;
               while(_loc2_ < _loc6_.length)
               {
                  if(_loc6_[_loc2_].clsName == _loc4_.clsName)
                  {
                     _loc1_ = Item.getDisplayData("pet" + _loc6_[_loc2_].id);
                     _loc5_["petHolder"].addChild(_loc1_.mcFullBody);
                     break;
                  }
                  _loc2_++;
               }
               break;
            default:
               _loc5_["titleTxt"].text = this.langArr[0];
               _loc5_["decTxt"].htmlText = this.langArr[1];
         }
         Central.main.showDynamicTooltip(_loc5_["renameIcon1"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item519") + "</font>"));
         Central.main.showDynamicTooltip(_loc5_["renameIcon2"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item519") + "</font>"));
         _loc5_["userTxt1"].text = Central.main.langLib.titleTxt(TitleData.FREEUSER);
         _loc5_["userTxt2"].text = Central.main.langLib.titleTxt(TitleData.PREMIMUSER);
         _loc5_["renameTxt1"].text = this.PRICE_RENAME_FREE;
         _loc5_["renameTxt2"].text = this.PRICE_RENAME_PREM;
         if(Account.getAccountType() == Account.FREE)
         {
            _loc5_["confirmBtn1"].visible = true;
            Central.main.disableButton(_loc5_["confirmBtn1"],this.showConfirm,this.langArr[4]);
            _loc5_["confirmBtn1"].filters = [this.dimFilter];
            _loc5_["confirmBtn2"].visible = false;
            _loc5_["emblemBtn"].visible = true;
            Central.main.initButton(_loc5_["emblemBtn"],this.showUpgradePage,ButtonData.GET_EMBLEM);
         }
         else
         {
            _loc5_["confirmBtn1"].visible = false;
            _loc5_["confirmBtn2"].visible = true;
            Central.main.disableButton(_loc5_["confirmBtn2"],this.showConfirm,this.langArr[4]);
            _loc5_["confirmBtn2"].filters = [this.dimFilter];
            _loc5_["emblemBtn"].visible = false;
         }
         _loc5_["errorTxt"].text = this.langArr[5];
         _loc5_["errorTxt"].visible = false;
         _loc5_["renameInput"].maxChars = this.MAX_NAME_CHAR;
         _loc5_["renameInput"].addEventListener(KeyboardEvent.KEY_UP,this.onRenameInput);
      }
      
      private function onRenameInput(param1:KeyboardEvent = null) : void
      {
         var _loc2_:MovieClip = this["panel"];
         var _loc3_:String = _loc2_["renameInput"].text;
         if(TextFilter.isNotException(_loc3_) && _loc3_ != "")
         {
            if(Account.getAccountType() == Account.FREE)
            {
               Central.main.initButton(_loc2_["confirmBtn1"],this.showConfirm,this.langArr[4]);
               _loc2_["confirmBtn1"].filters = null;
            }
            else
            {
               Central.main.initButton(_loc2_["confirmBtn2"],this.showConfirm,this.langArr[4]);
               _loc2_["confirmBtn2"].filters = null;
            }
            _loc2_["errorTxt"].visible = false;
         }
         else
         {
            if(Account.getAccountType() == Account.FREE)
            {
               Central.main.disableButton(_loc2_["confirmBtn1"],this.showConfirm,this.langArr[4]);
               _loc2_["confirmBtn1"].filters = [this.dimFilter];
            }
            else
            {
               Central.main.disableButton(_loc2_["confirmBtn2"],this.showConfirm,this.langArr[4]);
               _loc2_["confirmBtn2"].filters = [this.dimFilter];
            }
            _loc2_["errorTxt"].visible = true;
         }
      }
      
      private function gotoBuyItem(param1:MouseEvent) : void
      {
         this.purchaseMode = 2;
         Out.debug(this,"gotoBuyItem");
         this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Out.debug(this,"showUpgradePage");
         Central.main.showUpgradeAccount(this.langArr[3],"Profile");
      }
      
      private function showConfirm(param1:MouseEvent) : void
      {
         this.confirmRenameProcess();
      }
      
      private function confirmRenameProcess() : *
      {
         var _loc1_:String = this["panel"]["renameInput"].text;
         if(TextFilter.isNotException(_loc1_) && _loc1_ != "")
         {
            if(Account.getAccountType() == Account.PREMIUM)
            {
               if(this.renameItem < this.PRICE_RENAME_PREM)
               {
                  this.purchaseMode = 1;
                  this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                  return;
               }
            }
            else if(this.renameItem < this.PRICE_RENAME_FREE)
            {
               this.purchaseMode = 1;
               this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
               return;
            }
            this.resetName(_loc1_);
         }
         else
         {
            this.onRenameInput();
         }
      }
      
      private function resetName(param1:String) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:String = this.frame.toLowerCase();
         var _loc3_:int = this.TargetID;
         Central.main.amfClient.service("CharacterService.newChangeCharPetName",[Central.main.account.getAccountSessionKey(),_loc2_,_loc3_,param1],this.renameResponse);
         this.tempNameSpace = param1;
      }
      
      private function renameResponse(param1:Object) : *
      {
         var response:Object = param1;
         var i:int = 0;
         var mainChar:* = undefined;
         var petArray:Array = null;
         var _pet:* = undefined;
         var trackPrice:int = 0;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            if(Account.getAccountType() == Account.PREMIUM)
            {
               i = 0;
               while(i < this.PRICE_RENAME_PREM)
               {
                  Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item519");
                  i++;
               }
               trackPrice = int(this.RenameItemPrice * this.PRICE_RENAME_PREM);
            }
            else
            {
               i = 0;
               while(i < this.PRICE_RENAME_FREE)
               {
                  Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item519");
                  i++;
               }
               trackPrice = int(this.RenameItemPrice * this.PRICE_RENAME_FREE);
            }
            try
            {
               if(this.frame == "Pet")
               {
                  Central.main.tracking.generalTrack("ChangeName",Central.main.getMainChar().getLevel(),"Pet");
               }
               else
               {
                  Central.main.tracking.generalTrack("ChangeName",Central.main.getMainChar().getLevel(),"Character");
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_RENAME :: " + err.message);
            }
            switch(this.frame)
            {
               case "Character":
                  mainChar = Central.main.getMainChar();
                  mainChar.setCharacterName(this.tempNameSpace);
                  Central.main.mapMenu.renameReloadPanel();
                  this.hide();
                  break;
               case "Pet":
                  petArray = Central.main.getMainChar().pets;
                  i = 0;
                  while(i < petArray.length)
                  {
                     if(petArray[i].getPetId() == this.TargetID)
                     {
                        _pet = petArray[i];
                        _pet.setCharacterName(this.tempNameSpace);
                        break;
                     }
                     i++;
                  }
                  Central.main.mapMenu.showPetDetails();
                  this.hide();
            }
            Central.main.updateMenu();
         }
      }
      
      public function onShowBuyItem(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         Out.debug(this,"onShowBuyItem");
         param1 = param1["panel"];
         _loc2_ = Toolkit.getDisplayData("item519");
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideBuyItem);
         param1["titleTxt"].text = this.langArr[6] + _loc2_.itemData.name;
         param1["qualityTxt"].text = this.langArr[7];
         param1["costTxt"].text = this.langArr[8];
         param1["displayHolder"].addChild(_loc2_.mc);
         param1["itemNameTxt"].text = _loc2_.itemData.name;
         Central.main.showDynamicTooltip(param1["displayHolder"],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
         this.updateBuyItemDisplay();
      }
      
      public function hideBuyItem(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hideBuyItem");
         this["panel"]["popupBuyItemMc"].gotoAndPlay("exit");
      }
      
      public function updateBuyItemDisplay() : void
      {
         var _loc1_:int = 0;
         Out.debug(this,"updateBuyItemDisplay");
         var _loc2_:MovieClip = this["panel"]["popupBuyItemMc"]["panel"];
         switch(this.purchaseMode)
         {
            case 1:
               _loc1_ = Account.getAccountType() == Account.PREMIUM ? int(this.PRICE_RENAME_PREM) : int(this.PRICE_RENAME_FREE);
               if(this.renameItem < _loc1_)
               {
                  this.token_num = _loc1_ - this.renameItem;
               }
               else
               {
                  this.token_num = 1;
               }
               break;
            case 2:
            default:
               this.token_num = 1;
         }
         _loc2_["numTxt"].text = this.token_num;
         this.token_pay = this.RenameItemPrice * this.token_num;
         _loc2_["TokenCost"]["txt_token"].text = this.token_pay;
         _loc2_["btnPrev"].visible = false;
         _loc2_["btnNext"].visible = this.token_num < this.limitedBuyNum;
         _loc2_["btnPrev"].addEventListener(MouseEvent.CLICK,this.decBadge);
         _loc2_["btnNext"].addEventListener(MouseEvent.CLICK,this.incBadge);
         Central.main.initButton(_loc2_["buyBtn"],this.gotoConfirmBuyItem,ButtonData.BUY);
      }
      
      private function decBadge(param1:MouseEvent = null) : void
      {
         Out.debug(this,"decBadge");
         if(this.token_num > 1)
         {
            --this.token_num;
         }
         this.updateBuyItemDetail();
      }
      
      private function incBadge(param1:MouseEvent = null) : void
      {
         Out.debug(this,"incBadge");
         if(this.token_num < this.limitedBuyNum)
         {
            ++this.token_num;
         }
         this.updateBuyItemDetail();
      }
      
      private function updateBuyItemDetail() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         Out.debug(this,"updateBuyItemDetail");
         var _loc3_:MovieClip = this["panel"]["popupBuyItemMc"]["panel"];
         _loc3_["numTxt"].text = this.token_num;
         this.token_pay = this.RenameItemPrice * this.token_num;
         _loc3_["TokenCost"]["txt_token"].text = this.token_pay;
         switch(this.purchaseMode)
         {
            case 1:
               _loc2_ = Account.getAccountType() == Account.PREMIUM ? int(this.PRICE_RENAME_PREM) : int(this.PRICE_RENAME_FREE);
               if(this.renameItem < _loc2_)
               {
                  _loc1_ = _loc2_ - this.renameItem;
               }
               else
               {
                  _loc1_ = 1;
               }
               break;
            case 2:
            default:
               _loc1_ = 1;
         }
         _loc3_["btnPrev"].visible = this.token_num > _loc1_;
         _loc3_["btnNext"].visible = this.token_num < this.limitedBuyNum;
      }
      
      private function gotoConfirmBuyItem(param1:MouseEvent = null) : void
      {
         Out.debug(this,"gotoConfirmBuyItem");
         var _loc2_:String = new String();
         _loc2_ = String(this.langArr[9]).replace("[token]",String(this.token_pay));
         if(Account.getAccountBalance() < this.token_pay)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + this.token_num > Data.INV_SPACE_ESSENCE)
         {
            Central.main.showInfo(this.langArr[12]);
            return;
         }
         Central.main.showPayTokenConfirm(_loc2_,this.token_pay,this.confirmBuyItem);
      }
      
      private function confirmBuyItem() : void
      {
         Out.debug(this,"confirmBuyItem");
         Central.main.showAmfLoading();
         this.selectedItem = "item519";
         Central.main.amfClient.service("CharacterDAO.buyItem",[Account.getAccountSessionKey(),String(this.selectedItem),this.token_num],this.buyItemResponse);
      }
      
      private function buyItemResponse(param1:Object) : void
      {
         var response:Object = param1;
         var i:int = 0;
         Out.debug(this,"buyItemResponse");
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            i = 0;
            while(i < this.token_num)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(this.selectedItem));
               i++;
            }
            Account.balance = Account.getAccountBalance() - this.token_pay;
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.token_pay,"Name Change License","",this.token_pay);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_SALE >> " + err.message);
            }
            this.hideBuyItem();
            this.updateInventory();
            this.updateGoldDisplay();
            switch(this.purchaseMode)
            {
               case 1:
                  this.confirmRenameProcess();
            }
         }
      }
      
      private function updateInventory() : void
      {
         Out.debug(this,"updateInventory");
         var _loc1_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         this.renameItem = 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(_loc1_[_loc2_] == "item519")
            {
               ++this.renameItem;
            }
            _loc2_++;
         }
         this["panel"]["renameItemTxt"].text = this.renameItem;
      }
      
      private function updateGoldDisplay() : void
      {
         Out.debug(this,"updateGoldDisplay");
         this["panel"]["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Out.debug(this,"showPaymentGateway");
         Central.main.gotoPaymentGateway();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame17() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

