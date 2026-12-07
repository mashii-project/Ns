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
   public class SakuraMenu2016 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      private var BtnStatus:String = "";
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      public function SakuraMenu2016()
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
               Central.panel.getInstance().show("Popup_SakuraFestival_2016_Battle");
               break;
            case "1":
               Central.main.loadPopupPanel("Popup_Sakura_Event_2016_Package","ninjasaga.linkage.Sakura_2018_package");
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
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "櫻花背後的惡魔" : "The Demons Behind Sakura";
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.initButton(param1["Btn0"],this.gotoExit,this.langArr[2]);
         Central.main.initButton(param1["storyBtn"],this.gotoStory,AppData.lang == AppData.ZH ? "故事" : "Story");
         Central.main.initButton(param1["Btn1"],this.gotoExit,AppData.lang == AppData.ZH ? "忍術套裝" : "Package");
      }
      
      public function onShowStoryLine(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "故事" : "Story";
         param1["descTxt"].text = AppData.lang == AppData.ZH ? "櫻花綻放之時, 總有邪魔之物出現。 為了守護大家欣賞櫻花的心情, 絕對不能讓魔物們在村子裏四處破壞。由於魔物的數量眾多, 忍者們可以用封印卷把魔物們封印以節省時間! 快盡您所能封印所有魔物, 維持火之村的和平吧!" : "Demons had always appeared during the blossoming of the cherry trees. In order to provide a peaceful environment for everyone to admire the view of the cherry blossom, the ninjas must prevent the demons from wreaking havoc in the village.\n\n As there are large number of demons, ninjas can use seals to summon demons for saving time. Try your best to summon all the demons now!";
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

