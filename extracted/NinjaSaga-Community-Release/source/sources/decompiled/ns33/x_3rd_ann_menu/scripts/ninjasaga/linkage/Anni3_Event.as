package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.Toolkit;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class Anni3_Event extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.1);
      
      private var langArr:Array;
      
      private var charLevel:int = Central.main.getMainChar().getLevel();
      
      private var ITEM_PER_PAGE:int = 5;
      
      private var curFrame:String = "";
      
      private var selectedFlag:Array = [0,0];
      
      private var FlagCanSelect:Array = [];
      
      private var SoccerPrice:int = 20;
      
      private var totalPage:int = 0;
      
      private var curPage:int = 0;
      
      private var EventOver:Boolean = true;
      
      private var PrizeList:Array = ["set_1278","set_1280","back_318","back_319","back_320","back_321","back_322","wpn_879","wpn_880","wpn_881","wpn_882","wpn_883","skill_420","skill_425","skill_430","skill_421","skill_426","skill_431","skill_422","skill_427","skill_432","skill_424","skill_429","skill_434","skill_423","skill_428","skill_433"];
      
      public function Anni3_Event()
      {
         super();
         this.langArr = Central.main.langLib.get(1682);
         this.curPage = 1;
         if(int(Central.main.getMainChar().getGender()) == 1)
         {
            this.PrizeList = ["set_1279","set_1281","back_318","back_319","back_320","back_321","back_322","wpn_879","wpn_880","wpn_881","wpn_882","wpn_883","skill_420","skill_425","skill_430","skill_421","skill_426","skill_431","skill_422","skill_427","skill_432","skill_424","skill_429","skill_434","skill_423","skill_428","skill_433"];
         }
         else
         {
            this.PrizeList = ["set_1278","set_1280","back_318","back_319","back_320","back_321","back_322","wpn_879","wpn_880","wpn_881","wpn_882","wpn_883","skill_420","skill_425","skill_430","skill_421","skill_426","skill_431","skill_422","skill_427","skill_432","skill_424","skill_429","skill_434","skill_423","skill_428","skill_433"];
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         param1 = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.75;
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["titleTxt"].text = this.langArr[0];
         param1["dateTxt"].text = this.langArr[1];
         param1["subtitleTxt"].text = this.langArr[2];
         param1["dec1Txt"].text = this.langArr[3];
         param1["dec2Txt"].text = this.langArr[5];
         param1["dec3Txt"].text = this.langArr[6];
         param1["dec4Txt"].text = this.langArr[21];
         param1["dec5Txt"].text = this.langArr[22];
         param1["dec5Txt"].visible = false;
         if(Central.main.getMainChar().getLevel() >= 2)
         {
            Central.main.initButton(param1["FightingBtn"],this.gotoAnniArena,this.langArr[7]);
            param1["FightingBtn"].filters = null;
         }
         else
         {
            Central.main.disableButton(param1["FightingBtn"],this.gotoAnniArena,this.langArr[7]);
            Central.main.showDynamicTooltip(param1["FightingBtn"],String("<font size=\'16\'>" + Central.main.langLib.get(1685)[45] + "</font>"));
            param1["FightingBtn"].filters = [this.dimFilter];
         }
         Central.main.initButton(param1["MaterialHouseBtn"],this.gotoMaterialHouse,this.langArr[8]);
         Central.main.initButton(param1["RewardListBtn"],this.gotoPrizeList,this.langArr[9]);
         Central.main.initButton(param1["ConsumBtn"],this.gotoConsumption,this.langArr[19]);
         Central.main.initButton(param1["ScratchCardBtn"],this.gotoScratchCard,this.langArr[20]);
         Central.main.initButton(param1["medalBtn"],this.gotoOlympic,this.langArr[23]);
         param1["dialogueMC"]["dialogueTxt"].text = this.langArr[24];
         param1["medalBtn"].visible = false;
         param1["ScratchCardBtn"].visible = false;
      }
      
      private function gotoAnniArena(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("3rd_ann_arena");
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("material_house");
      }
      
      private function gotoScratchCard(param1:MouseEvent) : void
      {
         this.onExit();
         Central.main.loadPopupPanel("popup_3rd_ann_scratch_card","ninjasaga.linkage.Anni3_ScratchCard");
      }
      
      private function gotoOlympic(param1:MouseEvent) : void
      {
         this.onExit();
         Central.main.loadPopupPanel("popup_olympic_2012","ninjasaga.linkage.OlympicDisplay");
      }
      
      private function gotoConsumption(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("3rd_ann_consumption");
      }
      
      private function gotoPrizeList(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupPrizeListMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function hidePrizeList(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupPrizeListMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onShowPrizeList(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         param1 = param1["panelMC"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hidePrizeList);
         param1["titleTxt"].text = this.langArr[10];
         param1["dec4Txt"].text = this.langArr[14];
         param1["dec5Txt"].text = this.langArr[15];
         param1["dec5Txt"].visible = false;
         param1["dec6Txt"].text = this.langArr[16];
         param1["dec7Txt"].text = this.langArr[17];
         param1["dec8Txt"].text = this.langArr[18];
         _loc3_ = 0;
         while(_loc3_ < this.PrizeList.length)
         {
            GF.removeAllChild(param1["Icon" + _loc3_]["skillIcon"]["iconHolder"]);
            GF.removeAllChild(param1["Icon" + _loc3_]["rewardIcon"]["iconHolder"]);
            _loc4_ = this.PrizeList[_loc3_].split("_");
            _loc2_ = Toolkit.getDisplayData(String(_loc4_[0] + _loc4_[1]));
            if(String(_loc4_[0]).indexOf("skill") >= 0)
            {
               param1["Icon" + _loc3_]["skillIcon"].visible = true;
               param1["Icon" + _loc3_]["rewardIcon"].visible = false;
               param1["Icon" + _loc3_]["amountTxt"].visible = false;
               param1["Icon" + _loc3_]["skillIcon"]["iconHolder"].addChild(_loc2_.mc);
            }
            else
            {
               param1["Icon" + _loc3_]["rewardIcon"].visible = true;
               param1["Icon" + _loc3_]["skillIcon"].visible = false;
               param1["Icon" + _loc3_]["amountTxt"].visible = false;
               param1["Icon" + _loc3_]["rewardIcon"]["iconHolder"].addChild(_loc2_.mc);
               if(_loc4_.length > 2)
               {
                  _loc2_.amount = Number(_loc4_[2]);
                  param1["Icon" + _loc3_]["amountTxt"].visible = true;
                  param1["Icon" + _loc3_]["amountTxt"].text = "x" + _loc2_.amount;
               }
            }
            Central.main.showDynamicTooltip(param1["Icon" + _loc3_],String("<font size=\'16\'>" + _loc2_.tooltip + "</font>"));
            _loc3_++;
         }
      }
   }
}

