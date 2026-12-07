package ninjasaga.linkage.panel
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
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
   import ninjasaga.data.TokenData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class StyleShop extends MovieClip
   {
      
      public var displayMc_12:MovieClip;
      
      public var getMoreBtn:MovieClip;
      
      public var displayMc_7:MovieClip;
      
      public var convertBtn:MovieClip;
      
      public var displayMc_10:MovieClip;
      
      public var displayMc_6:MovieClip;
      
      public var pageTxt:TextField;
      
      public var displayMc_11:MovieClip;
      
      public var displayMc_5:MovieClip;
      
      public var lbl_hairShop:TextField;
      
      public var goldTxt:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var displayMc_4:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var equipBtn:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var btnColorskin:MovieClip;
      
      public var btnHair:MovieClip;
      
      public var lbl_SkinColor:TextField;
      
      public var getBtn:MovieClip;
      
      public var nextPageBtn:SimpleButton;
      
      public var charMc:MovieClip;
      
      public var btnSubmit:MovieClip;
      
      public var hairColorMc:MovieClip;
      
      public var displayMc_9:MovieClip;
      
      public var displayMc_8:MovieClip;
      
      public var lbl_hairColour:TextField;
      
      public var tokenTxt:TextField;
      
      public var colorPriceMc:MovieClip;
      
      public var skinColorMc:MovieClip;
      
      public var txt_npc:TextField;
      
      public var displayMc_3:MovieClip;
      
      public var lbl_colorRequire:TextField;
      
      public var displayMc_2:MovieClip;
      
      public var displayMc_1:MovieClip;
      
      public var prevPageBtn:SimpleButton;
      
      private var dimFilter:ColorMatrixFilter;
      
      public var isSave:Boolean = false;
      
      public var selectedHair:Object;
      
      public var hairColor:Array;
      
      public var skinColor:Number;
      
      public var changedHair:String;
      
      public var changedHairColor:uint;
      
      public var changedSkinColor:uint;
      
      private var hairAvailable:Array;
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var selectHairId:String = null;
      
      private var orgHairColor:Array;
      
      private var orgSkinColor:Number;
      
      public var invHair:Array;
      
      public var hairData:Object;
      
      public var MSG_UPGRADE_ACCOUNT:String;
      
      public var curGender:int;
      
      public function StyleShop()
      {
         addFrameScript(0,this.frame1,17,this.frame18,22,this.frame23);
         this.dimFilter = CreateFilter.getSaturationFilter(0);
         this.MSG_UPGRADE_ACCOUNT = Central.main.langLib.get(24);
         this.curGender = int(Central.main.getMainChar().getGender());
         super();
         this.stop();
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SystemData.getHairData",[Central.main.account.getAccountSessionKey(),AppData.lang],this.getHairDataResponse);
      }
      
      public function hide(param1:MouseEvent) : void
      {
         Central.main.getMainChar().customizeCharacter();
         Central.panel.getInstance().hide(this);
      }
      
      private function gotoShow(param1:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function getInvHair() : void
      {
         this.invHair = Central.main.getMainChar().getInventory(InventoryData.TYPE_HAIR);
         if(this.invHair.length <= 0)
         {
            Central.main.amfClient.service("CharacterManagement.getInvHair",[Central.main.account.getAccountSessionKey()],this.getInvHairResponse);
         }
         else
         {
            this.gotoShow();
            Central.main.hideAmfLoading();
         }
      }
      
      private function getHairDataResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.dataParser.parseHairData(param1.hair_data);
            this.getInvHair();
         }
      }
      
      private function getInvHairResponse(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = param1.inv_hair as Array;
            this.invHair = _loc2_;
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,"hair" + _loc2_[_loc3_]);
               _loc3_++;
            }
            this.gotoShow();
         }
      }
      
      public function updateGoldDisplay() : void
      {
         this["goldTxt"].text = String(Central.main.getMainChar().getGold());
         this["tokenTxt"].text = String(Central.main.account.getAccountBalance());
         Central.main.initButton(this["convertBtn"],Central.main.gotoPaymentGateway);
         Central.main.initButton(this["getMoreBtn"],Central.main.gotoPaymentGateway);
      }
      
      private function seeHair(param1:MouseEvent = null) : void
      {
         Central.main.getMainChar().changeHairColor(this.orgHairColor);
         Central.main.getMainChar().changeSkinColor(this.orgSkinColor);
         this.clearButton();
         this.isSave = false;
         this.gotoAndStop("hair");
      }
      
      private function seeColor(param1:MouseEvent = null) : void
      {
         Central.main.getMainChar().changeHair(Central.main.getMainChar().getHair());
         this.isSave = false;
         this.clearHairDisplay();
         this.colorFilters();
         this.gotoAndStop("color");
      }
      
      private function colorFilters() : void
      {
         if(!this.isSave)
         {
            this["equipBtn"].filters = [this.dimFilter];
            this["getBtn"].filters = [this.dimFilter];
            Central.main.disableButton(this["equipBtn"],this.saveCharacter,ButtonData.SAVE);
            Central.main.disableButton(this["getBtn"],this.saveCharacter,ButtonData.GETNOW);
         }
         else
         {
            this["equipBtn"].filters = null;
            this["getBtn"].filters = null;
            Central.main.initButton(this["equipBtn"],this.saveCharacter,ButtonData.SAVE);
            Central.main.initButton(this["getBtn"],this.saveCharacter,ButtonData.GETNOW);
         }
      }
      
      private function onShowcolor() : void
      {
         this.stop();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         this["btnSubmit"].visible = false;
         var _loc1_:* = Central.main.getMainChar();
         this.hairColor = _loc1_.getHairColor();
         this.skinColor = _loc1_.getSkinColor();
         this.orgHairColor = this.hairColor;
         this.orgSkinColor = this.skinColor;
         var _loc2_:RegExp = /hair_/;
         this.changedHair = _loc1_.getHair().replace(_loc2_,"");
         this.changedHairColor = Data.getHairColorArr().indexOf(this.hairColor);
         this.changedSkinColor = Data.getSkinColorArr().indexOf(this.skinColor);
         _loc1_.playStand();
         this["charMc"].addChild(_loc1_.getSwf());
         if(Central.main.account.getAccountType() == Central.main.account.FREE)
         {
            this["lbl_colorRequire"].text = Central.main.langLib.titleTxt(TitleData.REQUIRE) + ":";
            this["colorPriceMc"].visible = true;
            this["colorPriceMc"]["tokenTxt"].text = String(TokenData.TOKEN_FOR_RECUSTOMIZATION);
            this["equipBtn"].visible = false;
            this["getBtn"].visible = true;
         }
         else
         {
            this["lbl_colorRequire"].text = "";
            this["colorPriceMc"].visible = false;
            this["equipBtn"].visible = true;
            this["getBtn"].visible = false;
         }
         this["pageTxt"].text = "";
         this["lbl_hairColour"].text = Central.main.langLib.titleTxt(TitleData.HAIRCOLOR);
         this["lbl_SkinColor"].text = Central.main.langLib.titleTxt(TitleData.SKINCOLOR);
         this.updateColorPlate(this["hairColorMc"],Data.getHairColorArr(),this.changeHairColor);
         this.updateColorPlate(this["skinColorMc"],Data.getSkinColorArr(),this.changeSkinColor);
         GF.changeColor(this["hairColorMc"]["selectedColor"],this.hairColor[0]);
         GF.changeColor(this["skinColorMc"]["selectedColor"],this.skinColor);
         this.updateGoldDisplay();
      }
      
      private function onShowhair() : void
      {
         this.stop();
         this["lbl_hairShop"].text = Central.main.langLib.btnTxt(ButtonData.STYLESHOP);
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         this["lbl_hairColour"].text = "";
         this["lbl_SkinColor"].text = "";
         this["btnHair"].gotoAndStop("select");
         this["btnColorskin"].gotoAndPlay("unselect");
         GF.removeAllChild(this["charMc"]);
         var _loc1_:* = Central.main.getMainChar();
         this.hairColor = _loc1_.getHairColor();
         this.skinColor = _loc1_.getSkinColor();
         var _loc2_:RegExp = /hair_/;
         this.changedHair = _loc1_.getHair().replace(_loc2_,"");
         this.changedHairColor = Data.getHairColorArr().indexOf(this.hairColor);
         this.changedSkinColor = Data.getSkinColorArr().indexOf(this.skinColor);
         _loc1_.playStand();
         this["charMc"].addChild(_loc1_.getSwf());
         this["lbl_colorRequire"].text = "";
         if(Central.main.account.getAccountType() == Central.main.account.FREE)
         {
         }
         this.updateHairDisplay();
         this["txt_npc"].text = Central.main.langLib.get(25);
         this.updateGoldDisplay();
      }
      
      private function updateColorPlate(param1:MovieClip, param2:Array, param3:Function) : void
      {
         var _loc4_:int = 0;
         var _loc5_:uint = 0;
         while(_loc5_ < 20)
         {
            if(_loc5_ < param2.length)
            {
               _loc4_ = typeof param2[_loc5_] == "number" ? int(param2[_loc5_]) : int(param2[_loc5_][0]);
               GF.changeColor(param1["colorBox_" + _loc5_],_loc4_);
               param1["colorBox_" + _loc5_].colorIndex = _loc5_;
               param1["colorBox_" + _loc5_].buttonMode = true;
               param1["colorBox_" + _loc5_].addEventListener(MouseEvent.CLICK,param3);
            }
            else
            {
               param1["colorBox_" + _loc5_].visible = false;
            }
            _loc5_++;
         }
      }
      
      private function changeHairColor(param1:MouseEvent) : void
      {
         this.isSave = true;
         this.colorFilters();
         var _loc2_:Array = Data.getHairColorArr();
         this.hairColor = _loc2_[param1.currentTarget.colorIndex];
         GF.changeColor(this["hairColorMc"]["selectedColor"],this.hairColor[0]);
         Central.main.getMainChar().changeHairColor(this.hairColor);
         this.changedHairColor = param1.currentTarget.colorIndex;
      }
      
      private function changeSkinColor(param1:MouseEvent) : void
      {
         this.isSave = true;
         this.colorFilters();
         var _loc2_:Array = Data.getSkinColorArr();
         this.skinColor = _loc2_[param1.currentTarget.colorIndex];
         GF.changeColor(this["skinColorMc"]["selectedColor"],this.skinColor);
         Central.main.getMainChar().changeSkinColor(this.skinColor);
         this.changedSkinColor = param1.currentTarget.colorIndex;
      }
      
      public function clearHairDisplay() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 12;
         _loc1_ = 0;
         while(_loc1_ < _loc3_)
         {
            _loc2_ = this["displayMc_" + (_loc1_ + 1)];
            GF.removeAllChild(_loc2_["iconHolder"]);
            Central.main.hideDynamicTooltip(_loc2_);
            MovieClipButton.disableButton(_loc2_);
            MovieClipButton.highlight(_loc2_,false);
            _loc2_.gotoAndStop("enable");
            _loc2_["emblemMc"].visible = false;
            _loc2_["emblemMc"].gotoAndStop(Timeline.IDLE);
            _loc2_["newMc"].visible = false;
            _loc2_["priceMc"]["tokenTxt"].text = "";
            _loc2_["priceMc"].visible = false;
            _loc2_["msgTxt"].text = "";
            _loc2_["ownTxt"].text = "";
            _loc2_["lockMc"].visible = false;
            _loc2_.buttonMode = false;
            _loc2_["clickmask"].removeEventListener(MouseEvent.CLICK,this.previewHair);
            _loc2_.hairData = null;
            _loc2_.visible = false;
            _loc1_++;
         }
         this.clearButton();
      }
      
      public function updateHairDisplay() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:MovieClip = null;
         var _loc7_:MovieClip = null;
         this.clearHairDisplay();
         var _loc8_:* = Central.main.getMainChar();
         var _loc9_:Boolean = false;
         var _loc10_:Array = Central.main.HAIR_DATA.toArray();
         var _loc11_:Array = [];
         if(Central.main.account.getAccountType() == Central.main.account.FREE)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc10_.length)
            {
               if(_loc10_[_loc1_].vendor == true && _loc10_[_loc1_].gender == Central.main.getMainChar().getGender())
               {
                  _loc11_.push(_loc10_[_loc1_]);
               }
               if(int(_loc10_[_loc1_].rarity) == 5 && this.invHair.indexOf(_loc10_[_loc1_].id) >= 0)
               {
                  if(_loc11_.indexOf(_loc10_[_loc1_]) < 0)
                  {
                     _loc11_.push(_loc10_[_loc1_]);
                  }
               }
               _loc1_++;
            }
         }
         else
         {
            _loc1_ = 0;
            while(_loc1_ < _loc10_.length)
            {
               if(_loc10_[_loc1_].vendor == true && _loc10_[_loc1_].gender == Central.main.getMainChar().getGender())
               {
                  _loc11_.push(_loc10_[_loc1_]);
               }
               if(int(_loc10_[_loc1_].rarity) == 5 && this.invHair.indexOf(_loc10_[_loc1_].id) >= 0)
               {
                  if(_loc11_.indexOf(_loc10_[_loc1_]) < 0)
                  {
                     _loc11_.push(_loc10_[_loc1_]);
                  }
               }
               _loc1_++;
            }
         }
         _loc11_.sortOn(["is_new","id","token"],[Array.DESCENDING,Array.CASEINSENSITIVE,Array.NUMERIC]);
         var _loc12_:int = 12;
         this.totalPage = Math.ceil(_loc11_.length / _loc12_);
         _loc5_ = uint(this.curPage * _loc12_);
         if(_loc11_.length < _loc5_)
         {
            _loc5_ = _loc11_.length;
         }
         _loc2_ = (this.curPage - 1) * _loc12_;
         _loc4_ = uint((this.curPage - 1) * _loc12_);
         _loc1_ = 0;
         while(_loc1_ < _loc12_)
         {
            _loc6_ = this["displayMc_" + (_loc1_ + 1)];
            if(_loc11_[_loc2_])
            {
               _loc6_.visible = true;
               _loc6_.buttonMode = true;
               _loc6_.hairData = _loc11_[_loc2_];
               _loc7_ = new MovieClip();
               Item.getHairIcon(_loc11_[_loc2_].id,_loc7_);
               _loc6_["iconHolder"].addChild(_loc7_);
               if(_loc11_[_loc2_].is_new)
               {
                  _loc6_["newMc"].visible = true;
               }
               if(_loc11_[_loc2_].premium)
               {
                  _loc6_["emblemMc"].visible = true;
                  _loc6_["emblemMc"].gotoAndStop(Timeline.SHOW);
                  if(Central.main.account.getAccountType() == Central.main.account.FREE)
                  {
                     _loc6_["lockMc"].visible = true;
                  }
               }
               if(Central.main.account.getAccountType() == Central.main.account.FREE)
               {
                  if(this.invHair.indexOf(_loc11_[_loc2_].id) >= 0)
                  {
                     if(String("hair_" + _loc11_[_loc2_].swfName) == _loc8_.getHair())
                     {
                        this.selectedHair = _loc11_[_loc2_];
                        _loc9_ = true;
                        Central.main.getMainChar().changeHair("hair_" + this.selectedHair.swfName);
                        _loc6_["msgTxt"].text = Central.main.langLib.titleTxt(TitleData.EQUIPPED);
                        _loc6_.buttonMode = false;
                        MovieClipButton.highlight(_loc6_);
                     }
                     else
                     {
                        MovieClipButton.enableButton(_loc6_);
                     }
                  }
                  else
                  {
                     _loc6_.gotoAndStop("locked");
                     if(_loc11_[_loc2_].premium)
                     {
                        _loc6_["msgTxt"].text = Central.main.langLib.titleTxt(TitleData.PREMIMUSER);
                     }
                     else
                     {
                        _loc6_["priceMc"].visible = true;
                        _loc6_["priceMc"]["tokenTxt"].text = String(_loc11_[_loc2_].token);
                     }
                  }
               }
               else if(this.invHair.indexOf(_loc11_[_loc2_].id) >= 0)
               {
                  MovieClipButton.enableButton(_loc6_);
                  if(String("hair_" + _loc11_[_loc2_].swfName) == _loc8_.getHair())
                  {
                     this.selectedHair = _loc11_[_loc2_];
                     _loc9_ = true;
                     Central.main.getMainChar().changeHair("hair_" + this.selectedHair.swfName);
                     _loc6_["msgTxt"].text = Central.main.langLib.titleTxt(TitleData.EQUIPPED);
                     _loc6_.buttonMode = false;
                     MovieClipButton.highlight(_loc6_);
                  }
               }
               else if(_loc11_[_loc2_].charge_all)
               {
                  _loc6_.gotoAndStop("locked");
                  _loc6_["priceMc"].visible = true;
                  _loc6_["priceMc"]["tokenTxt"].text = String(_loc11_[_loc2_].token);
               }
               else
               {
                  MovieClipButton.enableButton(_loc6_);
               }
               if(_loc11_[_loc2_].description)
               {
                  if(String(_loc11_[_loc2_].description).length > 0)
                  {
                     Central.main.showDynamicTooltip(_loc6_,String("<font size=\'12\'>" + _loc11_[_loc2_].description + "</font>"));
                  }
               }
               _loc6_["clickmask"].addEventListener(MouseEvent.CLICK,this.previewHair);
            }
            else
            {
               _loc6_.visible = false;
            }
            _loc2_++;
            _loc1_++;
         }
         if(!_loc9_)
         {
            this.selectedHair = _loc11_[_loc4_];
            this.selectHairId = _loc11_[_loc4_].id;
            _loc9_ = false;
            MovieClipButton.highlight(this["displayMc_1"]);
         }
         this.checkButtonStatus();
         if(this.totalPage == 0)
         {
            this["pageTxt"].text = "";
         }
         else
         {
            this["pageTxt"].text = this.curPage + "/" + this.totalPage;
         }
         this["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "nextPageBtn":
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
               this.updateHairDisplay();
               break;
            case "prevPageBtn":
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               this.updateHairDisplay();
         }
      }
      
      private function saveCharacter(param1:MouseEvent) : void
      {
         if(!this.isSave)
         {
            Central.main.showInfo(Central.main.langLib.get(27));
            return;
         }
         if(Central.main.account.getAccountType() == Central.main.account.FREE)
         {
            Central.main.showTokenEmblemSelection(TokenData.TYPE_RECUSTOMIZATION);
            return;
         }
         this.finalizeCustomization();
         this.saveAppearance();
         this.updateGoldDisplay();
      }
      
      public function finalizeCustomization() : void
      {
         var _loc1_:* = Central.main.getMainChar();
         _loc1_.updateData(DBCharacterData.HAIR_COLOR,this.hairColor);
         _loc1_.updateData(DBCharacterData.SKIN_COLOR,this.skinColor);
         Central.main.showInfo(Central.main.langLib.get(26));
         this.isSave = false;
         Central.sns.publishFeed(SNSData.FEED_CHARACTER_CUSTOMIZED);
         this.orgHairColor = this.hairColor;
         this.orgSkinColor = this.skinColor;
         this.updateGoldDisplay();
      }
      
      public function saveAppearance() : void
      {
         var _loc1_:RegExp = /hair_/;
         this.changedHair = Central.main.getMainChar().getHair().replace(_loc1_,"");
         Central.main.amfClient.service("CharacterDAO.changeAppearance",[Central.main.account.getAccountSessionKey(),Central.main.getMainChar().getDBChar().character_id,this.changedHair,this.changedHairColor,this.changedSkinColor],Central.main.onAmfResult);
      }
      
      public function saveHairChange(param1:MouseEvent) : void
      {
         var _loc2_:* = Central.main.getMainChar();
         _loc2_.setHair("hair_" + this.selectedHair.swfName);
         _loc2_.changeHair(_loc2_.getHair());
         Central.main.getMainChar().customizeCharacter();
         if(this.invHair.indexOf(this.selectedHair.id) < 0)
         {
            this.invHair.push(this.selectedHair.id);
         }
         Central.token.getInstance().saveHairChange(this.selectedHair.id);
         Central.main.showInfo(Central.main.langLib.get(26));
         this.updateHairDisplay();
      }
      
      private function buyHair(param1:MouseEvent) : void
      {
         Central.main.showTokenEmblemSelection(TokenData.TYPE_BUY_HAIR,this.selectHairId);
      }
      
      private function previewHair(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 12;
         var _loc5_:MovieClip = MovieClip(param1.currentTarget.parent);
         var _loc6_:Object = MovieClip(param1.currentTarget.parent).hairData;
         this.selectedHair = _loc6_;
         this.selectHairId = this.selectedHair.id;
         Central.main.getMainChar().changeHair("hair_" + _loc6_.swfName);
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc3_ = this["displayMc_" + (_loc2_ + 1)];
            MovieClipButton.highlight(_loc3_,false);
            _loc2_++;
         }
         MovieClipButton.highlight(_loc5_);
         this.checkButtonStatus();
      }
      
      private function clearButton() : void
      {
         this["equipBtn"].visible = false;
         this["equipBtn"].filters = null;
         this["equipBtn"].removeEventListener(MouseEvent.CLICK,this.saveHairChange);
         this["equipBtn"].removeEventListener(MouseEvent.CLICK,this.buyHair);
         this["equipBtn"].removeEventListener(MouseEvent.CLICK,this.showMsg);
         this["equipBtn"]["clickMask"].buttonMode = true;
         this["getBtn"].visible = false;
         this["getBtn"].filters = null;
         this["getBtn"].removeEventListener(MouseEvent.CLICK,this.saveHairChange);
         this["getBtn"].removeEventListener(MouseEvent.CLICK,this.buyHair);
         this["equipBtn"].removeEventListener(MouseEvent.CLICK,this.saveCharacter);
         this["getBtn"].removeEventListener(MouseEvent.CLICK,this.saveCharacter);
      }
      
      private function checkButtonStatus() : void
      {
         this.clearButton();
         if(Central.main.account.getAccountType() == Central.main.account.FREE)
         {
            if(this.invHair.indexOf(this.selectedHair.id) >= 0)
            {
               this["equipBtn"].visible = true;
               Central.main.initButton(this["equipBtn"],this.saveHairChange,ButtonData.SAVE);
               if(String("hair_" + this.selectedHair.swfName) == Central.main.getMainChar().getHair())
               {
                  Central.main.disableButton(this["equipBtn"],this.saveHairChange,ButtonData.SAVE);
                  this["equipBtn"].filters = [this.dimFilter];
               }
            }
            else
            {
               this["getBtn"].visible = true;
               Central.main.initButton(this["getBtn"],this.buyHair,ButtonData.GETNOW);
               if(this.selectedHair.premium)
               {
                  this.disableButton(this["getBtn"],this.buyHair,ButtonData.GETNOW);
                  this["getBtn"].removeEventListener(MouseEvent.CLICK,this.buyHair);
                  this["getBtn"].filters = [this.dimFilter];
               }
            }
         }
         else if(Boolean(this.selectedHair.charge_all) && this.invHair.indexOf(this.selectedHair.id) < 0)
         {
            this["getBtn"].visible = true;
            Central.main.initButton(this["getBtn"],this.buyHair,ButtonData.GETNOW);
         }
         else
         {
            this["equipBtn"].visible = true;
            Central.main.initButton(this["equipBtn"],this.saveHairChange,ButtonData.SAVE);
            if(this.invHair.indexOf(this.selectedHair.id) >= 0)
            {
               if(String("hair_" + this.selectedHair.swfName) == Central.main.getMainChar().getHair())
               {
                  Central.main.disableButton(this["equipBtn"],this.saveHairChange,ButtonData.SAVE);
                  this["equipBtn"].filters = [this.dimFilter];
               }
            }
         }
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
            param1.removeEventListener(MouseEvent.CLICK,this.saveHairChange);
            param1.removeEventListener(MouseEvent.CLICK,this.buyHair);
            param1.removeEventListener(MouseEvent.CLICK,this.showMsg);
         }
         if(param3 != null && param3 != "")
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
         param1.filters = [this.dimFilter];
      }
      
      private function onDisableButtonHover(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      public function showMsg(param1:MouseEvent) : void
      {
         Central.main.showInfo(Central.main.langLib.get(912));
      }
      
      public function onSelectBtn(param1:MovieClip) : void
      {
         switch(param1.name)
         {
            case "btnHair":
               param1["hairTab"].addEventListener(MouseEvent.CLICK,this.clickBtn);
               break;
            case "btnColorskin":
               param1["colorTab"].addEventListener(MouseEvent.CLICK,this.clickBtn);
         }
      }
      
      public function clickBtn(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "hairTab":
               this["btnHair"].gotoAndStop("select");
               this["btnColorskin"].gotoAndPlay("unselect");
               this.seeHair();
               break;
            case "colorTab":
               this["btnColorskin"].gotoAndStop("select");
               this["btnHair"].gotoAndPlay("unselect");
               this.seeColor();
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame18() : *
      {
         this.onShowhair();
      }
      
      internal function frame23() : *
      {
         this.onShowcolor();
      }
   }
}

