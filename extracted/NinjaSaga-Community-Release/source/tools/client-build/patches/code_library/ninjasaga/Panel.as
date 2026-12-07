package ninjasaga
{
   import bitemycode.loader.DynamicLoader;
   import com.utils.GF;
   import com.utils.Mixer;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.DisplayObject;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   import flash.display.DisplayObjectContainer;
   import flash.display.Loader;
   import flash.display.LoaderInfo;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.display.Shape;
   import flash.display.Graphics;
   import flash.display.Stage;
   import flash.events.TimerEvent;
   import flash.events.TextEvent;
   import flash.events.KeyboardEvent;
   import flash.events.FocusEvent;
   import flash.text.TextFieldType;
   import flash.ui.Keyboard;
   import flash.filters.GlowFilter;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Point;
   import flash.text.TextFormat;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import flash.utils.Timer;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.media.Sound;
   import flash.external.ExternalInterface;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   import flash.text.TextField;
   import flash.text.Font;
   import ninjasaga.battle.*;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   import gs.TweenLite;

   public class Panel
   {
      
      private static var instance:Panel;
      
      private static var panelObj:Object = {};
      
      // GENJUTSU: panel SWFs this build has (filled in by tools/client-build/build.mjs).
      // Buildings whose panel is missing say so instead of failing to load.
      private static const AVAILABLE:Array = [/*GENJUTSU:PANELS*/];

      // GENJUTSU: names 3.3 still calls whose job a panel of this build does (the platform flags pick
      // these anyway; the exam and mission panels' Recruit Friends buttons and the Jounin exam button
      // ask for the old names).
      // the Market building's Trade Item / Trading List / My Transaction / Bank, the M bar's "+" and the
      // skill packages' bank links: the tabs of the Market window
      private static const GJ_MARKET_TABS:Object = {
         "Panel_trading_list":"list",
         "Panel_apply_trade":"sell",
         "Panel_your_trading":"mine",
         "Panel_tokenBank":"bank"
      };

      private static const GJ_PANEL_ALIAS:Object = {
         "jounin_exam":"jouninPanel_exam",
         "recruit_friends":"recruit_friends_2",
         "mission":"mission_2",
         "visit_friend":"visit_friend_2"
      };
      
      private var curPanelName:String = "";
      
      private var panelFrame:String;
      
      private var _recruitCharCache:HashMap = new HashMap();
      
      private var _recruitedCharacters:Array = [];
      
      private var _challengeCharCache:HashMap = new HashMap();
      
      private var _challengedCharacters:Array = [];
      
      private var _visitCharacterId:uint = 0;
      
      private var _visitFacebookId:String = "";
      
      public function Panel(param1:SingletonBlocker)
      {
         super();
         if(param1 == null)
         {
            throw new Error("Error: Instantiation failed: Use Panel.getInstance() instead of new.");
         }
         this.curPanelName = "";
      }
      
      public static function getInstance() : Panel
      {
         if(instance == null)
         {
            instance = new Panel(new SingletonBlocker());
         }
         return instance;
      }
      
      public static function hasPanel(param1:String) : Boolean
      {
         var _loc2_:MovieClip = panelObj[param1];
         if(_loc2_ != null)
         {
            return true;
         }
         return false;
      }
      
      public static function isAvailable(param1:String) : Boolean
      {
         return AVAILABLE.length == 0 || AVAILABLE.indexOf(param1) >= 0; // GENJUTSU
      }
      
      // GENJUTSU: event and package buttons of the map side bar follow the server's event
      // calendar: extraData.gj_side = {buttonName: {panel, popup?, cls?, pay?, tip, level, isNew}}.
      // Main.shiftPosMapSideBtn calls gjSideButtons() before laying the bar out, and
      // Main.clickMapSideBtn leaves these buttons to gjOnSideClick (bytecode hooks, build.mjs).
      public static const GJ_SIDE_BTNS:Array = ["sakura2020Btn","maskBtn","MysteriousMerchant_icon","kageskillBtn","Skill901_icon","Easter2020Btn","Easter2018Btn","PackageBtn","event2017_icon","GodSnapBtn","TrialEmblemBtn","limitOfferBtn","limitOffer20200826Btn","limitOffer20200805Btn","dailyRewardClaimMaintenanceBtn","dailyRewardClaimToken201802Btn","untiyBtn","newYearPackage2016Btn"];
      
      private static function gjSide(param1:String) : Object
      {
         if(Main.extraData == null || Main.extraData.gj_side == null)
         {
            return null;
         }
         return Main.extraData.gj_side[param1];
      }
      
      public static function gjSideButtons() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:Object = null;
         if(gjTurnLimit > 0 || gjSoloParty != null)
         {
            gjDamageBattleEnd();
         }
         if(gjCwParty != null || gjCwAfterFight)
         {
            gjCwAfterBattle();
         }
         if(_loc1_ == null)
         {
            return;
         }
         gjHookAdded();
         gjPopupGuard();
         _loc2_ = 0;
         while(_loc2_ < GJ_SIDE_BTNS.length)
         {
            _loc3_ = _loc1_[GJ_SIDE_BTNS[_loc2_]] as MovieClip;
            if(_loc3_ != null)
            {
               _loc4_ = gjSide(GJ_SIDE_BTNS[_loc2_]);
               if(_loc4_ != null && Main.getMainChar() != null && Main.getMainChar().getLevel() >= int(_loc4_.level))
               {
                  _loc3_.visible = true;
                  _loc3_.filters = null;
                  if(_loc3_["newMc"] != null)
                  {
                     _loc3_["newMc"].visible = _loc4_.isNew == true;
                  }
                  gjSetIcon(_loc3_,_loc4_.icon != null ? String(_loc4_.icon) : null);
                  Main.initButton(_loc3_,gjOnSideClick,null);
                  Main.showDynamicTooltip(_loc3_,"<font size='16'> " + String(_loc4_.tip) + " </font>");
               }
               else
               {
                  _loc3_.visible = false;
                  Main.disableButton(_loc3_,gjOnSideClick,null);
               }
            }
            _loc2_++;
         }
      }
      
      // GENJUTSU: a side button may show its own picture instead of its art (gj_side.icon: a
      // path next to the client, e.g. "gj/icons/soccer.png"), sized into the button's click area.
      private static var gjIconUrls:Object = {};
      
      private static var gjIconRects:Object = {};
      
      private static function gjSetIcon(param1:MovieClip, param2:String) : void
      {
         var _loc3_:Loader = param1.getChildByName("gjIcon") as Loader;
         var _loc4_:String = null;
         if(param2 == null || param2 == "")
         {
            if(_loc3_ != null)
            {
               param1.removeChild(_loc3_);
               gjShowOwnArt(param1,true);
               delete gjIconUrls[param1.name];
            }
            param1.removeEventListener(Event.ENTER_FRAME,gjIconKeep);
            return;
         }
         if(_loc3_ != null && gjIconUrls[param1.name] == param2)
         {
            return;
         }
         if(gjIconRects[param1.name] == null)
         {
            gjIconRects[param1.name] = param1["clickMask"] != null ? param1["clickMask"].getBounds(param1) : param1.getBounds(param1);
         }
         if(_loc3_ == null)
         {
            _loc3_ = new Loader();
            _loc3_.name = "gjIcon";
            _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,gjIconLoaded);
            _loc3_.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,gjIconFailed);
            param1.addChild(_loc3_);
         }
         gjIconUrls[param1.name] = param2;
         gjShowOwnArt(param1,false);
         if(!param1.hasEventListener(Event.ENTER_FRAME))
         {
            param1.addEventListener(Event.ENTER_FRAME,gjIconKeep);
         }
         if(param1["newMc"] != null)
         {
            param1.setChildIndex(param1["newMc"],param1.numChildren - 1);
         }
         try
         {
            _loc4_ = String(Main.getMainMc().loaderInfo.url).split("?")[0];
            _loc3_.load(new URLRequest(_loc4_.substring(0,_loc4_.lastIndexOf("/") + 1) + param2));
         }
         catch(e:Error)
         {
            gjShowOwnArt(param1,true);
         }
      }
      
      // a side button's frames (hover, press) bring its own art back under the picture
      private static function gjIconKeep(param1:Event) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && gjIconUrls[_loc2_.name] != null && _loc2_.getChildByName("gjIcon") != null)
         {
            gjShowOwnArt(_loc2_,false);
         }
      }

      private static function gjShowOwnArt(param1:MovieClip, param2:Boolean) : void
      {
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         while(_loc3_ < param1.numChildren)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(_loc4_.name != "gjIcon" && _loc4_.name != "newMc" && _loc4_.name != "clickMask")
            {
               _loc4_.visible = param2;
            }
            _loc3_++;
         }
      }
      
      private static function gjIconLoaded(param1:Event) : void
      {
         var _loc2_:Loader = LoaderInfo(param1.target).loader;
         var _loc3_:MovieClip = _loc2_.parent as MovieClip;
         var _loc4_:DisplayObject = _loc2_.content;
         var _loc5_:Rectangle = null;
         var _loc6_:Number = NaN;
         if(_loc3_ == null || _loc4_ == null || _loc4_.width <= 0)
         {
            return;
         }
         if(_loc4_ is Bitmap)
         {
            Bitmap(_loc4_).smoothing = true;
         }
         _loc5_ = gjIconRects[_loc3_.name] as Rectangle;
         if(_loc5_ == null || _loc5_.width <= 0)
         {
            _loc5_ = new Rectangle(0,0,64,64);
         }
         // what the picture shows (its clear margins left out: several pictures had wide ones and came
         // out small), 64 px on its longer side; some slots' click areas are small, the picture is
         // clickable too
         var vis:Rectangle = new Rectangle(0,0,_loc4_.width,_loc4_.height);
         try
         {
            if(_loc4_ is Bitmap && Bitmap(_loc4_).bitmapData != null)
            {
               var cb:Rectangle = Bitmap(_loc4_).bitmapData.getColorBoundsRect(4278190080,0,false);
               if(cb.width > 4 && cb.height > 4)
               {
                  vis = cb;
               }
            }
         }
         catch(e:Error)
         {
         }
         _loc6_ = 64 / Math.max(vis.width,vis.height);
         _loc2_.scaleX = _loc2_.scaleY = _loc6_;
         _loc2_.x = _loc5_.x + (_loc5_.width - vis.width * _loc6_) / 2 - vis.x * _loc6_;
         _loc2_.y = _loc5_.y + (_loc5_.height - vis.height * _loc6_) / 2 - vis.y * _loc6_;
      }
      
      private static function gjIconFailed(param1:Event) : void
      {
         var _loc2_:MovieClip = LoaderInfo(param1.target).loader.parent as MovieClip;
         if(_loc2_ != null)
         {
            gjShowOwnArt(_loc2_,true);
         }
      }
      
      // GENJUTSU: every text field added to the stage passes here (gjOnAdded).
      // Offer panels carry the end date of their first run as text ("Ends in: August 4, 2026"): such a
      // field shows the end of the offer its side button opened (gj_side.ends), or hides.
      private static var gjAddedHooked:Boolean = false;
      
      private static var gjOfferEnds:String = null;
      
      private static function gjHookAdded() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         if(gjAddedHooked || _loc1_ == null || _loc1_.stage == null)
         {
            return;
         }
         gjAddedHooked = true;
         _loc1_.stage.addEventListener(Event.ADDED,gjOnAdded,true);
         // on the document root, not the stage: 3.3's mini games add their tap handler to the stage
         // only when it has no CLICK listener yet (ShootingGameBase.onExam), so one of ours there
         // left every tap of the Special Jounin Stage 4 game and the event shooting games unheard
         _loc1_.stage.getChildAt(0).addEventListener(MouseEvent.CLICK,gjOnClickSound,true);
         gjLoadClick();
         gjPreloadSounds();
         gjStageStart();
      }

      // GENJUTSU: the game shows the top 960 x 565 of the 3.3 stage (client-build --stageHeight):
      // the bottom menu stays, the friends strip under it (the loader's rankMc) opens over the map
      // from a Friends button next to Profile, and a Chat button at the bottom left opens the
      // in-game chat (gjChat*). A timer keeps them in place whatever the menu does.
      public static const GJ_STAGE_H:Number = 565;

      private static var gjTimer:Timer = null;

      private static var gjFriendsBtn:Sprite = null;

      private static var gjChatBtn:Sprite = null;

      private static var gjEventsBtn:Sprite = null;

      private static var gjUiAlertRead:Boolean = false;

      private static var gjFriendsShown:Boolean = false;

      private static var gjFriendsClose:Sprite = null;

      private static var gjProfileX:Number = NaN;

      private static var gjRankHome:Point = null;


      private static function gjAsset(param1:String) : String
      {
         var _loc2_:String = String(Main.getMainMc().loaderInfo.url).split("?")[0];
         return _loc2_.substring(0,_loc2_.lastIndexOf("/") + 1) + param1;
      }

      private static function gjStageStart() : void
      {
         if(gjTimer != null)
         {
            return;
         }
         gjTimer = new Timer(200);
         gjTimer.addEventListener(TimerEvent.TIMER,gjTick);
         gjTimer.start();
         gjTick(null);
      }

      // GENJUTSU: the exam screens (Chunin, Jounin, Special Jounin, Ninja Tutor) switch Start off under
      // the exam's level or on a finished stage and tell why only in a hover tooltip. Ruffle does not
      // grey the button there and phones have no hover, so players met a Start that did nothing. A
      // clear cover on such a button greys it and tells why on a click or tap (3.3's own texts).
      private static const GJ_EXAM_LEVEL:Object = {
         "ChuninExamPanel":20,
         "JouninExamPanel":40,
         "ExamPanel":60,
         "SenninExamPanel":80
      };

      private static var gjExamNeed:Dictionary = new Dictionary(true);

      private static function gjExamHints() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:DisplayObjectContainer = _loc1_ != null ? _loc1_["panelHolder"] as DisplayObjectContainer : null;
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:String = null;
         var _loc6_:MovieClip = null;
         if(_loc2_ == null || !_loc2_.visible)
         {
            return;
         }
         for(_loc3_ = 0; _loc3_ < _loc2_.numChildren; _loc3_++)
         {
            _loc4_ = _loc2_.getChildAt(_loc3_);
            _loc5_ = getQualifiedClassName(_loc4_).split("::").pop();
            if(!_loc4_.visible || GJ_EXAM_LEVEL[_loc5_] == null)
            {
               continue;
            }
            _loc6_ = gjNsPath(_loc4_,"panel.rightPanel.tabMc.btnClaim") as MovieClip;
            if(_loc6_ != null)
            {
               gjExamHint(_loc6_,int(GJ_EXAM_LEVEL[_loc5_]));
            }
         }
      }

      private static function gjExamHint(param1:MovieClip, param2:int) : void
      {
         var _loc3_:DisplayObjectContainer = param1.parent;
         var _loc4_:Sprite = null;
         var _loc5_:Rectangle = null;
         var _loc6_:DisplayObject = null;
         if(_loc3_ == null)
         {
            return;
         }
         _loc4_ = _loc3_.getChildByName("gjExamHint") as Sprite;
         // the exam's own disableButton puts its grey filter on the button, enableButton takes it off
         if(!param1.visible || param1.filters == null || param1.filters.length == 0)
         {
            if(_loc4_ != null)
            {
               _loc4_.visible = false;
            }
            return;
         }
         if(_loc4_ == null)
         {
            _loc4_ = new Sprite();
            _loc4_.name = "gjExamHint";
            _loc4_.buttonMode = true;
            _loc4_.addEventListener(MouseEvent.CLICK,gjExamHintClick);
            _loc6_ = param1["clickMask"] as DisplayObject;
            _loc5_ = (_loc6_ != null ? _loc6_ : param1).getBounds(_loc3_);
            if(_loc5_.width > 400 || _loc5_.height > 200 || _loc5_.width < 10)
            {
               // the art's bounds can be huge: the label's box, widened to the button
               _loc5_ = param1["txt"] is DisplayObject ? DisplayObject(param1["txt"]).getBounds(_loc3_) : new Rectangle(param1.x - 60,param1.y - 20,120,40);
               _loc5_.inflate(28,10);
            }
            _loc4_.graphics.beginFill(0,0.45);
            _loc4_.graphics.drawRoundRect(_loc5_.x,_loc5_.y,_loc5_.width,_loc5_.height,16,16);
            _loc4_.graphics.endFill();
         }
         gjExamNeed[_loc4_] = param2;
         if(_loc4_.parent != _loc3_ || _loc3_.getChildIndex(_loc4_) != _loc3_.numChildren - 1)
         {
            _loc3_.addChild(_loc4_);
         }
         _loc4_.visible = true;
      }

      // in the game's OK box (3.3's showInfo line sits under the exam screen)
      private static function gjExamHintClick(param1:MouseEvent) : void
      {
         var _loc2_:int = int(gjExamNeed[param1.currentTarget]);
         gjNsInfo(Main.getMainChar().getLevel() < _loc2_ ? "Reach level " + _loc2_ + " to take this exam." : "You have already passed this stage.");
      }

      private static function gjTick(param1:TimerEvent) : void
      {
         try
         {
            gjMusicInit();
            gjLayoutMenu();
            gjKeepFriends();
            gjFitAll();
            gjFixWraps();
            gjChatTick();
            gjBattleChatPlace();
            gjDealsPlace();
            gjUiPlace();
            gjExamHints();
            gjVersionText();
         }
         catch(e:Error)
         {
            Out.debug("Panel","gjTick " + e.message);
         }
         // the seasonal look on its own, so a failure there never stops the rest of the tick
         try
         {
            gjThemeTick();
         }
         catch(e2:Error)
         {
            Out.debug("Panel","gjThemeTick " + e2.message);
         }
      }

      // Ruffle can keep the line breaks of a wrapped text laid out before the text was set: a
      // long line then shows one letter per line ("M" of "Mission Completed"). Laying such a
      // field out again (wrap off and on) shows it right. Checks the windows on screen.
      private static var gjWrapTick:int = 0;
      
      private static function gjFixWraps() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:int = 0;
         var _loc3_:DisplayObjectContainer = null;
         if(_loc1_ == null || ++gjWrapTick % 2 != 0)
         {
            return;
         }
         for(_loc2_ = 0; _loc2_ < GJ_FIT_HOLDERS.length; _loc2_++)
         {
            _loc3_ = _loc1_[GJ_FIT_HOLDERS[_loc2_]] as DisplayObjectContainer;
            if(_loc3_ != null && _loc3_.visible)
            {
               gjFixWrapsIn(_loc3_,0);
            }
         }
         for(_loc2_ = 0; _loc2_ < GJ_FIT_POPUPS.length; _loc2_++)
         {
            if(_loc1_[GJ_FIT_POPUPS[_loc2_]] is DisplayObjectContainer && _loc1_[GJ_FIT_POPUPS[_loc2_]].visible)
            {
               gjFixWrapsIn(_loc1_[GJ_FIT_POPUPS[_loc2_]],0);
            }
         }
      }
      
      private static function gjFixWrapsIn(param1:DisplayObjectContainer, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:TextField = null;
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(!_loc4_.visible)
            {
               continue;
            }
            _loc5_ = _loc4_ as TextField;
            if(_loc5_ != null)
            {
               if(_loc5_.wordWrap && _loc5_.numLines > 1 && _loc5_.text.length > 3 && _loc5_.textWidth < 48 && _loc5_.width > 160 && _loc5_.textWidth < _loc5_.width / 4)
               {
                  _loc5_.wordWrap = false;
                  _loc5_.wordWrap = true;
               }
            }
            else if(_loc4_ is DisplayObjectContainer && param2 < 8)
            {
               gjFixWrapsIn(DisplayObjectContainer(_loc4_),param2 + 1);
            }
         }
      }
      
      // GENJUTSU: the Option panel shows the game's name and version instead of the 3.3 build
      // number (Data.BUILD_NO itself stays: it is part of every asset path).
      public static const GJ_VERSION:String = "Genjutsu 1.0";
      
      private static function gjVersionText() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:MovieClip = _loc1_ != null ? _loc1_["mapMenuMc"] as MovieClip : null;
         var _loc3_:MovieClip = _loc2_ != null ? _loc2_["optionPanel"] as MovieClip : null;
         var _loc4_:TextField = _loc3_ != null ? _loc3_["versionTxt"] as TextField : null;
         if(_loc4_ != null && _loc4_.text != GJ_VERSION)
         {
            _loc4_.text = GJ_VERSION;
         }
      }
      
      private static function gjRank() : MovieClip
      {
         var _loc1_:MovieClip = Main.getMainMc();
         if(_loc1_ == null || _loc1_.parent == null)
         {
            return null;
         }
         return MovieClip(_loc1_.parent)["rankMc"] as MovieClip;
      }

      // A round button of the bottom menu: picture + label drawn like the Profile button's label.
      private static function gjMenuButton(param1:String, param2:Number, param3:String, param4:MovieClip, param5:Function) : Sprite
      {
         var _loc6_:Sprite = new Sprite();
         var _loc7_:Loader = new Loader();
         var _loc8_:TextField = param4["txt"] as TextField;
         var _loc9_:TextField = null;
         _loc7_.name = "icon";
         _loc7_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            if(_loc7_.content is Bitmap)
            {
               Bitmap(_loc7_.content).smoothing = true;
            }
            gjSizeIcon(_loc6_);
         });
         _loc7_.load(new URLRequest(gjAsset(param1)));
         _loc6_.addChild(_loc7_);
         if(_loc8_ != null)
         {
            _loc9_ = new TextField();
            _loc9_.name = "label";
            _loc9_.embedFonts = _loc8_.embedFonts;
            _loc9_.antiAliasType = _loc8_.antiAliasType;
            _loc9_.defaultTextFormat = _loc8_.getTextFormat();
            _loc9_.filters = _loc8_.filters;
            _loc9_.selectable = false;
            _loc9_.mouseEnabled = false;
            _loc9_.width = _loc8_.width / _loc8_.scaleX + 24;
            _loc9_.height = _loc8_.height / _loc8_.scaleY;
            _loc9_.scaleX = _loc8_.scaleX * param4.scaleX;
            _loc9_.scaleY = _loc8_.scaleY * param4.scaleY;
            _loc9_.text = param3;
            _loc6_.addChild(_loc9_);
         }
         _loc6_.buttonMode = true;
         _loc6_.mouseChildren = false;
         _loc6_.addEventListener(MouseEvent.CLICK,param5);
         _loc6_.addEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):void
         {
            _loc7_.filters = [new GlowFilter(16777215,0.9,10,10,2)];
         });
         _loc6_.addEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):void
         {
            _loc7_.filters = null;
         });
         return _loc6_;
      }

      // Profile's circle and label, measured once the menu is up: size of the circle (stage
      // pixels), and where Profile's label sits from the circle's centre.
      private static var gjCircle:Number = 0;

      private static var gjLabelDX:Number = 0;

      private static var gjLabelDY:Number = 0;

      private static function gjSizeIcon(param1:Sprite) : void
      {
         var _loc2_:Loader = param1.getChildByName("icon") as Loader;
         if(_loc2_ == null || _loc2_.content == null || gjCircle <= 0)
         {
            return;
         }
         _loc2_.width = gjCircle;
         _loc2_.height = gjCircle;
         _loc2_.x = -gjCircle / 2;
         _loc2_.y = -gjCircle / 2;
      }

      // Places a menu button: circle centred on (x, y) of its parent, label where Profile has it.
      private static function gjPlaceButton(param1:Sprite, param2:Number, param3:Number) : void
      {
         var _loc4_:TextField = param1.getChildByName("label") as TextField;
         param1.x = param2;
         param1.y = param3;
         gjSizeIcon(param1);
         if(_loc4_ != null)
         {
            _loc4_.x = gjLabelDX - 12 * _loc4_.scaleX;   // 24 wider than Profile's box, same centre
            _loc4_.y = gjLabelDY;
         }
      }

      // Profile's picture without its label and click area: the round button itself.
      private static function gjArt(param1:MovieClip) : Rectangle
      {
         var _loc2_:Rectangle = null;
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(_loc4_.visible && _loc4_.name != "txt" && _loc4_.name != "clickMask" && !(_loc4_ is TextField))
            {
               _loc2_ = _loc2_ == null ? _loc4_.getBounds(param1) : _loc2_.union(_loc4_.getBounds(param1));
            }
         }
         return _loc2_ != null ? _loc2_ : (param1["clickMask"] != null ? param1["clickMask"].getBounds(param1) : param1.getBounds(param1));
      }

      private static function gjLayoutMenu() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:MovieClip = _loc1_ != null ? _loc1_["mapMenuMc"] as MovieClip : null;
         var _loc3_:MovieClip = _loc2_ != null ? _loc2_["btnProfile"] as MovieClip : null;
         var _loc4_:Boolean = false;
         var _loc5_:Rectangle = null;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:TextField = null;
         var _loc9_:Point = null;
         var _loc10_:Number = NaN;
         if(_loc3_ == null)
         {
            return;
         }
         _loc4_ = Main.checkGameStatus() == Timeline.BATTLE;
         _loc8_ = _loc3_["txt"] as TextField;
         if(gjFriendsBtn == null)
         {
            gjFriendsBtn = gjMenuButton("gj/icons/menu_friends.png",0,"Friends",_loc3_,gjOnFriendsClick);
            gjChatBtn = gjMenuButton("gj/icons/menu_chat.png",0,"Chat",_loc3_,gjOnChatClick);
            gjEventsBtn = gjMenuButton("gj/icons/menu_events.png",0,"Events",_loc3_,gjOnEventsClick);
            gjEventsBtn.addChild(gjAlertDot());
         }
         if(gjFriendsBtn.parent != _loc2_)
         {
            _loc2_.addChild(gjFriendsBtn);
            _loc2_.addChild(gjChatBtn);
            _loc2_.addChild(gjEventsBtn);
         }
         // Profile's round picture; the menu buttons are drawn scaled down, so offsets inside
         // Profile are taken times its scale
         _loc5_ = gjArt(_loc3_);
         // the circle's centre inside Profile, and its size, in the menu's pixels
         _loc6_ = (_loc5_.x + _loc5_.width / 2) * _loc3_.scaleX;
         _loc7_ = (_loc5_.y + _loc5_.width / 2) * _loc3_.scaleY;
         gjCircle = _loc5_.width * _loc3_.scaleX;
         if(_loc8_ != null)
         {
            gjLabelDX = _loc8_.x * _loc3_.scaleX - _loc6_;
            gjLabelDY = _loc8_.y * _loc3_.scaleY - _loc7_;
         }
         // Chat: bottom left beside the round blue button of the map, on the row of the menu
         _loc9_ = _loc2_.globalToLocal(_loc1_.localToGlobal(new Point(452,0)));
         if(isNaN(gjProfileX) || Math.abs(_loc3_.x - gjProfileX) > 0.5)
         {
            // the menu laid its buttons out again: Friends takes Profile's place, Profile moves left;
            // with every button unlocked (Senjutsu too) that is Chat's place, so the row closes up
            gjPlaceButton(gjFriendsBtn,_loc3_.x + _loc6_,_loc3_.y + _loc7_);
            _loc3_.x -= gjMenuStep(_loc2_);
            gjFitRow(_loc2_,_loc6_,_loc9_.x);
            gjProfileX = _loc3_.x;
         }
         gjFriendsBtn.visible = _loc3_.visible && _loc2_.visible && !_loc4_;
         // the 3.3 In-Game Notice button: its banners came from the old servers, there are none here
         if(_loc2_["btnInGameNotice"] != null)
         {
            _loc2_["btnInGameNotice"].visible = false;
         }
         gjPlaceButton(gjChatBtn,_loc9_.x,_loc3_.y + _loc7_);
         // only in the village: the window opens nowhere else, and a mission's map is a "map" too
         // (a player opened it during a mission and the battle that followed went wrong)
         gjChatBtn.visible = _loc2_.visible && !_loc4_ && gjOnVillage();
         // Events: next to Chat; a red dot while something waits there (extraData.gj_events at login,
         // then what the Events window last showed)
         gjPlaceButton(gjEventsBtn,_loc9_.x + gjMenuStep(_loc2_),_loc3_.y + _loc7_);
         // Ninja Sage opens its events from the side bar ("Events", gj_side.nsmenu), not here
         gjEventsBtn.visible = false;
         if(!gjUiAlertRead && Main.extraData != null)
         {
            gjUiAlert = Main.extraData.gj_events == true;
            gjUiAlertRead = true;
         }
         gjEventsBtn.getChildByName("gjAlert").visible = gjUiAlert;
         gjEventsBtn.getChildByName("gjAlert").x = gjCircle * 0.32;
         gjEventsBtn.getChildByName("gjAlert").y = -gjCircle * 0.32;
         // Music: in the blue speaker's place at the end of the row
         gjMusicButtonTick(_loc2_,_loc3_,_loc3_.y + _loc7_,_loc4_);
      }

      // Top of the round buttons of the bottom menu, on the stage.
      private static function gjMenuTop() : Number
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:MovieClip = _loc1_ != null ? _loc1_["mapMenuMc"] as MovieClip : null;
         var _loc3_:MovieClip = _loc2_ != null ? _loc2_["btnProfile"] as MovieClip : null;
         if(_loc3_ == null)
         {
            return GJ_STAGE_H - 70;
         }
         return _loc1_.globalToLocal(_loc2_.localToGlobal(new Point(0,_loc3_.y + gjArt(_loc3_).y * _loc3_.scaleY))).y;
      }
      
      // The row (Profile, Friends, then the menu's buttons up to Option) would reach Chat (param3, the
      // centre of its circle): it is spread evenly between Chat and Option, which stays where it is. The
      // 3.3 buttons are placed by their left edge (param2 to the centre, as Profile), Friends by its centre.
      private static function gjFitRow(param1:MovieClip, param2:Number, param3:Number) : void
      {
         var _loc4_:Array = [param1["btnProfile"],gjFriendsBtn];
         var _loc5_:Array = ["btnPet","btnEquipment","btnSkill","btnTalent","btnSenjutsu","btnOption"];
         var _loc6_:int = 0;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         for(_loc6_ = 0; _loc6_ < _loc5_.length; _loc6_++)
         {
            if(param1[_loc5_[_loc6_]] != null && param1[_loc5_[_loc6_]].visible)
            {
               _loc4_.push(param1[_loc5_[_loc6_]]);
            }
         }
         if(param1["btnProfile"].x + param2 - param3 >= gjMenuStep(param1) - 0.5 || _loc4_.length < 3)
         {
            return;
         }
         _loc7_ = _loc4_[_loc4_.length - 1].x + param2;
         _loc8_ = (_loc7_ - param3) / (_loc4_.length);
         for(_loc6_ = 0; _loc6_ < _loc4_.length; _loc6_++)
         {
            if(_loc4_[_loc6_] == gjFriendsBtn)
            {
               gjPlaceButton(gjFriendsBtn,param3 + _loc8_ * (_loc6_ + 1),gjFriendsBtn.y);
            }
            else
            {
               _loc4_[_loc6_].x = param3 + _loc8_ * (_loc6_ + 1) - param2;
            }
         }
      }

      // The distance between two neighbouring buttons of the bottom menu.
      private static function gjMenuStep(param1:MovieClip) : Number
      {
         var _loc2_:Array = ["btnPet","btnEquipment","btnSkill","btnTalent","btnSenjutsu","btnOption"];
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         for(_loc4_ = 0; _loc4_ < _loc2_.length; _loc4_++)
         {
            if(param1[_loc2_[_loc4_]] != null && param1[_loc2_[_loc4_]].visible)
            {
               _loc3_.push(Number(param1[_loc2_[_loc4_]].x));
            }
         }
         _loc3_.sort(Array.NUMERIC);
         if(_loc3_.length >= 2)
         {
            return _loc3_[1] - _loc3_[0];
         }
         return 59;
      }

      private static function gjOnFriendsClick(param1:MouseEvent) : void
      {
         gjFriendsShown = !gjFriendsShown;
         gjKeepFriends();
      }

      private static function gjOnChatClick(param1:MouseEvent) : void
      {
         gjChatToggle();
      }

      private static function gjOnEventsClick(param1:MouseEvent) : void
      {
         if(Main.checkGameStatus() == Timeline.MAP)
         {
            if(gjUiOpen && gjUiKey == "hub")
            {
               gjUiClose();
            }
            else
            {
               gjUiShow("hub");
            }
         }
      }

      // GENJUTSU: the Discord side button (gj_side.discord): through the page's game bridge (OpenDiscord),
      // Settings, Discord on the website or the server invite in a new tab; without the bridge, the
      // website's /discord in a new tab.
      private static function gjOpenDiscord() : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("OpenDiscord");
               return;
            }
         }
         catch(e:Error)
         {
         }
         navigateToURL(new URLRequest("/discord"),"_blank");
      }

      // GENJUTSU: the Invite Friends panel's "Invite" (Main.showInviteFriend, bytecode hook): the
      // website's Friends page with the player's invite link (the page bridge's showInviteDialog).
      // 3.3 called the page only on Facebook, Minik and Renren, so the button did nothing here.
      public static function gjInvite() : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("showInviteDialog");
               return;
            }
         }
         catch(e:Error)
         {
         }
         navigateToURL(new URLRequest("/friends"),"_blank");
      }

      // GENJUTSU: the map's left icon bar with bigger icons (players on phones could not make out its
      // pictures). Main.setIconPost, leftIconUp and leftIconDown hand the bar over to these (bytecode
      // hooks, build.mjs): GJ_LEFT_SHOW icons at a time, GJ_LEFT_STEP apart from GJ_LEFT_TOP, each at
      // GJ_LEFT_SCALE of 3.3's size; an arrow moves the bar by one icon and it wraps around like 3.3's.
      // Main.ALL_LEFT_BTN_ARR is private there, so its order is repeated here.
      private static const GJ_LEFT_BTNS:Array = ["welcome2014Btn","chuninexamBtn","jouninexamBtn","examBtn","senninExamBtn","TrialEmblemBtn","event2017_icon","PackageBtn","MysteriousMerchant_icon","untiyBtn","limitOfferBtn","limitOffer20200826Btn","limitOffer20200805Btn","sakura2020Btn","Easter2020Btn","maskBtn","kageskillBtn","Skill901_icon","Easter2018Btn","GodSnapBtn","newDailyLoginStamp2017_icon","dailyRewardClaimMaintenanceBtn","dailyRewardClaimToken201802Btn","newYearPackage2016Btn","isLearnSkillBtn"];

      private static const GJ_LEFT_TOP:int = 105;

      private static const GJ_LEFT_STEP:int = 87;

      private static const GJ_LEFT_SCALE:Number = 1.25;

      private static const GJ_LEFT_SHOW:int = 4;

      // the middle of the bar's column (stage px): a slot whose 3.3 art sits elsewhere on the map
      // (limitOffer20200805Btn, the Seasonal Pass) is moved into it
      private static const GJ_LEFT_CX:Number = 62;

      private static var gjLeftList:Array = [];

      private static var gjLeftFirst:int = 0;

      public static function gjLeftLayout() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:Boolean = false;
         if(_loc1_ == null)
         {
            return;
         }
         gjLeftList = [];
         for each(var n:String in GJ_LEFT_BTNS)
         {
            if(_loc1_[n] != null && _loc1_[n].visible == true)
            {
               gjLeftList.push(n);
            }
         }
         if(gjLeftFirst >= gjLeftList.length)
         {
            gjLeftFirst = 0;
         }
         gjLeftPlace(0);
         _loc2_ = gjLeftList.length > GJ_LEFT_SHOW;
         if(_loc1_["leftIconUp"] != null)
         {
            _loc1_["leftIconUp"].visible = _loc2_;
         }
         if(_loc1_["leftIconDown"] != null)
         {
            _loc1_["leftIconDown"].visible = _loc2_;
         }
      }

      // param1: seconds of the move (0: at once)
      private static function gjLeftPlace(param1:Number) : void
      {
         var _loc2_:MovieClip = Main.getMainMc();
         var _loc3_:int = gjLeftList.length;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:MovieClip = null;
         var _loc7_:Boolean = false;
         var _loc8_:Rectangle = null;
         if(_loc2_ == null)
         {
            return;
         }
         for(_loc4_ = 0; _loc4_ < _loc3_; _loc4_++)
         {
            _loc6_ = _loc2_[gjLeftList[_loc4_]] as MovieClip;
            if(_loc6_ == null)
            {
               continue;
            }
            _loc5_ = (_loc4_ - gjLeftFirst + _loc3_) % _loc3_;
            _loc7_ = _loc5_ < GJ_LEFT_SHOW;
            _loc8_ = gjIconRects[_loc6_.name] != null ? gjIconRects[_loc6_.name] as Rectangle : (_loc6_["clickMask"] != null ? _loc6_["clickMask"].getBounds(_loc6_) : _loc6_.getBounds(_loc6_));
            if(Math.abs(_loc6_.x + (_loc8_.x + _loc8_.width / 2) * GJ_LEFT_SCALE - GJ_LEFT_CX) > 30)
            {
               _loc6_.x = GJ_LEFT_CX - (_loc8_.x + _loc8_.width / 2) * GJ_LEFT_SCALE;
            }
            TweenLite.killTweensOf(_loc6_);
            TweenLite.to(_loc6_,param1,{
               "scaleX":(_loc7_ ? GJ_LEFT_SCALE : 0),
               "scaleY":(_loc7_ ? GJ_LEFT_SCALE : 0),
               "y":GJ_LEFT_TOP + Math.min(_loc5_,GJ_LEFT_SHOW) * GJ_LEFT_STEP
            });
         }
      }

      public static function gjLeftUp() : void
      {
         if(gjLeftList.length > GJ_LEFT_SHOW)
         {
            gjLeftFirst = (gjLeftFirst + 1) % gjLeftList.length;
            gjLeftPlace(0.35);
         }
      }

      public static function gjLeftDown() : void
      {
         if(gjLeftList.length > GJ_LEFT_SHOW)
         {
            gjLeftFirst = (gjLeftFirst - 1 + gjLeftList.length) % gjLeftList.length;
            gjLeftPlace(0.35);
         }
      }

      private static function gjAlertDot() : Sprite
      {
         var _loc1_:Sprite = new Sprite();
         _loc1_.name = "gjAlert";
         _loc1_.mouseEnabled = false;
         _loc1_.graphics.lineStyle(1.5,16777215,1);
         _loc1_.graphics.beginFill(14423100,1);
         _loc1_.graphics.drawCircle(0,0,5);
         _loc1_.graphics.endFill();
         _loc1_.visible = false;
         return _loc1_;
      }

      // The friends strip floats over the map above the bottom menu while it is open; any panel,
      // popup or battle closes it.
      private static function gjKeepFriends() : void
      {
         var _loc1_:MovieClip = gjRank();
         var _loc2_:MovieClip = Main.getMainMc();
         var _loc3_:DisplayObjectContainer = null;
         var _loc4_:Rectangle = null;
         var _loc5_:Loader = null;
         if(_loc1_ == null || _loc2_ == null)
         {
            return;
         }
         _loc3_ = _loc1_.parent;
         if(gjRankHome == null)
         {
            gjRankHome = new Point(_loc1_.x,_loc1_.y);
         }
         if(gjFriendsShown && (Main.checkGameStatus() != Timeline.MAP || gjPopupOpen(_loc2_)))
         {
            gjFriendsShown = false;
         }
         if(!gjFriendsShown)
         {
            _loc1_.visible = false;
            if(gjFriendsClose != null)
            {
               gjFriendsClose.visible = false;
            }
            return;
         }
         if(gjFriendsClose == null)
         {
            gjFriendsClose = new Sprite();
            _loc5_ = new Loader();
            _loc5_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
            {
               if(_loc5_.content is Bitmap)
               {
                  Bitmap(_loc5_.content).smoothing = true;
               }
               _loc5_.width = 34;
               _loc5_.height = 34;
               _loc5_.x = -17;
               _loc5_.y = -17;
            });
            _loc5_.load(new URLRequest(gjAsset("gj/icons/close.png")));
            gjFriendsClose.addChild(_loc5_);
            gjFriendsClose.buttonMode = true;
            gjFriendsClose.mouseChildren = false;
            gjFriendsClose.addEventListener(MouseEvent.CLICK,gjOnFriendsClick);
         }
         // the strip (236 high under its own frame) sits right above the round menu buttons
         _loc1_.visible = true;
         _loc1_.x = gjRankHome.x;
         _loc1_.y = gjMenuTop() - 2 - 236 * _loc1_.scaleY;
         if(_loc1_["btnReqPermission"] != null)
         {
            _loc1_["btnReqPermission"].visible = false;   // Facebook friend permission: not used here
         }
         if(_loc1_["blackBlank"] != null)
         {
            // that permission's cover (Rank.notifyFriendPermissionUpdate hides both): left up, it took
            // every click on the friends' Recruit and Visit buttons
            _loc1_["blackBlank"].visible = false;
         }
         // on top, but only moved there when something else came above it: moving it every tick
         // (this runs five times a second) swallowed the clicks and hovers of its buttons (Visit, Recruit)
         if(gjFriendsClose.parent != _loc3_ || _loc3_.getChildIndex(gjFriendsClose) != _loc3_.numChildren - 1 || _loc3_.getChildIndex(_loc1_) != _loc3_.numChildren - 2)
         {
            _loc3_.addChild(_loc1_);
            _loc3_.addChild(gjFriendsClose);
         }
         _loc4_ = _loc1_.getBounds(_loc3_);
         gjFriendsClose.x = Math.min(_loc4_.right,960) - 20;
         gjFriendsClose.y = _loc1_.y - 14;
         gjFriendsClose.visible = true;
      }

      // A popup or panel the player sees (holders also keep small idle clips).
      private static function gjPopupOpen(param1:MovieClip) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:DisplayObjectContainer = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:Rectangle = null;
         for(_loc2_ = 0; _loc2_ < GJ_FIT_HOLDERS.length; _loc2_++)
         {
            _loc4_ = param1[GJ_FIT_HOLDERS[_loc2_]] as DisplayObjectContainer;
            if(_loc4_ != null && _loc4_.visible)
            {
               for(_loc3_ = 0; _loc3_ < _loc4_.numChildren; _loc3_++)
               {
                  _loc5_ = _loc4_.getChildAt(_loc3_);
                  if(_loc5_.visible && _loc5_.alpha > 0.02)
                  {
                     _loc6_ = _loc5_.getBounds(param1).intersection(new Rectangle(0,0,960,GJ_STAGE_H));
                     if(_loc6_.width > 120 && _loc6_.height > 80)
                     {
                        return true;
                     }
                  }
               }
            }
         }
         return false;
      }
      
      // Panels and popups were drawn for the 780 high stage. One that reaches below the shown
      // 565 is moved up to the middle of the screen, or scaled down when it is taller than that.
      // Full-stage backgrounds (dimmers) do not count, and keep covering the screen.
      private static var gjBase:Dictionary = new Dictionary(true);

      private static const GJ_FIT_HOLDERS:Array = ["panelHolder","popupHolder","eventPopupHolder","rouletteHolder","inviteRewardHolder","attentionHolder","resetNameHolder","resetSkillHolder"];

      private static const GJ_FIT_POPUPS:Array = ["confirmationMc","dailyTaskMc","popupAdminMessage"];

      // Every game screen a mission SWF shows (scan of all mission SWFs: these eleven kinds).
      private static const GJ_MISSION_SCREEN:RegExp = /^Mission_\d+_(BD|CP|FC|GS|HV|MC|MF|NM|PH|SG|SM)$/;

      private static function gjFitAll() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:DisplayObjectContainer = null;
         if(_loc1_ == null)
         {
            return;
         }
         var _loc5_:Boolean = false;
         var _loc6_:DisplayObject = null;
         for(_loc2_ = 0; _loc2_ < GJ_FIT_HOLDERS.length; _loc2_++)
         {
            _loc4_ = _loc1_[GJ_FIT_HOLDERS[_loc2_]] as DisplayObjectContainer;
            if(_loc4_ != null && _loc4_.visible)
            {
               for(_loc3_ = 0; _loc3_ < _loc4_.numChildren; _loc3_++)
               {
                  _loc6_ = _loc4_.getChildAt(_loc3_);
                  if(_loc6_ != gjBackdrop)
                  {
                     gjFit(_loc6_);
                     if(GJ_FIT_HOLDERS[_loc2_] == "panelHolder" && _loc6_.visible && _loc6_.scaleX < (gjBase[_loc6_] != null ? gjBase[_loc6_].bs : 1) - 0.001)
                     {
                        _loc5_ = true;
                     }
                  }
               }
            }
         }
         gjPanelBackdrop(_loc1_["panelHolder"] as DisplayObjectContainer,_loc5_ && Main.checkGameStatus() == Timeline.PANEL);
         // the missions' own game screens in the mission holder (Mission_<id>_<kind>: the exam tests
         // PH, the Sensor Division quiz GS, the Chunin written exam MC, the Ninja Tutor games CP FC BD
         // HV SM, MF NM SG...) are drawn for 3.3's taller stage: their instructions ran under ours and
         // took the Start button with them. gjFit leaves a screen that fits as it is.
         _loc4_ = _loc1_["mcHolder"] as DisplayObjectContainer;
         if(_loc4_ != null && _loc4_.visible)
         {
            for(_loc3_ = 0; _loc3_ < _loc4_.numChildren; _loc3_++)
            {
               _loc6_ = _loc4_.getChildAt(_loc3_);
               if(GJ_MISSION_SCREEN.test(getQualifiedClassName(_loc6_)))
               {
                  gjFit(_loc6_);
               }
            }
         }
         for(_loc2_ = 0; _loc2_ < GJ_FIT_POPUPS.length; _loc2_++)
         {
            if(_loc1_[GJ_FIT_POPUPS[_loc2_]] is DisplayObject)
            {
               gjFit(_loc1_[GJ_FIT_POPUPS[_loc2_]]);
            }
         }
      }

      // A full-screen panel shown smaller leaves room at its sides: a dark backdrop there, under it.
      private static var gjBackdrop:Sprite = null;
      
      private static var gjBackdropPic:Loader = null;
      
      private static function gjPanelBackdrop(param1:DisplayObjectContainer, param2:Boolean) : void
      {
         var _loc3_:Point = null;
         var _loc4_:Point = null;
         // gone with the panel: on the map, in battles and on every other screen
         if(!param2 || param1 == null || param1.parent == null)
         {
            if(gjBackdrop != null && gjBackdrop.parent != null)
            {
               gjBackdrop.parent.removeChild(gjBackdrop);
            }
            return;
         }
         if(gjBackdrop == null)
         {
            gjBackdrop = new Sprite();
            gjBackdrop.name = "gjBackdrop";
            gjBackdropPic = new Loader();
            gjBackdropPic.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
            {
               if(gjBackdropPic.content is Bitmap)
               {
                  Bitmap(gjBackdropPic.content).smoothing = true;
               }
            });
            gjBackdropPic.load(new URLRequest(gjAsset("gj/bg/village_blur.jpg")));
            gjBackdrop.addChild(gjBackdropPic);
         }
         // right under the panel holder (the game takes the holder's first child as the panel)
         if(gjBackdrop.parent != param1.parent)
         {
            param1.parent.addChildAt(gjBackdrop,param1.parent.getChildIndex(param1));
         }
         else if(param1.parent.getChildIndex(gjBackdrop) != param1.parent.getChildIndex(param1) - 1)
         {
            param1.parent.setChildIndex(gjBackdrop,Math.max(0,param1.parent.getChildIndex(param1) - 1));
         }
         _loc3_ = gjBackdrop.parent.globalToLocal(Main.getMainMc().localToGlobal(new Point(-20,-20)));
         _loc4_ = gjBackdrop.parent.globalToLocal(Main.getMainMc().localToGlobal(new Point(980,GJ_STAGE_H + 20)));
         // the village, blurred, behind the panel (a plain colour until the picture is in)
         gjBackdrop.graphics.clear();
         gjBackdrop.graphics.beginFill(2759716,1);
         gjBackdrop.graphics.drawRect(_loc3_.x,_loc3_.y,_loc4_.x - _loc3_.x,_loc4_.y - _loc3_.y);
         gjBackdrop.graphics.endFill();
         gjBackdropPic.x = _loc3_.x;
         gjBackdropPic.y = _loc3_.y;
         gjBackdropPic.width = _loc4_.x - _loc3_.x;
         gjBackdropPic.height = _loc4_.y - _loc3_.y;
      }
      
      private static function gjFit(param1:DisplayObject) : void
      {
         var _loc2_:Object = gjBase[param1];
         var _loc3_:Rectangle = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = GJ_STAGE_H - 8;
         if(param1 == null || !param1.visible)
         {
            return;
         }
         if(_loc2_ == null || Math.abs(param1.x - _loc2_.x) > 0.5 || Math.abs(param1.y - _loc2_.y) > 0.5 || Math.abs(param1.scaleX - _loc2_.s) > 0.001)
         {
            // first seen, or the game moved it itself: that is its own place now
            _loc2_ = {
               "bx":param1.x,
               "by":param1.y,
               "bs":param1.scaleX,
               "bsy":param1.scaleY
            };
            gjBase[param1] = _loc2_;
         }
         gjDimmers = [];
         _loc3_ = gjContent(param1);
         gjCoverDimmers(param1,false);
         gjDimmers = [];
         _loc3_ = gjContent(param1);
         if(_loc3_ != null)
         {
            _loc3_ = _loc3_.intersection(new Rectangle(-_loc2_.bx / _loc2_.bs,-_loc2_.by / _loc2_.bsy,960 / _loc2_.bs,780 / _loc2_.bsy));
         }
         _loc4_ = _loc2_.bs;
         _loc5_ = _loc2_.bx;
         _loc6_ = _loc2_.by;
         _loc7_ = _loc2_.bsy;
         if(_loc3_ != null && _loc3_.height > 4)
         {
            if(_loc6_ + _loc3_.bottom * _loc7_ > GJ_STAGE_H + 2)
            {
               if(_loc3_.height * _loc7_ <= _loc8_)
               {
                  _loc6_ = (GJ_STAGE_H - _loc3_.height * _loc7_) / 2 - _loc3_.top * _loc7_;
               }
               else
               {
                  _loc4_ = _loc2_.bs * _loc8_ / (_loc3_.height * _loc7_);
                  _loc7_ = _loc2_.bsy * _loc8_ / (_loc3_.height * _loc7_);
                  _loc5_ = _loc2_.bx + (_loc3_.left + _loc3_.width / 2) * (_loc2_.bs - _loc4_);
                  _loc6_ = (GJ_STAGE_H - _loc3_.height * _loc7_) / 2 - _loc3_.top * _loc7_;
               }
            }
         }
         param1.scaleX = _loc4_;
         param1.scaleY = _loc7_;
         param1.x = _loc5_;
         param1.y = _loc6_;
         _loc2_.x = param1.x;
         _loc2_.y = param1.y;
         _loc2_.s = param1.scaleX;
         // over the map a full-stage picture is the dark veil of a popup; a full-screen panel's
         // background is artwork and is scaled with it
         gjCoverDimmers(param1,(param1.parent == null || param1.parent.name != "panelHolder") && (param1.x != _loc2_.bx || param1.y != _loc2_.by || param1.scaleX != _loc2_.bs));
      }

      private static var gjDimmers:Array = [];

      // After a fit, the veils of the panel cover the screen again (their own place otherwise).
      private static function gjCoverDimmers(param1:DisplayObject, param2:Boolean) : void
      {
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:Object = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Point = null;
         var _loc8_:Point = null;
         var _loc9_:DisplayObjectContainer = param1.parent;
         for(_loc3_ = 0; _loc3_ < gjDimmers.length; _loc3_++)
         {
            _loc4_ = gjDimmers[_loc3_];
            _loc5_ = gjBase[_loc4_];
            if(_loc5_ == null || Math.abs(_loc4_.x - _loc5_.x) > 0.5 || Math.abs(_loc4_.y - _loc5_.y) > 0.5 || Math.abs(_loc4_.scaleX - _loc5_.sx) > 0.001)
            {
               _loc5_ = {
                  "bx":_loc4_.x,
                  "by":_loc4_.y,
                  "bsx":_loc4_.scaleX,
                  "bsy":_loc4_.scaleY
               };
               gjBase[_loc4_] = _loc5_;
            }
            _loc4_.x = _loc5_.bx;
            _loc4_.y = _loc5_.by;
            _loc4_.scaleX = _loc5_.bsx;
            _loc4_.scaleY = _loc5_.bsy;
            if(param2 && _loc9_ != null && _loc4_.parent != null)
            {
               _loc6_ = _loc4_.getBounds(_loc9_);
               if(_loc6_.width > 0 && _loc6_.height > 0)
               {
                  _loc4_.scaleX *= 980 / _loc6_.width;
                  _loc4_.scaleY *= (GJ_STAGE_H + 20) / _loc6_.height;
                  _loc6_ = _loc4_.getBounds(_loc9_);
                  _loc7_ = _loc4_.parent.globalToLocal(_loc9_.localToGlobal(new Point(0,0)));
                  _loc8_ = _loc4_.parent.globalToLocal(_loc9_.localToGlobal(new Point(-10 - _loc6_.x,-10 - _loc6_.y)));
                  _loc4_.x += _loc8_.x - _loc7_.x;
                  _loc4_.y += _loc8_.y - _loc7_.y;
               }
            }
            _loc5_.x = _loc4_.x;
            _loc5_.y = _loc4_.y;
            _loc5_.sx = _loc4_.scaleX;
         }
      }

      // What a panel shows, in its own coordinates, without full-stage backgrounds: a container
      // as big as the stage is looked into, a picture that big is left out.
      private static function gjContent(param1:DisplayObject) : Rectangle
      {
         return gjContentIn(param1 as DisplayObjectContainer,param1,0);
      }

      private static function gjContentIn(param1:DisplayObjectContainer, param2:DisplayObject, param3:int) : Rectangle
      {
         var _loc4_:Rectangle = null;
         var _loc5_:Rectangle = null;
         var _loc6_:int = 0;
         var _loc7_:DisplayObject = null;
         if(param1 == null)
         {
            return param2.getBounds(param2);
         }
         for(_loc6_ = 0; _loc6_ < param1.numChildren; _loc6_++)
         {
            _loc7_ = param1.getChildAt(_loc6_);
            if(_loc7_.visible && _loc7_.alpha > 0.02)
            {
               _loc5_ = _loc7_.getBounds(param2);
               if(_loc5_.width >= 900 && _loc5_.height >= 700)
               {
                  if(param3 < 4 && _loc7_ is DisplayObjectContainer)
                  {
                     _loc5_ = gjContentIn(DisplayObjectContainer(_loc7_),param2,param3 + 1);
                  }
                  else
                  {
                     gjDimmers.push(_loc7_);
                     _loc5_ = null;
                  }
               }
               if(_loc5_ != null && _loc5_.width > 0)
               {
                  _loc4_ = _loc4_ == null ? _loc5_ : _loc4_.union(_loc5_);
               }
            }
         }
         return _loc4_;
      }

      // GENJUTSU: Music. Our own menu button in place of the map menu's blue speaker (btnSoundOn/Off)
      // opens a music window: the game's three themes and, while a season runs (extraData.gj_music:
      // Halloween, Christmas...), the season's theme. That theme (index GJ_SEASON_INDEX) plays in the
      // village and the season's battle music in battles; the server picks it by default once a season
      // starts. The pick, the music volume and the sound effects switch are saved (OptionData.setOption).
      public static const GJ_SEASON_INDEX:int = 10;

      private static var gjMusicBtn:Sprite = null;

      private static var gjMusicWin:Sprite = null;

      private static var gjMusicInited:Boolean = false;

      private static var gjSeason:Object = null;

      private static var gjSeasonVillage:Sound = null;

      private static var gjSeasonBattle:Sound = null;

      private static var gjSeasonVillageReady:Boolean = false;

      private static var gjSeasonBattleReady:Boolean = false;

      private static var gjMusicDrag:Boolean = false;

      private static const GJ_MUSIC_W:int = 300;

      private static function gjMusicInit() : void
      {
         var _loc1_:Object = null;
         if(gjMusicInited || Main.extraData == null)
         {
            return;
         }
         gjMusicInited = true;
         _loc1_ = Main.extraData.option_data;
         if(_loc1_ != null)
         {
            // DataParser skips a saved 0 (it tests the values for truth): volume 0 and effects off too
            if(_loc1_.music_volume !== undefined)
            {
               Mixer.getInstance().setVolume(Number(_loc1_.music_volume));
            }
            if(_loc1_.sfx !== undefined && (int(_loc1_.sfx) == 1) != Mixer.getInstance().getSfx())
            {
               Mixer.getInstance().toggleSfx();
            }
         }
         gjSeason = Main.extraData.gj_music;
         if(gjSeason == null || !gjSeason.village)
         {
            gjSeason = null;
            if(Main.currentMusicIndex == GJ_SEASON_INDEX)
            {
               Main.currentMusicIndex = 0;
            }
            return;
         }
         gjSeasonVillage = new Sound();
         gjSeasonVillage.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            gjSeasonVillageReady = true;
            if(Main.currentMusicIndex == GJ_SEASON_INDEX && Main.checkGameStatus() != Timeline.BATTLE)
            {
               gjUpdateMusic();
            }
            gjMusicRedraw();
         });
         gjSeasonVillage.addEventListener(IOErrorEvent.IO_ERROR,function(param1:Event):void
         {
            gjSeasonVillageReady = false;
         });
         gjSeasonVillage.load(new URLRequest(gjAsset(String(gjSeason.village))));
         if(gjSeason.battle)
         {
            gjSeasonBattle = new Sound();
            gjSeasonBattle.addEventListener(Event.COMPLETE,function(param1:Event):void
            {
               gjSeasonBattleReady = true;
               gjBattleMusicPick();
            });
            gjSeasonBattle.addEventListener(IOErrorEvent.IO_ERROR,function(param1:Event):void
            {
               gjSeasonBattleReady = false;
            });
            gjSeasonBattle.load(new URLRequest(gjAsset(String(gjSeason.battle))));
         }
      }

      // Main.updateMusic (abc hook): the village music, the season's theme when that is the pick.
      public static function gjUpdateMusic() : void
      {
         var _loc1_:int = Main.currentMusicIndex;
         try
         {
            if(_loc1_ == GJ_SEASON_INDEX)
            {
               if(gjSeasonVillage != null && gjSeasonVillageReady)
               {
                  Central.main.mixer.playMusic([gjSeasonVillage]);
                  return;
               }
               _loc1_ = 0;
            }
            if(_loc1_ >= 0 && _loc1_ < Main.MUSIC_PLAY_LIST.length)
            {
               Main.playMusic(Main.MUSIC_PLAY_LIST[_loc1_]);
            }
         }
         catch(e:Error)
         {
            Out.debug("Panel","gjUpdateMusic " + e.message);
         }
      }

      // Battles play the season's battle music while the season's theme is the pick (Battle keeps
      // the Sound it is given; null brings its own BattleBGM back).
      private static function gjBattleMusicPick() : void
      {
         try
         {
            Battle.setBattleMusic(Main.currentMusicIndex == GJ_SEASON_INDEX && gjSeasonBattle != null && gjSeasonBattleReady ? gjSeasonBattle : null);
         }
         catch(e:Error)
         {
         }
      }

      // The tracks of the window: [index, name]. The game's own names (langLib 1838), the season first.
      private static function gjMusicTracks() : Array
      {
         var _loc1_:Array = [];
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         try
         {
            _loc2_ = Central.main.langLib.get(1838) as Array;
         }
         catch(e:Error)
         {
         }
         if(gjSeason != null)
         {
            _loc1_.push([GJ_SEASON_INDEX,String(gjSeason.name) + " Theme"]);
         }
         for(_loc3_ = 0; _loc3_ < Main.MUSIC_PLAY_LIST.length; _loc3_++)
         {
            _loc1_.push([_loc3_,_loc2_ != null && _loc2_[_loc3_] ? String(_loc2_[_loc3_]) : "Theme " + (_loc3_ + 1)]);
         }
         return _loc1_;
      }

      private static function gjOnMusicClick(param1:MouseEvent) : void
      {
         if(gjMusicWin != null && gjMusicWin.parent != null)
         {
            gjMusicClose();
            return;
         }
         gjMusicOpen();
      }

      private static function gjMusicOpen() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         if(_loc1_ == null)
         {
            return;
         }
         gjMusicClose();
         gjMusicWin = new Sprite();
         gjMusicRedraw();
         _loc1_.addChild(gjMusicWin);
      }

      private static function gjMusicClose(param1:MouseEvent = null) : void
      {
         if(gjMusicWin != null && gjMusicWin.parent != null)
         {
            gjMusicWin.parent.removeChild(gjMusicWin);
         }
         gjMusicWin = null;
         gjMusicDrag = false;
      }

      // The window, drawn again after every change: the game's scroll colours, like the chat window.
      private static function gjMusicRedraw() : void
      {
         var _loc1_:Sprite = gjMusicWin;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Number = NaN;
         var _loc5_:Sprite = null;
         var _loc6_:TextField = null;
         var _loc7_:Number = NaN;
         var _loc8_:int = 0;
         var _loc9_:Loader = null;
         if(_loc1_ == null)
         {
            return;
         }
         while(_loc1_.numChildren > 0)
         {
            _loc1_.removeChildAt(0);
         }
         _loc2_ = gjMusicTracks();
         _loc4_ = 48 + _loc2_.length * 36 + 104 + (gjSeason != null ? 22 : 0);
         _loc1_.graphics.clear();
         _loc1_.graphics.lineStyle(3,1971468,1);
         _loc1_.graphics.beginFill(7029814,0.97);
         _loc1_.graphics.drawRoundRect(0,0,GJ_MUSIC_W,_loc4_,16,16);
         _loc1_.graphics.endFill();
         _loc1_.graphics.lineStyle(1,11834960,0.8);
         _loc1_.graphics.drawRoundRect(4,4,GJ_MUSIC_W - 8,_loc4_ - 8,12,12);
         _loc1_.graphics.lineStyle(0,0,0);
         _loc6_ = gjChatLabel("Music",17,16774368,true);
         _loc6_.x = 16;
         _loc6_.y = 10;
         _loc1_.addChild(_loc6_);
         _loc5_ = new Sprite();
         _loc9_ = new Loader();
         _loc9_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            if(_loc9_.content is Bitmap)
            {
               Bitmap(_loc9_.content).smoothing = true;
            }
            _loc9_.width = 26;
            _loc9_.height = 26;
         });
         _loc9_.load(new URLRequest(gjAsset("gj/icons/close.png")));
         _loc5_.addChild(_loc9_);
         _loc5_.x = GJ_MUSIC_W - 34;
         _loc5_.y = 7;
         _loc5_.buttonMode = true;
         _loc5_.mouseChildren = false;
         _loc5_.addEventListener(MouseEvent.CLICK,gjMusicClose);
         _loc1_.addChild(_loc5_);
         _loc7_ = 44;
         if(gjSeason != null)
         {
            _loc6_ = gjChatLabel(String(gjSeason.name) + " season: seasonal music is on.",11,14402464);
            _loc6_.x = 16;
            _loc6_.y = _loc7_ - 4;
            _loc1_.addChild(_loc6_);
            _loc7_ += 22;
         }
         // tracks: the one playing on a lit row with a note in front
         _loc1_.graphics.beginFill(4073752,1);
         _loc1_.graphics.drawRoundRect(10,_loc7_ - 4,GJ_MUSIC_W - 20,_loc2_.length * 36 + 4,10,10);
         _loc1_.graphics.endFill();
         for(_loc3_ = 0; _loc3_ < _loc2_.length; _loc3_++)
         {
            _loc1_.addChild(gjMusicRow(int(_loc2_[_loc3_][0]),String(_loc2_[_loc3_][1]),_loc7_ + _loc3_ * 36));
         }
         _loc7_ += _loc2_.length * 36 + 14;
         // music volume: a bar to click or drag, and its percent
         _loc6_ = gjChatLabel("Volume",13,16774368,true);
         _loc6_.x = 16;
         _loc6_.y = _loc7_;
         _loc1_.addChild(_loc6_);
         _loc1_.addChild(gjMusicSlider(96,_loc7_ + 9,GJ_MUSIC_W - 96 - 64));
         _loc8_ = Math.round(Mixer.getInstance().getVolume() * 100);
         _loc6_ = gjChatLabel(_loc8_ + "%",12,14402464);
         _loc6_.x = GJ_MUSIC_W - 52;
         _loc6_.y = _loc7_ + 1;
         _loc6_.name = "gjMusicPct";
         _loc1_.addChild(_loc6_);
         _loc7_ += 38;
         // switches: the music itself and every other sound of the game
         _loc1_.addChild(gjMusicSwitch("Music",Mixer.getInstance().getMusic(),16,_loc7_,function(param1:MouseEvent):void
         {
            Mixer.getInstance().toggleMusic();
            if(Mixer.getInstance().getMusic())
            {
               gjUpdateMusic();
            }
            gjMusicSave();
            gjMusicRedraw();
         }));
         _loc5_ = gjMusicSwitch("Sound effects",Mixer.getInstance().getSfx(),0,_loc7_,function(param1:MouseEvent):void
         {
            Mixer.getInstance().toggleSfx();
            gjMusicSave();
            gjMusicRedraw();
         });
         _loc5_.x = GJ_MUSIC_W - _loc5_.width - 16;   // right-aligned inside the frame
         _loc1_.addChild(_loc5_);
         gjMusicPlace();
      }

      private static function gjMusicRow(param1:int, param2:String, param3:Number) : Sprite
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Boolean = Main.currentMusicIndex == param1;
         var _loc6_:TextField = gjChatLabel(param2,14,_loc5_ ? 16766720 : 16774368,_loc5_);
         _loc4_.graphics.beginFill(_loc5_ ? 9071399 : 4073752,_loc5_ ? 0.85 : 0.01);
         _loc4_.graphics.drawRoundRect(0,0,GJ_MUSIC_W - 28,32,8,8);
         _loc4_.graphics.endFill();
         if(_loc5_)
         {
            // the track playing: a small gold play mark in front
            _loc4_.graphics.beginFill(16766720,1);
            _loc4_.graphics.moveTo(11,10);
            _loc4_.graphics.lineTo(21,16);
            _loc4_.graphics.lineTo(11,22);
            _loc4_.graphics.lineTo(11,10);
            _loc4_.graphics.endFill();
         }
         _loc6_.x = 28;
         _loc6_.y = 7;
         _loc4_.addChild(_loc6_);
         _loc4_.x = 14;
         _loc4_.y = param3;
         _loc4_.buttonMode = true;
         _loc4_.mouseChildren = false;
         _loc4_.addEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):void
         {
            _loc4_.filters = [new GlowFilter(16766720,0.6,8,8,2)];
         });
         _loc4_.addEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):void
         {
            _loc4_.filters = null;
         });
         _loc4_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            gjMusicPick(int(_loc4_.name));
         });
         _loc4_.name = String(param1);
         return _loc4_;
      }

      private static function gjMusicPick(param1:int) : void
      {
         Main.currentMusicIndex = param1;
         if(!Mixer.getInstance().getMusic())
         {
            Mixer.getInstance().toggleMusic();
         }
         gjUpdateMusic();
         gjBattleMusicPick();
         gjMusicSave();
         gjMusicRedraw();
      }

      // The volume bar: a click or a drag sets the music volume (0-100%).
      private static function gjMusicSlider(param1:Number, param2:Number, param3:Number) : Sprite
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Number = Mixer.getInstance().getVolume();
         var _loc6_:Function = null;
         _loc4_.graphics.beginFill(0,0);
         _loc4_.graphics.drawRect(-8,-12,param3 + 16,24);
         _loc4_.graphics.endFill();
         _loc4_.graphics.beginFill(4073752,1);
         _loc4_.graphics.drawRoundRect(0,-4,param3,8,8,8);
         _loc4_.graphics.endFill();
         _loc4_.graphics.beginFill(16766720,1);
         _loc4_.graphics.drawRoundRect(0,-4,Math.max(8,param3 * _loc5_),8,8,8);
         _loc4_.graphics.endFill();
         _loc4_.graphics.lineStyle(2,1971468,1);
         _loc4_.graphics.beginFill(16774368,1);
         _loc4_.graphics.drawCircle(param3 * _loc5_,0,8);
         _loc4_.graphics.endFill();
         _loc4_.x = param1;
         _loc4_.y = param2;
         _loc4_.buttonMode = true;
         _loc6_ = function(param1:MouseEvent):void
         {
            var _loc2_:Number = Math.max(0,Math.min(1,_loc4_.mouseX / param3));
            Mixer.getInstance().setVolume(Math.round(_loc2_ * 20) / 20);
            gjMusicSave();
            gjMusicRedraw();
         };
         _loc4_.addEventListener(MouseEvent.MOUSE_DOWN,function(param1:MouseEvent):void
         {
            gjMusicDrag = true;
            _loc6_(param1);
         });
         _loc4_.addEventListener(MouseEvent.MOUSE_MOVE,function(param1:MouseEvent):void
         {
            if(gjMusicDrag && param1.buttonDown)
            {
               _loc6_(param1);
            }
         });
         _loc4_.addEventListener(MouseEvent.MOUSE_UP,function(param1:MouseEvent):void
         {
            gjMusicDrag = false;
         });
         return _loc4_;
      }

      // An On / Off switch with its name.
      private static function gjMusicSwitch(param1:String, param2:Boolean, param3:Number, param4:Number, param5:Function) : Sprite
      {
         var _loc6_:Sprite = new Sprite();
         var _loc7_:TextField = gjChatLabel(param1,12,16774368,true);
         var _loc8_:TextField = gjChatLabel(param2 ? "On" : "Off",11,param2 ? 3809299 : 16774368,true);
         _loc6_.addChild(_loc7_);
         _loc6_.graphics.lineStyle(1.5,1971468,1);
         _loc6_.graphics.beginFill(param2 ? 15769662 : 4073752,1);
         _loc6_.graphics.drawRoundRect(_loc7_.width + 8,0,46,20,20,20);
         _loc6_.graphics.endFill();
         _loc8_.x = _loc7_.width + 8 + (46 - _loc8_.width) / 2;
         _loc8_.y = 2;
         _loc6_.addChild(_loc8_);
         _loc6_.x = param3;
         _loc6_.y = param4;
         _loc6_.buttonMode = true;
         _loc6_.mouseChildren = false;
         _loc6_.addEventListener(MouseEvent.CLICK,param5);
         return _loc6_;
      }

      // Above the Music button, inside the stage.
      private static function gjMusicPlace() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:Point = null;
         if(gjMusicWin == null || _loc1_ == null)
         {
            return;
         }
         _loc2_ = gjMusicBtn != null && gjMusicBtn.parent != null ? _loc1_.globalToLocal(gjMusicBtn.parent.localToGlobal(new Point(gjMusicBtn.x,gjMusicBtn.y))) : new Point(930,GJ_STAGE_H - 30);
         gjMusicWin.x = Math.max(6,Math.min(960 - GJ_MUSIC_W - 6,_loc2_.x - GJ_MUSIC_W + 30));
         gjMusicWin.y = Math.max(6,_loc2_.y - 36 - gjMusicWin.height);
      }

      private static function gjMusicSave() : void
      {
         try
         {
            Main.amfClient.service("OptionData.setOption",[Account.getAccountSessionKey(),Main.currentMusicIndex,Mixer.getInstance().getVolume(),Mixer.getInstance().getSfx() ? 1 : 0],gjDealsNothing);
         }
         catch(e:Error)
         {
         }
      }

      // The map menu's blue speaker gives way to our Music button (same row, same place).
      private static function gjMusicButtonTick(param1:MovieClip, param2:MovieClip, param3:Number, param4:Boolean) : void
      {
         var _loc5_:MovieClip = (param1["btnSoundOn"] as MovieClip) != null ? param1["btnSoundOn"] as MovieClip : param1["btnSoundOff"] as MovieClip;
         var _loc6_:Rectangle = null;
         if(_loc5_ == null)
         {
            return;
         }
         if(gjMusicBtn == null)
         {
            gjMusicBtn = gjMenuButton("gj/icons/menu_music.png",0,"Music",param2,gjOnMusicClick);
         }
         if(gjMusicBtn.parent != param1)
         {
            param1.addChild(gjMusicBtn);
         }
         _loc6_ = _loc5_.getBounds(param1);
         gjPlaceButton(gjMusicBtn,_loc6_.x + _loc6_.width / 2,param3);
         gjMusicBtn.visible = param1.visible && !param4;
         if(param1["btnSoundOn"] != null)
         {
            param1["btnSoundOn"].visible = false;
         }
         if(param1["btnSoundOff"] != null)
         {
            param1["btnSoundOff"].visible = false;
         }
         if(param4 || !param1.visible)
         {
            gjMusicClose();
         }
      }

      // GENJUTSU: sounds the 3.3 client never had (client/gj/sounds, tools/client-build/make-sounds.py),
      // played through the game's Mixer so the sound on/off switch and volume apply. The game calls
      // gjSnd* from bytecode hooks (build.mjs abcHooks): battle won/lost, mission complete, level up,
      // rewards, and footsteps when a ninja runs in for a close attack.
      private static var gjSounds:Object = {};

      private static var gjSoundAt:Object = {};

      public static function gjPlay(param1:String, param2:int = 120) : void
      {
         var _loc3_:Sound = gjSounds[param1] as Sound;
         if(getTimer() - int(gjSoundAt[param1]) < param2)
         {
            return;
         }
         gjSoundAt[param1] = getTimer();
         try
         {
            if(_loc3_ == null)
            {
               _loc3_ = new Sound(new URLRequest(gjAsset("gj/sounds/" + param1 + ".mp3")));
               gjSounds[param1] = _loc3_;
            }
            Mixer.getInstance().playSound(_loc3_);
         }
         catch(e:Error)
         {
         }
      }

      public static function gjPreloadSounds() : void
      {
         var _loc1_:Array = ["step","dialog","success","levelup","achievement","reward","defeat"];
         var _loc2_:int = 0;
         for(_loc2_ = 0; _loc2_ < _loc1_.length; _loc2_++)
         {
            if(gjSounds[_loc1_[_loc2_]] == null)
            {
               try
               {
                  gjSounds[_loc1_[_loc2_]] = new Sound(new URLRequest(gjAsset("gj/sounds/" + _loc1_[_loc2_] + ".mp3")));
               }
               catch(e:Error)
               {
               }
            }
         }
      }

      public static function gjSndWin() : void
      {
         gjPlay("success",1500);
      }

      public static function gjSndLose() : void
      {
         gjPlay("defeat",1500);
      }

      // A network battle had its result screen (and sound) already; this is the way back.
      public static function gjSndMissionLost() : void
      {
         if(Battle.type != Battle.TYPE_NETWORK)
         {
            gjPlay("defeat",1500);
         }
      }
      
      public static function gjSndLevelUp() : void
      {
         gjPlay("levelup",1500);
      }

      public static function gjSndReward() : void
      {
         gjPlay("reward",400);
      }

      // --- Free Tokens (server App\Support\FreeTokens) ------------------------------------------
      // The server's token figure is what a purchase can use: tokens and Free Tokens together
      // (every 3.3 screen checks prices against it). The HUD shows the two apart: the T bar the
      // tokens, and a bar of its own under the gold bar the Free Tokens (extraData.free_token,
      // kept fresh by every update_inventory).
      private static var gjFreeBar:Sprite = null;
      private static var gjFreeTimer:Timer = null;
      private static var gjFreeTip:String = "";
      private static var gjFreeShift:int = 0;
      private static var gjFreeNote:String = "";   // the same words for a tap (no pointer to hover with on a phone)

      // BitmapData.draw works on Ruffle's WGPU renderers only: on WebGL and canvas (many phones) it
      // stops the whole callback with an error no try/catch sees. A one-time test in a callback of its
      // own (only that one stops) finds out; until it has run, nothing draws.
      private static var gjDrawState:int = 0;

      public static function gjCanDraw() : Boolean
      {
         if(gjDrawState == 0)
         {
            gjDrawState = 1;
            setTimeout(gjDrawProbe,1);
         }
         return gjDrawState == 2;
      }

      private static function gjDrawProbe() : void
      {
         var _loc1_:BitmapData = new BitmapData(2,2,true,0);
         var _loc2_:Shape = new Shape();
         gjDrawState = 3;
         _loc2_.graphics.beginFill(16711680,1);
         _loc2_.graphics.drawRect(0,0,2,2);
         _loc2_.graphics.endFill();
         _loc1_.draw(_loc2_);
         if(_loc1_.getPixel32(1,1) != 0)
         {
            gjDrawState = 2;
         }
         _loc1_.dispose();
         trace("[gj] BitmapData.draw " + (gjDrawState == 2 ? "works" : "is not supported"));
      }

      // a new copy of a placed symbol that has a class of its own (Flash makes one for a symbol with
      // code or a linkage name); null for a plain MovieClip, Sprite or button
      private static function gjCloneOf(param1:DisplayObject) : DisplayObject
      {
         var _loc2_:Class = null;
         try
         {
            _loc2_ = Object(param1).constructor as Class;
            if(_loc2_ == null || _loc2_ == MovieClip || _loc2_ == Sprite || _loc2_ == SimpleButton || _loc2_ == Shape)
            {
               return null;
            }
            return new _loc2_() as DisplayObject;
         }
         catch(e:Error)
         {
         }
         return null;
      }

      // Main.updateMenu (hook): MapMenu.update writes the T bar after this, so the bars follow a
      // moment later; the timer catches the menu's own updates.
      public static function gjHudFree() : void
      {
         gjCanDraw();
         if(gjFreeTimer == null)
         {
            gjFreeTimer = new Timer(400);
            gjFreeTimer.addEventListener(TimerEvent.TIMER,gjHudFreeTick);
            gjFreeTimer.start();
         }
         setTimeout(gjHudFreeApply,1);
      }

      private static function gjHudFreeTick(param1:TimerEvent) : void
      {
         gjHudFreeApply();
         gjPhotoGuard();
         gjApCap();
         gjOutlineTick();
         gjPerfTick();
      }

      // GENJUTSU: Ruffle's WebGL and canvas renderers draw no filters (the draw probe fails there, state
      // 3), so texts that stood out only through a glow outline became hard to read (red jutsu names on
      // dark blue, cyan prices on light paper: a player report). On those renderers every text field with
      // an outline-like GlowFilter (its own or its parent's) gets a faux outline: copies of its text in
      // the glow's colour around it, under the field. When the field's font is not one our code can use
      // (an embedded font of another file), a soft plate in the glow's colour sits under it instead.
      private static var gjOutlineOn:Boolean = false;

      private static var gjOutlined:Dictionary = new Dictionary(true);

      private static var gjOutlineList:Array = [];

      private static var gjOutlineFonts:Object = null;

      private static function gjOutlineTick() : void
      {
         var _loc1_:Stage = null;
         if(!gjOutlineOn)
         {
            if(gjDrawState != 3 || Main.getMainMc() == null || Main.getMainMc().stage == null)
            {
               return;
            }
            gjOutlineOn = true;
            _loc1_ = Main.getMainMc().stage;
            _loc1_.addEventListener(Event.ADDED,gjOutlineAdded,true,0,true);
            gjOutlineScan(_loc1_);
            trace("[gj] faux text outlines on (no filters on this renderer)");
         }
         gjOutlineSync();
      }

      private static function gjOutlineAdded(param1:Event) : void
      {
         try
         {
            gjOutlineScan(param1.target as DisplayObject);
         }
         catch(e:Error)
         {
         }
      }

      private static function gjOutlineScan(param1:DisplayObject) : void
      {
         var _loc2_:DisplayObjectContainer = param1 as DisplayObjectContainer;
         var _loc3_:int = 0;
         if(param1 is TextField)
         {
            gjOutlineField(param1 as TextField);
            return;
         }
         if(_loc2_ == null || param1.name == "gjOutline")
         {
            return;
         }
         for(_loc3_ = 0; _loc3_ < _loc2_.numChildren; _loc3_++)
         {
            gjOutlineScan(_loc2_.getChildAt(_loc3_));
         }
      }

      // the outline-like glow of a text field: its own filter, or its direct parent's
      private static function gjOutlineGlow(param1:TextField) : GlowFilter
      {
         var _loc2_:Array = [param1.filters,param1.parent != null ? param1.parent.filters : null];
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         var _loc5_:GlowFilter = null;
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_ == null)
            {
               continue;
            }
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = _loc4_ as GlowFilter;
               if(_loc5_ != null && !_loc5_.inner && !_loc5_.knockout && _loc5_.strength >= 1.5 && _loc5_.alpha >= 0.5 && _loc5_.blurX <= 10 && _loc5_.blurY <= 10)
               {
                  return _loc5_;
               }
            }
         }
         return null;
      }

      private static function gjOutlineFontOk(param1:TextField) : Boolean
      {
         var _loc2_:Font = null;
         var _loc3_:String = null;
         if(!param1.embedFonts)
         {
            return true;
         }
         if(gjOutlineFonts == null)
         {
            gjOutlineFonts = {};
            try
            {
               for each(_loc2_ in Font.enumerateFonts(false))
               {
                  gjOutlineFonts[_loc2_.fontName] = true;
               }
            }
            catch(e:Error)
            {
            }
         }
         try
         {
            _loc3_ = String(param1.length > 0 ? param1.getTextFormat(0,1).font : param1.defaultTextFormat.font);
         }
         catch(e:Error)
         {
            _loc3_ = String(param1.defaultTextFormat.font);
         }
         return gjOutlineFonts[_loc3_] == true;
      }

      private static function gjOutlineField(param1:TextField) : void
      {
         var _loc2_:GlowFilter = null;
         var _loc3_:Sprite = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:TextField = null;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         if(gjOutlined[param1] != null || param1.parent == null || param1.name == "gjOutline" || param1.type == TextFieldType.INPUT)
         {
            return;
         }
         _loc2_ = gjOutlineGlow(param1);
         if(_loc2_ == null)
         {
            return;
         }
         _loc3_ = new Sprite();
         _loc3_.name = "gjOutline";
         _loc3_.mouseEnabled = false;
         _loc3_.mouseChildren = false;
         _loc4_ = [];
         if(gjOutlineFontOk(param1))
         {
            _loc7_ = Math.min(2,Math.max(1,Math.round(Math.min(_loc2_.blurX,_loc2_.blurY) / 3)));
            _loc5_ = _loc7_ == 1 ? [[-1,0],[1,0],[0,-1],[0,1]] : [[-2,0],[2,0],[0,-2],[0,2],[-1,-1],[1,-1],[-1,1],[1,1]];
            for each(_loc8_ in _loc5_)
            {
               _loc6_ = new TextField();
               _loc6_.name = "gjOutline";
               _loc3_.addChild(_loc6_);
               _loc4_.push({"tf":_loc6_,"dx":_loc8_[0],"dy":_loc8_[1]});
            }
         }
         param1.parent.addChildAt(_loc3_,param1.parent.getChildIndex(param1));
         gjOutlined[param1] = {"box":_loc3_,"copies":_loc4_,"color":_loc2_.color,"alpha":_loc2_.alpha,"key":""};
         gjOutlineList.push(param1);
         gjOutlineSyncOne(param1);
      }

      private static function gjOutlineSync() : void
      {
         var _loc1_:int = 0;
         var _loc2_:TextField = null;
         var _loc3_:Object = null;
         for(_loc1_ = gjOutlineList.length - 1; _loc1_ >= 0; _loc1_--)
         {
            _loc2_ = gjOutlineList[_loc1_] as TextField;
            _loc3_ = _loc2_ != null ? gjOutlined[_loc2_] : null;
            if(_loc3_ == null || _loc2_.stage == null || _loc2_.parent == null)
            {
               if(_loc3_ != null && _loc3_.box.parent != null)
               {
                  _loc3_.box.parent.removeChild(_loc3_.box);
               }
               if(_loc2_ != null)
               {
                  delete gjOutlined[_loc2_];
               }
               gjOutlineList.splice(_loc1_,1);
            }
            else
            {
               try
               {
                  gjOutlineSyncOne(_loc2_);
               }
               catch(e:Error)
               {
               }
            }
         }
      }

      private static function gjOutlineSyncOne(param1:TextField) : void
      {
         var _loc2_:Object = gjOutlined[param1];
         var _loc3_:Sprite = _loc2_.box as Sprite;
         var _loc4_:String = param1.htmlText + "|" + param1.x + "|" + param1.y + "|" + param1.width + "|" + param1.height + "|" + param1.scaleX + "|" + param1.scaleY + "|" + param1.visible + "|" + param1.alpha;
         var _loc5_:Object = null;
         var _loc6_:TextField = null;
         var _loc7_:Rectangle = null;
         if(_loc3_.parent != param1.parent)
         {
            param1.parent.addChildAt(_loc3_,param1.parent.getChildIndex(param1));
         }
         else if(_loc3_.parent.getChildIndex(_loc3_) > _loc3_.parent.getChildIndex(param1))
         {
            _loc3_.parent.setChildIndex(_loc3_,_loc3_.parent.getChildIndex(param1));
         }
         if(_loc2_.key == _loc4_)
         {
            return;
         }
         _loc2_.key = _loc4_;
         _loc3_.visible = param1.visible && param1.length > 0;
         _loc3_.alpha = param1.alpha;
         if(_loc2_.copies.length == 0)
         {
            // the plate: the text's own width (where its alignment puts it), in the glow's colour
            _loc7_ = param1.getBounds(param1.parent);
            _loc3_.graphics.clear();
            if(param1.length > 0)
            {
               var _loc8_:Number = Math.min(_loc7_.width,param1.textWidth * param1.scaleX + 8);
               var _loc9_:String = String(param1.defaultTextFormat.align);
               var _loc10_:Number = _loc9_ == "center" ? (_loc7_.width - _loc8_) / 2 : (_loc9_ == "right" ? _loc7_.width - _loc8_ : 0);
               _loc3_.graphics.beginFill(uint(_loc2_.color),Math.min(0.55,Number(_loc2_.alpha)));
               _loc3_.graphics.drawRoundRect(_loc7_.x + _loc10_,_loc7_.y + 1,_loc8_,Math.min(_loc7_.height,param1.textHeight * param1.scaleY + 6),8,8);
               _loc3_.graphics.endFill();
            }
            return;
         }
         for each(_loc5_ in _loc2_.copies)
         {
            _loc6_ = _loc5_.tf as TextField;
            _loc6_.embedFonts = param1.embedFonts;
            _loc6_.antiAliasType = param1.antiAliasType;
            _loc6_.multiline = param1.multiline;
            _loc6_.wordWrap = param1.wordWrap;
            _loc6_.selectable = false;
            _loc6_.mouseEnabled = false;
            _loc6_.autoSize = "none";
            _loc6_.defaultTextFormat = param1.defaultTextFormat;
            _loc6_.htmlText = param1.htmlText;
            _loc6_.textColor = uint(_loc2_.color);
            _loc6_.scaleX = param1.scaleX;
            _loc6_.scaleY = param1.scaleY;
            _loc6_.rotation = param1.rotation;
            _loc6_.width = param1.width / (param1.scaleX != 0 ? param1.scaleX : 1);
            _loc6_.height = param1.height / (param1.scaleY != 0 ? param1.scaleY : 1);
            _loc6_.x = param1.x + Number(_loc5_.dx);
            _loc6_.y = param1.y + Number(_loc5_.dy);
         }
         // a copy that does not lay the text out as the field does uses another font than the field
         // (an embedded font of another file stands in badly: a village sign showed two texts on top of
         // each other): the field gets the plate instead
         _loc6_ = (_loc2_.copies[0] as Object).tf as TextField;
         if(param1.length > 0 && (Math.abs(_loc6_.textWidth - param1.textWidth) > Math.max(2,param1.textWidth * 0.03) || Math.abs(_loc6_.textHeight - param1.textHeight) > Math.max(2,param1.textHeight * 0.12)))
         {
            for each(_loc5_ in _loc2_.copies)
            {
               if((_loc5_.tf as TextField).parent != null)
               {
                  (_loc5_.tf as TextField).parent.removeChild(_loc5_.tf as TextField);
               }
            }
            _loc2_.copies = [];
            _loc2_.key = "";
            gjOutlineSyncOne(param1);
         }
      }

      // GENJUTSU: CharacterDisplay.getHitArea (abc hook) passes its action clip: a clip without a
      // hitAreaMc (some ported Ninja Sage pets) gets an invisible box of the clip's own size, as the
      // ported enemies do (tools/ninjasage/templates/Enemy.as), so the melee turn can measure it.
      public static function gjEnsureHitArea(param1:*) : void
      {
         var _loc2_:MovieClip = param1 as MovieClip;
         var _loc3_:Rectangle = null;
         var _loc4_:MovieClip = null;
         if(_loc2_ == null)
         {
            return;
         }
         try
         {
            if(_loc2_["hitAreaMc"] != null)
            {
               return;
            }
            _loc3_ = _loc2_.getBounds(_loc2_);
            _loc4_ = new MovieClip();
            _loc4_.name = "hitAreaMc";
            _loc4_.graphics.beginFill(0,0);
            _loc4_.graphics.drawRect(_loc3_.x,_loc3_.y,Math.max(1,_loc3_.width),Math.max(1,_loc3_.height));
            _loc4_.graphics.endFill();
            _loc4_.mouseEnabled = false;
            _loc2_.addChild(_loc4_);
            _loc2_["hitAreaMc"] = _loc4_;
            trace("[gj] hit area made for " + getQualifiedClassName(_loc2_));
         }
         catch(e:Error)
         {
         }
      }

      // GENJUTSU: frame-time sampling for the website's "Performance mode" advice and the admin's client
      // performance list: every 30 s the frames per second and the longest frame of the last half
      // minute, with the scene, go to the page (gjPerf); the page adds renderer, quality and GPU.
      private static var gjPerfOn:Boolean = false;

      private static var gjPerfFrames:int = 0;

      private static var gjPerfStart:int = 0;

      private static var gjPerfLast:int = 0;

      private static var gjPerfWorst:int = 0;

      private static function gjPerfTick() : void
      {
         var _loc1_:int = getTimer();
         var _loc2_:Number = NaN;
         if(!gjPerfOn)
         {
            if(Main.getMainMc() == null || Main.getMainMc().stage == null || !ExternalInterface.available)
            {
               return;
            }
            gjPerfOn = true;
            Main.getMainMc().stage.addEventListener(Event.ENTER_FRAME,gjPerfFrame,false,0,true);
            gjPerfStart = gjPerfLast = _loc1_;
            return;
         }
         if(_loc1_ - gjPerfStart < 30000)
         {
            return;
         }
         _loc2_ = gjPerfFrames * 1000 / (_loc1_ - gjPerfStart);
         try
         {
            ExternalInterface.call("gjPerf",Math.round(_loc2_ * 10) / 10,gjPerfWorst,gjOnVillage() ? "village" : (Main.checkGameStatus() == Timeline.BATTLE ? "battle" : "other"));
         }
         catch(e:Error)
         {
         }
         gjPerfFrames = 0;
         gjPerfWorst = 0;
         gjPerfStart = _loc1_;
      }

      private static function gjPerfFrame(param1:Event) : void
      {
         var _loc2_:int = getTimer();
         gjPerfFrames++;
         if(_loc2_ - gjPerfLast > gjPerfWorst)
         {
            gjPerfWorst = _loc2_ - gjPerfLast;
         }
         gjPerfLast = _loc2_;
      }

      // GENJUTSU: the seasonal look of the village (extraData.gj_season, App\Support\Season). At
      // Christmas snow falls over the village and every building wears snow on its roof. The snow is
      // drawn on the roof line the game itself measures on the building's own art (hitTestPoint on its
      // shapes), so it follows each roof; nothing is drawn into a bitmap (WebGL and canvas renderers),
      // nothing takes a click, and none of it shows in a mission or a battle.
      private static var gjThemeKey:String = null;

      private static var gjThemeRead:Boolean = false;

      private static var gjThemeMap:MovieClip = null;

      private static var gjThemeQueue:Array = null;

      private static var gjThemeScanLog:Boolean = false;

      // snow on the roofs only where the server says so (extraData.gj_season_roofs)
      private static var gjThemeRoofs:Boolean = false;

      private static var gjSnow:Sprite = null;

      private static var gjSnowFlakes:Array = null;

      // roof lines measured once per building (by gjRoofKey): a building whose art the game replaces
      // (the Pet Centre's waving cat) loses its snow and gets it back from here without measuring
      private static var gjRoofCache:Object = {};

      private static var gjThemeAge:int = 0;

      private static function gjThemeTick() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:MovieClip = _loc1_ != null ? _loc1_["mapMc"] as MovieClip : null;
         var _loc3_:Boolean = false;
         if(!gjThemeRead)
         {
            if(Main.extraData == null)
            {
               return;
            }
            gjThemeRead = true;
            gjThemeKey = Main.extraData.gj_season != null ? String(Main.extraData.gj_season) : null;
            gjThemeScanLog = Main.extraData.gj_season_scan == true;
            gjThemeRoofs = Main.extraData.gj_season_roofs == true;
         }
         _loc3_ = gjThemeKey == "christmas" && _loc2_ != null && gjOnVillage();
         if(_loc3_)
         {
            gjSnowStart(_loc1_);
            if(gjThemeMap != _loc2_)
            {
               gjThemeMap = _loc2_;
               gjThemeQueue = gjThemeRoofs || gjThemeScanLog ? gjRoofTargets(_loc2_) : null;
               if(gjThemeScanLog)
               {
                  gjThemeLogMap(_loc2_);
               }
            }
            // a few buildings a tick, so the village never stops for the measuring
            gjRoofStep(2);
            // twice a second: buildings whose snow went with a replaced art clip get it again
            if(gjThemeRoofs && !gjThemeScanLog && (gjThemeQueue == null || gjThemeQueue.length == 0) && ++gjThemeAge % 12 == 0)
            {
               gjThemeQueue = gjRoofTargets(_loc2_);
            }
         }
         if(gjSnow != null)
         {
            gjSnow.visible = _loc3_;
         }
      }

      // The clips of the map that get snow: the buildings (a "buildingMC" is the art of a button) and
      // the houses, trees and walls of the village around them; not its menus, the lanterns and their
      // lines, the alert icons or the picture behind everything.
      private static function gjRoofTargets(param1:MovieClip) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         var _loc4_:DisplayObjectContainer = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:Rectangle = null;
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_) as DisplayObjectContainer;
            if(_loc4_ == null || !_loc4_.visible || _loc4_.name == "highlightMc" || /Menu$/.test(_loc4_.name) || /::(light|line|Coin|icon_alert|highLight)/.test(getQualifiedClassName(_loc4_)))
            {
               continue;
            }
            _loc6_ = _loc4_.getBounds(param1);
            if(_loc6_.width > 600 || _loc6_.width < 24 || _loc6_.height < 12)
            {
               continue;
            }
            _loc5_ = _loc4_.getChildByName("buildingMC");
            _loc2_.push(_loc5_ is DisplayObjectContainer ? _loc5_ : _loc4_);
         }
         return _loc2_;
      }

      private static function gjRoofStep(param1:int) : void
      {
         var _loc2_:DisplayObjectContainer = null;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:Matrix = null;
         while(gjThemeQueue != null && gjThemeQueue.length > 0 && param1-- > 0)
         {
            _loc2_ = gjThemeQueue.shift() as DisplayObjectContainer;
            if(_loc2_ == null || _loc2_.stage == null || _loc2_.getChildByName("gjRoof") != null)
            {
               continue;
            }
            _loc3_ = getTimer();
            _loc4_ = gjThemeScanLog ? null : gjRoofCache[gjRoofKey(_loc2_)] as Array;
            if(_loc4_ == null)
            {
               _loc4_ = gjRoofLine(_loc2_);
               gjRoofCache[gjRoofKey(_loc2_)] = _loc4_;
            }
            if(gjThemeScanLog)
            {
               // local development: what the tuning needs (where the building is, its roof line)
               _loc5_ = _loc2_.transform.concatenatedMatrix;
               trace("[gj] themeroof #" + (_loc2_.parent == gjThemeMap ? gjThemeMap.getChildIndex(_loc2_) : gjThemeMap.getChildIndex(_loc2_.parent)) + " " + _loc2_.parent.name + "/" + _loc2_.name + " ms=" + (getTimer() - _loc3_) + " m=" + [_loc5_.a,_loc5_.b,_loc5_.c,_loc5_.d,_loc5_.tx,_loc5_.ty].join(",") + " pts=" + gjRoofText(_loc4_));
            }
            else
            {
               gjRoofDraw(_loc2_,_loc4_);
               gjPlateSnow(_loc2_);
            }
         }
      }

      // parts of a building that are no roof: signs, badges, locks, click areas, our own snow
      private static const GJ_ROOF_SKIP:Object = {"clickMask":1,"txt":1,"woodMC":1,"lockMc":1,"saleMc":1,"newMc":1,"ComingMc":1,"seasonMC":1,"HuntingPassportMc":1,"doubleXPMC":1,"doubleXPTimeMc":1,"gjRoof":1,"gjPlateSnow":1};

      // Lower roofs the roof line cannot find (a wall above them, not air): traced on the village
      // picture (tools/client-build/season/lower_roofs.py) in each building's own coordinates; a "|"
      // starts another run.
      private static const GJ_ROOF_EXTRA:Object = {"btnMission":"50.5,114 54,113.5 57.5,113 61,113 64.5,112.5 68,112 71.5,111.5 75,111 78.5,111 81.5,111 85,111 88.5,111 91.5,111 95,111 98.5,111 101.5,111 105,111 108.5,111 111.5,111 115,111 118,111 121.5,111 125,111 128,111 131.5,111 135,111 138,111 141.5,111 145,110 148.5,109 151.5,108 155,107 158.5,106 162,105.5 165.5,104.5 168.5,103.5 172,102.5 175.5,101.5 179,100.5 182.5,99.5 186,98.5 189,97.5 192,96.5 195,95 198,94 201.5,93 204.5,91.5 207.5,90.5 210.5,89.5 214,88 217,87 220,86 223,84.5 226,83.5 229.5,82 232.5,81 235.5,80|75,175 78.5,175 81.5,175 85,175 88.5,175 91.5,175 95,175 98.5,175 101.5,174.5 105,174.5 108.5,174.5 111.5,174.5 115,174.5 118,174.5 121.5,174.5 125,174.5 128,174.5 131.5,174.5 135,174.5 138,174.5 141.5,174 145,174 148,174 151.5,174 155,174 158,174 161.5,174 164.5,172.5 168,171.5 171,170 174,168.5 177.5,167.5 180.5,166 184,164.5 187,163.5 190.5,162 193.5,160.5 196.5,159.5 200,158 203,156.5 206.5,155.5 209.5,154 213,152.5 216,151.5 219,150 222.5,148.5 225.5,147.5","btnNs":"-6.5,50 -3,51 0,52 3.5,53 7,54 10,55.5 13.5,56.5 17,57.5 20,58.5 23.5,59.5 27,60.5 30,61.5 33.5,63 36.5,64 40,65 43.5,66 46.5,67 50,68 53.5,69 56.5,70.5 60,71.5 63,70 66.5,68.5 69.5,67 73,65.5 76,64 79.5,62.5 82.5,61 86,59.5 89,58 92.5,56.5 95.5,55 98.5,53.5 102,52 105,50.5 108.5,49|-5.5,96 -2.5,97.5 1,99 4,100.5 7,102 10,103 13,104.5 16.5,106 19.5,107.5 22.5,109 25.5,110 28.5,111.5 32,113","btnAcademy":"20.5,106.5 23.5,106 27,105 30.5,104.5 34,103.5 37.5,103 40.5,102.5 44,101.5 47.5,101 51,100.5 54.5,99.5 57.5,99 61,98.5 64.5,97.5 68,97 71,96.5 74.5,95.5 78,95 81,94.5 84.5,93.5 88,93 91,92.5 94.5,91.5 98,91 101,90.5 104.5,89.5 107.5,89 111,88.5 114.5,87.5 117.5,87 121,86.5 124.5,85.5 127.5,85 131,84.5 134.5,83.5 137.5,83 141,82.5 144,81.5 147.5,81 151,80.5 154,79.5 157.5,79 161,78.5 164,77.5 167.5,77 171,76.5 174,75.5 177.5,75 181,74.5","btnShop":"-65,11.5 -61.5,10.5 -58.5,9.5 -55,8.5 -51.5,7.5 -48,7.5 -45,7.5 -41.5,7.5 -38,7.5 -34.5,7.5 -31.5,7.5 -28,7.5 -24.5,7.5 -21,7.5 -18,7.5 -14.5,7.5 -11,7.5 -7.5,7.5 -4.5,7.5 -1,7.5 2.5,7.5 6,7.5 9,7.5 12.5,7.5 16,7.5 19.5,7.5 22.5,7.5 26,7.5 29.5,7.5 33,7.5 36,7.5 39.5,7.5 43,7.5 46.5,9 50.5,11 54,13|-71.5,68.5 -68,67 -64.5,65.5 -61,64.5 -57,63 -53.5,63 -50,63 -46,63 -42.5,63 -39,63 -35,63 -31.5,63|17.5,63 20.5,63 24,63 27.5,63 30.5,63 34,63 37.5,63 40.5,64.5 44,65.5 47.5,67 50.5,68.5","btnTussaud":"-62,13.5 -58.5,11.5 -55.5,10 -52,8.5 -48.5,7 -45.5,7 -42,7 -38.5,7 -35,7 -31.5,7 -28.5,7 -25,7 -21.5,7 -18,7 -14.5,7 -11.5,7 -8,7 -4.5,7 -1,7 2.5,7","huntingHouseBtn/buildingMC":"15,124 18,125 21.5,126.5 24.5,127.5 27.5,128.5 30.5,130 34,131 37,132.5 40,133.5 43.5,135 46.5,136 49.5,137.5 53,138.5 56,139.5 59,141 62,142 65.5,143.5 68.5,144.5 71.5,146 75,147","btnRecruitFriends/buildingMC":"-16,49 -12.5,48 -9,47.5 -5.5,47 -2,46 1.5,45.5 5,45 8.5,44 12,43.5 15.5,43.5 18.5,43.5 22,43.5 25.5,43 28.5,43 32,43 35.5,43 39,43 42,43 45.5,43 49,43 52,43 55.5,43 59,43 62.5,43 65.5,43 69,42.5 72.5,42.5 76,42.5 79,42.5 82.5,42.5 86,42.5 89,42.5 92.5,42.5 96,42.5 99.5,42.5 102.5,42.5 106,42.5"};

      private static const GJ_BULBS:Array = [15217722,3911498,16172868];

      private static function gjRoofKey(param1:DisplayObject) : String
      {
         if(param1.parent == null || param1.parent == gjThemeMap)
         {
            // two art clips of the map itself share the name "buildingMC": their place tells them apart
            return param1.name == "buildingMC" && param1.parent != null ? "buildingMC#" + param1.parent.getChildIndex(param1) : param1.name;
         }
         return param1.parent.name + "/" + param1.name;
      }

      private static function gjRoofParse(param1:String) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:String = null;
         var _loc4_:Array = null;
         for each(_loc3_ in param1.split(" "))
         {
            _loc4_ = _loc3_.split(",");
            if(_loc4_.length == 2)
            {
               _loc2_.push(new Point(Number(_loc4_[0]),Number(_loc4_[1])));
            }
         }
         return _loc2_;
      }

      // Christmas lights under a long, straight snow run (not on statues): a wire that sags between
      // hooks every 6 points and a bulb every other point, red, green and gold in turn.
      private static function gjRoofLights(param1:Graphics, param2:Array, param3:Number) : void
      {
         var _loc4_:int = param2.length;
         var _loc5_:int = 0;
         var _loc6_:Number = 0;
         var _loc7_:Array = [];
         var _loc8_:Number = NaN;
         var _loc9_:Point = null;
         if(_loc4_ < 12)
         {
            return;
         }
         for(_loc5_ = 1; _loc5_ < _loc4_; _loc5_++)
         {
            _loc6_ += Point.distance(param2[_loc5_],param2[_loc5_ - 1]);
         }
         if(Point.distance(param2[0],param2[_loc4_ - 1]) < _loc6_ * 0.92)
         {
            return;
         }
         for(_loc5_ = 1; _loc5_ < _loc4_ - 1; _loc5_++)
         {
            _loc8_ = (1.8 + Math.min(1,Math.min(_loc5_,_loc4_ - 1 - _loc5_) / 3) * 5.7) * param3;
            _loc7_.push(new Point(param2[_loc5_].x,param2[_loc5_].y + _loc8_ + 1.2 * param3 + Math.sin((_loc5_ - 1) % 6 / 6 * Math.PI) * 3.2 * param3));
         }
         param1.lineStyle(0.7 * param3,2765614,0.9);
         param1.moveTo(_loc7_[0].x,_loc7_[0].y);
         for(_loc5_ = 1; _loc5_ < _loc7_.length; _loc5_++)
         {
            param1.lineTo(_loc7_[_loc5_].x,_loc7_[_loc5_].y);
         }
         for(_loc5_ = 1; _loc5_ < _loc7_.length - 1; _loc5_ += 2)
         {
            _loc9_ = _loc7_[_loc5_];
            param1.lineStyle(0.6 * param3,5399416,0.8);
            param1.beginFill(GJ_BULBS[int(_loc5_ / 2) % 3],1);
            param1.drawEllipse(_loc9_.x - 1.7 * param3,_loc9_.y + 0.4 * param3,3.4 * param3,3.4 * param3);
            param1.endFill();
         }
      }

      // Snow on the top of a building's name plate (its "woodMC", or the Mission Room's own plates).
      private static function gjPlateSnow(param1:DisplayObjectContainer) : void
      {
         var _loc2_:DisplayObjectContainer = param1.name == "buildingMC" ? param1.parent : param1;
         var _loc4_:DisplayObjectContainer = null;
         var _loc5_:Rectangle = null;
         var _loc6_:Number = NaN;
         var _loc7_:Array = null;
         var _loc8_:Number = NaN;
         var _loc9_:Shape = null;
         var _loc10_:String = null;
         if(_loc2_ == null || _loc2_ == gjThemeMap)
         {
            return;
         }
         for each(_loc10_ in ["woodMC","missionBtn1","missionBtn2"])
         {
            _loc4_ = _loc2_.getChildByName(_loc10_) as DisplayObjectContainer;
            if(_loc4_ != null && _loc4_.getChildByName("gjPlateSnow") == null)
            {
               _loc5_ = _loc10_ == "woodMC" ? _loc4_.getBounds(_loc4_) : gjPlateRect(_loc4_);
               _loc6_ = 1 / Math.max(0.05,Math.abs(_loc4_.transform.concatenatedMatrix.a));
               if(_loc5_ != null && _loc5_.width > 30 * _loc6_)
               {
                  _loc7_ = [];
                  for(_loc8_ = _loc5_.left + 3 * _loc6_; _loc8_ <= _loc5_.right - 3 * _loc6_; _loc8_ += 3 * _loc6_)
                  {
                     _loc7_.push(new Point(_loc8_,_loc5_.top + 1 * _loc6_));
                  }
                  _loc9_ = new Shape();
                  _loc9_.name = "gjPlateSnow";
                  gjRoofRun(_loc9_.graphics,_loc7_,_loc6_);
                  _loc4_.addChild(_loc9_);
               }
            }
         }
      }

      // The Mission Room's plate: the flat, wide parts of its button (not the building, a lantern,
      // the text or the click area).
      private static function gjPlateRect(param1:DisplayObjectContainer) : Rectangle
      {
         var _loc2_:Rectangle = null;
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:Rectangle = null;
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(_loc4_.name == "clickMask" || _loc4_.name == "txt" || _loc4_.name == "gjPlateSnow" || !(_loc4_ is Shape || _loc4_ is DisplayObjectContainer))
            {
               continue;
            }
            _loc5_ = _loc4_.getBounds(param1);
            if(_loc5_.width > 60 && _loc5_.height < 50)
            {
               _loc2_ = _loc2_ == null ? _loc5_ : _loc2_.union(_loc5_);
            }
         }
         return _loc2_;
      }

      // The drawn parts of a building: visible, not see-through, not one of GJ_ROOF_SKIP, and not an
      // invisible box (a part that fills the four corners and the middle of its own bounds is a
      // transparent click or shadow box far more often than a roof).
      private static function gjRoofArt(param1:DisplayObjectContainer, param2:Array) : void
      {
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:Rectangle = null;
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(!_loc4_.visible || _loc4_.alpha < 0.15 || GJ_ROOF_SKIP[_loc4_.name] != null)
            {
               continue;
            }
            if(_loc4_ is DisplayObjectContainer && (_loc4_ as DisplayObjectContainer).numChildren > 0)
            {
               gjRoofArt(_loc4_ as DisplayObjectContainer,param2);
               continue;
            }
            _loc5_ = _loc4_.getBounds(_loc4_.stage);
            if(_loc5_.width < 2 || _loc5_.height < 2)
            {
               continue;
            }
            if(_loc5_.width > 24 && _loc5_.height > 12 && _loc4_.hitTestPoint(_loc5_.left + 1,_loc5_.top + 1,true) && _loc4_.hitTestPoint(_loc5_.right - 1,_loc5_.top + 1,true) && _loc4_.hitTestPoint(_loc5_.left + 1,_loc5_.bottom - 1,true) && _loc4_.hitTestPoint(_loc5_.right - 1,_loc5_.bottom - 1,true) && _loc4_.hitTestPoint(_loc5_.x + _loc5_.width / 2,_loc5_.y + _loc5_.height / 2,true))
            {
               if(gjThemeScanLog)
               {
                  trace("[gj] themebox " + param1.name + "/" + _loc4_.name + " " + int(_loc5_.x) + "," + int(_loc5_.y) + " " + int(_loc5_.width) + "x" + int(_loc5_.height));
               }
               continue;
            }
            param2.push({"o":_loc4_,"r":_loc5_});
         }
      }

      // The top of a building's drawn parts every 3 stage pixels, in the building's own coordinates:
      // the first point from above that hits one of them (4 pixel steps, then pixel by pixel).
      private static function gjRoofLine(param1:DisplayObjectContainer) : Array
      {
         var _loc2_:Rectangle = param1.getBounds(param1.stage);
         var _loc3_:Array = [];
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Point = null;
         var _loc8_:Array = [];
         gjRoofArt(param1,_loc8_);
         for(_loc4_ = Math.ceil(_loc2_.left) + 1; _loc4_ < _loc2_.right - 1; _loc4_ += 3)
         {
            _loc6_ = NaN;
            for(_loc5_ = Math.floor(_loc2_.top); _loc5_ <= _loc2_.bottom; _loc5_ += 4)
            {
               if(gjRoofHit(_loc8_,_loc4_,_loc5_))
               {
                  _loc6_ = _loc5_;
                  break;
               }
            }
            if(isNaN(_loc6_))
            {
               continue;
            }
            for(_loc5_ = _loc6_ - 3; _loc5_ < _loc6_; _loc5_++)
            {
               if(gjRoofHit(_loc8_,_loc4_,_loc5_))
               {
                  _loc6_ = _loc5_;
                  break;
               }
            }
            // a roof is solid under its top; a rope, a pole or a thin outline is not
            if(!gjRoofHit(_loc8_,_loc4_,_loc6_ + 4) || !gjRoofHit(_loc8_,_loc4_,_loc6_ + 7))
            {
               continue;
            }
            _loc7_ = param1.globalToLocal(new Point(_loc4_,_loc6_));
            _loc3_.push(new Point(Math.round(_loc7_.x * 2) / 2,Math.round(_loc7_.y * 2) / 2));
         }
         return _loc3_;
      }

      private static function gjRoofHit(param1:Array, param2:Number, param3:Number) : Boolean
      {
         var _loc4_:Object = null;
         var _loc5_:Rectangle = null;
         for each(_loc4_ in param1)
         {
            _loc5_ = _loc4_.r as Rectangle;
            if(param2 >= _loc5_.left && param2 <= _loc5_.right && param3 >= _loc5_.top && param3 <= _loc5_.bottom && (_loc4_.o as DisplayObject).hitTestPoint(param2,param3,true))
            {
               return true;
            }
         }
         return false;
      }

      private static function gjRoofText(param1:Array) : String
      {
         var _loc2_:Array = [];
         var _loc3_:Point = null;
         for each(_loc3_ in param1)
         {
            _loc2_.push(_loc3_.x + "," + _loc3_.y);
         }
         return _loc2_.join(" ");
      }

      // Snow on a roof line: runs of points that are not too steep for snow to stay, a white layer a few
      // pixels thick that thins out at its ends, an outline in the map's ink and a few icicles under it.
      private static function gjRoofDraw(param1:DisplayObjectContainer, param2:Array) : void
      {
         var _loc3_:Shape = new Shape();
         var _loc4_:Number = param1.scaleX != 0 ? 1 / Math.abs(param1.transform.concatenatedMatrix.a) : 1;
         var _loc5_:Array = [];
         var _loc6_:Array = [];
         var _loc7_:int = 0;
         var _loc8_:Point = null;
         var _loc9_:Point = null;
         var _loc10_:Number = NaN;
         var _loc11_:String = null;
         var _loc12_:String = null;
         _loc3_.name = "gjRoof";
         // runs: neighbours closer than 5 stage pixels apart and a slope a snow layer can lie on
         for(_loc7_ = 0; _loc7_ < param2.length; _loc7_++)
         {
            _loc8_ = param2[_loc7_];
            _loc9_ = _loc7_ > 0 ? param2[_loc7_ - 1] : null;
            if(_loc9_ != null && (Math.abs(_loc8_.x - _loc9_.x) > 5 * _loc4_ || Math.abs(_loc8_.y - _loc9_.y) > 1.6 * Math.abs(_loc8_.x - _loc9_.x)))
            {
               if(_loc6_.length >= 4)
               {
                  _loc5_.push(_loc6_);
               }
               _loc6_ = [];
            }
            _loc6_.push(_loc8_);
         }
         if(_loc6_.length >= 4)
         {
            _loc5_.push(_loc6_);
         }
         _loc11_ = GJ_ROOF_EXTRA[gjRoofKey(param1)] as String;
         if(_loc11_ != null)
         {
            for each(_loc12_ in _loc11_.split("|"))
            {
               _loc6_ = gjRoofParse(_loc12_);
               if(_loc6_.length >= 2)
               {
                  _loc5_.push(_loc6_);
               }
            }
         }
         for each(_loc6_ in _loc5_)
         {
            gjRoofRun(_loc3_.graphics,_loc6_,_loc4_);
            gjRoofLights(_loc3_.graphics,_loc6_,_loc4_);
         }
         if(param1 is MovieClip)
         {
            (param1 as MovieClip).addChild(_loc3_);
         }
         else
         {
            param1.addChild(_loc3_);
         }
      }

      private static function gjRoofRun(param1:Graphics, param2:Array, param3:Number) : void
      {
         var _loc4_:int = param2.length;
         var _loc5_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Array = [];
         var _loc9_:Point = null;
         // thickness: about 6 stage pixels in the middle, thinner towards both ends, in soft lumps
         // (the look of tools/client-build/season/roofs_preview.py, tuned on the village)
         for(_loc5_ = 0; _loc5_ < _loc4_; _loc5_++)
         {
            _loc6_ = Math.min(1,Math.min(_loc5_,_loc4_ - 1 - _loc5_) / 3);
            _loc7_ = (1.8 + _loc6_ * (4.4 + Math.sin(_loc5_ * 1.7) * 1.3)) * param3;
            _loc8_.push(_loc7_);
         }
         param1.lineStyle(1 * param3,0x526378,0.6);
         param1.beginFill(0xFFFFFF,1);
         param1.moveTo(param2[0].x,param2[0].y - 0.8 * param3);
         for(_loc5_ = 1; _loc5_ < _loc4_; _loc5_++)
         {
            param1.lineTo(param2[_loc5_].x,param2[_loc5_].y - 0.8 * param3);
         }
         for(_loc5_ = _loc4_ - 1; _loc5_ >= 0; _loc5_--)
         {
            param1.lineTo(param2[_loc5_].x,param2[_loc5_].y + _loc8_[_loc5_]);
         }
         param1.endFill();
         // a light blue shade along the bottom of the layer
         param1.lineStyle();
         param1.beginFill(0xCFE6F7,1);
         param1.moveTo(param2[0].x,param2[0].y + _loc8_[0] * 0.55);
         for(_loc5_ = 1; _loc5_ < _loc4_; _loc5_++)
         {
            param1.lineTo(param2[_loc5_].x,param2[_loc5_].y + _loc8_[_loc5_] * 0.55);
         }
         for(_loc5_ = _loc4_ - 1; _loc5_ >= 0; _loc5_--)
         {
            param1.lineTo(param2[_loc5_].x,param2[_loc5_].y + _loc8_[_loc5_] - 0.8 * param3);
         }
         param1.endFill();
         // icicles under the thicker parts, every 7 or 8 points
         for(_loc5_ = 2; _loc5_ < _loc4_ - 2; _loc5_ += 7 + _loc5_ % 2)
         {
            _loc9_ = param2[_loc5_];
            _loc7_ = (2 + (_loc5_ * 7 % 5)) * param3;
            param1.lineStyle(0.8 * param3,0x526378,0.6);
            param1.beginFill(0xEAF6FF,1);
            param1.moveTo(_loc9_.x - 1.4 * param3,_loc9_.y + _loc8_[_loc5_] - 0.3 * param3);
            param1.lineTo(_loc9_.x + 1.4 * param3,_loc9_.y + _loc8_[_loc5_] - 0.3 * param3);
            param1.lineTo(_loc9_.x,_loc9_.y + _loc8_[_loc5_] + _loc7_);
            param1.lineTo(_loc9_.x - 1.4 * param3,_loc9_.y + _loc8_[_loc5_] - 0.3 * param3);
            param1.endFill();
         }
      }

      // Falling snow above the village and under its menus: plain circles moved every frame (shapes are
      // never redrawn, so the renderers only move them).
      private static function gjSnowStart(param1:MovieClip) : void
      {
         var _loc2_:DisplayObject = param1["mapHolder"] as DisplayObject;
         var _loc3_:int = 0;
         var _loc4_:Shape = null;
         var _loc5_:Number = NaN;
         if(_loc2_ == null || _loc2_.parent == null)
         {
            return;
         }
         if(gjSnow == null)
         {
            gjSnow = new Sprite();
            gjSnow.name = "gjSnow";
            gjSnow.mouseEnabled = false;
            gjSnow.mouseChildren = false;
            gjSnowFlakes = [];
            for(_loc3_ = 0; _loc3_ < 70; _loc3_++)
            {
               _loc5_ = 1 + Math.random() * 2.2;
               _loc4_ = new Shape();
               _loc4_.graphics.beginFill(0xFFFFFF,0.5 + _loc5_ * 0.15);
               _loc4_.graphics.drawCircle(0,0,_loc5_);
               _loc4_.graphics.endFill();
               _loc4_.x = Math.random() * 960;
               _loc4_.y = Math.random() * 565;
               gjSnow.addChild(_loc4_);
               gjSnowFlakes.push({"s":_loc4_,"vy":0.45 + _loc5_ * 0.4,"vx":(Math.random() - 0.5) * 0.4,"ph":Math.random() * 6.28});
            }
            gjSnow.addEventListener(Event.ENTER_FRAME,gjSnowFrame,false,0,true);
         }
         if(gjSnow.parent != _loc2_.parent || gjSnow.parent.getChildIndex(gjSnow) != _loc2_.parent.getChildIndex(_loc2_) + 1)
         {
            if(gjSnow.parent != null)
            {
               gjSnow.parent.removeChild(gjSnow);
            }
            _loc2_.parent.addChildAt(gjSnow,_loc2_.parent.getChildIndex(_loc2_) + 1);
         }
      }

      private static function gjSnowFrame(param1:Event) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Shape = null;
         if(gjSnow == null || !gjSnow.visible)
         {
            return;
         }
         for each(_loc2_ in gjSnowFlakes)
         {
            _loc3_ = _loc2_.s as Shape;
            _loc2_.ph += 0.03;
            _loc3_.y += _loc2_.vy;
            _loc3_.x += _loc2_.vx + Math.sin(_loc2_.ph) * 0.35;
            if(_loc3_.y > 571)
            {
               _loc3_.y = -6;
               _loc3_.x = Math.random() * 960;
            }
            if(_loc3_.x < -6)
            {
               _loc3_.x += 972;
            }
            else if(_loc3_.x > 966)
            {
               _loc3_.x -= 972;
            }
         }
      }

      // Local development (extraData.gj_season_scan): what the village map holds, for tuning the look.
      private static function gjThemeLogMap(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:Rectangle = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         for(_loc2_ = 0; _loc2_ < param1.numChildren; _loc2_++)
         {
            _loc3_ = param1.getChildAt(_loc2_);
            _loc4_ = _loc3_.getBounds(param1.stage);
            _loc5_ = [];
            if(_loc3_ is DisplayObjectContainer)
            {
               for(_loc6_ = 0; _loc6_ < (_loc3_ as DisplayObjectContainer).numChildren && _loc6_ < 12; _loc6_++)
               {
                  _loc5_.push((_loc3_ as DisplayObjectContainer).getChildAt(_loc6_).name);
               }
            }
            trace("[gj] themechild " + _loc2_ + " " + _loc3_.name + " " + getQualifiedClassName(_loc3_) + " at " + int(_loc4_.x) + "," + int(_loc4_.y) + " " + int(_loc4_.width) + "x" + int(_loc4_.height) + " [" + _loc5_.join(",") + "]");
         }
      }

      // GENJUTSU: the Profile's "+" buttons stop at each element's limit (RankData.*_LIMIT): 3.3 kept
      // adding points the server does not keep. A capped element's button is hidden, and a click on it
      // is stopped before MapMenu.incAP (a listener of a higher priority on the same button).
      private static const GJ_AP_LIMIT:Object = {"WIND":30,"FIRE":50,"LIGHTNING":60,"EARTH":40,"WATER":50};

      private static const GJ_AP_KEY:Object = {"WIND":"character_wind","FIRE":"character_fire","LIGHTNING":"character_lightning","EARTH":"character_earth","WATER":"character_water"};

      private static var gjApWired:Dictionary = new Dictionary(true);

      private static function gjApCapped(param1:String) : Boolean
      {
         var _loc2_:* = Main.getMainChar();
         return _loc2_ != null && GJ_AP_LIMIT[param1] != null && int(_loc2_.getData(GJ_AP_KEY[param1])) >= int(GJ_AP_LIMIT[param1]);
      }

      private static function gjApCap() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:DisplayObject = null;
         try
         {
            _loc1_ = Main.getMainMc() != null ? Main.getMainMc()["mapMenuMc"] as MovieClip : null;
            _loc2_ = _loc1_ != null ? _loc1_["profile"] as MovieClip : null;
            if(_loc2_ == null)
            {
               return;
            }
            for(_loc3_ in GJ_AP_LIMIT)
            {
               _loc4_ = _loc2_[_loc3_] as DisplayObject;
               if(_loc4_ != null)
               {
                  if(gjApWired[_loc4_] == null)
                  {
                     _loc4_.addEventListener(MouseEvent.CLICK,gjApGuard,false,1000);
                     gjApWired[_loc4_] = true;
                  }
                  if(_loc4_.visible && gjApCapped(_loc3_))
                  {
                     _loc4_.visible = false;
                  }
                  gjApMaxTag(_loc2_,_loc3_,_loc4_,gjApCapped(_loc3_));
               }
            }
         }
         catch(e:Error)
         {
         }
      }

      // Players asked why an element stops at 30: each element has its own limit (3.3's RankData), so a
      // capped element shows "MAX" in the place of its "+" with the limits in its tooltip.
      private static const GJ_AP_NAME:Object = {"WIND":"Wind","FIRE":"Fire","LIGHTNING":"Lightning","EARTH":"Earth","WATER":"Water"};

      private static var gjApMaxTags:Object = {};

      private static function gjApMaxTag(param1:MovieClip, param2:String, param3:DisplayObject, param4:Boolean) : void
      {
         var _loc5_:MovieClip = gjApMaxTags[param2] as MovieClip;
         var _loc6_:TextField = null;
         var _loc7_:Rectangle = null;
         if(!param4)
         {
            if(_loc5_ != null)
            {
               _loc5_.visible = false;
            }
            return;
         }
         if(_loc5_ == null || _loc5_.parent != param1)
         {
            _loc5_ = new MovieClip();
            _loc5_.name = "gjApMax" + param2;
            _loc5_.mouseChildren = false;
            _loc6_ = new TextField();
            _loc6_.defaultTextFormat = new TextFormat("Verdana",9,16765514,true);
            _loc6_.selectable = false;
            _loc6_.mouseEnabled = false;
            _loc6_.autoSize = "left";
            _loc6_.text = "MAX";
            _loc6_.filters = [new GlowFilter(2759174,1,3,3,8)];
            _loc5_.addChild(_loc6_);
            _loc5_.graphics.beginFill(0,0);
            _loc5_.graphics.drawRect(0,0,_loc6_.width,_loc6_.height);
            _loc5_.graphics.endFill();
            param1.addChild(_loc5_);
            gjApMaxTags[param2] = _loc5_;
            Main.showDynamicTooltip(_loc5_,"<font size=\'14\'>" + String(GJ_AP_NAME[param2]) + " is at its limit of " + int(GJ_AP_LIMIT[param2]) + " points.\nEach element has its own limit: Wind 30, Earth 40, Fire 50, Water 50, Lightning 60.\nSpend your other points on the other elements.</font>");
         }
         _loc7_ = param3.getBounds(param1);
         _loc5_.x = Math.round(_loc7_.x + (_loc7_.width - _loc5_.width) / 2);
         _loc5_.y = Math.round(_loc7_.y + (_loc7_.height - _loc5_.height) / 2);
         _loc5_.visible = param1.visible;
      }

      private static function gjApGuard(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = param1.currentTarget as DisplayObject;
         if(_loc2_ != null && gjApCapped(_loc2_.name))
         {
            param1.stopImmediatePropagation();
            _loc2_.visible = false;
         }
      }

      // 3.3's Profile > Photo button sends a picture of the card (MapMenu.previewPic draws it with
      // BitmapData.draw after putting the loading screen up): without draw the loading screen stayed
      // for good. The server keeps no picture, so the button goes on those renderers.
      private static function gjPhotoGuard() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:DisplayObject = null;
         if(gjDrawState != 3)
         {
            return;
         }
         try
         {
            _loc1_ = Main.getMainMc() != null ? Main.getMainMc()["mapMenuMc"] as MovieClip : null;
            _loc2_ = _loc1_ != null ? _loc1_["btnphoto2"] as DisplayObject : null;
            if(_loc2_ != null && _loc2_.visible)
            {
               _loc2_.visible = false;
            }
         }
         catch(e:Error)
         {
         }
      }

      // Main.validateAmfResponse (hook): the Free Token part of a reply's balances.
      public static function gjFreeReply(param1:Object) : void
      {
         var _loc2_:Object = null;
         try
         {
            _loc2_ = param1 != null ? param1.update_inventory : null;
            if(_loc2_ == null || _loc2_.free_token === undefined)
            {
               // a purchase without update_inventory (the shops): the server sends the Free Tokens alone
               _loc2_ = param1 != null ? param1.free_token_now : null;
            }
            if(_loc2_ == null || _loc2_.free_token === undefined || Central.main.extraData == null)
            {
               return;
            }
            Central.main.extraData.free_token = _loc2_.free_token;
            Central.main.extraData.free_token_left = _loc2_.free_token_left;
            Central.main.extraData.free_token_date = _loc2_.free_token_date;
            Central.main.extraData.free_token_ending = _loc2_.free_token_ending;
         }
         catch(e:Error)
         {
         }
      }

      private static function gjHudFreeApply() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Object = null;
         var _loc3_:TextField = null;
         var _loc4_:TextField = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:int = 0;
         try
         {
            _loc1_ = Main.getMainMc() != null ? Main.getMainMc()["mapMenuMc"] as MovieClip : null;
            _loc2_ = Central.main.extraData;
            if(_loc1_ == null || _loc2_ == null || _loc2_.free_token === undefined || Central.main.isNewChar)
            {
               if(gjFreeBar != null)
               {
                  gjFreeBar.visible = false;
               }
               return;
            }
            _loc3_ = _loc1_["tokenTxt"] as TextField;
            if(_loc3_ == null)
            {
               return;
            }
            _loc6_ = int(Account.getAccountBalance());
            _loc5_ = Math.max(0,Math.min(int(_loc2_.free_token),_loc6_));   // a step the client counted itself came off the total first
            _loc7_ = String(_loc6_ - _loc5_);
            if(_loc3_.text != _loc7_)
            {
               _loc3_.text = _loc7_;
               if(_loc1_["TokenTooltip"] != null)
               {
                  Main.showDynamicTooltip(_loc1_["TokenTooltip"],"<font size=\'16\'>Tokens: " + _loc7_ + (_loc5_ > 0 ? "\nIn the shops your Free Tokens are used first." : "") + "</font>");
               }
            }
            _loc9_ = gjHudFreeShift(_loc1_);
            // (built again only when the badge needs clearly more or less room: its bar swells a little under the pointer)
            if(gjFreeBar == null || gjFreeBar.parent != _loc1_ || _loc9_ > gjFreeShift || _loc9_ < gjFreeShift - 4)
            {
               if(gjFreeBar != null && gjFreeBar.parent != null)
               {
                  gjFreeBar.parent.removeChild(gjFreeBar);
               }
               gjFreeShift = _loc9_;
               gjFreeBar = gjHudFreeBuild(_loc1_,_loc9_);
               gjFreeTip = "";
               if(gjFreeBar == null)
               {
                  return;
               }
            }
            gjFreeBar.visible = !gjMapMenuOver(gjFreeBar);
            _loc4_ = gjFreeBar.getChildByName("label") as TextField;
            if(_loc4_ != null && _loc4_.text != String(_loc5_))
            {
               _loc4_.text = String(_loc5_);
            }
            _loc8_ = "<font size=\'16\'>Free Tokens: " + _loc5_ + "</font><font size=\'13\'>\nA gift balance for the game\'s shops: gear, jutsu, pets, styles and packages. Used before tokens."
               + (_loc5_ > 0 && _loc2_.free_token_date ? "\n<font color=\'#FF6666\'>" + (int(_loc2_.free_token_ending) < _loc5_ ? int(_loc2_.free_token_ending) + " of them end" : "They end") + " on " + _loc2_.free_token_date + " (game time). What is left then is gone.</font>" : "")
               + "\nNot for the Market, clans, crews, exchanges or games of chance.</font>";
            if(_loc8_ != gjFreeTip)
            {
               gjFreeTip = _loc8_;
               // (the tap's words first: they must be there even if the tooltip could not be set)
               // (no empty lines: the box shows six lines, a seventh is cut off)
               gjFreeNote = "Free Tokens: " + _loc5_ + "\nA gift balance for the game\'s shops: gear, jutsu, pets, styles and packages. They are used before tokens."
                  + (_loc5_ > 0 && _loc2_.free_token_date ? "\n" + (int(_loc2_.free_token_ending) < _loc5_ ? int(_loc2_.free_token_ending) + " of them end" : "They end") + " on " + _loc2_.free_token_date + " (game time)." : "")
                  + "\nNot for the Market, clans, crews, exchanges or games of chance.";
               Main.showDynamicTooltip(gjFreeBar.getChildByName("tip"),_loc8_);
            }
         }
         catch(e:Error)
         {
         }
      }

      // A building menu of the village map (3.3's Shop, Arena, Academy... choosers) under the bar: the
      // map lies under the HUD, and the Shop menu's close button sits where the bar is (3.3 left that
      // row empty). The bar steps aside while such a menu is open there.
      private static function gjMapMenuOver(param1:DisplayObject) : Boolean
      {
         var _loc2_:DisplayObjectContainer = null;
         var _loc3_:DisplayObjectContainer = null;
         var _loc4_:Rectangle = null;
         var _loc5_:int = 0;
         try
         {
            _loc2_ = Main.getMainMc() != null ? Main.getMainMc()["mapMc"] as DisplayObjectContainer : null;
            if(_loc2_ == null || _loc2_.stage == null || param1.stage == null)
            {
               return false;
            }
            _loc4_ = param1.getBounds(param1.stage);
            for(_loc5_ = 0; _loc5_ < _loc2_.numChildren; _loc5_++)
            {
               _loc3_ = _loc2_.getChildAt(_loc5_) as DisplayObjectContainer;
               if(_loc3_ != null && _loc3_.visible && _loc3_.getChildByName("closeBtn") != null && _loc3_.getBounds(_loc2_.stage).intersects(_loc4_))
               {
                  return true;
               }
            }
         }
         catch(e:Error)
         {
         }
         return false;
      }

      private static function gjHudFreeClick(param1:MouseEvent) : void
      {
         if(gjFreeNote != "")
         {
            Main.getMainMc()["confirmationMc"].showOk(gjFreeNote,gjDealsNothing,false);
         }
      }

      // How far the bar's left end moves to the right: a young ninja's rank bar (lvStatusBar) ends
      // with the next rank's badge right under the G coin, where the Free Token coin would sit.
      private static function gjHudFreeShift(param1:MovieClip) : int
      {
         var _loc2_:MovieClip = null;
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObject = null;
         var _loc5_:TextField = null;
         var _loc6_:TextField = null;
         try
         {
            _loc2_ = param1["lvStatusBar"] as MovieClip;
            _loc4_ = param1["MCoin_Icon"] as DisplayObject;
            _loc5_ = param1["goldTxt"] as TextField;
            _loc6_ = param1["MtokenTxt"] as TextField;
            if(_loc2_ == null || !_loc2_.visible || _loc4_ == null || _loc5_ == null || _loc6_ == null || _loc2_["bar"] == null)
            {
               return 0;
            }
            _loc3_ = _loc2_["bar"]["icon"] as DisplayObject;
            if(_loc3_ == null)
            {
               return 0;
            }
            // (the coin's picture starts 3 px before its own x)
            return Math.max(0,Math.min(44,Math.ceil(_loc3_.getBounds(param1).right + 3 - (_loc4_.x + _loc5_.x - _loc6_.x - 3))));
         }
         catch(e:Error)
         {
         }
         return 0;
      }

      // The bar: a plate drawn like the M bar's one row under the gold bar, the Free Token coin
      // and the number. The coin is the game's own token coin with
      // our face (gj/icons/free_token.swf, made by tools/assets/free_token_coin.py), placed under
      // the G coin exactly as the M coin sits under the T coin: the size and the animation of the
      // coins beside it. param2 moves the bar's left end to the right (the plate gets shorter).
      private static function gjHudFreeBuild(param1:MovieClip, param2:Number) : Sprite
      {
         var _loc2_:TextField = param1["goldTxt"] as TextField;
         var _loc3_:TextField = param1["MtokenTxt"] as TextField;
         var _loc4_:DisplayObject = param1["MCoin_bg"] as DisplayObject;
         var _loc5_:DisplayObject = param1["MCoin_Icon"] as DisplayObject;
         var _loc6_:DisplayObject = param1["convertBtn"] as DisplayObject;
         var _loc7_:Sprite = null;
         var _loc8_:Rectangle = null;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:BitmapData = null;
         var _loc13_:Matrix = null;
         var _loc14_:int = 0;
         var _loc15_:Number = NaN;
         var _loc16_:Array = null;
         var _loc17_:Bitmap = null;
         var _loc18_:BitmapData = null;
         var _loc19_:TextField = null;
         var _loc20_:Loader = null;
         var _loc21_:Sprite = null;
         var _loc22_:Number = NaN;
         var _loc23_:Shape = null;
         if(_loc2_ == null || _loc3_ == null || _loc4_ == null || _loc5_ == null)
         {
            return null;
         }
         _loc7_ = new Sprite();
         _loc7_.name = "gjFreeBar";
         _loc8_ = _loc4_.getBounds(param1);
         _loc10_ = _loc2_.x - _loc3_.x;                       // from the M bar's column to the gold bar's
         _loc9_ = _loc8_.x + _loc10_ + param2;                // the plate's left edge
         _loc11_ = (_loc6_ != null ? _loc6_.getBounds(param1).right : _loc8_.right + _loc10_) - _loc9_;
         _loc11_ = Math.max(56,Math.min(_loc8_.width,_loc11_));
         // The plate, drawn as the M bar's plate is: its bands from top to bottom, each a share of
         // the height [from, to, colour], the wide one a gradient. Drawn, not copied from the M bar:
         // BitmapData.draw stops the whole timer on Ruffle's WebGL and canvas renderers (phones),
         // and no bar showed there at all.
         _loc23_ = new Shape();
         _loc16_ = [[0,0.07,2497538],[0.07,0.14,11028747],[0.14,0.2,1773826],[0.8,0.87,0],[0.87,0.94,5582343],[0.94,1,2496770]];
         for(_loc14_ = 0; _loc14_ < _loc16_.length; _loc14_++)
         {
            _loc23_.graphics.beginFill(uint(_loc16_[_loc14_][2]));
            _loc23_.graphics.drawRect(0,_loc8_.height * _loc16_[_loc14_][0],_loc11_,_loc8_.height * (_loc16_[_loc14_][1] - _loc16_[_loc14_][0]) + 0.3);
            _loc23_.graphics.endFill();
         }
         _loc13_ = new Matrix();
         _loc13_.createGradientBox(_loc11_,_loc8_.height * 0.6,Math.PI / 2,0,_loc8_.height * 0.2);
         _loc23_.graphics.beginGradientFill("linear",[10910299,11107679,12557960,14865611],[1,1,1,1],[0,115,191,255],_loc13_);
         _loc23_.graphics.drawRect(0,_loc8_.height * 0.2,_loc11_,_loc8_.height * 0.6);
         _loc23_.graphics.endFill();
         _loc23_.x = _loc9_;
         _loc23_.y = _loc8_.y;
         _loc7_.addChild(_loc23_);
         _loc19_ = new TextField();
         _loc19_.name = "label";
         _loc19_.embedFonts = _loc3_.embedFonts;
         _loc19_.antiAliasType = _loc3_.antiAliasType;
         _loc19_.defaultTextFormat = _loc3_.getTextFormat();
         _loc19_.filters = _loc3_.filters;
         _loc19_.selectable = false;
         _loc19_.mouseEnabled = false;
         _loc19_.textColor = 8388528;                         // 0x7FFFB0
         _loc19_.x = _loc3_.x + _loc10_ + param2;
         _loc19_.y = _loc3_.y;
         _loc19_.scaleX = _loc3_.scaleX;
         _loc19_.scaleY = _loc3_.scaleY;
         _loc19_.height = _loc3_.height;
         _loc19_.width = Math.max(30,_loc9_ + _loc11_ - _loc19_.x - 6);
         _loc19_.text = "0";
         _loc7_.addChild(_loc19_);
         // menu.swf places the T coin at 768.35, 6.15 (scale 0.571) and the G coin at 615.05, 6.9
         // (0.601): the same step from the M coin gives the coin under the G coin
         _loc20_ = new Loader();
         _loc20_.name = "icon";
         _loc20_.mouseEnabled = false;
         _loc20_.mouseChildren = false;
         _loc22_ = _loc5_.scaleX * 0.601 / 0.571;
         _loc20_.scaleX = _loc22_;
         _loc20_.scaleY = _loc22_;
         _loc20_.x = _loc5_.x - 153.3 + param2;
         _loc20_.y = _loc5_.y + 0.75;
         _loc20_.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(param1:Event):void
         {
         });
         _loc20_.load(new URLRequest(gjAsset("gj/icons/free_token.swf")));
         _loc7_.addChild(_loc20_);
         // what the tooltip listens on: a MovieClip, because the game's tooltip takes nothing else
         // (it keeps its words on the clip itself; a Sprite was refused and no tooltip or tap worked)
         _loc21_ = new MovieClip();
         _loc21_.name = "tip";
         _loc21_.graphics.beginFill(0,0);
         _loc21_.graphics.drawRect(_loc20_.x - 3,_loc20_.y - 3,_loc9_ + _loc11_ - _loc20_.x + 3,62 * _loc22_);
         _loc21_.graphics.endFill();
         _loc21_.buttonMode = true;
         _loc21_.addEventListener(MouseEvent.CLICK,gjHudFreeClick);
         _loc7_.addChild(_loc21_);
         param1.addChild(_loc7_);
         return _loc7_;
      }

      // Achievement.validateResponse: the server granted an achievement (its popup shows next).
      public static function gjSndAchievement(param1:Object) : void
      {
         try
         {
            if(param1 != null && param1.achievement_id != null)
            {
               gjPlay("achievement",1500);
            }
         }
         catch(e:Error)
         {
         }
      }

      // Ninja Sage battle effects (BattleProcessor.gjNs*): their words over the characters when a hit
      // lands (Battle.processDamage), when an action starts (Battle.callBattleAction) and at the start
      // of a turn (CharacterBattle.nextRound). In network battles the server ran them; the changes
      // ([characterId, word, hp, cp, op]) are mirrored on this client's characters.
      public static function gjNsShow(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:* = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         if(param1 == null || param1.gjNs == null)
         {
            return;
         }
         for each(_loc2_ in param1.gjNs)
         {
            try
            {
               _loc3_ = Battle.getCharacterById(int(_loc2_[0]));
               if(_loc3_ == null)
               {
                  continue;
               }
               if(String(_loc2_[1]) != "")
               {
                  _loc3_.showOverheadNumber(Timeline.WORD,String(_loc2_[1]));
               }
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  if(int(_loc2_[2]) != 0)
                  {
                     _loc3_.updateHP(int(_loc2_[2]));
                  }
                  if(int(_loc2_[3]) != 0)
                  {
                     _loc3_.updateCP(int(_loc2_[3]));
                  }
                  _loc4_ = String(_loc2_[4]);
                  if(_loc4_ == "p")
                  {
                     _loc3_.clearAllDebuff();
                  }
                  else if(_loc4_ == "x")
                  {
                     _loc3_.clearBuff();
                  }
                  else if(_loc4_.charAt(0) == "m")
                  {
                     _loc5_ = _loc4_.split("|");
                     _loc3_.hpBonus += int(_loc5_[1]);
                     _loc3_.cpBonus += int(_loc5_[2]);
                  }
                  else if(_loc4_.charAt(0) == "+")
                  {
                     _loc5_ = _loc4_.substr(1).split("|");
                     _loc6_ = {
                        "type":_loc5_[1],
                        "duration":int(_loc5_[2]),
                        "amount":Number(_loc5_[3])
                     };
                     if(_loc5_[0] == "b")
                     {
                        _loc3_.setBattleBuff(_loc6_);
                     }
                     else
                     {
                        _loc3_.setBattleDebuff(_loc6_);
                     }
                  }
               }
               _loc3_.updateBattleFrame();
            }
            catch(e:Error)
            {
            }
         }
         param1.gjNs = null;
      }

      // An action starts: its Ninja Sage words (effects on the user) and the turns Ninja Sage
      // effects take ("Frozen (2)").
      // the 3.3 Copy Jutsu name while a Ninja Sage counter borrows its turn change (gjNsAction)
      private static var gjCopyName:String = null;
      
      public static function gjNsAction(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:* = null;
         if(param1 != null)
         {
            gjTurnCount(param1);
         }
         if(param1 == null || param1.battleAction == null)
         {
            return;
         }
         _loc2_ = param1.battleAction;
         try
         {
            if(_loc2_.action != null && String(_loc2_.action).indexOf("ns_") == 0)
            {
               _loc3_ = Battle.getAttacker();
               if(_loc3_ != null)
               {
                  _loc3_.showOverheadNumber(Timeline.WORD,String(_loc2_.n || String(_loc2_.action).substr(3)) + " (" + Math.max(0,int(_loc2_.duration) - 1) + ")");
               }
            }
            // Dodge (Kawarimi, BattleProcessor.setCharacterCommand): attacks miss until the next turn
            if(_loc2_.action == "dodge" && Battle.getAttacker() != null)
            {
               _loc3_ = Battle.getAttacker();
               if(_loc2_.gjDodgeRest == true)
               {
                  _loc3_.showOverheadNumber(Timeline.WORD,"Kawarimi: rest");
               }
               else
               {
                  _loc3_.showOverheadNumber(Timeline.WORD,"Kawarimi");
                  gjDodgeTurn[_loc3_.getCharacterId()] = true;
               }
            }
            // a jutsu Ninja Sage casts by itself after an attack (Overload Cannon, Hellbound Strike)
            if(_loc2_.gjNsName != null && Battle.getAttacker() != null)
            {
               Battle.getAttacker().showOverheadNumber(Timeline.WORD,String(_loc2_.gjNsName));
            }
            // a Ninja Sage counter follows: the client turns to the target as for 3.3's Copy Jutsu,
            // whose name it shows; it shows the counter's name instead
            if(_loc2_.gjNsCounter != null && _loc2_.copyJutsu == true)
            {
               if(gjCopyName == null)
               {
                  gjCopyName = String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1023"].name);
               }
               Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1023"].name = "Demonic Strike";
            }
            else if(gjCopyName != null)
            {
               Central.main.BLOODLINE_SKILL_DATA["bloodline_skill1023"].name = gjCopyName;
               gjCopyName = null;
            }
         }
         catch(e:Error)
         {
         }
         gjNsShow(_loc2_);
      }

      // Dodge (Kawarimi): characters that dodged in their last turn / that cannot dodge in this turn
      private static var gjDodgeTurn:Object = {};

      private static var gjDodgeRestTurn:Object = {};

      // A battle starts (Battle.initBattle).
      public static function gjBattleInit() : void
      {
         gjDodgeTurn = {};
         gjDodgeRestTurn = {};
         gjEncyPracticeInit();
         if(gjTurnLimit > 0)
         {
            gjTurnHintShow();
         }
      }

      // The Dodge button (Battle.onDodge): not in the turn right after a dodge.
      public static function gjDodgeBlocked() : Boolean
      {
         var _loc1_:* = null;
         try
         {
            _loc1_ = Battle.getAttacker();
            if(_loc1_ != null && gjDodgeRestTurn[_loc1_.getCharacterId()] == true)
            {
               Main.showInfo("Kawarimi needs a turn to recover. You can dodge again next turn.");
               return true;
            }
         }
         catch(e:Error)
         {
         }
         return false;
      }

      // A turn starts: Ninja Sage every-turn HP/CP (burn, poison, regeneration...) with their names.
      public static function gjNsRound(param1:*, param2:Object) : void
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         if(!gjEncyPracticeDone)
         {
            gjEncyPracticeApply();   // an Encyclopedia practice battle's difficulty
         }
         if(param1 != null)
         {
            try
            {
               gjDodgeRestTurn[param1.getCharacterId()] = gjDodgeTurn[param1.getCharacterId()] == true;
               gjDodgeTurn[param1.getCharacterId()] = false;
            }
            catch(e:Error)
            {
            }
         }
         if(param1 == null || param2 == null || param2.restore == null || param2.restore.arr == null)
         {
            return;
         }
         for each(_loc3_ in param2.restore.arr)
         {
            try
            {
               if(_loc3_ == null || String(_loc3_.type).indexOf("ns_") != 0)
               {
                  continue;
               }
               if(Battle.type == Battle.TYPE_NETWORK && (int(_loc3_.mhp) != 0 || int(_loc3_.mcp) != 0))
               {
                  param1.hpBonus += int(_loc3_.mhp);
                  param1.cpBonus += int(_loc3_.mcp);
                  param1.updateHP(0);
                  param1.updateCP(0);
               }
               if(int(_loc3_.hp) == 0 && int(_loc3_.cp) == 0)
               {
                  continue;
               }
               _loc4_ = _loc3_.n != null ? String(_loc3_.n) : String(_loc3_.type).substr(3);
               if(int(_loc3_.hp) != 0)
               {
                  param1.showOverheadNumber(Timeline.WORD,(_loc4_ != "" ? _loc4_ + " " : "") + (int(_loc3_.hp) > 0 ? "+" : "") + int(_loc3_.hp) + " HP");
               }
               if(int(_loc3_.cp) != 0)
               {
                  param1.showOverheadNumber(Timeline.WORD,(_loc4_ != "" ? _loc4_ + " " : "") + (int(_loc3_.cp) > 0 ? "+" : "") + int(_loc3_.cp) + " CP");
               }
               if(Battle.type == Battle.TYPE_NETWORK)
               {
                  if(int(_loc3_.hp) != 0)
                  {
                     param1.updateHP(int(_loc3_.hp));
                  }
                  if(int(_loc3_.cp) != 0)
                  {
                     param1.updateCP(int(_loc3_.cp));
                  }
               }
            }
            catch(e:Error)
            {
            }
         }
      }

      // A close attack (melee position and a target point): the ninja dashes over; a few steps.
      public static function gjActionSteps(param1:Object, param2:Object) : void
      {
         var _loc3_:String = null;
         try
         {
            _loc3_ = param1 != null && param1.posType != null ? String(param1.posType) : "";
         }
         catch(e:Error)
         {
            return;
         }
         if(param2 == null || _loc3_.indexOf("melee") != 0)
         {
            return;
         }
         gjPlay("step",60);
         setTimeout(gjPlay,110,"step",60);
         setTimeout(gjPlay,220,"step",60);
      }

      // Footsteps while the player's ninja runs over a mission map to an enemy or a spot that was
      // clicked (Character.walkTo): a step every 270 ms while it moves; it stops when the ninja stands,
      // reaches an enemy or leaves the stage.
      private static var gjWalkTimer:Timer = null;

      private static var gjWalkMc:DisplayObject = null;

      private static var gjWalkLast:Point = null;

      public static function gjWalkSteps(param1:Object) : void
      {
         try
         {
            if(param1 != Main.getMainChar())
            {
               return;
            }
            // its charMc, not getSwf(): getSwf() puts the ninja back to scale 1 at 0,0
            gjWalkMc = param1.charMc as DisplayObject;
         }
         catch(e:Error)
         {
            return;
         }
         if(gjWalkMc == null)
         {
            return;
         }
         gjWalkLast = null;
         if(gjWalkTimer == null)
         {
            gjWalkTimer = new Timer(270);
            gjWalkTimer.addEventListener(TimerEvent.TIMER,gjWalkTick);
         }
         if(!gjWalkTimer.running)
         {
            gjPlay("step",60);
            gjWalkTimer.start();
         }
      }

      private static function gjWalkTick(param1:TimerEvent) : void
      {
         var _loc2_:Point = gjWalkMc != null && gjWalkMc.stage != null ? gjWalkMc.localToGlobal(new Point(0,0)) : null;
         if(_loc2_ == null || gjWalkLast != null && Math.abs(_loc2_.x - gjWalkLast.x) + Math.abs(_loc2_.y - gjWalkLast.y) < 0.5)
         {
            gjWalkTimer.stop();
            return;
         }
         gjWalkLast = _loc2_;
         gjPlay("step",60);
      }

      // GENJUTSU: network_library cannot see ninjasaga.Enemy; a solo Cooperative Hunting battle
      // asks here whether the boss SWF is in before it reports "loaded".
      public static function gjHasEnemySwf(param1:String) : Boolean
      {
         return Enemy.hasEnemySwf(param1);
      }
      
      // GENJUTSU: in-game chat (Global / Clan / Friends private messages), opened from the Chat
      // button. Messages travel on Main.socket's chat connection (pvp-server src/chat.js).
      private static var gjChatWin:Sprite = null;

      private static var gjChatBody:TextField = null;

      private static var gjChatInput:TextField = null;

      private static var gjChatHead:TextField = null;

      private static var gjChatTabs:Object = {};

      private static var gjChatBadge:Sprite = null;

      private static var gjChatTab:String = "global";

      private static var gjChatWith:int = 0;

      private static var gjChatOpen:Boolean = false;

      private static var gjChatMe:Object = null;

      private static var gjChatOnline:int = 0;

      private static var gjChatLog:Object = {};

      private static var gjChatUnread:Object = {};

      private static var gjChatLoaded:Object = {};

      private static var gjChatFriendList:Array = null;

      private static var gjChatNames:Object = {};

      private static var gjChatRetryAt:int = 0;

      private static var gjChatMaxLength:int = 150;

      private static const GJ_CHAT_W:Number = 476;

      private static const GJ_CHAT_H:Number = 318;

      public static function gjChatToggle() : void
      {
         gjChatOpen = !gjChatOpen;
         if(gjChatOpen)
         {
            gjChatBuild();
            gjChatShowTab(gjChatTab);
         }
         gjChatPlace();
      }

      // GENJUTSU: the chat line of a network battle (Arena, Cooperative Hunting) began on the logo
      // in the corner: it stands a little to the right.
      private static var gjBattleChatMc:Object = null;

      private static function gjBattleChatPlace() : void
      {
         var _loc1_:MovieClip = Main.mapMenu as MovieClip;
         var _loc2_:MovieClip = _loc1_ != null ? _loc1_["chatInputMc"] as MovieClip : null;
         if(_loc2_ != null && gjBattleChatMc != _loc2_)
         {
            gjBattleChatMc = _loc2_;
            _loc2_.x += 16;
         }
      }

      // Connection: open while playing (retry every 15 s), the window only on the map.
      private static function gjChatTick() : void
      {
         var _loc1_:Object = Main.extraData != null ? Main.extraData.gj_chat : null;
         if(_loc1_ != null && Main.socket != null && Main.getMainChar() != null && getTimer() > gjChatRetryAt)
         {
            gjChatRetryAt = getTimer() + 15000;
            try
            {
               gjChatMaxLength = int(_loc1_.maxLength) > 0 ? int(_loc1_.maxLength) : 150;
               Main.socket.gjChatConnect(String(_loc1_.ip),int(_loc1_.port));
            }
            catch(e:Error)
            {
            }
         }
         gjChatPlace();
      }

      // The village itself: the "map" label, no mission running (a mission's own map is a "map" too).
      private static function gjOnVillage() : Boolean
      {
         return Main.checkGameStatus() == Timeline.MAP && Mission.curMissionID == null;
      }

      private static function gjChatPlace() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:Boolean = gjChatOpen && gjOnVillage();
         if(gjChatWin != null)
         {
            if(_loc2_ && _loc1_ != null)
            {
               if(gjChatWin.parent != _loc1_)
               {
                  _loc1_.addChild(gjChatWin);
               }
               gjChatWin.x = 10;
               gjChatWin.y = gjMenuTop() - 8 - GJ_CHAT_H;
               gjChatWin.visible = true;
            }
            else
            {
               if(gjChatWin.visible)
               {
                  // a hidden chat input kept the keyboard: let go of it, then close the window for good
                  try
                  {
                     if(gjChatWin.stage != null && gjChatWin.stage.focus != null && gjChatWin.contains(gjChatWin.stage.focus))
                     {
                        gjChatWin.stage.focus = null;
                     }
                  }
                  catch(e:Error)
                  {
                  }
                  if(!gjOnVillage() && Main.checkGameStatus() != Timeline.PANEL)
                  {
                     gjChatOpen = false;
                  }
               }
               gjChatWin.visible = false;
            }
         }
         gjChatShowBadge();
      }

      private static function gjChatLabel(param1:String, param2:int, param3:uint, param4:Boolean = false) : TextField
      {
         var _loc5_:TextField = new TextField();
         var _loc6_:TextFormat = new TextFormat("Verdana",param2,param3,param4);
         _loc5_.defaultTextFormat = _loc6_;
         _loc5_.selectable = false;
         _loc5_.mouseEnabled = false;
         _loc5_.autoSize = "left";
         _loc5_.text = param1;
         return _loc5_;
      }

      private static function gjChatButton(param1:String, param2:Number, param3:Number, param4:Function, param5:uint = 15769662) : Sprite
      {
         var _loc6_:Sprite = new Sprite();
         var _loc7_:TextField = gjChatLabel(param1,13,param5 == 15769662 ? 3809299 : 16777215,true);
         _loc6_.graphics.lineStyle(1.5,2759716,1);
         _loc6_.graphics.beginFill(param5,1);
         _loc6_.graphics.drawRoundRect(0,0,param2,param3,10,10);
         _loc6_.graphics.endFill();
         _loc7_.x = (param2 - _loc7_.width) / 2;
         _loc7_.y = (param3 - _loc7_.height) / 2;
         _loc6_.addChild(_loc7_);
         _loc6_.buttonMode = true;
         _loc6_.mouseChildren = false;
         _loc6_.addEventListener(MouseEvent.CLICK,param4);
         return _loc6_;
      }

      private static function gjChatBuild() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Array = ["global","clan","friends"];
         var _loc3_:Array = ["Global","Clan","Friends"];
         var _loc4_:int = 0;
         var _loc5_:Sprite = null;
         var _loc6_:Loader = null;
         if(gjChatWin != null)
         {
            return;
         }
         gjChatWin = new Sprite();
         _loc1_ = gjChatWin;
         // frame: dark rim, warm brown body, darker text area (the game's scroll colours)
         _loc1_.graphics.lineStyle(3,1971468,1);
         _loc1_.graphics.beginFill(7029814,0.96);
         _loc1_.graphics.drawRoundRect(0,0,GJ_CHAT_W,GJ_CHAT_H,16,16);
         _loc1_.graphics.endFill();
         _loc1_.graphics.lineStyle(1,11834960,0.8);
         _loc1_.graphics.drawRoundRect(4,4,GJ_CHAT_W - 8,GJ_CHAT_H - 8,12,12);
         _loc1_.graphics.lineStyle(0,0,0);
         _loc1_.graphics.beginFill(4073752,1);
         _loc1_.graphics.drawRoundRect(10,40,GJ_CHAT_W - 20,GJ_CHAT_H - 86,10,10);
         _loc1_.graphics.endFill();
         for(_loc4_ = 0; _loc4_ < _loc2_.length; _loc4_++)
         {
            _loc5_ = gjChatTabButton(_loc2_[_loc4_],_loc3_[_loc4_]);
            _loc5_.x = 12 + _loc4_ * 92;
            _loc5_.y = 9;
            _loc1_.addChild(_loc5_);
            gjChatTabs[_loc2_[_loc4_]] = _loc5_;
         }
         gjChatHead = gjChatLabel("",11,14402464);
         gjChatHead.x = 292;
         gjChatHead.y = 13;
         _loc1_.addChild(gjChatHead);
         _loc5_ = new Sprite();
         _loc6_ = new Loader();
         _loc6_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            if(_loc6_.content is Bitmap)
            {
               Bitmap(_loc6_.content).smoothing = true;
            }
            _loc6_.width = 26;
            _loc6_.height = 26;
         });
         _loc6_.load(new URLRequest(gjAsset("gj/icons/close.png")));
         _loc5_.addChild(_loc6_);
         _loc5_.x = GJ_CHAT_W - 34;
         _loc5_.y = 7;
         _loc5_.buttonMode = true;
         _loc5_.mouseChildren = false;
         _loc5_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            gjChatToggle();
         });
         _loc1_.addChild(_loc5_);
         gjChatBody = new TextField();
         gjChatBody.defaultTextFormat = new TextFormat("Verdana",13,16774368);
         gjChatBody.multiline = true;
         gjChatBody.wordWrap = true;
         gjChatBody.selectable = false;
         gjChatBody.mouseWheelEnabled = true;
         gjChatBody.x = 16;
         gjChatBody.y = 44;
         gjChatBody.width = GJ_CHAT_W - 32;
         gjChatBody.height = GJ_CHAT_H - 94;
         gjChatBody.addEventListener(TextEvent.LINK,gjChatOnLink);
         _loc1_.addChild(gjChatBody);
         _loc5_ = new Sprite();
         _loc5_.graphics.lineStyle(1.5,2759716,1);
         _loc5_.graphics.beginFill(16774372,1);
         _loc5_.graphics.drawRoundRect(0,0,GJ_CHAT_W - 116,30,10,10);
         _loc5_.graphics.endFill();
         _loc5_.x = 10;
         _loc5_.y = GJ_CHAT_H - 40;
         _loc1_.addChild(_loc5_);
         gjChatInput = new TextField();
         gjChatInput.type = TextFieldType.INPUT;
         gjChatInput.defaultTextFormat = new TextFormat("Verdana",13,3155480);
         gjChatInput.maxChars = gjChatMaxLength;
         gjChatInput.x = 16;
         gjChatInput.y = GJ_CHAT_H - 35;
         gjChatInput.width = GJ_CHAT_W - 128;
         gjChatInput.height = 22;
         gjChatInput.addEventListener(KeyboardEvent.KEY_DOWN,function(param1:KeyboardEvent):void
         {
            param1.stopPropagation();
            if(param1.keyCode == Keyboard.ENTER)
            {
               gjChatSendInput();
            }
         });
         _loc1_.addChild(gjChatInput);
         _loc5_ = gjChatButton("Send",88,30,function(param1:MouseEvent):void
         {
            gjChatSendInput();
         });
         _loc5_.x = GJ_CHAT_W - 98;
         _loc5_.y = GJ_CHAT_H - 40;
         _loc1_.addChild(_loc5_);
      }

      private static function gjChatTabButton(param1:String, param2:String) : Sprite
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:TextField = gjChatLabel(param2,13,16774368,true);
         _loc4_.name = "label";
         _loc3_.name = param1;
         _loc3_.addChild(_loc4_);
         _loc3_.buttonMode = true;
         _loc3_.mouseChildren = false;
         _loc3_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            gjChatWith = 0;
            gjChatShowTab(Sprite(param1.currentTarget).name);
         });
         return _loc3_;
      }

      private static function gjChatDrawTabs() : void
      {
         var _loc1_:String = null;
         var _loc2_:Sprite = null;
         var _loc3_:TextField = null;
         var _loc4_:int = 0;
         for(_loc1_ in gjChatTabs)
         {
            _loc2_ = gjChatTabs[_loc1_];
            _loc3_ = _loc2_.getChildByName("label") as TextField;
            _loc4_ = gjChatUnreadIn(_loc1_);
            _loc3_.text = (_loc1_ == "global" ? "Global" : (_loc1_ == "clan" ? "Clan" : "Friends")) + (_loc4_ > 0 && _loc1_ != gjChatTab ? " (" + _loc4_ + ")" : "");
            _loc3_.textColor = _loc1_ == gjChatTab ? 3809299 : 16774368;
            _loc2_.graphics.clear();
            _loc2_.graphics.lineStyle(1.5,1971468,1);
            _loc2_.graphics.beginFill(_loc1_ == gjChatTab ? 15769662 : 4862752,1);
            _loc2_.graphics.drawRoundRect(0,0,86,24,10,10);
            _loc2_.graphics.endFill();
            _loc3_.x = (86 - _loc3_.width) / 2;
            _loc3_.y = (24 - _loc3_.height) / 2;
         }
         if(gjChatHead != null)
         {
            gjChatHead.text = gjChatMe == null ? "Connecting..." : gjChatOnline + " online";
         }
      }

      private static function gjChatShowTab(param1:String) : void
      {
         gjChatTab = param1;
         if(Main.socket != null && gjChatMe != null)
         {
            if(param1 != "friends" && !gjChatLoaded[param1])
            {
               gjChatLoaded[param1] = true;
               Main.socket.gjChatSend({
                  "event":"chat_open",
                  "channel":param1
               });
            }
            if(param1 == "friends")
            {
               Main.socket.gjChatSend({"event":"chat_friends"});
               if(gjChatWith > 0 && !gjChatLoaded["pm:" + gjChatWith])
               {
                  gjChatLoaded["pm:" + gjChatWith] = true;
                  Main.socket.gjChatSend({
                     "event":"chat_open",
                     "channel":"pm",
                     "with":gjChatWith
                  });
               }
            }
         }
         gjChatUnread[gjChatKey()] = 0;
         gjChatRender();
      }

      private static function gjChatKey() : String
      {
         return gjChatTab == "friends" ? (gjChatWith > 0 ? "pm:" + gjChatWith : "friends") : gjChatTab;
      }

      private static function gjChatUnreadIn(param1:String) : int
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         for(_loc2_ in gjChatUnread)
         {
            if(param1 == "friends" ? _loc2_.indexOf("pm:") == 0 : _loc2_ == param1)
            {
               _loc3_ += int(gjChatUnread[_loc2_]);
            }
         }
         return _loc3_;
      }

      private static function gjEsc(param1:String) : String
      {
         return String(param1).split("&").join("&amp;").split("<").join("&lt;").split(">").join("&gt;").split("\"").join("&quot;");
      }

      private static function gjChatIsFriend(param1:int) : Boolean
      {
         var _loc2_:Object = null;
         if(gjChatMe != null && gjChatMe.friends != null && gjChatMe.friends[String(param1)])
         {
            return true;
         }
         for each(_loc2_ in gjChatFriendList)
         {
            if(int(_loc2_.id) == param1)
            {
               return true;
            }
         }
         return false;
      }

      private static function gjChatLine(param1:Object) : String
      {
         var _loc2_:Object = param1.from;
         var _loc3_:int = int(_loc2_.id);
         var _loc4_:Date = new Date(Number(param1.time) * 1000);
         var _loc5_:String = (_loc4_.hours < 10 ? "0" : "") + _loc4_.hours + ":" + (_loc4_.minutes < 10 ? "0" : "") + _loc4_.minutes;
         var _loc6_:String = _loc2_.staff ? "#ff8a7a" : (_loc2_.premium ? "#ffd36b" : "#a6e88a");
         var _loc7_:String = "<font color=\"" + _loc6_ + "\">[ID " + _loc3_ + "] " + gjEsc(_loc2_.name) + "</font>"
            + " <font color=\"#d9c19c\" size=\"11\">Lv." + int(_loc2_.level) + (_loc2_.clan ? " · " + gjEsc(_loc2_.clan) : "") + "   " + _loc5_ + "</font>";
         var _loc8_:Boolean = gjChatMe != null && _loc3_ == int(gjChatMe.id);
         gjChatNames[String(_loc3_)] = String(_loc2_.name);
         if(!_loc8_ && String(param1.channel) != "pm")
         {
            if(!gjChatIsFriend(_loc3_))
            {
               _loc7_ += "  <a href=\"event:add:" + _loc3_ + "\"><font color=\"#ffcf5a\">[+ Friend]</font></a>";
            }
            else
            {
               _loc7_ += "  <a href=\"event:pm:" + _loc3_ + "\"><font color=\"#8fd3ff\">[Message]</font></a>";
            }
         }
         return _loc7_ + "<br><font color=\"#fff4e0\">" + gjEsc(param1.text) + "</font><br><font size=\"5\"> </font><br>";
      }

      private static function gjChatSystem(param1:String, param2:String = null) : void
      {
         var _loc3_:String = param2 != null ? param2 : gjChatKey();
         if(gjChatLog[_loc3_] == null)
         {
            gjChatLog[_loc3_] = [];
         }
         gjChatLog[_loc3_].push({"system":param1});
         gjChatRender();
      }

      private static function gjChatRender() : void
      {
         var _loc1_:String = "";
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:String = gjChatKey();
         if(gjChatBody == null)
         {
            return;
         }
         gjChatDrawTabs();
         if(gjChatMe == null)
         {
            gjChatBody.htmlText = "<font color=\"#d9c19c\">Connecting to the chat...</font>";
            return;
         }
         if(gjChatTab == "friends" && gjChatWith == 0)
         {
            _loc1_ = "<font color=\"#d9c19c\">Your friends (click one to talk):</font><br><br>";
            if(gjChatFriendList == null)
            {
               _loc1_ += "<font color=\"#d9c19c\">Loading...</font>";
            }
            else if(gjChatFriendList.length == 0)
            {
               _loc1_ += "<font color=\"#d9c19c\">No friends yet. Add players with [+ Friend] next to their names in the Global chat.</font>";
            }
            for each(_loc2_ in gjChatFriendList)
            {
               _loc1_ += "<font color=\"" + (_loc2_.online ? "#7ee06a" : "#8d7a62") + "\">●</font> <a href=\"event:pm:" + int(_loc2_.id) + "\"><font color=\"#fff4e0\">" + gjEsc(_loc2_.name) + "</font></a> <font color=\"#d9c19c\" size=\"11\">Lv." + int(_loc2_.level) + (_loc2_.online ? "  online" : "") + "</font>"
                  + (int(gjChatUnread["pm:" + int(_loc2_.id)]) > 0 ? " <font color=\"#ffcf5a\">(" + int(gjChatUnread["pm:" + int(_loc2_.id)]) + " new)</font>" : "") + "<br>";
               gjChatNames[String(_loc2_.id)] = String(_loc2_.name);
            }
            gjChatBody.htmlText = _loc1_;
            return;
         }
         if(gjChatTab == "friends")
         {
            _loc1_ = "<a href=\"event:back\"><font color=\"#8fd3ff\">« Friends</font></a>   <font color=\"#d9c19c\">Talking with</font> <b>" + gjEsc(gjChatNames[String(gjChatWith)] != null ? gjChatNames[String(gjChatWith)] : "ID " + gjChatWith) + "</b><br><br>";
         }
         else if(gjChatTab == "clan" && (gjChatMe.clan == null || gjChatMe.clan == ""))
         {
            _loc1_ = "<font color=\"#d9c19c\">Join a clan to talk with its members here.</font><br><br>";
         }
         _loc3_ = gjChatLog[_loc4_] as Array;
         for each(_loc2_ in _loc3_)
         {
            _loc1_ += _loc2_.system != null ? "<font color=\"#ffcf5a\"><i>" + _loc2_.system + "</i></font><br><font size=\"5\"> </font><br>" : gjChatLine(_loc2_);
         }
         if(_loc3_ == null || _loc3_.length == 0)
         {
            _loc1_ += "<font color=\"#8d7a62\">No messages yet. Say hello!</font>";
         }
         gjChatBody.htmlText = _loc1_;
         gjChatBody.scrollV = gjChatBody.maxScrollV;
      }

      private static function gjChatSendInput() : void
      {
         var _loc1_:String = gjChatInput != null ? gjChatInput.text.replace(/^\s+|\s+$/g,"") : "";
         var _loc2_:String = gjChatTab == "friends" ? "pm" : gjChatTab;
         if(_loc1_ == "" || Main.socket == null)
         {
            return;
         }
         if(_loc2_ == "pm" && gjChatWith == 0)
         {
            gjChatSystem("Choose a friend to talk with first.");
            return;
         }
         if(!Main.socket.gjChatSend({
            "event":"chat_send",
            "channel":_loc2_,
            "to":gjChatWith,
            "text":_loc1_
         }))
         {
            gjChatSystem("The chat is not connected. Trying again...");
            gjChatRetryAt = 0;
            return;
         }
         gjChatInput.text = "";
      }

      private static function gjChatOnLink(param1:TextEvent) : void
      {
         var _loc2_:Array = String(param1.text).split(":");
         switch(_loc2_[0])
         {
            case "add":
               Main.socket.gjChatSend({
                  "event":"chat_add_friend",
                  "target":int(_loc2_[1])
               });
               break;
            case "pm":
               gjChatWith = int(_loc2_[1]);
               gjChatShowTab("friends");
               break;
            case "back":
               gjChatWith = 0;
               gjChatShowTab("friends");
         }
      }

      private static function gjChatStore(param1:String, param2:Object) : void
      {
         var _loc3_:int = 0;
         if(gjChatLog[param1] == null)
         {
            gjChatLog[param1] = [];
         }
         for(_loc3_ = 0; _loc3_ < gjChatLog[param1].length; _loc3_++)
         {
            if(int(param2.id) > 0 && int(gjChatLog[param1][_loc3_].id) == int(param2.id))
            {
               return;
            }
         }
         gjChatLog[param1].push(param2);
         if(gjChatLog[param1].length > 80)
         {
            gjChatLog[param1].shift();
         }
      }

      // Everything the chat connection receives.
      public static function gjChatReceive(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         switch(String(param1.event))
         {
            case "chat_hello":
               gjChatMe = param1.me;
               gjChatMe.friends = {};
               gjChatOnline = int(param1.online);
               gjChatLoaded = {};
               Main.socket.gjChatSend({"event":"chat_friends"});
               if(gjChatOpen)
               {
                  gjChatShowTab(gjChatTab);
               }
               break;
            case "chat_online":
               gjChatOnline = int(param1.count);
               break;
            case "chat_msg":
               _loc4_ = int(param1.from.id) == int(gjChatMe != null ? gjChatMe.id : 0) ? int(param1.to) : int(param1.from.id);
               _loc2_ = String(param1.channel) == "pm" ? "pm:" + _loc4_ : String(param1.channel);
               gjChatStore(_loc2_,param1);
               if(!gjChatOpen || _loc2_ != gjChatKey())
               {
                  if(int(param1.from.id) != int(gjChatMe != null ? gjChatMe.id : 0))
                  {
                     gjChatUnread[_loc2_] = int(gjChatUnread[_loc2_]) + 1;
                     if(_loc2_ != "global")
                     {
                        gjPlay("dialog",300);
                     }
                  }
               }
               break;
            case "chat_history":
               _loc2_ = String(param1.channel) == "pm" ? "pm:" + int(param1["with"]) : String(param1.channel);
               for each(_loc3_ in param1.messages)
               {
                  gjChatStore(_loc2_,_loc3_);
               }
               gjChatLog[_loc2_].sortOn("id",Array.NUMERIC);
               break;
            case "chat_friends":
               gjChatFriendList = param1.friends as Array;
               if(gjChatMe != null)
               {
                  gjChatMe.friends = {};
                  for each(_loc3_ in gjChatFriendList)
                  {
                     gjChatMe.friends[String(_loc3_.id)] = true;
                  }
               }
               break;
            case "chat_friend_online":
               for each(_loc3_ in gjChatFriendList)
               {
                  if(int(_loc3_.id) == int(param1.id))
                  {
                     _loc3_.online = param1.online == true;
                  }
               }
               break;
            case "chat_friend_request":
               gjChatSystem(gjEsc(param1.from.name) + " wants to be your friend. <a href=\"event:add:" + int(param1.from.id) + "\"><font color=\"#7ee06a\">[Accept]</font></a>","global");
               gjChatUnread["global"] = int(gjChatUnread["global"]) + 1;
               gjPlay("reward",300);
               break;
            case "chat_notice":
               gjChatSystem(gjEsc(param1.text));
               if(!gjChatOpen)
               {
                  Main.showInfo(String(param1.text));
               }
               break;
            case "chat_delete":
               for(_loc5_ in gjChatLog)
               {
                  _loc6_ = gjChatLog[_loc5_] as Array;
                  for(_loc4_ = _loc6_.length - 1; _loc4_ >= 0; _loc4_--)
                  {
                     if(_loc6_[_loc4_].system == null && int(_loc6_[_loc4_].id) == int(param1.id))
                     {
                        _loc6_.splice(_loc4_,1);
                     }
                  }
               }
               break;
            case "chat_closed":
               gjChatMe = null;
               gjChatRetryAt = getTimer() + 5000;
         }
         if(gjChatOpen)
         {
            gjChatRender();
         }
         gjChatShowBadge();
      }

      // A red count on the Chat button: new friend and clan messages while the window is closed.
      private static function gjChatShowBadge() : void
      {
         var _loc1_:int = gjChatOpen ? 0 : gjChatUnreadIn("clan") + gjChatUnreadIn("friends");
         var _loc2_:TextField = null;
         if(gjChatBtn == null)
         {
            return;
         }
         if(gjChatBadge == null)
         {
            gjChatBadge = new Sprite();
            gjChatBadge.mouseEnabled = false;
            gjChatBadge.mouseChildren = false;
            _loc2_ = gjChatLabel("",11,16777215,true);
            _loc2_.name = "n";
            gjChatBadge.addChild(_loc2_);
            gjChatBtn.addChild(gjChatBadge);
         }
         gjChatBadge.visible = _loc1_ > 0;
         if(_loc1_ > 0)
         {
            _loc2_ = gjChatBadge.getChildByName("n") as TextField;
            _loc2_.text = _loc1_ > 99 ? "99+" : String(_loc1_);
            gjChatBadge.graphics.clear();
            gjChatBadge.graphics.lineStyle(1.5,16777215,1);
            gjChatBadge.graphics.beginFill(14423100,1);
            gjChatBadge.graphics.drawRoundRect(0,0,Math.max(18,_loc2_.width + 8),18,18,18);
            gjChatBadge.graphics.endFill();
            _loc2_.x = (Math.max(18,_loc2_.width + 8) - _loc2_.width) / 2;
            _loc2_.y = (18 - _loc2_.height) / 2;
            gjChatBadge.x = gjCircle * 0.2;
            gjChatBadge.y = -gjCircle * 0.62;
         }
      }
      
      private static function gjLoadClick() : void
      {
         var _loc1_:String = null;
         if(gjClick != null)
         {
            return;
         }
         try
         {
            _loc1_ = String(Main.getMainMc().loaderInfo.url).split("?")[0];
            gjClick = new Sound(new URLRequest(_loc1_.substring(0,_loc1_.lastIndexOf("/") + 1) + "gj/sounds/click.mp3"));
         }
         catch(e:Error)
         {
         }
      }
      
      // GENJUTSU: buying tokens or the Ninja Emblem happens in the website Store. The page's game
      // bridge (PopupPurchase) shows the Store next to the running game; without it, a new tab.
      public static function gjPay() : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("PopupPurchase");
               return;
            }
         }
         catch(e:Error)
         {
         }
         navigateToURL(new URLRequest("/store"),"_blank");
      }
      
      // GENJUTSU: one click sound for every button of the game (the 3.3 buttons have none);
      // client/gj/sounds/click.mp3, played through the game's Mixer (sound on/off, volume).
      private static var gjClick:Sound = null;
      
      private static var gjClickAt:int = 0;
      
      private static function gjOnClickSound(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = param1.target as DisplayObject;
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         while(_loc2_ != null && !(_loc2_ is Stage) && _loc3_ < 6)
         {
            if(_loc2_ is SimpleButton || _loc2_.hasEventListener(MouseEvent.CLICK) && (_loc2_ is Sprite && Sprite(_loc2_).buttonMode || _loc2_ is MovieClip && MovieClip(_loc2_)["clickMask"] != null))
            {
               _loc4_ = true;
               break;
            }
            _loc2_ = _loc2_.parent;
            _loc3_++;
         }
         if(!_loc4_)
         {
            if(gjInDialogue(param1.target as DisplayObject))
            {
               gjPlay("dialog",150);
            }
            return;
         }
         if(getTimer() - gjClickAt < 80)
         {
            return;
         }
         gjClickAt = getTimer();
         try
         {
            gjLoadClick();
            if(gjClick != null)
            {
               Mixer.getInstance().playSound(gjClick);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      // A click on an NPC talk (the dialogue box, a mission scene's talk) that is not a button.
      private static function gjInDialogue(param1:DisplayObject) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         while(param1 != null && !(param1 is Stage) && _loc2_ < 12)
         {
            _loc3_ = param1.name;
            if(_loc3_ == "dialogueMc" || _loc3_ == "npcTxt" || _loc3_ == "dialogMc" || getQualifiedClassName(param1).indexOf("Dialogue") >= 0)
            {
               return true;
            }
            param1 = param1.parent;
            _loc2_++;
         }
         return false;
      }

      private static function gjOnAdded(param1:Event) : void
      {
         var _loc2_:TextField = param1.target as TextField;
         var _loc3_:Number = NaN;
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.text.indexOf("Ends in:") == 0)
         {
            if(gjOfferEnds != null)
            {
               _loc2_.text = "Ends in: " + gjOfferEnds;
            }
            else
            {
               _loc2_.visible = false;
            }
         }
         // Ruffle draws nothing for a device-font field stretched wider than 1:1 (button labels
         // such as "Skill Package" or "Rewards List"); same box, unstretched text.
         if(!_loc2_.embedFonts && _loc2_.scaleX > 1.01)
         {
            _loc3_ = _loc2_.width;
            _loc2_.scaleX = 1;
            _loc2_.width = _loc3_;
         }
         // ... and it draws a field squeezed narrower than tall ("Chance to get" in event boss
         // panels) at full width, clipped by the narrow box: same box, evenly scaled text.
         else if(!_loc2_.embedFonts && _loc2_.scaleX < _loc2_.scaleY - 0.01)
         {
            _loc3_ = _loc2_.width;
            _loc2_.scaleX = _loc2_.scaleY;
            _loc2_.width = _loc3_;
         }
      }
      
      // Main.clickMapSideBtn asks first: true = leave this button to gjOnSideClick.
      // GENJUTSU: Material House recipes of running events (extraData.gj_forge = {id: "material:count,..."}),
      // written into the client data the house builds its lists from.
      private static var gjForgeApplied:Boolean = false;
      
      public static function gjApplyForge() : void
      {
         var _loc1_:Object = null;
         var _loc2_:String = null;
         var _loc3_:Object = null;
         if(gjForgeApplied || Main.extraData == null || Main.extraData.gj_forge == null)
         {
            return;
         }
         gjForgeApplied = true;
         _loc1_ = Main.extraData.gj_forge;
         for(_loc2_ in _loc1_)
         {
            _loc3_ = gjFindData(_loc2_);
            if(_loc3_ != null)
            {
               if(_loc3_.forge_material == null)
               {
                  _loc3_.forge_material = {};
               }
               _loc3_.forge_material.material = String(_loc1_[_loc2_]);
            }
         }
      }
      
      private static function gjFindData(param1:String) : Object
      {
         if(param1.indexOf("wpn") == 0)
         {
            return Main.WEAPON_DATA.find(param1);
         }
         if(param1.indexOf("back") == 0)
         {
            return Main.BACK_ITEM_DATA.find(param1);
         }
         if(param1.indexOf("hair") == 0)
         {
            return Main.HAIR_DATA.find(param1);
         }
         if(param1.indexOf("pet") == 0)
         {
            return Main.PET_DATA.find(param1);
         }
         if(param1.indexOf("acsy") == 0)
         {
            return Main.ACCESSORY_DATA.find(param1);
         }
         if(param1.indexOf("set") == 0)
         {
            return Main.BODY_SET_BOY[param1] != null ? Main.BODY_SET_BOY[param1] : Main.BODY_SET_GIRL[param1];
         }
         return null;
      }
      
      // GENJUTSU: items ported from Ninja Sage (tools/ninjasage/port_items.py). The build puts their
      // data into code_library as the binary class gj_ns_items (AMF3); DataParser.parseSystemData calls this
      // first, so the new entries are in the data library objects before the tables are built.
      public static function gjMergeItems() : void
      {
         var _loc1_:Object = null;
         var _loc2_:ByteArray = null;
         var _loc3_:* = null;
         try
         {
            _loc2_ = new (getDefinitionByName("gj_ns_items") as Class)() as ByteArray;
            _loc2_.position = 0;
            _loc1_ = _loc2_.readObject();
            _loc3_ = Central.main.dataLib;
            gjMergeInto(_loc3_.getWeapon(),_loc1_.weapon);
            gjMergeInto(_loc3_.getBack_item(),_loc1_.back_item);
            gjMergeInto(_loc3_.getAccessory(),_loc1_.accessory);
            gjMergeInto(_loc3_.getBodySet(0),_loc1_.body_set_boy);
            gjMergeInto(_loc3_.getBodySet(1),_loc1_.body_set_girl);
            gjMergeInto(_loc3_.getHairDetailData(),_loc1_.hair);
            gjMergeInto(_loc3_.getSkill(),_loc1_.skill);
            gjMergeInto(_loc3_.getPet(),_loc1_.pet);
            gjMergeInto(_loc3_.getBossEnemy(),_loc1_.enemy);
            gjMergeInto(_loc3_.getItem(),_loc1_.item);   // materials (tools/ninjasage/port_materials.py)
            // the last three jutsu of each sage tree, from a later 3.3 data library (tools/gamedata/port_senjutsu.py)
            gjMergeInto(_loc3_.getSenjutsuSkill(),_loc1_.senjutsu_skill);
         }
         catch(e:Error)
         {
            Out.error("Panel","gjMergeItems :: " + e.message);
         }
      }

      private static function gjMergeInto(param1:Object, param2:Object) : void
      {
         var _loc3_:String = null;
         if(param1 == null || param2 == null)
         {
            return;
         }
         for(_loc3_ in param2)
         {
            param1[_loc3_] = param2[_loc3_];
         }
      }

      // GENJUTSU: Special Deals window (offer.deals event; GjDeals.getDeals / GjDeals.buy).
      // Opened by its side button (gj_side.deals); a new set of deals comes every week.
      private static const GJ_DEALS_W:int = 640;
      private static const GJ_DEALS_H:int = 420;
      private static var gjDealsWin:Sprite = null;
      private static var gjDealsGrid:Sprite = null;
      private static var gjDealsTime:TextField = null;
      private static var gjDealsOpen:Boolean = false;
      private static var gjDealsList:Array = [];
      private static var gjDealsEndsAt:int = 0;
      private static var gjDealsBusy:Boolean = false;

      public static function gjDealsToggle() : void
      {
         gjDealsOpen = !gjDealsOpen;
         if(gjDealsOpen)
         {
            gjDealsBuild();
            gjDealsLoad();
         }
         gjDealsPlace();
      }

      private static function gjDealsPlace() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:int = 0;
         if(gjDealsWin == null)
         {
            return;
         }
         if(gjDealsOpen && _loc1_ != null && Main.checkGameStatus() == Timeline.MAP)
         {
            if(gjDealsWin.parent != _loc1_)
            {
               _loc1_.addChild(gjDealsWin);
            }
            gjBelowConfirmation(gjDealsWin);
            gjDealsWin.x = int((960 - GJ_DEALS_W) / 2);
            gjDealsWin.y = int((GJ_STAGE_H - GJ_DEALS_H) / 2) - 10;
            gjDealsWin.visible = true;
            if(gjDealsTime != null && gjDealsEndsAt > 0)
            {
               _loc2_ = Math.max(0,int((gjDealsEndsAt - getTimer()) / 1000));
               gjDealsTime.text = "New deals in " + int(_loc2_ / 86400) + "d " + int(_loc2_ % 86400 / 3600) + "h " + int(_loc2_ % 3600 / 60) + "m";
            }
         }
         else
         {
            gjDealsWin.visible = false;
            if(Main.checkGameStatus() != Timeline.MAP)
            {
               gjDealsOpen = false;
            }
         }
      }

      // Our windows stay under the game's confirmation / reward popups (confirmationMc).
      // under the game's confirmations and its popups (Main.showInfo, rewards, level up: popupMc)
      private static function gjBelowConfirmation(param1:DisplayObject) : void
      {
         var _loc2_:MovieClip = Main.getMainMc();
         var _loc3_:DisplayObject = null;
         if(_loc2_ == null || param1.parent != _loc2_)
         {
            return;
         }
         for each(var n:String in ["confirmationMc","popupMc"])
         {
            _loc3_ = _loc2_[n] as DisplayObject;
            // the layer may sit in a holder: the holder's place on the main clip counts
            while(_loc3_ != null && _loc3_.parent != _loc2_)
            {
               _loc3_ = _loc3_.parent;
            }
            if(_loc3_ != null && _loc3_ != param1 && _loc2_.getChildIndex(param1) > _loc2_.getChildIndex(_loc3_))
            {
               _loc2_.setChildIndex(param1,_loc2_.getChildIndex(_loc3_));
            }
         }
      }

      private static function gjDealsBuild() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:TextField = null;
         var _loc3_:Sprite = null;
         var _loc4_:Loader = null;
         if(gjDealsWin != null)
         {
            return;
         }
         gjDealsWin = new Sprite();
         _loc1_ = gjDealsWin;
         _loc1_.graphics.lineStyle(3,1971468,1);
         _loc1_.graphics.beginFill(7029814,0.97);
         _loc1_.graphics.drawRoundRect(0,0,GJ_DEALS_W,GJ_DEALS_H,18,18);
         _loc1_.graphics.endFill();
         _loc1_.graphics.lineStyle(1,11834960,0.8);
         _loc1_.graphics.drawRoundRect(5,5,GJ_DEALS_W - 10,GJ_DEALS_H - 10,14,14);
         _loc2_ = gjChatLabel("Special Deals",20,16766720,true);
         _loc2_.filters = [new GlowFilter(2759716,1,4,4,6)];
         _loc2_.x = 18;
         _loc2_.y = 10;
         _loc1_.addChild(_loc2_);
         gjDealsTime = gjChatLabel("",12,14402464);
         gjDealsTime.x = 210;
         gjDealsTime.y = 18;
         _loc1_.addChild(gjDealsTime);
         _loc3_ = new Sprite();
         _loc4_ = new Loader();
         _loc4_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            if(_loc4_.content is Bitmap)
            {
               Bitmap(_loc4_.content).smoothing = true;
            }
            _loc4_.width = 28;
            _loc4_.height = 28;
         });
         _loc4_.load(new URLRequest(gjAsset("gj/icons/close.png")));
         _loc3_.addChild(_loc4_);
         _loc3_.x = GJ_DEALS_W - 38;
         _loc3_.y = 9;
         _loc3_.buttonMode = true;
         _loc3_.mouseChildren = false;
         _loc3_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            gjDealsToggle();
         });
         _loc1_.addChild(_loc3_);
         gjDealsGrid = new Sprite();
         gjDealsGrid.x = 14;
         gjDealsGrid.y = 48;
         _loc1_.addChild(gjDealsGrid);
      }

      private static function gjDealsLoad() : void
      {
         Main.amfClient.service("GjDeals.getDeals",[Account.getAccountSessionKey()],gjDealsOnList);
      }

      private static function gjDealsOnList(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            Main.showInfo(param1 != null && param1.error ? String(param1.error) : "Special Deals are not available right now.");
            return;
         }
         gjDealsList = param1.deals is Array ? param1.deals : [];
         gjDealsEndsAt = getTimer() + int(param1.time_left) * 1000;
         gjDealsRender();
         gjDealsPlace();
      }

      private static function gjDealsRender() : void
      {
         var _loc1_:int = 0;
         if(gjDealsGrid == null)
         {
            return;
         }
         while(gjDealsGrid.numChildren > 0)
         {
            gjDealsGrid.removeChildAt(0);
         }
         if(gjDealsList.length == 0)
         {
            gjDealsGrid.addChild(gjChatLabel("No deals right now. Come back soon!",14,16774368));
            return;
         }
         for(_loc1_ = 0; _loc1_ < gjDealsList.length && _loc1_ < 6; _loc1_++)
         {
            gjDealsCard(gjDealsList[_loc1_],_loc1_ % 3 * 204,int(_loc1_ / 3) * 182);
         }
      }

      private static function gjDealsCard(param1:Object, param2:Number, param3:Number) : void
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Array = param1.items is Array ? param1.items : [];
         var _loc6_:int = Math.min(4,_loc5_.length);
         var _loc7_:int = _loc6_ > 2 ? 44 : 58;
         var _loc8_:int = 0;
         var _loc9_:MovieClip = null;
         var _loc10_:Number = 0;
         var _loc11_:TextField = null;
         var _loc12_:Boolean = int(param1.limit) > 0 && int(param1.bought) >= int(param1.limit);
         var _loc13_:Sprite = null;
         var _loc14_:Object = param1;
         _loc4_.graphics.lineStyle(1.5,2759716,1);
         _loc4_.graphics.beginFill(4073752,1);
         _loc4_.graphics.drawRoundRect(0,0,196,174,12,12);
         _loc4_.graphics.endFill();
         _loc4_.x = param2;
         _loc4_.y = param3;
         for(_loc8_ = 0; _loc8_ < _loc6_; _loc8_++)
         {
            _loc10_ = (196 - _loc6_ * (_loc7_ + 6) + 6) / 2 + _loc8_ * (_loc7_ + 6);
            _loc4_.graphics.lineStyle(1,11834960,0.7);
            _loc4_.graphics.beginFill(2758939,1);
            _loc4_.graphics.drawRoundRect(_loc10_,8,_loc7_,_loc7_,8,8);
            _loc4_.graphics.endFill();
            _loc9_ = new MovieClip();
            _loc9_.x = _loc10_;
            _loc9_.y = 8;
            _loc4_.addChild(_loc9_);
            gjDealsIcon(_loc5_[_loc8_],_loc9_,_loc7_);
         }
         _loc11_ = new TextField();
         _loc11_.defaultTextFormat = new TextFormat("Verdana",12,16766720,true,null,null,null,null,"center");
         _loc11_.selectable = false;
         _loc11_.mouseEnabled = false;
         _loc11_.wordWrap = true;
         _loc11_.multiline = true;
         _loc11_.width = 186;
         _loc11_.height = 34;
         _loc11_.x = 5;
         _loc11_.y = _loc7_ + 14;
         _loc11_.text = String(param1.title);
         _loc4_.addChild(_loc11_);
         _loc11_ = gjChatLabel(int(param1.price) + " Tokens",14,_loc12_ ? 10066329 : 16777215,true);
         _loc11_.x = (196 - _loc11_.width) / 2;
         _loc11_.y = 112;
         _loc4_.addChild(_loc11_);
         if(_loc12_)
         {
            _loc13_ = gjChatButton("Owned",120,28,gjDealsNothing,9211020);
            _loc13_.buttonMode = false;
         }
         else
         {
            _loc13_ = gjChatButton("Buy",120,28,function(param1:MouseEvent):void
            {
               gjDealsAsk(_loc14_);
            },3785540);
         }
         _loc13_.x = 38;
         _loc13_.y = 138;
         _loc4_.addChild(_loc13_);
         gjDealsGrid.addChild(_loc4_);
      }

      private static function gjDealsNothing(... rest) : void
      {
      }

      // GENJUTSU: Character.updateXP adds the xp, then counts it for the daily task (which lays out
      // the map side bar, Main.updateMapSideBtn), and only then raises the level. The side bar asks
      // for the level in between, and getLevel takes the xp of the next level for a level hack
      // (error 2977, "connection lost": a scratch card's XP on the map, with an XP daily task).
      // GENJUTSU: XP events of the server calendar on the mission result (bytecode hook at the start of
      // Mission.completeMission, which reads both right after): extraData.gj_xp.<key> = [seconds until
      // the event runs, seconds until it ends], counted from the moment extraData was read
      // (Main.timeGetExtraData). Weekend Double XP = FEATURE_DOUBLE_XP; Double XP & Gold = doublexpTime.
      public static function gjDoubleXp() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Number = NaN;
         var _loc3_:Array = null;
         try
         {
            _loc1_ = Main.extraData != null ? Main.extraData.gj_xp : null;
            if(_loc1_ == null)
            {
               return;
            }
            _loc2_ = getTimer() / 1000 - Number(Main.timeGetExtraData);
            _loc3_ = _loc1_.double_xp as Array;
            Main.Features.FEATURE_DOUBLE_XP = _loc3_ != null && _loc2_ >= Number(_loc3_[0]) && _loc2_ < Number(_loc3_[1]);
            _loc3_ = _loc1_.double_xp_gold as Array;
            Main.doublexpTime = _loc3_ != null && _loc2_ >= Number(_loc3_[0]) && _loc2_ < Number(_loc3_[1]) ? int(Number(_loc3_[1]) - _loc2_) : 0;
            Main.doublexpLastUpdateTime = int(getTimer() / 1000);
         }
         catch(e:Error)
         {
         }
      }

      // Main.updateMapSideBtn waits for the level (bytecode hook) and runs again right after.
      private static var gjSideRetries:int = 0;

      public static function gjLevelPending() : Boolean
      {
         var _loc1_:* = Main.getMainChar();
         try
         {
            if(_loc1_ != null && Formula.getLvByXp(uint(_loc1_.getData("character_xp"))) != uint(_loc1_.getData("character_level")))
            {
               if(gjSideRetries < 3)
               {
                  gjSideRetries++;
                  setTimeout(gjSideAgain,1);
               }
               return true;
            }
         }
         catch(e:Error)
         {
         }
         gjSideRetries = 0;
         return false;
      }

      private static function gjSideAgain() : void
      {
         try
         {
            if(Main.checkGameStatus() == Timeline.MAP)
            {
               Main.updateMapSideBtn();
            }
         }
         catch(e:Error)
         {
         }
      }

      // GENJUTSU: the error screen (Main.onError, "connection lost"): its code, the character and
      // where it came from go to the game log (ReportService.reportAmfError), once a session.
      private static var gjErrorSent:Boolean = false;

      public static function gjErrorReport(param1:*, param2:*) : void
      {
         var _loc3_:String = "";
         var _loc4_:String = "";
         if(gjErrorSent)
         {
            return;
         }
         gjErrorSent = true;
         try
         {
            _loc4_ = String(new Error("onError").getStackTrace());
         }
         catch(e:Error)
         {
         }
         try
         {
            if(Main.getMainChar() != null)
            {
               _loc3_ = Main.getMainChar().getCharacterName() + " lv " + Main.getMainChar().getLevel() + " xp " + Main.getMainChar().xp + " status " + Main.checkGameStatus() + " panel " + Central.panel.getInstance().getCurPanelName();
            }
         }
         catch(e:Error)
         {
         }
         try
         {
            Main.amfClient.service("ReportService.reportAmfError",[Account.getAccountSessionKey(),"onError",String(param1),String(param2),_loc3_,_loc4_],gjDealsNothing);
         }
         catch(e:Error)
         {
         }
      }

      // Item icon: game items from the item icon library, the rest from their own SWF ("icon"),
      // fitted into the box once loaded.
      private static function gjDealsIcon(param1:Object, param2:MovieClip, param3:int) : void
      {
         var _loc4_:int = param3;
         var _loc5_:Function = function(param1:*, param2:MovieClip):void
         {
            var _loc3_:Rectangle = null;
            var _loc6_:Number = NaN;
            if(param2 == null || param2.numChildren == 0)
            {
               return;
            }
            _loc3_ = param2.getChildAt(0).getBounds(param2);
            if(_loc3_.width <= 0 || _loc3_.height <= 0)
            {
               return;
            }
            _loc6_ = Math.min((_loc4_ - 8) / _loc3_.width,(_loc4_ - 8) / _loc3_.height);
            param2.getChildAt(0).scaleX = _loc6_;
            param2.getChildAt(0).scaleY = _loc6_;
            _loc3_ = param2.getChildAt(0).getBounds(param2);
            param2.getChildAt(0).x += (_loc4_ - _loc3_.width) / 2 - _loc3_.x;
            param2.getChildAt(0).y += (_loc4_ - _loc3_.height) / 2 - _loc3_.y;
         };
         try
         {
            if(String(param1.dir) == "item")
            {
               Item.getItemIcon(String(param1.id),param2);
            }
            else if(String(param1.swf) != "")
            {
               DynamicLoader.load(Data.genSwfFilePath(String(param1.dir),String(param1.swf)),param2,"icon",_loc5_,true);
            }
         }
         catch(e:Error)
         {
            Out.error("Panel","gjDealsIcon :: " + e.message);
         }
      }

      private static function gjDealsAsk(param1:Object) : void
      {
         var _loc2_:Object = param1;
         if(gjDealsBusy)
         {
            return;
         }
         Main.showConfirmation("Buy " + String(param1.title) + " for " + int(param1.price) + " Tokens?",function(... rest):void
         {
            gjDealsBuy(_loc2_);
         },gjDealsNothing);
      }

      private static function gjDealsBuy(param1:Object) : void
      {
         gjDealsBusy = true;
         Main.amfClient.service("GjDeals.buy",[Account.getAccountSessionKey(),int(param1.id),Main.getHash(String(int(param1.id)))],gjDealsOnBuy);
      }

      private static function gjDealsOnBuy(param1:Object) : void
      {
         gjDealsBusy = false;
         if(param1 == null || String(param1.status) != "1")
         {
            Main.showInfo(param1 != null && param1.error ? String(param1.error) : "The purchase did not go through.");
            return;
         }
         Main.validateAmfResponse(param1);
         gjSndReward();
         if(gjNsDealsMc != null)
         {
            Main.amfClient.service("GjDeals.getDeals",[Account.getAccountSessionKey()],gjNsDealsOnData);
            return;
         }
         gjDealsLoad();
      }

      // GENJUTSU: Ninja Sage's own screens. Ninja Sage keeps a screen's art in swfpanels/<Name>.swf
      // (a timeline holding "panelMC") and its code in the client (id.ninjasage.features.<Name>),
      // ported here as gjNs<Name>*. The art is served as gj/ns/<Name>.swf (tools/client-build/
      // ns-panels.mjs) and fitted to the 3.3 stage over a dimmed map.
      private static var gjNsScreen:Sprite = null;

      private static var gjNsScreenName:String = null;

      private static var gjNsScreenReady:Function = null;

      private static var gjNsScreenArt:MovieClip = null;

      private static var gjNsScreenWait:int = 0;

      private static var gjNsScreenRoot:Boolean = false;

      // param3: the art's root is the panel (screens cut out of Ninja Sage's main client)
      private static function gjNsScreenOpen(param1:String, param2:Function, param3:Boolean = false) : void
      {
         var _loc3_:MovieClip = Main.getMainMc();
         var _loc4_:Loader = null;
         if(_loc3_ == null)
         {
            return;
         }
         gjNsScreenClose();
         gjNsScreenName = param1;
         gjNsScreenReady = param2;
         gjNsScreenRoot = param3;
         gjNsScreen = new Sprite();
         gjNsScreen.graphics.beginFill(0,0.6);
         gjNsScreen.graphics.drawRect(0,0,960,GJ_STAGE_H);
         gjNsScreen.graphics.endFill();
         _loc3_.addChild(gjNsScreen);
         gjBelowConfirmation(gjNsScreen);
         _loc4_ = new Loader();
         _loc4_.alpha = 0;
         _loc4_.contentLoaderInfo.addEventListener(Event.COMPLETE,gjNsScreenLoaded);
         _loc4_.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,gjNsScreenFailed);
         // on the display list from the start: the art's timeline is built once it is shown
         gjNsScreen.addChild(_loc4_);
         _loc4_.load(new URLRequest(gjAsset("gj/ns/" + param1 + ".swf")));
      }

      private static function gjNsScreenLoaded(param1:Event) : void
      {
         if(gjNsScreen == null)
         {
            return;
         }
         gjNsScreenArt = LoaderInfo(param1.target).content as MovieClip;
         gjNsScreenWait = 0;
         if(gjNsScreenArt == null)
         {
            gjNsScreenFailed("no MovieClip");
            return;
         }
         try
         {
            if(LoaderInfo(param1.target).applicationDomain.hasDefinition("privatePkg.___LayerProp___"))
            {
               gjNsScreenArt.addEventListener(Event.ADDED,gjNsNoLayerProps);
               gjNsNoLayerPropsIn(gjNsScreenArt);
            }
         }
         catch(e:Error)
         {
         }
         gjNsScreen.addEventListener(Event.ENTER_FRAME,gjNsScreenFrame);
      }

      // Flash CC "advanced layers" helpers (privatePkg.___LayerProp___, placed as "<layer>_prop_")
      // in some Ninja Sage art (Arena Statistic): hidden clips that copy their layer's look and 3D
      // depth every frame. In Ruffle the perspectiveProjection they read is null, so that step threw
      // Error #1009 on every frame. Off the display list they stop at their own first check, and
      // with no camera in the art they changed nothing anyway.
      private static function gjNsNoLayerProps(param1:Event) : void
      {
         if(param1.target is DisplayObjectContainer)
         {
            gjNsNoLayerPropsIn(DisplayObjectContainer(param1.target));
         }
      }

      private static function gjNsNoLayerPropsIn(param1:DisplayObjectContainer) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         if(getQualifiedClassName(param1) == "privatePkg::___LayerProp___")
         {
            if(param1.parent != null)
            {
               param1.parent.removeChild(param1);
            }
            return;
         }
         _loc2_ = param1.numChildren - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = param1.getChildAt(_loc2_);
            if(_loc3_ is DisplayObjectContainer)
            {
               gjNsNoLayerPropsIn(DisplayObjectContainer(_loc3_));
            }
            _loc2_--;
         }
      }

      // the art's "panelMC" exists from the frame after loading on: fitted to the stage, then
      // handed to the screen's code
      private static function gjNsScreenFrame(param1:Event) : void
      {
         var _loc2_:MovieClip = gjNsScreenArt;
         var _loc3_:MovieClip = null;
         var _loc4_:DisplayObject = null;
         var _loc5_:Rectangle = null;
         var _loc6_:Number = NaN;
         if(gjNsScreen == null || _loc2_ == null)
         {
            return;
         }
         _loc3_ = gjNsScreenRoot ? _loc2_ : gjNsChild(_loc2_,"panelMC") as MovieClip;
         if(_loc3_ == null)
         {
            if(++gjNsScreenWait > 40)
            {
               gjNsScreen.removeEventListener(Event.ENTER_FRAME,gjNsScreenFrame);
               gjNsScreenFailed("no panelMC");
            }
            return;
         }
         gjNsScreen.removeEventListener(Event.ENTER_FRAME,gjNsScreenFrame);
         _loc4_ = _loc2_.parent != null && _loc2_.parent != gjNsScreen ? _loc2_.parent : _loc2_;
         if(_loc4_.parent != gjNsScreen)
         {
            gjNsScreen.addChild(_loc4_);
         }
         gjNsScreenFit(_loc3_);
         _loc4_.alpha = 1;
         try
         {
            gjNsScreenReady(_loc3_);
         }
         catch(e:Error)
         {
            gjNsScreenFailed(e.message);
         }
      }

      // the art fitted to the stage, centred: on opening, and again once a screen played in
      // a message over Ninja Sage's screens: the game's OK box on its confirmation layer
      private static function gjNsInfo(param1:String) : void
      {
         if(param1.indexOf("Not enough tokens") >= 0)
         {
            // 3.3's getGoldToken way: short of tokens, the store is one click away
            Main.showConfirmation(param1 + " Get more tokens now?",gjNsPayGo,gjDealsNothing);
            return;
         }
         try
         {
            Main.getMainMc()["confirmationMc"].showOk(param1,gjDealsNothing,false);
         }
         catch(e:Error)
         {
            Main.showInfo(param1);
         }
      }

      // screens drawn for Ninja Sage's whole 1920 x 1080 stage (the season menus, whose hidden
      // popups would spoil a fit by bounds): that stage fitted to ours
      private static function gjNsScreenFitStage(param1:DisplayObject) : void
      {
         var _loc2_:DisplayObject = param1;
         var _loc3_:Number = Math.min(950 / 1920,(GJ_STAGE_H - 10) / 1080);
         while(_loc2_ != null && _loc2_.parent != gjNsScreen)
         {
            _loc2_ = _loc2_.parent;
         }
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.scaleX = _loc3_;
         _loc2_.scaleY = _loc3_;
         _loc2_.x = (960 - 1920 * _loc3_) / 2;
         _loc2_.y = (GJ_STAGE_H - 1080 * _loc3_) / 2;
      }

      private static function gjNsScreenFit(param1:DisplayObject) : void
      {
         var _loc2_:DisplayObject = param1;
         var _loc3_:Rectangle = null;
         var _loc4_:Number = NaN;
         while(_loc2_ != null && _loc2_.parent != gjNsScreen)
         {
            _loc2_ = _loc2_.parent;
         }
         if(_loc2_ == null)
         {
            return;
         }
         _loc3_ = param1.getBounds(_loc2_);
         if(_loc3_.width <= 1 || _loc3_.height <= 1)
         {
            return;
         }
         _loc4_ = Math.min(950 / _loc3_.width,(GJ_STAGE_H - 10) / _loc3_.height,1);
         _loc2_.scaleX = _loc4_;
         _loc2_.scaleY = _loc4_;
         _loc2_.x = (960 - _loc3_.width * _loc4_) / 2 - _loc3_.x * _loc4_;
         _loc2_.y = (GJ_STAGE_H - _loc3_.height * _loc4_) / 2 - _loc3_.y * _loc4_;
      }

      // a screen fitted to some of its parts (screens whose hidden tooltips lie far off their art)
      private static function gjNsScreenFitParts(param1:Array, param2:Number = 0) : void
      {
         var _loc2_:DisplayObject = param1[0];
         var _loc3_:Rectangle = null;
         var _loc4_:Number = NaN;
         while(_loc2_ != null && _loc2_.parent != gjNsScreen)
         {
            _loc2_ = _loc2_.parent;
         }
         if(_loc2_ == null)
         {
            return;
         }
         for each(var d:DisplayObject in param1)
         {
            if(d != null)
            {
               _loc3_ = _loc3_ == null ? d.getBounds(_loc2_) : _loc3_.union(d.getBounds(_loc2_));
            }
         }
         _loc3_.inflate(_loc3_.width * param2,_loc3_.height * param2);
         _loc4_ = Math.min(950 / _loc3_.width,(GJ_STAGE_H - 10) / _loc3_.height,1);
         _loc2_.scaleX = _loc4_;
         _loc2_.scaleY = _loc4_;
         _loc2_.x = (960 - _loc3_.width * _loc4_) / 2 - _loc3_.x * _loc4_;
         _loc2_.y = (GJ_STAGE_H - _loc3_.height * _loc4_) / 2 - _loc3_.y * _loc4_;
      }

      // something on a screen went wrong: the reason goes to the game log, the screen stays
      private static function gjNsReport(param1:String) : void
      {
         try
         {
            Main.amfClient.service("ReportService.reportAmfError",[Account.getAccountSessionKey(),"gjNsScreen",String(gjNsScreenName),param1],gjDealsNothing);
         }
         catch(e:Error)
         {
         }
      }

      // the screen could not open: the reason goes to the game log (ReportService.reportAmfError)
      private static function gjNsScreenFailed(param1:*) : void
      {
         var _loc2_:String = param1 is Event ? Event(param1).type : String(param1);
         try
         {
            Main.amfClient.service("ReportService.reportAmfError",[Account.getAccountSessionKey(),"gjNsScreen",String(gjNsScreenName),_loc2_],gjDealsNothing);
         }
         catch(e:Error)
         {
         }
         gjNsScreenClose();
         gjNsInfo("This feature is not available yet.");
      }

      private static function gjNsScreenClose(... rest) : void
      {
         if(gjNsScreen != null)
         {
            gjNsScreen.removeEventListener(Event.ENTER_FRAME,gjNsScreenFrame);
            if(gjNsScreen.parent != null)
            {
               gjNsScreen.parent.removeChild(gjNsScreen);
            }
         }
         gjNsScreen = null;
         gjNsScreenName = null;
         gjNsScreenArt = null;
         gjNsScreenReady = null;
         gjNsDealsMc = null;
         gjNsMenuMc = null;
         gjNsWelcomeMc = null;
         gjNsExoticMc = null;
         gjNsSpinMc = null;
         gjNsGachaMc = null;
         gjNsGachaPick = null;
         gjNsGiveMc = null;
         gjNsSeasonMc = null;
         gjNsSkillPopupClose();
         gjNsJutsuPreviewStop();
         gjNsFrenzyOver = true;
         gjNsFrenzyStopTimers();
         gjNsFrenzyMc = null;
         gjNsFrenzyFoes = null;
         gjNsMarketMc = null;
         gjNsTrainMc = null;
         gjNsPvpMc = null;
         gjNsPvpChars = null;
         gjNsPvpQueue = null;
         gjNsContestMc = null;
         gjNsChuninMc = null;
         gjNsPkgMc = null;
         gjNsPkgPetMc = null;
         gjNsFameMc = null;
         gjEncyMc = null;
         if(gjNsMarketTimer != null)
         {
            gjNsMarketTimer.stop();
         }
         if(gjNsGiveTimer != null)
         {
            gjNsGiveTimer.stop();
         }
         if(gjNsSpinTimer != null)
         {
            gjNsSpinTimer.stop();
            gjNsSpinTimer = null;
         }
      }

      // A named child of Ninja Sage art: its screens have no classes, so a timeline instance is
      // not a property of its parent in Ruffle; look it up by name.
      private static function gjNsChild(param1:*, param2:String) : *
      {
         var _loc3_:* = null;
         if(param1 == null)
         {
            return null;
         }
         try
         {
            _loc3_ = param1[param2];
         }
         catch(e:Error)
         {
            _loc3_ = null;
         }
         if(_loc3_ == null && param1 is DisplayObjectContainer)
         {
            _loc3_ = DisplayObjectContainer(param1).getChildByName(param2);
         }
         return _loc3_;
      }

      // Ninja Sage's main.initButton: frame 1, hand cursor, frame 2 under the mouse, its label in "txt".
      private static var gjNsClicks:Dictionary = new Dictionary();

      private static function gjNsButton(param1:*, param2:Function, param3:String = "") : void
      {
         var _loc4_:Rectangle = null;
         var _loc5_:Sprite = null;
         if(param1 == null)
         {
            return;
         }
         if(param3 != "" && gjNsChild(param1,"txt") != null)
         {
            gjNsChild(param1,"txt").text = param3;
         }
         param1.filters = [];
         if(param1 is MovieClip)
         {
            MovieClip(param1).gotoAndStop(1);
            MovieClip(param1).buttonMode = true;
            MovieClip(param1).mouseChildren = false;
            // a hit area that stays while the hover frame swaps the art (3.3's buttons keep a clickMask):
            // without it the first click after the mouse comes over the button is lost
            _loc4_ = DisplayObject(param1).getBounds(param1);
            if(MovieClip(param1).getChildByName("gjHit") == null && _loc4_.width > 0 && _loc4_.height > 0)
            {
               _loc5_ = new Sprite();
               _loc5_.name = "gjHit";
               _loc5_.graphics.beginFill(0,0);
               _loc5_.graphics.drawRect(_loc4_.x,_loc4_.y,_loc4_.width,_loc4_.height);
               _loc5_.graphics.endFill();
               MovieClip(param1).addChild(_loc5_);
            }
            if(!param1.hasEventListener(MouseEvent.MOUSE_OVER))
            {
               param1.addEventListener(MouseEvent.MOUSE_OVER,gjNsOver);
               param1.addEventListener(MouseEvent.MOUSE_OUT,gjNsOut);
            }
         }
         if(gjNsClicks[param1] != null)
         {
            param1.removeEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
            delete gjNsClicks[param1];
         }
         if(param2 != null)
         {
            gjNsClicks[param1] = param2;
            param1.addEventListener(MouseEvent.CLICK,param2);
         }
      }

      private static function gjNsOver(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.totalFrames >= 2 && gjNsClicks[_loc2_] != null)
         {
            _loc2_.gotoAndStop(2);
         }
      }

      private static function gjNsOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null)
         {
            _loc2_.gotoAndStop(1);
         }
      }

      // Ninja Sage's RewardScrollPane, as far as the screens here use it: reward icons in a row.
      private static function gjNsRewards(param1:DisplayObjectContainer, param2:Array, param3:int, param4:int) : void
      {
         var _loc5_:int = 0;
         var _loc6_:MovieClip = null;
         var _loc7_:int = 0;
         if(param1 == null)
         {
            return;
         }
         while(param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
         // one row, centred in the 365 wide pane Ninja Sage gives its RewardScrollPane
         _loc7_ = Math.min(param2.length,param4);
         for(_loc5_ = 0; _loc5_ < _loc7_; _loc5_++)
         {
            _loc6_ = new MovieClip();
            _loc6_.graphics.beginFill(0,0.25);
            _loc6_.graphics.drawRoundRect(0,0,param3,param3,10,10);
            _loc6_.graphics.endFill();
            _loc6_.x = (365 - (_loc7_ * param3 + (_loc7_ - 1) * 10)) / 2 + _loc5_ * (param3 + 10);
            param1.addChild(_loc6_);
            gjDealsIcon(param2[_loc5_],_loc6_,param3);
            if(param2[_loc5_].name != null)
            {
               Main.showDynamicTooltip(_loc6_,"<font size='14'>" + String(param2[_loc5_].name) + "</font>");
            }
         }
      }

      // ---- Event Menu (id.ninjasage.features.EventMenu; GjUi.events, server App\Game\Ui\NsEventMenu) ----
      // Seasonal Events a page each (name, text, dates, Start), Main Events and Main Features eight
      // icons a page. An entry opens a window of App\Game\Ui ("gjui:<key>") or a game panel ("side").
      private static const GJ_NS_MENU_TABS:Array = [{
         "id":"seasonal",
         "button":"seasonal",
         "name":"Seasonal Events"
      },{
         "id":"event:permanent",
         "button":"mainevent",
         "name":"Main Events"
      },{
         "id":"features",
         "button":"mainfeature",
         "name":"Main Features"
      }];

      private static var gjNsMenuMc:MovieClip = null;

      private static var gjNsMenuData:Object = null;

      private static var gjNsMenuTab:String = "seasonal";

      private static var gjNsMenuPage:int = 1;

      private static var gjNsMenuPages:int = 1;

      private static var gjNsMenuEntry:Dictionary = new Dictionary();

      private static var gjNsMenuImg:Loader = null;

      public static function gjNsEventMenu() : void
      {
         gjNsScreenOpen("EventMenu",gjNsMenuReady);
      }

      private static function gjNsMenuReady(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         var _loc3_:* = null;
         gjNsMenuMc = param1;
         gjNsMenuData = null;
         gjNsMenuEntry = new Dictionary();
         if(gjNsChild(param1,"mainFeatureMC") != null)
         {
            gjNsChild(param1,"mainFeatureMC").visible = false;
         }
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         for each(_loc2_ in GJ_NS_MENU_TABS)
         {
            _loc3_ = gjNsChild(param1,"btn_" + _loc2_.button);
            if(_loc3_ == null)
            {
               continue;
            }
            if(gjNsChild(_loc3_,"txt") != null)
            {
               gjNsChild(_loc3_,"txt").text = _loc2_.name;
            }
            gjNsMenuEntry[_loc3_] = _loc2_;
            _loc3_.buttonMode = true;
            _loc3_.mouseChildren = false;
            _loc3_.addEventListener(MouseEvent.CLICK,gjNsMenuTabClick);
            _loc3_.addEventListener(MouseEvent.MOUSE_OVER,gjNsMenuTabOver);
            _loc3_.addEventListener(MouseEvent.MOUSE_OUT,gjNsMenuTabOut);
         }
         for each(_loc3_ in [gjNsChild(gjNsChild(param1,"seasonalDetailMC"),"pageMC"),gjNsChild(gjNsChild(param1,"mainFeatureMC"),"pageMC")])
         {
            gjNsButton(gjNsChild(_loc3_,"btn_prev"),gjNsMenuTurn);
            gjNsButton(gjNsChild(_loc3_,"btn_next"),gjNsMenuTurn);
         }
         gjNsMenuShow();
         Main.amfClient.service("GjUi.events",[Account.getAccountSessionKey()],gjNsMenuOnData);
      }

      private static function gjNsMenuOnData(param1:Object) : void
      {
         try
         {
            gjNsMenuOnDataDo(param1);
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsMenuOnData: " + e.message);
         }
      }

      private static function gjNsMenuOnDataDo(param1:Object) : void
      {
         if(gjNsMenuMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The events are not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsMenuData = param1.events;
         gjNsMenuTab = gjNsMenuList("seasonal").length > 0 ? "seasonal" : "features";
         gjNsMenuPage = 1;
         gjNsMenuShow();
      }

      private static function gjNsMenuList(param1:String) : Array
      {
         return gjNsMenuData != null && gjNsMenuData[param1] is Array ? gjNsMenuData[param1] as Array : [];
      }

      // EventMenu.selectTab
      private static function gjNsMenuShow() : void
      {
         var _loc1_:MovieClip = gjNsMenuMc;
         var _loc2_:Array = gjNsMenuList(gjNsMenuTab);
         var _loc3_:int = gjNsMenuTab == "seasonal" ? 1 : 8;
         var _loc4_:Object = null;
         var _loc5_:* = null;
         if(_loc1_ == null)
         {
            return;
         }
         for each(_loc4_ in GJ_NS_MENU_TABS)
         {
            _loc5_ = gjNsChild(_loc1_,"btn_" + _loc4_.button);
            if(_loc5_ is MovieClip)
            {
               MovieClip(_loc5_).gotoAndStop(_loc4_.id == gjNsMenuTab ? 3 : 1);
            }
            if(_loc4_.id == gjNsMenuTab && gjNsChild(_loc1_,"txt_title") != null)
            {
               gjNsChild(_loc1_,"txt_title").text = _loc4_.name;
            }
         }
         gjNsMenuPages = Math.max(1,Math.ceil(_loc2_.length / _loc3_));
         gjNsMenuPage = Math.max(1,Math.min(gjNsMenuPage,gjNsMenuPages));
         if(gjNsChild(_loc1_,"mainFeatureMC") != null)
         {
            gjNsChild(_loc1_,"mainFeatureMC").visible = gjNsMenuTab != "seasonal";
         }
         if(gjNsChild(_loc1_,"seasonalDetailMC") != null)
         {
            gjNsChild(_loc1_,"seasonalDetailMC").visible = gjNsMenuTab == "seasonal";
         }
         if(gjNsMenuTab == "seasonal")
         {
            gjNsMenuSeasonal(_loc2_);
         }
         else
         {
            gjNsMenuItems(_loc2_);
         }
         _loc5_ = gjNsChild(gjNsChild(_loc1_,gjNsMenuTab == "seasonal" ? "seasonalDetailMC" : "mainFeatureMC"),"pageMC");
         if(gjNsChild(_loc5_,"txt_page") != null)
         {
            gjNsChild(_loc5_,"txt_page").text = gjNsMenuPage + "/" + gjNsMenuPages;
         }
      }

      // EventMenu.renderSeasonalUI
      private static function gjNsMenuSeasonal(param1:Array) : void
      {
         var _loc2_:* = gjNsChild(gjNsMenuMc,"seasonalDetailMC");
         var _loc3_:Object = param1.length > 0 ? param1[gjNsMenuPage - 1] : null;
         var _loc4_:* = gjNsChild(gjNsMenuMc,"imageHolder");
         if(_loc2_ == null)
         {
            return;
         }
         if(gjNsMenuImg != null)
         {
            try
            {
               gjNsMenuImg.close();
            }
            catch(e:Error)
            {
            }
            gjNsMenuImg = null;
         }
         if(_loc4_ is DisplayObjectContainer)
         {
            while(DisplayObjectContainer(_loc4_).numChildren > 0)
            {
               DisplayObjectContainer(_loc4_).removeChildAt(0);
            }
            // the event's picture (made by tools/news-art), at Ninja Sage's 1178 x 790
            if(_loc3_ != null && _loc3_.img != null && String(_loc3_.img) != "")
            {
               gjNsMenuImg = new Loader();
               gjNsMenuImg.contentLoaderInfo.addEventListener(Event.COMPLETE,gjNsMenuImgDone);
               gjNsMenuImg.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,gjNsMenuImgFail);
               DisplayObjectContainer(_loc4_).addChild(gjNsMenuImg);
               gjNsMenuImg.load(new URLRequest(gjAsset(String(_loc3_.img))));
            }
         }
         if(gjNsChild(_loc2_,"txt_eventName") != null)
         {
            gjNsChild(_loc2_,"txt_eventName").text = _loc3_ != null ? String(_loc3_.name) : (gjNsMenuData == null ? "Loading..." : "No seasonal event right now");
         }
         if(gjNsChild(_loc2_,"txt_eventDesc") != null)
         {
            gjNsChild(_loc2_,"txt_eventDesc").text = _loc3_ != null ? String(_loc3_.desc) : (gjNsMenuData == null ? "" : "Watch the news for the next one!");
         }
         if(gjNsChild(_loc2_,"txt_eventDate") != null)
         {
            gjNsChild(_loc2_,"txt_eventDate").text = _loc3_ != null ? String(_loc3_.date) : "";
         }
         if(gjNsChild(_loc2_,"btn_start") != null)
         {
            gjNsChild(_loc2_,"btn_start").visible = _loc3_ != null;
            if(_loc3_ != null)
            {
               gjNsMenuEntry[gjNsChild(_loc2_,"btn_start")] = _loc3_;
               gjNsButton(gjNsChild(_loc2_,"btn_start"),gjNsMenuStart);
            }
         }
      }

      private static function gjNsMenuImgDone(param1:Event) : void
      {
         var _loc2_:Loader = LoaderInfo(param1.target).loader;
         _loc2_.width = 1178;
         _loc2_.height = 790;
      }

      private static function gjNsMenuImgFail(param1:IOErrorEvent) : void
      {
      }

      // loads a picture (client asset path) into param1, fitted and centred in param3
      private static function gjNsLoadFit(param1:MovieClip, param2:String, param3:Rectangle) : void
      {
         var box:Rectangle = param3;
         var ld:Loader = new Loader();
         ld.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            var _loc2_:Number = Math.min(box.width / ld.width,box.height / ld.height);
            ld.scaleX = ld.scaleY = _loc2_;
            ld.x = box.x + (box.width - ld.width) / 2;
            ld.y = box.y + (box.height - ld.height) / 2;
         });
         ld.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,gjNsMenuImgFail);
         param1.addChild(ld);
         ld.load(new URLRequest(gjAsset(param2)));
      }

      // EventMenu.renderEventUI: the entry's Ninja Sage icon, or a reward icon when it has none
      private static function gjNsMenuItems(param1:Array) : void
      {
         var _loc2_:* = gjNsChild(gjNsMenuMc,"mainFeatureMC");
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:* = null;
         var _loc8_:MovieClip = null;
         var _loc9_:Rectangle = null;
         var _loc10_:Number = NaN;
         for(_loc3_ = 0; _loc3_ < 8; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc2_,"item_" + _loc3_);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc5_ = (gjNsMenuPage - 1) * 8 + _loc3_;
            _loc4_.visible = _loc5_ < param1.length;
            if(!_loc4_.visible)
            {
               continue;
            }
            _loc6_ = param1[_loc5_];
            _loc7_ = gjNsChild(_loc4_,"icon");
            _loc8_ = _loc4_.getChildByName("gjItem") as MovieClip;
            if(_loc8_ != null)
            {
               _loc4_.removeChild(_loc8_);
            }
            if(String(_loc6_.icon) != "" && _loc7_ is MovieClip)
            {
               MovieClip(_loc7_).visible = true;
               MovieClip(_loc7_).gotoAndStop(String(_loc6_.icon));
            }
            else
            {
               if(_loc7_ != null)
               {
                  // a picture of our own (entry "img") or a reward icon, centred in the icon's box;
                  // the box measured on the icon's first frame, so a card does not take the size of
                  // the Ninja Sage icon the page before left in its slot
                  if(_loc7_ is MovieClip)
                  {
                     MovieClip(_loc7_).gotoAndStop(1);
                  }
                  _loc9_ = DisplayObject(_loc7_).getBounds(_loc4_);
                  if(_loc9_.width < 10 || _loc9_.height < 10)
                  {
                     _loc9_ = new Rectangle(_loc7_.x - 32,_loc7_.y - 32,64,64);
                  }
                  // as big as Ninja Sage's own icons on these cards (the first frame alone drew our
                  // pictures smaller): at most about half the card's width, standing on the card's
                  // name ("txt") so it never covers it
                  // (the card is its unnamed background shape: its name field is wider than it)
                  var cardBox:Rectangle = DisplayObject(_loc4_).getBounds(_loc4_);
                  for(var ci:int = 0; ci < DisplayObjectContainer(_loc4_).numChildren; ci++)
                  {
                     if(DisplayObjectContainer(_loc4_).getChildAt(ci).name.indexOf("instance") == 0)
                     {
                        cardBox = DisplayObjectContainer(_loc4_).getChildAt(ci).getBounds(_loc4_);
                        break;
                     }
                  }
                  var nameBox:Rectangle = gjNsChild(_loc4_,"txt") is DisplayObject ? DisplayObject(gjNsChild(_loc4_,"txt")).getBounds(_loc4_) : null;
                  var foot:Number = nameBox != null ? nameBox.y + 2 : _loc9_.bottom;
                  _loc10_ = Math.min(cardBox.width * 0.5,foot - (cardBox.y + cardBox.height * 0.08));
                  _loc9_ = new Rectangle(cardBox.x + cardBox.width / 2 - _loc10_ / 2,foot - _loc10_,_loc10_,_loc10_);
                  _loc7_.visible = false;
                  _loc8_ = new MovieClip();
                  _loc8_.name = "gjItem";
                  _loc4_.addChildAt(_loc8_,_loc4_.getChildIndex(_loc7_));
                  if(_loc6_.img != null && String(_loc6_.img) != "")
                  {
                     gjNsLoadFit(_loc8_,String(_loc6_.img),_loc9_);
                  }
                  else
                  {
                     _loc10_ = Math.max(40,Math.min(_loc9_.width,_loc9_.height));
                     _loc8_.x = _loc9_.x + (_loc9_.width - _loc10_) / 2;
                     _loc8_.y = _loc9_.y + (_loc9_.height - _loc10_) / 2;
                     gjUiIcon({
                        "code":String(_loc6_.item),
                        "n":1
                     },_loc8_,_loc10_);
                  }
               }
            }
            gjNsMenuEntry[_loc4_] = _loc6_;
            gjNsButton(_loc4_,gjNsMenuStart,String(_loc6_.name));
         }
      }

      private static function gjNsMenuTurn(param1:MouseEvent) : void
      {
         if(param1.currentTarget.name == "btn_next" && gjNsMenuPage < gjNsMenuPages)
         {
            ++gjNsMenuPage;
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsMenuPage > 1)
         {
            --gjNsMenuPage;
         }
         gjNsMenuShow();
      }

      private static function gjNsMenuTabClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsMenuEntry[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         gjNsMenuTab = String(_loc2_.id);
         gjNsMenuPage = 1;
         gjNsMenuShow();
      }

      private static function gjNsMenuTabOver(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.currentFrame != 3)
         {
            _loc2_.gotoAndStop(2);
         }
      }

      private static function gjNsMenuTabOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.currentFrame != 3)
         {
            _loc2_.gotoAndStop(1);
         }
      }

      // EventMenu.openEventPanel: the menu closes, the entry opens
      private static function gjNsMenuStart(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsMenuEntry[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         gjNsScreenClose();
         gjNsOpenEntry(_loc2_);
      }

      public static function gjNsOpenEntry(param1:Object) : void
      {
         var _loc2_:String = String(param1.open);
         if(_loc2_.indexOf("gjui:") == 0)
         {
            if(!gjNsScreenFor(_loc2_.substr(5)))
            {
               gjUiShow(_loc2_.substr(5));
            }
         }
         else if(_loc2_ == "side" && param1.side != null)
         {
            gjOpenSide(param1.side);
         }
         else if(_loc2_ == "deals")
         {
            gjNsSpecialDeals();
         }
      }

      // ---- Welcome Event (id.ninjasage.features.WelcomeLogin; the "welcome" window of App\Game\Ui) ----
      // Seven days, each with its gift: Claim once that login day came, a tick when claimed, a
      // lock until then.
      private static var gjNsWelcomeMc:MovieClip = null;

      private static var gjNsWelcomeDays:Dictionary = new Dictionary();

      public static function gjNsWelcome() : void
      {
         gjNsScreenOpen("WelcomeLogin",gjNsWelcomeReady);
      }

      private static function gjNsWelcomeReady(param1:MovieClip) : void
      {
         gjNsWelcomeMc = param1;
         gjNsWelcomeDays = new Dictionary();
         gjNsButton(gjNsChild(param1,"closeBtn"),gjNsScreenClose);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"welcome",""],gjNsWelcomeOnData);
      }

      private static function gjNsWelcomeOnData(param1:Object) : void
      {
         try
         {
            gjNsWelcomeOnDataDo(param1);
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsWelcomeOnData: " + e.message);
         }
      }

      private static function gjNsWelcomeOnDataDo(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:* = null;
         var _loc8_:Object = null;
         var _loc9_:MovieClip = null;
         var _loc10_:Rectangle = null;
         var _loc11_:Number = NaN;
         var _loc12_:* = null;
         var _loc13_:DisplayObjectContainer = null;
         if(gjNsWelcomeMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Welcome Event is not available right now.");
            gjNsScreenClose();
            return;
         }
         _loc2_ = param1.panel.cards is Array ? param1.panel.cards : [];
         for(_loc3_ = 0; _loc3_ < 7; _loc3_++)
         {
            _loc4_ = gjNsChild(gjNsWelcomeMc,"day_" + _loc3_);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc5_ = _loc3_ < _loc2_.length ? _loc2_[_loc3_] : null;
            _loc6_ = _loc5_ != null ? String(_loc5_.badge) : "lock";
            if(gjNsChild(_loc4_,"dayTxt") != null)
            {
               gjNsChild(_loc4_,"dayTxt").text = "Day " + (_loc3_ + 1);
            }
            if(gjNsChild(_loc4_,"tick") != null)
            {
               gjNsChild(_loc4_,"tick").visible = _loc6_ == "done";
            }
            if(gjNsChild(_loc4_,"lock") != null)
            {
               gjNsChild(_loc4_,"lock").visible = _loc6_ != "done" && _loc6_ != "new";
            }
            _loc7_ = gjNsChild(_loc4_,"claimBtn");
            if(_loc7_ != null)
            {
               _loc7_.visible = _loc6_ == "new";
               gjNsWelcomeDays[_loc7_] = _loc3_;
               gjNsButton(_loc7_,gjNsWelcomeClaim,"Claim");
            }
            // the gift: Ninja Sage's NinjaSage.loadItemIcon into iconMc, its count in rewardIcon.amountTxt
            _loc8_ = _loc5_ != null && _loc5_.items is Array && _loc5_.items.length > 0 ? _loc5_.items[0] : null;
            _loc7_ = gjNsChild(_loc4_,"iconMc");
            if(_loc7_ != null && _loc8_ != null)
            {
               if(gjNsChild(gjNsChild(_loc7_,"rewardIcon"),"amountTxt") != null)
               {
                  gjNsChild(gjNsChild(_loc7_,"rewardIcon"),"amountTxt").text = int(_loc8_.n) > 1 ? "x" + int(_loc8_.n) : "";
               }
               // NinjaSage.loadItemIcon: the item in rewardIcon.iconHolder (skillIcon is for jutsu)
               if(gjNsChild(_loc7_,"skillIcon") != null)
               {
                  gjNsChild(_loc7_,"skillIcon").visible = false;
               }
               _loc12_ = gjNsChild(_loc7_,"rewardIcon");
               _loc13_ = gjNsChild(_loc12_,"iconHolder") as DisplayObjectContainer;
               if(_loc12_ != null)
               {
                  _loc12_.visible = true;
               }
               if(_loc13_ == null)
               {
                  _loc13_ = _loc7_;
               }
               _loc9_ = _loc13_.getChildByName("gjItem") as MovieClip;
               if(_loc9_ == null)
               {
                  // centred on the icon frame
                  _loc10_ = (_loc12_ != null ? _loc12_ : _loc7_).getBounds(_loc13_);
                  _loc11_ = Math.max(30,Math.min(_loc10_.width,_loc10_.height) * 0.8);
                  _loc9_ = new MovieClip();
                  _loc9_.name = "gjItem";
                  _loc9_.x = _loc10_.x + (_loc10_.width - _loc11_) / 2;
                  _loc9_.y = _loc10_.y + (_loc10_.height - _loc11_) / 2;
                  _loc13_.addChild(_loc9_);
                  gjUiIcon({
                     "code":String(_loc8_.code),
                     "n":1
                  },_loc9_,_loc11_);
               }
            }
         }
      }

      private static function gjNsWelcomeClaim(param1:MouseEvent) : void
      {
         var _loc2_:String = String(gjNsWelcomeDays[param1.currentTarget]);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"welcome","claim",_loc2_,Main.getHash("welcome" + "claim" + _loc2_),""],gjNsWelcomeOnClaim);
      }

      private static function gjNsWelcomeOnClaim(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         gjNsWelcomeOnData(param1);
      }

      // NinjaSage.loadItemIcon: an item into an icon clip of Ninja Sage art (rewardIcon.iconHolder,
      // skillIcon hidden), centred on its frame, with its count in rewardIcon.amountTxt.
      private static function gjNsItemIcon(param1:*, param2:Object) : void
      {
         var _loc3_:* = gjNsChild(param1,"rewardIcon");
         var _loc4_:DisplayObjectContainer = gjNsChild(_loc3_,"iconHolder") as DisplayObjectContainer;
         var _loc5_:MovieClip = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Number = NaN;
         if(param1 == null || param2 == null)
         {
            return;
         }
         if(gjNsChild(param1,"skillIcon") != null)
         {
            gjNsChild(param1,"skillIcon").visible = false;
         }
         if(_loc3_ != null)
         {
            _loc3_.visible = true;
         }
         if(gjNsChild(_loc3_,"amountTxt") != null)
         {
            gjNsChild(_loc3_,"amountTxt").text = int(param2.n) > 1 ? "x" + int(param2.n) : "";
         }
         if(_loc4_ == null)
         {
            _loc4_ = param1 as DisplayObjectContainer;
         }
         if(_loc4_ == null)
         {
            return;
         }
         _loc5_ = _loc4_.getChildByName("gjItem") as MovieClip;
         if(_loc5_ != null)
         {
            _loc4_.removeChild(_loc5_);
         }
         _loc6_ = DisplayObject(_loc3_ != null ? _loc3_ : param1).getBounds(_loc4_);
         _loc7_ = Math.max(30,Math.min(_loc6_.width,_loc6_.height) * 0.8);
         _loc5_ = new MovieClip();
         _loc5_.name = "gjItem";
         _loc5_.x = _loc6_.x + (_loc6_.width - _loc7_) / 2;
         _loc5_.y = _loc6_.y + (_loc6_.height - _loc7_) / 2;
         _loc4_.addChild(_loc5_);
         gjUiIcon({
            "code":String(param2.code),
            "n":1
         },_loc5_,_loc7_);
      }

      // ---- Exotic Packages (id.ninjasage.features.ExoticPackage and its ten set screens; the
      // "exotic" window of App\Game\Ui: cards with key, items, price, owned) ----
      private static const GJ_NS_EXOTIC:Array = [["SpiritOfOrientSet","spiritoforient"],["NecromancerSet","necromancer"],["TearsOfKingdomSet","tearsofkingdom"],["AncientRuinsSet","ancientruins"],["MechbuserSet","mechbuser"],["FireBeastSet","firebeast"],["NightingaleSet","nightingale"],["MonolithSet","monolith"],["HanyaoniSet","hanyaoni"],["DesertDwellerSet","desertdweller"]];

      private static var gjNsExoticMc:MovieClip = null;

      private static var gjNsExoticPage:int = 1;

      private static var gjNsExoticKey:String = null;

      private static var gjNsExoticCard:Object = null;

      private static var gjNsExoticOf:Dictionary = new Dictionary();

      public static function gjNsExotic() : void
      {
         gjNsScreenOpen("ExoticPackage",gjNsExoticReady);
      }

      private static function gjNsExoticReady(param1:MovieClip) : void
      {
         gjNsExoticMc = param1;
         gjNsExoticPage = 1;
         gjNsExoticOf = new Dictionary();
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(gjNsChild(param1,"pageMC"),"btn_next"),gjNsExoticTurn);
         gjNsButton(gjNsChild(gjNsChild(param1,"pageMC"),"btn_prev"),gjNsExoticTurn);
         gjNsExoticShow();
      }

      // ExoticPackage.changePage / initButton: five sets a page, one frame of exoticMC each
      private static function gjNsExoticShow() : void
      {
         var _loc1_:* = gjNsChild(gjNsExoticMc,"exoticMC");
         var _loc2_:int = _loc1_ is MovieClip ? MovieClip(_loc1_).totalFrames : 1;
         if(_loc1_ is MovieClip)
         {
            MovieClip(_loc1_).gotoAndStop(gjNsExoticPage);
         }
         if(gjNsChild(gjNsChild(gjNsExoticMc,"pageMC"),"txt_page") != null)
         {
            gjNsChild(gjNsChild(gjNsExoticMc,"pageMC"),"txt_page").text = gjNsExoticPage + "/" + _loc2_;
         }
         gjNsExoticButtons();
         // the page's buttons may only be built on the next frame
         if(gjNsScreen != null)
         {
            gjNsScreen.addEventListener(Event.ENTER_FRAME,gjNsExoticButtons);
         }
      }

      private static function gjNsExoticButtons(... rest) : void
      {
         var _loc2_:* = gjNsChild(gjNsChild(gjNsExoticMc,"exoticMC"),"content");
         var _loc3_:int = 0;
         var _loc4_:* = null;
         if(rest.length > 0 && gjNsScreen != null)
         {
            gjNsScreen.removeEventListener(Event.ENTER_FRAME,gjNsExoticButtons);
         }
         for(_loc3_ = 0; _loc3_ < 5; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc2_,"btn_" + _loc3_);
            if(_loc4_ != null)
            {
               gjNsExoticOf[_loc4_] = (gjNsExoticPage - 1) * 5 + _loc3_;
               gjNsButton(_loc4_,gjNsExoticOpen);
            }
         }
      }

      private static function gjNsExoticTurn(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsExoticMc,"exoticMC");
         var _loc3_:int = _loc2_ is MovieClip ? MovieClip(_loc2_).totalFrames : 1;
         if(param1.currentTarget.name == "btn_next" && gjNsExoticPage < _loc3_)
         {
            ++gjNsExoticPage;
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsExoticPage > 1)
         {
            --gjNsExoticPage;
         }
         gjNsExoticShow();
      }

      private static function gjNsExoticOpen(param1:MouseEvent) : void
      {
         var _loc2_:int = int(gjNsExoticOf[param1.currentTarget]);
         if(_loc2_ < 0 || _loc2_ >= GJ_NS_EXOTIC.length)
         {
            return;
         }
         gjNsExoticKey = GJ_NS_EXOTIC[_loc2_][1];
         gjNsScreenOpen(GJ_NS_EXOTIC[_loc2_][0],gjNsExoticSetReady);
      }

      // a set screen (NecromancerSet ...): its pieces, its price, Buy
      private static function gjNsExoticSetReady(param1:MovieClip) : void
      {
         // the set screens keep their parts one panelMC deeper (NecromancerSet: panelMC.panelMC)
         param1 = gjNsChild(param1,"panelMC") is MovieClip ? gjNsChild(param1,"panelMC") as MovieClip : param1;
         gjNsExoticMc = param1;
         gjNsExoticCard = null;
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsPayClick);
         gjNsButton(gjNsChild(param1,"getMoreBtn1"),gjNsPayClick);
         if(gjNsChild(param1,"goldMC") != null)
         {
            gjNsChild(param1,"goldMC").visible = false;
         }
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"exotic",""],gjNsExoticOnData);
      }

      private static function gjNsPayClick(param1:MouseEvent) : void
      {
         gjPay();
      }

      private static function gjNsPayGo(... rest) : void
      {
         gjPay();
      }

      private static function gjNsExoticOnData(param1:Object) : void
      {
         try
         {
            gjNsExoticOnDataDo(param1);
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsExoticOnData: " + e.message);
         }
      }

      private static function gjNsExoticOnDataDo(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:* = null;
         if(gjNsExoticMc == null || gjNsExoticKey == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Exotic Packages are not available right now.");
            gjNsScreenClose();
            return;
         }
         for each(_loc2_ in param1.panel.cards)
         {
            if(String(_loc2_.key) == gjNsExoticKey)
            {
               gjNsExoticCard = _loc2_;
            }
         }
         if(gjNsExoticCard == null)
         {
            gjNsScreenClose();
            return;
         }
         if(gjNsChild(gjNsExoticMc,"titleTxt") != null)
         {
            gjNsChild(gjNsExoticMc,"titleTxt").text = String(gjNsExoticCard.title);
         }
         if(gjNsChild(gjNsExoticMc,"tokenTxt") != null)
         {
            gjNsChild(gjNsExoticMc,"tokenTxt").text = String(Account.getAccountBalance());
         }
         if(gjNsChild(gjNsExoticMc,"goldTxt") != null)
         {
            gjNsChild(gjNsExoticMc,"goldTxt").text = String(Main.getMainChar().getGold());
         }
         _loc5_ = gjNsChild(gjNsExoticMc,"tokenMC");
         if(_loc5_ != null)
         {
            _loc5_.visible = true;
            if(gjNsChild(_loc5_,"tokenTxt") != null)
            {
               gjNsChild(_loc5_,"tokenTxt").text = gjNsExoticCard.owned == true ? "Owned" : String(int(gjNsExoticCard.price));
            }
            gjNsButton(gjNsChild(_loc5_,"tokenBuy"),gjNsExoticCard.owned == true ? null : gjNsExoticAsk);
         }
         _loc4_ = gjNsExoticCard.items is Array ? gjNsExoticCard.items : [];
         for(_loc3_ = 0; _loc3_ < 6; _loc3_++)
         {
            _loc5_ = gjNsChild(gjNsExoticMc,"icon_" + _loc3_);
            if(_loc5_ != null)
            {
               _loc5_.visible = _loc3_ < _loc4_.length;
               if(_loc5_.visible)
               {
                  gjNsItemIcon(_loc5_,_loc4_[_loc3_]);
               }
            }
         }
      }

      private static function gjNsExoticAsk(param1:MouseEvent) : void
      {
         if(gjNsExoticCard == null)
         {
            return;
         }
         Main.showConfirmation("Confirm buying " + String(gjNsExoticCard.title) + " for " + int(gjNsExoticCard.price) + " Token(s)?",gjNsExoticBuy,gjDealsNothing);
      }

      private static function gjNsExoticBuy(... rest) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"exotic","buy",gjNsExoticKey,Main.getHash("exotic" + "buy" + gjNsExoticKey),""],gjNsExoticOnBuy);
      }

      private static function gjNsExoticOnBuy(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The purchase did not go through.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         gjNsExoticOnData(param1);
      }

      // a package of the store a Ninja Sage screen sells (its Buy): the package's checkout on the
      // website (game-bridge.js PopupPurchasePackage)
      public static function gjPayPackage(param1:int) : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("PopupPurchasePackage",param1);
               return;
            }
         }
         catch(e:Error)
         {
         }
         navigateToURL(new URLRequest("/store/buy/" + param1),"_blank");
      }

      private static function gjNsEmpty(param1:*) : void
      {
         if(param1 is DisplayObjectContainer)
         {
            while(DisplayObjectContainer(param1).numChildren > 0)
            {
               DisplayObjectContainer(param1).removeChildAt(0);
            }
         }
      }

      // ---- Design Contest (id.ninjasage.features.ContestShop; the "contest" window of App\Game\Ui:
      // "weapons" / "backs" with id, name, price, currency, owned): five a page, weapon and back item
      // tabs, Buy with tokens or gold; more tokens in the store, more gold at 3.3's token exchange ----
      private static var gjNsContestMc:MovieClip = null;

      private static var gjNsContestData:Object = null;

      private static var gjNsContestTab:String = "mcWeapon";

      private static var gjNsContestPage:int = 1;

      private static var gjNsContestPick:Object = null;

      private static var gjNsContestOf:Dictionary = new Dictionary();

      public static function gjNsContest() : void
      {
         gjNsScreenOpen("ContestShop",gjNsContestReady);
      }

      private static function gjNsContestReady(param1:MovieClip) : void
      {
         var _loc2_:* = null;
         var _loc3_:int = 0;
         gjNsContestMc = param1;
         gjNsContestData = null;
         gjNsContestTab = "mcWeapon";
         gjNsContestPage = 1;
         gjNsContestOf = new Dictionary();
         gjNsButton(gjNsChild(param1,"closeBtn"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsPayClick);
         gjNsButton(gjNsChild(param1,"getMoreBtn1"),gjNsContestGold);
         gjNsButton(gjNsChild(param1,"btn_prev"),gjNsContestTurn);
         gjNsButton(gjNsChild(param1,"btn_next"),gjNsContestTurn);
         for each(var t:String in ["mcWeapon","mcBackItem"])
         {
            _loc2_ = gjNsChild(param1,t);
            if(_loc2_ is MovieClip)
            {
               MovieClip(_loc2_).buttonMode = true;
               MovieClip(_loc2_).mouseChildren = false;
               _loc2_.addEventListener(MouseEvent.CLICK,gjNsContestTabClick);
               _loc2_.addEventListener(MouseEvent.MOUSE_OVER,gjNsContestTabOver);
               _loc2_.addEventListener(MouseEvent.MOUSE_OUT,gjNsContestTabOut);
            }
         }
         gjNsContestTabs();
         for(_loc3_ = 0; _loc3_ < 5; _loc3_++)
         {
            if(gjNsChild(param1,"item_" + _loc3_) != null)
            {
               gjNsChild(param1,"item_" + _loc3_).visible = false;
            }
         }
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"contest",""],gjNsContestOnData);
      }

      // frame 3 marks the open tab, frame 2 the one under the mouse (ContestShop.over / out)
      private static function gjNsContestTabs() : void
      {
         var _loc1_:* = null;
         for each(var t:String in ["mcWeapon","mcBackItem"])
         {
            _loc1_ = gjNsChild(gjNsContestMc,t);
            if(_loc1_ is MovieClip)
            {
               MovieClip(_loc1_).gotoAndStop(t == gjNsContestTab ? 3 : 1);
            }
         }
      }

      private static function gjNsContestTabClick(param1:MouseEvent) : void
      {
         gjNsContestTab = String(param1.currentTarget.name);
         gjNsContestPage = 1;
         gjNsContestTabs();
         gjNsContestShow();
      }

      private static function gjNsContestTabOver(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.name != gjNsContestTab)
         {
            _loc2_.gotoAndStop(2);
         }
      }

      private static function gjNsContestTabOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.name != gjNsContestTab)
         {
            _loc2_.gotoAndStop(1);
         }
      }

      private static function gjNsContestOnData(param1:Object) : void
      {
         if(gjNsContestMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Design Contest shop is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsContestData = param1.panel;
         gjNsContestShow();
      }

      private static function gjNsContestList() : Array
      {
         var _loc1_:* = null;
         if(gjNsContestData != null)
         {
            _loc1_ = gjNsContestTab == "mcWeapon" ? gjNsContestData.weapons : gjNsContestData.backs;
         }
         return _loc1_ is Array ? _loc1_ as Array : [];
      }

      // ContestShop.loadItem: five a page, each with its gold or token price, "Owned" once owned
      private static function gjNsContestShow() : void
      {
         var _loc1_:Array = gjNsContestList();
         var _loc2_:int = 0;
         var _loc3_:* = null;
         var _loc4_:Object = null;
         var _loc5_:Boolean = false;
         var _loc6_:* = null;
         var _loc7_:int = Math.max(1,Math.ceil(_loc1_.length / 5));
         if(gjNsContestMc == null)
         {
            return;
         }
         gjNsContestPage = Math.max(1,Math.min(gjNsContestPage,_loc7_));
         gjNsSetText(gjNsChild(gjNsContestMc,"tokenTxt"),String(Account.getAccountBalance()));
         gjNsSetText(gjNsChild(gjNsContestMc,"goldTxt"),String(Main.getMainChar().getGold()));
         gjNsSetText(gjNsChild(gjNsContestMc,"txt_page"),gjNsContestPage + "/" + _loc7_);
         for(_loc2_ = 0; _loc2_ < 5; _loc2_++)
         {
            _loc3_ = gjNsChild(gjNsContestMc,"item_" + _loc2_);
            if(_loc3_ == null)
            {
               continue;
            }
            _loc4_ = (gjNsContestPage - 1) * 5 + _loc2_ < _loc1_.length ? _loc1_[(gjNsContestPage - 1) * 5 + _loc2_] : null;
            _loc3_.visible = _loc4_ != null;
            if(_loc4_ == null)
            {
               continue;
            }
            gjNsContestOf[_loc3_] = _loc4_;
            _loc5_ = String(_loc4_.currency) == "gold";
            gjNsFitText(gjNsChild(_loc3_,"itemName"),String(_loc4_.name));
            _loc6_ = gjNsChild(_loc3_,"tokenMC");
            if(_loc6_ != null)
            {
               _loc6_.visible = !_loc5_;
               gjNsSetText(gjNsChild(_loc6_,"tokenTxt"),String(_loc4_.price));
               gjNsButton(gjNsChild(_loc6_,"tokenBuy"),_loc5_ || _loc4_.owned == true ? null : gjNsContestAsk,"Buy");
            }
            _loc6_ = gjNsChild(_loc3_,"goldMC");
            if(_loc6_ != null)
            {
               _loc6_.visible = _loc5_;
               gjNsSetText(gjNsChild(_loc6_,"goldTxt"),String(_loc4_.price));
               gjNsButton(gjNsChild(_loc6_,"goldBuy"),!_loc5_ || _loc4_.owned == true ? null : gjNsContestAsk,"Buy");
            }
            _loc6_ = gjNsChild(_loc3_,"ownedTxt");
            if(_loc6_ != null)
            {
               _loc6_.visible = _loc4_.owned == true;
               gjNsSetText(_loc6_,"Owned");
            }
            try
            {
               MovieClip(gjNsPath(_loc3_,"rewardIcon.colorType")).gotoAndStop("special");
            }
            catch(e:Error)
            {
            }
            gjNsItemIcon(_loc3_,{
               "code":String(_loc4_.id),
               "n":1
            });
         }
      }

      private static function gjNsContestAsk(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = param1.currentTarget as DisplayObject;
         while(_loc2_ != null && gjNsContestOf[_loc2_] == null)
         {
            _loc2_ = _loc2_.parent;
         }
         if(_loc2_ == null)
         {
            return;
         }
         gjNsContestPick = gjNsContestOf[_loc2_];
         Main.showConfirmation("Are you sure that you want to buy " + String(gjNsContestPick.name) + " for " + int(gjNsContestPick.price) + (String(gjNsContestPick.currency) == "gold" ? " Gold?" : " Tokens?"),gjNsContestBuy,gjDealsNothing);
      }

      private static function gjNsContestBuy(... rest) : void
      {
         var _loc2_:String = null;
         if(gjNsContestPick == null)
         {
            return;
         }
         _loc2_ = String(gjNsContestPick.id);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"contest","buy",_loc2_,Main.getHash("contest" + "buy" + _loc2_),""],gjNsContestOnBuy);
      }

      private static function gjNsContestOnBuy(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The purchase did not go through.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         gjNsContestOnData(param1);
      }

      private static function gjNsContestTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjNsContestList().length / 5));
         if(param1.currentTarget.name == "btn_next" && gjNsContestPage < _loc2_)
         {
            ++gjNsContestPage;
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsContestPage > 1)
         {
            --gjNsContestPage;
         }
         gjNsContestShow();
      }

      // the second "get more": gold, from 3.3's token exchange (it opens over the map)
      private static function gjNsContestGold(param1:MouseEvent) : void
      {
         gjNsScreenClose();
         Main.gotoTokenExGold();
      }

      // ---- Chunin Packages (id.ninjasage.features.ChuninPackages; the "chunin" window of App\Game\Ui:
      // "chunin" items / price / owned, "ancestor" items / price / id): the Chunin Package for tokens,
      // the Chakra Ancestor Package in the store (its checkout, gjPayPackage) ----
      private static var gjNsChuninMc:MovieClip = null;

      private static var gjNsChuninData:Object = null;

      public static function gjNsChunin() : void
      {
         gjNsScreenOpen("ChuninPackages",gjNsChuninReady);
      }

      private static function gjNsChuninReady(param1:MovieClip) : void
      {
         gjNsChuninMc = param1;
         gjNsChuninData = null;
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsPath(param1,"chuninPackage.btn_buy"),gjNsChuninAsk);
         gjNsButton(gjNsPath(param1,"ancestorPackage.btn_buy"),gjNsChuninAncestor);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"chunin",""],gjNsChuninOnData);
      }

      private static function gjNsChuninOnData(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:* = null;
         if(gjNsChuninMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Chunin Packages are not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsChuninData = param1.panel;
         for each(var p:Array in [["chuninPackage","chunin",3],["ancestorPackage","ancestor",4]])
         {
            _loc3_ = gjNsChuninData[p[1]] != null && gjNsChuninData[p[1]].items is Array ? gjNsChuninData[p[1]].items as Array : [];
            for(_loc2_ = 0; _loc2_ < int(p[2]); _loc2_++)
            {
               _loc4_ = gjNsPath(gjNsChuninMc,p[0] + ".rewardMC.iconMC" + _loc2_);
               if(_loc4_ != null)
               {
                  _loc4_.visible = _loc2_ < _loc3_.length;
                  if(_loc4_.visible)
                  {
                     gjNsItemIcon(_loc4_,{
                        "code":String(_loc3_[_loc2_]),
                        "n":1
                     });
                  }
               }
            }
         }
         // the Ancestor's price is the store's (Ninja Sage's "Rp 49.000")
         if(gjNsChuninData.ancestor != null)
         {
            gjNsSetText(gjNsPath(gjNsChuninMc,"ancestorPackage.btn_buy.txt"),String(gjNsChuninData.ancestor.price));
         }
      }

      private static function gjNsChuninAsk(param1:MouseEvent) : void
      {
         if(gjNsChuninData == null || gjNsChuninData.chunin == null)
         {
            return;
         }
         if(gjNsChuninData.chunin.owned == true)
         {
            gjNsInfo("You already have the Chunin Package.");
            return;
         }
         Main.showConfirmation("Confirm buying Chunin Packages for " + int(gjNsChuninData.chunin.price) + " Tokens?",gjNsChuninBuy,gjDealsNothing);
      }

      private static function gjNsChuninBuy(... rest) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"chunin","buy","chunin",Main.getHash("chunin" + "buy" + "chunin"),""],gjNsChuninOnBuy);
      }

      private static function gjNsChuninOnBuy(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The purchase did not go through.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         gjNsChuninOnData(param1);
      }

      private static function gjNsChuninAncestor(param1:MouseEvent) : void
      {
         if(gjNsChuninData == null || gjNsChuninData.ancestor == null || int(gjNsChuninData.ancestor.id) <= 0)
         {
            gjNsInfo("The Chakra Ancestor Package is not on sale right now.");
            return;
         }
         gjPayPackage(int(gjNsChuninData.ancestor.id));
      }

      // ---- Package sale (id.ninjasage.features.ElementalArsPackage, opened by the HUD's package
      // button; the "packages" window of App\Game\Ui: title, date, packages with name / price / id /
      // rewards / names / outfits per gender): the outfit on Ninja Sage's model, jutsu and pet
      // previews, the contents; Buy opens the package's checkout in the store ----
      private static var gjNsPkgMc:MovieClip = null;

      private static var gjNsPkgData:Object = null;

      private static var gjNsPkgSel:int = 0;

      private static var gjNsPkgSet:int = 0;

      private static var gjNsPkgGender:int = 0;

      private static var gjNsPkgPetMc:MovieClip = null;

      // ElementalArsPackage.tabButton: the piece shown by each icon
      private static const GJ_NS_PKG_TABS:Array = [["mcHairstyle","hair"],["mcSet","set"],["mcBackItem","back"],["mcWeapon","weapon"],["mcAccessory","accessory"],["mcPet","pet"]];

      public static function gjNsPackages() : void
      {
         gjNsScreenOpen("ElementalArsPackage",gjNsPkgReady);
      }

      private static function gjNsPkgReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = null;
         gjNsPkgMc = param1;
         gjNsPkgData = null;
         gjNsPkgSel = 0;
         gjNsPkgSet = 0;
         gjNsPkgPetMc = null;
         gjNsPkgGender = int(Main.getMainChar().getGender());
         for each(var p:String in ["previewSkill","previewPet","previewIdle","mcBasicAtk","mcAnimation"])
         {
            if(gjNsChild(param1,p) != null)
            {
               gjNsChild(param1,p).visible = false;
            }
         }
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            if(gjNsChild(param1,"item_" + _loc2_) != null)
            {
               gjNsChild(param1,"item_" + _loc2_).visible = false;
            }
         }
         _loc3_ = gjNsChild(param1,"pet_mc");
         if(_loc3_ != null)
         {
            _loc3_.x += 60;
            _loc3_.y += 70;
         }
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"btn_buy"),gjNsPkgBuy);
         gjNsButton(gjNsPath(param1,"previewSkill.exitBtn"),gjNsPkgPreviewClose);
         gjNsButton(gjNsPath(param1,"previewSkill.replayBtn"),gjNsJutsuReplay);
         gjNsButton(gjNsPath(param1,"previewPet.exitBtn"),gjNsPkgPreviewClose);
         for(_loc2_ = 0; _loc2_ < 3; _loc2_++)
         {
            gjNsButton(gjNsChild(param1,"btn_set_" + _loc2_),gjNsPkgSetClick);
         }
         _loc3_ = gjNsChild(param1,"genderChange");
         if(_loc3_ is MovieClip)
         {
            MovieClip(_loc3_).gotoAndStop(gjNsPkgGender + 1);
            MovieClip(_loc3_).buttonMode = true;
            MovieClip(_loc3_).mouseChildren = false;
            _loc3_.addEventListener(MouseEvent.CLICK,gjNsPkgGenderClick);
         }
         gjNsPkgFit();
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"packages",""],gjNsPkgOnData);
      }

      // the screen fitted to its board (its hidden previews are bigger), or to a preview while one is open
      private static function gjNsPkgFit(param1:DisplayObject = null) : void
      {
         if(param1 != null)
         {
            gjNsScreenFitParts([param1]);
            return;
         }
         gjNsScreenFitParts([gjNsChild(gjNsPkgMc,"txt_title"),gjNsChild(gjNsPkgMc,"btn_close"),gjNsChild(gjNsPkgMc,"btn_buy"),gjNsChild(gjNsPkgMc,"txt_packageName"),gjNsChild(gjNsPkgMc,"mcHairstyle")],0.04);
      }

      private static function gjNsPkgOnData(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = null;
         var _loc4_:Array = null;
         if(gjNsPkgMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || !(param1.panel.packages is Array) || param1.panel.packages.length == 0)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "No packages are on sale right now.");
            gjNsScreenClose();
            return;
         }
         gjNsPkgData = param1.panel;
         _loc4_ = gjNsPkgData.packages as Array;
         gjNsSetText(gjNsChild(gjNsPkgMc,"txt_title"),String(gjNsPkgData.title));
         gjNsSetText(gjNsChild(gjNsPkgMc,"txt_eventDate"),String(gjNsPkgData.date));
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            _loc3_ = gjNsChild(gjNsPkgMc,"item_" + _loc2_);
            if(_loc3_ == null)
            {
               continue;
            }
            _loc3_.visible = _loc2_ < _loc4_.length;
            if(!_loc3_.visible)
            {
               continue;
            }
            if(gjNsChild(_loc3_,"iconMc") is MovieClip)
            {
               MovieClip(gjNsChild(_loc3_,"iconMc")).gotoAndStop(_loc2_ + 1);
            }
            gjNsFitText(gjNsChild(_loc3_,"txt_packageName"),String(_loc4_[_loc2_].name));
            gjNsSetText(gjNsChild(_loc3_,"txt_packagePrice"),String(_loc4_[_loc2_].price));
            MovieClip(_loc3_).buttonMode = true;
            if(!_loc3_.hasEventListener(MouseEvent.CLICK))
            {
               _loc3_.addEventListener(MouseEvent.CLICK,gjNsPkgPick);
            }
            // ElementalArsPackage.initTooltipRightSide
            gjNsTip(gjNsChild(_loc3_,"iconMc"),String(_loc4_[_loc2_].name) + "\n\nThis package contains these following items:\n\n" + (_loc4_[_loc2_].names is Array ? (_loc4_[_loc2_].names as Array).join("\n") : ""));
         }
         gjNsPkgShow();
      }

      private static function gjNsPkgPick(param1:MouseEvent) : void
      {
         gjNsPkgSel = int(String(param1.currentTarget.name).replace("item_",""));
         gjNsPkgSet = 0;
         gjNsPkgShow();
      }

      private static function gjNsPkgSetClick(param1:MouseEvent) : void
      {
         gjNsPkgSet = int(String(param1.currentTarget.name).replace("btn_set_",""));
         gjNsPkgShow();
      }

      private static function gjNsPkgGenderClick(param1:MouseEvent) : void
      {
         gjNsPkgGender = gjNsPkgGender == 1 ? 0 : 1;
         if(param1.currentTarget is MovieClip)
         {
            MovieClip(param1.currentTarget).gotoAndStop(gjNsPkgGender + 1);
         }
         gjNsPkgShow();
      }

      // the chosen package's outfit for the shown gender: {hair, set, back, weapon, accessory, pet, skill}
      private static function gjNsPkgOutfit() : Object
      {
         var _loc1_:Object = gjNsPkgData != null ? gjNsPkgData.packages[gjNsPkgSel] : null;
         return _loc1_ != null && _loc1_.outfits != null ? _loc1_.outfits[gjNsPkgGender] : null;
      }

      // a piece of the outfit (ElementalArsPackage.setUsedOutfit: the set button's one when there are several)
      private static function gjNsPkgPiece(param1:*) : String
      {
         var _loc2_:Array = param1 as Array;
         if(_loc2_ == null || _loc2_.length == 0)
         {
            return null;
         }
         return String(_loc2_.length > 1 && gjNsPkgSet < _loc2_.length ? _loc2_[gjNsPkgSet] : _loc2_[0]);
      }

      // ElementalArsPackage.selectPackage / loadIconPreview
      private static function gjNsPkgShow() : void
      {
         var _loc1_:Object = gjNsPkgData != null ? gjNsPkgData.packages[gjNsPkgSel] : null;
         var _loc2_:Object = gjNsPkgOutfit();
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         if(_loc1_ == null || _loc2_ == null)
         {
            return;
         }
         for(_loc3_ = 0; _loc3_ < 4; _loc3_++)
         {
            gjNsSetVisible(gjNsPath(gjNsPkgMc,"item_" + _loc3_ + ".highlight"),_loc3_ == gjNsPkgSel);
         }
         gjNsFitText(gjNsChild(gjNsPkgMc,"txt_packageName"),String(_loc1_.name));
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            gjNsSetVisible(gjNsChild(gjNsPkgMc,"btn_set_" + _loc3_),_loc2_.hair is Array && _loc2_.hair.length > _loc3_ || _loc2_.set is Array && _loc2_.set.length > _loc3_);
         }
         gjNsDress(gjNsChild(gjNsPkgMc,"char_mc") as MovieClip,gjNsPkgPiece(_loc2_.hair),gjNsPkgPiece(_loc2_.set),gjNsPkgPiece(_loc2_.back),gjNsPkgPiece(_loc2_.weapon),gjNsPkgGender);
         for each(var t:Array in GJ_NS_PKG_TABS)
         {
            _loc4_ = gjNsChild(gjNsPkgMc,t[0]);
            _loc5_ = gjNsPkgPiece(_loc2_[t[1]]);
            if(_loc4_ != null)
            {
               _loc4_.visible = _loc5_ != null;
               if(_loc5_ != null)
               {
                  gjNsItemIcon(_loc4_,{
                     "code":_loc5_,
                     "n":1
                  });
               }
            }
         }
         gjNsButton(gjNsChild(gjNsPkgMc,"mcPet"),gjNsPkgPiece(_loc2_.pet) != null ? gjNsPkgPet : null);
         gjNsPkgPetShow(gjNsPkgPiece(_loc2_.pet));
         _loc6_ = _loc2_.skill is Array ? _loc2_.skill as Array : [];
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            _loc4_ = gjNsChild(gjNsPkgMc,"mcSkill" + _loc3_);
            if(_loc4_ != null)
            {
               _loc4_.visible = _loc3_ < _loc6_.length;
               gjNsButton(_loc4_,_loc4_.visible ? gjNsPkgSkill : null);
               if(_loc4_.visible)
               {
                  gjNsItemIcon(_loc4_,{
                     "code":String(_loc6_[_loc3_]),
                     "n":1
                  });
               }
            }
         }
         gjNsPkgRewards(_loc1_.rewards is Array ? _loc1_.rewards as Array : []);
      }

      private static function gjNsSetVisible(param1:*, param2:Boolean) : void
      {
         if(param1 != null)
         {
            param1.visible = param2;
         }
      }

      // the package's contents (Ninja Sage's RewardScrollPane: two a line, scrolled when they do not fit)
      private static function gjNsPkgRewards(param1:Array) : void
      {
         var _loc2_:DisplayObjectContainer = gjNsChild(gjNsPkgMc,"scrollPaneHolder") as DisplayObjectContainer;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Shape = null;
         var _loc6_:MovieClip = null;
         var _loc7_:int = 0;
         var _loc8_:Number = GJ_NS_PKG_CELL;
         if(_loc2_ == null)
         {
            return;
         }
         gjNsEmpty(_loc2_);
         _loc3_ = new Sprite();
         _loc3_.x = GJ_NS_PKG_PANE.x;
         _loc3_.y = GJ_NS_PKG_PANE.y;
         _loc2_.addChild(_loc3_);
         _loc4_ = new Sprite();
         _loc3_.addChild(_loc4_);
         _loc5_ = new Shape();
         _loc5_.graphics.beginFill(0);
         _loc5_.graphics.drawRect(0,0,GJ_NS_PKG_PANE.width,GJ_NS_PKG_PANE.height);
         _loc5_.graphics.endFill();
         _loc3_.addChild(_loc5_);
         _loc4_.mask = _loc5_;
         // the pane under the mouse wheel scrolls; a transparent floor catches the wheel between icons
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,GJ_NS_PKG_PANE.width,GJ_NS_PKG_PANE.height);
         _loc3_.graphics.endFill();
         _loc3_.addEventListener(MouseEvent.MOUSE_WHEEL,gjNsPkgScroll);
         for(_loc7_ = 0; _loc7_ < param1.length; _loc7_++)
         {
            _loc6_ = new MovieClip();
            _loc6_.graphics.beginFill(0,0.25);
            _loc6_.graphics.drawRoundRect(0,0,_loc8_,_loc8_,14,14);
            _loc6_.graphics.endFill();
            _loc6_.x = _loc7_ % 2 * GJ_NS_PKG_STEP.x;
            _loc6_.y = int(_loc7_ / 2) * GJ_NS_PKG_STEP.y;
            _loc4_.addChild(_loc6_);
            gjUiIcon({
               "code":String(param1[_loc7_]),
               "n":1
            },_loc6_,_loc8_);
         }
      }

      // the contents pane in scrollPaneHolder, a reward's box and the step between boxes
      // (ElementalArsPackage.updateRewardPane: two a line, x 105, y 110, height 515)
      private static const GJ_NS_PKG_PANE:Rectangle = new Rectangle(0,0,220,515);

      private static const GJ_NS_PKG_CELL:Number = 95;

      private static const GJ_NS_PKG_STEP:Point = new Point(105,110);

      private static function gjNsPkgScroll(param1:MouseEvent) : void
      {
         var _loc2_:Sprite = param1.currentTarget as Sprite;
         var _loc3_:Sprite = _loc2_ != null && _loc2_.numChildren > 0 ? _loc2_.getChildAt(0) as Sprite : null;
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.y = Math.max(Math.min(0,GJ_NS_PKG_PANE.height - _loc3_.height),Math.min(0,_loc3_.y + param1.delta * 20));
      }

      // the pet beside the ninja (Ninja Sage loads its icon file there)
      private static function gjNsPkgPetShow(param1:String) : void
      {
         var _loc2_:MovieClip = gjNsChild(gjNsPkgMc,"pet_mc") as MovieClip;
         var _loc3_:Object = param1 != null ? gjFindData(param1) : null;
         if(_loc2_ == null)
         {
            return;
         }
         gjNsEmpty(_loc2_);
         if(_loc3_ == null)
         {
            return;
         }
         _loc2_.scaleX = _loc2_.scaleY = 1.2;
         DynamicLoader.load("swf/pets/" + String(_loc3_.swfName) + ".swf",_loc2_,"StaticFullBody",null,true);
      }

      private static function gjNsPkgSkill(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsPkgOutfit();
         var _loc3_:* = gjNsChild(gjNsPkgMc,"previewSkill");
         var _loc4_:int = int(String(param1.currentTarget.name).replace("mcSkill",""));
         if(_loc2_ == null || _loc3_ == null || !(_loc2_.skill is Array) || _loc4_ >= _loc2_.skill.length)
         {
            return;
         }
         _loc3_.visible = true;
         gjNsPkgFit(_loc3_);
         gjNsJutsuPreview(gjNsChild(_loc3_,"skillMc") as DisplayObjectContainer,String(_loc2_.skill[_loc4_]),gjNsJutsuPreviewBox(_loc3_));
      }

      // ElementalArsPackage.loadPetAndPreview / showPreviewPet: the pet's battle clip, its moves on the buttons
      private static function gjNsPkgPet(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsPkgMc,"previewPet");
         var _loc3_:Object = gjFindData(String(gjNsPkgPiece(gjNsPkgOutfit().pet)));
         var _loc4_:MovieClip = gjNsChild(_loc2_,"petMc") as MovieClip;
         var _loc5_:int = 0;
         if(_loc2_ == null || _loc3_ == null || _loc4_ == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjNsPkgFit(_loc2_);
         _loc4_.mouseEnabled = false;
         _loc4_.mouseChildren = false;
         for each(var b:String in ["attack_01","attack_02","attack_03","attack_04","attack_05","attack_06","dodge","hit","dead"])
         {
            gjNsSetVisible(gjNsChild(_loc2_,b),false);
         }
         gjNsEmpty(_loc4_);
         _loc4_.scaleX = _loc4_.scaleY = 1.2;
         gjNsPkgPetMc = null;
         DynamicLoader.load("swf/pets/" + String(_loc3_.swfName) + ".swf",_loc4_,String(_loc3_.clsName),gjNsPkgPetLoaded,true);
      }

      private static function gjNsPkgPetLoaded(param1:*, param2:MovieClip) : void
      {
         var _loc3_:* = gjNsChild(gjNsPkgMc,"previewPet");
         var _loc4_:Object = {};
         var _loc5_:* = null;
         var _loc6_:int = 0;
         gjNsPkgPetMc = param2 != null && param2.numChildren > 0 ? param2.getChildAt(0) as MovieClip : null;
         if(_loc3_ == null || gjNsPkgPetMc == null)
         {
            return;
         }
         for each(var l:* in gjNsPkgPetMc.currentLabels)
         {
            _loc4_[String(l.name)] = true;
         }
         for(_loc6_ = 1; _loc6_ <= 6; _loc6_++)
         {
            _loc5_ = gjNsChild(_loc3_,"attack_0" + _loc6_);
            if(_loc5_ != null && _loc4_["attack_0" + _loc6_])
            {
               _loc5_.visible = true;
               gjNsButton(_loc5_,gjNsPkgPetMove,"Skill " + _loc6_);
            }
         }
         for each(var m:Array in [["dodge","Dodge"],["hit","Hit"],["dead","Dead"]])
         {
            _loc5_ = gjNsChild(_loc3_,m[0]);
            if(_loc5_ != null && _loc4_[m[0]])
            {
               _loc5_.visible = true;
               gjNsButton(_loc5_,gjNsPkgPetMove,m[1]);
            }
         }
         if(_loc4_["standby"])
         {
            gjNsPkgPetMc.gotoAndPlay("standby");
         }
      }

      private static function gjNsPkgPetMove(param1:MouseEvent) : void
      {
         if(gjNsPkgPetMc != null)
         {
            gjNsPkgPetMc.gotoAndPlay(String(param1.currentTarget.name));
         }
      }

      private static function gjNsPkgPreviewClose(param1:MouseEvent) : void
      {
         gjNsJutsuPreviewStop();
         gjNsEmpty(gjNsPath(gjNsPkgMc,"previewPet.petMc"));
         gjNsPkgPetMc = null;
         gjNsSetVisible(gjNsChild(gjNsPkgMc,"previewSkill"),false);
         gjNsSetVisible(gjNsChild(gjNsPkgMc,"previewPet"),false);
         gjNsPkgFit();
      }

      private static function gjNsPkgBuy(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsPkgData != null ? gjNsPkgData.packages[gjNsPkgSel] : null;
         if(_loc2_ == null || int(_loc2_.id) <= 0)
         {
            return;
         }
         gjPayPackage(int(_loc2_.id));
      }

      // an outfit on Ninja Sage's character model (its OutfitManager.fillOutfit): 3.3's own assets
      // load the pieces (Asset: costume parts, weapon, back item; the hair's file as Character
      // .changeHair does), with the player's face, skin and hair colours
      private static function gjNsDress(param1:MovieClip, param2:String, param3:String, param4:String, param5:String, param6:int) : void
      {
         var _loc7_:* = Main.getMainChar();
         var _loc8_:Number = Number(_loc7_.getSkinColor());
         var _loc9_:* = null;
         var _loc10_:Object = null;
         if(param1 == null)
         {
            return;
         }
         try
         {
            Main.graphicController.setupFace(param1,_loc7_.getFace(),_loc8_);
         }
         catch(e:Error)
         {
         }
         for each(var part:String in Data.getBodyPartArr().concat(["skirt"]))
         {
            _loc9_ = gjNsChild(param1,part);
            if(_loc9_ is DisplayObjectContainer && param3 != null)
            {
               gjNsEmpty(_loc9_);
               if(part != "skirt" || param6 == 1)
               {
                  _loc9_.addChild(Main.asset.getBodyPart(param3,param6,part,_loc8_));
               }
            }
         }
         _loc9_ = gjNsChild(param1,"weapon");
         if(_loc9_ is DisplayObjectContainer)
         {
            gjNsEmpty(_loc9_);
            if(param5 != null)
            {
               _loc9_.addChild(Main.asset.getWeaponGraphic(param5,int(_loc7_.getCharacterId()),int(Math.random() * 8999 + 1000)));
            }
         }
         _loc9_ = gjNsChild(param1,"back");
         if(_loc9_ is DisplayObjectContainer)
         {
            gjNsEmpty(_loc9_);
            if(param4 != null)
            {
               _loc9_.addChild(Main.asset.getBackItemGraphic(param4));
            }
         }
         _loc10_ = param2 != null ? gjFindData(param2) : null;
         // a hair's data id ("hair36002"), or the file the ninja wears (Character.getHair: "hair_01_0",
         // DataParser adds "hair_" to the server's "01_0")
         var hairSwf:String = _loc10_ != null ? String(_loc10_.swfName) : (param2 != null && /^(hair_)?\d+_[01]$/.test(param2) ? param2.replace(/^hair_/,"") : null);
         for each(var h:Array in [["head.hair","hair"],["back_hair","back_hair"]])
         {
            _loc9_ = gjNsPath(param1,h[0]);
            if(_loc9_ is MovieClip)
            {
               gjNsEmpty(_loc9_);
               if(hairSwf != null && (h[1] == "hair" || param6 == 1))
               {
                  DynamicLoader.load("swf/items/hair_" + hairSwf + ".swf",_loc9_ as MovieClip,h[1],gjNsDressHair,true);
               }
            }
         }
      }

      // the player's hair colours on a hair that loaded (Character.cloneHead)
      private static function gjNsDressHair(param1:*, param2:MovieClip) : void
      {
         var _loc3_:Array = Main.getMainChar().getHairColor();
         var _loc4_:MovieClip = param2 != null && param2.numChildren > 0 ? param2.getChildAt(0) as MovieClip : null;
         if(_loc4_ == null || _loc3_ == null)
         {
            return;
         }
         try
         {
            GF.changeColor(_loc4_["hair_color_1"],_loc3_[0]);
            GF.changeColor(_loc4_["hair_color_2"],_loc3_[1]);
         }
         catch(e:Error)
         {
         }
      }

      // ---- Encyclopedia (Ninja Sage Panels.Encyclopedia: Items, Skills, NPCs, Pets, Enemies and
      // Effects; the building of its village, Event Menu > Main Features here). The screens are cut out
      // of NinjaSage.swf (tools/ninjasage/core_panels.py; EncyclopediaEffect is a screen file of its
      // own) and show this game's data: every item, jutsu, pet and enemy of the data library; the NPCs,
      // the buffs and debuffs and the battlefields come from the "encyclopedia" window of App\Game\Ui
      // (gamedata ns/encyclopedia.json). The Enemies screen fights up to three enemies as a practice
      // battle that pays nothing (Ninja Sage's TEST_MATCH) ----
      private static const GJ_ENCY_ITEM_TABS:Array = ["mcWeapon","mcHairstyle","mcSet","mcBackItem","mcAccessory","mcMaterials","mcEssentials"];

      // Encyclopedia_Skills.setElementCategory: its ten tabs (the jutsu's "type" in the data library)
      private static const GJ_ENCY_ELEMENTS:Array = [["wind","Wind"],["fire","Fire"],["lightning","Lightning"],["earth","Earth"],["water","Water"],["taijutsu","Taijutsu"],["genjutsu","Genjutsu"],["talent","Talent"],["special","Special Class"],["senjutsu","Senjutsu"]];

      // the frames of the Skills screen's type icon
      private static const GJ_ENCY_TYPE_FRAME:Object = {"wind":1,"fire":2,"lightning":3,"earth":4,"water":5,"taijutsu":6,"genjutsu":7};

      private static const GJ_ENCY_BUFF_CATS:Array = ["All","Offense","Defense","Hybrid"];

      private static const GJ_ENCY_DEBUFF_CATS:Array = ["All","Offense","Defense","Control","Hybrid"];

      private static var gjEncyData:Object = null;

      private static var gjEncyMc:MovieClip = null;

      private static var gjEncyPm:MovieClip = null;

      private static var gjEncyAll:Array = [];

      private static var gjEncyList:Array = [];

      private static var gjEncyPage:int = 1;

      private static var gjEncyPer:int = 12;

      private static var gjEncyTab:String = "";

      private static var gjEncyShowFn:Function = null;

      private static var gjEncyCells:Dictionary = new Dictionary(true);

      private static var gjEncyClicks:Dictionary = new Dictionary(true);

      private static var gjEncySel:Object = null;

      private static var gjEncyLook:Object = null;

      private static var gjEncyByDesc:Boolean = false;

      private static var gjEncyTicker:Sprite = null;

      private static var gjEncyAnim:MovieClip = null;

      private static var gjEncyRange:Object = null;

      private static var gjEncyLast:int = -1;

      private static var gjEncyFoes:Array = [];

      private static var gjEncyBg:String = "";

      private static var gjEncyBgPick:String = "";

      private static var gjEncyBgPage:int = 1;

      private static var gjEncyLevel:int = 1;

      private static var gjEncyLevelPick:int = 1;

      // the practice battle's enemy multiplier: armed when it starts, live in that battle only
      private static var gjEncyPractice:Number = 0;

      private static var gjEncyPracticeLive:Number = 0;

      private static var gjEncyPracticeDone:Boolean = true;

      private static var gjEncyEffTab:String = "buff";

      private static var gjEncyEffCat:int = 0;

      public static function gjNsEncy(... rest) : void
      {
         gjEncyOpen("Encyclopedia",gjEncyMainReady);
      }

      // a screen of the Encyclopedia, the window's data first (once)
      private static function gjEncyOpen(param1:String, param2:Function) : void
      {
         var ready:Function = param2;
         gjEncyStop();
         gjNsScreenOpen(param1,function(param3:MovieClip):void
         {
            var mc:MovieClip = param3;
            gjEncyMc = mc;
            gjEncyCells = new Dictionary(true);
            gjEncySel = null;
            gjNsScreenFitStage(mc);
            if(gjEncyData != null)
            {
               ready(mc);
               return;
            }
            Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"encyclopedia","ns"],function(param4:Object):void
            {
               if(gjEncyMc != mc)
               {
                  return;
               }
               if(param4 == null || String(param4.status) != "1" || param4.panel == null || param4.panel.ns == null)
               {
                  gjNsInfo(param4 != null && param4.error ? String(param4.error) : "The Encyclopedia is not available right now.");
                  gjNsScreenClose();
                  return;
               }
               gjEncyData = param4.panel.ns;
               try
               {
                  ready(mc);
               }
               catch(e:Error)
               {
                  gjNsScreenFailed("gjEncy: " + e.message);
               }
            });
         },param1 != "EncyclopediaEffect");
      }

      // Encyclopedia: its six books
      private static function gjEncyMainReady(param1:MovieClip) : void
      {
         gjNsButton(gjNsChild(param1,"btn_close"),gjEncyClose);
         for each(var n:String in ["Items","Skills","Npc","Pets","Enemy","Effect"])
         {
            gjNsButton(gjNsChild(param1,"btn_Encyclopedia_" + n),gjEncyGo);
         }
      }

      private static function gjEncyGo(param1:MouseEvent) : void
      {
         var _loc2_:String = String(param1.currentTarget.name);
         if(_loc2_ == "btn_Encyclopedia_Items")
         {
            gjEncyOpen("Encyclopedia_Items",gjEncyItemsReady);
         }
         else if(_loc2_ == "btn_Encyclopedia_Skills")
         {
            gjEncyOpen("Encyclopedia_Skills",gjEncySkillsReady);
         }
         else if(_loc2_ == "btn_Encyclopedia_Npc")
         {
            gjEncyOpen("Encyclopedia_Npc",gjEncyNpcReady);
         }
         else if(_loc2_ == "btn_Encyclopedia_Pets")
         {
            gjEncyOpen("Encyclopedia_Pets",gjEncyPetsReady);
         }
         else if(_loc2_ == "btn_Encyclopedia_Enemy")
         {
            gjEncyOpen("Encyclopedia_Enemy",gjEncyEnemyReady);
         }
         else if(_loc2_ == "btn_Encyclopedia_Effect")
         {
            gjEncyOpen("EncyclopediaEffect",gjEncyEffectReady);
         }
      }

      private static function gjEncyClose(... rest) : void
      {
         gjEncyStop();
         gjNsScreenClose();
      }

      // a book's close button: back to the books
      private static function gjEncyBack(... rest) : void
      {
         gjNsEncy();
      }

      private static function gjEncyStop() : void
      {
         if(gjEncyAnim != null)
         {
            gjEncyAnim.stop();
         }
         gjEncyAnim = null;
         gjEncyRange = null;
         gjEncyShowFn = null;
         gjNsJutsuPreviewStop();
      }

      // ---- lists: pages, search, cells ----
      private static function gjEncyPager(param1:Function) : void
      {
         var _loc2_:* = gjNsChild(gjEncyPm,"txt_goToPage");
         gjEncyShowFn = param1;
         gjNsButton(gjNsChild(gjEncyPm,"btn_prev"),gjEncyTurn);
         gjNsButton(gjNsChild(gjEncyPm,"btn_next"),gjEncyTurn);
         gjNsButton(gjNsChild(gjEncyPm,"btn_to_page"),gjEncyToPage);
         gjNsButton(gjNsChild(gjEncyPm,"btn_search"),gjEncySearch);
         gjNsButton(gjNsChild(gjEncyPm,"btn_clearSearch"),gjEncySearchClear);
         if(_loc2_ is TextField)
         {
            TextField(_loc2_).restrict = "0-9";
            TextField(_loc2_).text = "";
         }
         gjNsPvText(gjEncyPm,"txt_search","");
      }

      private static function gjEncyPages() : int
      {
         return Math.max(1,Math.ceil(gjEncyList.length / gjEncyPer));
      }

      private static function gjEncyRefresh() : void
      {
         gjEncyPage = Math.min(Math.max(1,gjEncyPage),gjEncyPages());
         gjNsPvText(gjEncyPm,"txt_page",gjEncyPage + "/" + gjEncyPages());
         if(gjEncyShowFn != null)
         {
            gjEncyShowFn();
         }
      }

      private static function gjEncyTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = gjEncyPage + (String(param1.currentTarget.name) == "btn_next" ? 1 : -1);
         if(_loc2_ >= 1 && _loc2_ <= gjEncyPages())
         {
            gjEncyPage = _loc2_;
            gjEncyRefresh();
         }
      }

      private static function gjEncyToPage(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjEncyPm,"txt_goToPage");
         var _loc3_:int = _loc2_ is TextField ? int(TextField(_loc2_).text) : 0;
         if(_loc3_ >= 1 && _loc3_ <= gjEncyPages())
         {
            gjEncyPage = _loc3_;
            gjEncyRefresh();
         }
      }

      // by name (the Skills screen: by its description too, with its filter button)
      private static function gjEncySearch(param1:MouseEvent = null) : void
      {
         var _loc2_:* = gjNsChild(gjEncyPm,"txt_search");
         var _loc3_:String = _loc2_ is TextField ? String(TextField(_loc2_).text).toLowerCase() : "";
         gjEncyList = [];
         for each(var o:Object in gjEncyAll)
         {
            if(_loc3_ == "" || String(o.name).toLowerCase().indexOf(_loc3_) >= 0 || gjEncyByDesc && String(o.text).toLowerCase().indexOf(_loc3_) >= 0)
            {
               gjEncyList.push(o);
            }
         }
         gjEncyPage = 1;
         gjEncyRefresh();
      }

      private static function gjEncySearchClear(param1:MouseEvent = null) : void
      {
         gjNsPvText(gjEncyPm,"txt_search","");
         gjNsPvText(gjEncyPm,"txt_goToPage","");
         gjEncySearch();
      }

      // an entry of the data library that is no thing of the game: a placeholder (no name of its own:
      // "wpn_695", "Coming Soon") or one the game has no file for (the window's "hidden" list,
      // App\Game\Ui\Panels\Encyclopedia::HIDDEN)
      private static function gjEncyNoEntry(param1:Object) : Boolean
      {
         var _loc2_:String = String(param1.name).toLowerCase().replace(/^\s+|\s+$/g,"");
         var _loc3_:String = String(param1.swfName != null ? param1.swfName : param1.swf_name).toLowerCase();
         if(_loc2_ == "" || _loc2_ == _loc3_ || _loc2_ == String(param1.id).toLowerCase() || _loc2_ == "coming soon" || _loc2_ == "coming coon")
         {
            return true;
         }
         return gjEncyData != null && gjEncyData.hidden is Array && (gjEncyData.hidden as Array).indexOf(String(param1.id)) >= 0;
      }

      // the list of a tab: lowest level first (data entries of developers' builds left out, as the
      // game's own dataFilter does; so are the entries that are no thing of the game)
      private static function gjEncySorted(param1:Array) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Object = {};
         for each(var o:Object in param1)
         {
            if(o == null || o.development != null && int(o.development) != 0 || o.name == null || String(o.name) == "" || _loc3_[o.id] != null || gjEncyNoEntry(o))
            {
               continue;
            }
            _loc3_[o.id] = true;
            _loc2_.push(o);
         }
         _loc2_.sort(function(param4:Object, param5:Object):int
         {
            if(int(param4.level) != int(param5.level))
            {
               return int(param4.level) < int(param5.level) ? -1 : 1;
            }
            return int(String(param4.id).replace(/\D/g,"")) - int(String(param5.id).replace(/\D/g,""));
         });
         return _loc2_;
      }

      private static function gjEncyValues(param1:Object) : Array
      {
         var _loc2_:Array = [];
         for each(var o:Object in param1)
         {
            _loc2_.push(o);
         }
         return _loc2_;
      }

      // a list cell (Ninja Sage's item box: iconMc, lvlTxt, emblemMC, nameTxt): param2 {id, name,
      // level, premium}, param4 the cell's word (the Items screen's "Owned")
      private static function gjEncyCell(param1:MovieClip, param2:Object, param3:Function, param4:String = "") : void
      {
         if(param1 == null)
         {
            return;
         }
         gjEncyCells[param1] = param2;
         gjNsEmpty(gjNsPath(param1,"iconMc.iconHolder"));
         param1.visible = param2 != null;
         if(param2 == null)
         {
            return;
         }
         gjEncyCellButton(param1,param3);
         param1.gotoAndStop(gjEncySel != null && gjEncySel.id == param2.id ? 3 : 1);
         gjNsSetVisible(gjNsChild(param1,"lockMc"),false);
         gjNsSetVisible(gjNsChild(param1,"amtTxt"),false);
         gjNsSetVisible(gjNsChild(param1,"highlight"),false);
         gjNsSetVisible(gjNsChild(param1,"emblemMC"),param2.premium == true);
         gjNsSetVisible(gjNsChild(param1,"lvlLabel"),param2.level != null);
         gjNsPvText(param1,"lvlTxt",param2.level != null ? String(param2.level) : "");
         gjNsPvText(param1,"nameTxt",param4);
         if(param2.noIcon != true)
         {
            gjEncyIcon(gjNsChild(param1,"iconMc"),param1,param2);
         }
      }

      // a cell or tab: frame 2 under the mouse, frame 3 while it is the picked one
      private static function gjEncyCellButton(param1:MovieClip, param2:Function) : void
      {
         gjNsButton(param1,param2);
         param1.removeEventListener(MouseEvent.MOUSE_OVER,gjNsOver);
         param1.removeEventListener(MouseEvent.MOUSE_OUT,gjNsOut);
         param1.addEventListener(MouseEvent.MOUSE_OVER,gjEncyCellOver);
         param1.addEventListener(MouseEvent.MOUSE_OUT,gjEncyCellOut);
      }

      private static function gjEncyCellOver(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.currentFrame != 3)
         {
            _loc2_.gotoAndStop(2);
         }
      }

      private static function gjEncyCellOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.currentFrame != 3)
         {
            _loc2_.gotoAndStop(1);
         }
      }

      // param1's parts named in param2: param3 at frame 3, the rest at frame 1
      private static function gjEncyMark(param1:*, param2:Array, param3:String) : void
      {
         for each(var n:String in param2)
         {
            if(gjNsChild(param1,n) is MovieClip)
            {
               MovieClip(gjNsChild(param1,n)).gotoAndStop(n == param3 ? 3 : 1);
            }
         }
      }

      private static function gjEncyMarkCell(param1:MovieClip) : void
      {
         for(var k:* in gjEncyCells)
         {
            if(k is MovieClip && MovieClip(k).visible)
            {
               MovieClip(k).gotoAndStop(k == param1 ? 3 : 1);
            }
         }
      }

      // the game's own icon of an entry (Toolkit.getDisplayData; enemies: their file's icon), fitted
      // to the box of Ninja Sage art, with the game's tooltip on the cell
      private static function gjEncyIcon(param1:*, param2:MovieClip, param3:Object) : void
      {
         var _loc4_:DisplayObjectContainer = gjNsChild(param1,"iconHolder") as DisplayObjectContainer;
         var _loc5_:Object = null;
         var _loc6_:Rectangle = null;
         var _loc7_:MovieClip = null;
         var _loc8_:Number = NaN;
         var _loc9_:String = String(param3.icon != null ? param3.icon : param3.id);
         if(_loc4_ == null)
         {
            _loc4_ = param1 as DisplayObjectContainer;
         }
         if(_loc4_ == null)
         {
            return;
         }
         gjNsEmpty(_loc4_);
         try
         {
            if(param3.swfIcon != null)
            {
               // bloodline and senjutsu jutsu: the icon of their file (Item.getSkillIcon)
               _loc5_ = {"mc":new MovieClip(),"tooltip":"<b>" + param3.name + "</b><br><br>" + String(param3.text)};
               Item.getSkillIcon(String(param3.swfIcon),_loc5_.mc);
            }
            else if(_loc9_.indexOf("pet") == 0 && param3.swf != null)
            {
               // a pet: the "icon" of its file (3.3's IconLoader leaves its loading clip beside it,
               // so the pair fitted small in a corner); gjEncyFit fits it when it arrives
               var petBox:MovieClip = new MovieClip();
               _loc5_ = {"mc":petBox,"tooltip":"<b>" + param3.name + "</b><br>(Pet)<br><br>" + String(param3.text)};
               gjEncyLoadClip("swf/pets/" + String(param3.swf) + ".swf","icon",function(pic:MovieClip):void
               {
                  if(pic != null)
                  {
                     petBox.addChild(pic);
                  }
               });
            }
            else
            {
               _loc5_ = _loc9_.indexOf("enemy") == 0 ? gjEnemyIcon(_loc9_) : Toolkit.getDisplayData(_loc9_);
            }
         }
         catch(e:Error)
         {
            _loc5_ = null;
         }
         if(_loc5_ == null || !(_loc5_.mc is DisplayObject))
         {
            return;
         }
         _loc6_ = DisplayObject(param1).getBounds(_loc4_);
         if(_loc6_.width < 8 || _loc6_.height < 8)
         {
            _loc6_ = gjNsRectIn(param2.getBounds(param2),param2,DisplayObject(_loc4_));
         }
         _loc8_ = Math.min(_loc6_.width,_loc6_.height) * 0.82;
         _loc7_ = new MovieClip();
         _loc7_.name = "gjItem";
         _loc7_.mouseEnabled = false;
         _loc7_.mouseChildren = false;
         _loc7_.x = _loc6_.x + (_loc6_.width - _loc8_) / 2;
         _loc7_.y = _loc6_.y + (_loc6_.height - _loc8_) / 2;
         _loc4_.addChild(_loc7_);
         _loc7_.addChild(_loc5_.mc);
         gjEncyFit(_loc5_.mc,new Rectangle(0,0,_loc8_,_loc8_),_loc9_.indexOf("skill") == 0 && int(_loc9_.substr(5)) >= 20000);
         if(_loc5_.tooltip != null && String(_loc5_.tooltip) != "" && param2 != null)
         {
            Main.showDynamicTooltip(param2,"<font size=\'14\'>" + String(_loc5_.tooltip) + "</font>");
         }
      }

      // a picture fitted into a box of its parent as it loads (gjUiIcon's way); param3: a Ninja Sage
      // jutsu icon, masked to 40 x 40
      private static function gjEncyFit(param1:DisplayObject, param2:Rectangle, param3:Boolean = false) : void
      {
         var pic:DisplayObject = param1;
         var box:Rectangle = param2;
         var nsIcon:Boolean = param3;
         var tries:int = 0;
         // the part that shows (gjVisibleBounds), measured again only when the bounds change
         var lastKey:String = "";
         var shown:Rectangle = null;
         var measured:int = 0;
         var tick:Function = function(e:Event):void
         {
            var r:Rectangle = null;
            var k:Number = NaN;
            var bkey:String = null;
            if(++tries > 600 || pic.stage == null && tries > 2)
            {
               pic.removeEventListener(Event.ENTER_FRAME,tick);
               return;
            }
            r = pic.getBounds(pic);
            if(r.width <= 0 || r.height <= 0)
            {
               return;
            }
            if(nsIcon)
            {
               r = new Rectangle(5.6,5.15,40,40.65);
            }
            else
            {
               bkey = r.toString();
               if(bkey != lastKey && measured < 20)
               {
                  lastKey = bkey;
                  measured++;
                  shown = gjVisibleBounds(pic,r);
               }
               if(shown != null)
               {
                  r = shown;
               }
            }
            k = Math.min(box.width / r.width,box.height / r.height);
            pic.scaleX = k;
            pic.scaleY = k;
            pic.x = box.x + (box.width - r.width * k) / 2 - r.x * k;
            pic.y = box.y + (box.height - r.height * k) / 2 - r.y * k;
         };
         pic.addEventListener(Event.ENTER_FRAME,tick);
      }

      // a full-body picture (an enemy's, a pet's, an NPC's) in the box of Ninja Sage art its empty
      // holder sits in, under the name at the box's top (no box found: its feet at the holder,
      // param3 x param3)
      private static function gjEncyStand(param1:MovieClip, param2:DisplayObject, param3:Number) : void
      {
         var _loc4_:Rectangle = null;
         if(param1 == null || param2 == null)
         {
            return;
         }
         gjNsEmpty(param1);
         param1.mouseEnabled = false;
         param1.mouseChildren = false;
         param1.addChild(param2);
         _loc4_ = gjEncyBox(param1);
         if(_loc4_ != null)
         {
            _loc4_ = new Rectangle(_loc4_.x + _loc4_.width * 0.08,_loc4_.y + _loc4_.height * 0.17,_loc4_.width * 0.84,_loc4_.height * 0.78);
         }
         else
         {
            _loc4_ = new Rectangle(-param3 / 2,-param3,param3,param3);
         }
         gjEncyFit(param2,_loc4_);
      }

      // the box of Ninja Sage art an empty holder sits in: the smallest unnamed part of its panel
      // around the holder (the way gjNsJutsuPreviewBox finds a popup's box), in the holder's space
      private static function gjEncyBox(param1:DisplayObject) : Rectangle
      {
         var _loc2_:DisplayObjectContainer = param1 != null ? param1.parent : null;
         var _loc3_:Rectangle = null;
         var _loc4_:Rectangle = null;
         var _loc5_:Rectangle = null;
         var _loc6_:int = 0;
         var _loc7_:DisplayObject = null;
         if(_loc2_ == null)
         {
            return null;
         }
         _loc5_ = _loc2_.getBounds(_loc2_);
         for(_loc6_ = 0; _loc6_ < _loc2_.numChildren; _loc6_++)
         {
            _loc7_ = _loc2_.getChildAt(_loc6_);
            if(_loc7_ == param1 || _loc7_.name.indexOf("instance") != 0 || !_loc7_.visible)
            {
               continue;
            }
            _loc4_ = _loc7_.getBounds(_loc2_);
            if(_loc4_.contains(param1.x,param1.y) && _loc4_.width > 80 && _loc4_.height > 80 && _loc4_.width * _loc4_.height < _loc5_.width * _loc5_.height * 0.5 && (_loc3_ == null || _loc4_.width * _loc4_.height < _loc3_.width * _loc3_.height))
            {
               _loc3_ = _loc4_;
            }
         }
         return _loc3_ == null ? null : gjNsRectIn(_loc3_,_loc2_,param1);
      }

      // a file's class (DynamicLoader, cached), or a file of Ninja Sage art and its root's child of
      // that name (param2 starting with "gj/"); param4(clip or null)
      private static function gjEncyLoadClip(param1:String, param2:String, param3:Function) : void
      {
         var cb:Function = param3;
         var holder:MovieClip = new MovieClip();
         var ld:Loader = null;
         var tries:int = 0;
         var wait:Function = null;
         if(param1.indexOf("gj/") != 0)
         {
            DynamicLoader.load(param1,holder,param2,function(param4:*, param5:MovieClip):void
            {
               var c:MovieClip = param5 != null && param5.numChildren > 0 ? param5.getChildAt(0) as MovieClip : null;
               if(c != null && c.parent != null)
               {
                  c.parent.removeChild(c);
               }
               cb(c);
            },true);
            return;
         }
         ld = new Loader();
         wait = function(e:Event):void
         {
            var c:MovieClip = gjNsChild(ld.content,param2) as MovieClip;
            if(c != null || ++tries > 40)
            {
               holder.removeEventListener(Event.ENTER_FRAME,wait);
               if(holder.parent != null)
               {
                  holder.parent.removeChild(holder);
               }
               if(c != null && c.parent != null)
               {
                  c.parent.removeChild(c);
               }
               cb(c);
            }
         };
         ld.contentLoaderInfo.addEventListener(Event.COMPLETE,function(e:Event):void
         {
            holder.addEventListener(Event.ENTER_FRAME,wait);
         });
         ld.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(e:Event):void
         {
            cb(null);
         });
         holder.alpha = 0;
         holder.addChild(ld);
         if(Main.getMainMc() != null)
         {
            Main.getMainMc().addChild(holder);
         }
         ld.load(new URLRequest(gjAsset(param1)));
      }

      // a full-body picture of a file: its StaticFullBody, else its battle clip (param2) held at its
      // first frame
      private static function gjEncyPicture(param1:String, param2:String, param3:Function) : void
      {
         var swf:String = param1;
         var cls:String = param2;
         var cb:Function = param3;
         var still:Function = function(clip:MovieClip):void
         {
            if(clip != null)
            {
               clip.gotoAndStop(1);
            }
            cb(clip);
         };
         if(swf.indexOf("swf/npc/") == 0)
         {
            // 3.3's NPC files have only the battle clip
            gjEncyLoadClip(swf,cls,still);
            return;
         }
         gjEncyLoadClip(swf,"StaticFullBody",function(pic:MovieClip):void
         {
            if(pic != null)
            {
               cb(pic);
               return;
            }
            gjEncyLoadClip(swf,cls,still);
         });
      }

      // ---- the preview popup (Ninja Sage's PreviewManager): the battle clip in its holder, a button
      // for each of its moves; a move plays once and goes back to the standby, which loops ----
      private static function gjEncyPreview(param1:*, param2:String, param3:MovieClip, param4:int) : void
      {
         var _loc5_:MovieClip = gjNsChild(param1,param2) as MovieClip;
         var _loc6_:Object = {};
         var _loc7_:* = null;
         var _loc8_:int = 0;
         if(_loc5_ == null || param3 == null)
         {
            return;
         }
         gjNsEmpty(_loc5_);
         _loc5_.mouseEnabled = false;
         _loc5_.mouseChildren = false;
         param3.scaleX = -0.7;
         param3.scaleY = 0.7;
         param3.x = 0;
         param3.y = 0;
         _loc5_.addChild(param3);
         for each(var l:* in param3.currentLabels)
         {
            _loc6_[String(l.name)] = true;
         }
         for(_loc8_ = 1; _loc8_ <= param4; _loc8_++)
         {
            _loc7_ = gjNsChild(param1,"attack_" + (_loc8_ < 10 ? "0" : "") + _loc8_);
            gjNsSetVisible(_loc7_,_loc6_["attack_" + (_loc8_ < 10 ? "0" : "") + _loc8_] == true);
            if(_loc7_ != null && _loc7_.visible)
            {
               gjNsButton(_loc7_,gjEncyMoveClick,"Skill " + _loc8_);
            }
         }
         for each(var m:Array in [["dodge","Dodge"],["hit","Hit"],["dead","Dead"]])
         {
            _loc7_ = gjNsChild(param1,m[0]);
            gjNsSetVisible(_loc7_,_loc6_[m[0]] == true);
            if(_loc7_ != null && _loc7_.visible)
            {
               gjNsButton(_loc7_,gjEncyMoveClick,m[1]);
            }
         }
         gjEncyAnim = param3;
         gjEncyRange = null;
         if(gjEncyTicker == null)
         {
            gjEncyTicker = new Sprite();
            gjEncyTicker.addEventListener(Event.ENTER_FRAME,gjEncyAnimTick);
         }
         _loc5_.parent.addChild(gjEncyTicker);
         gjEncyMove("standby");
      }

      private static function gjEncyMoveClick(param1:MouseEvent) : void
      {
         gjEncyMove(String(param1.currentTarget.name));
      }

      private static function gjEncyMove(param1:String) : void
      {
         var _loc2_:Object = gjEncyAnim != null ? gjNsLabelFrames(gjEncyAnim,param1) : null;
         if(_loc2_ == null)
         {
            return;
         }
         gjEncyRange = _loc2_;
         gjEncyLast = -1;
         gjEncyAnim.gotoAndPlay(param1);
      }

      private static function gjEncyAnimTick(param1:Event) : void
      {
         var _loc2_:MovieClip = gjEncyAnim;
         var _loc3_:int = 0;
         if(_loc2_ == null || gjEncyRange == null)
         {
            return;
         }
         if(_loc2_.stage == null)
         {
            gjEncyAnim = null;
            return;
         }
         _loc3_ = _loc2_.currentFrame;
         // its last frame passed, or stopped by the clip's own code (EnemyBase.onActionFinish)
         if(_loc3_ >= int(gjEncyRange.end) || _loc3_ < int(gjEncyRange.start) || _loc3_ == gjEncyLast)
         {
            gjEncyMove("standby");
            return;
         }
         gjEncyLast = _loc3_;
      }

      private static function gjEncyPreviewClose(param1:MouseEvent) : void
      {
         var _loc2_:* = param1.currentTarget.parent;
         if(gjEncyAnim != null)
         {
            gjEncyAnim.stop();
            if(gjEncyAnim.parent != null)
            {
               gjEncyAnim.parent.removeChild(gjEncyAnim);
            }
         }
         gjEncyAnim = null;
         gjEncyRange = null;
         gjNsJutsuPreviewStop();
         gjNsSetVisible(_loc2_,false);
      }

      // the screen's popups hidden, their close buttons
      private static function gjEncyPopups(param1:*, param2:Array) : void
      {
         for each(var n:String in param2)
         {
            gjNsSetVisible(gjNsChild(param1,n),false);
            gjNsButton(gjNsPath(param1,n + ".exitBtn"),gjEncyPreviewClose);
         }
      }

      // ---- Items: the data library's weapons, hair, costumes, back items, accessories, materials and
      // essentials; a click dresses the ninja (Encyclopedia_Items.previewItem) ----
      private static function gjEncyItemsReady(param1:MovieClip) : void
      {
         var _loc2_:* = Main.getMainChar();
         gjEncyPm = gjNsChild(param1,"panelMC") as MovieClip;
         gjEncyPer = 12;
         gjEncyByDesc = false;
         gjNsButton(gjNsChild(gjEncyPm,"btn_close"),gjEncyBack);
         gjEncyPager(gjEncyItemsShow);
         for each(var n:String in GJ_ENCY_ITEM_TABS)
         {
            if(gjNsChild(gjEncyPm,n) is MovieClip)
            {
               gjEncyCellButton(gjNsChild(gjEncyPm,n) as MovieClip,gjEncyItemsTab);
            }
         }
         gjNsTip(gjNsChild(gjEncyPm,"mcMaterials"),"Materials");
         gjNsTip(gjNsChild(gjEncyPm,"mcEssentials"),"Essentials");
         gjNsPvText(gjEncyPm,"char_name",String(_loc2_.getCharacterName()));
         try
         {
            gjEncyLook = {
               "hair":String(_loc2_.getHair()),
               "body":String(_loc2_.getBodySet()),
               "back":String(_loc2_.getBackItem()),
               "weapon":String(_loc2_.getWeapon())
            };
         }
         catch(err:Error)
         {
            gjEncyLook = {
               "hair":null,
               "body":null,
               "back":null,
               "weapon":null
            };
         }
         gjEncyItemsDress();
         gjEncyItemsPick("mcWeapon");
      }

      private static function gjEncyItemsTab(param1:MouseEvent) : void
      {
         gjEncyItemsPick(String(param1.currentTarget.name));
      }

      private static function gjEncyItemsPick(param1:String) : void
      {
         var _loc2_:int = int(Main.getMainChar().getGender());
         var _loc3_:Array = [];
         gjEncyTab = param1;
         gjEncyMark(gjEncyPm,GJ_ENCY_ITEM_TABS,param1);
         if(param1 == "mcWeapon")
         {
            _loc3_ = Main.WEAPON_DATA.toArray();
         }
         else if(param1 == "mcHairstyle")
         {
            for each(var h:Object in Main.HAIR_DATA.toArray())
            {
               if(h != null && (h.gender != null ? int(h.gender) == _loc2_ : String(h.swfName).substr(-2) == "_" + _loc2_))
               {
                  _loc3_.push(h);
               }
            }
         }
         else if(param1 == "mcSet")
         {
            _loc3_ = gjEncyValues(_loc2_ == 0 ? Main.BODY_SET_BOY : Main.BODY_SET_GIRL);
         }
         else if(param1 == "mcBackItem")
         {
            _loc3_ = Main.BACK_ITEM_DATA.toArray();
         }
         else if(param1 == "mcAccessory")
         {
            _loc3_ = Main.ACCESSORY_DATA.toArray();
         }
         else if(param1 == "mcMaterials")
         {
            // with the essentials: Ninja Sage's Essentials tab lies off its stage
            _loc3_ = Main.MATERIAL_DATA.toArray().concat(Main.ITEM_DATA.toArray(),Main.ESSENCE_DATA.toArray());
         }
         else if(param1 == "mcEssentials")
         {
            _loc3_ = Main.ESSENCE_DATA.toArray();
         }
         gjEncyAll = [];
         for each(var o:Object in gjEncySorted(_loc3_))
         {
            // placeholders of the data library (no name of their own, e.g. wpn_695) are no items
            if(o == null || String(o.name) == "" || String(o.name) == String(o.swfName) || String(o.name) == String(o.id))
            {
               continue;
            }
            gjEncyAll.push({
               "id":String(o.id),
               "name":String(o.name),
               "level":int(o.level),
               "premium":o.premium == true,
               "text":String(o.description)
            });
         }
         gjEncySearch();
      }

      private static function gjEncyItemsShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = (gjEncyPage - 1) * 12;
         var _loc3_:Object = null;
         for(_loc1_ = 0; _loc1_ < 12; _loc1_++)
         {
            _loc3_ = _loc2_ + _loc1_ < gjEncyList.length ? gjEncyList[_loc2_ + _loc1_] : null;
            gjEncyCell(gjNsChild(gjEncyPm,"item_" + _loc1_) as MovieClip,_loc3_,gjEncyItemsClick,_loc3_ != null && gjEncyOwned(String(_loc3_.id)) ? "Owned" : "");
         }
      }

      // whether the ninja has the item (Character.hasItem; what it wears counts)
      private static function gjEncyOwned(param1:String) : Boolean
      {
         var _loc2_:* = Main.getMainChar();
         var _loc3_:String = param1.indexOf("wpn") == 0 ? "weapon" : (param1.indexOf("set") == 0 ? "body_set" : (param1.indexOf("back") == 0 ? "back" : (param1.indexOf("acsy") == 0 ? "accessory" : (param1.indexOf("hair") == 0 ? "hair" : ""))));
         try
         {
            if(_loc3_ != "")
            {
               return _loc2_.hasItem(_loc3_,param1,true);
            }
            return _loc2_.hasItem("item",param1) || _loc2_.hasItem("material",param1) || _loc2_.hasItem("essence",param1);
         }
         catch(e:Error)
         {
         }
         return false;
      }

      private static function gjEncyItemsClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjEncyCells[param1.currentTarget];
         if(_loc2_ == null || gjEncyLook == null)
         {
            return;
         }
         gjEncySel = _loc2_;
         gjEncyMarkCell(param1.currentTarget as MovieClip);
         if(gjEncyTab == "mcWeapon")
         {
            gjEncyLook.weapon = _loc2_.id;
         }
         else if(gjEncyTab == "mcHairstyle")
         {
            gjEncyLook.hair = _loc2_.id;
         }
         else if(gjEncyTab == "mcSet")
         {
            gjEncyLook.body = _loc2_.id;
         }
         else if(gjEncyTab == "mcBackItem")
         {
            gjEncyLook.back = _loc2_.id;
         }
         else
         {
            return;
         }
         gjEncyItemsDress();
      }

      private static function gjEncyItemsDress() : void
      {
         gjNsDress(gjNsChild(gjEncyPm,"char_mc") as MovieClip,gjEncyLook.hair,gjEncyLook.body,gjEncyLook.back != null && gjEncyLook.back != "" ? gjEncyLook.back : null,gjEncyLook.weapon,int(Main.getMainChar().getGender()));
      }

      // ---- Skills: ten tabs (the five elements, Taijutsu, Genjutsu, Talent = 3.3's bloodline jutsu,
      // Special Class, Senjutsu), seven a page, the picked one's details and its preview ----
      private static function gjEncySkillsReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = null;
         gjEncyPm = param1;
         gjEncyPer = 7;
         gjEncyByDesc = false;
         gjNsButton(gjNsChild(param1,"btn_close"),gjEncyBack);
         gjEncyPager(gjEncySkillsShow);
         gjEncyPopups(param1,["preview"]);
         gjNsButton(gjNsPath(param1,"preview.replayBtn"),gjNsJutsuReplay);
         gjNsSetVisible(gjNsChild(param1,"skillInfoMC"),false);
         gjNsButton(gjNsPath(param1,"skillInfoMC.btn_preview"),gjEncySkillsPreview);
         gjNsSetVisible(gjNsPath(param1,"btn_filter.filter_on"),false);
         gjNsButton(gjNsChild(param1,"btn_filter"),gjEncySkillsFilter);
         gjNsTip(gjNsChild(param1,"btn_filter"),"Search by name");
         for(_loc2_ = 0; _loc2_ < GJ_ENCY_ELEMENTS.length; _loc2_++)
         {
            _loc3_ = gjNsChild(param1,"btn_element_" + _loc2_);
            if(_loc3_ is MovieClip)
            {
               gjEncyCellButton(_loc3_,gjEncySkillsTab);
               gjNsTip(_loc3_,GJ_ENCY_ELEMENTS[_loc2_][1]);
            }
         }
         gjEncySkillsPick(0);
      }

      private static function gjEncySkillsTab(param1:MouseEvent) : void
      {
         gjEncySkillsPick(int(String(param1.currentTarget.name).replace("btn_element_","")));
      }

      private static function gjEncySkillsPick(param1:int) : void
      {
         var _loc2_:String = GJ_ENCY_ELEMENTS[param1][0];
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         gjEncyTab = _loc2_;
         gjEncySel = null;
         gjNsSetVisible(gjNsChild(gjEncyPm,"skillInfoMC"),false);
         for(var i:int = 0; i < GJ_ENCY_ELEMENTS.length; i++)
         {
            if(gjNsChild(gjEncyPm,"btn_element_" + i) is MovieClip)
            {
               MovieClip(gjNsChild(gjEncyPm,"btn_element_" + i)).gotoAndStop(i == param1 ? 3 : 1);
            }
         }
         gjNsPvText(gjEncyPm,"txt_title","Encyclopedia - " + GJ_ENCY_ELEMENTS[param1][1] + (param1 < 5 ? " Jutsu" : ""));
         if(_loc2_ == "talent")
         {
            for each(var b:Object in Main.BLOODLINE_SKILL_DATA_ARR)
            {
               _loc4_.push(gjEncyOtherSkill(b,b.bloodline_type != null ? b.bloodline_type : b.type));
            }
         }
         else if(_loc2_ == "senjutsu")
         {
            for each(var s:Object in Main.SENJUTSU_SKILL_DATA_ARR)
            {
               _loc4_.push(gjEncyOtherSkill(s,s.type));
            }
         }
         else
         {
            for each(var o:Object in Main.SKILL_DATA_ARR)
            {
               if(o != null && (_loc2_ == "special" ? int(o.special_class) > 0 : int(o.special_class) == 0 && String(o.type).toLowerCase() == _loc2_))
               {
                  _loc3_.push(o);
               }
            }
            for each(o in gjEncySorted(_loc3_))
            {
               _loc4_.push({
                  "id":String(o.id),
                  "name":String(o.name),
                  "level":int(o.level),
                  "premium":o.premium == true,
                  "text":String(o.description),
                  "dmg":String(o.damage),
                  "cp":String(o.cp),
                  "cd":String(o.cooldown),
                  "gold":String(int(o.gold)),
                  "type":String(o.type).toLowerCase(),
                  "preview":true
               });
            }
         }
         gjEncyAll = _loc4_;
         gjEncySearch();
      }

      // a bloodline or senjutsu jutsu (its own data list)
      private static function gjEncyOtherSkill(param1:Object, param2:*) : Object
      {
         return {
            "id":String(param1.skill_id),
            "name":String(param1.name),
            "level":null,
            "premium":param1.premium == true,
            "text":String(param1.description),
            "dmg":"-",
            "cp":"-",
            "cd":String(param1.cooldown),
            "gold":"-",
            "type":String(param2).toLowerCase(),
            "swfIcon":String(param1.swf_name),
            "preview":Central.main.SKILL_DATA[String(param1.skill_id)] != null
         };
      }

      private static function gjEncySkillsShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = (gjEncyPage - 1) * 7;
         var _loc3_:Object = null;
         var _loc4_:MovieClip = null;
         for(_loc1_ = 0; _loc1_ < 7; _loc1_++)
         {
            _loc4_ = gjNsChild(gjEncyPm,"skill_" + _loc1_) as MovieClip;
            _loc3_ = _loc2_ + _loc1_ < gjEncyList.length ? gjEncyList[_loc2_ + _loc1_] : null;
            if(_loc4_ == null)
            {
               continue;
            }
            gjEncyCells[_loc4_] = _loc3_;
            gjNsEmpty(gjNsPath(_loc4_,"iconMC.iconHolder"));
            _loc4_.visible = _loc3_ != null;
            if(_loc3_ == null)
            {
               continue;
            }
            gjEncyCellButton(_loc4_,gjEncySkillsClick);
            _loc4_.gotoAndStop(gjEncySel != null && gjEncySel.id == _loc3_.id ? 3 : 1);
            gjNsFitText(gjNsChild(_loc4_,"txt_name"),String(_loc3_.name));
            gjNsPvText(_loc4_,"txt_level",_loc3_.level != null ? String(_loc3_.level) : "-");
            gjNsSetVisible(gjNsChild(_loc4_,"txt_learned"),gjEncyLearned(String(_loc3_.id)));
            gjNsSetVisible(gjNsChild(_loc4_,"emblemMC"),_loc3_.premium == true);
            gjEncyIcon(gjNsChild(_loc4_,"iconMC"),_loc4_,_loc3_);
         }
      }

      private static function gjEncyLearned(param1:String) : Boolean
      {
         try
         {
            return Main.getMainChar().hasSkill(param1);
         }
         catch(e:Error)
         {
         }
         return false;
      }

      private static function gjEncySkillsClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjEncyCells[param1.currentTarget];
         var _loc3_:* = gjNsChild(gjEncyPm,"skillInfoMC");
         if(_loc2_ == null || _loc3_ == null)
         {
            return;
         }
         gjEncySel = _loc2_;
         gjEncyMarkCell(param1.currentTarget as MovieClip);
         _loc3_.visible = true;
         gjEncyIcon(gjNsChild(_loc3_,"iconMC"),_loc3_ as MovieClip,_loc2_);
         if(gjNsChild(_loc3_,"iconType") is MovieClip)
         {
            gjNsChild(_loc3_,"iconType").visible = GJ_ENCY_TYPE_FRAME[_loc2_.type] != null;
            MovieClip(gjNsChild(_loc3_,"iconType")).gotoAndStop(GJ_ENCY_TYPE_FRAME[_loc2_.type] != null ? int(GJ_ENCY_TYPE_FRAME[_loc2_.type]) : 1);
         }
         gjNsFitText(gjNsChild(_loc3_,"txt_name"),String(_loc2_.name));
         gjNsPvText(_loc3_,"txt_level",_loc2_.level != null ? String(_loc2_.level) : "-");
         gjNsSetVisible(gjNsChild(_loc3_,"emblemMC"),_loc2_.premium == true);
         gjNsPvText(_loc3_,"txt_cp",String(_loc2_.cp));
         gjNsPvText(_loc3_,"txt_dmg",String(_loc2_.dmg));
         gjNsPvText(_loc3_,"txt_cd",String(_loc2_.cd));
         // Skill Requirements: its gold price
         gjNsPvText(_loc3_,"txt_lvl",String(_loc2_.gold));
         gjNsFitText(gjNsChild(_loc3_,"txt_description"),String(_loc2_.text).replace(/<[^>]*>/g,""));
         gjNsSetVisible(gjNsChild(_loc3_,"btn_preview"),_loc2_.preview == true);
      }

      private static function gjEncySkillsPreview(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjEncyPm,"preview");
         if(gjEncySel == null || _loc2_ == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjNsJutsuPreview(gjNsChild(_loc2_,"skillMc") as DisplayObjectContainer,String(gjEncySel.id),gjNsJutsuPreviewBox(_loc2_));
      }

      private static function gjEncySkillsFilter(param1:MouseEvent) : void
      {
         gjEncyByDesc = !gjEncyByDesc;
         gjNsSetVisible(gjNsPath(gjEncyPm,"btn_filter.filter_on"),gjEncyByDesc);
         gjNsSetVisible(gjNsPath(gjEncyPm,"btn_filter.filter_off"),!gjEncyByDesc);
         gjNsTip(gjNsChild(gjEncyPm,"btn_filter"),gjEncyByDesc ? "Search by description" : "Search by name");
      }

      // ---- Pets: every pet, nine a page; the picked one's picture and jutsu, its moves ----
      private static function gjEncyPetsReady(param1:MovieClip) : void
      {
         var _loc2_:Array = [];
         gjEncyPm = gjNsChild(param1,"panelMC") as MovieClip;
         gjEncyPer = 9;
         gjEncyByDesc = false;
         gjNsButton(gjNsChild(gjEncyPm,"btn_close"),gjEncyBack);
         gjNsButton(gjNsChild(gjEncyPm,"btn_preview"),gjEncyPetsPreview);
         gjNsSetVisible(gjNsChild(gjEncyPm,"btn_buy"),false);
         gjNsSetVisible(gjNsChild(gjEncyPm,"priceMC"),false);
         gjEncyPopups(param1,["preview"]);
         gjEncyPager(gjEncyPetsShow);
         for each(var p:Object in Main.PET_DATA.toArray())
         {
            if(p != null && (p.development == null || int(p.development) == 0) && p.name != null && String(p.swfName) != "")
            {
               _loc2_.push({
                  "id":String(p.id),
                  "icon":"pet" + String(p.id).replace(/^pet/,""),
                  "name":String(p.name),
                  "level":null,
                  "premium":p.premium == true,
                  "text":String(p.description),
                  "swf":String(p.swfName),
                  "cls":String(p.clsName),
                  "skills":(p.skill is Array ? p.skill : [])
               });
            }
         }
         _loc2_.sortOn("name",Array.CASEINSENSITIVE);
         gjEncyAll = _loc2_;
         gjEncySearch();
      }

      private static function gjEncyPetsShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = (gjEncyPage - 1) * 9;
         for(_loc1_ = 0; _loc1_ < 9; _loc1_++)
         {
            gjEncyCell(gjNsChild(gjEncyPm,"item_" + _loc1_) as MovieClip,_loc2_ + _loc1_ < gjEncyList.length ? gjEncyList[_loc2_ + _loc1_] : null,gjEncyPetsClick);
         }
         if(gjEncySel == null && gjEncyList.length > _loc2_)
         {
            gjEncyPetsPick(gjEncyList[_loc2_],gjNsChild(gjEncyPm,"item_0") as MovieClip);
         }
      }

      private static function gjEncyPetsClick(param1:MouseEvent) : void
      {
         gjEncyPetsPick(gjEncyCells[param1.currentTarget],param1.currentTarget as MovieClip);
      }

      // Encyclopedia_Pets.selectPet: its name, its picture, its jutsu icons with their texts
      private static function gjEncyPetsPick(param1:Object, param2:MovieClip) : void
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:MovieClip = null;
         var _loc7_:Object = null;
         if(param1 == null)
         {
            return;
         }
         gjEncySel = param1;
         gjEncyMarkCell(param2);
         _loc3_ = "swf/pets/" + param1.swf + ".swf";
         gjNsPvText(gjEncyPm,"pet_name",String(param1.name));
         gjNsSetVisible(gjNsChild(gjEncyPm,"btn_preview"),true);
         _loc6_ = gjNsChild(gjEncyPm,"pet_mc") as MovieClip;
         gjNsEmpty(_loc6_);
         for(_loc4_ = 0; _loc4_ < 6; _loc4_++)
         {
            _loc5_ = gjNsChild(gjEncyPm,"skill_" + _loc4_);
            if(_loc5_ == null)
            {
               continue;
            }
            gjNsEmpty(gjNsChild(_loc5_,"iconHolder"));
            _loc7_ = _loc4_ < param1.skills.length ? param1.skills[_loc4_] : null;
            if(_loc5_ is MovieClip)
            {
               MovieClip(_loc5_).gotoAndStop(_loc7_ != null ? 3 : 1);
            }
            if(_loc7_ != null)
            {
               gjNsTip(_loc5_,"<b>" + String(_loc7_.name) + "</b> (Lv. " + int(_loc7_.level) + ")<br><br>" + String(_loc7_.description).replace(/<b>[^<]*<\/b><br>/,""));
            }
         }
         // the picture first: the jutsu icons then come out of the same file, already loaded
         gjEncyPicture(_loc3_,String(param1.cls),function(param8:MovieClip):void
         {
            var i:int = 0;
            if(gjEncySel != param1)
            {
               return;
            }
            if(param8 != null)
            {
               gjEncyStand(gjNsChild(gjEncyPm,"pet_mc") as MovieClip,param8,330);
            }
            // every jutsu icon of the file (3.3's own pets keep their jutsu in code, not in the data)
            for(i = 0; i < 6; i++)
            {
               if(gjNsChild(gjEncyPm,"skill_" + i) != null)
               {
                  gjEncyPetSkillIcon(_loc3_,i,gjNsChild(gjEncyPm,"skill_" + i),param1);
               }
            }
         });
      }

      private static function gjEncyPetSkillIcon(param1:String, param2:int, param3:*, param4:Object) : void
      {
         var box:* = param3;
         var pet:Object = param4;
         gjEncyLoadClip(param1,"Skill_" + param2,function(param4:MovieClip):void
         {
            var h:DisplayObjectContainer = gjNsChild(box,"iconHolder") as DisplayObjectContainer;
            var r:Rectangle = null;
            if(param4 == null || h == null || gjEncySel != pet)
            {
               return;
            }
            if(box is MovieClip)
            {
               MovieClip(box).gotoAndStop(3);
            }
            r = DisplayObject(box).getBounds(h);
            gjNsEmpty(h);
            h.addChild(param4);
            gjEncyFit(param4,new Rectangle(r.x + r.width * 0.12,r.y + r.height * 0.12,r.width * 0.76,r.height * 0.76));
         });
      }

      private static function gjEncyPetsPreview(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjEncySel;
         var _loc3_:* = gjNsChild(gjEncyMc,"preview");
         if(_loc2_ == null || _loc3_ == null)
         {
            return;
         }
         _loc3_.visible = true;
         gjNsEmpty(gjNsChild(_loc3_,"petMc"));
         gjEncyLoadClip("swf/pets/" + _loc2_.swf + ".swf",String(_loc2_.cls),function(param4:MovieClip):void
         {
            if(gjEncySel == _loc2_ && param4 != null)
            {
               gjEncyPreview(_loc3_,"petMc",param4,6);
            }
         });
      }

      // ---- NPCs: 3.3's own (Shin, Genzu, the Mission Room ninjas, the Valentine allies) and Ninja
      // Sage's event allies (their own files, gj/ns/npc), nine a page; their moves ----
      private static function gjEncyNpcReady(param1:MovieClip) : void
      {
         var _loc2_:Array = [];
         gjEncyPm = gjNsChild(param1,"panelMC") as MovieClip;
         gjEncyPer = 9;
         gjEncyByDesc = false;
         gjNsButton(gjNsChild(gjEncyPm,"btn_close"),gjEncyBack);
         gjNsButton(gjNsChild(gjEncyPm,"btn_preview"),gjEncyNpcPreview);
         gjEncyPopups(param1,["preview"]);
         gjEncyPager(gjEncyNpcShow);
         for each(var n:Object in (gjEncyData.npcs is Array ? gjEncyData.npcs : []))
         {
            _loc2_.push({
               "id":String(n.id),
               "name":String(n.name),
               "level":int(n.level),
               "premium":false,
               "text":String(n.text),
               "swf":String(n.swf),
               "cls":String(n.cls),
               "noIcon":true
            });
         }
         gjEncyAll = _loc2_;
         gjEncySearch();
      }

      private static function gjEncyNpcShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = (gjEncyPage - 1) * 9;
         var _loc3_:Object = null;
         var _loc4_:MovieClip = null;
         for(_loc1_ = 0; _loc1_ < 9; _loc1_++)
         {
            _loc4_ = gjNsChild(gjEncyPm,"item_" + _loc1_) as MovieClip;
            _loc3_ = _loc2_ + _loc1_ < gjEncyList.length ? gjEncyList[_loc2_ + _loc1_] : null;
            gjEncyCell(_loc4_,_loc3_,gjEncyNpcClick);
            if(_loc4_ != null && _loc3_ != null)
            {
               gjEncyNpcPicture(_loc3_,gjNsPath(_loc4_,"iconMc.iconHolder") as MovieClip,_loc4_);
               gjNsTip(_loc4_,"<b>" + _loc3_.name + "</b><br>(NPC)<br><br>Level: " + _loc3_.level + "<br><br>" + _loc3_.text);
            }
         }
         if(gjEncySel == null && gjEncyList.length > _loc2_)
         {
            gjEncyNpcPick(gjEncyList[_loc2_],gjNsChild(gjEncyPm,"item_0") as MovieClip);
         }
      }

      // an NPC's picture in its list cell
      private static function gjEncyNpcPicture(param1:Object, param2:MovieClip, param3:MovieClip) : void
      {
         var npc:Object = param1;
         var holder:MovieClip = param2;
         var cell:MovieClip = param3;
         gjEncyPicture(npc.swf,npc.cls != "" ? npc.cls : npc.id,function(pic:MovieClip):void
         {
            var r:Rectangle = null;
            if(pic == null || holder == null || gjEncyCells[cell] != npc)
            {
               return;
            }
            gjNsEmpty(holder);
            r = DisplayObject(gjNsChild(cell,"iconMc")).getBounds(holder);
            holder.addChild(pic);
            gjEncyFit(pic,new Rectangle(r.x + r.width * 0.08,r.y + r.height * 0.08,r.width * 0.84,r.height * 0.84));
         });
      }

      private static function gjEncyNpcClick(param1:MouseEvent) : void
      {
         gjEncyNpcPick(gjEncyCells[param1.currentTarget],param1.currentTarget as MovieClip);
      }

      private static function gjEncyNpcPick(param1:Object, param2:MovieClip) : void
      {
         var npc:Object = param1;
         if(npc == null)
         {
            return;
         }
         gjEncySel = npc;
         gjEncyMarkCell(param2);
         gjNsPvText(gjEncyPm,"npc_name",String(npc.name));
         gjNsSetVisible(gjNsChild(gjEncyPm,"btn_preview"),true);
         gjNsEmpty(gjNsChild(gjEncyPm,"npc_mc"));
         gjEncyPicture(npc.swf,npc.cls != "" ? npc.cls : npc.id,function(pic:MovieClip):void
         {
            if(gjEncySel == npc && pic != null)
            {
               gjEncyStand(gjNsChild(gjEncyPm,"npc_mc") as MovieClip,pic,330);
            }
         });
      }

      private static function gjEncyNpcPreview(param1:MouseEvent) : void
      {
         var npc:Object = gjEncySel;
         var box:* = gjNsChild(gjEncyMc,"preview");
         if(npc == null || box == null)
         {
            return;
         }
         box.visible = true;
         gjNsEmpty(gjNsChild(box,"enemyMc"));
         gjEncyLoadClip(npc.swf,npc.cls != "" ? npc.cls : npc.id,function(pic:MovieClip):void
         {
            if(gjEncySel == npc && pic != null)
            {
               gjEncyPreview(box,"enemyMc",pic,15);
            }
         });
      }

      // ---- Enemies: every enemy, nine a page; its picture and moves; up to three of them in a
      // practice battle on a battlefield and difficulty of the Options popup ----
      private static function gjEncyEnemyReady(param1:MovieClip) : void
      {
         var _loc2_:Array = [];
         var _loc3_:Array = gjEncyData.backgrounds is Array ? gjEncyData.backgrounds : [];
         gjEncyPm = gjNsChild(param1,"panelMC") as MovieClip;
         gjEncyPer = 9;
         gjEncyByDesc = false;
         if(gjEncyBg == "" || _loc3_.indexOf(gjEncyBg) < 0)
         {
            gjEncyBg = _loc3_.indexOf("mission_155") >= 0 ? "mission_155" : (_loc3_.length > 0 ? String(_loc3_[0]) : "");
         }
         gjNsButton(gjNsChild(gjEncyPm,"btn_close"),gjEncyBack);
         gjNsButton(gjNsChild(gjEncyPm,"btn_preview"),gjEncyEnemyPreview);
         gjNsButton(gjNsChild(gjEncyPm,"btn_plus"),gjEncyEnemyAdd);
         gjNsButton(gjNsChild(gjEncyPm,"btn_reset"),gjEncyEnemyReset);
         gjNsButton(gjNsChild(gjEncyPm,"btn_battle"),gjEncyEnemyBattle);
         gjNsButton(gjNsChild(gjEncyPm,"btn_option"),gjEncyOptionOpen);
         gjEncyPopups(param1,["preview"]);
         gjNsSetVisible(gjNsChild(param1,"optionMC"),false);
         gjEncyPager(gjEncyEnemyShow);
         for each(var e:Object in Main.ENEMY_DATA.toArray())
         {
            if(e != null && String(e.swfName) != "")
            {
               _loc2_.push(e);
            }
         }
         gjEncyAll = [];
         for each(e in gjEncySorted(_loc2_))
         {
            gjEncyAll.push({
               "id":String(e.id),
               "name":String(e.name),
               "level":int(e.level),
               "premium":false,
               "text":String(e.description),
               "swf":String(e.swfName),
               "cls":String(e.clsName)
            });
         }
         gjEncyEnemyFoes();
         gjEncyEnemyBgShow();
         gjEncySearch();
      }

      private static function gjEncyEnemyShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = (gjEncyPage - 1) * 9;
         for(_loc1_ = 0; _loc1_ < 9; _loc1_++)
         {
            gjEncyCell(gjNsChild(gjEncyPm,"item_" + _loc1_) as MovieClip,_loc2_ + _loc1_ < gjEncyList.length ? gjEncyList[_loc2_ + _loc1_] : null,gjEncyEnemyClick);
         }
         if(gjEncySel == null && gjEncyList.length > _loc2_)
         {
            gjEncyEnemyPick(gjEncyList[_loc2_],gjNsChild(gjEncyPm,"item_0") as MovieClip);
         }
      }

      private static function gjEncyEnemyClick(param1:MouseEvent) : void
      {
         gjEncyEnemyPick(gjEncyCells[param1.currentTarget],param1.currentTarget as MovieClip);
      }

      private static function gjEncyEnemyPick(param1:Object, param2:MovieClip) : void
      {
         var foe:Object = param1;
         if(foe == null)
         {
            return;
         }
         gjEncySel = foe;
         gjEncyMarkCell(param2);
         gjNsPvText(gjEncyPm,"enemy_name",String(foe.name));
         gjNsSetVisible(gjNsChild(gjEncyPm,"enemy_name"),true);
         gjNsSetVisible(gjNsChild(gjEncyPm,"btn_preview"),true);
         gjNsEmpty(gjNsChild(gjEncyPm,"enemy_mc"));
         gjEncyPicture(Data.genSwfFilePath("enemies",foe.swf),foe.cls,function(pic:MovieClip):void
         {
            if(gjEncySel == foe && pic != null)
            {
               gjEncyStand(gjNsChild(gjEncyPm,"enemy_mc") as MovieClip,pic,330);
            }
         });
      }

      private static function gjEncyEnemyPreview(param1:MouseEvent) : void
      {
         var foe:Object = gjEncySel;
         var box:* = gjNsChild(gjEncyMc,"preview");
         if(foe == null || box == null)
         {
            return;
         }
         box.visible = true;
         gjNsEmpty(gjNsChild(box,"enemyMc"));
         gjEncyLoadClip(Data.genSwfFilePath("enemies",foe.swf),foe.cls,function(pic:MovieClip):void
         {
            if(gjEncySel == foe && pic != null)
            {
               gjEncyPreview(box,"enemyMc",pic,15);
            }
         });
      }

      // Encyclopedia_Enemy.addEnemy / updateBattlePrep: the practice battle's enemies
      private static function gjEncyEnemyAdd(param1:MouseEvent) : void
      {
         if(gjEncySel == null)
         {
            return;
         }
         if(gjEncyFoes.length >= 3)
         {
            gjNsInfo("You can add up to 3 enemies.");
            return;
         }
         gjEncyFoes.push(gjEncySel);
         gjEncyEnemyFoes();
      }

      private static function gjEncyEnemyReset(param1:MouseEvent) : void
      {
         gjEncyFoes = [];
         gjEncyEnemyFoes();
      }

      private static function gjEncyEnemyFoes() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:Object = null;
         for(_loc1_ = 0; _loc1_ < 3; _loc1_++)
         {
            _loc2_ = gjNsChild(gjEncyPm,"enemy_" + _loc1_) as MovieClip;
            if(_loc2_ == null)
            {
               continue;
            }
            _loc3_ = _loc1_ < gjEncyFoes.length ? gjEncyFoes[_loc1_] : null;
            gjNsEmpty(gjNsPath(_loc2_,"iconMc.iconHolder"));
            _loc2_.visible = _loc3_ != null;
            _loc2_.gotoAndStop(1);
            for each(var n:String in ["lockMc","emblemMC","amtTxt","lvlTxt","lvlLabel","highlight"])
            {
               gjNsSetVisible(gjNsChild(_loc2_,n),false);
            }
            gjNsPvText(_loc2_,"nameTxt","");
            if(_loc3_ != null)
            {
               gjEncyIcon(gjNsChild(_loc2_,"iconMc"),_loc2_,_loc3_);
            }
         }
      }

      // the chosen battlefield, small (Encyclopedia_Enemy.updateBackgroundHolder)
      private static function gjEncyEnemyBgShow() : void
      {
         var bg:String = gjEncyBg;
         var holder:MovieClip = gjNsChild(gjEncyPm,"bg") as MovieClip;
         if(holder == null || bg == "")
         {
            return;
         }
         gjNsEmpty(holder);
         holder.scaleX = 0.2;
         holder.scaleY = 0.2;
         gjNsBattleBg("gj/ns/bg/" + bg + ".swf",function(pic:MovieClip):void
         {
            if(pic != null && gjEncyBg == bg && holder.stage != null)
            {
               gjNsEmpty(holder);
               holder.addChild(pic);
            }
         });
      }

      private static function gjEncyEnemyBattle(param1:MouseEvent) : void
      {
         var _loc2_:Array = [];
         var _loc3_:String = null;
         var _loc4_:Array = gjEncyData.difficulty is Array ? gjEncyData.difficulty : [];
         for each(var f:Object in (gjEncyFoes.length > 0 ? gjEncyFoes : (gjEncySel != null ? [gjEncySel] : [])))
         {
            _loc2_.push(String(f.id).replace("enemy",""));
         }
         if(_loc2_.length == 0)
         {
            gjNsInfo("Choose an enemy first.");
            return;
         }
         // "1.2.3-1047-HARD": the enemies, the battlefield (mission_1047), the difficulty
         _loc3_ = _loc2_.join(".") + "-" + gjEncyBg.replace("mission_","") + "-" + (gjEncyLevel < _loc4_.length ? String(_loc4_[gjEncyLevel].name) : "NORMAL");
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"encyclopedia","practice",_loc3_,Main.getHash("encyclopedia" + "practice" + _loc3_),"ns"],gjEncyEnemyOnBattle);
      }

      private static function gjEncyEnemyOnBattle(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1" || param1.battle == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The practice battle could not start.");
            return;
         }
         gjEncyPractice = param1.battle.practice != null ? Number(param1.battle.practice.multiplier) : 1;
         gjEncyStop();
         gjNsScreenClose();
         gjUiBattle(param1.battle);
      }

      // the practice battle starts (Panel.gjBattleInit): its multiplier is live in this battle only
      private static function gjEncyPracticeInit() : void
      {
         gjEncyPracticeLive = gjEncyPractice;
         gjEncyPractice = 0;
         gjEncyPracticeDone = gjEncyPracticeLive == 0;
      }

      // its first turn (Panel.gjNsRound): EASY / HARD scale the enemies' HP, CP and damage
      // (Encyclopedia_Enemy.setDifficulty's multiplier; the damage as 3.3's clan war bonus)
      private static function gjEncyPracticeApply() : void
      {
         var _loc1_:Number = gjEncyPracticeLive;
         var _loc2_:Object = null;
         gjEncyPracticeDone = true;
         if(_loc1_ <= 0 || _loc1_ == 1)
         {
            return;
         }
         for each(var e:* in Battle.getEnemyArr())
         {
            try
            {
               e.dbChar.character_max_hp = Math.max(1,Math.round(e.dbChar.character_max_hp * _loc1_));
               e.dbChar.character_max_cp = Math.max(0,Math.round(e.dbChar.character_max_cp * _loc1_));
               e.restoreOriginalStatus();
               _loc2_ = e.getClanEffect() != null ? e.getClanEffect() : {};
               _loc2_["clan_damage_bonus"] = {"amount":Math.round((_loc1_ - 1) * 100)};
               e.clanEffect = _loc2_;
               e.updateBattleFrame();
            }
            catch(err:Error)
            {
            }
         }
      }

      // ---- the Options popup (Encyclopedia_Enemy.openOption): six battlefields a page, the
      // difficulty; Save keeps them ----
      private static function gjEncyOptionOpen(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjEncyMc,"optionMC");
         var _loc3_:Array = gjEncyData.backgrounds is Array ? gjEncyData.backgrounds : [];
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjEncyBgPick = gjEncyBg;
         gjEncyLevelPick = gjEncyLevel;
         gjEncyBgPage = Math.max(1,Math.ceil((_loc3_.indexOf(gjEncyBg) + 1) / 6));
         gjNsPvText(_loc2_,"descTxt","");
         // 3.3's battles have no control over the teammates: no such option here
         for each(var n:String in ["btn_next_control","btn_prev_control","allowSpectateTitleTxt","txt_allow_control"])
         {
            gjNsSetVisible(gjNsChild(_loc2_,n),false);
         }
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjEncyOptionClose);
         gjNsButton(gjNsChild(_loc2_,"btn_save"),gjEncyOptionSave);
         gjNsButton(gjNsChild(_loc2_,"btn_prev_page"),gjEncyOptionTurn);
         gjNsButton(gjNsChild(_loc2_,"btn_next_page"),gjEncyOptionTurn);
         gjNsButton(gjNsChild(_loc2_,"btn_prev_difficulty"),gjEncyOptionLevel);
         gjNsButton(gjNsChild(_loc2_,"btn_next_difficulty"),gjEncyOptionLevel);
         gjEncyOptionShow();
      }

      private static function gjEncyOptionShow() : void
      {
         var _loc1_:* = gjNsChild(gjEncyMc,"optionMC");
         var _loc2_:Array = gjEncyData.backgrounds is Array ? gjEncyData.backgrounds : [];
         var _loc3_:Array = gjEncyData.difficulty is Array ? gjEncyData.difficulty : [];
         var _loc4_:int = Math.max(1,Math.ceil(_loc2_.length / 6));
         var _loc5_:int = 0;
         gjEncyBgPage = Math.min(Math.max(1,gjEncyBgPage),_loc4_);
         gjNsPvText(_loc1_,"txt_page",gjEncyBgPage + "/" + _loc4_);
         gjNsPvText(_loc1_,"txt_allow_difficulty",gjEncyLevelPick < _loc3_.length ? String(_loc3_[gjEncyLevelPick].name) : "NORMAL");
         for(_loc5_ = 0; _loc5_ < 6; _loc5_++)
         {
            gjEncyOptionStage(gjNsChild(_loc1_,"stage" + _loc5_) as MovieClip,(gjEncyBgPage - 1) * 6 + _loc5_ < _loc2_.length ? String(_loc2_[(gjEncyBgPage - 1) * 6 + _loc5_]) : null);
         }
      }

      private static function gjEncyOptionStage(param1:MovieClip, param2:String) : void
      {
         var stage:MovieClip = param1;
         var bg:String = param2;
         var holder:MovieClip = gjNsChild(stage,"bgHolder") as MovieClip;
         if(stage == null)
         {
            return;
         }
         gjEncyCells[stage] = bg;
         stage.visible = bg != null;
         gjNsEmpty(holder);
         if(bg == null)
         {
            return;
         }
         stage.gotoAndStop(bg == gjEncyBgPick ? 2 : 1);
         stage.buttonMode = true;
         stage.mouseChildren = false;
         if(!stage.hasEventListener(MouseEvent.CLICK))
         {
            stage.addEventListener(MouseEvent.CLICK,gjEncyOptionPick);
         }
         if(holder == null)
         {
            return;
         }
         holder.scaleX = 0.36;
         holder.scaleY = 0.25;
         gjNsBattleBg("gj/ns/bg/" + bg + ".swf",function(pic:MovieClip):void
         {
            if(pic != null && gjEncyCells[stage] == bg && holder.stage != null)
            {
               gjNsEmpty(holder);
               holder.addChild(pic);
            }
         });
      }

      private static function gjEncyOptionPick(param1:MouseEvent) : void
      {
         var _loc2_:* = gjEncyCells[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         gjEncyBgPick = String(_loc2_);
         for(var i:int = 0; i < 6; i++)
         {
            var s:MovieClip = gjNsChild(gjNsChild(gjEncyMc,"optionMC"),"stage" + i) as MovieClip;
            if(s != null && s.visible)
            {
               s.gotoAndStop(gjEncyCells[s] == gjEncyBgPick ? 2 : 1);
            }
         }
      }

      private static function gjEncyOptionTurn(param1:MouseEvent) : void
      {
         gjEncyBgPage += String(param1.currentTarget.name) == "btn_next_page" ? 1 : -1;
         gjEncyOptionShow();
      }

      private static function gjEncyOptionLevel(param1:MouseEvent) : void
      {
         var _loc2_:Array = gjEncyData.difficulty is Array ? gjEncyData.difficulty : [];
         gjEncyLevelPick = Math.min(Math.max(0,gjEncyLevelPick + (String(param1.currentTarget.name) == "btn_next_difficulty" ? 1 : -1)),Math.max(0,_loc2_.length - 1));
         gjEncyOptionShow();
      }

      private static function gjEncyOptionSave(param1:MouseEvent) : void
      {
         gjEncyBg = gjEncyBgPick;
         gjEncyLevel = gjEncyLevelPick;
         gjEncyOptionClose();
         gjEncyEnemyBgShow();
         gjNsInfo("Option Saved!");
      }

      private static function gjEncyOptionClose(... rest) : void
      {
         var _loc2_:* = gjNsChild(gjEncyMc,"optionMC");
         for(var i:int = 0; i < 6; i++)
         {
            gjNsEmpty(gjNsPath(_loc2_,"stage" + i + ".bgHolder"));
         }
         gjNsSetVisible(_loc2_,false);
      }

      // ---- Effects (id.ninjasage.features.EncyclopediaEffect): Ninja Sage's buffs and debuffs, the
      // categories of each, eight a page ----
      private static function gjEncyEffectReady(param1:MovieClip) : void
      {
         gjEncyPm = param1;
         gjEncyPer = 8;
         gjEncyEffTab = "buff";
         gjEncyEffCat = 0;
         gjNsButton(gjNsChild(param1,"btn_close"),gjEncyBack);
         gjEncyPager(gjEncyEffectShow);
         gjNsButton(gjNsChild(param1,"btn_search"),gjEncyEffectSearch);
         gjNsButton(gjNsChild(param1,"btn_clearSearch"),gjEncyEffectClear);
         for each(var n:String in ["btn_buff","btn_debuff"])
         {
            if(gjNsChild(param1,n) is MovieClip)
            {
               gjEncyCellButton(gjNsChild(param1,n) as MovieClip,gjEncyEffectTab);
            }
         }
         gjEncyEffectCats();
         gjEncyEffectSort();
      }

      private static function gjEncyEffectTab(param1:MouseEvent) : void
      {
         gjEncyEffTab = String(param1.currentTarget.name) == "btn_debuff" ? "debuff" : "buff";
         gjEncyEffCat = 0;
         gjEncyEffectCats();
         gjEncyEffectSort();
      }

      private static function gjEncyEffectCats() : void
      {
         var _loc1_:Array = gjEncyEffTab == "buff" ? GJ_ENCY_BUFF_CATS : GJ_ENCY_DEBUFF_CATS;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         gjEncyMark(gjEncyPm,["btn_buff","btn_debuff"],"btn_" + gjEncyEffTab);
         for(_loc2_ = 0; _loc2_ < 5; _loc2_++)
         {
            _loc3_ = gjNsChild(gjEncyPm,"btn_" + _loc2_) as MovieClip;
            if(_loc3_ == null)
            {
               continue;
            }
            _loc3_.visible = _loc2_ < _loc1_.length;
            if(!_loc3_.visible)
            {
               continue;
            }
            gjEncyCellButton(_loc3_,gjEncyEffectCat);
            _loc3_.gotoAndStop(_loc2_ == gjEncyEffCat ? 3 : 1);
            gjNsPvText(_loc3_,"txt",_loc1_[_loc2_]);
         }
      }

      private static function gjEncyEffectCat(param1:MouseEvent) : void
      {
         gjEncyEffCat = int(String(param1.currentTarget.name).replace("btn_",""));
         gjEncyEffectCats();
         gjEncyEffectSort();
      }

      // EncyclopediaEffect.sortEffect: the tab's effects of the category, by name
      private static function gjEncyEffectSort(param1:String = "") : void
      {
         var _loc2_:Array = gjEncyEffTab == "buff" ? GJ_ENCY_BUFF_CATS : GJ_ENCY_DEBUFF_CATS;
         var _loc3_:Object = gjEncyData.effects != null ? gjEncyData.effects : {};
         var _loc4_:Array = (gjEncyEffTab == "buff" ? _loc3_.buffs : _loc3_.debuffs) as Array;
         gjEncyAll = [];
         for each(var e:Object in (_loc4_ != null ? _loc4_ : []))
         {
            if((gjEncyEffCat == 0 || String(e.category) == String(_loc2_[gjEncyEffCat]).toLowerCase()) && (param1 == "" || String(e.name).toLowerCase().indexOf(param1) >= 0))
            {
               gjEncyAll.push({
                  "id":String(e.name),
                  "name":String(e.name),
                  "text":String(e.description)
               });
            }
         }
         gjEncyAll.sortOn("name",Array.CASEINSENSITIVE);
         gjEncyList = gjEncyAll.concat();
         gjEncyPage = 1;
         gjEncyRefresh();
      }

      private static function gjEncyEffectSearch(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjEncyPm,"txt_search");
         gjEncyEffCat = 0;
         gjEncyEffectCats();
         gjEncyEffectSort(_loc2_ is TextField ? String(TextField(_loc2_).text).toLowerCase() : "");
      }

      private static function gjEncyEffectClear(param1:MouseEvent) : void
      {
         gjNsPvText(gjEncyPm,"txt_search","");
         gjEncyEffectSort();
      }

      // EncyclopediaEffect.formatColor: the tab's and the category's colour
      private static function gjEncyEffectColor(param1:String) : String
      {
         var _loc2_:String = "#cc66ff";
         if(gjEncyEffCat == 0)
         {
            _loc2_ = gjEncyEffTab == "buff" ? "#66ff33" : "#ff3838";
         }
         else if(gjEncyEffCat == 1)
         {
            _loc2_ = "#ff3838";
         }
         else if(gjEncyEffCat == 2)
         {
            _loc2_ = "#ff9900";
         }
         return "<font color=\"" + _loc2_ + "\">" + param1 + "</font>";
      }

      private static function gjEncyEffectShow() : void
      {
         var _loc1_:Array = gjEncyEffTab == "buff" ? GJ_ENCY_BUFF_CATS : GJ_ENCY_DEBUFF_CATS;
         var _loc2_:String = _loc1_[gjEncyEffCat] + " " + (gjEncyEffTab == "buff" ? "Buff" : "Debuff");
         var _loc3_:* = gjNsChild(gjEncyPm,"content");
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         for each(var t:String in ["txt_title_0","txt_title_1"])
         {
            if(gjNsChild(_loc3_,t) is TextField)
            {
               TextField(gjNsChild(_loc3_,t)).htmlText = gjEncyEffectColor(_loc2_);
            }
         }
         for(_loc4_ = 0; _loc4_ < 8; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc3_,"effect_" + _loc4_);
            _loc6_ = (gjEncyPage - 1) * 8 + _loc4_ < gjEncyList.length ? gjEncyList[(gjEncyPage - 1) * 8 + _loc4_] : null;
            gjNsSetVisible(_loc5_,_loc6_ != null);
            if(_loc5_ == null || _loc6_ == null)
            {
               continue;
            }
            if(gjNsChild(_loc5_,"txt_effect_title") is TextField)
            {
               TextField(gjNsChild(_loc5_,"txt_effect_title")).htmlText = gjEncyEffectColor(String(_loc6_.name));
            }
            gjNsFitText(gjNsChild(_loc5_,"txt_effect_description"),String(_loc6_.text));
         }
      }

      // ---- Redeem Ticket (id.ninjasage.features.RedeemTicket, from Ninja Sage's Recharge screen; the
      // "redeem" window of App\Game\Ui, tab "ns"): five rewards a page, each card a frame of its art
      // named after the reward; Select asks the amount (the pet: the Tailed Beast of the week; a Dragon
      // Ball package: its colour) and exchanges the tickets ----
      private static var gjNsRtMc:MovieClip = null;

      private static var gjNsRtData:Object = null;

      private static var gjNsRtPage:int = 1;

      private static var gjNsRtPick:int = -1;

      private static var gjNsRtAmount:int = 1;

      private static var gjNsRtColour:int = -1;

      private static var gjNsRtCards:Dictionary = new Dictionary(true);

      // the pet whose picture the pet popup waits for (a late picture of another is dropped)
      private static var gjNsRtPetShown:String = "";

      // the card names our rewards go by where the art's differ (3.3's items and points)
      private static const GJ_NS_RT_NAMES:Object = {"onigiri":"Stamina Roll","pvp_coin":"PvP Point"};

      public static function gjNsRedeem(... rest) : void
      {
         gjNsScreenOpen("RedeemTicket",gjNsRtReady);
      }

      private static function gjNsRtReady(param1:MovieClip) : void
      {
         gjNsRtMc = param1;
         gjNsRtData = null;
         gjNsRtPage = 1;
         gjNsRtPick = -1;
         gjNsScreenFitStage(param1);
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsRtClose);
         gjNsButton(gjNsChild(param1,"prevBtn"),gjNsRtTurn);
         gjNsButton(gjNsChild(param1,"nextBtn"),gjNsRtTurn);
         gjNsButton(gjNsChild(param1,"buyTokens"),gjNsPayClick);
         gjNsButton(gjNsChild(param1,"btnConfirm"),gjNsRtSelect,"Select");
         gjNsSetVisible(gjNsChild(param1,"qtyMC"),false);
         gjNsSetVisible(gjNsChild(param1,"dbSelectMC"),false);
         for(var i:int = 0; i < 5; i++)
         {
            gjNsSetVisible(gjNsChild(param1,"item" + i),false);
            gjNsSetVisible(gjNsChild(param1,"arrow_" + i),false);
         }
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"redeem","ns"],gjNsRtOnData);
      }

      private static function gjNsRtOnData(param1:Object) : void
      {
         if(gjNsRtMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Redeem Ticket exchange is not available right now.");
            return;
         }
         gjNsRtData = param1.panel.ns;
         gjNsRtShow();
      }

      // RedeemTicket.onShow / initUI
      private static function gjNsRtShow() : void
      {
         var _loc1_:Array = gjNsRtData.exchanges is Array ? gjNsRtData.exchanges : [];
         var _loc2_:int = Math.max(1,Math.ceil(_loc1_.length / 5));
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         gjNsRtPage = Math.min(Math.max(1,gjNsRtPage),_loc2_);
         gjNsPvText(gjNsRtMc,"txt_ticket",String(int(gjNsRtData.tickets)));
         gjNsPvText(gjNsRtMc,"titleTxt","Redeem Ticket Rewards Selection");
         gjNsPvText(gjNsRtMc,"displayTxt2","Please select ONE reward below:");
         gjNsPvText(gjNsRtMc,"displayTxt","*Make sure you choose the reward wisely\n*Exchanged rewards cannot be undone\n*Price shown is per 1 ticket\n*Every " + gjNsThousands(int(gjNsRtData.per_tokens)) + " tokens you buy give a Redeem Ticket");
         for(_loc3_ = 0; _loc3_ < 5; _loc3_++)
         {
            _loc5_ = (gjNsRtPage - 1) * 5 + _loc3_;
            _loc4_ = gjNsChild(gjNsRtMc,"item" + _loc3_) as MovieClip;
            gjNsSetVisible(gjNsChild(gjNsRtMc,"arrow_" + _loc3_),_loc5_ < _loc1_.length);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc4_.visible = _loc5_ < _loc1_.length;
            if(!_loc4_.visible)
            {
               continue;
            }
            gjNsRtCard(_loc4_,_loc1_[_loc5_],_loc5_ == gjNsRtPick);
            gjNsRtCards[_loc4_] = _loc5_;
            _loc4_.buttonMode = true;
            _loc4_.mouseChildren = false;
            if(!_loc4_.hasEventListener(MouseEvent.CLICK))
            {
               _loc4_.addEventListener(MouseEvent.CLICK,gjNsRtCardClick);
            }
         }
         gjNsSetVisible(gjNsChild(gjNsRtMc,"prevBtn"),gjNsRtPage > 1);
         gjNsSetVisible(gjNsChild(gjNsRtMc,"nextBtn"),gjNsRtPage < _loc2_);
      }

      // a card: its frame, "<amount>\n<name>(s)", picked or not
      private static function gjNsRtCard(param1:MovieClip, param2:Object, param3:Boolean) : void
      {
         var _loc4_:* = null;
         param1.gotoAndStop(String(param2.code));
         _loc4_ = gjNsChild(param1,"itemType");
         if(gjNsChild(_loc4_,"highlightMC") is MovieClip)
         {
            MovieClip(gjNsChild(_loc4_,"highlightMC")).gotoAndStop(param3 ? "selected" : "unselected");
         }
         if(GJ_NS_RT_NAMES[param2.code] != null)
         {
            gjNsPvText(_loc4_,"nameTxt",String(GJ_NS_RT_NAMES[param2.code]));
         }
         gjNsPvText(_loc4_,"descTxt",gjNsThousands(int(param2.qty)) + "\n" + gjNsRtName(param1) + "(s)");
      }

      private static function gjNsRtName(param1:MovieClip) : String
      {
         var _loc2_:* = gjNsPath(param1,"itemType.nameTxt");
         return _loc2_ is TextField ? String(TextField(_loc2_).text) : "";
      }

      private static function gjNsRtCardClick(param1:MouseEvent) : void
      {
         if(gjNsRtCards[param1.currentTarget] == null)
         {
            return;
         }
         gjNsRtPick = int(gjNsRtCards[param1.currentTarget]);
         gjNsRtShow();
      }

      private static function gjNsRtTurn(param1:MouseEvent) : void
      {
         gjNsRtPage += String(param1.currentTarget.name) == "nextBtn" ? 1 : -1;
         gjNsRtShow();
      }

      private static function gjNsRtRow() : Object
      {
         var _loc1_:Array = gjNsRtData != null && gjNsRtData.exchanges is Array ? gjNsRtData.exchanges : [];
         return gjNsRtPick >= 0 && gjNsRtPick < _loc1_.length ? _loc1_[gjNsRtPick] : null;
      }

      // RedeemTicket.openBuyQuantity: the amount popup, the pet's card, or the Dragon Ball colours
      private static function gjNsRtSelect(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsRtRow();
         var _loc3_:* = null;
         var _loc4_:int = 0;
         if(_loc2_ == null)
         {
            gjNsInfo("Please select one reward.");
            return;
         }
         if(int(gjNsRtData.tickets) < 1 && _loc2_.code != "pet")
         {
            gjNsInfo("You have no Redeem Ticket. Every " + gjNsThousands(int(gjNsRtData.per_tokens)) + " tokens you buy give one.");
            return;
         }
         gjNsRtAmount = 1;
         gjNsRtColour = -1;
         if(_loc2_.code == "dragon_ball")
         {
            _loc3_ = gjNsChild(gjNsRtMc,"dbSelectMC");
            if(_loc3_ == null)
            {
               return;
            }
            _loc3_.visible = true;
            gjNsPvText(_loc3_,"txt_title","Select Dragon Ball");
            gjNsFitText(gjNsChild(_loc3_,"txt_notice"),"Note: the colour's seven Dragon Balls, two of each, for " + int(_loc2_.cost) + " tickets");
            gjNsButton(gjNsChild(_loc3_,"btnClose"),gjNsRtPopupClose);
            gjNsButton(gjNsChild(_loc3_,"buyBtn"),gjNsRtAsk,"Exchange");
            for(_loc4_ = 0; _loc4_ < 5; _loc4_++)
            {
               var box:* = gjNsChild(_loc3_,"iconMC" + _loc4_);
               if(box == null)
               {
                  continue;
               }
               gjNsSetVisible(gjNsChild(box,"tick"),false);
               if(_loc4_ < (gjNsRtData.dragon_balls as Array).length)
               {
                  gjNsItemIcon(box,{"code":String(gjNsRtData.dragon_balls[_loc4_].icon),"n":1});
               }
               gjNsRtCards[box] = _loc4_;
               box.buttonMode = true;
               if(!box.hasEventListener(MouseEvent.CLICK))
               {
                  box.addEventListener(MouseEvent.CLICK,gjNsRtColourClick);
               }
            }
            return;
         }
         _loc3_ = gjNsChild(gjNsRtMc,"qtyMC");
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.visible = true;
         gjNsButton(gjNsChild(_loc3_,"btnClose"),gjNsRtPopupClose);
         gjNsButton(gjNsChild(_loc3_,"buyBtn"),gjNsRtAsk,"Exchange");
         gjNsButton(gjNsChild(_loc3_,"nextBtn"),gjNsRtAmountTurn);
         gjNsButton(gjNsChild(_loc3_,"prevBtn"),gjNsRtAmountTurn);
         gjNsSetVisible(gjNsChild(_loc3_,"nextBtn"),_loc2_.code != "pet");
         gjNsSetVisible(gjNsChild(_loc3_,"prevBtn"),_loc2_.code != "pet");
         gjNsSetVisible(gjNsChild(_loc3_,"iconMC"),_loc2_.code != "pet");
         gjNsSetVisible(gjNsChild(_loc3_,"petIcon"),_loc2_.code == "pet");
         if(_loc2_.code == "pet")
         {
            _loc4_ = 0;
            var pet:* = gjNsChild(_loc3_,"petIcon");
            gjNsPvText(pet,"nameTxt","Pet " + String(_loc2_.name));
            gjNsFitText(gjNsChild(pet,"descTxt"),String(_loc2_.description));
            gjNsPvText(pet,"dateTxt",_loc2_.owned == true ? "You have this pet. A new Tailed Beast comes in " + _loc2_.expiry : "Pet will be refreshed in " + _loc2_.expiry);
            // the pet's full-body picture fitted in the box (Ninja Sage loads its icon "with_holder")
            var holder:MovieClip = gjNsPath(pet,"iconMc.iconHolder") as MovieClip;
            if(holder != null)
            {
               gjNsEmpty(holder);
               holder.mouseEnabled = false;
               holder.mouseChildren = false;
               var r:Rectangle = DisplayObject(gjNsChild(pet,"iconMc")).getBounds(holder);
               var box:Rectangle = new Rectangle(r.x + r.width * 0.1,r.y + r.height * 0.1,r.width * 0.8,r.height * 0.8);
               var want:String = String(_loc2_.pet);
               gjNsRtPetShown = want;
               gjEncyPicture("swf/pets/" + String(_loc2_.swf) + ".swf",String(_loc2_.cls),function(pic:MovieClip):void
               {
                  if(pic == null || gjNsRtMc == null || gjNsRtPetShown != want)
                  {
                     return;
                  }
                  gjNsEmpty(holder);
                  holder.addChild(pic);
                  gjEncyFit(pic,box);
               });
            }
         }
         gjNsRtAmountShow();
      }

      private static function gjNsRtAmountShow() : void
      {
         var _loc1_:Object = gjNsRtRow();
         var _loc2_:* = gjNsChild(gjNsRtMc,"qtyMC");
         var _loc3_:MovieClip = gjNsChild(_loc2_,"iconMC") as MovieClip;
         if(_loc1_ == null || _loc2_ == null)
         {
            return;
         }
         gjNsPvText(_loc2_,"amountTxt",String(gjNsRtAmount));
         if(_loc3_ != null && _loc1_.code != "pet")
         {
            gjNsRtCard(_loc3_,_loc1_,false);
            gjNsPvText(gjNsChild(_loc3_,"itemType"),"descTxt",gjNsThousands(int(_loc1_.qty) * gjNsRtAmount) + " " + gjNsRtName(_loc3_) + "(s)");
         }
      }

      private static function gjNsRtAmountTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = gjNsRtAmount + (String(param1.currentTarget.name) == "nextBtn" ? 1 : -1);
         if(_loc2_ < 1)
         {
            return;
         }
         if(_loc2_ > int(gjNsRtData.tickets))
         {
            gjNsInfo("You cannot use more tickets than you have.");
            return;
         }
         gjNsRtAmount = _loc2_;
         gjNsRtAmountShow();
      }

      private static function gjNsRtColourClick(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsRtMc,"dbSelectMC");
         gjNsRtColour = int(gjNsRtCards[param1.currentTarget]);
         for(var i:int = 0; i < 5; i++)
         {
            gjNsSetVisible(gjNsPath(_loc2_,"iconMC" + i + ".tick"),i == gjNsRtColour);
         }
      }

      // RedeemTicket.openConfirmation
      private static function gjNsRtAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsRtRow();
         var _loc3_:int = 0;
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.code == "dragon_ball")
         {
            if(gjNsRtColour < 0)
            {
               gjNsInfo("Please select a Dragon Ball colour.");
               return;
            }
            Main.showConfirmation("Exchange " + int(_loc2_.cost) + " tickets for this Dragon Ball package?",gjNsRtGo,gjDealsNothing);
            return;
         }
         _loc3_ = _loc2_.code == "pet" ? 1 : gjNsRtAmount;
         Main.showConfirmation("Are you sure you want to exchange " + _loc3_ + " ticket" + (_loc3_ > 1 ? "s" : "") + " for " + (_loc2_.code == "pet" ? String(_loc2_.name) : gjNsThousands(int(_loc2_.qty) * _loc3_) + " " + gjNsRtName(gjNsChild(gjNsRtMc,"item" + (gjNsRtPick % 5)) as MovieClip) + "(s)") + "?",gjNsRtGo,gjDealsNothing);
      }

      private static function gjNsRtGo(... rest) : void
      {
         var _loc2_:Object = gjNsRtRow();
         var _loc3_:String = null;
         if(_loc2_ == null)
         {
            return;
         }
         _loc3_ = String(_loc2_.code) + "-" + (_loc2_.code == "pet" || _loc2_.code == "dragon_ball" ? 1 : gjNsRtAmount) + (_loc2_.code == "dragon_ball" ? "-" + gjNsRtColour : "");
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"redeem","exchange",_loc3_,Main.getHash("redeem" + "exchange" + _loc3_),"ns"],gjNsRtOnAct);
      }

      // RedeemTicket.onExchange: the items in 3.3's reward popup, points and kunai in a message
      private static function gjNsRtOnAct(param1:Object) : void
      {
         if(gjNsRtMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjNsRtPopupClose();
         if(param1.update_inventory != null)
         {
            if(!(param1.update_inventory.add_item_id is Array) || (param1.update_inventory.add_item_id as Array).length == 0)
            {
               param1.update_inventory.showPopup = false;
            }
            Main.validateAmfResponse(param1);
         }
         gjSndReward();
         if(param1.update_inventory == null || param1.update_inventory.showPopup === false)
         {
            gjNsInfo(param1.message ? String(param1.message) : "Exchanged!");
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjNsRtData = param1.panel.ns;
            gjNsRtShow();
         }
      }

      private static function gjNsRtPopupClose(... rest) : void
      {
         gjNsSetVisible(gjNsChild(gjNsRtMc,"qtyMC"),false);
         gjNsSetVisible(gjNsChild(gjNsRtMc,"dbSelectMC"),false);
         gjNsRtAmount = 1;
         gjNsRtColour = -1;
      }

      private static function gjNsRtClose(... rest) : void
      {
         gjNsRtMc = null;
         gjNsRtData = null;
         gjNsScreenClose();
      }

      // ---- Arena Statistic (id.ninjasage.features.ArenaStatistic, the Profile of its Arena village;
      // the "arenastat" window of App\Game\Ui, tab "ns"): this season's and every season's Arena
      // battles. Quick Matches stand where Ninja Sage counts attacks and Tournaments where it counts
      // defences (the art's words: ns-panels.mjs TEXTS); no Shadow War squads here ----
      private static var gjNsAsMc:MovieClip = null;

      private static var gjNsAsData:Object = null;

      private static var gjNsAsIndex:int = 0;

      private static const GJ_NS_AS_PLACEHOLDER:String = "Season number";

      public static function gjNsArenaStat(... rest) : void
      {
         gjNsScreenOpen("ArenaStatistic",gjNsAsReady);
      }

      private static function gjNsAsReady(param1:MovieClip) : void
      {
         gjNsAsMc = param1;
         gjNsAsData = null;
         gjNsAsIndex = 0;
         gjNsScreenFitStage(param1);
         gjNsSetVisible(gjNsChild(param1,"detailMC"),false);
         gjNsSetVisible(gjNsChild(param1,"squadIcon"),false);
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsAsClose);
         gjNsButton(gjNsChild(param1,"btn_view_more"),gjNsAsMore);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"arenastat","ns"],gjNsAsOnData);
      }

      private static function gjNsAsOnData(param1:Object) : void
      {
         if(gjNsAsMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null || !(param1.panel.ns.seasonal is Array) || param1.panel.ns.seasonal.length == 0)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Arena statistics are not available right now.");
            return;
         }
         gjNsAsData = param1.panel.ns;
         gjNsAsShow();
      }

      // ArenaStatistic.initUI: the ninja (model, head, name, level, league) and this season / overall
      private static function gjNsAsShow() : void
      {
         var _loc1_:* = Main.getMainChar();
         var _loc2_:Object = gjNsAsData.seasonal[0];
         var _loc3_:Object = gjNsAsData.overall;
         var _loc4_:* = gjNsChild(gjNsAsMc,"seasonalStatsMC");
         var _loc5_:* = gjNsChild(gjNsAsMc,"overallStatsMC");
         var _loc6_:* = gjNsChild(gjNsAsMc,"infoMC");
         var _loc7_:MovieClip = gjNsChild(gjNsAsMc,"leagueIcon") as MovieClip;
         try
         {
            gjNsDress(gjNsChild(gjNsAsMc,"char_mc") as MovieClip,String(_loc1_.getHair()),String(_loc1_.getBodySet()),String(_loc1_.getBackItem()) != "" ? String(_loc1_.getBackItem()) : null,String(_loc1_.getWeapon()),int(_loc1_.getGender()));
         }
         catch(e:Error)
         {
         }
         gjNsCircleHead(gjNsChild(_loc6_,"holder"),_loc1_);
         if(_loc7_ != null)
         {
            _loc7_.gotoAndStop(Math.min(_loc7_.totalFrames,int(gjNsAsData.league) + 1));
         }
         gjNsPvText(_loc6_,"txt_name",String(gjNsAsData.name));
         gjNsPvText(_loc6_,"txt_level","Lv. " + int(gjNsAsData.level));
         gjNsPvText(_loc4_,"txt_season","Season " + int(_loc2_.season));
         gjNsPvText(_loc4_,"txt_season_date",String(_loc2_.started_at) + " - " + String(_loc2_.ended_at));
         gjNsPvText(_loc4_,"txt_total_battle",String(int(_loc2_.stats.total_battles)));
         gjNsAsRate(_loc4_,"win_rate_attack",_loc2_.stats.win_rate_attack);
         gjNsAsRate(_loc4_,"win_rate_defend",_loc2_.stats.win_rate_defend);
         gjNsPvText(_loc5_,"txt_played_season",String(int(_loc3_.seasons_played)));
         gjNsPvText(_loc5_,"txt_total_battle",String(int(_loc3_.total_battles)));
         gjNsAsRate(_loc5_,"win_rate_attack",_loc3_.overall_attack_win_rate);
         gjNsAsRate(_loc5_,"win_rate_defend",_loc3_.overall_defend_win_rate);
      }

      // the ninja's head in the round frame of a Ninja Sage head holder (Ninja Sage fills its own head
      // template there, drawn up from the holder): the frame is the smallest unnamed part around the
      // holder (gjEncyBox), the head goes beside the holder in the frame's middle at 84 % of it
      private static function gjNsCircleHead(param1:*, param2:*) : void
      {
         var _loc3_:DisplayObjectContainer = param1 is DisplayObject ? DisplayObject(param1).parent : null;
         var _loc4_:Rectangle = null;
         var _loc5_:MovieClip = null;
         if(_loc3_ == null || param2 == null)
         {
            return;
         }
         _loc4_ = gjEncyBox(DisplayObject(param1));
         if(_loc4_ == null)
         {
            gjNsDtHead(param1,param2);
            return;
         }
         try
         {
            _loc5_ = param2.getHead();
         }
         catch(e:Error)
         {
            return;
         }
         if(_loc5_ == null)
         {
            return;
         }
         _loc4_ = gjNsRectIn(_loc4_,DisplayObject(param1),_loc3_);
         _loc4_ = new Rectangle(_loc4_.x + _loc4_.width * 0.08,_loc4_.y + _loc4_.height * 0.08,_loc4_.width * 0.84,_loc4_.height * 0.84);
         if(_loc3_.getChildByName("gjHead") != null)
         {
            _loc3_.removeChild(_loc3_.getChildByName("gjHead"));
         }
         DisplayObject(param1).visible = false;
         _loc5_.name = "gjHead";
         _loc5_.mouseEnabled = false;
         _loc5_.mouseChildren = false;
         _loc3_.addChildAt(_loc5_,_loc3_.getChildIndex(DisplayObject(param1)) + 1);
         gjEncyFit(_loc5_,_loc4_);
      }

      // "txt_<name>" n %, its bar "bar_<name>" filled to n %
      private static function gjNsAsRate(param1:*, param2:String, param3:*) : void
      {
         var _loc4_:* = gjNsPath(param1,"bar_" + param2 + ".bar");
         gjNsPvText(param1,"txt_" + param2,int(param3) + "%");
         if(_loc4_ is DisplayObject)
         {
            DisplayObject(_loc4_).scaleX = Math.min(Math.max(Number(param3) / 100,0),1);
         }
      }

      // ArenaStatistic.openViewMore: the detail popup, seasonal tab first
      private static function gjNsAsMore(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsAsMc,"detailMC");
         var _loc3_:* = gjNsPath(_loc2_,"seasonalStatsMC.txt_search");
         if(_loc2_ == null || gjNsAsData == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjNsAsIndex = 0;
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsAsLess);
         gjEncyCellButton(gjNsChild(_loc2_,"btn_seasonal_stats") as MovieClip,gjNsAsTabClick);
         gjEncyCellButton(gjNsChild(_loc2_,"btn_overall_stats") as MovieClip,gjNsAsTabClick);
         gjNsButton(gjNsPath(_loc2_,"seasonalStatsMC.btn_search"),gjNsAsSearch);
         gjNsButton(gjNsPath(_loc2_,"seasonalStatsMC.btn_prev"),gjNsAsTurn);
         gjNsButton(gjNsPath(_loc2_,"seasonalStatsMC.btn_next"),gjNsAsTurn);
         if(_loc3_ is TextField)
         {
            TextField(_loc3_).type = TextFieldType.INPUT;
            TextField(_loc3_).restrict = "0-9";
            TextField(_loc3_).maxChars = 4;
            TextField(_loc3_).text = GJ_NS_AS_PLACEHOLDER;
            TextField(_loc3_).textColor = 10066329;
            if(!TextField(_loc3_).hasEventListener(FocusEvent.FOCUS_IN))
            {
               TextField(_loc3_).addEventListener(FocusEvent.FOCUS_IN,gjNsAsFocusIn);
               TextField(_loc3_).addEventListener(FocusEvent.FOCUS_OUT,gjNsAsFocusOut);
            }
         }
         gjNsAsTab("seasonal_stats");
      }

      private static function gjNsAsTabClick(param1:MouseEvent) : void
      {
         gjNsAsTab(String(param1.currentTarget.name).replace("btn_",""));
      }

      // ArenaStatistic.changeTab: frame 3 marks the open tab
      private static function gjNsAsTab(param1:String) : void
      {
         var _loc2_:* = gjNsChild(gjNsAsMc,"detailMC");
         var _loc3_:MovieClip = gjNsChild(_loc2_,"btn_seasonal_stats") as MovieClip;
         var _loc4_:MovieClip = gjNsChild(_loc2_,"btn_overall_stats") as MovieClip;
         if(_loc3_ != null)
         {
            _loc3_.gotoAndStop(param1 == "seasonal_stats" ? 3 : 1);
         }
         if(_loc4_ != null)
         {
            _loc4_.gotoAndStop(param1 == "overall_stats" ? 3 : 1);
         }
         gjNsSetVisible(gjNsChild(_loc2_,"seasonalStatsMC"),param1 == "seasonal_stats");
         gjNsSetVisible(gjNsChild(_loc2_,"overallStatsMC"),param1 == "overall_stats");
         if(param1 == "seasonal_stats")
         {
            gjNsAsSeasonal();
         }
         else
         {
            gjNsAsOverall();
         }
      }

      // ArenaStatistic.renderOverallStats
      private static function gjNsAsOverall() : void
      {
         var _loc1_:* = gjNsPath(gjNsAsMc,"detailMC.overallStatsMC");
         var _loc2_:Object = gjNsAsData.overall;
         var _loc3_:* = gjNsChild(_loc1_,"txt_performance_grade");
         gjNsPvText(_loc1_,"txt_total_attack",String(int(_loc2_.total_attacks)));
         gjNsPvText(_loc1_,"txt_total_attack_win",String(int(_loc2_.total_attack_wins)));
         gjNsAsRate(_loc1_,"overall_attack_win_rate",_loc2_.overall_attack_win_rate);
         gjNsPvText(_loc1_,"txt_total_defend",String(int(_loc2_.total_defends)));
         gjNsPvText(_loc1_,"txt_total_defend_win",String(int(_loc2_.total_defend_wins)));
         gjNsAsRate(_loc1_,"overall_defend_win_rate",_loc2_.overall_defend_win_rate);
         gjNsPvText(_loc1_,"txt_total_battle",String(int(_loc2_.total_battles)));
         gjNsPvText(_loc1_,"txt_avg_battle_season",String(_loc2_.avg_battles_per_season));
         gjNsPvText(_loc1_,"txt_performance_grade",String(_loc2_.performance_grade));
         if(_loc3_ is TextField)
         {
            TextField(_loc3_).textColor = gjNsAsGradeColor(String(_loc2_.performance_grade));
         }
         gjNsAsRate(_loc1_,"overall_win_rate",_loc2_.overall_win_rate);
         gjNsPvText(_loc1_,"txt_best_season",String(_loc2_.best_season));
         gjNsAsRate(_loc1_,"best_season_win_rate",_loc2_.best_season_win_rate);
         gjNsPvText(_loc1_,"txt_worst_season",String(_loc2_.worst_season));
         gjNsAsRate(_loc1_,"worst_season_win_rate",_loc2_.worst_season_win_rate);
         gjNsPvText(_loc1_,"txt_played_season",String(int(_loc2_.seasons_played)));
      }

      // ArenaStatistic.renderSeasonalStats
      private static function gjNsAsSeasonal() : void
      {
         var _loc1_:* = gjNsPath(gjNsAsMc,"detailMC.seasonalStatsMC");
         var _loc2_:Array = gjNsAsData.seasonal as Array;
         var _loc3_:Object = _loc2_[gjNsAsIndex];
         gjNsPvText(_loc1_,"txt_total_attack",String(int(_loc3_.stats.attacks)));
         gjNsPvText(_loc1_,"txt_total_attack_win",String(int(_loc3_.stats.attack_win)));
         gjNsAsRate(_loc1_,"win_rate_attack",_loc3_.stats.win_rate_attack);
         gjNsPvText(_loc1_,"txt_total_defend",String(int(_loc3_.stats.defends)));
         gjNsPvText(_loc1_,"txt_total_defend_win",String(int(_loc3_.stats.defend_win)));
         gjNsAsRate(_loc1_,"win_rate_defend",_loc3_.stats.win_rate_defend);
         gjNsPvText(_loc1_,"txt_avg_battle_time",String(_loc3_.stats.avg_battle_time));
         gjNsPvText(_loc1_,"txt_total_battle",String(int(_loc3_.stats.total_battles)));
         gjNsPvText(_loc1_,"txt_season_start_date",String(_loc3_.started_at));
         gjNsPvText(_loc1_,"txt_season_end_date",String(_loc3_.ended_at));
         gjNsPvText(_loc1_,"txt_season","Season " + int(_loc3_.season));
         // ArenaStatistic.updateSeasonPageButton: prev = an older season, next = a newer one
         gjNsSetVisible(gjNsChild(_loc1_,"btn_prev"),gjNsAsIndex < _loc2_.length - 1);
         gjNsSetVisible(gjNsChild(_loc1_,"btn_next"),gjNsAsIndex > 0);
      }

      private static function gjNsAsTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = (gjNsAsData.seasonal as Array).length;
         if(String(param1.currentTarget.name) == "btn_prev" && gjNsAsIndex < _loc2_ - 1)
         {
            gjNsAsIndex++;
         }
         else if(String(param1.currentTarget.name) == "btn_next" && gjNsAsIndex > 0)
         {
            gjNsAsIndex--;
         }
         gjNsAsSeasonal();
      }

      // ArenaStatistic.onSearch
      private static function gjNsAsSearch(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsPath(gjNsAsMc,"detailMC.seasonalStatsMC.txt_search");
         var _loc3_:int = _loc2_ is TextField ? int(TextField(_loc2_).text) : 0;
         var _loc4_:Array = gjNsAsData.seasonal as Array;
         for(var i:int = 0; i < _loc4_.length; i++)
         {
            if(int(_loc4_[i].season) == _loc3_)
            {
               gjNsAsIndex = i;
               gjNsAsSeasonal();
               return;
            }
         }
         gjNsInfo("Season not found");
      }

      private static function gjNsAsFocusIn(param1:FocusEvent) : void
      {
         if(TextField(param1.currentTarget).text == GJ_NS_AS_PLACEHOLDER)
         {
            TextField(param1.currentTarget).text = "";
            TextField(param1.currentTarget).textColor = 0;
         }
      }

      private static function gjNsAsFocusOut(param1:FocusEvent) : void
      {
         if(TextField(param1.currentTarget).text == "")
         {
            TextField(param1.currentTarget).text = GJ_NS_AS_PLACEHOLDER;
            TextField(param1.currentTarget).textColor = 10066329;
         }
      }

      private static function gjNsAsGradeColor(param1:String) : uint
      {
         switch(param1.toUpperCase())
         {
            case "S+":
               return 16766720;
            case "S":
               return 16770919;
            case "A+":
               return 14819071;
            case "A":
               return 14456831;
            case "B+":
               return 2003199;
            case "B":
               return 9955583;
            case "C+":
               return 3329330;
            case "C":
               return 7130992;
            default:
               return 16777215;
         }
      }

      private static function gjNsAsLess(param1:MouseEvent) : void
      {
         gjNsSetVisible(gjNsChild(gjNsAsMc,"detailMC"),false);
         gjNsAsIndex = 0;
      }

      private static function gjNsAsClose(... rest) : void
      {
         gjNsAsMc = null;
         gjNsAsData = null;
         gjNsScreenClose();
      }

      // ---- Arena Preset (id.ninjasage.features.ArenaPreset, the Preset of its Arena village; the
      // "arenapreset" window of App\Game\Ui, tab "ns"): four saved sets of gear, jutsu and pet. Use
      // puts one on the way 3.3's Gear menu does (MapMenu: the piece taken off goes back into the bag,
      // the one put on leaves it) and saves it with Character.equipCharacter, which the server checks,
      // and puts its pet out the way the Pets menu does (CharacterDAO.activatePet / deactivatePet);
      // Save (Ninja Sage's Edit; the art's word: ns-panels.mjs TEXTS) keeps what the ninja has on now.
      // Ninja Sage's own editors (Wardrobe, SkillInventory, PetInventory) stay hidden: 3.3's Gear,
      // Jutsu and Pets menus are the editors here ----
      private static var gjNsApMc:MovieClip = null;

      private static var gjNsApData:Object = null;

      private static var gjNsApRows:Dictionary = new Dictionary(true);

      private static var gjNsApPick:int = -1;

      // what Use could not put on ("weapon", "pet"...), a word about the pet, and the preset's pet id,
      // while the pet's call runs
      private static var gjNsApMissing:Array = null;

      private static var gjNsApNote:String = "";

      private static var gjNsApPet:uint = 0;

      public static function gjNsArenaPreset(... rest) : void
      {
         gjNsScreenOpen("ArenaPreset",gjNsApReady);
      }

      private static function gjNsApReady(param1:MovieClip) : void
      {
         gjNsApMc = param1;
         gjNsApData = null;
         gjNsApPick = -1;
         if(param1.parent != null)
         {
            gjNsSetVisible(gjNsChild(param1.parent,"Wardrobe"),false);
            gjNsSetVisible(gjNsChild(param1.parent,"SkillInventory"),false);
            gjNsSetVisible(gjNsChild(param1.parent,"PetInventory"),false);
         }
         gjNsScreenFitStage(param1);
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsApClose);
         gjNsPvText(param1,"titleTxt","Arena Preset Selection");
         gjNsPvText(param1,"currentPresetTxt","");
         for(var i:int = 0; i < 4; i++)
         {
            gjNsSetVisible(gjNsChild(param1,"preset_" + i),false);
         }
         gjNsApLoad();
      }

      private static function gjNsApLoad(... rest) : void
      {
         if(gjNsApMc != null)
         {
            Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"arenapreset","ns"],gjNsApOnData);
         }
      }

      private static function gjNsApOnData(param1:Object) : void
      {
         if(gjNsApMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Arena presets are not available right now.");
            return;
         }
         gjNsApData = param1.panel.ns;
         gjNsApShow();
      }

      // ArenaPreset.initUI: a row per preset (Use hidden on the one worn, "Used" on it instead)
      private static function gjNsApShow() : void
      {
         var _loc1_:Array = gjNsApData.presets as Array;
         var _loc2_:* = null;
         var _loc3_:Object = null;
         gjNsPvText(gjNsApMc,"currentPresetTxt","Current Preset: " + (String(gjNsApData.current) != "" ? String(gjNsApData.current) : "none"));
         for(var i:int = 0; i < 4; i++)
         {
            _loc2_ = gjNsChild(gjNsApMc,"preset_" + i);
            _loc3_ = _loc1_ != null && i < _loc1_.length ? _loc1_[i] : null;
            gjNsSetVisible(_loc2_,_loc3_ != null);
            if(_loc2_ == null || _loc3_ == null)
            {
               continue;
            }
            gjNsPvText(_loc2_,"nameTxt",String(_loc3_.name));
            gjNsSetVisible(gjNsChild(_loc2_,"usedTxt"),_loc3_.used == true);
            gjNsSetVisible(gjNsChild(_loc2_,"btn_use"),_loc3_.used != true && _loc3_.saved == true);
            gjNsApRows[gjNsChild(_loc2_,"btn_use")] = i;
            gjNsApRows[gjNsChild(_loc2_,"btn_edit")] = i;
            gjNsButton(gjNsChild(_loc2_,"btn_use"),gjNsApUseClick);
            gjNsButton(gjNsChild(_loc2_,"btn_edit"),gjNsApEditClick);
            gjNsTip(_loc2_,"<b>" + String(_loc3_.name) + "</b><br>" + String(_loc3_.tip).split("\n").join("<br>"));
         }
      }

      private static function gjNsApRow() : Object
      {
         var _loc1_:Array = gjNsApData != null ? gjNsApData.presets as Array : null;
         return _loc1_ != null && gjNsApPick >= 0 && gjNsApPick < _loc1_.length ? _loc1_[gjNsApPick] : null;
      }

      private static function gjNsApUseClick(param1:MouseEvent) : void
      {
         gjNsApPick = gjNsApRows[param1.currentTarget] != null ? int(gjNsApRows[param1.currentTarget]) : -1;
         var _loc2_:Object = gjNsApRow();
         if(_loc2_ == null || _loc2_.data == null)
         {
            return;
         }
         Main.showConfirmation("Put on " + String(_loc2_.name) + "?",gjNsApUse,gjDealsNothing);
      }

      private static function gjNsApEditClick(param1:MouseEvent) : void
      {
         gjNsApPick = gjNsApRows[param1.currentTarget] != null ? int(gjNsApRows[param1.currentTarget]) : -1;
         var _loc2_:Object = gjNsApRow();
         if(_loc2_ == null)
         {
            return;
         }
         Main.showConfirmation("Save the gear, jutsu and pet you have on now as " + String(_loc2_.name) + "?",gjNsApSave,gjDealsNothing);
      }

      private static function gjNsApSave(... rest) : void
      {
         var _loc1_:String = String(gjNsApPick);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"arenapreset","save",_loc1_,Main.getHash("arenapreset" + "save" + _loc1_),"ns"],gjNsApOnSave);
      }

      private static function gjNsApOnSave(param1:Object) : void
      {
         if(gjNsApMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjNsInfo(param1.message ? String(param1.message) : "Saved.");
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjNsApData = param1.panel.ns;
            gjNsApShow();
         }
      }

      // the Gear menu's steps for each piece that changes (MapMenu BTN_WEAPON / BTN_CLOTHING /
      // BTN_BACKITEM / accessory), the jutsu the ninja still knows, 3.3's own save, then the pet
      private static function gjNsApUse(... rest) : void
      {
         var _loc1_:Object = gjNsApRow();
         var _loc2_:Object = _loc1_ != null ? _loc1_.data : null;
         var _loc3_:* = Main.getMainChar();
         var _loc4_:Array = [];
         var _loc5_:Array = [];
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:* = null;
         if(_loc2_ == null || _loc3_ == null)
         {
            return;
         }
         try
         {
            _loc6_ = String(_loc2_.weapon);
            if(_loc6_ != "" && _loc6_ != String(_loc3_.getrealWeapon()))
            {
               if(_loc3_.hasItem("weapon",_loc6_))
               {
                  if(_loc3_.setWeapon(_loc6_))
                  {
                     _loc3_.removeInventory("weapon",_loc6_);
                  }
               }
               else
               {
                  _loc4_.push("weapon");
               }
            }
            _loc6_ = String(_loc2_.set);
            if(_loc6_ != "" && _loc6_ != String(_loc3_.getrealBodySet()))
            {
               if(_loc3_.hasItem("body_set",_loc6_))
               {
                  _loc3_.addInventory("body_set",_loc3_.getrealBodySet());
                  _loc3_.removeInventory("body_set",_loc6_);
                  _loc3_.setBodySet(_loc6_);
               }
               else
               {
                  _loc4_.push("clothing");
               }
            }
            _loc6_ = String(_loc2_.back);
            if(_loc6_ != String(_loc3_.getrealBackItem()))
            {
               if(_loc6_ == "")
               {
                  _loc3_.setBackItem("");
               }
               else if(_loc3_.hasItem("back",_loc6_))
               {
                  if(_loc3_.setBackItem(_loc6_))
                  {
                     _loc3_.removeInventory("back",_loc6_);
                  }
               }
               else
               {
                  _loc4_.push("back item");
               }
            }
            _loc6_ = String(_loc2_.accessory);
            if(_loc6_ != String(_loc3_.getAccessory()))
            {
               if(_loc6_ == "")
               {
                  _loc3_.setAccessory("");
               }
               else if(_loc3_.hasItem("accessory",_loc6_))
               {
                  if(_loc3_.setAccessory(_loc6_))
                  {
                     _loc3_.removeInventory("accessory",_loc6_);
                  }
               }
               else
               {
                  _loc4_.push("accessory");
               }
            }
            for each(var s:* in (_loc2_.skills is Array ? _loc2_.skills : []))
            {
               if(_loc3_.hasSkill(String(s)) || _loc3_.getSkillListArr().indexOf(String(s)) >= 0)
               {
                  _loc5_.push(String(s));
               }
            }
            if(_loc5_.length > 0)
            {
               _loc3_.setSkillList(_loc5_);
            }
            _loc3_.equipCharacter();
            _loc3_.customizeCharacter();
            Main.updateMenu();
         }
         catch(e:Error)
         {
            Out.error("Panel","gjNsApUse :: " + e.message);
            gjNsInfo("Your gear could not be changed. Please try again.");
            return;
         }
         gjNsApMissing = _loc4_;
         gjNsApNote = "";
         gjNsApPet = 0;
         // the pet (MapMenu activatePet / deactivatePet; a pet in training stays where it is)
         _loc6_ = _loc2_.pet != null ? String(_loc2_.pet) : "";
         _loc7_ = _loc3_.pet != null ? String(_loc3_.pet.getPetId()) : "";
         if(_loc6_ != _loc7_)
         {
            if(_loc6_ == "")
            {
               Main.amfClient.service("CharacterDAO.deactivatePet",[Account.getAccountSessionKey(),uint(_loc7_)],gjNsApOnPet);
               return;
            }
            _loc8_ = _loc3_.getPetById(uint(_loc6_));
            if(_loc8_ == null)
            {
               _loc4_.push("pet");
            }
            else if(_loc8_.training != null)
            {
               gjNsApNote = " The preset\'s pet is training, so your pet did not change.";
            }
            else
            {
               gjNsApPet = uint(_loc6_);
               Main.amfClient.service("CharacterDAO.activatePet",[Account.getAccountSessionKey(),gjNsApPet],gjNsApOnPet);
               return;
            }
         }
         gjNsApDone();
      }

      // the Pets menu's activatePetResult / deactivatePetResult on the ninja, then Use's message
      private static function gjNsApOnPet(param1:Object) : void
      {
         var _loc2_:* = Main.getMainChar();
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsApNote = " Your pet could not be changed: " + (param1 != null && param1.error ? String(param1.error) : "please try again.");
         }
         else
         {
            try
            {
               if(gjNsApPet > 0)
               {
                  _loc2_.activatePet(gjNsApPet);
               }
               else
               {
                  _loc2_.deactivatePet();
               }
            }
            catch(e:Error)
            {
               Out.error("Panel","gjNsApOnPet :: " + e.message);
            }
         }
         gjNsApDone();
      }

      private static function gjNsApDone() : void
      {
         var _loc1_:Object = gjNsApRow();
         var _loc2_:Array = gjNsApMissing != null ? gjNsApMissing : [];
         var _loc3_:String = _loc1_ != null ? String(_loc1_.name) : "The preset";
         gjNsApMissing = null;
         if(gjNsApMc == null)
         {
            return;
         }
         gjNsInfo((_loc2_.length > 0 ? _loc3_ + " is on, without the " + _loc2_.join(", ") + " you no longer have." : _loc3_ + " is on.") + gjNsApNote);
         gjNsApNote = "";
         // the save reaches the server first, then the rows show which preset is worn
         setTimeout(gjNsApLoad,1500);
      }

      private static function gjNsApClose(... rest) : void
      {
         gjNsApMc = null;
         gjNsApData = null;
         gjNsScreenClose();
      }

      // ---- Wall of Fame (Panels.WallOfFame; tools/ninjasage/fame_art.py -> gj/ns/WallOfFame.swf, whose
      // root is the panel; the "fame" window of App\Game\Ui: "histories" of the seasons' winning clans):
      // four seasons a page, the master's head where Ninja Sage shows the clan banner ----
      private static var gjNsFameMc:MovieClip = null;

      private static var gjNsFameList:Array = null;

      private static var gjNsFamePage:int = 1;

      private static var gjNsFameChars:Array = null;

      private static var gjNsFameWait:int = 0;

      private static var gjNsFameQueue:Array = null;

      private static var gjNsFameLoading:String = null;

      // ---- Token Spending (id.ninjasage.features.IndependenceSpending; the "spending" window of App\Game\Ui) ----
      // Thirteen milestones of tokens spent during the event, on Ninja Sage's Welcome board laid out for
      // 13 cards (tools/ninjasage/spending_art.py): Claim once reached, a tick when claimed, a lock until then.
      private static var gjNsSpendMc:MovieClip = null;

      private static var gjNsSpendReq:Dictionary = new Dictionary();

      public static function gjNsSpending() : void
      {
         gjNsScreenOpen("TokenSpending",gjNsSpendingReady);
      }

      private static function gjNsSpendingReady(param1:MovieClip) : void
      {
         gjNsSpendMc = param1;
         gjNsSpendReq = new Dictionary();
         gjNsButton(gjNsChild(param1,"closeBtn"),gjNsScreenClose);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"spending","ns"],gjNsSpendingOnData);
      }

      private static function gjNsSpendingOnData(param1:Object) : void
      {
         try
         {
            gjNsSpendingOnDataDo(param1);
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsSpendingOnData: " + e.message);
         }
      }

      private static function gjNsSpendingOnDataDo(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         var _loc7_:* = null;
         if(gjNsSpendMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Token Spending is not available right now.");
            gjNsScreenClose();
            return;
         }
         _loc2_ = param1.panel.ns;
         _loc3_ = _loc2_.rows is Array ? _loc2_.rows : [];
         if(gjNsChild(gjNsSpendMc,"titleTxt") != null)
         {
            gjNsChild(gjNsSpendMc,"titleTxt").text = "Token Spending";
         }
         _loc5_ = gjNsChild(gjNsChild(gjNsSpendMc,"dialogueMC"),"dialogueTxt");
         if(_loc5_ != null)
         {
            _loc5_.text = "You spent " + gjNsThousands(int(_loc2_.spent)) + " tokens in this event!";
         }
         for(_loc4_ = 0; _loc4_ < 13; _loc4_++)
         {
            _loc5_ = gjNsChild(gjNsSpendMc,"day_" + _loc4_);
            if(_loc5_ == null)
            {
               continue;
            }
            _loc6_ = _loc4_ < _loc3_.length ? _loc3_[_loc4_] : null;
            _loc5_.visible = _loc6_ != null;
            if(_loc6_ == null)
            {
               continue;
            }
            if(gjNsChild(_loc5_,"dayTxt") != null)
            {
               gjNsChild(_loc5_,"dayTxt").text = gjNsThousands(int(_loc6_.req));
            }
            if(gjNsChild(_loc5_,"tick") != null)
            {
               gjNsChild(_loc5_,"tick").visible = _loc6_.claimed == true;
            }
            if(gjNsChild(_loc5_,"lock") != null)
            {
               gjNsChild(_loc5_,"lock").visible = _loc6_.claimed != true && _loc6_.ready != true;
            }
            _loc7_ = gjNsChild(_loc5_,"claimBtn");
            if(_loc7_ != null)
            {
               _loc7_.visible = _loc6_.ready == true;
               gjNsSpendReq[_loc7_] = String(_loc6_.req);
               gjNsButton(_loc7_,gjNsSpendingClaim,"Claim");
            }
            if(_loc6_.items is Array && _loc6_.items.length > 0)
            {
               gjNsItemIcon(gjNsChild(_loc5_,"iconMc"),_loc6_.items[0]);
               gjNsTip(_loc5_,gjNsThousands(int(_loc6_.req)) + " tokens" + (_loc6_.owned == true ? " (you have this one)" : ""));
            }
         }
      }

      private static function gjNsSpendingClaim(param1:MouseEvent) : void
      {
         var _loc2_:String = String(gjNsSpendReq[param1.currentTarget]);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"spending","claim",_loc2_,Main.getHash("spending" + "claim" + _loc2_),"ns"],gjNsSpendingOnClaim);
      }

      private static function gjNsSpendingOnClaim(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         gjNsSpendingOnData(param1);
      }

      // ---- Seasonal Pass (App\Game\Pass\SeasonPass; client/gj/ns/SeasonPass.swf by tools/ninjasage/pass_art.py) ----
      // Ninja Sage's Dragon Hunt Reward List board: its fire row is Emblem+, the gold row Ninja Emblem,
      // the pink row Free, ten tiers a page in columns; the blue row holds the progress, the weekly
      // challenges and the buttons, drawn here in panel (1920 x 1080) coordinates.
      private static const GJ_PASS_ROWS:Array = [[4,"plus"],[3,"emblem"],[2,"free"]];

      private static var gjPassMc:MovieClip = null;

      private static var gjPassData:Object = null;

      private static var gjPassPage:int = -1;

      private static var gjPassLayer:Sprite = null;

      private static var gjPassSlotOf:Dictionary = new Dictionary(true);

      // the names of the one reward being claimed (Claim All: null, the message counts them)
      private static var gjPassClaimNames:String = null;

      public static function gjPass() : void
      {
         gjNsScreenOpen("SeasonPass",gjPassReady);
      }

      private static function gjPassReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         gjPassMc = param1;
         gjPassData = null;
         gjPassPage = -1;
         gjPassSlotOf = new Dictionary(true);
         gjNsButton(gjNsChild(param1,"btnClose"),gjPassClose);
         for(_loc2_ = 0; _loc2_ < GJ_PASS_ROWS.length; _loc2_++)
         {
            for(_loc3_ = 0; _loc3_ < 10; _loc3_++)
            {
               _loc4_ = gjNsChild(param1,"IconMc" + GJ_PASS_ROWS[_loc2_][0] + "_" + _loc3_);
               if(_loc4_ != null)
               {
                  _loc4_.visible = false;
                  gjNsButton(_loc4_,gjPassSlotClick);
               }
            }
         }
         Main.amfClient.service("SeasonPass.get",[Account.getAccountSessionKey()],gjPassOnData);
      }

      private static function gjPassClose(... rest) : void
      {
         gjPassMc = null;
         gjPassData = null;
         gjPassLayer = null;
         gjNsScreenClose();
      }

      private static function gjPassOnData(param1:Object) : void
      {
         try
         {
            if(gjPassMc == null)
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.pass == null || param1.pass.open != true)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "No pass is running right now. Watch the news!");
               gjPassClose();
               return;
            }
            gjPassData = param1.pass;
            if(gjPassPage < 0)
            {
               gjPassPage = Math.min(4,int(Math.min(int(gjPassData.tier),int(gjPassData.tiers_max) - 1) / 10));
            }
            gjPassDraw();
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjPassOnData: " + e.message);
         }
      }

      // what a track needs before its rewards can be claimed ("" when open)
      private static function gjPassNeeds(param1:String) : String
      {
         if(param1 == "plus" && gjPassData.plus != true)
         {
            return "Get Emblem+ for this pass to claim it.";
         }
         if(param1 == "emblem" && gjPassData.plus != true && gjPassData.emblem != true)
         {
            return "Claim it with a Ninja Emblem or Emblem+.";
         }
         return "";
      }

      private static function gjPassDraw() : void
      {
         var _loc1_:MovieClip = gjPassMc;
         var _loc2_:Object = gjPassData;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc10_:Rectangle = null;
         var _loc11_:TextField = null;
         var _loc12_:Boolean = false;
         var _loc13_:String = null;
         if(_loc1_ == null || _loc2_ == null)
         {
            return;
         }
         if(gjPassLayer != null && gjPassLayer.parent != null)
         {
            gjPassLayer.parent.removeChild(gjPassLayer);
         }
         gjPassLayer = new Sprite();
         gjPassLayer.mouseEnabled = false;
         gjPassText(gjNsChild(_loc1_,"titleTxt"),String(_loc2_.name));
         gjPassText(gjNsChild(_loc1_,"dec0Txt"),_loc2_.plus == true ? "Emblem+" : "Emblem+  (" + String(_loc2_.plus_price) + ")");
         gjPassText(gjNsChild(_loc1_,"dec1Txt"),"Ninja Emblem" + (_loc2_.emblem == true || _loc2_.plus == true ? "" : "  (locked)"));
         gjPassText(gjNsChild(_loc1_,"dec2Txt"),"Free");
         gjPassText(gjNsChild(_loc1_,"dec3Txt"),"Tier " + int(_loc2_.tier) + " / " + int(_loc2_.tiers_max));
         for(_loc4_ = 0; _loc4_ < 10; _loc4_++)
         {
            _loc8_ = gjPassPage * 10 + _loc4_ + 1;
            _loc6_ = _loc8_ <= _loc2_.tiers.length ? _loc2_.tiers[_loc8_ - 1] : null;
            for(_loc3_ = 0; _loc3_ < GJ_PASS_ROWS.length; _loc3_++)
            {
               _loc5_ = gjNsChild(_loc1_,"IconMc" + GJ_PASS_ROWS[_loc3_][0] + "_" + _loc4_);
               if(_loc5_ == null)
               {
                  continue;
               }
               _loc9_ = String(GJ_PASS_ROWS[_loc3_][1]);
               _loc7_ = _loc6_ != null ? _loc6_[_loc9_] : null;
               _loc5_.visible = _loc7_ != null;
               _loc5_.filters = [];
               _loc5_.alpha = 1;
               if(_loc7_ == null)
               {
                  continue;
               }
               gjNsItemIcon(_loc5_,_loc7_.items[0]);
               _loc12_ = _loc7_.claimed != true && _loc8_ <= int(_loc2_.tier) && gjPassNeeds(_loc9_) == "";
               gjPassSlotOf[_loc5_] = {"track":_loc9_,"tier":_loc8_,"can":_loc12_,"claimed":_loc7_.claimed == true,"names":(_loc7_.names as Array).join(", ")};
               _loc13_ = (_loc7_.names as Array).join(" + ");
               if(_loc7_.claimed == true)
               {
                  _loc13_ += "\n(claimed)";
               }
               else if(_loc8_ > int(_loc2_.tier))
               {
                  _loc13_ += "\nReach tier " + _loc8_ + " to claim it.";
               }
               else if(gjPassNeeds(_loc9_) != "")
               {
                  _loc13_ += "\n" + gjPassNeeds(_loc9_);
               }
               else
               {
                  _loc13_ += "\nClick to claim!";
               }
               gjNsTip(_loc5_,_loc13_);
               _loc10_ = DisplayObject(_loc5_).getBounds(_loc1_);
               if(_loc7_.claimed == true)
               {
                  _loc5_.alpha = 0.55;
                  gjPassTick(_loc10_);
               }
               else if(_loc12_)
               {
                  _loc5_.filters = [new GlowFilter(16777215,1,10,10,4,2),new GlowFilter(16769024,1,28,28,4,2)];
               }
               else
               {
                  gjPassLock(_loc10_);
               }
               if((_loc7_.items as Array).length > 1)
               {
                  _loc11_ = gjPassLabel("+" + ((_loc7_.items as Array).length - 1),18,16777215);
                  _loc11_.x = _loc10_.right - _loc11_.width - 2;
                  _loc11_.y = _loc10_.top - 2;
                  gjPassLayer.addChild(_loc11_);
               }
               if(_loc3_ == 0)
               {
                  // the tier number under its Emblem+ slot (the row's label sits above)
                  _loc11_ = gjPassLabel(String(_loc8_),24,_loc8_ <= int(_loc2_.tier) ? 16769024 : 16777215);
                  _loc11_.x = _loc10_.x + (_loc10_.width - _loc11_.width) / 2;
                  _loc11_.y = _loc10_.bottom + 2;
                  gjPassLayer.addChild(_loc11_);
               }
            }
         }
         gjPassInfoRow();
         _loc1_.addChild(gjPassLayer);
      }

      private static function gjPassText(param1:*, param2:String) : void
      {
         if(param1 != null)
         {
            param1.text = param2;
         }
      }

      // a label in the board's look: bold, with a dark outline
      private static function gjPassLabel(param1:String, param2:int, param3:uint) : TextField
      {
         var _loc4_:TextField = gjChatLabel(param1,param2,param3,true);
         _loc4_.filters = [new GlowFilter(2759716,1,4,4,8,1)];
         return _loc4_;
      }

      private static function gjPassTick(param1:Rectangle) : void
      {
         var _loc2_:Shape = new Shape();
         var _loc3_:Number = param1.width * 0.5;
         var _loc4_:Number = param1.x + param1.width * 0.5;
         var _loc5_:Number = param1.y + param1.height * 0.55;
         _loc2_.graphics.lineStyle(16,1052688,1,false,"normal","round","round");
         _loc2_.graphics.moveTo(_loc4_ - _loc3_ * 0.55,_loc5_);
         _loc2_.graphics.lineTo(_loc4_ - _loc3_ * 0.12,_loc5_ + _loc3_ * 0.42);
         _loc2_.graphics.lineTo(_loc4_ + _loc3_ * 0.62,_loc5_ - _loc3_ * 0.5);
         _loc2_.graphics.lineStyle(9,5164324,1,false,"normal","round","round");
         _loc2_.graphics.moveTo(_loc4_ - _loc3_ * 0.55,_loc5_);
         _loc2_.graphics.lineTo(_loc4_ - _loc3_ * 0.12,_loc5_ + _loc3_ * 0.42);
         _loc2_.graphics.lineTo(_loc4_ + _loc3_ * 0.62,_loc5_ - _loc3_ * 0.5);
         gjPassLayer.addChild(_loc2_);
      }

      private static function gjPassLock(param1:Rectangle) : void
      {
         var _loc2_:Shape = new Shape();
         var _loc3_:Number = param1.right - 20;
         var _loc4_:Number = param1.bottom - 22;
         _loc2_.graphics.lineStyle(5,1052688,1);
         _loc2_.graphics.drawRoundRect(_loc3_ - 9,_loc4_ - 18,18,20,14,14);
         _loc2_.graphics.lineStyle(2.5,15124530,1);
         _loc2_.graphics.drawRoundRect(_loc3_ - 9,_loc4_ - 18,18,20,14,14);
         _loc2_.graphics.lineStyle(2,1052688,1);
         _loc2_.graphics.beginFill(15124530,1);
         _loc2_.graphics.drawRoundRect(_loc3_ - 14,_loc4_ - 6,28,22,6,6);
         _loc2_.graphics.endFill();
         _loc2_.graphics.beginFill(5059881,1);
         _loc2_.graphics.drawCircle(_loc3_,_loc4_ + 4,3);
         _loc2_.graphics.endFill();
         gjPassLayer.addChild(_loc2_);
      }

      // the blue row: progress, today's pass XP, the weekly challenges, the buttons and the pages
      private static function gjPassInfoRow() : void
      {
         var _loc1_:Object = gjPassData;
         var _loc2_:Number = 440;
         var _loc3_:Number = 852;
         var _loc4_:int = int(_loc1_.tier_xp);
         var _loc5_:int = int(_loc1_.tier) >= int(_loc1_.tiers_max) ? _loc4_ : int(_loc1_.xp) % _loc4_;
         var _loc6_:Shape = new Shape();
         var _loc7_:TextField = null;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         var _loc10_:Sprite = null;
         var _loc11_:int = int(_loc1_.ends);
         _loc7_ = gjPassLabel(int(_loc1_.tier) >= int(_loc1_.tiers_max) ? "All 50 tiers done!" : "Tier " + (int(_loc1_.tier) + 1) + ":  " + gjNsThousands(_loc5_) + " / " + gjNsThousands(_loc4_) + " Pass XP",22,16777215);
         _loc7_.x = _loc2_;
         _loc7_.y = _loc3_;
         gjPassLayer.addChild(_loc7_);
         _loc6_.graphics.lineStyle(3,2759716,1);
         _loc6_.graphics.beginFill(1385278,1);
         _loc6_.graphics.drawRoundRect(_loc2_,_loc3_ + 36,440,26,26,26);
         _loc6_.graphics.endFill();
         _loc6_.graphics.lineStyle();
         _loc6_.graphics.beginFill(16762368,1);
         _loc6_.graphics.drawRoundRect(_loc2_ + 3,_loc3_ + 39,Math.max(0,434 * _loc5_ / Math.max(1,_loc4_)),20,20,20);
         _loc6_.graphics.endFill();
         gjPassLayer.addChild(_loc6_);
         _loc7_ = gjPassLabel("Today " + gjNsThousands(int(_loc1_.day_xp)) + " / " + gjNsThousands(int(_loc1_.day_cap)) + "  (battles, Arena, daily login)",17,14742015);
         _loc7_.x = _loc2_;
         _loc7_.y = _loc3_ + 70;
         gjPassLayer.addChild(_loc7_);
         _loc7_ = gjPassLabel("Ends in " + (_loc11_ >= 86400 ? int(_loc11_ / 86400) + " days" : int(_loc11_ / 3600) + " hours"),17,14742015);
         _loc7_.x = _loc2_;
         _loc7_.y = _loc3_ + 98;
         gjPassLayer.addChild(_loc7_);
         // weekly challenges
         _loc7_ = gjPassLabel("Weekly challenges",19,16769024);
         _loc7_.x = 920;
         _loc7_.y = _loc3_;
         gjPassLayer.addChild(_loc7_);
         for(_loc8_ = 0; _loc8_ < (_loc1_.weekly as Array).length; _loc8_++)
         {
            _loc9_ = _loc1_.weekly[_loc8_];
            _loc7_ = gjPassLabel((_loc9_.done == true ? "Done  " : int(_loc9_.n) + "/" + int(_loc9_.need) + "  ") + String(_loc9_.label) + "  +" + gjNsThousands(int(_loc9_.xp)),17,_loc9_.done == true ? 9433693 : 16777215);
            _loc7_.x = 920;
            _loc7_.y = _loc3_ + 30 + _loc8_ * 25;
            gjPassLayer.addChild(_loc7_);
         }
         // pages of ten tiers
         _loc10_ = gjPassArrow(-1);
         _loc10_.x = 1240;
         _loc10_.y = _loc3_ + 112;
         gjPassLayer.addChild(_loc10_);
         _loc7_ = gjPassLabel("Tiers " + (gjPassPage * 10 + 1) + "-" + (gjPassPage * 10 + 10),17,16777215);
         _loc7_.x = 1300 - _loc7_.width / 2 + 40;
         _loc7_.y = _loc3_ + 100;
         gjPassLayer.addChild(_loc7_);
         _loc10_ = gjPassArrow(1);
         _loc10_.x = 1440;
         _loc10_.y = _loc3_ + 112;
         gjPassLayer.addChild(_loc10_);
         // buttons
         _loc10_ = gjChatButton("Claim All",230,40,gjPassClaimAll,4045880);
         _loc10_.x = 1240;
         _loc10_.y = _loc3_;
         gjPassLayer.addChild(_loc10_);
         if(_loc1_.plus != true)
         {
            _loc10_ = gjChatButton("Get Emblem+  " + String(_loc1_.plus_price),230,40,gjPassBuyPlus);
            _loc10_.x = 1240;
            _loc10_.y = _loc3_ + 48;
            gjPassLayer.addChild(_loc10_);
         }
         else
         {
            _loc7_ = gjPassLabel("Emblem+ is yours!",19,16769024);
            _loc7_.x = 1240 + (230 - _loc7_.width) / 2;
            _loc7_.y = _loc3_ + 54;
            gjPassLayer.addChild(_loc7_);
         }
      }

      private static function gjPassArrow(param1:int) : Sprite
      {
         var _loc2_:Sprite = new Sprite();
         var _loc3_:Boolean = param1 < 0 ? gjPassPage > 0 : gjPassPage < 4;
         _loc2_.graphics.lineStyle(3,2759716,1);
         _loc2_.graphics.beginFill(_loc3_ ? 16762368 : 9211020,1);
         _loc2_.graphics.moveTo(-14 * param1,-15);
         _loc2_.graphics.lineTo(14 * param1,0);
         _loc2_.graphics.lineTo(-14 * param1,15);
         _loc2_.graphics.lineTo(-14 * param1,-15);
         _loc2_.graphics.endFill();
         if(_loc3_)
         {
            _loc2_.buttonMode = true;
            _loc2_.name = param1 < 0 ? "gjPassPrev" : "gjPassNext";
            _loc2_.addEventListener(MouseEvent.CLICK,gjPassTurn);
         }
         return _loc2_;
      }

      private static function gjPassTurn(param1:MouseEvent) : void
      {
         gjPassPage = Math.max(0,Math.min(4,gjPassPage + (DisplayObject(param1.currentTarget).name == "gjPassPrev" ? -1 : 1)));
         gjPassDraw();
      }

      private static function gjPassSlotClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjPassSlotOf[param1.currentTarget];
         if(_loc2_ == null || gjPassData == null)
         {
            return;
         }
         if(_loc2_.claimed == true)
         {
            return;
         }
         if(_loc2_.can != true)
         {
            gjNsInfo(int(_loc2_.tier) > int(gjPassData.tier) ? "Reach tier " + _loc2_.tier + " to claim this reward." : gjPassNeeds(String(_loc2_.track)));
            return;
         }
         gjPassClaimNames = String(_loc2_.names);
         Main.amfClient.service("SeasonPass.claim",[Account.getAccountSessionKey(),String(_loc2_.track),int(_loc2_.tier),Main.getHash(String(_loc2_.track) + int(_loc2_.tier))],gjPassOnClaim);
      }

      private static function gjPassClaimAll(param1:MouseEvent) : void
      {
         gjPassClaimNames = null;
         Main.amfClient.service("SeasonPass.claimAll",[Account.getAccountSessionKey(),Main.getHash("all")],gjPassOnClaim);
      }

      private static function gjPassOnClaim(param1:Object) : void
      {
         var _loc2_:Array = [];
         var _loc3_:Object = null;
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         _loc3_ = param1.granted;
         if(_loc3_ != null)
         {
            if(int(_loc3_.tokens) > 0)
            {
               _loc2_.push(gjNsThousands(int(_loc3_.tokens)) + " Tokens");
            }
            if(int(_loc3_.gold) > 0)
            {
               _loc2_.push(gjNsThousands(int(_loc3_.gold)) + " Gold");
            }
            if(_loc3_.add_item_id is Array && (_loc3_.add_item_id as Array).length > 0)
            {
               _loc2_.push((_loc3_.add_item_id as Array).length + ((_loc3_.add_item_id as Array).length > 1 ? " items" : " item"));
            }
            if(_loc3_.pets is Array && (_loc3_.pets as Array).length > 0)
            {
               _loc2_.push("a new pet");
            }
         }
         gjPassOnData(param1);
         if(gjPassClaimNames != null)
         {
            gjNsInfo("You got " + gjPassClaimNames + "!");
         }
         else if(_loc2_.length > 0)
         {
            gjNsInfo("You got " + _loc2_.join(", ") + "!");
         }
         gjPassClaimNames = null;
      }

      // Emblem+ is a Store package ($5) for accounts with a Ninja Emblem for good
      private static function gjPassBuyPlus(param1:MouseEvent) : void
      {
         if(gjPassData == null)
         {
            return;
         }
         if(gjPassData.lasting_emblem != true)
         {
            Main.showConfirmation("Emblem+ is for Ninja Emblem players. Get your Ninja Emblem in the Store first?",gjNsPayGo,gjDealsNothing);
            return;
         }
         if(int(gjPassData.plus_package) <= 0)
         {
            gjNsInfo("Emblem+ is not on sale right now.");
            return;
         }
         gjPayPackage(int(gjPassData.plus_package));
         gjNsInfo("Emblem+ opens in the Store. Once it is paid, open the Pass again to claim your Emblem+ rewards.");
      }

      // 50000 -> "50,000"
      private static function gjNsThousands(param1:int) : String
      {
         var _loc2_:String = String(Math.abs(param1));
         var _loc3_:String = "";
         while(_loc2_.length > 3)
         {
            _loc3_ = "," + _loc2_.substr(_loc2_.length - 3) + _loc3_;
            _loc2_ = _loc2_.substr(0,_loc2_.length - 3);
         }
         return (param1 < 0 ? "-" : "") + _loc2_ + _loc3_;
      }

      public static function gjNsFame() : void
      {
         gjNsScreenOpen("WallOfFame",gjNsFameReady,true);
      }

      private static function gjNsFameReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         gjNsFameMc = param1;
         gjNsFameList = [];
         gjNsFamePage = 1;
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"btn_next"),gjNsFameTurn);
         gjNsButton(gjNsChild(param1,"btn_prev"),gjNsFameTurn);
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            gjNsSetVisible(gjNsChild(param1,"clanWinnerMC" + _loc2_),false);
         }
         gjNsSetVisible(gjNsChild(param1,"btn_next"),false);
         gjNsSetVisible(gjNsChild(param1,"btn_prev"),false);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"fame",""],gjNsFameOnData);
      }

      private static function gjNsFameOnData(param1:Object) : void
      {
         if(gjNsFameMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Wall of Fame is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsFameList = param1.panel.histories is Array ? param1.panel.histories as Array : [];
         if(gjNsFameList.length == 0)
         {
            // also right after a season that no clan scored in (its result is only the rank-0 marker)
            gjNsInfo("No clan has won a season yet. The winners will be shown here.");
         }
         gjNsFameShow();
      }

      // WallOfFame.showWallOfFame: four seasons a page
      private static function gjNsFameShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:* = null;
         var _loc3_:Object = null;
         var _loc4_:int = Math.max(1,Math.ceil(gjNsFameList.length / 4));
         var _loc5_:Array = [];
         for(_loc1_ = 0; _loc1_ < 4; _loc1_++)
         {
            _loc2_ = gjNsChild(gjNsFameMc,"clanWinnerMC" + _loc1_);
            _loc3_ = (gjNsFamePage - 1) * 4 + _loc1_ < gjNsFameList.length ? gjNsFameList[(gjNsFamePage - 1) * 4 + _loc1_] : null;
            if(_loc2_ == null)
            {
               continue;
            }
            _loc2_.visible = _loc3_ != null;
            if(_loc2_.getChildByName("gjHead") != null)
            {
               _loc2_.removeChild(_loc2_.getChildByName("gjHead"));
            }
            if(_loc3_ == null)
            {
               continue;
            }
            gjNsSetText(gjNsChild(_loc2_,"clanSeasonTxt"),"Season " + int(_loc3_.season));
            gjNsFitText(gjNsChild(_loc2_,"clanNameTxt"),String(_loc3_.clan_name));
            gjNsFitText(gjNsChild(_loc2_,"clanMasterTxt"),String(_loc3_.master));
            gjNsSetText(gjNsChild(_loc2_,"reputationTxt"),String(_loc3_.reputation));
            gjNsSetText(gjNsChild(_loc2_,"endedDateTxt"),String(_loc3_.season_ended_at));
            if(int(_loc3_.master_id) > 0)
            {
               _loc5_.push(int(_loc3_.master_id));
            }
         }
         gjNsSetVisible(gjNsChild(gjNsFameMc,"btn_prev"),gjNsFamePage > 1);
         gjNsSetVisible(gjNsChild(gjNsFameMc,"btn_next"),gjNsFamePage < _loc4_);
         gjNsFameHeads(_loc5_);
      }

      private static function gjNsFameTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjNsFameList.length / 4));
         if(param1.currentTarget.name == "btn_next" && gjNsFamePage < _loc2_)
         {
            ++gjNsFamePage;
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsFamePage > 1)
         {
            --gjNsFamePage;
         }
         gjNsFameShow();
      }

      // the masters' heads, loaded the Divine Tree board's way (profile, then face and hair files)
      private static function gjNsFameHeads(param1:Array) : void
      {
         var _loc2_:int = 0;
         gjNsFameChars = [];
         gjNsFameWait = param1.length;
         for(_loc2_ = 0; _loc2_ < param1.length; _loc2_++)
         {
            Main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),int(param1[_loc2_]),true],gjNsFameOnProfile);
         }
      }

      private static function gjNsFameOnProfile(param1:Object) : void
      {
         if(gjNsFameMc == null || gjNsFameChars == null)
         {
            return;
         }
         try
         {
            if(param1 != null && String(param1.status) == "1" && param1.result != null)
            {
               gjNsFameChars.push(Main.createCharacter(Main.dataParser.parseRawCharacter(param1.result,true)));
            }
         }
         catch(e:Error)
         {
         }
         if(--gjNsFameWait > 0)
         {
            return;
         }
         gjNsFameQueue = [];
         for each(var c:Character in gjNsFameChars)
         {
            gjNsFameQueue.push(c.getFace(),c.getHair());
         }
         gjNsFameNext();
      }

      private static function gjNsFameNext() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         while(gjNsFameQueue != null && gjNsFameQueue.length > 0)
         {
            gjNsFameLoading = String(gjNsFameQueue.shift());
            if(!Item.hasItem(gjNsFameLoading))
            {
               Main.dynamicLoad("swf/items/" + gjNsFameLoading + ".swf",gjNsFameItemLoaded);
               return;
            }
         }
         for each(var c:Character in gjNsFameChars)
         {
            for(_loc1_ = 0; _loc1_ < 4; _loc1_++)
            {
               _loc2_ = (gjNsFamePage - 1) * 4 + _loc1_ < gjNsFameList.length ? gjNsFameList[(gjNsFamePage - 1) * 4 + _loc1_] : null;
               if(_loc2_ != null && int(_loc2_.master_id) == int(c.getCharacterId()))
               {
                  gjNsFameHead(gjNsChild(gjNsFameMc,"clanWinnerMC" + _loc1_),c);
               }
            }
         }
      }

      private static function gjNsFameItemLoaded(param1:MovieClip) : void
      {
         var _loc2_:Item = null;
         if(gjNsFameMc == null)
         {
            return;
         }
         if(param1 != null && !Item.hasItem(gjNsFameLoading))
         {
            _loc2_ = new Item(gjNsFameLoading);
            _loc2_.setSwf(param1);
            Item.setItem(_loc2_);
         }
         gjNsFameNext();
      }

      // the head on its card, in the room between the season line and the clan name
      private static function gjNsFameHead(param1:*, param2:Character) : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:Rectangle = null;
         var _loc5_:Rectangle = null;
         var _loc6_:Number = NaN;
         var _loc7_:* = gjNsChild(param1,"clanSeasonTxt");
         var _loc8_:* = gjNsChild(param1,"clanNameTxt");
         if(!(param1 is DisplayObjectContainer) || _loc7_ == null || _loc8_ == null)
         {
            return;
         }
         try
         {
            _loc3_ = param2.getHead();
         }
         catch(e:Error)
         {
            return;
         }
         if(_loc3_ == null)
         {
            return;
         }
         if(param1.getChildByName("gjHead") != null)
         {
            param1.removeChild(param1.getChildByName("gjHead"));
         }
         _loc3_.name = "gjHead";
         _loc3_.mouseEnabled = false;
         _loc3_.mouseChildren = false;
         param1.addChild(_loc3_);
         _loc5_ = DisplayObject(_loc7_).getBounds(param1);
         _loc5_ = new Rectangle(_loc5_.x,_loc5_.bottom + 4,_loc5_.width,DisplayObject(_loc8_).getBounds(param1).top - _loc5_.bottom - 8);
         _loc4_ = _loc3_.getBounds(_loc3_);
         if(_loc4_.width <= 0 || _loc4_.height <= 0 || _loc5_.height <= 0)
         {
            return;
         }
         _loc6_ = Math.min(_loc5_.height / _loc4_.height,_loc5_.width * 0.95 / _loc4_.width);
         _loc3_.scaleX = _loc3_.scaleY = _loc6_;
         _loc3_.x = _loc5_.x + _loc5_.width / 2 - (_loc4_.x + _loc4_.width / 2) * _loc6_;
         _loc3_.y = _loc5_.y + _loc5_.height / 2 - (_loc4_.y + _loc4_.height / 2) * _loc6_;
      }

      // ---- Mission Spin (id.ninjasage.features.SpinMission, "Grade S Mission Reward"; the "spin"
      // window of App\Game\Ui: six prizes, spins from missions won today) ----
      private static var gjNsSpinMc:MovieClip = null;

      private static var gjNsSpinView:Object = null;

      private static var gjNsSpinTimer:Timer = null;

      private static var gjNsSpinTimes:Array = null;

      private static var gjNsSpinPos:int = -1;

      private static var gjNsSpinResult:Object = null;

      // GENJUTSU: Pet Villa, Ninja Sage's PetVilla (gj/ns/PetVilla.swf cut from NinjaSage.swf by
      // tools/ninjasage/core_panels.py) on Ninja Sage's rules (server App\Game\Ui\Panels\PetVilla, GjUi
      // "petvilla"): four training rooms, six pets a page, a pet trains one level at a time.
      private static var gjPvMc:MovieClip = null;

      private static var gjPvData:Object = null;

      private static var gjPvPage:int = 1;

      private static var gjPvHideMax:Boolean = true;

      private static var gjPvTimer:Timer = null;

      private static var gjPvLeft:Array = [0,0,0,0];

      private static var gjPvTotal:Array = [0,0,0,0];

      private static var gjPvArgs:Dictionary = new Dictionary(true);

      private static var gjPvArg:String = "";

      public static function gjNsPetVilla() : void
      {
         gjNsScreenOpen("PetVilla",gjNsPvReady,true);
      }

      private static function gjNsPvReady(param1:MovieClip) : void
      {
         gjPvMc = gjNsChild(param1,"panel") as MovieClip;
         if(gjPvMc == null)
         {
            gjNsScreenClose();
            return;
         }
         gjPvPage = 1;
         gjPvData = null;
         gjNsSetVisible(gjNsChild(gjPvMc,"popUpUnlockMC"),false);
         gjNsSetVisible(gjNsChild(gjPvMc,"popUpCompleteMC"),false);
         gjNsSetVisible(gjNsChild(gjPvMc,"heyaDarenMC"),false);
         gjNsSetVisible(gjNsChild(gjNsChild(gjPvMc,"btnHide"),"tick"),gjPvHideMax);
         gjNsButton(gjNsChild(gjPvMc,"btnClose"),gjNsPvClose);
         gjNsButton(gjNsChild(gjPvMc,"btnPrevPage"),gjNsPvTurn);
         gjNsButton(gjNsChild(gjPvMc,"btnNextPage"),gjNsPvTurn);
         gjNsButton(gjNsChild(gjPvMc,"btnHide"),gjNsPvHide);
         gjNsButton(gjNsChild(gjPvMc,"convertBtn"),gjNsPvPay);
         gjNsButton(gjNsChild(gjPvMc,"getMoreBtn"),gjNsPvPay);
         gjNsPvText(gjPvMc,"titleTxt","Pet Villa");
         for(var i:int = 0; i < 6; i++)
         {
            gjNsSetVisible(gjNsChild(gjPvMc,"petMC_" + i),false);
         }
         gjNsPvLoad();
      }

      private static function gjNsPvLoad() : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"petvilla","ns"],gjNsPvOnData);
      }

      private static function gjNsPvOnData(param1:Object) : void
      {
         if(gjPvMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Pet Villa is not available right now.");
            return;
         }
         gjPvData = param1.panel.ns;
         gjNsPvShow();
      }

      private static function gjNsPvText(param1:*, param2:String, param3:String) : void
      {
         var _loc4_:* = gjNsChild(param1,param2);
         if(_loc4_ != null && _loc4_ is TextField)
         {
            TextField(_loc4_).text = param3;
         }
      }

      // the pets the list shows (PetVilla "hide max level pets" ticked: only pets below their owner)
      private static function gjNsPvPets() : Array
      {
         var _loc1_:Array = [];
         for each(var p:Object in (gjPvData.pets is Array ? gjPvData.pets : []))
         {
            if(!gjPvHideMax || int(p.pet_level) < int(gjPvData.level))
            {
               _loc1_.push(p);
            }
         }
         return _loc1_;
      }

      private static function gjNsPvFind(param1:int) : Object
      {
         for each(var p:Object in (gjPvData.pets is Array ? gjPvData.pets : []))
         {
            if(int(p.pet_id) == param1)
            {
               return p;
            }
         }
         return null;
      }

      private static function gjNsPvShow() : void
      {
         var _loc1_:Array = gjNsPvPets();
         var _loc2_:int = Math.max(1,Math.ceil(_loc1_.length / 6));
         var _loc3_:int = 0;
         gjPvPage = Math.min(Math.max(1,gjPvPage),_loc2_);
         gjNsPvText(gjPvMc,"goldTxt",String(gjPvData.gold));
         gjNsPvText(gjPvMc,"tokenTxt",String(gjPvData.tokens));
         gjNsPvText(gjPvMc,"pageTxt",gjPvPage + "/" + _loc2_);
         for(_loc3_ = 0; _loc3_ < 6; _loc3_++)
         {
            gjNsPvCard(_loc3_,(gjPvPage - 1) * 6 + _loc3_ < _loc1_.length ? _loc1_[(gjPvPage - 1) * 6 + _loc3_] : null);
         }
         gjNsPvRooms();
      }

      // PetVilla.displayPets: one pet card
      private static function gjNsPvCard(param1:int, param2:Object) : void
      {
         var _loc3_:MovieClip = gjNsChild(gjPvMc,"petMC_" + param1) as MovieClip;
         var _loc4_:Boolean = false;
         var _loc5_:* = null;
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.visible = true;
         if(param2 == null)
         {
            _loc3_.gotoAndStop("noPet");
            gjNsButton(gjNsChild(_loc3_,"buyPetBtn"),gjNsPvShop,"Buy a Pet");
            return;
         }
         _loc3_.gotoAndStop("normal");
         gjNsPvIcon(gjNsChild(_loc3_,"iconHolder"),param2);
         gjNsPvText(_loc3_,"nameTxt",String(param2.pet_name));
         gjNsPvText(gjNsChild(_loc3_,"lvMC"),"txt",String(param2.pet_level));
         _loc4_ = int(param2.pet_level) >= int(gjPvData.level);
         gjNsSetVisible(gjNsChild(_loc3_,"lvCapTxt"),_loc4_);
         gjNsPvText(_loc3_,"lvCapTxt","Max. Reached");
         for each(var n:String in ["trainTimeTxt","hourTxt","lvMC1","lvMC2","arrowMc","trainBtn"])
         {
            gjNsSetVisible(gjNsChild(_loc3_,n),!_loc4_);
         }
         _loc5_ = gjNsChild(_loc3_,"xpMC");
         gjNsPvText(_loc5_,"xpTxt",param2.pet_xp + "/" + param2.pet_xp_next);
         if(gjNsChild(_loc5_,"xpBar") != null)
         {
            gjNsChild(_loc5_,"xpBar").scaleX = Math.min(1,Math.max(0,Number(param2.pet_xp) / Math.max(1,Number(param2.pet_xp_next))));
         }
         if(!_loc4_)
         {
            gjNsPvText(gjNsChild(_loc3_,"lvMC1"),"txt",String(param2.pet_level));
            gjNsPvText(gjNsChild(_loc3_,"lvMC2"),"txt",String(int(param2.pet_level) + 1));
            gjNsPvText(_loc3_,"hourTxt",String(param2.train_time_text));
            gjPvArgs[gjNsChild(_loc3_,"trainBtn")] = String(param2.pet_id);
            gjNsButton(gjNsChild(_loc3_,"trainBtn"),gjNsPvTrain,String(param2.train_gold));
         }
      }

      // the pet's full body as 3.3 draws it (its SWF's StaticFullBody), like Ninja Sage's PetStaticFullBody
      private static function gjNsPvIcon(param1:*, param2:Object) : void
      {
         var _loc3_:MovieClip = param1 as MovieClip;
         if(_loc3_ == null || param2 == null || String(param2.swf) == "")
         {
            return;
         }
         gjNsEmpty(_loc3_);
         _loc3_.mouseEnabled = false;
         _loc3_.mouseChildren = false;
         DynamicLoader.load("swf/pets/" + String(param2.swf) + ".swf",_loc3_,"StaticFullBody",null,true);
      }

      // PetVilla.displaySlots: the four rooms
      private static function gjNsPvRooms() : void
      {
         var _loc1_:Array = gjPvData.slots as Array;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Boolean = false;
         gjNsPvStopTimer();
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            _loc3_ = gjNsChild(gjPvMc,"roomMC_" + _loc2_) as MovieClip;
            _loc4_ = _loc1_ != null && _loc2_ < _loc1_.length ? _loc1_[_loc2_] : null;
            gjPvLeft[_loc2_] = 0;
            if(_loc3_ == null || _loc4_ == null)
            {
               continue;
            }
            _loc5_ = gjNsPvFind(int(_loc4_.pet_id));
            switch(int(_loc4_.status))
            {
               case 1:
                  _loc3_.gotoAndStop("waiting");
                  break;
               case 2:
                  if(_loc5_ == null)
                  {
                     _loc3_.gotoAndStop("waiting");
                     break;
                  }
                  _loc3_.gotoAndStop("normal");
                  gjNsPvRoomPet(_loc3_,_loc5_);
                  gjPvArgs[gjNsChild(_loc3_,"functionBtn")] = String(_loc4_.pet_id) + "|" + int(_loc4_.skip_price);
                  gjPvArgs[gjNsChild(_loc3_,"cancelBtn")] = String(_loc4_.pet_id);
                  gjNsButton(gjNsChild(_loc3_,"functionBtn"),gjNsPvSkipAsk,"Skip");
                  gjNsButton(gjNsChild(_loc3_,"cancelBtn"),gjNsPvCancelAsk,"Cancel");
                  gjPvLeft[_loc2_] = int(_loc4_.completed_at);
                  gjPvTotal[_loc2_] = Math.max(1,int(_loc5_.pet_level) * 1440);
                  _loc6_ = true;
                  break;
               case 3:
                  if(_loc5_ == null)
                  {
                     _loc3_.gotoAndStop("waiting");
                     break;
                  }
                  _loc3_.gotoAndStop("done");
                  gjNsPvRoomPet(_loc3_,_loc5_);
                  gjNsSetVisible(gjNsChild(_loc3_,"functionBtn"),true);
                  gjPvArgs[gjNsChild(_loc3_,"functionBtn")] = String(_loc4_.pet_id);
                  gjNsButton(gjNsChild(_loc3_,"functionBtn"),gjNsPvCheckout,"OK");
                  break;
               default:
                  _loc3_.gotoAndStop("lock");
                  gjNsPvText(_loc3_,"readyTxt","Slot Locked");
                  gjNsButton(gjNsChild(_loc3_,"functionBtn"),gjNsPvUnlockShow,"Buy Slot");
            }
         }
         gjNsPvTick(null);
         if(_loc6_)
         {
            gjPvTimer = new Timer(1000);
            gjPvTimer.addEventListener(TimerEvent.TIMER,gjNsPvTick);
            gjPvTimer.start();
         }
      }

      private static function gjNsPvRoomPet(param1:MovieClip, param2:Object) : void
      {
         gjNsPvIcon(gjNsChild(param1,"iconHolder"),param2);
         gjNsPvText(param1,"petNameTxt",String(param2.pet_name));
         gjNsPvText(gjNsChild(param1,"lvMC"),"txt",String(param2.pet_level));
      }

      // PetTraining.onUpdateProgress: hh:mm:ss and the bar; a finished room asks the server again
      private static function gjNsPvTick(param1:TimerEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = null;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         if(gjPvMc == null)
         {
            gjNsPvStopTimer();
            return;
         }
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            if(int(gjPvLeft[_loc2_]) <= 0)
            {
               continue;
            }
            if(param1 != null)
            {
               gjPvLeft[_loc2_] = int(gjPvLeft[_loc2_]) - 1;
            }
            _loc3_ = gjNsChild(gjPvMc,"roomMC_" + _loc2_);
            _loc4_ = Math.max(0,int(gjPvLeft[_loc2_]));
            gjNsPvText(_loc3_,"timerTxt",gjNsPvTwo(int(_loc4_ / 3600)) + ":" + gjNsPvTwo(int(_loc4_ / 60) % 60) + ":" + gjNsPvTwo(_loc4_ % 60));
            if(gjNsChild(_loc3_,"percentBar") != null)
            {
               gjNsChild(_loc3_,"percentBar").scaleX = Math.max(0,Math.min(1,(int(gjPvTotal[_loc2_]) - _loc4_) / int(gjPvTotal[_loc2_])));
            }
            if(_loc4_ <= 0)
            {
               _loc5_ = true;
            }
         }
         if(_loc5_)
         {
            gjNsPvStopTimer();
            gjNsPvLoad();
         }
      }

      private static function gjNsPvTwo(param1:int) : String
      {
         return param1 < 10 ? "0" + param1 : String(param1);
      }

      private static function gjNsPvStopTimer() : void
      {
         if(gjPvTimer != null)
         {
            gjPvTimer.removeEventListener(TimerEvent.TIMER,gjNsPvTick);
            gjPvTimer.stop();
            gjPvTimer = null;
         }
      }

      private static function gjNsPvTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjNsPvPets().length / 6));
         if(gjPvData == null)
         {
            return;
         }
         if(String(param1.currentTarget.name) == "btnNextPage" && gjPvPage < _loc2_)
         {
            gjPvPage++;
         }
         else if(String(param1.currentTarget.name) == "btnPrevPage" && gjPvPage > 1)
         {
            gjPvPage--;
         }
         gjNsPvShow();
      }

      private static function gjNsPvHide(param1:MouseEvent) : void
      {
         gjPvHideMax = !gjPvHideMax;
         gjNsSetVisible(gjNsChild(gjNsChild(gjPvMc,"btnHide"),"tick"),gjPvHideMax);
         gjPvPage = 1;
         if(gjPvData != null)
         {
            gjNsPvShow();
         }
      }

      private static function gjNsPvAct(param1:String, param2:String) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"petvilla",param1,param2,Main.getHash("petvilla" + param1 + param2),"ns"],gjNsPvOnAct);
      }

      private static function gjNsPvOnAct(param1:Object) : void
      {
         var _loc2_:Object = null;
         if(gjPvMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            param1.update_inventory.showPopup = false;
            Main.validateAmfResponse(param1);
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjPvData = param1.panel.ns;
         }
         if(param1.client != null && param1.client.pet_id != null)
         {
            gjNsPvComplete(param1.client);
         }
         else if(param1.message)
         {
            gjNsInfo(String(param1.message));
         }
         gjNsPvShow();
      }

      private static function gjNsPvTrain(param1:MouseEvent) : void
      {
         gjNsPvAct("train",String(gjPvArgs[param1.currentTarget]));
      }

      private static function gjNsPvSkipAsk(param1:MouseEvent) : void
      {
         var _loc2_:Array = String(gjPvArgs[param1.currentTarget]).split("|");
         gjPvArg = String(_loc2_[0]);
         Main.showConfirmation("Check this pet out early? It costs " + _loc2_[1] + " Token(s).",gjNsPvSkip,gjDealsNothing);
      }

      private static function gjNsPvSkip(... rest) : void
      {
         gjNsPvAct("skip",gjPvArg);
      }

      private static function gjNsPvCancelAsk(param1:MouseEvent) : void
      {
         gjPvArg = String(gjPvArgs[param1.currentTarget]);
         Main.showConfirmation("Cancel this training? The gold spent is not returned.",gjNsPvCancel,gjDealsNothing);
      }

      private static function gjNsPvCancel(... rest) : void
      {
         gjNsPvAct("cancel",gjPvArg);
      }

      private static function gjNsPvCheckout(param1:MouseEvent) : void
      {
         gjNsPvAct("checkout",String(gjPvArgs[param1.currentTarget]));
      }

      // PetVilla.checkoutPetResponse: the "Training Completed" popup
      private static function gjNsPvComplete(param1:Object) : void
      {
         var _loc2_:* = gjNsChild(gjPvMc,"popUpCompleteMC");
         var _loc3_:* = gjNsChild(_loc2_,"panel");
         var _loc4_:Object = gjNsPvFind(int(param1.pet_id));
         var _loc5_:* = null;
         try
         {
            // the 3.3 pet takes the new XP its own way (level and its XP check together)
            _loc5_ = Main.getMainChar() != null ? Main.getMainChar().getPetById(int(param1.pet_id)) : null;
            if(_loc5_ != null && uint(param1.pet_xp) > uint(_loc5_.xp))
            {
               _loc5_.trainUpdateXP(uint(param1.pet_xp) - uint(_loc5_.xp));
            }
         }
         catch(e:Error)
         {
         }
         if(_loc2_ == null || _loc3_ == null || _loc4_ == null)
         {
            gjNsInfo("Your pet's training is completed.");
            return;
         }
         _loc2_.visible = true;
         gjNsSetVisible(gjNsChild(_loc3_,"lvCapMC"),param1.max == true);
         gjNsPvIcon(gjNsChild(_loc3_,"iconHolder"),_loc4_);
         gjNsPvText(_loc3_,"titleTxt","Training Completed");
         gjNsPvText(_loc3_,"displayTxt","Your pet's training is completed");
         gjNsPvText(_loc3_,"petNameTxt",String(_loc4_.pet_name));
         gjNsPvText(gjNsChild(_loc3_,"lvMC"),"txt",String(param1.pet_level));
         gjNsButton(gjNsChild(_loc3_,"okBtn"),gjNsPvCompleteClose,"OK");
      }

      private static function gjNsPvCompleteClose(param1:MouseEvent) : void
      {
         gjNsSetVisible(gjNsChild(gjPvMc,"popUpCompleteMC"),false);
      }

      // PetVilla.buySlotPopup: 400 tokens, 300 Friendship Kunai, or an emblem opens every room
      private static function gjNsPvUnlockShow(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjPvMc,"popUpUnlockMC");
         var _loc3_:* = gjNsChild(_loc2_,"panel");
         if(_loc2_ == null || _loc3_ == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjNsPvText(_loc3_,"titleTxt","Buy Room Slot");
         gjNsPvText(_loc3_,"displayTxt","Buy a room with tokens or Friendship Kunai (you have " + int(gjPvData.kunai) + "). The Emblem opens every room.");
         gjNsSetVisible(gjNsChild(_loc3_,"inviteFdBtn"),false);
         gjNsSetVisible(gjNsChild(_loc3_,"fkMC"),false);
         gjNsPvType(gjNsChild(_loc3_,"typeMC_0"),"token","Token","itemTokenBtn",String(gjPvData.unlock_tokens),gjNsPvUnlockTokens);
         gjNsPvType(gjNsChild(_loc3_,"typeMC_1"),"fk","Friendship Kunai","itemFKBtn",String(gjPvData.unlock_kunai),gjNsPvUnlockKunai);
         gjNsPvType(gjNsChild(_loc3_,"typeMC_2"),"emblem","Ninja Emblem","itemEmblemBtn","Get Now!",gjNsPvPay);
         gjNsButton(gjNsChild(_loc3_,"btnClose"),gjNsPvUnlockClose);
      }

      private static function gjNsPvType(param1:*, param2:String, param3:String, param4:String, param5:String, param6:Function) : void
      {
         if(param1 == null)
         {
            return;
         }
         MovieClip(param1).gotoAndStop(param2);
         gjNsPvText(param1,"typeTxt",param3);
         gjNsButton(gjNsChild(param1,param4),param6,param5);
      }

      private static function gjNsPvUnlockTokens(param1:MouseEvent) : void
      {
         gjNsPvUnlockClose(null);
         gjNsPvAct("unlock","tokens");
      }

      private static function gjNsPvUnlockKunai(param1:MouseEvent) : void
      {
         gjNsPvUnlockClose(null);
         gjNsPvAct("unlock","kunai");
      }

      private static function gjNsPvUnlockClose(param1:MouseEvent) : void
      {
         gjNsSetVisible(gjNsChild(gjPvMc,"popUpUnlockMC"),false);
      }

      private static function gjNsPvPay(param1:MouseEvent) : void
      {
         gjPay();
      }

      private static function gjNsPvShop(param1:MouseEvent) : void
      {
         gjNsPvClose(null);
         Panel.getInstance().show("pet_shop");
      }

      private static function gjNsPvClose(param1:MouseEvent) : void
      {
         gjNsPvStopTimer();
         gjPvMc = null;
         gjPvData = null;
         gjNsScreenClose();
      }

      // GENJUTSU: Pet Combination, 3.3's Easter 2014 dragon combination (Pet Centre, MapBase petCombineBtn) on
      // Ninja Sage's PetCombination screen (gj/ns/PetCombination.swf, ns-panels.mjs); the rules are on the
      // server (App\Game\Ui\Panels\PetCombination, GjUi "petcombo"): two dragons at level 20 with 100 MP.
      private static var gjPcMc:* = null;

      private static var gjPcData:Object = null;

      private static var gjPcPick:Array = [null,null];

      private static var gjPcSide:int = 0;

      private static var gjPcPage:int = 1;

      private static var gjPcChosen:Object = null;

      private static var gjPcFrames:Dictionary = new Dictionary(true);

      private static var gjPcTimer:Timer = null;

      private static var gjPcBoostLeft:int = 0;

      private static var gjPcAsk:String = "";

      private static var gjPcKeep:Boolean = false;

      public static function gjNsPetCombo(... rest) : void
      {
         gjNsScreenOpen("PetCombination",gjNsPcReady);
      }

      private static function gjNsPcReady(param1:MovieClip) : void
      {
         gjPcMc = param1;
         if(!gjPcKeep)
         {
            gjPcPick = [null,null];
         }
         gjPcKeep = false;
         gjPcData = null;
         for each(var n:String in ["popupSelectPet","popupMessageMc","popupCombineFailed","popupCombineSuccess","combine_btn_mc"])
         {
            gjNsSetVisible(gjNsChild(param1,n),false);
         }
         // drawn for Ninja Sage's whole stage, its popups too (their effects reach far past it)
         gjNsScreenFitStage(param1);
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsPcClose);
         gjNsButton(gjNsChild(param1,"btn_change_icon0"),gjNsPcPickOpen);
         gjNsButton(gjNsChild(param1,"btn_change_icon1"),gjNsPcPickOpen);
         gjNsButton(gjNsChild(param1,"combine_btn_mc"),gjNsPcCombineAsk);
         gjNsButton(gjNsChild(param1,"reward_list_btn"),gjNsPcRewards);
         gjNsButton(gjNsChild(param1,"successUpBtn"),gjNsPcBoostAsk);
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsPvPay);
         gjNsButton(gjNsChild(param1,"convertBtn"),gjNsPvPay);
         gjNsPvText(param1,"txt_required_gold","0");
         gjNsPvText(param1,"timeTxt","");
         gjNsPcSlot(0);
         gjNsPcSlot(1);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"petcombo","ns"],gjNsPcOnData);
      }

      private static function gjNsPcOnData(param1:Object) : void
      {
         if(gjPcMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Pet Combination is not available right now.");
            return;
         }
         gjPcData = param1.panel.ns;
         gjNsPcShow();
      }

      private static function gjNsPcShow() : void
      {
         var _loc1_:int = 0;
         gjNsPvText(gjPcMc,"goldTxt",String(gjPcData.gold));
         gjNsPvText(gjPcMc,"tokenTxt",String(gjPcData.tokens));
         gjNsPvText(gjPcMc,"txt_required_token",String(gjPcData.boost_price));
         gjNsSetVisible(gjNsChild(gjPcMc,"successUpBtn"),int(gjPcData.boost) <= 0);
         gjNsPcStopTimer();
         gjPcBoostLeft = int(gjPcData.boost);
         gjNsPcBoostTick(null);
         if(gjPcBoostLeft > 0)
         {
            gjPcTimer = new Timer(1000);
            gjPcTimer.addEventListener(TimerEvent.TIMER,gjNsPcBoostTick);
            gjPcTimer.start();
         }
         // the picks that still exist (a combination takes them)
         for(_loc1_ = 0; _loc1_ < 2; _loc1_++)
         {
            gjPcPick[_loc1_] = gjPcPick[_loc1_] != null ? gjNsPcFind(int(gjPcPick[_loc1_].pet_id)) : null;
            gjNsPcSlot(_loc1_);
         }
         gjNsPcPrice();
      }

      private static function gjNsPcFind(param1:int) : Object
      {
         for each(var p:Object in (gjPcData.pets is Array ? gjPcData.pets : []))
         {
            if(int(p.pet_id) == param1)
            {
               return p;
            }
         }
         return null;
      }

      // one of the two chosen dragons: the pet's icon and its tooltip
      private static function gjNsPcSlot(param1:int) : void
      {
         var _loc2_:* = gjNsChild(gjNsChild(gjPcMc,"iconMc_" + param1),"petIcon");
         var _loc3_:Object = gjPcPick[param1];
         gjNsEmpty(gjNsChild(_loc2_,"iconHolder"));
         if(_loc3_ != null)
         {
            gjNsPcIcon(gjNsChild(_loc2_,"iconHolder"),_loc3_,"icon");
            gjNsTip(_loc2_,String(_loc3_.pet_name) + "<br>Level " + _loc3_.pet_level + "<br>MP " + _loc3_.pet_mp);
         }
      }

      private static function gjNsPcPrice() : void
      {
         var _loc1_:Boolean = gjPcPick[0] != null && gjPcPick[1] != null;
         gjNsPvText(gjPcMc,"txt_required_gold",_loc1_ ? String(int(gjPcPick[0].gold) + int(gjPcPick[1].gold)) : "0");
         gjNsSetVisible(gjNsChild(gjPcMc,"combine_btn_mc"),_loc1_);
      }

      // a part of the pet's own SWF ("icon", "Skill_0"...) in a holder
      private static function gjNsPcIcon(param1:*, param2:Object, param3:String) : void
      {
         var _loc4_:MovieClip = param1 as MovieClip;
         if(_loc4_ == null || param2 == null || String(param2.swf) == "")
         {
            return;
         }
         gjNsEmpty(_loc4_);
         _loc4_.mouseEnabled = false;
         _loc4_.mouseChildren = false;
         DynamicLoader.load("swf/pets/" + String(param2.swf) + ".swf",_loc4_,param3,null,true);
      }

      private static function gjNsPcPickOpen(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjPcMc,"popupSelectPet");
         var _loc3_:* = gjNsChild(_loc2_,"panel");
         if(gjPcData == null || _loc3_ == null)
         {
            return;
         }
         gjPcSide = String(param1.currentTarget.name) == "btn_change_icon1" ? 1 : 0;
         gjPcChosen = gjPcPick[gjPcSide];
         gjPcPage = 1;
         _loc2_.visible = true;
         gjNsButton(gjNsChild(_loc3_,"btnClose"),gjNsPcPickClose);
         gjNsButton(gjNsChild(_loc3_,"btnConfirm"),gjNsPcPickConfirm);
         gjNsButton(gjNsChild(_loc3_,"btnPrevPage"),gjNsPcPickTurn);
         gjNsButton(gjNsChild(_loc3_,"btnNextPage"),gjNsPcPickTurn);
         if(!(gjPcData.pets is Array) || (gjPcData.pets as Array).length == 0)
         {
            gjNsInfo("You have no dragon pet to combine. Capture dragons in the Dragon Hunt.");
         }
         gjNsPcPickShow();
      }

      private static function gjNsPcPickShow() : void
      {
         var _loc1_:* = gjNsChild(gjNsChild(gjPcMc,"popupSelectPet"),"panel");
         var _loc2_:Array = gjPcData.pets is Array ? gjPcData.pets : [];
         var _loc3_:int = Math.max(1,Math.ceil(_loc2_.length / 4));
         var _loc4_:int = 0;
         gjPcPage = Math.min(Math.max(1,gjPcPage),_loc3_);
         gjNsPvText(_loc1_,"pageTxt",gjPcPage + "/" + _loc3_);
         for(_loc4_ = 0; _loc4_ < 4; _loc4_++)
         {
            gjNsPcFrame(gjNsChild(_loc1_,"pet_selectInnerFrame" + _loc4_) as MovieClip,(gjPcPage - 1) * 4 + _loc4_ < _loc2_.length ? _loc2_[(gjPcPage - 1) * 4 + _loc4_] : null);
         }
      }

      // PetCombination.completeIcon: one dragon of the list, its requirements and skills
      private static function gjNsPcFrame(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:Object = gjPcPick[1 - gjPcSide];
         var _loc4_:* = null;
         var _loc5_:int = 0;
         if(param1 == null)
         {
            return;
         }
         param1.gotoAndStop(1);
         param1.visible = param2 != null;
         delete gjPcFrames[param1];
         if(param2 == null)
         {
            return;
         }
         _loc4_ = gjNsChild(param1,"iconMc_0");
         gjNsSetVisible(gjNsChild(_loc4_,"skillIcon"),false);
         gjNsPcIcon(gjNsChild(gjNsChild(_loc4_,"rewardIcon"),"iconHolder"),param2,"icon");
         gjNsSetVisible(gjNsChild(param1,"selectedMc"),gjPcChosen != null && int(gjPcChosen.pet_id) == int(param2.pet_id));
         gjNsPvText(param1,"pet_name",String(param2.pet_name));
         gjNsPvText(param1,"current_lvl",String(param2.pet_level));
         gjNsPvText(param1,"current_gp",String(param2.pet_mp));
         gjNsPvText(param1,"required_lvl",String(param2.req_level));
         gjNsPvText(param1,"required_gp",String(param2.req_mp));
         gjNsSetVisible(gjNsChild(param1,"tick_0"),int(param2.pet_level) >= int(param2.req_level));
         gjNsSetVisible(gjNsChild(param1,"cross_0"),int(param2.pet_level) < int(param2.req_level));
         gjNsSetVisible(gjNsChild(param1,"tick_1"),int(param2.pet_mp) >= int(param2.req_mp));
         gjNsSetVisible(gjNsChild(param1,"cross_1"),int(param2.pet_mp) < int(param2.req_mp));
         gjNsPvText(param1,"pet_selected",_loc3_ != null && int(_loc3_.pet_id) == int(param2.pet_id) ? "Selected" : "");
         gjNsTip(_loc4_,String(param2.kind));
         for(_loc5_ = 0; _loc5_ < 6; _loc5_++)
         {
            gjNsPcSkill(param1,param2,_loc5_);
         }
         gjPcFrames[param1] = param2;
         param1.buttonMode = true;
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.addEventListener(MouseEvent.CLICK,gjNsPcFrameClick);
         }
      }

      private static function gjNsPcSkill(param1:MovieClip, param2:Object, param3:int) : void
      {
         var _loc4_:MovieClip = gjNsChild(param1,"skill_" + param3) as MovieClip;
         var _loc5_:Array = param2.skill_levels is Array ? param2.skill_levels : [];
         var _loc6_:Boolean = param3 < _loc5_.length;
         if(_loc4_ == null)
         {
            return;
         }
         _loc4_.gotoAndStop(_loc6_ ? "enable" : "disable");
         gjNsEmpty(gjNsChild(_loc4_,"holder"));
         gjNsPvText(param1,"skill_" + param3 + "_lvTxt",_loc6_ ? String(_loc5_[param3]) : "");
         _loc4_.transform.colorTransform = new ColorTransform();
         if(_loc6_)
         {
            gjNsPcIcon(gjNsChild(_loc4_,"holder"),param2,"Skill_" + param3);
            gjNsTip(_loc4_,param2.skill_tips is Array && param3 < (param2.skill_tips as Array).length ? String(param2.skill_tips[param3]) : "");
            // a skill the pet has not learned yet is darkened (PetCombination.applyColorEffect)
            if(!(param2.skills is Array) || (param2.skills as Array).indexOf(param3) < 0)
            {
               _loc4_.transform.colorTransform = new ColorTransform(0.4,0.4,0.4,1,1,1,1,0);
            }
         }
      }

      private static function gjNsPcFrameClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjPcFrames[param1.currentTarget];
         var _loc3_:* = gjNsChild(gjNsChild(gjPcMc,"popupSelectPet"),"panel");
         var _loc4_:int = 0;
         var _loc5_:* = null;
         if(_loc2_ == null)
         {
            return;
         }
         if(int(_loc2_.pet_level) < int(_loc2_.req_level) || int(_loc2_.pet_mp) < int(_loc2_.req_mp))
         {
            gjNsInfo("Pet is not mature enough");
            return;
         }
         gjPcChosen = _loc2_;
         for(_loc4_ = 0; _loc4_ < 4; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc3_,"pet_selectInnerFrame" + _loc4_);
            gjNsSetVisible(gjNsChild(_loc5_,"selectedMc"),_loc5_ != null && gjPcFrames[_loc5_] == _loc2_);
         }
      }

      private static function gjNsPcPickConfirm(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjPcPick[1 - gjPcSide];
         if(gjPcChosen == null)
         {
            gjNsInfo("Please select a pet");
            return;
         }
         if(_loc2_ != null && int(_loc2_.pet_id) == int(gjPcChosen.pet_id))
         {
            gjNsInfo("Cannot select same pet to combine");
            return;
         }
         gjPcPick[gjPcSide] = gjPcChosen;
         gjNsPcSlot(gjPcSide);
         gjNsPcPrice();
         gjNsPcPickClose(null);
      }

      private static function gjNsPcPickClose(param1:MouseEvent) : void
      {
         gjNsSetVisible(gjNsChild(gjPcMc,"popupSelectPet"),false);
      }

      private static function gjNsPcPickTurn(param1:MouseEvent) : void
      {
         gjPcPage += String(param1.currentTarget.name) == "btnNextPage" ? 1 : -1;
         gjNsPcPickShow();
      }

      private static function gjNsPcCombineAsk(param1:MouseEvent) : void
      {
         gjNsPcMessage("If the combination process fails, the selected Pets and half of the Maturity Point (MP) will be returned.","combine");
      }

      private static function gjNsPcBoostAsk(param1:MouseEvent) : void
      {
         gjNsPcMessage("Increase the combine rate? The boosted combine rate lasts for 3 hours.","boost");
      }

      // Ninja Sage's own message box of the screen (popupMessageMc)
      private static function gjNsPcMessage(param1:String, param2:String) : void
      {
         var _loc3_:* = gjNsChild(gjPcMc,"popupMessageMc");
         var _loc4_:* = gjNsChild(_loc3_,"panel");
         gjPcAsk = param2;
         if(_loc4_ == null)
         {
            Main.showConfirmation(param1,gjNsPcMessageOk,gjDealsNothing);
            return;
         }
         _loc3_.visible = true;
         gjNsPvText(_loc4_,"decTxt",param1);
         gjNsButton(gjNsChild(_loc4_,"btnClose"),gjNsPcMessageClose);
         gjNsButton(gjNsChild(_loc4_,"btn_cancel_mc"),gjNsPcMessageClose);
         gjNsButton(gjNsChild(_loc4_,"btn_ok_mc"),gjNsPcMessageOk);
      }

      private static function gjNsPcMessageClose(param1:MouseEvent) : void
      {
         gjNsSetVisible(gjNsChild(gjPcMc,"popupMessageMc"),false);
      }

      private static function gjNsPcMessageOk(... rest) : void
      {
         gjNsPcMessageClose(null);
         if(gjPcAsk == "combine" && gjPcPick[0] != null && gjPcPick[1] != null)
         {
            gjNsPcAct("combine",gjPcPick[0].pet_id + "-" + gjPcPick[1].pet_id);
         }
         else if(gjPcAsk == "boost")
         {
            gjNsPcAct("boost","");
         }
      }

      private static function gjNsPcAct(param1:String, param2:String) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"petcombo",param1,param2,Main.getHash("petcombo" + param1 + param2),"ns"],gjNsPcOnAct);
      }

      private static function gjNsPcOnAct(param1:Object) : void
      {
         var _loc2_:Object = null;
         if(gjPcMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         _loc2_ = param1.client;
         if(param1.update_inventory != null)
         {
            param1.update_inventory.showPopup = false;
            Main.validateAmfResponse(param1);
         }
         if(_loc2_ != null && _loc2_.success == true)
         {
            for each(var id:* in (_loc2_.removed is Array ? _loc2_.removed : []))
            {
               try
               {
                  Main.getMainChar().removePet(uint(id));
               }
               catch(e:Error)
               {
               }
            }
            gjPcPick = [null,null];
            gjNsPcSuccess(String(_loc2_.pet));
         }
         else if(_loc2_ != null && _loc2_.success == false)
         {
            gjNsPcFailed(_loc2_.lost);
            // PetCombination.clearCombine: the pets go back, both slots empty
            gjPcPick = [null,null];
         }
         else if(param1.message)
         {
            gjNsInfo(String(param1.message));
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjPcData = param1.panel.ns;
         }
         gjNsPcShow();
      }

      private static function gjNsPcFailed(param1:Object) : void
      {
         var _loc2_:* = gjNsChild(gjPcMc,"popupCombineFailed");
         var _loc3_:* = gjNsChild(_loc2_,"panel");
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         if(_loc3_ == null)
         {
            gjNsInfo("The combination failed. Your pets lost half of their MP.");
            return;
         }
         _loc2_.visible = true;
         gjNsPvText(_loc3_,"titleTxt","Combination Failed");
         for(_loc4_ = 0; _loc4_ < 2; _loc4_++)
         {
            _loc5_ = gjPcPick[_loc4_];
            gjNsPvText(_loc3_,"failTxt_" + _loc4_,"-" + int(param1 != null && _loc5_ != null ? param1[String(_loc5_.pet_id)] : 0) + " MP");
            gjNsPcIcon(gjNsChild(gjNsChild(gjNsChild(_loc3_,"IconMc_" + _loc4_),"rewardIcon"),"iconHolder"),_loc5_,"icon");
         }
         gjNsButton(gjNsChild(_loc3_,"btnOk"),gjNsPcPopupClose);
      }

      private static function gjNsPcSuccess(param1:String) : void
      {
         var _loc2_:* = gjNsChild(gjPcMc,"popupCombineSuccess");
         var _loc3_:* = gjNsChild(_loc2_,"panel");
         gjSndReward();
         if(_loc3_ == null)
         {
            gjNsInfo("Combination Success!");
            return;
         }
         _loc2_.visible = true;
         gjNsPvText(_loc3_,"titleTxt","Combination Success");
         gjNsItemIcon(gjNsChild(_loc3_,"IconMc"),{"code":param1,"n":1});
         gjNsButton(gjNsChild(_loc3_,"btnOk"),gjNsPcPopupClose);
      }

      private static function gjNsPcPopupClose(param1:MouseEvent) : void
      {
         gjNsSetVisible(gjNsChild(gjPcMc,"popupCombineFailed"),false);
         gjNsSetVisible(gjNsChild(gjPcMc,"popupCombineSuccess"),false);
      }

      // the reward list: Ninja Sage's DragonHuntReward screen with the dragons a combination can give
      private static function gjNsPcRewards(param1:MouseEvent) : void
      {
         if(gjPcData == null)
         {
            return;
         }
         gjNsRewardRanks = gjPcData.ranks;
         gjNsRewardBack = gjNsPetCombo;
         gjPcKeep = true;
         gjNsPcStopTimer();
         gjPcMc = null;
         gjNsScreenOpen("DragonHuntReward",gjNsDragonRewardReady);
      }

      // the boost countdown (PetCombination.updateTimeLeft)
      private static function gjNsPcBoostTick(param1:TimerEvent) : void
      {
         if(gjPcMc == null)
         {
            gjNsPcStopTimer();
            return;
         }
         if(param1 != null && gjPcBoostLeft > 0)
         {
            gjPcBoostLeft--;
         }
         gjNsPvText(gjPcMc,"timeTxt",gjPcBoostLeft > 0 ? gjNsPvTwo(int(gjPcBoostLeft / 3600)) + ":" + gjNsPvTwo(int(gjPcBoostLeft / 60) % 60) + ":" + gjNsPvTwo(gjPcBoostLeft % 60) : "");
         if(param1 != null && gjPcBoostLeft <= 0)
         {
            gjNsPcStopTimer();
            gjNsSetVisible(gjNsChild(gjPcMc,"successUpBtn"),true);
         }
      }

      private static function gjNsPcStopTimer() : void
      {
         if(gjPcTimer != null)
         {
            gjPcTimer.removeEventListener(TimerEvent.TIMER,gjNsPcBoostTick);
            gjPcTimer.stop();
            gjPcTimer = null;
         }
      }

      private static function gjNsPcClose(param1:MouseEvent) : void
      {
         gjNsPcStopTimer();
         gjPcMc = null;
         gjPcData = null;
         gjNsScreenClose();
      }

      // GENJUTSU: Blacksmith House, 3.3's weapon upgrade with magatama or tokens (3.3 later replaced it
      // with the Material House), on Ninja Sage's Blacksmith screen (gj/ns/Blacksmith.swf, core_panels.py).
      // Opened from the Materials Market and 3.3's "Go to Blacksmith House" (Panel.show "blacksmith"); the
      // recipes and rules are on the server (App\Game\Ui\Panels\Blacksmith, GjUi "blacksmith").
      private static var gjBsMc:* = null;

      private static var gjBsData:Object = null;

      private static var gjBsPage:int = 1;

      private static var gjBsRows:Dictionary = new Dictionary(true);

      private static var gjBsAsk:String = "";

      public static function gjNsBlacksmith(... rest) : void
      {
         gjNsScreenOpen("Blacksmith",gjNsBsReady,true);
      }

      private static function gjNsBsReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         gjBsMc = gjNsChild(param1,"panel") as MovieClip;
         if(gjBsMc == null)
         {
            gjNsScreenClose();
            return;
         }
         // drawn for Ninja Sage's whole stage (its buttons' hit areas reach far past the art)
         gjNsScreenFitStage(param1);
         gjBsPage = 1;
         gjBsData = null;
         gjNsButton(gjNsChild(gjBsMc,"btn_close"),gjNsBsClose);
         gjNsButton(gjNsChild(gjBsMc,"nextPageBtn"),gjNsBsTurn);
         gjNsButton(gjNsChild(gjBsMc,"prevPageBtn"),gjNsBsTurn);
         gjNsButton(gjNsChild(gjBsMc,"buyGold"),gjNsPvPay);
         gjNsButton(gjNsChild(gjBsMc,"buyToken"),gjNsPvPay);
         for(_loc2_ = 0; _loc2_ < 3; _loc2_++)
         {
            gjNsSetVisible(gjNsChild(gjBsMc,"item_" + _loc2_),false);
         }
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"blacksmith","ns"],gjNsBsOnData);
      }

      private static function gjNsBsOnData(param1:Object) : void
      {
         if(gjBsMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Blacksmith House is not available right now.");
            return;
         }
         gjBsData = param1.panel.ns;
         gjNsBsShow();
      }

      private static function gjNsBsShow() : void
      {
         var _loc1_:Array = gjBsData.recipes is Array ? gjBsData.recipes : [];
         var _loc2_:int = Math.max(1,Math.ceil(_loc1_.length / 3));
         var _loc3_:int = 0;
         var _loc4_:* = gjNsChild(gjBsMc,"ownedMagatama");
         var _loc5_:Array = gjBsData.magatama is Array ? gjBsData.magatama : [];
         gjBsPage = Math.min(Math.max(1,gjBsPage),_loc2_);
         gjNsPvText(gjBsMc,"txt_gold",String(gjBsData.gold));
         gjNsPvText(gjBsMc,"txt_token",String(gjBsData.tokens));
         gjNsPvText(gjBsMc,"pageTxt",gjBsPage + "/" + _loc2_);
         for(_loc3_ = 0; _loc3_ < 6; _loc3_++)
         {
            gjNsPvText(_loc4_,"level_" + (_loc3_ + 1),String(_loc3_ < _loc5_.length ? _loc5_[_loc3_] : 0));
         }
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            gjNsBsRow(gjNsChild(gjBsMc,"item_" + _loc3_) as MovieClip,(gjBsPage - 1) * 3 + _loc3_ < _loc1_.length ? _loc1_[(gjBsPage - 1) * 3 + _loc3_] : null);
         }
      }

      // Blacksmith.loadItems: one recipe, the weapon it takes (iconMc) and the one it gives (iconMc1)
      private static function gjNsBsRow(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Array = null;
         if(param1 == null)
         {
            return;
         }
         param1.visible = param2 != null;
         if(param2 == null)
         {
            return;
         }
         gjNsPvText(param1,"ownedTxt",param2.owned == true ? "Owned" : "");
         gjNsPvText(param1,"matqtyTxt","x" + int(param2.req.owned));
         gjNsPvText(param1,"matlvTxt",String(param2.req.level));
         gjNsPvText(param1,"forgelvTxt",String(param2.weapon.level));
         gjNsPvText(param1,"costTxt",String(param2.gold));
         gjNsPvText(param1,"tokenTxt",param2.tokens + " Tokens");
         if(gjNsChild(param1,"statusMC") is MovieClip)
         {
            MovieClip(gjNsChild(param1,"statusMC")).gotoAndStop(2);
         }
         gjNsSetVisible(gjNsChild(param1,"emblemMc"),param2.req.premium == true);
         if(param2.req.premium == true && gjNsChild(param1,"emblemMc") is MovieClip)
         {
            MovieClip(gjNsChild(param1,"emblemMc")).gotoAndStop(2);
         }
         _loc4_ = gjNsChild(param1,"requiredMaterials");
         _loc5_ = param2.mats is Array ? param2.mats : [];
         for(_loc3_ = 0; _loc3_ < 6; _loc3_++)
         {
            gjNsPvText(_loc4_,"level_" + (_loc3_ + 1),String(_loc3_ < _loc5_.length ? _loc5_[_loc3_] : 0));
         }
         // the game's own icons and weapon tooltips (gjUiIcon)
         gjNsEmpty(gjNsChild(gjNsChild(param1,"iconMc"),"iconHolder"));
         gjNsEmpty(gjNsChild(gjNsChild(param1,"iconMc1"),"iconHolder"));
         gjNsItemIcon(gjNsChild(param1,"iconMc"),{"code":String(param2.req.id),"n":1});
         gjNsItemIcon(gjNsChild(param1,"iconMc1"),{"code":String(param2.weapon.id),"n":1});
         gjBsRows[gjNsChild(param1,"forgeBtn")] = param2;
         gjBsRows[gjNsChild(param1,"buyBtn")] = param2;
         gjNsButton(gjNsChild(param1,"forgeBtn"),gjNsBsForge);
         gjNsButton(gjNsChild(param1,"buyBtn"),gjNsBsBuyAsk);
      }

      // Forge: magatama and gold
      private static function gjNsBsForge(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjBsRows[param1.currentTarget];
         if(_loc2_ != null)
         {
            gjNsBsAct(String(_loc2_.weapon.id) + "-gold");
         }
      }

      // Buy: tokens instead of magatama and gold, asked first
      private static function gjNsBsBuyAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjBsRows[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         gjBsAsk = String(_loc2_.weapon.id) + "-tokens";
         Main.showConfirmation("Get " + _loc2_.weapon.name + " for " + _loc2_.tokens + " tokens? No magatama needed.",gjNsBsBuy,gjDealsNothing);
      }

      private static function gjNsBsBuy(... rest) : void
      {
         gjNsBsAct(gjBsAsk);
      }

      private static function gjNsBsAct(param1:String) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"blacksmith","forge",param1,Main.getHash("blacksmith" + "forge" + param1),"ns"],gjNsBsOnAct);
      }

      private static function gjNsBsOnAct(param1:Object) : void
      {
         if(gjBsMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            param1.update_inventory.showPopup = false;
            Main.validateAmfResponse(param1);
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjBsData = param1.panel.ns;
         }
         gjNsBsShow();
         gjSndReward();
         gjNsInfo(param1.message ? String(param1.message) : "Weapon Forged!");
      }

      private static function gjNsBsTurn(param1:MouseEvent) : void
      {
         if(gjBsData == null)
         {
            return;
         }
         gjBsPage += String(param1.currentTarget.name) == "nextPageBtn" ? 1 : -1;
         gjNsBsShow();
      }

      private static function gjNsBsClose(param1:MouseEvent) : void
      {
         gjBsMc = null;
         gjBsData = null;
         gjNsScreenClose();
      }

      // GENJUTSU: Market, 3.3's player market (the Market building's Trade Item, Trading List, My
      // Transaction and Bank; the HUD's M bar) on the art of 3.3's own Shop (gj/ns/MarketShop.swf:
      // shop_new.swf without its code, core_panels.py --from). Buy lists what other ninjas sell; Sell
      // what this ninja has on sale and what they can sell; the Shop's quantity box asks a price, confirms
      // a buy and is the Bank (tokens to Market Coin and back). Prices show the Market Coin picture.
      // Rules and data: App\Game\Ui\Panels\Market (GjUi "trade", tab "screen").
      private static var gjMkRoot:MovieClip = null;

      private static var gjMkMc:MovieClip = null;

      private static var gjMkData:Object = null;

      private static var gjMkMode:String = "buy";

      private static var gjMkCat:String = "weapon";

      private static var gjMkPage:int = 1;

      private static var gjMkBank:Boolean = false;

      private static var gjMkSlots:Dictionary = new Dictionary(true);

      private static var gjMkAsk:Object = null;

      private static var gjMkLook:Object = null;

      private static var gjMkBtnX:Object = null;

      private static const GJ_MK_CATS:Object = {
         "btnWeapon":"weapon",
         "btnBodySet":"set",
         "btnBackitem":"back"
      };

      public static function gjMarket(param1:String = "list") : void
      {
         gjMkMode = param1 == "sell" || param1 == "mine" ? "sell" : "buy";
         gjMkBank = param1 == "bank";
         gjMkPage = 1;
         gjNsScreenOpen("MarketShop",gjMkReady,true);
      }

      private static function gjMkReady(param1:MovieClip) : void
      {
         var _loc2_:DisplayObject = param1;
         var _loc3_:String = null;
         gjMkRoot = param1;
         gjMkData = null;
         gjMkBtnX = null;
         // a 3.3 panel: the stage's top left, its own size
         while(_loc2_ != null && _loc2_.parent != gjNsScreen)
         {
            _loc2_ = _loc2_.parent;
         }
         if(_loc2_ != null)
         {
            _loc2_.x = 0;
            _loc2_.y = 0;
            _loc2_.scaleX = 1;
            _loc2_.scaleY = 1;
         }
         // the art has no code: every clip is stopped, the frames are chosen here
         param1.gotoAndStop("buy");
         gjMkStopAll(param1);
         gjMkMc = gjNsChild(param1,"shoppingMc") as MovieClip;
         if(gjMkMc == null)
         {
            gjNsScreenClose();
            return;
         }
         gjNsSetVisible(gjNsChild(param1,"expiry_quantityMc"),false);
         gjNsSetVisible(gjNsChild(param1,"packageHolder"),false);
         gjMkQuantity(false);
         gjNsButton(gjNsChild(param1,"btnClose"),gjMkClose);
         gjNsButton(gjNsChild(param1,"convertBtn"),gjMkBankOpen);
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsPvPay);
         gjMkCoinIcon(param1);
         gjNsPvText(gjMkMc,"titleTxt","Market");
         gjNsPvText(gjMkMc,"warningTxt","");
         gjNsPvText(gjMkMc,"msgTxt","");
         gjNsPvText(gjMkMc,"char_lv","Lv. " + Main.getMainChar().getLevel());
         for each(_loc3_ in ["chk_showhighlvonly","chk_showexpiryonly","emblemIcon","btnEmblem","invBarMc","btnPackage","btnItem","btnEssence","btnMaterial","btnAccessory"])
         {
            gjNsSetVisible(gjNsChild(gjMkMc,_loc3_),false);
         }
         gjMkTab(gjNsChild(gjMkMc,"btnBuy"),"Buy");
         gjMkTab(gjNsChild(gjMkMc,"btnSell"),"Sell");
         for(_loc3_ in GJ_MK_CATS)
         {
            gjMkTab(gjNsChild(gjMkMc,_loc3_),"");
         }
         gjNsButton(gjNsChild(gjMkMc,"btnPrevPage"),gjMkTurn);
         gjNsButton(gjNsChild(gjMkMc,"btnNextPage"),gjMkTurn);
         gjNsButton(gjNsChild(gjMkMc,"clearBtn"),gjMkClear,"Clear");
         gjMkCharShow();
         gjMkTabState();
         gjMkLoad();
      }

      private static function gjMkLoad() : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"trade","screen"],gjMkOnData);
      }

      private static function gjMkOnData(param1:Object) : void
      {
         if(gjMkMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Market is closed right now.");
            return;
         }
         gjMkData = param1.panel.ns;
         gjMkShow();
         if(gjMkBank)
         {
            gjMkBank = false;
            gjMkBankOpen();
         }
      }

      // every clip of the art stopped (its frame scripts are gone)
      private static function gjMkStopAll(param1:*) : void
      {
         var _loc2_:int = 0;
         if(param1 is MovieClip)
         {
            MovieClip(param1).stop();
         }
         if(param1 is DisplayObjectContainer)
         {
            for(_loc2_ = 0; _loc2_ < DisplayObjectContainer(param1).numChildren; _loc2_++)
            {
               gjMkStopAll(DisplayObjectContainer(param1).getChildAt(_loc2_));
            }
         }
      }

      // the Shop's tabs: Buy / Sell, and the weapon, clothing and back item tabs
      private static function gjMkTab(param1:*, param2:String) : void
      {
         var _loc3_:MovieClip = param1 as MovieClip;
         if(_loc3_ == null)
         {
            return;
         }
         if(param2 != "")
         {
            gjNsPvText(_loc3_,"txt",param2);
         }
         _loc3_.buttonMode = true;
         _loc3_.mouseChildren = false;
         if(!_loc3_.hasEventListener(MouseEvent.CLICK))
         {
            _loc3_.addEventListener(MouseEvent.CLICK,gjMkTabClick);
         }
      }

      private static function gjMkTabClick(param1:MouseEvent) : void
      {
         var _loc2_:String = String(param1.currentTarget.name);
         if(_loc2_ == "btnBuy" || _loc2_ == "btnSell")
         {
            gjMkMode = _loc2_ == "btnBuy" ? "buy" : "sell";
         }
         else if(GJ_MK_CATS[_loc2_] != null)
         {
            gjMkCat = String(GJ_MK_CATS[_loc2_]);
         }
         gjMkPage = 1;
         gjMkQuantity(false);
         gjMkShow();
      }

      private static function gjMkTabState() : void
      {
         var _loc1_:String = null;
         var _loc2_:MovieClip = null;
         for each(_loc1_ in ["btnBuy","btnSell","btnWeapon","btnBodySet","btnBackitem"])
         {
            _loc2_ = gjNsChild(gjMkMc,_loc1_) as MovieClip;
            if(_loc2_ != null)
            {
               _loc2_.gotoAndStop(_loc1_ == "btnBuy" && gjMkMode == "buy" || _loc1_ == "btnSell" && gjMkMode == "sell" || GJ_MK_CATS[_loc1_] == gjMkCat ? "select" : "unselect");
               gjMkStopAll(_loc2_);
            }
         }
         gjNsPvText(gjNsChild(gjMkMc,"btnBuy"),"txt","Buy");
         gjNsPvText(gjNsChild(gjMkMc,"btnSell"),"txt","Sell");
      }

      private static function gjMkShow() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(gjMkMc == null || gjMkData == null)
         {
            return;
         }
         _loc1_ = gjMkList();
         _loc2_ = Math.max(1,Math.ceil(_loc1_.length / 12));
         gjMkTabState();
         gjNsPvText(gjMkRoot,"goldTxt",String(gjMkData.coins));
         gjNsPvText(gjMkRoot,"tokenTxt",String(gjMkData.tokens));
         gjMkPage = Math.min(Math.max(1,gjMkPage),_loc2_);
         gjNsPvText(gjMkMc,"pageTxt",gjMkPage + "/" + _loc2_);
         gjNsPvText(gjMkMc,"warningTxt",gjMkData.open != true ? "The Market opens at level " + gjMkData.min_level + "." : (_loc1_.length > 0 ? "" : (gjMkMode == "buy" ? "Nothing of this kind on sale yet." : "You have no Clan Tournament gear (S36 to S60) of this kind.")));
         for(_loc3_ = 0; _loc3_ < 12; _loc3_++)
         {
            gjMkSlot(gjNsChild(gjMkMc,"item_" + (_loc3_ + 1)) as MovieClip,(gjMkPage - 1) * 12 + _loc3_ < _loc1_.length ? _loc1_[(gjMkPage - 1) * 12 + _loc3_] : null);
         }
      }

      // Buy: what other ninjas sell; Sell: this ninja's items on sale, then what they can sell
      private static function gjMkList() : Array
      {
         var _loc1_:Array = [];
         var _loc2_:Object = null;
         if(gjMkMode == "buy")
         {
            for each(_loc2_ in (gjMkData.listings is Array ? gjMkData.listings : []))
            {
               if(String(_loc2_.cat) == gjMkCat)
               {
                  _loc1_.push({"kind":"listing","e":_loc2_});
               }
            }
            return _loc1_;
         }
         for each(_loc2_ in (gjMkData.mine is Array ? gjMkData.mine : []))
         {
            if(String(_loc2_.cat) == gjMkCat && String(_loc2_.status) == "active")
            {
               _loc1_.push({"kind":"selling","e":_loc2_});
            }
         }
         for each(_loc2_ in (gjMkData.items is Array ? gjMkData.items : []))
         {
            if(String(_loc2_.cat) == gjMkCat)
            {
               _loc1_.push({"kind":"item","e":_loc2_});
            }
         }
         return _loc1_;
      }

      private static function gjMkSlot(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:Object = null;
         var _loc4_:* = null;
         var _loc5_:String = null;
         var _loc6_:Object = null;
         var _loc7_:String = "";
         if(param1 == null)
         {
            return;
         }
         param1.visible = param2 != null;
         if(param2 == null)
         {
            return;
         }
         _loc3_ = param2.e;
         param1.gotoAndStop("enable");
         gjMkStopAll(param1);
         for each(_loc5_ in ["highlight","lockMc","equTxt","saleTokenMc","saleLineMC","newMc","saleMC","itemBuyBtn","itemTokenBtn","itemSellBtn","specialBtn","emblemMc"])
         {
            gjNsSetVisible(gjNsChild(param1,_loc5_),false);
         }
         gjNsPvText(param1,"lvTxt",String(_loc3_.level));
         gjNsEmpty(gjNsChild(gjNsChild(param1,"iconMc"),"iconHolder"));
         gjNsItemIcon(gjNsChild(param1,"iconMc"),{"code":String(_loc3_.look),"n":1});
         gjNsSetVisible(gjNsChild(param1,"emblemMc"),_loc3_.premium == true);
         switch(String(param2.kind))
         {
            case "listing":
               gjNsPvText(param1,"ownTxt",_loc3_.mine == true ? "Yours" : String(_loc3_.seller));
               _loc4_ = gjNsChild(param1,"itemTokenBtn");
               gjNsSetVisible(_loc4_,true);
               gjNsButton(_loc4_,gjMkBuyAsk,String(_loc3_.price));
               gjMkPriceIcon(_loc4_);
               _loc4_.alpha = _loc3_.mine == true ? 0.6 : 1;
               _loc7_ = "<br><br>Sold by " + _loc3_.seller + "<br>" + _loc3_.left;
               break;
            case "selling":
               gjNsPvText(param1,"ownTxt","On sale");
               _loc4_ = gjNsChild(param1,"itemTokenBtn");
               gjNsSetVisible(_loc4_,true);
               gjNsButton(_loc4_,gjMkCancelAsk,String(_loc3_.price));
               gjMkPriceIcon(_loc4_);
               _loc7_ = "<br><br>On sale for " + _loc3_.price + " Market Coin<br>" + _loc3_.left + "<br>Click the price to take it off.";
               break;
            default:
               gjNsPvText(param1,"ownTxt","You have " + _loc3_.qty);
               _loc4_ = gjNsChild(param1,"itemSellBtn");
               gjNsSetVisible(_loc4_,true);
               gjNsButton(_loc4_,gjMkSellAsk,int(_loc3_.free) > 0 ? "Sell" : "Worn");
               gjMkPlainButton(_loc4_);
               _loc4_.alpha = int(_loc3_.free) > 0 ? 1 : 0.6;
         }
         gjMkSlots[_loc4_] = param2;
         // the game's own tooltip of the item, and the ninja wearing it when it is clicked (3.3's Shop)
         _loc4_ = gjNsChild(param1,"clickMask");
         if(_loc4_ != null)
         {
            gjMkSlots[_loc4_] = param2;
            _loc4_.buttonMode = true;
            if(!_loc4_.hasEventListener(MouseEvent.CLICK))
            {
               _loc4_.addEventListener(MouseEvent.CLICK,gjMkPreview);
            }
            try
            {
               _loc6_ = Toolkit.getDisplayData(String(_loc3_.look));
            }
            catch(e:Error)
            {
               _loc6_ = null;
            }
            Main.showDynamicTooltip(_loc4_,"<font size=\'14\'>" + (_loc6_ != null && _loc6_.tooltip ? String(_loc6_.tooltip) : String(_loc3_.name)) + _loc7_ + "</font>");
         }
      }

      // a price button shows the Market Coin picture in place of the token
      private static function gjMkPriceIcon(param1:*) : void
      {
         var _loc2_:DisplayObjectContainer = param1 as DisplayObjectContainer;
         var _loc3_:DisplayObject = null;
         var _loc4_:MovieClip = null;
         var _loc5_:Rectangle = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Number = NaN;
         if(_loc2_ == null || _loc2_.getChildByName("gjCoin") != null || _loc2_.numChildren < 3)
         {
            return;
         }
         _loc3_ = _loc2_.getChildAt(1);
         if(_loc3_ is TextField)
         {
            return;
         }
         try
         {
            _loc4_ = Main.getLib("MCoinIcon") as MovieClip;
         }
         catch(e:Error)
         {
            _loc4_ = null;
         }
         if(_loc4_ == null)
         {
            return;
         }
         _loc5_ = _loc3_.getBounds(_loc2_);
         _loc6_ = _loc4_.getBounds(_loc4_);
         if(_loc6_.width <= 0 || _loc6_.height <= 0)
         {
            return;
         }
         _loc3_.visible = false;
         _loc7_ = Math.min(_loc5_.width / _loc6_.width,_loc5_.height / _loc6_.height);
         _loc4_.name = "gjCoin";
         _loc4_.scaleX = _loc7_;
         _loc4_.scaleY = _loc7_;
         _loc4_.x = _loc5_.x - _loc6_.x * _loc7_ + (_loc5_.width - _loc6_.width * _loc7_) / 2;
         _loc4_.y = _loc5_.y - _loc6_.y * _loc7_ + (_loc5_.height - _loc6_.height * _loc7_) / 2;
         _loc4_.mouseEnabled = false;
         _loc4_.mouseChildren = false;
         _loc2_.addChildAt(_loc4_,_loc2_.getChildIndex(_loc3_) + 1);
      }

      // the sell button without the Shop's gold picture, its word in the middle
      private static function gjMkPlainButton(param1:*) : void
      {
         var _loc2_:DisplayObjectContainer = param1 as DisplayObjectContainer;
         var _loc3_:TextField = null;
         var _loc4_:Rectangle = null;
         var _loc5_:TextFormat = null;
         if(_loc2_ == null || _loc2_.numChildren < 3)
         {
            return;
         }
         _loc3_ = gjNsChild(_loc2_,"txt") as TextField;
         if(!(_loc2_.getChildAt(1) is TextField))
         {
            _loc2_.getChildAt(1).visible = false;
         }
         if(_loc3_ == null)
         {
            return;
         }
         _loc4_ = _loc2_.getChildAt(0).getBounds(_loc2_);
         _loc5_ = _loc3_.getTextFormat();
         _loc5_.align = "center";
         _loc3_.defaultTextFormat = _loc5_;
         _loc3_.setTextFormat(_loc5_);
         _loc3_.x = _loc4_.x;
         _loc3_.width = _loc4_.width;
      }

      // the root's gold display is the Market Coin display: its picture swapped
      private static function gjMkCoinIcon(param1:MovieClip) : void
      {
         var _loc2_:TextField = gjNsChild(param1,"goldTxt") as TextField;
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:Rectangle = null;
         var _loc6_:MovieClip = null;
         var _loc7_:Rectangle = null;
         var _loc8_:Number = NaN;
         if(_loc2_ == null)
         {
            return;
         }
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(String(_loc4_.name) == "gold_tooltip" || String(_loc4_.name) == "token_tooltip")
            {
               Main.showDynamicTooltip(_loc4_,"<font size=\'14\'>" + (String(_loc4_.name) == "gold_tooltip" ? "Market Coin: buys what other ninjas sell. The Bank (+) turns tokens into Market Coin." : "Tokens") + "</font>");
               continue;
            }
            if(String(_loc4_.name).indexOf("instance") != 0 || _loc4_ is TextField)
            {
               continue;
            }
            _loc5_ = _loc4_.getBounds(param1);
            if(_loc5_.right <= _loc2_.x + 6 && _loc5_.right >= _loc2_.x - 44 && _loc5_.bottom > _loc2_.y && _loc5_.y < _loc2_.y + _loc2_.height && _loc5_.width < 60)
            {
               try
               {
                  _loc6_ = Main.getLib("MCoinIcon") as MovieClip;
               }
               catch(e:Error)
               {
                  _loc6_ = null;
               }
               if(_loc6_ == null)
               {
                  return;
               }
               _loc7_ = _loc6_.getBounds(_loc6_);
               _loc8_ = Math.min(_loc5_.width / Math.max(1,_loc7_.width),_loc5_.height / Math.max(1,_loc7_.height));
               _loc6_.scaleX = _loc8_;
               _loc6_.scaleY = _loc8_;
               _loc6_.x = _loc5_.x - _loc7_.x * _loc8_ + (_loc5_.width - _loc7_.width * _loc8_) / 2;
               _loc6_.y = _loc5_.y - _loc7_.y * _loc8_ + (_loc5_.height - _loc7_.height * _loc8_) / 2;
               _loc6_.mouseEnabled = false;
               _loc6_.mouseChildren = false;
               _loc4_.visible = false;
               param1.addChildAt(_loc6_,_loc3_ + 1);
               return;
            }
         }
      }

      // the ninja on the right, as in 3.3's Shop (its picture comes back to the map when the Market closes)
      private static function gjMkCharShow() : void
      {
         var _loc1_:DisplayObjectContainer = gjNsChild(gjMkMc,"charMc") as DisplayObjectContainer;
         var _loc2_:Object = null;
         var _loc3_:DisplayObject = null;
         var _loc4_:Array = null;
         var _loc5_:DisplayObjectContainer = null;
         var _loc6_:int = 0;
         if(_loc1_ == null)
         {
            return;
         }
         try
         {
            _loc2_ = Main.getMainChar();
            // where the picture stands on the map, read before getSwf() puts it at scale 1 at 0,0
            _loc4_ = [];
            _loc5_ = _loc2_.charMc as DisplayObjectContainer;
            for(_loc6_ = 0; _loc5_ != null && _loc6_ < _loc5_.numChildren; _loc6_++)
            {
               _loc4_.push({"d":_loc5_.getChildAt(_loc6_),"x":_loc5_.getChildAt(_loc6_).x,"y":_loc5_.getChildAt(_loc6_).y,"sx":_loc5_.getChildAt(_loc6_).scaleX,"sy":_loc5_.getChildAt(_loc6_).scaleY});
            }
            _loc3_ = _loc2_.getSwf();
            if(_loc3_ == null)
            {
               return;
            }
            gjMkLook = {"mc":_loc3_,"parent":_loc3_.parent,"index":(_loc3_.parent != null ? _loc3_.parent.getChildIndex(_loc3_) : 0),"x":0,"y":0,"sx":1,"sy":1};
            for(_loc6_ = 0; _loc6_ < _loc4_.length; _loc6_++)
            {
               if(_loc4_[_loc6_].d == _loc3_)
               {
                  gjMkLook.x = _loc4_[_loc6_].x;
                  gjMkLook.y = _loc4_[_loc6_].y;
                  gjMkLook.sx = _loc4_[_loc6_].sx;
                  gjMkLook.sy = _loc4_[_loc6_].sy;
               }
            }
            _loc1_.addChild(_loc3_);
            _loc2_.customizeCharacter();
            _loc2_.playStand();
         }
         catch(e:Error)
         {
            gjMkLook = null;
         }
      }

      private static function gjMkCharBack() : void
      {
         var _loc1_:Object = gjMkLook;
         gjMkLook = null;
         if(_loc1_ == null)
         {
            return;
         }
         try
         {
            Main.getMainChar().customizeCharacter();
            if(_loc1_.parent != null)
            {
               DisplayObjectContainer(_loc1_.parent).addChildAt(_loc1_.mc,Math.min(int(_loc1_.index),DisplayObjectContainer(_loc1_.parent).numChildren));
            }
            _loc1_.mc.x = _loc1_.x;
            _loc1_.mc.y = _loc1_.y;
            _loc1_.mc.scaleX = _loc1_.sx;
            _loc1_.mc.scaleY = _loc1_.sy;
            Main.getMainChar().playStand();
         }
         catch(e:Error)
         {
         }
      }

      // 3.3's Shop preview: the ninja wears the clicked item
      private static function gjMkPreview(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjMkSlots[param1.currentTarget];
         var _loc3_:String = null;
         if(_loc2_ == null || gjMkLook == null)
         {
            return;
         }
         _loc3_ = String(_loc2_.e.look);
         try
         {
            switch(String(_loc2_.e.cat))
            {
               case "weapon":
                  Main.getMainChar().changeWeapon(_loc3_);
                  break;
               case "set":
                  Main.getMainChar().changeBodySet(_loc3_);
                  break;
               default:
                  Main.getMainChar().changeBackItem(_loc3_);
            }
         }
         catch(e:Error)
         {
         }
      }

      private static function gjMkClear(param1:MouseEvent) : void
      {
         try
         {
            Main.getMainChar().customizeCharacter();
         }
         catch(e:Error)
         {
         }
      }

      private static function gjMkTurn(param1:MouseEvent) : void
      {
         gjMkPage += String(param1.currentTarget.name) == "btnNextPage" ? 1 : -1;
         gjMkShow();
      }

      // ---- the Shop's quantity box: a price to sell at, a buy or a take-off to confirm, the Bank ----
      private static function gjMkQuantity(param1:Boolean) : void
      {
         var _loc2_:MovieClip = gjNsChild(gjMkRoot,"quantityMc") as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.gotoAndStop(param1 ? "show" : "idle");
         gjMkStopAll(_loc2_);
         _loc2_.visible = param1;
      }

      private static function gjMkSellAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjMkSlots[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         if(int(_loc2_.e.free) < 1)
         {
            gjNsInfo("Take it off before you sell it.");
            return;
         }
         gjMkAsk = {"kind":"sell","e":_loc2_.e};
         gjMkBox(_loc2_.e,"Sell " + _loc2_.e.name + " for how many Market Coin? The market keeps " + gjMkData.fee + "%.","Price",int(_loc2_.e.suggest),int(gjMkData.price_min),int(gjMkData.price_max),"sellBtn","Sell");
      }

      private static function gjMkBuyAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjMkSlots[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.e.mine == true)
         {
            gjNsInfo("This is your own item. Take it off in Sell.");
            return;
         }
         gjMkAsk = {"kind":"buy","e":_loc2_.e};
         gjMkBox(_loc2_.e,"Buy " + _loc2_.e.name + " from " + _loc2_.e.seller + " for " + _loc2_.e.price + " Market Coin? You have " + gjMkData.coins + ".","",0,0,0,"buyBtn","Buy");
      }

      private static function gjMkCancelAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjMkSlots[param1.currentTarget];
         if(_loc2_ == null)
         {
            return;
         }
         gjMkAsk = {"kind":"cancel","e":_loc2_.e};
         gjMkBox(_loc2_.e,"Take " + _loc2_.e.name + " off the market? It comes back to your bag.","",0,0,0,"sellBtn","Take Off");
      }

      private static function gjMkBankOpen(... rest) : void
      {
         if(gjMkData == null)
         {
            return;
         }
         gjMkAsk = {"kind":"bank"};
         gjMkBox(null,"Bank: 1 token = 1 Market Coin, both ways. You have " + gjMkData.tokens + " tokens and " + gjMkData.coins + " Market Coin.","Amount",Math.max(1,Math.min(100,int(gjMkData.tokens))),1,int(gjMkData.bank_max),"buyBtn","Buy","sellBtn","Sell");
      }

      private static function gjMkBox(param1:Object, param2:String, param3:String, param4:int, param5:int, param6:int, param7:String, param8:String, param9:String = "", param10:String = "") : void
      {
         var _loc11_:MovieClip = null;
         var _loc12_:* = null;
         var _loc13_:TextField = null;
         var _loc14_:String = null;
         gjMkQuantity(true);
         _loc11_ = gjNsChild(gjMkRoot,"quantityMc") as MovieClip;
         if(_loc11_ == null)
         {
            return;
         }
         for each(_loc14_ in ["goldMc","tokenMc","sellBtn","buyBtn","tokenBtn","newMc","emblemMc","requireTxt","lvTxt"])
         {
            gjNsSetVisible(gjNsChild(_loc11_,_loc14_),false);
         }
         gjNsPvText(_loc11_,"displayTxt",param2);
         _loc12_ = gjNsChild(_loc11_,"iconMc");
         gjNsEmpty(gjNsChild(_loc12_,"iconHolder"));
         gjNsSetVisible(_loc12_,true);
         gjNsItemIcon(_loc12_,{"code":(param1 != null ? String(param1.look) : "MCoin"),"n":1});
         _loc12_ = gjNsChild(_loc11_,"lvTxt");
         if(_loc12_ != null)
         {
            gjNsPvText(_loc11_,"lvTxt",param1 != null ? String(param1.level) : "");
            _loc12_.visible = param1 != null;
            // the art's "Lv." badge comes right after lvTxt
            if(_loc11_.getChildIndex(_loc12_) + 1 < _loc11_.numChildren && String(_loc11_.getChildAt(_loc11_.getChildIndex(_loc12_) + 1).name).indexOf("instance") == 0)
            {
               _loc11_.getChildAt(_loc11_.getChildIndex(_loc12_) + 1).visible = param1 != null;
            }
         }
         _loc12_ = gjNsChild(_loc11_,"quantityBox");
         gjNsSetVisible(_loc12_,param3 != "");
         if(param3 != "")
         {
            gjMkAsk.min = param5;
            gjMkAsk.max = Math.max(param5,param6);
            gjNsPvText(_loc12_,"lblQuantity",param3);
            _loc13_ = gjNsChild(_loc12_,"quantityTxt") as TextField;
            if(_loc13_ != null)
            {
               _loc13_.type = TextFieldType.INPUT;
               _loc13_.restrict = "0-9";
               _loc13_.maxChars = String(gjMkAsk.max).length;
               _loc13_.selectable = true;
               _loc13_.mouseEnabled = true;
               _loc13_.text = String(Math.max(param5,Math.min(gjMkAsk.max,param4)));
               if(!_loc13_.hasEventListener(KeyboardEvent.KEY_DOWN))
               {
                  _loc13_.addEventListener(KeyboardEvent.KEY_DOWN,gjMkBoxKey);
               }
               if(_loc13_.stage != null)
               {
                  _loc13_.stage.focus = _loc13_;
                  _loc13_.setSelection(0,_loc13_.text.length);
               }
            }
            gjNsButton(gjNsChild(_loc12_,"btnAdd"),gjMkStep);
            gjNsButton(gjNsChild(_loc12_,"btnSub"),gjMkStep);
            gjNsButton(gjNsChild(_loc12_,"btnMin"),gjMkStep);
            gjNsButton(gjNsChild(_loc12_,"btnMax"),gjMkStep);
         }
         if(gjMkBtnX == null && gjNsChild(_loc11_,"buyBtn") != null && gjNsChild(_loc11_,"sellBtn") != null)
         {
            gjMkBtnX = {"buyBtn":gjNsChild(_loc11_,"buyBtn").x,"sellBtn":gjNsChild(_loc11_,"sellBtn").x};
         }
         if(gjMkBtnX != null)
         {
            gjNsChild(_loc11_,"buyBtn").x = gjMkBtnX.buyBtn;
            gjNsChild(_loc11_,"sellBtn").x = gjMkBtnX.sellBtn;
         }
         gjMkAsk.a = param7;
         gjNsSetVisible(gjNsChild(_loc11_,param7),true);
         gjNsButton(gjNsChild(_loc11_,param7),gjMkBoxOk,param8);
         gjMkAsk.b = param9;
         if(param9 != "")
         {
            gjNsSetVisible(gjNsChild(_loc11_,param9),true);
            gjNsButton(gjNsChild(_loc11_,param9),gjMkBoxOk,param10);
            _loc12_ = Math.max(gjNsChild(_loc11_,param7).width,gjNsChild(_loc11_,param9).width) / 2 + 10;
            gjNsChild(_loc11_,param7).x -= _loc12_;
            gjNsChild(_loc11_,param9).x += _loc12_;
         }
         gjNsButton(gjNsChild(_loc11_,"noBtn"),gjMkBoxClose);
         gjMkFitText(gjNsChild(_loc11_,"displayTxt") as TextField,param3 != "",gjNsChild(_loc11_,param7) as DisplayObject);
      }

      // The question fits its box: without the number row it may use the room down to the buttons;
      // words that still do not fit get smaller (the art's own size is the largest).
      private static var gjMkTxt:Object = null;

      private static function gjMkFitText(param1:TextField, param2:Boolean, param3:DisplayObject) : void
      {
         var _loc4_:TextFormat = null;
         var _loc5_:int = 0;
         if(param1 == null || param1.parent == null)
         {
            return;
         }
         if(gjMkTxt == null)
         {
            _loc5_ = int(param1.getTextFormat().size);
            gjMkTxt = {"h":param1.height,"size":(_loc5_ > 0 ? _loc5_ : 14)};
         }
         if(param2 || param3 == null)
         {
            param1.height = Number(gjMkTxt.h);
         }
         else
         {
            param1.height = Math.max(Number(gjMkTxt.h),param3.getBounds(param1.parent).y - 6 - param1.y);
         }
         _loc4_ = param1.getTextFormat();
         _loc5_ = int(gjMkTxt.size);
         _loc4_.size = _loc5_;
         param1.setTextFormat(_loc4_);
         while(_loc5_ > 10 && param1.textHeight > param1.height - 4)
         {
            _loc5_--;
            _loc4_.size = _loc5_;
            param1.setTextFormat(_loc4_);
         }
      }

      private static function gjMkBoxValue() : int
      {
         var _loc1_:TextField = gjNsChild(gjNsChild(gjNsChild(gjMkRoot,"quantityMc"),"quantityBox"),"quantityTxt") as TextField;
         return _loc1_ != null ? int(_loc1_.text) : 0;
      }

      // + and - change by a tenth (at least 1); Min and Max go to the ends
      private static function gjMkStep(param1:MouseEvent) : void
      {
         var _loc2_:TextField = gjNsChild(gjNsChild(gjNsChild(gjMkRoot,"quantityMc"),"quantityBox"),"quantityTxt") as TextField;
         var _loc3_:int = gjMkBoxValue();
         var _loc4_:int = Math.max(1,int(_loc3_ / 10));
         if(_loc2_ == null || gjMkAsk == null)
         {
            return;
         }
         switch(String(param1.currentTarget.name))
         {
            case "btnAdd":
               _loc3_ += _loc4_;
               break;
            case "btnSub":
               _loc3_ -= _loc4_;
               break;
            case "btnMin":
               _loc3_ = int(gjMkAsk.min);
               break;
            default:
               _loc3_ = int(gjMkAsk.max);
         }
         _loc2_.text = String(Math.max(int(gjMkAsk.min),Math.min(int(gjMkAsk.max),_loc3_)));
      }

      private static function gjMkBoxKey(param1:KeyboardEvent) : void
      {
         param1.stopPropagation();
         if(param1.keyCode == Keyboard.ENTER && gjMkAsk != null)
         {
            gjMkBoxSend(String(gjMkAsk.a));
         }
      }

      private static function gjMkBoxOk(param1:MouseEvent) : void
      {
         gjMkBoxSend(String(param1.currentTarget.name));
      }

      private static function gjMkBoxSend(param1:String) : void
      {
         var _loc2_:Object = gjMkAsk;
         var _loc3_:int = gjMkBoxValue();
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.min != null && (_loc3_ < int(_loc2_.min) || _loc3_ > int(_loc2_.max)))
         {
            gjNsInfo("Choose a number from " + _loc2_.min + " to " + _loc2_.max + ".");
            return;
         }
         switch(String(_loc2_.kind))
         {
            case "sell":
               gjMkAct("sell",String(_loc2_.e.item) + "-" + _loc3_);
               break;
            case "buy":
               gjMkAct("buy",String(_loc2_.e.id));
               break;
            case "cancel":
               gjMkAct("cancel",String(_loc2_.e.id));
               break;
            default:
               gjMkAct(param1 == String(_loc2_.a) ? "tocoin" : "totoken",String(_loc3_));
         }
      }

      private static function gjMkBoxClose(param1:MouseEvent) : void
      {
         gjMkAsk = null;
         gjMkQuantity(false);
      }

      private static function gjMkAct(param1:String, param2:String) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"trade",param1,param2,Main.getHash("trade" + param1 + param2),"screen"],gjMkOnAct);
      }

      private static function gjMkOnAct(param1:Object) : void
      {
         var _loc2_:Boolean = false;
         if(gjMkMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjMkAsk = null;
         gjMkQuantity(false);
         if(param1.update_inventory != null)
         {
            // a bought or returned item shows in the game's own reward box
            _loc2_ = param1.update_inventory.add_item_id is Array && param1.update_inventory.add_item_id.length > 0;
            Main.validateAmfResponse(param1);
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjMkData = param1.panel.ns;
         }
         gjMkShow();
         if(!_loc2_ && param1.message)
         {
            gjNsInfo(String(param1.message));
         }
      }

      private static function gjMkClose(param1:MouseEvent) : void
      {
         gjMkCharBack();
         gjMkMc = null;
         gjMkRoot = null;
         gjMkData = null;
         gjMkAsk = null;
         gjNsScreenClose();
      }

      // GENJUTSU: Crew, Ninja Sage's crew screens on 3.3's Crew building (docs/ninja-sage-port/CREW.md):
      // CrewCreate (no crew yet), CrewVillage (the hub), CrewHall, CrewBattle, CrewMiniGame and the Crew
      // Shop, one at a time on gjNsScreen (going back opens the village again). Data and rules: GjUi
      // "crew" (App\Game\Ui\Panels\Crew); free text (names, the announcement) goes through GjUi.say.
      private static var gjCwData:Object = null;

      private static var gjCwMc:MovieClip = null;

      private static var gjCwScreen:String = "";

      private static var gjCwList:Array = [];

      private static var gjCwPage:int = 1;

      private static var gjCwSel:int = -1;

      private static var gjCwTimer:Timer = null;

      public static function gjCrew(... rest) : void
      {
         gjCwView("ns",function(param1:Object):void
         {
            gjCwData = param1;
            if(param1.open != true)
            {
               gjNsInfo("You have to be Lv" + param1.min_level + " or above to enter.");
               return;
            }
            if(param1.crew == null)
            {
               gjCwOpen("CrewCreate",gjCwCreateReady);
            }
            else
            {
               gjCwOpen("CrewVillage",gjCwVillageReady);
            }
         });
      }

      private static function gjCwOpen(param1:String, param2:Function) : void
      {
         gjCwStopTimer();
         gjCwMgClose();
         gjCwBuyClose();
         gjCwScreen = param1;
         gjCwMc = null;
         gjNsScreenOpen(param1,function(param3:MovieClip):void
         {
            gjCwMc = param3;
            // drawn for Ninja Sage's whole stage, popups and all
            gjNsScreenFitStage(param3);
            param2(param3);
         });
      }

      private static function gjCwClose(... rest) : void
      {
         gjCwStopTimer();
         gjCwMgClose();
         gjCwBuyClose();
         gjCwPartyBack();
         gjCwMc = null;
         gjCwScreen = "";
         gjNsScreenClose();
      }

      // back to the village from a crew screen (or out, when there is no crew any more)
      private static function gjCwBack(... rest) : void
      {
         gjCwStopTimer();
         gjCrew();
      }

      // ---- server calls -----------------------------------------------------------------------
      private static function gjCwView(param1:String, param2:Function) : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"crew",param1],function(param3:Object):void
         {
            if(param3 == null || String(param3.status) != "1" || param3.panel == null || param3.panel.ns == null)
            {
               gjNsInfo(param3 != null && param3.error ? String(param3.error) : "The Crew building is closed right now.");
               return;
            }
            param2(param3.panel.ns);
         });
      }

      private static function gjCwAct(param1:String, param2:String, param3:Function = null) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"crew",param1,param2,Main.getHash("crew" + param1 + param2),"ns"],function(param4:Object):void
         {
            gjCwDone(param4,param3);
         });
      }

      // free text, signed over its encodeURIComponent form (GjUiService::say)
      private static function gjCwSay(param1:String, param2:String, param3:Function = null) : void
      {
         Main.amfClient.service("GjUi.say",[Account.getAccountSessionKey(),"crew",param1,param2,Main.getHash("crew" + param1 + encodeURIComponent(param2)),"ns"],function(param4:Object):void
         {
            gjCwDone(param4,param3);
         });
      }

      private static function gjCwDone(param1:Object, param2:Function) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            if(param1 != null && int(param1.code) == 402)
            {
               gjCwStaminaOpen();
            }
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
         }
         if(param1.panel != null && param1.panel.ns != null && param1.panel.ns.open != null)
         {
            gjCwData = param1.panel.ns;
         }
         if(param1.battle != null)
         {
            gjCwFight(param1.battle);
            return;
         }
         if(param2 != null)
         {
            param2(param1);
         }
         else if(param1.message)
         {
            gjNsInfo(String(param1.message));
         }
      }

      // ---- small helpers ----------------------------------------------------------------------
      // a clip's frame, then fn once its children are built (Ruffle builds them on the next frame)
      private static function gjCwGo(param1:*, param2:*, param3:Function = null) : void
      {
         var mc:MovieClip = param1 as MovieClip;
         var fn:Function = param3;
         var once:Function = null;
         if(mc == null)
         {
            return;
         }
         mc.gotoAndStop(param2);
         if(fn == null)
         {
            return;
         }
         once = function(param4:Event):void
         {
            mc.removeEventListener(Event.ENTER_FRAME,once);
            if(gjCwMc != null)
            {
               try
               {
                  fn();
               }
               catch(err:Error)
               {
               }
            }
         };
         mc.addEventListener(Event.ENTER_FRAME,once);
      }

      private static function gjCwT(param1:*, param2:String, param3:*) : void
      {
         var _loc4_:* = gjNsChild(param1,param2);
         var _loc5_:TextFormat = null;
         var _loc6_:Number = NaN;
         if(_loc4_ is TextField)
         {
            _loc4_.text = String(param3);
            // a one-line box shows a long name (crew names have up to 16 letters) smaller, not cut off
            if(!_loc4_.multiline && !_loc4_.wordWrap && _loc4_.textWidth > _loc4_.width - 4)
            {
               _loc5_ = TextField(_loc4_).getTextFormat();
               _loc6_ = Number(_loc5_.size);
               while(_loc6_ > 9 && _loc4_.textWidth > _loc4_.width - 4)
               {
                  _loc6_--;
                  _loc5_.size = _loc6_;
                  TextField(_loc4_).setTextFormat(_loc5_);
               }
            }
         }
         else if(_loc4_ != null && "text" in _loc4_)
         {
            _loc4_.text = String(param3);
         }
      }

      private static function gjCwNum(param1:*) : String
      {
         var _loc2_:String = String(int(param1));
         var _loc3_:String = "";
         while(_loc2_.length > 3)
         {
            _loc3_ = "," + _loc2_.substr(_loc2_.length - 3) + _loc3_;
            _loc2_ = _loc2_.substr(0,_loc2_.length - 3);
         }
         return _loc2_ + _loc3_;
      }

      private static function gjCwMine(param1:int) : Boolean
      {
         return gjCwData != null && gjCwData.crew != null && (int(gjCwData.crew.master_id) == param1 || int(gjCwData.crew.elder_id) == param1);
      }

      private static function gjCwOfficer() : Boolean
      {
         return gjCwMine(int(gjCwData.me));
      }

      private static function gjCwMaster() : Boolean
      {
         return gjCwData != null && gjCwData.crew != null && int(gjCwData.crew.master_id) == int(gjCwData.me);
      }

      private static function gjCwAsk(param1:String, param2:Function) : void
      {
         Main.showConfirmation(param1,function(... rest):void
         {
            param2();
         },gjDealsNothing);
      }

      // an input box of the art: typed text, numbers only when asked
      private static function gjCwInput(param1:*, param2:Boolean = false, param3:int = 0) : TextField
      {
         var _loc4_:TextField = param1 as TextField;
         if(_loc4_ == null)
         {
            return null;
         }
         _loc4_.type = TextFieldType.INPUT;
         _loc4_.selectable = true;
         _loc4_.mouseEnabled = true;
         if(param2)
         {
            _loc4_.restrict = "0-9";
         }
         if(param3 > 0)
         {
            _loc4_.maxChars = param3;
         }
         if(!_loc4_.hasEventListener(KeyboardEvent.KEY_DOWN))
         {
            // keys stay in the box (the map's shortcuts do not fire)
            _loc4_.addEventListener(KeyboardEvent.KEY_DOWN,function(param5:KeyboardEvent):void
            {
               param5.stopPropagation();
            });
         }
         return _loc4_;
      }

      // ---- the status box (village and battle screens) ---------------------------------------
      private static function gjCwStatus(param1:*) : void
      {
         var _loc2_:Object = gjCwData;
         var _loc3_:* = Main.getMainChar();
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:* = null;
         if(param1 == null || _loc2_ == null || _loc2_.char == null)
         {
            return;
         }
         _loc4_ = _loc2_.char;
         try
         {
            gjCwT(param1,"nameTxt",_loc3_.getName());
            gjCwT(param1,"levelTxt",_loc3_.getLevel());
            gjCwT(param1,"hpTxt",_loc3_.maxHP + "/" + _loc3_.maxHP);
            gjCwT(param1,"cpTxt",_loc3_.maxCP + "/" + _loc3_.maxCP);
         }
         catch(e:Error)
         {
         }
         gjCwT(param1,"lbl_level","Level");
         gjCwT(param1,"goldTxt",gjCwNum(_loc2_.gold));
         gjCwT(param1,"tokenTxt",gjCwNum(_loc2_.tokens));
         gjCwT(param1,"staminaTxt",_loc4_.stamina + "/" + _loc4_.max_stamina);
         _loc6_ = gjNsChild(param1,"staminaBar");
         if(_loc6_ != null)
         {
            _loc6_.scaleX = Math.max(0,Math.min(1,Number(_loc4_.stamina) / Math.max(1,Number(_loc4_.max_stamina))));
         }
         gjCwT(param1,"meritTxt",gjCwNum(_loc4_.merit));
         gjCwT(param1,"rollTxt",int(_loc2_.rolls));
         gjCwT(param1,"tickTxt","+" + _loc2_.prices.regen + "/30 min");
         gjCwT(param1,"timeTxt","+" + _loc2_.prices.regen + "/30 min");
         // Ninja Sage's box fits "Phase 1"; the preparation days say "Prepare"
         gjCwT(param1,"phaselbl",int(_loc2_.phase) == 0 ? "Prepare" : String(_loc2_.phase_name));
         gjCwT(param1,"PhaseTxt",int(_loc2_.phase) == 0 ? "Prepare" : String(_loc2_.phase_name));
         gjNsSetVisible(gjNsChild(param1,"extraTimeMc"),false);
         if(_loc2_.crew != null)
         {
            gjCwT(param1,"clanNameTxt",_loc2_.crew.name);
            gjCwT(param1,"lbl_member","Member");
            gjCwT(param1,"memberSlotTxt",_loc2_.crew.members + " / " + _loc2_.crew.max_members);
            gjCwT(param1,"clanGoldTxt",gjCwNum(_loc2_.crew.golds));
            gjCwT(param1,"clanTokenTxt",gjCwNum(_loc2_.crew.tokens));
         }
         // the phase's time left, and the stamina tick (every 30 minutes)
         _loc5_ = int(_loc2_.timestamp);
         gjCwT(param1,"dayTxt",int(_loc5_ / 86400));
         gjCwT(param1,"hourTxt",int(_loc5_ % 86400 / 3600));
         gjCwT(param1,"minTxt",int(_loc5_ % 3600 / 60));
         _loc6_ = gjNsChild(param1,"timer_StaRecover");
         if(_loc6_ is MovieClip)
         {
            MovieClip(_loc6_).gotoAndStop(Math.max(1,30 - int(new Date().minutes % 30)));
         }
         // the ninja's head instead of the art's placeholder (NinjaSage: GF.removeAllChild, getPlayerHead), once
         _loc6_ = gjNsChild(param1,"headHolder");
         if(_loc6_ is DisplayObjectContainer && DisplayObjectContainer(_loc6_).getChildByName("gjHead") == null)
         {
            gjNsDtHead(_loc6_,Main.getMainChar());
            try
            {
               // the head gjNsDtHead put in (a timeline placeholder's name cannot change: then it stays)
               DisplayObjectContainer(_loc6_).getChildAt(0).name = "gjHead";
               DisplayObjectContainer(_loc6_).getChildAt(0).scaleX = 1;
               DisplayObjectContainer(_loc6_).getChildAt(0).scaleY = 1;
            }
            catch(err:Error)
            {
            }
         }
      }

      // every 10 seconds while the village or the battle screen is open: stamina, phase, time left
      private static function gjCwStartTimer() : void
      {
         gjCwStopTimer();
         gjCwTimer = new Timer(10000);
         gjCwTimer.addEventListener(TimerEvent.TIMER,function(param1:TimerEvent):void
         {
            if(gjCwMc == null)
            {
               gjCwStopTimer();
               return;
            }
            gjCwView("ns",function(param2:Object):void
            {
               if(gjCwMc == null)
               {
                  return;
               }
               gjCwData = param2;
               gjCwStatus(gjNsChild(gjCwMc,"clanStatusMc"));
               if(gjCwScreen == "CrewBattle")
               {
                  gjCwBattleRefresh();
               }
            });
         });
         gjCwTimer.start();
      }

      private static function gjCwStopTimer() : void
      {
         if(gjCwTimer != null)
         {
            gjCwTimer.stop();
            gjCwTimer = null;
         }
      }

      // ---- stamina: refill (a Golden Stamina Roll, else tokens), more max stamina -------------
      private static function gjCwStaminaOpen(... rest) : void
      {
         var _loc1_:* = gjNsChild(gjCwMc,"stamin_panel");
         if(_loc1_ == null || gjCwData == null)
         {
            return;
         }
         gjCwGo(_loc1_,"show",function():void
         {
            var _loc2_:* = gjNsChild(_loc1_,"panelMc") != null ? gjNsChild(_loc1_,"panelMc") : gjNsChild(_loc1_,"panel");
            var _loc3_:Object = gjCwData.char;
            var _loc4_:Object = gjCwData.prices;
            var _loc5_:Boolean = int(gjCwData.rolls) > 0;
            gjNsButton(gjNsChild(_loc2_,"closeBtn"),function(... rest):void
            {
               MovieClip(_loc1_).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc2_,"btn_restore"),function(... rest):void
            {
               gjCwAsk("Restore " + _loc4_.refill_amount + " stamina with " + (_loc5_ ? "1 Golden Stamina Roll?" : _loc4_.refill + " tokens?"),function():void
               {
                  gjCwAct("refill","",function(param6:Object):void
                  {
                     gjNsInfo(String(param6.message));
                     gjCwRefresh();
                  });
               });
            });
            gjNsButton(gjNsChild(_loc2_,"btn_upgrade"),function(... rest):void
            {
               gjCwAsk("Increase your max stamina by " + _loc4_.upgrade_amount + " for " + _loc4_.upgrade + " tokens?",function():void
               {
                  gjCwAct("maxstamina","",function(param6:Object):void
                  {
                     gjNsInfo(String(param6.message));
                     gjCwRefresh();
                  });
               });
            });
            gjCwT(_loc2_,"roll_num",int(gjCwData.rolls));
            gjCwT(_loc2_,"txt_stamina_cur",_loc3_.stamina + "/" + _loc3_.max_stamina);
            if(gjNsChild(_loc2_,"staminaBar") != null)
            {
               gjNsChild(_loc2_,"staminaBar").scaleX = Number(_loc3_.stamina) / Math.max(1,Number(_loc3_.max_stamina)) * 1.63;
            }
            gjCwT(_loc2_,"txt_upgrade_maxsta_cost",_loc4_.upgrade);
            gjCwT(_loc2_,"txt_maxsta_cur",_loc3_.max_stamina);
            gjCwT(_loc2_,"txt_maxsta_upgradeto",Math.min(int(_loc4_.max_stamina),int(_loc3_.max_stamina) + int(_loc4_.upgrade_amount)));
            gjNsSetVisible(gjNsChild(_loc2_,"btn_upgrade"),int(_loc3_.max_stamina) < int(_loc4_.max_stamina));
            gjNsSetVisible(gjNsChild(_loc2_,"icon_Token"),!_loc5_);
            gjNsSetVisible(gjNsChild(_loc2_,"txt_restore_sta_cost"),!_loc5_);
            gjNsSetVisible(gjNsChild(_loc2_,"RollIcon"),_loc5_);
            gjNsSetVisible(gjNsChild(_loc2_,"txt_restore_sta_cost_roll"),_loc5_);
            gjCwT(_loc2_,"txt_restore_sta_cost",_loc4_.refill);
            gjCwT(_loc2_,"txt_restore_sta_cost_roll",1);
         });
      }

      // the screen's numbers again after a change (and the stamina box when it is open)
      private static function gjCwRefresh(param1:Function = null) : void
      {
         gjCwView("ns",function(param2:Object):void
         {
            gjCwData = param2;
            if(gjCwMc == null)
            {
               return;
            }
            gjCwStatus(gjNsChild(gjCwMc,"clanStatusMc"));
            if(gjNsChild(gjCwMc,"stamin_panel") != null && String(gjNsChild(gjCwMc,"stamin_panel").currentLabel) == "show")
            {
               gjCwStaminaOpen();
            }
            if(param1 != null)
            {
               param1();
            }
         });
      }

      // ---- the reward pages: token pool by rank, then the phase rewards ------------------------
      private static function gjCwRewards(param1:*) : void
      {
         var detail:* = param1;
         if(detail == null || gjCwData == null)
         {
            return;
         }
         gjCwGo(detail,"damageRank",function():void
         {
            var _loc2_:* = gjNsChild(detail,"panelMC");
            var _loc3_:Array = ["1","2","3","4","5","6-10"];
            var _loc4_:Array = ["lbl_first_prize_1","lbl_secon_1","lbl_third_1","lbl_forth_1","lbl_5th_1","lbl_6th_1"];
            var _loc5_:Array = ["lbl_first_prize_2","lbl_second_2","lbl_third_2","lbl_forth_2","lbl_5th_2","lbl_6th_2"];
            var _loc6_:Object = gjCwData.data.token_pool;
            var _loc7_:int = 0;
            for(_loc7_ = 0; _loc7_ < 6; _loc7_++)
            {
               gjCwT(_loc2_,_loc4_[_loc7_],_loc6_[_loc3_[_loc7_]].token + "% of token pool");
               gjCwT(_loc2_,_loc5_[_loc7_],gjCwNum(_loc6_[_loc3_[_loc7_]].merit) + " Merit");
            }
            gjCwT(_loc2_,"lbl_date","Total Token Pool: " + gjCwNum(gjCwData.pool) + " + " + gjCwNum(gjCwData.pool_base));
            // the art says Ninja Sage's 60,000; ours is config game.crew.pool.base
            gjCwT(_loc2_,"lbl_reputation","- Token Pool is a part of the tokens players spend on the crew war + the basic pool of each season\n- The basic pool has " + gjCwNum(gjCwData.pool_base) + " tokens each season");
            gjNsButton(gjNsChild(_loc2_,"closeBtn"),function(... rest):void
            {
               MovieClip(detail).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc2_,"nextBtn"),function(... rest):void
            {
               gjCwGo(detail,"damageBonus",function():void
               {
                  var _loc8_:* = gjNsChild(detail,"panelMC");
                  var _loc9_:int = 0;
                  var _loc10_:Array = gjCwData.data.rewards.phase_1;
                  var _loc11_:Array = gjCwData.data.rewards.phase_2;
                  for(_loc9_ = 0; _loc9_ < 10; _loc9_++)
                  {
                     gjNsSetVisible(gjNsChild(_loc8_,"IconMc0_" + _loc9_),_loc9_ < _loc10_.length);
                     if(_loc9_ < _loc10_.length)
                     {
                        gjNsItemIcon(gjNsChild(_loc8_,"IconMc0_" + _loc9_),{"code":_loc10_[_loc9_],"n":1});
                        gjCwItemTip(gjNsChild(_loc8_,"IconMc0_" + _loc9_),_loc10_[_loc9_]);
                     }
                     gjNsSetVisible(gjNsChild(_loc8_,"IconMc_" + _loc9_),_loc9_ < _loc11_.length);
                     if(_loc9_ < _loc11_.length)
                     {
                        gjNsItemIcon(gjNsChild(_loc8_,"IconMc_" + _loc9_),{"code":_loc11_[_loc9_],"n":1});
                        gjCwItemTip(gjNsChild(_loc8_,"IconMc_" + _loc9_),_loc11_[_loc9_]);
                     }
                  }
                  gjNsButton(gjNsChild(_loc8_,"closeBtn"),function(... rest):void
                  {
                     MovieClip(detail).gotoAndStop("idle");
                  });
                  gjNsButton(gjNsChild(_loc8_,"prevBtn"),function(... rest):void
                  {
                     gjCwRewards(detail);
                  });
               });
            });
         });
      }

      // the game's own tooltip of an item
      private static function gjCwItemTip(param1:*, param2:String) : void
      {
         var _loc3_:Object = null;
         if(!(param1 is MovieClip))
         {
            return;
         }
         try
         {
            _loc3_ = Toolkit.getDisplayData(param2);
         }
         catch(e:Error)
         {
            _loc3_ = null;
         }
         if(_loc3_ != null && _loc3_.tooltip)
         {
            Main.showDynamicTooltip(param1,"<font size='14'>" + String(_loc3_.tooltip) + "</font>");
         }
      }

      // the season's top crews (the village's leaderboard button)
      private static function gjCwStandings(... rest) : void
      {
         gjCwView("standings",function(param1:Object):void
         {
            var _loc2_:String = "Crew War Season " + gjCwData.season + " (" + gjCwData.phase_name + ")\n";
            var _loc3_:Array = param1.standings is Array ? param1.standings : [];
            var _loc4_:int = 0;
            if(_loc3_.length == 0)
            {
               _loc2_ += "No crew has fought yet this season.";
            }
            for(_loc4_ = 0; _loc4_ < _loc3_.length; _loc4_++)
            {
               _loc2_ += "\n" + _loc3_[_loc4_].rank + ". " + _loc3_[_loc4_].name + ": " + _loc3_[_loc4_].castles + " castle(s), " + gjCwNum(_loc3_[_loc4_].merit) + " merit";
            }
            gjNsInfo(_loc2_);
         });
      }

      // ---- CrewCreate: create a crew or ask to join one ----------------------------------------
      private static function gjCwCreateReady(param1:MovieClip) : void
      {
         var _loc2_:* = gjNsChild(param1,"requestMemberListMc");
         gjNsSetVisible(_loc2_,false);
         gjCwGo(gjNsChild(param1,"detailMC"),"idle");
         gjCwT(param1,"lbl_create","Create Crew");
         gjCwT(param1,"lbl_enter","Enter Crew Name: ");
         gjCwT(param1,"lbl_fees",gjCwData.prices.create);
         gjCwT(param1,"lbl_token","Tokens");
         gjCwT(param1,"lbl_requestclan","Request Join Crew");
         gjCwT(param1,"lbl_requestclan_description",int(gjCwData.invites) > 0 ? "A crew invited you: join it from the list!" : "Select a crew to apply for membership");
         gjCwT(param1,"lbl_clanranking","Crew Reward");
         gjCwT(param1,"lbl_clanranking_description","Shows a reward of current season");
         gjCwT(param1,"lbl_clanShop","Crew Shop");
         gjCwInput(gjNsChild(param1,"clanNameInput"),false,16);
         gjNsButton(gjNsChild(param1,"closeBtn"),gjCwClose);
         gjNsButton(gjNsChild(param1,"createClanBtn"),function(... rest):void
         {
            var _loc3_:String = String(gjNsChild(param1,"clanNameInput").text).replace(/^\s+|\s+$/g,"");
            if(_loc3_ == "")
            {
               gjNsInfo("Crew name should not be empty!");
               return;
            }
            gjCwAsk("Are you sure you want to create the crew " + _loc3_ + " for " + gjCwData.prices.create + " tokens?",function():void
            {
               gjCwSay("create",_loc3_,function(param4:Object):void
               {
                  gjNsInfo(String(param4.message));
                  gjCrew();
               });
            });
         });
         gjNsButton(gjNsChild(param1,"btn_requestmembership"),function(... rest):void
         {
            gjCwView("crews",function(param3:Object):void
            {
               gjCwList = param3.crews is Array ? param3.crews : [];
               gjCwPage = 1;
               gjCwSel = -1;
               gjCwCrewList();
            });
         });
         gjNsButton(gjNsChild(param1,"rewardBtn"),function(... rest):void
         {
            gjCwRewards(gjNsChild(param1,"detailMC"));
         });
         gjNsButton(gjNsChild(param1,"btn_clanshop"),gjCwShopOpen);
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsPvPay);
      }

      // the crews to join (8 a page): the ones that invited the ninja first
      private static function gjCwCrewList() : void
      {
         var _loc1_:* = gjNsChild(gjCwMc,"requestMemberListMc");
         var _loc2_:int = Math.max(1,Math.ceil(gjCwList.length / 8));
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         if(_loc1_ == null)
         {
            return;
         }
         _loc1_.visible = true;
         gjCwPage = Math.max(1,Math.min(_loc2_,gjCwPage));
         gjCwT(_loc1_,"pageTxt",gjCwPage + "/" + _loc2_);
         gjCwInput(gjNsChild(_loc1_,"searchTxt"),true,9);
         gjNsTip(gjNsChild(_loc1_,"backBtn"),"Clear search");
         gjNsButton(gjNsChild(_loc1_,"closeBtn"),function(... rest):void
         {
            _loc1_.visible = false;
         });
         gjNsButton(gjNsChild(_loc1_,"backBtn"),function(... rest):void
         {
            gjCwT(_loc1_,"searchTxt","");
            gjCwView("crews",function(param6:Object):void
            {
               gjCwList = param6.crews is Array ? param6.crews : [];
               gjCwPage = 1;
               gjCwCrewList();
            });
         });
         gjNsButton(gjNsChild(_loc1_,"searchBtn"),function(... rest):void
         {
            var _loc7_:String = String(gjNsChild(_loc1_,"searchTxt").text).replace(/\D/g,"");
            if(_loc7_ == "" || int(_loc7_) <= 0)
            {
               gjNsInfo("Please enter a valid crew ID.");
               return;
            }
            gjCwView("crews" + _loc7_,function(param8:Object):void
            {
               gjCwList = param8.crews is Array ? param8.crews : [];
               if(gjCwList.length == 0)
               {
                  gjNsInfo("Crew not found. Please check the ID and try again.");
               }
               gjCwPage = 1;
               gjCwCrewList();
            });
         });
         gjNsButton(gjNsChild(_loc1_,"prevPageBtn"),function(... rest):void
         {
            --gjCwPage;
            gjCwCrewList();
         });
         gjNsButton(gjNsChild(_loc1_,"nextPageBtn"),function(... rest):void
         {
            ++gjCwPage;
            gjCwCrewList();
         });
         gjNsButton(gjNsChild(_loc1_,"btn_sendrequest"),function(... rest):void
         {
            if(gjCwSel < 0)
            {
               gjNsInfo("Please select a crew first!");
               return;
            }
            gjCwAct("request",String(gjCwSel),function(param6:Object):void
            {
               gjNsInfo(String(param6.message));
               if(String(param6.message).indexOf("You joined") == 0)
               {
                  gjCrew();
               }
            });
         });
         for(_loc3_ = 0; _loc3_ < 8; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc1_,"clan_" + _loc3_);
            _loc5_ = (gjCwPage - 1) * 8 + _loc3_ < gjCwList.length ? gjCwList[(gjCwPage - 1) * 8 + _loc3_] : null;
            gjNsSetVisible(_loc4_,_loc5_ != null);
            if(_loc4_ == null || _loc5_ == null)
            {
               continue;
            }
            MovieClip(_loc4_).gotoAndStop(int(_loc5_.id) == gjCwSel ? "selected" : "idle");
            gjCwT(_loc4_,"rankingTxt",_loc5_.ranking);
            gjCwT(_loc4_,"idTxt","[" + _loc5_.id + "]");
            gjCwT(_loc4_,"nameTxt",(_loc5_.invited == true ? "(Invited) " : "") + _loc5_.name);
            gjCwT(_loc4_,"totalMemberTxt",_loc5_.members + "/" + _loc5_.max_members);
            gjCwRowClick(_loc4_,_loc5_);
         }
      }

      private static function gjCwRowClick(param1:*, param2:Object) : void
      {
         var row:* = param1;
         var crew:Object = param2;
         MovieClip(row).buttonMode = true;
         MovieClip(row).mouseChildren = false;
         gjNsButton(row,function(... rest):void
         {
            gjCwSel = int(crew.id);
            gjCwCrewList();
            gjCwT(gjNsChild(gjCwMc,"requestMemberListMc"),"lbl_request_remark",crew.invited == true ? "Join " + crew.name + "? It invited you." : "Send a request to " + crew.name + " crew?");
         });
         MovieClip(row).gotoAndStop(int(crew.id) == gjCwSel ? "selected" : "idle");
      }

      // ---- CrewVillage: the hub ----------------------------------------------------------------
      private static const GJ_CW_BUILDINGS:Object = {
         "KushiDangoBtn":"kushi_dango",
         "teahouseBtn":"tea_house",
         "bathhouseBtn":"bath_house",
         "trainingBtn":"training_centre"
      };

      private static function gjCwVillageReady(param1:MovieClip) : void
      {
         var _loc2_:String = null;
         var _loc3_:* = null;
         for each(_loc2_ in ["detailMC","popupdefendside","buildingUpgradeMc","stamin_panel"])
         {
            gjCwGo(gjNsChild(param1,_loc2_),"idle");
         }
         for(_loc2_ in GJ_CW_BUILDINGS)
         {
            _loc3_ = gjNsChild(param1,_loc2_);
            if(_loc3_ is MovieClip)
            {
               MovieClip(_loc3_).gotoAndStop("level_" + int(gjCwData.crew[GJ_CW_BUILDINGS[_loc2_]]));
               gjNsTip(_loc3_,gjCwData.data.buildings[GJ_CW_BUILDINGS[_loc2_]].name + " [Level " + int(gjCwData.crew[GJ_CW_BUILDINGS[_loc2_]]) + "]");
               if(gjCwOfficer())
               {
                  MovieClip(_loc3_).buttonMode = true;
                  _loc3_.addEventListener(MouseEvent.CLICK,gjCwBuildingOpen);
               }
            }
         }
         gjNsButton(gjNsChild(param1,"return_btn"),gjCwClose);
         gjNsButton(gjNsChild(param1,"btn_CrewWarLeaderboard"),gjCwStandings);
         gjNsButton(gjNsChild(param1,"CrewBattleBtn"),function(... rest):void
         {
            gjCwOpen("CrewBattle",gjCwBattleReady);
         });
         gjNsButton(gjNsChild(gjNsChild(param1,"clanStatusMc"),"Btn_Mail"),function(... rest):void
         {
            gjCwRewards(gjNsChild(gjCwMc,"detailMC"));
         });
         gjNsButton(gjNsChild(gjNsChild(param1,"clanStatusMc"),"btn_buystamina"),gjCwStaminaOpen);
         gjNsButton(gjNsChild(param1,"crewShop"),gjCwShopOpen);
         gjNsButton(gjNsChild(param1,"clanHallBtn"),function(... rest):void
         {
            gjCwOpen("CrewHall",gjCwHallReady);
         });
         gjNsButton(gjNsChild(param1,"miniGameBtn"),function(... rest):void
         {
            gjCwMiniGamePopup(gjNsChild(gjCwMc,"popupdefendside"),"panelMC");
         });
         gjCwStatus(gjNsChild(param1,"clanStatusMc"));
         gjCwMiniGameCount();
         gjCwStartTimer();
         if(gjCwData.crew.announcement)
         {
            gjNsTip(gjNsChild(param1,"clanHallBtn"),"Crew Hall\n" + gjCwData.crew.announcement);
         }
      }

      private static function gjCwMiniGameCount() : void
      {
         gjCwView("minigame",function(param1:Object):void
         {
            if(gjCwMc != null)
            {
               gjCwT(gjNsChild(gjCwMc,"miniGameBtn"),"txt","Mini Game: x" + int(param1.energy));
            }
         });
      }

      // a building's upgrade box (master and elder): levels 1 and 2 for crew gold, level 3 for crew tokens
      private static function gjCwBuildingOpen(param1:MouseEvent) : void
      {
         var btn:String = String(param1.currentTarget.name);
         var key:String = String(GJ_CW_BUILDINGS[btn]);
         var box:* = gjNsChild(gjCwMc,"buildingUpgradeMc");
         gjCwGo(box,btn,function():void
         {
            var _loc2_:* = gjNsChild(box,"panelMc");
            var _loc3_:Object = gjCwData.data.buildings[key];
            var _loc4_:int = int(gjCwData.crew[key]);
            var _loc5_:Boolean = _loc4_ >= 3;
            var _loc6_:Boolean = _loc4_ + 1 >= 3;
            gjCwT(_loc2_,"lbl_name",_loc3_.name);
            gjCwT(_loc2_,"curLevelTxt","Current Level " + _loc4_);
            gjCwT(_loc2_,"nextLevelTxt",_loc5_ ? "Highest Level" : "Next Level " + (_loc4_ + 1));
            gjCwT(_loc2_,"curFunctionTxt","+" + _loc3_.amount[_loc4_] + " " + _loc3_.description);
            gjCwT(_loc2_,"nextFunctionTxt",_loc5_ ? "-" : "+" + _loc3_.amount[_loc4_ + 1] + " " + _loc3_.description);
            if(gjNsChild(_loc2_,"curBuildingMc") is MovieClip)
            {
               MovieClip(gjNsChild(_loc2_,"curBuildingMc")).gotoAndStop("level_" + _loc4_);
            }
            if(gjNsChild(_loc2_,"nextBuildingMc") is MovieClip)
            {
               MovieClip(gjNsChild(_loc2_,"nextBuildingMc")).gotoAndStop("level_" + Math.min(3,_loc4_ + 1));
            }
            for each(var t:String in ["upgradeCostTxt_Token","upgradeCost_Token","upgradeTxt_Token","icon_Token"])
            {
               gjNsSetVisible(gjNsChild(_loc2_,t),!_loc5_ && _loc6_);
            }
            for each(var g:String in ["upgradeCostTxt_Gold","upgradeCost_Gold","upgradeTxt_Gold","icon_Gold"])
            {
               gjNsSetVisible(gjNsChild(_loc2_,g),!_loc5_ && !_loc6_);
            }
            gjCwT(_loc2_,"upgradeCostTxt_Gold","Upgrade Cost");
            gjCwT(_loc2_,"upgradeCostTxt_Token","Upgrade Cost");
            gjCwT(_loc2_,"upgradeCost_Gold",_loc5_ ? "" : gjCwNum(_loc3_.price[_loc4_ + 1]));
            gjCwT(_loc2_,"upgradeCost_Token",_loc5_ ? "" : gjCwNum(_loc3_.price[_loc4_ + 1]));
            gjCwT(_loc2_,"upgradeTxt_Gold","Crew Gold");
            gjCwT(_loc2_,"upgradeTxt_Token","Crew Token");
            gjNsSetVisible(gjNsChild(_loc2_,"upgradeBtn"),!_loc5_);
            gjNsButton(gjNsChild(_loc2_,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc2_,"upgradeBtn"),function(... rest):void
            {
               gjCwAct("upgrade","crew_" + key,function(param7:Object):void
               {
                  gjNsInfo(String(param7.message));
                  gjCwOpen("CrewVillage",gjCwVillageReady);
               });
            });
         });
      }

      // the mini game's box (village: popupdefendside.panelMC, battle: popupMiniGame.panel)
      private static function gjCwMiniGamePopup(param1:*, param2:String) : void
      {
         var box:* = param1;
         var inner:String = param2;
         gjCwGo(box,"show",function():void
         {
            var _loc3_:* = gjNsChild(box,inner);
            var _loc4_:Array = gjCwData.data.minigame_rewards;
            gjNsItemIcon(gjNsChild(_loc3_,"IconMc_0"),{"code":_loc4_[0],"n":1});
            gjNsItemIcon(gjNsChild(_loc3_,"IconMc_1"),{"code":_loc4_[1],"n":1});
            gjCwItemTip(gjNsChild(_loc3_,"IconMc_0"),_loc4_[0]);
            gjCwItemTip(gjNsChild(_loc3_,"IconMc_1"),_loc4_[1]);
            gjNsButton(gjNsChild(_loc3_,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc3_,"claimBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
               gjCwMiniGameOpen();
            });
         });
      }

      // ---- CrewHall: profile, announcement, members, history -----------------------------------
      private static var gjCwHallTab:String = "profile";

      private static function gjCwHallReady(param1:MovieClip) : void
      {
         gjCwHallShow("profile");
      }

      private static function gjCwHallShow(param1:String) : void
      {
         gjCwHallTab = param1;
         gjCwSel = -1;
         gjCwGo(gjCwMc,param1 == "member" ? "member_list" : param1,function():void
         {
            var _loc2_:* = gjNsChild(gjCwMc,"panelMc");
            var _loc3_:Object = {
               "profileBtn":"profile",
               "announcementBtn":"announcement",
               "memberListBtn":"member",
               "logBtn":"history"
            };
            for(var b:String in _loc3_)
            {
               if(gjNsChild(_loc2_,b) is MovieClip)
               {
                  MovieClip(gjNsChild(_loc2_,b)).gotoAndStop(_loc3_[b] == gjCwHallTab ? "select" : "unselect");
                  gjCwHallTabButton(gjNsChild(_loc2_,b),String(_loc3_[b]));
               }
            }
            // every tab's popups start closed (the art's timelines would play them through otherwise)
            for each(var pop:String in ["donateMc","addMemberMc","managementMc","recruitMc","rewardMc","donateTokenMc","quitMC","detailMC","detailMC2"])
            {
               gjCwGo(gjNsChild(_loc2_,pop),"idle");
            }
            gjNsButton(gjNsChild(_loc2_,"closeBtn"),gjCwBack);
            switch(gjCwHallTab)
            {
               case "profile":
                  gjCwHallProfile(_loc2_);
                  break;
               case "announcement":
                  gjCwHallAnnouncement(_loc2_);
                  break;
               case "member":
                  gjCwView("members",function(param4:Object):void
                  {
                     gjCwList = param4.members is Array ? param4.members : [];
                     gjCwPage = 1;
                     gjCwHallMembers();
                  });
                  break;
               default:
                  gjCwView("history",function(param4:Object):void
                  {
                     var _loc5_:* = gjNsChild(gjNsChild(gjCwMc,"panelMc"),"historyTxt");
                     if(_loc5_ != null)
                     {
                        _loc5_.htmlText = String(param4.histories || "No news yet.");
                     }
                     gjNsButton(gjNsChild(gjNsChild(gjCwMc,"panelMc"),"btn_next"),function(... rest):void
                     {
                        _loc5_.scrollV += 10;
                     });
                     gjNsButton(gjNsChild(gjNsChild(gjCwMc,"panelMc"),"btn_prev"),function(... rest):void
                     {
                        _loc5_.scrollV -= 10;
                     });
                  });
            }
         });
      }

      private static function gjCwHallTabButton(param1:*, param2:String) : void
      {
         var tab:String = param2;
         MovieClip(param1).buttonMode = true;
         MovieClip(param1).mouseChildren = false;
         if(gjNsClicks[param1] != null)
         {
            param1.removeEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
         }
         gjNsClicks[param1] = function(... rest):void
         {
            gjCwHallShow(tab);
         };
         param1.addEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
      }

      private static function gjCwHallProfile(param1:*) : void
      {
         var p:* = param1;
         var c:Object = gjCwData.crew;
         var _loc2_:String = null;
         var _loc3_:Object = gjCwData.data.buildings;
         for each(_loc2_ in ["donateMc","addMemberMc","managementMc","recruitMc","rewardMc","donateTokenMc","quitMC","detailMC","detailMC2"])
         {
            gjCwGo(gjNsChild(p,_loc2_),"idle");
         }
         gjCwT(p,"nameTxt",c.name);
         gjCwT(p,"idTxt",c.id);
         gjCwT(p,"masterNameTxt","[" + c.master_id + "] " + c.master_name);
         gjCwT(p,"elderNameTxt",int(c.elder_id) == 0 ? "-" : "[" + c.elder_id + "] " + c.elder_name);
         gjCwT(p,"memberTxt",c.members + "/" + c.max_members);
         gjCwT(p,"goldTxt",gjCwNum(c.golds));
         gjCwT(p,"tokenTxt",gjCwNum(c.tokens));
         for each(var pair:Array in [["teahouse","tea_house"],["KushiDango","kushi_dango"],["bathhouse","bath_house"],["training","training_centre"]])
         {
            if(gjNsChild(p,pair[0] + "Mc") is MovieClip)
            {
               MovieClip(gjNsChild(p,pair[0] + "Mc")).gotoAndStop("level_" + int(c[pair[1]]));
            }
            gjCwT(p,pair[0] + "Lv","[Level " + int(c[pair[1]]) + "]");
            gjCwT(p,pair[0] + "Des","+" + _loc3_[pair[1]].amount[int(c[pair[1]])] + " " + _loc3_[pair[1]].description);
         }
         gjNsSetVisible(gjNsChild(p,"dismissBtn"),gjCwOfficer());
         gjNsSetVisible(gjNsChild(p,"managementBtn"),gjCwOfficer());
         gjNsSetVisible(gjNsChild(p,"inviteBtn"),gjCwOfficer());
         gjNsSetVisible(gjNsChild(p,"quitBtn"),!gjCwOfficer());
         // Ninja Sage's "?" shows its damage bonus table, which its data leaves empty: here, the war's rules
         gjNsButton(gjNsChild(p,"faqBtn"),function(... rest):void
         {
            gjNsInfo("Crew War, season " + gjCwData.season + ":\n- Preparation: build your crew, upgrade the buildings, play the mini game.\n- Phase 1: fight the castles\' foes. Each castle goes to the crew with the most damage on it.\n- Phase 2: attack other crews\' castles or defend your own.\n- Season end: the token pool and merit go to the best crews, and each castle\'s owner gets its reward.");
         });
         gjNsButton(gjNsChild(p,"rewardBtn"),function(... rest):void
         {
            gjCwRewards(gjNsChild(p,"detailMC"));
         });
         gjNsButton(gjNsChild(p,"inviteBtn"),function(... rest):void
         {
            gjCwHallInvite(p);
         });
         gjNsButton(gjNsChild(p,"managementBtn"),function(... rest):void
         {
            gjCwHallManage(p);
         });
         gjNsButton(gjNsChild(p,"donateGoldBtn"),function(... rest):void
         {
            gjCwHallDonate(p,"gold");
         });
         gjNsButton(gjNsChild(p,"donateTokenBtn"),function(... rest):void
         {
            gjCwHallDonate(p,"token");
         });
         gjNsButton(gjNsChild(p,"quitBtn"),function(... rest):void
         {
            gjCwHallQuit(p);
         });
         gjNsButton(gjNsChild(p,"dismissBtn"),function(... rest):void
         {
            gjCwHallQuit(p);
         });
      }

      private static function gjCwHallDonate(param1:*, param2:String) : void
      {
         var box:* = gjNsChild(param1,param2 == "gold" ? "donateMc" : "donateTokenMc");
         var what:String = param2;
         gjCwGo(box,"show",function():void
         {
            var _loc3_:* = gjNsChild(box,"panelMc");
            var _loc4_:TextField = gjCwInput(gjNsChild(_loc3_,"donateGoldTxt"),true,what == "gold" ? 9 : 6);
            if(_loc4_ != null)
            {
               _loc4_.text = "";
            }
            gjCwT(_loc3_,"clanGoldTxt",gjCwNum(what == "gold" ? gjCwData.crew.golds : gjCwData.crew.tokens));
            gjCwT(_loc3_,"goldTxt",gjCwNum(what == "gold" ? gjCwData.gold : gjCwData.tokens));
            gjNsButton(gjNsChild(_loc3_,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc3_,"donateBtn"),function(... rest):void
            {
               var _loc5_:int = _loc4_ != null ? int(_loc4_.text) : 0;
               if(_loc5_ < 1)
               {
                  gjNsInfo("Amount need to be more than 0");
                  return;
               }
               gjCwAct(what == "gold" ? "donategold" : "donatetoken",String(_loc5_),function(param6:Object):void
               {
                  gjNsInfo("Thank you! You donated " + gjCwNum(_loc5_) + (what == "gold" ? " gold." : " tokens."));
                  MovieClip(box).gotoAndStop("idle");
                  gjCwRefresh(function():void
                  {
                     gjCwHallShow("profile");
                  });
               });
            });
         });
      }

      private static function gjCwHallInvite(param1:*) : void
      {
         var p:* = param1;
         var box:* = gjNsChild(p,"recruitMc");
         gjCwGo(box,"show",function():void
         {
            var _loc2_:* = gjNsChild(box,"panelMc");
            var _loc3_:TextField = gjCwInput(gjNsChild(_loc2_,"charIdTxt"),true,10);
            gjNsButton(gjNsChild(_loc2_,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc2_,"inviteBtn"),function(... rest):void
            {
               if(_loc3_ == null || _loc3_.text == "")
               {
                  gjNsInfo("Char ID can't be empty!");
                  return;
               }
               gjCwAct("invite",String(int(_loc3_.text)));
            });
            gjNsButton(gjNsChild(_loc2_,"btn_requestlist"),function(... rest):void
            {
               gjCwView("requests",function(param4:Object):void
               {
                  gjCwList = param4.requests is Array ? param4.requests : [];
                  gjCwPage = 1;
                  gjCwSel = -1;
                  gjCwGo(box,"accept_request_list",function():void
                  {
                     gjCwHallRequests(p);
                  });
               });
            });
         });
      }

      // join requests (8 a page): accept, reject, reject all
      private static function gjCwHallRequests(param1:*) : void
      {
         var p:* = param1;
         var box:* = gjNsChild(p,"recruitMc");
         var _loc2_:* = gjNsChild(box,"panelMc");
         var _loc3_:int = Math.max(1,Math.ceil(gjCwList.length / 8));
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         gjCwPage = Math.max(1,Math.min(_loc3_,gjCwPage));
         gjCwT(_loc2_,"pageTxt",gjCwPage + "/" + _loc3_);
         for(_loc4_ = 0; _loc4_ < 8; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"request_" + _loc4_);
            _loc6_ = (gjCwPage - 1) * 8 + _loc4_ < gjCwList.length ? gjCwList[(gjCwPage - 1) * 8 + _loc4_] : null;
            gjNsSetVisible(_loc5_,_loc6_ != null);
            if(_loc5_ == null || _loc6_ == null)
            {
               continue;
            }
            gjCwT(_loc5_,"idTxt",_loc6_.char_id);
            gjCwT(_loc5_,"NameTxt",_loc6_.name);
            gjCwT(_loc5_,"lvTxt",_loc6_.level);
            gjCwPick(_loc5_,int(_loc6_.char_id),function():void
            {
               gjCwHallRequests(p);
            });
         }
         gjNsButton(gjNsChild(_loc2_,"closeBtn"),function(... rest):void
         {
            gjCwHallInvite(p);
         });
         gjNsButton(gjNsChild(_loc2_,"prevPageBtn"),function(... rest):void
         {
            --gjCwPage;
            gjCwHallRequests(p);
         });
         gjNsButton(gjNsChild(_loc2_,"nextPageBtn"),function(... rest):void
         {
            ++gjCwPage;
            gjCwHallRequests(p);
         });
         var after:Function = function(param7:Object):void
         {
            gjNsInfo(String(param7.message));
            gjCwRefresh(function():void
            {
               gjCwView("requests",function(param8:Object):void
               {
                  gjCwList = param8.requests is Array ? param8.requests : [];
                  gjCwSel = -1;
                  gjCwHallRequests(p);
               });
            });
         };
         gjNsButton(gjNsChild(_loc2_,"btn_accept"),function(... rest):void
         {
            if(gjCwSel < 0)
            {
               gjNsInfo("Please select a member");
               return;
            }
            gjCwAct("accept",String(gjCwSel),after);
         });
         gjNsButton(gjNsChild(_loc2_,"btn_reject"),function(... rest):void
         {
            if(gjCwSel < 0)
            {
               gjNsInfo("Please select a member");
               return;
            }
            gjCwAct("reject",String(gjCwSel),after);
         });
         gjNsButton(gjNsChild(_loc2_,"btn_rejectall"),function(... rest):void
         {
            gjCwAct("rejectall","",after);
         });
      }

      // a list row that selects (frames idle / selected)
      private static function gjCwPick(param1:*, param2:int, param3:Function) : void
      {
         var id:int = param2;
         var redraw:Function = param3;
         if(!(param1 is MovieClip))
         {
            return;
         }
         MovieClip(param1).gotoAndStop(id == gjCwSel ? "selected" : "idle");
         MovieClip(param1).buttonMode = true;
         MovieClip(param1).mouseChildren = false;
         if(gjNsClicks[param1] != null)
         {
            param1.removeEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
         }
         gjNsClicks[param1] = function(... rest):void
         {
            gjCwSel = gjCwSel == id ? -1 : id;
            redraw();
         };
         param1.addEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
      }

      private static function gjCwHallManage(param1:*) : void
      {
         var p:* = param1;
         var box:* = gjNsChild(p,"managementMc");
         gjCwGo(box,"show",function():void
         {
            var _loc2_:* = gjNsChild(box,"panelMc");
            var _loc3_:* = gjNsChild(_loc2_,"crewRenameMC");
            gjNsSetVisible(_loc3_,false);
            gjNsSetVisible(gjNsChild(_loc2_,"btn_renameCrew"),gjCwMaster());
            gjNsButton(gjNsChild(_loc2_,"btn_close"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc2_,"btn_renameCrew"),function(... rest):void
            {
               var _loc4_:TextField = gjCwInput(gjNsChild(_loc3_,"nameTxt"),false,16);
               _loc3_.visible = true;
               if(_loc4_ != null)
               {
                  _loc4_.text = "";
               }
               gjCwT(_loc3_,"warningTxt","Attention:\n- Renaming costs " + gjCwData.prices.rename + " crew tokens\n- 30 days between renames\n- Closed the last 7 days of a season");
               gjNsButton(gjNsChild(_loc3_,"btn_close"),function(... rest):void
               {
                  _loc3_.visible = false;
               });
               gjNsButton(gjNsChild(_loc3_,"btn_confirm"),function(... rest):void
               {
                  var _loc5_:String = _loc4_ != null ? String(_loc4_.text).replace(/^\s+|\s+$/g,"") : "";
                  gjCwAsk("Rename your crew to " + _loc5_ + "?",function():void
                  {
                     gjCwSay("rename",_loc5_,function(param6:Object):void
                     {
                        gjNsInfo(String(param6.message));
                        gjCwRefresh(function():void
                        {
                           gjCwHallShow("profile");
                        });
                     });
                  });
               });
            });
            gjNsButton(gjNsChild(_loc2_,"btn_increaseMember"),function(... rest):void
            {
               gjCwHallSlots(p);
            });
         });
      }

      private static function gjCwHallSlots(param1:*) : void
      {
         var p:* = param1;
         var box:* = gjNsChild(p,"addMemberMc");
         gjCwGo(box,"show",function():void
         {
            var _loc2_:* = gjNsChild(box,"panelMc");
            var _loc3_:Object = gjCwData.prices;
            var _loc4_:int = Math.min(int(_loc3_.members_top),int(gjCwData.crew.max_members) + int(_loc3_.members_step));
            gjCwT(_loc2_,"txt_MemberSlotUpgrade",_loc4_);
            gjCwT(_loc2_,"txt_TokenRequired",_loc4_ * int(_loc3_.members_token));
            gjCwT(_loc2_,"txt_YourToken",gjCwNum(gjCwData.crew.tokens));
            gjNsButton(gjNsChild(_loc2_,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(_loc2_,"getMoreBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
               gjCwHallDonate(p,"token");
            });
            gjNsButton(gjNsChild(_loc2_,"btn_BuyMemberSlot"),function(... rest):void
            {
               gjCwAct("slots","",function(param5:Object):void
               {
                  gjNsInfo(String(param5.message));
                  MovieClip(box).gotoAndStop("idle");
                  gjCwRefresh(function():void
                  {
                     gjCwHallShow("profile");
                  });
               });
            });
         });
      }

      // "Type QUIT" (members) or "Type DISBAND" (the master) to leave
      private static function gjCwHallQuit(param1:*) : void
      {
         var box:* = gjNsChild(param1,"quitMC");
         gjCwGo(box,"show",function():void
         {
            var _loc2_:String = gjCwMaster() ? "DISBAND" : "QUIT";
            var _loc3_:TextField = null;
            var _loc4_:int = 0;
            var _loc5_:* = null;
            gjCwT(box,"titleTxt","Type " + _loc2_ + " to Confirm");
            gjCwT(box,"warningTxt","Attention:\n- Must type in upper case\n" + (gjCwMaster() ? "- Disbanding sends every member away\n" : "") + "- You can join a crew again after 24 hours");
            // the art's input box: the editable text field that is not the title or the warning
            for(_loc4_ = 0; _loc4_ < DisplayObjectContainer(box).numChildren; _loc4_++)
            {
               _loc5_ = DisplayObjectContainer(box).getChildAt(_loc4_);
               if(_loc5_ is TextField && String(_loc5_.name) != "titleTxt" && String(_loc5_.name) != "warningTxt")
               {
                  _loc3_ = gjCwInput(_loc5_,false,10);
                  _loc3_.text = "";
               }
            }
            gjNsButton(gjNsChild(box,"btn_close"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(box,"btn_confirm"),function(... rest):void
            {
               if(_loc3_ != null && _loc3_.text != _loc2_)
               {
                  gjNsInfo("Wrong confirmation text");
                  return;
               }
               gjCwAsk(gjCwMaster() ? "Are you sure that you want to disband this crew?" : "Are you sure that you want to quit from your crew?",function():void
               {
                  gjCwAct("quit","",function(param6:Object):void
                  {
                     gjNsInfo(String(param6.message));
                     gjCwClose();
                  });
               });
            });
         });
      }

      private static function gjCwHallAnnouncement(param1:*) : void
      {
         var p:* = param1;
         var _loc2_:TextField = gjNsChild(p,"announcementTxt") as TextField;
         gjNsSetVisible(gjNsChild(p,"saveBtn"),gjCwOfficer());
         if(_loc2_ != null)
         {
            _loc2_.text = String(gjCwData.crew.announcement || "");
            _loc2_.selectable = true;
            _loc2_.type = TextFieldType.DYNAMIC;
            if(gjCwOfficer())
            {
               gjCwInput(_loc2_,false,300);
            }
         }
         gjNsButton(gjNsChild(p,"saveBtn"),function(... rest):void
         {
            gjCwSay("announce",_loc2_ != null ? _loc2_.text : "",function(param3:Object):void
            {
               gjNsInfo("Announcement has been updated!");
               gjCwRefresh();
            });
         });
      }

      // members (12 a page): kick (master, elder), make master / elder (master)
      private static function gjCwHallMembers() : void
      {
         var p:* = gjNsChild(gjCwMc,"panelMc");
         var _loc1_:int = Math.max(1,Math.ceil(gjCwList.length / 12));
         var _loc2_:int = 0;
         var _loc3_:* = null;
         var _loc4_:Object = null;
         gjCwPage = Math.max(1,Math.min(_loc1_,gjCwPage));
         gjCwT(p,"totalMemberTxt",gjCwList.length + "/" + gjCwData.crew.max_members);
         gjCwT(p,"pageTxt",gjCwPage + "/" + _loc1_);
         for(_loc2_ = 0; _loc2_ < 12; _loc2_++)
         {
            _loc3_ = gjNsChild(p,"member_" + _loc2_);
            _loc4_ = (gjCwPage - 1) * 12 + _loc2_ < gjCwList.length ? gjCwList[(gjCwPage - 1) * 12 + _loc2_] : null;
            gjNsSetVisible(_loc3_,_loc4_ != null);
            if(_loc3_ == null || _loc4_ == null)
            {
               continue;
            }
            gjCwPick(_loc3_,int(_loc4_.char_id),gjCwHallMembers);
            gjCwT(_loc3_,"nameTxt",_loc4_.name);
            if(gjNsChild(_loc3_,"role") is MovieClip)
            {
               MovieClip(gjNsChild(_loc3_,"role")).gotoAndStop(int(_loc4_.role));
            }
            gjCwT(_loc3_,"staminaTxt",_loc4_.stamina);
            gjCwT(_loc3_,"damageTxt",gjCwNum(_loc4_.damage));
            gjCwT(_loc3_,"killedTxt",_loc4_.boss_kill);
            gjCwT(_loc3_,"donationGoldTxt",gjCwNum(_loc4_.gold_donated));
            gjCwT(_loc3_,"donationTokenTxt",gjCwNum(_loc4_.token_donated));
         }
         gjNsSetVisible(gjNsChild(p,"removeBtn"),gjCwOfficer());
         gjNsSetVisible(gjNsChild(p,"promoteBtn"),gjCwMaster());
         gjNsSetVisible(gjNsChild(p,"promoteElderBtn"),gjCwMaster());
         gjNsButton(gjNsChild(p,"prevPageBtn"),function(... rest):void
         {
            --gjCwPage;
            gjCwHallMembers();
         });
         gjNsButton(gjNsChild(p,"nextPageBtn"),function(... rest):void
         {
            ++gjCwPage;
            gjCwHallMembers();
         });
         gjNsButton(gjNsChild(p,"removeBtn"),function(... rest):void
         {
            gjCwHallMemberAction("kick","Are you sure that you want to kick this member from your crew?");
         });
         gjNsButton(gjNsChild(p,"promoteBtn"),function(... rest):void
         {
            gjCwHallMemberAction("master","Are you sure that you want to make this member the Crew Master?");
         });
         gjNsButton(gjNsChild(p,"promoteElderBtn"),function(... rest):void
         {
            gjCwHallMemberAction("elder","Are you sure that you want to make this member the Crew Elder?");
         });
      }

      private static function gjCwHallMemberAction(param1:String, param2:String) : void
      {
         var action:String = param1;
         if(gjCwSel < 1)
         {
            gjNsInfo("Please select a member first.");
            return;
         }
         gjCwAsk(param2,function():void
         {
            gjCwAct(action,String(gjCwSel),function(param3:Object):void
            {
               gjNsInfo(String(param3.message));
               gjCwRefresh(function():void
               {
                  gjCwHallShow("member");
               });
            });
         });
      }

      // ---- CrewBattle: the seven castles. Phase 1: a castle's mysterious foe in a turn-limited damage
      // battle with up to two crew members along; Phase 2: attacks on other crews' castles (resolved on
      // the server, with Ninja Sage's attack animation), the own castles' defenders, wall recovery and the
      // attacker / defender role ----
      private static var gjCwCastles:Array = [];

      private static var gjCwCastle:int = -1;

      private static var gjCwNotice:String = "";

      private static var gjCwNoticeShut:String = "";

      private static var gjCwRecruits:Array = [];

      private static var gjCwSkip:Boolean = false;

      // the ninja's own party while crew members fight along, and the way back to the battle screen
      private static var gjCwParty:Object = null;

      private static var gjCwAfterFight:Boolean = false;

      private static const GJ_CW_GREY:Array = [0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0,0,0,1,0];

      private static function gjCwPhase() : int
      {
         return gjCwData != null ? int(gjCwData.phase) : 0;
      }

      // Ninja Sage's art for its whole 1920 x 1080 stage, fitted to ours
      private static function gjCwFit(param1:DisplayObject) : void
      {
         var _loc2_:Number = Math.min(950 / 1920,(GJ_STAGE_H - 10) / 1080);
         param1.scaleX = _loc2_;
         param1.scaleY = _loc2_;
         param1.x = (960 - 1920 * _loc2_) / 2;
         param1.y = (GJ_STAGE_H - 1080 * _loc2_) / 2;
      }

      private static function gjCwBattleReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         for each(var n:String in ["popupMiniGame","popuploading","popupResult","lastpopupRewardHome","popupattackside","stamin_panel","popupRewardHome","popupattacksideph2","popupdefendside"])
         {
            gjCwGo(gjNsChild(param1,n),"idle");
         }
         for(_loc2_ = 0; _loc2_ < 7; _loc2_++)
         {
            gjCwGo(gjNsChild(param1,"clan_btn_" + _loc2_),1);
         }
         // the attack animation: the screen hides, the attack goes out near its end, then it closes
         if(gjNsChild(param1,"popuploading") is MovieClip)
         {
            MovieClip(gjNsChild(param1,"popuploading")).addFrameScript(8,gjCwAnimHide,92,gjCwAttackSend,102,gjCwAnimDone);
         }
         gjNsSetVisible(gjNsChild(param1,"popupNotification"),false);
         gjNsButton(gjNsChild(param1,"backBtn"),gjCwBack);
         gjNsButton(gjNsChild(param1,"rewardListHomeBtn"),gjCwRewardHome);
         gjNsButton(gjNsChild(param1,"btn_buystamina"),gjCwStaminaOpen);
         gjNsButton(gjNsChild(param1,"lastseasonrewardBtn"),gjCwLastSeason);
         gjNsButton(gjNsChild(param1,"miniGameBtn"),function(... rest):void
         {
            gjCwMiniGamePopup(gjNsChild(gjCwMc,"popupMiniGame"),"panel");
         });
         gjCwRoleIcon();
         gjCwStatus(gjNsChild(param1,"clanStatusMc"));
         gjCwMiniGameCount();
         gjCwStartTimer();
         gjCwView("castles",gjCwCastlesIn);
         // back from a Phase 1 battle: what it did
         gjCwView("last",function(param3:Object):void
         {
            if(param3.last != null && gjCwMc != null && gjCwScreen == "CrewBattle")
            {
               gjCwFightResult(param3.last);
            }
         });
      }

      // every 10 seconds (gjCwStartTimer): the castles' owners and bars
      private static function gjCwBattleRefresh() : void
      {
         gjCwRoleIcon();
         gjCwView("castles",gjCwCastlesIn);
      }

      private static function gjCwRoleIcon() : void
      {
         var _loc1_:* = gjNsChild(gjCwMc,"status");
         if(_loc1_ is MovieClip && gjCwData != null && gjCwData.char != null)
         {
            MovieClip(_loc1_).gotoAndStop(Math.max(1,Math.min(2,int(gjCwData.char.role))));
         }
      }

      private static function gjCwCastlesIn(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = null;
         var _loc4_:Object = null;
         if(gjCwMc == null || gjCwScreen != "CrewBattle")
         {
            return;
         }
         gjCwCastles = param1.castles is Array ? param1.castles : [];
         gjCwNotice = param1.a != null ? String(param1.a) : "";
         for(_loc2_ = 0; _loc2_ < 7; _loc2_++)
         {
            _loc4_ = gjCwCastleAt(_loc2_);
            gjCwT(gjCwMc,"name_" + _loc2_,_loc4_ != null ? _loc4_.name : gjCwData.data.castles[_loc2_]);
            _loc3_ = gjNsChild(gjCwMc,"clan_btn_" + _loc2_);
            gjCwCastleButton(_loc3_,_loc2_);
            gjCwT(_loc3_,"txt",_loc4_ != null ? _loc4_.owner_name : "");
         }
         gjCwNoticeShow();
         if(gjCwCastle >= 0 && gjCwPhase() == 2)
         {
            gjCwCastleInfo(gjNsChild(gjNsChild(gjCwMc,"popupattacksideph2"),"panel"));
            gjCwCastleInfo(gjNsChild(gjNsChild(gjCwMc,"popupdefendside"),"panel"));
         }
      }

      // the castle in a slot (a list of one castle keeps the others)
      private static function gjCwCastleAt(param1:int) : Object
      {
         for each(var c:Object in gjCwCastles)
         {
            if(int(c.slot) == param1)
            {
               return c;
            }
         }
         return null;
      }

      private static function gjCwCastleButton(param1:*, param2:int) : void
      {
         var slot:int = param2;
         gjNsButton(param1,function(... rest):void
         {
            gjCwCastleClick(slot);
         });
      }

      // the phase's notice (Ninja Sage's popupNotification); closed, it stays closed until it changes
      private static function gjCwNoticeShow() : void
      {
         var _loc1_:* = gjNsChild(gjCwMc,"popupNotification");
         var _loc2_:* = null;
         if(_loc1_ == null)
         {
            return;
         }
         _loc1_.visible = gjCwNotice != "" && gjCwNotice != gjCwNoticeShut;
         if(!_loc1_.visible)
         {
            return;
         }
         _loc1_.x = 1366;
         _loc2_ = gjNsChild(_loc1_,"txt");
         if(_loc2_ != null)
         {
            _loc2_.htmlText = gjCwNotice;
         }
         MovieClip(_loc1_).buttonMode = true;
         MovieClip(_loc1_).mouseChildren = false;
         if(!_loc1_.hasEventListener(MouseEvent.CLICK))
         {
            _loc1_.addEventListener(MouseEvent.CLICK,function(param3:MouseEvent):void
            {
               gjCwNoticeShut = gjCwNotice;
               param3.currentTarget.visible = false;
            });
         }
      }

      private static function gjCwCastleClick(param1:int) : void
      {
         var _loc2_:Object = gjCwCastleAt(param1);
         gjCwCastle = param1;
         switch(gjCwPhase())
         {
            case 1:
               gjCwPhaseOne();
               break;
            case 2:
               if(_loc2_ != null && gjCwData.crew != null && int(_loc2_.owner_id) == int(gjCwData.crew.id))
               {
                  gjCwView("defenders" + _loc2_.id,gjCwDefendOpen);
               }
               else
               {
                  gjCwPhaseTwo();
               }
               break;
            default:
               gjNsInfo(gjCwNotice != "" ? gjCwNotice : "The castles open in Phase 1.");
         }
      }

      private static function gjCwBattlePopClose(... rest) : void
      {
         gjCwGo(gjNsChild(gjCwMc,"popupattackside"),"idle");
         gjCwGo(gjNsChild(gjCwMc,"popupattacksideph2"),"idle");
      }

      // ---- Phase 1 ----
      private static function gjCwPhaseOne() : void
      {
         var box:* = gjNsChild(gjCwMc,"popupattackside");
         gjCwGo(box,"show",function():void
         {
            var p:* = gjNsChild(box,"panel");
            var c:Object = gjCwCastleAt(gjCwCastle);
            gjCwGo(gjNsChild(p,"popupReward"),"idle");
            gjCwGo(gjNsChild(p,"rankList"),"idle");
            gjCwGo(gjNsChild(p,"bossDetail"),"idle");
            gjCwT(gjNsChild(p,"clanStatusMc"),"nameTxt",c != null ? c.name : "Castle");
            gjNsButton(gjNsChild(p,"closeBtn"),gjCwBattlePopClose);
            gjNsButton(gjNsChild(p,"fightBtn"),function(... rest):void
            {
               gjCwBossDetail(p);
            });
            gjNsButton(gjNsChild(p,"rewardListBtn"),function(... rest):void
            {
               gjCwCastleReward(p);
            });
            gjNsButton(gjNsChild(p,"Btn_Rank"),function(... rest):void
            {
               gjCwRanks(p);
            });
         });
      }

      private static function gjCwBossDetail(param1:*) : void
      {
         var box:* = gjNsChild(param1,"bossDetail");
         gjCwGo(box,"show",function():void
         {
            var d:* = gjNsChild(box,"panel");
            var m:* = gjNsChild(d,"detailMc");
            var lv:int = int(Main.getMainChar().getLevel());
            var bl:Array = gjCwData.data.boss_levels is Array ? gjCwData.data.boss_levels : [0,5];
            gjCwGo(gjNsChild(d,"popupWarList"),"idle");
            gjNsButton(gjNsChild(d,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(d,"attackShowFdListBtn"),function(... rest):void
            {
               gjCwRecruitOpen(d);
            });
            gjCwT(m,"nameTxt","Mysterious Foe");
            gjCwT(gjNsChild(gjNsChild(m,"lvMc"),"lvLow"),"txt",lv + int(bl[0]));
            gjCwT(gjNsChild(gjNsChild(m,"lvMc"),"lvHigh"),"txt",lv + int(bl[1]));
            gjCwT(m,"decTxt","Different mysterious creatures will attack the castle that endangered the village.");
         });
      }

      // up to two of the crew's attackers fight along (10 a page)
      private static function gjCwRecruitOpen(param1:*) : void
      {
         var box:* = gjNsChild(param1,"popupWarList");
         gjCwRecruits = [];
         gjCwGo(box,"show",function():void
         {
            var w:* = gjNsChild(box,"panel");
            gjNsButton(gjNsChild(w,"backPageBtn"),function(... rest):void
            {
               gjCwRecruits = [];
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(w,"battleBtn"),gjCwFightStart);
            gjNsButton(gjNsChild(w,"prevPageBtn"),function(... rest):void
            {
               --gjCwPage;
               gjCwRecruitDraw(w);
            });
            gjNsButton(gjNsChild(w,"nextPageBtn"),function(... rest):void
            {
               ++gjCwPage;
               gjCwRecruitDraw(w);
            });
            gjCwList = [];
            gjCwPage = 1;
            gjCwRecruitDraw(w);
            gjCwView("attackers",function(param2:Object):void
            {
               gjCwList = param2.members is Array ? param2.members : [];
               gjCwPage = 1;
               gjCwRecruitDraw(w);
            });
         });
      }

      private static function gjCwRecruitDraw(param1:*) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjCwList.length / 10));
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         gjCwPage = Math.max(1,Math.min(_loc2_,gjCwPage));
         gjCwT(param1,"pageTxt",gjCwPage + "/" + _loc2_);
         gjCwT(param1,"txt_memberRecruited",gjCwRecruits.length + "/2");
         for(_loc3_ = 0; _loc3_ < 10; _loc3_++)
         {
            _loc4_ = gjNsChild(param1,"member_" + _loc3_);
            _loc5_ = (gjCwPage - 1) * 10 + _loc3_ < gjCwList.length ? gjCwList[(gjCwPage - 1) * 10 + _loc3_] : null;
            gjNsSetVisible(_loc4_,_loc5_ != null);
            if(_loc4_ == null || _loc5_ == null)
            {
               continue;
            }
            gjCwT(_loc4_,"nameTxt","[" + _loc5_.char_id + "] " + _loc5_.name);
            gjCwT(_loc4_,"levelTxt",_loc5_.level);
            gjCwT(_loc4_,"staminaTxt",_loc5_.stamina);
            gjCwRecruitRow(_loc4_,int(_loc5_.char_id),param1);
         }
      }

      private static function gjCwRecruitRow(param1:*, param2:int, param3:*) : void
      {
         var id:int = param2;
         var w:* = param3;
         if(!(param1 is MovieClip))
         {
            return;
         }
         MovieClip(param1).gotoAndStop(gjCwRecruits.indexOf(id) >= 0 ? "selected" : "idle");
         MovieClip(param1).buttonMode = true;
         MovieClip(param1).mouseChildren = false;
         if(gjNsClicks[param1] != null)
         {
            param1.removeEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
         }
         gjNsClicks[param1] = function(... rest):void
         {
            var _loc4_:int = gjCwRecruits.indexOf(id);
            if(_loc4_ >= 0)
            {
               gjCwRecruits.splice(_loc4_,1);
            }
            else
            {
               if(gjCwRecruits.length >= 2)
               {
                  gjNsInfo("You can only recruit up to 2 crew members.");
                  return;
               }
               gjCwRecruits.push(id);
            }
            gjCwRecruitDraw(w);
         };
         param1.addEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
      }

      private static function gjCwFightStart(... rest) : void
      {
         var _loc1_:Object = gjCwCastleAt(gjCwCastle);
         if(_loc1_ == null)
         {
            return;
         }
         if(int(gjCwData.char.stamina) < int(gjCwData.prices.stamina_cost))
         {
            gjNsInfo("Stamina is not enough.");
            gjCwStaminaOpen();
            return;
         }
         // the answer's battle goes to gjCwFight (gjCwDone)
         gjCwAct("fight",String(_loc1_.id));
      }

      // Phase 1: the battle the server started, the chosen crew members along (Main.recruitFriends, as
      // 3.3's clan war does); the ninja's own party waits until the map shows again (gjCwAfterBattle)
      private static function gjCwFight(param1:Object) : void
      {
         var battle:Object = param1;
         var ids:Array = gjCwRecruits.slice(0,2);
         var chars:Array = [];
         var next:Function = null;
         gjCwRecruits = [];
         gjCwStopTimer();
         gjCwMgClose();
         gjCwMc = null;
         gjCwScreen = "";
         gjNsScreenClose();
         next = function(... rest):void
         {
            if(ids.length > 0)
            {
               Main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),int(ids.shift()),true],function(param2:Object):void
               {
                  if(param2 != null && String(param2.status) == "1" && param2.result != null)
                  {
                     try
                     {
                        chars.push(Main.dataParser.parseRawCharacter(param2.result,true));
                     }
                     catch(err:Error)
                     {
                     }
                  }
                  next();
               });
               return;
            }
            if(gjCwParty == null)
            {
               gjCwParty = {
                  "members":Main.partyMembers,
                  "npc":Main.partyNpc
               };
            }
            gjCwAfterFight = true;
            Main.partyMembers = [];
            Main.partyNpc = [];
            if(chars.length > 0)
            {
               Main.recruitFriends(chars,function():void
               {
                  gjUiBattle(battle);
               });
            }
            else
            {
               gjUiBattle(battle);
            }
         };
         next();
      }

      // the ninja's own party back (3.3 empties the party after a boss battle anyway)
      private static function gjCwPartyBack() : void
      {
         if(gjCwParty != null)
         {
            Main.partyMembers = gjCwParty.members as Array;
            Main.partyNpc = gjCwParty.npc as Array;
            gjCwParty = null;
         }
      }

      // the map again after a crew battle (gjSideButtons): the party back, then the battle screen as
      // in Ninja Sage, with what the battle did
      public static function gjCwAfterBattle() : void
      {
         gjCwPartyBack();
         if(!gjCwAfterFight)
         {
            return;
         }
         gjCwAfterFight = false;
         gjCwView("ns",function(param1:Object):void
         {
            gjCwData = param1;
            if(param1.open == true && param1.crew != null)
            {
               gjCwOpen("CrewBattle",gjCwBattleReady);
            }
         });
      }

      private static function gjCwFightResult(param1:Object) : void
      {
         var last:Object = param1;
         var box:* = gjNsChild(gjCwMc,"popupResult");
         gjCwGo(box,"show",function():void
         {
            var p:* = gjNsChild(box,"panel");
            gjCwT(p,"lbl_battle_result","Battle Result");
            gjCwT(p,"lbl_win","Castle");
            gjCwT(p,"lbl_lose","Foe");
            // the box fits "Hiroshima", the header says Castle
            gjCwT(p,"winClanTxt",String(last.castle).replace(" Castle",""));
            gjCwT(p,"loseClanTxt",String(last.boss) + (last.kill == true ? " (defeated)" : ""));
            gjCwT(p,"loseTotalRepTxt","Attack Damage: " + gjCwNum(last.damage));
            gjCwT(p,"getMeritTxt","Merit Obtained: " + gjCwNum(last.merit));
            gjNsButton(gjNsChild(p,"okBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
         });
      }

      // a castle's crews by damage (9 a page): the castle goes to the most damage
      private static function gjCwRanks(param1:*) : void
      {
         var box:* = gjNsChild(param1,"rankList");
         var c:Object = gjCwCastleAt(gjCwCastle);
         gjCwGo(box,"show",function():void
         {
            var r:* = gjNsChild(box,"panel");
            gjCwT(r,"bossKill","Damage");
            // the header's yellow (ns-texts.py's rewrite of the field turned it pink)
            if(gjNsChild(r,"bossKill") is TextField)
            {
               TextField(gjNsChild(r,"bossKill")).textColor = 0xFFFF33;
            }
            gjNsButton(gjNsChild(r,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(r,"prevPageBtn"),function(... rest):void
            {
               --gjCwPage;
               gjCwRankDraw(r);
            });
            gjNsButton(gjNsChild(r,"nextPageBtn"),function(... rest):void
            {
               ++gjCwPage;
               gjCwRankDraw(r);
            });
            gjCwList = [];
            gjCwPage = 1;
            gjCwRankDraw(r);
            if(c != null)
            {
               gjCwView("ranks" + c.id,function(param2:Object):void
               {
                  gjCwList = param2.ranks is Array ? param2.ranks : [];
                  gjCwPage = 1;
                  gjCwRankDraw(r);
               });
            }
         });
      }

      private static function gjCwRankDraw(param1:*) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjCwList.length / 9));
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         gjCwPage = Math.max(1,Math.min(_loc2_,gjCwPage));
         gjCwT(param1,"pageTxt",gjCwPage + "/" + _loc2_);
         for(_loc3_ = 0; _loc3_ < 9; _loc3_++)
         {
            _loc4_ = gjNsChild(param1,"clan_" + _loc3_);
            _loc5_ = (gjCwPage - 1) * 9 + _loc3_ < gjCwList.length ? gjCwList[(gjCwPage - 1) * 9 + _loc3_] : null;
            gjNsSetVisible(_loc4_,_loc5_ != null);
            if(_loc4_ == null || _loc5_ == null)
            {
               continue;
            }
            if(_loc4_ is MovieClip)
            {
               MovieClip(_loc4_).gotoAndStop(gjCwData.crew != null && int(_loc5_.crew_id) == int(gjCwData.crew.id) ? "selected" : "idle");
            }
            gjCwT(_loc4_,"idTxt",_loc5_.crew_id);
            gjCwT(_loc4_,"nameTxt",_loc5_.name);
            gjCwT(_loc4_,"totalMemberTxt",_loc5_.members + "/" + _loc5_.max_members);
            gjCwT(_loc4_,"reputationTxt",gjCwNum(_loc5_.damage));
         }
      }

      // a castle's reward: Phase 1, the foe fighters' item; Phase 2, the castle's own item for its owner
      private static function gjCwCastleReward(param1:*) : void
      {
         var box:* = gjNsChild(param1,"popupReward");
         var c:Object = gjCwCastleAt(gjCwCastle);
         var code:String = gjCwPhase() == 1 ? String(gjCwData.data.rewards.phase_1[0]) : (c != null ? String(c.reward) : "");
         gjCwGo(box,"show",function():void
         {
            var r:* = gjNsChild(box,"panel");
            gjCwT(r,"rewardTxt",(c != null ? c.name : "Castle") + " Reward");
            if(code != "")
            {
               gjNsItemIcon(gjNsChild(r,"IconMc_0"),{
                  "code":code,
                  "n":1
               });
               gjCwItemTip(gjNsChild(r,"IconMc_0"),code);
            }
            gjNsButton(gjNsChild(r,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(r,"okBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
         });
      }

      // ---- Phase 2: attack ----
      private static function gjCwPhaseTwo() : void
      {
         var box:* = gjNsChild(gjCwMc,"popupattacksideph2");
         gjCwGo(box,"show",function():void
         {
            var p:* = gjNsChild(box,"panel");
            var c:Object = gjCwCastleAt(gjCwCastle);
            gjCwGo(gjNsChild(p,"popupReward"),"idle");
            gjCwGo(gjNsChild(p,"popupWarList"),"idle");
            gjCwCastleInfo(p);
            gjCwCastleReload();
            gjNsSetVisible(gjNsChild(p,"Btn_Rank"),false);
            gjCwT(gjNsChild(p,"clanStatusMc"),"castleNameTxt",c != null ? c.name : "");
            gjCwT(p,"skipTxt","Skip Animation");
            gjNsSetVisible(gjNsChild(gjNsChild(p,"skipMC"),"tick"),gjCwSkip);
            gjNsButton(gjNsChild(p,"skipMC"),function(... rest):void
            {
               gjCwSkip = !gjCwSkip;
               gjNsSetVisible(gjNsChild(gjNsChild(p,"skipMC"),"tick"),gjCwSkip);
            });
            gjNsButton(gjNsChild(p,"closeBtn"),gjCwBattlePopClose);
            gjNsButton(gjNsChild(p,"phase2fightBtn"),gjCwAttack);
            // defenders hold their own castles (Ninja Sage hides the attack for them)
            gjNsSetVisible(gjNsChild(p,"phase2fightBtn"),int(gjCwData.char.role) != 1);
            gjNsButton(gjNsChild(p,"refreshBtn"),gjCwCastleReload);
            gjNsButton(gjNsChild(p,"rewardListBtn"),function(... rest):void
            {
               gjCwCastleReward(p);
            });
         });
      }

      private static function gjCwCastleInfo(param1:*) : void
      {
         var _loc2_:Object = gjCwCastleAt(gjCwCastle);
         if(param1 == null || _loc2_ == null)
         {
            return;
         }
         gjCwT(gjNsChild(param1,"clanStatusMc"),"nameTxt",String(_loc2_.owner_name) != "" ? _loc2_.owner_name : "-");
         gjCwT(param1,"hpTxt",_loc2_.wall_hp + " %");
         gjCwT(param1,"hpTxt2",_loc2_.defender_hp + " %");
         if(gjNsChild(param1,"wallHpBar") != null)
         {
            gjNsChild(param1,"wallHpBar").scaleX = Math.max(0,Math.min(1,Number(_loc2_.wall_hp) / 100));
         }
         if(gjNsChild(param1,"wallHpBar2") != null)
         {
            gjNsChild(param1,"wallHpBar2").scaleX = Math.max(0,Math.min(1,Number(_loc2_.defender_hp) / 100));
         }
      }

      private static function gjCwCastleReload(... rest) : void
      {
         var _loc2_:Object = gjCwCastleAt(gjCwCastle);
         if(_loc2_ == null)
         {
            return;
         }
         gjCwView("castle" + _loc2_.id,function(param3:Object):void
         {
            var _loc4_:Object = param3.castles is Array && param3.castles.length > 0 ? param3.castles[0] : null;
            var _loc5_:int = 0;
            if(_loc4_ == null || gjCwMc == null || gjCwScreen != "CrewBattle")
            {
               return;
            }
            for(_loc5_ = 0; _loc5_ < gjCwCastles.length; _loc5_++)
            {
               if(int(gjCwCastles[_loc5_].id) == int(_loc4_.id))
               {
                  gjCwCastles[_loc5_] = _loc4_;
               }
            }
            gjCwCastleInfo(gjNsChild(gjNsChild(gjCwMc,"popupattacksideph2"),"panel"));
            gjCwCastleInfo(gjNsChild(gjNsChild(gjCwMc,"popupdefendside"),"panel"));
            gjCwT(gjNsChild(gjCwMc,"clan_btn_" + _loc4_.slot),"txt",_loc4_.owner_name);
         });
      }

      private static function gjCwAttack(... rest) : void
      {
         if(int(gjCwData.char.stamina) < int(gjCwData.prices.stamina_cost))
         {
            gjNsInfo("Stamina is not enough.");
            gjCwStaminaOpen();
            return;
         }
         if(gjCwSkip || !(gjNsChild(gjCwMc,"popuploading") is MovieClip))
         {
            gjCwAttackSend();
            return;
         }
         MovieClip(gjNsChild(gjCwMc,"popuploading")).gotoAndPlay("show");
      }

      private static function gjCwAnimHide() : void
      {
         gjCwBattleShow(false);
      }

      private static function gjCwAnimDone() : void
      {
         if(gjNsChild(gjCwMc,"popuploading") is MovieClip)
         {
            MovieClip(gjNsChild(gjCwMc,"popuploading")).gotoAndStop("idle");
         }
      }

      // the screen under the attack animation (Ninja Sage's hideObjectDuringAnimation)
      private static function gjCwBattleShow(param1:Boolean) : void
      {
         var _loc2_:int = 0;
         if(gjCwMc == null)
         {
            return;
         }
         for each(var n:String in ["popupattacksideph2","clanStatusMc","bg","miniGameBtn","rewardListHomeBtn","backBtn","status","btn_buystamina","lastseasonrewardBtn"])
         {
            gjNsSetVisible(gjNsChild(gjCwMc,n),param1);
         }
         for(_loc2_ = 0; _loc2_ < 7; _loc2_++)
         {
            gjNsSetVisible(gjNsChild(gjCwMc,"clan_btn_" + _loc2_),param1);
            gjNsSetVisible(gjNsChild(gjCwMc,"name_" + _loc2_),param1);
         }
         if(param1)
         {
            gjCwNoticeShow();
         }
         else
         {
            gjNsSetVisible(gjNsChild(gjCwMc,"popupNotification"),false);
         }
      }

      // battle/phase2/start: resolved on the server; Ninja Sage's result box
      private static function gjCwAttackSend() : void
      {
         var _loc1_:Object = gjCwCastleAt(gjCwCastle);
         var _loc2_:String = null;
         if(gjCwMc == null || _loc1_ == null)
         {
            gjCwBattleShow(true);
            return;
         }
         _loc2_ = String(_loc1_.id);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"crew","attack",_loc2_,Main.getHash("crew" + "attack" + _loc2_),"ns"],function(param3:Object):void
         {
            gjCwBattleShow(true);
            if(gjCwMc == null)
            {
               return;
            }
            if(param3 == null || String(param3.status) != "1" || param3.client == null)
            {
               gjCwDone(param3,null);
               gjCwCastleReload();
               return;
            }
            gjCwDone(param3,function(param4:Object):void
            {
               var r:Object = param4.client;
               var box:* = gjNsChild(gjCwMc,"popupResult");
               gjCwGo(box,"show",function():void
               {
                  var p:* = gjNsChild(box,"panel");
                  gjCwT(p,"lbl_battle_result","Battle Result");
                  gjCwT(p,"lbl_win","Win");
                  gjCwT(p,"lbl_lose","Lose");
                  gjCwT(p,"winClanTxt",r.w);
                  gjCwT(p,"loseClanTxt",r.l);
                  gjCwT(p,"loseTotalRepTxt","Attack Damage: " + gjCwNum(r.d));
                  gjCwT(p,"getMeritTxt","Merit Obtained: " + gjCwNum(r.m));
                  gjNsButton(gjNsChild(p,"okBtn"),function(... rest):void
                  {
                     MovieClip(box).gotoAndStop("idle");
                     if(r.taken != null && String(r.taken) != "")
                     {
                        gjNsInfo("Your crew took " + r.taken + "!");
                     }
                  });
               });
               gjCwStatus(gjNsChild(gjCwMc,"clanStatusMc"));
               gjCwCastleReload();
            });
         });
      }

      // ---- Phase 2: defence (the crew's own castle) ----
      private static function gjCwDefendOpen(param1:Object) : void
      {
         var box:* = gjNsChild(gjCwMc,"popupdefendside");
         gjCwList = param1.defenders is Array ? param1.defenders : [];
         gjCwPage = 1;
         gjCwGo(box,"show",function():void
         {
            var p:* = gjNsChild(box,"panel");
            var c:Object = gjCwCastleAt(gjCwCastle);
            gjCwGo(gjNsChild(p,"popupReward"),"idle");
            gjCwGo(gjNsChild(p,"popupRecovery"),"idle");
            gjNsSetVisible(gjNsChild(p,"DefendThisBtn"),false);
            gjNsButton(gjNsChild(p,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
            gjNsButton(gjNsChild(p,"recoveryBtn"),function(... rest):void
            {
               gjCwRecovery(p);
            });
            gjNsButton(gjNsChild(p,"defendrewardListBtn"),function(... rest):void
            {
               gjCwCastleReward(p);
            });
            gjNsButton(gjNsChild(p,"nextPageBtn"),function(... rest):void
            {
               ++gjCwPage;
               gjCwDefendDraw(p);
            });
            gjNsButton(gjNsChild(p,"prevPageBtn"),function(... rest):void
            {
               --gjCwPage;
               gjCwDefendDraw(p);
            });
            gjNsButton(gjNsChild(p,"refreshBtn"),function(... rest):void
            {
               gjCwDefendReload(p);
            });
            gjCwT(gjNsChild(p,"clanStatusMc"),"nameTxt",c != null ? c.owner_name : "");
            gjCwCastleInfo(p);
            gjCwCastleReload();
            gjCwRoleButton(p);
            gjCwDefendDraw(p);
         });
      }

      private static function gjCwDefendReload(param1:*) : void
      {
         var p:* = param1;
         var c:Object = gjCwCastleAt(gjCwCastle);
         if(c == null)
         {
            return;
         }
         gjCwView("defenders" + c.id,function(param2:Object):void
         {
            gjCwList = param2.defenders is Array ? param2.defenders : [];
            gjCwDefendDraw(p);
         });
      }

      private static function gjCwDefendDraw(param1:*) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjCwList.length / 10));
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         gjCwPage = Math.max(1,Math.min(_loc2_,gjCwPage));
         gjCwT(param1,"pageTxt",gjCwPage + "/" + _loc2_);
         gjCwT(gjNsChild(param1,"clanStatusMc"),"numTxt",gjCwList.length + " / " + (gjCwData.crew != null ? gjCwData.crew.max_members : 0));
         for(_loc3_ = 0; _loc3_ < 10; _loc3_++)
         {
            _loc4_ = gjNsChild(param1,"member_" + _loc3_);
            _loc5_ = (gjCwPage - 1) * 10 + _loc3_ < gjCwList.length ? gjCwList[(gjCwPage - 1) * 10 + _loc3_] : null;
            gjNsSetVisible(_loc4_,_loc5_ != null);
            if(_loc4_ == null || _loc5_ == null)
            {
               continue;
            }
            if(_loc4_ is MovieClip)
            {
               MovieClip(_loc4_).gotoAndStop(1);
            }
            gjCwT(_loc4_,"nameTxt","[" + _loc5_.id + "] " + _loc5_.name);
            gjCwT(_loc4_,"levelTxt",_loc5_.level);
            gjCwT(_loc4_,"staminaTxt",gjCwNum(_loc5_.hp));
         }
      }

      // attacker <-> defender, once in a while (a timer shows the wait)
      private static function gjCwRoleButton(param1:*) : void
      {
         var p:* = param1;
         var btn:* = gjNsChild(p,"AttackerToDefBtn");
         var timer:* = gjNsChild(p,"timer");
         var limit:String = gjCwData.char.role_limit_at != null ? String(gjCwData.char.role_limit_at) : "";
         if(limit != "")
         {
            gjNsSetVisible(timer,true);
            gjCwT(timer,"timeTxt",limit);
            gjNsSetVisible(btn,false);
         }
         else
         {
            gjNsSetVisible(timer,false);
            gjNsSetVisible(btn,true);
            gjNsButton(btn,function(... rest):void
            {
               gjCwAsk("Are you sure that you want to change your role?",function():void
               {
                  gjCwAct("role","",function(param3:Object):void
                  {
                     gjNsInfo(String(param3.message));
                     gjCwRoleIcon();
                     gjCwRoleButton(p);
                     gjCwDefendReload(p);
                     gjCwCastleReload();
                  });
               });
            });
         }
         if(gjNsChild(btn,"change") is MovieClip)
         {
            MovieClip(gjNsChild(btn,"change")).gotoAndStop(Math.max(1,Math.min(2,int(gjCwData.char.role))));
         }
      }

      // wall recovery: free every 30 minutes (more with the Kushi Dango), a Vitality Gourd, tokens
      private static function gjCwRecovery(param1:*) : void
      {
         var p:* = param1;
         var c:Object = gjCwCastleAt(gjCwCastle);
         if(c == null)
         {
            return;
         }
         gjCwView("recovery" + c.id,function(param2:Object):void
         {
            var d:Object = param2;
            var box:* = gjNsChild(p,"popupRecovery");
            gjCwGo(box,"show",function():void
            {
               var r:* = gjNsChild(box,"panel");
               var rec:Object = gjCwData.prices.recover;
               gjNsButton(gjNsChild(r,"closeBtn"),function(... rest):void
               {
                  MovieClip(box).gotoAndStop("idle");
                  gjCwDefendReload(p);
               });
               gjNsTip(gjNsChild(r,"recoverytime"),"Claimable every " + rec.minutes + " mins to recover " + d.a + " life bar");
               gjNsTip(gjNsChild(r,"item"),"Use a Vitality Gourd to recover your life bar: 1 gourd for " + rec.gourd + " life bar");
               gjNsTip(gjNsChild(r,"token"),"Use tokens to recover your life bar: " + rec.tokens + " tokens for " + rec.token_life + " life bar");
               gjCwT(r,"hpTxt",d.w + " %");
               if(gjNsChild(r,"wallHpBar") != null)
               {
                  gjNsChild(r,"wallHpBar").scaleX = Math.max(0,Math.min(1,Number(d.w) / 100));
               }
               gjCwT(r,"timeTxt",String(d.f) != "" ? d.f : "Claimable");
               gjCwT(r,"refillAllNum","Owned: x" + d.g);
               gjCwRecoverButton(gjNsChild(r,"btn_restore"),"Claim",String(d.f) == "",1,p,"Your free recovery is back in " + d.f + ".");
               gjCwRecoverButton(gjNsChild(r,"btn_useItem"),"Use",int(d.g) > 0,2,p,"You have no Vitality Gourd.");
               gjCwRecoverButton(gjNsChild(r,"btn_token"),"Use " + rec.tokens + "T",int(d.t) >= int(rec.tokens),3,p,"Not enough tokens.");
            });
         });
      }

      private static function gjCwRecoverButton(param1:*, param2:String, param3:Boolean, param4:int, param5:*, param6:String) : void
      {
         var ok:Boolean = param3;
         var how:int = param4;
         var p:* = param5;
         var why:String = param6;
         if(param1 == null)
         {
            return;
         }
         gjNsButton(param1,function(... rest):void
         {
            var c:Object = gjCwCastleAt(gjCwCastle);
            if(!ok)
            {
               gjNsInfo(why);
               return;
            }
            if(c == null)
            {
               return;
            }
            gjCwAct("recover",c.id + "-" + how,function(param7:Object):void
            {
               gjNsInfo(String(param7.message));
               if(param7.client != null)
               {
                  c.wall_hp = int(param7.client.w);
               }
               gjCwCastleInfo(p);
               gjCwRecovery(p);
            });
         },param2);
         if(!ok)
         {
            param1.filters = [new ColorMatrixFilter(GJ_CW_GREY)];
         }
      }

      // the season's rewards: Phase 1 (everyone who fought a foe) and the castles' items
      private static function gjCwRewardHome(... rest) : void
      {
         var box:* = gjNsChild(gjCwMc,"popupRewardHome");
         gjCwGo(box,"show",function():void
         {
            var p:* = gjNsChild(box,"panel");
            var a:Array = gjCwData.data.rewards.phase_1 is Array ? gjCwData.data.rewards.phase_1 : [];
            var b:Array = gjCwData.data.rewards.phase_2 is Array ? gjCwData.data.rewards.phase_2 : [];
            var i:int = 0;
            for(i = 0; i < 10; i++)
            {
               gjNsSetVisible(gjNsChild(p,"IconMc0_" + i),i < a.length);
               if(i < a.length)
               {
                  gjNsItemIcon(gjNsChild(p,"IconMc0_" + i),{
                     "code":a[i],
                     "n":1
                  });
                  gjCwItemTip(gjNsChild(p,"IconMc0_" + i),a[i]);
               }
               gjNsSetVisible(gjNsChild(p,"IconMc_" + i),i < b.length);
               if(i < b.length)
               {
                  gjNsItemIcon(gjNsChild(p,"IconMc_" + i),{
                     "code":b[i],
                     "n":1
                  });
                  gjCwItemTip(gjNsChild(p,"IconMc_" + i),b[i]);
               }
            }
            gjNsButton(gjNsChild(p,"closeBtn"),function(... rest):void
            {
               MovieClip(box).gotoAndStop("idle");
            });
         });
      }

      // the last paid season: the castles' final owners and their rewards
      private static function gjCwLastSeason(... rest) : void
      {
         gjCwView("previous",function(param1:Object):void
         {
            var prev:Object = param1.previous;
            var box:* = null;
            if(prev == null || prev.season == null)
            {
               gjNsInfo("No crew season has ended yet.");
               return;
            }
            box = gjNsChild(gjCwMc,"lastpopupRewardHome");
            gjCwGo(box,"show",function():void
            {
               var p:* = gjNsChild(box,"panel");
               var cs:Array = prev.castles is Array ? prev.castles : [];
               var p1:Array = prev.phase1 is Array ? prev.phase1 : [];
               var i:int = 0;
               var e:Object = null;
               gjCwT(p,"titleTxt","Season " + prev.season + " Rewards");
               gjCwT(p,"titleTxt1","Phase 1 Reward");
               gjCwT(p,"titleTxt2","Castle Owner Reward");
               gjCwT(p,"donateGoldTxt","");
               gjNsSetVisible(gjNsChild(p,"prevPageBtn"),false);
               gjNsSetVisible(gjNsChild(p,"nextPageBtn"),false);
               gjNsSetVisible(gjNsChild(p,"pageTxt"),false);
               gjNsSetVisible(gjNsChild(p,"icon"),p1.length > 0);
               if(p1.length > 0)
               {
                  gjNsItemIcon(gjNsChild(p,"icon"),{
                     "code":p1[0],
                     "n":1
                  });
                  gjCwItemTip(gjNsChild(p,"icon"),p1[0]);
               }
               for(i = 0; i < 7; i++)
               {
                  e = i < cs.length ? cs[i] : null;
                  gjCwT(p,"name_" + i,e != null ? e.name : gjCwData.data.castles[i]);
                  gjCwT(p,"owner_" + i,e != null && String(e.owner) != "" ? e.owner : "-");
                  gjNsSetVisible(gjNsChild(p,"icon_" + i),e != null && String(e.reward) != "");
                  if(e != null && String(e.reward) != "")
                  {
                     gjNsItemIcon(gjNsChild(p,"icon_" + i),{
                        "code":e.reward,
                        "n":1
                     });
                     gjCwItemTip(gjNsChild(p,"icon_" + i),e.reward);
                  }
               }
               gjNsButton(gjNsChild(p,"closeBtn"),function(... rest):void
               {
                  MovieClip(box).gotoAndStop("idle");
               });
            });
         });
      }

      // ---- Crew Shop (Panels.CrewShop on Ninja Sage's BaseShop "crew"; the "shop" view of GjUi "crew"):
      // items for merit, 15 a page under the category tabs, a clicked item on the ninja (char_mc), Ninja
      // Sage's ItemBuyConfirmation for how many. Ninja Sage hides Items and Essentials here; ours sells the
      // crew war's materials, so the tabs are the ones that have items ----
      private static const GJ_CW_SHOP_TABS:Array = [["mcWeapon","wpn"],["mcSet","set"],["mcBackItem","back"],["mcAccessory","acsy"],["mcHairstyle","hair"],["mcItems","item"],["mcEssentials","essential"],["mcSkill","skill"]];

      private static var gjCwShopData:Object = null;

      private static var gjCwShopTab:String = "mcWeapon";

      private static var gjCwShopPage:int = 1;

      private static var gjCwShopBack:Boolean = false;

      private static var gjCwShopLook:Object = null;

      private static var gjCwBuy:Sprite = null;

      private static var gjCwBuyItem:Object = null;

      private static var gjCwBuyQty:int = 1;

      private static var gjCwBuyMc:MovieClip = null;

      // the Shop building's Crew Shop (Panel.show "crew_shop") and the crew screens' shop buttons
      private static function gjCwShopOpen(... rest) : void
      {
         gjCwShopBack = gjCwMc != null;
         gjCwStopTimer();
         gjCwMgClose();
         gjCwBuyClose();
         gjCwMc = null;
         gjCwScreen = "";
         gjNsScreenOpen("CrewShop",gjCwShopReady,true);
      }

      private static function gjCwShopReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         gjCwMc = param1;
         gjCwScreen = "CrewShop";
         gjNsScreenFitStage(param1);
         gjCwShopData = null;
         gjCwShopPage = 1;
         gjCwShopTab = "mcWeapon";
         gjNsSetVisible(gjNsChild(param1,"popup"),false);
         for(_loc2_ = 0; _loc2_ < 15; _loc2_++)
         {
            gjNsSetVisible(gjNsChild(param1,"item_" + _loc2_),false);
         }
         gjNsButton(gjNsChild(param1,"btn_close"),gjCwShopClose);
         gjNsButton(gjNsChild(param1,"btn_clear"),gjCwShopWear);
         gjNsButton(gjNsChild(param1,"btn_prev"),gjCwShopTurn);
         gjNsButton(gjNsChild(param1,"btn_next"),gjCwShopTurn);
         gjNsButton(gjNsChild(param1,"buyGold"),gjNsPvPay);
         gjNsTip(gjNsChild(param1,"btn_clear"),"Wear your own outfit again");
         gjCwGo(gjNsChild(param1,"currencyType"),"merit",function():void
         {
            var _loc3_:* = gjNsChild(gjNsChild(gjCwMc,"currencyType"),"getMore");
            // Ninja Sage: more merit is in the crew war
            gjNsButton(_loc3_,function(... rest):void
            {
               gjCwShopBack = true;
               gjCwShopClose();
            });
            gjNsTip(_loc3_,"Earn merit in the crew war");
            gjCwShopShow();
         });
         gjCwShopWear();
         gjCwView("shop",gjCwShopIn);
      }

      private static function gjCwShopClose(... rest) : void
      {
         gjCwBuyClose();
         if(gjCwShopBack)
         {
            gjCwShopBack = false;
            gjCrew();
            return;
         }
         gjCwClose();
      }

      private static function gjCwShopIn(param1:Object) : void
      {
         if(gjCwMc == null || gjCwScreen != "CrewShop")
         {
            return;
         }
         if(param1.open == false)
         {
            gjNsInfo("You have to be Lv" + param1.min_level + " or above to enter.");
            gjCwShopBack = false;
            gjCwShopClose();
            return;
         }
         gjCwShopData = param1;
         gjCwShopTabs();
         gjCwShopShow();
      }

      private static function gjCwShopPrefix(param1:String) : String
      {
         for each(var t:Array in GJ_CW_SHOP_TABS)
         {
            if(t[0] == param1)
            {
               return String(t[1]);
            }
         }
         return "-";
      }

      private static function gjCwShopList(param1:String = null) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:String = gjCwShopPrefix(param1 != null ? param1 : gjCwShopTab);
         if(gjCwShopData == null || !(gjCwShopData.items is Array))
         {
            return _loc2_;
         }
         for each(var e:Object in gjCwShopData.items)
         {
            if(String(e.item).indexOf(_loc3_) == 0)
            {
               _loc2_.push(e);
            }
         }
         return _loc2_;
      }

      // the tabs that have items, spread over the row as CrewShop.repositionTabs spreads its six
      private static function gjCwShopTabs() : void
      {
         var _loc1_:Array = [];
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:* = null;
         var _loc5_:int = 0;
         var _loc6_:Number = 0;
         for each(var a:String in ["mcWeapon","mcBackItem","mcAccessory","mcItems","mcEssentials"])
         {
            _loc4_ = gjNsChild(gjCwMc,a);
            if(_loc4_ != null)
            {
               _loc2_ = isNaN(_loc2_) ? Number(_loc4_.x) : Math.min(_loc2_,Number(_loc4_.x));
               _loc3_ = isNaN(_loc3_) ? Number(_loc4_.x) : Math.max(_loc3_,Number(_loc4_.x));
            }
         }
         _loc6_ = gjNsChild(gjCwMc,"mcWeapon") != null ? Number(gjNsChild(gjCwMc,"mcWeapon").y) : 0;
         for each(var t:Array in GJ_CW_SHOP_TABS)
         {
            _loc4_ = gjNsChild(gjCwMc,t[0]);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc4_.visible = gjCwShopList(t[0]).length > 0;
            if(_loc4_.visible)
            {
               _loc1_.push(_loc4_);
            }
         }
         if(_loc1_.length > 0 && gjCwShopList().length == 0)
         {
            gjCwShopTab = String(_loc1_[0].name);
         }
         for(_loc5_ = 0; _loc5_ < _loc1_.length; _loc5_++)
         {
            _loc1_[_loc5_].scaleX = 1.1;
            _loc1_[_loc5_].scaleY = 1.1;
            _loc1_[_loc5_].x = _loc1_.length > 1 ? _loc2_ + _loc5_ * (_loc3_ - _loc2_) / (_loc1_.length - 1) : _loc2_;
            _loc1_[_loc5_].y = _loc6_;
            gjCwShopTabButton(_loc1_[_loc5_]);
         }
      }

      // frame 3 marks the open tab, frame 2 the one under the mouse (BaseShop.hoverOver / hoverOut)
      private static function gjCwShopTabButton(param1:*) : void
      {
         var _loc2_:MovieClip = param1 as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.buttonMode = true;
         _loc2_.mouseChildren = false;
         _loc2_.gotoAndStop(_loc2_.name == gjCwShopTab ? 3 : 1);
         if(gjNsClicks[_loc2_] != null)
         {
            return;
         }
         gjNsClicks[_loc2_] = function(param3:MouseEvent):void
         {
            gjCwShopTab = String(param3.currentTarget.name);
            gjCwShopPage = 1;
            for each(var t:Array in GJ_CW_SHOP_TABS)
            {
               if(gjNsChild(gjCwMc,t[0]) is MovieClip)
               {
                  MovieClip(gjNsChild(gjCwMc,t[0])).gotoAndStop(t[0] == gjCwShopTab ? 3 : 1);
               }
            }
            gjCwShopShow();
         };
         _loc2_.addEventListener(MouseEvent.CLICK,gjNsClicks[_loc2_]);
         _loc2_.addEventListener(MouseEvent.MOUSE_OVER,function(param4:MouseEvent):void
         {
            if(MovieClip(param4.currentTarget).currentFrame != 3)
            {
               MovieClip(param4.currentTarget).gotoAndStop(2);
            }
         });
         _loc2_.addEventListener(MouseEvent.MOUSE_OUT,function(param5:MouseEvent):void
         {
            if(MovieClip(param5.currentTarget).currentFrame != 3)
            {
               MovieClip(param5.currentTarget).gotoAndStop(1);
            }
         });
      }

      private static function gjCwShopShow() : void
      {
         var _loc1_:Array = gjCwShopList();
         var _loc2_:int = Math.max(1,Math.ceil(_loc1_.length / 15));
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         if(gjCwMc == null || gjCwScreen != "CrewShop")
         {
            return;
         }
         gjCwShopPage = Math.max(1,Math.min(_loc2_,gjCwShopPage));
         gjCwT(gjCwMc,"txt_page",gjCwShopPage + "/" + _loc2_);
         gjCwT(gjCwMc,"txt_gold",gjCwNum(Main.getMainChar().getGold()));
         gjCwT(gjNsChild(gjCwMc,"currencyType"),"txt",gjCwShopData != null ? gjCwNum(gjCwShopData.merit) : "0");
         if(gjCwShopData == null)
         {
            return;
         }
         for(_loc3_ = 0; _loc3_ < 15; _loc3_++)
         {
            _loc4_ = gjNsChild(gjCwMc,"item_" + _loc3_);
            _loc5_ = (gjCwShopPage - 1) * 15 + _loc3_ < _loc1_.length ? _loc1_[(gjCwShopPage - 1) * 15 + _loc3_] : null;
            gjNsSetVisible(_loc4_,_loc5_ != null);
            if(_loc4_ != null && _loc5_ != null)
            {
               gjCwShopItem(_loc4_,_loc5_);
            }
         }
      }

      private static function gjCwShopItem(param1:*, param2:Object) : void
      {
         var it:* = param1;
         var e:Object = param2;
         var stack:Boolean = String(e.item).indexOf("item") == 0;
         var buy:* = gjNsChild(it,"btn_buy_merit");
         var mask:* = gjNsChild(it,"clickMask");
         if(it is MovieClip)
         {
            MovieClip(it).gotoAndStop(1);
         }
         gjNsSetVisible(gjNsChild(it,"skillIcon"),false);
         gjNsSetVisible(gjNsChild(it,"iconMc"),true);
         gjNsSetVisible(gjNsChild(it,"emblemMC"),false);
         gjNsSetVisible(gjNsChild(it,"lockMc"),false);
         gjNsSetVisible(gjNsChild(it,"highlight"),false);
         gjCwT(gjNsChild(it,"iconMc"),"amtTxt","");
         gjNsItemIcon(gjNsChild(it,"iconMc"),{
            "code":String(e.item),
            "n":1
         });
         gjCwT(it,"lvlTxt",e.level);
         gjNsSetVisible(gjNsChild(it,"amtTxt"),int(e.owned) > 0);
         gjCwT(it,"amtTxt",stack ? "Owned: " + e.owned : "Owned");
         for each(var b:String in ["btn_buy_prestige","btn_buy_pvp","btn_buy_gold","btn_buy_token"])
         {
            gjNsSetVisible(gjNsChild(it,b),false);
         }
         gjNsSetVisible(buy,true);
         gjNsButton(buy,function(... rest):void
         {
            gjCwBuyOpen(e);
         });
         gjCwT(buy,"txt_price",gjCwNum(e.merit));
         if(!stack && int(e.owned) > 0)
         {
            buy.filters = [new ColorMatrixFilter(GJ_CW_GREY)];
         }
         if(mask != null)
         {
            Main.showDynamicTooltip(mask,"<font size='14'>" + String(e.name) + " (Lv " + e.level + ")" + (stack ? "\nOwned: " + e.owned : "") + "</font>");
            gjCwShopTry(mask,e);
         }
      }

      // a click puts the item on the ninja (BaseShop.loadItem / previewItem)
      private static function gjCwShopTry(param1:*, param2:Object) : void
      {
         var e:Object = param2;
         if(param1 is MovieClip)
         {
            MovieClip(param1).buttonMode = true;
         }
         if(gjNsClicks[param1] != null)
         {
            param1.removeEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
         }
         gjNsClicks[param1] = function(... rest):void
         {
            var _loc2_:String = String(e.item);
            if(gjCwShopLook == null)
            {
               return;
            }
            if(_loc2_.indexOf("wpn") == 0)
            {
               gjCwShopLook.weapon = _loc2_;
            }
            else if(_loc2_.indexOf("back") == 0)
            {
               gjCwShopLook.back = _loc2_;
            }
            else if(_loc2_.indexOf("set") == 0)
            {
               gjCwShopLook.body = _loc2_;
            }
            else if(_loc2_.indexOf("hair") == 0)
            {
               gjCwShopLook.hair = _loc2_;
            }
            else
            {
               return;
            }
            gjCwShopDress();
         };
         param1.addEventListener(MouseEvent.CLICK,gjNsClicks[param1]);
      }

      // the ninja's own outfit on Ninja Sage's model (BaseShop.clearPreview)
      private static function gjCwShopWear(... rest) : void
      {
         var _loc2_:* = Main.getMainChar();
         try
         {
            gjCwShopLook = {
               "hair":String(_loc2_.getHair()),
               "body":String(_loc2_.getBodySet()),
               "back":String(_loc2_.getBackItem()),
               "weapon":String(_loc2_.getWeapon())
            };
         }
         catch(err:Error)
         {
            gjCwShopLook = {
               "hair":null,
               "body":null,
               "back":null,
               "weapon":null
            };
         }
         gjCwShopDress();
      }

      private static function gjCwShopDress() : void
      {
         var _loc1_:MovieClip = gjNsChild(gjCwMc,"char_mc") as MovieClip;
         if(_loc1_ == null || gjCwShopLook == null)
         {
            return;
         }
         try
         {
            gjNsDress(_loc1_,gjCwShopLook.hair,gjCwShopLook.body,gjCwShopLook.back != "" ? gjCwShopLook.back : null,gjCwShopLook.weapon,int(Main.getMainChar().getGender()));
         }
         catch(err:Error)
         {
         }
      }

      private static function gjCwShopTurn(param1:MouseEvent) : void
      {
         if(String(param1.currentTarget.name) == "btn_next")
         {
            ++gjCwShopPage;
         }
         else
         {
            --gjCwShopPage;
         }
         gjCwShopShow();
      }

      // Ninja Sage's ItemBuyConfirmation (cut on its own by core_panels.py, drawn on its whole stage)
      private static function gjCwBuyOpen(param1:Object) : void
      {
         var e:Object = param1;
         var stack:Boolean = String(e.item).indexOf("item") == 0;
         var ld:Loader = null;
         var tries:int = 0;
         var wait:Function = null;
         var holder:Sprite = null;
         if(!stack && int(e.owned) > 0)
         {
            gjNsInfo("You already own this.");
            return;
         }
         if(gjNsScreen == null)
         {
            return;
         }
         gjCwBuyClose();
         gjCwBuyItem = e;
         gjCwBuyQty = 1;
         holder = new Sprite();
         gjCwBuy = holder;
         gjNsScreen.addChild(holder);
         ld = new Loader();
         ld.alpha = 0;
         holder.addChild(ld);
         wait = function(param2:Event):void
         {
            var mc:MovieClip = ld.content as MovieClip;
            if(gjCwBuy != holder)
            {
               holder.removeEventListener(Event.ENTER_FRAME,wait);
               return;
            }
            if(mc == null || gjNsChild(mc,"btn_buy") == null)
            {
               if(++tries > 40)
               {
                  holder.removeEventListener(Event.ENTER_FRAME,wait);
                  gjCwBuyClose();
               }
               return;
            }
            holder.removeEventListener(Event.ENTER_FRAME,wait);
            gjCwFit(ld);
            ld.alpha = 1;
            gjCwBuyMc = mc;
            gjCwBuyReady(mc,e,stack);
         };
         ld.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param3:Event):void
         {
            holder.addEventListener(Event.ENTER_FRAME,wait);
         });
         ld.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(param4:Event):void
         {
            gjCwBuyClose();
            gjNsInfo("This feature is not available yet.");
         });
         ld.load(new URLRequest(gjAsset("gj/ns/ItemBuyConfirmation.swf")));
      }

      private static function gjCwBuyReady(param1:MovieClip, param2:Object, param3:Boolean) : void
      {
         var mc:MovieClip = param1;
         var e:Object = param2;
         var it:* = gjNsChild(mc,"item");
         gjNsSetVisible(gjNsChild(mc,"btn_sell"),false);
         gjCwGo(gjNsChild(mc,"currencyIcon"),"merit");
         if(it is MovieClip)
         {
            MovieClip(it).gotoAndStop(1);
         }
         gjCwT(it,"lvlTxt",e.level);
         gjNsSetVisible(gjNsChild(it,"skillIcon"),false);
         gjNsSetVisible(gjNsChild(it,"highlight"),false);
         gjNsItemIcon(gjNsChild(it,"iconMc"),{
            "code":String(e.item),
            "n":1
         });
         gjCwT(mc,"desctxt","Confirm buying " + e.name + "?");
         gjNsButton(gjNsChild(mc,"btn_buy"),gjCwBuyGo);
         gjNsButton(gjNsChild(mc,"btn_close"),gjCwBuyClose);
         // how many: materials only (one of anything else)
         for each(var b:String in ["btn_prev","btn_prev_10","btn_next","btn_next_10"])
         {
            gjNsButton(gjNsChild(mc,b),param3 ? gjCwBuyStep : null);
            gjNsSetVisible(gjNsChild(mc,b),param3);
         }
         gjCwBuyDraw();
      }

      private static function gjCwBuyStep(param1:MouseEvent) : void
      {
         switch(String(param1.currentTarget.name))
         {
            case "btn_prev":
               --gjCwBuyQty;
               break;
            case "btn_prev_10":
               gjCwBuyQty = gjCwBuyQty > 10 ? gjCwBuyQty - 10 : 1;
               break;
            case "btn_next":
               ++gjCwBuyQty;
               break;
            case "btn_next_10":
               gjCwBuyQty += 10;
         }
         gjCwBuyQty = Math.max(1,Math.min(99,gjCwBuyQty));
         gjCwBuyDraw();
      }

      private static function gjCwBuyDraw() : void
      {
         if(gjCwBuyMc == null || gjCwBuyItem == null)
         {
            return;
         }
         gjCwT(gjCwBuyMc,"txt_quality",gjCwBuyQty);
         gjCwT(gjCwBuyMc,"txt_gold",gjCwNum(gjCwBuyQty * int(gjCwBuyItem.merit)));
      }

      private static function gjCwBuyGo(... rest) : void
      {
         var e:Object = gjCwBuyItem;
         var n:int = gjCwBuyQty;
         if(e == null)
         {
            return;
         }
         // the server decides (the merit shown may be older than the last battle)
         gjCwAct("buy",e.i + "-" + n,function(param2:Object):void
         {
            gjSndReward();
            gjCwBuyClose();
            gjCwView("shop",function(param3:Object):void
            {
               if(gjCwMc != null && gjCwScreen == "CrewShop")
               {
                  gjCwShopData = param3;
                  gjCwShopShow();
               }
            });
         });
      }

      private static function gjCwBuyClose(... rest) : void
      {
         if(gjCwBuy != null && gjCwBuy.parent != null)
         {
            gjCwBuy.parent.removeChild(gjCwBuy);
         }
         gjCwBuy = null;
         gjCwBuyMc = null;
         gjCwBuyItem = null;
      }

      // ---- CrewMiniGame (id.ninjasage.features.CrewMiniGame): the steps light up one after another,
      // then the ninja clicks them in the same order; 3 stages (9, 16, 25 tiles; 3, 4, 6 steps; 45, 30,
      // 20 seconds), 3 hearts. The server (MiniGame) counts the plays and gives the reward for a game
      // cleared through all three stages; more time and hearts for tokens while a game runs ----
      private static const GJ_CW_MG_LEVELS:Array = [{
         "time":45,
         "size":9,
         "step":3
      },{
         "time":30,
         "size":16,
         "step":4
      },{
         "time":20,
         "size":25,
         "step":6
      }];

      private static var gjCwMg:MovieClip = null;

      private static var gjCwMgHolder:Sprite = null;

      private static var gjCwMgStage:int = 0;

      private static var gjCwMgSteps:Array = [];

      private static var gjCwMgShown:int = 0;

      private static var gjCwMgClicked:int = 0;

      private static var gjCwMgDone:int = 0;

      private static var gjCwMgPlaying:Boolean = false;

      private static var gjCwMgHearts:int = 3;

      private static var gjCwMgCode:String = "";

      private static var gjCwMgLeft:int = 0;

      private static var gjCwMgTimer:Timer = null;

      private static var gjCwMgPrices:Object = null;

      private static function gjCwMiniGameOpen(... rest) : void
      {
         if(gjCwMgHolder != null || gjNsScreen == null)
         {
            return;
         }
         gjCwView("minigame",function(param1:Object):void
         {
            var ld:Loader = null;
            var holder:Sprite = null;
            if(int(param1.energy) < 1)
            {
               gjNsInfo("No plays left today. More plays come at 00:00 server time (and with the Tea House).");
               return;
            }
            if(gjCwMgHolder != null || gjNsScreen == null)
            {
               return;
            }
            gjCwMgPrices = param1.prices;
            holder = new Sprite();
            holder.graphics.beginFill(0,0.6);
            holder.graphics.drawRect(0,0,960,GJ_STAGE_H);
            holder.graphics.endFill();
            gjCwMgHolder = holder;
            gjNsScreen.addChild(holder);
            ld = new Loader();
            ld.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param2:Event):void
            {
               var cls:Class = null;
               if(gjCwMgHolder != holder)
               {
                  return;
               }
               try
               {
                  cls = ld.contentLoaderInfo.applicationDomain.getDefinition("CrewMiniGame") as Class;
               }
               catch(err:Error)
               {
                  cls = null;
               }
               if(cls == null)
               {
                  gjCwMgClose();
                  gjNsInfo("This feature is not available yet.");
                  return;
               }
               gjCwMg = new cls() as MovieClip;
               gjCwFit(gjCwMg);
               // Ninja Sage: frame 9 of the art's opening ("show" is frame 8) runs onShow
               gjCwMg.addFrameScript(8,gjCwMgShow);
               holder.addChild(gjCwMg);
               gjCwMg.gotoAndPlay("show");
            });
            ld.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(param3:Event):void
            {
               gjCwMgClose();
               gjNsInfo("This feature is not available yet.");
            });
            ld.load(new URLRequest(gjAsset("gj/ns/CrewMiniGame.swf")));
         });
      }

      private static function gjCwMgPanel() : *
      {
         return gjNsChild(gjCwMg,"panelMc");
      }

      private static function gjCwMgShow() : void
      {
         var _loc1_:* = gjCwMgPanel();
         var _loc2_:MovieClip = gjNsChild(_loc1_,"popupTutorial") as MovieClip;
         if(gjCwMg == null)
         {
            return;
         }
         gjCwMg.stop();
         gjCwMgStage = 0;
         gjCwMgHearts = 3;
         gjCwMgDone = 0;
         gjCwMgPlaying = false;
         gjCwMgCode = "";
         gjNsSetVisible(gjNsChild(_loc1_,"stageLogo"),false);
         if(_loc2_ != null)
         {
            _loc2_.addFrameScript(11,gjCwMgTutorial);
            _loc2_.gotoAndPlay("show");
         }
      }

      private static function gjCwMgTutorial() : void
      {
         var _loc1_:* = gjCwMgPanel();
         var _loc2_:* = gjNsChild(gjNsChild(_loc1_,"popupTutorial"),"panel");
         var _loc3_:* = gjNsChild(_loc2_,"instMC");
         gjNsSetVisible(gjNsChild(_loc1_,"stageLogo"),false);
         gjCwT(_loc2_,"titleTxt","Game Tutorial");
         gjCwT(_loc3_,"subTxt1","Show the order \nof step");
         gjCwT(_loc3_,"subTxt2","Click the step \nby following order");
         gjCwT(_loc3_,"subTxt3","Show the order \nof step");
         gjCwT(_loc3_,"subTxt4","Click the step \nby following order");
         gjNsButton(gjNsChild(_loc3_,"btnGo"),gjCwMgStart,"Start");
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjCwMgQuit);
         gjCwMgContent();
      }

      // CrewMiniGame.loadPanelContent: the stage number, tokens, the prices, the tiles' clicks
      private static function gjCwMgContent() : void
      {
         var _loc1_:* = gjCwMgPanel();
         var _loc2_:* = gjNsChild(_loc1_,"payPanel");
         var _loc3_:* = gjNsChild(_loc1_,"heartBarMC");
         var _loc4_:int = 0;
         var _loc5_:* = null;
         gjCwT(_loc1_,"stageLT","Stage " + gjCwMgStage + " / " + GJ_CW_MG_LEVELS.length);
         gjCwT(gjNsChild(_loc1_,"Token"),"myTokenTxt",gjCwNum(Account.getAccountBalance()));
         gjCwT(_loc2_,"costLabel","Cost");
         gjCwT(_loc2_,"costTxt",gjCwMgPrices != null ? gjCwMgPrices.time : 5);
         gjCwT(_loc3_,"costLabel","Cost");
         gjCwT(_loc3_,"costTxt",gjCwMgPrices != null ? gjCwMgPrices.heart : 10);
         gjNsButton(gjNsChild(_loc2_,"confirmBtn"),gjCwMgBuyTime,"Buy");
         gjNsButton(gjNsChild(_loc3_,"confirmBtn"),gjCwMgBuyHeart,"Buy");
         gjNsTip(gjNsChild(_loc2_,"confirmBtn"),"10 more seconds");
         gjNsTip(gjNsChild(_loc3_,"confirmBtn"),"One more heart");
         if(gjCwMgStage < 1)
         {
            return;
         }
         for(_loc4_ = 0; _loc4_ < int(GJ_CW_MG_LEVELS[gjCwMgStage - 1].size); _loc4_++)
         {
            _loc5_ = gjCwMgTile(_loc4_);
            if(_loc5_ != null && gjNsClicks[_loc5_] == null)
            {
               _loc5_.buttonMode = true;
               gjNsClicks[_loc5_] = gjCwMgPick;
               _loc5_.addEventListener(MouseEvent.CLICK,gjCwMgPick);
            }
         }
      }

      private static function gjCwMgTile(param1:int) : MovieClip
      {
         return gjNsChild(gjNsChild(gjCwMgPanel(),"mainGameStageMc" + gjCwMgStage),"iconMc_" + param1) as MovieClip;
      }

      private static function gjCwMgStart(... rest) : void
      {
         gjCwAct("mgstart","",function(param1:Object):void
         {
            if(gjCwMg == null || param1.client == null)
            {
               return;
            }
            gjCwMgCode = String(param1.client.c);
            MovieClip(gjNsChild(gjCwMgPanel(),"popupTutorial")).gotoAndPlay("exit");
            gjCwMgHearts = 3;
            gjCwMgHeartsDraw();
            gjCwMgNextStage();
         });
      }

      private static function gjCwMgNextStage() : void
      {
         var _loc1_:* = gjCwMgPanel();
         var _loc2_:MovieClip = gjNsChild(_loc1_,"stageLogo") as MovieClip;
         var _loc3_:int = 0;
         ++gjCwMgStage;
         for(_loc3_ = 1; _loc3_ <= GJ_CW_MG_LEVELS.length; _loc3_++)
         {
            gjNsSetVisible(gjNsChild(_loc1_,"mainGameStageMc" + _loc3_),false);
         }
         gjCwT(_loc1_,"timer",GJ_CW_MG_LEVELS[gjCwMgStage - 1].time + "s");
         gjCwMgContent();
         if(_loc2_ == null)
         {
            gjCwMgOnStage();
            return;
         }
         _loc2_.visible = true;
         gjCwGo(_loc2_,"stage" + gjCwMgStage,function():void
         {
            var _loc4_:MovieClip = gjNsChild(_loc2_,"logo" + gjCwMgStage) as MovieClip;
            if(_loc4_ == null)
            {
               gjCwMgOnStage();
               return;
            }
            _loc4_.addFrameScript(19,gjCwMgOnStage);
            _loc4_.gotoAndPlay("show");
         });
      }

      // the stage's title has played: its tiles, then the steps
      private static function gjCwMgOnStage() : void
      {
         var _loc1_:* = gjCwMgPanel();
         var _loc2_:Object = GJ_CW_MG_LEVELS[gjCwMgStage - 1];
         var _loc3_:int = 0;
         if(gjCwMg == null)
         {
            return;
         }
         gjNsSetVisible(gjNsChild(_loc1_,"mainGameStageMc" + gjCwMgStage),true);
         gjNsSetVisible(gjNsChild(_loc1_,"stageLogo"),false);
         gjCwMgContent();
         gjCwMgSteps = [];
         while(gjCwMgSteps.length < int(_loc2_.step))
         {
            _loc3_ = int(Math.random() * int(_loc2_.size));
            if(gjCwMgSteps.indexOf(_loc3_) < 0)
            {
               gjCwMgSteps.push(_loc3_);
            }
         }
         gjCwMgShown = 0;
         gjCwMgDone = 0;
         gjCwMgPlaying = false;
         gjCwMgNext();
      }

      // CrewMiniGame.showNextStep: a step lights up; halfway through it the next one starts
      private static function gjCwMgNext() : void
      {
         var _loc1_:Object = gjCwMgStage > 0 ? GJ_CW_MG_LEVELS[gjCwMgStage - 1] : null;
         var _loc2_:MovieClip = null;
         if(gjCwMg == null || _loc1_ == null)
         {
            return;
         }
         if(gjCwMgShown < int(_loc1_.step))
         {
            _loc2_ = gjCwMgTile(int(gjCwMgSteps[gjCwMgShown]));
            ++gjCwMgShown;
            if(_loc2_ != null)
            {
               _loc2_.addFrameScript(14,gjCwMgNext,30,gjCwMgCleared);
               _loc2_.gotoAndPlay("show");
            }
            else
            {
               gjCwMgNext();
            }
            return;
         }
         gjCwMgPlaying = true;
         gjCwMgClicked = 0;
         gjCwMgLeft = int(_loc1_.time);
         gjCwMgTimerStart();
      }

      private static function gjCwMgPick(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         var _loc3_:Object = gjCwMgStage > 0 ? GJ_CW_MG_LEVELS[gjCwMgStage - 1] : null;
         var _loc4_:int = 0;
         if(!gjCwMgPlaying || _loc2_ == null || _loc3_ == null || _loc2_.currentLabel == "click")
         {
            return;
         }
         _loc4_ = int(String(_loc2_.name).replace("iconMc_",""));
         if(int(gjCwMgSteps[gjCwMgClicked]) == _loc4_)
         {
            _loc2_.gotoAndPlay("click");
            ++gjCwMgClicked;
         }
         else
         {
            --gjCwMgHearts;
            gjCwMgHeartsDraw();
            if(gjNsChild(gjCwMgPanel(),"popUpGetReward") is MovieClip)
            {
               MovieClip(gjNsChild(gjCwMgPanel(),"popUpGetReward")).gotoAndPlay("show");
            }
         }
         if(gjCwMgPlaying && gjCwMgClicked == int(_loc3_.step))
         {
            // the stage is cleared: the steps play their "correct" ends, the last one moves on
            gjCwMgPlaying = false;
            gjCwMgTimerStop();
            for each(var s:int in gjCwMgSteps)
            {
               if(gjCwMgTile(s) != null)
               {
                  gjCwMgTile(s).gotoAndPlay("correct");
               }
            }
         }
      }

      private static function gjCwMgHeartsDraw() : void
      {
         var _loc1_:MovieClip = gjNsChild(gjCwMgPanel(),"heartBarMC") as MovieClip;
         if(_loc1_ != null)
         {
            _loc1_.gotoAndStop(Math.max(1,Math.min(4,4 - gjCwMgHearts)));
         }
         if(gjCwMgHearts <= 0 && gjCwMgCode != "")
         {
            gjCwMgTimerStop();
            gjCwMgFinish(false);
         }
      }

      // CrewMiniGame.nextStage: every step's "correct" end counts; with all of them the stage is won
      private static function gjCwMgCleared() : void
      {
         var _loc1_:Object = gjCwMgStage > 0 ? GJ_CW_MG_LEVELS[gjCwMgStage - 1] : null;
         var _loc2_:MovieClip = null;
         if(gjCwMg == null || _loc1_ == null || gjCwMgPlaying)
         {
            return;
         }
         if(++gjCwMgDone < int(_loc1_.step))
         {
            return;
         }
         gjCwMgDone = 0;
         if(gjCwMgStage >= GJ_CW_MG_LEVELS.length)
         {
            gjCwMgFinish(true);
            return;
         }
         _loc2_ = gjNsChild(gjCwMgPanel(),"popupWin") as MovieClip;
         if(_loc2_ == null)
         {
            gjCwMgNextStage();
            return;
         }
         _loc2_.addFrameScript(4,gjCwMgWin);
         _loc2_.gotoAndPlay("show");
      }

      private static function gjCwMgWin() : void
      {
         var _loc1_:* = gjNsChild(gjNsChild(gjCwMgPanel(),"popupWin"),"panel");
         gjCwT(_loc1_,"titleTxt","Stage Clear");
         gjCwT(_loc1_,"stageTxt","Congratulations!");
         gjNsButton(gjNsChild(_loc1_,"btnNext"),function(... rest):void
         {
            gjCwMgNextStage();
            MovieClip(gjNsChild(gjCwMgPanel(),"popupWin")).gotoAndPlay("exit");
         },"Next");
         gjCwMgContent();
      }

      // the game's end (all stages cleared, the hearts or the time gone): the server decides the reward
      private static function gjCwMgFinish(param1:Boolean) : void
      {
         var _loc2_:String = gjCwMgCode;
         var _loc3_:String = null;
         gjCwMgPlaying = false;
         gjCwMgTimerStop();
         gjCwMgCode = "";
         if(_loc2_ == "")
         {
            return;
         }
         _loc3_ = _loc2_ + "-" + (param1 ? "1" : "0");
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"crew","mgfinish",_loc3_,Main.getHash("crew" + "mgfinish" + _loc3_),"ns"],function(param4:Object):void
         {
            var _loc5_:MovieClip = null;
            if(gjCwMg == null)
            {
               return;
            }
            if(param4 != null && String(param4.status) == "1" && param4.client != null && String(param4.client.r) != "")
            {
               gjCwDone(param4,function(param6:Object):void
               {
                  gjSndReward();
                  if(param6.message)
                  {
                     gjNsInfo(String(param6.message));
                  }
                  gjCwMgQuit();
               });
               return;
            }
            if(param4 != null && String(param4.status) != "1")
            {
               gjCwDone(param4,null);
            }
            _loc5_ = gjNsChild(gjCwMgPanel(),"popupLose") as MovieClip;
            if(_loc5_ == null)
            {
               gjCwMgQuit();
               return;
            }
            _loc5_.addFrameScript(4,gjCwMgLost);
            _loc5_.gotoAndPlay("show");
         });
      }

      private static function gjCwMgLost() : void
      {
         var _loc1_:* = gjNsChild(gjNsChild(gjCwMgPanel(),"popupLose"),"panel");
         gjCwT(_loc1_,"titleTxt","Mission Fail");
         gjCwT(_loc1_,"detailTxt","Sorry, please try again.");
         gjNsButton(gjNsChild(_loc1_,"btnQuit"),gjCwMgQuit,"OK");
         gjCwMgContent();
      }

      // EnergyRefillSystem: the stage's seconds, the end when they run out
      private static function gjCwMgTimerStart() : void
      {
         var _loc1_:* = gjNsChild(gjCwMgPanel(),"timer");
         gjCwMgTimerStop();
         if(gjCwMgLeft <= 0)
         {
            gjCwMgFinish(false);
            return;
         }
         gjNsSetVisible(_loc1_,true);
         gjCwT(gjCwMgPanel(),"timer",gjCwMgLeft + "s");
         gjCwMgTimer = new Timer(1000,gjCwMgLeft);
         gjCwMgTimer.addEventListener(TimerEvent.TIMER,function(param2:TimerEvent):void
         {
            if(gjCwMgLeft > 0)
            {
               --gjCwMgLeft;
            }
            gjCwT(gjCwMgPanel(),"timer",gjCwMgLeft + "s");
         });
         gjCwMgTimer.addEventListener(TimerEvent.TIMER_COMPLETE,function(param3:TimerEvent):void
         {
            gjCwMgTimerStop();
            gjCwMgFinish(false);
         });
         gjCwMgTimer.start();
      }

      private static function gjCwMgTimerStop() : void
      {
         if(gjCwMgTimer != null)
         {
            gjCwMgTimer.stop();
            gjCwMgTimer = null;
         }
      }

      // more time (+10 seconds) or one more heart, for tokens, while a game runs
      private static function gjCwMgBuyTime(... rest) : void
      {
         if(!gjCwMgPlaying)
         {
            gjNsInfo("Please wait for the game to start.");
            return;
         }
         gjCwMgBuy("1");
      }

      private static function gjCwMgBuyHeart(... rest) : void
      {
         if(gjCwMgCode == "")
         {
            gjNsInfo("Please wait for the game to start.");
            return;
         }
         if(gjCwMgHearts >= 3)
         {
            gjNsInfo("Heart is full");
            return;
         }
         gjCwMgBuy("2");
      }

      private static function gjCwMgBuy(param1:String) : void
      {
         var what:String = param1;
         var running:Boolean = gjCwMgTimer != null;
         gjCwMgTimerStop();
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"crew","mgbuy",what,Main.getHash("crew" + "mgbuy" + what),"ns"],function(param2:Object):void
         {
            if(gjCwMg == null)
            {
               return;
            }
            if(param2 != null && String(param2.status) == "1")
            {
               if(param2.update_inventory != null)
               {
                  Main.validateAmfResponse(param2);
               }
               if(what == "1")
               {
                  gjCwMgLeft += 10;
               }
               else
               {
                  ++gjCwMgHearts;
                  gjCwMgHeartsDraw();
               }
            }
            else
            {
               gjNsInfo(param2 != null && param2.error ? String(param2.error) : "That did not go through. Please try again.");
            }
            if(running && gjCwMgPlaying)
            {
               gjCwMgTimerStart();
            }
            gjCwMgContent();
         });
      }

      private static function gjCwMgQuit(... rest) : void
      {
         gjCwMgClose();
         gjCwRefresh();
         gjCwMiniGameCount();
      }

      private static function gjCwMgClose(... rest) : void
      {
         gjCwMgTimerStop();
         gjCwMgPlaying = false;
         gjCwMgCode = "";
         if(gjCwMgHolder != null && gjCwMgHolder.parent != null)
         {
            gjCwMgHolder.parent.removeChild(gjCwMgHolder);
         }
         if(gjCwMg != null)
         {
            gjCwMg.stop();
         }
         gjCwMg = null;
         gjCwMgHolder = null;
      }

      public static function gjNsSpin() : void
      {
         gjNsScreenOpen("SpinMission",gjNsSpinReady);
      }

      private static function gjNsSpinReady(param1:MovieClip) : void
      {
         gjNsSpinMc = param1;
         gjNsSpinView = null;
         gjNsSpinBusy = false;
         gjNsSpinResult = null;
         param1.stop();
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"spin",""],gjNsSpinOnData);
      }

      // SpinMission.onGetData: the panel plays in; its parts exist from frame 9, it stops at 15
      private static function gjNsSpinOnData(param1:Object) : void
      {
         if(gjNsSpinMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Mission Spin is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsSpinView = param1.panel;
         gjNsSpinMc.gotoAndPlay(1);
         if(gjNsScreen != null)
         {
            gjNsScreen.addEventListener(Event.ENTER_FRAME,gjNsSpinIn);
         }
      }

      private static function gjNsSpinIn(param1:Event) : void
      {
         if(gjNsSpinMc == null || gjNsScreen == null)
         {
            return;
         }
         if(gjNsSpinMc.currentFrame >= Math.min(15,gjNsSpinMc.totalFrames))
         {
            gjNsSpinMc.stop();
            gjNsScreen.removeEventListener(Event.ENTER_FRAME,gjNsSpinIn);
            gjNsScreenFit(gjNsSpinMc);
            try
            {
               gjNsSpinShow();
            }
            catch(e:Error)
            {
               gjNsScreenFailed("gjNsSpinShow: " + e.message);
            }
         }
      }

      // SpinMission.initUI
      private static function gjNsSpinShow() : void
      {
         var _loc1_:* = gjNsChild(gjNsSpinMc,"panel");
         var _loc2_:Array = gjNsSpinView.cards is Array ? gjNsSpinView.cards : [];
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         if(_loc1_ == null)
         {
            return;
         }
         if(gjNsChild(_loc1_,"titleTxt") != null)
         {
            gjNsChild(_loc1_,"titleTxt").text = "Grade S Mission Reward";
         }
         gjNsSpinChance();
         for(_loc3_ = 0; _loc3_ < 6; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc1_,"iconMc2_" + _loc3_);
            if(_loc4_ == null)
            {
               continue;
            }
            if(_loc4_ is MovieClip)
            {
               MovieClip(_loc4_).gotoAndStop(1);
            }
            _loc5_ = _loc3_ < _loc2_.length && _loc2_[_loc3_].items is Array ? _loc2_[_loc3_].items[0] : null;
            _loc4_.visible = _loc5_ != null;
            if(_loc5_ != null)
            {
               gjNsItemIcon(_loc4_,_loc5_);
               // currencies show their amount on the icon (Ninja Sage: no "x" count for gold, tokens, xp)
               if(gjNsChild(_loc4_,"amountTxt") != null)
               {
                  gjNsChild(_loc4_,"amountTxt").text = int(_loc5_.n) > 1 ? "x" + int(_loc5_.n) : "";
               }
            }
         }
         gjNsButton(gjNsChild(_loc1_,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(_loc1_,"btnSpin"),gjNsSpinGo);
      }

      private static function gjNsSpinChance() : void
      {
         var _loc1_:* = gjNsChild(gjNsSpinMc,"panel");
         if(gjNsChild(_loc1_,"chanceTxt") != null && gjNsSpinView != null && gjNsSpinView.spin != null)
         {
            gjNsChild(_loc1_,"chanceTxt").text = "Chance: " + int(gjNsSpinView.spin.left) + "/" + int(gjNsSpinView.spin.max);
         }
      }

      // a spin is on its way to the server: a second press must not send a second spin (both were
      // granted but the light showed only the last one: a player report)
      private static var gjNsSpinBusy:Boolean = false;

      private static function gjNsSpinGo(param1:MouseEvent) : void
      {
         if(gjNsSpinBusy || gjNsSpinTimer != null && gjNsSpinTimer.running || gjNsSpinView == null)
         {
            return;
         }
         if(gjNsSpinView.spin != null && int(gjNsSpinView.spin.left) <= 0)
         {
            gjNsInfo("Win more missions today to earn a spin.");
            return;
         }
         gjNsSpinBusy = true;
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"spin","spin","",Main.getHash("spin" + "spin" + ""),""],gjNsSpinStart);
      }

      // SpinMission.startSpin: the light runs round the six prizes, slowing down onto the one won
      private static function gjNsSpinStart(param1:Object) : void
      {
         gjNsSpinBusy = false;
         if(gjNsSpinMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.client == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjNsSpinResult = param1;
         gjNsSpinTimes = gjNsSpinTimeArray(int(param1.client.prize));
         gjNsSpinPos = -1;
         gjNsSpinTick();
      }

      private static function gjNsSpinTick(... rest) : void
      {
         var _loc1_:* = gjNsChild(gjNsSpinMc,"panel");
         var _loc2_:int = 0;
         var _loc3_:* = null;
         if(gjNsSpinTimer != null)
         {
            gjNsSpinTimer.stop();
            gjNsSpinTimer.removeEventListener(TimerEvent.TIMER,gjNsSpinTick);
            gjNsSpinTimer = null;
         }
         if(gjNsSpinMc == null || _loc1_ == null)
         {
            return;
         }
         for(_loc2_ = 0; _loc2_ < 6; _loc2_++)
         {
            _loc3_ = gjNsChild(_loc1_,"iconMc2_" + _loc2_);
            if(_loc3_ is MovieClip)
            {
               MovieClip(_loc3_).gotoAndStop(_loc2_ == gjNsSpinPos ? 2 : 1);
            }
         }
         if(gjNsSpinTimes != null && gjNsSpinTimes.length > 0)
         {
            gjNsSpinPos = (gjNsSpinPos + 1) % 6;
            gjNsSpinTimer = new Timer(Math.max(16,int(gjNsSpinTimes.shift())),1);
            gjNsSpinTimer.addEventListener(TimerEvent.TIMER,gjNsSpinTick);
            gjNsSpinTimer.start();
            return;
         }
         // stopped: the prize, the chances left
         if(gjNsSpinResult != null)
         {
            if(gjNsSpinResult.update_inventory != null)
            {
               Main.validateAmfResponse(gjNsSpinResult);
               gjSndReward();
            }
            if(gjNsSpinResult.panel != null)
            {
               gjNsSpinView = gjNsSpinResult.panel;
               gjNsSpinChance();
            }
            gjNsSpinResult = null;
         }
      }

      // SpinMission.getTimeArray: delays getting longer, ending on the prize after ten laps or more
      // (the light stays on the prize: the last tick lights position length - 1)
      private static function gjNsSpinTimeArray(param1:int) : Array
      {
         var _loc2_:int = 0;
         var _loc3_:Number = 0;
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while((_loc2_ - 1) % 6 != param1 || Math.random() > 0.1 || _loc5_ < 10)
         {
            if((_loc2_ - 1) % 6 == param1)
            {
               _loc5_++;
            }
            _loc3_ += 0.001;
            _loc4_.push(int(1 / _loc3_));
            _loc2_++;
         }
         return _loc4_.reverse();
      }

      // the Ninja Sage screen of a window of App\Game\Ui, where one is ported
      private static function gjNsScreenFor(param1:String) : Boolean
      {
         if(param1 == "spin")
         {
            gjNsSpin();
            return true;
         }
         if(param1 == "welcome")
         {
            gjNsWelcome();
            return true;
         }
         if(param1 == "spending")
         {
            gjNsSpending();
            return true;
         }
         if(param1 == "pass")
         {
            gjPass();
            return true;
         }
         if(param1 == "exotic")
         {
            gjNsExotic();
            return true;
         }
         if(param1 == "gacha" || param1.indexOf("gacha_") == 0)
         {
            gjNsGacha(param1);
            return true;
         }
         if(param1 == "giveaway")
         {
            gjNsGiveaway();
            return true;
         }
         if(param1 == "market")
         {
            gjNsMarket();
            return true;
         }
         if(param1 == "league")
         {
            gjNsPvp();
            return true;
         }
         if(param1 == "dragon_hunt")
         {
            gjNsDragon();
            return true;
         }
         if(param1 == "dragon_gacha")
         {
            gjNsDragonGacha();
            return true;
         }
         if(param1 == "justice")
         {
            gjNsJustice();
            return true;
         }
         if(param1 == "monster")
         {
            gjNsMonster();
            return true;
         }
         if(param1 == "divine")
         {
            gjNsDivine();
            return true;
         }
         if(param1 == "contest")
         {
            gjNsContest();
            return true;
         }
         if(param1 == "chunin")
         {
            gjNsChunin();
            return true;
         }
         if(param1 == "packages")
         {
            gjNsPackages();
            return true;
         }
         if(param1 == "fame")
         {
            gjNsFame();
            return true;
         }
         if(param1 == "encyclopedia")
         {
            gjNsEncy();
            return true;
         }
         if(param1 == "redeem")
         {
            gjNsRedeem();
            return true;
         }
         if(param1 == "arenastat")
         {
            gjNsArenaStat();
            return true;
         }
         if(param1 == "arenapreset")
         {
            gjNsArenaPreset();
            return true;
         }
         if(GJ_NS_SEASON[param1] != null)
         {
            gjNsSeason(param1);
            return true;
         }
         return false;
      }

      // ---- Dragon Hunt (id.ninjasage.features.DragonHunt, DragonHuntDetail, DragonHuntReward; the
      // "dragon_hunt" window of App\Game\Ui, tab "ns"): five dragons, their seven Dragon Balls, a battle
      // in one of three modes fought as 3.3's own sealing battle (gjUiBattle "special") ----
      private static var gjNsDragonMc:MovieClip = null;

      private static var gjNsDragonData:Object = null;

      private static var gjNsDragonSel:int = -1;

      private static var gjNsDragonMode:int = -1;

      private static var gjNsDragonBuy:String = "seal";

      private static var gjNsDragonAmount:int = 1;

      private static var gjNsDragonPage:int = 1;

      // DragonHuntDetail.langArr2 / langArr3, with this server's names
      private static const GJ_NS_DRAGON_HELP:Array = [["Five Dragons Return","Once upon a time, there were five dragons, each born with a different element.\n\nTheir power could destroy the world, so Master Iho imprisoned them on a deserted island.\n\nTwo hundred years later the locks have broken. Capture the dragons and save the world!"],["Use of Dragon Balls","There are 5 sets of seven Dragon Balls, one set for each dragon.\n\nCollect a complete set to challenge that dragon. The battle uses up the set."],["Use of Seal Reel","Dragons are captured with a Seal Reel.\n\nUse it while the dragon's HP is inside the capture range and the dragon becomes your pet."],["How to get Seal Reel","Buy Seal Reels in the dragon's battle page, or win them in the Dragon Gacha."],["Use of Pet Food","Feeding pets with Pet Food raises their maturity points (MP)."],["How to get Pet Food","Fruits and Easter Eggs drop from dragon battles and the Dragon Gacha."]];

      public static function gjNsDragon() : void
      {
         gjNsDragonSel = -1;
         gjNsScreenOpen("DragonHunt",gjNsDragonReady);
      }

      // DragonHunt.initUI / initButton
      private static function gjNsDragonReady(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = null;
         gjNsDragonMc = param1;
         for each(var n:String in ["popupBuyItemMc","popupNoScrollMc","noDragonBallMc","popUpGetReward","bossDetailMc","popupGetMoreMc"])
         {
            if(gjNsChild(param1,n) != null)
            {
               gjNsChild(param1,n).visible = false;
            }
         }
         // fitted to its map picture (its popups lie far wider)
         gjNsScreenFitParts([param1.getChildAt(0)]);
         // DragonHunt.initUI: the boss page's clip has more frames; left playing it loops and
         // rebuilds its parts every round
         if(gjNsPath(param1,"bossDetailMc.panel") is MovieClip)
         {
            MovieClip(gjNsPath(param1,"bossDetailMc.panel")).gotoAndStop(1);
         }
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"detailBtn"),gjNsDragonDetails,"Details");
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsDragonGetMore,"Get Dragon Ball");
         gjNsButton(gjNsChild(param1,"rewardBtn"),gjNsDragonRewards,"Rewards");
         gjNsButton(gjNsChild(param1,"battleBtn"),gjNsDragonBoss,"Battle");
         for(_loc2_ = 0; _loc2_ < 5; _loc2_++)
         {
            _loc3_ = gjNsChild(param1,"battle_" + _loc2_);
            if(!(_loc3_ is MovieClip))
            {
               continue;
            }
            MovieClip(_loc3_).gotoAndStop(_loc2_ == gjNsDragonSel ? 3 : 1);
            if(gjNsPath(_loc3_,"btn.graphicMc") is MovieClip)
            {
               MovieClip(gjNsPath(_loc3_,"btn.graphicMc")).gotoAndStop(_loc2_ + 1);
            }
            MovieClip(_loc3_).buttonMode = true;
            MovieClip(_loc3_).mouseChildren = false;
            if(!_loc3_.hasEventListener(MouseEvent.CLICK))
            {
               _loc3_.addEventListener(MouseEvent.CLICK,gjNsDragonPick);
               _loc3_.addEventListener(MouseEvent.MOUSE_OVER,gjNsDragonHover);
               _loc3_.addEventListener(MouseEvent.MOUSE_OUT,gjNsDragonHover);
            }
         }
         for(_loc2_ = 0; _loc2_ < 7; _loc2_++)
         {
            gjNsSetText(gjNsPath(param1,"dragonBallMc.DBMc_" + _loc2_ + ".DBtxt"),"");
         }
         gjNsDragonLoad();
      }

      private static function gjNsDragonLoad() : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"dragon_hunt","ns"],gjNsDragonOnData);
      }

      private static function gjNsDragonOnData(param1:Object) : void
      {
         var _loc2_:int = 0;
         try
         {
            if(gjNsDragonMc == null || gjNsScreenName != "DragonHunt")
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Dragon Hunt is not available right now.");
               gjNsScreenClose();
               return;
            }
            gjNsDragonData = param1.panel.ns;
            for(_loc2_ = 0; _loc2_ < 5; _loc2_++)
            {
               gjNsSetText(gjNsPath(gjNsDragonMc,"battle_" + _loc2_ + ".btn.graphicMc.enemyName"),String(gjNsDragonData.dragons[_loc2_].name));
            }
            if(gjNsDragonSel >= 0)
            {
               gjNsDragonBalls();
            }
            if(gjNsChild(gjNsDragonMc,"bossDetailMc").visible)
            {
               gjNsDragonBoss(null);
            }
            if(gjNsChild(gjNsDragonMc,"popupBuyItemMc").visible)
            {
               gjNsDragonBuyShow();
            }
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsDragonOnData: " + e.message);
         }
      }

      private static function gjNsDragonHover(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_ != null && _loc2_.currentFrame != 3)
         {
            _loc2_.gotoAndStop(param1.type == MouseEvent.MOUSE_OVER ? 2 : 1);
         }
      }

      // DragonHunt.setSelectedEnemy: the card lit, its seven balls below
      private static function gjNsDragonPick(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         gjNsDragonSel = int(String(param1.currentTarget.name).replace("battle_",""));
         for(_loc2_ = 0; _loc2_ < 5; _loc2_++)
         {
            if(gjNsChild(gjNsDragonMc,"battle_" + _loc2_) is MovieClip)
            {
               MovieClip(gjNsChild(gjNsDragonMc,"battle_" + _loc2_)).gotoAndStop(_loc2_ == gjNsDragonSel ? 3 : 1);
            }
         }
         gjNsDragonBalls();
      }

      private static function gjNsDragonBalls() : void
      {
         var _loc1_:Array = gjNsDragonData != null ? gjNsDragonData.dragons[gjNsDragonSel].balls : [];
         var _loc2_:int = 0;
         var _loc3_:* = null;
         for(_loc2_ = 0; _loc2_ < 7 && _loc2_ < _loc1_.length; _loc2_++)
         {
            _loc3_ = gjNsPath(gjNsDragonMc,"dragonBallMc.DBMc_" + _loc2_);
            gjNsSetText(gjNsChild(_loc3_,"DBtxt"),"x" + int(_loc1_[_loc2_].have));
            gjNsItemIcon(gjNsPath(_loc3_,"iconHolder.DBIcon"),{"code":_loc1_[_loc2_].code,"n":1});
         }
      }

      // DragonHunt.openBossDetail: the dragon, its rewards, the balls it takes, the three modes
      private static function gjNsDragonBoss(param1:MouseEvent) : void
      {
         try
         {
            gjNsDragonBossShow();
         }
         catch(e:Error)
         {
            gjNsReport("gjNsDragonBoss: " + e.message);
         }
      }

      private static function gjNsDragonBossShow() : void
      {
         var _loc2_:* = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:* = null;
         if(gjNsDragonData == null)
         {
            return;
         }
         if(gjNsDragonSel < 0)
         {
            gjNsInfo("Please select an enemy");
            return;
         }
         _loc2_ = gjNsPath(gjNsDragonMc,"bossDetailMc.panel");
         _loc3_ = gjNsDragonData.dragons[gjNsDragonSel];
         gjNsChild(gjNsDragonMc,"bossDetailMc").visible = true;
         _loc5_ = gjNsChild(_loc2_,"detailMc0");
         gjNsSetText(gjNsChild(_loc5_,"nameTxt"),String(_loc3_.name));
         gjNsSetText(gjNsChild(_loc5_,"decTxt"),String(_loc3_.desc));
         gjNsSetText(gjNsPath(_loc5_,"lvMc.lvLow.txt"),String(_loc3_.level[0]));
         gjNsSetText(gjNsPath(_loc5_,"lvMc.lvHigh.txt"),String(_loc3_.level[1]));
         gjNsDragonArt(_loc5_,String(_loc3_.art));
         if(gjNsChild(_loc2_,"detailMc1") != null)
         {
            gjNsChild(_loc2_,"detailMc1").visible = false;
         }
         gjNsSetText(gjNsPath(_loc2_,"goldMc.txt"),String(_loc3_.gold));
         gjNsSetText(gjNsPath(_loc2_,"xpMc.txt"),String(_loc3_.xp));
         for(_loc4_ = 0; _loc4_ < 5; _loc4_++)
         {
            _loc6_ = gjNsChild(_loc2_,"item" + _loc4_);
            if(_loc6_ == null)
            {
               continue;
            }
            _loc6_.visible = _loc4_ < _loc3_.rewards.length;
            if(_loc6_.visible)
            {
               gjNsItemIcon(_loc6_,_loc3_.rewards[_loc4_]);
            }
         }
         for(_loc4_ = 0; _loc4_ < 7; _loc4_++)
         {
            gjNsSetText(gjNsPath(_loc2_,"huntingPassMc.Dbtxt_" + _loc4_),"x1");
            gjNsItemIcon(gjNsPath(_loc2_,"huntingPassMc.Db_" + _loc4_ + ".DBIcon"),{"code":_loc3_.balls[_loc4_].code,"n":1});
         }
         gjNsDragonModes(_loc2_);
         gjNsSetText(gjNsChild(_loc2_,"sushiItemTxt"),String(gjNsDragonData.sushi));
         gjNsSetText(gjNsChild(_loc2_,"scrollItemTxt"),String(gjNsDragonData.seal));
         gjNsDragonAll(_loc2_,"goldTxt",String(gjNsDragonData.gold));
         gjNsDragonAll(_loc2_,"tokenTxt",String(gjNsDragonData.tokens));
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsDragonBossClose);
         gjNsButton(gjNsChild(_loc2_,"sushiBtn"),gjNsDragonBuyOpen);
         gjNsButton(gjNsChild(_loc2_,"scrollBtn"),gjNsDragonBuyOpen);
         gjNsButton(gjNsChild(_loc2_,"convertBtn"),gjNsPayClick);
         gjNsButton(gjNsChild(_loc2_,"getMoreTokenBtn"),gjNsPayClick);
      }

      // the three modes: Hard free, Normal for gold, Easy for tokens
      private static function gjNsDragonModes(param1:*) : void
      {
         var _loc2_:Array = [["Hard Mode","Range of capturable HP: 5%, without capture reminder"],["Normal Mode","Range of capturable HP: 15%, without capture reminder"],["Easy Mode","Range of capturable HP: 25%, with capture reminder"]];
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:* = null;
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            _loc4_ = gjNsChild(param1,"modeMc_" + _loc3_);
            if(_loc4_ == null)
            {
               continue;
            }
            gjNsButton(_loc4_,gjNsDragonModePick);
            if(gjNsPath(_loc4_,"btn.modePicMc") is MovieClip)
            {
               MovieClip(gjNsPath(_loc4_,"btn.modePicMc")).gotoAndStop(_loc3_ + 1);
            }
            gjNsSetText(gjNsChild(_loc4_,"modeTxt"),_loc2_[_loc3_][0]);
            gjNsSetText(gjNsChild(_loc4_,"descTxt"),_loc2_[_loc3_][1]);
            gjNsSetText(gjNsChild(_loc4_,"txt"),"");
            _loc5_ = gjNsChild(_loc4_,"priceMc");
            if(gjNsChild(_loc4_,"freeTxt") != null)
            {
               gjNsChild(_loc4_,"freeTxt").visible = _loc3_ == 0;
            }
            if(_loc5_ == null)
            {
               continue;
            }
            _loc5_.visible = _loc3_ > 0;
            if(gjNsChild(_loc5_,"icon") is MovieClip)
            {
               MovieClip(gjNsChild(_loc5_,"icon")).gotoAndStop(_loc3_ == 1 ? "gold" : "token");
            }
            if(gjNsChild(_loc5_,"price_0") != null)
            {
               gjNsChild(_loc5_,"price_0").visible = _loc3_ == 1;
               gjNsSetText(gjNsChild(_loc5_,"price_0"),String(gjNsDragonData.price.normal));
            }
            if(gjNsChild(_loc5_,"token_0") != null)
            {
               gjNsChild(_loc5_,"token_0").visible = _loc3_ == 2;
               gjNsSetText(gjNsChild(_loc5_,"token_0"),String(gjNsDragonData.price.easy));
            }
         }
      }

      // every text of a name in a clip (the boss page has two gold and two token texts)
      private static function gjNsDragonAll(param1:*, param2:String, param3:String) : void
      {
         var _loc4_:int = 0;
         if(!(param1 is DisplayObjectContainer))
         {
            return;
         }
         for(_loc4_ = 0; _loc4_ < param1.numChildren; _loc4_++)
         {
            if(param1.getChildAt(_loc4_).name == param2)
            {
               gjNsSetText(param1.getChildAt(_loc4_),param3);
            }
         }
      }

      // the dragon in the boss page's picture box (tools/ninjasage/boss_art.py)
      private static function gjNsDragonArt(param1:*, param2:String) : void
      {
         var _loc3_:DisplayObjectContainer = gjNsChild(param1,"bossHolder") as DisplayObjectContainer;
         var _loc4_:* = gjNsChild(param1,"bgMc");
         var _loc5_:MovieClip = null;
         var _loc6_:Rectangle = null;
         if(_loc3_ == null || _loc4_ == null)
         {
            return;
         }
         while(_loc3_.numChildren > 0)
         {
            _loc3_.removeChildAt(0);
         }
         _loc6_ = gjNsRectIn(DisplayObject(_loc4_).getBounds(param1),param1,_loc3_);
         _loc6_.inflate(-_loc6_.width * 0.06,-_loc6_.height * 0.06);
         _loc5_ = new MovieClip();
         _loc3_.addChild(_loc5_);
         gjNsLoadFit(_loc5_,param2,_loc6_);
      }

      private static function gjNsDragonBossClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsDragonMc,"bossDetailMc").visible = false;
      }

      // DragonHunt.checkStartBattle: the balls, a Seal Reel (or fight without one), the price
      private static function gjNsDragonModePick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsDragonData.dragons[gjNsDragonSel];
         var _loc3_:* = gjNsPath(gjNsDragonMc,"noDragonBallMc.panel");
         gjNsDragonMode = int(String(param1.currentTarget.name).replace("modeMc_",""));
         if(_loc2_.ready != true)
         {
            if(_loc3_ == null)
            {
               gjNsInfo("You need all seven Dragon Balls of " + _loc2_.name + ".");
               return;
            }
            gjNsChild(gjNsDragonMc,"noDragonBallMc").visible = true;
            gjNsSetText(gjNsChild(_loc3_,"detailTxt"),"You need all seven Dragon Balls of " + _loc2_.name + " to fight it.\n\nGet them from the Dragon Gacha and Hunting House.");
            gjNsButton(gjNsChild(_loc3_,"okBtn"),gjNsDragonPopClose,"OK");
            gjNsButton(gjNsChild(_loc3_,"btnClose"),gjNsDragonPopClose);
            return;
         }
         if(int(gjNsDragonData.seal) < 1)
         {
            _loc3_ = gjNsPath(gjNsDragonMc,"popupNoScrollMc.panel");
            gjNsChild(gjNsDragonMc,"popupNoScrollMc").visible = true;
            gjNsSetText(gjNsChild(_loc3_,"titleTxt"),"No Seal Reel");
            gjNsSetText(gjNsChild(_loc3_,"detailTxt"),"Without a Seal Reel the dragon cannot be captured. Buy one, or attack anyway?");
            gjNsButton(gjNsChild(_loc3_,"attackBtn"),gjNsDragonFightAsk,"Attack");
            gjNsButton(gjNsChild(_loc3_,"buyScrollBtn"),gjNsDragonBuyOpen,"Buy Scroll");
            gjNsButton(gjNsChild(_loc3_,"btnClose"),gjNsDragonPopClose);
            return;
         }
         gjNsDragonFightAsk(null);
      }

      private static function gjNsDragonPopClose(param1:MouseEvent) : void
      {
         var _loc2_:* = param1.currentTarget.parent;
         if(_loc2_ != null && _loc2_.name == "panel" && _loc2_.parent != null)
         {
            _loc2_ = _loc2_.parent;
         }
         if(_loc2_ != null)
         {
            _loc2_.visible = false;
         }
      }

      private static function gjNsDragonFightAsk(param1:MouseEvent) : void
      {
         gjNsChild(gjNsDragonMc,"popupNoScrollMc").visible = false;
         if(gjNsDragonMode == 1)
         {
            Main.showConfirmation("Fight in Normal Mode for " + gjNsDragonData.price.normal + " gold?",gjNsDragonFight,gjDealsNothing);
         }
         else if(gjNsDragonMode == 2)
         {
            Main.showConfirmation("Fight in Easy Mode for " + gjNsDragonData.price.easy + " tokens?",gjNsDragonFight,gjDealsNothing);
         }
         else
         {
            gjNsDragonFight();
         }
      }

      private static function gjNsDragonFight(... rest) : void
      {
         gjNsDragonAct("fight",gjNsDragonSel + "." + gjNsDragonMode);
      }

      private static function gjNsDragonAct(param1:String, param2:String) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"dragon_hunt",param1,param2,Main.getHash("dragon_hunt" + param1 + param2),"ns"],gjNsDragonOnAct);
      }

      private static function gjNsDragonOnAct(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            // DragonHunt.onBuyMaterial says so itself, without 3.3's reward popup
            param1.update_inventory.showPopup = false;
            Main.validateAmfResponse(param1);
         }
         if(param1.battle != null)
         {
            // DragonHunt.onStartEventAmf: the panel closes and the battle starts
            gjNsScreenClose();
            gjUiBattle(param1.battle);
            return;
         }
         if(param1.update_inventory != null && param1.update_inventory.add_item_id is Array && param1.update_inventory.add_item_id.length > 0)
         {
            gjSndReward();
            gjNsInfo(gjNsDragonAmount + " Material bought!");
         }
         gjNsDragonOnData(param1);
      }

      // DragonHunt.openBuyMaterial: Seal Reels or Futomaki Sushi, 10 tokens each
      private static function gjNsDragonBuyOpen(param1:MouseEvent) : void
      {
         gjNsDragonBuy = param1.currentTarget.name == "sushiBtn" ? "sushi" : "seal";
         gjNsDragonAmount = 1;
         gjNsChild(gjNsDragonMc,"popupNoScrollMc").visible = false;
         gjNsChild(gjNsDragonMc,"popupBuyItemMc").visible = true;
         gjNsDragonBuyShow();
      }

      private static function gjNsDragonBuyShow() : void
      {
         var _loc1_:* = gjNsPath(gjNsDragonMc,"popupBuyItemMc.panel");
         var _loc2_:* = gjNsChild(_loc1_,"displayHolder");
         gjNsSetText(gjNsChild(_loc1_,"titleTxt"),"Dragon Hunt Material");
         gjNsSetText(gjNsChild(_loc1_,"itemNameTxt"),gjNsDragonBuy == "sushi" ? "Futomaki Sushi" : "Seal Reel");
         gjNsSetText(gjNsChild(_loc1_,"goldTxt"),String(gjNsDragonData.gold));
         gjNsSetText(gjNsChild(_loc1_,"tokenTxt"),String(gjNsDragonData.tokens));
         gjNsSetText(gjNsChild(_loc1_,"numTxt"),String(gjNsDragonAmount));
         gjNsSetText(gjNsPath(_loc1_,"TokenCost.txt_token"),String(gjNsDragonAmount * int(gjNsDragonData.price.item)));
         gjNsItemIcon(_loc2_,{"code":(gjNsDragonBuy == "sushi" ? "item92" : "item774"),"n":1});
         gjNsButton(gjNsChild(_loc1_,"buyBtn"),gjNsDragonBuyGo);
         gjNsButton(gjNsChild(_loc1_,"btnNext"),gjNsDragonBuyAmount);
         gjNsButton(gjNsChild(_loc1_,"btnPrev"),gjNsDragonBuyAmount);
         gjNsButton(gjNsChild(_loc1_,"btnClose"),gjNsDragonPopClose);
         gjNsButton(gjNsChild(_loc1_,"convertBtn"),gjNsPayClick);
         gjNsButton(gjNsChild(_loc1_,"getMoreTokenBtn"),gjNsPayClick);
      }

      private static function gjNsDragonBuyAmount(param1:MouseEvent) : void
      {
         if(param1.currentTarget.name == "btnNext" && gjNsDragonAmount < 99)
         {
            ++gjNsDragonAmount;
         }
         else if(param1.currentTarget.name == "btnPrev" && gjNsDragonAmount > 1)
         {
            --gjNsDragonAmount;
         }
         gjNsDragonBuyShow();
      }

      private static function gjNsDragonBuyGo(param1:MouseEvent) : void
      {
         gjNsDragonAct("buy",gjNsDragonBuy + "." + gjNsDragonAmount);
      }

      // DragonHunt.openResource: where Dragon Balls come from (the ones this server has)
      private static function gjNsDragonGetMore(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsPath(gjNsDragonMc,"popupGetMoreMc.panel");
         gjNsChild(gjNsDragonMc,"popupGetMoreMc").visible = true;
         gjNsSetText(gjNsChild(_loc2_,"titleTxt"),"Get Dragon Ball");
         if(gjNsChild(_loc2_,"popup_chart") != null)
         {
            gjNsChild(_loc2_,"popup_chart").visible = false;
         }
         gjNsButton(gjNsChild(_loc2_,"geshaponBtn"),gjNsDragonToGacha,"Dragon Gacha");
         gjNsButton(gjNsChild(_loc2_,"huntingHouseBtn"),gjNsDragonToHunting,"Hunting House");
         gjNsButton(gjNsChild(_loc2_,"askFriendBtn"),gjNsDragonToEvents,"Events");
         for each(var b:String in ["postBtn","freeGiftBtn","dailyTaskBtn","hintsBtn"])
         {
            if(gjNsChild(_loc2_,b) != null)
            {
               gjNsChild(_loc2_,b).visible = false;
            }
         }
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsDragonPopClose);
      }

      private static function gjNsDragonToGacha(param1:MouseEvent) : void
      {
         gjNsDragonGacha();
      }

      private static function gjNsDragonToEvents(param1:MouseEvent) : void
      {
         gjNsEventMenu();
      }

      private static function gjNsDragonToHunting(param1:MouseEvent) : void
      {
         gjNsScreenClose();
         Panel.getInstance().show("hunting_house2");
      }

      // DragonHuntDetail: six pages of how it works
      private static function gjNsDragonDetails(param1:MouseEvent) : void
      {
         gjNsDragonPage = 1;
         gjNsScreenOpen("DragonHuntDetail",gjNsDragonDetailReady);
      }

      private static function gjNsDragonDetailReady(param1:MovieClip) : void
      {
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsDragonBack);
         gjNsButton(gjNsChild(param1,"btnNextPage"),gjNsDragonDetailTurn);
         gjNsButton(gjNsChild(param1,"btnPrevPage"),gjNsDragonDetailTurn);
         gjNsDragonDetailShow(param1);
      }

      private static function gjNsDragonDetailShow(param1:*) : void
      {
         var _loc2_:* = gjNsPath(param1,"detailPage.detailPage");
         gjNsSetText(gjNsChild(param1,"titleTxt"),"Details");
         gjNsSetText(gjNsChild(param1,"subTitleTxt"),GJ_NS_DRAGON_HELP[gjNsDragonPage - 1][0]);
         gjNsSetText(gjNsChild(param1,"pageTxt"),gjNsDragonPage + " / " + GJ_NS_DRAGON_HELP.length);
         if(_loc2_ is MovieClip)
         {
            MovieClip(_loc2_).gotoAndStop(gjNsDragonPage);
         }
         gjNsSetText(gjNsChild(_loc2_,"PageDetailTxt"),GJ_NS_DRAGON_HELP[gjNsDragonPage - 1][1]);
         gjNsChild(param1,"btnNextPage").visible = gjNsDragonPage < GJ_NS_DRAGON_HELP.length;
         gjNsChild(param1,"btnPrevPage").visible = gjNsDragonPage > 1;
      }

      private static function gjNsDragonDetailTurn(param1:MouseEvent) : void
      {
         if(param1.currentTarget.name == "btnNextPage" && gjNsDragonPage < GJ_NS_DRAGON_HELP.length)
         {
            ++gjNsDragonPage;
         }
         else if(param1.currentTarget.name == "btnPrevPage" && gjNsDragonPage > 1)
         {
            --gjNsDragonPage;
         }
         gjNsDragonDetailShow(param1.currentTarget.parent);
      }

      // DragonHuntReward: the dragon pets by rank (Pet Combination opens it too, with its own ranks)
      private static var gjNsRewardRanks:Object = null;

      private static var gjNsRewardBack:Function = null;

      private static function gjNsDragonRewards(param1:MouseEvent) : void
      {
         gjNsRewardRanks = null;
         gjNsRewardBack = null;
         gjNsScreenOpen("DragonHuntReward",gjNsDragonRewardReady);
      }

      private static function gjNsDragonRewardReady(param1:MovieClip) : void
      {
         var _loc2_:Array = ["rank_i","rank_ii","rank_iii","rank_iv"];
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:* = null;
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsDragonBack);
         for(_loc3_ = 0; _loc3_ < 4; _loc3_++)
         {
            _loc5_ = gjNsRewardRanks != null ? (gjNsRewardRanks[_loc2_[_loc3_]] is Array ? gjNsRewardRanks[_loc2_[_loc3_]] : []) : (gjNsDragonData != null && gjNsDragonData.pets[_loc2_[_loc3_]] is Array ? gjNsDragonData.pets[_loc2_[_loc3_]] : []);
            _loc6_ = gjNsRewardRow(param1,_loc3_ + 1,_loc5_.length);
            for(_loc4_ = 0; _loc4_ < _loc6_.length; _loc4_++)
            {
               _loc6_[_loc4_].visible = _loc4_ < _loc5_.length;
               if(_loc6_[_loc4_].visible)
               {
                  gjNsItemIcon(_loc6_[_loc4_],_loc5_[_loc4_]);
               }
            }
         }
      }

      // the slots of one rank row (IconMc<row>_N). A rank with more dragons than slots (3.3 has
      // nine basic ones, the art six) gets that many, smaller and evenly spread over the row; the
      // extra slots are pictures of an empty one.
      private static function gjNsRewardRow(param1:MovieClip, param2:int, param3:int) : Array
      {
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         var _loc6_:DisplayObject = null;
         var _loc7_:Rectangle = null;
         var _loc8_:Rectangle = null;
         var _loc9_:Rectangle = null;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:BitmapData = null;
         var _loc13_:Sprite = null;
         var _loc14_:DisplayObject = null;
         for(_loc5_ = 0; gjNsChild(param1,"IconMc" + param2 + "_" + _loc5_) != null; _loc5_++)
         {
            _loc4_.push(gjNsChild(param1,"IconMc" + param2 + "_" + _loc5_));
         }
         if(param3 <= _loc4_.length || _loc4_.length < 2)
         {
            return _loc4_;
         }
         _loc6_ = _loc4_[0];
         _loc7_ = _loc6_.getBounds(_loc6_.parent);
         _loc8_ = DisplayObject(_loc4_[_loc4_.length - 1]).getBounds(_loc6_.parent);
         _loc9_ = _loc6_.getBounds(_loc6_);
         if(gjCanDraw())
         {
            _loc12_ = new BitmapData(Math.max(1,Math.ceil(_loc7_.width)),Math.max(1,Math.ceil(_loc7_.height)),true,0);
            _loc12_.draw(_loc6_,new Matrix(_loc6_.scaleX,0,0,_loc6_.scaleY,-_loc9_.x * _loc6_.scaleX,-_loc9_.y * _loc6_.scaleY));
         }
         _loc10_ = (_loc8_.right - _loc7_.left) / param3;
         _loc11_ = Math.min(1,_loc10_ * 0.94 / _loc7_.width);
         for(_loc5_ = 0; _loc5_ < param3; _loc5_++)
         {
            if(_loc5_ >= _loc4_.length)
            {
               // a picture of an empty slot; without BitmapData.draw a new copy of the slot, or a box
               _loc14_ = _loc12_ == null ? gjCloneOf(_loc6_) : null;
               if(_loc14_ is MovieClip)
               {
                  _loc6_.parent.addChild(_loc14_);
                  _loc4_.push(_loc14_);
               }
               else
               {
                  _loc13_ = new Sprite();
                  if(_loc12_ != null)
                  {
                     _loc13_.addChild(new Bitmap(_loc12_,"auto",true));
                  }
                  else
                  {
                     _loc13_.graphics.lineStyle(1.5,16777215,0.45);
                     _loc13_.graphics.beginFill(0,0.35);
                     _loc13_.graphics.drawRoundRect(0,0,_loc7_.width,_loc7_.height,Math.min(_loc7_.width,_loc7_.height) * 0.18,Math.min(_loc7_.width,_loc7_.height) * 0.18);
                     _loc13_.graphics.endFill();
                  }
                  _loc6_.parent.addChild(_loc13_);
                  _loc4_.push(_loc13_);
               }
            }
            _loc14_ = _loc4_[_loc5_];
            _loc14_.scaleX = _loc14_ is Sprite && !(_loc14_ is MovieClip) ? _loc11_ : _loc6_.scaleX * _loc11_;
            _loc14_.scaleY = _loc14_ is Sprite && !(_loc14_ is MovieClip) ? _loc11_ : _loc6_.scaleY * _loc11_;
            _loc9_ = _loc14_.getBounds(_loc6_.parent);
            _loc14_.x += _loc7_.left + _loc5_ * _loc10_ + (_loc10_ - _loc9_.width) / 2 - _loc9_.x;
            _loc14_.y += _loc7_.top + (_loc7_.height - _loc9_.height) / 2 - _loc9_.y;
         }
         return _loc4_;
      }

      private static function gjNsDragonBack(param1:MouseEvent) : void
      {
         var _loc2_:Function = gjNsRewardBack;
         gjNsRewardRanks = null;
         gjNsRewardBack = null;
         if(_loc2_ != null)
         {
            _loc2_();
            return;
         }
         gjNsDragon();
      }

      // ---- Dragon Gacha (id.ninjasage.features.DragonGacha; the "dragon_gacha" window): draws for
      // Dragon Coins or tokens, three prize lists, the global history ----
      private static var gjNsDGachaMc:* = null;

      private static var gjNsDGachaData:Object = null;

      private static var gjNsDGachaPages:Array = [1,1,1,1];

      private static const GJ_NS_DGACHA_ARGS:Object = {
         "ticket_1Btn":"coins.1",
         "ticket_2Btn":"coins.2",
         "token_1Btn":"tokens.1",
         "token_2Btn":"tokens.2",
         "token_6Btn":"tokens.6"
      };

      public static function gjNsDragonGacha(... rest) : void
      {
         gjNsScreenOpen("DragonGacha",gjNsDGachaReady);
      }

      private static function gjNsDGachaReady(param1:MovieClip) : void
      {
         var _loc2_:* = gjNsChild(param1,"panelMC");
         var _loc3_:int = 0;
         gjNsDGachaMc = _loc2_;
         // fitted to its board (its background and popups lie far wider)
         gjNsScreenFitParts([gjNsChild(_loc2_,"titleTxt"),gjNsChild(_loc2_,"btnClose"),gjNsChild(_loc2_,"List_0"),gjNsChild(_loc2_,"List_2"),gjNsChild(_loc2_,"token_1Btn"),gjNsChild(_loc2_,"historyBtn"),_loc2_.getChildAt(2)]);
         for each(var n:String in ["popupPrizeListMC","popupWorldHistoryMC","popUpGetReward"])
         {
            if(gjNsChild(_loc2_,n) != null)
            {
               gjNsChild(_loc2_,n).visible = false;
            }
         }
         if(gjNsChild(_loc2_,"popUpGetReward") is MovieClip)
         {
            MovieClip(gjNsChild(_loc2_,"popUpGetReward")).gotoAndStop(1);
         }
         gjNsSetText(gjNsChild(_loc2_,"titleTxt"),"Dragon Gacha Draw");
         gjNsSetText(gjNsChild(_loc2_,"dateTxt"),"Permanent Feature");
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(_loc2_,"getMoreBtn"),gjNsPayClick,"Get More");
         gjNsButton(gjNsChild(_loc2_,"historyBtn"),gjNsDGachaHistory,"Global History");
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            gjNsButton(gjNsPath(_loc2_,"List_" + _loc3_ + ".btn_change_icon" + _loc3_),gjNsDGachaPrizes);
         }
         gjNsDGachaButtons(false);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"dragon_gacha","ns"],gjNsDGachaOnData);
      }

      private static function gjNsDGachaOnData(param1:Object) : void
      {
         if(gjNsDGachaMc == null || gjNsScreenName != "DragonGacha")
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Dragon Gacha is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsDGachaData = param1.panel.ns;
         gjNsSetText(gjNsChild(gjNsDGachaMc,"tokenTxt"),String(gjNsDGachaData.tokens));
         gjNsSetText(gjNsChild(gjNsDGachaMc,"IconTxt"),String(gjNsDGachaData.coins));
         gjNsDGachaButtons(true);
      }

      // DragonGacha.gachaButtonHandler: the prices on the buttons; off while a draw is out
      private static function gjNsDGachaButtons(param1:Boolean) : void
      {
         var _loc2_:Array = gjNsDGachaData != null ? gjNsDGachaData.price_coins : [1,2];
         var _loc3_:Array = gjNsDGachaData != null ? gjNsDGachaData.price_tokens : [25,50,125];
         var _loc4_:Object = {
            "ticket_1Btn":_loc2_[0],
            "ticket_2Btn":_loc2_[1],
            "token_1Btn":_loc3_[0],
            "token_2Btn":_loc3_[1],
            "token_6Btn":_loc3_[2]
         };
         for(var b:String in _loc4_)
         {
            gjNsButton(gjNsChild(gjNsDGachaMc,b),param1 ? gjNsDGachaDraw : null,String(_loc4_[b]));
            if(!param1 && gjNsChild(gjNsDGachaMc,b) != null)
            {
               gjNsChild(gjNsDGachaMc,b).filters = [new ColorMatrixFilter([0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0,0,0,1,0])];
            }
         }
      }

      private static function gjNsDGachaDraw(param1:MouseEvent) : void
      {
         var _loc2_:String = String(GJ_NS_DGACHA_ARGS[param1.currentTarget.name]);
         gjNsDGachaButtons(false);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"dragon_gacha","draw",_loc2_,Main.getHash("dragon_gacha" + "draw" + _loc2_),"ns"],gjNsDGachaOnDraw);
      }

      // DragonGacha.getGachaRewardsRes: the prizes popup, new balances, buttons back on
      private static function gjNsDGachaOnDraw(param1:Object) : void
      {
         if(gjNsDGachaMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            gjNsDGachaButtons(true);
            return;
         }
         try
         {
            if(param1.update_inventory != null)
            {
               // the prizes show in the screen's own popup, not 3.3's reward popup as well
               param1.update_inventory.showPopup = false;
               Main.validateAmfResponse(param1);
               gjSndReward();
            }
            gjNsDGachaOnData(param1);
            if(param1.client != null && param1.client.rewards is Array)
            {
               gjNsDGachaShowWin(param1.client.rewards);
            }
         }
         catch(e:Error)
         {
            gjNsReport("gjNsDGachaOnDraw: " + e.message + " " + e.getStackTrace());
            gjNsDGachaButtons(true);
         }
      }

      // DragonGacha.playGetRewardAnimation: frame "one" or "six" of the popup
      private static function gjNsDGachaShowWin(param1:Array) : void
      {
         var _loc2_:MovieClip = gjNsChild(gjNsDGachaMc,"popUpGetReward") as MovieClip;
         var _loc3_:* = gjNsChild(_loc2_,"panelMC");
         var _loc4_:int = 0;
         var _loc5_:* = null;
         if(_loc2_ == null || _loc3_ == null)
         {
            return;
         }
         _loc2_.visible = true;
         if(_loc3_ is MovieClip)
         {
            MovieClip(_loc3_).gotoAndStop(param1.length > 1 ? "six" : "one");
         }
         gjNsSetText(gjNsChild(_loc3_,"titleTxt"),"Congratulations");
         for(_loc4_ = 0; _loc4_ < 6; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc3_,"IconMC" + _loc4_);
            if(_loc5_ == null)
            {
               continue;
            }
            _loc5_.visible = _loc4_ < param1.length;
            if(_loc5_.visible)
            {
               gjNsItemIcon(_loc5_,param1[_loc4_]);
            }
         }
         gjNsButton(gjNsChild(_loc3_,"btnOk"),gjNsDGachaWinClose,"OK");
         if(gjNsChild(_loc2_,"bg") != null)
         {
            gjNsChild(_loc2_,"bg").addEventListener(MouseEvent.CLICK,gjNsDGachaWinClose);
         }
         _loc2_.addFrameScript(13,function():void
         {
            _loc2_.stop();
         });
         _loc2_.gotoAndPlay(1);
      }

      private static function gjNsDGachaWinClose(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = gjNsChild(gjNsDGachaMc,"popUpGetReward") as MovieClip;
         if(_loc2_ != null)
         {
            _loc2_.visible = false;
            _loc2_.gotoAndStop(1);
         }
      }

      // DragonGacha.showPrizeList: three lists, twelve a page
      private static function gjNsDGachaPrizes(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsPath(gjNsDGachaMc,"popupPrizeListMC.panelMC");
         if(_loc2_ == null || gjNsDGachaData == null)
         {
            return;
         }
         gjNsChild(gjNsDGachaMc,"popupPrizeListMC").visible = true;
         gjNsDGachaPages[0] = gjNsDGachaPages[1] = gjNsDGachaPages[2] = 1;
         gjNsSetText(gjNsChild(_loc2_,"titleTxt"),"Reward List");
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsDGachaPrizesClose);
         for each(var b:String in ["rank1PrevBtn","rank1NextBtn","rank2PrevBtn","rank2NextBtn","rank3PrevBtn","rank3NextBtn"])
         {
            gjNsButton(gjNsChild(_loc2_,b),gjNsDGachaPrizePage);
         }
         gjNsDGachaPrizeList();
      }

      private static function gjNsDGachaPrizeList() : void
      {
         var _loc1_:* = gjNsPath(gjNsDGachaMc,"popupPrizeListMC.panelMC");
         var _loc2_:Array = [gjNsDGachaData.top,gjNsDGachaData.mid,gjNsDGachaData.common];
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            for(_loc4_ = 0; _loc4_ < 12; _loc4_++)
            {
               _loc5_ = (gjNsDGachaPages[_loc3_] - 1) * 12 + _loc4_;
               gjNsGachaPrize(gjNsChild(_loc1_,"IconMc" + _loc3_ + "_" + _loc4_),_loc5_ < _loc2_[_loc3_].length ? _loc2_[_loc3_][_loc5_] : null);
            }
            // DragonGacha.updatePageNumber
            gjNsChild(_loc1_,"rank" + (_loc3_ + 1) + "PrevBtn").visible = gjNsDGachaPages[_loc3_] > 1;
            gjNsChild(_loc1_,"rank" + (_loc3_ + 1) + "NextBtn").visible = gjNsDGachaPages[_loc3_] < Math.ceil(_loc2_[_loc3_].length / 12);
         }
      }

      private static function gjNsDGachaPrizePage(param1:MouseEvent) : void
      {
         var _loc2_:String = String(param1.currentTarget.name);
         var _loc3_:int = int(_loc2_.charAt(4)) - 1;
         var _loc4_:Array = [gjNsDGachaData.top,gjNsDGachaData.mid,gjNsDGachaData.common][_loc3_];
         if(_loc2_.indexOf("Next") > 0 && gjNsDGachaPages[_loc3_] < Math.ceil(_loc4_.length / 12))
         {
            ++gjNsDGachaPages[_loc3_];
         }
         else if(_loc2_.indexOf("Prev") > 0 && gjNsDGachaPages[_loc3_] > 1)
         {
            --gjNsDGachaPages[_loc3_];
         }
         gjNsDGachaPrizeList();
      }

      private static function gjNsDGachaPrizesClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsDGachaMc,"popupPrizeListMC").visible = false;
      }

      // DragonGacha.initHistory: seven a page
      private static function gjNsDGachaHistory(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsPath(gjNsDGachaMc,"popupWorldHistoryMC.panelMC");
         if(_loc2_ == null || gjNsDGachaData == null)
         {
            return;
         }
         gjNsChild(gjNsDGachaMc,"popupWorldHistoryMC").visible = true;
         gjNsDGachaPages[3] = 1;
         gjNsSetText(gjNsChild(_loc2_,"titleTxt"),"Global Prize History");
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsDGachaHistoryClose);
         gjNsButton(gjNsChild(_loc2_,"btn_next"),gjNsDGachaHistoryPage);
         gjNsButton(gjNsChild(_loc2_,"btn_prev"),gjNsDGachaHistoryPage);
         gjNsDGachaHistoryList();
      }

      private static function gjNsDGachaHistoryList() : void
      {
         var _loc1_:* = gjNsPath(gjNsDGachaMc,"popupWorldHistoryMC.panelMC");
         var _loc2_:Array = gjNsDGachaData.global is Array ? gjNsDGachaData.global : [];
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         for(_loc3_ = 0; _loc3_ < 7; _loc3_++)
         {
            _loc4_ = (gjNsDGachaPages[3] - 1) * 7 + _loc3_;
            _loc5_ = gjNsChild(_loc1_,"item_" + _loc3_);
            if(_loc5_ == null)
            {
               continue;
            }
            _loc5_.visible = _loc4_ < _loc2_.length;
            if(!_loc5_.visible)
            {
               continue;
            }
            _loc6_ = _loc2_[_loc4_];
            gjNsSetText(gjNsChild(_loc5_,"rankTxt"),String(_loc4_ + 1));
            gjNsSetText(gjNsChild(_loc5_,"nameTxt"),"[" + _loc6_.id + "] " + _loc6_.name);
            gjNsSetText(gjNsChild(_loc5_,"levelTxt"),int(_loc6_.level) > 0 ? String(_loc6_.level) : "-");
            gjNsSetText(gjNsChild(_loc5_,"detailTxt"),String(_loc6_.at));
            gjNsItemIcon(gjNsChild(_loc5_,"iconMC"),_loc6_.reward);
         }
         gjNsSetText(gjNsChild(_loc1_,"pageTxt"),gjNsDGachaPages[3] + "/" + Math.max(1,Math.ceil(_loc2_.length / 7)));
      }

      private static function gjNsDGachaHistoryPage(param1:MouseEvent) : void
      {
         var _loc2_:Array = gjNsDGachaData.global is Array ? gjNsDGachaData.global : [];
         if(param1.currentTarget.name == "btn_next" && gjNsDGachaPages[3] < Math.ceil(_loc2_.length / 7))
         {
            ++gjNsDGachaPages[3];
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsDGachaPages[3] > 1)
         {
            --gjNsDGachaPages[3];
         }
         gjNsDGachaHistoryList();
      }

      private static function gjNsDGachaHistoryClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsDGachaMc,"popupWorldHistoryMC").visible = false;
      }

      // ---- Justice Badge (id.ninjasage.features.JusticeBadge; the "justice" window of App\Game\Ui):
      // the Eudemon Garden's Justice Badges exchanged for XP, gold, TP or SS ----
      private static var gjNsJusticeMc:MovieClip = null;

      private static var gjNsJusticeData:Object = null;

      private static var gjNsJusticePick:int = -1;

      public static function gjNsJustice(... rest) : void
      {
         gjNsJusticeData = null;
         gjNsScreenOpen("JusticeBadge",gjNsJusticeReady);
      }

      private static function gjNsJusticeReady(param1:MovieClip) : void
      {
         gjNsJusticeMc = param1;
         gjNsButton(gjNsChild(param1,"closeBtn"),gjNsScreenClose);
         // its rules with this server's sources (Ninja Sage names its Moyai missions too)
         gjNsSetText(gjNsChild(param1,"descTxt"),"You can get a Justice Badge after you win a battle in the Hunting House or the Eudemon Garden.\n\nRules:\n- 15 Justice Badges are guaranteed daily\n- Lower chance to drop a badge after the first 15");
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"justice","ns"],gjNsJusticeOnData);
      }

      // JusticeBadge.initUI: the badges owned, a row per reward with its price
      private static function gjNsJusticeOnData(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:* = null;
         if(gjNsJusticeMc == null || gjNsScreenName != "JusticeBadge")
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Justice Badge is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsJusticeData = param1.panel.ns;
         gjNsSetText(gjNsChild(gjNsJusticeMc,"ownedTxt"),"x" + int(gjNsJusticeData.badges));
         gjNsSetText(gjNsChild(gjNsJusticeMc,"endTxt"),String(gjNsJusticeData.end));
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            _loc3_ = gjNsJusticeData.rows[_loc2_];
            gjNsSetText(gjNsChild(gjNsJusticeMc,"priceTxt_" + _loc2_),"x" + int(_loc3_.price));
            gjNsSetText(gjNsChild(gjNsJusticeMc,"rewardTxt_" + _loc2_),String(_loc3_.label));
            _loc4_ = gjNsChild(gjNsJusticeMc,"exchangeBtn_" + _loc2_);
            gjNsButton(_loc4_,int(gjNsJusticeData.badges) >= int(_loc3_.price) ? gjNsJusticeAsk : null,"Exchange");
            if(_loc4_ != null && int(gjNsJusticeData.badges) < int(_loc3_.price))
            {
               _loc4_.filters = [new ColorMatrixFilter([0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0,0,0,1,0])];
            }
         }
      }

      // JusticeBadge.exchangeConfirmation
      private static function gjNsJusticeAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         gjNsJusticePick = int(String(param1.currentTarget.name).replace("exchangeBtn_",""));
         _loc2_ = gjNsJusticeData.rows[gjNsJusticePick];
         Main.showConfirmation("Are you sure that you want to exchange " + _loc2_.label + " for " + _loc2_.price + " Justice Badge?",gjNsJusticeGo,gjDealsNothing);
      }

      private static function gjNsJusticeGo(... rest) : void
      {
         var _loc1_:String = String(gjNsJusticePick);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"justice","exchange",_loc1_,Main.getHash("justice" + "exchange" + _loc1_),"ns"],gjNsJusticeOnAct);
      }

      // JusticeBadge.onExchangeBadge: the reward popup (3.3's), the new count
      private static function gjNsJusticeOnAct(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         gjNsJusticeOnData(param1);
      }

      // ---- Monster Hunter (id.ninjasage.features.MonsterHunter; the "monster" window of App\Game\Ui,
      // tab "ns"): the day's mysterious boss, energy for ten battles a day, Ninja Sage's reward slots;
      // its Material Market button opens 3.3's Material House, where the materials forge ----
      private static var gjNsMonsterMc:MovieClip = null;

      private static var gjNsMonsterData:Object = null;

      public static function gjNsMonster(... rest) : void
      {
         gjNsMonsterData = null;
         gjNsScreenOpen("MonsterHunter",gjNsMonsterReady);
      }

      // MonsterHunter.initUI: its parts are one panelMC deeper
      private static function gjNsMonsterReady(param1:MovieClip) : void
      {
         gjNsMonsterMc = gjNsChild(param1,"panelMC") as MovieClip;
         if(gjNsMonsterMc == null)
         {
            gjNsScreenFailed("no panelMC.panelMC");
            return;
         }
         gjNsButton(gjNsChild(gjNsMonsterMc,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(gjNsMonsterMc,"convertBtn"),gjNsPayClick);
         gjNsButton(gjNsChild(gjNsMonsterMc,"getMoreBtn"),gjNsPayClick);
         gjNsButton(gjNsChild(gjNsMonsterMc,"goBattleBtn"),gjNsMonsterFight);
         gjNsButton(gjNsChild(gjNsMonsterMc,"materialMarketBtn"),gjNsMonsterMarket);
         gjNsSetText(gjNsChild(gjNsMonsterMc,"teamMemberTxt"),Main.getRecruitedFriends().length + "/2");
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"monster","ns"],gjNsMonsterOnData);
      }

      private static function gjNsMonsterOnData(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:DisplayObjectContainer = null;
         var _loc6_:MovieClip = null;
         if(gjNsMonsterMc == null || gjNsScreenName != "MonsterHunter")
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Monster Hunter is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsMonsterData = _loc2_ = param1.panel.ns;
         gjNsSetText(gjNsPath(gjNsMonsterMc,"lvMc.lvLow.txt"),String(_loc2_.level[0]));
         gjNsSetText(gjNsPath(gjNsMonsterMc,"lvMc.lvHigh.txt"),String(_loc2_.level[1]));
         gjNsSetText(gjNsChild(gjNsMonsterMc,"detailGoldTxt"),String(_loc2_.gold));
         gjNsSetText(gjNsChild(gjNsMonsterMc,"detailXpTxt"),String(_loc2_.xp));
         gjNsSetText(gjNsChild(gjNsMonsterMc,"goldTxt"),String(_loc2_.gold_now));
         gjNsSetText(gjNsChild(gjNsMonsterMc,"tokenTxt"),String(_loc2_.tokens));
         gjNsSetText(gjNsChild(gjNsMonsterMc,"energyTxt"),_loc2_.energy + "/" + _loc2_.max);
         // Ninja Sage: energy / 97 (its bar's full width)
         if(gjNsChild(gjNsMonsterMc,"EnergyProcessBar") != null)
         {
            gjNsChild(gjNsMonsterMc,"EnergyProcessBar").scaleX = Number(_loc2_.energy) / (Number(_loc2_.max) * 0.97);
         }
         for(_loc3_ = 0; _loc3_ < 4; _loc3_++)
         {
            _loc4_ = gjNsChild(gjNsMonsterMc,"rewardItem" + _loc3_);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc4_.visible = _loc3_ < _loc2_.rewards.length;
            if(_loc4_.visible)
            {
               gjNsItemIcon(_loc4_,_loc2_.rewards[_loc3_]);
               Main.showDynamicTooltip(_loc4_,"<font size='14'>" + String(_loc2_.rewards[_loc3_].name) + "</font>");
            }
         }
         // MonsterHunter.loadMonsterIcon: the boss standing in the picture, its feet on enemyHolder
         _loc5_ = gjNsChild(gjNsMonsterMc,"enemyHolder") as DisplayObjectContainer;
         if(_loc5_ != null && _loc5_.getChildByName(String(_loc2_.boss.id)) == null)
         {
            while(_loc5_.numChildren > 0)
            {
               _loc5_.removeChildAt(0);
            }
            _loc6_ = new MovieClip();
            _loc6_.name = String(_loc2_.boss.id);
            _loc5_.addChild(_loc6_);
            gjNsLoadFit(_loc6_,String(_loc2_.boss.art),new Rectangle(-130,-190,260,190));
            Main.showDynamicTooltip(_loc5_,"<font size='14'>Today's boss: " + String(_loc2_.boss.name) + "</font>");
         }
      }

      // MonsterHunter.startEventFight: the server takes the energy and starts the battle
      private static function gjNsMonsterFight(param1:MouseEvent) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"monster","fight","",Main.getHash("monster" + "fight" + ""),"ns"],gjNsMonsterOnAct);
      }

      // MonsterHunter.onStartEventAmf: the panel closes and the battle starts
      private static function gjNsMonsterOnAct(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.battle != null)
         {
            gjNsScreenClose();
            gjUiBattle(param1.battle);
            return;
         }
         gjNsMonsterOnData(param1);
      }

      // MonsterHunter.openMaterialMarket: Ninja Sage's Material Market is 3.3's Material House
      private static function gjNsMonsterMarket(param1:MouseEvent) : void
      {
         gjNsScreenClose();
         Panel.getInstance().show("material_house");
      }

      // ---- Divine Tree (id.ninjasage.features.DivineTree; the "divine" window of App\Game\Ui, tab "ns",
      // tab "nsboard" for the leaderboard): plant one of six trees, water it up to level 3, harvest it;
      // the total harvests give the Harvest Milestone rewards and the XP & Gold bonus of battles ----
      private static var gjNsDtMc:MovieClip = null;

      private static var gjNsDtData:Object = null;

      private static var gjNsDtBoard:Array = null;

      private static var gjNsDtPage:int = 1;

      private static var gjNsDtChars:Array = null;

      private static var gjNsDtQueue:Array = null;

      private static var gjNsDtLoading:String = null;

      private static var gjNsDtWait:int = 0;

      private static const GJ_NS_DT_POPUPS:Array = ["rulesMC","leaderboardMC","milestoneMC","treeListMC","treeListMC.previewMC","ani_watering","buffMC.content"];

      public static function gjNsDivine(... rest) : void
      {
         gjNsDtData = null;
         gjNsScreenOpen("DivineTree",gjNsDtReady);
      }

      private static function gjNsDtReady(param1:MovieClip) : void
      {
         var _loc2_:* = null;
         gjNsDtMc = param1;
         for each(var p:String in GJ_NS_DT_POPUPS)
         {
            _loc2_ = gjNsPath(param1,p);
            if(_loc2_ != null)
            {
               _loc2_.visible = false;
            }
         }
         if(gjNsChild(param1,"ani_watering") is MovieClip)
         {
            MovieClip(gjNsChild(param1,"ani_watering")).gotoAndStop(1);
         }
         gjNsScreenFitStage(param1);
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"btn_rules"),gjNsDtRules);
         gjNsButton(gjNsChild(param1,"btn_leaderboard"),gjNsDtBoardOpen);
         gjNsButton(gjNsChild(param1,"btn_milestone"),gjNsDtMilestones);
         gjNsButton(gjNsChild(param1,"btn_seed"),gjNsDtTreeList);
         gjNsButton(gjNsChild(param1,"btn_buy_token"),gjNsPayClick);
         // Ninja Sage's Headquarter (its crews) is not in this game
         if(gjNsChild(param1,"btn_Headquarter") != null)
         {
            gjNsChild(param1,"btn_Headquarter").visible = false;
         }
         gjNsButton(gjNsPath(param1,"wateringMC.btn_watering_can"),gjNsDtWater);
         gjNsButton(gjNsPath(param1,"wateringMC.btn_buy_water"),gjNsDtBuyAsk);
         gjNsButton(gjNsPath(param1,"buffMC.btn_open"),gjNsDtBuff);
         for each(var c:String in ["buffMC.content.btn_close","rulesMC.btn_close","leaderboardMC.btn_close","milestoneMC.btn_close","treeListMC.btn_close","treeListMC.previewMC.btn_close"])
         {
            gjNsButton(gjNsPath(param1,c),gjNsDtHide);
         }
         gjNsButton(gjNsPath(param1,"leaderboardMC.btn_prev"),gjNsDtBoardPage);
         gjNsButton(gjNsPath(param1,"leaderboardMC.btn_next"),gjNsDtBoardPage);
         gjNsTip(gjNsChild(param1,"btn_milestone"),"Harvest Milestone");
         gjNsTip(gjNsChild(param1,"btn_leaderboard"),"Harvest Leaderboard");
         gjNsTip(gjNsChild(param1,"btn_rules"),"Divine Tree Rules");
         gjNsTip(gjNsPath(param1,"buffMC.btn_open"),"XP &amp; Gold Bonus");
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"divine","ns"],gjNsDtOnData);
      }

      // a tooltip on a Ninja Sage part: 3.3's tooltips take MovieClips only (its SimpleButtons get none)
      private static function gjNsTip(param1:*, param2:String) : void
      {
         if(param1 is MovieClip)
         {
            Main.showDynamicTooltip(param1,"<font size='14'>" + param2 + "</font>");
         }
      }

      // a popup's close button closes its popup
      private static function gjNsDtHide(param1:MouseEvent) : void
      {
         param1.currentTarget.parent.visible = false;
      }

      // a tree clip: the tree's frame, then its level in the inner "tree" clip (there a frame later)
      private static function gjNsDtTree(param1:*, param2:*, param3:int) : void
      {
         var mc:MovieClip = param1 as MovieClip;
         var tries:int = 0;
         var inner:Function = null;
         if(mc == null)
         {
            return;
         }
         mc.gotoAndStop(param2);
         inner = function(e:Event = null):void
         {
            var t:MovieClip = gjNsChild(mc,"tree") as MovieClip;
            if(t != null)
            {
               t.gotoAndStop(Math.max(1,param3));
            }
            if(t != null || ++tries > 10)
            {
               mc.removeEventListener(Event.ENTER_FRAME,inner);
            }
         };
         mc.addEventListener(Event.ENTER_FRAME,inner);
         inner();
      }

      // DivineTree.initUI: the ninja, the tree and its level, the waterings
      private static function gjNsDtOnData(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:* = null;
         var _loc4_:* = null;
         if(gjNsDtMc == null || gjNsScreenName != "DivineTree")
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Divine Tree is not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsDtData = _loc2_ = param1.panel.ns;
         gjNsSetText(gjNsChild(gjNsDtMc,"txt_token"),String(_loc2_.tokens));
         gjNsSetText(gjNsChild(gjNsDtMc,"txt_gold"),String(_loc2_.gold));
         _loc3_ = gjNsChild(gjNsDtMc,"frame");
         _loc4_ = Main.getMainChar();
         if(_loc3_ != null && _loc4_ != null)
         {
            gjNsSetText(gjNsChild(_loc3_,"txt_name"),_loc4_.getCharacterName());
            gjNsSetText(gjNsChild(_loc3_,"txt_lvl"),String(_loc4_.getLevel()));
            gjNsSetText(gjNsChild(_loc3_,"txt_hp"),_loc4_.maxHP + " / " + _loc4_.maxHP);
            gjNsSetText(gjNsChild(_loc3_,"txt_cp"),_loc4_.maxCP + " / " + _loc4_.maxCP);
            gjNsSetText(gjNsChild(_loc3_,"txt_xp"),_loc2_.me.xp + " / " + _loc2_.me.need);
            if(gjNsChild(_loc3_,"xpBar") != null)
            {
               gjNsChild(_loc3_,"xpBar").scaleX = Math.max(0,Math.min(1,Number(_loc2_.me.xp) / Math.max(1,Number(_loc2_.me.need))));
            }
            // 3.3 has no SP bar here (Ninja Sage hides it below level 80 too)
            for each(var n:String in ["txt_sp","spBar","spBarBg","spIcon"])
            {
               if(gjNsChild(_loc3_,n) != null)
               {
                  gjNsChild(_loc3_,n).visible = false;
               }
            }
            if(gjNsChild(_loc3_,"black_bg") != null)
            {
               gjNsChild(_loc3_,"black_bg").height = 38.45;
            }
         }
         gjNsSetText(gjNsPath(gjNsDtMc,"xpBar.txt_level"),int(_loc2_.level) == 0 ? "Seedling" : "Level " + _loc2_.level);
         gjNsSetText(gjNsPath(gjNsDtMc,"xpBar.txt_xp"),int(_loc2_.level) >= 3 ? "Harvest!" : _loc2_.xp + " / " + _loc2_.need);
         if(gjNsPath(gjNsDtMc,"xpBar.bar") != null)
         {
            gjNsPath(gjNsDtMc,"xpBar.bar").scaleX = int(_loc2_.level) >= 3 ? 1 : Math.max(0,Math.min(1,Number(_loc2_.xp) / Math.max(1,Number(_loc2_.need))));
         }
         gjNsSetText(gjNsPath(gjNsDtMc,"wateringMC.txt_watering_chances"),"Watering Chances: " + _loc2_.chances);
         _loc3_ = gjNsChild(gjNsDtMc,"tree");
         gjNsChild(gjNsDtMc,"btn_seed").visible = int(_loc2_.level) == 0;
         if(_loc3_ != null)
         {
            _loc3_.visible = int(_loc2_.level) > 0;
            if(_loc3_.visible)
            {
               gjNsDtTree(_loc3_,String(_loc2_.tree),int(_loc2_.level));
            }
            // a grown tree is harvested with a click
            _loc3_.buttonMode = int(_loc2_.level) >= 3;
            _loc3_.mouseChildren = false;
            _loc3_.removeEventListener(MouseEvent.CLICK,gjNsDtHarvest);
            if(int(_loc2_.level) >= 3)
            {
               _loc3_.addEventListener(MouseEvent.CLICK,gjNsDtHarvest);
               gjNsTip(_loc3_,"Click to harvest!");
            }
         }
         if(gjNsPath(gjNsDtMc,"buffMC.content").visible)
         {
            gjNsDtBuff(null);
         }
         if(gjNsChild(gjNsDtMc,"milestoneMC").visible)
         {
            gjNsDtMilestones(null);
         }
      }

      private static function gjNsDtAct(param1:String, param2:String = "") : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"divine",param1,param2,Main.getHash("divine" + param1 + param2),"ns"],gjNsDtOnAct);
      }

      private static function gjNsDtOnAct(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            if(param1.update_inventory.add_item_id is Array && param1.update_inventory.add_item_id.length > 0)
            {
               gjSndReward();
            }
         }
         // DivineTree.wateringResponse: the watering can pours, then the tree shows its growth
         if(param1.client != null && String(param1.client.action) == "water")
         {
            _loc2_ = gjNsChild(gjNsDtMc,"ani_watering") as MovieClip;
            if(_loc2_ != null)
            {
               _loc2_.visible = true;
               gjNsPath(gjNsDtMc,"wateringMC.btn_watering_can").visible = false;
               _loc2_.gotoAndPlay(1);
               _loc2_.addEventListener(Event.ENTER_FRAME,gjNsDtPoured);
            }
         }
         if(param1.client != null && String(param1.client.action) == "plant")
         {
            gjNsChild(gjNsDtMc,"treeListMC").visible = false;
         }
         gjNsDtOnData(param1);
      }

      private static function gjNsDtPoured(param1:Event) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(_loc2_.currentFrame >= _loc2_.totalFrames || !_loc2_.visible)
         {
            _loc2_.removeEventListener(Event.ENTER_FRAME,gjNsDtPoured);
            _loc2_.gotoAndStop(1);
            _loc2_.visible = false;
            if(gjNsDtMc != null)
            {
               gjNsPath(gjNsDtMc,"wateringMC.btn_watering_can").visible = true;
            }
         }
      }

      private static function gjNsDtWater(param1:MouseEvent) : void
      {
         if(gjNsDtData == null)
         {
            return;
         }
         if(int(gjNsDtData.level) == 0)
         {
            gjNsInfo("Plant a seed first.");
            return;
         }
         gjNsDtAct("water");
      }

      // DivineTree.buyWaterConfirmation
      private static function gjNsDtBuyAsk(param1:MouseEvent) : void
      {
         Main.showConfirmation("Are you sure that you want to buy water for " + gjNsDtData.price + " tokens?",gjNsDtBuy,gjDealsNothing);
      }

      private static function gjNsDtBuy(... rest) : void
      {
         gjNsDtAct("buy");
      }

      private static function gjNsDtHarvest(param1:MouseEvent) : void
      {
         gjNsDtAct("harvest");
      }

      // DivineTree.openTreeList: the six trees, Preview and Plant
      private static function gjNsDtTreeList(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsDtMc,"treeListMC");
         var _loc3_:int = 0;
         var _loc4_:* = null;
         _loc2_.visible = true;
         gjNsSetText(gjNsChild(_loc2_,"txt_title"),"Tree List");
         for(_loc3_ = 0; _loc3_ < 6; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc2_,"tree_" + _loc3_);
            gjNsSetText(gjNsChild(_loc4_,"txt_name"),String(gjNsDtData.trees[_loc3_].name));
            gjNsDtTree(gjNsChild(_loc4_,"treeMC"),_loc3_ + 1,3);
            gjNsButton(gjNsChild(_loc4_,"btn_preview"),gjNsDtPreview);
            gjNsButton(gjNsChild(_loc4_,"btn_plant"),gjNsDtPlant);
            gjNsTip(gjNsChild(_loc4_,"treeMC"),gjNsDtData.trees[_loc3_].desc + "<br>Harvest: " + gjNsDtData.trees[_loc3_].reward.name);
         }
      }

      private static function gjNsDtPlant(param1:MouseEvent) : void
      {
         gjNsDtAct("plant",String(param1.currentTarget.parent.name).replace("tree_",""));
      }

      // DivineTree.openTreePreview: the tree's three levels and its harvest reward
      private static function gjNsDtPreview(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsPath(gjNsDtMc,"treeListMC.previewMC");
         var _loc3_:int = int(String(param1.currentTarget.parent.name).replace("tree_",""));
         var _loc4_:int = 0;
         var _loc5_:Object = gjNsDtData.trees[_loc3_];
         _loc2_.visible = true;
         for(_loc4_ = 1; _loc4_ <= 3; _loc4_++)
         {
            gjNsSetText(gjNsPath(_loc2_,"level_" + _loc4_ + ".txt_level"),"Level " + _loc4_);
            gjNsDtTree(gjNsPath(_loc2_,"level_" + _loc4_ + ".treeMC"),_loc3_ + 1,_loc4_);
         }
         gjNsSetText(gjNsChild(_loc2_,"txt_name"),String(_loc5_.name));
         gjNsSetText(gjNsPath(_loc2_,"iconMc.amountTxt"),"");
         gjNsSetText(gjNsPath(_loc2_,"iconMc.ownedTxt"),"");
         gjNsItemIcon(gjNsChild(_loc2_,"iconMc"),_loc5_.reward);
         gjNsTip(gjNsChild(_loc2_,"iconMc"),_loc5_.reward.name);
      }

      // DivineTree.openBuff: the XP & Gold bonus steps, locked until their harvests
      private static function gjNsDtBuff(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsPath(gjNsDtMc,"buffMC.content");
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Array = gjNsDtData.buffs;
         _loc2_.visible = true;
         for(_loc3_ = 0; _loc3_ < 3 && _loc3_ < _loc5_.length; _loc3_++)
         {
            _loc4_ = _loc5_[_loc3_];
            gjNsSetText(gjNsPath(_loc2_,"buff_" + _loc3_ + ".txt_percent"),_loc4_.pct + "%");
            gjNsPath(_loc2_,"buff_" + _loc3_ + ".lockMC").visible = int(gjNsDtData.harvests) < int(_loc4_.req);
            gjNsTip(gjNsPath(_loc2_,"buff_" + _loc3_ + ".clickmask"),"XP &amp; Gold " + _loc4_.pct + "%<br>Increase XP &amp; Gold obtained from battle by " + _loc4_.pct + "%.<br>Required total harvest: " + _loc4_.req);
         }
         gjNsTip(gjNsChild(_loc2_,"clickmask_bar"),"Total Harvest: " + gjNsDtData.harvests);
         gjNsChild(_loc2_,"bar").scaleX = Math.max(0,Math.min(1,int(gjNsDtData.harvests) / Math.max(1,int(_loc5_[_loc5_.length - 1].req))));
      }

      // DivineTree.openMilestone: eight rewards by total harvest, Claim once each
      private static function gjNsDtMilestones(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsDtMc,"milestoneMC");
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:* = null;
         var _loc6_:Boolean = false;
         _loc2_.visible = true;
         gjNsSetText(gjNsChild(_loc2_,"txt_title"),"Harvest Milestone");
         gjNsSetText(gjNsChild(_loc2_,"txt_total_harvest"),"Harvest " + gjNsDtData.harvests);
         for(_loc3_ = 0; _loc3_ < 8 && _loc3_ < gjNsDtData.milestones.length; _loc3_++)
         {
            _loc4_ = gjNsDtData.milestones[_loc3_];
            _loc5_ = gjNsChild(_loc2_,"reward_" + _loc3_);
            _loc6_ = !_loc4_.claimed && int(gjNsDtData.harvests) >= int(_loc4_.req);
            gjNsSetText(gjNsChild(_loc5_,"txt_required"),_loc4_.req + " Harvest");
            gjNsSetText(gjNsPath(_loc5_,"iconMc.amountTxt"),"");
            gjNsItemIcon(gjNsChild(_loc5_,"iconMc"),_loc4_.item);
            if(gjNsPath(_loc5_,"iconMc.ownedTxt") != null)
            {
               gjNsPath(_loc5_,"iconMc.ownedTxt").visible = _loc4_.owned || _loc4_.claimed;
               gjNsSetText(gjNsPath(_loc5_,"iconMc.ownedTxt"),_loc4_.claimed ? "Claimed" : "Owned");
            }
            gjNsTip(gjNsChild(_loc5_,"iconMc"),_loc4_.item.name);
            gjNsChild(_loc5_,"lock").visible = !_loc6_ && !_loc4_.claimed;
            if(gjNsChild(_loc5_,"star_lock") != null)
            {
               gjNsChild(_loc5_,"star_lock").visible = !_loc6_ && !_loc4_.claimed;
            }
            gjNsChild(_loc5_,"star_unlock").visible = _loc6_ || _loc4_.claimed;
            gjNsChild(_loc5_,"btn_claim").visible = _loc6_;
            gjNsButton(gjNsChild(_loc5_,"btn_claim"),_loc6_ ? gjNsDtClaim : null,"Claim");
         }
      }

      private static function gjNsDtClaim(param1:MouseEvent) : void
      {
         gjNsDtAct("claim",String(param1.currentTarget.parent.name).replace("reward_",""));
      }

      // DivineTree.openRules: the rules with this server's numbers
      private static function gjNsDtRules(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsDtMc,"rulesMC");
         var _loc3_:String = "";
         for each(var b:Object in gjNsDtData.buffs)
         {
            if(int(b.req) > 0)
            {
               _loc3_ += (_loc3_ == "" ? "" : ", ") + "+" + b.pct + "% at " + b.req;
            }
         }
         _loc2_.visible = true;
         gjNsSetText(gjNsChild(_loc2_,"txt_rules"),"- Plant one of six trees and water it. It grows to level 3 in about 2-3 days.\n- " + gjNsDtData.free + " free waterings every day (more with the Ninja Emblem), new at 00:00 server time. More water costs " + gjNsDtData.price + " tokens.\n- Click the grown tree to harvest its reward, then plant again.\n- Harvests unlock the Harvest Milestone rewards and an XP & Gold bonus in battles (" + _loc3_ + " harvests).");
      }

      // DivineTree.openLeaderboard: ten a page, the ninja's own row below
      private static function gjNsDtBoardOpen(param1:MouseEvent) : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"divine","nsboard"],gjNsDtOnBoard);
      }

      private static function gjNsDtOnBoard(param1:Object) : void
      {
         var _loc2_:* = null;
         var _loc3_:MovieClip = null;
         if(gjNsDtMc == null || param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            return;
         }
         gjNsDtBoard = param1.panel.ns.top;
         gjNsDtPage = 1;
         gjNsChild(gjNsDtMc,"leaderboardMC").visible = true;
         gjNsSetText(gjNsPath(gjNsDtMc,"leaderboardMC.txt_title"),"Leaderboard");
         _loc2_ = gjNsPath(gjNsDtMc,"leaderboardMC.playerRankInfoMc");
         gjNsSetText(gjNsChild(_loc2_,"txt_name"),Main.getMainChar().getCharacterName());
         gjNsSetText(gjNsChild(_loc2_,"txt_total_harvest"),param1.panel.ns.harvests + " Total Harvest");
         gjNsSetText(gjNsChild(_loc2_,"txt_rank"),int(param1.panel.ns.rank) > 0 ? String(param1.panel.ns.rank) : "-");
         gjNsDtHead(gjNsChild(_loc2_,"holder"),Main.getMainChar());
         gjNsDtBoardShow();
      }

      private static function gjNsDtBoardPage(param1:MouseEvent) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjNsDtBoard.length / 10));
         gjNsDtPage = Math.max(1,Math.min(_loc2_,gjNsDtPage + (String(param1.currentTarget.name) == "btn_next" ? 1 : -1)));
         gjNsDtBoardShow();
      }

      private static function gjNsDtBoardShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:* = null;
         var _loc3_:Object = null;
         var _loc4_:Array = [];
         gjNsSetText(gjNsPath(gjNsDtMc,"leaderboardMC.txt_page"),gjNsDtPage + "/" + Math.max(1,Math.ceil(gjNsDtBoard.length / 10)));
         for(_loc1_ = 0; _loc1_ < 10; _loc1_++)
         {
            _loc2_ = gjNsPath(gjNsDtMc,"leaderboardMC.rankInfoMc" + _loc1_);
            _loc3_ = gjNsDtBoard[(gjNsDtPage - 1) * 10 + _loc1_];
            _loc2_.visible = _loc3_ != null;
            if(_loc3_ == null)
            {
               continue;
            }
            gjNsSetText(gjNsChild(_loc2_,"txt_rank"),String((gjNsDtPage - 1) * 10 + _loc1_ + 1));
            gjNsSetText(gjNsChild(_loc2_,"txt_name"),String(_loc3_.name));
            gjNsSetText(gjNsChild(_loc2_,"txt_total_harvest"),_loc3_.harvest + " Total Harvest");
            while(DisplayObjectContainer(gjNsChild(_loc2_,"holder")).numChildren > 0)
            {
               DisplayObjectContainer(gjNsChild(_loc2_,"holder")).removeChildAt(0);
            }
            _loc4_.push(int(_loc3_.id));
         }
         gjNsDtHeads(_loc4_);
      }

      // DivineTree.getPlayerHead
      private static function gjNsDtHead(param1:*, param2:*) : void
      {
         var _loc3_:MovieClip = null;
         if(param1 == null || param2 == null)
         {
            return;
         }
         try
         {
            _loc3_ = param2.getHead();
            _loc3_.scaleX = 1.6;
            _loc3_.scaleY = 1.6;
            while(DisplayObjectContainer(param1).numChildren > 0)
            {
               DisplayObjectContainer(param1).removeChildAt(0);
            }
            DisplayObjectContainer(param1).addChild(_loc3_);
         }
         catch(e:Error)
         {
         }
      }

      // the page's heads, loaded the way the Arena League loads its top three (gjNsPvpHeads)
      private static function gjNsDtHeads(param1:Array) : void
      {
         var _loc2_:int = 0;
         gjNsDtChars = [];
         gjNsDtWait = param1.length;
         for(_loc2_ = 0; _loc2_ < param1.length; _loc2_++)
         {
            Main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),int(param1[_loc2_]),true],gjNsDtOnProfile);
         }
      }

      private static function gjNsDtOnProfile(param1:Object) : void
      {
         if(gjNsDtMc == null || gjNsDtChars == null)
         {
            return;
         }
         try
         {
            if(param1 != null && String(param1.status) == "1" && param1.result != null)
            {
               gjNsDtChars.push(Main.createCharacter(Main.dataParser.parseRawCharacter(param1.result,true)));
            }
         }
         catch(e:Error)
         {
         }
         if(--gjNsDtWait > 0)
         {
            return;
         }
         gjNsDtQueue = [];
         for each(var c:Character in gjNsDtChars)
         {
            gjNsDtQueue.push(c.getFace(),c.getHair());
         }
         gjNsDtNext();
      }

      private static function gjNsDtNext() : void
      {
         var _loc1_:int = 0;
         var _loc2_:* = null;
         while(gjNsDtQueue != null && gjNsDtQueue.length > 0)
         {
            gjNsDtLoading = String(gjNsDtQueue.shift());
            if(!Item.hasItem(gjNsDtLoading))
            {
               Main.dynamicLoad("swf/items/" + gjNsDtLoading + ".swf",gjNsDtItemLoaded);
               return;
            }
         }
         // every head in its row (rows by character id)
         for each(var c:Character in gjNsDtChars)
         {
            for(_loc1_ = 0; _loc1_ < 10; _loc1_++)
            {
               _loc2_ = gjNsDtBoard[(gjNsDtPage - 1) * 10 + _loc1_];
               if(_loc2_ != null && int(_loc2_.id) == int(c.getCharacterId()))
               {
                  gjNsDtHead(gjNsPath(gjNsDtMc,"leaderboardMC.rankInfoMc" + _loc1_ + ".holder"),c);
               }
            }
         }
      }

      private static function gjNsDtItemLoaded(param1:MovieClip) : void
      {
         var _loc2_:Item = null;
         if(gjNsDtMc == null)
         {
            return;
         }
         if(param1 != null && !Item.hasItem(gjNsDtLoading))
         {
            _loc2_ = new Item(gjNsDtLoading);
            _loc2_.setSwf(param1);
            Item.setItem(_loc2_);
         }
         gjNsDtNext();
      }

      // ---- Limited Store (id.ninjasage.features.LimitedStore; the "market" window of App\Game\Ui,
      // tab "ns": the day's jutsu with free / Emblem prices, refresh, tab "nslist": all its jutsu) ----
      private static var gjNsMarketMc:MovieClip = null;

      private static var gjNsMarketData:Object = null;

      private static var gjNsMarketList:Array = null;

      private static var gjNsMarketPage:int = 1;

      private static var gjNsMarketLeft:Number = 0;

      private static var gjNsMarketTimer:Timer = null;

      // buy button -> index of its jutsu
      private static var gjNsMarketPick:Dictionary = new Dictionary();

      private static var gjNsMarketAsk:String = null;

      // the season event whose training the store shows (its menu has no training of its own:
      // the jutsu and their upgrades, Ninja Sage's chain in the store's own boxes), or null
      private static var gjNsMarketEvent:String = null;

      private static const GJ_NS_MARKET_BOXES:Array = ["leftone","twoboxupdateleft","threeboxupdateleft","fourboxupdateleft"];

      public static function gjNsMarket() : void
      {
         gjNsMarketData = null;
         gjNsMarketEvent = null;
         gjNsScreenOpen("LimitedStore",gjNsMarketReady);
      }

      private static function gjNsMarketForEvent(param1:String, param2:Object) : void
      {
         gjNsMarketEvent = param1;
         gjNsMarketData = gjNsMarketFromSeason(param2);
         gjNsScreenOpen("LimitedStore",gjNsMarketReady);
      }

      // a season event's data (training) as the store's
      private static function gjNsMarketFromSeason(param1:Object) : Object
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         for each(var t:Object in param1.training)
         {
            _loc2_.push({
               "code":String(t.items[0].code),
               "name":String(t.name),
               "prices":t.prices,
               "owned":t.owned == true
            });
            if(int(t.prices[0]) > 0)
            {
               _loc3_ = Math.max(_loc3_,Math.round((1 - int(t.prices[1]) / int(t.prices[0])) * 100));
            }
         }
         return {
            "items":_loc2_,
            "tokens":param1.tokens,
            "emblem":param1.emblem,
            "discount":_loc3_,
            "refresh":0,
            "free_refreshes":0,
            "ends":param1.ends
         };
      }

      private static function gjNsMarketClose(param1:MouseEvent) : void
      {
         if(gjNsMarketEvent != null)
         {
            gjNsSeason(gjNsMarketEvent);
            return;
         }
         gjNsScreenClose();
      }

      private static function gjNsMarketReady(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = gjNsChild(param1,"panel") as MovieClip;
         gjNsMarketMc = _loc2_;
         gjNsChild(_loc2_,"listMC").visible = false;
         for each(var n:String in GJ_NS_MARKET_BOXES.concat(["notopen","noneTxt","bgnotopen"]))
         {
            if(gjNsChild(_loc2_,n) != null)
            {
               gjNsChild(_loc2_,n).visible = false;
            }
         }
         gjNsButton(gjNsChild(_loc2_,"closeBtn"),gjNsMarketClose);
         gjNsButton(gjNsChild(_loc2_,"btn_skill_list"),gjNsMarketListOpen);
         gjNsButton(gjNsChild(_loc2_,"btn_refresh"),gjNsMarketRefreshAsk);
         gjNsButton(gjNsChild(_loc2_,"getMoreBtn"),gjNsPayClick);
         gjNsButton(gjNsPath(_loc2_,"listMC.btn_close"),gjNsMarketListClose);
         gjNsButton(gjNsPath(_loc2_,"listMC.btnPrevPage"),gjNsMarketListPage);
         gjNsButton(gjNsPath(_loc2_,"listMC.btnNextPage"),gjNsMarketListPage);
         gjNsScreenFitParts([gjNsChild(_loc2_,"leftback"),gjNsChild(_loc2_,"textTitle"),gjNsChild(_loc2_,"closeBtn")]);
         if(gjNsMarketEvent != null)
         {
            // the event's training: nothing to refresh, no list of the market's jutsu
            for each(var m:String in ["btn_skill_list","btn_refresh","txt_refresh_count"])
            {
               if(gjNsChild(_loc2_,m) != null)
               {
                  gjNsChild(_loc2_,m).visible = false;
               }
            }
            gjNsMarketShow();
            return;
         }
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"market","ns"],gjNsMarketOnData);
      }

      // LimitedStore.eventDataResponse
      private static function gjNsMarketOnData(param1:Object) : void
      {
         try
         {
            if(gjNsMarketMc == null)
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Limited Store is not available right now.");
               gjNsScreenClose();
               return;
            }
            gjNsMarketData = gjNsMarketEvent != null ? gjNsMarketFromSeason(param1.panel.ns) : param1.panel.ns;
            gjNsMarketShow();
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsMarketOnData: " + e.message);
         }
      }

      // LimitedStore.onShow / showRewards: one box for 1, 2, 3 or 4 jutsu; free users see the free
      // price and "Get Emblem", Emblem users the Emblem price; a tick on a known jutsu
      private static function gjNsMarketShow() : void
      {
         var _loc1_:* = gjNsMarketMc;
         var _loc2_:Array = gjNsMarketData.items;
         var _loc3_:* = null;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:* = null;
         var _loc7_:Object = null;
         var _loc8_:Boolean = gjNsMarketData.emblem == true;
         for(_loc4_ = 0; _loc4_ < 4; _loc4_++)
         {
            gjNsChild(_loc1_,GJ_NS_MARKET_BOXES[_loc4_]).visible = _loc4_ == _loc2_.length - 1;
         }
         _loc3_ = _loc2_.length > 0 ? gjNsChild(_loc1_,GJ_NS_MARKET_BOXES[Math.min(4,_loc2_.length) - 1]) : null;
         gjNsChild(_loc1_,"notopen").visible = _loc3_ == null;
         gjNsChild(_loc1_,"bgnotopen").visible = _loc3_ == null;
         gjNsChild(_loc1_,"noneTxt").visible = _loc3_ == null;
         gjNsSetText(gjNsChild(_loc1_,"noneTxt"),"You know every jutsu the market has for you now, please come back later.");
         gjNsSetText(gjNsChild(_loc1_,"tokenTxt"),String(gjNsMarketData.tokens));
         gjNsSetText(gjNsChild(_loc1_,"emblemleftTxt"),"Emblem " + gjNsMarketData.discount + "% OFF");
         gjNsSetText(gjNsChild(_loc1_,"txt_refresh_count"),"Refresh x" + int(gjNsMarketData.free_refreshes));
         gjNsMarketLeft = Number(gjNsMarketData.ends);
         gjNsMarketTick();
         if(gjNsMarketTimer == null)
         {
            gjNsMarketTimer = new Timer(10000);
            gjNsMarketTimer.addEventListener(TimerEvent.TIMER,gjNsMarketTick);
         }
         gjNsMarketTimer.reset();
         gjNsMarketTimer.start();
         if(_loc3_ == null)
         {
            return;
         }
         // the day's jutsu are not steps of one jutsu: no arrows between them (one has no name);
         // an event's training is such a chain
         for(_loc4_ = 0; _loc4_ < DisplayObjectContainer(_loc3_).numChildren; _loc4_++)
         {
            if(DisplayObjectContainer(_loc3_).getChildAt(_loc4_).name.indexOf("Item_") != 0 && DisplayObjectContainer(_loc3_).getChildAt(_loc4_).name != "discount")
            {
               DisplayObjectContainer(_loc3_).getChildAt(_loc4_).visible = gjNsMarketEvent != null;
            }
         }
         for(_loc4_ = 0; _loc4_ < Math.min(4,_loc2_.length); _loc4_++)
         {
            _loc7_ = _loc2_[_loc4_];
            _loc5_ = gjNsChild(_loc3_,"Item_" + _loc4_);
            _loc6_ = gjNsChild(_loc5_,"skill");
            gjNsSkillIcon(gjNsChild(_loc5_,"Icon_0"),String(_loc7_.code));
            gjNsJutsuOn(gjNsChild(_loc5_,"Icon_0"),String(_loc7_.code),String(_loc7_.name));
            gjNsSetText(gjNsChild(_loc5_,"skillName"),String(_loc7_.name));
            gjNsSetText(gjNsChild(_loc6_,"price_1"),String(_loc7_.prices[0]));
            gjNsSetText(gjNsChild(_loc6_,"price_2"),String(_loc7_.prices[1]));
            gjNsChild(_loc5_,"tick").visible = _loc7_.owned == true;
            gjNsChild(_loc6_,"buyBtn_1").visible = _loc7_.owned != true && !_loc8_;
            gjNsChild(_loc6_,"buyBtn_2").visible = _loc7_.owned != true && _loc8_;
            gjNsChild(_loc6_,"getEmblemBtn").visible = _loc7_.owned != true && !_loc8_;
            gjNsMarketPick[gjNsPath(_loc6_,"buyBtn_1.buyBtn_1")] = _loc4_;
            gjNsMarketPick[gjNsPath(_loc6_,"buyBtn_2.buyBtn_1")] = _loc4_;
            // LimitedStore.showRewards: an upgrade waits (dimmed) until the jutsu before it is known
            var locked:Boolean = gjNsMarketEvent != null && _loc4_ > 0 && _loc2_[_loc4_ - 1].owned != true;
            for each(var b:String in ["buyBtn_1.buyBtn_1","buyBtn_2.buyBtn_1"])
            {
               gjNsButton(gjNsPath(_loc6_,b),locked ? null : gjNsMarketBuyAsk,"Buy");
               gjNsPath(_loc6_,b).alpha = locked ? 0.5 : 1;
            }
            gjNsButton(gjNsChild(_loc6_,"getEmblemBtn"),gjNsPayClick,"GET EMBLEM");
         }
      }

      // LimitedStore.updateTimeleft: days, hours, minutes until the next day's jutsu
      private static function gjNsMarketTick(param1:TimerEvent = null) : void
      {
         if(gjNsMarketMc == null)
         {
            if(gjNsMarketTimer != null)
            {
               gjNsMarketTimer.stop();
            }
            return;
         }
         if(param1 != null)
         {
            gjNsMarketLeft = Math.max(0,gjNsMarketLeft - 10);
         }
         gjNsSetText(gjNsChild(gjNsMarketMc,"leftdayTxt"),String(Math.floor(gjNsMarketLeft / 86400)));
         gjNsSetText(gjNsChild(gjNsMarketMc,"lefthourTxt"),String(Math.floor(gjNsMarketLeft % 86400 / 3600)));
         gjNsSetText(gjNsChild(gjNsMarketMc,"leftminTxt"),String(Math.floor(gjNsMarketLeft % 3600 / 60)));
      }

      // LimitedStore.showConfirmation
      private static function gjNsMarketBuyAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsMarketData.items[int(gjNsMarketPick[param1.currentTarget])];
         gjNsMarketAsk = gjNsMarketEvent != null ? String(gjNsMarketPick[param1.currentTarget]) : String(_loc2_.code);
         Main.showConfirmation("Confirm buying " + _loc2_.name + " for " + _loc2_.prices[gjNsMarketData.emblem == true ? 1 : 0] + " Tokens ?",gjNsMarketBuy,gjDealsNothing);
      }

      private static function gjNsMarketBuy(... rest) : void
      {
         gjNsMarketAct("buy",gjNsMarketAsk);
      }

      // LimitedStore.refreshConfirmation
      private static function gjNsMarketRefreshAsk(param1:MouseEvent) : void
      {
         var _loc2_:int = int(gjNsMarketData != null ? gjNsMarketData.refresh : 0);
         Main.showConfirmation("Are you sure that you want to refresh the jutsu" + (_loc2_ > 0 ? " for " + _loc2_ + " tokens?" : " for free?"),gjNsMarketRefresh,gjDealsNothing);
      }

      private static function gjNsMarketRefresh(... rest) : void
      {
         gjNsMarketAct("refresh","");
      }

      private static function gjNsMarketAct(param1:String, param2:String) : void
      {
         var _loc3_:String = gjNsMarketEvent != null ? gjNsMarketEvent : "market";
         var _loc4_:String = gjNsMarketEvent != null && param1 == "buy" ? "learn" : param1;
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),_loc3_,_loc4_,param2,Main.getHash(_loc3_ + _loc4_ + param2),"ns"],param1 == "refresh" ? gjNsMarketOnRefresh : gjNsMarketOnAct);
      }

      // LimitedStore.onSkillRefreshed
      private static function gjNsMarketOnRefresh(param1:Object) : void
      {
         gjNsMarketOnAct(param1);
         if(param1 != null && String(param1.status) == "1" && gjNsMarketMc != null)
         {
            gjNsInfo("Store refreshed");
         }
      }

      // LimitedStore.buyPackageResponse: the reward popup, tokens, the store again
      private static function gjNsMarketOnAct(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            if(param1.update_inventory.add_item_id is Array && param1.update_inventory.add_item_id.length > 0)
            {
               gjSndReward();
            }
         }
         gjNsMarketOnData(param1);
      }

      // LimitedStore.openSkillList
      private static function gjNsMarketListOpen(param1:MouseEvent) : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"market","nslist"],gjNsMarketOnList);
      }

      private static function gjNsMarketOnList(param1:Object) : void
      {
         var _loc2_:* = null;
         var _loc3_:int = 0;
         if(gjNsMarketMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjNsMarketList = param1.panel.ns.list;
         _loc2_ = gjNsChild(gjNsMarketMc,"listMC");
         _loc2_.visible = true;
         for each(var s:Object in gjNsMarketList)
         {
            if(s.owned == true)
            {
               _loc3_++;
            }
         }
         gjNsSetText(gjNsChild(_loc2_,"txt_title"),"Limited Store Skills");
         gjNsSetText(gjNsChild(_loc2_,"txt_ownedSkillTotal"),_loc3_ + " / " + gjNsMarketList.length + " Skills Owned");
         gjNsMarketPage = 1;
         gjNsMarketListShow();
      }

      // LimitedStore.showSkillList: 15 a page
      private static function gjNsMarketListShow() : void
      {
         var _loc1_:* = gjNsChild(gjNsMarketMc,"listMC");
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         for(_loc2_ = 0; _loc2_ < 15; _loc2_++)
         {
            _loc3_ = (gjNsMarketPage - 1) * 15 + _loc2_;
            _loc4_ = gjNsChild(_loc1_,"skill_" + _loc2_);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc4_.visible = _loc3_ < gjNsMarketList.length;
            gjNsSetText(gjNsChild(_loc4_,"amountTxt"),"");
            gjNsSetText(gjNsChild(_loc4_,"ownedTxt"),"");
            if(_loc4_.visible)
            {
               gjNsSkillIcon(_loc4_,String(gjNsMarketList[_loc3_].code));
               gjNsJutsuOn(_loc4_,String(gjNsMarketList[_loc3_].code),gjNsMarketList[_loc3_].name != null ? String(gjNsMarketList[_loc3_].name) : null);
               gjNsSetText(gjNsChild(_loc4_,"ownedTxt"),gjNsMarketList[_loc3_].owned == true ? "Owned" : "");
            }
            else
            {
               gjNsJutsuOff(_loc4_);
            }
         }
         gjNsSetText(gjNsChild(_loc1_,"txt_page"),gjNsMarketPage + "/" + Math.max(1,Math.ceil(gjNsMarketList.length / 15)));
      }

      private static function gjNsMarketListPage(param1:MouseEvent) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjNsMarketList.length / 15));
         gjNsMarketPage = Math.max(1,Math.min(_loc2_,gjNsMarketPage + (param1.currentTarget.name == "btnNextPage" ? 1 : -1)));
         gjNsMarketListShow();
      }

      private static function gjNsMarketListClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsMarketMc,"listMC").visible = false;
      }

      // NinjaSage.loadItemIcon for a jutsu: its icon in skillIcon.iconHolder (frame "enable"),
      // rewardIcon hidden
      private static function gjNsSkillIcon(param1:*, param2:String) : void
      {
         var _loc3_:* = gjNsChild(param1,"skillIcon");
         var _loc4_:DisplayObjectContainer = null;
         var _loc5_:MovieClip = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Number = NaN;
         if(param1 == null)
         {
            return;
         }
         if(_loc3_ == null)
         {
            gjNsItemIcon(param1,{
               "code":param2,
               "n":1
            });
            return;
         }
         if(gjNsChild(param1,"rewardIcon") != null)
         {
            gjNsChild(param1,"rewardIcon").visible = false;
         }
         _loc3_.visible = true;
         if(_loc3_ is MovieClip)
         {
            MovieClip(_loc3_).gotoAndStop("enable");
         }
         gjNsSetText(gjNsChild(_loc3_,"cdTxt"),"");
         _loc4_ = gjNsChild(_loc3_,"iconHolder") as DisplayObjectContainer;
         if(_loc4_ == null)
         {
            _loc4_ = _loc3_ as DisplayObjectContainer;
         }
         if(_loc4_ == null)
         {
            return;
         }
         _loc5_ = _loc4_.getChildByName("gjItem") as MovieClip;
         if(_loc5_ != null)
         {
            _loc4_.removeChild(_loc5_);
         }
         _loc6_ = DisplayObject(_loc3_).getBounds(_loc4_);
         _loc7_ = Math.max(30,Math.min(_loc6_.width,_loc6_.height) * 0.86);
         _loc5_ = new MovieClip();
         _loc5_.name = "gjItem";
         _loc5_.x = _loc6_.x + (_loc6_.width - _loc7_) / 2;
         _loc5_.y = _loc6_.y + (_loc6_.height - _loc7_) / 2;
         _loc4_.addChild(_loc5_);
         gjUiIcon({
            "code":param2,
            "n":1
         },_loc5_,_loc7_);
      }

      // ---- Arena League (id.ninjasage.features.PvpLeaderboard; the "league" window of App\Game\Ui,
      // tab "ns": the player's place, the ranking, the reward popup; the player's own row opens
      // Ninja Sage's league table, ArenaLeague) ----
      private static var gjNsPvpMc:MovieClip = null;

      private static var gjNsPvpData:Object = null;

      private static var gjNsPvpPage:int = 1;

      // the top three's characters (for their heads), and the face / hair files still to load
      private static var gjNsPvpChars:Array = null;

      private static var gjNsPvpWait:int = 0;

      private static var gjNsPvpQueue:Array = null;

      private static var gjNsPvpLoading:String = null;

      public static function gjNsPvp() : void
      {
         gjNsPvpData = null;
         gjNsScreenOpen("PvpLeaderboard",gjNsPvpReady);
      }

      private static function gjNsPvpReady(param1:MovieClip) : void
      {
         gjNsPvpMc = param1;
         gjNsChild(param1,"rewardMC").visible = false;
         for(var i:int = 0; i < 10; i++)
         {
            gjNsChild(param1,"rankInfoMc" + i).visible = false;
         }
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"btnPrev"),gjNsPvpTurn);
         gjNsButton(gjNsChild(param1,"btnNext"),gjNsPvpTurn);
         gjNsButton(gjNsChild(param1,"btnReward"),gjNsPvpRewards);
         // Ninja Sage never shows its reward button, which sits on the player's row: it goes to the
         // free corner left of the title
         gjNsChild(param1,"btnReward").x = gjNsChild(param1,"rankInfoMc0").x;
         gjNsChild(param1,"btnReward").y = gjNsChild(param1,"titleTxt").y;
         gjNsPvpStackTop(param1);
         param1.setChildIndex(gjNsChild(param1,"btnReward"),param1.numChildren - 1);
         param1.setChildIndex(gjNsChild(param1,"rewardMC"),param1.numChildren - 1);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"league","ns"],gjNsPvpOnData);
      }

      // The top three cards stand one above the other, and a 3.3 hair with a tall hat (scaled 1.7 as
      // Ninja Sage does) reaches into the name bar of the card above. Within the three cards' own
      // slots, first place goes in front, then second: a hat then passes behind that name.
      private static function gjNsPvpStackTop(param1:MovieClip) : void
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         try
         {
            for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
            {
               _loc2_.push(param1.getChildIndex(gjNsChild(param1,"rankInfoMc" + _loc3_)));
            }
            _loc2_.sort(Array.NUMERIC);
            for(_loc3_ = 0; _loc3_ < 2; _loc3_++)
            {
               _loc4_ = gjNsChild(param1,"rankInfoMc" + _loc3_);
               if(param1.getChildIndex(_loc4_) != _loc2_[2 - _loc3_])
               {
                  param1.swapChildren(_loc4_,param1.getChildAt(_loc2_[2 - _loc3_]));
               }
            }
         }
         catch(e:Error)
         {
         }
      }

      // PvpLeaderboard.leaderboardResponse
      private static function gjNsPvpOnData(param1:Object) : void
      {
         try
         {
            if(gjNsPvpMc == null)
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Arena League is not available right now.");
               gjNsScreenClose();
               return;
            }
            gjNsPvpData = param1.panel.ns;
            gjNsPvpPage = 1;
            gjNsPvpShow();
            gjNsPvpHeads();
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsPvpOnData: " + e.message);
         }
      }

      // PvpLeaderboard.currentCharacterRank / upperRank / lowerRank: the player, the top three,
      // then seven a page
      private static function gjNsPvpShow() : void
      {
         var _loc1_:* = gjNsChild(gjNsPvpMc,"userInfoMc");
         var _loc2_:Array = gjNsPvpData.top;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:int = Math.max(1,Math.ceil((_loc2_.length - 3) / 7));
         gjNsSetText(gjNsChild(gjNsPvpMc,"titleTxt"),String(gjNsPvpData.title));
         gjNsSetText(gjNsChild(_loc1_,"nameTxt"),String(gjNsPvpData.name));
         gjNsSetText(gjNsChild(_loc1_,"trophiesTxt"),String(gjNsPvpData.points));
         gjNsSetText(gjNsChild(_loc1_,"rankTxt"),int(gjNsPvpData.pos) > 0 ? String(gjNsPvpData.pos) : "-");
         MovieClip(gjNsChild(_loc1_,"bgMC")).gotoAndStop(1);
         MovieClip(gjNsChild(_loc1_,"charRankMc")).gotoAndStop(Math.max(1,int(gjNsPvpData.rank)));
         gjNsButton(_loc1_,gjNsPvpLeagues);
         Main.showDynamicTooltip(_loc1_,"<font size=\'14\'>Season " + gjNsPvpData.season + (gjNsPvpData["break"] == true ? " (break)" : "") + " - " + gjNsPvpData.league + " League<br>Click to see the leagues</font>");
         for(_loc3_ = 0; _loc3_ < 10; _loc3_++)
         {
            _loc4_ = _loc3_ < 3 ? _loc3_ : _loc3_ + (gjNsPvpPage - 1) * 7;
            _loc5_ = gjNsChild(gjNsPvpMc,"rankInfoMc" + _loc3_);
            _loc5_.visible = _loc4_ < _loc2_.length;
            if(!_loc5_.visible)
            {
               continue;
            }
            gjNsSetText(gjNsChild(_loc5_,"nameTxt"),String(_loc2_[_loc4_].name));
            gjNsSetText(gjNsChild(_loc5_,"trophiesTxt"),String(_loc2_[_loc4_].points));
            gjNsSetText(gjNsChild(_loc5_,"rankTxt"),String(_loc4_ + 1));
            MovieClip(gjNsChild(_loc5_,"charRankMc")).gotoAndStop(Math.max(1,int(_loc2_[_loc4_].rank)));
            if(gjNsChild(_loc5_,"bgMC") != null)
            {
               MovieClip(gjNsChild(_loc5_,"bgMC")).gotoAndStop(int(_loc2_[_loc4_].id) == Main.getMainChar().getCharacterId() ? "player" : "normal");
            }
            Main.showDynamicTooltip(_loc5_,"<font size=\'14\'>" + _loc2_[_loc4_].league + " League - Lv " + _loc2_[_loc4_].level + "</font>");
         }
         gjNsSetText(gjNsChild(gjNsPvpMc,"pageTxt"),gjNsPvpPage + "/" + _loc6_);
      }

      private static function gjNsPvpTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil((gjNsPvpData.top.length - 3) / 7));
         gjNsPvpPage = Math.max(1,Math.min(_loc2_,gjNsPvpPage + (param1.currentTarget.name == "btnNext" ? 1 : -1)));
         gjNsPvpShow();
      }

      // the reward popup (rewardMC): four rows of four icons under "version_txt" labels, top down
      private static function gjNsPvpRewards(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = gjNsChild(gjNsPvpMc,"rewardMC") as MovieClip;
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         var _loc6_:DisplayObject = null;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         for(_loc5_ = 0; _loc5_ < _loc2_.numChildren; _loc5_++)
         {
            _loc6_ = _loc2_.getChildAt(_loc5_);
            if(_loc6_.name == "version_txt")
            {
               _loc3_.push(_loc6_);
            }
            else if(_loc6_ is DisplayObjectContainer && gjNsChild(_loc6_,"rewardIcon") != null)
            {
               _loc4_.push(_loc6_);
            }
         }
         _loc3_.sortOn("y",Array.NUMERIC);
         _loc4_.sort(gjNsByRow);
         for(_loc5_ = 0; _loc5_ < _loc3_.length; _loc5_++)
         {
            _loc3_[_loc5_].text = _loc5_ < gjNsPvpData.rewards.length ? String(gjNsPvpData.rewards[_loc5_].label) : "";
         }
         for(_loc5_ = 0; _loc5_ < _loc4_.length; _loc5_++)
         {
            _loc7_ = int(_loc5_ / 4);
            _loc8_ = _loc7_ < gjNsPvpData.rewards.length ? gjNsPvpData.rewards[_loc7_].items : [];
            _loc4_[_loc5_].visible = _loc5_ % 4 < _loc8_.length;
            if(_loc4_[_loc5_].visible)
            {
               gjNsItemIcon(_loc4_[_loc5_],_loc8_[_loc5_ % 4]);
               gjNsSetText(gjNsChild(_loc4_[_loc5_],"ownedTxt"),"");
               gjNsSetText(gjNsChild(_loc4_[_loc5_],"amountTxt"),int(_loc8_[_loc5_ % 4].n) > 1 ? "x" + int(_loc8_[_loc5_ % 4].n) : "");
            }
         }
         _loc2_.visible = true;
         _loc2_.buttonMode = true;
         if(!_loc2_.hasEventListener(MouseEvent.CLICK))
         {
            _loc2_.addEventListener(MouseEvent.CLICK,gjNsPvpRewardsClose);
         }
      }

      // top down, then left to right
      private static function gjNsByRow(param1:DisplayObject, param2:DisplayObject) : Number
      {
         if(Math.abs(param1.y - param2.y) > 5)
         {
            return param1.y - param2.y;
         }
         return param1.x - param2.x;
      }

      private static function gjNsPvpRewardsClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsPvpMc,"rewardMC").visible = false;
      }

      // Ninja Sage's league table, with the Arena's points (ns-panels.mjs TEXTS); closing it goes back
      private static function gjNsPvpLeagues(param1:MouseEvent) : void
      {
         gjNsScreenOpen("ArenaLeague",gjNsPvpLeaguesReady);
      }

      private static function gjNsPvpLeaguesReady(param1:MovieClip) : void
      {
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsPvpBack);
      }

      private static function gjNsPvpBack(param1:MouseEvent) : void
      {
         gjNsPvp();
      }

      // PvpLeaderboard.getPlayerHead: the top three's heads. Their characters come the way a
      // friend's visit loads them (CharacterDAO.getCharacterProfileById); only their face and hair
      // files are loaded, quietly, one after another.
      private static function gjNsPvpHeads() : void
      {
         var _loc1_:int = 0;
         gjNsPvpChars = [];
         gjNsPvpWait = Math.min(3,gjNsPvpData.top.length);
         for(_loc1_ = 0; _loc1_ < gjNsPvpWait; _loc1_++)
         {
            Main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),int(gjNsPvpData.top[_loc1_].id),true],gjNsPvpOnProfile);
         }
      }

      private static function gjNsPvpOnProfile(param1:Object) : void
      {
         var _loc2_:Character = null;
         var _loc3_:int = 0;
         if(gjNsPvpMc == null || gjNsPvpChars == null)
         {
            return;
         }
         try
         {
            if(param1 != null && String(param1.status) == "1" && param1.result != null)
            {
               _loc2_ = Main.createCharacter(Main.dataParser.parseRawCharacter(param1.result,true));
               for(_loc3_ = 0; _loc3_ < 3 && _loc3_ < gjNsPvpData.top.length; _loc3_++)
               {
                  if(int(gjNsPvpData.top[_loc3_].id) == int(param1.result.character_id))
                  {
                     gjNsPvpChars[_loc3_] = _loc2_;
                  }
               }
            }
         }
         catch(e:Error)
         {
         }
         if(--gjNsPvpWait > 0)
         {
            return;
         }
         gjNsPvpQueue = [];
         for each(var c:Character in gjNsPvpChars)
         {
            if(c != null)
            {
               gjNsPvpQueue.push(c.getFace(),c.getHair());
            }
         }
         gjNsPvpNext();
      }

      private static function gjNsPvpNext() : void
      {
         while(gjNsPvpQueue != null && gjNsPvpQueue.length > 0)
         {
            gjNsPvpLoading = String(gjNsPvpQueue.shift());
            if(!Item.hasItem(gjNsPvpLoading))
            {
               Main.dynamicLoad("swf/items/" + gjNsPvpLoading + ".swf",gjNsPvpItemLoaded);
               return;
            }
         }
         gjNsPvpDrawHeads();
      }

      private static function gjNsPvpItemLoaded(param1:MovieClip) : void
      {
         var _loc2_:Item = null;
         if(gjNsPvpMc == null)
         {
            return;
         }
         if(param1 != null && !Item.hasItem(gjNsPvpLoading))
         {
            _loc2_ = new Item(gjNsPvpLoading);
            _loc2_.setSwf(param1);
            Item.setItem(_loc2_);
         }
         gjNsPvpNext();
      }

      private static function gjNsPvpDrawHeads() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:* = null;
         for(_loc1_ = 0; _loc1_ < gjNsPvpChars.length; _loc1_++)
         {
            if(gjNsPvpChars[_loc1_] == null)
            {
               continue;
            }
            _loc3_ = gjNsChild(gjNsChild(gjNsPvpMc,"rankInfoMc" + _loc1_),"headHolder");
            try
            {
               _loc2_ = Character(gjNsPvpChars[_loc1_]).getHead();
               _loc2_.scaleX = 1.7;
               _loc2_.scaleY = 1.7;
               _loc2_.x += 10;
               _loc2_.y -= 20;
               while(DisplayObjectContainer(_loc3_).numChildren > 0)
               {
                  DisplayObjectContainer(_loc3_).removeChildAt(0);
               }
               DisplayObjectContainer(_loc3_).addChild(_loc2_);
            }
            catch(e:Error)
            {
            }
         }
      }

      // ---- season event menus (id.ninjasage.features.HalloweenMenu, ...; the "ev_*" windows of
      // App\Game\Ui, tab "ns": bosses, energy, milestones, preview, training, gacha, rules) ----
      private static const GJ_NS_SEASON:Object = {
         "ev_halloween":"HalloweenMenu",
         "ev_christmas":"ChristmasMenu",
         "ev_underworld":"ConfrontingDeathMenu",
         "ev_thanksgiving":"FeastOfGratitudeMenu",
         "ev_kyunoki":"PhantomKyunokiMenu",
         // no menu of their own in Ninja Sage: its Feast of Gratitude menu with our picture ("skin")
         "ev_kaiju":"FeastOfGratitudeMenu",
         "ev_yinyang":"FeastOfGratitudeMenu",
         "ev_independence":"FeastOfGratitudeMenu",
         "ev_valentine":"FeastOfGratitudeMenu",
         "ev_newyear":"FeastOfGratitudeMenu",
         "ev_summer":"FeastOfGratitudeMenu",
         "ev_easter":"FeastOfGratitudeMenu",
         "ev_anniversary":"FeastOfGratitudeMenu",
         "ev_wmg":"FeastOfGratitudeMenu",
         "ev_ramadhan":"FeastOfGratitudeMenu"
      };

      private static const GJ_NS_PREVIEW:Array = ["hair","set","back","weapon","skill"];

      private static var gjNsSeasonMc:MovieClip = null;

      private static var gjNsSeasonKey:String = null;

      private static var gjNsSeasonData:Object = null;

      private static var gjNsSeasonPage:int = 1;

      private static var gjNsSeasonPick:Dictionary = new Dictionary();

      private static var gjNsSeasonAsk:Object = null;

      public static function gjNsSeason(param1:String) : void
      {
         gjNsSeasonKey = param1;
         gjNsSeasonData = null;
         gjNsSeasonPage = 1;
         gjNsScreenOpen(String(GJ_NS_SEASON[param1]),gjNsSeasonReady);
      }

      // the parts of the menu, each a clip with its "content"
      private static function gjNsSeasonPart(param1:String) : *
      {
         return gjNsChild(gjNsChild(gjNsSeasonMc,param1),"content");
      }

      // HalloweenMenu.initUI (the other menus: gjNsSeasonReadyB)
      private static function gjNsSeasonReady(param1:MovieClip) : void
      {
         var _loc2_:* = null;
         gjNsSeasonMc = param1;
         gjNsSeasonB = false;
         gjNsSeasonC = false;
         gjNsScreenFitStage(param1);
         if(gjNsChild(param1,"menuMC") != null && gjNsChild(gjNsChild(param1,"menuMC"),"content") == null)
         {
            gjNsSeasonReadyB(param1);
            return;
         }
         if(gjNsChild(param1,"menuMC") == null && gjNsChild(param1,"btn_battle") != null)
         {
            gjNsSeasonReadyC(param1);
            return;
         }
         for each(var n:String in ["milestoneMC","rewardListMC","bossDetailMc","rulesMC"])
         {
            if(gjNsChild(param1,n) != null)
            {
               gjNsChild(param1,n).visible = false;
            }
         }
         _loc2_ = gjNsSeasonPart("menuMC");
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(_loc2_,"rewardListBtn"),gjNsSeasonPreview);
         gjNsButton(gjNsChild(_loc2_,"materialMarketBtn"),gjNsSeasonPreview);
         gjNsButton(gjNsChild(_loc2_,"gachaBtn"),gjNsSeasonGacha);
         gjNsButton(gjNsChild(_loc2_,"battleBtn"),gjNsSeasonBattle);
         gjNsButton(gjNsChild(_loc2_,"trainingBtn"),gjNsSeasonTraining);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),gjNsSeasonKey,"ns"],gjNsSeasonOnData);
      }

      private static function gjNsSeasonOnData(param1:Object) : void
      {
         try
         {
            if(gjNsSeasonMc == null)
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "This event is not running right now.");
               gjNsScreenClose();
               return;
            }
            gjNsSeasonData = param1.panel.ns;
            if(gjNsSeasonC)
            {
               gjNsSeasonRefreshC();
               return;
            }
            if(gjNsSeasonB)
            {
               if(!gjNsSeasonSkinned)
               {
                  gjNsSeasonSkin();
               }
               gjNsSeasonRefreshB();
               return;
            }
            if(gjNsSeasonPart("bossDetailMc") != null && gjNsChild(gjNsSeasonMc,"bossDetailMc").visible)
            {
               gjNsSeasonBoss();
            }
            if(gjNsChild(gjNsSeasonMc,"milestoneMC").visible)
            {
               gjNsSeasonMilestones(null);
            }
            if(gjNsChild(gjNsSeasonMc,"rewardListMC").visible)
            {
               gjNsSeasonPreview(null);
            }
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsSeasonOnData: " + e.message);
         }
      }

      // GjUi.act on the event, the menu kept up to date by the answer
      private static function gjNsSeasonAct(param1:String, param2:String) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjNsSeasonKey,param1,param2,Main.getHash(gjNsSeasonKey + param1 + param2),"ns"],gjNsSeasonOnAct);
      }

      private static function gjNsSeasonOnAct(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            if(param1.update_inventory.add_item_id is Array && param1.update_inventory.add_item_id.length > 0)
            {
               gjSndReward();
            }
         }
         if(param1.battle != null)
         {
            // HalloweenMenu.onStartEventAmf: the menu closes and the battle starts
            gjNsScreenClose();
            gjUiBattle(param1.battle);
            return;
         }
         gjNsSeasonOnData(param1);
      }

      // ---- the boss pages (bossDetailMc: enemyMc frame per boss, level, gold, XP, kills, hearts) ----
      private static function gjNsSeasonBattle(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsSeasonPart("bossDetailMc");
         if(gjNsSeasonData == null)
         {
            return;
         }
         gjNsChild(gjNsSeasonMc,"bossDetailMc").visible = true;
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsSeasonBattleClose);
         gjNsButton(gjNsChild(_loc2_,"attackBtn"),gjNsSeasonFight);
         gjNsButton(gjNsChild(gjNsChild(_loc2_,"energyMC"),"heartBtn"),gjNsSeasonRefill);
         gjNsButton(gjNsChild(_loc2_,"milestoneBtn"),gjNsSeasonMilestones);
         gjNsButton(gjNsChild(_loc2_,"rulesBtn"),gjNsSeasonRules);
         gjNsButton(gjNsChild(gjNsChild(_loc2_,"pageMC"),"btn_prev"),gjNsSeasonTurn);
         gjNsButton(gjNsChild(gjNsChild(_loc2_,"pageMC"),"btn_next"),gjNsSeasonTurn);
         gjNsSeasonBoss();
      }

      // HalloweenMenu.updateBossDetail / updateEnergy / updatePageText
      private static function gjNsSeasonBoss() : void
      {
         var _loc1_:* = gjNsSeasonPart("bossDetailMc");
         var _loc2_:Array = gjNsSeasonData.bosses;
         var _loc3_:Object = _loc2_[gjNsSeasonPage - 1];
         var _loc4_:int = 0;
         var _loc5_:MovieClip = gjNsChild(_loc1_,"enemyMc") as MovieClip;
         var _loc6_:int = String(gjNsSeasonData.coin) != "" ? 1 : 0;
         gjNsChild(_loc1_,"nameTxt").text = String(_loc3_.name);
         gjNsChild(gjNsChild(gjNsChild(_loc1_,"lvMc"),"lvLow"),"txt").text = String(_loc3_.level[0]);
         gjNsChild(gjNsChild(gjNsChild(_loc1_,"lvMc"),"lvHigh"),"txt").text = String(_loc3_.level[1]);
         gjNsChild(gjNsChild(_loc1_,"goldMc"),"txt").text = String(_loc3_.gold);
         gjNsChild(gjNsChild(_loc1_,"xpMc"),"txt").text = String(_loc3_.xp);
         gjNsChild(gjNsChild(_loc1_,"killMC"),"killTxt").text = _loc3_.kills + "/" + gjNsSeasonData.final_unlock + " Kills";
         if(_loc5_ != null)
         {
            _loc5_.gotoAndStop(Math.min(gjNsSeasonPage,_loc5_.totalFrames));
            if(gjNsChild(gjNsChild(_loc5_,"mc"),"lock") != null)
            {
               gjNsChild(gjNsChild(_loc5_,"mc"),"lock").visible = _loc3_.locked == true;
            }
         }
         // "Chance to get": the season gacha's coin (gold and XP are shown above it)
         for(_loc4_ = 0; _loc4_ < 5; _loc4_++)
         {
            gjNsChild(_loc1_,"rewardItem" + _loc4_).visible = _loc4_ < _loc6_;
            if(_loc4_ < _loc6_)
            {
               gjNsSeasonImg(gjNsChild(_loc1_,"rewardItem" + _loc4_),String(gjNsSeasonData.coin));
               if(gjNsChild(gjNsChild(_loc1_,"rewardItem" + _loc4_),"txt") != null)
               {
                  gjNsChild(gjNsChild(_loc1_,"rewardItem" + _loc4_),"txt").text = "";
               }
            }
         }
         if(gjNsChild(_loc1_,"rewardTxt") != null)
         {
            gjNsChild(_loc1_,"rewardTxt").text = "+" + _loc3_.points + " Event Points";
         }
         for(_loc4_ = 0; _loc4_ < 8; _loc4_++)
         {
            gjNsChild(gjNsChild(_loc1_,"energyMC"),"heart_" + _loc4_).visible = int(gjNsSeasonData.energy) > _loc4_;
         }
         gjNsChild(gjNsChild(_loc1_,"pageMC"),"txt_page").text = gjNsSeasonPage + "/" + _loc2_.length;
      }

      // NinjaSage.loadItemIcon(slot.holder, id, "icon"): a picture fitted in a reward slot
      private static function gjNsSeasonImg(param1:*, param2:String) : void
      {
         var _loc3_:DisplayObjectContainer = gjNsChild(param1,"holder") as DisplayObjectContainer;
         var _loc4_:MovieClip = null;
         var _loc5_:Rectangle = null;
         if(_loc3_ == null)
         {
            return;
         }
         _loc4_ = _loc3_.getChildByName("gjItem") as MovieClip;
         if(_loc4_ != null)
         {
            _loc3_.removeChild(_loc4_);
         }
         _loc5_ = DisplayObject(param1).getBounds(_loc3_);
         _loc5_.inflate(-_loc5_.width * 0.12,-_loc5_.height * 0.12);
         _loc4_ = new MovieClip();
         _loc4_.name = "gjItem";
         _loc3_.addChild(_loc4_);
         gjNsLoadFit(_loc4_,param2,_loc5_);
      }

      private static function gjNsSeasonTurn(param1:MouseEvent) : void
      {
         var _loc2_:int = gjNsSeasonData.bosses.length;
         if(param1.currentTarget.name == "btn_next" && gjNsSeasonPage < _loc2_)
         {
            ++gjNsSeasonPage;
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsSeasonPage > 1)
         {
            --gjNsSeasonPage;
         }
         gjNsSeasonBoss();
      }

      private static function gjNsSeasonBattleClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsSeasonMc,"bossDetailMc").visible = false;
      }

      // HalloweenMenu.startBattle: one Heart, the server starts the battle
      private static function gjNsSeasonFight(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsSeasonData.bosses[gjNsSeasonPage - 1];
         if(_loc2_.locked == true)
         {
            gjNsInfo("Defeat the other bosses " + gjNsSeasonData.final_unlock + " times to face " + _loc2_.name + ".");
            return;
         }
         if(int(gjNsSeasonData.energy) <= 0)
         {
            gjNsInfo("You have no Hearts left. They come back by themselves, or refill them with the heart button.");
            return;
         }
         gjNsSeasonAct("fight",String(gjNsSeasonPage - 1));
      }

      // HalloweenMenu.refillConfirmation
      private static function gjNsSeasonRefill(param1:MouseEvent) : void
      {
         if(int(gjNsSeasonData.energy) >= int(gjNsSeasonData.energy_max))
         {
            gjNsInfo("Your Hearts are full already.");
            return;
         }
         Main.showConfirmation("Are you sure to refill full energy for " + gjNsSeasonData.refill + " tokens?",gjNsSeasonRefillGo,gjDealsNothing);
      }

      private static function gjNsSeasonRefillGo(... rest) : void
      {
         gjNsSeasonAct("refill","");
      }

      // ---- battle milestones (milestoneMC: iconMc0..7, requiredBattleTxt*, btn_claim_*) ----
      private static function gjNsSeasonMilestones(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsSeasonPart("milestoneMC");
         var _loc3_:Array = gjNsSeasonData.milestones;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:* = null;
         gjNsChild(gjNsSeasonMc,"milestoneMC").visible = true;
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsSeasonMilestonesClose);
         gjNsChild(_loc2_,"txt_title").text = String(gjNsSeasonData.title) + " Milestone";
         gjNsChild(_loc2_,"txt_draws").text = "You\'ve won " + int(gjNsSeasonData.battles) + " battles!";
         for(_loc4_ = 0; _loc4_ < 8; _loc4_++)
         {
            _loc5_ = _loc4_ < _loc3_.length ? _loc3_[_loc4_] : null;
            gjNsGachaPrize(gjNsChild(_loc2_,"iconMc" + _loc4_),_loc5_);
            gjNsChild(_loc2_,"requiredBattleTxt" + _loc4_).text = _loc5_ != null ? _loc5_.req + " Battles" : "";
            _loc6_ = gjNsChild(_loc2_,"btn_claim_" + _loc4_);
            _loc6_.visible = _loc5_ != null && _loc5_.claimed != true && int(gjNsSeasonData.battles) >= int(_loc5_.req);
            gjNsSeasonPick[_loc6_] = _loc5_ != null ? String(_loc5_.req) : null;
            gjNsButton(_loc6_,_loc6_.visible ? gjNsSeasonClaim : null);
            if(_loc5_ != null && _loc5_.claimed == true && gjNsChild(gjNsChild(_loc2_,"iconMc" + _loc4_),"ownedTxt") != null)
            {
               gjNsChild(gjNsChild(_loc2_,"iconMc" + _loc4_),"ownedTxt").visible = true;
               gjNsChild(gjNsChild(_loc2_,"iconMc" + _loc4_),"ownedTxt").text = "Claimed";
            }
         }
      }

      private static function gjNsSeasonClaim(param1:MouseEvent) : void
      {
         gjNsSeasonAct("milestone",String(gjNsSeasonPick[param1.currentTarget]));
      }

      private static function gjNsSeasonMilestonesClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsSeasonMc,"milestoneMC").visible = false;
      }

      // ---- the reward list (rewardListMC: item_0..4 = hair, set, back, weapon, skill; four each),
      // bought with Event Points ----
      private static function gjNsSeasonPreview(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsSeasonPart("rewardListMC");
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:* = null;
         var _loc7_:Object = null;
         if(gjNsSeasonData == null)
         {
            return;
         }
         gjNsChild(gjNsSeasonMc,"rewardListMC").visible = true;
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsSeasonPreviewClose);
         gjNsChild(_loc2_,"txt_title").text = "Points: " + int(gjNsSeasonData.points);
         for(_loc3_ = 0; _loc3_ < 5; _loc3_++)
         {
            _loc5_ = gjNsSeasonData.preview[GJ_NS_PREVIEW[_loc3_]] as Array;
            for(_loc4_ = 0; _loc4_ < 4; _loc4_++)
            {
               _loc6_ = gjNsChild(gjNsChild(_loc2_,"item_" + _loc3_),"iconMC_" + _loc4_);
               if(_loc6_ == null)
               {
                  continue;
               }
               _loc7_ = _loc5_ != null && _loc4_ < _loc5_.length ? _loc5_[_loc4_] : null;
               _loc6_.visible = _loc7_ != null;
               if(_loc7_ == null)
               {
                  continue;
               }
               gjNsItemIcon(_loc6_,_loc7_.items[0]);
               gjNsChild(_loc6_,"ownedTxt").visible = true;
               gjNsChild(_loc6_,"ownedTxt").text = _loc7_.owned == true ? "Owned" : _loc7_.price + " pts";
               gjNsSeasonPick[_loc6_] = _loc7_.owned == true ? null : {
                  "arg":GJ_NS_PREVIEW[_loc3_] + "." + _loc4_,
                  "price":_loc7_.price,
                  "code":_loc7_.items[0].code
               };
               gjNsButton(_loc6_,_loc7_.owned == true ? null : gjNsSeasonBuyAsk);
            }
         }
      }

      private static function gjNsSeasonBuyAsk(param1:MouseEvent) : void
      {
         gjNsSeasonAsk = gjNsSeasonPick[param1.currentTarget];
         if(gjNsSeasonAsk == null)
         {
            return;
         }
         if(int(gjNsSeasonData.points) < int(gjNsSeasonAsk.price))
         {
            gjNsInfo("You need " + gjNsSeasonAsk.price + " Event Points. Win battles to earn more!");
            return;
         }
         Main.showConfirmation("Get this item for " + gjNsSeasonAsk.price + " Event Points?",gjNsSeasonBuy,gjDealsNothing);
      }

      private static function gjNsSeasonBuy(... rest) : void
      {
         if(gjNsSeasonAsk != null)
         {
            gjNsSeasonAct("preview",String(gjNsSeasonAsk.arg));
         }
      }

      private static function gjNsSeasonPreviewClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsSeasonMc,"rewardListMC").visible = false;
      }

      // ---- rules, training, gacha ----
      private static function gjNsSeasonRules(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsSeasonPart("rulesMC");
         gjNsChild(gjNsSeasonMc,"rulesMC").visible = true;
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsSeasonRulesClose);
         gjNsChild(_loc2_,"titleTxt").text = String(gjNsSeasonData.title);
         gjNsChild(_loc2_,"nameTxt").text = String(gjNsSeasonData.rules);
      }

      private static function gjNsSeasonRulesClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsSeasonMc,"rulesMC").visible = false;
      }

      // HalloweenMenu.openTraining (HalloweenTraining): the event kinjutsu for tokens
      private static function gjNsSeasonTraining(param1:MouseEvent) : void
      {
         var _loc2_:Array = gjNsSeasonData != null ? gjNsSeasonData.training as Array : null;
         if(_loc2_ == null || _loc2_.length == 0)
         {
            gjNsInfo("This event has no training jutsu.");
            return;
         }
         if(GJ_NS_SEASON[gjNsSeasonKey] == "HalloweenMenu")
         {
            gjNsTrain();
            return;
         }
         if(gjNsChild(gjNsSeasonMc,"trainingMC") == null)
         {
            gjNsMarketForEvent(gjNsSeasonKey,gjNsSeasonData);
            return;
         }
         if(_loc2_[0].owned == true)
         {
            gjNsInfo("You already know " + _loc2_[0].name + ".");
            return;
         }
         Main.showConfirmation("Learn " + _loc2_[0].name + " for " + _loc2_[0].price + " Tokens?",gjNsSeasonLearn,gjDealsNothing);
      }

      // ---- HalloweenTraining (the Halloween menu's training: Item_0.., free / Emblem price);
      // its own screen, so closing it opens the menu again ----
      private static var gjNsTrainMc:MovieClip = null;

      private static var gjNsTrainKey:String = null;

      private static var gjNsTrainData:Object = null;

      private static var gjNsTrainPick:Dictionary = new Dictionary();

      private static var gjNsTrainSel:int = 0;

      private static function gjNsTrain() : void
      {
         gjNsTrainKey = gjNsSeasonKey;
         gjNsTrainData = gjNsSeasonData;
         gjNsScreenOpen("HalloweenTraining",gjNsTrainReady);
      }

      private static function gjNsTrainReady(param1:MovieClip) : void
      {
         gjNsTrainMc = param1;
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsTrainClose);
         gjNsTrainShow();
      }

      // HalloweenTraining.initUI: the jutsu, its price for free users and for the Ninja Emblem,
      // a tick once known
      private static function gjNsTrainShow() : void
      {
         var _loc1_:* = gjNsChild(gjNsTrainMc,"contentMC");
         var _loc2_:Array = gjNsTrainData.training;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         var _loc7_:Boolean = gjNsTrainData.emblem == true;
         for(_loc3_ = 0; gjNsChild(_loc1_,"Item_" + _loc3_) != null; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc1_,"Item_" + _loc3_);
            _loc6_ = _loc3_ < _loc2_.length ? _loc2_[_loc3_] : null;
            _loc4_.visible = _loc6_ != null;
            if(_loc6_ == null)
            {
               continue;
            }
            _loc5_ = gjNsChild(_loc4_,"skill");
            gjNsSetText(gjNsChild(_loc4_,"skillName"),String(_loc6_.name));
            gjNsSkillIcon(gjNsChild(_loc4_,"iconMC"),String(_loc6_.items[0].code));
            gjNsSetText(gjNsChild(_loc5_,"price_1"),String(_loc6_.prices[0]));
            gjNsSetText(gjNsChild(_loc5_,"price_2"),String(_loc6_.prices[1]));
            gjNsChild(_loc4_,"tick").visible = _loc6_.owned == true;
            gjNsChild(_loc5_,"buyBtn_1").visible = !_loc7_ && _loc6_.owned != true;
            gjNsChild(_loc5_,"buyBtn_2").visible = _loc7_ && _loc6_.owned != true;
            gjNsChild(_loc5_,"getEmblemBtn").visible = !_loc7_;
            gjNsTrainPick[gjNsPath(_loc5_,"buyBtn_1.buyBtn")] = _loc3_;
            gjNsTrainPick[gjNsPath(_loc5_,"buyBtn_2.buyBtn")] = _loc3_;
            gjNsButton(gjNsPath(_loc5_,"buyBtn_1.buyBtn"),gjNsTrainAsk,"Buy");
            gjNsButton(gjNsPath(_loc5_,"buyBtn_2.buyBtn"),gjNsTrainAsk,"Buy");
            gjNsButton(gjNsChild(_loc5_,"getEmblemBtn"),gjNsPayClick,"GET EMBLEM");
         }
      }

      // HalloweenTraining.showConfirmation
      private static function gjNsTrainAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         gjNsTrainSel = int(gjNsTrainPick[param1.currentTarget]);
         _loc2_ = gjNsTrainData.training[gjNsTrainSel];
         Main.showConfirmation("Confirm buying " + _loc2_.name + " for " + _loc2_.prices[gjNsTrainData.emblem == true ? 1 : 0] + " tokens?",gjNsTrainBuy,gjDealsNothing);
      }

      private static function gjNsTrainBuy(... rest) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjNsTrainKey,"learn",String(gjNsTrainSel),Main.getHash(gjNsTrainKey + "learn" + gjNsTrainSel),"ns"],gjNsTrainOnBuy);
      }

      // HalloweenTraining.buyResponse: the reward popup, the jutsu ticked
      private static function gjNsTrainOnBuy(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjNsTrainData = param1.panel.ns;
         }
         if(gjNsTrainMc != null)
         {
            gjNsTrainShow();
         }
      }

      private static function gjNsTrainClose(param1:MouseEvent) : void
      {
         gjNsSeason(gjNsTrainKey);
      }

      private static function gjNsSeasonLearn(... rest) : void
      {
         gjNsSeasonAct("learn","0");
      }

      // ---- the other season menus (ChristmasMenu, ConfrontingDeathMenu, FeastOfGratitudeMenu):
      // parts straight under each popup, boss cards to pick from, milestones in reward_0..7 ----
      private static var gjNsSeasonB:Boolean = false;

      private static var gjNsSeasonSel:int = -1;

      // a child by a dotted path ("content.energyMC.heartBtn")
      private static function gjNsPath(param1:*, param2:String) : *
      {
         var _loc3_:* = param1;
         for each(var n:String in param2.split("."))
         {
            _loc3_ = gjNsChild(_loc3_,n);
            if(_loc3_ == null)
            {
               return null;
            }
         }
         return _loc3_;
      }

      // the first path that exists
      private static function gjNsAny(param1:*, param2:Array) : *
      {
         var _loc3_:* = null;
         for each(var p:String in param2)
         {
            _loc3_ = gjNsPath(param1,p);
            if(_loc3_ != null)
            {
               return _loc3_;
            }
         }
         return null;
      }

      private static function gjNsSetText(param1:*, param2:String) : void
      {
         if(param1 != null && "text" in param1)
         {
            param1.text = param2;
         }
      }

      private static var gjNsSeasonSkinned:Boolean = false;

      // the borrowed menu dressed for this event (data "skin"): only its buttons stay on the menu,
      // over our picture of the event; no package button without a package
      private static function gjNsSeasonSkin() : void
      {
         var _loc1_:* = gjNsChild(gjNsSeasonMc,"menuMC");
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:MovieClip = null;
         var _loc5_:Point = null;
         var _loc6_:Point = null;
         gjNsSeasonSkinned = true;
         if(gjNsChild(_loc1_,"btn_package") != null)
         {
            // Ninja Sage's Feast "Package" opens its training: here the event's package, or the
            // event's own training jutsu when it has no package
            gjNsChild(_loc1_,"btn_package").visible = gjNsSeasonData["package"] != null || gjNsSeasonData.training is Array && gjNsSeasonData.training.length > 0;
         }
         if(String(gjNsSeasonData.skin) == "" || !(_loc1_ is DisplayObjectContainer))
         {
            return;
         }
         for(_loc2_ = 0; _loc2_ < _loc1_.numChildren; _loc2_++)
         {
            _loc3_ = _loc1_.getChildAt(_loc2_);
            if(_loc3_.name.indexOf("btn_") != 0)
            {
               _loc3_.visible = false;
            }
         }
         _loc4_ = new MovieClip();
         _loc4_.name = "gjSkin";
         _loc1_.addChildAt(_loc4_,0);
         // the whole 1920 x 1080 screen, in the menu's own space
         _loc5_ = _loc1_.globalToLocal(gjNsSeasonMc.localToGlobal(new Point(0,0)));
         _loc6_ = _loc1_.globalToLocal(gjNsSeasonMc.localToGlobal(new Point(1920,1080)));
         gjNsLoadFit(_loc4_,String(gjNsSeasonData.skin),new Rectangle(_loc5_.x,_loc5_.y,_loc6_.x - _loc5_.x,_loc6_.y - _loc5_.y));
      }

      // a boss of a dressed menu: our drawing in place of the borrowed menu's own
      private static function gjNsSeasonBossArt(param1:*, param2:Object) : void
      {
         var _loc3_:DisplayObjectContainer = param1 != null ? param1.parent as DisplayObjectContainer : null;
         var _loc4_:MovieClip = null;
         var _loc5_:Rectangle = null;
         if(_loc3_ == null || String(gjNsSeasonData.skin) == "")
         {
            return;
         }
         param1.visible = false;
         _loc4_ = _loc3_.getChildByName("gjBoss") as MovieClip;
         if(_loc4_ != null)
         {
            _loc3_.removeChild(_loc4_);
         }
         _loc5_ = gjNsSeasonArtBox(param1,_loc3_);
         _loc4_ = new MovieClip();
         _loc4_.name = "gjBoss";
         _loc3_.addChildAt(_loc4_,_loc3_.getChildIndex(param1) + 1);
         gjNsLoadFit(_loc4_,String(param2.art),_loc5_);
      }

      // where a dressed menu's boss goes: the whole card in the battle menu (the borrowed menu's
      // own boss stood small in its middle); on the boss page, its picture box, which then shows
      // the event's scene (data "scene") behind the boss instead of the box's grey
      private static function gjNsSeasonArtBox(param1:DisplayObject, param2:DisplayObjectContainer) : Rectangle
      {
         var _loc3_:Rectangle = param1.getBounds(param2);
         var _loc4_:Rectangle = null;
         var _loc5_:Rectangle = null;
         var _loc6_:int = 0;
         var _loc7_:DisplayObject = null;
         var _loc8_:Point = new Point(_loc3_.x + _loc3_.width / 2,_loc3_.y + _loc3_.height / 2);
         var _loc9_:MovieClip = null;
         var _loc10_:Number = _loc3_.width * _loc3_.height;
         if(param2.name.indexOf("enemy_") == 0 && param2.numChildren > 0)
         {
            _loc4_ = param2.getChildAt(0).getBounds(param2);
            _loc4_.inflate(-_loc4_.width * 0.07,-_loc4_.height * 0.07);
            return _loc4_;
         }
         _loc5_ = param2.getBounds(param2);
         for(_loc6_ = 0; _loc6_ < param2.numChildren; _loc6_++)
         {
            _loc7_ = param2.getChildAt(_loc6_);
            if(_loc7_ == param1 || _loc7_.name.indexOf("gj") == 0 || !_loc7_.visible)
            {
               continue;
            }
            _loc3_ = _loc7_.getBounds(param2);
            if(_loc3_.containsPoint(_loc8_) && _loc3_.width * _loc3_.height > _loc10_ * 1.2 && _loc3_.width * _loc3_.height < _loc5_.width * _loc5_.height * 0.5 && (_loc4_ == null || _loc3_.width * _loc3_.height < _loc4_.width * _loc4_.height))
            {
               _loc4_ = _loc3_;
            }
         }
         if(_loc4_ == null)
         {
            return param1.getBounds(param2);
         }
         _loc9_ = param2.getChildByName("gjBossBg") as MovieClip;
         if(_loc9_ == null)
         {
            _loc9_ = new MovieClip();
            _loc9_.name = "gjBossBg";
            param2.addChildAt(_loc9_,param2.getChildIndex(param1));
            gjNsLoadCover(_loc9_,String(gjNsSeasonData.scene),_loc4_.clone());
         }
         _loc4_ = _loc4_.clone();
         _loc4_.inflate(-_loc4_.width * 0.04,-_loc4_.height * 0.04);
         return _loc4_;
      }

      // loads a picture (client asset path) into param1, covering param3 and cut to it
      private static function gjNsLoadCover(param1:MovieClip, param2:String, param3:Rectangle) : void
      {
         var box:Rectangle = param3;
         var ld:Loader = new Loader();
         var cut:Shape = new Shape();
         cut.graphics.beginFill(0);
         cut.graphics.drawRect(box.x,box.y,box.width,box.height);
         cut.graphics.endFill();
         param1.addChild(cut);
         ld.mask = cut;
         ld.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            var _loc2_:Number = Math.max(box.width / ld.width,box.height / ld.height);
            ld.scaleX = ld.scaleY = _loc2_;
            ld.x = box.x + (box.width - ld.width) / 2;
            ld.y = box.y + (box.height - ld.height) / 2;
         });
         ld.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,gjNsMenuImgFail);
         param1.addChild(ld);
         ld.load(new URLRequest(gjAsset(param2)));
      }

      // ChristmasMenu.initUI / ConfrontingDeathMenu.initUI / FeastOfGratitudeMenu.initUI
      private static function gjNsSeasonReadyB(param1:MovieClip) : void
      {
         var _loc2_:* = gjNsChild(param1,"menuMC");
         gjNsSeasonB = true;
         gjNsSeasonSkinned = false;
         gjNsSeasonSel = -1;
         for each(var n:String in ["milestoneMC","rewardListMC","bossDetailMc","trainingMC","packageMC","previewMC","newYearMC","minigameCoverMC"])
         {
            if(gjNsChild(param1,n) != null)
            {
               gjNsChild(param1,n).visible = false;
            }
         }
         _loc2_.visible = true;
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(_loc2_,"btn_rewardList"),gjNsSeasonPreviewB);
         gjNsButton(gjNsChild(_loc2_,"btn_materialmarket"),gjNsSeasonPreviewB);
         gjNsButton(gjNsChild(_loc2_,"btn_milestone"),gjNsSeasonMilestonesB);
         gjNsButton(gjNsChild(_loc2_,"btn_battle"),gjNsSeasonBattleB);
         gjNsButton(gjNsChild(_loc2_,"btn_gacha"),gjNsSeasonGacha);
         gjNsButton(gjNsChild(_loc2_,"btn_training"),gjNsSeasonTrainingB);
         gjNsButton(gjNsChild(_loc2_,"btn_package"),gjNsSeasonPackageB);
         // features of Ninja Sage's servers this event does not have here
         for each(var h:String in ["btn_newYear","btn_minigame","btn_leaderboard"])
         {
            if(gjNsChild(_loc2_,h) != null)
            {
               gjNsChild(_loc2_,h).visible = false;
            }
         }
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),gjNsSeasonKey,"ns"],gjNsSeasonOnData);
      }

      // ---- PhantomKyunokiMenu: one screen with the boss, its hearts and rewards, the battle
      // milestones (reward_0..3) and buttons for the training and Reward List popups ----
      private static var gjNsSeasonC:Boolean = false;

      private static function gjNsSeasonReadyC(param1:MovieClip) : void
      {
         gjNsSeasonC = true;
         gjNsSeasonSel = 0;
         for each(var n:String in ["trainingMC","rewardListMC","previewMC","previewItemMC"])
         {
            if(gjNsChild(param1,n) != null)
            {
               gjNsChild(param1,n).visible = false;
            }
         }
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"btn_rewardList"),gjNsSeasonPreviewB);
         gjNsButton(gjNsChild(param1,"btn_training"),gjNsSeasonTrainingB);
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),gjNsSeasonKey,"ns"],gjNsSeasonOnData);
      }

      private static function gjNsSeasonRefreshC() : void
      {
         gjNsSeasonDetailB(0);
         gjNsSeasonMilestonesB(null);
         if(gjNsChild(gjNsSeasonMc,"rewardListMC").visible)
         {
            gjNsSeasonPreviewB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"trainingMC").visible)
         {
            gjNsSeasonTrainingB(null);
         }
      }

      // a popup over the menu (Ninja Sage hides the menu behind it)
      private static function gjNsSeasonShowB(param1:String, param2:Boolean) : void
      {
         if(gjNsChild(gjNsSeasonMc,param1) != null)
         {
            gjNsChild(gjNsSeasonMc,param1).visible = param2;
         }
         if(gjNsChild(gjNsSeasonMc,"menuMC") != null)
         {
            gjNsChild(gjNsSeasonMc,"menuMC").visible = !param2;
         }
      }

      // ---- the event's Ninja Sage extras whose own buttons no file kept (data "extras", config
      // gjui.events.<key>.extras: the Anniversary's set packages, Fukubukuro, Wishing Tree and
      // minigame; the World Master Games' minigame): planks of the borrowed menu's own look with
      // other words, in the free places around its planks ----
      private static var gjNsSeasonExtraOf:Dictionary = new Dictionary(true);

      private static function gjNsSeasonExtras() : void
      {
         var _loc1_:DisplayObjectContainer = gjNsChild(gjNsSeasonMc,"menuMC") as DisplayObjectContainer;
         var _loc2_:Array = gjNsSeasonData != null && gjNsSeasonData.extras is Array ? gjNsSeasonData.extras as Array : [];
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:Sprite = null;
         var _loc6_:Array = null;
         var _loc7_:Rectangle = null;
         if(_loc1_ == null)
         {
            return;
         }
         // the planks of a load before
         for(_loc3_ = _loc1_.numChildren - 1; _loc3_ >= 0; _loc3_--)
         {
            if(_loc1_.getChildAt(_loc3_).name.indexOf("gjExtra") == 0)
            {
               _loc1_.removeChildAt(_loc3_);
            }
         }
         _loc6_ = gjNsSeasonExtraSpots(_loc1_);
         for(_loc3_ = 0; _loc3_ < _loc2_.length && _loc3_ < _loc6_.length; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc1_,String(_loc2_[_loc3_].art));
            if(!(_loc4_ is SimpleButton))
            {
               _loc4_ = gjNsChild(_loc1_,"btn_battle");
            }
            _loc5_ = _loc4_ is SimpleButton ? gjNsPlank(SimpleButton(_loc4_),String(_loc2_[_loc3_].label)) : null;
            if(_loc5_ == null)
            {
               _loc5_ = gjGreenButton(String(_loc2_[_loc3_].label),34);
            }
            else
            {
               _loc5_.scaleX = _loc4_.scaleX;
               _loc5_.scaleY = _loc4_.scaleY;
            }
            _loc5_.name = "gjExtra" + _loc3_;
            _loc1_.addChild(_loc5_);
            _loc7_ = _loc5_.getBounds(_loc1_);
            _loc5_.x += Point(_loc6_[_loc3_]).x - _loc7_.x;
            _loc5_.y += Point(_loc6_[_loc3_]).y - _loc7_.y;
            gjNsSeasonExtraOf[_loc5_] = _loc2_[_loc3_];
            _loc5_.addEventListener(MouseEvent.CLICK,gjNsSeasonExtraClick);
         }
      }

      // where the planks go (their top left, in the menu's space): under Battle and under Reward (the
      // Material Market's row), then left of Milestone and right of Package, clear of those
      private static function gjNsSeasonExtraSpots(param1:DisplayObjectContainer) : Array
      {
         var _loc2_:Array = [];
         var b:Rectangle = gjNsChild(param1,"btn_battle") != null ? DisplayObject(gjNsChild(param1,"btn_battle")).getBounds(param1) : null;
         var r:Rectangle = gjNsChild(param1,"btn_rewardList") != null ? DisplayObject(gjNsChild(param1,"btn_rewardList")).getBounds(param1) : null;
         var m:Rectangle = gjNsChild(param1,"btn_milestone") != null ? DisplayObject(gjNsChild(param1,"btn_milestone")).getBounds(param1) : null;
         var p:Rectangle = gjNsChild(param1,"btn_package") != null ? DisplayObject(gjNsChild(param1,"btn_package")).getBounds(param1) : null;
         var mm:Rectangle = gjNsChild(param1,"btn_materialmarket") != null ? DisplayObject(gjNsChild(param1,"btn_materialmarket")).getBounds(param1) : null;
         var gap:Number = 0;
         if(b == null || r == null || m == null || p == null || mm == null)
         {
            return _loc2_;
         }
         gap = b.width * 0.06;
         _loc2_.push(new Point(b.x,mm.y));
         _loc2_.push(new Point(r.x,mm.y));
         _loc2_.push(new Point(Math.min(b.x,m.x - b.width - gap),m.y));
         _loc2_.push(new Point(Math.max(r.x,p.right + gap),p.y));
         return _loc2_;
      }

      // a plank of the menu's own look (a SimpleButton: the plank, its words, an icon) with other
      // words: its up and over looks drawn with param2 in their own text fields, put back after
      private static function gjNsPlank(param1:SimpleButton, param2:String) : Sprite
      {
         var plank:Sprite = new Sprite();
         var up:Bitmap = gjNsPlankLook(param1.upState,param2);
         var over:Bitmap = gjNsPlankLook(param1.overState,param2);
         if(up == null)
         {
            return null;
         }
         plank.addChild(up);
         if(over != null)
         {
            over.visible = false;
            plank.addChild(over);
         }
         plank.buttonMode = true;
         plank.useHandCursor = true;
         plank.mouseChildren = false;
         plank.addEventListener(MouseEvent.ROLL_OVER,function(param1:MouseEvent):void
         {
            if(over != null)
            {
               over.visible = true;
               up.visible = false;
            }
         });
         plank.addEventListener(MouseEvent.ROLL_OUT,function(param1:MouseEvent):void
         {
            if(over != null)
            {
               over.visible = false;
               up.visible = true;
            }
         });
         return plank;
      }

      private static function gjNsPlankLook(param1:DisplayObject, param2:String) : Bitmap
      {
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         var _loc6_:TextField = null;
         var _loc7_:String = null;
         var _loc8_:Rectangle = null;
         var _loc9_:BitmapData = null;
         var _loc10_:Bitmap = null;
         if(param1 == null || !gjCanDraw())
         {
            // no BitmapData.draw (WebGL, canvas): gjNsSeasonExtras puts a green button there
            return null;
         }
         if(param1 is TextField)
         {
            _loc3_.push(param1);
         }
         else if(param1 is DisplayObjectContainer)
         {
            for(_loc5_ = 0; _loc5_ < DisplayObjectContainer(param1).numChildren; _loc5_++)
            {
               if(DisplayObjectContainer(param1).getChildAt(_loc5_) is TextField)
               {
                  _loc3_.push(DisplayObjectContainer(param1).getChildAt(_loc5_));
               }
            }
         }
         for(_loc5_ = 0; _loc5_ < _loc3_.length; _loc5_++)
         {
            _loc6_ = TextField(_loc3_[_loc5_]);
            _loc4_.push(_loc6_.htmlText);
            _loc7_ = _loc6_.htmlText.split(_loc6_.text).join(param2);
            if(_loc6_.text != "" && _loc7_ != _loc6_.htmlText)
            {
               _loc6_.htmlText = _loc7_;
            }
            else
            {
               _loc6_.text = param2;
            }
         }
         _loc8_ = param1.getBounds(param1);
         if(_loc8_.width >= 1 && _loc8_.height >= 1)
         {
            _loc9_ = new BitmapData(Math.ceil(_loc8_.width) + 2,Math.ceil(_loc8_.height) + 2,true,0);
            _loc9_.draw(param1,new Matrix(1,0,0,1,1 - _loc8_.x,1 - _loc8_.y),null,null,null,true);
            _loc10_ = new Bitmap(_loc9_,"auto",true);
            _loc10_.x = _loc8_.x - 1;
            _loc10_.y = _loc8_.y - 1;
         }
         for(_loc5_ = 0; _loc5_ < _loc3_.length; _loc5_++)
         {
            TextField(_loc3_[_loc5_]).htmlText = String(_loc4_[_loc5_]);
         }
         return _loc10_;
      }

      private static function gjNsSeasonExtraClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsSeasonExtraOf[param1.currentTarget];
         var _loc3_:String = _loc2_ != null ? String(_loc2_.open) : "";
         if(_loc3_.indexOf("gjui:") == 0)
         {
            // a window over the menu (the set packages, the Fukubukuro bags)
            gjUiOver(_loc3_.substr(5));
         }
         else if(_loc3_.indexOf("side:") == 0)
         {
            // a 3.3 panel (the Wishing Tree): the village under it
            gjNsScreenClose();
            gjOpenSide({"panel":_loc3_.substr(5)});
         }
         else if(_loc3_ == "minigame")
         {
            gjNsSeasonMinigameAsk();
         }
      }

      // the event's minigame from a plank (menus without ChristmasMenu's minigame cover): its Hearts,
      // then a round of Pet Frenzy, or a refill once they are gone
      private static function gjNsSeasonMinigameAsk() : void
      {
         var _loc1_:Object = gjNsSeasonData != null ? gjNsSeasonData.minigame : null;
         if(_loc1_ == null)
         {
            gjNsInfo("This event has no minigame.");
            return;
         }
         if(int(_loc1_.energy) <= 0)
         {
            Main.showConfirmation("You have no minigame Hearts left. Refill them for " + int(_loc1_.refill_tokens) + " tokens?",gjNsFrenzyRefill,gjDealsNothing);
            return;
         }
         Main.showConfirmation("Play a round of Pet Frenzy? Click as many pets as you can in " + int(_loc1_.seconds) + " seconds: your rank brings Ninja Essence and " + (String(gjNsSeasonData.gacha) != "" ? "gacha coins" : "Event Points") + ". Hearts: " + int(_loc1_.energy) + "/" + int(_loc1_.max) + ".",gjNsFrenzyGo,gjDealsNothing);
      }

      private static function gjNsFrenzyGo(... rest) : void
      {
         gjNsFrenzyStart(null);
      }

      private static function gjNsSeasonRefreshB() : void
      {
         gjNsSeasonExtras();
         if(gjNsChild(gjNsSeasonMc,"bossDetailMc").visible)
         {
            gjNsSeasonBattleB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"milestoneMC").visible)
         {
            gjNsSeasonMilestonesB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"rewardListMC").visible)
         {
            gjNsSeasonPreviewB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"trainingMC") != null && gjNsChild(gjNsSeasonMc,"trainingMC").visible)
         {
            gjNsSeasonTrainingB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"packageMC") != null && gjNsChild(gjNsSeasonMc,"packageMC").visible)
         {
            gjNsSeasonPackageB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"newYearMC") != null && gjNsChild(gjNsSeasonMc,"newYearMC").visible)
         {
            gjNsSeasonNewYearB(null);
         }
         if(gjNsChild(gjNsSeasonMc,"minigameCoverMC") != null && gjNsChild(gjNsSeasonMc,"minigameCoverMC").visible)
         {
            gjNsSeasonMinigameB(null);
         }
         // ChristmasMenu's minigame button: where the event has one
         if(gjNsPath(gjNsSeasonMc,"menuMC.btn_minigame") != null)
         {
            gjNsPath(gjNsSeasonMc,"menuMC.btn_minigame").visible = gjNsSeasonData.minigame != null && gjNsChild(gjNsSeasonMc,"minigameCoverMC") != null;
            gjNsButton(gjNsPath(gjNsSeasonMc,"menuMC.btn_minigame"),gjNsSeasonMinigameB);
         }
         // ChristmasMenu's New Year button: where the event has the gift
         if(gjNsPath(gjNsSeasonMc,"menuMC.btn_newYear") != null)
         {
            gjNsPath(gjNsSeasonMc,"menuMC.btn_newYear").visible = gjNsSeasonData.new_year != null && gjNsChild(gjNsSeasonMc,"newYearMC") != null;
            gjNsButton(gjNsPath(gjNsSeasonMc,"menuMC.btn_newYear"),gjNsSeasonNewYearB);
         }
      }

      // ChristmasMenu.openNewYear: the New Year gift, free once (NewYear2026.claim); "Owned" after
      private static function gjNsSeasonNewYearB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"newYearMC");
         var _loc3_:Object = gjNsSeasonData.new_year;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         if(_loc2_ == null || _loc3_ == null)
         {
            gjNsInfo("There is no New Year gift now.");
            return;
         }
         gjNsSeasonShowB("newYearMC",true);
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         for(_loc4_ = 0; gjNsChild(_loc2_,"iconMc_" + _loc4_) != null; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"iconMc_" + _loc4_);
            _loc5_.visible = _loc4_ < _loc3_.items.length;
            if(!_loc5_.visible)
            {
               continue;
            }
            gjNsItemIcon(_loc5_,_loc3_.items[_loc4_]);
            gjNsSetText(gjNsChild(_loc5_,"amountTxt"),"");
            gjNsSetText(gjNsChild(_loc5_,"ownedTxt"),_loc3_.claimed == true ? "Owned" : "");
            if(gjNsChild(_loc5_,"btn_preview") != null)
            {
               gjNsChild(_loc5_,"btn_preview").visible = false;
            }
         }
         gjNsChild(_loc2_,"btn_claim").visible = _loc3_.claimed != true;
         gjNsButton(gjNsChild(_loc2_,"btn_claim"),gjNsSeasonNewYearClaim);
         gjNsSeasonNewYearYear(_loc2_,int(_loc3_.year));
      }

      // Ninja Sage drew "2025" into the gift (the part just under the claim button): the year
      // of this New Year in its place (tools/news-art/years.mjs -> gj/ns/newyear/<year>.png)
      private static function gjNsSeasonNewYearYear(param1:*, param2:int) : void
      {
         var _loc3_:DisplayObject = null;
         var _loc4_:MovieClip = param1.getChildByName("gjYear") as MovieClip;
         if(param2 <= 0 || _loc4_ != null && _loc4_.gjYear == param2)
         {
            return;
         }
         if(_loc4_ != null)
         {
            param1.removeChild(_loc4_);
         }
         _loc3_ = param1.getChildAt(param1.getChildIndex(gjNsChild(param1,"btn_claim")) - 1);
         if(_loc3_ == null || _loc3_.name.indexOf("instance") != 0)
         {
            return;
         }
         _loc4_ = new MovieClip();
         _loc4_.name = "gjYear";
         _loc4_.gjYear = param2;
         param1.addChildAt(_loc4_,param1.getChildIndex(_loc3_) + 1);
         gjNsLoadFit(_loc4_,"gj/ns/newyear/" + param2 + ".png",_loc3_.getBounds(param1));
         _loc4_.filters = _loc3_.filters;   // its dark blue outline
         _loc3_.visible = false;
      }

      private static function gjNsSeasonNewYearClaim(param1:MouseEvent) : void
      {
         gjNsSeasonAct("new_year","");
      }

      // ChristmasMenu.openMinigameUI: its hearts, what a round gives (the season gacha's coin,
      // Ninja Essence), start
      private static function gjNsSeasonMinigameB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"minigameCoverMC");
         var _loc3_:Object = gjNsSeasonData.minigame;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         if(_loc2_ == null || _loc3_ == null)
         {
            gjNsInfo("This event has no minigame.");
            return;
         }
         gjNsSeasonShowB("minigameCoverMC",true);
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         gjNsButton(gjNsChild(_loc2_,"btn_start"),gjNsFrenzyStart);
         gjNsButton(gjNsChild(_loc2_,"heartBtn"),gjNsFrenzyRefillAsk);
         gjNsButton(gjNsChild(_loc2_,"getMoreBtn"),gjNsPayClick);
         gjNsSetText(gjNsChild(_loc2_,"tokenTxt"),String(gjNsSeasonData.tokens));
         for(_loc4_ = 0; gjNsChild(_loc2_,"heart_" + _loc4_) != null; _loc4_++)
         {
            gjNsChild(_loc2_,"heart_" + _loc4_).visible = int(_loc3_.energy) > _loc4_;
         }
         for(_loc4_ = 0; _loc4_ < 2; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"iconMc_" + _loc4_);
            if(_loc5_ == null)
            {
               continue;
            }
            gjNsSetText(gjNsChild(_loc5_,"amountTxt"),"");
            gjNsSetText(gjNsChild(_loc5_,"ownedTxt"),"");
            if(gjNsChild(_loc5_,"btn_preview") != null)
            {
               gjNsChild(_loc5_,"btn_preview").visible = false;
            }
            if(_loc4_ == 0)
            {
               _loc5_.visible = String(gjNsSeasonData.coin) != "";
               if(_loc5_.visible)
               {
                  if(gjNsChild(_loc5_,"skillIcon") != null)
                  {
                     gjNsChild(_loc5_,"skillIcon").visible = false;
                  }
                  gjNsSeasonImgIn(gjNsChild(_loc5_,"rewardIcon"),String(gjNsSeasonData.coin));
               }
            }
            else
            {
               gjNsItemIcon(_loc5_,_loc3_.essence[0]);
            }
         }
      }

      // ChristmasMenu.refillConfirmation (the minigame's hearts)
      private static function gjNsFrenzyRefillAsk(param1:MouseEvent) : void
      {
         Main.showConfirmation("Refill your minigame Hearts for " + gjNsSeasonData.minigame.refill_tokens + " tokens?",gjNsFrenzyRefill,gjDealsNothing);
      }

      private static function gjNsFrenzyRefill(... rest) : void
      {
         gjNsSeasonAct("mg_refill","");
      }

      // ---- Pet Frenzy (Panels.PetFrenzy, the round of Christmas's minigame): its own screen
      // (tools/ninjasage/minigame_art.py -> gj/ns/PetFrenzy.swf) with slimes of its class Slimes;
      // a slime clicked is a point; at the end of the time the score goes to the server ----
      private static var gjNsFrenzyMc:MovieClip = null;

      private static var gjNsFrenzyKey:String = null;

      private static var gjNsFrenzyCoin:String = "";

      private static var gjNsFrenzySlime:Class = null;

      private static var gjNsFrenzyFoes:Array = null;

      private static var gjNsFrenzyScore:int = 0;

      private static var gjNsFrenzyLeft:int = 60;

      private static var gjNsFrenzyTimer:Timer = null;

      private static var gjNsFrenzyLife:Timer = null;

      private static var gjNsFrenzyOver:Boolean = true;

      // ChristmasMenu.startMinigame: a heart for the round, then the round's screen
      private static function gjNsFrenzyStart(param1:MouseEvent) : void
      {
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjNsSeasonKey,"mg_start","",Main.getHash(gjNsSeasonKey + "mg_start"),"ns"],gjNsFrenzyOnStart);
      }

      private static function gjNsFrenzyOnStart(param1:Object) : void
      {
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjNsFrenzyKey = gjNsSeasonKey;
         gjNsFrenzyCoin = String(gjNsSeasonData.coin);
         gjNsFrenzyLeft = param1.panel != null && param1.panel.ns != null && param1.panel.ns.minigame != null ? int(param1.panel.ns.minigame.seconds) : 60;
         gjNsFrenzyBg = gjNsSeasonData.minigame != null && gjNsSeasonData.minigame.bg != null ? String(gjNsSeasonData.minigame.bg) : "";
         gjNsScreenOpen("PetFrenzy",gjNsFrenzyReady);
      }

      // the events that borrow Christmas's Pet Frenzy (the Anniversary, the World Master Games) play
      // on their bosses' Ninja Sage battle background (minigame "bg") instead of its snow
      private static var gjNsFrenzyBg:String = "";

      private static function gjNsFrenzyReskin(param1:MovieClip) : void
      {
         var round:MovieClip = param1;
         if(gjNsFrenzyBg == "")
         {
            return;
         }
         gjNsBattleBg(gjNsFrenzyBg,function(param1:MovieClip):void
         {
            var field:DisplayObject = gjNsChild(round,"bg") as DisplayObject;
            var above:DisplayObject = null;
            if(param1 == null || gjNsFrenzyMc != round || field == null)
            {
               return;
            }
            // the snowy field, its snowflakes and the snow along its bottom edge (the unnamed part
            // just over it) go; the slimes, the clock and the rank bar stay
            if(round.getChildIndex(field) + 1 < round.numChildren)
            {
               above = round.getChildAt(round.getChildIndex(field) + 1);
               if(above.name.indexOf("instance") == 0)
               {
                  above.visible = false;
               }
            }
            field.visible = false;
            // over the whole screen: Ninja Sage's 1920 x 1080 (the screen's root) in the round's own
            // space, a little more for the game's taller stage, covered by the picture's own bounds
            var tl:Point = round.parent != null ? round.globalToLocal(round.parent.localToGlobal(new Point(0,0))) : new Point(0,0);
            var br:Point = round.parent != null ? round.globalToLocal(round.parent.localToGlobal(new Point(1920,1080))) : new Point(1920,1080);
            var want:Rectangle = new Rectangle(tl.x,tl.y,br.x - tl.x,br.y - tl.y);
            var own:Rectangle = param1.getBounds(param1);
            var k:Number = 2;
            want.inflate(want.width * 0.03,want.height * 0.06);
            if(own.width > 0 && own.height > 0)
            {
               k = Math.max(want.width / own.width,want.height / own.height);
            }
            param1.scaleX = param1.scaleY = k;
            param1.x = want.x + (want.width - own.width * k) / 2 - own.x * k;
            param1.y = want.y + (want.height - own.height * k) / 2 - own.y * k;
            param1.mouseEnabled = false;
            param1.mouseChildren = false;
            round.addChildAt(param1,round.getChildIndex(field) + 1);
         });
      }

      // PetFrenzy.init: 8 to 15 slimes, one more every 2 to 3 seconds, the clock
      private static function gjNsFrenzyReady(param1:MovieClip) : void
      {
         var _loc2_:DisplayObject = param1.parent != null ? param1.parent.getChildByName("gjSlime") : null;
         var _loc3_:int = 0;
         gjNsFrenzyMc = param1;
         gjNsScreenFitStage(param1);
         if(_loc2_ != null)
         {
            _loc2_.visible = false;
            MovieClip(_loc2_).stop();
         }
         gjNsFrenzySlime = param1.loaderInfo.applicationDomain.getDefinition("Slimes") as Class;
         gjNsFrenzyFoes = [];
         gjNsFrenzyScore = 0;
         gjNsFrenzyOver = false;
         gjNsChild(param1,"winPopupMC").visible = false;
         if(gjNsPath(param1,"bg.bg.totem") is MovieClip)
         {
            MovieClip(gjNsPath(param1,"bg.bg.totem")).gotoAndStop(1);
         }
         for(_loc3_ = 0; _loc3_ < 4; _loc3_++)
         {
            if(gjNsPath(param1,"bg.particle" + _loc3_) != null)
            {
               gjNsPath(param1,"bg.particle" + _loc3_).visible = false;
            }
         }
         gjNsFrenzyReskin(param1);
         gjNsFrenzyPoints();
         for(_loc3_ = 8 + int(Math.random() * 8); _loc3_ > 0; _loc3_--)
         {
            gjNsFrenzyLifeOne();
         }
         gjNsFrenzyLife = new Timer(2000 + Math.random() * 1000);
         gjNsFrenzyLife.addEventListener(TimerEvent.TIMER,gjNsFrenzyLifeTick);
         gjNsFrenzyLife.start();
         gjNsFrenzyTimer = new Timer(1000,gjNsFrenzyLeft);
         gjNsFrenzyTimer.addEventListener(TimerEvent.TIMER,gjNsFrenzyClock);
         gjNsFrenzyTimer.addEventListener(TimerEvent.TIMER_COMPLETE,gjNsFrenzyEnd);
         gjNsFrenzyTimer.start();
         gjNsSetText(gjNsChild(param1,"timer"),gjNsFrenzyLeft + "s");
      }

      private static function gjNsFrenzyClock(param1:TimerEvent) : void
      {
         gjNsFrenzyLeft = Math.max(0,gjNsFrenzyLeft - 1);
         if(gjNsFrenzyMc != null)
         {
            gjNsSetText(gjNsChild(gjNsFrenzyMc,"timer"),gjNsFrenzyLeft + "s");
         }
      }

      private static function gjNsFrenzyLifeTick(param1:TimerEvent) : void
      {
         gjNsFrenzyLife.delay = 2000 + Math.random() * 1000;
         gjNsFrenzyLifeOne();
      }

      // PetFrenzy.life: a slime in a free one of 16 places
      private static function gjNsFrenzyLifeOne() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         if(gjNsFrenzyOver || gjNsFrenzyMc == null || gjNsFrenzySlime == null)
         {
            return;
         }
         for(_loc1_ = 0; _loc1_ < 15; _loc1_++)
         {
            _loc2_ = int(Math.random() * 16);
            if(gjNsFrenzyFoes[_loc2_])
            {
               continue;
            }
            _loc3_ = new gjNsFrenzySlime() as MovieClip;
            gjNsFrenzySlimeSetup(_loc3_);
            gjNsFrenzyMc.addChild(_loc3_);
            _loc3_.x = Math.max(0,Math.min(1920,240 + 1280 * Math.random()));
            _loc3_.y = Math.max(200 + int(Math.random() * 201),Math.min(900,-500 + _loc2_ * 100));
            gjNsFrenzyFoes[_loc2_] = _loc3_;
            gjNsFrenzySortLayers();
            return;
         }
      }

      // a label's first and last frame (NinjaSage.getLabelFrames)
      private static function gjNsLabelFrames(param1:MovieClip, param2:String) : Object
      {
         var _loc3_:Array = param1 != null ? param1.currentLabels : [];
         var _loc4_:int = 0;
         for(_loc4_ = 0; _loc4_ < _loc3_.length; _loc4_++)
         {
            if(_loc3_[_loc4_].name == param2)
            {
               return {
                  "start":int(_loc3_[_loc4_].frame),
                  "end":(_loc4_ + 1 < _loc3_.length ? int(_loc3_[_loc4_ + 1].frame) - 1 : param1.totalFrames)
               };
            }
         }
         return null;
      }

      // PetFrenzy.handleSlimeAnimation: its colour, its loops, its eyes, a click kills it
      private static function gjNsFrenzySlimeSetup(param1:MovieClip) : void
      {
         var slime:MovieClip = param1;
         var body:MovieClip = gjNsChild(slime,"body") as MovieClip;
         var eyes:MovieClip = gjNsChild(body,"eyes") as MovieClip;
         var colour:int = 1 + int(Math.random() * 24);
         var stand:Object = gjNsLabelFrames(slime,"stand");
         var die:Object = gjNsLabelFrames(slime,"die");
         var idle:Object = gjNsLabelFrames(eyes,"idle");
         var oh:Object = gjNsLabelFrames(eyes,"oh");
         var phew:Object = gjNsLabelFrames(eyes,"phew");
         if(stand != null)
         {
            slime.addFrameScript(stand.end - 1,function():void
            {
               slime.gotoAndPlay("stand");
            });
         }
         if(die != null)
         {
            slime.addFrameScript(die.end - 1,function():void
            {
               gjNsFrenzyDeath(slime);
            });
         }
         if(body != null)
         {
            body.gotoAndStop(colour);
            if(eyes != null && gjNsChild(eyes,"color") is MovieClip)
            {
               MovieClip(gjNsChild(eyes,"color")).gotoAndStop(colour);
            }
         }
         if(eyes != null)
         {
            if(idle != null)
            {
               eyes.addFrameScript(idle.end - 1,function():void
               {
                  eyes.gotoAndPlay("idle");
               });
            }
            if(oh != null)
            {
               eyes.addFrameScript(oh.end - 1,function():void
               {
                  eyes.gotoAndPlay("oh");
               });
            }
            if(phew != null)
            {
               eyes.addFrameScript(phew.end - 1,function():void
               {
                  eyes.gotoAndPlay("idle");
               });
            }
         }
         if(body == null)
         {
            return;
         }
         body.buttonMode = true;
         body.addEventListener(MouseEvent.MOUSE_OVER,function(param1:MouseEvent):void
         {
            if(eyes != null && slime.gjDead != true)
            {
               eyes.gotoAndPlay("oh");
            }
         });
         body.addEventListener(MouseEvent.MOUSE_OUT,function(param1:MouseEvent):void
         {
            if(eyes != null && slime.gjDead != true)
            {
               eyes.gotoAndPlay("phew");
            }
         });
         body.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            var i:int = 0;
            if(slime.gjDead == true || gjNsFrenzyOver)
            {
               return;
            }
            slime.gjDead = true;
            if(eyes != null)
            {
               eyes.gotoAndPlay("hit");
            }
            slime.gotoAndPlay("die");
            gjNsFrenzyScore++;
            gjNsFrenzyPoints();
            for(i = 0; i < 8; i++)
            {
               if(gjNsChild(slime,"bubble" + i) != null && gjNsPath(slime,"bubble" + i + ".color") is MovieClip)
               {
                  MovieClip(gjNsPath(slime,"bubble" + i + ".color")).gotoAndStop(colour);
               }
            }
         });
      }

      // PetFrenzy.death: the place is free again, another slime comes in 2 to 3 seconds
      private static function gjNsFrenzyDeath(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         param1.stop();
         if(param1.parent != null)
         {
            param1.parent.removeChild(param1);
         }
         if(gjNsFrenzyFoes == null)
         {
            return;
         }
         for(_loc2_ = 0; _loc2_ < gjNsFrenzyFoes.length; _loc2_++)
         {
            if(gjNsFrenzyFoes[_loc2_] == param1)
            {
               gjNsFrenzyFoes[_loc2_] = null;
            }
         }
         setTimeout(gjNsFrenzyLifeOne,2000 + Math.random() * 1000);
      }

      // PetFrenzy.sortLayers: lower places in front, under the screen's own top parts
      private static function gjNsFrenzySortLayers() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         for(_loc2_ = gjNsFrenzyFoes.length - 1; _loc2_ >= 0; _loc2_--)
         {
            if(gjNsFrenzyFoes[_loc2_])
            {
               gjNsFrenzyMc.setChildIndex(gjNsFrenzyFoes[_loc2_],Math.max(0,gjNsFrenzyMc.numChildren - 3 - _loc1_));
               _loc1_++;
            }
         }
      }

      // PetFrenzy.addScore
      private static function gjNsFrenzyPoints() : void
      {
         gjNsSetText(gjNsPath(gjNsFrenzyMc,"t.t.t"),String(gjNsFrenzyScore));
         if(gjNsPath(gjNsFrenzyMc,"pointBar.bar") != null)
         {
            gjNsPath(gjNsFrenzyMc,"pointBar.bar").scaleX = Math.max(Math.min(gjNsFrenzyScore / 120,1),0);
         }
      }

      // PetFrenzy.isWin: the time is up, the score goes to the server
      private static function gjNsFrenzyEnd(param1:TimerEvent = null) : void
      {
         gjNsFrenzyOver = true;
         gjNsFrenzyStopTimers();
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjNsFrenzyKey,"mg_finish",String(gjNsFrenzyScore),Main.getHash(gjNsFrenzyKey + "mg_finish" + gjNsFrenzyScore),"ns"],gjNsFrenzyOnEnd);
      }

      // PetFrenzy.onWinResult: rank, score and rewards; claiming goes back to the event menu
      private static function gjNsFrenzyOnEnd(param1:Object) : void
      {
         var _loc2_:* = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         if(gjNsFrenzyMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1" || param1.client == null)
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            gjNsSeason(gjNsFrenzyKey);
            return;
         }
         if(param1.update_inventory != null)
         {
            param1.update_inventory.showPopup = false;   // the round's own popup shows them
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         _loc3_ = param1.client;
         _loc2_ = gjNsChild(gjNsFrenzyMc,"winPopupMC");
         _loc2_.visible = true;
         gjNsFrenzyMc.setChildIndex(_loc2_,gjNsFrenzyMc.numChildren - 1);
         MovieClip(gjNsChild(_loc2_,"rankMC")).gotoAndStop(String(_loc3_.rank).toLowerCase());
         gjNsSetText(gjNsChild(_loc2_,"scoreTxt"),String(_loc3_.score));
         for(_loc4_ = 0; _loc4_ < 5; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"iconMc" + _loc4_);
            if(_loc5_ == null)
            {
               continue;
            }
            gjNsSetText(gjNsChild(_loc5_,"amountTxt"),"");
            gjNsSetText(gjNsChild(_loc5_,"ownedTxt"),"");
            if(gjNsChild(_loc5_,"btn_preview") != null)
            {
               gjNsChild(_loc5_,"btn_preview").visible = false;
            }
            if(_loc4_ == 0 && int(_loc3_.coins) > 0 && gjNsFrenzyCoin != "")
            {
               _loc5_.visible = true;
               if(gjNsChild(_loc5_,"skillIcon") != null)
               {
                  gjNsChild(_loc5_,"skillIcon").visible = false;
               }
               gjNsSeasonImgIn(gjNsChild(_loc5_,"rewardIcon"),gjNsFrenzyCoin);
               gjNsSetText(gjNsChild(_loc5_,"amountTxt"),"x" + int(_loc3_.coins));
            }
            else if(_loc4_ == 1 && _loc3_.rewards is Array && _loc3_.rewards.length > 0)
            {
               _loc5_.visible = true;
               gjNsItemIcon(_loc5_,_loc3_.rewards[0]);
               gjNsSetText(gjNsChild(_loc5_,"amountTxt"),"x" + int(_loc3_.rewards[0].n));
            }
            else
            {
               _loc5_.visible = false;
            }
         }
         gjNsButton(gjNsChild(_loc2_,"btn_claim"),gjNsFrenzyBack);
         // an event without a season gacha (the World Master Games) pays Event Points instead of coins
         if(int(_loc3_.points) > 0)
         {
            gjNsInfo("You earned " + int(_loc3_.points) + " Event Points!");
         }
      }

      private static function gjNsFrenzyBack(param1:MouseEvent) : void
      {
         gjNsSeason(gjNsFrenzyKey);
      }

      private static function gjNsFrenzyStopTimers() : void
      {
         if(gjNsFrenzyTimer != null)
         {
            gjNsFrenzyTimer.stop();
            gjNsFrenzyTimer = null;
         }
         if(gjNsFrenzyLife != null)
         {
            gjNsFrenzyLife.stop();
            gjNsFrenzyLife = null;
         }
      }

      private static function gjNsSeasonCloseB(param1:MouseEvent) : void
      {
         var _loc2_:* = param1.currentTarget.parent;
         if(_loc2_ != null && _loc2_.name == "content")
         {
            // the boss detail closes back to the boss cards
            _loc2_.visible = false;
            gjNsSeasonSel = -1;
            return;
         }
         if(_loc2_ != null)
         {
            _loc2_.visible = false;
         }
         if(gjNsChild(gjNsSeasonMc,"menuMC") != null)
         {
            gjNsChild(gjNsSeasonMc,"menuMC").visible = true;
            gjNsSeasonSel = -1;
         }
      }

      // ChristmasMenu.openBossUI: a card per boss (Confronting Death: its one boss at once)
      private static function gjNsSeasonBattleB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"bossDetailMc");
         var _loc3_:Array = gjNsSeasonData.bosses;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         gjNsSeasonShowB("bossDetailMc",true);
         gjNsSeasonSkinBattle(_loc2_);
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         gjNsButton(gjNsChild(_loc2_,"btn_milestone"),gjNsSeasonMilestonesB);
         if(gjNsChild(_loc2_,"enemy_0") == null)
         {
            // one boss in waves: the next wave each battle
            gjNsSeasonDetailB(int(gjNsSeasonData.battles) % _loc3_.length);
            return;
         }
         var cards:int = 0;
         while(gjNsChild(_loc2_,"enemy_" + cards) != null)
         {
            cards++;
         }
         // more bosses than cards: the last card is always the last boss, the other cards show the
         // other bosses in turn, the next ones every day (so every boss can be fought)
         var shift:int = _loc3_.length > cards ? int(Math.floor(new Date().time / 86400000)) * (cards - 1) : 0;
         for(_loc4_ = 0; _loc4_ < cards; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"enemy_" + _loc4_);
            var bi:int = _loc3_.length <= cards ? _loc4_ : (_loc4_ == cards - 1 ? _loc3_.length - 1 : (shift + _loc4_) % (_loc3_.length - 1));
            _loc5_.visible = bi < _loc3_.length;
            if(!_loc5_.visible)
            {
               continue;
            }
            if(gjNsChild(_loc5_,"enemyMC") is MovieClip)
            {
               MovieClip(gjNsChild(_loc5_,"enemyMC")).gotoAndStop(bi + 1);
               gjNsSeasonBossArt(gjNsChild(_loc5_,"enemyMC"),_loc3_[bi]);
            }
            gjNsSetText(gjNsChild(_loc5_,"txt_name"),String(_loc3_[bi].name) + (_loc3_[bi].locked == true ? " (locked)" : ""));
            gjNsSeasonPick[gjNsAny(_loc5_,["btn_detail","btn_openDetail"])] = bi;
            gjNsButton(gjNsAny(_loc5_,["btn_detail","btn_openDetail"]),gjNsSeasonCardB);
         }
         if(gjNsSeasonSel >= 0)
         {
            gjNsSeasonDetailB(gjNsSeasonSel);
         }
         else if(gjNsChild(_loc2_,"content") != null)
         {
            gjNsChild(_loc2_,"content").visible = false;
         }
      }

      private static function gjNsSeasonCardB(param1:MouseEvent) : void
      {
         gjNsSeasonDetailB(int(gjNsSeasonPick[param1.currentTarget]));
      }

      // the borrowed menu's battle menu dressed for the event: its festival picture and rice
      // plants hidden (all its unnamed layers but the wooden frame, the second), the event's scene
      // behind
      private static function gjNsSeasonSkinBattle(param1:*) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:MovieClip = null;
         var _loc5_:Point = null;
         var _loc6_:Point = null;
         if(String(gjNsSeasonData.skin) == "" || !(param1 is DisplayObjectContainer) || param1.getChildByName("gjSkin") != null)
         {
            return;
         }
         for(_loc2_ = 0; _loc2_ < param1.numChildren; _loc2_++)
         {
            _loc3_ = param1.getChildAt(_loc2_);
            if(_loc2_ != 1 && _loc3_.name.indexOf("instance") == 0)
            {
               _loc3_.visible = false;
            }
         }
         _loc4_ = new MovieClip();
         _loc4_.name = "gjSkin";
         param1.addChildAt(_loc4_,0);
         _loc5_ = param1.globalToLocal(gjNsSeasonMc.localToGlobal(new Point(0,0)));
         _loc6_ = param1.globalToLocal(gjNsSeasonMc.localToGlobal(new Point(1920,1080)));
         gjNsLoadCover(_loc4_,String(gjNsSeasonData.scene),new Rectangle(_loc5_.x,_loc5_.y,_loc6_.x - _loc5_.x,_loc6_.y - _loc5_.y));
      }

      // the borrowed menu's rice stalks (energy, its big icon, the battle's requirement) drawn with
      // the event's own Ninja Sage material (data "energy_icon")
      private static function gjNsSeasonEnergyArt(param1:*) : void
      {
         var _loc2_:* = gjNsChild(param1,"energyMC");
         var _loc3_:int = 0;
         var _loc4_:DisplayObjectContainer = null;
         if(gjNsSeasonData.energy_icon == null || String(gjNsSeasonData.energy_icon) == "" || !(param1 is DisplayObjectContainer))
         {
            return;
         }
         if(_loc2_ is DisplayObjectContainer)
         {
            for(_loc3_ = 0; _loc3_ < _loc2_.numChildren; _loc3_++)
            {
               if(_loc2_.getChildAt(_loc3_).name.indexOf("heart_") == 0 || _loc3_ == 1 && _loc2_.getChildAt(_loc3_).name.indexOf("instance") == 0)
               {
                  gjNsSeasonEnergyIcon(_loc2_.getChildAt(_loc3_) as MovieClip);
               }
            }
         }
         // the requirement: two texts and the icon
         for(_loc3_ = 0; _loc3_ < param1.numChildren; _loc3_++)
         {
            _loc4_ = param1.getChildAt(_loc3_) as DisplayObjectContainer;
            if(_loc4_ != null && _loc4_.name.indexOf("instance") == 0 && _loc4_.numChildren == 3 && !(_loc4_.getChildAt(0) is MovieClip) && _loc4_.getChildAt(2) is MovieClip)
            {
               gjNsSeasonEnergyIcon(_loc4_.getChildAt(2) as MovieClip);
            }
         }
      }

      private static function gjNsSeasonEnergyIcon(param1:MovieClip) : void
      {
         var _loc2_:Rectangle = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         if(param1 == null || param1.getChildByName("gjEnergy") != null)
         {
            return;
         }
         _loc2_ = param1.getBounds(param1);
         for(_loc4_ = 0; _loc4_ < param1.numChildren; _loc4_++)
         {
            param1.getChildAt(_loc4_).visible = false;
         }
         _loc3_ = new MovieClip();
         _loc3_.name = "gjEnergy";
         param1.addChild(_loc3_);
         gjNsLoadFit(_loc3_,String(gjNsSeasonData.energy_icon),_loc2_);
      }

      // ChristmasMenu.openBossDetail
      private static function gjNsSeasonDetailB(param1:int) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"bossDetailMc") != null ? gjNsChild(gjNsSeasonMc,"bossDetailMc") : gjNsSeasonMc;
         var _loc3_:* = gjNsChild(_loc2_,"content") != null ? gjNsChild(_loc2_,"content") : _loc2_;
         var _loc4_:Object = gjNsSeasonData.bosses[param1];
         var _loc5_:int = 0;
         var _loc6_:* = null;
         gjNsSeasonSel = param1;
         _loc3_.visible = true;
         gjNsSeasonEnergyArt(_loc3_);
         if(gjNsChild(_loc3_,"enemyMC") is MovieClip)
         {
            MovieClip(gjNsChild(_loc3_,"enemyMC")).gotoAndStop(param1 + 1);
            gjNsSeasonBossArt(gjNsChild(_loc3_,"enemyMC"),_loc4_);
         }
         if(_loc3_ != _loc2_)
         {
            gjNsButton(gjNsChild(_loc3_,"btn_close"),gjNsSeasonCloseB);
         }
         gjNsButton(gjNsAny(_loc3_,["btn_start","btn_battle"]),gjNsSeasonFightB);
         gjNsButton(gjNsAny(_loc3_,["heartBtn","energyMC.heartBtn"]),gjNsSeasonRefill);
         gjNsButton(gjNsChild(_loc3_,"getMoreBtn"),gjNsPayClick);
         gjNsSetText(gjNsChild(_loc3_,"tokenTxt"),String(gjNsSeasonData.tokens));
         gjNsSetText(gjNsAny(_loc3_,["goldMc.txt","rewardMC.goldMc.txt"]),String(_loc4_.gold));
         gjNsSetText(gjNsAny(_loc3_,["xpMc.txt","rewardMC.xpMc.txt"]),String(_loc4_.xp));
         gjNsSetText(gjNsChild(_loc3_,"txt_level"),"Lv. " + _loc4_.level[1]);
         gjNsSetText(gjNsChild(_loc3_,"txt_name"),String(_loc4_.name));
         gjNsSetText(gjNsChild(_loc3_,"txt_description"),(String(_loc4_.desc) != "" && String(_loc4_.desc) != "None." ? _loc4_.desc + "\n\n" : "") + (_loc4_.line != null ? String(_loc4_.line) + " " + _loc4_.kills + " won." : "+" + _loc4_.points + " Event Points a win · " + _loc4_.kills + " won") + (_loc4_.locked == true ? "\nDefeat the other bosses " + gjNsSeasonData.final_unlock + " times to face this one." : ""));
         for(_loc5_ = 0; _loc5_ < 10; _loc5_++)
         {
            _loc6_ = gjNsAny(_loc3_,["heart_" + _loc5_,"energyMC.heart_" + _loc5_]);
            if(_loc6_ != null)
            {
               _loc6_.visible = int(gjNsSeasonData.energy) > _loc5_;
            }
         }
         // the chance drop: the season gacha's coin; then what every win drops (Ninja Sage's boss
         // rewards: the Anniversary's Lucky Gods drop their treasures)
         var drops:Array = _loc4_.drops is Array ? _loc4_.drops as Array : [];
         var coinSlot:int = String(gjNsSeasonData.coin) != "" ? 1 : 0;
         for(_loc5_ = 0; _loc5_ < 5; _loc5_++)
         {
            _loc6_ = gjNsAny(_loc3_,["iconMc_" + _loc5_,"rewardMC.iconMc_" + _loc5_]);
            if(_loc6_ == null)
            {
               continue;
            }
            _loc6_.visible = _loc5_ < coinSlot + drops.length;
            if(gjNsChild(_loc6_,"btn_preview") != null)
            {
               gjNsChild(_loc6_,"btn_preview").visible = false;
            }
            gjNsSetText(gjNsChild(_loc6_,"amountTxt"),"");
            gjNsSetText(gjNsChild(_loc6_,"ownedTxt"),"");
            if(_loc6_.visible && _loc5_ < coinSlot)
            {
               if(gjNsChild(_loc6_,"skillIcon") != null)
               {
                  gjNsChild(_loc6_,"skillIcon").visible = false;
               }
               gjNsSeasonImgIn(gjNsChild(_loc6_,"rewardIcon"),String(gjNsSeasonData.coin));
            }
            else if(_loc6_.visible)
            {
               gjNsItemIcon(_loc6_,drops[_loc5_ - coinSlot]);
            }
         }
      }

      // a picture in an icon clip's iconHolder, fitted to the clip
      private static function gjNsSeasonImgIn(param1:*, param2:String) : void
      {
         var _loc3_:DisplayObjectContainer = gjNsChild(param1,"iconHolder") as DisplayObjectContainer;
         var _loc4_:MovieClip = null;
         var _loc5_:Rectangle = null;
         if(_loc3_ == null)
         {
            return;
         }
         _loc4_ = _loc3_.getChildByName("gjItem") as MovieClip;
         if(_loc4_ != null)
         {
            _loc3_.removeChild(_loc4_);
         }
         _loc5_ = DisplayObject(param1).getBounds(_loc3_);
         _loc5_.inflate(-_loc5_.width * 0.12,-_loc5_.height * 0.12);
         _loc4_ = new MovieClip();
         _loc4_.name = "gjItem";
         _loc3_.addChild(_loc4_);
         gjNsLoadFit(_loc4_,param2,_loc5_);
      }

      private static function gjNsSeasonFightB(param1:MouseEvent) : void
      {
         gjNsSeasonPage = gjNsSeasonSel + 1;
         gjNsSeasonFight(param1);
      }

      // ChristmasMenu.openMilestone: reward_0..7 (txt_requiredBattle, iconMc, btn_claim, lock)
      private static function gjNsSeasonMilestonesB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"milestoneMC");
         var _loc3_:Array = gjNsSeasonData.milestones;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:* = null;
         var _loc7_:* = null;
         if(_loc2_ == null)
         {
            // PhantomKyunokiMenu: the milestones are on the screen itself
            _loc2_ = gjNsSeasonMc;
         }
         else
         {
            gjNsChild(gjNsSeasonMc,"bossDetailMc").visible = false;
            gjNsSeasonShowB("milestoneMC",true);
         }
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         gjNsSetText(gjNsChild(_loc2_,"txt_title"),"Milestone");
         gjNsSetText(gjNsChild(_loc2_,"txt_draws"),"Battles: " + int(gjNsSeasonData.battles));
         for(_loc4_ = 0; gjNsChild(_loc2_,"reward_" + _loc4_) != null; _loc4_++)
         {
            _loc6_ = gjNsChild(_loc2_,"reward_" + _loc4_);
            _loc5_ = _loc4_ < _loc3_.length ? _loc3_[_loc4_] : null;
            _loc6_.visible = _loc5_ != null;
            if(_loc5_ == null)
            {
               continue;
            }
            gjNsSetText(gjNsChild(_loc6_,"txt_requiredBattle"),_loc5_.req + (gjNsSeasonC ? "" : " Battles"));
            gjNsGachaPrize(gjNsChild(_loc6_,"iconMc"),_loc5_);
            if(gjNsPath(_loc6_,"iconMc.btn_preview") != null)
            {
               gjNsPath(_loc6_,"iconMc.btn_preview").visible = false;
            }
            if(_loc5_.claimed == true)
            {
               gjNsSetText(gjNsPath(_loc6_,"iconMc.ownedTxt"),"Claimed");
               if(gjNsPath(_loc6_,"iconMc.ownedTxt") != null)
               {
                  gjNsPath(_loc6_,"iconMc.ownedTxt").visible = true;
               }
            }
            _loc7_ = gjNsChild(_loc6_,"btn_claim");
            _loc7_.visible = _loc5_.claimed != true && int(gjNsSeasonData.battles) >= int(_loc5_.req);
            gjNsSeasonPick[_loc7_] = String(_loc5_.req);
            gjNsButton(_loc7_,_loc7_.visible ? gjNsSeasonClaim : null);
            if(gjNsChild(_loc6_,"lock") != null)
            {
               gjNsChild(_loc6_,"lock").visible = int(gjNsSeasonData.battles) < int(_loc5_.req);
            }
         }
      }

      // ChristmasMenu.openRewardList: item_0..4 (hair, set, back, weapon, skill), bought with Event Points
      private static function gjNsSeasonPreviewB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"rewardListMC");
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:* = null;
         var _loc7_:Object = null;
         gjNsSeasonShowB("rewardListMC",true);
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         if(gjNsChild(_loc2_,"btn_mm") != null)
         {
            gjNsChild(_loc2_,"btn_mm").visible = false;
         }
         for(_loc3_ = 0; _loc3_ < 5; _loc3_++)
         {
            _loc5_ = gjNsSeasonData.preview[GJ_NS_PREVIEW[_loc3_]] as Array;
            for(_loc4_ = 0; _loc4_ < 4; _loc4_++)
            {
               _loc6_ = gjNsPath(_loc2_,"item_" + _loc3_ + ".iconMC_" + _loc4_);
               if(_loc6_ == null)
               {
                  continue;
               }
               _loc7_ = _loc5_ != null && _loc4_ < _loc5_.length ? _loc5_[_loc4_] : null;
               _loc6_.visible = _loc7_ != null;
               if(_loc7_ == null)
               {
                  continue;
               }
               if(gjNsChild(_loc6_,"btn_preview") != null)
               {
                  gjNsChild(_loc6_,"btn_preview").visible = false;
               }
               gjNsItemIcon(_loc6_,_loc7_.items[0]);
               gjNsSetText(gjNsChild(_loc6_,"amountTxt"),"");
               gjNsChild(_loc6_,"ownedTxt").visible = true;
               gjNsChild(_loc6_,"ownedTxt").text = _loc7_.owned == true ? "Owned" : _loc7_.price + " pts";
               gjNsSeasonPick[_loc6_] = _loc7_.owned == true ? null : {
                  "arg":GJ_NS_PREVIEW[_loc3_] + "." + _loc4_,
                  "price":_loc7_.price
               };
               gjNsButton(_loc6_,_loc7_.owned == true ? null : gjNsSeasonBuyAsk);
            }
         }
      }

      // ConfrontingDeathMenu.openTraining: skill_0..1 (iconMC, txt_name, price_0 / price_1, btn_buy_0 / btn_buy_1)
      private static function gjNsSeasonTrainingB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"trainingMC");
         var _loc3_:Array = gjNsSeasonData.training;
         var _loc4_:int = 0;
         var _loc5_:* = null;
         var _loc6_:Object = null;
         if(_loc2_ == null)
         {
            gjNsSeasonTraining(param1);
            return;
         }
         gjNsSeasonShowB("trainingMC",true);
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         if(gjNsSeasonJutsuBox() != null)
         {
            gjNsJutsuPreviewStop();
            gjNsSeasonJutsuBox().visible = false;
         }
         for(_loc4_ = 0; gjNsChild(_loc2_,"skill_" + _loc4_) != null; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"skill_" + _loc4_);
            _loc6_ = _loc4_ < _loc3_.length ? _loc3_[_loc4_] : null;
            _loc5_.visible = _loc6_ != null;
            if(_loc6_ == null)
            {
               continue;
            }
            gjNsItemIcon(gjNsChild(_loc5_,"iconMC"),_loc6_.items[0]);
            gjNsSetText(gjNsPath(_loc5_,"iconMC.amountTxt"),"");
            gjNsSetText(gjNsPath(_loc5_,"iconMC.ownedTxt"),_loc6_.owned == true ? "Owned" : "");
            gjNsFitText(gjNsChild(_loc5_,"txt_name"),String(_loc6_.name));
            gjNsSetText(gjNsChild(_loc5_,"price_0"),String(_loc6_.prices[0]));
            gjNsSetText(gjNsChild(_loc5_,"price_1"),String(_loc6_.prices[1]));
            for each(var b:String in ["btn_buy_0","btn_buy_1"])
            {
               // the price that is the player's (Ninja Emblem or not)
               if(gjNsChild(_loc5_,b) != null)
               {
                  gjNsChild(_loc5_,b).visible = _loc6_.owned != true && (b == "btn_buy_1") == (gjNsSeasonData.emblem == true);
                  gjNsSeasonPick[gjNsChild(_loc5_,b)] = _loc4_;
                  gjNsButton(gjNsChild(_loc5_,b),gjNsSeasonLearnAsk);
               }
            }
            for each(var t:String in ["txt_bought_0","txt_bought_1"])
            {
               if(gjNsChild(_loc5_,t) != null)
               {
                  gjNsChild(_loc5_,t).visible = _loc6_.owned == true;
               }
            }
            if(gjNsChild(_loc5_,"btn_emblem") != null)
            {
               gjNsChild(_loc5_,"btn_emblem").visible = _loc6_.owned != true && gjNsSeasonData.emblem != true;
               gjNsButton(gjNsChild(_loc5_,"btn_emblem"),gjNsPayClick);
            }
            if(gjNsChild(_loc5_,"btn_preview") != null)
            {
               // ConfrontingDeathMenu.openPreview: only where the menu has its Skill Preview popup
               gjNsChild(_loc5_,"btn_preview").visible = gjNsSeasonJutsuBox() != null;
               gjNsSeasonPick[gjNsChild(_loc5_,"btn_preview")] = _loc4_;
               gjNsButton(gjNsChild(_loc5_,"btn_preview"),gjNsSeasonJutsuPreview);
            }
            else if(gjNsPath(_loc5_,"iconMC.btn_preview") != null)
            {
               gjNsPath(_loc5_,"iconMC.btn_preview").visible = gjNsSeasonJutsuBox() != null;
               gjNsSeasonPick[gjNsPath(_loc5_,"iconMC.btn_preview")] = _loc4_;
               gjNsButton(gjNsPath(_loc5_,"iconMC.btn_preview"),gjNsSeasonJutsuPreview);
            }
         }
      }

      // ConfrontingDeathMenu.openPreview / loadSkillAndPreview: the jutsu played in the popup
      private static function gjNsSeasonJutsuPreview(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsSeasonJutsuBox();
         var _loc3_:Object = gjNsSeasonData.training[int(gjNsSeasonPick[param1.currentTarget])];
         _loc2_.visible = true;
         if(_loc2_.parent == gjNsSeasonMc)
         {
            gjNsChild(gjNsSeasonMc,"trainingMC").visible = false;
         }
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonJutsuPreviewClose);
         gjNsButton(gjNsChild(_loc2_,"btn_replay"),gjNsJutsuReplay);
         gjNsJutsuPreview(gjNsChild(_loc2_,"skillMc") as DisplayObjectContainer,String(_loc3_.items[0].code),gjNsJutsuPreviewBox(_loc2_));
      }

      // the popup's dark box (its smallest big unnamed part), where the jutsu is cut to
      private static function gjNsJutsuPreviewBox(param1:*) : Rectangle
      {
         var _loc2_:Rectangle = new Rectangle();
         var _loc3_:Rectangle = null;
         var _loc4_:Rectangle = null;
         var _loc5_:int = 0;
         var _loc6_:Array = [];
         for(_loc5_ = 0; _loc5_ < param1.numChildren; _loc5_++)
         {
            if(!gjNsDimmer(param1.getChildAt(_loc5_)))
            {
               _loc6_.push(param1.getChildAt(_loc5_));
               _loc2_ = _loc2_.union(param1.getChildAt(_loc5_).getBounds(param1));
            }
         }
         for each(var c:DisplayObject in _loc6_)
         {
            _loc5_ = param1.getChildIndex(c);
            if(param1.getChildAt(_loc5_).name.indexOf("instance") != 0)
            {
               continue;
            }
            _loc4_ = param1.getChildAt(_loc5_).getBounds(param1);
            if(_loc4_.width * _loc4_.height > _loc2_.width * _loc2_.height * 0.2 && (_loc3_ == null || _loc4_.width * _loc4_.height < _loc3_.width * _loc3_.height))
            {
               _loc3_ = _loc4_;
            }
         }
         _loc4_ = gjNsFrameInside(param1,_loc6_,_loc2_);
         if(_loc4_ != null)
         {
            _loc3_ = _loc4_;
         }
         return _loc3_ == null ? null : gjNsRectIn(_loc3_,param1,gjNsChild(param1,"skillMc"));
      }

      // the inside of a frame drawn as thin bars (top, bottom, left, right), or null
      private static function gjNsFrameInside(param1:*, param2:Array, param3:Rectangle) : Rectangle
      {
         var _loc4_:Rectangle = param3.clone();
         var _loc5_:Rectangle = null;
         var _loc6_:int = 0;
         for each(var c:DisplayObject in param2)
         {
            if(c.name.indexOf("instance") != 0)
            {
               continue;
            }
            _loc5_ = c.getBounds(param1);
            if(_loc5_.width > _loc5_.height * 5 && _loc5_.width > param3.width * 0.6)
            {
               if(_loc5_.y + _loc5_.height / 2 < param3.y + param3.height / 2)
               {
                  _loc4_.top = Math.max(_loc4_.top,_loc5_.bottom);
               }
               else
               {
                  _loc4_.bottom = Math.min(_loc4_.bottom,_loc5_.top);
               }
               _loc6_++;
            }
            else if(_loc5_.height > _loc5_.width * 5 && _loc5_.height > param3.height * 0.6)
            {
               if(_loc5_.x + _loc5_.width / 2 < param3.x + param3.width / 2)
               {
                  _loc4_.left = Math.max(_loc4_.left,_loc5_.right);
               }
               else
               {
                  _loc4_.right = Math.min(_loc4_.right,_loc5_.left);
               }
               _loc6_++;
            }
         }
         return _loc6_ >= 4 && _loc4_.width > 0 && _loc4_.height > 0 ? _loc4_ : null;
      }

      // a part as big as the whole 1920 x 1080 screen: a popup's dimmer behind it (Ninja Sage
      // draws some popups' inside on it)
      private static function gjNsDimmer(param1:DisplayObject) : Boolean
      {
         var _loc2_:Rectangle = param1.getBounds(gjNsSeasonMc != null ? gjNsSeasonMc : param1.parent);
         return _loc2_.width >= 1900 && _loc2_.height >= 1060;
      }

      // a text set at a smaller size where it does not fit its field (a long jutsu name)
      private static function gjNsFitText(param1:*, param2:String) : void
      {
         var _loc3_:TextFormat = null;
         var _loc4_:Number = NaN;
         if(!(param1 is TextField))
         {
            gjNsSetText(param1,param2);
            return;
         }
         param1.text = param2;
         _loc3_ = TextField(param1).getTextFormat();
         _loc4_ = Number(_loc3_.size);
         while(_loc4_ > 10 && (TextField(param1).textWidth > TextField(param1).width - 6 || TextField(param1).textHeight > TextField(param1).height - 4))
         {
            _loc4_--;
            _loc3_.size = _loc4_;
            TextField(param1).setTextFormat(_loc3_);
         }
      }

      // a rectangle of one clip's space in another's
      private static function gjNsRectIn(param1:Rectangle, param2:DisplayObject, param3:DisplayObject) : Rectangle
      {
         var _loc4_:Point = param3.globalToLocal(param2.localToGlobal(param1.topLeft));
         var _loc5_:Point = param3.globalToLocal(param2.localToGlobal(param1.bottomRight));
         return new Rectangle(Math.min(_loc4_.x,_loc5_.x),Math.min(_loc4_.y,_loc5_.y),Math.abs(_loc5_.x - _loc4_.x),Math.abs(_loc5_.y - _loc4_.y));
      }

      private static function gjNsSeasonJutsuPreviewClose(param1:MouseEvent) : void
      {
         gjNsJutsuPreviewStop();
         gjNsSeasonJutsuBox().visible = false;
         if(gjNsSeasonJutsuBox().parent == gjNsSeasonMc)
         {
            gjNsChild(gjNsSeasonMc,"trainingMC").visible = true;
         }
      }

      // the Skill Preview popup: in the training popup, or on the screen (PhantomKyunokiMenu)
      private static function gjNsSeasonJutsuBox() : *
      {
         return gjNsAny(gjNsSeasonMc,["trainingMC.previewMC","previewMC"]);
      }

      // ---- a jutsu's preview, the 3.3 Jutsu panel's way (MapMenu.previewSkill / onSkillPreview):
      // the jutsu's file (Skill library), the player's look on it (cloneCustomization), played from
      // frame 2; inside a box of Ninja Sage art, cut to it ----
      private static var gjNsJutsuMc:MovieClip = null;

      private static var gjNsJutsuBox:DisplayObjectContainer = null;

      private static var gjNsJutsuId:String = null;

      private static var gjNsJutsuCut:Rectangle = null;

      // param3: the box in param1's space the jutsu is cut to (null: param1's own bounds)
      private static function gjNsJutsuPreview(param1:DisplayObjectContainer, param2:String, param3:Rectangle = null) : void
      {
         var _loc3_:Object = Central.main.SKILL_DATA[param2];
         gjNsJutsuPreviewStop();
         gjNsJutsuBox = param1;
         gjNsJutsuId = param2;
         gjNsJutsuCut = param3;
         if(param1 == null || _loc3_ == null)
         {
            gjNsInfo("This jutsu has no preview.");
            return;
         }
         if(Skill.hasSkill(param2))
         {
            gjNsJutsuPlay();
         }
         else
         {
            Main.dynamicLoad("swf/skills/" + _loc3_.swfName + ".swf",gjNsJutsuLoaded);
         }
      }

      private static function gjNsJutsuLoaded(param1:MovieClip) : void
      {
         if(param1 != null && gjNsJutsuId != null && !Skill.hasSkill(gjNsJutsuId))
         {
            Skill.setSkill(gjNsJutsuId,param1);
         }
         gjNsJutsuPlay();
      }

      private static function gjNsJutsuPlay() : void
      {
         var _loc1_:Rectangle = null;
         var _loc2_:Shape = null;
         var _loc3_:Number = NaN;
         if(gjNsJutsuBox == null || gjNsJutsuId == null || !Skill.hasSkill(gjNsJutsuId))
         {
            return;
         }
         try
         {
            _loc1_ = DisplayObject(gjNsJutsuBox).getBounds(gjNsJutsuBox);
            gjNsJutsuMc = Skill.getSkill(gjNsJutsuId);
            Main.getMainChar().cloneCustomization(gjNsJutsuMc);
            if(_loc1_.width < 2 || _loc1_.height < 2)
            {
               // an empty holder placed by the art (Ninja Sage's skillMc): PreviewManager.init
               gjNsJutsuMc.scaleX = -0.7;
               gjNsJutsuMc.scaleY = 0.7;
               _loc1_ = gjNsJutsuCut;
            }
            else
            {
               // the ninja at the left third, its feet low in the box, the target to its right
               _loc3_ = _loc1_.height / 420;
               gjNsJutsuMc.scaleX = gjNsJutsuMc.scaleY = _loc3_;
               gjNsJutsuMc.x = _loc1_.x + _loc1_.width * 0.28;
               gjNsJutsuMc.y = _loc1_.y + _loc1_.height * 0.8;
               if(gjNsJutsuCut != null)
               {
                  _loc1_ = gjNsJutsuCut;
               }
            }
            gjNsJutsuBox.addChild(gjNsJutsuMc);
            gjNsJutsuMc.mouseEnabled = false;
            gjNsJutsuMc.mouseChildren = false;
            if(gjNsJutsuBox is Sprite)
            {
               Sprite(gjNsJutsuBox).mouseEnabled = false;
               Sprite(gjNsJutsuBox).mouseChildren = false;
            }
            gjNsJutsuMc.gotoAndPlay(2);
            if(_loc1_ == null)
            {
               return;
            }
            _loc2_ = new Shape();
            _loc2_.name = "gjJutsuCut";
            _loc2_.graphics.beginFill(0);
            _loc2_.graphics.drawRect(_loc1_.x,_loc1_.y,_loc1_.width,_loc1_.height);
            _loc2_.graphics.endFill();
            gjNsJutsuBox.addChild(_loc2_);
            gjNsJutsuMc.mask = _loc2_;
         }
         catch(e:Error)
         {
            gjNsJutsuPreviewStop();
            gjNsInfo("This jutsu has no preview.");
         }
      }

      private static function gjNsJutsuReplay(param1:MouseEvent = null) : void
      {
         if(gjNsJutsuMc != null)
         {
            gjNsJutsuMc.gotoAndPlay(2);
         }
      }

      private static function gjNsJutsuPreviewStop() : void
      {
         var _loc1_:DisplayObject = null;
         if(gjNsJutsuMc != null)
         {
            gjNsJutsuMc.stop();
            if(gjNsJutsuMc.parent != null)
            {
               gjNsJutsuMc.parent.removeChild(gjNsJutsuMc);
            }
         }
         if(gjNsJutsuBox != null)
         {
            _loc1_ = gjNsJutsuBox.getChildByName("gjJutsuCut");
            if(_loc1_ != null)
            {
               gjNsJutsuBox.removeChild(_loc1_);
            }
         }
         gjNsJutsuMc = null;
         gjNsJutsuBox = null;
      }

      private static function gjNsSeasonLearnAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsSeasonData.training[int(gjNsSeasonPick[param1.currentTarget])];
         gjNsSeasonAsk = {"arg":String(gjNsSeasonPick[param1.currentTarget])};
         Main.showConfirmation("Confirm buying " + _loc2_.name + " for " + _loc2_.price + " tokens?",gjNsSeasonLearnGo,gjDealsNothing);
      }

      private static function gjNsSeasonLearnGo(... rest) : void
      {
         gjNsSeasonAct("learn",String(gjNsSeasonAsk.arg));
      }

      // FeastOfGratitudeMenu.openTraining (its package): iconMC_0..4, priceMC.freeMC / emblemMC
      private static function gjNsSeasonPackageB(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsSeasonMc,"packageMC");
         var _loc3_:Object = gjNsSeasonData["package"];
         var _loc4_:int = 0;
         var _loc5_:* = null;
         if(_loc3_ == null && gjNsSeasonData.training is Array && gjNsSeasonData.training.length > 0)
         {
            gjNsMarketForEvent(gjNsSeasonKey,gjNsSeasonData);
            return;
         }
         if(_loc2_ == null || _loc3_ == null)
         {
            gjNsInfo("This event has no package.");
            return;
         }
         gjNsSeasonShowB("packageMC",true);
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsSeasonCloseB);
         gjNsButton(gjNsChild(_loc2_,"getMoreBtn"),gjNsPayClick);
         gjNsSetText(gjNsChild(_loc2_,"tokenTxt"),String(gjNsSeasonData.tokens));
         for(_loc4_ = 0; gjNsChild(_loc2_,"iconMC_" + _loc4_) != null; _loc4_++)
         {
            _loc5_ = gjNsChild(_loc2_,"iconMC_" + _loc4_);
            _loc5_.visible = _loc4_ < _loc3_.items.length;
            if(_loc5_.visible)
            {
               gjNsItemIcon(_loc5_,_loc3_.items[_loc4_]);
               gjNsSetText(gjNsChild(_loc5_,"amountTxt"),"");
               gjNsSetText(gjNsChild(_loc5_,"ownedTxt"),_loc3_.bought == true ? "Owned" : "");
               if(gjNsChild(_loc5_,"btn_preview") != null)
               {
                  gjNsChild(_loc5_,"btn_preview").visible = false;
               }
            }
         }
         gjNsSetText(gjNsPath(_loc2_,"priceMC.freeMC.txt_price"),String(_loc3_.prices[0]));
         gjNsSetText(gjNsPath(_loc2_,"priceMC.emblemMC.txt_price"),String(_loc3_.prices[1]));
         gjNsPath(_loc2_,"priceMC.freeMC.btn_buy").visible = _loc3_.bought != true && gjNsSeasonData.emblem != true;
         gjNsPath(_loc2_,"priceMC.emblemMC.btn_buy").visible = _loc3_.bought != true && gjNsSeasonData.emblem == true;
         gjNsPath(_loc2_,"priceMC.emblemMC.btn_emblem").visible = _loc3_.bought != true && gjNsSeasonData.emblem != true;
         gjNsButton(gjNsPath(_loc2_,"priceMC.freeMC.btn_buy"),gjNsSeasonPackageAsk);
         gjNsButton(gjNsPath(_loc2_,"priceMC.emblemMC.btn_buy"),gjNsSeasonPackageAsk);
         gjNsButton(gjNsPath(_loc2_,"priceMC.emblemMC.btn_emblem"),gjNsPayClick);
      }

      private static function gjNsSeasonPackageAsk(param1:MouseEvent) : void
      {
         var _loc2_:Object = gjNsSeasonData["package"];
         Main.showConfirmation("Confirm buying " + _loc2_.name + " for " + _loc2_.prices[gjNsSeasonData.emblem == true ? 1 : 0] + " tokens?",gjNsSeasonPackageGo,gjDealsNothing);
      }

      private static function gjNsSeasonPackageGo(... rest) : void
      {
         gjNsSeasonAct("package","");
      }

      private static function gjNsSeasonGacha(param1:MouseEvent) : void
      {
         var _loc2_:String = gjNsSeasonData != null ? String(gjNsSeasonData.gacha) : "";
         if(_loc2_ == "")
         {
            gjNsInfo("The season gacha is not open right now.");
            return;
         }
         gjNsScreenClose();
         gjNsGacha(_loc2_);
      }

      // ---- Giveaway Center (id.ninjasage.features.GiveawayCenter; the "giveaway" window of
      // App\Game\Ui, tab "ns": giveaways [{id, slot, title, desc, prizes, participants, joined,
      // timestamp, requirements | winners}], history) ----
      private static var gjNsGiveMc:MovieClip = null;

      private static var gjNsGiveData:Object = null;

      private static var gjNsGiveSel:int = 0;

      // pages of the tabs, the winners and the history
      private static var gjNsGivePages:Array = [1,1,1];

      private static var gjNsGiveLeft:Number = 0;

      private static var gjNsGiveTimer:Timer = null;

      public static function gjNsGiveaway() : void
      {
         gjNsGiveData = null;
         gjNsScreenOpen("GiveawayCenter",gjNsGiveReady);
      }

      private static function gjNsGiveReady(param1:MovieClip) : void
      {
         gjNsGiveMc = param1;
         gjNsChild(param1,"historyMC").visible = false;
         gjNsChild(param1,"winnerMC").visible = false;
         MovieClip(gjNsChild(param1,"rewardMC")).gotoAndStop(1);
         gjNsButton(gjNsChild(param1,"btn_close"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"btnPrev"),gjNsGivePage);
         gjNsButton(gjNsChild(param1,"btnNext"),gjNsGivePage);
         gjNsButton(gjNsChild(param1,"btn_history"),gjNsGiveHistory);
         gjNsButton(gjNsChild(param1,"btn_refresh"),gjNsGiveLoad);
         gjNsButton(gjNsChild(param1,"btn_join"),gjNsGiveJoin);
         gjNsGiveLoad();
      }

      private static function gjNsGiveLoad(param1:MouseEvent = null) : void
      {
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),"giveaway","ns"],gjNsGiveOnData);
      }

      // GiveawayCenter.giveawayResponse / initUI
      private static function gjNsGiveOnData(param1:Object) : void
      {
         try
         {
            if(gjNsGiveMc == null)
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Giveaway Center is not available right now.");
               gjNsScreenClose();
               return;
            }
            gjNsGiveData = param1.panel.ns;
            gjNsGivePages[0] = 1;
            if(gjNsGiveData.giveaways.length == 0)
            {
               // GiveawayCenter.hideEverything
               for each(var n:String in ["tab0","tab1","tab2","task_0","task_1","task_2","task_3","btnPrev","btnNext","rewardMC","timestamp","giveawayTitleTxt","giveawayDescriptionTxt","btn_join","participantsTxt","requirementTxt","prizeTxt","joinedTxt","endedTxt","remainingTimeTxt"])
               {
                  if(gjNsChild(gjNsGiveMc,n) != null)
                  {
                     gjNsChild(gjNsGiveMc,n).visible = false;
                  }
               }
               return;
            }
            gjNsGiveSel = Math.min(gjNsGiveSel,gjNsGiveData.giveaways.length - 1);
            gjNsGiveTabs();
            gjNsGiveShow();
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsGiveOnData: " + e.message);
         }
      }

      // GiveawayCenter.renderTabPage: three "Giveaway #n" tabs a page, the chosen one on frame 3
      private static function gjNsGiveTabs() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:int = Math.max(1,Math.ceil(gjNsGiveData.giveaways.length / 3));
         for(_loc1_ = 0; _loc1_ < 3; _loc1_++)
         {
            _loc2_ = (gjNsGivePages[0] - 1) * 3 + _loc1_;
            _loc3_ = gjNsChild(gjNsGiveMc,"tab" + _loc1_) as MovieClip;
            if(_loc3_ == null)
            {
               continue;
            }
            _loc3_.visible = _loc2_ < gjNsGiveData.giveaways.length;
            if(!_loc3_.visible)
            {
               continue;
            }
            gjNsChild(_loc3_,"txt").text = "Giveaway #" + gjNsGiveData.giveaways[_loc2_].id;
            _loc3_.gotoAndStop(_loc2_ == gjNsGiveSel ? 3 : 1);
            _loc3_.buttonMode = true;
            _loc3_.mouseChildren = false;
            if(!_loc3_.hasEventListener(MouseEvent.CLICK))
            {
               _loc3_.addEventListener(MouseEvent.CLICK,gjNsGiveTab);
               _loc3_.addEventListener(MouseEvent.MOUSE_OVER,gjNsMenuTabOver);
               _loc3_.addEventListener(MouseEvent.MOUSE_OUT,gjNsMenuTabOut);
            }
         }
         gjNsChild(gjNsGiveMc,"btnPrev").visible = gjNsGivePages[0] > 1;
         gjNsChild(gjNsGiveMc,"btnNext").visible = gjNsGivePages[0] < _loc4_;
      }

      private static function gjNsGiveTab(param1:MouseEvent) : void
      {
         gjNsGiveSel = (gjNsGivePages[0] - 1) * 3 + int(String(param1.currentTarget.name).replace("tab",""));
         gjNsGiveTabs();
         gjNsGiveShow();
      }

      private static function gjNsGivePage(param1:MouseEvent) : void
      {
         var _loc2_:* = param1.currentTarget;
         var _loc3_:int = 0;
         if(_loc2_.parent == gjNsChild(gjNsGiveMc,"winnerMC"))
         {
            // GiveawayCenter.changePageWinner
            _loc3_ = Math.ceil(gjNsGiveData.giveaways[gjNsGiveSel].winners.length / 10);
            gjNsGivePages[1] = Math.max(1,Math.min(_loc3_,gjNsGivePages[1] + (_loc2_.name == "btnNext" ? 1 : -1)));
            gjNsGiveWinners();
            return;
         }
         if(_loc2_.parent == gjNsChild(gjNsGiveMc,"historyMC"))
         {
            _loc3_ = Math.ceil(gjNsGiveData.history.length / 4);
            gjNsGivePages[2] = Math.max(1,Math.min(_loc3_,gjNsGivePages[2] + (_loc2_.name == "btnNext" ? 1 : -1)));
            gjNsGiveHistoryList();
            return;
         }
         _loc3_ = Math.ceil(gjNsGiveData.giveaways.length / 3);
         gjNsGivePages[0] = Math.max(1,Math.min(_loc3_,gjNsGivePages[0] + (_loc2_.name == "btnNext" ? 1 : -1)));
         gjNsGiveTabs();
      }

      // GiveawayCenter.selectGiveaway: prizes, text, then either the requirements and the time
      // left (open) or the winners (ended)
      private static function gjNsGiveShow() : void
      {
         var _loc1_:Object = gjNsGiveData.giveaways[gjNsGiveSel];
         var _loc2_:MovieClip = gjNsChild(gjNsGiveMc,"rewardMC") as MovieClip;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Boolean = _loc1_.winners is Array;
         var _loc6_:Array = _loc1_.prizes is Array ? _loc1_.prizes : [];
         _loc2_.visible = true;
         _loc2_.gotoAndStop(Math.max(1,Math.min(5,_loc6_.length)));
         for(_loc3_ = 0; _loc3_ < 5; _loc3_++)
         {
            _loc4_ = gjNsChild(_loc2_,"iconMC" + _loc3_);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc4_.visible = _loc3_ < _loc6_.length;
            if(_loc4_.visible)
            {
               gjNsChild(_loc4_,"ownedTxt").visible = false;
               gjNsItemIcon(_loc4_,_loc6_[_loc3_]);
               gjNsChild(_loc4_,"amountTxt").text = int(_loc6_[_loc3_].n) > 1 ? "x" + int(_loc6_[_loc3_].n) : "";
            }
         }
         // a long prize name ("Christmas Snowman Outfit") is set smaller instead of cut off
         gjNsFitText(gjNsChild(gjNsGiveMc,"giveawayTitleTxt"),String(_loc1_.title));
         gjNsChild(gjNsGiveMc,"giveawayDescriptionTxt").text = String(_loc1_.desc);
         gjNsChild(gjNsGiveMc,"participantsTxt").text = "Participants: " + int(_loc1_.participants);
         for each(var n:String in ["giveawayTitleTxt","giveawayDescriptionTxt","participantsTxt","prizeTxt"])
         {
            gjNsChild(gjNsGiveMc,n).visible = true;
         }
         gjNsChild(gjNsGiveMc,"winnerMC").visible = _loc5_;
         gjNsChild(gjNsGiveMc,"requirementTxt").visible = !_loc5_;
         gjNsChild(gjNsGiveMc,"endedTxt").visible = _loc5_;
         gjNsChild(gjNsGiveMc,"remainingTimeTxt").visible = !_loc5_;
         gjNsChild(gjNsGiveMc,"timestamp").visible = !_loc5_;
         gjNsChild(gjNsGiveMc,"btn_join").visible = !_loc5_ && _loc1_.joined != true;
         gjNsChild(gjNsGiveMc,"joinedTxt").visible = _loc1_.joined == true;
         for(_loc3_ = 0; _loc3_ < 4; _loc3_++)
         {
            _loc4_ = gjNsChild(gjNsGiveMc,"task_" + _loc3_);
            _loc4_.visible = !_loc5_ && _loc1_.requirements is Array && _loc3_ < _loc1_.requirements.length;
            if(_loc4_.visible)
            {
               gjNsChild(_loc4_,"taskName").text = String(_loc1_.requirements[_loc3_].name);
               gjNsChild(_loc4_,"taskRequirement").text = _loc1_.requirements[_loc3_].progress + "/" + _loc1_.requirements[_loc3_].total;
               gjNsChild(_loc4_,"tick").visible = int(_loc1_.requirements[_loc3_].progress) >= int(_loc1_.requirements[_loc3_].total);
            }
         }
         if(_loc5_)
         {
            gjNsGivePages[1] = 1;
            gjNsButton(gjNsChild(gjNsChild(gjNsGiveMc,"winnerMC"),"btnPrev"),gjNsGivePage);
            gjNsButton(gjNsChild(gjNsChild(gjNsGiveMc,"winnerMC"),"btnNext"),gjNsGivePage);
            gjNsGiveWinners();
         }
         // GiveawayCenter.updateTimeleft: days, hours, minutes, counted down every 10 seconds
         gjNsGiveLeft = _loc1_.timestamp != null ? Number(_loc1_.timestamp) : 0;
         if(gjNsGiveTimer == null)
         {
            gjNsGiveTimer = new Timer(10000);
            gjNsGiveTimer.addEventListener(TimerEvent.TIMER,gjNsGiveTick);
         }
         gjNsGiveTimer.reset();
         gjNsGiveTimer.start();
         gjNsGiveTick();
      }

      private static function gjNsGiveTick(param1:TimerEvent = null) : void
      {
         var _loc2_:* = gjNsGiveMc != null ? gjNsChild(gjNsGiveMc,"timestamp") : null;
         if(_loc2_ == null)
         {
            if(gjNsGiveTimer != null)
            {
               gjNsGiveTimer.stop();
            }
            return;
         }
         if(param1 != null)
         {
            gjNsGiveLeft = Math.max(0,gjNsGiveLeft - 10);
         }
         gjNsChild(_loc2_,"dayTxt").text = String(Math.floor(gjNsGiveLeft / 86400));
         gjNsChild(_loc2_,"hourTxt").text = String(Math.floor(gjNsGiveLeft % 86400 / 3600));
         gjNsChild(_loc2_,"minTxt").text = String(Math.floor(gjNsGiveLeft % 3600 / 60));
      }

      // GiveawayCenter.renderWinner: ten "[id] name" rows a page
      private static function gjNsGiveWinners() : void
      {
         var _loc1_:* = gjNsChild(gjNsGiveMc,"winnerMC");
         var _loc2_:Array = gjNsGiveData.giveaways[gjNsGiveSel].winners;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = Math.max(1,Math.ceil(_loc2_.length / 10));
         for(_loc3_ = 0; _loc3_ < 10; _loc3_++)
         {
            _loc4_ = (gjNsGivePages[1] - 1) * 10 + _loc3_;
            gjNsChild(_loc1_,"winner" + _loc3_).visible = _loc4_ < _loc2_.length;
            if(_loc4_ < _loc2_.length)
            {
               gjNsChild(gjNsChild(_loc1_,"winner" + _loc3_),"txt").text = "[" + _loc2_[_loc4_].id + "] " + _loc2_[_loc4_].name;
            }
         }
         gjNsChild(_loc1_,"btnPrev").visible = gjNsGivePages[1] > 1;
         gjNsChild(_loc1_,"btnNext").visible = gjNsGivePages[1] < _loc5_;
      }

      private static function gjNsGiveJoin(param1:MouseEvent) : void
      {
         var _loc2_:String = String(gjNsGiveData.giveaways[gjNsGiveSel].slot);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),"giveaway","join",_loc2_,Main.getHash("giveaway" + "join" + _loc2_),"ns"],gjNsGiveOnJoin);
      }

      // GiveawayCenter.joinResponse
      private static function gjNsGiveOnJoin(param1:Object) : void
      {
         if(gjNsGiveMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.message != null)
         {
            gjNsInfo(String(param1.message));
         }
         gjNsGiveOnData(param1);
      }

      // GiveawayCenter.openHistory: four past giveaways a page
      private static function gjNsGiveHistory(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsGiveMc,"historyMC");
         if(gjNsGiveData == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjNsGivePages[2] = 1;
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsGiveHistoryClose);
         gjNsButton(gjNsChild(_loc2_,"btnPrev"),gjNsGivePage);
         gjNsButton(gjNsChild(_loc2_,"btnNext"),gjNsGivePage);
         gjNsGiveHistoryList();
      }

      private static function gjNsGiveHistoryList() : void
      {
         var _loc1_:* = gjNsChild(gjNsGiveMc,"historyMC");
         var _loc2_:Array = gjNsGiveData.history is Array ? gjNsGiveData.history : [];
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:* = null;
         var _loc7_:Object = null;
         for(_loc3_ = 0; _loc3_ < 4; _loc3_++)
         {
            _loc4_ = (gjNsGivePages[2] - 1) * 4 + _loc3_;
            _loc6_ = gjNsChild(_loc1_,"history" + _loc3_);
            _loc6_.visible = _loc4_ < _loc2_.length;
            if(!_loc6_.visible)
            {
               continue;
            }
            _loc7_ = _loc2_[_loc4_];
            gjNsChild(_loc6_,"titleTxt").text = String(_loc7_.title);
            gjNsChild(_loc6_,"descTxt").text = String(_loc7_.description);
            gjNsChild(_loc6_,"dateTxt").text = String(_loc7_.ended_at);
            for(_loc5_ = 0; _loc5_ < 5; _loc5_++)
            {
               gjNsChild(_loc6_,"iconMc0_" + _loc5_).visible = _loc7_.prizes is Array && _loc5_ < _loc7_.prizes.length;
               if(gjNsChild(_loc6_,"iconMc0_" + _loc5_).visible)
               {
                  gjNsChild(gjNsChild(_loc6_,"iconMc0_" + _loc5_),"ownedTxt").visible = false;
                  gjNsItemIcon(gjNsChild(_loc6_,"iconMc0_" + _loc5_),_loc7_.prizes[_loc5_]);
                  gjNsChild(gjNsChild(_loc6_,"iconMc0_" + _loc5_),"amountTxt").text = int(_loc7_.prizes[_loc5_].n) > 1 ? "x" + int(_loc7_.prizes[_loc5_].n) : "";
               }
            }
         }
         gjNsChild(_loc1_,"pageTxt").text = gjNsGivePages[2] + "/" + Math.max(1,Math.ceil(_loc2_.length / 4));
      }

      private static function gjNsGiveHistoryClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsGiveMc,"historyMC").visible = false;
      }

      // ---- Daily Gacha and the seasonal gachas (id.ninjasage.features.DailyGacha, HalloweenGacha,
      // ChristmasGacha: one layout; the "gacha*" windows of App\Game\Ui, tab "ns") ----
      private static const GJ_NS_GACHA_ARGS:Object = {
         "ticketBtn_1":"free",
         "ticketBtn_3":"free3",
         "tokenBtn_1":"1",
         "tokenBtn_3":"3",
         "tokenBtn_2":"6"
      };

      private static var gjNsGachaMc:MovieClip = null;

      private static var gjNsGachaKey:String = "gacha";

      private static var gjNsGachaData:Object = null;

      private static var gjNsGachaPick:String = null;

      private static var gjNsGachaSent:Boolean = false;

      // pages of the prize list (medium, consolation) and the history, as Ninja Sage
      private static var gjNsGachaPages:Array = [1,1,1];

      private static var gjNsGachaHist:Array = null;

      private static var gjNsGachaDim:ColorMatrixFilter = new ColorMatrixFilter([0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0.33,0.33,0.33,0,0,0,0,0,1,0]);

      public static function gjNsGacha(param1:String) : void
      {
         gjNsGachaKey = param1;
         gjNsGachaData = null;
         gjNsGachaPick = null;
         gjNsScreenOpen(param1 == "gacha_halloween" ? "HalloweenGacha" : (param1 == "gacha_christmas" ? "ChristmasGacha" : "DailyGacha"),gjNsGachaReady);
      }

      // the draw buttons sit in btnPanelMc (DailyGacha) or on the panel itself (seasonal ones)
      private static function gjNsGachaBtn(param1:String) : *
      {
         var _loc2_:* = gjNsChild(gjNsGachaMc,"btnPanelMc");
         return gjNsChild(_loc2_ != null ? _loc2_ : gjNsGachaMc,param1);
      }

      private static function gjNsGachaReady(param1:MovieClip) : void
      {
         var _loc2_:String = null;
         gjNsGachaMc = param1;
         for each(_loc2_ in ["popupPrizeListMC","bonusMC","historyMC","previewMC"])
         {
            if(gjNsChild(param1,_loc2_) != null)
            {
               gjNsChild(param1,_loc2_).visible = false;
            }
         }
         if(gjNsChild(gjNsChild(param1,"btnSkip"),"tick") != null)
         {
            gjNsChild(gjNsChild(param1,"btnSkip"),"tick").visible = false;
         }
         if(gjNsChild(param1,"machineMC") is MovieClip)
         {
            MovieClip(gjNsChild(param1,"machineMC")).gotoAndStop("idle");
         }
         gjNsButton(gjNsChild(param1,"btnClose"),gjNsScreenClose);
         gjNsButton(gjNsChild(param1,"getMoreBtn"),gjNsPayClick,"Get More");
         gjNsButton(gjNsChild(param1,"btnSkip"),gjNsGachaSkip);
         gjNsButton(gjNsGachaBtn("prizelistBtn"),gjNsGachaPrizes,"Prize List");
         gjNsButton(gjNsGachaBtn("historyBtn"),gjNsGachaBonus,"Bonus Reward");
         gjNsButton(gjNsGachaBtn("worldBtn"),gjNsGachaHistory,"Global History");
         gjNsButton(gjNsGachaBtn("personalBtn"),gjNsGachaHistory,"Personal History");
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),gjNsGachaKey,"ns"],gjNsGachaOnData);
      }

      private static function gjNsGachaOnData(param1:Object) : void
      {
         try
         {
            if(gjNsGachaMc == null)
            {
               return;
            }
            if(param1 == null || String(param1.status) != "1" || param1.panel == null || param1.panel.ns == null)
            {
               gjNsInfo(param1 != null && param1.error ? String(param1.error) : "The Lucky Draw is not available right now.");
               gjNsScreenClose();
               return;
            }
            gjNsGachaData = param1.panel.ns;
            gjNsGachaShow();
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsGachaOnData: " + e.message);
         }
      }

      // DailyGacha.initUI / eventDataResponse: balances and the draw buttons
      private static function gjNsGachaShow() : void
      {
         var _loc1_:Object = gjNsGachaData;
         var _loc2_:String = null;
         var _loc3_:Array = _loc1_.price is Array ? _loc1_.price : [0,0,0];
         var _loc4_:Object = {
            "ticketBtn_1":"1",
            "ticketBtn_3":"3",
            "tokenBtn_1":String(_loc3_[0]),
            "tokenBtn_3":String(_loc3_[1]),
            "tokenBtn_2":String(_loc3_[2])
         };
         if(gjNsChild(gjNsGachaMc,"titleTxt") != null)
         {
            gjNsChild(gjNsGachaMc,"titleTxt").text = String(_loc1_.title);
         }
         if(gjNsChild(gjNsGachaMc,"tokenTxt") != null)
         {
            gjNsChild(gjNsGachaMc,"tokenTxt").text = String(_loc1_.tokens);
         }
         if(gjNsChild(gjNsGachaMc,"IconTxt") != null)
         {
            gjNsChild(gjNsGachaMc,"IconTxt").text = String(_loc1_.coins);
         }
         if(gjNsGachaKey == "gacha" && _loc1_.how is Array)
         {
            for(_loc2_ in [0,1])
            {
               if(gjNsChild(gjNsGachaMc,"decTxt_" + (int(_loc2_) + 1)) != null)
               {
                  gjNsChild(gjNsGachaMc,"decTxt_" + (int(_loc2_) + 1)).text = String(_loc1_.how[int(_loc2_)]);
               }
            }
         }
         for(_loc2_ in GJ_NS_GACHA_ARGS)
         {
            if(gjNsGachaPick != null)
            {
               gjNsGachaOff(gjNsGachaBtn(_loc2_),_loc4_[_loc2_]);
            }
            else
            {
               gjNsButton(gjNsGachaBtn(_loc2_),gjNsGachaPlay,_loc4_[_loc2_]);
            }
         }
      }

      // Main.initButtonDisable: dimmed and not clickable
      private static function gjNsGachaOff(param1:*, param2:String) : void
      {
         gjNsButton(param1,null,param2);
         if(param1 != null)
         {
            param1.filters = [gjNsGachaDim];
         }
      }

      private static function gjNsGachaSkip(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsChild(gjNsGachaMc,"btnSkip"),"tick");
         if(_loc2_ != null)
         {
            _loc2_.visible = !_loc2_.visible;
         }
      }

      // DailyGacha.playGacha: the machine plays "draw" and the draw is sent on its frame 89
      // (stopped at 96), or at once with Skip ticked
      private static function gjNsGachaPlay(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsChild(gjNsGachaMc,"btnSkip"),"tick");
         var _loc3_:MovieClip = gjNsChild(gjNsGachaMc,"machineMC") as MovieClip;
         if(gjNsGachaPick != null || gjNsGachaData == null)
         {
            return;
         }
         gjNsGachaPick = String(param1.currentTarget.name);
         gjNsGachaSent = false;
         gjNsGachaShow();
         if(_loc2_ != null && _loc2_.visible || _loc3_ == null)
         {
            gjNsGachaSend();
            return;
         }
         _loc3_.gotoAndPlay("draw");
         _loc3_.addEventListener(Event.ENTER_FRAME,gjNsGachaFrame);
      }

      private static function gjNsGachaFrame(param1:Event) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         if(gjNsGachaMc == null)
         {
            _loc2_.removeEventListener(Event.ENTER_FRAME,gjNsGachaFrame);
            _loc2_.stop();
            return;
         }
         if(!gjNsGachaSent && _loc2_.currentFrame >= 89)
         {
            gjNsGachaSend();
         }
         if(_loc2_.currentFrame >= 96)
         {
            _loc2_.removeEventListener(Event.ENTER_FRAME,gjNsGachaFrame);
            _loc2_.gotoAndStop("idle");
         }
      }

      private static function gjNsGachaSend() : void
      {
         var _loc1_:String = String(GJ_NS_GACHA_ARGS[gjNsGachaPick]);
         gjNsGachaSent = true;
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjNsGachaKey,"spin",_loc1_,Main.getHash(gjNsGachaKey + "spin" + _loc1_),"ns"],gjNsGachaOnPlay);
      }

      // DailyGacha.getGachaRewardsRes: the prizes popup, new balances, buttons back on
      private static function gjNsGachaOnPlay(param1:Object) : void
      {
         gjNsGachaPick = null;
         if(gjNsGachaMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
         }
         else if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         if(param1 != null && param1.panel != null && param1.panel.ns != null)
         {
            gjNsGachaData = param1.panel.ns;
         }
         gjNsGachaShow();
      }

      // ---- the prize list (popupPrizeListMC.panelMC: IconMc0_0..1 top, IconMc1_* / IconMc2_* ten a page) ----
      private static function gjNsGachaPrizes(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsChild(gjNsGachaMc,"popupPrizeListMC"),"panelMC");
         if(_loc2_ == null || gjNsGachaData == null)
         {
            return;
         }
         gjNsChild(gjNsGachaMc,"popupPrizeListMC").visible = true;
         gjNsGachaPages[0] = gjNsGachaPages[1] = 1;
         gjNsChild(_loc2_,"titleTxt").text = "Reward List";
         gjNsChild(_loc2_,"dec1Txt").text = "Biggest Prize";
         gjNsChild(_loc2_,"dec2Txt").text = "Medium Prize";
         gjNsChild(_loc2_,"dec3Txt").text = "Consolation Prize";
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsGachaPrizesClose);
         gjNsButton(gjNsChild(_loc2_,"prevBtn_1"),gjNsGachaPrizePage);
         gjNsButton(gjNsChild(_loc2_,"nextBtn_1"),gjNsGachaPrizePage);
         gjNsButton(gjNsChild(_loc2_,"prevBtn_2"),gjNsGachaPrizePage);
         gjNsButton(gjNsChild(_loc2_,"nextBtn_2"),gjNsGachaPrizePage);
         gjNsGachaPrizeList();
      }

      // the two biggest prizes on top; more grand prizes lead the medium list
      private static function gjNsGachaTiers() : Array
      {
         var _loc1_:Array = gjNsGachaData.top is Array ? gjNsGachaData.top : [];
         var _loc2_:Array = gjNsGachaData.mid is Array ? gjNsGachaData.mid : [];
         return [_loc1_.slice(0,2),_loc1_.slice(2).concat(_loc2_),gjNsGachaData.common is Array ? gjNsGachaData.common : []];
      }

      private static function gjNsGachaPrizeList() : void
      {
         var _loc1_:* = gjNsChild(gjNsChild(gjNsGachaMc,"popupPrizeListMC"),"panelMC");
         var _loc2_:Array = gjNsGachaTiers();
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         for(_loc3_ = 0; _loc3_ < 3; _loc3_++)
         {
            _loc6_ = _loc2_[_loc3_];
            _loc7_ = _loc3_ == 0 ? 2 : 10;
            for(_loc4_ = 0; _loc4_ < _loc7_; _loc4_++)
            {
               _loc5_ = _loc3_ == 0 ? _loc4_ : (gjNsGachaPages[_loc3_ - 1] - 1) * 10 + _loc4_;
               gjNsGachaPrize(gjNsChild(_loc1_,"IconMc" + _loc3_ + "_" + _loc4_),_loc5_ < _loc6_.length ? _loc6_[_loc5_] : null);
            }
         }
         // DailyGacha.updatePageNumber
         gjNsChild(_loc1_,"prevBtn_1").visible = gjNsGachaPages[0] > 1;
         gjNsChild(_loc1_,"nextBtn_1").visible = gjNsGachaPages[0] < Math.ceil(_loc2_[1].length / 10);
         gjNsChild(_loc1_,"prevBtn_2").visible = gjNsGachaPages[1] > 1;
         gjNsChild(_loc1_,"nextBtn_2").visible = gjNsGachaPages[1] < Math.ceil(_loc2_[2].length / 10);
      }

      // one prize slot: its first item, "Owned" when the ninja has it
      private static function gjNsGachaPrize(param1:*, param2:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         param1.visible = param2 != null && param2.items is Array && param2.items.length > 0;
         if(!param1.visible)
         {
            return;
         }
         if(gjNsChild(param1,"newMc") != null)
         {
            gjNsChild(param1,"newMc").visible = false;
         }
         if(gjNsChild(param1,"ownedTxt") != null)
         {
            gjNsChild(param1,"ownedTxt").visible = param2.owned == true;
            gjNsChild(param1,"ownedTxt").text = "Owned";
         }
         gjNsItemIcon(param1,param2.items[0]);
         if(gjNsChild(param1,"amountTxt") != null)
         {
            gjNsChild(param1,"amountTxt").visible = int(param2.items[0].n) > 1;
            gjNsChild(param1,"amountTxt").text = "x" + int(param2.items[0].n);
         }
      }

      private static function gjNsGachaPrizePage(param1:MouseEvent) : void
      {
         var _loc2_:String = String(param1.currentTarget.name);
         var _loc3_:int = _loc2_.charAt(_loc2_.length - 1) == "1" ? 0 : 1;
         var _loc4_:Array = gjNsGachaTiers()[_loc3_ + 1];
         if(_loc2_.indexOf("next") == 0 && gjNsGachaPages[_loc3_] < Math.ceil(_loc4_.length / 10))
         {
            ++gjNsGachaPages[_loc3_];
         }
         else if(_loc2_.indexOf("prev") == 0 && gjNsGachaPages[_loc3_] > 1)
         {
            --gjNsGachaPages[_loc3_];
         }
         gjNsGachaPrizeList();
      }

      private static function gjNsGachaPrizesClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsGachaMc,"popupPrizeListMC").visible = false;
      }

      // ---- the draw bonuses (bonusMC: iconMc0..7, txt_draw_*, btn_claim_*) ----
      private static function gjNsGachaBonus(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsGachaMc,"bonusMC");
         var _loc3_:Array = gjNsGachaData != null && gjNsGachaData.bonus is Array ? gjNsGachaData.bonus : [];
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:* = null;
         if(_loc2_ == null || gjNsGachaData == null)
         {
            return;
         }
         _loc2_.visible = true;
         gjNsButton(gjNsChild(_loc2_,"btn_close"),gjNsGachaBonusClose);
         gjNsChild(_loc2_,"txt_draws").text = "You\'ve drawn " + int(gjNsGachaData.spins) + " times !";
         for(_loc4_ = 0; _loc4_ < 8; _loc4_++)
         {
            _loc5_ = _loc4_ < _loc3_.length ? _loc3_[_loc4_] : null;
            gjNsGachaPrize(gjNsChild(_loc2_,"iconMc" + _loc4_),_loc5_);
            if(gjNsChild(_loc2_,"txt_draw_" + _loc4_) != null)
            {
               gjNsChild(_loc2_,"txt_draw_" + _loc4_).text = _loc5_ != null ? _loc5_.req + " Draws" : "";
            }
            _loc6_ = gjNsChild(_loc2_,"btn_claim_" + _loc4_);
            if(_loc6_ != null)
            {
               _loc6_.visible = _loc5_ != null && _loc5_.claimed != true && int(gjNsGachaData.spins) >= int(_loc5_.req);
               gjNsButton(_loc6_,_loc6_.visible ? gjNsGachaClaim : null);
            }
         }
      }

      private static function gjNsGachaBonusClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsGachaMc,"bonusMC").visible = false;
      }

      private static function gjNsGachaClaim(param1:MouseEvent) : void
      {
         var _loc2_:int = int(String(param1.currentTarget.name).replace("btn_claim_",""));
         var _loc3_:String = String(gjNsGachaData.bonus[_loc2_].req);
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjNsGachaKey,"bonus",_loc3_,Main.getHash(gjNsGachaKey + "bonus" + _loc3_),"ns"],gjNsGachaOnClaim);
      }

      // DailyGacha.onClaimBonusResponse: the bonus window closes on a claim
      private static function gjNsGachaOnClaim(param1:Object) : void
      {
         if(gjNsGachaMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         gjNsChild(gjNsGachaMc,"bonusMC").visible = false;
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            gjSndReward();
         }
         if(param1.panel != null && param1.panel.ns != null)
         {
            gjNsGachaData = param1.panel.ns;
            gjNsGachaShow();
         }
      }

      // ---- the prize history (historyMC: history_0..9, ten a page) ----
      private static function gjNsGachaHistory(param1:MouseEvent) : void
      {
         var _loc2_:* = gjNsChild(gjNsGachaMc,"historyMC");
         var _loc3_:Boolean = param1.currentTarget.name == "personalBtn";
         if(_loc2_ == null || gjNsGachaData == null)
         {
            return;
         }
         gjNsGachaHist = (_loc3_ ? gjNsGachaData.personal : gjNsGachaData.global) as Array;
         if(gjNsGachaHist == null)
         {
            gjNsGachaHist = [];
         }
         gjNsGachaPages[2] = 1;
         _loc2_.visible = true;
         gjNsChild(_loc2_,"titleTxt").text = _loc3_ ? "Personal Prize History" : "Global Prize History";
         gjNsButton(gjNsChild(_loc2_,"btnClose"),gjNsGachaHistoryClose);
         gjNsButton(gjNsChild(_loc2_,"btn_next"),gjNsGachaHistoryPage);
         gjNsButton(gjNsChild(_loc2_,"btn_prev"),gjNsGachaHistoryPage);
         gjNsGachaHistoryList();
      }

      private static function gjNsGachaHistoryList() : void
      {
         var _loc1_:* = gjNsChild(gjNsGachaMc,"historyMC");
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         for(_loc2_ = 0; _loc2_ < 10; _loc2_++)
         {
            _loc3_ = (gjNsGachaPages[2] - 1) * 10 + _loc2_;
            _loc4_ = gjNsChild(_loc1_,"history_" + _loc2_);
            if(_loc4_ == null)
            {
               continue;
            }
            _loc4_.visible = _loc3_ < gjNsGachaHist.length;
            if(!_loc4_.visible)
            {
               continue;
            }
            _loc5_ = gjNsGachaHist[_loc3_];
            gjNsChild(_loc4_,"rankTxt").text = String(_loc3_ + 1);
            gjNsChild(_loc4_,"nameTxt").text = "[" + _loc5_.id + "] " + _loc5_.name;
            gjNsChild(_loc4_,"levelTxt").text = int(_loc5_.level) > 0 ? String(_loc5_.level) : "-";
            gjNsChild(_loc4_,"detailTxt").text = _loc5_.at + " | Draw " + _loc5_.draws + "x";
            gjNsChild(_loc4_,"tokenIcon").visible = _loc5_.currency != "coins";
            gjNsChild(_loc4_,"coinIcon").visible = _loc5_.currency == "coins";
            gjNsItemIcon(gjNsChild(_loc4_,"iconMC"),_loc5_.reward);
         }
         gjNsChild(_loc1_,"pageTxt").text = gjNsGachaPages[2] + "/" + Math.max(1,Math.ceil(gjNsGachaHist.length / 10));
      }

      private static function gjNsGachaHistoryPage(param1:MouseEvent) : void
      {
         if(param1.currentTarget.name == "btn_next" && gjNsGachaPages[2] < Math.ceil(gjNsGachaHist.length / 10))
         {
            ++gjNsGachaPages[2];
         }
         else if(param1.currentTarget.name == "btn_prev" && gjNsGachaPages[2] > 1)
         {
            --gjNsGachaPages[2];
         }
         gjNsGachaHistoryList();
      }

      private static function gjNsGachaHistoryClose(param1:MouseEvent) : void
      {
         gjNsChild(gjNsGachaMc,"historyMC").visible = false;
      }

      // ---- Special Deals (id.ninjasage.features.SpecialDeals; GjDeals.getDeals / GjDeals.buy) ----
      private static var gjNsDealsMc:MovieClip = null;

      private static var gjNsDealsList:Array = [];

      private static var gjNsDealsPage:int = 1;

      private static var gjNsDealsLeft:int = 0;

      public static function gjNsSpecialDeals() : void
      {
         gjNsScreenOpen("SpecialDeals",function(param1:MovieClip):void
         {
            gjNsDealsMc = param1;
            gjNsDealsPage = 1;
            gjNsButton(gjNsChild(param1,"closeBtn"),gjNsScreenClose);
            gjNsButton(gjNsChild(param1,"btnNextPage"),function(param1:MouseEvent):void
            {
               gjNsDealsTurn(1);
            });
            gjNsButton(gjNsChild(param1,"btnPrevPage"),function(param1:MouseEvent):void
            {
               gjNsDealsTurn(-1);
            });
            if(gjNsChild(param1,"tokenMc") != null)
            {
               gjNsButton(gjNsChild(gjNsChild(param1,"tokenMc"),"plusTokens"),function(param1:MouseEvent):void
               {
                  gjPay();
               });
            }
            gjNsDealsShow([]);
            Main.amfClient.service("GjDeals.getDeals",[Account.getAccountSessionKey()],gjNsDealsOnData);
         });
      }

      private static function gjNsDealsOnData(param1:Object) : void
      {
         try
         {
            gjNsDealsOnDataDo(param1);
         }
         catch(e:Error)
         {
            gjNsScreenFailed("gjNsDealsOnData: " + e.message);
         }
      }

      private static function gjNsDealsOnDataDo(param1:Object) : void
      {
         if(gjNsDealsMc == null)
         {
            return;
         }
         if(param1 == null || String(param1.status) != "1")
         {
            gjNsInfo(param1 != null && param1.error ? String(param1.error) : "Special Deals are not available right now.");
            gjNsScreenClose();
            return;
         }
         gjNsDealsLeft = int(param1.time_left);
         gjNsDealsShow(param1.deals is Array ? param1.deals : []);
      }

      private static function gjNsDealsShow(param1:Array) : void
      {
         gjNsDealsList = param1;
         gjNsDealsPage = Math.max(1,Math.min(gjNsDealsPage,Math.ceil(gjNsDealsList.length / 4)));
         gjNsDealsRender();
      }

      private static function gjNsDealsTurn(param1:int) : void
      {
         var _loc2_:int = Math.max(1,Math.ceil(gjNsDealsList.length / 4));
         gjNsDealsPage = Math.max(1,Math.min(_loc2_,gjNsDealsPage + param1));
         gjNsDealsRender();
      }

      private static function gjNsDealsRender() : void
      {
         var _loc1_:MovieClip = gjNsDealsMc;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:Object = null;
         var _loc6_:Boolean = false;
         if(_loc1_ == null)
         {
            return;
         }
         if(gjNsChild(gjNsChild(_loc1_,"tokenMc"),"tokenTxt") != null)
         {
            gjNsChild(gjNsChild(_loc1_,"tokenMc"),"tokenTxt").text = String(Account.getAccountBalance());
         }
         for(_loc2_ = 0; _loc2_ < 4; _loc2_++)
         {
            _loc4_ = gjNsChild(_loc1_,"item_" + _loc2_) as MovieClip;
            if(_loc4_ == null)
            {
               continue;
            }
            _loc3_ = _loc2_ + (gjNsDealsPage - 1) * 4;
            _loc4_.visible = _loc3_ < gjNsDealsList.length;
            if(!_loc4_.visible)
            {
               continue;
            }
            _loc5_ = gjNsDealsList[_loc3_];
            _loc6_ = int(_loc5_.limit) > 0 && int(_loc5_.bought) >= int(_loc5_.limit);
            gjNsChild(_loc4_,"nameTxt").text = String(_loc5_.title);
            gjNsChild(_loc4_,"endTxt").text = gjNsDealsLeft > 0 ? "Ends in " + int(gjNsDealsLeft / 86400) + "d " + int(gjNsDealsLeft % 86400 / 3600) + "h" : "";
            gjNsDealsBuyButton(gjNsChild(_loc4_,"buyBtn"),_loc5_,_loc6_);
            gjNsDealsRow(_loc4_,gjNsChild(_loc4_,"scrollPaneHolder") as DisplayObjectContainer,_loc5_.items is Array ? _loc5_.items : []);
         }
         if(gjNsChild(_loc1_,"pageTxt") != null)
         {
            gjNsChild(_loc1_,"pageTxt").text = gjNsDealsPage + "/" + Math.max(1,Math.ceil(gjNsDealsList.length / 4));
         }
      }

      private static function gjNsDealsBuyButton(param1:*, param2:Object, param3:Boolean) : void
      {
         var _loc4_:Object = param2;
         if(param1 == null)
         {
            return;
         }
         if(param3)
         {
            gjNsButton(param1,null,"Sold out");
            if(param1 is MovieClip)
            {
               MovieClip(param1).buttonMode = false;
            }
            return;
         }
         gjNsButton(param1,function(param1:MouseEvent):void
         {
            gjDealsAsk(_loc4_);
         },String(int(param2.price)));
      }

      // GENJUTSU: a deal's items as big as its card allows, in the room between its name and what
      // stands under them (end time, price): Ninja Sage's 105 wide RewardScrollPane boxes came out
      // tiny on our stage. Each box: the game's own icon (gjUiIcon, pets too), what the item is on
      // hover and, for a jutsu, a click that plays it (gjNsJutsuOn).
      private static function gjNsDealsRow(param1:MovieClip, param2:DisplayObjectContainer, param3:Array) : void
      {
         var _loc4_:int = Math.min(3,param3.length);
         var _loc5_:Rectangle = null;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:int = 0;
         var _loc11_:MovieClip = null;
         var _loc12_:DisplayObject = null;
         var _loc13_:Rectangle = null;
         if(param2 == null)
         {
            return;
         }
         try
         {
            _loc5_ = param1.getBounds(param2);
            _loc12_ = gjNsChild(param1,"nameTxt") as DisplayObject;
            _loc6_ = _loc12_ != null ? _loc12_.getBounds(param2).bottom : _loc5_.top;
            _loc7_ = _loc5_.bottom;
            for each(var n:String in ["endTxt","buyBtn"])
            {
               _loc12_ = gjNsChild(param1,n) as DisplayObject;
               if(_loc12_ != null)
               {
                  _loc13_ = _loc12_.getBounds(param2);
                  if(_loc13_.top > _loc6_ && _loc13_.top < _loc7_)
                  {
                     _loc7_ = _loc13_.top;
                  }
               }
            }
            _loc8_ = Math.min((_loc7_ - _loc6_) * 0.86,_loc5_.width * 0.8 / (_loc4_ + 0.12 * (_loc4_ - 1)));
         }
         catch(e:Error)
         {
            _loc8_ = NaN;
         }
         if(_loc4_ < 1 || isNaN(_loc8_) || _loc8_ < 110)
         {
            gjNsRewards(param2,param3,105,3);
            return;
         }
         while(param2.numChildren > 0)
         {
            param2.removeChildAt(0);
         }
         _loc9_ = _loc8_ * 0.12;
         for(_loc10_ = 0; _loc10_ < _loc4_; _loc10_++)
         {
            _loc11_ = new MovieClip();
            _loc11_.name = "gjDeal_" + _loc10_;
            _loc11_.graphics.beginFill(0,0.25);
            _loc11_.graphics.drawRoundRect(0,0,_loc8_,_loc8_,_loc8_ * 0.12,_loc8_ * 0.12);
            _loc11_.graphics.endFill();
            _loc11_.x = _loc5_.x + (_loc5_.width - (_loc4_ * _loc8_ + (_loc4_ - 1) * _loc9_)) / 2 + _loc10_ * (_loc8_ + _loc9_);
            _loc11_.y = _loc6_ + (_loc7_ - _loc6_ - _loc8_) / 2;
            param2.addChild(_loc11_);
            gjUiIcon({
               "code":String(param3[_loc10_].id),
               "n":int(param3[_loc10_].count)
            },_loc11_,_loc8_);
            gjNsJutsuOn(_loc11_,String(param3[_loc10_].id),param3[_loc10_].name != null ? String(param3[_loc10_].name) : null);
         }
      }

      // ---- GENJUTSU: a jutsu or item that tells what it is. Players asked to see a jutsu before
      // buying it: a hover shows the game's own tooltip (name, level, damage, CP, cooldown, what it
      // does), a click on a jutsu plays it in Ninja Sage's Skill Preview popup (gjNsSkillPopup).
      // The hover area is a clear clip on top of the icon in its parent: Ninja Sage's icon art
      // does not pass the mouse on to the picture inside it (the tooltip there never came up).
      private static var gjNsJutsuOf:Dictionary = new Dictionary(true);

      private static function gjNsJutsuOn(param1:*, param2:String, param3:String = null) : void
      {
         var _loc4_:DisplayObject = param1 as DisplayObject;
         var _loc5_:DisplayObjectContainer = _loc4_ != null ? _loc4_.parent : null;
         var _loc6_:MovieClip = null;
         var _loc7_:Rectangle = null;
         var _loc8_:String = null;
         if(_loc5_ == null || param2 == null || param2 == "" || param2 == "null")
         {
            return;
         }
         _loc6_ = _loc5_.getChildByName("gjTip_" + _loc4_.name) as MovieClip;
         if(_loc6_ == null)
         {
            _loc6_ = new MovieClip();
            _loc6_.name = "gjTip_" + _loc4_.name;
            _loc7_ = _loc4_.getBounds(_loc5_);
            _loc6_.graphics.beginFill(0,0);
            _loc6_.graphics.drawRect(_loc7_.x,_loc7_.y,_loc7_.width,_loc7_.height);
            _loc6_.graphics.endFill();
            _loc6_.addEventListener(MouseEvent.CLICK,gjNsJutsuClick);
         }
         _loc5_.addChild(_loc6_);
         _loc6_.visible = _loc4_.visible;
         _loc8_ = gjNsTipText(param2,param3);
         if(param2.indexOf("skill") == 0)
         {
            gjNsJutsuOf[_loc6_] = param2;
            _loc6_.buttonMode = true;
            _loc6_.useHandCursor = true;
            if(_loc8_ != null)
            {
               _loc8_ += "<br><br><font color='#FFCC00'>Click to see this jutsu in action.</font>";
            }
         }
         else
         {
            delete gjNsJutsuOf[_loc6_];
            _loc6_.buttonMode = false;
         }
         if(_loc8_ != null)
         {
            Main.showDynamicTooltip(_loc6_,"<font size='14'>" + _loc8_ + "</font>");
         }
      }

      // the game's own tooltip of an item (TooltipData, as Toolkit.getDisplayData builds it) without
      // loading its pictures again; its name when the game has none
      private static function gjNsTipText(param1:String, param2:String = null) : String
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:Object = null;
         try
         {
            if(param1.indexOf("skill") == 0)
            {
               _loc4_ = TooltipData.TOOLTIP_TYPE_SKILL;
            }
            else if(param1.indexOf("wpn") == 0)
            {
               _loc4_ = TooltipData.TOOLTIP_TYPE_WEAPON;
            }
            else if(param1.indexOf("set") == 0)
            {
               _loc4_ = TooltipData.TOOLTIP_TYPE_CLOTHING;
            }
            else if(param1.indexOf("back") == 0)
            {
               _loc4_ = TooltipData.TOOLTIP_TYPE_BACKITEM;
            }
            else if(param1.indexOf("acsy") == 0)
            {
               _loc4_ = TooltipData.TOOLTIP_TYPE_ACCESSORY;
            }
            else if(param1.indexOf("hair") == 0)
            {
               _loc4_ = TooltipData.TOOLTIP_TYPE_HAIR;
            }
            if(_loc4_ != null)
            {
               _loc3_ = TooltipData.getItemTooltip(_loc4_,param1);
            }
            else if(param1.indexOf("pet") == 0)
            {
               _loc5_ = Central.main.PET_DATA.find(param1);
               if(_loc5_ != null)
               {
                  _loc3_ = "<b>" + String(_loc5_.name) + "</b><br>(Pet)" + (_loc5_.description != null ? "<br><br>" + String(_loc5_.description) : "");
               }
            }
            else
            {
               // items, materials, essences: a small icon only
               _loc5_ = Toolkit.getDisplayData(param1);
               _loc3_ = _loc5_ != null && _loc5_.tooltip != null ? String(_loc5_.tooltip) : null;
            }
         }
         catch(e:Error)
         {
            _loc3_ = null;
         }
         if(_loc3_ == null || _loc3_ == "" || _loc3_ == "null")
         {
            _loc3_ = param2 != null && param2 != "" ? "<b>" + param2 + "</b>" : null;
         }
         return _loc3_;
      }

      // a slot left empty: its hover area goes with it
      private static function gjNsJutsuOff(param1:*) : void
      {
         var _loc2_:DisplayObject = param1 as DisplayObject;
         var _loc3_:DisplayObject = _loc2_ != null && _loc2_.parent != null ? _loc2_.parent.getChildByName("gjTip_" + _loc2_.name) : null;
         if(_loc3_ != null)
         {
            _loc3_.visible = false;
         }
      }

      private static function gjNsJutsuClick(param1:MouseEvent) : void
      {
         var _loc2_:String = gjNsJutsuOf[param1.currentTarget] as String;
         if(_loc2_ != null)
         {
            gjNsSkillPopup(_loc2_);
         }
      }

      // Ninja Sage's Skill Preview popup over any screen: its art comes from the Encyclopedia's jutsu
      // screen (loaded once, then kept), the jutsu plays with the ninja's own look (gjNsJutsuPreview)
      private static var gjNsPopLayer:Sprite = null;

      private static var gjNsPopArt:MovieClip = null;

      private static var gjNsPopLoader:Loader = null;

      private static var gjNsPopCode:String = null;

      private static var gjNsPopWait:int = 0;

      private static function gjNsSkillPopup(param1:String) : void
      {
         var _loc2_:MovieClip = Main.getMainMc();
         if(_loc2_ == null || param1 == null)
         {
            return;
         }
         gjNsSkillPopupClose();
         gjNsPopCode = param1;
         gjNsPopLayer = new Sprite();
         gjNsPopLayer.graphics.beginFill(0,0.55);
         gjNsPopLayer.graphics.drawRect(0,0,960,GJ_STAGE_H);
         gjNsPopLayer.graphics.endFill();
         _loc2_.addChild(gjNsPopLayer);
         gjBelowConfirmation(gjNsPopLayer);
         if(gjNsPopArt != null)
         {
            gjNsSkillPopupShow();
            return;
         }
         if(gjNsPopLoader == null)
         {
            gjNsPopLoader = new Loader();
            gjNsPopLoader.contentLoaderInfo.addEventListener(Event.COMPLETE,gjNsSkillPopupLoaded);
            gjNsPopLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,gjNsSkillPopupFailed);
            gjNsPopLoader.load(new URLRequest(gjAsset("gj/ns/Encyclopedia_Skills.swf")));
         }
         else if(gjNsPopLoader.content != null)
         {
            gjNsPopWait = 0;
            gjNsPopLayer.addEventListener(Event.ENTER_FRAME,gjNsSkillPopupFrame);
         }
         // on the display list while it loads (unseen): the art's timeline is built once it is shown
         gjNsPopLoader.alpha = 0;
         gjNsPopLayer.addChild(gjNsPopLoader);
      }

      private static function gjNsSkillPopupLoaded(param1:Event) : void
      {
         try
         {
            if(LoaderInfo(param1.target).applicationDomain.hasDefinition("privatePkg.___LayerProp___"))
            {
               gjNsNoLayerPropsIn(DisplayObjectContainer(LoaderInfo(param1.target).content));
            }
         }
         catch(e:Error)
         {
         }
         if(gjNsPopLayer != null)
         {
            gjNsPopWait = 0;
            gjNsPopLayer.addEventListener(Event.ENTER_FRAME,gjNsSkillPopupFrame);
         }
      }

      private static function gjNsSkillPopupFrame(param1:Event) : void
      {
         var _loc2_:MovieClip = gjNsPopLoader != null ? gjNsPopLoader.content as MovieClip : null;
         var _loc3_:MovieClip = _loc2_ != null ? gjNsChild(_loc2_,"preview") as MovieClip : null;
         if(_loc3_ == null && ++gjNsPopWait < 60)
         {
            return;
         }
         Sprite(param1.currentTarget).removeEventListener(Event.ENTER_FRAME,gjNsSkillPopupFrame);
         if(_loc3_ == null)
         {
            gjNsSkillPopupFailed();
            return;
         }
         if(_loc3_.parent != null)
         {
            _loc3_.parent.removeChild(_loc3_);
         }
         gjNsPopArt = _loc3_;
         if(gjNsPopLoader.parent != null)
         {
            gjNsPopLoader.parent.removeChild(gjNsPopLoader);
         }
         gjNsSkillPopupShow();
      }

      // the art is drawn for Ninja Sage's 1920 x 1080 stage: that stage fitted to ours, as the
      // Encyclopedia shows it (gjNsScreenFitStage)
      private static function gjNsSkillPopupShow() : void
      {
         var _loc1_:Number = Math.min(950 / 1920,(GJ_STAGE_H - 10) / 1080);
         var _loc2_:Sprite = null;
         if(gjNsPopLayer == null || gjNsPopArt == null || gjNsPopCode == null)
         {
            return;
         }
         _loc2_ = new Sprite();
         _loc2_.scaleX = _loc1_;
         _loc2_.scaleY = _loc1_;
         _loc2_.x = (960 - 1920 * _loc1_) / 2;
         _loc2_.y = (GJ_STAGE_H - 1080 * _loc1_) / 2;
         gjNsPopLayer.addChild(_loc2_);
         _loc2_.addChild(gjNsPopArt);
         gjNsPopArt.visible = true;
         gjNsButton(gjNsChild(gjNsPopArt,"exitBtn"),gjNsSkillPopupClose);
         gjNsButton(gjNsChild(gjNsPopArt,"replayBtn"),gjNsJutsuReplay);
         gjNsJutsuPreview(gjNsChild(gjNsPopArt,"skillMc") as DisplayObjectContainer,gjNsPopCode,gjNsJutsuPreviewBox(gjNsPopArt));
      }

      private static function gjNsSkillPopupFailed(... rest) : void
      {
         gjNsSkillPopupClose();
         gjNsInfo("This jutsu has no preview.");
      }

      private static function gjNsSkillPopupClose(... rest) : void
      {
         if(gjNsPopLayer == null)
         {
            return;
         }
         gjNsJutsuPreviewStop();
         gjNsPopLayer.removeEventListener(Event.ENTER_FRAME,gjNsSkillPopupFrame);
         if(gjNsPopArt != null && gjNsPopArt.parent != null)
         {
            gjNsPopArt.parent.removeChild(gjNsPopArt);
         }
         if(gjNsPopLoader != null && gjNsPopLoader.parent != null)
         {
            gjNsPopLoader.parent.removeChild(gjNsPopLoader);
         }
         if(gjNsPopLayer.parent != null)
         {
            gjNsPopLayer.parent.removeChild(gjNsPopLayer);
         }
         gjNsPopLayer = null;
         gjNsPopCode = null;
      }

      // GENJUTSU: windows drawn from server data (GjUi.open / GjUi.act, server App\Game\Ui): the
      // Events window and the Ninja Sage systems the 3.3 client has no panel for. The server sends
      // title, tabs, cards (icons, title, text, button) and a bottom row of buttons; a button sends
      // its action back, or is handled here when it starts with "@" (@open, @side, @deals).
      private static const GJ_UI_W:int = 700;
      private static const GJ_UI_H:int = 440;
      private static var gjUiWin:Sprite = null;
      private static var gjUiBody:Sprite = null;
      private static var gjUiTitle:TextField = null;
      private static var gjUiInfo:TextField = null;
      private static var gjUiStats:TextField = null;
      private static var gjUiTime:TextField = null;
      private static var gjUiOpen:Boolean = false;
      private static var gjUiKey:String = "";
      private static var gjUiData:Object = null;
      private static var gjUiPage:int = 0;
      private static var gjUiEndsAt:int = 0;
      private static var gjUiBusy:Boolean = false;
      private static var gjUiAlert:Boolean = false;

      public static function gjUiShow(param1:String, param2:String = "") : void
      {
         if(gjUiBusy)
         {
            return;
         }
         if(param1 != gjUiKey)
         {
            gjUiPage = 0;
         }
         gjUiKey = param1;
         gjUiBuild();
         gjUiBusy = true;
         Main.amfClient.service("GjUi.open",[Account.getAccountSessionKey(),param1,param2],gjUiOnPanel);
      }

      // GENJUTSU: the "Ends in:" line of an event panel, from the calendar run it was opened for
      // (empty when unknown): for panels whose own line carries a date of another year
      public static function gjEndsLine() : String
      {
         return gjOfferEnds != null ? "Ends in: " + gjOfferEnds : "";
      }

      // the window over a 3.3 panel (packages of event screens whose popup no archive kept:
      // server App\Game\Ui\Panels\EventPackages): shown while that panel is open too
      private static var gjUiOverPanel:Boolean = false;

      public static function gjUiOver(param1:String, param2:String = "") : void
      {
         gjUiOverPanel = true;
         gjUiShow(param1,param2);
      }

      public static function gjUiClose() : void
      {
         gjUiAskClose();
         gjUiOpen = false;
         gjUiOverPanel = false;
         gjUiPlace();
      }

      private static function gjUiOnPanel(param1:Object) : void
      {
         gjUiBusy = false;
         if(param1 == null || String(param1.status) != "1")
         {
            Main.showInfo(param1 != null && param1.error ? String(param1.error) : "This is not available right now.");
            return;
         }
         if(gjDealsOpen)
         {
            gjDealsToggle();
         }
         gjUiOpen = true;
         gjUiSet(param1.panel);
      }

      private static function gjUiSet(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         if(param1 == null)
         {
            return;
         }
         if(gjUiData != null && String(gjUiData.tab) != String(param1.tab))
         {
            gjUiPage = 0;
         }
         gjUiData = param1;
         gjUiEndsAt = int(param1.ends) > 0 ? getTimer() + int(param1.ends) * 1000 : 0;
         gjUiTitle.text = String(param1.title);
         gjUiInfo.text = param1.info != null ? String(param1.info) : "";
         gjUiStats.text = param1.stats != null ? String(param1.stats) : "";
         gjUiStats.x = GJ_UI_W - 52 - gjUiStats.width;
         // the Events window tells the menu button whether something waits there
         if(String(param1.key) == "hub")
         {
            gjUiAlert = false;
            if(param1.cards is Array)
            {
               for(_loc2_ = 0; _loc2_ < param1.cards.length; _loc2_++)
               {
                  _loc3_ = param1.cards[_loc2_];
                  if(_loc3_ != null && String(_loc3_.badge) == "new")
                  {
                     gjUiAlert = true;
                  }
               }
            }
         }
         gjUiRender();
         gjUiPlace();
      }

      private static function gjUiPlace() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:int = 0;
         if(gjUiWin == null)
         {
            return;
         }
         if(gjUiOpen && _loc1_ != null && (Main.checkGameStatus() == Timeline.MAP || gjUiOverPanel && Main.checkGameStatus() == Timeline.PANEL))
         {
            if(gjUiWin.parent != _loc1_)
            {
               _loc1_.addChild(gjUiWin);
            }
            gjBelowConfirmation(gjUiWin);
            gjUiWin.x = int((960 - GJ_UI_W) / 2);
            gjUiWin.y = int((GJ_STAGE_H - GJ_UI_H) / 2) - 10;
            gjUiWin.visible = true;
            if(gjUiEndsAt > 0)
            {
               _loc2_ = Math.max(0,int((gjUiEndsAt - getTimer()) / 1000));
               gjUiTime.text = "Ends in " + (_loc2_ >= 86400 ? int(_loc2_ / 86400) + "d " : "") + int(_loc2_ % 86400 / 3600) + "h " + int(_loc2_ % 3600 / 60) + "m";
            }
            else
            {
               gjUiTime.text = "";
            }
            gjUiTime.x = gjUiTitle.x + gjUiTitle.width + 14;
            // the stats go on the title line when they fit, else on the line under it (right)
            gjUiStats.y = gjUiTime.x + gjUiTime.width + 12 > gjUiStats.x ? 44 : 18;
         }
         else
         {
            gjUiWin.visible = false;
            if(Main.checkGameStatus() != Timeline.MAP)
            {
               gjUiOpen = false;
               // (over a panel the window may still be on its way from the server)
               if(Main.checkGameStatus() != Timeline.PANEL)
               {
                  gjUiOverPanel = false;
               }
            }
         }
      }

      private static function gjUiBuild() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Loader = null;
         if(gjUiWin != null)
         {
            return;
         }
         gjUiWin = new Sprite();
         _loc1_ = gjUiWin;
         _loc1_.graphics.lineStyle(3,1971468,1);
         _loc1_.graphics.beginFill(7029814,0.97);
         _loc1_.graphics.drawRoundRect(0,0,GJ_UI_W,GJ_UI_H,18,18);
         _loc1_.graphics.endFill();
         _loc1_.graphics.lineStyle(1,11834960,0.8);
         _loc1_.graphics.drawRoundRect(5,5,GJ_UI_W - 10,GJ_UI_H - 10,14,14);
         gjUiTitle = gjChatLabel("",20,16766720,true);
         gjUiTitle.filters = [new GlowFilter(2759716,1,4,4,6)];
         gjUiTitle.x = 18;
         gjUiTitle.y = 10;
         _loc1_.addChild(gjUiTitle);
         gjUiTime = gjChatLabel("",12,14402464);
         gjUiTime.y = 18;
         _loc1_.addChild(gjUiTime);
         gjUiStats = gjChatLabel("",12,16774368,true);
         gjUiStats.y = 18;
         _loc1_.addChild(gjUiStats);
         gjUiInfo = gjChatLabel("",11,15259306);
         gjUiInfo.x = 20;
         gjUiInfo.y = 44;
         _loc1_.addChild(gjUiInfo);
         _loc2_ = new Sprite();
         _loc3_ = new Loader();
         _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param1:Event):void
         {
            if(_loc3_.content is Bitmap)
            {
               Bitmap(_loc3_.content).smoothing = true;
            }
            _loc3_.width = 28;
            _loc3_.height = 28;
         });
         _loc3_.load(new URLRequest(gjAsset("gj/icons/close.png")));
         _loc2_.addChild(_loc3_);
         _loc2_.x = GJ_UI_W - 38;
         _loc2_.y = 9;
         _loc2_.buttonMode = true;
         _loc2_.mouseChildren = false;
         _loc2_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            gjUiClose();
         });
         _loc1_.addChild(_loc2_);
         gjUiBody = new Sprite();
         _loc1_.addChild(gjUiBody);
      }

      private static function gjUiRender() : void
      {
         var _loc1_:Array = gjUiData.cards is Array ? gjUiData.cards : [];
         var _loc2_:Array = gjUiData.tabs is Array ? gjUiData.tabs : [];
         var _loc3_:Array = gjUiData.actions is Array ? gjUiData.actions : [];
         var _loc4_:int = Math.max(2,Math.min(6,int(gjUiData.cols) > 0 ? int(gjUiData.cols) : 4));
         var _loc5_:int = _loc4_ * 2;
         var _loc6_:int = Math.max(1,Math.ceil(_loc1_.length / _loc5_));
         var _loc7_:Number = 66;
         var _loc8_:Number = GJ_UI_H - (_loc3_.length > 0 || _loc6_ > 1 ? 50 : 14);
         var _loc9_:Number = 0;
         var _loc10_:Number = 0;
         var _loc11_:int = 0;
         var _loc12_:Sprite = null;
         var _loc13_:Number = 0;
         var _loc14_:TextField = null;
         while(gjUiBody.numChildren > 0)
         {
            gjUiBody.removeChildAt(0);
         }
         gjUiPage = Math.max(0,Math.min(gjUiPage,_loc6_ - 1));
         // tabs
         if(_loc2_.length > 0)
         {
            for(_loc11_ = 0; _loc11_ < _loc2_.length; _loc11_++)
            {
               _loc12_ = gjUiTabButton(_loc2_[_loc11_],String(_loc2_[_loc11_].id) == String(gjUiData.tab));
               _loc12_.x = 18 + _loc11_ * 124;
               _loc12_.y = 64;
               gjUiBody.addChild(_loc12_);
            }
            _loc7_ = 96;
         }
         // cards: two rows a page
         _loc9_ = (GJ_UI_W - 28 - (_loc4_ - 1) * 8) / _loc4_;
         _loc10_ = (_loc8_ - _loc7_ - 8) / 2;
         if(_loc1_.length == 0)
         {
            _loc14_ = gjChatLabel("Nothing here yet.",14,16774368);
            _loc14_.x = (GJ_UI_W - _loc14_.width) / 2;
            _loc14_.y = _loc7_ + 60;
            gjUiBody.addChild(_loc14_);
         }
         for(_loc11_ = gjUiPage * _loc5_; _loc11_ < _loc1_.length && _loc11_ < (gjUiPage + 1) * _loc5_; _loc11_++)
         {
            _loc12_ = gjUiCard(_loc1_[_loc11_],_loc9_,_loc10_);
            _loc12_.x = 14 + (_loc11_ % _loc5_) % _loc4_ * (_loc9_ + 8);
            _loc12_.y = _loc7_ + int((_loc11_ % _loc5_) / _loc4_) * (_loc10_ + 8);
            gjUiBody.addChild(_loc12_);
         }
         // bottom row: page arrows and the panel's buttons
         if(_loc6_ > 1)
         {
            _loc12_ = gjChatButton("<",36,28,function(param1:MouseEvent):void
            {
               gjUiPage = (gjUiPage + _loc6_ - 1) % _loc6_;
               gjUiRender();
            },9211020);
            _loc12_.x = 16;
            _loc12_.y = GJ_UI_H - 42;
            gjUiBody.addChild(_loc12_);
            _loc12_ = gjChatButton(">",36,28,function(param1:MouseEvent):void
            {
               gjUiPage = (gjUiPage + 1) % _loc6_;
               gjUiRender();
            },9211020);
            _loc12_.x = GJ_UI_W - 52;
            _loc12_.y = GJ_UI_H - 42;
            gjUiBody.addChild(_loc12_);
            _loc14_ = gjChatLabel(gjUiPage + 1 + " / " + _loc6_,11,15259306);
            _loc14_.x = 58;
            _loc14_.y = GJ_UI_H - 36;
            gjUiBody.addChild(_loc14_);
         }
         _loc13_ = 0;
         var _loc15_:Array = [];
         for(_loc11_ = 0; _loc11_ < _loc3_.length; _loc11_++)
         {
            _loc12_ = gjUiButton(_loc3_[_loc11_],0,30);
            _loc15_.push(_loc12_);
            _loc13_ += _loc12_.width + (_loc11_ > 0 ? 10 : 0);
         }
         _loc9_ = (GJ_UI_W - _loc13_) / 2;
         for(_loc11_ = 0; _loc11_ < _loc15_.length; _loc11_++)
         {
            _loc15_[_loc11_].x = _loc9_;
            _loc15_[_loc11_].y = GJ_UI_H - 43;
            gjUiBody.addChild(_loc15_[_loc11_]);
            _loc9_ += _loc15_[_loc11_].width + 10;
         }
      }

      private static function gjUiTabButton(param1:Object, param2:Boolean) : Sprite
      {
         var _loc3_:String = String(param1.id);
         var _loc4_:Sprite = gjChatButton(String(param1.label),116,26,function(param1:MouseEvent):void
         {
            gjUiShow(gjUiKey,_loc3_);
         },param2 ? 15769662 : 9211020);
         return _loc4_;
      }

      private static function gjUiColor(param1:String) : uint
      {
         switch(param1)
         {
            case "gold":
               return 15769662;
            case "blue":
               return 3050327;
            case "grey":
               return 9211020;
            default:
               return 3785540;
         }
      }

      // A button of the server's data: {label, action, arg, confirm, color}; width 0 = fit the label.
      private static function gjUiButton(param1:Object, param2:Number, param3:Number) : Sprite
      {
         var _loc4_:Object = param1;
         var _loc5_:Boolean = String(param1.action) != "";
         var _loc6_:Number = param2;
         var _loc7_:TextField = null;
         var _loc8_:Sprite = null;
         if(_loc6_ <= 0)
         {
            _loc7_ = gjChatLabel(String(param1.label),13,0,true);
            _loc6_ = Math.max(110,_loc7_.width + 26);
         }
         _loc8_ = gjChatButton(String(param1.label),_loc6_,param3,function(param1:MouseEvent):void
         {
            gjUiPress(_loc4_);
         },_loc5_ ? gjUiColor(String(param1.color)) : 9211020);
         if(!_loc5_)
         {
            _loc8_.buttonMode = false;
         }
         return _loc8_;
      }

      private static function gjUiPress(param1:Object) : void
      {
         var _loc2_:Object = param1;
         var _loc3_:String = String(param1.action);
         var _loc4_:Object = null;
         if(_loc3_ == "" || gjUiBusy)
         {
            return;
         }
         if(_loc3_ == "@open")
         {
            gjUiShow(String(param1.arg));
            return;
         }
         if(_loc3_ == "@deals")
         {
            gjUiClose();
            gjNsSpecialDeals();
            return;
         }
         if(_loc3_ == "@side")
         {
            _loc4_ = gjSide(String(param1.arg));
            gjUiClose();
            if(_loc4_ != null)
            {
               gjOpenSide(_loc4_);
            }
            return;
         }
         if(_loc3_ == "@pay")
         {
            // the Store, for tokens
            gjUiClose();
            gjPay();
            return;
         }
         if(param1.ask != null)
         {
            gjUiAsk(param1);
            return;
         }
         if(String(param1.confirm) != "")
         {
            Main.showConfirmation(String(param1.confirm),function(... rest):void
            {
               gjUiSend(_loc2_);
            },gjDealsNothing);
            return;
         }
         gjUiSend(param1);
      }

      // A number the player types for a button of the server's data ({ask: {text, min, max, value}}): the
      // button is sent with "arg-number" (the number alone when it has no arg). A box over the window.
      private static var gjUiAskBox:Sprite = null;

      private static function gjUiAsk(param1:Object) : void
      {
         var _loc2_:Object = param1;
         var _loc3_:Object = param1.ask;
         var _loc4_:int = int(_loc3_.min);
         var _loc5_:int = Math.max(_loc4_,int(_loc3_.max));
         var _loc6_:Sprite = new Sprite();
         var _loc7_:TextField = gjChatLabel(String(_loc3_.text),13,16774368,true);
         var _loc8_:Sprite = new Sprite();
         var _loc9_:TextField = new TextField();
         var _loc10_:TextField = gjChatLabel(_loc4_ + " to " + _loc5_,11,15259306);
         var _loc11_:Sprite = null;
         var _loc12_:Function = null;
         gjUiAskClose();
         if(gjUiWin == null)
         {
            return;
         }
         _loc6_.graphics.beginFill(0,0.5);
         _loc6_.graphics.drawRoundRect(0,0,GJ_UI_W,GJ_UI_H,18,18);
         _loc6_.graphics.endFill();
         _loc6_.graphics.lineStyle(3,1971468,1);
         _loc6_.graphics.beginFill(7029814,1);
         _loc6_.graphics.drawRoundRect(GJ_UI_W / 2 - 190,GJ_UI_H / 2 - 90,380,180,16,16);
         _loc6_.graphics.endFill();
         _loc6_.graphics.lineStyle(1,11834960,0.8);
         _loc6_.graphics.drawRoundRect(GJ_UI_W / 2 - 185,GJ_UI_H / 2 - 85,370,170,12,12);
         _loc7_.autoSize = "none";
         _loc7_.wordWrap = true;
         _loc7_.multiline = true;
         _loc7_.width = 340;
         _loc7_.height = 40;
         _loc7_.x = GJ_UI_W / 2 - 170;
         _loc7_.y = GJ_UI_H / 2 - 74;
         _loc6_.addChild(_loc7_);
         // the number box (the chat's input look); keys stay in it
         _loc8_.graphics.lineStyle(1.5,2759716,1);
         _loc8_.graphics.beginFill(16774372,1);
         _loc8_.graphics.drawRoundRect(0,0,160,30,10,10);
         _loc8_.graphics.endFill();
         _loc8_.x = GJ_UI_W / 2 - 80;
         _loc8_.y = GJ_UI_H / 2 - 26;
         _loc6_.addChild(_loc8_);
         _loc9_.type = TextFieldType.INPUT;
         _loc9_.defaultTextFormat = new TextFormat("Verdana",15,3155480,true,null,null,null,null,"center");
         _loc9_.restrict = "0-9";
         _loc9_.maxChars = String(_loc5_).length;
         _loc9_.x = _loc8_.x + 6;
         _loc9_.y = _loc8_.y + 4;
         _loc9_.width = 148;
         _loc9_.height = 24;
         _loc9_.text = String(int(_loc3_.value) > 0 ? int(_loc3_.value) : _loc4_);
         _loc6_.addChild(_loc9_);
         _loc10_.x = GJ_UI_W / 2 - _loc10_.width / 2;
         _loc10_.y = GJ_UI_H / 2 + 8;
         _loc6_.addChild(_loc10_);
         _loc12_ = function(... rest):void
         {
            var _loc13_:int = int(_loc9_.text);
            var _loc14_:Object = null;
            if(_loc13_ < _loc4_ || _loc13_ > _loc5_)
            {
               _loc10_.textColor = 16742263;
               return;
            }
            gjUiAskClose();
            _loc14_ = {"action":_loc2_.action,"arg":(_loc2_.arg != null && String(_loc2_.arg) != "" ? String(_loc2_.arg) + "-" : "") + _loc13_,"confirm":(_loc2_.confirm != null ? String(_loc2_.confirm) : "")};
            if(String(_loc14_.confirm) != "")
            {
               Main.showConfirmation(String(_loc14_.confirm),function(... rest):void
               {
                  gjUiSend(_loc14_);
               },gjDealsNothing);
               return;
            }
            gjUiSend(_loc14_);
         };
         _loc9_.addEventListener(KeyboardEvent.KEY_DOWN,function(param1:KeyboardEvent):void
         {
            param1.stopPropagation();
            if(param1.keyCode == Keyboard.ENTER)
            {
               _loc12_();
            }
         });
         _loc11_ = gjChatButton(String(_loc2_.label),120,32,_loc12_,3785540);
         _loc11_.x = GJ_UI_W / 2 - 130;
         _loc11_.y = GJ_UI_H / 2 + 38;
         _loc6_.addChild(_loc11_);
         _loc11_ = gjChatButton("Cancel",120,32,function(param1:MouseEvent):void
         {
            gjUiAskClose();
         },9211020);
         _loc11_.x = GJ_UI_W / 2 + 10;
         _loc11_.y = GJ_UI_H / 2 + 38;
         _loc6_.addChild(_loc11_);
         gjUiAskBox = _loc6_;
         gjUiWin.addChild(_loc6_);
         if(gjUiWin.stage != null)
         {
            gjUiWin.stage.focus = _loc9_;
            _loc9_.setSelection(0,_loc9_.text.length);
         }
      }

      private static function gjUiAskClose() : void
      {
         if(gjUiAskBox != null && gjUiAskBox.parent != null)
         {
            gjUiAskBox.parent.removeChild(gjUiAskBox);
         }
         gjUiAskBox = null;
      }

      private static function gjUiSend(param1:Object) : void
      {
         var _loc2_:String = String(param1.action);
         var _loc3_:String = param1.arg != null ? String(param1.arg) : "";
         if(gjUiBusy)
         {
            return;
         }
         gjUiBusy = true;
         Main.amfClient.service("GjUi.act",[Account.getAccountSessionKey(),gjUiKey,_loc2_,_loc3_,Main.getHash(gjUiKey + _loc2_ + _loc3_),String(gjUiData.tab)],gjUiOnAct);
      }

      private static function gjUiOnAct(param1:Object) : void
      {
         gjUiBusy = false;
         if(param1 == null || String(param1.status) != "1")
         {
            Main.showInfo(param1 != null && param1.error ? String(param1.error) : "That did not go through. Please try again.");
            return;
         }
         if(param1.update_inventory != null)
         {
            Main.validateAmfResponse(param1);
            if(param1.update_inventory.add_item_id is Array && param1.update_inventory.add_item_id.length > 0)
            {
               gjSndReward();
            }
         }
         if(param1.message != null && String(param1.message) != "")
         {
            Main.showInfo(String(param1.message));
         }
         if(param1.battle != null)
         {
            gjUiBattle(param1.battle);
            return;
         }
         gjUiSet(param1.panel);
      }

      // ---- damage battles (Ramadhan; Ninja Sage Battle.showTotalDamageHint, AgilityBarManager
      // player_turns): the ninja alone, a number of turns, then the battle ends as a win. The damage
      // done shows on the way; the server counts it from 3.3's own battle log ----
      private static var gjTurnLimit:int = 0;

      private static var gjTurnsUsed:int = 0;

      private static var gjTurnHint:Sprite = null;

      private static var gjSoloParty:Array = null;

      private static var gjTurnsDone:Boolean = false;

      // the damage done so far and each foe's HP at the last look (gjTurnDamage)
      private static var gjTurnDealt:int = 0;

      private static var gjTurnHp:Array = null;

      // gjUiBattle: the battle's turns ("turns") and the recruited party left out ("solo")
      private static function gjDamageBattle(param1:Object) : void
      {
         gjTurnLimit = int(param1.turns);
         gjTurnsUsed = 0;
         gjTurnsDone = false;
         gjTurnDealt = 0;
         gjTurnHp = null;
         if(param1.solo == true && gjSoloParty == null)
         {
            gjSoloParty = Main.partyNpc;
            Main.partyNpc = [];
         }
      }

      // the party back and the hint gone (any other battle, the map shown again)
      private static function gjDamageBattleEnd() : void
      {
         if(gjTurnLimit > 0)
         {
            Main.eventBattleMethod = "";
         }
         gjTurnLimit = 0;
         if(gjSoloParty != null)
         {
            Main.partyNpc = gjSoloParty;
            gjSoloParty = null;
         }
         gjTurnHintHide();
      }

      // the damage done: every HP drop of the foes since the last look adds up and a rise does not, so
      // a foe that heals (the crew war Minotaur's regeneration) does not take it back, as Ninja Sage
      // counts it (Battle.addToTotalDamageDoneToEnemies)
      private static function gjTurnDamage() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         try
         {
            if(gjTurnHp == null)
            {
               gjTurnHp = [];
            }
            for each(var e:* in Battle.enemyArr)
            {
               _loc2_ = Math.max(0,int(e.hp));
               _loc3_ = gjTurnHp.length > _loc1_ && gjTurnHp[_loc1_] != null ? int(gjTurnHp[_loc1_]) : int(e.maxHP);
               if(_loc2_ < _loc3_)
               {
                  gjTurnDealt += _loc3_ - _loc2_;
               }
               gjTurnHp[_loc1_] = _loc2_;
               _loc1_++;
            }
         }
         catch(err:Error)
         {
         }
         return gjTurnDealt;
      }

      // Battle.isBattleWin (hook, after every action): the damage so far goes with the result
      // (Battle's event array, field 0: ItemDAO.getBossReward, signed); once the turns are over the
      // battle is won. Ninja Sage plays the enemy's death then.
      public static function gjTurnsOver() : Boolean
      {
         if(gjTurnLimit <= 0)
         {
            return false;
         }
         Main.eventBattleMethod = "gjdmg:" + gjTurnDamage();
         if(!gjTurnsDone)
         {
            gjTurnHintShow();
         }
         if(gjTurnsUsed < gjTurnLimit)
         {
            return false;
         }
         if(gjTurnsDone)
         {
            return true;
         }
         gjTurnsDone = true;
         try
         {
            for each(var e:* in Battle.enemyArr)
            {
               e.getActionBase().gotoAndPlay("dead");
            }
         }
         catch(err:Error)
         {
         }
         gjTurnHintShow();
         setTimeout(gjTurnHintHide,2500);
         return true;
      }

      private static function gjTurnHintHide() : void
      {
         if(gjTurnHint != null && gjTurnHint.parent != null)
         {
            gjTurnHint.parent.removeChild(gjTurnHint);
         }
         gjTurnHint = null;
      }

      // Battle.callBattleAction (gjNsAction): a turn of the ninja itself
      private static function gjTurnCount(param1:Object) : void
      {
         if(gjTurnLimit <= 0 || Main.getMainChar() == null || String(param1.charId) != String(Main.getMainChar().getCharacterId()))
         {
            return;
         }
         gjTurnsUsed++;
         gjTurnHintShow();
      }

      // "Total Damage" and the turns left, over the battle
      private static function gjTurnHintShow() : void
      {
         var _loc1_:int = gjTurnDamage();
         var _loc2_:TextField = null;
         var _loc3_:MovieClip = Main.getMainMc();
         if(gjTurnHint == null)
         {
            if(_loc3_ == null)
            {
               return;
            }
            gjTurnHint = new Sprite();
            gjTurnHint.mouseEnabled = false;
            gjTurnHint.mouseChildren = false;
            gjTurnHint.graphics.beginFill(0,0.55);
            gjTurnHint.graphics.drawRoundRect(0,0,260,54,16,16);
            gjTurnHint.graphics.endFill();
            _loc2_ = new TextField();
            _loc2_.name = "txt";
            _loc2_.width = 260;
            _loc2_.height = 54;
            _loc2_.selectable = false;
            _loc2_.defaultTextFormat = new TextFormat("Tahoma",15,16777215,true,null,null,null,null,"center");
            gjTurnHint.addChild(_loc2_);
            gjTurnHint.x = (960 - 260) / 2;
            gjTurnHint.y = 62;
            _loc3_.addChild(gjTurnHint);
         }
         TextField(gjTurnHint.getChildByName("txt")).text = "Total Damage: " + _loc1_ + "\n" + Math.max(0,gjTurnLimit - gjTurnsUsed) + " Turn remaining.";
      }

      // Ninja Sage's battle background of a mission (client/gj/ns/bg/mission_<n>.swf, its root clip
      // "BattleBG", 960 x 550 like 3.3's) handed to param2; null when it cannot load.
      private static function gjNsBattleBg(param1:String, param2:Function) : void
      {
         var ld:Loader = new Loader();
         var holder:Sprite = new Sprite();
         var tries:int = 0;
         var done:Boolean = false;
         var finish:Function = function(bg:MovieClip):void
         {
            if(done)
            {
               return;
            }
            done = true;
            holder.removeEventListener(Event.ENTER_FRAME,wait);
            if(bg != null && bg.parent != null)
            {
               bg.parent.removeChild(bg);
            }
            if(holder.parent != null)
            {
               holder.parent.removeChild(holder);
            }
            param2(bg);
         };
         var wait:Function = function(e:Event):void
         {
            var bg:MovieClip = gjNsChild(ld.content,"BattleBG") as MovieClip;
            if(bg != null || ++tries > 40)
            {
               finish(bg);
            }
         };
         ld.contentLoaderInfo.addEventListener(Event.COMPLETE,function(e:Event):void
         {
            holder.addEventListener(Event.ENTER_FRAME,wait);
         });
         ld.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(e:Event):void
         {
            finish(null);
         });
         // on the display list while it loads (hidden): the art's timeline is built once it is shown
         holder.alpha = 0;
         holder.addChild(ld);
         if(Main.getMainMc() != null)
         {
            Main.getMainMc().addChild(holder);
         }
         ld.load(new URLRequest(gjAsset(param1)));
      }

      // A battle the server started (an event battle: energy spent, BattleGuard on): the enemies
      // by id and a Hunting House background, or Ninja Sage's mission background "nsbg"; the
      // result goes to ItemDAO.getBossReward as for any boss battle (Battle.subType BOSS).
      private static function gjUiBattle(param1:Object) : void
      {
         var _loc2_:Array = [];
         var _loc3_:Object = null;
         var _loc4_:* = undefined;
         var _loc5_:int = int(param1.bg);
         var _loc9_:Object = param1.special;
         var _loc10_:String = param1.nsbg != null ? String(param1.nsbg) : "";
         if(_loc10_ != "" && param1.gjNsBg == null)
         {
            // Ninja Sage's background first (3.3's when it cannot load), then the battle as before
            gjNsBattleBg(_loc10_,function(param2:MovieClip):void
            {
               param1.gjNsBg = param2 != null ? param2 : false;
               gjUiBattle(param1);
            });
            return;
         }
         var _loc11_:* = param1.gjNsBg;
         var _loc12_:Object = param1.turns != null ? param1 : null;
         for each(_loc4_ in param1.enemies)
         {
            _loc3_ = Main.ENEMY_DATA.find(String(_loc4_));
            if(_loc3_ == null)
            {
               Main.showInfo("This enemy is not available.");
               return;
            }
            _loc2_.push(_loc3_);
         }
         if(_loc2_.length == 0)
         {
            return;
         }
         gjUiClose();
         Main.loadSwf(["swf/panels/hunting_house2.swf"],function(param1:Object, ... rest):void
         {
            var _loc2b_:MovieClip = null;
            var _loc6_:Array = [];
            var _loc7_:int = 0;
            try
            {
               _loc2b_ = new (MovieClip(param1["swf/panels/hunting_house2.swf"]).loaderInfo.applicationDomain.getDefinition("background" + _loc5_) as Class)() as MovieClip;
            }
            catch(e:Error)
            {
               _loc2b_ = null;
            }
            if(_loc10_ != "" && _loc11_ is MovieClip)
            {
               _loc2b_ = _loc11_;
            }
            for(_loc7_ = 0; _loc7_ < _loc2_.length; _loc7_++)
            {
               _loc6_.push(String(_loc2_[_loc7_].id));
            }
            Mission.clearMission();
            Main.isOldHunting = false;
            if(_loc12_ != null)
            {
               gjDamageBattle(_loc12_);
            }
            else
            {
               gjDamageBattleEnd();
            }
            Main.isVDay2017 = false;
            Main.isNewClanWar = false;
            Main.eventBattleMethod = "";
            // Dragon Hunt: 3.3's special-HP sealing battle (ConfirmationDoc "seal_hp"): the mode,
            // the capture range and the Seal Reel that seals (EasterFestival.sendBattleEvent)
            Main.battleModeSpecial = _loc9_ != null;
            Main.battleRuleArr = [];
            if(_loc9_ != null)
            {
               Main.battleModeSelected = String(_loc9_.mode);
               // Client: a Seal Reel used outside the range (Main.showPopupSealFail)
               Main.sealFailTitle = "The seal failed!";
               Main.sealFailHint = String(_loc9_.mode) == "difficult" ? "The dragon broke free. Weaken it further and try again." : "The dragon's HP was not between " + int(_loc9_.over) + "% and " + int(_loc9_.less) + "%. Bring it into the range and try again.";
               Main.battleRuleArr = [{
                  "attribute":"seal_gan",
                  "amount_over":int(_loc9_.over),
                  "amount_less":int(_loc9_.less)
               }];
               Battle.specialHpData = {
                  "display":true,
                  "textCatch":(String(_loc9_.mode) == "difficult" ? "Range hidden" : "Capture: " + int(_loc9_.over) + "% - " + int(_loc9_.less) + "%"),
                  "textRangeLess":0,
                  "textRangeOver":0,
                  "texthpTxt":"",
                  "canClick":true,
                  "textButton":"Capture_Capture now!",
                  "clickFn":gjDealsNothing,
                  "showConfirm":false,
                  "textShowConfirm":"Use",
                  "textShowConfirmDetailUse":"Seal the dragon with a Seal Reel?",
                  "textShowConfirmDetailBuy":"No Seal Reel left. Buy one and seal the dragon?",
                  "itemId":"item774",
                  "iconData":{},
                  "specialRate":1,
                  "showGlowBackground":false
               };
            }
            Battle.bossId = _loc6_.join(",");
            Battle.subType = 2; // BattleData.SUBTYPE_BOSS
            Battle.setBattleBg(_loc2b_);
            Main.setEnemy(_loc2_);
         });
      }

      // A card of the server's data: {items [{code, n}], title, text, button, badge}.
      private static function gjUiCard(param1:Object, param2:Number, param3:Number) : Sprite
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Array = param1.items is Array ? param1.items : [];
         var _loc6_:int = Math.min(4,_loc5_.length);
         var _loc7_:Number = Math.min(Math.min(56,param3 * 0.4),(param2 - 12 - (_loc6_ - 1) * 4) / Math.max(1,_loc6_));
         var _loc8_:int = 0;
         var _loc9_:Number = 0;
         var _loc10_:MovieClip = null;
         var _loc11_:TextField = null;
         var _loc12_:Sprite = null;
         var _loc13_:String = String(param1.badge);
         _loc4_.graphics.lineStyle(_loc13_ == "grand" ? 2.5 : 1.5,_loc13_ == "grand" ? 16766720 : 2759716,1);
         _loc4_.graphics.beginFill(4073752,1);
         _loc4_.graphics.drawRoundRect(0,0,param2,param3,12,12);
         _loc4_.graphics.endFill();
         for(_loc8_ = 0; _loc8_ < _loc6_; _loc8_++)
         {
            _loc9_ = (param2 - _loc6_ * (_loc7_ + 4) + 4) / 2 + _loc8_ * (_loc7_ + 4);
            _loc4_.graphics.lineStyle(1,11834960,0.7);
            _loc4_.graphics.beginFill(2758939,1);
            _loc4_.graphics.drawRoundRect(_loc9_,7,_loc7_,_loc7_,8,8);
            _loc4_.graphics.endFill();
            _loc10_ = new MovieClip();
            _loc10_.x = _loc9_;
            _loc10_.y = 7;
            _loc4_.addChild(_loc10_);
            gjUiIcon(_loc5_[_loc8_],_loc10_,_loc7_);
            if(_loc13_ == "lock")
            {
               _loc10_.alpha = 0.55;
            }
         }
         // badges over the icons: a green tick (claimed / joined), a red dot (waiting for you)
         _loc12_ = new Sprite();
         _loc12_.mouseEnabled = false;
         if(_loc13_ == "done")
         {
            _loc12_.graphics.lineStyle(5,2759716,1);
            _loc12_.graphics.moveTo(param2 / 2 - 12,7 + _loc7_ / 2);
            _loc12_.graphics.lineTo(param2 / 2 - 3,7 + _loc7_ / 2 + 9);
            _loc12_.graphics.lineTo(param2 / 2 + 14,7 + _loc7_ / 2 - 10);
            _loc12_.graphics.lineStyle(3,6745892,1);
            _loc12_.graphics.moveTo(param2 / 2 - 12,7 + _loc7_ / 2);
            _loc12_.graphics.lineTo(param2 / 2 - 3,7 + _loc7_ / 2 + 9);
            _loc12_.graphics.lineTo(param2 / 2 + 14,7 + _loc7_ / 2 - 10);
         }
         else if(_loc13_ == "new")
         {
            _loc12_.graphics.lineStyle(1.5,16777215,1);
            _loc12_.graphics.beginFill(14423100,1);
            _loc12_.graphics.drawCircle(param2 - 9,9,6);
            _loc12_.graphics.endFill();
         }
         _loc4_.addChild(_loc12_);
         _loc11_ = new TextField();
         _loc11_.defaultTextFormat = new TextFormat("Verdana",param2 < 140 ? 10 : 11,16766720,true,null,null,null,null,"center");
         _loc11_.selectable = false;
         _loc11_.mouseEnabled = false;
         _loc11_.wordWrap = true;
         _loc11_.multiline = true;
         _loc11_.width = param2 - 8;
         _loc11_.height = 30;
         _loc11_.x = 4;
         _loc11_.y = _loc7_ + 10;
         _loc11_.text = String(param1.title);
         _loc4_.addChild(_loc11_);
         if(param1.text != null && String(param1.text) != "")
         {
            _loc11_ = new TextField();
            _loc11_.defaultTextFormat = new TextFormat("Verdana",10,15259306,false,null,null,null,null,"center");
            _loc11_.selectable = false;
            _loc11_.mouseEnabled = false;
            _loc11_.wordWrap = true;
            _loc11_.multiline = true;
            _loc11_.width = param2 - 8;
            _loc11_.height = param1.button != null ? Math.max(14,param3 - _loc7_ - 76) : param3 - _loc7_ - 44;
            _loc11_.x = 4;
            _loc11_.y = _loc7_ + 40;
            _loc11_.text = String(param1.text);
            _loc4_.addChild(_loc11_);
         }
         if(param1.button != null)
         {
            _loc12_ = gjUiButton(param1.button,Math.min(param2 - 12,Math.max(120,gjChatLabel(String(param1.button.label),13,0,true).width + 24)),24);
            _loc12_.x = (param2 - _loc12_.width) / 2;
            _loc12_.y = param3 - 31;
            _loc4_.addChild(_loc12_);
         }
         return _loc4_;
      }

      private static function gjEnemyIcon(param1:String) : Object
      {
         var _loc2_:Object = Main.ENEMY_DATA.find(param1);
         var _loc3_:MovieClip = new MovieClip();
         var _loc4_:String = null;
         if(_loc2_ == null)
         {
            return null;
         }
         _loc4_ = Data.genSwfFilePath("enemies",String(_loc2_.swfName));
         DynamicLoader.load(_loc4_,_loc3_,"icon",function(param1:*, param2:MovieClip):void
         {
            if(param2 != null && param2.numChildren == 0)
            {
               DynamicLoader.load(_loc4_,param2,"StaticFullBody",null,true);
            }
         },true);
         return {"mc":_loc3_,"tooltip":String(_loc2_.name)};
      }

      // The part of a picture that shows, in its own space (param2 = its getBounds). 3.3's icons mask
      // their art to a 100 x 100 box (a pet's "icon": the pet drawn far past the mask), and bounds
      // count the hidden part: fitted by them an icon came out small in a corner. Drawn into a
      // bitmap (masks apply), the pixels that are not clear give the box.
      private static function gjVisibleBounds(param1:DisplayObject, param2:Rectangle) : Rectangle
      {
         var _loc3_:Number = Math.min(1,256 / Math.max(param2.width,param2.height));
         var _loc4_:BitmapData = null;
         var _loc5_:Rectangle = null;
         if(param2.width < 1 || param2.height < 1 || param2.width > 4000 || param2.height > 4000)
         {
            return param2;
         }
         if(!gjCanDraw())
         {
            return gjHitBounds(param1,param2);
         }
         try
         {
            _loc4_ = new BitmapData(Math.max(1,Math.ceil(param2.width * _loc3_)),Math.max(1,Math.ceil(param2.height * _loc3_)),true,0);
            _loc4_.draw(param1,new Matrix(_loc3_,0,0,_loc3_,-param2.x * _loc3_,-param2.y * _loc3_));
            _loc5_ = _loc4_.getColorBoundsRect(4278190080,0,false);
         }
         catch(e:Error)
         {
            _loc5_ = null;
         }
         if(_loc4_ != null)
         {
            _loc4_.dispose();
         }
         if(_loc5_ == null || _loc5_.width < 2 || _loc5_.height < 2)
         {
            return param2;
         }
         return new Rectangle(param2.x + _loc5_.x / _loc3_,param2.y + _loc5_.y / _loc3_,_loc5_.width / _loc3_,_loc5_.height / _loc3_);
      }

      // gjVisibleBounds without BitmapData.draw (Ruffle's WebGL and canvas renderers): the cells of a
      // grid over the bounds whose middle hits the picture's shapes (hit tests follow its masks)
      private static function gjHitBounds(param1:DisplayObject, param2:Rectangle) : Rectangle
      {
         var _loc3_:int = 18;
         var _loc4_:Number = param2.width / _loc3_;
         var _loc5_:Number = param2.height / _loc3_;
         var _loc6_:int = _loc3_;
         var _loc7_:int = _loc3_;
         var _loc8_:int = -1;
         var _loc9_:int = -1;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Point = null;
         if(param1.stage == null)
         {
            return param2;
         }
         for(_loc10_ = 0; _loc10_ < _loc3_; _loc10_++)
         {
            for(_loc11_ = 0; _loc11_ < _loc3_; _loc11_++)
            {
               _loc12_ = param1.localToGlobal(new Point(param2.x + (_loc10_ + 0.5) * _loc4_,param2.y + (_loc11_ + 0.5) * _loc5_));
               if(param1.hitTestPoint(_loc12_.x,_loc12_.y,true))
               {
                  _loc6_ = Math.min(_loc6_,_loc10_);
                  _loc7_ = Math.min(_loc7_,_loc11_);
                  _loc8_ = Math.max(_loc8_,_loc10_);
                  _loc9_ = Math.max(_loc9_,_loc11_);
               }
            }
         }
         if(_loc8_ < 0 || (_loc8_ - _loc6_ + 1) * (_loc9_ - _loc7_ + 1) >= _loc3_ * _loc3_)
         {
            return param2;
         }
         return new Rectangle(param2.x + _loc6_ * _loc4_,param2.y + _loc7_ * _loc5_,(_loc8_ - _loc6_ + 1) * _loc4_,(_loc9_ - _loc7_ + 1) * _loc5_);
      }

      // GENJUTSU: a Giveaway Center "?" card (mystery_weapon / mystery_skill / mystery_costume): the
      // winner gets a piece of that kind for its level, picked when the winners are drawn
      // (server Giveaway::resolve). Drawn here: no picture file to load.
      private static const GJ_MYSTERY:Object = {
         "weapon":["Mystery Weapon","WEAPON","A weapon for your level that you do not have yet."],
         "skill":["Mystery Jutsu","JUTSU","A jutsu for your level that you do not know yet."],
         "costume":["Mystery Costume","COSTUME","A costume with its hairstyle, for your level."]
      };

      private static function gjMysteryCard(param1:MovieClip, param2:Number, param3:String) : void
      {
         var _loc4_:Array = GJ_MYSTERY[param3] as Array;
         var _loc5_:Sprite = new Sprite();
         var _loc6_:TextField = null;
         var _loc7_:TextField = null;
         var _loc8_:Number = Math.max(20,param2);
         if(_loc4_ == null)
         {
            _loc4_ = ["Mystery Prize","PRIZE","A prize for your level."];
         }
         _loc5_.mouseEnabled = false;
         _loc5_.mouseChildren = false;
         _loc5_.graphics.lineStyle(Math.max(1,_loc8_ * 0.045),15051341,1);
         _loc5_.graphics.beginFill(2363438,1);
         _loc5_.graphics.drawRoundRect(0,0,_loc8_,_loc8_,_loc8_ * 0.18,_loc8_ * 0.18);
         _loc5_.graphics.endFill();
         _loc5_.graphics.lineStyle();
         _loc5_.graphics.beginFill(4985471,0.55);
         _loc5_.graphics.drawRoundRect(_loc8_ * 0.1,_loc8_ * 0.1,_loc8_ * 0.8,_loc8_ * 0.6,_loc8_ * 0.14,_loc8_ * 0.14);
         _loc5_.graphics.endFill();
         _loc6_ = gjChatLabel("?",Math.max(10,int(_loc8_ * 0.52)),16764006,true);
         _loc6_.filters = [new GlowFilter(0,0.9,4,4,3)];
         _loc6_.x = (_loc8_ - _loc6_.width) / 2;
         _loc6_.y = _loc8_ * 0.4 - _loc6_.height / 2;
         _loc5_.addChild(_loc6_);
         _loc7_ = gjChatLabel(String(_loc4_[1]),Math.max(7,int(_loc8_ * 0.13)),16777215,true);
         _loc7_.x = (_loc8_ - _loc7_.width) / 2;
         _loc7_.y = _loc8_ * 0.73;
         _loc5_.addChild(_loc7_);
         param1.addChild(_loc5_);
         Main.showDynamicTooltip(param1,"<font size='14'><b>" + _loc4_[0] + "</b><br><br>" + _loc4_[2] + "<br>It is picked for each winner when the winners are drawn.</font>");
      }

      // Icon of a reward id the way the game's own reward popups draw it (Toolkit.getDisplayData),
      // fitted into its box as it loads; "x3" for more than one.
      private static function gjUiIcon(param1:Object, param2:MovieClip, param3:Number) : void
      {
         var _loc4_:Object = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:int = 0;
         var _loc7_:TextField = null;
         var _loc8_:Number = param3;
         var _loc9_:MovieClip = param2;
         // a jutsu ported from Ninja Sage (skill2xxxx): its icon is masked to 40 x 40 at (5.6, 5.15),
         // with shapes under the mask that would make it look small when fitted by its bounds
         var _loc11_:Boolean = String(param1.code).indexOf("skill") == 0 && int(String(param1.code).substr(5)) >= 20000;
         if(String(param1.code).indexOf("mystery_") == 0)
         {
            gjMysteryCard(_loc9_,_loc8_,String(param1.code).substr(8));
            return;
         }
         if(String(param1.code).indexOf("enemy") == 0)
         {
            // an enemy: its icon (or full body) from its own file
            _loc4_ = gjEnemyIcon(String(param1.code));
         }
         else
         {
            try
            {
               _loc4_ = Toolkit.getDisplayData(String(param1.code));
            }
            catch(e:Error)
            {
               Out.error("Panel","gjUiIcon :: " + e.message);
               return;
            }
         }
         if(_loc4_ == null || !(_loc4_.mc is DisplayObject))
         {
            return;
         }
         _loc5_ = _loc4_.mc as DisplayObject;
         _loc9_.addChild(_loc5_);
         if(_loc4_.tooltip != null && String(_loc4_.tooltip) != "")
         {
            Main.showDynamicTooltip(_loc9_,"<font size=\'14\'>" + String(_loc4_.tooltip) + "</font>");
         }
         if(int(param1.n) > 1)
         {
            _loc7_ = gjChatLabel("x" + int(param1.n),11,16777215,true);
            _loc7_.filters = [new GlowFilter(0,1,3,3,6)];
            _loc7_.name = "gjCount";
         }
         _loc6_ = 0;
         // the visible box, measured again only when the bounds change (an icon loading in)
         var _loc12_:String = "";
         var _loc13_:Rectangle = null;
         var _loc14_:int = 0;
         var _loc10_:Function = function(param1:Event):void
         {
            var _loc2_:Rectangle = null;
            var _loc3_:Number = NaN;
            var bkey:String = null;
            if(++_loc6_ > 600 || _loc9_.stage == null && _loc6_ > 2)
            {
               _loc9_.removeEventListener(Event.ENTER_FRAME,_loc10_);
               return;
            }
            _loc2_ = _loc5_.getBounds(_loc5_);
            if(_loc2_.width <= 0 || _loc2_.height <= 0)
            {
               return;
            }
            if(_loc11_)
            {
               _loc2_ = new Rectangle(5.6,5.15,40,40.65);
            }
            else
            {
               bkey = _loc2_.toString();
               if(bkey != _loc12_ && _loc14_ < 20)
               {
                  _loc12_ = bkey;
                  _loc14_++;
                  _loc13_ = gjVisibleBounds(_loc5_,_loc2_);
               }
               if(_loc13_ != null)
               {
                  _loc2_ = _loc13_;
               }
            }
            _loc3_ = Math.min((_loc8_ - 6) / _loc2_.width,(_loc8_ - 6) / _loc2_.height);
            _loc5_.scaleX = _loc3_;
            _loc5_.scaleY = _loc3_;
            _loc5_.x = (_loc8_ - _loc2_.width * _loc3_) / 2 - _loc2_.x * _loc3_;
            _loc5_.y = (_loc8_ - _loc2_.height * _loc3_) / 2 - _loc2_.y * _loc3_;
            if(_loc7_ != null)
            {
               if(_loc7_.parent == null)
               {
                  _loc9_.addChild(_loc7_);
               }
               _loc7_.x = _loc8_ - _loc7_.width - 1;
               _loc7_.y = _loc8_ - _loc7_.height + 1;
            }
         };
         _loc9_.addEventListener(Event.ENTER_FRAME,_loc10_);
      }

      public static function gjSideClick(param1:MouseEvent) : Boolean
      {
         return param1 != null && param1.currentTarget != null && GJ_SIDE_BTNS.indexOf(String(param1.currentTarget.name)) >= 0;
      }
      
      private static function gjOnSideClick(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         if(param1.currentTarget == null || Main.checkGameStatus() != Timeline.MAP)
         {
            return;
         }
         _loc2_ = gjSide(String(param1.currentTarget.name));
         if(_loc2_ != null)
         {
            gjOpenSide(_loc2_);
         }
      }

      // ---- Event stories. 3.3 played an event's story on story_panel.swf, opened with
      // "<story>*<menu panel>*<battle panel>" (Halloween_battle_2016's Story button); no archive kept
      // that file. The lines are in the data library (StoryDataEN: scene "bg", speakers "npcLeft" /
      // "npcRight" with their names, the one talking "npcColorOn", "dialogue"): shown here on the
      // scene gj/story/bg_<n>.jpg (tools/ninjasage/story_art.py) with the speakers' portraits ----
      private static const GJ_STORY_NPC:Object = {
         // Hokage Yudai: 3.3's own story portrait (class npc_1 of ninja_saga.swf)
         "1":{"cls":"npc_1","h":470},
         "31":{"cls":"npc_1","h":470},
         // Hallogirl and Pumpkin Man of the Halloween story (2013, told again in 2016): Halloween
         // 2013's Witch and Mr. Pumpkin; "face" -1 = drawn looking to the left
         "40":{"swf":"swf/enemies/ene_476.swf","cls":"StaticFullBody","h":480,"face":-1},
         "41":{"swf":"swf/enemies/ene_474.swf","cls":"StaticFullBody","h":470}
      };

      private static const GJ_STORY_BOX:Rectangle = new Rectangle(24,GJ_STAGE_H - 150,912,136);

      private static var gjStoryMc:Sprite = null;

      private static var gjStoryLines:Array = null;

      private static var gjStoryStep:int = 0;

      private static var gjStoryBattle:String = "";

      private static var gjStoryLabels:Object = null;

      private static var gjStoryBgHolder:Sprite = null;

      private static var gjStoryBgNum:String = null;

      private static var gjStorySides:Array = null;

      private static var gjStoryShown:Array = null;

      private static var gjStoryClasses:Object = null;

      private static var gjStoryLoaders:Array = null;

      private static var gjStoryPlate:Sprite = null;

      private static var gjStoryName:TextField = null;

      private static var gjStoryText:TextField = null;

      private static var gjStoryNextBtn:Sprite = null;

      private static function gjStory(param1:String) : void
      {
         var _loc2_:Array = String(param1 != null ? param1 : "").split("*");
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         var _loc6_:Array = [];
         try
         {
            _loc3_ = Main.dataLib.getStory();
            _loc4_ = _loc3_.getByName(String(_loc2_[0])) as Array;
         }
         catch(e:Error)
         {
            _loc4_ = null;
         }
         // cut scenes (lines without words) were animations of the lost file
         if(_loc4_ == null)
         {
            _loc4_ = [];
         }
         for each(_loc5_ in _loc4_)
         {
            if(_loc5_ != null && String(_loc5_.dialogue) != "")
            {
               _loc6_.push(_loc5_);
            }
         }
         if(_loc6_.length == 0)
         {
            gjNsReport("story " + String(_loc2_[0]) + ": no lines");
            Main.showInfo("This story could not be loaded. Please try again later.");
            return;
         }
         gjStoryClose();
         gjStoryLines = _loc6_;
         gjStoryStep = 0;
         gjStoryBattle = _loc2_.length > 2 ? String(_loc2_[2]) : "";
         gjStoryLabels = {
            "next":String(_loc3_.CONTINUE != null ? _loc3_.CONTINUE : "Continue"),
            "skip":String(_loc3_.SKIP != null ? _loc3_.SKIP : "Skip"),
            "end":(gjStoryBattle != "" ? String(_loc3_.BATTLE != null ? _loc3_.BATTLE : "Battle") : "Close")
         };
         gjStoryBuild();
         gjStoryLoad();
         gjStoryShow();
      }

      private static function gjStoryBuild() : void
      {
         var _loc1_:MovieClip = Main.getMainMc();
         var _loc2_:Sprite = null;
         var _loc3_:Rectangle = GJ_STORY_BOX;
         var _loc4_:Sprite = null;
         var _loc5_:TextField = null;
         gjStoryMc = new Sprite();
         // "dialogMc": a click on the scene sounds like 3.3's dialogues (gjInDialogue)
         gjStoryMc.name = "dialogMc";
         gjStoryMc.graphics.beginFill(724760,1);
         gjStoryMc.graphics.drawRect(0,0,960,GJ_STAGE_H);
         gjStoryMc.graphics.endFill();
         gjStoryBgHolder = new Sprite();
         gjStoryMc.addChild(gjStoryBgHolder);
         gjStorySides = [new Sprite(),new Sprite()];
         gjStoryShown = ["",""];
         gjStoryMc.addChild(gjStorySides[0]);
         gjStoryMc.addChild(gjStorySides[1]);
         _loc2_ = new Sprite();
         _loc2_.name = "box";
         _loc2_.graphics.lineStyle(2,11834960,1);
         _loc2_.graphics.beginFill(1971468,0.93);
         _loc2_.graphics.drawRoundRect(_loc3_.x,_loc3_.y,_loc3_.width,_loc3_.height,18,18);
         _loc2_.graphics.endFill();
         _loc2_.graphics.lineStyle(1,7029814,0.9);
         _loc2_.graphics.drawRoundRect(_loc3_.x + 5,_loc3_.y + 5,_loc3_.width - 10,_loc3_.height - 10,14,14);
         gjStoryMc.addChild(_loc2_);
         _loc5_ = gjChatLabel("",16,16643036);
         _loc5_.autoSize = "none";
         _loc5_.multiline = true;
         _loc5_.wordWrap = true;
         _loc5_.x = _loc3_.x + 26;
         _loc5_.y = _loc3_.y + 26;
         _loc5_.width = _loc3_.width - 52 - 140;
         _loc5_.height = _loc3_.height - 36;
         gjStoryText = _loc5_;
         _loc2_.addChild(_loc5_);
         gjStoryPlate = new Sprite();
         gjStoryName = gjChatLabel("",15,16766720,true);
         gjStoryName.filters = [new GlowFilter(2759716,1,4,4,6)];
         gjStoryPlate.addChild(gjStoryName);
         _loc2_.addChild(gjStoryPlate);
         gjStoryNextBtn = gjStoryButton("",126,34,15769662,3809299);
         gjStoryNextBtn.x = _loc3_.right - 148;
         gjStoryNextBtn.y = _loc3_.bottom - 50;
         _loc2_.addChild(gjStoryNextBtn);
         _loc4_ = gjStoryButton(String(gjStoryLabels.skip),86,28,7029814,16774368);
         _loc4_.x = 960 - 86 - 14;
         _loc4_.y = 14;
         _loc4_.addEventListener(MouseEvent.CLICK,gjStorySkip);
         gjStoryMc.addChild(_loc4_);
         // a click anywhere goes on (the Continue button too: it is part of the scene)
         gjStoryMc.addEventListener(MouseEvent.CLICK,gjStoryNext);
         gjStoryMc.alpha = 0;
         gjStoryMc.addEventListener(Event.ENTER_FRAME,gjStoryFadeIn);
         _loc1_.addChild(gjStoryMc);
         gjBelowConfirmation(gjStoryMc);
      }

      // GENJUTSU: buttons a 3.3 panel's code wires up that its art lacks (Halloween_battle_2016 has
      // no Story or Hints button), drawn like 3.3's green buttons in a row to the left of one of the
      // panel's own buttons: param2 = [[label, click function], ...] from left to right
      public static function gjPanelButtons(param1:DisplayObject, param2:Array) : void
      {
         var _loc3_:DisplayObjectContainer = param1 != null ? param1.parent : null;
         var _loc4_:Rectangle = null;
         var _loc5_:Number = NaN;
         var _loc6_:Sprite = null;
         var _loc7_:int = 0;
         if(_loc3_ == null || param2 == null)
         {
            return;
         }
         _loc4_ = param1.getBounds(_loc3_);
         _loc5_ = _loc4_.x - 6;
         for(_loc7_ = param2.length - 1; _loc7_ >= 0; _loc7_--)
         {
            if(_loc3_.getChildByName("gjBtn_" + param2[_loc7_][0]) != null)
            {
               continue;
            }
            _loc6_ = gjGreenButton(String(param2[_loc7_][0]),Math.max(24,Math.min(_loc4_.height,34)));
            _loc6_.name = "gjBtn_" + param2[_loc7_][0];
            _loc6_.x = Math.round(_loc5_ - _loc6_.width);
            _loc6_.y = Math.round(_loc4_.y + (_loc4_.height - _loc6_.height) / 2);
            _loc5_ = _loc6_.x - 6;
            _loc6_.addEventListener(MouseEvent.CLICK,param2[_loc7_][1]);
            // just above that button: the panel's own popups (Hints, details) stay on top
            _loc3_.addChildAt(_loc6_,_loc3_.getChildIndex(param1) + 1);
         }
      }

      private static function gjGreenButton(param1:String, param2:Number) : Sprite
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:TextField = gjChatLabel(param1,13,16777215,true);
         var _loc5_:Number = NaN;
         var _loc6_:Matrix = new Matrix();
         _loc4_.filters = [new GlowFilter(740870,1,3,3,6)];
         _loc5_ = Math.max(72,Math.ceil(_loc4_.width) + 26);
         _loc6_.createGradientBox(_loc5_,param2,Math.PI / 2);
         _loc3_.graphics.lineStyle(2,740870,1);
         _loc3_.graphics.beginGradientFill("linear",[8120394,3123226,1866766],[1,1,1],[0,140,255],_loc6_);
         _loc3_.graphics.drawRoundRect(0,0,_loc5_,param2,12,12);
         _loc3_.graphics.endFill();
         _loc3_.graphics.lineStyle();
         _loc3_.graphics.beginFill(16777215,0.22);
         _loc3_.graphics.drawRoundRect(4,3,_loc5_ - 8,param2 / 2 - 3,8,8);
         _loc3_.graphics.endFill();
         _loc4_.x = Math.round((_loc5_ - _loc4_.width) / 2);
         _loc4_.y = Math.round((param2 - _loc4_.height) / 2);
         _loc3_.addChild(_loc4_);
         _loc3_.buttonMode = true;
         _loc3_.mouseChildren = false;
         return _loc3_;
      }

      // a button of the story screen: its label is child 0
      private static function gjStoryButton(param1:String, param2:Number, param3:Number, param4:uint, param5:uint) : Sprite
      {
         var _loc6_:Sprite = new Sprite();
         var _loc7_:TextField = gjChatLabel(param1,14,param5,true);
         _loc6_.graphics.lineStyle(2,param4 == 15769662 ? 2759716 : 11834960,1);
         _loc6_.graphics.beginFill(param4,1);
         _loc6_.graphics.drawRoundRect(0,0,param2,param3,12,12);
         _loc6_.graphics.endFill();
         _loc6_.addChild(_loc7_);
         gjStoryLabel(_loc6_,param1);
         _loc6_.buttonMode = true;
         _loc6_.mouseChildren = false;
         return _loc6_;
      }

      private static function gjStoryLabel(param1:Sprite, param2:String) : void
      {
         var _loc3_:TextField = param1.getChildAt(0) as TextField;
         var _loc4_:Rectangle = param1.getBounds(param1);
         _loc3_.text = param2;
         _loc3_.x = Math.round(_loc4_.x + (_loc4_.width - _loc3_.width) / 2);
         _loc3_.y = Math.round(_loc4_.y + (_loc4_.height - _loc3_.height) / 2);
      }

      private static function gjStoryFadeIn(param1:Event) : void
      {
         if(gjStoryMc == null)
         {
            return;
         }
         gjStoryMc.alpha = Math.min(1,gjStoryMc.alpha + 0.2);
         if(gjStoryMc.alpha >= 1)
         {
            gjStoryMc.removeEventListener(Event.ENTER_FRAME,gjStoryFadeIn);
         }
      }

      // the speakers' pictures: 3.3's own classes now, the files of the others as they load
      private static function gjStoryLoad() : void
      {
         var _loc1_:Object = {};
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:Object = null;
         gjStoryClasses = {};
         gjStoryLoaders = [];
         for each(_loc2_ in gjStoryLines)
         {
            for each(_loc3_ in [String(_loc2_.npcLeft),String(_loc2_.npcRight)])
            {
               _loc4_ = GJ_STORY_NPC[_loc3_];
               if(_loc4_ == null || _loc1_[_loc3_] != null)
               {
                  continue;
               }
               _loc1_[_loc3_] = true;
               if(_loc4_.swf == null)
               {
                  gjStoryClasses[_loc3_] = gjStoryMainClass(String(_loc4_.cls));
               }
               else
               {
                  gjStoryLoadOne(_loc3_,_loc4_);
               }
            }
         }
      }

      private static function gjStoryLoadOne(param1:String, param2:Object) : void
      {
         var _loc3_:Loader = new Loader();
         _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,function(param3:Event):void
         {
            gjStoryLoaded(_loc3_,param1,param2);
         });
         _loc3_.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,function(param3:Event):void
         {
            gjNsReport("story portrait " + param1 + ": " + param3.type);
         });
         gjStoryLoaders.push(_loc3_);
         _loc3_.load(new URLRequest(gjAsset(String(param2.swf))));
      }

      private static function gjStoryLoaded(param1:Loader, param2:String, param3:Object) : void
      {
         var _loc4_:int = 0;
         if(gjStoryLoaders == null || gjStoryLoaders.indexOf(param1) < 0)
         {
            return;
         }
         try
         {
            gjStoryClasses[param2] = param1.contentLoaderInfo.applicationDomain.getDefinition(String(param3.cls)) as Class;
         }
         catch(e:Error)
         {
            gjNsReport("story portrait " + param2 + ": " + e.message);
            return;
         }
         for(_loc4_ = 0; _loc4_ < 2; _loc4_++)
         {
            if(gjStoryShown[_loc4_] == param2 && Sprite(gjStorySides[_loc4_]).numChildren == 0)
            {
               gjStoryPortrait(_loc4_,param2);
            }
         }
      }

      private static function gjStoryMainClass(param1:String) : Class
      {
         try
         {
            if(Main.getMainMc().loaderInfo.applicationDomain.hasDefinition(param1))
            {
               return Main.getMainMc().loaderInfo.applicationDomain.getDefinition(param1) as Class;
            }
         }
         catch(e:Error)
         {
         }
         try
         {
            return getDefinitionByName(param1) as Class;
         }
         catch(e:Error)
         {
         }
         return null;
      }

      private static function gjStoryShow() : void
      {
         var _loc1_:Object = gjStoryLines[gjStoryStep];
         var _loc2_:String = String(_loc1_.bg);
         var _loc3_:int = int(_loc1_.npcColorOn);
         var _loc4_:String = _loc3_ == 1 ? String(_loc1_.npcLeftName) : (_loc3_ == 2 ? String(_loc1_.npcRightName) : "");
         var _loc5_:ColorMatrixFilter = new ColorMatrixFilter([0.45,0,0,0,0,0,0.45,0,0,0,0,0,0.45,0,0,0,0,0,1,0]);
         var _loc6_:Loader = null;
         var _loc7_:Rectangle = GJ_STORY_BOX;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         if(_loc2_ != "" && _loc2_ != "null" && _loc2_ != gjStoryBgNum)
         {
            gjStoryBgNum = _loc2_;
            gjNsEmpty(gjStoryBgHolder);
            _loc6_ = new Loader();
            gjStoryBgHolder.addChild(_loc6_);
            _loc6_.load(new URLRequest(gjAsset("gj/story/bg_" + _loc2_ + ".jpg")));
         }
         for(_loc8_ = 0; _loc8_ < 2; _loc8_++)
         {
            _loc9_ = String(_loc8_ == 0 ? _loc1_.npcLeft : _loc1_.npcRight);
            if(_loc9_ == "null")
            {
               _loc9_ = "";
            }
            if(_loc9_ != gjStoryShown[_loc8_])
            {
               gjStoryPortrait(_loc8_,_loc9_);
            }
            // the one talking stands in front, in full colour; the other listens in the shade
            Sprite(gjStorySides[_loc8_]).filters = _loc3_ != 0 && _loc3_ != _loc8_ + 1 ? [_loc5_] : [];
         }
         gjStoryMc.setChildIndex(gjStorySides[_loc3_ == 2 ? 1 : 0],gjStoryMc.getChildIndex(gjStoryMc.getChildByName("box")) - 1);
         gjStoryName.text = _loc4_;
         gjStoryPlate.visible = _loc4_ != "";
         gjStoryPlate.graphics.clear();
         gjStoryPlate.graphics.lineStyle(2,11834960,1);
         gjStoryPlate.graphics.beginFill(7029814,1);
         gjStoryPlate.graphics.drawRoundRect(0,0,gjStoryName.width + 30,30,12,12);
         gjStoryPlate.graphics.endFill();
         gjStoryName.x = 15;
         gjStoryName.y = Math.round((30 - gjStoryName.height) / 2);
         gjStoryPlate.x = _loc3_ == 2 ? _loc7_.right - 24 - (gjStoryName.width + 30) : _loc7_.x + 24;
         gjStoryPlate.y = _loc7_.y - 17;
         gjStoryText.text = Main.replaceText(String(_loc1_.dialogue));
         gjStoryLabel(gjStoryNextBtn,gjStoryStep >= gjStoryLines.length - 1 ? String(gjStoryLabels.end) : String(gjStoryLabels.next));
      }

      // a speaker's picture on its side, standing behind the words: the bottom at the box's
      // bottom edge, turned to face the other side
      private static function gjStoryPortrait(param1:int, param2:String) : void
      {
         var _loc3_:Sprite = gjStorySides[param1];
         var _loc4_:Object = GJ_STORY_NPC[param2];
         var _loc5_:Class = gjStoryClasses != null ? gjStoryClasses[param2] as Class : null;
         var _loc6_:DisplayObject = null;
         var _loc7_:Sprite = null;
         var _loc8_:Rectangle = null;
         var _loc9_:Number = NaN;
         var _loc10_:Boolean = false;
         gjNsEmpty(_loc3_);
         gjStoryShown[param1] = param2;
         if(_loc4_ == null || _loc5_ == null)
         {
            return;
         }
         try
         {
            _loc6_ = new _loc5_() as DisplayObject;
         }
         catch(e:Error)
         {
            gjNsReport("story portrait " + param2 + ": " + e.message);
            return;
         }
         if(_loc6_ == null)
         {
            return;
         }
         _loc7_ = new Sprite();
         _loc7_.mouseChildren = false;
         _loc7_.addChild(_loc6_);
         _loc8_ = _loc6_.getBounds(_loc7_);
         if(_loc8_.width <= 1 || _loc8_.height <= 1)
         {
            return;
         }
         _loc9_ = Math.min(Number(_loc4_.h != null ? _loc4_.h : 450) / _loc8_.height,400 / _loc8_.width);
         _loc10_ = int(_loc4_.face) == -1 && param1 == 0 || int(_loc4_.face) == 1 && param1 == 1;
         _loc6_.scaleX = _loc10_ ? -_loc9_ : _loc9_;
         _loc6_.scaleY = _loc9_;
         _loc8_ = _loc6_.getBounds(_loc7_);
         _loc6_.x += (param1 == 0 ? 215 : 745) - (_loc8_.x + _loc8_.width / 2);
         _loc6_.y += GJ_STORY_BOX.bottom - (_loc8_.y + _loc8_.height);
         _loc3_.addChild(_loc7_);
      }

      private static function gjStoryNext(param1:MouseEvent = null) : void
      {
         if(gjStoryMc == null || gjStoryLines == null)
         {
            return;
         }
         if(gjStoryStep >= gjStoryLines.length - 1)
         {
            gjStoryEnd();
            return;
         }
         gjStoryStep++;
         gjStoryShow();
      }

      private static function gjStorySkip(param1:MouseEvent) : void
      {
         param1.stopPropagation();
         gjStoryEnd();
      }

      // 3.3 went on to the event's battle panel; the panel the story was opened from is still open
      private static function gjStoryEnd() : void
      {
         var _loc1_:String = gjStoryBattle;
         gjStoryClose();
         if(_loc1_ != "" && Panel.getInstance().curPanelName != _loc1_ && Panel.isAvailable(_loc1_))
         {
            Panel.getInstance().show(_loc1_);
         }
      }

      private static function gjStoryClose() : void
      {
         var _loc1_:Loader = null;
         if(gjStoryMc != null)
         {
            gjStoryMc.removeEventListener(Event.ENTER_FRAME,gjStoryFadeIn);
            gjStoryMc.removeEventListener(MouseEvent.CLICK,gjStoryNext);
            if(gjStoryMc.parent != null)
            {
               gjStoryMc.parent.removeChild(gjStoryMc);
            }
         }
         if(gjStoryLoaders != null)
         {
            for each(_loc1_ in gjStoryLoaders)
            {
               try
               {
                  _loc1_.close();
               }
               catch(e:Error)
               {
               }
            }
         }
         gjStoryMc = null;
         gjStoryLines = null;
         gjStoryLoaders = null;
         gjStoryClasses = null;
         gjStorySides = null;
         gjStoryShown = null;
         gjStoryBgHolder = null;
         gjStoryBgNum = null;
      }

      // Event popups (Main.loadPopupPanel, in eventPopupHolder) put texts and their small popups
      // (reward, message, claim code...) above the panel's close button: the monthly package's
      // title text covers most of its X. Texts that take no typing, and small popups idle on their
      // first frame, let the mouse through.
      private static var gjPopupGuardMc:Sprite = null;

      private static function gjPopupGuard() : void
      {
         if(gjPopupGuardMc == null)
         {
            gjPopupGuardMc = new Sprite();
            gjPopupGuardMc.addEventListener(Event.ENTER_FRAME,gjPopupGuardFrame);
         }
      }

      private static function gjPopupGuardFrame(param1:Event) : void
      {
         var _loc2_:DisplayObjectContainer = null;
         var _loc3_:* = null;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         try
         {
            _loc2_ = Main.getMainMc()["eventPopupHolder"] as DisplayObjectContainer;
            if(_loc2_ == null || _loc2_.numChildren == 0)
            {
               return;
            }
            _loc3_ = gjNsChild(_loc2_.getChildAt(0),"panel") as DisplayObjectContainer;
            if(_loc3_ == null)
            {
               return;
            }
            for(_loc4_ = 0; _loc4_ < _loc3_.numChildren; _loc4_++)
            {
               if(_loc3_.getChildAt(_loc4_) is TextField && TextField(_loc3_.getChildAt(_loc4_)).type != TextFieldType.INPUT)
               {
                  TextField(_loc3_.getChildAt(_loc4_)).mouseEnabled = false;
               }
               _loc5_ = _loc3_.getChildAt(_loc4_) as MovieClip;
               if(_loc5_ != null && _loc5_.name.indexOf("popup") == 0)
               {
                  _loc5_.mouseEnabled = _loc5_.currentFrame > 1;
                  _loc5_.mouseChildren = _loc5_.currentFrame > 1;
               }
            }
         }
         catch(e:Error)
         {
         }
      }

      // Opens what a side button of extraData.gj_side stands for.
      private static function gjOpenSide(param1:Object) : void
      {
         var _loc2_:Object = param1;
         gjOfferEnds = _loc2_.ends != null ? String(_loc2_.ends) : null;
         if(_loc2_.nsmenu == true)
         {
            gjNsEventMenu(); // Ninja Sage's Event Menu
         }
         else if(_loc2_.gjui != null)
         {
            if(!gjNsScreenFor(String(_loc2_.gjui)))
            {
               gjUiShow(String(_loc2_.gjui));
            }
         }
         else if(_loc2_.deals == true)
         {
            gjNsSpecialDeals(); // Ninja Sage's own Special Deals screen
         }
         else if(_loc2_.discord == true)
         {
            gjOpenDiscord();
         }
         else if(_loc2_.pay == true)
         {
            Main.gotoPaymentGateway();
         }
         else if(_loc2_.popup == true)
         {
            gjPopupGuard();
            Main.loadPopupPanel(String(_loc2_.panel),String(_loc2_.cls));
         }
         else
         {
            Panel.getInstance().show(String(_loc2_.panel));
         }
      }
      
      public function show(param1:String, param2:String = null) : void
      {
         if(GJ_PANEL_ALIAS[param1] != null) // GENJUTSU
         {
            param1 = String(GJ_PANEL_ALIAS[param1]);
         }
         if(GJ_MARKET_TABS[param1] != null) // GENJUTSU: 3.3's Market screens and its Bank: the Market screen (gjMarket)
         {
            gjMarket(String(GJ_MARKET_TABS[param1]));
            return;
         }
         if(param1 == "story_panel") // GENJUTSU: an event's story (3.3's story_panel is in no archive): gjStory
         {
            gjStory(param2);
            return;
         }
         if(param1 == "blacksmith") // GENJUTSU: 3.3's Blacksmith House (Go to Blacksmith House, the Materials Market)
         {
            gjNsBlacksmith();
            return;
         }
         if(param1 == "crew_shop") // GENJUTSU: the Crew Shop is Ninja Sage's (gjCwShopOpen)
         {
            gjCwShopOpen();
            return;
         }
         if(param1 == "pet_hotel") // GENJUTSU: Pet Villa is Ninja Sage's screen (gjNsPetVilla)
         {
            gjNsPetVilla();
            return;
         }
         if(param1 == "arena_coming_soon") // GENJUTSU: the Arena opens at level 5
         {
            Main.showInfo(Main.getMainChar() != null && Main.getMainChar().getLevel() < 5 ? "The Arena opens at level 5. Keep training!" : "The Arena is closed right now. Please try again later.");
            return;
         }
         if(!Panel.isAvailable(param1)) // GENJUTSU
         {
            Main.showInfo("This feature is not available yet.");
            return;
         }
         if(param1 == "material_house") // GENJUTSU: event recipes before the house lists its items
         {
            gjApplyForge();
         }
         if(Main.checkGameStatus() == Timeline.BATTLE)
         {
            Main.showInfo(Main.langLib.get(607));
            return;
         }
         if(Mission.onMission() != null)
         {
            Main.showInfo(Main.langLib.get(608));
            return;
         }
         var _loc3_:String = this.curPanelName;
         this.curPanelName = param1;
         this.panelFrame = param2;
         if(Main.checkGameStatus() == Timeline.PANEL)
         {
            if(_loc3_ == "academy")
            {
               Main.getPanel().stopTrainingTimer();
            }
            Main.removePanel(Main.getPanel());
            this.onShowPanel();
         }
         else
         {
            Main.gotoPanel();
         }
      }
      
      public function onShowPanel() : void
      {
         if(!Panel.hasPanel(this.curPanelName))
         {
            Main.loadSwf(["swf/panels/" + this.curPanelName + ".swf"],this.onInitFinish);
         }
      }
      
      private function onInitFinish(param1:Object) : void
      {
         var _loc2_:MovieClip = param1["swf/panels/" + this.curPanelName + ".swf"];
         Main.addPanel(_loc2_);
         if(this.panelFrame == null)
         {
            if("show" in _loc2_)
            {
               _loc2_.show();
            }
            else
            {
               Out.debug("Panel","onInitFinish, hank show not a function");
               Main.onError("302");
            }
         }
         else
         {
            _loc2_.show(this.panelFrame);
         }
         gjPanelShown(this.curPanelName,_loc2_); // GENJUTSU
      }

      // GENJUTSU: small fixes on 3.3 panels while they are up. The Arena (ArenaPanel2.setUpPanel)
      // writes wins / played x 100 as the win rate, "NaN%" before a ninja's first match: "0%".
      private static function gjPanelShown(param1:String, param2:MovieClip) : void
      {
         var fix:Function = null;
         var start:Function = null;
         var stop:Function = null;
         if(param1 != "arena" || param2 == null)
         {
            return;
         }
         fix = function(e:Event):void
         {
            var t:* = null;
            try
            {
               t = param2["userInfoPanel"]["winpectTxt"];
               if(t != null && String(t.text).indexOf("NaN") >= 0)
               {
                  t.text = "0%";
               }
            }
            catch(err:Error)
            {
            }
         };
         start = function(e:Event = null):void
         {
            param2.addEventListener(Event.ENTER_FRAME,fix);
         };
         stop = function(e:Event):void
         {
            param2.removeEventListener(Event.ENTER_FRAME,fix);
         };
         // strong listeners on the panel itself: it and these closures go together once it is gone
         param2.addEventListener(Event.ADDED_TO_STAGE,start);
         param2.addEventListener(Event.REMOVED_FROM_STAGE,stop);
         if(param2.stage != null)
         {
            start();
         }
      }

      public function hide(param1:MovieClip) : void
      {
         param1.gotoAndStop(Timeline.IDLE);
         Main.removePanel(param1);
         Main.gotoMap();
      }
      
      public function reshow() : void
      {
         this.onShowPanel();
      }
      
      public function get curPanel() : MovieClip
      {
         return Main.getPanel();
      }
      
      public function getCurPanelName() : String
      {
         return this.curPanelName;
      }
      
      public function emptyRecruitCharCache() : void
      {
         Out.debug(this,"emptyRecruitCharCache");
         this._recruitCharCache = null;
         this._recruitCharCache = new HashMap();
      }
      
      public function get recruitCharCache() : HashMap
      {
         return this._recruitCharCache;
      }
      
      public function get challengeCharCache() : HashMap
      {
         return this._challengeCharCache;
      }
      
      public function addRecruitCharCache(param1:HashMap) : void
      {
         var _loc3_:uint = 0;
         var _loc2_:Array = param1.getKeySet();
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            Out.debug(this,"addRecruitCharCache :: caching keys[" + _loc3_ + "] " + _loc2_[_loc3_]);
            this._recruitCharCache.insert(String(_loc2_[_loc3_]),param1.find(_loc2_[_loc3_]));
            _loc3_++;
         }
      }
      
      public function addChallengeCharCache(param1:HashMap) : void
      {
         var _loc3_:uint = 0;
         var _loc2_:Array = param1.getKeySet();
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            Out.debug(this,"addChallengeCharCache :: caching keys[" + _loc3_ + "] " + _loc2_[_loc3_]);
            this._challengeCharCache.insert(String(_loc2_[_loc3_]),param1.find(_loc2_[_loc3_]));
            _loc3_++;
         }
      }
      
      public function updateRecruitCharCache(param1:String, param2:Array) : void
      {
         this._recruitCharCache.insert(param1,param2);
      }
      
      public function updateChallengeCharCache(param1:String, param2:Array) : void
      {
         this._challengeCharCache.insert(param1,param2);
      }
      
      public function get recruitedCharacters() : Array
      {
         return this._recruitedCharacters;
      }
      
      public function setRecruited(param1:uint) : void
      {
         this._recruitedCharacters.push(param1);
      }
      
      public function get challengedCharacters() : Array
      {
         return this._challengedCharacters;
      }
      
      public function setChallenged(param1:uint) : void
      {
         this._challengedCharacters.push(param1);
      }
      
      public function set visitCharacterId(param1:uint) : void
      {
         this._visitCharacterId = param1;
      }
      
      public function get visitCharacterId() : uint
      {
         return this._visitCharacterId;
      }
      
      public function set visitFacebookId(param1:String) : void
      {
         this._visitFacebookId = param1;
      }
      
      public function get visitFacebookId() : String
      {
         return this._visitFacebookId;
      }
   }
}

class SingletonBlocker
{
   
   public function SingletonBlocker()
   {
      super();
   }
}
