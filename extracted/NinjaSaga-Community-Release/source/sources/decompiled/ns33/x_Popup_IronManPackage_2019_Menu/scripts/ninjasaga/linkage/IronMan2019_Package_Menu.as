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
   public class IronMan2019_Package_Menu extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      private var BtnStatus:String = "";
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      public function IronMan2019_Package_Menu()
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
               Central.main.loadPopupPanel("popup_IronManClothing_package_2019","ninjasaga.linkage.IronMan_2019_Clothing");
               break;
            case "1":
               Central.main.loadPopupPanel("popup_phantom_impulse_skill_2019","ninjasaga.linkage.SpecialTraining2019");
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
            param1.scaleY = 0.8;
         }
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "限時優惠 - 戰鬥靈魂" : "Limited Offer - Battle Soul";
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

