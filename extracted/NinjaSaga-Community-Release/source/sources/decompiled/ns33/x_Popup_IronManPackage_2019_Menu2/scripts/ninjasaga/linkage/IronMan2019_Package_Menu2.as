package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class IronMan2019_Package_Menu2 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      private var BtnStatus:String = "";
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      public function IronMan2019_Package_Menu2()
      {
         super();
         this.langArr = Central.main.langLib.get(1808);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
         Central.main.updateMenu();
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
         switch(this.BtnStatus)
         {
            case "0":
               Central.main.loadPopupPanel("popup_IronManClothing_package_2016","ninjasaga.linkage.IronMan_2016_Clothing");
               break;
            case "1":
               Central.main.loadPopupPanel("Popup_skill701_2019_Package","ninjasaga.linkage.Skill701_Package2");
         }
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         param1 = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleX = 0.75;
            param1.scaleY = 0.75;
            param1.x += 100;
         }
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "限時優惠 - 鐵愛國者" : "Limited Offer - Iron Patriot";
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.initButton(param1["Btn0"],this.gotoExit,AppData.lang == AppData.ZH ? "忍者套裝" : "Package");
         Central.main.initButton(param1["Btn1"],this.gotoExit,AppData.lang == AppData.ZH ? "忍術套裝" : "Skill Package");
      }
      
      public function onShowStoryLine(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["descTxt"].text = this.langArr[5];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hidePopupStoryLine);
      }
      
      private function hidePopupStoryLine(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupStoryLine"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function gotoStory(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupStoryLine"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoExit(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         this.BtnStatus = _loc2_.replace("Btn","");
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
   }
}

