package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import gs.TweenLite;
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
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class MaterialHouse extends MovieClip
   {
      
      public var forgeDetailMC02:MovieClip;
      
      public var forgeDetailMC03:MovieClip;
      
      public var packageHolder:MovieClip;
      
      public var forgeDetailMC01:MovieClip;
      
      public var forgeDetailMC04:MovieClip;
      
      public var forgeDetailMC05:MovieClip;
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array = [];
      
      private var popupMc:MovieClip;
      
      private var popupaMc:MovieClip;
      
      protected var isZh:Boolean = AppData.lang == AppData.ZH;
      
      private var menuTabArr:Array = [];
      
      private const BTN_WEAPON:String = "weaponTab";
      
      private const BTN_BACKITEM:String = "backItemTab";
      
      private const BTN_PET:String = "petTab";
      
      private const BTN_CLOTHING:String = "bodySetTab";
      
      private const BTN_HAIR:String = "hairTab";
      
      private const BTN_MATERIAL:String = "materialTab";
      
      private const BTN_ESSENCE:String = "essenceTab";
      
      private const BTN_ITEM:String = "itemTab";
      
      private const BTN_SKILL:String = "skillTab";
      
      private const BTN_ACCESSORY:String = "accessoryTab";
      
      private const SKILL_TAIJUTSU:String = "taijutsu";
      
      private const SKILL_GENJUTSU:String = "genjutsu";
      
      private const TYPE_ORIGINAL_BASE:String = "originalBase";
      
      private const TYPE_REQUEST_MATERIAL:String = "requestMaterial";
      
      private const TYPE_WALLFEED_MATERIAL:String = "wallfeedMaterial";
      
      private const TYPE_EVENT_MATERIAL:String = "eventMaterial";
      
      private const TYPE_EVENT_MATERIAL2:String = "eventMaterial2";
      
      private const TYPE_EVENT_MATERIAL3:String = "eventMaterial3";
      
      private const TYPE_EXPIRED_MATERIAL:String = "expiredMaterial";
      
      private const TYPE_HUNTING_MATERIAL:String = "huntingMaterial";
      
      private const TYPE_EVENT_END:String = "eventEnd";
      
      private const TYPE_EVENT_END2:String = "eventEnd2";
      
      private const TYPE_EVENT_END3:String = "eventEnd3";
      
      private var pet_id:int;
      
      private var itempage:int = 1;
      
      private var itemmaxPage:uint = 1;
      
      private var lastusefulmad:Array = [];
      
      private var usefulitem:Array = [];
      
      private const RequestMaterialId:String = "635";
      
      private const WallFeedMaterialId:String = "634";
      
      private var curTab:String = "";
      
      private const FORGE_PER_PAGE:uint = 4;
      
      private const FORGE_MATERIAL_MAX:uint = 10;
      
      private var curPage:uint = 1;
      
      private var maxPage:uint = 1;
      
      private var highlightItemId:String = "";
      
      private var selectedItem:Object = new Object();
      
      private var selectedForgeMaterial:Array = [];
      
      private var selectedOriginalBaseId:String = "";
      
      private var eventPanel:String = "hunting_house";
      
      private var eventPanel2:String = "9th_janken_cover";
      
      private var eventPanel3:String = "hunting_house";
      
      private var eventMaterial:Array = ["item1026","item1027"];
      
      private var eventMaterial3:Array = [];
      
      private var eventMaterial2:Array = [];
      
      private var eventName:String = AppData.lang == AppData.ZH ? "萬聖節2018" : "Halloween 2018";
      
      private var eventName2:String = AppData.lang == AppData.ZH ? "剪刀石頭布" : "Janken Mini-game";
      
      private var eventName3:String = AppData.lang == AppData.ZH ? "幻獸莊園" : "Eudemon Garden";
      
      private var expiredMaterial:Array = [];
      
      private var isEventEnd:Boolean = false;
      
      private var isEventEnd2:Boolean = false;
      
      private var isEventEnd3:Boolean = false;
      
      private var newItemArr:Array = [];
      
      private var tabSettings:Array = [{"tabName":this.BTN_WEAPON},{"tabName":this.BTN_PET},{"tabName":this.BTN_BACKITEM},{"tabName":this.BTN_CLOTHING},{"tabName":this.BTN_SKILL},{"tabName":this.BTN_MATERIAL},{"tabName":this.BTN_HAIR},{"tabName":this.BTN_ITEM},{"tabName":this.BTN_ESSENCE},{"tabName":this.BTN_ACCESSORY}];
      
      private var tabItemArr:Object = {};
      
      private var newItemObjectList:Array = [];
      
      private var normalItemObjectList:Array = [];
      
      private var forgeObjectList:Array = [];
      
      private var wpnId:String = "";
      
      public function MaterialHouse()
      {
         addFrameScript(0,this.frame1,16,this.frame17,18,this.frame19);
         super();
      }
      
      public function show() : void
      {
         this.langArr = Central.main.langLib.get(1660);
         this.curTab = this.BTN_WEAPON;
         this.gotoAndPlay(Timeline.INIT);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
         if(Central.main.backToEventPanelArr[0] != "" && Central.main.backToEventPanelArr[1] == "")
         {
            Central.panel.getInstance().show(Central.main.backToEventPanelArr[0]);
            Central.main.backToEventPanelArr[0] = "";
         }
      }
      
      // Genjutsu: the Blacksmith House (3.3's weapon upgrade with magatama or tokens, Ninja Sage's
      // Blacksmith screen: Panel.gjNsBlacksmith), a button that looks like Material Box beside it
      private function gjBlacksmithButton(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = param1["panelMC"]["howmanyBtn"] as MovieClip;
         var _loc3_:TextField = null;
         var _loc4_:Rectangle = null;
         var _loc5_:BitmapData = null;
         var _loc6_:BitmapData = null;
         var _loc7_:BitmapData = null;
         var _loc8_:MovieClip = null;
         var _loc9_:BitmapData = null;
         var _loc10_:Rectangle = null;
         var _loc11_:Array = [];
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Object = null;
         var _loc16_:Bitmap = null;
         if(_loc2_ == null || _loc2_.parent == null || _loc2_.parent.getChildByName("gjBlacksmithBtn") != null)
         {
            return;
         }
         _loc3_ = _loc2_["txt"] as TextField;
         if(_loc3_ == null)
         {
            return;
         }
         _loc4_ = _loc2_.getBounds(_loc2_);
         if(!this.gjCanDraw())
         {
            // Ruffle's WebGL and canvas renderers (many phones) have no BitmapData.draw
            this.gjBlacksmithPlain(_loc2_,_loc3_,_loc4_);
            return;
         }
         // 1. a picture of Material Box without its words
         _loc3_.visible = false;
         _loc5_ = new BitmapData(Math.max(4,Math.ceil(_loc4_.width)),Math.max(4,Math.ceil(_loc4_.height)),true,0);
         _loc5_.draw(_loc2_,new Matrix(1,0,0,1,-_loc4_.x,-_loc4_.y));
         _loc3_.visible = true;
         // 2. the words alone, written by Material Box's own label (its font and outline)
         _loc15_ = {"text":_loc3_.text,"auto":_loc3_.autoSize,"wrap":_loc3_.wordWrap,"x":_loc3_.x,"w":_loc3_.width,"filters":_loc3_.filters};
         _loc3_.filters = [];
         for(_loc12_ = 0; _loc12_ < _loc2_.numChildren; _loc12_++)
         {
            if(_loc2_.getChildAt(_loc12_) != _loc3_ && _loc2_.getChildAt(_loc12_).visible)
            {
               _loc11_.push(_loc2_.getChildAt(_loc12_));
               _loc2_.getChildAt(_loc12_).visible = false;
            }
         }
         _loc3_.wordWrap = false;
         _loc3_.autoSize = "center";
         _loc3_.text = "Blacksmith House";
         _loc10_ = _loc3_.getBounds(_loc2_);
         _loc9_ = new BitmapData(Math.ceil(_loc10_.width) + 8,Math.ceil(_loc10_.height) + 8,true,0);
         _loc9_.draw(_loc2_,new Matrix(1,0,0,1,-_loc10_.x + 4,-_loc10_.y + 4));
         _loc3_.autoSize = _loc15_.auto;
         _loc3_.wordWrap = _loc15_.wrap;
         _loc3_.text = _loc15_.text;
         _loc3_.x = _loc15_.x;
         _loc3_.width = _loc15_.w;
         _loc3_.filters = _loc15_.filters;
         for(_loc12_ = 0; _loc12_ < _loc11_.length; _loc12_++)
         {
            _loc11_[_loc12_].visible = true;
         }
         // 3. the picture's middle stretched for the words (round ends kept), the words in its middle
         _loc12_ = Math.max(_loc5_.width,_loc9_.width + 22);
         _loc13_ = _loc5_.height;
         _loc14_ = Math.min(int(_loc13_ / 2),int(_loc5_.width / 2) - 1);
         _loc6_ = new BitmapData(_loc12_,_loc13_,true,0);
         _loc6_.copyPixels(_loc5_,new Rectangle(0,0,_loc14_,_loc13_),new Point(0,0));
         _loc6_.copyPixels(_loc5_,new Rectangle(_loc5_.width - _loc14_,0,_loc14_,_loc13_),new Point(_loc12_ - _loc14_,0));
         _loc7_ = new BitmapData(Math.max(1,_loc5_.width - _loc14_ * 2),_loc13_,true,0);
         _loc7_.copyPixels(_loc5_,new Rectangle(_loc14_,0,_loc7_.width,_loc13_),new Point(0,0));
         _loc6_.draw(_loc7_,new Matrix((_loc12_ - _loc14_ * 2) / _loc7_.width,0,0,1,_loc14_,0),null,null,new Rectangle(_loc14_,0,_loc12_ - _loc14_ * 2,_loc13_),true);
         _loc8_ = new MovieClip();
         _loc8_.name = "gjBlacksmithBtn";
         _loc8_.addChild(new Bitmap(_loc6_,"auto",true));
         _loc16_ = new Bitmap(_loc9_,"auto",true);
         _loc16_.x = int((_loc12_ - _loc9_.width) / 2);
         _loc16_.y = int(_loc10_.y - _loc4_.y) - 4;
         _loc16_.filters = _loc15_.filters;
         _loc8_.addChild(_loc16_);
         this.gjBlacksmithPlace(_loc8_,_loc2_,_loc4_,_loc12_);
      }

      // left of Material Box (param2, its own bounds param3), the same height; param4: the new
      // button's width in its own space
      private function gjBlacksmithPlace(param1:MovieClip, param2:MovieClip, param3:Rectangle, param4:Number) : void
      {
         param1.name = "gjBlacksmithBtn";
         param1.scaleX = param2.scaleX;
         param1.scaleY = param2.scaleY;
         param1.x = param2.x + param3.x * param2.scaleX - 12 - param4 * param2.scaleX;
         param1.y = param2.y + param3.y * param2.scaleY;
         param1.buttonMode = true;
         param1.mouseChildren = false;
         param1.addEventListener(MouseEvent.CLICK,this.gotoBlacksmith);
         param1.addEventListener(MouseEvent.ROLL_OVER,this.gjButtonOver);
         param1.addEventListener(MouseEvent.ROLL_OUT,this.gjButtonOut);
         param2.parent.addChildAt(param1,param2.parent.getChildIndex(param2));
         Central.main.showDynamicTooltip(param1,"<font size=\'14\'>Upgrade your weapons with magatama or tokens</font>");
      }

      // a top-to-bottom gradient over param1
      private function gjBoxMatrix(param1:Rectangle) : Matrix
      {
         var _loc2_:Matrix = new Matrix();
         _loc2_.createGradientBox(param1.width,param1.height,Math.PI / 2,param1.x,param1.y);
         return _loc2_;
      }

      private function gjCanDraw() : Boolean
      {
         try
         {
            return Boolean(Central.panel.gjCanDraw());
         }
         catch(e:Error)
         {
         }
         return false;
      }

      // the button without BitmapData.draw: a new Material Box (when its symbol has a class) with
      // our words in its own label, made smaller until they fit; else a plain button with them
      private function gjBlacksmithPlain(param1:MovieClip, param2:TextField, param3:Rectangle) : void
      {
         var _loc4_:Class = null;
         var _loc5_:MovieClip = null;
         var _loc6_:TextField = null;
         var _loc7_:TextFormat = null;
         var _loc8_:Number = NaN;
         var _loc9_:Rectangle = null;
         var _loc10_:Number = NaN;
         try
         {
            _loc4_ = Object(param1).constructor as Class;
            if(_loc4_ != null && _loc4_ != MovieClip)
            {
               _loc5_ = new _loc4_() as MovieClip;
            }
         }
         catch(e:Error)
         {
            _loc5_ = null;
         }
         _loc6_ = _loc5_ != null ? _loc5_["txt"] as TextField : null;
         if(_loc6_ != null)
         {
            _loc8_ = _loc6_.width;
            _loc6_.text = "Blacksmith House";
            _loc7_ = _loc6_.getTextFormat();
            _loc10_ = Number(_loc7_.size);
            while(_loc6_.textWidth + 6 > _loc8_ && _loc10_ > 8)
            {
               _loc10_--;
               _loc7_.size = _loc10_;
               _loc6_.setTextFormat(_loc7_);
            }
            _loc9_ = _loc5_.getBounds(_loc5_);
            this.gjBlacksmithPlace(_loc5_,param1,param3,_loc9_.right);
            // the copy's art starts where Material Box's does
            _loc5_.y = param1.y;
            return;
         }
         // a plain button of Material Box's height and green, with the label's own look (aligned
         // left: a centred format in a field that sizes itself cut the words off on Ruffle)
         _loc5_ = new MovieClip();
         _loc6_ = new TextField();
         _loc7_ = param2.getTextFormat();
         _loc7_.align = "left";
         _loc6_.embedFonts = param2.embedFonts;
         _loc6_.defaultTextFormat = _loc7_;
         _loc6_.selectable = false;
         _loc6_.mouseEnabled = false;
         _loc6_.autoSize = "left";
         _loc6_.text = "Blacksmith House";
         _loc6_.filters = param2.filters;
         if(_loc6_.textWidth < 2)
         {
            // the label's font is not there for a new field
            _loc6_.embedFonts = false;
            _loc7_.font = "Verdana";
            _loc6_.defaultTextFormat = _loc7_;
            _loc6_.setTextFormat(_loc7_);
         }
         // (sized by hand: on Ruffle a field that stops sizing itself does not keep its height)
         _loc6_.autoSize = "none";
         _loc6_.width = _loc6_.textWidth + 8;
         _loc6_.height = _loc6_.textHeight + 5;
         _loc8_ = Math.max(param3.width,_loc6_.width + 22);
         _loc9_ = new Rectangle(0,0,_loc8_,param3.height);
         _loc5_.graphics.lineStyle(1.5,1196304,1);
         _loc5_.graphics.beginGradientFill("linear",[3127365,1081108],[1,1],[0,255],gjBoxMatrix(_loc9_));
         _loc5_.graphics.drawRoundRect(0,0,_loc8_,param3.height,param3.height * 0.6,param3.height * 0.6);
         _loc5_.graphics.endFill();
         _loc6_.x = (_loc8_ - _loc6_.width) / 2;
         _loc6_.y = (param3.height - _loc6_.height) / 2;
         _loc5_.addChild(_loc6_);
         this.gjBlacksmithPlace(_loc5_,param1,param3,_loc8_);
      }

      private function gjButtonOver(param1:MouseEvent) : void
      {
         param1.currentTarget.filters = [new GlowFilter(16777215,0.7,8,8,2)];
      }

      private function gjButtonOut(param1:MouseEvent) : void
      {
         param1.currentTarget.filters = [];
      }

      private function gotoBlacksmith(param1:MouseEvent) : void
      {
         Central.main.backToEventPanelArr[0] = "";
         this.hide();
         Central.panel.getInstance().show("blacksmith");
      }

      private function gotoMaterialExchange(param1:MouseEvent) : void
      {
         this.hide();
         Central.main.loadPopupPanel("popup_material_exchange","ninjasaga.linkage.MaterialExchange");
      }
      
      private function gotoForgeOriginalBase(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:uint = 1;
         var _loc4_:uint = 0;
         _loc2_ = 0;
         while(_loc2_ < this.forgeObjectList.length)
         {
            if(this.forgeObjectList[_loc2_].id == this.selectedOriginalBaseId)
            {
               _loc4_ = _loc2_;
            }
            _loc2_++;
         }
         this.highlightItemId = this.selectedOriginalBaseId;
         this.curPage = 1 + _loc4_ / this.FORGE_PER_PAGE;
         this.updatePageInfo();
         this.updateItemList();
         this.exitForgeDetail01();
      }
      
      private function gotoHuntingHouse(param1:MouseEvent) : void
      {
         Central.main.backToEventPanelArr[0] = "";
         this.hide();
         Central.panel.getInstance().show("hunting_house2");
      }
      
      private function gotoAnniArena(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("3rd_ann_arena");
      }
      
      private function gotoFriendshipShop(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("invitFrdPanel");
      }
      
      private function gotoHalloweenEvent2012(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("helloween2012_menu");
      }
      
      private function gotoXmasEvent2012(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("xmas2012_menu");
      }
      
      private function gotoVday2013Event(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("2013_Vday_UI");
      }
      
      private function gotoEaster2013Event(param1:MouseEvent) : void
      {
         this.hide();
         Central.panel.getInstance().show("easter2013_menu");
      }
      
      private function gotoEvent(param1:MouseEvent) : void
      {
         this.gjGotoPanel(this.eventPanel);
      }

      private function gotoEvent2(param1:MouseEvent) : void
      {
         this.gjGotoPanel(this.eventPanel2);
      }

      private function gotoEvent3(param1:MouseEvent) : void
      {
         this.gjGotoPanel(this.eventPanel3);
      }

      // Genjutsu: an event's panel, or a window of App\Game\Ui ("gjui:<key>", e.g. Monster Hunter's
      // Ninja Sage screen) the way the Event Menu opens it
      private function gjGotoPanel(param1:String) : void
      {
         this.hide();
         if(param1.indexOf("gjui:") == 0)
         {
            Central.panel.gjNsOpenEntry({"open":param1});
            return;
         }
         Central.panel.getInstance().show(param1);
      }
      
      private function gotoSendRequest(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         if(AppData.type == AppData.RR)
         {
            _loc2_ = Item.getDisplayData("item" + this.RequestMaterialId);
            Central.sns.sendRequestNotify(this.langArr[22],_loc2_.itemData.name,"request_material","item" + this.RequestMaterialId);
         }
         else
         {
            _loc3_ = Central.main.langLib.get(1615);
            Central.sns.sendRequestNotify(_loc3_[37].replace("[Item]",_loc3_[26]),_loc3_[26],"request_item","item_635");
         }
         this.exitForgeDetail03();
      }
      
      private function requestResponse(param1:Object) : void
      {
         var _loc2_:Object = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            _loc2_ = Item.getDisplayData("item" + this.RequestMaterialId);
            Central.sns.sendRequestNotify(this.langArr[22],_loc2_.itemData.name,"forge_house",param1.record_id);
         }
      }
      
      private function gotoSendWallPost(param1:MouseEvent) : void
      {
         var itemData:Object = null;
         var hash:String = null;
         var seqHash:String = null;
         var evt:MouseEvent = param1;
         if(AppData.type == AppData.RR)
         {
            itemData = Item.getDisplayData("item" + this.WallFeedMaterialId);
            Central.sns.publishShareFeed("request_material",itemData.itemData.name,"item" + this.WallFeedMaterialId);
         }
         else
         {
            Central.main.newsfeed_material_posted = true;
            hash = String(Central.main.account.getAccountSessionKey()) + "11";
            seqHash = Central.main.updateSequence();
            Central.main.showAmfLoading();
            Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"11","","","",Central.main.getHash(String(hash)),seqHash],this.popFeedResponse);
         }
         try
         {
            if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) >= 1 || Central.main.getMainChar().getData(DBCharacterData.LEVEL) <= 80)
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_MATERIAL_MARKET,Central.main.getMainChar().getData(DBCharacterData.LEVEL),"Wallfeed");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING - WALLFEED :: " + err.message);
         }
         this.exitForgeDetail04();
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
            if(int(_loc2_.status) > 0)
            {
               if(_loc3_ == _loc2_.hash_str)
               {
                  Central.sns.publishShareFeed(SNSData.FEED_HEARTOFKRI,_loc2_.wallfeed_id);
               }
               else
               {
                  Central.main.onError("120","");
               }
            }
         }
      }
      
      private function onInit() : void
      {
      }
      
      // Genjutsu: the materials of the running events (extraData.gj_forge_events: [{name, panel,
      // materials}], up to three) put their prizes first and lead "Get it in" to the event.
      private function gjEventMaterials() : void
      {
         var _loc1_:Array = Central.main.extraData != null ? Central.main.extraData.gj_forge_events as Array : null;
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         if(_loc1_ == null)
         {
            return;
         }
         this.eventMaterial = [];
         this.eventMaterial2 = [];
         this.eventMaterial3 = [];
         this.isEventEnd = false;
         this.isEventEnd2 = false;
         this.isEventEnd3 = false;
         while(_loc2_ < _loc1_.length && _loc2_ < 3)
         {
            _loc3_ = _loc1_[_loc2_];
            _loc4_ = _loc3_.materials is Array ? (_loc3_.materials as Array).concat() : [];
            if(_loc2_ == 0)
            {
               this.eventMaterial = _loc4_;
               this.eventName = String(_loc3_.name);
               this.eventPanel = String(_loc3_.panel);
            }
            else if(_loc2_ == 1)
            {
               this.eventMaterial2 = _loc4_;
               this.eventName2 = String(_loc3_.name);
               this.eventPanel2 = String(_loc3_.panel);
            }
            else
            {
               this.eventMaterial3 = _loc4_;
               this.eventName3 = String(_loc3_.name);
               this.eventPanel3 = String(_loc3_.panel);
            }
            _loc2_++;
         }
      }

      public function onShow(param1:MovieClip) : void
      {
         this.popupMc = param1;
         if(Central.main.Features.PANEL_TUTORIAL_2)
         {
            Central.main.tutorial.module.updateTutorial();
         }
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this["panelMC"].scaleX = 0.75;
            this["panelMC"].scaleY = 0.75;
            this["panelMC"].x += 90;
            this["panelMC"].y += 10;
         }
         this["forgeDetailMC01"].visible = false;
         this["forgeDetailMC02"].visible = false;
         this["forgeDetailMC03"].visible = false;
         this["forgeDetailMC04"].visible = false;
         param1.stop();
         param1["panelMC"]["titleTxt"].text = this.langArr[0];
         param1["panelMC"]["hideLowMC"].visible = false;
         Central.main.initButton(param1["panelMC"]["goBtn1"],this.gotoHuntingHouse,this.langArr[14]);
         Central.main.initButton(param1["panelMC"]["howmanyBtn"],this.showpopup,this.isZh ? "素材背包" : "Material Box");
         param1["panelMC"]["weaponTab"].type = this.BTN_WEAPON;
         param1["panelMC"]["bodySetTab"].type = this.BTN_CLOTHING;
         param1["panelMC"]["hairTab"].type = this.BTN_HAIR;
         param1["panelMC"]["backItemTab"].type = this.BTN_BACKITEM;
         param1["panelMC"]["skillTab"].type = this.BTN_SKILL;
         param1["panelMC"]["petTab"].type = this.BTN_PET;
         param1["panelMC"]["materialTab"].type = this.BTN_MATERIAL;
         param1["panelMC"]["essenceTab"].type = this.BTN_ESSENCE;
         param1["panelMC"]["itemTab"].type = this.BTN_ITEM;
         param1["panelMC"]["accessoryTab"].type = this.BTN_ACCESSORY;
         if(Central.main.extraData.halloween_2016 === false)
         {
            this.isEventEnd2 = true;
         }
         this.gjEventMaterials();
         if(Central.main.FatherEventIn)
         {
            this.curTab = this.BTN_PET;
            Central.main.FatherEventIn = false;
         }
         this.updateTab();
         this.updateForgeObjectList();
         this.updateSpecialItemInfo();
         this.updateItemList();
         this.updatePageInfo();
         this.updateInvBar();
         try
         {
            this.gjBlacksmithButton(param1);
         }
         catch(e:Error)
         {
            Out.error("MaterialHouse","gjBlacksmithButton :: " + e.message);
         }
      }
      
      private function showpopup(param1:MouseEvent) : void
      {
         this.popupMc["panelMC"]["popuphhowmanyList"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowInitMaterialBox(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:* = undefined;
         var _loc7_:String = null;
         var _loc8_:Array = null;
         var _loc9_:String = null;
         var _loc10_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
         var _loc11_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_CURRENCY);
         var _loc12_:* = _loc10_.concat(_loc11_);
         var _loc13_:Object = new Object();
         var _loc14_:Array = [];
         var _loc15_:Array = [];
         var _loc16_:Array = [];
         var _loc17_:uint = 0;
         this.lastusefulmad = [];
         param1 = param1["panel"];
         param1["titleTxt"].text = this.isZh ? "素材背包" : "Material Box";
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.onClickHide);
         param1["pageContralMC"]["btnPrevPage"].visible = false;
         for each(_loc6_ in _loc12_)
         {
            if(_loc13_[_loc6_] != null)
            {
               ++_loc13_[_loc6_];
            }
            else
            {
               _loc13_[_loc6_] = 1;
            }
         }
         for(_loc7_ in _loc13_)
         {
            _loc15_.push(_loc7_ + ":" + _loc13_[_loc7_]);
         }
         _loc2_ = 0;
         while(_loc2_ < _loc15_.length)
         {
            _loc8_ = _loc15_[_loc2_].split(",");
            for each(_loc9_ in _loc8_)
            {
               _loc9_ = _loc9_.split(":")[0];
               if(this.eventMaterial.indexOf(_loc9_) >= 0 || this.eventMaterial2.indexOf(_loc9_) >= 0 || this.eventMaterial3.indexOf(_loc9_) >= 0)
               {
                  _loc16_.push(_loc15_[_loc2_]);
               }
               else if(this.usefulitem.indexOf(_loc9_) >= 0)
               {
                  this.lastusefulmad.push(_loc15_[_loc2_]);
               }
            }
            _loc2_++;
         }
         this.lastusefulmad = _loc16_.concat(this.lastusefulmad);
         trace("lastusefulmad is " + this.lastusefulmad);
         if(this.lastusefulmad.length > 10)
         {
            this.itemmaxPage = Math.ceil(this.lastusefulmad.length / 10);
         }
         else
         {
            this.itemmaxPage = 1;
         }
         if(this.itemmaxPage == 1)
         {
            param1["pageContralMC"]["btnNextPage"].visible = false;
         }
         else
         {
            param1["pageContralMC"]["btnNextPage"].visible = true;
            param1["pageContralMC"]["btnNextPage"].addEventListener(MouseEvent.CLICK,this.onClickNextitemPage);
         }
         this.updateitemmelist();
         this.updateitemPageInfo();
         trace("itemmaxPage" + this.itemmaxPage);
      }
      
      private function updateitemPageInfo() : void
      {
         var _loc1_:MovieClip = this["panelMC"]["popuphhowmanyList"]["panel"]["pageContralMC"];
         var _loc2_:String = String(this.itempage);
         var _loc3_:String = String(this.itemmaxPage);
         if(!_loc1_["btnPrevPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.onClickPrevitemPage);
         }
         if(!_loc1_["btnNextPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnNextPage"].addEventListener(MouseEvent.CLICK,this.onClickNextitemPage);
         }
         if(this.itempage == 1)
         {
            _loc1_["btnPrevPage"].visible = false;
         }
         else
         {
            _loc1_["btnPrevPage"].visible = true;
         }
         if(this.itempage == this.itemmaxPage)
         {
            _loc1_["btnNextPage"].visible = false;
         }
         else
         {
            _loc1_["btnNextPage"].visible = true;
         }
         if(this.itemmaxPage == 0)
         {
            _loc1_["pageTxt"].visible = false;
            _loc1_["pageTxt"].text = "";
            _loc1_["btnPrevPage"].visible = false;
            _loc1_["btnNextPage"].visible = false;
         }
         else
         {
            _loc1_["pageTxt"].visible = true;
            _loc1_["pageTxt"].text = _loc2_ + "/" + _loc3_;
         }
      }
      
      private function onClickPrevitemPage(param1:MouseEvent) : void
      {
         if(this.itempage > 1)
         {
            --this.itempage;
         }
         this.updateitemPageInfo();
         this.updateitemmelist();
      }
      
      private function onClickNextitemPage(param1:MouseEvent) : void
      {
         if(this.itempage != this.itemmaxPage)
         {
            ++this.itempage;
         }
         this.updateitemPageInfo();
         this.updateitemmelist();
      }
      
      private function updateitemmelist() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         var _loc7_:MovieClip = this["panelMC"]["popuphhowmanyList"]["panel"];
         var _loc8_:uint = 0;
         if(this.itemmaxPage == 1)
         {
            _loc5_ = 0;
            while(_loc5_ < this.lastusefulmad.length)
            {
               _loc3_ = this.lastusefulmad[_loc5_].split(":")[0];
               _loc4_ = String(this.lastusefulmad[_loc5_].split(":")[1]);
               Central.main.showIconData(_loc7_["item_" + _loc5_],_loc3_);
               _loc7_["item_" + _loc5_]["amountTxt"].text = "x" + _loc4_;
               _loc5_++;
            }
            _loc5_ = this.lastusefulmad.length;
            while(_loc5_ < 10)
            {
               _loc7_["item_" + _loc5_].visible = false;
               _loc5_++;
            }
         }
         else
         {
            _loc5_ = 0;
            while(_loc5_ < 10)
            {
               _loc7_["item_" + _loc5_].visible = false;
               _loc5_++;
            }
            _loc5_ = 0;
            while(_loc5_ < 10)
            {
               _loc1_ = uint((this.itempage - 1) * 10 + _loc5_);
               if(_loc1_ + 1 <= this.lastusefulmad.length)
               {
                  _loc3_ = this.lastusefulmad[_loc1_].split(":")[0];
                  _loc4_ = String(this.lastusefulmad[_loc1_].split(":")[1]);
                  _loc7_["item_" + _loc5_].visible = true;
                  Central.main.showIconData(_loc7_["item_" + _loc5_],_loc3_);
                  _loc7_["item_" + _loc5_]["amountTxt"].text = "x" + _loc4_;
                  _loc6_ = 0;
                  while(_loc6_ < this.lastusefulmad.length)
                  {
                     _loc6_++;
                  }
               }
               _loc5_++;
            }
         }
      }
      
      private function onClickHide(param1:MouseEvent) : void
      {
         this.itempage = 1;
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
      
      private function updateForgeObjectList() : void
      {
         this.forgeObjectList = [];
         this.newItemObjectList = this.tabItemArr[this.curTab].newItemObjectList;
         this.normalItemObjectList = this.tabItemArr[this.curTab].normalItemObjectList;
         this.sortForgeObjListByLevel();
         this.curPage = 1;
         if(this.forgeObjectList.length > 0)
         {
            this.maxPage = Math.ceil(this.forgeObjectList.length / this.FORGE_PER_PAGE);
         }
         else
         {
            this.maxPage = 0;
         }
      }
      
      private function sortForgeObjListByLevel() : void
      {
         var _loc1_:Array = [];
         this.newItemObjectList.sortOn(["level","crystal"],[Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
         this.normalItemObjectList.sortOn(["level","crystal"],[Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
         _loc1_ = this.newItemObjectList.concat(this.normalItemObjectList);
         this.forgeObjectList = _loc1_;
         this.newItemObjectList = [];
         this.normalItemObjectList = [];
      }
      
      private function sortForgeObjListByEnough() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:* = undefined;
         var _loc9_:Object = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL) + "," + Central.main.getMainChar().getInventory(InventoryData.TYPE_CURRENCY);
         var _loc10_:Array = [];
         var _loc11_:Array = [];
         var _loc12_:Array = [];
         _loc6_ = 0;
         while(_loc6_ < this.forgeObjectList.length)
         {
            _loc1_ = true;
            _loc2_ = String(this.forgeObjectList[_loc6_].forge_base);
            trace("this.forgeObjectList[i].forge_base = " + this.forgeObjectList[_loc6_].forge_base);
            if(_loc2_)
            {
               if(_loc2_ != "" && _loc2_ != "0")
               {
                  if(!Central.main.getMainChar().hasItem(InventoryData.TYPE_WEAPON,"wpn" + _loc2_))
                  {
                     _loc1_ = false;
                  }
               }
            }
            _loc12_ = this.forgeObjectList[_loc6_].forge_material.material.split(",");
            _loc7_ = 0;
            while(_loc7_ < _loc12_.length)
            {
               _loc3_ = "item" + _loc12_[_loc7_].split(":")[0];
               _loc4_ = int(_loc12_[_loc7_].split(":")[1]);
               _loc5_ = int(this.getMaterialInvNum(_loc3_));
               if(_loc5_ < _loc4_)
               {
                  _loc1_ = false;
               }
               _loc7_++;
            }
            if(_loc1_)
            {
               _loc10_.push(this.forgeObjectList[_loc6_]);
            }
            else
            {
               _loc11_.push(this.forgeObjectList[_loc6_]);
            }
            _loc6_++;
         }
         for each(_loc8_ in _loc11_)
         {
            _loc10_.push(_loc8_);
         }
         this.forgeObjectList = _loc10_;
      }
      
      private function onClickTab(param1:MouseEvent = null) : *
      {
         if(param1 != null)
         {
            this.curTab = param1.currentTarget.parent.type;
         }
         this["panelMC"]["btnClose"].removeEventListener(MouseEvent.CLICK,this.hide);
         this.updateTab();
         this.updateForgeObjectList();
         this.updateItemList();
         this.updatePageInfo();
         this.updateInvBar();
      }
      
      private function checkHaveItem(param1:String) : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Array = [];
         var _loc6_:Object = new Object();
         var _loc7_:Object = new Object();
         var _loc8_:int = int(Central.main.getMainChar().getGender());
         switch(param1)
         {
            case this.BTN_WEAPON:
               _loc2_ = "wpn";
               _loc5_ = Central.main.WEAPON_DATA.toArray();
               break;
            case this.BTN_CLOTHING:
               _loc2_ = "set";
               _loc6_ = _loc8_ == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               for(_loc7_ in _loc6_)
               {
                  _loc5_.push(_loc6_[_loc7_]);
               }
               break;
            case this.BTN_HAIR:
               _loc2_ = "hair";
               _loc5_ = Central.main.HAIR_DATA.toArray();
               break;
            case this.BTN_BACKITEM:
               _loc2_ = "back";
               _loc5_ = Central.main.BACK_ITEM_DATA.toArray();
               break;
            case this.BTN_MATERIAL:
               _loc2_ = "item";
               _loc5_ = Central.main.MATERIAL_DATA.toArray();
               break;
            case this.BTN_ESSENCE:
               _loc2_ = "item";
               _loc5_ = Central.main.ESSENCE_DATA.toArray();
               break;
            case this.BTN_ITEM:
               _loc2_ = "item";
               _loc5_ = Central.main.ITEM_DATA.toArray();
               break;
            case this.BTN_SKILL:
               _loc2_ = "skill";
               _loc5_ = Central.main.SKILL_DATA_ARR;
               break;
            case this.BTN_PET:
               _loc2_ = "pet";
               _loc5_ = Central.main.PET_DATA.toArray();
               break;
            case this.BTN_ACCESSORY:
               _loc2_ = "acsy";
               _loc5_ = Central.main.ACCESSORY_DATA.toArray();
         }
         this.tabItemArr[param1] = {};
         this.tabItemArr[param1].newItemObjectList = [];
         this.tabItemArr[param1].normalItemObjectList = [];
         var _loc9_:int = 0;
         while(_loc9_ < _loc5_.length)
         {
            if(Boolean(_loc5_[_loc9_].forge_material) && _loc5_[_loc9_].forge_material.material != "")
            {
               _loc3_ = _loc5_[_loc9_].forge_material.material.split(",");
               for each(_loc4_ in _loc3_)
               {
                  _loc4_ = "item" + _loc4_.split(":")[0];
                  this.usefulitem.push(_loc4_);
                  if(this.eventMaterial.indexOf(_loc4_) >= 0 || this.eventMaterial2.indexOf(_loc4_) >= 0 || this.eventMaterial3.indexOf(_loc4_) >= 0)
                  {
                     this.newItemArr.push(_loc5_[_loc9_].id);
                     break;
                  }
               }
               if(this.newItemArr.indexOf(_loc5_[_loc9_].id) >= 0)
               {
                  if(this.curTab == this.BTN_HAIR)
                  {
                     if(_loc5_[_loc9_].gender == int(Central.main.getMainChar().getGender()))
                     {
                        this.tabItemArr[param1].newItemObjectList.push(_loc5_[_loc9_]);
                     }
                  }
                  else
                  {
                     this.tabItemArr[param1].newItemObjectList.push(_loc5_[_loc9_]);
                  }
               }
               else if(this.curTab == this.BTN_HAIR)
               {
                  if(_loc5_[_loc9_].gender == int(Central.main.getMainChar().getGender()))
                  {
                     this.tabItemArr[param1].normalItemObjectList.push(_loc5_[_loc9_]);
                  }
               }
               else
               {
                  this.tabItemArr[param1].normalItemObjectList.push(_loc5_[_loc9_]);
               }
            }
            _loc9_++;
         }
         if(this.tabItemArr[param1].normalItemObjectList.length > 0 || this.tabItemArr[param1].newItemObjectList.length > 0)
         {
            return true;
         }
         return false;
      }
      
      private function getTabList(param1:MovieClip) : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Array = [];
         for each(_loc2_ in this.tabSettings)
         {
            param1[_loc2_.tabName].visible = this.checkHaveItem(_loc2_.tabName);
            if(param1[_loc2_.tabName].visible)
            {
               _loc3_.push(_loc2_.tabName);
            }
         }
         param1[this.BTN_WEAPON].visible = true;
         param1[this.BTN_SKILL].visible = false;
         this.TabControl();
         return _loc3_;
      }
      
      private function updateTab() : void
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         var _loc3_:MovieClip = this["panelMC"];
         this.menuTabArr = this.getTabList(_loc3_);
         Central.main.shiftBtnPos(_loc3_,this.menuTabArr,Central.main.SHIFT_X_RIGHT);
         _loc1_ = 0;
         while(_loc1_ < this.menuTabArr.length)
         {
            _loc2_ = "";
            Central.main.hideDynamicTooltip(_loc3_[this.menuTabArr[_loc1_]]);
            switch(this.menuTabArr[_loc1_])
            {
               case this.BTN_WEAPON:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.WEAPON) + "</font>");
                  break;
               case this.BTN_BACKITEM:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + "</font>");
                  break;
               case this.BTN_PET:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.btnTxt(ButtonData.PETS) + "</font>");
                  break;
               case this.BTN_CLOTHING:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + "</font>");
                  break;
               case this.BTN_HAIR:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.HAIR) + "</font>");
                  break;
               case this.BTN_SKILL:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.SKILL) + "</font>");
                  break;
               case this.BTN_MATERIAL:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + "</font>");
                  break;
               case this.BTN_ESSENCE:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + "</font>");
                  break;
               case this.BTN_ITEM:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ITEM) + "</font>");
                  break;
               case this.BTN_ACCESSORY:
                  _loc2_ = String("<font size=\'16\'>" + Central.main.langLib.titleTxt(TitleData.ACCESSORY) + "</font>");
            }
            Central.main.showDynamicTooltip(_loc3_[this.menuTabArr[_loc1_]],_loc2_);
            this.TabControl();
            _loc1_++;
         }
      }
      
      public function TabControl() : void
      {
         var _loc1_:MovieClip = this["panelMC"];
         var _loc2_:int = 0;
         while(_loc2_ < this.menuTabArr.length)
         {
            if(this.menuTabArr[_loc2_] == this.curTab)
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
      
      public function onInitTabBtn(param1:MovieClip) : void
      {
         param1["icon"].mouseEnabled = false;
         if(!param1["btn"].hasEventListener(MouseEvent.CLICK))
         {
            param1["btn"].addEventListener(MouseEvent.CLICK,this.onClickTab);
         }
      }
      
      private function updateInvBar() : void
      {
         var _loc1_:MovieClip = this["panelMC"]["invBarMc"];
         var _loc2_:String = "";
         var _loc3_:Array = [];
         switch(this.curTab)
         {
            case this.BTN_WEAPON:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON);
               _loc2_ = "btnWeapon";
               break;
            case this.BTN_CLOTHING:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET);
               _loc2_ = "btnBodySet";
               break;
            case this.BTN_BACKITEM:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM);
               _loc2_ = "btnBackitem";
               break;
            case this.BTN_MATERIAL:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
               _loc2_ = "btnMaterial";
               break;
            case this.BTN_ESSENCE:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
               _loc2_ = "btnEssence";
               break;
            case this.BTN_ITEM:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
               _loc2_ = "btnItem";
               break;
            case this.BTN_ACCESSORY:
               _loc3_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY);
               _loc2_ = "btnAccessory";
               break;
            case this.BTN_SKILL:
            case this.BTN_PET:
            case this.BTN_HAIR:
               _loc3_ = [];
               _loc2_ = "btnWeapon";
         }
         if(this.curTab != this.BTN_SKILL && this.curTab != this.BTN_PET && this.curTab != this.BTN_HAIR)
         {
            _loc1_.visible = true;
            _loc1_["gearIcon"].gotoAndStop(_loc2_);
            this.updateInvBarMC(_loc1_,_loc3_.length);
         }
         else
         {
            _loc1_.visible = false;
         }
      }
      
      private function updatePageInfo() : void
      {
         var _loc1_:MovieClip = this["panelMC"];
         var _loc2_:String = String(this.curPage);
         var _loc3_:String = String(this.maxPage);
         if(!_loc1_["btnPrevPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.onClickPrevPage);
         }
         if(!_loc1_["btnNextPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnNextPage"].addEventListener(MouseEvent.CLICK,this.onClickNextPage);
         }
         if(this.curPage == 1)
         {
            _loc1_["btnPrevPage"].visible = false;
         }
         else
         {
            _loc1_["btnPrevPage"].visible = true;
         }
         if(this.curPage == this.maxPage)
         {
            _loc1_["btnNextPage"].visible = false;
         }
         else
         {
            _loc1_["btnNextPage"].visible = true;
         }
         if(this.maxPage == 0)
         {
            _loc1_["pagePattern1"].visible = false;
            _loc1_["pageTxt"].visible = false;
            _loc1_["pageTxt"].text = "";
            _loc1_["btnPrevPage"].visible = false;
            _loc1_["btnNextPage"].visible = false;
         }
         else
         {
            _loc1_["pagePattern1"].visible = true;
            _loc1_["pageTxt"].visible = true;
            _loc1_["pageTxt"].text = _loc2_ + "/" + _loc3_;
         }
      }
      
      private function updateSpecialItemInfo() : void
      {
         this["panelMC"]["itemTxt01"].text = this.getMaterialInvNum(this.WallFeedMaterialId);
         this["panelMC"]["itemTxt02"].text = this.getMaterialInvNum(this.RequestMaterialId);
         Central.main.initButton(this["panelMC"]["getMoreBtn01"],this.onClickGetMore01,this.langArr[30]);
         Central.main.initButton(this["panelMC"]["getMoreBtn02"],this.onClickGetMore02,this.langArr[31]);
      }
      
      private function onClickGetMore01(param1:MouseEvent) : void
      {
         this.selectedForgeMaterial = null;
         this.showForgeDetail(this.TYPE_WALLFEED_MATERIAL);
      }
      
      private function onClickGetMore02(param1:MouseEvent) : void
      {
         this.selectedForgeMaterial = null;
         this.showForgeDetail(this.TYPE_REQUEST_MATERIAL);
      }
      
      private function updateItemList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         var _loc4_:MovieClip = this["panelMC"];
         var _loc5_:uint = 0;
         _loc3_ = 0;
         while(_loc3_ < this.FORGE_PER_PAGE)
         {
            _loc4_["item_" + (_loc3_ + 1)].visible = false;
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this.FORGE_PER_PAGE)
         {
            _loc1_ = (this.curPage - 1) * this.FORGE_PER_PAGE + _loc3_;
            if(_loc1_ + 1 <= this.forgeObjectList.length)
            {
               this.updateItemMC(_loc1_,_loc4_["item_" + (_loc3_ + 1)],_loc3_);
               _loc5_++;
            }
            _loc3_++;
         }
         if(_loc4_["btnPrevPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc4_["btnPrevPage"].removeEventListener(MouseEvent.CLICK,this.onClickPrevPage);
         }
         if(_loc4_["btnNextPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc4_["btnNextPage"].removeEventListener(MouseEvent.CLICK,this.onClickNextPage);
         }
         TweenLite.to(_loc4_,0.6 + _loc5_ * 0.1,{"onComplete":this.activePageBtn});
      }
      
      private function activePageBtn() : void
      {
         this["panelMC"]["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         var _loc1_:MovieClip = this["panelMC"];
         if(!_loc1_["btnPrevPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.onClickPrevPage);
         }
         if(!_loc1_["btnNextPage"].hasEventListener(MouseEvent.CLICK))
         {
            _loc1_["btnNextPage"].addEventListener(MouseEvent.CLICK,this.onClickNextPage);
         }
      }
      
      private function updateItemMC(param1:uint, param2:MovieClip, param3:uint) : void
      {
         var _loc4_:Object = null;
         var _loc5_:* = null;
         var _loc6_:Object = this.forgeObjectList[param1];
         param2["itemIcon"].gotoAndStop(1);
         param2["itemIcon"]["highlight"].gotoAndStop(1);
         param2["itemIcon"]["iconMC"]["bordMC"].gotoAndStop(1);
         param2["greenMC"].gotoAndStop(1);
         param2["purpleMC"].gotoAndStop(1);
         param2["highlightMC"].gotoAndStop(1);
         if(this.newItemArr.indexOf(_loc6_.id) >= 0 || this.newItemArr.indexOf("pet" + String(_loc6_.id)) >= 0)
         {
            param2["itemIcon"]["newMc"].visible = true;
         }
         else
         {
            param2["itemIcon"]["newMc"].visible = false;
         }
         if(_loc6_.clsName != null)
         {
            _loc4_ = Item.getDisplayData("pet" + String(_loc6_.id));
         }
         else
         {
            _loc4_ = Item.getDisplayData(_loc6_.id);
         }
         GF.removeAllChild(param2["itemIcon"]["iconMC"]["iconHolder"]);
         GF.removeAllChild(param2["itemIcon"]["skillIcon"]["iconHolder"]);
         param2["itemIcon"]["iconMC"].visible = false;
         param2["itemIcon"]["skillIcon"].visible = false;
         if(_loc4_.type == "skill")
         {
            param2["itemIcon"]["skillIcon"].visible = true;
            param2["itemIcon"]["skillIcon"]["iconHolder"].addChild(_loc4_.mc);
         }
         else
         {
            param2["itemIcon"]["iconMC"].visible = true;
            param2["itemIcon"]["iconMC"]["iconHolder"].addChild(_loc4_.mc);
         }
         if(_loc4_.itemData.level != null)
         {
            param2["itemIcon"]["lvTxt"].text = _loc4_.itemData.level;
            param2["itemIcon"]["lvMc"].visible = true;
         }
         else
         {
            param2["itemIcon"]["lvTxt"].text = "";
            param2["itemIcon"]["lvMc"].visible = false;
         }
         if(_loc4_.itemData.premium)
         {
            param2["itemIcon"]["emblemMc"].visible = true;
         }
         else
         {
            param2["itemIcon"]["emblemMc"].visible = false;
         }
         var _loc7_:Array = [];
         var _loc8_:uint = 0;
         switch(this.curTab)
         {
            case this.BTN_WEAPON:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).toString();
               break;
            case this.BTN_BACKITEM:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).toString();
               break;
            case this.BTN_CLOTHING:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).toString();
               break;
            case this.BTN_MATERIAL:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).toString();
               break;
            case this.BTN_ESSENCE:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).toString();
               break;
            case this.BTN_ITEM:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).toString();
               break;
            case this.BTN_HAIR:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_HAIR).toString();
               break;
            case this.BTN_SKILL:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_SKILL).toString();
               break;
            case this.BTN_ACCESSORY:
               _loc5_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY).toString();
               break;
            case this.BTN_PET:
               _loc5_ = "";
               break;
            default:
               _loc5_ = "";
         }
         _loc5_ += ",";
         _loc7_ = _loc5_.split(String(_loc6_.id) + ",");
         if(int(_loc7_.length - 1) >= 1)
         {
            if(this.curTab == this.BTN_CLOTHING || this.curTab == this.BTN_HAIR || this.curTab == this.BTN_SKILL)
            {
               param2["itemIcon"]["ownTxt"].text = " " + Central.main.langLib.titleTxt(TitleData.OWNED_TXT);
            }
            else
            {
               param2["itemIcon"]["ownTxt"].text = Central.main.langLib.titleTxt(TitleData.OWNED_TXT) + ":" + (_loc7_.length - 1);
            }
         }
         else
         {
            param2["itemIcon"]["ownTxt"].text = "";
         }
         if(this.curTab == this.BTN_CLOTHING)
         {
            if(Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,_loc6_.id,true))
            {
               param2["itemIcon"]["ownTxt"].text = " " + Central.main.langLib.titleTxt(TitleData.OWNED_TXT);
            }
         }
         Central.main.hideDynamicTooltip(param2["itemIcon"]);
         Central.main.showDynamicTooltip(param2["itemIcon"],String("<font size=\'16\'>" + _loc4_.tooltip + "</font>"));
         param2["forgeBtn"].type = param1;
         Central.main.initButton(param2["forgeBtn"],this.onClickForgeBtn,this.langArr[16]);
         this.wpnId = "wpn" + _loc6_.forge_base;
         param2["forgeBtn"].state = this.updateForgeIngre(_loc6_.forge_base,_loc6_.forge_material.material,param2);
         if(param2["forgeBtn"].state.enough)
         {
            param2["greenMC"].gotoAndStop("enough");
         }
         else
         {
            param2["greenMC"].gotoAndStop("not_enough");
         }
         if(_loc6_.id == this.highlightItemId)
         {
            this.highlightItemId = "";
            param2["highlightMC"].play();
         }
         param2.alpha = 0;
         param2.visible = true;
         TweenLite.to(param2,0.6,{
            "alpha":1,
            "delay":param3 * 0.1,
            "onComplete":null
         });
      }
      
      private function updateForgeIngre(param1:uint, param2:String, param3:MovieClip) : Object
      {
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:Object = new Object();
         _loc6_.enough = true;
         var _loc7_:Array = param2.split(",");
         var _loc8_:Object = new Object();
         var _loc9_:String = "";
         var _loc10_:uint = 0;
         var _loc11_:String = "";
         if(param1 != 0)
         {
            param3["item_" + _loc10_].visible = true;
            switch(this.curTab)
            {
               case this.BTN_WEAPON:
                  _loc11_ = "wpn";
                  break;
               case this.BTN_BACKITEM:
                  _loc11_ = "back";
                  break;
               case this.BTN_CLOTHING:
                  _loc11_ = "set";
                  break;
               case this.BTN_HAIR:
                  _loc11_ = "hair";
                  break;
               case this.BTN_SKILL:
                  _loc11_ = "skill";
                  break;
               case this.BTN_MATERIAL:
               case this.BTN_ESSENCE:
               case this.BTN_ITEM:
                  _loc11_ = "item";
                  break;
               case this.BTN_PET:
                  _loc11_ = "pet";
                  break;
               case this.BTN_ACCESSORY:
                  _loc11_ = "acsy";
            }
            if(this.updateForgeIngreMC(_loc11_ + String(param1),1,param3["item_" + _loc10_]) == false)
            {
               if(_loc6_.enough)
               {
                  _loc6_.enough = false;
                  _loc6_.type = this.TYPE_ORIGINAL_BASE;
               }
            }
            _loc10_++;
         }
         _loc5_ = 0;
         while(_loc10_ < this.FORGE_MATERIAL_MAX)
         {
            if(_loc5_ + 1 <= _loc7_.length)
            {
               param3["item_" + _loc10_].visible = true;
               _loc9_ = "item" + _loc7_[_loc5_].split(":")[0];
               _loc4_ = uint(int(_loc7_[_loc5_].split(":")[1]));
               if(this.updateForgeIngreMC(_loc9_,_loc4_,param3["item_" + _loc10_]) == false)
               {
                  if(_loc6_.enough)
                  {
                     _loc6_.enough = false;
                  }
                  if(_loc6_.type != this.TYPE_ORIGINAL_BASE)
                  {
                     if(_loc9_ == "item" + this.RequestMaterialId)
                     {
                        _loc6_.type = this.TYPE_REQUEST_MATERIAL;
                     }
                     else if(_loc9_ == "item" + this.WallFeedMaterialId)
                     {
                        _loc6_.type = this.TYPE_WALLFEED_MATERIAL;
                     }
                     else if(this.eventMaterial.indexOf(_loc9_) >= 0)
                     {
                        if(this.isEventEnd)
                        {
                           _loc6_.type = this.TYPE_EVENT_END;
                        }
                        else
                        {
                           _loc6_.type = this.TYPE_EVENT_MATERIAL;
                        }
                     }
                     else if(this.eventMaterial2.indexOf(_loc9_) >= 0)
                     {
                        if(this.isEventEnd2)
                        {
                           _loc6_.type = this.TYPE_EVENT_END2;
                        }
                        else
                        {
                           _loc6_.type = this.TYPE_EVENT_MATERIAL2;
                        }
                     }
                     else if(this.eventMaterial3.indexOf(_loc9_) >= 0)
                     {
                        if(this.isEventEnd3)
                        {
                           _loc6_.type = this.TYPE_EVENT_END3;
                        }
                        else
                        {
                           _loc6_.type = this.TYPE_EVENT_MATERIAL3;
                        }
                     }
                     else if(this.expiredMaterial.indexOf(_loc9_) >= 0)
                     {
                        _loc6_.type = this.TYPE_EXPIRED_MATERIAL;
                     }
                     else
                     {
                        _loc6_.type = this.TYPE_HUNTING_MATERIAL;
                     }
                  }
               }
            }
            else
            {
               param3["item_" + _loc10_].visible = false;
            }
            _loc10_++;
            _loc5_++;
         }
         if(!Central.main.toolkit.hasItem(this.wpnId) && this.eventMaterial.indexOf(this.wpnId) >= 0)
         {
            if(this.isEventEnd)
            {
               _loc6_.type = this.TYPE_EVENT_END;
            }
            else
            {
               _loc6_.type = this.TYPE_EVENT_MATERIAL;
            }
         }
         else if(!Central.main.toolkit.hasItem(this.wpnId) && this.eventMaterial2.indexOf(this.wpnId) >= 0)
         {
            if(this.isEventEnd2)
            {
               _loc6_.type = this.TYPE_EVENT_END2;
            }
            else
            {
               _loc6_.type = this.TYPE_EVENT_MATERIAL2;
            }
         }
         else if(!Central.main.toolkit.hasItem(this.wpnId) && this.eventMaterial3.indexOf(this.wpnId) >= 0)
         {
            if(this.isEventEnd3)
            {
               _loc6_.type = this.TYPE_EVENT_END3;
            }
            else
            {
               _loc6_.type = this.TYPE_EVENT_MATERIAL3;
            }
         }
         return _loc6_;
      }
      
      private function updateForgeIngreMC(param1:String, param2:uint, param3:MovieClip) : Boolean
      {
         var _loc4_:Object = null;
         var _loc5_:Boolean = true;
         var _loc6_:Object = new Object();
         var _loc7_:* = "";
         var _loc8_:Array = [];
         var _loc9_:Array = [];
         var _loc10_:uint = 0;
         var _loc11_:String = "";
         var _loc12_:String = "";
         if(param1.indexOf("wpn") >= 0)
         {
            if(Central.main.getMainChar().hasItem(InventoryData.TYPE_WEAPON,param1))
            {
               _loc10_ = 1;
            }
            else
            {
               _loc10_ = 0;
            }
         }
         else if(param1.indexOf("back") >= 0)
         {
            if(Central.main.getMainChar().hasItem(InventoryData.TYPE_BACK_ITEM,param1))
            {
               _loc10_ = 1;
            }
            else
            {
               _loc10_ = 0;
            }
         }
         else if(param1.indexOf("skill") >= 0)
         {
            if(Central.main.getMainChar().hasItem(InventoryData.TYPE_SKILL,param1))
            {
               _loc10_ = 1;
            }
            else
            {
               _loc10_ = 0;
            }
         }
         else if(param1.indexOf("set") >= 0)
         {
            if(Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,param1))
            {
               _loc10_ = 1;
            }
            else
            {
               _loc10_ = 0;
            }
         }
         else
         {
            _loc7_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).toString() + "," + Central.main.getMainChar().getInventory(InventoryData.TYPE_CURRENCY).toString();
            _loc7_ = _loc7_ + ",";
            _loc8_ = _loc7_.split(String(param1) + ",");
            if(int(_loc8_.length - 1) >= 1)
            {
               _loc10_ = _loc8_.length - 1;
            }
         }
         _loc6_ = Item.getDisplayData(param1);
         param3["itemIcon"]["iconMC"].visible = false;
         param3["itemIcon"]["skillIcon"].visible = false;
         if(_loc6_.type == "skill")
         {
            GF.removeAllChild(param3["itemIcon"]["skillIcon"]["iconHolder"]);
            Central.main.hideDynamicTooltip(param3["itemIcon"]["skillIcon"]);
            param3["itemIcon"]["skillIcon"].visible = true;
            param3["itemIcon"]["skillIcon"]["iconHolder"].addChild(_loc6_.mc);
            Central.main.showDynamicTooltip(param3["itemIcon"]["skillIcon"],String("<font size=\'16\'>" + _loc6_.tooltip + "</font>"));
         }
         else
         {
            GF.removeAllChild(param3["itemIcon"]["iconMC"]["iconHolder"]);
            Central.main.hideDynamicTooltip(param3["itemIcon"]["iconMC"]);
            param3["itemIcon"]["iconMC"].visible = true;
            param3["itemIcon"]["iconMC"]["iconHolder"].addChild(_loc6_.mc);
            Central.main.showDynamicTooltip(param3["itemIcon"]["iconMC"],String("<font size=\'16\'>" + _loc6_.tooltip + "</font>"));
         }
         if(_loc10_ >= param2)
         {
            _loc10_ = param2;
         }
         _loc11_ = String(_loc10_);
         _loc12_ = String(param2);
         if(_loc10_ >= param2)
         {
            param3["txt1"].htmlText = "<font color=\'#00FF00\'>" + _loc11_ + "</font>";
            param3["txt2"].htmlText = "<font color=\'#00FF00\'>" + _loc12_ + "</font>";
         }
         else
         {
            param3["txt1"].htmlText = "<font color=\'#FF0000\'>" + _loc11_ + "</font>";
            param3["txt2"].htmlText = "<font color=\'#FF0000\'>" + _loc12_ + "</font>";
            _loc5_ = false;
         }
         return _loc5_;
      }
      
      private function onClickForgeBtn(param1:MouseEvent) : void
      {
         var _loc2_:String = "";
         this.selectedItem = this.forgeObjectList[param1.currentTarget.type];
         if(Boolean(this.selectedItem.premium) && Account.getAccountType() == Account.FREE)
         {
            this.showUpgradePage();
            return;
         }
         var _loc3_:HashMap = Central.main.getMainChar().getSkillTypes(true);
         if(this.curTab == this.BTN_SKILL)
         {
            if(Central.main.getMainChar().hasSkill(this.selectedItem.id))
            {
               Central.main.showInfo(this.langArr[35]);
               return;
            }
            if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
            {
               if(int(_loc3_.toArray().length) >= 3)
               {
                  if(!Central.main.getMainChar().hasSkillType(this.selectedItem.type) && this.selectedItem.type != this.SKILL_GENJUTSU && this.selectedItem.type != this.SKILL_TAIJUTSU)
                  {
                     Central.main.showInfo(this.langArr[34]);
                     return;
                  }
               }
            }
            else if(int(_loc3_.toArray().length) >= 2)
            {
               if(!Central.main.getMainChar().hasSkillType(this.selectedItem.type) && this.selectedItem.type != this.SKILL_GENJUTSU && this.selectedItem.type != this.SKILL_TAIJUTSU)
               {
                  Central.main.showUpgradeAccount(Central.main.langLib.get(1450),"Academy");
                  return;
               }
            }
         }
         if(this.curTab == this.BTN_CLOTHING)
         {
            if(Central.main.getMainChar().getBodySet() == this.selectedItem.id || Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,this.selectedItem.id)))
            {
               Central.main.showInfo(this.langArr[35]);
               return;
            }
         }
         if(this.curTab == this.BTN_HAIR)
         {
            if(Central.main.getMainChar().getHair() == this.selectedItem.id || Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_HAIR,this.selectedItem.id)))
            {
               Central.main.showInfo(this.langArr[35]);
               return;
            }
         }
         if(this.curTab == this.BTN_PET)
         {
            if(Central.main.getMainChar().hasItem(InventoryData.TYPE_PET,"pet" + this.selectedItem.id))
            {
               Central.main.showInfo(this.langArr[35]);
               return;
            }
         }
         if(Boolean(this.forgeObjectList[param1.currentTarget.type].forge_base) && this.forgeObjectList[param1.currentTarget.type].forge_base != 0)
         {
            switch(this.curTab)
            {
               case this.BTN_WEAPON:
                  _loc2_ = "wpn";
                  break;
               case this.BTN_BACKITEM:
                  _loc2_ = "back";
                  break;
               case this.BTN_CLOTHING:
                  _loc2_ = "set";
                  break;
               case this.BTN_HAIR:
                  _loc2_ = "hair";
                  break;
               case this.BTN_SKILL:
                  _loc2_ = "skill";
                  break;
               case this.BTN_MATERIAL:
               case this.BTN_ESSENCE:
               case this.BTN_ITEM:
                  _loc2_ = "item";
                  break;
               case this.BTN_PET:
                  _loc2_ = "pet";
                  break;
               case this.BTN_ACCESSORY:
                  _loc2_ = "acsy";
            }
            this.selectedOriginalBaseId = _loc2_ + this.forgeObjectList[param1.currentTarget.type].forge_base;
         }
         else
         {
            this.selectedOriginalBaseId == null;
         }
         this.selectedForgeMaterial = String(this.selectedItem.forge_material.material).split(",");
         if(param1.currentTarget.state.enough)
         {
            this.gotoForgeObject();
         }
         else
         {
            this.showForgeDetail(param1.currentTarget.state.type);
         }
      }
      
      private function showForgeDetail(param1:String) : void
      {
         var _loc2_:String = "";
         switch(param1)
         {
            case this.TYPE_ORIGINAL_BASE:
               _loc2_ = "forgeDetailMC01";
               this.onShowForgeDetail01();
               break;
            case this.TYPE_HUNTING_MATERIAL:
               _loc2_ = "forgeDetailMC02";
               this.onShowForgeDetail02();
               break;
            case this.TYPE_REQUEST_MATERIAL:
               _loc2_ = "forgeDetailMC04";
               this.onShowForgeDetail04();
               break;
            case this.TYPE_WALLFEED_MATERIAL:
               _loc2_ = "forgeDetailMC03";
               this.onShowForgeDetail03();
               break;
            case this.TYPE_EVENT_MATERIAL:
            case this.TYPE_EVENT_MATERIAL2:
            case this.TYPE_EVENT_MATERIAL3:
               _loc2_ = "forgeDetailMC05";
               this.onShowForgeDetail05(param1);
               break;
            case this.TYPE_EVENT_END:
               Central.main.showOk(AppData.lang == AppData.ZH ? this.eventName + "已正式完結，相關素材不能再入手" : this.eventName + " Event is ended. You cannot get related materials.");
               return;
            case this.TYPE_EVENT_END2:
               Central.main.showOk(AppData.lang == AppData.ZH ? this.eventName2 + "已正式完結，相關素材不能再入手" : this.eventName2 + " Event is ended. You cannot get related materials.");
               return;
            case this.TYPE_EVENT_END3:
               Central.main.showOk(AppData.lang == AppData.ZH ? this.eventName3 + "已正式完結，相關素材不能再入手" : this.eventName3 + " Event is ended. You cannot get related materials.");
               return;
            case this.TYPE_EXPIRED_MATERIAL:
               Central.main.showOk(this.langArr[51]);
               return;
         }
         this[_loc2_].visible = true;
         this[_loc2_].alpha = 0;
         this[_loc2_].x = 0;
         TweenLite.to(this[_loc2_],0.4,{
            "alpha":1,
            "onComplete":null
         });
      }
      
      private function exitForgeDetail01(param1:MouseEvent = null) : void
      {
         TweenLite.to(this["forgeDetailMC01"],0.4,{
            "alpha":0,
            "onComplete":this.invisibleForgeDetailMC
         });
      }
      
      private function exitForgeDetail02(param1:MouseEvent = null) : void
      {
         TweenLite.to(this["forgeDetailMC02"],0.4,{
            "alpha":0,
            "onComplete":this.invisibleForgeDetailMC
         });
      }
      
      private function exitForgeDetail03(param1:MouseEvent = null) : void
      {
         TweenLite.to(this["forgeDetailMC03"],0.4,{
            "alpha":0,
            "onComplete":this.invisibleForgeDetailMC
         });
      }
      
      private function exitForgeDetail04(param1:MouseEvent = null) : void
      {
         TweenLite.to(this["forgeDetailMC04"],0.4,{
            "alpha":0,
            "onComplete":this.invisibleForgeDetailMC
         });
      }
      
      private function exitForgeDetail05(param1:MouseEvent = null) : void
      {
         TweenLite.to(this["forgeDetailMC05"],0.4,{
            "alpha":0,
            "onComplete":this.invisibleForgeDetailMC
         });
      }
      
      private function invisibleForgeDetailMC() : void
      {
         this["forgeDetailMC01"].visible = false;
         this["forgeDetailMC02"].visible = false;
         this["forgeDetailMC03"].visible = false;
         this["forgeDetailMC04"].visible = false;
         this["forgeDetailMC05"].visible = false;
      }
      
      public function onShowForgeDetail01(param1:MouseEvent = null) : void
      {
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         var _loc4_:MovieClip = this["forgeDetailMC01"]["panel"];
         var _loc5_:uint = 0;
         _loc4_.stop();
         var _loc6_:String = "";
         var _loc7_:uint = 0;
         _loc4_["titleTxt1"].text = this.langArr[1];
         _loc4_["displayTxt1"].text = this.langArr[2];
         _loc4_["detailTxt1"].text = this.langArr[3];
         if(this.selectedOriginalBaseId == "wpn1371")
         {
            _loc4_["detailTxt1"].text = AppData.lang == AppData.ZH ? "從" + this.eventName3 + "取得" : "Get it in " + this.eventName3;
            Central.main.initButton(_loc4_["goBtn1"],this.gotoEvent3,this.langArr[40]);
            _loc4_["goBtn1"].filters = null;
         }
         else
         {
            trace("OUT OF! this.selectedOriginalBaseId == wpn1371");
            Central.main.initButton(_loc4_["goBtn1"],this.gotoForgeOriginalBase,this.langArr[18]);
         }
         _loc4_["btnClose"].addEventListener(MouseEvent.CLICK,this.exitForgeDetail01);
         _loc4_["itemIcon"].gotoAndStop(1);
         _loc4_["itemIcon"]["iconMC"]["bordMC"].gotoAndStop(1);
         _loc4_["itemIcon"]["highlight"].gotoAndStop(1);
         _loc4_["itemIcon"]["ownTxt"].text = "";
         if(this.selectedOriginalBaseId != "" && this.selectedOriginalBaseId != null)
         {
            _loc4_["itemIcon"].visible = true;
            _loc2_ = Item.getDisplayData(this.selectedOriginalBaseId);
            _loc4_["itemIcon"]["iconMC"].visible = false;
            _loc4_["itemIcon"]["skillIcon"].visible = false;
            if(_loc2_.type == "skill")
            {
               GF.removeAllChild(_loc4_["itemIcon"]["skillIcon"]["iconHolder"]);
               _loc4_["itemIcon"]["skillIcon"].visible = true;
               _loc4_["itemIcon"]["skillIcon"]["iconHolder"].addChild(_loc2_.mc);
            }
            else
            {
               GF.removeAllChild(_loc4_["itemIcon"]["iconMC"]["iconHolder"]);
               _loc4_["itemIcon"]["iconMC"].visible = true;
               _loc4_["itemIcon"]["iconMC"]["iconHolder"].addChild(_loc2_.mc);
            }
            Central.main.showDynamicTooltip(_loc4_["itemIcon"],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
            _loc4_["itemIcon"]["lvTxt"].text = _loc2_.itemData.level;
            if(_loc2_.premium)
            {
               _loc4_["itemIcon"]["emblemMc"].visible = true;
            }
            else
            {
               _loc4_["itemIcon"]["emblemMc"].visible = false;
            }
         }
      }
      
      public function onShowForgeDetail02(param1:MouseEvent = null) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:MovieClip = this["forgeDetailMC02"]["panel"];
         var _loc4_:uint = 0;
         var _loc5_:String = "";
         var _loc6_:uint = 0;
         _loc3_.stop();
         _loc3_["titleTxt2"].text = this.langArr[4];
         _loc3_["displayTxt2"].text = this.langArr[5];
         _loc3_["detailTxt2"].text = this.langArr[6];
         Central.main.initButton(_loc3_["goBtn2"],this.gotoHuntingHouse,this.langArr[14]);
         _loc3_["btnClose"].addEventListener(MouseEvent.CLICK,this.exitForgeDetail02);
         var _loc7_:Boolean = true;
         _loc2_ = 0;
         while(_loc2_ < this.FORGE_MATERIAL_MAX - 2)
         {
            _loc3_["item_" + _loc2_].visible = false;
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.FORGE_MATERIAL_MAX - 2)
         {
            if(_loc2_ + 1 <= this.selectedForgeMaterial.length)
            {
               _loc5_ = "item" + this.selectedForgeMaterial[_loc2_].split(":")[0];
               _loc6_ = uint(int(this.selectedForgeMaterial[_loc2_].split(":")[1]));
               if(_loc5_ != "item" + this.RequestMaterialId && _loc5_ != "item" + this.WallFeedMaterialId)
               {
                  if(!this.updateForgeIngreMC(_loc5_,_loc6_,_loc3_["item_" + _loc4_]))
                  {
                     _loc7_ = false;
                  }
                  _loc3_["item_" + _loc4_].visible = true;
                  _loc4_++;
               }
            }
            _loc2_++;
         }
      }
      
      public function onShowForgeDetail03(param1:MouseEvent = null) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:MovieClip = this["forgeDetailMC03"]["panel"];
         var _loc4_:uint = 0;
         var _loc5_:String = "";
         var _loc6_:uint = 0;
         _loc3_.stop();
         Central.main.initButton(_loc3_["goBtn3"],this.gotoSendWallPost,this.langArr[10]);
         _loc3_["titleTxt3"].text = this.langArr[7];
         _loc3_["displayTxt3"].text = this.langArr[8];
         _loc3_["detailTxt3"].text = this.langArr[9];
         _loc3_["btnClose"].addEventListener(MouseEvent.CLICK,this.exitForgeDetail03);
         if(this.selectedForgeMaterial == null)
         {
            _loc3_["titleTxt3"].text = "";
            this.updateForgeIngreMC("item" + this.WallFeedMaterialId,0,_loc3_["item_0"]);
            _loc3_["item_0"]["txt1"].text = "";
            _loc3_["item_0"]["txt2"].text = "";
            _loc3_["item_0"]["icon_1"].visible = false;
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < this.selectedForgeMaterial.length)
            {
               if(this.selectedForgeMaterial[_loc2_].split(":")[0] == this.WallFeedMaterialId)
               {
                  _loc5_ = "item" + this.selectedForgeMaterial[_loc2_].split(":")[0];
                  _loc6_ = uint(int(this.selectedForgeMaterial[_loc2_].split(":")[1]));
                  _loc3_["item_0"]["icon_1"].visible = true;
                  this.updateForgeIngreMC(_loc5_,_loc6_,_loc3_["item_0"]);
               }
               _loc2_++;
            }
         }
      }
      
      public function onShowForgeDetail04(param1:MouseEvent = null) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:MovieClip = this["forgeDetailMC04"]["panel"];
         var _loc4_:uint = 0;
         var _loc5_:String = "";
         var _loc6_:uint = 0;
         _loc3_.stop();
         Central.main.initButton(_loc3_["goBtn4"],this.gotoSendRequest,this.langArr[19]);
         _loc3_["titleTxt4"].text = this.langArr[11];
         _loc3_["displayTxt4"].text = this.langArr[12];
         _loc3_["detailTxt4"].text = this.langArr[13];
         _loc3_["btnClose"].addEventListener(MouseEvent.CLICK,this.exitForgeDetail04);
         if(this.selectedForgeMaterial == null)
         {
            _loc3_["titleTxt4"].text = "";
            this.updateForgeIngreMC("item" + this.RequestMaterialId,0,_loc3_["item_0"]);
            _loc3_["item_0"]["txt1"].text = "";
            _loc3_["item_0"]["txt2"].text = "";
            _loc3_["item_0"]["icon_1"].visible = false;
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < this.selectedForgeMaterial.length)
            {
               if(this.selectedForgeMaterial[_loc2_].split(":")[0] == this.RequestMaterialId)
               {
                  _loc5_ = "item" + this.selectedForgeMaterial[_loc2_].split(":")[0];
                  _loc6_ = uint(int(this.selectedForgeMaterial[_loc2_].split(":")[1]));
                  _loc3_["item_0"]["icon_1"].visible = true;
                  this.updateForgeIngreMC(_loc5_,_loc6_,_loc3_["item_0"]);
               }
               _loc2_++;
            }
         }
      }
      
      public function onShowForgeDetail05(param1:String) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:MovieClip = this["forgeDetailMC05"]["panel"];
         var _loc4_:uint = 0;
         var _loc5_:String = "";
         var _loc6_:uint = 0;
         _loc3_.stop();
         _loc3_["btnClose"].addEventListener(MouseEvent.CLICK,this.exitForgeDetail05);
         _loc3_["titleTxt2"].text = this.langArr[4];
         _loc3_["displayTxt2"].text = this.langArr[5];
         if(param1 == this.TYPE_EVENT_MATERIAL)
         {
            _loc3_["detailTxt2"].text = AppData.lang == AppData.ZH ? "從" + this.eventName + "取得" : "Get it in " + this.eventName;
            Central.main.initButton(_loc3_["goBtn2"],this.gotoEvent,this.langArr[40]);
            _loc3_["goBtn2"].filters = null;
         }
         else if(param1 == this.TYPE_EVENT_MATERIAL2)
         {
            _loc3_["detailTxt2"].text = AppData.lang == AppData.ZH ? "從" + this.eventName2 + "取得" : "Get it in " + this.eventName2;
            Central.main.initButton(_loc3_["goBtn2"],this.gotoEvent2,this.langArr[40]);
            _loc3_["goBtn2"].filters = null;
         }
         else if(param1 == this.TYPE_EVENT_MATERIAL3)
         {
            _loc3_["detailTxt2"].text = AppData.lang == AppData.ZH ? "從" + this.eventName3 + "取得" : "Get it in " + this.eventName3;
            Central.main.initButton(_loc3_["goBtn2"],this.gotoEvent3,this.langArr[40]);
            _loc3_["goBtn2"].filters = null;
         }
         var _loc7_:Boolean = true;
         _loc2_ = 0;
         while(_loc2_ < this.FORGE_MATERIAL_MAX - 2)
         {
            _loc3_["item_" + _loc2_].visible = false;
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.FORGE_MATERIAL_MAX - 2)
         {
            if(_loc2_ + 1 <= this.selectedForgeMaterial.length)
            {
               _loc5_ = "item" + this.selectedForgeMaterial[_loc2_].split(":")[0];
               _loc6_ = uint(int(this.selectedForgeMaterial[_loc2_].split(":")[1]));
               if(_loc5_ != "item" + this.RequestMaterialId && _loc5_ != "item" + this.WallFeedMaterialId)
               {
                  if(!this.updateForgeIngreMC(_loc5_,_loc6_,_loc3_["item_" + _loc4_]))
                  {
                     _loc7_ = false;
                  }
                  _loc3_["item_" + _loc4_].visible = true;
                  _loc4_++;
               }
            }
            _loc2_++;
         }
      }
      
      private function gotoForgeObject() : void
      {
         if(this.checkInventoryFull())
         {
            Central.main.showInfo(this.langArr[17]);
         }
         else
         {
            Central.main.showAmfLoading();
            if(this.curTab == this.BTN_PET)
            {
               Central.main.amfClient.service("ItemDAO.forgeObject",[Central.main.account.getAccountSessionKey(),"pet" + this.selectedItem.id,AppData.lang],this.forgeObjectResult);
            }
            else
            {
               Central.main.amfClient.service("ItemDAO.forgeObject",[Central.main.account.getAccountSessionKey(),this.selectedItem.id,AppData.lang],this.forgeObjectResult);
            }
         }
      }
      
      private function forgeObjectResult(param1:Object = null) : void
      {
         var materials:Array = null;
         var entry:String = null;
         var parts:Array = null;
         var itemId:String = null;
         var quantity:int = 0;
         var i:int = 0;
         var swfToLoad:Array = null;
         var playerPet:* = undefined;
         var tempArr:Array = null;
         var response:Object = param1;
         var petData:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            Out.debug("MAT: ",response.materials);
            materials = String(response.materials).split(",");
            for each(entry in materials)
            {
               parts = entry.split(":");
               if(parts.length == 2)
               {
                  itemId = String("item" + parts[0]);
                  quantity = int(parts[1]);
                  i = 0;
                  while(i < quantity)
                  {
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_MATERIAL,itemId);
                     i++;
                  }
               }
            }
            if(response.already_upgrade == 1)
            {
               Central.main.showOk(AppData.lang == AppData.ZH ? "每個技能只能換領一次" : "Each skill could be claimed ONCE only.",new Function());
               return;
            }
            if(Central.main.Features.PANEL_TUTORIAL_2)
            {
               Central.main.tutorial.module.updateTutorial();
            }
            if(this.selectedOriginalBaseId != "" && this.selectedOriginalBaseId != null)
            {
               switch(this.curTab)
               {
                  case this.BTN_WEAPON:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_WEAPON,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_BACKITEM:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_BACK_ITEM,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_CLOTHING:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_BODY_SET,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_HAIR:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_HAIR,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_SKILL:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_SKILL,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_MATERIAL:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_MATERIAL,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_ESSENCE:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_ITEM:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_ITEM,this.selectedOriginalBaseId);
                     break;
                  case this.BTN_ACCESSORY:
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_ACCESSORY,this.selectedOriginalBaseId);
               }
            }
            switch(this.curTab)
            {
               case this.BTN_WEAPON:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String(this.selectedItem.id));
                  break;
               case this.BTN_BACKITEM:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String(this.selectedItem.id));
                  break;
               case this.BTN_CLOTHING:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,String(this.selectedItem.id));
                  break;
               case this.BTN_HAIR:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,String(this.selectedItem.id));
                  break;
               case this.BTN_SKILL:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,String(this.selectedItem.id));
                  break;
               case this.BTN_MATERIAL:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_MATERIAL,String(this.selectedItem.id));
                  break;
               case this.BTN_ESSENCE:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(this.selectedItem.id));
                  break;
               case this.BTN_ITEM:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String(this.selectedItem.id));
                  break;
               case this.BTN_ACCESSORY:
                  Central.main.getMainChar().addInventory(InventoryData.TYPE_ACCESSORY,String(this.selectedItem.id));
                  break;
               case this.BTN_PET:
                  if(response.player_pet)
                  {
                     swfToLoad = [];
                     petData = response.player_pet;
                     if(petData.equipped)
                     {
                        playerPet = Central.main.dataParser.parsePetData(petData);
                        Central.main.getMainChar().initStandbyPet(playerPet,petData.swfName,petData.clsName);
                        swfToLoad = [];
                        swfToLoad.push("swf/pets/" + this.selectedItem.swfName + ".swf");
                        Central.main.enableMenu();
                        this.pet_id = petData.id;
                     }
                     if(swfToLoad)
                     {
                        Central.main.loadSwf(swfToLoad,this.loadPetFinish,null,Central.main.langLib.get(102));
                     }
                     else
                     {
                        this.loadPetFinish();
                     }
                     Central.main.showInfo(Central.main.langLib.get(55) + petData.name);
                  }
                  if(response.expiry_data)
                  {
                     tempArr = Central.main.getMainChar().getData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR);
                     tempArr.push(response.expiry_data);
                     Central.main.getMainChar().updateData(DBCharacterData.EXPIRY_ITEM_CURRENT_EXPIRY_ARR,tempArr);
                  }
            }
            try
            {
               if(Central.main.getMainChar().getData(DBCharacterData.LEVEL) >= 1 || Central.main.getMainChar().getData(DBCharacterData.LEVEL) <= 80)
               {
                  if(this.curTab == this.BTN_PET)
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_MATERIAL_MARKET,Central.main.getMainChar().getData(DBCharacterData.LEVEL),String("pet" + this.selectedItem.id));
                  }
                  else
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.TRACK_MATERIAL_MARKET,Central.main.getMainChar().getData(DBCharacterData.LEVEL),String(this.selectedItem.id));
                  }
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_MATERIAL_MARKET >> " + err.message);
            }
            this.updateSpecialItemInfo();
            this.updateItemList();
            this.updateInvBar();
         }
      }
      
      private function loadPetFinish(param1:Object = null) : void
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
                  _loc2_[_loc3_].loadedSwf = param1["swf/pets/" + this.selectedItem.swfName + ".swf"];
               }
               _loc3_++;
            }
         }
         Central.main.updateMenu();
         Central.main.hideAmfLoading();
      }
      
      public function onRemoveTab(param1:MovieClip) : void
      {
      }
      
      public function onTab(param1:MovieClip) : void
      {
         param1.stop();
         param1["btn"].stop();
      }
      
      private function onClickPrevPage(param1:MouseEvent) : void
      {
         if(this.curPage > 1)
         {
            --this.curPage;
         }
         this.updatePageInfo();
         this.updateItemList();
      }
      
      private function onClickNextPage(param1:MouseEvent) : void
      {
         if(this.curPage != this.maxPage)
         {
            ++this.curPage;
         }
         this.updatePageInfo();
         this.updateItemList();
      }
      
      private function updateInvBarMC(param1:MovieClip, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = param2;
         var _loc6_:int = 200;
         param1["invMax"].text = "";
         param1["timebarMC"].visible = false;
         param1["timebarMC2"].visible = false;
         param1["timebarMC3"].visible = false;
         param1["invTitle"].text = Central.main.langLib.get(1576) + ":";
         switch(this.curTab)
         {
            case this.BTN_WEAPON:
               _loc5_ += 1;
               _loc6_ = int(Data.INV_SPACE_WEAPON);
               _loc3_ = 66;
               _loc4_ = 133;
               break;
            case this.BTN_CLOTHING:
               _loc5_ += 1;
               _loc6_ = int(Data.INV_SPACE_BODYSET);
               _loc3_ = 66;
               _loc4_ = 133;
               break;
            case this.BTN_ACCESSORY:
               if(Central.main.getMainChar().getAccessory() != "")
               {
                  _loc5_ += 1;
               }
               _loc6_ = int(Data.INV_SPACE_ACCESSORY);
               _loc3_ = 66;
               _loc4_ = 133;
               break;
            case this.BTN_BACKITEM:
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  _loc5_ += 1;
               }
               _loc6_ = int(Data.INV_SPACE_BODYSET);
               _loc3_ = 66;
               _loc4_ = 133;
               break;
            case this.BTN_MATERIAL:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  _loc6_ = int(Data.INV_SPACE_MATERIAL_PREMIUM);
                  _loc3_ = 133;
                  _loc4_ = 267;
               }
               else
               {
                  _loc6_ = int(Data.INV_SPACE_MATERIAL_FREE);
                  _loc3_ = 66;
                  _loc4_ = 133;
               }
               break;
            case this.BTN_ESSENCE:
               _loc6_ = int(Data.INV_SPACE_ESSENCE);
               _loc3_ = 66;
               _loc4_ = 133;
               break;
            case this.BTN_ITEM:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  _loc6_ = int(Data.INV_SPACE_PREMIUM);
                  _loc3_ = 27;
                  _loc4_ = 53;
               }
               else
               {
                  _loc6_ = int(Data.INV_SPACE_FREE);
                  _loc3_ = 13;
                  _loc4_ = 27;
               }
               break;
            case this.BTN_SKILL:
            case this.BTN_PET:
            case this.BTN_HAIR:
               _loc6_ = 0;
               _loc3_ = 0;
               _loc4_ = 0;
         }
         if(this.curTab != this.BTN_SKILL && this.curTab != this.BTN_PET && this.curTab != this.BTN_HAIR)
         {
            param1["invTxt"].text = _loc5_ + "/" + _loc6_;
            if(_loc5_ <= _loc3_)
            {
               param1["timebarMC"].visible = true;
               param1["timebarMC"].scaleX = _loc5_ / _loc6_;
            }
            else if(_loc5_ <= _loc4_)
            {
               param1["timebarMC2"].visible = true;
               param1["timebarMC2"].scaleX = _loc5_ / _loc6_;
            }
            else
            {
               param1["timebarMC3"].visible = true;
               param1["timebarMC3"].scaleX = _loc5_ / _loc6_;
            }
            if(_loc5_ >= _loc6_)
            {
               param1["invMax"].text = Central.main.langLib.get(1577);
            }
         }
      }
      
      private function getMaterialInvNum(param1:String) : uint
      {
         var _loc2_:* = null;
         var _loc3_:Array = [];
         var _loc4_:uint = 0;
         _loc2_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).toString() + "," + Central.main.getMainChar().getInventory(InventoryData.TYPE_CURRENCY).toString();
         _loc2_ += ",";
         _loc3_ = _loc2_.split(String(param1) + ",");
         if(int(_loc3_.length - 1) >= 1)
         {
            _loc4_ = _loc3_.length - 1;
         }
         return _loc4_;
      }
      
      private function checkInventoryFull() : Boolean
      {
         Out.debug(this,"checkInventoryFull");
         switch(this.curTab)
         {
            case this.BTN_WEAPON:
               Out.debug(this,"checkInventoryFull :: length >> " + Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length);
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 > Data.INV_SPACE_WEAPON)
               {
                  return true;
               }
               break;
            case this.BTN_CLOTHING:
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 > Data.INV_SPACE_BODYSET)
               {
                  return true;
               }
               break;
            case this.BTN_BACKITEM:
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 > Data.INV_SPACE_BACKITEM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 2 > Data.INV_SPACE_BACKITEM)
               {
                  return true;
               }
               break;
            case this.BTN_ACCESSORY:
               if(Central.main.getMainChar().getAccessory() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY).length + 1 > Data.INV_SPACE_ACCESSORY)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY).length + 2 > Data.INV_SPACE_ACCESSORY)
               {
                  return true;
               }
               break;
            case this.BTN_MATERIAL:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + 1 > Data.INV_SPACE_MATERIAL_PREMIUM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + 1 > Data.INV_SPACE_MATERIAL_FREE)
               {
                  return true;
               }
               break;
            case this.BTN_ESSENCE:
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + 1 > Data.INV_SPACE_ESSENCE)
               {
                  return true;
               }
               break;
            case this.BTN_ITEM:
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + 1 > Data.INV_SPACE_PREMIUM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + 1 > Data.INV_SPACE_FREE)
               {
                  return true;
               }
               break;
            case this.BTN_PET:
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
      
      private function showUpgradePage(param1:MouseEvent = null) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1447),"Shop");
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame17() : *
      {
         this.onInit();
      }
      
      internal function frame19() : *
      {
         this.stop();
         this.onShow(this);
      }
   }
}

