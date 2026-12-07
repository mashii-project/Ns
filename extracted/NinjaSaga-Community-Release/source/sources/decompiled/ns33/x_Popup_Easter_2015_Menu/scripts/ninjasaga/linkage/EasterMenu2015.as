package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class EasterMenu2015 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      private var remain:int = 0;
      
      private var BtnStatus:String = "";
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      public function EasterMenu2015()
      {
         super();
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
            case "1":
               Central.main.loadPopupPanel("Popup_Easter_Event_2015_Package","ninjasaga.linkage.Easter2015Package");
               break;
            case "2":
               Central.panel.getInstance().show("Panel_Easter_2015_Gashapon");
               break;
            case "3":
               Central.panel.getInstance().show("Popup_Easter_Event_2015_Rankinglist");
               break;
            case "0":
               Central.panel.getInstance().show("Panel_Easter_2015_battle");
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
            param1.scaleY = 0.7;
         }
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "復活節2026" : "Easter 2026";
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.initButton(param1["Btn4"],this.gotoStory,AppData.lang == AppData.ZH ? "故事" : "Story");
         Central.main.initButton(param1["Btn0"],this.gotoExit,ButtonData.BATTLE);
         Central.main.initButton(param1["Btn3"],this.gotoExit,ButtonData.RANK);
         if(Central.main.extraData.easter_rank_end)
         {
            param1["Btn3"]["txt"].text += AppData.lang == AppData.ZH ? "(完結)" : "(End)";
         }
         Central.main.initButton(param1["Btn1"],this.gotoExit,AppData.lang == AppData.ZH ? "套裝" : "Package");
         Central.main.initButton(param1["Btn2"],this.gotoExit,AppData.lang == AppData.ZH ? "扭蛋機" : "Gacha");
         Central.main.initButton(param1["Btn5"],this.gotoAskFriend,AppData.lang == AppData.ZH ? "問朋友" : "Ask Friend");
         param1["Btn5"].visible = false;
      }
      
      public function onShowStoryLine(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "故事" : "Story";
         param1["descTxt"].text = AppData.lang == AppData.ZH ? "在神秘島上, 土著們都在為慶祝復活節的營火晚會而作準備, 突然間, 天色一變, 一團散發著邢惡氣色的黑雲把地上所有生物的靈魂吞噬, 火之村的忍者們, 現在就接受這個特殊的等級任務, 幫助那些被黑暗所吞噬的生物吧!" : "On a mystery Island far far away, there is a village of aboriginals with gentle and merry nature. One day, while they\'re preparing a bonfire for Easter day, a cloud of evil aura crawled up the shore and turned every living creatures and nonliving statues into evil beings.\r\nNinjas of Fire, we need to help those innocent victims. Let\'s take this special rank mission and help that village.";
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
      
      private function gotoAskFriend(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("InviteToken.getTokenClaimStatus",[Central.main.account.getAccountSessionKey()],this.showAskFriend);
      }
      
      private function showAskFriend(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.remain = param1.result.remain;
            this["panelMC"]["panelMC"]["popupAskFriend"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShowAskFriend(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["titleTxt"].text = AppData.lang == AppData.ZH ? "朋友禮品" : "Request Friend for Gift";
         param1["descTxt"].text = AppData.lang == AppData.ZH ? "讓朋友們每天送你: 2個藍幣, 2個巨人金幣及2點復活節活動分數" : "Request your friend to return you FREE 2 Tokens, 2 Moai Gold Coins and 2 Easter Event Points daily.";
         param1["displayTxt2"].text = AppData.lang == AppData.ZH ? "今天禮物限額" : "Today\'s free gift quota left";
         param1["descTxt3"].text = AppData.lang == AppData.ZH ? "每天最高領取數量: 10" : "Maximum daily gift: 10";
         param1["user_point"].text = this.remain;
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideAskFriend);
         Central.main.initButton(param1["shareBtn"],this.gotoSendRequest,AppData.lang == AppData.ZH ? "請求" : "Request");
      }
      
      private function hideAskFriend(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["popupAskFriend"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function gotoSendRequest(param1:MouseEvent) : void
      {
         var _loc2_:String = "test";
         Central.sns.sendRequestNotify(Central.main.langLib.get(1615)[37].replace("[Item]",_loc2_),_loc2_,"easter_token_gift","");
      }
   }
}

