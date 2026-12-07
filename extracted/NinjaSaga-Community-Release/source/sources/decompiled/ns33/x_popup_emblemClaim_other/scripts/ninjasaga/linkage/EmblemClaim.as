package ninjasaga.linkage
{
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol144")]
   public class EmblemClaim extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var token:int;
      
      private var langArr:Array = Central.main.langLib.get(1634);
      
      private var isPremium:Boolean = Central.main.account.getAccountType() == Central.main.account.PREMIUM;
      
      public function EmblemClaim()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,12,this.frame13,28,this.frame29);
         if(Central.main.isTrailEmblem)
         {
            this.token = 5;
         }
         else
         {
            this.token = 10;
         }
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.langArr[0],["subTitleTxt"],this.langArr[1],["dailyTxt"],this.langArr[38],["oneTimeTxt"],this.langArr[39],["goldTxt"],Central.main.getMainChar().getGold(),["tokenTxt"],Central.main.account.getAccountBalance(),["titleTxt1"],this.langArr[2],["titleTxt2"],this.isZh ? "已達上限" : "Out of limit",["comebackTxt"],this.isZh ? "明天再來拿經驗加乘喔!" : "Come back tomorrow",["oneYearTokenIcon","levelTxt"],(Central.main.extraData.emblem_xp_bonus_times ? Central.main.extraData.emblem_xp_bonus_times : 0) + "/30",["oneYearTokenIcon","levelLimitTxt"],this.isZh ? "每日加乘" : "daily bonus",["tab1","tokenIcon","txt"],this.token,["tab1","titleTxt1"],this.langArr[2],["tab1","titleTxt2"],"",["tab1","comebackTxt"],this.langArr[5],["tab1","oneYearTokenIcon","tokenTxt"],this.token * 365,["tab1","oneYearTokenIcon","titleTxt"],this.langArr[4],["tab1","oneYearTokenIcon","skillTxt"],"",["tab1","oneYearTokenIcon","levelTxt"],"",["tab1","oneYearTokenIcon","levelLimitTxt"],"",["tab2","tokenIcon"
         ,"txt"],10,["tab2","titleTxt1"],this.langArr[2],["tab2","titleTxt2"],"",["tab2","comebackTxt"],"",["tab2","oneYearTokenIcon","tokenTxt"],"",["tab2","oneYearTokenIcon","titleTxt"],this.langArr[27],["tab2","oneYearTokenIcon","skillTxt"],this.langArr[26],["tab2","oneYearTokenIcon","levelTxt"],"",["tab2","oneYearTokenIcon","levelLimitTxt"],""];
         this.panelContent.arrB = [["convertBtn"],Central.main.gotoPaymentGateway,ButtonData.BUYGOLD,true,["getMoreBtn"],Central.main.gotoPaymentGateway,ButtonData.GETMORE,true,["claimBtn"],this.claimXpBonus,ButtonData.CLAIM,true,["tab1","claimBtn"],this.claimToken,ButtonData.CLAIM,true,["tab2","claimBtn"],this.claimSkill,ButtonData.CLAIM,true,["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW,true,["tab1","upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW,true,["tab2","upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW,true];
         this.panelContent.arrC = [["btnClose"],this.hidePopup,true];
         this.panelContent.arrE = [["Icon"],false,["tab2","oneYearTokenIcon","icon"],false,["claimBtn"],this.isPremium && Central.main.extraData.emblem_xp_bonus_claim && Central.main.extraData.emblem_xp_bonus_times < 30,["tab1","claimBtn"],this.isPremium && Central.main.premium_daily_token,["tab2","claimBtn"],true,["upgradeBtn"],!this.isPremium,["tab1","upgradeBtn"],!this.isPremium,["tab2","upgradeBtn"],false,["titleTxt2"],Central.main.extraData.emblem_xp_bonus_times == 30 && Central.main.extraData.emblem_xp_bonus_claim,["comebackTxt"],this.isPremium && !Central.main.extraData.emblem_xp_bonus_claim,["tab1","comebackTxt"],!Central.main.premium_daily_token,["tab2","comebackTxt"],false];
         this.panelContent.arrF = [["tab2","Icon"],"<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item503") + "</font>",["xpBounsIcon"],"<font size=\'16\'>" + (this.isZh ? "每日30次15%-30%經驗加乘" : "Daily 15%-30% XP bonus 30 times") + "</font>"];
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(mc:MovieClip) : void
      {
         this.mc = mc["panel"];
         this.mc["tab1"].gotoAndStop("token");
         this.mc["tab2"].gotoAndStop("skill");
         this.loadPanelContent();
      }
      
      private function hidePopup(evt:MouseEvent) : *
      {
         evt.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
      
      private function showUpgradePage(evt:MouseEvent) : void
      {
         switch(evt.currentTarget.parent.name)
         {
            case "tab1":
               Central.main.showUpgradeAccount(this.langArr[8],"CreateChar");
               break;
            default:
               Central.main.showUpgradeAccount(this.isZh ? "取得「忍者紋章」後你可以在每天獲得30次任務經驗加乘和…" : "With Ninja Emblem, you can get 30 times mission XP bonus everyday and...","CreateChar");
         }
      }
      
      private function claimToken(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SpecialReward.premiumDailyToken",[Central.main.account.getAccountSessionKey()],this.claimTokenResponse);
      }
      
      private function claimTokenResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            Central.main.premium_daily_token = false;
            this.mc["tokenAni"].gotoAndPlay("show");
            this.loadPanelContent();
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_TOKEN_SOURCE,this.token,Central.main.tracking.TRACK_PREMIUM + Central.main.tracking.TRACK_TOKEN,"",this.token);
            try
            {
               if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
               {
                  Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"EmblemBonus_Token");
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
            }
         }
      }
      
      public function onUpdateToken() : void
      {
         Central.main.account.balance = Central.main.account.getAccountBalance() + this.token;
         this.loadPanelContent();
      }
      
      private function claimSkill(evt:MouseEvent) : void
      {
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"EmblemBonus_Skill");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         Central.main.loadPopupPanel("popup_claimSkill","ninjasaga.linkage.EmblemUserSkillSet");
      }
      
      private function claimXpBonus(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.claimEmblemType2XpBonus",[Central.main.account.getAccountSessionKey()],this.claimXpBonusResponse);
      }
      
      private function claimXpBonusResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            Central.main.extraData.emblem_xp_bonus_claim = false;
            this.mc["xpAni"].gotoAndPlay("show");
            this.loadPanelContent();
            Central.main.extraData.emblem_xp_bonus_times = 30;
         }
      }
      
      public function onUpdateXpBouns() : void
      {
         this.loadPanelContent();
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

