package ninjasaga.linkage
{
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.RankData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class PetShop extends MovieClip
   {
      
      public static const TL_BUY_PET:String = "buy_pet";
      
      public static const TL_PET_TRAINING:String = "pet_training";
      
      public static const TL_LOCKED:String = "locked";
      
      public var lbl_please_select:TextField;
      
      public var getMoreBtn:MovieClip;
      
      public var buyPetBtn:SimpleButton;
      
      public var contentMc:MovieClip;
      
      public var convertBtn:MovieClip;
      
      public var ratingMc:MovieClip;
      
      public var goldTxt:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var skill_1:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var petTrainingBtn:SimpleButton;
      
      public var lbl_lv_limit:TextField;
      
      public var btn_faq:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var crystalTxt:TextField;
      
      private var LimitedArr:Array = [];
      
      public var Public_petSkillData:Array;
      
      private const ITEM_PER_PAGE:uint = 10;
      
      private var selectedPetType:uint;
      
      private var curBtnName:String;
      
      private var curPetTypeBtn:MovieClip;
      
      private var curItemList:Object;
      
      private var selectedItem:Object;
      
      private var selectedItemButton:MovieClip;
      
      private var totalPage:uint;
      
      private var curPage:uint = 1;
      
      private var handlingItem:String;
      
      private var connectingAmf:Boolean = false;
      
      private var petStorage:HashMap = new HashMap();
      
      private var support_pt:Array = [{
         "x":0,
         "y":0
      },{
         "x":9,
         "y":6
      },{
         "x":30,
         "y":17
      },{
         "x":50,
         "y":29
      }];
      
      private var attack_pt:Array = [{
         "x":0,
         "y":0
      },{
         "x":0,
         "y":-10
      },{
         "x":0,
         "y":-34
      },{
         "x":0,
         "y":-58
      }];
      
      private var defend_pt:Array = [{
         "x":0,
         "y":0
      },{
         "x":-8,
         "y":6
      },{
         "x":-30,
         "y":17
      },{
         "x":-50,
         "y":29
      }];
      
      private var frame:String;
      
      public function PetShop()
      {
         addFrameScript(0,this.frame1,15,this.frame16,18,this.frame19,21,this.frame22,22,this.frame23);
         super();
         this.tabEnabled = false;
         switch(AppData.type)
         {
            case AppData.FB:
            case AppData.MP:
            case AppData.OK:
               break;
            case AppData.YM:
               this.LimitedArr = [];
               break;
            case AppData.RR:
               this.LimitedArr = [];
         }
      }
      
      public function show() : void
      {
         this.gotoBuyPet();
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function gotoBuyPet(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(TL_BUY_PET);
      }
      
      private function gotoPetTraining(param1:MouseEvent) : void
      {
         this.gotoAndStop(TL_PET_TRAINING);
      }
      
      private function onInit() : void
      {
         this.stop();
         this["buyPetBtn"].addEventListener(MouseEvent.CLICK,this.gotoBuyPet);
         this["petTrainingBtn"].visible = false;
      }
      
      private function onBuyPet() : void
      {
         this.stop();
         this["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         var _loc1_:MovieClip = this["contentMc"];
         this.clearDescription();
         this.curPage = 1;
         this.curBtnName = null;
         this.curItemList = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
         _loc1_["allBtn"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         _loc1_["offensiveBtn"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         _loc1_["defensiveBtn"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         _loc1_["supportiveBtn"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         _loc1_["allBtn"]["lbl_all"].text = Central.main.langLib.titleTxt(TitleData.ALL);
         _loc1_["offensiveBtn"]["lbl_offensive"].text = Central.main.langLib.titleTxt(TitleData.OFFENSIVE);
         _loc1_["defensiveBtn"]["lbl_defensive"].text = Central.main.langLib.titleTxt(TitleData.DEFENSIVE);
         _loc1_["supportiveBtn"]["lbl_supportive"].text = Central.main.langLib.titleTxt(TitleData.SUPPORTIVE);
         _loc1_["premiumTxt"].text = Central.main.langLib.get(97);
         _loc1_["lbl_nameTxt"].text = Central.main.langLib.titleTxt(TitleData.NAME);
         _loc1_["lbl_goldTxt"].text = Central.main.langLib.titleTxt(TitleData.GOLD);
         _loc1_["lbl_tokenTxt"].text = Central.main.langLib.titleTxt(TitleData.TOKEN);
         this.updateGoldDisplay();
         _loc1_["allBtn"].dispatchEvent(new MouseEvent(MouseEvent.CLICK));
      }
      
      private function onPetTraining() : void
      {
         this.stop();
         this.curPage = 1;
         this.curBtnName = null;
         this.curItemList = Central.main.WEAPON_DATA;
         var _loc1_:MovieClip = this["sellMc"];
         _loc1_["btnWeapon"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         _loc1_["btnBodySet"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         _loc1_["itemBtn"].addEventListener(MouseEvent.CLICK,this.changeItemList);
         this.updateGoldDisplay();
         _loc1_["btnWeapon"].dispatchEvent(new MouseEvent(MouseEvent.CLICK));
      }
      
      private function onLocked() : void
      {
         this.stop();
         this["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         this["lbl_lv_limit"].text = Central.main.langLib.get(98);
         Central.main.initButton(this["btn_faq"],this.gotoFAQ,ButtonData.FAQ);
      }
      
      private function gotoFAQ(param1:MouseEvent) : void
      {
         Central.main.gotoURL(Data.FAQ_URL_PET,"_blank");
      }
      
      private function showConvertGold(param1:MouseEvent) : *
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function changeItemList(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         var _loc3_:MovieClip = this["contentMc"];
         if(_loc2_ != this.curBtnName)
         {
            if(this.curPetTypeBtn)
            {
               this.curPetTypeBtn.gotoAndStop("select");
            }
            this.curBtnName = _loc2_;
            this.curPetTypeBtn = param1.currentTarget as MovieClip;
            this.curPetTypeBtn.gotoAndStop("unselect");
            switch(_loc2_)
            {
               case "allBtn":
                  this.selectedPetType = 0;
                  break;
               case "offensiveBtn":
                  this.selectedPetType = 1;
                  break;
               case "defensiveBtn":
                  this.selectedPetType = 2;
                  break;
               case "supportiveBtn":
                  this.selectedPetType = 3;
            }
            this.curPage = 1;
            this.updateItemList();
         }
      }
      
      private function updateItemList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         var _loc4_:String = null;
         var _loc5_:uint = 0;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         this.clearItemList();
         var _loc8_:MovieClip = this["contentMc"];
         var _loc9_:uint = 0;
         var _loc10_:Array = [];
         switch(this.currentLabel)
         {
            case TL_BUY_PET:
               _loc5_ = 0;
               _loc6_ = Central.main.PET_DATA.toArray();
               _loc1_ = 0;
               while(_loc1_ < _loc6_.length)
               {
                  if((this.selectedPetType == 0 || _loc6_[_loc1_].type == this.selectedPetType) && Boolean(_loc6_[_loc1_].vendor))
                  {
                     if(_loc6_[_loc1_].id != "94")
                     {
                        _loc10_.push(_loc6_[_loc1_]);
                     }
                  }
                  if((this.selectedPetType == 0 || _loc6_[_loc1_].type == this.selectedPetType) && this.LimitedArr.indexOf(_loc6_[_loc1_].id) >= 0)
                  {
                     _loc10_.push(_loc6_[_loc1_]);
                  }
                  _loc1_++;
               }
               _loc5_ = _loc10_.length;
               this.totalPage = Math.ceil(_loc5_ / this.ITEM_PER_PAGE);
               _loc3_ = this.curPage * this.ITEM_PER_PAGE;
               if(_loc5_ < _loc3_)
               {
                  _loc3_ = _loc5_;
               }
               _loc9_ = 1;
               _loc1_ = 0;
               _loc10_.sortOn(["token","gold"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
               _loc1_ = (this.curPage - 1) * this.ITEM_PER_PAGE;
               while(_loc1_ < _loc3_)
               {
                  _loc2_ = _loc8_["item_" + _loc9_];
                  _loc2_.item = _loc10_[_loc1_];
                  _loc2_["nameTxt"].text = _loc2_.item.name;
                  if(_loc2_.item.premium)
                  {
                     _loc2_["ninjaEmblem"].gotoAndStop(2);
                  }
                  if(Central.main.getMainChar().hasPet(_loc2_.item.clsName))
                  {
                     _loc2_["msgTxt"].text = Central.main.langLib.get(99);
                     this["contentMc"]["buyBtn"].visible = false;
                     Central.main.showDynamicTooltip(_loc2_,String("<font size=\'16\'>" + Central.main.langLib.get(99) + "</font>"));
                  }
                  else
                  {
                     MovieClipButton.enableButton(_loc2_);
                     _loc2_.addEventListener(MouseEvent.CLICK,this.onSelectItem);
                     _loc7_ = "";
                     if(int(Central.main.getMainChar().getData(DBCharacterData.RANK)) < RankData.CHUNIN || Central.main.getMainChar().getLevel() < 20)
                     {
                        _loc2_["limitTxt"].text = String(Central.main.langLib.get(1649)[53]);
                        this["contentMc"]["buyBtn"].visible = false;
                        _loc7_ = Central.main.langLib.get(1649)[53];
                     }
                     else if(this.LimitedArr.indexOf(_loc2_.item.id) >= 0)
                     {
                        _loc2_["limitTxt"].text = String(Central.main.langLib.get(1605)[5]);
                        this["contentMc"]["buyBtn"].visible = false;
                        _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_PET,_loc2_.item.id,"limit");
                     }
                     else
                     {
                        _loc2_["goldTxt"].text = _loc2_.item.gold;
                        _loc2_["crystalTxt"].text = _loc2_.item.token;
                        _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_PET,_loc2_.item.id);
                     }
                     Central.main.showDynamicTooltip(_loc2_,String("<font size=\'16\'>" + _loc7_ + "</font>"));
                  }
                  _loc9_++;
                  _loc1_++;
               }
         }
         _loc8_["pageTxt"].text = this.curPage + " / " + this.totalPage;
         _loc8_["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         _loc8_["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function clearItemList() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:uint = 0;
         _loc2_ = 1;
         while(_loc2_ <= this.ITEM_PER_PAGE)
         {
            _loc1_ = this["contentMc"]["item_" + _loc2_];
            MovieClipButton.highlight(_loc1_,false);
            _loc1_["ninjaEmblem"].gotoAndStop(1);
            _loc1_["nameTxt"].text = "";
            _loc1_["goldTxt"].text = "";
            _loc1_["crystalTxt"].text = "";
            _loc1_["msgTxt"].text = "";
            _loc1_["limitTxt"].text = "";
            _loc1_.alpha = 1;
            MovieClipButton.disableButton(_loc1_);
            if(_loc1_.hasEventListener(MouseEvent.CLICK))
            {
               _loc1_.removeEventListener(MouseEvent.CLICK,this.onSelectItem);
            }
            _loc2_++;
         }
      }
      
      private function onSelectItem(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         MovieClipButton.highlight(this.selectedItemButton,false);
         this.selectedItemButton = _loc2_;
         MovieClipButton.highlight(_loc2_);
         this.selectedItem = _loc2_.item;
         this.showDescription();
      }
      
      private function showDescription() : void
      {
         this.onShowDescription();
         GF.removeAllChild(this.ratingMc);
         var _loc1_:Shape = new Shape();
         _loc1_.graphics.beginFill(16711680,0.4);
         _loc1_.graphics.moveTo(this.attack_pt[this.selectedItem.attack_rate].x,this.attack_pt[this.selectedItem.attack_rate].y);
         _loc1_.graphics.lineTo(this.defend_pt[this.selectedItem.defend_rate].x,this.defend_pt[this.selectedItem.defend_rate].y);
         _loc1_.graphics.lineTo(this.support_pt[this.selectedItem.support_rate].x,this.support_pt[this.selectedItem.support_rate].y);
         _loc1_.graphics.moveTo(this.attack_pt[this.selectedItem.attack_rate].x,this.attack_pt[this.selectedItem.attack_rate].y);
         this.ratingMc.addChild(_loc1_);
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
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
      
      public function onShowDescription() : void
      {
         var _loc1_:MovieClip = this["contentMc"];
         _loc1_["itemNameTxt"].text = this.selectedItem.name;
         if(this.selectedItem.premium)
         {
            _loc1_["ninjaEmblem"].gotoAndStop(2);
            _loc1_["premiumTxt"].visible = true;
         }
         else
         {
            _loc1_["ninjaEmblem"].gotoAndStop(1);
            _loc1_["premiumTxt"].visible = false;
         }
         this.previewItem(null);
         if(int(Central.main.getMainChar().getData(DBCharacterData.RANK)) < RankData.CHUNIN || Central.main.getMainChar().getLevel() < 20)
         {
            _loc1_["buyBtn"].visible = false;
            _loc1_["itemDescriptionTxt"].text = String(Central.main.langLib.get(1649)[53]);
         }
         else if(this.LimitedArr.indexOf(this.selectedItem.id) >= 0)
         {
            _loc1_["buyBtn"].visible = false;
            _loc1_["itemDescriptionTxt"].text = String(Central.main.langLib.get(1605)[5]);
         }
         else
         {
            _loc1_["buyBtn"].visible = true;
            _loc1_["itemDescriptionTxt"].text = this.selectedItem.description;
         }
         Central.main.initButton(_loc1_["buyBtn"],this.buyItem,ButtonData.BUY);
      }
      
      private function clearDescription() : void
      {
         var _loc1_:MovieClip = this["contentMc"];
         _loc1_["itemNameTxt"].text = "";
         _loc1_["itemDescriptionTxt"].text = "";
         _loc1_["ninjaEmblem"].gotoAndStop(1);
         _loc1_["premiumTxt"].visible = false;
         _loc1_["previewBtn"].visible = false;
         _loc1_["previewBtn"].removeEventListener(MouseEvent.CLICK,this.previewItem);
         _loc1_["buyBtn"].visible = false;
         _loc1_["buyBtn"].removeEventListener(MouseEvent.CLICK,this.buyItem);
      }
      
      private function previewItem(param1:MouseEvent) : void
      {
         var _loc2_:* = null;
         if(this.petStorage.containsKey(this.selectedItem.id))
         {
            this.previewLoadFinish();
         }
         else
         {
            _loc2_ = "swf/pets/" + this.selectedItem.swfName + ".swf";
            Central.main.loadSwf([_loc2_],this.previewLoadFinish,null,Central.main.langLib.get(100) + " " + this.selectedItem.name);
         }
      }
      
      private function previewLoadFinish(param1:Object = null) : void
      {
         var _loc2_:* = null;
         if(param1)
         {
            _loc2_ = "swf/pets/" + this.selectedItem.swfName + ".swf";
            this.petStorage.insert(this.selectedItem.id,param1[_loc2_]);
         }
         var _loc3_:MovieClip = this["contentMc"];
         GF.removeAllChild(_loc3_["petDisplayHolder"]);
         _loc3_["petDisplayHolder"].addChild(GF.getAsset(this.petStorage.find(this.selectedItem.id),"StaticFullBody"));
         this.refreshPetSkill();
      }
      
      private function updateGoldDisplay() : void
      {
         this["goldTxt"].text = String(Central.main.getMainChar().getGold());
         this["crystalTxt"].text = String(Account.getAccountBalance());
         if(!this["getMoreBtn"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(this["getMoreBtn"],this.showPaymentGateway);
         }
         if(!this["convertBtn"].hasEventListener(MouseEvent.CLICK))
         {
            Central.main.initButton(this["convertBtn"],this.showConvertGold);
         }
      }
      
      private function refreshPetSkill() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:MovieClip = this["contentMc"];
         var _loc5_:* = this.petStorage.find(this.selectedItem.id);
         var _loc6_:* = GF.getAsset(_loc5_,this.selectedItem.clsName);
         var _loc7_:Array = _loc6_.skillData;
         this.Public_petSkillData = _loc7_;
         _loc1_ = 1;
         while(_loc1_ <= 6)
         {
            _loc2_ = _loc4_["skill_" + String(_loc1_)];
            GF.removeAllChild(_loc2_["holder"]);
            _loc2_.gotoAndStop(1);
            _loc2_.buttonMode = false;
            _loc2_["trainTxt"].text = "";
            _loc4_["skill_" + String(_loc1_) + "_lvTxt"].text = "";
            Central.main.hideDynamicTooltip(_loc2_);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc7_.length)
         {
            _loc2_ = _loc4_["skill_" + String(_loc1_ + 1)];
            _loc4_["skill_" + String(_loc1_ + 1) + "_lvTxt"].text = "Lv " + String(_loc7_[_loc1_].level);
            _loc2_["holder"].addChild(GF.getAsset(_loc5_,_loc7_[_loc1_].cls));
            _loc2_.gotoAndStop("enable");
            _loc4_["skill_" + String(_loc1_ + 1)].filters = null;
            _loc3_ = String("<font size=\'16\'>" + this.Public_petSkillData[_loc1_].description + "</font>");
            Central.main.showDynamicTooltip(_loc2_,_loc3_);
            _loc1_++;
         }
      }
      
      private function buyItem(param1:MouseEvent) : void
      {
         if(this.LimitedArr.indexOf(this.selectedItem.id) >= 0)
         {
            Central.main.showOk(String(Central.main.langLib.get(1619)[23]),new Function());
            return;
         }
         if(Account.getAccountBalance() < this.selectedItem.token)
         {
            Central.main.showInfo(Central.main.langLib.get(53));
            return;
         }
         if(!Central.main.getMainChar().hasEnoughGold(this.selectedItem.gold))
         {
            Central.main.showInfo(Central.main.langLib.get(52));
            return;
         }
         if(this.selectedItem.premium)
         {
            if(Central.main.account.getAccountType() != Central.main.account.PREMIUM)
            {
               Central.main.showUpgradeAccount(Central.main.langLib.get(1449),"Pet");
               return;
            }
            Central.main.provision();
         }
         if(Central.main.getMainChar().pets.length + 1 > Data.INV_PETS_MAXNUM)
         {
            Central.main.showInfo(Central.main.langLib.get(1834)[0]);
            return;
         }
         Central.main.showAmfLoading();
         this.amfBuyItem(this.selectedItem.id);
      }
      
      private function buyItemSuccess() : void
      {
      }
      
      private function sellItem(param1:MouseEvent) : void
      {
      }
      
      private function sellItemSuccess() : void
      {
      }
      
      private function amfBuyItem(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         if(!this.connectingAmf)
         {
            _loc2_ = this["contentMc"];
            _loc2_["buyBtn"].visible = false;
            _loc2_["buyBtn"].removeEventListener(MouseEvent.CLICK,this.buyItem);
            this.connectingAmf = true;
            this.handlingItem = param1;
            Central.main.amfClient.service("CharacterDAO.buyPet",[Account.getAccountSessionKey(),this.handlingItem,this.selectedItem.name,AppData.lang],this.onAmfBuyItemResult);
         }
      }
      
      private function onAmfBuyItemResult(param1:Object) : void
      {
         var petData:Object = null;
         var swfToLoad:Array = null;
         var playerPet:* = undefined;
         var priceVal:int = 0;
         var result:Object = param1;
         if(String(result.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(result.error));
            return;
         }
         petData = result.result as Object;
         if(petData)
         {
            if(petData.equipped)
            {
               playerPet = Central.main.dataParser.parsePetData(petData,true);
               Central.main.getMainChar().deactivatePet();
               Central.main.getMainChar().initPet(playerPet,petData.swfName,petData.clsName);
               swfToLoad = [];
               swfToLoad.push("swf/pets/" + Central.main.getMainChar().pet.swfName + ".swf");
               Central.sns.publishFeed(SNSData.FEED_PET,Central.main.getMainChar().pet.getCharacterName(),Central.main.getMainChar().pet.swfName);
            }
         }
         Central.main.getMainChar().updateGold(0 - this.selectedItem.gold);
         Account.balance = Account.getAccountBalance() - this.selectedItem.token;
         if(int(this.selectedItem.token) > 0)
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectedItem.id,Central.main.tracking.SALE_PET,"",this.selectedItem.token);
         }
         if(int(this.selectedItem.gold) > 0)
         {
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE_GOLD,this.selectedItem.id,Central.main.tracking.SALE_PET,"",this.selectedItem.gold);
         }
         this.updateGoldDisplay();
         Central.main.updateMenu();
         Central.main.hideAmfLoading();
         this.connectingAmf = false;
         try
         {
            priceVal = 0;
            if(int(this.selectedItem.token) > 0)
            {
               priceVal = int(this.selectedItem.token);
            }
            if(int(this.selectedItem.gold) > 0)
            {
               priceVal = int(this.selectedItem.gold);
            }
            if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.SALE_PET,this.handlingItem,Central.main.tracking.TRACK_PREMIUM,"",priceVal);
            }
            else
            {
               Central.main.tracking.generalTrack(Central.main.tracking.SALE_PET,this.handlingItem,Central.main.tracking.TRACK_FREE,"",priceVal);
            }
            if(Central.main.getMainChar().getLevel() >= 1 || Central.main.getMainChar().getLevel() <= 80)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.SALE_PET,Central.main.getMainChar().getLevel(),"Level");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"SALE_PET >> " + err.message);
         }
         if(swfToLoad)
         {
            Central.main.loadSwf(swfToLoad,this.loadPetFinish,null,Central.main.langLib.get(102));
         }
         else
         {
            this.loadPetFinish();
         }
      }
      
      private function loadPetFinish(param1:Object = null) : void
      {
         if(param1)
         {
            Out.debug(this,"loadPetFinish path=" + "swf/pets/" + Central.main.getMainChar().pet.swfName + ".swf");
            Central.main.getMainChar().pet.loadedSwf = param1["swf/pets/" + Central.main.getMainChar().pet.swfName + ".swf"];
         }
         Central.main.showInfo(Central.main.langLib.get(103) + this.selectedItem.name + "!");
         this.updateItemList();
      }
      
      private function amfSellItem(param1:String) : void
      {
      }
      
      private function onAmfSellItemResult(param1:Object) : void
      {
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame16() : *
      {
         stop();
         this.onInit();
      }
      
      internal function frame19() : *
      {
         this.onBuyPet();
      }
      
      internal function frame22() : *
      {
         stop();
      }
      
      internal function frame23() : *
      {
         stop();
         this.onLocked();
      }
   }
}

