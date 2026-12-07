package ninjasaga.linkage.panel
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import ninjasaga.Central;
   import ninjasaga.data.TitleData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol243")]
   public class Achievement extends MovieClip
   {
      
      public var apTitleTxt:TextField;
      
      public var pageMc:MovieClip;
      
      public var recentBtn:MovieClip;
      
      public var missionBtn:MovieClip;
      
      public var huntingBtn:MovieClip;
      
      public var apTxt:TextField;
      
      public var headIcon:MovieClip;
      
      public var item_1:MovieClip;
      
      public var item_2:MovieClip;
      
      public var item_3:MovieClip;
      
      public var skillBtn:MovieClip;
      
      public var specialBtn:MovieClip;
      
      public var achievementIcon:MovieClip;
      
      public var titleTxt:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var pvpBtn:MovieClip;
      
      public var recentMc:MovieClip;
      
      public var battleBtn:MovieClip;
      
      public var characterBtn:MovieClip;
      
      private var mainChar:*;
      
      private var selectedCategory:int = 0;
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var saturationFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const TAB_BUTTON:Array = ["recentBtn","battleBtn","characterBtn","missionBtn","skillBtn"];
      
      public function Achievement()
      {
         addFrameScript(0,this.frame1,6,this.frame7);
         super();
      }
      
      public function show(param1:String = null, param2:Object = null) : void
      {
         if(param1 != null)
         {
            this.mainChar = param2;
         }
         else
         {
            this.mainChar = Central.main.getMainChar();
         }
         this.gotoAndPlay("show");
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.gotoAndStop("idle");
         Central.main.removeOverlayPanel();
      }
      
      public function onShow() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         this.stop();
         if(this.mainChar == Central.main.getMainChar())
         {
            this["titleTxt"].text = Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT);
         }
         else
         {
            _loc2_ = new MovieClip();
            _loc2_ = this.mainChar.getHead();
            _loc2_.scaleX *= 1.5;
            _loc2_.scaleY *= 1.5;
            this["headIcon"].addChild(_loc2_);
            this["titleTxt"].text = this.mainChar.getCharacterName() + " " + Central.main.langLib.get(1592) + " " + Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT);
         }
         this["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.showDynamicTooltip(this["achievementIcon"],String("<font size=\'16\'>" + Central.main.langLib.get(1446) + "</font>"),true);
         var _loc3_:Array = this.TAB_BUTTON;
         _loc1_ = 0;
         while(_loc1_ < _loc3_.length)
         {
            this[_loc3_[_loc1_]]["clickMask"].buttonMode = true;
            this[_loc3_[_loc1_]].addEventListener(MouseEvent.CLICK,this.selectCategory);
            this[_loc3_[_loc1_]].gotoAndStop("unselect");
            _loc1_++;
         }
         this["pvpBtn"].visible = false;
         this["huntingBtn"].visible = false;
         this["specialBtn"].visible = false;
         this["pageMc"]["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["pageMc"]["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["apTitleTxt"].htmlText = "";
         this["apTxt"].htmlText = String(this.mainChar.achievementPoint);
         this["recentBtn"].gotoAndStop("select");
         this.refreshPage();
      }
      
      private function selectCategory(param1:MouseEvent) : void
      {
         var _loc2_:int = int(this.TAB_BUTTON.indexOf(param1.currentTarget.name));
         if(_loc2_ < 0)
         {
            return;
         }
         if(this.selectedCategory == _loc2_)
         {
            return;
         }
         this[this.TAB_BUTTON[this.selectedCategory]].gotoAndStop("unselect");
         this.selectedCategory = _loc2_;
         this[this.TAB_BUTTON[this.selectedCategory]].gotoAndStop("select");
         this.curPage = 1;
         this.refreshPage();
      }
      
      private function refreshPage() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:uint = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:MovieClip = null;
         var _loc7_:Array = null;
         var _loc8_:Array = null;
         var _loc9_:MovieClip = null;
         var _loc10_:Object = null;
         var _loc11_:String = null;
         var _loc12_:MovieClip = null;
         var _loc13_:MovieClip = null;
         var _loc14_:String = null;
         var _loc15_:Array = [];
         var _loc16_:int = 3;
         var _loc17_:int = 7;
         var _loc18_:HashMap = new HashMap();
         _loc1_ = 1;
         while(_loc1_ <= _loc16_)
         {
            this["item_" + _loc1_].visible = false;
            this["item_" + _loc1_]["titleTxt"].htmlText = "";
            this["item_" + _loc1_]["descTxt"].htmlText = "";
            _loc2_ = 1;
            while(_loc2_ <= _loc17_)
            {
               _loc6_ = this["item_" + _loc1_]["item_" + _loc2_];
               GF.removeAllChild(_loc6_["iconHolder"]);
               _loc6_.gotoAndStop("idle");
               _loc6_["progressTxt"].text = "";
               Central.main.hideDynamicTooltip(_loc6_);
               _loc6_["percentBar"].scaleX = 0;
               _loc6_.visible = false;
               _loc2_++;
            }
            _loc1_++;
         }
         if(this.selectedCategory == 0)
         {
            this["recentMc"].gotoAndPlay("show");
            this["pageMc"].visible = false;
            return;
         }
         this["recentMc"].gotoAndStop("idle");
         this["pageMc"].visible = true;
         _loc7_ = Central.main.ACHIEVEMENT_DATA.toArray();
         _loc1_ = 0;
         while(_loc1_ < _loc7_.length)
         {
            if(this.selectedCategory == 0)
            {
               _loc15_.push(Central.main.ACHIEVEMENT_DATA.find(_loc7_[_loc1_]));
            }
            else if(_loc7_[_loc1_].category == this.selectedCategory)
            {
               if(_loc7_[_loc1_].hidden == 1)
               {
                  if(this.mainChar.achievement.indexOf(_loc7_[_loc1_].id) >= 0)
                  {
                     _loc15_.push(_loc7_[_loc1_]);
                  }
               }
               else
               {
                  _loc15_.push(_loc7_[_loc1_]);
               }
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc15_.length)
         {
            _loc5_ = _loc15_[_loc1_];
            if(_loc5_)
            {
               if(_loc18_.containsKey(_loc5_.type))
               {
                  _loc8_ = _loc18_.find(_loc5_.type);
               }
               else
               {
                  _loc8_ = [];
               }
               _loc8_.push(_loc5_);
               _loc18_.insert(_loc5_.type,_loc8_);
            }
            _loc1_++;
         }
         _loc15_ = _loc18_.getKeySet();
         this.totalPage = Math.ceil(_loc15_.length / _loc16_);
         _loc4_ = this.curPage * _loc16_;
         if(_loc15_.length < _loc4_)
         {
            _loc4_ = int(_loc15_.length);
         }
         _loc1_ = uint((this.curPage - 1) * _loc16_);
         while(_loc1_ < _loc4_)
         {
            _loc3_++;
            _loc8_ = _loc18_.find(_loc15_[_loc1_]);
            _loc9_ = this["item_" + _loc3_];
            _loc9_.visible = true;
            _loc10_ = null;
            if(Central.main.achievementData.ALL_BATTLE_STAT.indexOf(_loc15_[_loc1_]) >= 0)
            {
               _loc11_ = Central.main.achievementData.getAchievementTypeData(_loc15_[_loc1_]);
               _loc10_ = Central.main.achievement.getProgress(_loc15_[_loc1_],this.mainChar.statisticBattle[_loc11_],this.mainChar);
            }
            if(Central.main.achievementData.ALL_CHAR_STAT.indexOf(_loc15_[_loc1_]) >= 0)
            {
               _loc11_ = Central.main.achievementData.getAchievementTypeData(_loc15_[_loc1_]);
               _loc10_ = Central.main.achievement.getProgress(_loc15_[_loc1_],this.mainChar.statisticChar[_loc11_],this.mainChar);
            }
            _loc2_ = 0;
            while(_loc2_ < _loc8_.length)
            {
               _loc5_ = _loc8_[_loc2_];
               if(_loc5_)
               {
                  if(_loc2_ == 0 || this.mainChar.achievement.indexOf(_loc5_.id) >= 0)
                  {
                     _loc9_["titleTxt"].htmlText = _loc5_.name;
                     _loc9_["descTxt"].htmlText = _loc5_.description;
                  }
                  _loc12_ = _loc9_["item_" + (_loc2_ + 1)];
                  _loc13_ = Central.main.getLib("LoadingMc");
                  _loc14_ = "ach_" + _loc5_.id;
                  Central.main.proc.loadIcon(_loc14_,_loc13_,_loc14_,null);
                  _loc12_["iconHolder"].addChild(_loc13_);
                  Central.main.showDynamicTooltip(_loc12_,String("<font size=\'16\'>" + _loc5_.description + "</font>"),true);
                  _loc12_.gotoAndStop("idle");
                  _loc12_["progressTxt"].text = "";
                  if(_loc10_)
                  {
                     if(this.mainChar.achievement.indexOf(_loc5_.id) < 0 && _loc5_.id == _loc10_.achievementId)
                     {
                        _loc12_.gotoAndStop("show");
                        _loc12_["progressTxt"].text = String(Central.main.langLib.get(1436)).replace("[valprogress]",_loc10_.progressValue);
                        _loc12_["percentBar"].scaleX = (_loc5_.requirement - _loc10_.progressValue) / _loc5_.requirement;
                     }
                  }
                  if(this.mainChar.achievement.indexOf(_loc5_.id) >= 0)
                  {
                     _loc12_["iconHolder"].filters = [];
                  }
                  else
                  {
                     _loc12_["iconHolder"].filters = [this.saturationFilter];
                  }
                  _loc12_.visible = true;
               }
               _loc2_++;
            }
            _loc1_++;
         }
         this["pageMc"]["pageTxt"].htmlText = this.curPage + " / " + this.totalPage;
      }
      
      private function changePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "prevPageBtn":
               if(this.curPage <= 1)
               {
                  return;
               }
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
               }
               break;
            case "nextPageBtn":
               if(this.curPage >= this.totalPage)
               {
                  return;
               }
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
               }
         }
         this.refreshPage();
      }
      
      public function onRecent(param1:MovieClip) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:MovieClip = null;
         var _loc8_:String = null;
         param1.stop();
         var _loc9_:Array = [];
         var _loc10_:int = 8;
         param1["titleTxt"].text = Central.main.langLib.get(1445);
         _loc3_ = 1;
         while(_loc3_ <= _loc10_)
         {
            _loc4_ = param1["ach_" + _loc3_];
            GF.removeAllChild(_loc4_["iconHolder"]);
            _loc4_["titleTxt"].text = "";
            _loc4_["descTxt"].text = "";
            _loc3_++;
         }
         _loc2_ = this.mainChar.recentAchievement;
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc9_.push(Central.main.ACHIEVEMENT_DATA.find(_loc2_[_loc3_]));
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc9_.length)
         {
            _loc5_ = _loc9_[_loc3_];
            if(_loc5_)
            {
               _loc4_ = param1["ach_" + (_loc3_ + 1)];
               _loc4_["titleTxt"].htmlText = _loc5_.name;
               _loc4_["descTxt"].htmlText = _loc5_.description;
               _loc6_ = "<b>" + _loc5_.name + "</b><br><br>" + _loc5_.description;
               Central.main.showDynamicTooltip(_loc4_,String("<font size=\'16\'>" + _loc6_ + "</font>"),true);
               _loc7_ = Central.main.getLib("LoadingMc");
               _loc8_ = "ach_" + _loc5_.id;
               Central.main.proc.loadIcon(_loc8_,_loc7_,_loc8_,null);
               _loc4_["iconHolder"].addChild(_loc7_);
            }
            _loc3_++;
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         this.onShow();
      }
   }
}

