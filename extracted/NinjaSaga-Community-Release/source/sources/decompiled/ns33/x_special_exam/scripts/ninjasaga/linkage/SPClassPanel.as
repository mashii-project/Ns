package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import ninjasaga.Central;
   import ninjasaga.Main;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol177")]
   public class SPClassPanel extends MovieClip
   {
      
      private static var CLASS_BTN_NAME_ARR:Array = ["select_info","select_surprise","select_perceive","select_attack","select_heal"];
      
      private static var CLASS_SKILL_ARR:Array = ["skill2002","skill2004","skill2001","skill2003","skill2000"];
      
      public var nameField:TextField;
      
      public var btnGo:MovieClip;
      
      public var badgeMC:MovieClip;
      
      public var classTxt:TextField;
      
      public var badgeGenAni:MovieClip;
      
      public var card:MovieClip;
      
      public var iconMC:MovieClip;
      
      public var rankTxt:TextField;
      
      public var titleTxt:TextField;
      
      public var iconHolder:MovieClip;
      
      public var classSelectionMC:MovieClip;
      
      public var nameTxt:TextField;
      
      public var badgeNorAni:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.1);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var goldFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":16763904,
         "strength":100
      });
      
      private var EXAM_SPECIAL_JOUNIN_ARR:Array;
      
      private var skillArr:Array = [];
      
      private var curClass:uint = 0;
      
      protected var langLibArr:Array = new Array();
      
      private var TestMode:Boolean = true;
      
      public function SPClassPanel()
      {
         this.EXAM_SPECIAL_JOUNIN_ARR = [Data.EXAM_SPECIAL_JOUNIN_ARR_EASY,Data.EXAM_SPECIAL_JOUNIN_ARR];
         addFrameScript(0,this.frame1,154,this.frame155,223,this.frame224,226,this.frame227,229,this.frame230,230,this.frame231,244,this.frame245);
         super();
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this["panel"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function gotoShow() : void
      {
         Central.main.tracking.generalTrack(Central.main.tracking.TRACK_EVENT,"Level " + Main.getMainChar().getLevel(),Central.main.tracking.TRACK_EXAM_SPECIAL_JOUNIN);
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onIdle(param1:MovieClip) : void
      {
         this.curClass = 0;
         this.langLibArr = Central.main.langLib.get(1392);
      }
      
      public function onDetail(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:Array = Central.main.SKILL_DATA_ARR;
         param1.stop();
         this.skillArr = [];
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            _loc3_ = 0;
            while(_loc3_ < _loc4_.length)
            {
               if(_loc4_[_loc3_].id == CLASS_SKILL_ARR[_loc2_])
               {
                  this.skillArr.push(_loc4_[_loc3_]);
               }
               _loc3_++;
            }
            _loc2_++;
         }
         param1["panelMC"]["titleTxt"].text = this.langLibArr[0];
         param1["panelMC"]["displayTxt"].htmlText = this.langLibArr[14];
         param1["panelMC"]["displayTxt2"].text = this.langLibArr[17];
         this.enableButton(param1["panelMC"]["btnComfirm"],this.gotoConfirmClass,ButtonData.CONFIRM);
         this.disableButton(param1["panelMC"]["btnComfirm"],this.gotoConfirmClass,ButtonData.CONFIRM);
         param1["panelMC"]["btnComfirm"].filters = [this.dimFilter];
      }
      
      public function onExit(param1:MovieClip) : void
      {
         param1.gotoAndStop(Timeline.IDLE);
         Central.panel.getInstance().hide(this);
      }
      
      public function runClassSelectionMC() : void
      {
         if(Central.main.getMainChar().getData(DBCharacterData.CONTROL) == 0)
         {
            this["classSelectionMC"].gotoAndPlay(2);
         }
         else
         {
            this.curClass = Central.main.getMainChar().getData(DBCharacterData.CONTROL);
            MovieClip(this.parent)["rewardAni"].thisType = this.curClass;
            this.play();
         }
      }
      
      public function initClassBtnTitle(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            param1[CLASS_BTN_NAME_ARR[_loc2_]]["classTitle"].text = this.langLibArr[1 + _loc2_];
            param1[CLASS_BTN_NAME_ARR[_loc2_]]["highlightMC"].visible = false;
            _loc2_++;
         }
      }
      
      public function initClassBtn(param1:MovieClip) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = null;
         param1.stop();
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            _loc3_ = new skillToolTip();
            param1[CLASS_BTN_NAME_ARR[_loc2_]].addEventListener(MouseEvent.CLICK,this.changeClass);
            param1[CLASS_BTN_NAME_ARR[_loc2_]].addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverClassBtn);
            param1[CLASS_BTN_NAME_ARR[_loc2_]].addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutClassBtn);
            param1[CLASS_BTN_NAME_ARR[_loc2_]].thisType = _loc2_ + 1;
            param1["tooltipHolder" + (_loc2_ + 1)].addChild(_loc3_);
            param1["tooltipHolder" + (_loc2_ + 1)].visible = false;
            _loc2_++;
         }
      }
      
      public function initClassBtnInfo(param1:MovieClip) : void
      {
         var _loc2_:uint = uint(String(param1.parent.name).substr(13));
         var _loc3_:MovieClip = Central.main.getLib(this.skillArr[_loc2_ - 1].swfName);
         var _loc4_:uint = uint(this.skillArr[_loc2_ - 1].damage);
         var _loc5_:uint = 700 + (Central.main.getMainChar().getLevel() - 60) * 64;
         var _loc6_:uint = 1000 + (Central.main.getMainChar().getLevel() - 60) * 70;
         if(this.skillArr[_loc2_ - 1].skill_hit_num >= 2)
         {
            _loc4_ = Math.round(this.skillArr[_loc2_ - 1].damage * this.skillArr[_loc2_ - 1].skill_hit_num);
         }
         param1["iconMC"]["iconHolder"].addChild(_loc3_);
         param1["skillNameTxt"].text = this.skillArr[_loc2_ - 1].name;
         param1["healTxt"].text = "-";
         param1["cooldownTxt"].text = "-";
         if(_loc2_ == 2)
         {
            param1["currskillTxt"].text = String(this.langLibArr[6 + _loc2_ - 1]).replace("[valamount]",_loc5_);
         }
         else if(_loc2_ == 5)
         {
            param1["currskillTxt"].text = String(this.langLibArr[6 + _loc2_ - 1]).replace("[valamount]",_loc6_);
         }
         else
         {
            param1["currskillTxt"].text = this.langLibArr[6 + _loc2_ - 1];
         }
         param1["healIcon"].visible = false;
         param1["classMC"].gotoAndStop(_loc2_ + 1);
         if(this.skillArr[_loc2_ - 1].effect)
         {
            if(this.skillArr[_loc2_ - 1].effect.type == SkillData.EFFECT_TYPE_HEAL)
            {
               param1["healIcon"].visible = true;
               param1["damageIcon"].visible = false;
            }
         }
      }
      
      private function skillIDtoSwfName(param1:String) : String
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = Central.main.SKILL_DATA_ARR;
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            if(_loc3_[_loc2_].id == param1)
            {
               return _loc3_[_loc2_].swfName;
            }
            _loc2_++;
         }
         return null;
      }
      
      public function stageMcCreateBtn(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:Boolean = false;
         param1.stop();
         this["panel"]["panelMC"]["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
      }
      
      private function changeClass(param1:MouseEvent = null) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = this["classSelectionMC"]["panelMC"];
         _loc3_["btnComfirm"].filters = null;
         this.curClass = param1.currentTarget.thisType;
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            if(this.curClass == _loc2_ + 1)
            {
               if(_loc3_[CLASS_BTN_NAME_ARR[_loc2_]].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_[CLASS_BTN_NAME_ARR[_loc2_]].removeEventListener(MouseEvent.CLICK,this.changeClass);
               }
               _loc3_[CLASS_BTN_NAME_ARR[_loc2_]]["highlightMC"].visible = true;
            }
            else
            {
               if(!_loc3_[CLASS_BTN_NAME_ARR[_loc2_]].hasEventListener(MouseEvent.CLICK))
               {
                  _loc3_[CLASS_BTN_NAME_ARR[_loc2_]].addEventListener(MouseEvent.CLICK,this.changeClass);
               }
               _loc3_[CLASS_BTN_NAME_ARR[_loc2_]]["highlightMC"].visible = false;
            }
            _loc2_++;
         }
         if(!_loc3_["btnComfirm"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(_loc3_["btnComfirm"],this.gotoConfirmClass,ButtonData.CONFIRM);
         }
      }
      
      private function gotoConfirmClass(param1:MouseEvent = null) : void
      {
         var _loc2_:String = String(this.langLibArr[15]).replace("[classname]",this.langLibArr[1 + this.curClass - 1]);
         Central.main.showConfirmation(_loc2_,this.confirmChangeClass,this.notConfirmChangeClass);
      }
      
      private function notConfirmChangeClass() : void
      {
      }
      
      private function confirmChangeClass() : void
      {
         MovieClip(this.parent)["rewardAni"].thisType = this.curClass;
         this["classSelectionMC"].gotoAndStop(Timeline.IDLE);
         this.play();
      }
      
      public function initCertInfo(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = Central.main.getMainChar().getHead();
         _loc2_.scaleX = 2.5;
         _loc2_.scaleY = 2.5;
         this["iconHolder"].addChild(_loc2_);
         this["titleTxt"].text = Central.main.langLib.get(1433);
         this["nameTxt"].text = this.langLibArr[11];
         this["nameField"].text = Central.main.getMainChar().getData(DBCharacterData.NAME);
         this["rankTxt"].text = this.langLibArr[12];
         this["classTxt"].text = this.langLibArr[13];
      }
      
      public function initCertBadgeAni(param1:MovieClip) : void
      {
         if(Central.main.getMainChar().checkMissionRecord(this.EXAM_SPECIAL_JOUNIN_ARR[1][12]).success > 0)
         {
            this["badgeNorAni"].visible = false;
         }
         else
         {
            this["badgeGenAni"].visible = false;
         }
      }
      
      public function initCertBadge(param1:MovieClip) : void
      {
         if(Central.main.getMainChar().checkMissionRecord(this.EXAM_SPECIAL_JOUNIN_ARR[1][12]).success > 0)
         {
            this["badgeMC"].gotoAndStop("genius");
         }
      }
      
      public function initCertClass(param1:MovieClip) : void
      {
         this["iconMC"].gotoAndStop("class" + this.curClass);
      }
      
      public function initGoBtn(param1:MovieClip) : void
      {
         this.enableButton(this["btnGo"],this.gotoGetReward,ButtonData.CONFIRM);
      }
      
      private function gotoGetReward(param1:MouseEvent = null) : void
      {
         this.gotoAndStop(1);
         MovieClip(this.parent)["rewardAni"].play();
      }
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = false;
         param1.gotoAndStop(1);
         if(param1.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            param1.removeEventListener(MouseEvent.MOUSE_OUT,this.mouseOutEffect);
         }
         if(param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.removeEventListener(MouseEvent.MOUSE_OVER,this.mouseOverEffect);
         }
         if(param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
         }
         if(param3 != null && param3 != "")
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
      }
      
      private function enableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = true;
         param1.gotoAndStop(1);
         if(!param1.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            param1.addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutEffect);
         }
         if(!param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverEffect);
         }
         if(!param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.addEventListener(MouseEvent.CLICK,param2);
         }
         if(param3 != null && param3 != "")
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
      }
      
      private function mouseOutEffect(param1:MouseEvent = null) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      private function mouseOverEffect(param1:MouseEvent = null) : void
      {
         param1.currentTarget.gotoAndStop(2);
      }
      
      private function mouseOutClassBtn(param1:MouseEvent = null) : void
      {
         var _loc2_:uint = uint(param1.currentTarget.thisType);
         param1.currentTarget.gotoAndStop(1);
         this["classSelectionMC"]["panelMC"]["tooltipHolder" + _loc2_].visible = false;
      }
      
      private function mouseOverClassBtn(param1:MouseEvent = null) : void
      {
         var _loc2_:uint = uint(param1.currentTarget.thisType);
         param1.currentTarget.gotoAndStop(2);
         this["classSelectionMC"]["panelMC"]["tooltipHolder" + _loc2_].visible = true;
      }
      
      private function mouseMoveClassBtn(param1:MouseEvent = null) : void
      {
         var _loc2_:uint = uint(param1.currentTarget.thisType);
         this["classSelectionMC"]["panelMC"]["tooltipHolder" + _loc2_].x = mouseX;
         this["classSelectionMC"]["panelMC"]["tooltipHolder" + _loc2_].y = mouseY - 150;
      }
      
      internal function frame1() : *
      {
         this.stop();
         MovieClip(this).onIdle(this);
      }
      
      internal function frame155() : *
      {
         this.initCertBadgeAni(this);
      }
      
      internal function frame224() : *
      {
         this.initCertInfo(this);
      }
      
      internal function frame227() : *
      {
         this.initCertBadge(this);
      }
      
      internal function frame230() : *
      {
         this.stop();
         this.runClassSelectionMC();
      }
      
      internal function frame231() : *
      {
         this.initCertClass(this);
      }
      
      internal function frame245() : *
      {
         this.stop();
         this.initGoBtn(this);
      }
   }
}

