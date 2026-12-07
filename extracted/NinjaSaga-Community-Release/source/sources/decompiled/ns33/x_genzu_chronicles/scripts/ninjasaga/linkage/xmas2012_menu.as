package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class xmas2012_menu extends MovieClip
   {
      
      private static const EVENT_STATUS_WEEK_1:int = 1;
      
      private static const EVENT_STATUS_WEEK_2:int = 2;
      
      private static const EVENT_STATUS_WEEK_3:int = 3;
      
      private static const BTN_STATUS_STORY:int = 1;
      
      private static const BTN_STATUS_BATTLE:int = 2;
      
      private static const BTN_STATUS_MATERIALHOUSE:int = 3;
      
      private static const BOSS_STATUS_NOTWIN:* = 0;
      
      private static const BOSS_STATUS_ISWIN:* = 1;
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.4);
      
      private var langArr:Array;
      
      private var EventOver:Boolean = true;
      
      private var EventStatus:int = 0;
      
      private var BtnStatus:int = 0;
      
      private var BossStatus:int = 0;
      
      private var storyData:String = "";
      
      private const STORY_1:String = "Chapter 1 - Enter Genzu!\n\nGenzu just got promoted to Jonin, but there\'s been a bombing incident in the Village, who could be behind this?";
      
      private const STORY_2:String = "Chapter 2 - Too much to handle!\n\nOne thing after another... A massive beast has appeared in the Village, what will Genzu do about it? Can he handle this alone?";
      
      private const STORY_3:String = "Chapter 3 - Introduction\n\nThe masterminds behind the incidents appeared, how will Genzu handle this confrontation?";
      
      private const STORY_4:String = "Chapter 4 - He of the beginning...\n\nIt was him all along, the real boss behind all of it appeared.";
      
      public function xmas2012_menu()
      {
         super();
         this.langArr = Central.main.langLib.get(1700);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
         switch(this.BtnStatus)
         {
            case BTN_STATUS_STORY:
               Central.main.showOk(this.storyData);
               break;
            case BTN_STATUS_BATTLE:
               Central.panel.getInstance().show("hunting_house");
               break;
            case BTN_STATUS_MATERIALHOUSE:
               Central.panel.getInstance().show("material_house");
         }
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndStop(Timeline.SHOW);
         Central.main.showAmfLoading();
         Central.main.amfClient.service("GenzusEvent.getStoryStatus",[Account.getAccountSessionKey()],this.getStatusResponse);
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function getStatusResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.EventStatus = param1.story_status;
            this.BossStatus = param1.reward_status;
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         param1 = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.75;
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["titleTxt"].text = "Genzu\'s Chronicles";
         param1["dateTxt"].text = "Ends in September 20, 2026";
         Central.main.initButton(param1["BattleBtn"],this.gotoBattle,this.langArr[11]);
         Central.main.initButton(param1["MaterialHouseBtn"],this.gotoMaterialHouse,this.langArr[12]);
         param1["stage1"]["descTxt"].text = "Chapter 1 - Enter Genzu!";
         param1["stage1"]["comeTxt"].text = "Jul 23 - Aug 6";
         param1["stage1"]["bgMC"].gotoAndStop("stage1");
         param1["stage2"]["descTxt"].text = "Chapter 2 - Too much to handle!";
         param1["stage2"]["comeTxt"].text = "Aug 7 - Aug 21";
         param1["stage2"]["bgMC"].gotoAndStop("stage2");
         param1["stage3"]["descTxt"].text = "Chapter 3 - Introduction";
         param1["stage3"]["comeTxt"].text = "Aug 22 - Sep 5";
         param1["stage3"]["bgMC"].gotoAndStop("stage3");
         param1["stage4"]["descTxt"].text = "Chapter 4 - He of the beginning...";
         param1["stage4"]["comeTxt"].text = "Sep 6 - Sep 20";
         param1["stage4"]["bgMC"].gotoAndStop("stage4");
         this.setupStage(param1["stage1"],1,this.STORY_1);
         this.setupStage(param1["stage2"],2,this.STORY_2);
         this.setupStage(param1["stage3"],3,this.STORY_3);
         this.setupStage(param1["stage4"],4,this.STORY_4);
      }
      
      private function setupStage(param1:MovieClip, param2:int, param3:String) : void
      {
         if(this.EventStatus < param2)
         {
            param1["newMC"].visible = false;
            param1.gotoAndStop("locked");
            param1["comingSoonTxt"].text = this.langArr[13];
            return;
         }
         param1["newMC"].visible = this.EventStatus == param2;
         param1.gotoAndStop("enable");
         Central.main.initButton(param1["StoryBtn"],this.gotoPlayStory,this.langArr[10]);
         param1["StoryBtn"].storyData = param3;
      }
      
      private function gotoBattle(param1:MouseEvent) : void
      {
         this.hide();
         this.BtnStatus = BTN_STATUS_BATTLE;
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         this.hide();
         this.BtnStatus = BTN_STATUS_MATERIALHOUSE;
      }
      
      private function gotoPlayStory(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         this.storyData = _loc2_.storyData;
         Central.main.showOk(this.storyData);
      }
   }
}

