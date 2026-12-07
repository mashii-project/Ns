package ninjasaga.linkage
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol118")]
   public class EmblemClaimChange extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var iscUpgrade:Boolean = false;
      
      public function EmblemClaimChange()
      {
         addFrameScript(0,this.frame1,8,this.frame9,12,this.frame13,28,this.frame29);
         super();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "忍者紋章升級頁面" : "Emblem Upgrade Page",["subTitleTxt"],this.isZh ? "新的忍者紋章將會獲得每天30次的15%經驗加成代替每天升級" : "You can upgrade/downgrade your emblem type every 3 days.",["dailyTxt2"],this.isZh ? "升級到新的忍者紋章後將不能復原" : "Daily XP Bonus on Battle for 30 times.",["dailyTxt1"],this.isZh ? "選擇保留可於以後再升級" : "Daily level up.",["tab1","titleTxt1"],this.isZh ? "舊系統" : "Old Emblem",["tab2","titleTxt1"],this.isZh ? "新系統" : "New Emblem"];
         this.panelContent.arrB = [["tab1","oldBtn"],this.hide,this.isZh ? "保留" : "Current",false,["tab2","newBtn"],this.showPopup,this.isZh ? "升級" : "Upgrade",true];
         this.panelContent.arrC = [["btnClose"],this.hidePopup,true];
         this.panelContent.arrE = [["zh_0"],this.isZh,["en_0"],!this.isZh,["oneYearTokenIcon"],false,["oneYearTokenIcon2"],false,["btnHelp"],false];
         this.panelContent.arrF = [["tab1","icon"],"<font size=\'16\'>" + (this.isZh ? "每日免費升級(至等級80)" : "Daily Instant Level Up (Up to Level 80)") + "</font>",["xpIcon"],"<font size=\'16\'>" + (this.isZh ? "每日經驗加乘(30次)" : "Daily XP Bonus on Battle for 30 times") + "</font>"];
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         this.loadPanelContent();
      }
      
      private function hide(param1:MouseEvent = null) : *
      {
         this.gotoAndPlay(Timeline.EXIT);
         if(this.iscUpgrade)
         {
            Central.main.loadPopupPanel("popup_emblemClaim_other","ninjasaga.linkage.EmblemClaim");
         }
         else
         {
            Central.main.loadPopupPanel("popup_emblemClaim","ninjasaga.linkage.EmblemUserDailyLoginGift");
         }
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         switch(evt.currentTarget.name)
         {
            case "newBtn":
               Central.main.showConfirmation(this.isZh ? "是否升級做新系統？（升級後將無法復原）" : "Confirm to upgrade new system? (can change it back every day after server time reset)",this.confirmUpgrade,function():*
               {
               });
         }
      }
      
      private function confirmUpgrade() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.upgradeEmblemType",[Account.getAccountSessionKey()],this.upgradeResponse);
      }
      
      private function upgradeResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(param1.days_left > 0)
            {
               Central.main.showOk("You have to wait " + param1.days_left + " more " + (param1.days_left > 1 ? "days" : "day") + " to upgrade.");
               return;
            }
            Central.main.extraData.emblem_xp_bonus_times = 0;
            Central.main.extraData.emblem_xp_bonus_claim = true;
            Central.main.extraData.emblem_type = 2;
            this.iscUpgrade = true;
            this.hide();
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame13() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

