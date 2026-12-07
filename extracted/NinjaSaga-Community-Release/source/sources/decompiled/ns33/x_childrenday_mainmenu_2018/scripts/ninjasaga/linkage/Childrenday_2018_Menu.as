package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.Timeline;
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class Childrenday_2018_Menu extends PanelBase
   {
      
      public var FatherDays2017_icon:MovieClip;
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var rewardList:Array = ["pet210","pet211","wpn1460","wpn1461","wpn1462","wpn1463"];
      
      private var popupMc:MovieClip;
      
      private var totalStamp:int;
      
      private var isClaim:Boolean = false;
      
      private var isClaimRed:Boolean = false;
      
      private var emUser:int = 1000;
      
      private var freeUser:int = 1500;
      
      private var spendToken:int;
      
      private var page:int = 1;
      
      private var b:int = 2;
      
      public function Childrenday_2018_Menu()
      {
         super();
         if(int(Central.main.getMainChar().getGender()) == 1)
         {
            this.rewardList = ["pet210","pet211","wpn1460","wpn1461","wpn1462","wpn1463"];
         }
         else
         {
            this.rewardList = ["pet210","pet211","wpn1460","wpn1461","wpn1462","wpn1463"];
         }
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "2026 兒童節" : "Children’s Day 2026"];
         this.panelContent.arrB = [["packagebtn"],this.showPopup,this.isZh ? "忍者套裝" : "Ninja Package",true,["battlebtn"],this.showPopup,this.isZh ? "戰鬥" : "Battle",true,["skillpackagebtn"],this.showPopup,this.isZh ? "忍術套裝" : "Skill Package",true];
         this.panelContent.arrC = [["btnClose"],this.hidePopupAndBack,true,["popupRewardList","panel","btnClose"],this.hidePopup,true];
         this.panelContent.arrE = [];
         this.panelContent.arrF = [];
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("material_house");
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function show() : void
      {
         this["panel"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this["panel"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function getStatus(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
         }
         Central.main.hideAmfLoading();
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.8;
         }
         this.loadPanelContent();
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "battlebtn":
               Central.panel.getInstance().hide(this);
               Central.panel.getInstance().show("Panel_FathersDay2016_special_enemy");
               break;
            case "skillpackagebtn":
               Central.panel.getInstance().hide(this);
               Central.main.loadPopupPanel("childrenday_2018skill_package","ninjasaga.linkage.Childrenday_2018_package");
               break;
            case "packagebtn":
               Central.panel.getInstance().hide(this);
               Central.main.loadPopupPanel("popup_childrenday_package_2018","ninjasaga.linkage.Childrenday2018ClothingPackage");
         }
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "popupRewardList":
               _loc3_ = 0;
               while(_loc3_ <= 5)
               {
                  param1["IconMc2_" + _loc3_]["newMc"].visible = false;
                  Central.main.showIconData(param1["IconMc2_" + _loc3_],this.rewardList[_loc3_]);
                  if(_loc3_ <= 1)
                  {
                     param1["IconMc2_" + _loc3_]["newMc"].visible = true;
                  }
                  _loc3_++;
               }
               _loc2_ = 6;
               while(_loc2_ <= 29)
               {
                  param1["IconMc2_" + _loc2_].visible = false;
                  _loc2_++;
               }
         }
         this.loadPanelContent();
      }
      
      private function reNextPage(param1:MouseEvent = null) : void
      {
         var _loc2_:int = 0;
         ++this.page;
         if(this.page > 3)
         {
            this.page = 1;
         }
         if(this.page == 1)
         {
            _loc2_ = 0;
            while(_loc2_ <= 11)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_]["newMc"].visible = false;
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = true;
               Central.main.showIconData(this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_],this.rewardList[_loc2_]);
               if(_loc2_ <= 4)
               {
                  this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_]["newMc"].visible = true;
               }
               _loc2_++;
            }
            _loc2_ = 12;
            while(_loc2_ <= 29)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = false;
               _loc2_++;
            }
         }
         else if(this.page == 2)
         {
            _loc2_ = 0;
            while(_loc2_ <= 11)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = false;
               _loc2_++;
            }
            _loc2_ = 12;
            while(_loc2_ <= 23)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_]["newMc"].visible = false;
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = true;
               Central.main.showIconData(this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_],this.rewardList[_loc2_]);
               _loc2_++;
            }
            _loc2_ = 24;
            while(_loc2_ <= 29)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = false;
               _loc2_++;
            }
         }
         else if(this.page == 3)
         {
            _loc2_ = 0;
            while(_loc2_ <= 23)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = false;
               _loc2_++;
            }
            _loc2_ = 24;
            while(_loc2_ <= 29)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_]["newMc"].visible = false;
               this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_].visible = true;
               Central.main.showIconData(this.mc["popupRewardList"]["panel"]["IconMc2_" + _loc2_],this.rewardList[_loc2_]);
               _loc2_++;
            }
         }
      }
      
      private function rePrevPage(param1:MouseEvent = null) : void
      {
         --this.page;
         if(this.page < 1)
         {
            this.page = 3;
         }
         if(this.page == 1)
         {
            this.b = 0;
            while(this.b <= 11)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b]["newMc"].visible = false;
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = true;
               Central.main.showIconData(this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b],this.rewardList[this.b]);
               if(this.b <= 4)
               {
                  this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b]["newMc"].visible = true;
               }
               ++this.b;
            }
            this.b = 12;
            while(this.b <= 29)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = false;
               ++this.b;
            }
         }
         else if(this.page == 2)
         {
            this.b = 0;
            while(this.b <= 11)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = false;
               ++this.b;
            }
            this.b = 12;
            while(this.b <= 23)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b]["newMc"].visible = false;
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = true;
               Central.main.showIconData(this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b],this.rewardList[this.b]);
               ++this.b;
            }
            this.b = 24;
            while(this.b <= 29)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = false;
               ++this.b;
            }
         }
         else if(this.page == 3)
         {
            this.b = 0;
            while(this.b <= 23)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = false;
               ++this.b;
            }
            this.b = 24;
            while(this.b <= 29)
            {
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b]["newMc"].visible = false;
               this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b].visible = true;
               Central.main.showIconData(this.mc["popupRewardList"]["panel"]["IconMc2_" + this.b],this.rewardList[this.b]);
               ++this.b;
            }
         }
      }
      
      private function hidePopupAndBack(param1:MouseEvent) : *
      {
         this["panel"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
   }
}

