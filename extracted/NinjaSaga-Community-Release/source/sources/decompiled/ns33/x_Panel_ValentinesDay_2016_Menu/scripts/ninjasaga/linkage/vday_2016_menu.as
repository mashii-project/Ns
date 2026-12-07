package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class vday_2016_menu extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var popupMc:MovieClip;
      
      private var totalStamp:int;
      
      private var isClaim:Boolean = false;
      
      private var isClaimRed:Boolean = false;
      
      private var emUser:int = 1000;
      
      private var freeUser:int = 1500;
      
      private var spendToken:int;
      
      public function vday_2016_menu()
      {
         super();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "情人節 2016" : "Valentine\'s Day 2026",["popupStoryLine","panel","titleTxt"],this.isZh ? "故事" : "Story",["tokenTxt"],Account.getAccountBalance(),["popupStoryLine","panel","descTxt"],this.isZh ? "邪惡紅心皇后最近覺得很沉悶, 想看一些緊張刺激的表演。為了抒發心中的鬱悶, 她把一些火之村的忍者們捉到城堡裡, 並強逼忍者們與她自豪的撲克忍者兵團切磋忍術。只要忍者們能讓邪惡紅心皇后滿意, 不論誰她都會給予豐富獎勵。" : "Devil Queen of Hearts wants to have some exciting performances to entertain her boring daily life. Therefore, she kidnaps many ninjas from Fire village and she even compels them to fight with her proudest Poker Ninja team. However, if Queen of Hearts feels satisfied, she will give rewards to whomever."];
         this.panelContent.arrB = [["skillPackage"],this.showPopup,this.isZh ? "八咫神鏡" : (this.isEn ? "Yata no Kagami" : "Yata no Kagami"),true,true,["gachaBtn"],this.showPopup,this.isZh ? "幸運大抽獎" : "Lucky Gacha",true,true,["specialBtn"],this.gotoMaterialHouse,this.isZh ? "素材坊" : "Material House",true,true,["monopolyBtn"],this.showPopup,this.isZh ? "撲克大冒險" : "Poker Adventure",true,true,["specialenemy"],this.showPopup,this.isZh ? "特殊敵人" : "Special Enemy",true,true,["Btn5"],this.showPopup,this.isZh ? "故事" : "Story",true,true,["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,true];
         this.panelContent.arrC = [["btnClose"],this.hidePopup,true,["popupStoryLine","panel","btnClose"],this.hidePopup,true];
         this.panelContent.arrE = [["zh_0"],this.isZh,["en_0"],!this.isZh];
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("material_house");
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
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
         this.mc = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.8;
         }
         this.mc["gachaBtn"].visible = Central.main.gacha;
         this.loadPanelContent();
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "skillPackage":
               Central.panel.getInstance().hide(this);
               Central.main.loadPopupPanel("Popup_skill619_2016","ninjasaga.linkage.Vday2016SkillPackage");
               break;
            case "gachaBtn":
               Central.panel.getInstance().hide(this);
               Central.panel.getInstance().show("Panel_ValentinesDay_2016_gacha");
               break;
            case "specialenemy":
               Central.panel.getInstance().hide(this);
               Central.panel.getInstance().show("Panel_vday_2016_special_enemy");
               break;
            case "specialBtn":
               Central.panel.getInstance().hide(this);
               Central.panel.getInstance().show("Panel_christmas_2015_package");
               break;
            case "monopolyBtn":
               Central.panel.getInstance().hide(this);
               Central.panel.getInstance().show("Panel_ValentinesDay_2016_battle");
               break;
            case "Btn5":
               this.mc["popupStoryLine"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "popupStoryLine":
         }
         this.loadPanelContent();
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
   }
}

