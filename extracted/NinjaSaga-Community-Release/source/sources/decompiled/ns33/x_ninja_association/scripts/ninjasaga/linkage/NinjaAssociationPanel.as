package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.RankData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class NinjaAssociationPanel extends MovieClip
   {
      
      public static var langLib:MovieClip;
      
      public var claimItemBtn:MovieClip;
      
      public var rankIcon:MovieClip;
      
      public var passportBtn:MovieClip;
      
      public var txt_npc_name:TextField;
      
      public var lbl_ConvertTokentoGold_Title:TextField;
      
      public var convertBtn:MovieClip;
      
      public var lbl_Rank:TextField;
      
      public var goldTxt:TextField;
      
      public var lbl_Name:TextField;
      
      public var characteridTxt:TextField;
      
      public var npcTxt:TextField;
      
      public var card:MovieClip;
      
      public var renameInput:TextField;
      
      public var lbl_NinjaEmblem:TextField;
      
      public var lbl_characterid:TextField;
      
      public var lbl_pet_content:TextField;
      
      public var btnExit:SimpleButton;
      
      public var lbl_bloodline_content:TextField;
      
      public var lbl_Token:TextField;
      
      public var rankTxt:TextField;
      
      public var headHolder:MovieClip;
      
      public var lbl_profile_title:TextField;
      
      public var popClaim:MovieClip;
      
      public var btnApply:MovieClip;
      
      public var crystalTxt:TextField;
      
      public var nameTxt:TextField;
      
      private const CHARACTER_HEAD_SCALING:Number = 4;
      
      private const TIMELINE_BUTTONS:Array = ["passportBtn","exchangeBtn","claimBtn"];
      
      private const HELPS:Array = ["passportHelp","crystalHelp","bloodlineHelp"];
      
      private var claimC:String;
      
      private var MAX_CHARS:int = 16;
      
      private var crystal:uint = 0;
      
      private var connectingAmf:Boolean = false;
      
      private var cardtype:int;
      
      public function NinjaAssociationPanel()
      {
         super();
         addFrameScript(0,this.frame1,55,this.frame56,56,this.frame57,60,this.frame61,65,this.frame66,70,this.frame71);
      }
      
      public function show(param1:String = "show") : void
      {
         this.gotoAndPlay(param1);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function initSharedButtons() : void
      {
         var _loc1_:uint = 0;
         Central.main.initButton(this["passportBtn"],this.Event_passportBtn,ButtonData.HQ_EMBLEM);
         this["txt_npc_name"].text = Central.main.langLib.get(17);
         this["btnExit"].addEventListener(MouseEvent.CLICK,this.hide);
      }
      
      private function Event_passportBtn(param1:MouseEvent) : void
      {
         if(this.currentLabel != Timeline.NA_PASSPORT)
         {
            this.gotoAndStop(Timeline.NA_PASSPORT);
         }
      }
      
      private function Event_exchangeBtn(param1:MouseEvent) : void
      {
         if(this.currentLabel != Timeline.NA_EXCHANGE)
         {
            this.gotoAndStop(Timeline.NA_EXCHANGE);
         }
      }
      
      private function Event_claimBtn(param1:MouseEvent) : void
      {
         this.hide();
         Central.main.loadPopupPanel("popup_4th_claim_code","ninjasaga.linkage.Anni4_ClaimCode");
      }
      
      private function Event_petBtn(param1:MouseEvent) : void
      {
         if(this.currentLabel != Timeline.NA_PET)
         {
            this.gotoAndStop(Timeline.NA_PET);
         }
      }
      
      private function onButtons(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "passportBtn":
               if(this.currentLabel != Timeline.NA_PASSPORT)
               {
                  this.gotoAndStop(Timeline.NA_PASSPORT);
               }
               break;
            case "exchangeBtn":
               if(this.currentLabel != Timeline.NA_EXCHANGE)
               {
                  this.gotoAndStop(Timeline.NA_EXCHANGE);
               }
               break;
            case "claimBtn":
            case "petBtn":
               if(this.currentLabel != Timeline.NA_PET)
               {
                  this.gotoAndStop(Timeline.NA_PET);
               }
         }
      }
      
      private function onShow() : void
      {
         var _loc2_:uint = 0;
         this.stop();
         this["npcTxt"].text = Central.main.langLib.get(13);
         var _loc1_:* = Central.main.getMainChar();
         var _loc3_:MovieClip = _loc1_.getHead();
         _loc3_.scaleX = this.CHARACTER_HEAD_SCALING;
         _loc3_.scaleY = this.CHARACTER_HEAD_SCALING;
         this["headHolder"].addChild(_loc3_);
         this["nameTxt"].text = _loc1_.getData(DBCharacterData.NAME);
         this["characteridTxt"].text = _loc1_.getData(DBCharacterData.ID);
         this["rankIcon"].gotoAndStop(_loc1_.getData(DBCharacterData.RANK));
         this["rankTxt"].text = String(Central.main.langLib.titleTxt(RankData.RANK_MAP[_loc1_.getData(DBCharacterData.RANK)]));
         this["crystalTxt"].text = Account.getAccountBalance();
         if(Account.getAccountType() == Account.FREE)
         {
            Central.main.initButton(this["btnApply"],this.upgradeAccount,ButtonData.HQ_APPLYNOW);
         }
         else
         {
            this["btnApply"].visible = false;
         }
         this["lbl_NinjaEmblem"].text = Central.main.langLib.titleTxt(TitleData.NINJAEMBLEM) + ":";
         this["lbl_Name"].text = Central.main.langLib.titleTxt(TitleData.NAME) + ":";
         this["lbl_characterid"].text = Central.main.langLib.titleTxt(TitleData.CHARACTERID) + ":";
         this["lbl_Rank"].text = Central.main.langLib.titleTxt(TitleData.RANK) + ":";
         this["lbl_Token"].text = Central.main.langLib.titleTxt(TitleData.TOKEN) + ":";
         this.initSharedButtons();
      }
      
      private function showConvertGold(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function onExchange() : void
      {
         this.stop();
         this.initSharedButtons();
         Central.main.initButton(this["convertBtn"],this.showConvertGold,ButtonData.BUYGOLD);
         this["goldTxt"].text = String(Central.main.getMainChar().getGold());
         this["lbl_ConvertTokentoGold_Title"].text = Central.main.langLib.get(1367);
         this["npcTxt"].text = Central.main.langLib.get(1368);
      }
      
      private function onBloodline() : void
      {
         this.stop();
         this["npcTxt"].text = Central.main.langLib.get(21);
         this["lbl_bloodline_content"].text = Central.main.langLib.get(22);
         this.initSharedButtons();
      }
      
      private function onPet() : void
      {
         this.stop();
         this["npcTxt"].text = "You can link your spirit with a creature pet so that they can trust you and assist you in battle. You need to be Level 20 before you can get your own pet.";
         this.initSharedButtons();
      }
      
      private function onClaim() : void
      {
         this.stop();
         this.initSharedButtons();
         this["lbl_profile_title"].text = Central.main.langLib.titleTxt(TitleData.CLAIM);
         this["lbl_ConvertTokentoGold_Title"].text = Central.main.langLib.get(1601)[1];
         this["npcTxt"].text = Central.main.langLib.get(1601)[0];
         this["renameInput"].maxChars = this.MAX_CHARS;
         Central.main.initButton(this["claimItemBtn"],this.claimCode,ButtonData.CLAIMITEM);
      }
      
      private function claimCode(param1:MouseEvent) : void
      {
         if(String(this["renameInput"].text).length <= 0 || String(this["renameInput"].text).length > this.MAX_CHARS || String(this["renameInput"].text).length < this.MAX_CHARS)
         {
            Central.main.showOk(String(Central.main.langLib.get(1318)).replace("10",this.MAX_CHARS));
            this["renameInput"].text = "";
            return;
         }
         this.claimC = this["renameInput"].text;
         var _loc2_:String = Central.main.account.getAccountSessionKey();
         var _loc3_:String = Central.main.getHash(this.claimC);
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 >= Data.INV_SPACE_WEAPON)
         {
            Central.main.showOk(Central.main.langLib.get(1575)[8]);
         }
         else
         {
            _loc4_ = 1;
         }
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 >= Data.INV_SPACE_BACKITEM)
         {
            Central.main.showOk(Central.main.langLib.get(1575)[10]);
         }
         else
         {
            _loc5_ = 1;
         }
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + 6 > Data.INV_SPACE_PREMIUM)
            {
               Central.main.showOk(Central.main.langLib.get(1575)[11]);
               return;
            }
            _loc6_ = 1;
         }
         else
         {
            if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + 6 > Data.INV_SPACE_FREE)
            {
               Central.main.showOk(Central.main.langLib.get(1575)[12]);
               return;
            }
            _loc6_ = 1;
         }
         if(this.claimC != "")
         {
            if(_loc4_ == 1 && _loc5_ == 1 && _loc6_ == 1)
            {
               Central.main.showAmfLoading();
               Central.main.amfClient.service("SpecialReward.molPromotionGift",[_loc2_,_loc3_,this.claimC],this.ClaimItemResponse);
            }
         }
      }
      
      private function ClaimItemResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.result == 1)
            {
               this.cardtype = param1.card_type;
               switch(this.cardtype)
               {
                  case 1:
                  case 5:
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  case 2:
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String("back269"));
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  case 3:
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String("back268"));
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  case 4:
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String("wpn799"));
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  case 6:
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String("back302"));
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  case 7:
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String("back303"));
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  case 8:
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String("wpn867"));
                     _loc2_ = 2;
                     _loc3_ = 0;
                     while(_loc3_ < _loc2_)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item41"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item45"));
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String("item49"));
                        _loc3_++;
                     }
                     if(this["renameInput"].length != 0)
                     {
                        this["popClaim"].gotoAndPlay(Timeline.SHOW);
                     }
                     break;
                  default:
                     Central.main.showOk(Central.main.langLib.get(1601)[3]);
                     this["renameInput"].text = "";
               }
            }
            else
            {
               Central.main.showOk(Central.main.langLib.get(1601)[3]);
               this["renameInput"].text = "";
            }
         }
      }
      
      public function onShowClaim(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         param1.stop();
         if(!param1["panel"]["closeBtn"].hasEventListener(MouseEvent.CLICK))
         {
            param1["panel"]["closeBtn"].addEventListener(MouseEvent.CLICK,this.closeClaimPop);
         }
         _loc2_ = new LoadingMc();
         _loc3_ = new LoadingMc();
         _loc4_ = new LoadingMc();
         _loc5_ = new LoadingMc();
         switch(this.cardtype)
         {
            case 1:
            case 5:
               Item.getItemIcon("item41",_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "x2";
               Item.getItemIcon("item45",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item49",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
               break;
            case 2:
               param1["panel"]["iconGroup"].gotoAndStop("reward2");
               Item.getBackItemIcon(String("back269"),_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "";
               Item.getItemIcon("item41",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item45",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               Item.getItemIcon("item49",_loc5_);
               param1["panel"]["iconGroup"]["iconMC4"]["iconHolder"].addChild(_loc5_);
               param1["panel"]["iconGroup"]["ownTxt4"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String("back269"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc9_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
               break;
            case 3:
               param1["panel"]["iconGroup"].gotoAndStop("reward2");
               Item.getBackItemIcon(String("back268"),_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "";
               Item.getItemIcon("item41",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item45",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               Item.getItemIcon("item49",_loc5_);
               param1["panel"]["iconGroup"]["iconMC4"]["iconHolder"].addChild(_loc5_);
               param1["panel"]["iconGroup"]["ownTxt4"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String("back268"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc9_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
               break;
            case 4:
               param1["panel"]["iconGroup"].gotoAndStop("reward2");
               Item.getWeaponIcon(String("wpn799"),_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "";
               Item.getItemIcon("item41",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item45",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               Item.getItemIcon("item49",_loc5_);
               param1["panel"]["iconGroup"]["iconMC4"]["iconHolder"].addChild(_loc5_);
               param1["panel"]["iconGroup"]["ownTxt4"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String("wpn799"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc9_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
               break;
            case 6:
               param1["panel"]["iconGroup"].gotoAndStop("reward2");
               Item.getBackItemIcon(String("back302"),_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "";
               Item.getItemIcon("item41",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item45",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               Item.getItemIcon("item49",_loc5_);
               param1["panel"]["iconGroup"]["iconMC4"]["iconHolder"].addChild(_loc5_);
               param1["panel"]["iconGroup"]["ownTxt4"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String("back302"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc9_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
               break;
            case 7:
               param1["panel"]["iconGroup"].gotoAndStop("reward2");
               Item.getBackItemIcon(String("back303"),_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "";
               Item.getItemIcon("item41",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item45",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               Item.getItemIcon("item49",_loc5_);
               param1["panel"]["iconGroup"]["iconMC4"]["iconHolder"].addChild(_loc5_);
               param1["panel"]["iconGroup"]["ownTxt4"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,String("back303"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc9_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
               break;
            case 8:
               param1["panel"]["iconGroup"].gotoAndStop("reward2");
               Item.getWeaponIcon(String("wpn867"),_loc2_);
               param1["panel"]["iconGroup"]["iconMC1"]["iconHolder"].addChild(_loc2_);
               param1["panel"]["iconGroup"]["ownTxt1"].text = "";
               Item.getItemIcon("item41",_loc3_);
               param1["panel"]["iconGroup"]["iconMC2"]["iconHolder"].addChild(_loc3_);
               param1["panel"]["iconGroup"]["ownTxt2"].text = "x2";
               Item.getItemIcon("item45",_loc4_);
               param1["panel"]["iconGroup"]["iconMC3"]["iconHolder"].addChild(_loc4_);
               param1["panel"]["iconGroup"]["ownTxt3"].text = "x2";
               Item.getItemIcon("item49",_loc5_);
               param1["panel"]["iconGroup"]["iconMC4"]["iconHolder"].addChild(_loc5_);
               param1["panel"]["iconGroup"]["ownTxt4"].text = "x2";
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,String("wpn867"));
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item41"));
               _loc8_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item45"));
               _loc9_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,String("item49"));
               param1["panel"]["titleTxt"].text = Central.main.langLib.get(1601)[4];
               param1["panel"]["descTxt"].text = Central.main.langLib.get(1601)[2];
         }
         Central.main.initButton(param1.panel["claimOkBtn"],this.closeClaimPop,ButtonData.CONFIRM);
         Central.main.showDynamicTooltip(param1["panel"]["iconGroup"]["iconMC1"],String("<font size=\'16\'>" + _loc6_ + "</font>"));
         Central.main.showDynamicTooltip(param1["panel"]["iconGroup"]["iconMC2"],String("<font size=\'16\'>" + _loc7_ + "</font>"));
         Central.main.showDynamicTooltip(param1["panel"]["iconGroup"]["iconMC3"],String("<font size=\'16\'>" + _loc8_ + "</font>"));
         if(_loc9_ != null)
         {
            Central.main.showDynamicTooltip(param1["panel"]["iconGroup"]["iconMC4"],String("<font size=\'16\'>" + _loc9_ + "</font>"));
         }
      }
      
      private function closeClaimPop(param1:MouseEvent = null) : void
      {
         this.cardtype = 0;
         this["renameInput"].text = "";
         this["popClaim"].gotoAndStop(Timeline.IDLE);
      }
      
      private function upgradeAccount(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function updateConvertedGold(param1:Event) : void
      {
         if(int(this["crystalTxt"].text) > Account.getAccountBalance())
         {
            Central.main.showInfo(Central.main.langLib.get(19));
            this["crystalTxt"].text = this.crystal;
            return;
         }
         this.crystal = int(this["crystalTxt"].text);
         this["goldTxt"].text = int(this["crystalTxt"].text) * Data.CRYSTAL_TO_GOLD_RATE;
         this["totalGoldTxt"].text = Central.main.langLib.titleTxt(TitleData.TOTAL) + ":" + String(Central.main.getMainChar().getGold() + int(this["crystalTxt"].text) * Data.CRYSTAL_TO_GOLD_RATE);
      }
      
      private function confirmExchange(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(int(this["crystalTxt"].text) <= 0)
         {
            Central.main.showInfo(Central.main.langLib.get(18));
            return;
         }
         if(int(this["crystalTxt"].text) > Account.getAccountBalance())
         {
            Central.main.showInfo(Central.main.langLib.get(19));
            return;
         }
         if(!this.connectingAmf)
         {
            this.connectingAmf = true;
            Central.main.showAmfLoading();
            this.crystal = int(this["crystalTxt"].text);
            _loc2_ = Central.main.getHash(String(this.crystal));
            Central.main.amfClient.service("CharacterDAO.convertCrystal",[Account.getAccountSessionKey(),int(this["crystalTxt"].text),_loc2_,Central.main.updateSequence()],this.onExchangeResult);
         }
      }
      
      private function onExchangeResult(param1:Object) : void
      {
         var _loc2_:String = null;
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(param1.error));
            return;
         }
         if(String(param1.status) == AMFData.STATUS_SUCCESS)
         {
            Central.main.showInfo(this.crystal + " " + Central.main.langLib.get(20));
            Central.main.getMainChar().updateData(DBCharacterData.GOLD,this.crystal * 20 + Central.main.getMainChar().getGold());
            Account.balance = Account.getAccountBalance() - this.crystal;
            _loc2_ = "";
            if(this.crystal <= 50)
            {
               _loc2_ = "1-50";
            }
            else if(this.crystal <= 100)
            {
               _loc2_ = "51-100";
            }
            else if(this.crystal <= 200)
            {
               _loc2_ = "101-200";
            }
            else if(this.crystal <= 400)
            {
               _loc2_ = "201-400";
            }
            else if(this.crystal <= 1000)
            {
               _loc2_ = "401-1000";
            }
            else if(this.crystal <= 5000)
            {
               _loc2_ = "1001-5000";
            }
            else
            {
               _loc2_ = "5000+";
            }
            Central.main.tracking.trackSale(Central.main.tracking.SALE_CONVERT_TOKEN,_loc2_,this.crystal);
            this.crystal = 0;
            this["crystalTxt"].text = "0";
            this.onExchange();
            Central.main.hideAmfLoading();
            this.connectingAmf = false;
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame56() : *
      {
         this.onShow();
      }
      
      internal function frame57() : *
      {
         this.onExchange();
      }
      
      internal function frame61() : *
      {
         this.onBloodline();
      }
      
      internal function frame66() : *
      {
         this.onPet();
      }
      
      internal function frame71() : *
      {
         this.onClaim();
      }
   }
}

