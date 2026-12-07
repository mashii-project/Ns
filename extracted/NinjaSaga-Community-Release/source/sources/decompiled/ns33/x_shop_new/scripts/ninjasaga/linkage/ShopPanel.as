package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="550", height="400", backgroundColor="#333333", frameRate="24")]
   public class ShopPanel extends MovieClip
   {
      
      public var getMoreBtn:MovieClip;
      
      public var convertBtn:MovieClip;
      
      public var goldTxt:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var quantityMc:MovieClip;
      
      public var shoppingMc:MovieClip;
      
      public var packageHolder:MovieClip;
      
      public var tokenTxt:TextField;
      
      public var expiry_quantityMc:MovieClip;
      
      private var connectingAmf:Boolean = false;
      
      private var _frame:String;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var dimFilter2:ColorMatrixFilter = CreateFilter.getBrightnessFilter(50);
      
      private const CHARACTER_SCALE:Number = 1;
      
      private const CHAR_LV:int = int(Central.main.getMainChar().getLevel());
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      private const ITEM_PER_PAGE:uint = 12;
      
      private const MAX_ITEM_BUY:int = 10;
      
      private const ACTION_TYPE_BUY:String = "buy";
      
      private const ACTION_TYPE_SELL:String = "sell";
      
      private const BTN_PACKAGE:String = "btnPackage";
      
      private const BTN_WEAPON:String = "btnWeapon";
      
      private const BTN_CLOTHING:String = "btnBodySet";
      
      private const BTN_BACKITEM:String = "btnBackitem";
      
      private const BTN_ITEM:String = "btnItem";
      
      private const BTN_ESSENCE:String = "btnEssence";
      
      private const BTN_MATERIAL:String = "btnMaterial";
      
      private const BTN_ACCESSORY:String = "btnAccessory";
      
      private var menuTabArr:Array = [];
      
      private var curActionType:String;
      
      private var curItemType:String;
      
      private var curItemList:Object = {};
      
      private var selectedItem:Object;
      
      private var selectedItemPrice:int = 0;
      
      private var selectedItemTotalPrice:int = 0;
      
      private var selectedItemAmount:int = 1;
      
      private var selectedExpiryItem:Object;
      
      private const PRICE_TYPE_GOLD:String = "gold";
      
      private const PRICE_TYPE_TOKEN:String = "token";
      
      private var selectedPriceType:String = "token";
      
      private var sellInv:int = 0;
      
      private var totalPage:uint;
      
      private var curPage:uint = 1;
      
      private var MinLvShow:int = 0;
      
      private var MaxLvShow:int = 0;
      
      private var clothAmt:int = 1;
      
      private var OnlyExpiryShow:Boolean = false;
      
      private var mustShowItemID:Array = ["item1"];
      
      private var confirmBought:Boolean = false;
      
      private var NewItemArr:Array = [];
      
      private var saleItemArr:Array = [];
      
      public var isShowDiscountAd:Boolean = false;
      
      private var eventItemArr:Array = [];
      
      private var PackageObj:Object = {};
      
      private var isShowPackageAd:Boolean = false;
      
      private var LimitedIronMan2011Arr:Array = ["set1122","set1123"];
      
      private var LimitedHallo2011Arr:Array = ["set1138","set1139"];
      
      private var LimitedArr:Array = [this.LimitedIronMan2011Arr,this.LimitedHallo2011Arr];
      
      private var LimitedItemArr:Array = [];
      
      public function ShopPanel()
      {
         var _loc2_:int = 0;
         super();
         addFrameScript(0,this.frame1,16,this.frame17,17,this.frame18);
         this.tabEnabled = false;
         var _loc1_:int = 0;
         while(_loc1_ < this.LimitedArr.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.LimitedArr[_loc1_].length)
            {
               this.LimitedItemArr.push(this.LimitedArr[_loc1_][_loc2_]);
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function show(param1:String = null) : void
      {
         this._frame = param1;
         this.gotoAndPlay(Timeline.INIT);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         var evt:MouseEvent = param1;
         Central.main.getMainChar().customizeCharacter();
         Central.main.updateMenu();
         if(this.confirmBought && Central.main.getMainChar().getLevel() > 20)
         {
            Central.main.amfClient.service("RouletteService.randomAddScatchCard",[Account.getAccountSessionKey()],this.ScratchAddAmfGetResult);
         }
         if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,"back459",true)) && Central.main.getMainChar().getLevel() <= 10)
         {
            Central.main.showWelcomePackageAfterShop = 0;
         }
         if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,"back460",true)) && Central.main.getMainChar().getLevel() <= 20)
         {
            Central.main.showWelcomePackageAfterShop = 0;
         }
         if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,"back461",true)) && Central.main.getMainChar().getLevel() <= 20)
         {
            Central.main.showWelcomePackageAfterShop = 0;
         }
         Central.panel.getInstance().hide(this);
         if(Central.main.showWelcomePackageAfterShop > 0 && Central.main.getMainChar().getLevel() <= 20 && Account.getAccountType() == 1 && AppData.type == AppData.FB)
         {
            Central.main.amfClient.service("SmallEvent.gotoWelcomePackageLink",[Account.getAccountSessionKey(),3],function(param1:Object):*
            {
               if(Central.main.validateAmfResponse(param1))
               {
                  return;
               }
            });
            --Central.main.showWelcomePackageAfterShop;
            Central.main.loadPopupPanel("popup_welcome_package_2014","ninjasaga.linkage.WelcomePackage2014");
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
         }
      }
      
      private function showConvertGold(param1:MouseEvent) : *
      {
         Central.panel.getInstance().hide(this);
         Central.main.gotoTokenExGold();
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1447),"Shop");
      }
      
      public function updateGoldDisplay() : void
      {
         this["goldTxt"].text = String(Central.main.getMainChar().getGold());
         this["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      public function onEmblemBtn(param1:MovieClip) : void
      {
         this.stop();
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            return;
         }
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.addEventListener(MouseEvent.CLICK,this.showUpgradePage);
         }
      }
      
      public function showDiscountAd() : void
      {
         this.isShowDiscountAd = false;
      }
      
      public function showPackageAd() : void
      {
         this.isShowPackageAd = false;
      }
      
      public function popupPackage() : void
      {
      }
      
      public function gotoPackageTab() : void
      {
      }
      
      private function onInit() : void
      {
      }
      
      private function onShow() : void
      {
         this.stop();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.initButton(this["convertBtn"],this.showConvertGold);
         Central.main.initButton(this["getMoreBtn"],this.showPaymentGateway);
         this.updateGoldDisplay();
         if(this.isShowDiscountAd)
         {
            this.showDiscountAd();
         }
         if(this.isShowPackageAd)
         {
            this.showPackageAd();
         }
         var _loc1_:MovieClip = this["shoppingMc"];
         _loc1_["titleTxt"].text = Central.main.langLib.btnTxt(ButtonData.SHOP);
         _loc1_["warningTxt"].text = "";
         _loc1_["chk_showhighlvonly"].gotoAndStop("checked");
         _loc1_["chk_showhighlvonly"].buttonMode = true;
         _loc1_["chk_showhighlvonly"]["lbl_showhighlvonly"].text = Central.main.langLib.get(497);
         _loc1_["chk_showhighlvonly"].addEventListener(MouseEvent.CLICK,this.ChangeCheckBox);
         _loc1_["char_lv"].text = "Lv. " + this.CHAR_LV;
         if(Central.main.Features.FEATURE_EXPIRY_ITEM)
         {
            _loc1_["chk_showexpiryonly"].gotoAndStop("unchecked");
            _loc1_["chk_showexpiryonly"].buttonMode = true;
            _loc1_["chk_showexpiryonly"]["lbl_showexpiryonly"].text = Central.main.langLib.get(1672)[2];
            _loc1_["chk_showexpiryonly"].addEventListener(MouseEvent.CLICK,this.ChangeExpiryCheckBox);
         }
         _loc1_["btnEmblem"].visible = false;
         Central.main.initButton(_loc1_["clearBtn"],this.resetPreviewItem,ButtonData.CLEAR);
         this.updateCharSwf();
         this.initTab();
         this.updateItemList();
      }
      
      private function updateCharSwf() : void
      {
         var _loc1_:MovieClip = this["shoppingMc"];
         GF.removeAllChild(_loc1_["charMc"]);
         var _loc2_:MovieClip = Central.main.getMainChar().getSwf();
         _loc2_.scaleX *= this.CHARACTER_SCALE;
         _loc2_.scaleY *= this.CHARACTER_SCALE;
         Central.main.getMainChar().customizeCharacter();
         _loc1_["charMc"].addChild(_loc2_);
         Central.main.getMainChar().playStand();
      }
      
      private function initTab() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc1_:MovieClip = this["shoppingMc"];
         this.menuTabArr = this.getTabList(_loc1_);
         Central.main.shiftBtnPos(_loc1_,this.menuTabArr,Central.main.SHIFT_X_RIGHT);
         _loc1_["btnBuy"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.BUYIN);
         _loc1_["btnSell"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.SELLOUT);
         if(Central.main.Features.FEATURE_SHOPPACKAGE)
         {
            _loc1_["btnBuy"].gotoAndStop("select");
            _loc1_["btnSell"].gotoAndPlay("unselect");
            this.curActionType = this.ACTION_TYPE_BUY;
            this.curItemType = this.BTN_PACKAGE;
            this.curItemList = this.PackageObj;
            this.curPage = 1;
         }
         else
         {
            _loc1_["btnBuy"].gotoAndStop("select");
            _loc1_["btnSell"].gotoAndPlay("unselect");
            this.curActionType = this.ACTION_TYPE_BUY;
            this.curItemType = this.BTN_WEAPON;
            this.curItemList = Central.main.WEAPON_DATA;
            this.curPage = 1;
         }
         _loc2_ = 0;
         while(_loc2_ < this.menuTabArr.length)
         {
            _loc3_ = "";
            Central.main.hideDynamicTooltip(_loc1_[this.menuTabArr[_loc2_]]);
            switch(this.menuTabArr[_loc2_])
            {
               case this.BTN_PACKAGE:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.SPECIAL) + "</font>");
                  break;
               case this.BTN_WEAPON:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.WEAPON) + "</font>");
                  break;
               case this.BTN_CLOTHING:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + "</font>");
                  break;
               case this.BTN_BACKITEM:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + "</font>");
                  break;
               case this.BTN_ITEM:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ITEM) + "</font>");
                  break;
               case this.BTN_ESSENCE:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + "</font>");
                  break;
               case this.BTN_MATERIAL:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + "</font>");
                  break;
               case this.BTN_ACCESSORY:
                  _loc3_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ACCESSORY) + "</font>");
            }
            Central.main.showDynamicTooltip(_loc1_[this.menuTabArr[_loc2_]],_loc3_);
            if(this.menuTabArr[_loc2_] == this.curItemType)
            {
               _loc1_[this.menuTabArr[_loc2_]].gotoAndStop("select");
            }
            else
            {
               _loc1_[this.menuTabArr[_loc2_]].gotoAndPlay("unselect");
            }
            _loc1_[this.menuTabArr[_loc2_]].visible = true;
            _loc2_++;
         }
      }
      
      private function getTabList(param1:MovieClip) : Array
      {
         var _loc2_:Array = [];
         _loc2_ = [this.BTN_WEAPON,this.BTN_CLOTHING,this.BTN_BACKITEM,this.BTN_ITEM];
         if(Central.main.Features.FEATURE_SHOPPACKAGE)
         {
            _loc2_.splice(0,0,this.BTN_PACKAGE);
         }
         else
         {
            param1[this.BTN_PACKAGE].visible = false;
         }
         if(Central.main.Features.FEATURE_ESSENCE)
         {
            _loc2_.push(this.BTN_ESSENCE);
         }
         else
         {
            param1[this.BTN_ESSENCE].visible = false;
         }
         if(Boolean(Central.main.Features.FEATURE_MATERIAL) && this.curActionType == this.ACTION_TYPE_SELL)
         {
            _loc2_ = [this.BTN_WEAPON,this.BTN_CLOTHING,this.BTN_BACKITEM,this.BTN_ITEM,this.BTN_ESSENCE,this.BTN_MATERIAL];
         }
         else
         {
            param1[this.BTN_MATERIAL].visible = false;
            param1[this.BTN_ACCESSORY].visible = false;
         }
         return _loc2_;
      }
      
      public function onRemoveTab(param1:MovieClip) : void
      {
         this.stop();
         param1["clickMask"].buttonMode = false;
         param1["clickMask"].removeEventListener(MouseEvent.CLICK,this.btnClickEffect);
         param1["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
         param1["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
      }
      
      public function onTab(param1:MovieClip) : void
      {
         this.stop();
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
         var _loc4_:int = 0;
         var _loc2_:String = String(param1.currentTarget.parent.name);
         var _loc3_:MovieClip = this["shoppingMc"];
         switch(_loc2_)
         {
            case "btnBuy":
               this.curActionType = this.ACTION_TYPE_BUY;
               _loc3_["btnBuy"].gotoAndStop("select");
               _loc3_["btnSell"].gotoAndPlay("unselect");
               this.menuTabArr = this.getTabList(_loc3_);
               Central.main.shiftBtnPos(_loc3_,this.menuTabArr,Central.main.SHIFT_X_RIGHT);
               if(this.curItemType == this.BTN_MATERIAL)
               {
                  this.curItemType = this.BTN_WEAPON;
                  this.curPage = 1;
                  this.curItemList = Central.main.WEAPON_DATA;
               }
               break;
            case "btnSell":
               this.curActionType = this.ACTION_TYPE_SELL;
               _loc3_["btnBuy"].gotoAndPlay("unselect");
               _loc3_["btnSell"].gotoAndStop("select");
               this.menuTabArr = this.getTabList(_loc3_);
               Central.main.shiftBtnPos(_loc3_,this.menuTabArr,Central.main.SHIFT_X_RIGHT);
               break;
            case this.BTN_PACKAGE:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = this.PackageObj;
               break;
            case this.BTN_WEAPON:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = Central.main.WEAPON_DATA;
               break;
            case this.BTN_CLOTHING:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = this.CHAR_GENDER == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               break;
            case this.BTN_BACKITEM:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = Central.main.BACK_ITEM_DATA;
               break;
            case this.BTN_ITEM:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = Central.main.ITEM_DATA;
               break;
            case this.BTN_ESSENCE:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = Central.main.ESSENCE_DATA;
               break;
            case this.BTN_MATERIAL:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = Central.main.MATERIAL_DATA;
               break;
            case this.BTN_ACCESSORY:
               this.curItemType = _loc2_;
               this.curPage = 1;
               this.curItemList = Central.main.ACCESSORY_DATA;
         }
         if(this.curActionType == this.ACTION_TYPE_BUY)
         {
            _loc3_["chk_showhighlvonly"].visible = true;
            _loc3_["chk_showhighlvonly"].buttonMode = true;
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               _loc3_["chk_showexpiryonly"].visible = true;
               _loc3_["chk_showexpiryonly"].buttonMode = true;
            }
            if(this.curItemType == this.BTN_CLOTHING || this.curItemType == this.BTN_BACKITEM || this.curItemType == this.BTN_PACKAGE || this.curItemType == this.BTN_ESSENCE || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ACCESSORY)
            {
               _loc3_["chk_showhighlvonly"].visible = false;
               _loc3_["chk_showhighlvonly"].buttonMode = false;
            }
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               if(this.curItemType == this.BTN_CLOTHING || this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_PACKAGE || this.curItemType == this.BTN_ESSENCE || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ACCESSORY)
               {
                  _loc3_["chk_showexpiryonly"].visible = false;
                  _loc3_["chk_showexpiryonly"].buttonMode = false;
               }
            }
         }
         else
         {
            _loc3_["chk_showhighlvonly"].visible = false;
            _loc3_["chk_showhighlvonly"].buttonMode = false;
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               _loc3_["chk_showexpiryonly"].visible = false;
               _loc3_["chk_showexpiryonly"].buttonMode = false;
            }
         }
         _loc4_ = 0;
         while(_loc4_ < this.menuTabArr.length)
         {
            if(this.menuTabArr[_loc4_] == this.curItemType)
            {
               _loc3_[this.menuTabArr[_loc4_]].gotoAndStop("select");
            }
            else
            {
               _loc3_[this.menuTabArr[_loc4_]].gotoAndPlay("unselect");
            }
            _loc3_[this.menuTabArr[_loc4_]].visible = true;
            _loc4_++;
         }
         this.updateItemList();
      }
      
      private function updateItemList() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         var _loc7_:Array = null;
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:* = undefined;
         var _loc11_:Array = null;
         var _loc12_:Array = null;
         var _loc13_:int = 0;
         var _loc15_:MovieClip = null;
         var _loc16_:MovieClip = null;
         var _loc17_:String = null;
         var _loc18_:Object = null;
         var _loc20_:String = null;
         var _loc21_:String = null;
         var _loc22_:int = 0;
         var _loc25_:String = null;
         var _loc26_:String = null;
         var _loc27_:int = 0;
         var _loc28_:Array = null;
         var _loc29_:Array = null;
         var _loc30_:String = null;
         var _loc31_:Array = null;
         var _loc32_:Array = null;
         var _loc33_:Array = null;
         var _loc34_:Array = null;
         var _loc35_:Array = null;
         var _loc36_:String = null;
         var _loc37_:* = undefined;
         var _loc38_:* = undefined;
         var _loc39_:String = null;
         var _loc40_:String = null;
         var _loc41_:String = null;
         this.clearItemList();
         var _loc1_:MovieClip = this["shoppingMc"];
         var _loc14_:int = 0;
         var _loc19_:String = "";
         var _loc23_:Array = [];
         var _loc24_:Array = [];
         switch(this.curItemType)
         {
            case this.BTN_PACKAGE:
               _loc23_ = [];
               _loc26_ = "";
               for(_loc26_ in this.curItemList)
               {
                  if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,this.curItemList[_loc26_].backitemId)) || Central.main.getMainChar().getBackItem() == this.curItemList[_loc26_].backitemId)
                  {
                     _loc23_.push(_loc26_);
                  }
               }
               break;
            case this.BTN_WEAPON:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
               break;
            case this.BTN_CLOTHING:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET);
               break;
            case this.BTN_BACKITEM:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
               break;
            case this.BTN_ITEM:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
               break;
            case this.BTN_ESSENCE:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
               break;
            case this.BTN_MATERIAL:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
               break;
            case this.BTN_ACCESSORY:
               _loc23_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY);
         }
         this.updateInvBar(_loc1_,this.curItemType,_loc23_.length);
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.curItemType == this.BTN_CLOTHING)
               {
                  this.clothAmt = this.CHAR_LV * 3;
               }
               if(_loc1_["chk_showhighlvonly"].currentLabel == "checked" && (this.curItemType != this.BTN_CLOTHING && this.curItemType != this.BTN_BACKITEM && this.curItemType != this.BTN_PACKAGE && this.curItemType != this.BTN_ESSENCE && this.curItemType != this.BTN_MATERIAL && this.curItemType != this.BTN_ACCESSORY))
               {
                  this.MinLvShow = int(this.CHAR_LV - 5);
                  this.MaxLvShow = int(this.CHAR_LV + 5);
                  this.clothAmt = 1000;
                  if(this.curItemType == this.BTN_ITEM && this.CHAR_LV >= 25)
                  {
                     this.MinLvShow = 25;
                  }
                  if(this.MinLvShow <= 0)
                  {
                     this.MinLvShow = 0;
                  }
               }
               else
               {
                  this.MinLvShow = 0;
               }
               if(Central.main.Features.FEATURE_EXPIRY_ITEM)
               {
                  if(_loc1_["chk_showexpiryonly"].currentLabel == "checked" && (this.curItemType != this.BTN_CLOTHING && this.curItemType != this.BTN_ITEM && this.curItemType != this.BTN_PACKAGE && this.curItemType != this.BTN_ESSENCE && this.curItemType != this.BTN_MATERIAL && this.curItemType != this.BTN_ACCESSORY))
                  {
                     this.OnlyExpiryShow = true;
                  }
                  else
                  {
                     this.OnlyExpiryShow = false;
                  }
               }
               Out.debug(this,"updateItemList :: OnlyExpiryShow >> " + this.OnlyExpiryShow);
               _loc26_ = "";
               _loc4_ = [];
               _loc5_ = [];
               _loc6_ = [];
               _loc7_ = [];
               _loc12_ = [];
               _loc8_ = [];
               _loc9_ = [];
               _loc28_ = [];
               _loc29_ = [];
               if(this.curItemList.toArray)
               {
                  _loc34_ = this.curItemList.toArray();
                  _loc2_ = 0;
                  for(; _loc2_ < _loc34_.length; _loc2_++)
                  {
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(this.OnlyExpiryShow)
                        {
                           if(_loc34_[_loc2_].expiry_group_id != null && _loc34_[_loc2_].expiry_group_id != 0 && Boolean(_loc34_[_loc2_].vendor))
                           {
                              if(_loc28_.indexOf(_loc34_[_loc2_].expiry_group_id) < 0)
                              {
                                 _loc28_.push(_loc34_[_loc2_].expiry_group_id);
                                 _loc27_ = _loc2_;
                                 while(_loc27_ < _loc34_.length)
                                 {
                                    if(_loc34_[_loc27_].expiry_group_id == _loc34_[_loc2_].expiry_group_id && Boolean(_loc34_[_loc27_].vendor))
                                    {
                                       _loc29_.push(_loc34_[_loc27_]);
                                    }
                                    _loc27_++;
                                 }
                                 _loc29_.sortOn("crystal",Array.NUMERIC);
                                 _loc29_[_loc29_.length - 1].expiryItemArray = _loc29_;
                                 _loc5_.push(_loc29_[_loc29_.length - 1]);
                                 _loc29_ = [];
                              }
                           }
                        }
                        else if(_loc34_[_loc2_].expiry_group_id != null && _loc34_[_loc2_].expiry_group_id != 0 && Boolean(_loc34_[_loc2_].vendor))
                        {
                           if(_loc28_.indexOf(_loc34_[_loc2_].expiry_group_id) < 0)
                           {
                              _loc28_.push(_loc34_[_loc2_].expiry_group_id);
                              _loc27_ = _loc2_;
                              while(_loc27_ < _loc34_.length)
                              {
                                 if(_loc34_[_loc27_].expiry_group_id == _loc34_[_loc2_].expiry_group_id && Boolean(_loc34_[_loc27_].vendor))
                                 {
                                    _loc29_.push(_loc34_[_loc27_]);
                                 }
                                 _loc27_++;
                              }
                              _loc29_.sortOn("crystal",Array.NUMERIC);
                              _loc29_[_loc29_.length - 1].expiryItemArray = _loc29_;
                              _loc5_.push(_loc29_[_loc29_.length - 1]);
                              _loc29_ = [];
                           }
                        }
                        else if(_loc34_[_loc2_].vendor)
                        {
                           if(this.curItemType == this.BTN_ITEM && this.mustShowItemID.indexOf(_loc34_[_loc2_].id) >= 0)
                           {
                              _loc12_.push(_loc34_[_loc2_]);
                              continue;
                           }
                           if(this.NewItemArr.indexOf(_loc34_[_loc2_].id) >= 0)
                           {
                              _loc5_.push(_loc34_[_loc2_]);
                              continue;
                           }
                           if(_loc34_[_loc2_].level >= this.MinLvShow && _loc34_[_loc2_].level <= this.MaxLvShow)
                           {
                              if(this.saleItemArr.indexOf(_loc34_[_loc2_].id) >= 0)
                              {
                                 _loc6_.push(_loc34_[_loc2_]);
                              }
                              else
                              {
                                 _loc4_.push(_loc34_[_loc2_]);
                              }
                           }
                        }
                        else if(_loc34_[_loc2_].level >= this.MinLvShow && _loc34_[_loc2_].level <= this.MaxLvShow)
                        {
                           if(this.LimitedItemArr.indexOf(_loc34_[_loc2_].id) >= 0)
                           {
                              _loc7_.push(_loc34_[_loc2_]);
                           }
                        }
                     }
                     else if(_loc34_[_loc2_].vendor)
                     {
                        if(this.curItemType == this.BTN_ITEM && this.mustShowItemID.indexOf(_loc34_[_loc2_].id) >= 0)
                        {
                           _loc12_.push(_loc34_[_loc2_]);
                        }
                        else if(this.NewItemArr.indexOf(_loc34_[_loc2_].id) >= 0)
                        {
                           _loc5_.push(_loc34_[_loc2_]);
                        }
                        else if(_loc34_[_loc2_].level >= this.MinLvShow && _loc34_[_loc2_].level <= this.MaxLvShow)
                        {
                           if(this.saleItemArr.indexOf(_loc34_[_loc2_].id) >= 0)
                           {
                              _loc6_.push(_loc34_[_loc2_]);
                           }
                           else
                           {
                              _loc4_.push(_loc34_[_loc2_]);
                           }
                        }
                     }
                     else if(_loc34_[_loc2_].level >= this.MinLvShow && _loc34_[_loc2_].level <= this.MaxLvShow)
                     {
                        if(this.LimitedItemArr.indexOf(_loc34_[_loc2_].id) >= 0)
                        {
                           _loc7_.push(_loc34_[_loc2_]);
                        }
                     }
                  }
               }
               else
               {
                  _loc35_ = new Array();
                  for(_loc36_ in this.curItemList)
                  {
                     this.curItemList[_loc36_].srcId = _loc36_;
                     _loc35_.push(this.curItemList[_loc36_]);
                  }
                  _loc35_.sortOn(["level","crystal","gold","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
                  _loc2_ = 0;
                  for(; _loc2_ < _loc35_.length; _loc2_++)
                  {
                     _loc26_ = _loc35_[_loc2_].srcId;
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(this.OnlyExpiryShow)
                        {
                           if(this.curItemList[_loc26_].expiry_group_id != null && this.curItemList[_loc26_].expiry_group_id != 0 && Boolean(this.curItemList[_loc26_].vendor))
                           {
                              if(_loc28_.indexOf(this.curItemList[_loc26_].expiry_group_id) < 0)
                              {
                                 _loc28_.push(this.curItemList[_loc26_].expiry_group_id);
                                 for(_loc37_ in this.curItemList)
                                 {
                                    if(this.curItemList[_loc37_].expiry_group_id == this.curItemList[_loc26_].expiry_group_id && Boolean(this.curItemList[_loc37_].vendor))
                                    {
                                       _loc29_.push(this.curItemList[_loc37_]);
                                    }
                                 }
                                 _loc29_.sortOn("crystal",Array.NUMERIC);
                                 _loc29_[_loc29_.length - 1].expiryItemArray = _loc29_;
                                 _loc5_.push(_loc29_[_loc29_.length - 1]);
                                 _loc29_ = [];
                              }
                           }
                        }
                        else if(this.curItemList[_loc26_].expiry_group_id != null && this.curItemList[_loc26_].expiry_group_id != 0 && Boolean(this.curItemList[_loc26_].vendor))
                        {
                           if(_loc28_.indexOf(this.curItemList[_loc26_].expiry_group_id) < 0)
                           {
                              _loc28_.push(this.curItemList[_loc26_].expiry_group_id);
                              for(_loc38_ in this.curItemList)
                              {
                                 if(this.curItemList[_loc38_].expiry_group_id == this.curItemList[_loc26_].expiry_group_id && Boolean(this.curItemList[_loc38_].vendor))
                                 {
                                    _loc29_.push(this.curItemList[_loc38_]);
                                 }
                              }
                              _loc29_.sortOn("crystal",Array.NUMERIC);
                              _loc29_[_loc29_.length - 1].expiryItemArray = _loc29_;
                              _loc5_.push(_loc29_[_loc29_.length - 1]);
                              _loc29_ = [];
                           }
                        }
                        else if(this.curItemList[_loc26_].vendor)
                        {
                           if(this.curItemType == this.BTN_ITEM && this.mustShowItemID.indexOf(_loc26_) >= 0)
                           {
                              _loc12_.push(this.curItemList[_loc26_]);
                              continue;
                           }
                           if(this.NewItemArr.indexOf(_loc26_) >= 0)
                           {
                              _loc5_.push(this.curItemList[_loc26_]);
                              continue;
                           }
                           if(this.curItemList[_loc26_].level >= this.MinLvShow && this.curItemList[_loc26_].level <= this.MaxLvShow)
                           {
                              if(this.saleItemArr.indexOf(_loc26_) >= 0)
                              {
                                 _loc6_.push(this.curItemList[_loc26_]);
                              }
                              else if(_loc4_.length < this.clothAmt)
                              {
                                 _loc4_.push(this.curItemList[_loc26_]);
                              }
                           }
                        }
                        else if(this.curItemList[_loc26_].level >= this.MinLvShow && this.curItemList[_loc26_].level <= this.MaxLvShow)
                        {
                           if(this.LimitedItemArr.indexOf(_loc26_) >= 0)
                           {
                              _loc7_.push(this.curItemList[_loc26_]);
                           }
                        }
                     }
                     else if(this.curItemList[_loc26_].vendor)
                     {
                        if(this.curItemType == this.BTN_ITEM && this.mustShowItemID.indexOf(_loc26_) >= 0)
                        {
                           _loc12_.push(this.curItemList[_loc26_]);
                        }
                        else if(this.NewItemArr.indexOf(_loc26_) >= 0)
                        {
                           _loc5_.push(this.curItemList[_loc26_]);
                        }
                        else if(this.curItemList[_loc26_].level >= this.MinLvShow && this.curItemList[_loc26_].level <= this.MaxLvShow)
                        {
                           if(this.saleItemArr.indexOf(_loc26_) >= 0)
                           {
                              _loc6_.push(this.curItemList[_loc26_]);
                           }
                           else
                           {
                              _loc4_.push(this.curItemList[_loc26_]);
                           }
                        }
                     }
                     else if(this.curItemList[_loc26_].level >= this.MinLvShow && this.curItemList[_loc26_].level <= this.MaxLvShow)
                     {
                        if(this.LimitedItemArr.indexOf(_loc26_) >= 0)
                        {
                           _loc7_.push(this.curItemList[_loc26_]);
                        }
                     }
                  }
               }
               _loc5_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc6_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc7_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc12_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc4_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc10_ = _loc12_.concat(_loc4_);
               _loc8_ = _loc5_.concat(_loc10_);
               _loc4_ = _loc6_.concat(_loc8_);
               _loc5_ = null;
               _loc6_ = null;
               _loc7_ = null;
               _loc12_ = null;
               _loc8_ = null;
               _loc9_ = null;
               _loc10_ = null;
               _loc14_ = int(_loc4_.length);
               this.totalPage = Math.ceil(_loc14_ / this.ITEM_PER_PAGE);
               if(this.totalPage <= 0)
               {
                  this.totalPage = 1;
               }
               _loc13_ = this.curPage * this.ITEM_PER_PAGE;
               if(_loc14_ < _loc13_)
               {
                  _loc13_ = _loc14_;
               }
               _loc3_ = 1;
               _loc2_ = 0;
               _loc2_ = (this.curPage - 1) * this.ITEM_PER_PAGE;
               while(_loc2_ < _loc13_)
               {
                  _loc15_ = _loc1_["item_" + _loc3_];
                  _loc15_.visible = true;
                  _loc15_["clickMask"].buttonMode = true;
                  _loc15_["itemSellBtn"].visible = false;
                  _loc16_ = new LoadingMc();
                  _loc17_ = _loc4_[_loc2_].id;
                  _loc18_ = _loc4_[_loc2_];
                  switch(this.curItemType)
                  {
                     case this.BTN_PACKAGE:
                        _loc16_ = new MovieClip();
                        if(this.CHAR_GENDER == 0)
                        {
                           _loc16_ = Central.main.getLib(String(_loc18_.swfName_boy));
                        }
                        else
                        {
                           _loc16_ = Central.main.getLib(String(_loc18_.swfName_girl));
                        }
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,_loc18_.backitemId)) || Central.main.getMainChar().getBackItem() == _loc18_.backitemId)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": 1";
                        }
                        else
                        {
                           _loc15_["ownTxt"].text = "";
                        }
                        _loc20_ = "<b>" + String(_loc18_.tooltip) + "</b>";
                        break;
                     case this.BTN_WEAPON:
                        Item.getWeaponIcon(String(_loc18_.id),_loc16_);
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        _loc39_ = Central.main.getMainChar().getWeapon();
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(_loc39_ == String(_loc18_.id))
                        {
                           _loc24_.push(_loc39_);
                        }
                        if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(_loc18_.id));
                        break;
                     case this.BTN_CLOTHING:
                        _loc15_["iconMc"]["iconHolder"].addChild(Central.main.asset.getClothingIcon(String(_loc18_.id)));
                        _loc40_ = Central.main.getMainChar().getBodySet();
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(_loc40_ == String(_loc18_.id))
                        {
                           _loc24_.push(_loc40_);
                        }
                        if(_loc40_ == String(_loc18_.id))
                        {
                           _loc15_["equTxt"].text = Central.main.langLib.titleTxt(TitleData.EQUIPPED);
                        }
                        else if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(_loc18_.id));
                        break;
                     case this.BTN_BACKITEM:
                        Item.getBackItemIcon(String(_loc18_.id),_loc16_);
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        _loc41_ = Central.main.getMainChar().getBackItem();
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(_loc41_ == String(_loc18_.id))
                        {
                           _loc24_.push(_loc41_);
                        }
                        if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String(_loc18_.id));
                        break;
                     case this.BTN_ITEM:
                        _loc15_["clickMask"].buttonMode = false;
                        Item.getItemIcon(_loc18_.id,_loc16_);
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String(_loc18_.id));
                        break;
                     case this.BTN_ESSENCE:
                        _loc15_["clickMask"].buttonMode = false;
                        Item.getEssenceIcon(_loc18_.id,_loc16_);
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,String(_loc18_.id));
                        break;
                     case this.BTN_MATERIAL:
                        _loc15_["clickMask"].buttonMode = false;
                        Item.getMaterialIcon(_loc18_.id,_loc16_);
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,String(_loc18_.id));
                        break;
                     case this.BTN_ACCESSORY:
                        _loc15_["clickMask"].buttonMode = false;
                        Item.getAccessoryIcon(_loc18_.id,_loc16_);
                        _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                        _loc25_ = _loc23_.toString();
                        _loc25_ = _loc25_ + ",";
                        _loc24_ = _loc25_.split(String(_loc18_.id) + ",");
                        if(int(_loc24_.length - 1) >= 1)
                        {
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc24_.length - 1);
                        }
                        _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,String(_loc18_.id));
                  }
                  if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                  {
                     if(_loc18_.expiry_group_id != null && _loc18_.expiry_group_id != 0)
                     {
                        _loc15_["ownTxt"].text = "";
                     }
                  }
                  Central.main.showDynamicTooltip(_loc15_["clickMask"],String("<font size=\'16\'>" + _loc20_ + "</font>"));
                  if(_loc18_.level > this.CHAR_LV)
                  {
                     Central.main.showDynamicTooltip(_loc15_["clickMask"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(_loc18_.level)) + "</font></b>"));
                     _loc15_["clickMask"].buttonMode = false;
                  }
                  else
                  {
                     _loc15_["clickMask"].addEventListener(MouseEvent.CLICK,this.previewItem);
                  }
                  _loc15_["clickMask"].itemid = _loc17_;
                  _loc15_["lvTxt"].text = String(_loc18_.level);
                  if(this.LimitedItemArr.indexOf(_loc18_.id) >= 0)
                  {
                     _loc15_["itemTokenBtn"].visible = false;
                     _loc15_["itemBuyBtn"].visible = false;
                     if(_loc18_.premium)
                     {
                        if(_loc18_.level <= this.CHAR_LV)
                        {
                           _loc15_["emblemMc"].gotoAndStop(Timeline.SHOW);
                        }
                     }
                     MovieClipButton.disableButton(_loc15_);
                     _loc15_.gotoAndStop("locked");
                     _loc15_["lockMc"].visible = true;
                     if(this.LimitedIronMan2011Arr.indexOf(_loc18_.id) >= 0)
                     {
                        _loc21_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,_loc18_.id,String(Central.main.langLib.get(1605)[1]));
                     }
                     else if(this.LimitedHallo2011Arr.indexOf(_loc18_.id) >= 0)
                     {
                        _loc21_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,_loc18_.id,String(Central.main.langLib.get(1605)[2]));
                     }
                     Central.main.hideDynamicTooltip(_loc15_["clickMask"]);
                     Central.main.showDynamicTooltip(_loc15_["clickMask"],String("<font size=\'16\'>" + _loc21_ + "</font>"));
                  }
                  else if(_loc18_.level > this.CHAR_LV)
                  {
                     if(!_loc18_.premium)
                     {
                     }
                     MovieClipButton.disableButton(_loc15_);
                     _loc15_.gotoAndStop("locked");
                     _loc15_["lockMc"].visible = true;
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(_loc18_.expiry_group_id != null && _loc18_.expiry_group_id != 0)
                        {
                           _loc15_["itemTokenBtn"].visible = true;
                           _loc15_["itemBuyBtn"].visible = false;
                           Central.main.initButton(_loc15_["itemTokenBtn"],this.showBuyExpiryItem,String(Central.main.langLib.get(1672)[3]));
                           _loc15_["itemTokenBtn"].itemdata = _loc18_;
                        }
                        else if(_loc18_.crystal > 0)
                        {
                           _loc15_["itemTokenBtn"].visible = false;
                           _loc15_["itemBuyBtn"].visible = false;
                           if(this.saleItemArr.indexOf(_loc18_.id) >= 0)
                           {
                              _loc15_["itemTokenBtn"].visible = false;
                              _loc15_["itemBuyBtn"].visible = false;
                              _loc18_.saleCrystal = _loc18_.crystal;
                              this.disableButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,"---");
                           }
                           else
                           {
                              _loc15_["itemTokenBtn"].visible = false;
                              _loc15_["itemBuyBtn"].visible = false;
                              this.disableButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,"---");
                           }
                           Central.main.showDynamicTooltip(_loc15_["itemTokenBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(_loc18_.level)) + "</font></b>"));
                        }
                        else
                        {
                           _loc15_["itemTokenBtn"].visible = false;
                           _loc15_["itemBuyBtn"].visible = false;
                           this.disableButton(_loc15_["itemBuyBtn"],this.showBuySellQuantity,"---");
                           Central.main.showDynamicTooltip(_loc15_["itemBuyBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(_loc18_.level)) + "</font></b>"));
                        }
                     }
                     else if(_loc18_.crystal > 0)
                     {
                        _loc15_["itemTokenBtn"].visible = false;
                        _loc15_["itemBuyBtn"].visible = false;
                        if(this.saleItemArr.indexOf(_loc18_.id) >= 0)
                        {
                           _loc18_.saleCrystal = _loc18_.crystal;
                           this.disableButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,"---");
                        }
                        else
                        {
                           this.disableButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,"---");
                        }
                        Central.main.showDynamicTooltip(_loc15_["itemTokenBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(_loc18_.level)) + "</font></b>"));
                     }
                     else
                     {
                        _loc15_["itemTokenBtn"].visible = false;
                        _loc15_["itemBuyBtn"].visible = false;
                        this.disableButton(_loc15_["itemBuyBtn"],this.showBuySellQuantity,"---");
                        Central.main.showDynamicTooltip(_loc15_["itemBuyBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(_loc18_.level)) + "</font></b>"));
                     }
                  }
                  else
                  {
                     MovieClipButton.enableButton(_loc15_);
                     if(_loc18_.premium)
                     {
                        if(_loc18_.level <= this.CHAR_LV)
                        {
                           _loc15_["emblemMc"].gotoAndStop(Timeline.SHOW);
                        }
                        if(Central.main.account.getAccountType() == Central.main.account.FREE)
                        {
                           MovieClipButton.disableButton(_loc15_);
                           _loc15_.gotoAndStop("locked");
                           _loc15_["lockMc"].visible = true;
                        }
                     }
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(_loc18_.expiry_group_id != null && _loc18_.expiry_group_id != 0)
                        {
                           _loc15_["itemTokenBtn"].visible = true;
                           _loc15_["itemBuyBtn"].visible = false;
                           Central.main.initButton(_loc15_["itemTokenBtn"],this.showBuyExpiryItem,String(Central.main.langLib.get(1672)[3]));
                           _loc15_["itemTokenBtn"].itemdata = _loc18_;
                        }
                        else if(_loc18_.crystal > 0)
                        {
                           _loc15_["itemTokenBtn"].visible = true;
                           _loc15_["itemBuyBtn"].visible = false;
                           if(this.saleItemArr.indexOf(_loc18_.id) >= 0)
                           {
                              _loc18_.saleCrystal = Math.floor(_loc18_.crystal / 2);
                              Central.main.initButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,String(_loc18_.saleCrystal));
                           }
                           else
                           {
                              Central.main.initButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,String(_loc18_.crystal));
                           }
                           _loc15_["itemTokenBtn"].itemdata = _loc18_;
                        }
                        else
                        {
                           _loc15_["itemTokenBtn"].visible = false;
                           _loc15_["itemBuyBtn"].visible = true;
                           Central.main.initButton(_loc15_["itemBuyBtn"],this.showBuySellQuantity,String(_loc18_.gold));
                           _loc15_["itemBuyBtn"].itemdata = _loc18_;
                        }
                     }
                     else if(_loc18_.crystal > 0)
                     {
                        _loc15_["itemTokenBtn"].visible = true;
                        _loc15_["itemBuyBtn"].visible = false;
                        if(this.saleItemArr.indexOf(_loc18_.id) >= 0)
                        {
                           _loc18_.saleCrystal = Math.floor(_loc18_.crystal / 2);
                           Central.main.initButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,String(_loc18_.saleCrystal));
                        }
                        else
                        {
                           Central.main.initButton(_loc15_["itemTokenBtn"],this.showBuySellQuantity,String(_loc18_.crystal));
                        }
                        _loc15_["itemTokenBtn"].itemdata = _loc18_;
                     }
                     else
                     {
                        _loc15_["itemTokenBtn"].visible = false;
                        _loc15_["itemBuyBtn"].visible = true;
                        Central.main.initButton(_loc15_["itemBuyBtn"],this.showBuySellQuantity,String(_loc18_.gold));
                        _loc15_["itemBuyBtn"].itemdata = _loc18_;
                     }
                  }
                  if(this.NewItemArr.indexOf(_loc18_.id) >= 0)
                  {
                     _loc15_["newMc"].visible = true;
                  }
                  if(this.eventItemArr.indexOf(_loc18_.id) >= 0)
                  {
                  }
                  if(this.saleItemArr.indexOf(_loc18_.id) >= 0)
                  {
                     _loc15_["saleMC"].visible = true;
                     _loc15_["saleLineMC"].visible = true;
                     _loc15_["saleTokenMc"].visible = true;
                     _loc15_["saleTokenMc"]["txt_token"].text = String(_loc18_.crystal);
                  }
                  _loc3_++;
                  _loc2_++;
               }
               break;
            case this.ACTION_TYPE_SELL:
               _loc4_ = [];
               _loc31_ = [];
               _loc32_ = [];
               _loc2_ = 0;
               while(_loc2_ < _loc23_.length)
               {
                  if(this.NewItemArr.indexOf(_loc23_[_loc2_]) >= 0)
                  {
                     _loc31_.push(_loc23_[_loc2_]);
                  }
                  else
                  {
                     _loc32_.push(_loc23_[_loc2_]);
                  }
                  _loc2_++;
               }
               _loc33_ = [];
               _loc33_ = this.countArrItems(_loc31_);
               _loc33_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc4_ = _loc33_;
               _loc33_ = this.countArrItems(_loc32_);
               _loc33_.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               _loc4_ = _loc4_.concat(_loc33_);
               this.totalPage = Math.ceil(_loc4_.length / this.ITEM_PER_PAGE);
               if(this.totalPage <= 0)
               {
                  this.totalPage = 1;
               }
               if(this.totalPage < this.curPage)
               {
                  this.curPage = this.totalPage;
               }
               _loc13_ = this.curPage * this.ITEM_PER_PAGE;
               if(_loc4_.length < _loc13_)
               {
                  _loc13_ = int(_loc4_.length);
               }
               _loc3_ = 1;
               _loc2_ = 0;
               _loc2_ = (this.curPage - 1) * this.ITEM_PER_PAGE;
               while(_loc2_ < _loc13_)
               {
                  _loc15_ = _loc1_["item_" + _loc3_];
                  _loc15_.visible = true;
                  _loc15_["clickMask"].buttonMode = true;
                  _loc15_["itemBuyBtn"].visible = false;
                  _loc15_["itemTokenBtn"].visible = false;
                  _loc16_ = new LoadingMc();
                  _loc17_ = _loc4_[_loc2_].id;
                  if(this.curItemList.find)
                  {
                     _loc18_ = this.curItemList.find(_loc4_[_loc2_].id);
                  }
                  else
                  {
                     _loc18_ = this.curItemList[_loc4_[_loc2_].id];
                  }
                  if(_loc18_ == null)
                  {
                     Out.error(this,"Item not exist :: ID-" + _loc4_[_loc2_].id + "-");
                  }
                  else
                  {
                     switch(this.curItemType)
                     {
                        case this.BTN_PACKAGE:
                           _loc16_ = new MovieClip();
                           if(this.CHAR_GENDER == 0)
                           {
                              _loc16_ = Central.main.getLib(_loc18_.swfName_boy);
                           }
                           else
                           {
                              _loc16_ = Central.main.getLib(_loc18_.swfName_girl);
                           }
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc20_ = "<b>" + String(_loc18_.tooltip) + "</b>";
                           break;
                        case this.BTN_WEAPON:
                           Item.getWeaponIcon(String(_loc18_.id),_loc16_);
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + _loc4_[_loc2_].count;
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(_loc18_.id));
                           break;
                        case this.BTN_CLOTHING:
                           _loc15_["iconMc"]["iconHolder"].addChild(Central.main.asset.getClothingIcon(String(_loc18_.id)));
                           _loc15_["ownTxt"].text = "";
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(_loc18_.id));
                           break;
                        case this.BTN_BACKITEM:
                           Item.getBackItemIcon(String(_loc18_.id),_loc16_);
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + _loc4_[_loc2_].count;
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String(_loc18_.id));
                           break;
                        case this.BTN_ITEM:
                           _loc15_["clickMask"].buttonMode = false;
                           Item.getItemIcon(_loc18_.id,_loc16_);
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + _loc4_[_loc2_].count;
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String(_loc18_.id));
                           break;
                        case this.BTN_ESSENCE:
                           _loc15_["clickMask"].buttonMode = false;
                           Item.getEssenceIcon(_loc18_.id,_loc16_);
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + _loc4_[_loc2_].count;
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,String(_loc18_.id));
                           break;
                        case this.BTN_MATERIAL:
                           _loc15_["clickMask"].buttonMode = false;
                           Item.getMaterialIcon(_loc18_.id,_loc16_);
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + _loc4_[_loc2_].count;
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,String(_loc18_.id));
                           break;
                        case this.BTN_ACCESSORY:
                           _loc15_["clickMask"].buttonMode = false;
                           Item.getAccessoryIcon(_loc18_.id,_loc16_);
                           _loc15_["iconMc"]["iconHolder"].addChild(_loc16_);
                           _loc15_["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + _loc4_[_loc2_].count;
                           _loc20_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,String(_loc18_.id));
                     }
                     Central.main.showDynamicTooltip(_loc15_["clickMask"],String("<font size=\'16\'>" + _loc20_ + "</font>"));
                     _loc15_["clickMask"].addEventListener(MouseEvent.CLICK,this.previewItem);
                     _loc15_["clickMask"].itemid = _loc17_;
                     _loc15_["lvTxt"].text = String(_loc18_.level);
                     MovieClipButton.enableButton(_loc15_);
                     _loc15_["itemSellBtn"].visible = true;
                     if(_loc18_.crystal > 0)
                     {
                        _loc22_ = Math.round(_loc18_.crystal * 20 / 2);
                     }
                     else
                     {
                        _loc22_ = Math.round(_loc18_.gold / 2);
                     }
                     if(_loc22_ < 0)
                     {
                        _loc22_ = 0;
                     }
                     if(_loc18_.sellable)
                     {
                        Central.main.initButton(_loc15_["itemSellBtn"],this.showBuySellQuantity,_loc22_.toString());
                        _loc15_["itemSellBtn"].itemdata = _loc18_;
                        _loc15_["itemSellBtn"].count = int(_loc4_[_loc2_].count);
                     }
                     else
                     {
                        this.disableButton(_loc15_["itemSellBtn"],this.showBuySellQuantity,_loc22_.toString());
                        Central.main.showDynamicTooltip(_loc15_["itemSellBtn"],String("<b><font size=\'16\' color=\'#00FF98\'>" + String(Central.main.langLib.get(1084)) + "</font></b>"));
                     }
                     if(_loc18_.premium)
                     {
                        if(_loc18_.level <= this.CHAR_LV)
                        {
                           _loc15_["emblemMc"].gotoAndStop(Timeline.SHOW);
                        }
                     }
                     if(this.NewItemArr.indexOf(_loc18_.id) >= 0)
                     {
                        _loc15_["newMc"].visible = true;
                     }
                     if(this.eventItemArr.indexOf(_loc18_.id) >= 0)
                     {
                     }
                     _loc3_++;
                  }
                  _loc2_++;
               }
               if(_loc4_.length == 0)
               {
                  _loc1_["warningTxt"].htmlText = Central.main.langLib.get(498);
               }
         }
         _loc1_["pageTxt"].text = this.curPage + " / " + this.totalPage;
         _loc1_["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         _loc1_["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function clearItemList() : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc1_:MovieClip = this["shoppingMc"];
         this.selectedItem = null;
         this.sellInv = 0;
         _loc1_["warningTxt"].text = "";
         _loc2_ = 1;
         while(_loc2_ <= this.ITEM_PER_PAGE)
         {
            _loc3_ = _loc1_["item_" + _loc2_];
            _loc3_.visible = false;
            MovieClipButton.highlight(_loc3_,false);
            MovieClipButton.disableButton(_loc3_);
            _loc3_.gotoAndStop("enable");
            _loc3_["emblemMc"].gotoAndStop(Timeline.IDLE);
            _loc3_["clickMask"].itemid = null;
            _loc3_["clickMask"].buttonMode = false;
            _loc3_["clickMask"].removeEventListener(MouseEvent.CLICK,this.previewItem);
            _loc3_["itemTokenBtn"].itemdata = null;
            _loc3_["itemTokenBtn"].filters = null;
            _loc3_["itemTokenBtn"].visible = false;
            _loc3_["itemTokenBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            _loc3_["itemTokenBtn"].removeEventListener(MouseEvent.CLICK,this.showBuyExpiryItem);
            _loc3_["itemBuyBtn"].itemdata = null;
            _loc3_["itemBuyBtn"].filters = null;
            _loc3_["itemBuyBtn"].visible = false;
            _loc3_["itemBuyBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            _loc3_["itemSellBtn"].count = null;
            _loc3_["itemSellBtn"].itemdata = null;
            _loc3_["itemSellBtn"].filters = null;
            _loc3_["itemSellBtn"].visible = false;
            _loc3_["itemSellBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            _loc3_["newMc"].visible = false;
            _loc3_["lvTxt"].text = "";
            _loc3_["ownTxt"].text = "";
            _loc3_["equTxt"].text = "";
            _loc3_["lockMc"].visible = false;
            GF.removeAllChild(_loc3_["iconMc"]["iconHolder"]);
            Central.main.hideDynamicTooltip(_loc3_["clickMask"]);
            Central.main.hideDynamicTooltip(_loc3_["itemBuyBtn"]);
            Central.main.hideDynamicTooltip(_loc3_["itemTokenBtn"]);
            Central.main.hideDynamicTooltip(_loc3_["itemSellBtn"]);
            _loc3_["saleMC"].visible = false;
            _loc3_["saleLineMC"].visible = false;
            _loc3_["saleTokenMc"].visible = false;
            _loc3_["saleTokenMc"]["txt_token"].text = "";
            _loc3_["specialBtn"].itemdata = null;
            _loc3_["specialBtn"].filters = null;
            _loc3_["specialBtn"].visible = false;
            _loc3_["specialBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            Central.main.hideDynamicTooltip(_loc3_["specialBtn"]);
            _loc2_++;
         }
      }
      
      private function previewItem(param1:MouseEvent) : void
      {
         var _loc5_:int = 0;
         var _loc6_:MovieClip = null;
         if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_PACKAGE || this.curItemType == this.BTN_ESSENCE || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ACCESSORY)
         {
            return;
         }
         var _loc2_:MovieClip = MovieClip(param1.currentTarget.parent);
         var _loc3_:MovieClip = MovieClip(param1.currentTarget);
         var _loc4_:String = _loc3_.itemid;
         _loc5_ = 1;
         while(_loc5_ <= this.ITEM_PER_PAGE)
         {
            _loc6_ = this["shoppingMc"]["item_" + _loc5_];
            MovieClipButton.highlight(_loc6_,false);
            _loc5_++;
         }
         MovieClipButton.highlight(_loc2_);
         switch(this.curItemType)
         {
            case this.BTN_PACKAGE:
               break;
            case this.BTN_WEAPON:
               Central.main.getMainChar().changeWeapon(_loc4_);
               break;
            case this.BTN_CLOTHING:
               Central.main.getMainChar().changeBodySet(_loc4_);
               break;
            case this.BTN_BACKITEM:
               Central.main.getMainChar().changeBackItem(_loc4_);
               break;
            case this.BTN_ESSENCE:
         }
      }
      
      private function resetPreviewItem(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         _loc2_ = 1;
         while(_loc2_ <= this.ITEM_PER_PAGE)
         {
            _loc3_ = this["shoppingMc"]["item_" + _loc2_];
            MovieClipButton.highlight(_loc3_,false);
            _loc2_++;
         }
         Central.main.getMainChar().customizeCharacter();
      }
      
      private function ChangeCheckBox(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["shoppingMc"];
         if(_loc2_["chk_showhighlvonly"].currentLabel == "checked")
         {
            _loc2_["chk_showhighlvonly"].gotoAndStop("unchecked");
         }
         else
         {
            _loc2_["chk_showhighlvonly"].gotoAndStop("checked");
         }
         this.curPage = 1;
         this.updateItemList();
      }
      
      private function ChangeExpiryCheckBox(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["shoppingMc"];
         if(_loc2_["chk_showexpiryonly"].currentLabel == "unchecked")
         {
            _loc2_["chk_showexpiryonly"].gotoAndStop("checked");
         }
         else
         {
            _loc2_["chk_showexpiryonly"].gotoAndStop("unchecked");
         }
         this.curPage = 1;
         this.updateItemList();
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(String(param1.currentTarget.name))
         {
            case "btnPrevPage":
               --this.curPage;
               if(this.curPage < 1)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "btnNextPage":
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.updateItemList();
      }
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         var btnTxt:String = null;
         var btn:* = param1;
         var fn:Function = param2;
         var txt:String = param3;
         btn.stop();
         btn["clickMask"].buttonMode = false;
         btn.gotoAndStop(1);
         if(btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):*
            {
               param1.currentTarget.gotoAndStop(1);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):*
         {
            param1.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):*
            {
               param1.currentTarget.gotoAndStop(2);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):*
         {
            param1.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.removeEventListener(MouseEvent.CLICK,fn);
         }
         if(txt != null)
         {
            btnTxt = Central.main.langLib.btnTxt(txt);
            if(btnTxt != null)
            {
               btn["txt"].text = btnTxt;
            }
            else
            {
               btn["txt"].text = txt;
            }
         }
         btn.filters = [this.dimFilter];
      }
      
      private function countArrItems(param1:Array) : Array
      {
         var _loc4_:String = null;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         var _loc2_:Array = new Array();
         var _loc3_:Array = new Array();
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc4_ = param1[_loc5_];
            if(!_loc2_[_loc4_])
            {
               _loc7_ = new Object();
               _loc7_.id = _loc4_;
               _loc7_.count = 0;
               _loc3_.push(_loc7_);
               _loc2_[_loc4_] = true;
            }
            _loc5_++;
         }
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc8_ = 0;
            while(_loc8_ < param1.length)
            {
               if(param1[_loc8_] == _loc3_[_loc6_].id)
               {
                  ++_loc3_[_loc6_].count;
               }
               _loc8_++;
            }
            _loc6_++;
         }
         return _loc3_;
      }
      
      private function closeBuySellQuantity(param1:MouseEvent = null) : void
      {
         this.selectedItemPrice = 0;
         this.selectedItemTotalPrice = 0;
         this.selectedItemAmount = 1;
         this["quantityMc"].gotoAndStop(Timeline.IDLE);
      }
      
      private function showBuySellQuantity(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         if(_loc2_.itemdata == null)
         {
            Central.main.showInfo(Central.main.langLib.get(1038));
            return;
         }
         this.selectedItem = null;
         this.selectedItem = _loc2_.itemdata;
         if(this.LimitedItemArr.indexOf(this.selectedItem.id) >= 0)
         {
            Central.main.showOk(String(Central.main.langLib.get(1605)[0]),new Function());
            return;
         }
         if(this.curActionType == this.ACTION_TYPE_SELL)
         {
            this.sellInv = 0;
            this.sellInv = _loc2_.count;
         }
         if(this.curActionType == this.ACTION_TYPE_BUY)
         {
            if(this.selectedItem.crystal > 0)
            {
               if(this.saleItemArr.indexOf(this.selectedItem.id) >= 0)
               {
                  if(Account.getAccountBalance() < this.selectedItem.saleCrystal)
                  {
                     Central.main.showInfo(Central.main.langLib.get(53));
                     return;
                  }
               }
               else if(Account.getAccountBalance() < this.selectedItem.crystal)
               {
                  Central.main.showInfo(Central.main.langLib.get(53));
                  return;
               }
            }
            else if(!Central.main.getMainChar().hasEnoughGold(this.selectedItem.gold))
            {
               Central.main.showInfo(Central.main.langLib.get(52));
               return;
            }
            if(this.curItemType == this.BTN_ITEM)
            {
               if(Central.main.getMainChar().calcInventoryUsage() >= Data.INV_SPACE_FREE && Account.getAccountType() == Account.FREE)
               {
                  Central.main.showUpgradeAccount(String(String(Central.main.langLib.get(54)).replace("[valInvSpaceFree]",Data.INV_SPACE_FREE.toString())).replace("[valInvSpacePrenium]",Data.INV_SPACE_PREMIUM.toString()),"Shop");
                  return;
               }
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().calcInventoryUsage() >= Data.INV_SPACE_PREMIUM)
                  {
                     Central.main.showInfo(String(Central.main.langLib.get(51)).replace("[valInvSpacePrenium2]",Data.INV_SPACE_PREMIUM.toString()));
                     return;
                  }
               }
            }
            if(this.curItemType == this.BTN_MATERIAL)
            {
               if(Central.main.getMainChar().calcMaterialInventoryUsage() >= Data.INV_SPACE_MATERIAL_FREE && Account.getAccountType() == Account.FREE)
               {
                  Central.main.showUpgradeAccount(String(String(Central.main.langLib.get(1775)[0]).replace("[valInvSpaceFree]",Data.INV_SPACE_FREE.toString())).replace("[valInvSpacePrenium]",Data.INV_SPACE_PREMIUM.toString()),"Shop");
                  return;
               }
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().calcMaterialInventoryUsage() >= Data.INV_SPACE_MATERIAL_PREMIUM)
                  {
                     Central.main.showInfo(String(Central.main.langLib.getget(1775)[1]).replace("[valInvSpacePrenium2]",Data.INV_SPACE_PREMIUM.toString()));
                     return;
                  }
               }
            }
            if(this.curItemType == this.BTN_ESSENCE)
            {
               if(Central.main.getMainChar().calcEssenceInventoryUsage() >= Data.INV_SPACE_ESSENCE)
               {
                  Central.main.showInfo(String(Central.main.langLib.get(1680)).replace("[valInvSpacePrenium2]",Data.INV_SPACE_ESSENCE.toString()));
                  return;
               }
            }
            if(this.curItemType == this.BTN_CLOTHING)
            {
               if(Central.main.getMainChar().getBodySet() == this.selectedItem.id)
               {
                  Central.main.showInfo(Central.main.langLib.get(50));
                  return;
               }
               if(Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,this.selectedItem.id))
               {
                  Central.main.showInfo(String(Central.main.langLib.get(49)).replace("[valSelectedItemName]",this.selectedItem.name));
                  return;
               }
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 >= Data.INV_SPACE_BODYSET)
               {
                  Central.main.showOk(Central.main.langLib.get(1575)[4],new Function());
                  return;
               }
            }
            if(this.curItemType == this.BTN_WEAPON)
            {
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
               {
                  Central.main.showOk(Central.main.langLib.get(1575)[3],new Function());
                  return;
               }
            }
            if(this.curItemType == this.BTN_BACKITEM)
            {
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 >= Data.INV_SPACE_BACKITEM)
                  {
                     Central.main.showOk(Central.main.langLib.get(1575)[5],new Function());
                     return;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length >= Data.INV_SPACE_BACKITEM)
               {
                  Central.main.showOk(Central.main.langLib.get(1575)[5],new Function());
                  return;
               }
            }
            if(this.curItemType == this.BTN_PACKAGE)
            {
               if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,this.selectedItem.backitemId)) || Central.main.getMainChar().getBackItem() == this.selectedItem.backitemId)
               {
                  Central.main.showInfo(String(Central.main.langLib.get(49)).replace("[valSelectedItemName]",String(this.selectedItem.name)));
                  return;
               }
            }
            if(Account.getAccountType() == Account.FREE)
            {
               if(this.selectedItem.premium)
               {
                  Central.main.showUpgradeAccount(Central.main.langLib.get(1447),"Shop");
                  return;
               }
            }
         }
         this["quantityMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function clearBuySellQuantity() : void
      {
         var _loc1_:MovieClip = this["quantityMc"];
         this.selectedPriceType = this.PRICE_TYPE_TOKEN;
         _loc1_["displayTxt"].text = "";
         _loc1_["requireTxt"].text = "";
         _loc1_["quantityBox"].visible = false;
         _loc1_["quantityBox"]["lblQuantity"].text = Central.main.langLib.titleTxt(TitleData.QUANTITY) + ":";
         _loc1_["quantityBox"]["quantityTxt"].text = 1;
         _loc1_["quantityBox"]["btnMin"].removeEventListener(MouseEvent.CLICK,this.onMinBtn);
         _loc1_["quantityBox"]["btnSub"].removeEventListener(MouseEvent.CLICK,this.onSubBtn);
         _loc1_["quantityBox"]["btnAdd"].removeEventListener(MouseEvent.CLICK,this.onAddBtn);
         _loc1_["quantityBox"]["btnMax"].removeEventListener(MouseEvent.CLICK,this.onMaxBtn);
         _loc1_["tokenMc"].visible = false;
         _loc1_["tokenMc"]["txt_token"].text = "";
         _loc1_["goldMc"].visible = false;
         _loc1_["goldMc"]["txt_gold"].text = "";
         _loc1_["emblemMc"].gotoAndStop(Timeline.IDLE);
         _loc1_["newMc"].visible = false;
         _loc1_["lvTxt"].text = "";
         GF.removeAllChild(_loc1_["iconMc"]["iconHolder"]);
         _loc1_["tokenBtn"].visible = false;
         _loc1_["tokenBtn"].removeEventListener(MouseEvent.CLICK,this.buyItem);
         _loc1_["buyBtn"].visible = false;
         _loc1_["buyBtn"].removeEventListener(MouseEvent.CLICK,this.buyItem);
         _loc1_["sellBtn"].visible = false;
         _loc1_["sellBtn"].removeEventListener(MouseEvent.CLICK,this.sellItem);
         Central.main.hideDynamicTooltip(_loc1_["clickMask"]);
      }
      
      public function onShowBuySellQuantity(param1:MovieClip) : void
      {
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         param1.stop();
         if(!param1["noBtn"].hasEventListener(MouseEvent.CLICK))
         {
            param1["noBtn"].addEventListener(MouseEvent.CLICK,this.closeBuySellQuantity);
         }
         this.clearBuySellQuantity();
         var _loc2_:String = "";
         var _loc3_:String = "";
         _loc4_ = new LoadingMc();
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               param1["sellBtn"].visible = false;
               if(this.selectedItem.crystal > 0)
               {
                  if(this.saleItemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     this.selectedItemPrice = int(this.selectedItem.saleCrystal);
                  }
                  else
                  {
                     this.selectedItemPrice = int(this.selectedItem.crystal);
                  }
                  param1["tokenBtn"].visible = true;
                  param1["buyBtn"].visible = false;
                  Central.main.initButton(param1["tokenBtn"],this.buyItem,ButtonData.GETNOW);
               }
               else
               {
                  this.selectedItemPrice = int(this.selectedItem.gold);
                  param1["tokenBtn"].visible = false;
                  param1["buyBtn"].visible = true;
                  Central.main.initButton(param1["buyBtn"],this.buyItem,ButtonData.BUYIN);
               }
               _loc2_ = String(Central.main.langLib.get(1081)).replace("[valname]",String(this.selectedItem.name));
               param1["requireTxt"].text = Central.main.langLib.titleTxt(TitleData.REQUIRE) + ":";
               break;
            case this.ACTION_TYPE_SELL:
               param1["tokenBtn"].visible = false;
               param1["buyBtn"].visible = false;
               if(this.selectedItem.crystal > 0)
               {
                  _loc5_ = Math.round(this.selectedItem.crystal * 20 / 2);
               }
               else
               {
                  _loc5_ = Math.round(this.selectedItem.gold / 2);
               }
               if(_loc5_ < 0)
               {
                  _loc5_ = 0;
               }
               this.selectedItemPrice = _loc5_;
               param1["sellBtn"].visible = true;
               Central.main.initButton(param1["sellBtn"],this.sellItem,ButtonData.SELLOUT);
               _loc2_ = String(Central.main.langLib.get(1082)).replace("[valname]",String(this.selectedItem.name));
               param1["requireTxt"].text = Central.main.langLib.get(1083);
         }
         param1["displayTxt"].text = _loc2_;
         param1["lvTxt"].text = String(this.selectedItem.level);
         switch(this.curItemType)
         {
            case this.BTN_PACKAGE:
               _loc4_ = new MovieClip();
               if(this.CHAR_GENDER == 0)
               {
                  _loc4_ = Central.main.getLib(this.selectedItem.swfName_boy);
               }
               else
               {
                  _loc4_ = Central.main.getLib(this.selectedItem.swfName_girl);
               }
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = "<b>" + String(this.selectedItem.tooltip) + "</b>";
               break;
            case this.BTN_WEAPON:
               Item.getWeaponIcon(String(this.selectedItem.id),_loc4_);
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(this.selectedItem.id));
               break;
            case this.BTN_CLOTHING:
               param1["iconMc"]["iconHolder"].addChild(Central.main.asset.getClothingIcon(String(this.selectedItem.id)));
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(this.selectedItem.id));
               break;
            case this.BTN_BACKITEM:
               Item.getBackItemIcon(String(this.selectedItem.id),_loc4_);
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String(this.selectedItem.id));
               break;
            case this.BTN_ITEM:
               Item.getItemIcon(String(this.selectedItem.id),_loc4_);
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  _loc6_ = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     _loc6_ = this.MAX_ITEM_BUY;
                  }
                  param1["quantityBox"]["quantityTxt"].text = _loc6_;
               }
               break;
            case this.BTN_ESSENCE:
               Item.getEssenceIcon(String(this.selectedItem.id),_loc4_);
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  _loc7_ = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     _loc7_ = this.MAX_ITEM_BUY;
                  }
                  param1["quantityBox"]["quantityTxt"].text = _loc7_;
               }
               break;
            case this.BTN_MATERIAL:
               Item.getMaterialIcon(String(this.selectedItem.id),_loc4_);
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  _loc8_ = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     _loc8_ = this.MAX_ITEM_BUY;
                  }
                  param1["quantityBox"]["quantityTxt"].text = _loc8_;
               }
               break;
            case this.BTN_ACCESSORY:
               Item.getAccessoryIcon(String(this.selectedItem.id),_loc4_);
               param1["iconMc"]["iconHolder"].addChild(_loc4_);
               _loc3_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  _loc9_ = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     _loc9_ = this.MAX_ITEM_BUY;
                  }
                  param1["quantityBox"]["quantityTxt"].text = _loc9_;
               }
         }
         if(this.selectedItem.premium)
         {
            param1["emblemMc"].gotoAndStop(Timeline.SHOW);
         }
         if(this.NewItemArr.indexOf(this.selectedItem.id) >= 0)
         {
            param1["newMc"].visible = true;
         }
         if(this.eventItemArr.indexOf(this.selectedItem.id) >= 0)
         {
         }
         Central.main.showDynamicTooltip(param1["clickMask"],String("<font size=\'16\'>" + _loc3_ + "</font>"));
         this.updatePrice();
      }
      
      private function updatePrice() : void
      {
         var _loc1_:MovieClip = this["quantityMc"];
         this.selectedItemAmount = int(_loc1_["quantityBox"]["quantityTxt"].text);
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.selectedItem.crystal > 0)
               {
                  this.selectedItemTotalPrice = this.selectedItemPrice * this.selectedItemAmount;
                  _loc1_["tokenMc"].visible = true;
                  _loc1_["goldMc"].visible = false;
                  _loc1_["tokenMc"]["txt_token"].text = String(this.selectedItemTotalPrice);
                  _loc1_["goldMc"]["txt_gold"].text = "";
                  this.selectedPriceType = this.PRICE_TYPE_TOKEN;
               }
               else
               {
                  this.selectedItemTotalPrice = this.selectedItemPrice * this.selectedItemAmount;
                  _loc1_["tokenMc"].visible = false;
                  _loc1_["goldMc"].visible = true;
                  _loc1_["tokenMc"]["txt_token"].text = "";
                  _loc1_["goldMc"]["txt_gold"].text = String(this.selectedItemTotalPrice);
                  this.selectedPriceType = this.PRICE_TYPE_GOLD;
               }
               if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ESSENCE)
               {
                  _loc1_["quantityBox"].visible = true;
                  if(!_loc1_["quantityBox"]["btnMin"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnMin"],this.onMinBtn,null);
                  }
                  if(!_loc1_["quantityBox"]["btnSub"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnSub"],this.onSubBtn,null);
                  }
                  if(!_loc1_["quantityBox"]["btnAdd"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnAdd"],this.onAddBtn,null);
                  }
                  if(!_loc1_["quantityBox"]["btnMax"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnMax"],this.onMaxBtn,null);
                  }
               }
               break;
            case this.ACTION_TYPE_SELL:
               this.selectedItemTotalPrice = this.selectedItemPrice * this.selectedItemAmount;
               _loc1_["tokenMc"].visible = false;
               _loc1_["goldMc"].visible = true;
               _loc1_["tokenMc"]["txt_token"].text = "";
               _loc1_["goldMc"]["txt_gold"].text = String(this.selectedItemTotalPrice);
               if(this.curItemType == this.BTN_WEAPON || this.curItemType == this.BTN_BACKITEM || this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ESSENCE || this.curItemType == this.BTN_ACCESSORY)
               {
                  _loc1_["quantityBox"].visible = true;
                  if(!_loc1_["quantityBox"]["btnMin"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnMin"],this.onMinBtn,null);
                  }
                  if(!_loc1_["quantityBox"]["btnSub"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnSub"],this.onSubBtn,null);
                  }
                  if(!_loc1_["quantityBox"]["btnAdd"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnAdd"],this.onAddBtn,null);
                  }
                  if(!_loc1_["quantityBox"]["btnMax"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(_loc1_["quantityBox"]["btnMax"],this.onMaxBtn,null);
                  }
               }
         }
      }
      
      private function onMinBtn(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         _loc2_.parent["quantityTxt"].text = 1;
         this.updatePrice();
      }
      
      private function onSubBtn(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         if(_loc2_.parent["quantityTxt"].text > 1)
         {
            _loc2_.parent["quantityTxt"].text = int(_loc2_.parent["quantityTxt"].text) - 1;
         }
         this.updatePrice();
      }
      
      private function onAddBtn(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc8_:int = 0;
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         var _loc4_:int = int(Central.main.account.getAccountBalance());
         var _loc5_:int = int(Central.main.getMainChar().getGold());
         var _loc6_:int = 0;
         var _loc7_:int = int(Central.main.getMainChar().calcInventoryUsage());
         if(this.curItemType == this.BTN_ITEM)
         {
            _loc7_ = int(Central.main.getMainChar().calcInventoryUsage());
            if(Account.getAccountType() == Account.PREMIUM)
            {
               _loc8_ = int(Data.INV_SPACE_PREMIUM);
            }
            else
            {
               _loc8_ = int(Data.INV_SPACE_FREE);
            }
         }
         else if(this.curItemType == this.BTN_ESSENCE)
         {
            _loc7_ = int(Central.main.getMainChar().calcEssenceInventoryUsage());
            _loc8_ = int(Data.INV_SPACE_ESSENCE);
         }
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.selectedPriceType == this.PRICE_TYPE_TOKEN)
               {
                  _loc6_ = _loc4_;
               }
               else
               {
                  _loc6_ = _loc5_;
               }
               if((int(_loc2_.parent["quantityTxt"].text) + 1) * this.selectedItemPrice <= _loc6_)
               {
                  if(int(_loc2_.parent["quantityTxt"].text) + 1 > this.MAX_ITEM_BUY)
                  {
                     _loc3_ = this.MAX_ITEM_BUY;
                     if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_ESSENCE)
                     {
                        if(int(_loc2_.parent["quantityTxt"].text) + 1 + _loc7_ > _loc8_)
                        {
                           _loc3_ = _loc8_ - _loc7_;
                        }
                     }
                     _loc2_.parent["quantityTxt"].text = _loc3_;
                  }
                  else
                  {
                     _loc3_ = int(_loc2_.parent["quantityTxt"].text) + 1;
                     if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_ESSENCE)
                     {
                        if(int(_loc2_.parent["quantityTxt"].text) + 1 + _loc7_ > _loc8_)
                        {
                           _loc3_ = _loc8_ - _loc7_;
                        }
                     }
                     _loc2_.parent["quantityTxt"].text = _loc3_;
                  }
               }
               break;
            case this.ACTION_TYPE_SELL:
               _loc3_ = this.sellInv;
               if(_loc3_ > this.MAX_ITEM_BUY)
               {
                  _loc3_ = this.MAX_ITEM_BUY;
               }
               if(int(_loc2_.parent["quantityTxt"].text) + 1 <= _loc3_)
               {
                  _loc2_.parent["quantityTxt"].text = int(_loc2_.parent["quantityTxt"].text) + 1;
               }
         }
         this.updatePrice();
      }
      
      private function onMaxBtn(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc7_:int = 0;
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         var _loc4_:int = int(Central.main.account.getAccountBalance());
         var _loc5_:int = int(Central.main.getMainChar().getGold());
         var _loc6_:int = int(Central.main.getMainChar().calcInventoryUsage());
         if(this.curItemType == this.BTN_ITEM)
         {
            _loc6_ = int(Central.main.getMainChar().calcInventoryUsage());
            if(Account.getAccountType() == Account.PREMIUM)
            {
               _loc7_ = int(Data.INV_SPACE_PREMIUM);
            }
            else
            {
               _loc7_ = int(Data.INV_SPACE_FREE);
            }
         }
         else if(this.curItemType == this.BTN_ESSENCE)
         {
            _loc6_ = int(Central.main.getMainChar().calcEssenceInventoryUsage());
            _loc7_ = int(Data.INV_SPACE_ESSENCE);
         }
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.selectedPriceType == this.PRICE_TYPE_TOKEN)
               {
                  _loc3_ = Math.floor(_loc4_ / this.selectedItemPrice);
               }
               else
               {
                  _loc3_ = Math.floor(_loc5_ / this.selectedItemPrice);
               }
               if(_loc3_ > this.MAX_ITEM_BUY)
               {
                  _loc3_ = this.MAX_ITEM_BUY;
               }
               if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_ESSENCE)
               {
                  if(_loc3_ + _loc6_ > _loc7_)
                  {
                     _loc3_ = _loc7_ - _loc6_;
                  }
               }
               _loc2_.parent["quantityTxt"].text = _loc3_;
               break;
            case this.ACTION_TYPE_SELL:
               _loc3_ = this.sellInv;
               if(_loc3_ > this.MAX_ITEM_BUY)
               {
                  _loc3_ = this.MAX_ITEM_BUY;
               }
               _loc2_.parent["quantityTxt"].text = _loc3_;
         }
         this.updatePrice();
      }
      
      public function buyItem(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.buyItem",[Account.getAccountSessionKey(),String(this.selectedItem.id),this.selectedItemAmount],this.buyItemResponse);
      }
      
      private function buyItemResponse(param1:Object) : void
      {
         var i:int = 0;
         var trackType:String = null;
         var trackItemId:String = null;
         var buyPrice:int = 0;
         var tempArr:Array = null;
         var response:Object = param1;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            this.confirmBought = true;
            this.connectingAmf = false;
            switch(this.curItemType)
            {
               case this.BTN_PACKAGE:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String(this.selectedItem.weaponId));
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String(this.selectedItem.backitemId));
                  switch(this.CHAR_GENDER)
                  {
                     case 0:
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,String(this.selectedItem.cloId_boy));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,String(this.selectedItem.hairId_boy));
                        break;
                     case 1:
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,String(this.selectedItem.cloId_girl));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,String(this.selectedItem.hairId_girl));
                  }
                  break;
               case this.BTN_WEAPON:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String(this.selectedItem.id));
                  Central.main.achievement.updateCharStat(Central.main.achievementData.WEAPON_BOUGHT);
                  Central.sns.publishFeed(SNSData.FEED_WEAPON,this.selectedItem.name);
                  trackType = Central.main.tracking.SALE_WEAPON;
                  trackItemId = String(this.selectedItem.id).replace("wpn","");
                  break;
               case this.BTN_CLOTHING:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,String(this.selectedItem.id));
                  Central.main.achievement.updateCharStat(Central.main.achievementData.CLOTHING_BOUGHT);
                  Central.sns.publishFeed(SNSData.FEED_CLOTH_SET,this.selectedItem.name);
                  trackType = Central.main.tracking.SALE_CLOTHING;
                  trackItemId = String(this.selectedItem.id).replace("set","");
                  break;
               case this.BTN_BACKITEM:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String(this.selectedItem.id));
                  trackType = Central.main.tracking.SALE_BACK_ITEM;
                  trackItemId = String(this.selectedItem.id).replace("back","");
                  break;
               case this.BTN_ITEM:
                  i = 0;
                  while(i < this.selectedItemAmount)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String(this.selectedItem.id));
                     i++;
                  }
                  if(Data.NEW_CONSUMABLE_ARR.indexOf(this.selectedItem.id) >= 0)
                  {
                     if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                     {
                        Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.TRACK_NEW_CONSUMABLE_PREMIUM);
                     }
                     else
                     {
                        Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.TRACK_NEW_CONSUMABLE_FREE);
                     }
                  }
                  trackType = Central.main.tracking.SALE_CONSUMABLE;
                  trackItemId = String(this.selectedItem.id).replace("item","");
                  break;
               case this.BTN_ESSENCE:
                  i = 0;
                  while(i < this.selectedItemAmount)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(this.selectedItem.id));
                     i++;
                  }
                  if(Data.NEW_CONSUMABLE_ARR.indexOf(this.selectedItem.id) >= 0)
                  {
                     if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                     {
                        Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.TRACK_NEW_CONSUMABLE_PREMIUM);
                     }
                     else
                     {
                        Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.TRACK_NEW_CONSUMABLE_FREE);
                     }
                  }
                  break;
               case this.BTN_MATERIAL:
                  i = 0;
                  while(i < this.selectedItemAmount)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_MATERIAL,String(this.selectedItem.id));
                     i++;
                  }
                  if(Data.NEW_CONSUMABLE_ARR.indexOf(this.selectedItem.id) >= 0)
                  {
                     if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                     {
                        Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.TRACK_NEW_CONSUMABLE_PREMIUM);
                     }
                     else
                     {
                        Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.TRACK_NEW_CONSUMABLE_FREE);
                     }
                  }
                  break;
               case this.BTN_ACCESSORY:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ACCESSORY,String(this.selectedItem.id));
                  trackItemId = String(this.selectedItem.id).replace("acsy","");
            }
            Central.main.showInfo(Central.main.langLib.get(55) + " " + this.selectedItem.name);
            Central.main.getMainChar().customizeCharacter();
            Out.debug(this,"buyItemResponse :: trackType >> " + trackType);
            if(this.selectedPriceType == this.PRICE_TYPE_TOKEN)
            {
               if(this.saleItemArr.indexOf(this.selectedItem.id) >= 0)
               {
                  buyPrice = this.selectedItem.saleCrystal * this.selectedItemAmount;
               }
               else
               {
                  buyPrice = this.selectedItem.crystal * this.selectedItemAmount;
               }
               Account.balance = Account.getAccountBalance() - buyPrice;
               Central.main.extraData.totalToken -= buyPrice;
               Out.debug(this,"buyItemResponse :: buyPrice >> " + buyPrice);
               if(buyPrice > 0)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,trackType,"",buyPrice);
               }
            }
            else
            {
               buyPrice = this.selectedItem.gold * this.selectedItemAmount;
               Central.main.getMainChar().updateGold(0 - buyPrice);
               if(buyPrice > 0)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE_GOLD,this.selectedItem.id,Central.main.tracking.TRACK_ITEMS,"",buyPrice);
               }
            }
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               if(response.expiry_data)
               {
                  tempArr = Central.main.getMainChar().getData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR);
                  tempArr.push(response.expiry_data);
                  Central.main.getMainChar().updateData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR,tempArr);
                  try
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,"Expiry Item","",buyPrice);
                  }
                  catch(err:Error)
                  {
                     Out.error("Main","TRACK_EXPIRY_ITEM >> " + err.message);
                  }
               }
            }
            this.closeBuySellQuantity();
            if(this.selectedItem.expiry_group_id != null && this.selectedItem.expiry_group_id != 0)
            {
               this.closeBuyExpiryItem();
            }
            this.updateGoldDisplay();
            this.updateItemList();
         }
      }
      
      private function sellItem(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.updateSequence();
         Central.main.amfClient.service("CharacterDAO.sellItem",[Account.getAccountSessionKey(),String(this.selectedItem.id),_loc2_,this.selectedItemAmount],this.sellItemResponse);
      }
      
      private function sellItemResponse(param1:Object) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            _loc5_ = "";
            _loc6_ = [];
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               _loc9_ = Central.main.getMainChar().getData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR);
            }
            switch(this.curItemType)
            {
               case this.BTN_WEAPON:
                  _loc5_ = "wpn_" + String(this.selectedItem.id).substr(3);
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     _loc2_ = 0;
                     while(_loc2_ < this.selectedItemAmount)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_WEAPON,this.selectedItem.id);
                        _loc2_++;
                     }
                     break;
                  }
                  Out.error(this,"sell item :: weapon not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_CLOTHING:
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_BODY_SET,this.selectedItem.id);
                     break;
                  }
                  Out.error(this,"sell item :: body set not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_BACKITEM:
                  _loc5_ = "back_" + String(this.selectedItem.id).substr(4);
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     _loc2_ = 0;
                     while(_loc2_ < this.selectedItemAmount)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_BACK_ITEM,this.selectedItem.id);
                        _loc2_++;
                     }
                     break;
                  }
                  Out.error(this,"sell item :: backitem not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_ITEM:
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     _loc2_ = 0;
                     while(_loc2_ < this.selectedItemAmount)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ITEM,this.selectedItem.id);
                        _loc2_++;
                     }
                     break;
                  }
                  Out.error(this,"sell item :: consumable not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_ESSENCE:
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     _loc2_ = 0;
                     while(_loc2_ < this.selectedItemAmount)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,this.selectedItem.id);
                        _loc2_++;
                     }
                     break;
                  }
                  Out.error(this,"sell item :: consumable not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_MATERIAL:
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     _loc2_ = 0;
                     while(_loc2_ < this.selectedItemAmount)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_MATERIAL,this.selectedItem.id);
                        _loc2_++;
                     }
                     break;
                  }
                  Out.error(this,"sell item :: consumable not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_ACCESSORY:
                  _loc5_ = "acsy_" + String(this.selectedItem.id).substr(4);
                  _loc4_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY);
                  if(_loc4_.indexOf(this.selectedItem.id) >= 0)
                  {
                     _loc2_ = 0;
                     while(_loc2_ < this.selectedItemAmount)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ACCESSORY,this.selectedItem.id);
                        _loc2_++;
                     }
                     break;
                  }
                  Out.error(this,"sell item :: accessory not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
            }
            Central.main.showInfo(Central.main.langLib.get(46) + " " + this.selectedItem.name);
            Central.main.getMainChar().customizeCharacter();
            if(this.selectedItem.crystal > 0)
            {
               _loc7_ = Math.round(this.selectedItem.crystal * 20 / 2);
            }
            else
            {
               _loc7_ = Math.round(this.selectedItem.gold / 2);
            }
            if(_loc7_ < 0)
            {
               _loc7_ = 0;
            }
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               if(this.selectedItem.expiry_hour != null && this.selectedItem.expiry_hour > 0)
               {
                  _loc2_ = 0;
                  while(_loc2_ < this.selectedItemAmount)
                  {
                     _loc3_ = 0;
                     while(_loc3_ < _loc9_.length)
                     {
                        if(String(_loc9_[_loc3_]).indexOf(_loc5_) >= 0)
                        {
                           _loc9_.splice(_loc3_,1);
                           break;
                        }
                        _loc3_++;
                     }
                     _loc2_++;
                  }
                  Central.main.getMainChar().updateData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR,_loc9_);
               }
            }
            _loc8_ = _loc7_ * this.selectedItemAmount;
            Central.main.getMainChar().updateGold(_loc8_);
            this.updateGoldDisplay();
            this.updateItemList();
            this.closeBuySellQuantity();
         }
      }
      
      private function updateInvBar(param1:MovieClip, param2:String, param3:int) : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc4_:int = param3;
         var _loc5_:int = 200;
         param1["invBarMc"]["invMax"].text = "";
         param1["invBarMc"]["timebarMC"].visible = false;
         param1["invBarMc"]["timebarMC2"].visible = false;
         param1["invBarMc"]["timebarMC3"].visible = false;
         param1["invBarMc"]["invTitle"].text = Central.main.langLib.get(1576) + ":";
         param1["invBarMc"]["gearIcon"].gotoAndStop(param2);
         switch(param2)
         {
            case this.BTN_WEAPON:
               _loc4_ += 1;
               _loc5_ = int(Data.INV_SPACE_WEAPON);
               _loc6_ = int(_loc5_ / 3);
               _loc7_ = _loc5_ - _loc6_;
               break;
            case this.BTN_CLOTHING:
               _loc4_ += 1;
               _loc5_ = int(Data.INV_SPACE_BODYSET);
               _loc6_ = int(_loc5_ / 3);
               _loc7_ = _loc5_ - _loc6_;
               break;
            case this.BTN_BACKITEM:
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  _loc4_ += 1;
               }
               _loc5_ = int(Data.INV_SPACE_BACKITEM);
               _loc6_ = int(_loc5_ / 3);
               _loc7_ = _loc5_ - _loc6_;
               break;
            case this.BTN_ITEM:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  _loc5_ = int(Data.INV_SPACE_PREMIUM);
                  _loc6_ = int(_loc5_ / 3);
                  _loc7_ = _loc5_ - _loc6_;
               }
               else
               {
                  _loc5_ = int(Data.INV_SPACE_FREE);
                  _loc6_ = int(_loc5_ / 3);
                  _loc7_ = _loc5_ - _loc6_;
               }
               break;
            case this.BTN_ESSENCE:
               _loc5_ = int(Data.INV_SPACE_ESSENCE);
               _loc6_ = int(_loc5_ / 3);
               _loc7_ = _loc5_ - _loc6_;
               break;
            case this.BTN_MATERIAL:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  _loc5_ = int(Data.INV_SPACE_MATERIAL_PREMIUM);
                  _loc6_ = int(_loc5_ / 3);
                  _loc7_ = _loc5_ - _loc6_;
               }
               else
               {
                  _loc5_ = int(Data.INV_SPACE_MATERIAL_FREE);
                  _loc6_ = int(_loc5_ / 3);
                  _loc7_ = _loc5_ - _loc6_;
               }
               break;
            case this.BTN_ACCESSORY:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  _loc5_ = int(Data.INV_SPACE_ACCESSORY);
                  _loc6_ = int(_loc5_ / 3);
                  _loc7_ = _loc5_ - _loc6_;
               }
               else
               {
                  _loc5_ = int(Data.INV_SPACE_ACCESSORY);
                  _loc6_ = int(_loc5_ / 3);
                  _loc7_ = _loc5_ - _loc6_;
               }
         }
         param1["invBarMc"]["invTxt"].text = _loc4_ + "/" + _loc5_;
         if(_loc4_ <= _loc6_)
         {
            param1["invBarMc"]["timebarMC"].visible = true;
            param1["invBarMc"]["timebarMC"].scaleX = _loc4_ / _loc5_;
         }
         else if(_loc4_ <= _loc7_)
         {
            param1["invBarMc"]["timebarMC2"].visible = true;
            param1["invBarMc"]["timebarMC2"].scaleX = _loc4_ / _loc5_;
         }
         else
         {
            param1["invBarMc"]["timebarMC3"].visible = true;
            param1["invBarMc"]["timebarMC3"].scaleX = _loc4_ / _loc5_;
         }
         if(_loc4_ >= _loc5_)
         {
            param1["invBarMc"]["invMax"].text = Central.main.langLib.get(1577);
         }
      }
      
      private function closeBuyExpiryItem(param1:MouseEvent = null) : void
      {
         this.selectedItemPrice = 0;
         this.selectedItemTotalPrice = 0;
         this.selectedItemAmount = 1;
         this["expiry_quantityMc"].gotoAndStop(Timeline.IDLE);
      }
      
      private function showBuyExpiryItem(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         if(_loc2_.itemdata == null)
         {
            Central.main.showInfo(Central.main.langLib.get(1038));
            return;
         }
         this.selectedExpiryItem = null;
         this.selectedExpiryItem = _loc2_.itemdata;
         if(this.LimitedItemArr.indexOf(this.selectedExpiryItem.id) >= 0)
         {
            Central.main.showOk(String(Central.main.langLib.get(1605)[0]),new Function());
            return;
         }
         if(this.curActionType == this.ACTION_TYPE_BUY)
         {
            if(this.curItemType == this.BTN_WEAPON)
            {
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
               {
                  Central.main.showOk(Central.main.langLib.get(1575)[3],new Function());
                  return;
               }
            }
            if(this.curItemType == this.BTN_BACKITEM)
            {
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 >= Data.INV_SPACE_BACKITEM)
                  {
                     Central.main.showOk(Central.main.langLib.get(1575)[5],new Function());
                     return;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length >= Data.INV_SPACE_BACKITEM)
               {
                  Central.main.showOk(Central.main.langLib.get(1575)[5],new Function());
                  return;
               }
            }
            if(Account.getAccountType() == Account.FREE)
            {
               if(this.selectedExpiryItem.premium)
               {
                  Central.main.showUpgradeAccount(Central.main.langLib.get(1447),"Shop");
                  return;
               }
            }
         }
         this["expiry_quantityMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function clearBuyExpiryItem() : void
      {
         var _loc1_:MovieClip = this["expiry_quantityMc"];
         var _loc2_:int = 0;
         this.selectedPriceType = this.PRICE_TYPE_TOKEN;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc1_["Icon" + _loc2_]["dayTxt"].text = "";
            _loc1_["Icon" + _loc2_]["emblemMc"].gotoAndStop(Timeline.IDLE);
            _loc1_["Icon" + _loc2_]["lvTxt"].text = "";
            _loc1_["Icon" + _loc2_]["lockMC"].visible = false;
            GF.removeAllChild(_loc1_["Icon" + _loc2_]["rewardIcon"]["iconHolder"]);
            GF.removeAllChild(_loc1_["Icon" + _loc2_]["skillIcon"]["iconHolder"]);
            _loc2_++;
         }
      }
      
      public function onShowBuyExpiryItem(param1:MovieClip) : void
      {
         var _loc5_:Object = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:int = 0;
         Out.debug(this,"onShowBuyExpiryItem");
         param1.stop();
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         var _loc6_:Array = [];
         var _loc7_:Array = [];
         if(!param1["noBtn"].hasEventListener(MouseEvent.CLICK))
         {
            param1["noBtn"].addEventListener(MouseEvent.CLICK,this.closeBuyExpiryItem);
         }
         this.clearBuyExpiryItem();
         _loc2_ = this.selectedExpiryItem.expiryItemArray;
         Out.debug(this,"onShowBuyExpiryItem :: selectedExpiryItem >> " + _loc2_.length);
         param1["displayTxt"].text = Central.main.langLib.get(1672)[4];
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc5_ = Central.main.toolkit.getDisplayData(String(_loc2_[_loc3_].id));
            Out.debug(this,"onShowBuyExpiryItem :: rewardIcon >> " + param1["Icon" + _loc3_]["rewardIcon"]);
            param1["Icon" + _loc3_]["rewardIcon"].visible = true;
            param1["Icon" + _loc3_]["skillIcon"].visible = false;
            param1["Icon" + _loc3_]["rewardIcon"]["iconHolder"].addChild(_loc5_.mc);
            Central.main.showDynamicTooltip(param1["Icon" + _loc3_],String("<font size=\'16\'>" + _loc5_.tooltip + "</font>"));
            param1["Icon" + _loc3_]["lvTxt"].text = String(_loc5_.itemData.level);
            switch(this.curItemType)
            {
               case this.BTN_WEAPON:
                  _loc6_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
                  _loc9_ = Central.main.getMainChar().getWeapon();
                  _loc8_ = _loc6_.toString();
                  _loc8_ = _loc8_ + ",";
                  _loc7_ = _loc8_.split(String(_loc5_.itemData.id) + ",");
                  if(_loc9_ == String(_loc5_.itemData.id))
                  {
                     _loc7_.push(_loc9_);
                  }
                  break;
               case this.BTN_BACKITEM:
                  _loc6_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
                  _loc9_ = Central.main.getMainChar().getBackItem();
                  _loc8_ = _loc6_.toString();
                  _loc8_ = _loc8_ + ",";
                  _loc7_ = _loc8_.split(String(_loc5_.itemData.id) + ",");
                  if(_loc9_ == String(_loc5_.itemData.id))
                  {
                     _loc7_.push(_loc9_);
                  }
            }
            if(int(_loc7_.length - 1) >= 1)
            {
               param1["Icon" + _loc3_]["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (_loc7_.length - 1);
            }
            if(_loc5_.itemData.premium)
            {
               param1["Icon" + _loc3_]["emblemMc"].gotoAndStop(Timeline.SHOW);
            }
            if(_loc5_.itemData.level > this.CHAR_LV)
            {
               param1["Icon" + _loc3_]["lockMC"].visible = true;
               Central.main.disableButton(param1["Icon" + _loc3_]["btn_pay"],this.showBuySellQuantity,String(_loc5_.itemData.crystal));
               param1["Icon" + _loc3_]["btn_pay"].filters = [this.dimFilter];
               param1["Icon" + _loc3_]["btn_pay"].itemdata = _loc2_[_loc3_];
            }
            else
            {
               param1["Icon" + _loc3_]["lockMC"].visible = false;
               Central.main.initButton(param1["Icon" + _loc3_]["btn_pay"],this.showBuySellQuantity,String(_loc5_.itemData.crystal));
               param1["Icon" + _loc3_]["btn_pay"].filters = null;
               param1["Icon" + _loc3_]["btn_pay"].itemdata = _loc2_[_loc3_];
            }
            if(_loc5_.itemData.expiry_hour > 0)
            {
               _loc10_ = _loc5_.itemData.expiry_hour / 24;
               param1["Icon" + _loc3_]["dayTxt"].text = _loc10_ + Central.main.langLib.get(1672)[5];
            }
            else
            {
               param1["Icon" + _loc3_]["dayTxt"].text = Central.main.langLib.get(1672)[6];
            }
            _loc3_++;
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame17() : *
      {
         this.onInit();
      }
      
      internal function frame18() : *
      {
         this.stop();
         this.onShow();
      }
   }
}

