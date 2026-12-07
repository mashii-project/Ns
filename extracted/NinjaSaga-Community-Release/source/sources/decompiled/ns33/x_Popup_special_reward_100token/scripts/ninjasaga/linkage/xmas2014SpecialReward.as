package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol49")]
   public class xmas2014SpecialReward extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var langArr:Array = new Array();
      
      private var reward:String;
      
      private var param:String;
      
      private var serfun:String;
      
      private var giftObj:Object;
      
      private var giftToken:int = 0;
      
      public function xmas2014SpecialReward()
      {
         super();
         addFrameScript(0,this.frame1,6,this.frame7,8,this.frame9,28,this.frame29);
      }
      
      public function show() : void
      {
         var length:int = int(Central.main.onceGift.length);
         this.giftObj = Central.main.onceGift[length - Central.main.onceGiftLeft];
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow() : void
      {
         var iconData:Object = null;
         var mc:MovieClip = this["panel"];
         this.langArr = Central.main.langLib.get(1892);
         this.reward = this.giftObj.reward[0];
         if(this.giftObj.param_1 != null)
         {
            this.param = this.giftObj.param_1;
         }
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         if(this.giftObj.title_zh)
         {
            mc["titleTxt"].text = AppData.lang == AppData.ZH ? this.giftObj.title_zh : this.giftObj.title_en;
         }
         else
         {
            mc["titleTxt"].text = this.langArr[0];
         }
         if(AppData.lang == AppData.ZH)
         {
            mc["desTxt"].text = this.giftObj.description_zh;
         }
         else
         {
            mc["desTxt"].text = this.giftObj.description_en;
         }
         var itemData:Array = this.reward.split("_");
         iconData = Central.main.toolkit.getDisplayData(itemData[0] + itemData[1]);
         if(itemData[2])
         {
            mc["IconMc2_0"]["amountTxt"].text = itemData[2];
         }
         else
         {
            mc["IconMc2_0"]["amountTxt"].text = "";
         }
         mc["IconMc2_0"]["rewardIcon"]["iconHolder"].addChild(iconData.mc);
         Central.main.showDynamicTooltip(mc["IconMc2_0"],String("<font size=\'16\'>" + iconData.tooltip + "</font>"));
         if(this.reward.indexOf("hair") >= 0)
         {
            if(Central.main.toolkit.hasItem(itemData[0] + itemData[1]))
            {
               mc["claimBtn2"].visible = false;
            }
         }
         Central.main.initButton(mc["claimBtn2"],this.confirm,ButtonData.CLAIM);
         mc["claimBtn2"].filters = null;
      }
      
      private function confirm(evt:MouseEvent = null) : void
      {
         this.serfun = this.giftObj.server_func;
         var tmp:Array = this.reward.split("_");
         Central.main.showAmfLoading();
         if(this.giftObj.param_1 != null)
         {
            Central.main.amfClient.service(this.serfun,[Account.getAccountSessionKey(),this.param],this.getStatusResponse);
         }
         else
         {
            Central.main.amfClient.service(this.serfun,[Account.getAccountSessionKey()],this.getStatusResponse);
         }
      }
      
      private function getStatusResponse(response:Object) : void
      {
         var iconData:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            iconData = Central.main.toolkit.getDisplayData(this.reward.replace("_",""));
            Central.main.updateMenu();
            --Central.main.onceGiftLeft;
            ++Central.main.thisonceGift;
            this.gotoAndPlay(Timeline.EXIT);
            Central.main.removeEventPopupPanel();
            Central.main.proc.streamStartEvents();
         }
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         --Central.main.onceGiftLeft;
         ++Central.main.thisonceGift;
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.removeEventPopupPanel();
         Central.main.proc.streamStartEvents();
      }
      
      private function checkInvFull(i:String) : Boolean
      {
         switch(i)
         {
            case "wpn":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 < Data.INV_SPACE_WEAPON)
               {
                  return true;
               }
               return false;
               break;
            case "set":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length < Data.INV_SPACE_BODYSET)
               {
                  return true;
               }
               return false;
               break;
            case "back":
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 < Data.INV_SPACE_BACKITEM)
                  {
                     return true;
                  }
                  return false;
               }
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length < Data.INV_SPACE_BACKITEM)
               {
                  return true;
               }
               return false;
               break;
            case "item":
               if(Account.getAccountType() == Account.FREE)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length < Data.INV_SPACE_FREE)
                  {
                     return true;
                  }
                  return false;
               }
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length < Data.INV_SPACE_PREMIUM)
               {
                  return true;
               }
               return false;
               break;
            case "essence":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length < Data.INV_SPACE_ESSENCE)
               {
                  return true;
               }
               return false;
               break;
            case "pet":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().pets.length < Data.INV_SPACE_PET_PREMIUM)
                  {
                     return true;
                  }
                  return false;
               }
               if(Central.main.getMainChar().pets.length < Data.INV_SPACE_PET_FREE)
               {
                  return true;
               }
               return false;
               break;
            default:
               return true;
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame7() : *
      {
         this.onShow();
      }
      
      internal function frame9() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

