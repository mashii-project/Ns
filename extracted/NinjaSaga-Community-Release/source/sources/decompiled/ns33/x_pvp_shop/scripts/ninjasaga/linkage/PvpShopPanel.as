package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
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
   public class PvpShopPanel extends PanelBase
   {
      
      public var getMoreBtn:MovieClip;
      
      public var convertBtn:MovieClip;
      
      public var goldTxt:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var quantityMc:MovieClip;
      
      public var shoppingMc:MovieClip;
      
      public var getMorePrestigeMc:MovieClip;
      
      public var packageHolder:MovieClip;
      
      public var tokenTxt:TextField;
      
      public var expiry_quantityMc:MovieClip;
      
      private var popupMc:MovieClip;
      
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
      
      private const BTN_CURRENCY:String = "btnCurrency";
      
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
      
      private const PRICE_TYPE_PVP:String = "pvp";
      
      private const PRICE_TYPE_PRESTIGE:String = "prestige";
      
      private var selectedPriceType:String = "token";
      
      private var sellInv:int = 0;
      
      private var totalPage:uint;
      
      private var curPage:uint = 1;
      
      private var MinLvShow:int = 0;
      
      private var MaxLvShow:int = 100;
      
      private var clothAmt:int = 1;
      
      private var OnlyExpiryShow:Boolean = false;
      
      private var mustShowItemID:Array = ["item1"];
      
      private var currencyShowItemID:Array = ["item824"];
      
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
      
      public function PvpShopPanel()
      {
         super();
         addFrameScript(0,this.frame1,16,this.frame17,17,this.frame18);
         this.tabEnabled = false;
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["prestigeTxt"],Central.main.extraData.pvp_record.pvp_currency,["titleTxt"],this.isZh ? "PvP 商店" : "PvP Shop",["char_lv"],"Lv. " + this.CHAR_LV];
         this.panelContent.arrB = [];
         this.panelContent.arrC = [["btnClose"],this.hide,true];
         this.panelContent.arrD = [];
         this.panelContent.arrE = [];
         this.panelContent.arrF = [];
         this.panelContent.arrG = [];
      }
      
      public function show(frame:String = null) : void
      {
         this._frame = frame;
         this.gotoAndPlay(Timeline.INIT);
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         Central.main.getMainChar().customizeCharacter();
         Central.main.updateMenu();
         Central.panel.getInstance().hide(this);
      }
      
      private function ScratchAddAmfGetResult(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            if(response.bango)
            {
               Central.main.loadPopupPanel("daily_login_4","ninjasaga.linkage.daily_login4");
            }
         }
      }
      
      private function showConvertGold(evt:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showPaymentGateway(evt:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showUpgradePage(evt:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1447),"Shop");
      }
      
      public function updateGoldDisplay() : void
      {
         this["prestigeTxt"].text = Central.main.extraData.pvp_record.pvp_currency;
      }
      
      public function onEmblemBtn(btn:MovieClip) : void
      {
         this.stop();
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            return;
         }
         if(!btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.addEventListener(MouseEvent.CLICK,this.showUpgradePage);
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
      
      private function onShow(mc:MovieClip) : void
      {
         this.mc = mc["shoppingMc"];
         this.stop();
         if(this.isShowDiscountAd)
         {
            this.showDiscountAd();
         }
         if(this.isShowPackageAd)
         {
            this.showPackageAd();
         }
         var shoppingMc:MovieClip = this["shoppingMc"];
         shoppingMc["warningTxt"].text = "";
         shoppingMc["titleTxt"].text = AppData.lang == AppData.ZH ? "PvP商店" : "PvP Shop";
         shoppingMc["char_lv"].text = "Lv. " + this.CHAR_LV;
         shoppingMc["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         shoppingMc["prestigeTxt"].text = Central.main.extraData.pvp_record.pvp_currency;
         Central.main.initButton(shoppingMc["clearBtn"],this.resetPreviewItem,ButtonData.CLEAR);
         this.updateCharSwf();
         this.initTab();
         this.updateItemList();
      }
      
      private function updateCharSwf() : void
      {
         var shoppingMc:MovieClip = this["shoppingMc"];
         GF.removeAllChild(shoppingMc["charMc"]);
         var char_swf:MovieClip = Central.main.getMainChar().getSwf();
         char_swf.scaleX *= this.CHARACTER_SCALE;
         char_swf.scaleY *= this.CHARACTER_SCALE;
         Central.main.getMainChar().customizeCharacter();
         shoppingMc["charMc"].addChild(char_swf);
         Central.main.getMainChar().playStand();
      }
      
      private function initTab() : void
      {
         var i:int = 0;
         var tabStr:String = null;
         var shoppingMc:MovieClip = this["shoppingMc"];
         this.menuTabArr = this.getTabList(shoppingMc);
         Central.main.shiftBtnPos(shoppingMc,this.menuTabArr,Central.main.SHIFT_X_RIGHT);
         shoppingMc["btnBuy"].visible = false;
         shoppingMc["btnSell"].visible = false;
         if(Central.main.Features.FEATURE_SHOPPACKAGE)
         {
            shoppingMc["btnBuy"].gotoAndStop("select");
            shoppingMc["btnSell"].gotoAndPlay("unselect");
            this.curActionType = this.ACTION_TYPE_BUY;
            this.curItemType = this.BTN_PACKAGE;
            this.curItemList = this.PackageObj;
            this.curPage = 1;
         }
         else
         {
            shoppingMc["btnBuy"].gotoAndStop("select");
            shoppingMc["btnSell"].gotoAndPlay("unselect");
            this.curActionType = this.ACTION_TYPE_BUY;
            this.curItemType = this.BTN_ACCESSORY;
            this.curItemList = Central.main.ACCESSORY_DATA;
            this.curPage = 1;
         }
         for(i = 0; i < this.menuTabArr.length; i++)
         {
            tabStr = "";
            Central.main.hideDynamicTooltip(shoppingMc[this.menuTabArr[i]]);
            switch(this.menuTabArr[i])
            {
               case this.BTN_PACKAGE:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.SPECIAL) + "</font>");
                  break;
               case this.BTN_WEAPON:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.WEAPON) + "</font>");
                  break;
               case this.BTN_CLOTHING:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + "</font>");
                  break;
               case this.BTN_BACKITEM:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + "</font>");
                  break;
               case this.BTN_ITEM:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ITEM) + "</font>");
                  break;
               case this.BTN_ESSENCE:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + "</font>");
                  break;
               case this.BTN_MATERIAL:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + "</font>");
                  break;
               case this.BTN_ACCESSORY:
                  tabStr = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ACCESSORY) + "</font>");
            }
            Central.main.showDynamicTooltip(shoppingMc[this.menuTabArr[i]],tabStr);
            if(this.menuTabArr[i] == this.curItemType)
            {
               shoppingMc[this.menuTabArr[i]].gotoAndStop("select");
            }
            else
            {
               shoppingMc[this.menuTabArr[i]].gotoAndPlay("unselect");
            }
            shoppingMc[this.menuTabArr[i]].visible = true;
         }
      }
      
      private function getTabList(source:MovieClip) : Array
      {
         var defaultArr:Array = [];
         defaultArr = [this.BTN_ACCESSORY];
         source[this.BTN_PACKAGE].visible = false;
         source[this.BTN_ESSENCE].visible = false;
         source[this.BTN_MATERIAL].visible = false;
         source[this.BTN_CLOTHING].visible = false;
         source[this.BTN_ITEM].visible = false;
         source[this.BTN_ACCESSORY].visible = false;
         source[this.BTN_BACKITEM].visible = false;
         source[this.BTN_WEAPON].visible = false;
         source[this.BTN_CURRENCY].visible = false;
         return defaultArr;
      }
      
      public function onRemoveTab(btn:MovieClip) : void
      {
         this.stop();
         btn["clickMask"].buttonMode = false;
         btn["clickMask"].removeEventListener(MouseEvent.CLICK,this.btnClickEffect);
         btn["clickMask"].removeEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
         btn["clickMask"].removeEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
      }
      
      public function onTab(btn:MovieClip) : void
      {
         this.stop();
         btn["btn"].gotoAndStop(1);
         btn["clickMask"].buttonMode = true;
         btn["clickMask"].addEventListener(MouseEvent.CLICK,this.btnClickEffect);
         btn["clickMask"].addEventListener(MouseEvent.MOUSE_OVER,this.btnOverEffect);
         btn["clickMask"].addEventListener(MouseEvent.MOUSE_OUT,this.btnOutEffect);
      }
      
      private function btnOverEffect(evt:MouseEvent) : *
      {
         var btn:MovieClip = MovieClip(evt.currentTarget.parent);
         btn["btn"].gotoAndStop(2);
      }
      
      private function btnOutEffect(evt:MouseEvent) : *
      {
         var btn:MovieClip = MovieClip(evt.currentTarget.parent);
         btn["btn"].gotoAndStop(1);
      }
      
      private function btnClickEffect(evt:MouseEvent) : void
      {
         var i:int = 0;
         var btnName:String = String(evt.currentTarget.parent.name);
         var shoppingMc:MovieClip = this["shoppingMc"];
         switch(btnName)
         {
            case this.BTN_WEAPON:
               this.curItemType = btnName;
               this.curPage = 1;
               this.curItemList = Central.main.WEAPON_DATA;
               break;
            case this.BTN_BACKITEM:
               this.curItemType = btnName;
               this.curPage = 1;
               this.curItemList = Central.main.BACK_ITEM_DATA;
               break;
            case this.BTN_ACCESSORY:
               this.curItemType = btnName;
               this.curPage = 1;
               this.curItemList = Central.main.ACCESSORY_DATA;
               break;
            case this.BTN_CURRENCY:
               this.curItemType = btnName;
               this.curPage = 1;
               this.curItemList = Central.main.CURRENCY_DATA;
         }
         for(i = 0; i < this.menuTabArr.length; i++)
         {
            if(this.menuTabArr[i] == this.curItemType)
            {
               shoppingMc[this.menuTabArr[i]].gotoAndStop("select");
            }
            else
            {
               shoppingMc[this.menuTabArr[i]].gotoAndPlay("unselect");
            }
            shoppingMc[this.menuTabArr[i]].visible = true;
         }
         this.updateItemList();
      }
      
      private function updateItemList() : void
      {
         var i:int = 0;
         var btnSeq:int = 0;
         var itemArr:Array = null;
         var itemNewArr:Array = null;
         var itemSaleArr:Array = null;
         var itemLimitedArr:Array = null;
         var tmpArr:* = undefined;
         var tmpArr2:* = undefined;
         var tmpArr3:* = undefined;
         var tmpCloArr:Array = null;
         var mustShowArr:Array = null;
         var finalItemNumber:int = 0;
         var itemMc:MovieClip = null;
         var displayMc:MovieClip = null;
         var ItemId:String = null;
         var ItemData:Object = null;
         var tooltipStr:String = null;
         var tooltipLimitedStr:String = null;
         var sellPrice:int = 0;
         var InvInStr:String = null;
         var item:String = null;
         var j:int = 0;
         var groupIdArr:Array = null;
         var expiryItemArr:Array = null;
         var tempGroudId:String = null;
         var InvNewItemArr:Array = null;
         var InvOldItemArr:Array = null;
         var tmp:Array = null;
         var arr:Array = null;
         var newArray:Array = null;
         var key:String = null;
         var itemInfo1:* = undefined;
         var itemInfo2:* = undefined;
         var itemType:String = null;
         var CharEquipedWeapon:String = null;
         var CharEquipedCloth:String = null;
         var CharEquipedBackitem:String = null;
         this.clearItemList();
         var shoppingMc:MovieClip = this["shoppingMc"];
         var totalItem:int = 0;
         var ItemDamage:String = "";
         var InvItemArr:Array = [];
         var InvCountArr:Array = [];
         switch(this.curItemType)
         {
            case this.BTN_PACKAGE:
               InvItemArr = [];
               item = "";
               for(item in this.curItemList)
               {
                  if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,this.curItemList[item].backitemId)) || Central.main.getMainChar().getBackItem() == this.curItemList[item].backitemId)
                  {
                     InvItemArr.push(item);
                  }
               }
               break;
            case this.BTN_WEAPON:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
               break;
            case this.BTN_CLOTHING:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET);
               break;
            case this.BTN_BACKITEM:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
               break;
            case this.BTN_ITEM:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
               break;
            case this.BTN_ESSENCE:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
               break;
            case this.BTN_MATERIAL:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
               break;
            case this.BTN_CURRENCY:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
               break;
            case this.BTN_ACCESSORY:
               InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY);
         }
         this.updateInvBar(shoppingMc,this.curItemType,InvItemArr.length);
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               item = "";
               itemArr = [];
               itemNewArr = [];
               itemSaleArr = [];
               itemLimitedArr = [];
               mustShowArr = [];
               tmpArr = [];
               tmpArr2 = [];
               groupIdArr = [];
               expiryItemArr = [];
               if(this.curItemList.toArray)
               {
                  arr = this.curItemList.toArray();
                  for(i = 0; i < arr.length; i++)
                  {
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        trace("0");
                        if(arr[i].pvp_point > 0 && (arr[i].id == "acsy82" || arr[i].id == "acsy83" || arr[i].id == "acsy84" || arr[i].id == "acsy85" || arr[i].id == "acsy86"))
                        {
                           if(this.curItemType == this.BTN_WEAPON)
                           {
                              itemArr.push(arr[i]);
                              continue;
                           }
                           if(this.curItemType == this.BTN_BACKITEM)
                           {
                              itemArr.push(arr[i]);
                              continue;
                           }
                           if(this.curItemType == this.BTN_ACCESSORY)
                           {
                              itemArr.push(arr[i]);
                              continue;
                           }
                        }
                        if(this.curItemType == this.BTN_CURRENCY && this.currencyShowItemID.indexOf(arr[i].id) >= 0)
                        {
                           itemArr.push(arr[i]);
                        }
                     }
                  }
               }
               else
               {
                  trace("!1111111111111");
                  newArray = new Array();
                  for(key in this.curItemList)
                  {
                     this.curItemList[key].srcId = key;
                     newArray.push(this.curItemList[key]);
                  }
                  newArray.sortOn(["level","crystal","gold","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
                  for(i = 0; i < newArray.length; i++)
                  {
                     item = newArray[i].srcId;
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(this.OnlyExpiryShow)
                        {
                           if(this.curItemList[item].expiry_group_id != null && this.curItemList[item].expiry_group_id != 0 && Boolean(this.curItemList[item].vendor))
                           {
                              if(groupIdArr.indexOf(this.curItemList[item].expiry_group_id) < 0)
                              {
                                 groupIdArr.push(this.curItemList[item].expiry_group_id);
                                 for(itemInfo1 in this.curItemList)
                                 {
                                    if(this.curItemList[itemInfo1].expiry_group_id == this.curItemList[item].expiry_group_id && Boolean(this.curItemList[itemInfo1].vendor))
                                    {
                                       expiryItemArr.push(this.curItemList[itemInfo1]);
                                    }
                                 }
                                 expiryItemArr.sortOn("crystal",Array.NUMERIC);
                                 expiryItemArr[expiryItemArr.length - 1].expiryItemArray = expiryItemArr;
                                 itemNewArr.push(expiryItemArr[expiryItemArr.length - 1]);
                                 expiryItemArr = [];
                              }
                           }
                        }
                        else if(this.curItemList[item].expiry_group_id != null && this.curItemList[item].expiry_group_id != 0 && Boolean(this.curItemList[item].vendor))
                        {
                           if(groupIdArr.indexOf(this.curItemList[item].expiry_group_id) < 0)
                           {
                              groupIdArr.push(this.curItemList[item].expiry_group_id);
                              for(itemInfo2 in this.curItemList)
                              {
                                 if(this.curItemList[itemInfo2].expiry_group_id == this.curItemList[item].expiry_group_id && Boolean(this.curItemList[itemInfo2].vendor))
                                 {
                                    expiryItemArr.push(this.curItemList[itemInfo2]);
                                 }
                              }
                              expiryItemArr.sortOn("crystal",Array.NUMERIC);
                              expiryItemArr[expiryItemArr.length - 1].expiryItemArray = expiryItemArr;
                              itemNewArr.push(expiryItemArr[expiryItemArr.length - 1]);
                              expiryItemArr = [];
                           }
                        }
                        else if(this.curItemList[item].pvp_point > 0)
                        {
                           trace("1" + this.curItemList[item]);
                           if(this.curItemType == this.BTN_ITEM && this.mustShowItemID.indexOf(item) >= 0)
                           {
                              mustShowArr.push(this.curItemList[item]);
                              continue;
                           }
                           if(this.NewItemArr.indexOf(item) >= 0)
                           {
                              itemNewArr.push(this.curItemList[item]);
                              continue;
                           }
                           if(this.curItemList[item].level >= this.MinLvShow && this.curItemList[item].level <= this.MaxLvShow)
                           {
                              trace("2" + this.curItemList[item]);
                              if(this.saleItemArr.indexOf(item) >= 0)
                              {
                                 itemSaleArr.push(this.curItemList[item]);
                              }
                              else if(itemArr.length < this.clothAmt)
                              {
                                 itemArr.push(this.curItemList[item]);
                              }
                           }
                        }
                        else if(this.curItemList[item].level >= this.MinLvShow && this.curItemList[item].level <= this.MaxLvShow)
                        {
                           if(this.LimitedItemArr.indexOf(item) >= 0)
                           {
                              itemLimitedArr.push(this.curItemList[item]);
                           }
                        }
                     }
                     else if(this.curItemList[item].vendor)
                     {
                        if(this.curItemType == this.BTN_ITEM && this.mustShowItemID.indexOf(item) >= 0)
                        {
                           mustShowArr.push(this.curItemList[item]);
                        }
                        else if(this.NewItemArr.indexOf(item) >= 0)
                        {
                           itemNewArr.push(this.curItemList[item]);
                        }
                        else if(this.curItemList[item].level >= this.MinLvShow && this.curItemList[item].level <= this.MaxLvShow)
                        {
                           if(this.saleItemArr.indexOf(item) >= 0)
                           {
                              itemSaleArr.push(this.curItemList[item]);
                           }
                           else
                           {
                              itemArr.push(this.curItemList[item]);
                           }
                        }
                     }
                     else if(this.curItemList[item].level >= this.MinLvShow && this.curItemList[item].level <= this.MaxLvShow)
                     {
                        if(this.LimitedItemArr.indexOf(item) >= 0)
                        {
                           itemLimitedArr.push(this.curItemList[item]);
                        }
                     }
                  }
               }
               itemNewArr.sortOn(["level","crystal","gold","prestige","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
               itemSaleArr.sortOn(["level","crystal","gold","prestige","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
               itemLimitedArr.sortOn(["level","crystal","gold","prestige","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
               mustShowArr.sortOn(["level","crystal","gold","prestige","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
               itemArr.sortOn(["level","crystal","gold","prestige","id"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.NUMERIC,Array.DESCENDING]);
               tmpArr3 = mustShowArr.concat(itemArr);
               itemArr = itemSaleArr.concat(tmpArr3);
               itemNewArr = null;
               itemSaleArr = null;
               itemLimitedArr = null;
               mustShowArr = null;
               tmpArr = null;
               tmpArr2 = null;
               tmpArr3 = null;
               totalItem = int(itemArr.length);
               this.totalPage = Math.ceil(totalItem / this.ITEM_PER_PAGE);
               if(this.totalPage <= 0)
               {
                  this.totalPage = 1;
               }
               finalItemNumber = this.curPage * this.ITEM_PER_PAGE;
               if(totalItem < finalItemNumber)
               {
                  finalItemNumber = totalItem;
               }
               btnSeq = 1;
               i = 0;
               for(i = (this.curPage - 1) * this.ITEM_PER_PAGE; i < finalItemNumber; i++)
               {
                  itemMc = shoppingMc["item_" + btnSeq];
                  itemMc.visible = true;
                  itemMc["clickMask"].buttonMode = true;
                  itemMc["itemSellBtn"].visible = false;
                  displayMc = new LoadingMc();
                  ItemId = itemArr[i].id;
                  ItemData = itemArr[i];
                  trace(GF.printObject(ItemData));
                  itemType = "";
                  switch(this.curItemType)
                  {
                     case this.BTN_PACKAGE:
                        displayMc = new MovieClip();
                        if(this.CHAR_GENDER == 0)
                        {
                           displayMc = Central.main.getLib(String(ItemData.swfName_boy));
                        }
                        else
                        {
                           displayMc = Central.main.getLib(String(ItemData.swfName_girl));
                        }
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        if(Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,ItemData.backitemId)) || Central.main.getMainChar().getBackItem() == ItemData.backitemId)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": 1";
                        }
                        else
                        {
                           itemMc["ownTxt"].text = "";
                        }
                        tooltipStr = "<b>" + String(ItemData.tooltip) + "</b>";
                        break;
                     case this.BTN_WEAPON:
                        Item.getWeaponIcon(String(ItemData.id),displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        CharEquipedWeapon = Central.main.getMainChar().getWeapon();
                        itemType = InventoryData.TYPE_WEAPON;
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(CharEquipedWeapon == String(ItemData.id))
                        {
                           InvCountArr.push(CharEquipedWeapon);
                        }
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(ItemData.id));
                        break;
                     case this.BTN_CLOTHING:
                        itemMc["iconMc"]["iconHolder"].addChild(Central.main.asset.getClothingIcon(String(ItemData.id)));
                        CharEquipedCloth = Central.main.getMainChar().getBodySet();
                        itemType = InventoryData.TYPE_BODY_SET;
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(CharEquipedCloth == String(ItemData.id))
                        {
                           InvCountArr.push(CharEquipedCloth);
                        }
                        if(CharEquipedCloth == String(ItemData.id))
                        {
                           itemMc["equTxt"].text = Central.main.langLib.titleTxt(TitleData.EQUIPPED);
                        }
                        else if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(ItemData.id));
                        break;
                     case this.BTN_BACKITEM:
                        Item.getBackItemIcon(String(ItemData.id),displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        CharEquipedBackitem = Central.main.getMainChar().getBackItem();
                        itemType = InventoryData.TYPE_BACK_ITEM;
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(CharEquipedBackitem == String(ItemData.id))
                        {
                           InvCountArr.push(CharEquipedBackitem);
                        }
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String(ItemData.id));
                        break;
                     case this.BTN_ITEM:
                        itemMc["clickMask"].buttonMode = false;
                        Item.getItemIcon(ItemData.id,displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String(ItemData.id));
                        break;
                     case this.BTN_ESSENCE:
                        itemMc["clickMask"].buttonMode = false;
                        Item.getEssenceIcon(ItemData.id,displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,String(ItemData.id));
                        break;
                     case this.BTN_MATERIAL:
                        itemMc["clickMask"].buttonMode = false;
                        Item.getMaterialIcon(ItemData.id,displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,String(ItemData.id));
                        break;
                     case this.BTN_CURRENCY:
                        itemMc["clickMask"].buttonMode = false;
                        Item.getCurrencyIcon(ItemData.id,displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,String(ItemData.id));
                        break;
                     case this.BTN_ACCESSORY:
                        itemMc["clickMask"].buttonMode = false;
                        Item.getAccessoryIcon(ItemData.id,displayMc);
                        itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                        itemType = InventoryData.TYPE_ACCESSORY;
                        InvInStr = InvItemArr.toString();
                        InvInStr += ",";
                        InvCountArr = InvInStr.split(String(ItemData.id) + ",");
                        if(ItemData.id == "acsy82" || ItemData.id == "acsy83" || ItemData.id == "acsy84" || ItemData.id == "acsy85" || ItemData.id == "acsy86")
                        {
                           itemMc["mcnew"].visible = true;
                        }
                        else
                        {
                           itemMc["mcnew"].visible = false;
                        }
                        if(int(InvCountArr.length - 1) >= 1)
                        {
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
                        }
                        tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,String(ItemData.id));
                  }
                  if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                  {
                     if(ItemData.expiry_group_id != null && ItemData.expiry_group_id != 0)
                     {
                        itemMc["ownTxt"].text = "";
                     }
                  }
                  Central.main.showDynamicTooltip(itemMc["clickMask"],String("<font size=\'16\'>" + tooltipStr + "</font>"));
                  if(ItemData.level > this.CHAR_LV)
                  {
                     Central.main.showDynamicTooltip(itemMc["clickMask"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(ItemData.level)) + "</font></b>"));
                     itemMc["clickMask"].buttonMode = false;
                  }
                  else
                  {
                     itemMc["clickMask"].addEventListener(MouseEvent.CLICK,this.previewItem);
                  }
                  itemMc["clickMask"].itemid = ItemId;
                  itemMc["lvTxt"].text = String(ItemData.level);
                  if(this.LimitedItemArr.indexOf(ItemData.id) >= 0)
                  {
                     itemMc["itemTokenBtn"].visible = false;
                     itemMc["itemBuyBtn"].visible = false;
                     itemMc["prestigeBuyBtn"].visible = false;
                     if(ItemData.premium)
                     {
                        if(ItemData.level <= this.CHAR_LV)
                        {
                           itemMc["emblemMc"].gotoAndStop(Timeline.SHOW);
                        }
                     }
                     MovieClipButton.disableButton(itemMc);
                     itemMc.gotoAndStop("locked");
                     itemMc["lockMc"].visible = true;
                     itemMc["ownedTxt"].visible = false;
                     if(this.LimitedIronMan2011Arr.indexOf(ItemData.id) >= 0)
                     {
                        tooltipLimitedStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,ItemData.id,String(Central.main.langLib.get(1605)[1]));
                     }
                     else if(this.LimitedHallo2011Arr.indexOf(ItemData.id) >= 0)
                     {
                        tooltipLimitedStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,ItemData.id,String(Central.main.langLib.get(1605)[2]));
                     }
                     Central.main.hideDynamicTooltip(itemMc["clickMask"]);
                     Central.main.showDynamicTooltip(itemMc["clickMask"],String("<font size=\'16\'>" + tooltipLimitedStr + "</font>"));
                  }
                  else if(ItemData.level > this.CHAR_LV)
                  {
                     if(!ItemData.premium)
                     {
                     }
                     MovieClipButton.disableButton(itemMc);
                     itemMc.gotoAndStop("locked");
                     itemMc["lockMc"].visible = true;
                     itemMc["ownedTxt"].visible = false;
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(ItemData.expiry_group_id != null && ItemData.expiry_group_id != 0)
                        {
                           itemMc["itemTokenBtn"].visible = true;
                           itemMc["itemBuyBtn"].visible = false;
                           itemMc["prestigeBuyBtn"].visible = false;
                           Central.main.initButton(itemMc["itemTokenBtn"],this.showBuyExpiryItem,String(Central.main.langLib.get(1672)[3]));
                           itemMc["itemTokenBtn"].itemdata = ItemData;
                        }
                        else if(ItemData.crystal > 0)
                        {
                           itemMc["itemTokenBtn"].visible = false;
                           itemMc["itemBuyBtn"].visible = false;
                           itemMc["prestigeBuyBtn"].visible = false;
                           if(this.saleItemArr.indexOf(ItemData.id) >= 0)
                           {
                              itemMc["itemTokenBtn"].visible = false;
                              itemMc["itemBuyBtn"].visible = false;
                              itemMc["prestigeBuyBtn"].visible = false;
                              ItemData.saleCrystal = ItemData.crystal;
                              this.disableButton(itemMc["itemTokenBtn"],this.showBuySellQuantity,"---");
                           }
                           else
                           {
                              itemMc["itemTokenBtn"].visible = false;
                              itemMc["itemBuyBtn"].visible = false;
                              itemMc["prestigeBuyBtn"].visible = false;
                              this.disableButton(itemMc["itemTokenBtn"],this.showBuySellQuantity,"---");
                           }
                           Central.main.showDynamicTooltip(itemMc["itemTokenBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(ItemData.level)) + "</font></b>"));
                        }
                        else
                        {
                           itemMc["itemTokenBtn"].visible = false;
                           itemMc["itemBuyBtn"].visible = false;
                           itemMc["prestigeBuyBtn"].visible = false;
                           this.disableButton(itemMc["itemBuyBtn"],this.showBuySellQuantity,"---");
                           Central.main.showDynamicTooltip(itemMc["itemBuyBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(ItemData.level)) + "</font></b>"));
                        }
                     }
                     else if(ItemData.crystal > 0)
                     {
                        itemMc["itemTokenBtn"].visible = false;
                        itemMc["itemBuyBtn"].visible = false;
                        itemMc["prestigeBuyBtn"].visible = false;
                        if(this.saleItemArr.indexOf(ItemData.id) >= 0)
                        {
                           ItemData.saleCrystal = ItemData.crystal;
                           this.disableButton(itemMc["itemTokenBtn"],this.showBuySellQuantity,"---");
                        }
                        else
                        {
                           this.disableButton(itemMc["itemTokenBtn"],this.showBuySellQuantity,"---");
                        }
                        Central.main.showDynamicTooltip(itemMc["itemTokenBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(ItemData.level)) + "</font></b>"));
                     }
                     else
                     {
                        itemMc["itemTokenBtn"].visible = false;
                        itemMc["itemBuyBtn"].visible = false;
                        itemMc["prestigeBuyBtn"].visible = false;
                        this.disableButton(itemMc["itemBuyBtn"],this.showBuySellQuantity,"---");
                        Central.main.showDynamicTooltip(itemMc["itemBuyBtn"],String("<b><font size=\'16\' color=\'#990000\'>" + String(Central.main.langLib.get(1806)).replace("[vallevel]",String(ItemData.level)) + "</font></b>"));
                     }
                  }
                  else
                  {
                     MovieClipButton.enableButton(itemMc);
                     if(ItemData.premium)
                     {
                        if(ItemData.level <= this.CHAR_LV)
                        {
                           itemMc["emblemMc"].gotoAndStop(Timeline.SHOW);
                        }
                        if(Central.main.account.getAccountType() == Central.main.account.FREE)
                        {
                           MovieClipButton.disableButton(itemMc);
                           itemMc.gotoAndStop("locked");
                           itemMc["lockMc"].visible = true;
                           itemMc["ownedTxt"].visible = false;
                        }
                     }
                     if(Central.main.Features.FEATURE_EXPIRY_ITEM)
                     {
                        if(ItemData.pvp_point > 0)
                        {
                           itemMc["itemTokenBtn"].visible = false;
                           itemMc["itemBuyBtn"].visible = false;
                           itemMc["prestigeBuyBtn"].visible = true;
                           if(Central.main.getMainChar().hasItem(itemType,ItemData.id,true))
                           {
                              Central.main.disableButton(itemMc["prestigeBuyBtn"],this.showBuySellQuantity,"--");
                              itemMc["ownedTxt"].visible = true;
                              itemMc["ownedTxt"].text = AppData.type == AppData.ZH ? "已擁有" : "Owned";
                           }
                           else
                           {
                              Central.main.initButton(itemMc["prestigeBuyBtn"],this.showBuySellQuantity,String(ItemData.pvp_point));
                              itemMc["ownedTxt"].visible = false;
                              itemMc["prestigeBuyBtn"].itemdata = ItemData;
                           }
                        }
                     }
                     else if(ItemData.crystal > 0)
                     {
                        itemMc["itemTokenBtn"].visible = true;
                        itemMc["itemBuyBtn"].visible = false;
                        itemMc["prestigeBuyBtn"].visible = false;
                        if(this.saleItemArr.indexOf(ItemData.id) >= 0)
                        {
                           ItemData.saleCrystal = Math.floor(ItemData.crystal / 2);
                           Central.main.initButton(itemMc["itemTokenBtn"],this.showBuySellQuantity,String(ItemData.saleCrystal));
                        }
                        else
                        {
                           Central.main.initButton(itemMc["itemTokenBtn"],this.showBuySellQuantity,String(ItemData.crystal));
                        }
                        itemMc["itemTokenBtn"].itemdata = ItemData;
                     }
                     else
                     {
                        itemMc["itemTokenBtn"].visible = false;
                        itemMc["itemBuyBtn"].visible = true;
                        itemMc["prestigeBuyBtn"].visible = true;
                        Central.main.initButton(itemMc["itemBuyBtn"],this.showBuySellQuantity,String(ItemData.gold));
                        itemMc["itemBuyBtn"].itemdata = ItemData;
                     }
                  }
                  if(this.NewItemArr.indexOf(ItemData.id) >= 0)
                  {
                     itemMc["newMc"].visible = true;
                  }
                  if(this.eventItemArr.indexOf(ItemData.id) >= 0)
                  {
                  }
                  if(this.saleItemArr.indexOf(ItemData.id) >= 0)
                  {
                     itemMc["saleMC"].visible = true;
                     itemMc["saleLineMC"].visible = true;
                     itemMc["saleTokenMc"].visible = true;
                     itemMc["saleTokenMc"]["txt_token"].text = String(ItemData.crystal);
                  }
                  btnSeq++;
               }
               break;
            case this.ACTION_TYPE_SELL:
               itemArr = [];
               InvNewItemArr = [];
               InvOldItemArr = [];
               for(i = 0; i < InvItemArr.length; i++)
               {
                  if(this.NewItemArr.indexOf(InvItemArr[i]) >= 0)
                  {
                     InvNewItemArr.push(InvItemArr[i]);
                  }
                  else
                  {
                     InvOldItemArr.push(InvItemArr[i]);
                  }
               }
               tmp = [];
               tmp = this.countArrItems(InvNewItemArr);
               tmp.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               itemArr = tmp;
               tmp = this.countArrItems(InvOldItemArr);
               tmp.sortOn(["level","crystal","gold"],[Array.NUMERIC,Array.NUMERIC,Array.NUMERIC]);
               itemArr = itemArr.concat(tmp);
               this.totalPage = Math.ceil(itemArr.length / this.ITEM_PER_PAGE);
               if(this.totalPage <= 0)
               {
                  this.totalPage = 1;
               }
               if(this.totalPage < this.curPage)
               {
                  this.curPage = this.totalPage;
               }
               finalItemNumber = this.curPage * this.ITEM_PER_PAGE;
               if(itemArr.length < finalItemNumber)
               {
                  finalItemNumber = int(itemArr.length);
               }
               btnSeq = 1;
               i = 0;
               for(i = (this.curPage - 1) * this.ITEM_PER_PAGE; i < finalItemNumber; i++)
               {
                  itemMc = shoppingMc["item_" + btnSeq];
                  itemMc.visible = true;
                  itemMc["clickMask"].buttonMode = true;
                  itemMc["itemBuyBtn"].visible = false;
                  itemMc["itemTokenBtn"].visible = false;
                  itemMc["prestigeBuyBtn"].visible = false;
                  displayMc = new LoadingMc();
                  ItemId = itemArr[i].id;
                  if(this.curItemList.find)
                  {
                     ItemData = this.curItemList.find(itemArr[i].id);
                  }
                  else
                  {
                     ItemData = this.curItemList[itemArr[i].id];
                  }
                  if(ItemData == null)
                  {
                     Out.error(this,"Item not exist :: ID-" + itemArr[i].id + "-");
                  }
                  else
                  {
                     switch(this.curItemType)
                     {
                        case this.BTN_PACKAGE:
                           displayMc = new MovieClip();
                           if(this.CHAR_GENDER == 0)
                           {
                              displayMc = Central.main.getLib(ItemData.swfName_boy);
                           }
                           else
                           {
                              displayMc = Central.main.getLib(ItemData.swfName_girl);
                           }
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           tooltipStr = "<b>" + String(ItemData.tooltip) + "</b>";
                           break;
                        case this.BTN_WEAPON:
                           Item.getWeaponIcon(String(ItemData.id),displayMc);
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + itemArr[i].count;
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(ItemData.id));
                           break;
                        case this.BTN_CLOTHING:
                           itemMc["iconMc"]["iconHolder"].addChild(Central.main.asset.getClothingIcon(String(ItemData.id)));
                           itemMc["ownTxt"].text = "";
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(ItemData.id));
                           break;
                        case this.BTN_BACKITEM:
                           Item.getBackItemIcon(String(ItemData.id),displayMc);
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + itemArr[i].count;
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String(ItemData.id));
                           break;
                        case this.BTN_ITEM:
                           itemMc["clickMask"].buttonMode = false;
                           Item.getItemIcon(ItemData.id,displayMc);
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + itemArr[i].count;
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String(ItemData.id));
                           break;
                        case this.BTN_ESSENCE:
                           itemMc["clickMask"].buttonMode = false;
                           Item.getEssenceIcon(ItemData.id,displayMc);
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + itemArr[i].count;
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,String(ItemData.id));
                           break;
                        case this.BTN_MATERIAL:
                           itemMc["clickMask"].buttonMode = false;
                           Item.getMaterialIcon(ItemData.id,displayMc);
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + itemArr[i].count;
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,String(ItemData.id));
                           break;
                        case this.BTN_ACCESSORY:
                           itemMc["clickMask"].buttonMode = false;
                           Item.getAccessoryIcon(ItemData.id,displayMc);
                           itemMc["iconMc"]["iconHolder"].addChild(displayMc);
                           itemMc["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + itemArr[i].count;
                           tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,String(ItemData.id));
                     }
                     Central.main.showDynamicTooltip(itemMc["clickMask"],String("<font size=\'16\'>" + tooltipStr + "</font>"));
                     itemMc["clickMask"].addEventListener(MouseEvent.CLICK,this.previewItem);
                     itemMc["clickMask"].itemid = ItemId;
                     itemMc["lvTxt"].text = String(ItemData.level);
                     MovieClipButton.enableButton(itemMc);
                     itemMc["itemSellBtn"].visible = true;
                     if(ItemData.crystal > 0)
                     {
                        sellPrice = Math.round(ItemData.crystal * 20 / 2);
                     }
                     else
                     {
                        sellPrice = Math.round(ItemData.gold / 2);
                     }
                     if(sellPrice < 0)
                     {
                        sellPrice = 0;
                     }
                     if(ItemData.sellable)
                     {
                        Central.main.initButton(itemMc["itemSellBtn"],this.showBuySellQuantity,sellPrice.toString());
                        itemMc["itemSellBtn"].itemdata = ItemData;
                        itemMc["itemSellBtn"].count = int(itemArr[i].count);
                     }
                     else
                     {
                        this.disableButton(itemMc["itemSellBtn"],this.showBuySellQuantity,sellPrice.toString());
                        Central.main.showDynamicTooltip(itemMc["itemSellBtn"],String("<b><font size=\'16\' color=\'#00FF98\'>" + String(Central.main.langLib.get(1084)) + "</font></b>"));
                     }
                     if(ItemData.premium)
                     {
                        if(ItemData.level <= this.CHAR_LV)
                        {
                           itemMc["emblemMc"].gotoAndStop(Timeline.SHOW);
                        }
                     }
                     if(this.NewItemArr.indexOf(ItemData.id) >= 0)
                     {
                        itemMc["newMc"].visible = true;
                     }
                     if(this.eventItemArr.indexOf(ItemData.id) >= 0)
                     {
                     }
                     btnSeq++;
                  }
               }
               if(itemArr.length == 0)
               {
                  shoppingMc["warningTxt"].htmlText = Central.main.langLib.get(498);
               }
         }
         shoppingMc["pageTxt"].text = this.curPage + " / " + this.totalPage;
         shoppingMc["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         shoppingMc["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function clearItemList() : void
      {
         var i:int = 0;
         var itemMc:MovieClip = null;
         var shoppingMc:MovieClip = this["shoppingMc"];
         this.selectedItem = null;
         this.sellInv = 0;
         shoppingMc["warningTxt"].text = "";
         for(i = 1; i <= this.ITEM_PER_PAGE; i++)
         {
            itemMc = shoppingMc["item_" + i];
            itemMc.visible = false;
            MovieClipButton.highlight(itemMc,false);
            MovieClipButton.disableButton(itemMc);
            itemMc.gotoAndStop("enable");
            itemMc["emblemMc"].gotoAndStop(Timeline.IDLE);
            itemMc["clickMask"].itemid = null;
            itemMc["clickMask"].buttonMode = false;
            itemMc["clickMask"].removeEventListener(MouseEvent.CLICK,this.previewItem);
            itemMc["itemTokenBtn"].itemdata = null;
            itemMc["itemTokenBtn"].filters = null;
            itemMc["itemTokenBtn"].visible = false;
            itemMc["itemTokenBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            itemMc["itemTokenBtn"].removeEventListener(MouseEvent.CLICK,this.showBuyExpiryItem);
            itemMc["itemBuyBtn"].itemdata = null;
            itemMc["itemBuyBtn"].filters = null;
            itemMc["itemBuyBtn"].visible = false;
            itemMc["itemBuyBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            itemMc["itemSellBtn"].count = null;
            itemMc["itemSellBtn"].itemdata = null;
            itemMc["itemSellBtn"].filters = null;
            itemMc["itemSellBtn"].visible = false;
            itemMc["itemSellBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            itemMc["newMc"].visible = false;
            itemMc["lvTxt"].text = "";
            itemMc["ownTxt"].text = "";
            itemMc["equTxt"].text = "";
            itemMc["lockMc"].visible = false;
            GF.removeAllChild(itemMc["iconMc"]["iconHolder"]);
            Central.main.hideDynamicTooltip(itemMc["clickMask"]);
            Central.main.hideDynamicTooltip(itemMc["itemBuyBtn"]);
            Central.main.hideDynamicTooltip(itemMc["itemTokenBtn"]);
            Central.main.hideDynamicTooltip(itemMc["prestigeBuyBtn"]);
            Central.main.hideDynamicTooltip(itemMc["itemSellBtn"]);
            itemMc["saleMC"].visible = false;
            itemMc["saleLineMC"].visible = false;
            itemMc["saleTokenMc"].visible = false;
            itemMc["saleTokenMc"]["txt_token"].text = "";
            itemMc["specialBtn"].itemdata = null;
            itemMc["specialBtn"].filters = null;
            itemMc["specialBtn"].visible = false;
            itemMc["specialBtn"].removeEventListener(MouseEvent.CLICK,this.showBuySellQuantity);
            Central.main.hideDynamicTooltip(itemMc["specialBtn"]);
         }
      }
      
      private function previewItem(evt:MouseEvent) : void
      {
         var i:int = 0;
         var itemMc:MovieClip = null;
         if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_PACKAGE || this.curItemType == this.BTN_ESSENCE || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ACCESSORY)
         {
            return;
         }
         var selectMc:MovieClip = MovieClip(evt.currentTarget.parent);
         var clickMask:MovieClip = MovieClip(evt.currentTarget);
         var selectId:String = clickMask.itemid;
         for(i = 1; i <= this.ITEM_PER_PAGE; i++)
         {
            itemMc = this["shoppingMc"]["item_" + i];
            MovieClipButton.highlight(itemMc,false);
         }
         MovieClipButton.highlight(selectMc);
         switch(this.curItemType)
         {
            case this.BTN_WEAPON:
               Central.main.getMainChar().changeWeapon(selectId);
               break;
            case this.BTN_CLOTHING:
               Central.main.getMainChar().changeBodySet(selectId);
               break;
            case this.BTN_BACKITEM:
               Central.main.getMainChar().changeBackItem(selectId);
               break;
            case this.BTN_ESSENCE:
         }
      }
      
      private function resetPreviewItem(evt:MouseEvent) : void
      {
         var i:int = 0;
         var itemMc:MovieClip = null;
         for(i = 1; i <= this.ITEM_PER_PAGE; i++)
         {
            itemMc = this["shoppingMc"]["item_" + i];
            MovieClipButton.highlight(itemMc,false);
         }
         Central.main.getMainChar().customizeCharacter();
      }
      
      private function ChangeCheckBox(evt:MouseEvent) : void
      {
         var shoppingMc:MovieClip = this["shoppingMc"];
         if(shoppingMc["chk_showhighlvonly"].currentLabel == "checked")
         {
            shoppingMc["chk_showhighlvonly"].gotoAndStop("unchecked");
         }
         else
         {
            shoppingMc["chk_showhighlvonly"].gotoAndStop("checked");
         }
         this.curPage = 1;
         this.updateItemList();
      }
      
      private function ChangeExpiryCheckBox(evt:MouseEvent) : void
      {
         var shoppingMc:MovieClip = this["shoppingMc"];
         if(shoppingMc["chk_showexpiryonly"].currentLabel == "unchecked")
         {
            shoppingMc["chk_showexpiryonly"].gotoAndStop("checked");
         }
         else
         {
            shoppingMc["chk_showexpiryonly"].gotoAndStop("unchecked");
         }
         this.curPage = 1;
         this.updateItemList();
      }
      
      private function changePage(evt:MouseEvent) : void
      {
         switch(String(evt.currentTarget.name))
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
      
      private function disableButton(btn:*, fn:Function, txt:String = null) : void
      {
         var btnTxt:String = null;
         btn.stop();
         btn["clickMask"].buttonMode = false;
         btn.gotoAndStop(1);
         if(btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OUT,function(e:MouseEvent):*
            {
               e.currentTarget.gotoAndStop(1);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OUT,function(e:MouseEvent):*
         {
            e.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OVER,function(e:MouseEvent):*
            {
               e.currentTarget.gotoAndStop(2);
            });
         }
         btn.addEventListener(MouseEvent.MOUSE_OVER,function(e:MouseEvent):*
         {
            e.currentTarget.gotoAndStop(1);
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
      
      private function countArrItems(originalArray:Array) : Array
      {
         var num:String = null;
         var obj:Object = null;
         var j:int = 0;
         var lookup:Array = new Array();
         var uniqueArr:Array = new Array();
         for(var idx:int = 0; idx < originalArray.length; idx++)
         {
            num = originalArray[idx];
            if(!lookup[num])
            {
               obj = new Object();
               obj.id = num;
               obj.count = 0;
               uniqueArr.push(obj);
               lookup[num] = true;
            }
         }
         for(var i:int = 0; i < uniqueArr.length; i++)
         {
            for(j = 0; j < originalArray.length; j++)
            {
               if(originalArray[j] == uniqueArr[i].id)
               {
                  ++uniqueArr[i].count;
               }
            }
         }
         return uniqueArr;
      }
      
      private function closeBuySellQuantity(evt:MouseEvent = null) : void
      {
         this.selectedItemPrice = 0;
         this.selectedItemTotalPrice = 0;
         this.selectedItemAmount = 1;
         this["quantityMc"].gotoAndStop(Timeline.IDLE);
      }
      
      private function showBuySellQuantity(evt:MouseEvent) : void
      {
         var btn:MovieClip = MovieClip(evt.currentTarget);
         if(btn.itemdata == null)
         {
            Central.main.showInfo(Central.main.langLib.get(1038));
            return;
         }
         this.selectedItem = null;
         this.selectedItem = btn.itemdata;
         if(this.LimitedItemArr.indexOf(this.selectedItem.id) >= 0)
         {
            Central.main.showOk(String(Central.main.langLib.get(1605)[0]),new Function());
            return;
         }
         if(this.curActionType == this.ACTION_TYPE_SELL)
         {
            this.sellInv = 0;
            this.sellInv = btn.count;
         }
         if(this.curActionType == this.ACTION_TYPE_BUY)
         {
            if(Central.main.extraData.pvp_record.pvp_currency < this.selectedItem.pvp_point)
            {
               Central.main.showInfo(this.isZh ? "你的PvP點數不足" : "Your PvP point not enough");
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
                  Central.main.showUpgradeAccount(Central.main.langLib.get(1447),"Clan Shop");
                  return;
               }
            }
         }
         this["quantityMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function clearBuySellQuantity() : void
      {
         var quaMc:MovieClip = this["quantityMc"];
         this.selectedPriceType = this.PRICE_TYPE_TOKEN;
         quaMc["displayTxt"].text = "";
         quaMc["requireTxt"].text = "";
         quaMc["quantityBox"].visible = false;
         quaMc["quantityBox"]["lblQuantity"].text = Central.main.langLib.titleTxt(TitleData.QUANTITY) + ":";
         quaMc["quantityBox"]["quantityTxt"].text = 1;
         quaMc["quantityBox"]["btnMin"].removeEventListener(MouseEvent.CLICK,this.onMinBtn);
         quaMc["quantityBox"]["btnSub"].removeEventListener(MouseEvent.CLICK,this.onSubBtn);
         quaMc["quantityBox"]["btnAdd"].removeEventListener(MouseEvent.CLICK,this.onAddBtn);
         quaMc["quantityBox"]["btnMax"].removeEventListener(MouseEvent.CLICK,this.onMaxBtn);
         quaMc["tokenMc"].visible = false;
         quaMc["tokenMc"]["txt_token"].text = "";
         quaMc["prestigeMc"].visible = false;
         quaMc["prestigeMc"]["txt_prestige"].text = "";
         quaMc["goldMc"].visible = false;
         quaMc["goldMc"]["txt_gold"].text = "";
         quaMc["emblemMc"].gotoAndStop(Timeline.IDLE);
         quaMc["newMc"].visible = false;
         quaMc["lvTxt"].text = "";
         GF.removeAllChild(quaMc["iconMc"]["iconHolder"]);
         quaMc["tokenBtn"].visible = false;
         quaMc["tokenBtn"].removeEventListener(MouseEvent.CLICK,this.buyItem);
         quaMc["buyBtn"].visible = false;
         quaMc["buyBtn"].removeEventListener(MouseEvent.CLICK,this.buyItem);
         quaMc["sellBtn"].visible = false;
         quaMc["sellBtn"].removeEventListener(MouseEvent.CLICK,this.sellItem);
         Central.main.hideDynamicTooltip(quaMc["clickMask"]);
      }
      
      public function onShowBuySellQuantity(quaMc:MovieClip) : void
      {
         var displayMc:MovieClip = null;
         var defaultSellAmount:int = 0;
         var defaultSellAmount_ESSENCE:int = 0;
         var defaultSellAmount_MATERIAL:int = 0;
         var defaultSellAmount_CURRENCY:int = 0;
         var defaultSellAmount_ACCESSORY:int = 0;
         quaMc.stop();
         if(!quaMc["noBtn"].hasEventListener(MouseEvent.CLICK))
         {
            quaMc["noBtn"].addEventListener(MouseEvent.CLICK,this.closeBuySellQuantity);
         }
         this.clearBuySellQuantity();
         var msg:String = "";
         var tooltipStr:String = "";
         displayMc = new LoadingMc();
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               quaMc["sellBtn"].visible = false;
               if(this.selectedItem.pvp_point > 0)
               {
                  this.selectedItemPrice = int(this.selectedItem.pvp_point);
                  quaMc["tokenBtn"].visible = true;
                  quaMc["buyBtn"].visible = false;
                  Central.main.initButton(quaMc["tokenBtn"],this.buyItem,ButtonData.GETNOW);
               }
               else if(this.selectedItem.crystal > 0)
               {
                  if(this.saleItemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     this.selectedItemPrice = int(this.selectedItem.saleCrystal);
                  }
                  else
                  {
                     this.selectedItemPrice = int(this.selectedItem.crystal);
                  }
                  quaMc["tokenBtn"].visible = true;
                  quaMc["buyBtn"].visible = false;
                  Central.main.initButton(quaMc["tokenBtn"],this.buyItem,ButtonData.GETNOW);
               }
               else
               {
                  this.selectedItemPrice = int(this.selectedItem.gold);
                  quaMc["tokenBtn"].visible = false;
                  quaMc["buyBtn"].visible = true;
                  Central.main.initButton(quaMc["buyBtn"],this.buyItem,ButtonData.BUYIN);
               }
               msg = String(Central.main.langLib.get(1081)).replace("[valname]",String(this.selectedItem.name));
               quaMc["requireTxt"].text = Central.main.langLib.titleTxt(TitleData.REQUIRE) + ":";
         }
         quaMc["displayTxt"].text = msg;
         quaMc["lvTxt"].text = String(this.selectedItem.level);
         switch(this.curItemType)
         {
            case this.BTN_PACKAGE:
               displayMc = new MovieClip();
               if(this.CHAR_GENDER == 0)
               {
                  displayMc = Central.main.getLib(this.selectedItem.swfName_boy);
               }
               else
               {
                  displayMc = Central.main.getLib(this.selectedItem.swfName_girl);
               }
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = "<b>" + String(this.selectedItem.tooltip) + "</b>";
               break;
            case this.BTN_WEAPON:
               Item.getWeaponIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String(this.selectedItem.id));
               break;
            case this.BTN_CLOTHING:
               quaMc["iconMc"]["iconHolder"].addChild(Central.main.asset.getClothingIcon(String(this.selectedItem.id)));
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,String(this.selectedItem.id));
               break;
            case this.BTN_BACKITEM:
               Item.getBackItemIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String(this.selectedItem.id));
               break;
            case this.BTN_ITEM:
               Item.getItemIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  defaultSellAmount = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     defaultSellAmount = this.MAX_ITEM_BUY;
                  }
                  quaMc["quantityBox"]["quantityTxt"].text = defaultSellAmount;
               }
               break;
            case this.BTN_ESSENCE:
               Item.getEssenceIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  defaultSellAmount_ESSENCE = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     defaultSellAmount_ESSENCE = this.MAX_ITEM_BUY;
                  }
                  quaMc["quantityBox"]["quantityTxt"].text = defaultSellAmount_ESSENCE;
               }
               break;
            case this.BTN_MATERIAL:
               Item.getMaterialIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  defaultSellAmount_MATERIAL = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     defaultSellAmount_MATERIAL = this.MAX_ITEM_BUY;
                  }
                  quaMc["quantityBox"]["quantityTxt"].text = defaultSellAmount_MATERIAL;
               }
               break;
            case this.BTN_CURRENCY:
               Item.getCurrencyIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  defaultSellAmount_CURRENCY = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     defaultSellAmount_CURRENCY = this.MAX_ITEM_BUY;
                  }
                  quaMc["quantityBox"]["quantityTxt"].text = defaultSellAmount_CURRENCY;
               }
               break;
            case this.BTN_ACCESSORY:
               Item.getAccessoryIcon(String(this.selectedItem.id),displayMc);
               quaMc["iconMc"]["iconHolder"].addChild(displayMc);
               tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,String(this.selectedItem.id));
               if(this.curActionType == this.ACTION_TYPE_SELL)
               {
                  defaultSellAmount_ACCESSORY = this.sellInv;
                  if(this.sellInv > this.MAX_ITEM_BUY)
                  {
                     defaultSellAmount_ACCESSORY = this.MAX_ITEM_BUY;
                  }
                  quaMc["quantityBox"]["quantityTxt"].text = defaultSellAmount_ACCESSORY;
               }
         }
         if(this.selectedItem.premium)
         {
            quaMc["emblemMc"].gotoAndStop(Timeline.SHOW);
         }
         if(this.NewItemArr.indexOf(this.selectedItem.id) >= 0)
         {
            quaMc["newMc"].visible = true;
         }
         if(this.eventItemArr.indexOf(this.selectedItem.id) >= 0)
         {
         }
         Central.main.showDynamicTooltip(quaMc["clickMask"],String("<font size=\'16\'>" + tooltipStr + "</font>"));
         this.updatePrice();
      }
      
      private function updatePrice() : void
      {
         var quaMc:MovieClip = this["quantityMc"];
         this.selectedItemAmount = int(quaMc["quantityBox"]["quantityTxt"].text);
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.selectedItem.pvp_point > 0)
               {
                  trace("this.selectedItem.pvp_point" + this.selectedItem.pvp_point);
                  this.selectedItemTotalPrice = this.selectedItemPrice * this.selectedItemAmount;
                  quaMc["tokenMc"].visible = false;
                  quaMc["goldMc"].visible = false;
                  quaMc["prestigeMc"].visible = true;
                  quaMc["tokenMc"]["txt_token"].text = "";
                  quaMc["goldMc"]["txt_gold"].text = "";
                  quaMc["prestigeMc"]["txt_prestige"].text = String(this.selectedItemTotalPrice);
                  this.selectedPriceType = this.PRICE_TYPE_PVP;
               }
               else if(this.selectedItem.crystal > 0)
               {
                  this.selectedItemTotalPrice = this.selectedItemPrice * this.selectedItemAmount;
                  quaMc["tokenMc"].visible = true;
                  quaMc["goldMc"].visible = false;
                  quaMc["prestigeMc"].visible = false;
                  quaMc["tokenMc"]["txt_token"].text = String(this.selectedItemTotalPrice);
                  quaMc["goldMc"]["txt_gold"].text = "";
                  quaMc["prestigeMc"]["txt_prestige"].text = "";
                  this.selectedPriceType = this.PRICE_TYPE_TOKEN;
               }
               else
               {
                  this.selectedItemTotalPrice = this.selectedItemPrice * this.selectedItemAmount;
                  quaMc["tokenMc"].visible = false;
                  quaMc["goldMc"].visible = true;
                  quaMc["prestigeMc"].visible = false;
                  quaMc["tokenMc"]["txt_token"].text = "";
                  quaMc["goldMc"]["txt_gold"].text = String(this.selectedItemTotalPrice);
                  quaMc["prestigeMc"]["txt_prestige"].text = "";
                  this.selectedPriceType = this.PRICE_TYPE_GOLD;
               }
               if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_CURRENCY || this.curItemType == this.BTN_MATERIAL || this.curItemType == this.BTN_ESSENCE)
               {
                  quaMc["quantityBox"].visible = true;
                  if(!quaMc["quantityBox"]["btnMin"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(quaMc["quantityBox"]["btnMin"],this.onMinBtn,null);
                  }
                  if(!quaMc["quantityBox"]["btnSub"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(quaMc["quantityBox"]["btnSub"],this.onSubBtn,null);
                  }
                  if(!quaMc["quantityBox"]["btnAdd"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(quaMc["quantityBox"]["btnAdd"],this.onAddBtn,null);
                  }
                  if(!quaMc["quantityBox"]["btnMax"].hasEventListener(MouseEvent.CLICK))
                  {
                     Central.main.initButton(quaMc["quantityBox"]["btnMax"],this.onMaxBtn,null);
                  }
               }
         }
      }
      
      private function onMinBtn(evt:MouseEvent) : void
      {
         var mc:MovieClip = MovieClip(evt.currentTarget);
         mc.parent["quantityTxt"].text = 1;
         this.updatePrice();
      }
      
      private function onSubBtn(evt:MouseEvent) : void
      {
         var mc:MovieClip = MovieClip(evt.currentTarget);
         if(mc.parent["quantityTxt"].text > 1)
         {
            mc.parent["quantityTxt"].text = int(mc.parent["quantityTxt"].text) - 1;
         }
         this.updatePrice();
      }
      
      private function onAddBtn(evt:MouseEvent) : void
      {
         var canbuy:int = 0;
         var systemInv:int = 0;
         var mc:MovieClip = MovieClip(evt.currentTarget);
         var tokenHave:int = int(Central.main.account.getAccountBalance());
         var goldHave:int = int(Central.main.getMainChar().getGold());
         var prestigeHave:int = int(Central.main.clanPrestige);
         var pvpHave:int = int(Central.main.extraData.pvp_record.pvp_currency);
         var priceHave:int = 0;
         var charItemInv:int = int(Central.main.getMainChar().calcInventoryUsage());
         if(this.curItemType == this.BTN_ITEM)
         {
            charItemInv = int(Central.main.getMainChar().calcInventoryUsage());
            if(Account.getAccountType() == Account.PREMIUM)
            {
               systemInv = int(Data.INV_SPACE_PREMIUM);
            }
            else
            {
               systemInv = int(Data.INV_SPACE_FREE);
            }
         }
         else if(this.curItemType == this.BTN_ESSENCE)
         {
            charItemInv = int(Central.main.getMainChar().calcEssenceInventoryUsage());
            systemInv = int(Data.INV_SPACE_ESSENCE);
         }
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.selectedPriceType == this.PRICE_TYPE_PRESTIGE)
               {
                  priceHave = prestigeHave;
               }
               else if(this.selectedPriceType == this.PRICE_TYPE_TOKEN)
               {
                  priceHave = tokenHave;
               }
               else if(this.selectedPriceType == this.PRICE_TYPE_PVP)
               {
                  priceHave = pvpHave;
               }
               else
               {
                  priceHave = goldHave;
               }
               if((int(mc.parent["quantityTxt"].text) + 1) * this.selectedItemPrice <= priceHave)
               {
                  if(int(mc.parent["quantityTxt"].text) + 1 > this.MAX_ITEM_BUY)
                  {
                     canbuy = this.MAX_ITEM_BUY;
                     if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_ESSENCE)
                     {
                        if(int(mc.parent["quantityTxt"].text) + 1 + charItemInv > systemInv)
                        {
                           canbuy = systemInv - charItemInv;
                        }
                     }
                     mc.parent["quantityTxt"].text = canbuy;
                  }
                  else
                  {
                     canbuy = int(mc.parent["quantityTxt"].text) + 1;
                     if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_ESSENCE)
                     {
                        if(int(mc.parent["quantityTxt"].text) + 1 + charItemInv > systemInv)
                        {
                           canbuy = systemInv - charItemInv;
                        }
                     }
                     mc.parent["quantityTxt"].text = canbuy;
                  }
               }
         }
         this.updatePrice();
      }
      
      private function onMaxBtn(evt:MouseEvent) : void
      {
         var canbuy:int = 0;
         var systemInv:int = 0;
         var mc:MovieClip = MovieClip(evt.currentTarget);
         var tokenHave:int = int(Central.main.account.getAccountBalance());
         var goldHave:int = int(Central.main.getMainChar().getGold());
         var charItemInv:int = int(Central.main.getMainChar().calcInventoryUsage());
         if(this.curItemType == this.BTN_ITEM)
         {
            charItemInv = int(Central.main.getMainChar().calcInventoryUsage());
            if(Account.getAccountType() == Account.PREMIUM)
            {
               systemInv = int(Data.INV_SPACE_PREMIUM);
            }
            else
            {
               systemInv = int(Data.INV_SPACE_FREE);
            }
         }
         else if(this.curItemType == this.BTN_ESSENCE)
         {
            charItemInv = int(Central.main.getMainChar().calcEssenceInventoryUsage());
            systemInv = int(Data.INV_SPACE_ESSENCE);
         }
         switch(this.curActionType)
         {
            case this.ACTION_TYPE_BUY:
               if(this.selectedPriceType == this.PRICE_TYPE_TOKEN)
               {
                  canbuy = Math.floor(tokenHave / this.selectedItemPrice);
               }
               else
               {
                  canbuy = Math.floor(goldHave / this.selectedItemPrice);
               }
               if(canbuy > this.MAX_ITEM_BUY)
               {
                  canbuy = this.MAX_ITEM_BUY;
               }
               if(this.curItemType == this.BTN_ITEM || this.curItemType == this.BTN_ESSENCE)
               {
                  if(canbuy + charItemInv > systemInv)
                  {
                     canbuy = systemInv - charItemInv;
                  }
               }
               mc.parent["quantityTxt"].text = canbuy;
               break;
            case this.ACTION_TYPE_SELL:
               canbuy = this.sellInv;
               if(canbuy > this.MAX_ITEM_BUY)
               {
                  canbuy = this.MAX_ITEM_BUY;
               }
               mc.parent["quantityTxt"].text = canbuy;
         }
         this.updatePrice();
      }
      
      public function buyItem(evt:MouseEvent) : void
      {
         if(Central.main.extraData.pvp_record.pvp_currency < this.selectedItemAmount)
         {
            Central.main.showInfo(this.isZh ? "你的PVP金錢不足" : "Not enough Pvp point");
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.buyItemWithPvpPoint",[Account.getAccountSessionKey(),String(this.selectedItem.id),this.selectedItemAmount],this.buyItemResponse);
      }
      
      private function buyItemResponse(response:Object) : void
      {
         var i:int = 0;
         var trackType:String = null;
         var trackItemId:String = null;
         var buyPrice:int = 0;
         var shoppingMc:MovieClip = null;
         var tempArr:Array = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            this.confirmBought = true;
            this.connectingAmf = false;
            switch(this.curItemType)
            {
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
                  for(i = 0; i < this.selectedItemAmount; i++)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String(this.selectedItem.id));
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
                  for(i = 0; i < this.selectedItemAmount; i++)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(this.selectedItem.id));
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
                  for(i = 0; i < this.selectedItemAmount; i++)
                  {
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_MATERIAL,String(this.selectedItem.id));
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
            if(this.selectedPriceType == this.PRICE_TYPE_PRESTIGE)
            {
               buyPrice = this.selectedItem.prestige * this.selectedItemAmount;
               Central.main.clanPrestige -= buyPrice;
            }
            else if(this.selectedPriceType == this.PRICE_TYPE_PVP)
            {
               buyPrice = this.selectedItem.pvp_point * this.selectedItemAmount;
               Central.main.extraData.pvp_record.pvp_currency -= buyPrice;
            }
            else if(this.selectedPriceType == this.PRICE_TYPE_TOKEN)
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
            this.updateItemList();
            trace("Central.main.extraData.pvp_record.pvp_currency" + Central.main.extraData.pvp_record.pvp_currency);
            shoppingMc = this["shoppingMc"];
            shoppingMc["prestigeTxt"].text = Central.main.extraData.pvp_record.pvp_currency;
         }
      }
      
      private function sellItem(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         var seqHash:String = Central.main.updateSequence();
         Central.main.amfClient.service("CharacterDAO.sellItem",[Account.getAccountSessionKey(),String(this.selectedItem.id),seqHash,this.selectedItemAmount],this.sellItemResponse);
      }
      
      private function sellItemResponse(response:Object) : void
      {
         var i:* = undefined;
         var j:int = 0;
         var itemArr:Array = null;
         var itemProtoType:String = null;
         var tempArr:Array = null;
         var sellPrice:int = 0;
         var gold:int = 0;
         var shoppingMc:MovieClip = null;
         var current_expiry_arr:Array = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            this.connectingAmf = false;
            itemProtoType = "";
            tempArr = [];
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               current_expiry_arr = Central.main.getMainChar().getData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR);
            }
            switch(this.curItemType)
            {
               case this.BTN_WEAPON:
                  itemProtoType = "wpn_" + String(this.selectedItem.id).substr(3);
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     for(i = 0; i < this.selectedItemAmount; i++)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_WEAPON,this.selectedItem.id);
                     }
                     break;
                  }
                  Out.error(this,"sell item :: weapon not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_CLOTHING:
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_BODY_SET,this.selectedItem.id);
                     break;
                  }
                  Out.error(this,"sell item :: body set not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_BACKITEM:
                  itemProtoType = "back_" + String(this.selectedItem.id).substr(4);
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     for(i = 0; i < this.selectedItemAmount; i++)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_BACK_ITEM,this.selectedItem.id);
                     }
                     break;
                  }
                  Out.error(this,"sell item :: backitem not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_ITEM:
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     for(i = 0; i < this.selectedItemAmount; i++)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ITEM,this.selectedItem.id);
                     }
                     break;
                  }
                  Out.error(this,"sell item :: consumable not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_ESSENCE:
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     for(i = 0; i < this.selectedItemAmount; i++)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,this.selectedItem.id);
                     }
                     break;
                  }
                  Out.error(this,"sell item :: consumable not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_MATERIAL:
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     for(i = 0; i < this.selectedItemAmount; i++)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_MATERIAL,this.selectedItem.id);
                     }
                     break;
                  }
                  Out.error(this,"sell item :: consumable not exist in inventory :: item ID " + this.selectedItem.id);
                  Central.main.submitLogDump();
                  return;
                  break;
               case this.BTN_ACCESSORY:
                  itemProtoType = "acsy_" + String(this.selectedItem.id).substr(4);
                  itemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY);
                  if(itemArr.indexOf(this.selectedItem.id) >= 0)
                  {
                     for(i = 0; i < this.selectedItemAmount; i++)
                     {
                        Central.main.getMainChar().removeInventory(InventoryData.TYPE_ACCESSORY,this.selectedItem.id);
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
               sellPrice = Math.round(this.selectedItem.crystal * 20 / 2);
            }
            else
            {
               sellPrice = Math.round(this.selectedItem.gold / 2);
            }
            if(sellPrice < 0)
            {
               sellPrice = 0;
            }
            if(Central.main.Features.FEATURE_EXPIRY_ITEM)
            {
               if(this.selectedItem.expiry_hour != null && this.selectedItem.expiry_hour > 0)
               {
                  for(i = 0; i < this.selectedItemAmount; i++)
                  {
                     for(j = 0; j < current_expiry_arr.length; j++)
                     {
                        if(String(current_expiry_arr[j]).indexOf(itemProtoType) >= 0)
                        {
                           current_expiry_arr.splice(j,1);
                           break;
                        }
                     }
                  }
                  Central.main.getMainChar().updateData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR,current_expiry_arr);
               }
            }
            gold = sellPrice * this.selectedItemAmount;
            Central.main.getMainChar().updateGold(gold);
            this.updateItemList();
            this.closeBuySellQuantity();
            shoppingMc = this["shoppingMc"];
            shoppingMc["prestigeTxt"].text = Central.main.extraData.pvp_record.pvp_currency;
         }
      }
      
      private function updateInvBar(mc:MovieClip, curItemType:String, charInv:int) : void
      {
         var max_bar1:int = 0;
         var max_bar2:int = 0;
         var _inv:int = charInv;
         var max_inv:int = 200;
         mc["invBarMc"]["invMax"].text = "";
         mc["invBarMc"]["timebarMC"].visible = false;
         mc["invBarMc"]["timebarMC2"].visible = false;
         mc["invBarMc"]["timebarMC3"].visible = false;
         mc["invBarMc"]["invTitle"].text = Central.main.langLib.get(1576) + ":";
         mc["invBarMc"]["gearIcon"].gotoAndStop(curItemType);
         switch(curItemType)
         {
            case this.BTN_WEAPON:
               _inv += 1;
               max_inv = int(Data.INV_SPACE_WEAPON);
               max_bar1 = int(max_inv / 3);
               max_bar2 = max_inv - max_bar1;
               break;
            case this.BTN_CLOTHING:
               _inv += 1;
               max_inv = int(Data.INV_SPACE_BODYSET);
               max_bar1 = int(max_inv / 3);
               max_bar2 = max_inv - max_bar1;
               break;
            case this.BTN_BACKITEM:
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  _inv += 1;
               }
               max_inv = int(Data.INV_SPACE_BACKITEM);
               max_bar1 = int(max_inv / 3);
               max_bar2 = max_inv - max_bar1;
               break;
            case this.BTN_ITEM:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  max_inv = int(Data.INV_SPACE_PREMIUM);
                  max_bar1 = int(max_inv / 3);
                  max_bar2 = max_inv - max_bar1;
               }
               else
               {
                  max_inv = int(Data.INV_SPACE_FREE);
                  max_bar1 = int(max_inv / 3);
                  max_bar2 = max_inv - max_bar1;
               }
               break;
            case this.BTN_ESSENCE:
               max_inv = int(Data.INV_SPACE_ESSENCE);
               max_bar1 = int(max_inv / 3);
               max_bar2 = max_inv - max_bar1;
               break;
            case this.BTN_MATERIAL:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  max_inv = int(Data.INV_SPACE_MATERIAL_PREMIUM);
                  max_bar1 = int(max_inv / 3);
                  max_bar2 = max_inv - max_bar1;
               }
               else
               {
                  max_inv = int(Data.INV_SPACE_MATERIAL_FREE);
                  max_bar1 = int(max_inv / 3);
                  max_bar2 = max_inv - max_bar1;
               }
               break;
            case this.BTN_ACCESSORY:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  max_inv = int(Data.INV_SPACE_ACCESSORY);
                  max_bar1 = int(max_inv / 3);
                  max_bar2 = max_inv - max_bar1;
               }
               else
               {
                  max_inv = int(Data.INV_SPACE_ACCESSORY);
                  max_bar1 = int(max_inv / 3);
                  max_bar2 = max_inv - max_bar1;
               }
         }
         mc["invBarMc"]["invTxt"].text = _inv + "/" + max_inv;
         if(_inv <= max_bar1)
         {
            mc["invBarMc"]["timebarMC"].visible = true;
            mc["invBarMc"]["timebarMC"].scaleX = _inv / max_inv;
         }
         else if(_inv <= max_bar2)
         {
            mc["invBarMc"]["timebarMC2"].visible = true;
            mc["invBarMc"]["timebarMC2"].scaleX = _inv / max_inv;
         }
         else
         {
            mc["invBarMc"]["timebarMC3"].visible = true;
            mc["invBarMc"]["timebarMC3"].scaleX = _inv / max_inv;
         }
         if(_inv >= max_inv)
         {
            mc["invBarMc"]["invMax"].text = Central.main.langLib.get(1577);
         }
      }
      
      private function closeBuyExpiryItem(evt:MouseEvent = null) : void
      {
         this.selectedItemPrice = 0;
         this.selectedItemTotalPrice = 0;
         this.selectedItemAmount = 1;
         this["expiry_quantityMc"].gotoAndStop(Timeline.IDLE);
      }
      
      private function showBuyExpiryItem(evt:MouseEvent) : void
      {
         var btn:MovieClip = MovieClip(evt.currentTarget);
         if(btn.itemdata == null)
         {
            Central.main.showInfo(Central.main.langLib.get(1038));
            return;
         }
         this.selectedExpiryItem = null;
         this.selectedExpiryItem = btn.itemdata;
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
         var quaMc:MovieClip = this["expiry_quantityMc"];
         var i:int = 0;
         this.selectedPriceType = this.PRICE_TYPE_TOKEN;
         for(i = 0; i < 3; i++)
         {
            quaMc["Icon" + i]["dayTxt"].text = "";
            quaMc["Icon" + i]["emblemMc"].gotoAndStop(Timeline.IDLE);
            quaMc["Icon" + i]["lvTxt"].text = "";
            quaMc["Icon" + i]["lockMC"].visible = false;
            GF.removeAllChild(quaMc["Icon" + i]["rewardIcon"]["iconHolder"]);
            GF.removeAllChild(quaMc["Icon" + i]["skillIcon"]["iconHolder"]);
         }
      }
      
      public function onShowBuyExpiryItem(quaMc:MovieClip) : void
      {
         var iconData:Object = null;
         var InvInStr:String = null;
         var CharEquiped:String = null;
         var expiryTime:int = 0;
         Out.debug(this,"onShowBuyExpiryItem");
         quaMc.stop();
         var itemArr:Array = [];
         var i:int = 0;
         var tmp:Array = [];
         var InvItemArr:Array = [];
         var InvCountArr:Array = [];
         if(!quaMc["noBtn"].hasEventListener(MouseEvent.CLICK))
         {
            quaMc["noBtn"].addEventListener(MouseEvent.CLICK,this.closeBuyExpiryItem);
         }
         this.clearBuyExpiryItem();
         itemArr = this.selectedExpiryItem.expiryItemArray;
         Out.debug(this,"onShowBuyExpiryItem :: selectedExpiryItem >> " + itemArr.length);
         quaMc["displayTxt"].text = Central.main.langLib.get(1672)[4];
         for(i = 0; i < itemArr.length; i++)
         {
            iconData = Central.main.toolkit.getDisplayData(String(itemArr[i].id));
            Out.debug(this,"onShowBuyExpiryItem :: rewardIcon >> " + quaMc["Icon" + i]["rewardIcon"]);
            quaMc["Icon" + i]["rewardIcon"].visible = true;
            quaMc["Icon" + i]["skillIcon"].visible = false;
            quaMc["Icon" + i]["rewardIcon"]["iconHolder"].addChild(iconData.mc);
            Central.main.showDynamicTooltip(quaMc["Icon" + i],String("<font size=\'16\'>" + iconData.tooltip + "</font>"));
            quaMc["Icon" + i]["lvTxt"].text = String(iconData.itemData.level);
            switch(this.curItemType)
            {
               case this.BTN_WEAPON:
                  InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
                  CharEquiped = Central.main.getMainChar().getWeapon();
                  InvInStr = InvItemArr.toString();
                  InvInStr += ",";
                  InvCountArr = InvInStr.split(String(iconData.itemData.id) + ",");
                  if(CharEquiped == String(iconData.itemData.id))
                  {
                     InvCountArr.push(CharEquiped);
                  }
                  break;
               case this.BTN_BACKITEM:
                  InvItemArr = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
                  CharEquiped = Central.main.getMainChar().getBackItem();
                  InvInStr = InvItemArr.toString();
                  InvInStr += ",";
                  InvCountArr = InvInStr.split(String(iconData.itemData.id) + ",");
                  if(CharEquiped == String(iconData.itemData.id))
                  {
                     InvCountArr.push(CharEquiped);
                  }
            }
            if(int(InvCountArr.length - 1) >= 1)
            {
               quaMc["Icon" + i]["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ": " + (InvCountArr.length - 1);
            }
            if(iconData.itemData.premium)
            {
               quaMc["Icon" + i]["emblemMc"].gotoAndStop(Timeline.SHOW);
            }
            if(iconData.itemData.level > this.CHAR_LV)
            {
               quaMc["Icon" + i]["lockMC"].visible = true;
               Central.main.disableButton(quaMc["Icon" + i]["btn_pay"],this.showBuySellQuantity,String(iconData.itemData.crystal));
               quaMc["Icon" + i]["btn_pay"].filters = [this.dimFilter];
               quaMc["Icon" + i]["btn_pay"].itemdata = itemArr[i];
            }
            else
            {
               quaMc["Icon" + i]["lockMC"].visible = false;
               Central.main.initButton(quaMc["Icon" + i]["btn_pay"],this.showBuySellQuantity,String(iconData.itemData.crystal));
               quaMc["Icon" + i]["btn_pay"].filters = null;
               quaMc["Icon" + i]["btn_pay"].itemdata = itemArr[i];
            }
            if(iconData.itemData.expiry_hour > 0)
            {
               expiryTime = iconData.itemData.expiry_hour / 24;
               quaMc["Icon" + i]["dayTxt"].text = expiryTime + Central.main.langLib.get(1672)[5];
            }
            else
            {
               quaMc["Icon" + i]["dayTxt"].text = Central.main.langLib.get(1672)[6];
            }
         }
      }
      
      public function onShowGetMorePrestige(_mc:MovieClip) : void
      {
         var mc:MovieClip = this["getMorePrestigeMc"]["panel"];
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hideGetMorePrestige);
         mc["displayTxt"].text = Central.main.langLib.get(1861)[1];
      }
      
      private function hideGetMorePrestige(evt:MouseEvent) : void
      {
         this["getMorePrestigeMc"].gotoAndPlay(Timeline.EXIT);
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
         this.onShow(this);
      }
   }
}

