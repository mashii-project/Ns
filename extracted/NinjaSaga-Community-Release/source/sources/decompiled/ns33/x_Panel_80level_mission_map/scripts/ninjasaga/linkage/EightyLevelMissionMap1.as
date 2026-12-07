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
   import ninjasaga.Toolkit;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class EightyLevelMissionMap1 extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var selectedBattle:Object = {"enemy":[Central.main.ENEMY_DATA.find("enemy399")]};
      
      private var rewardItem:String;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var tokenToPay:int;
      
      private var buyItemPrice:int = 30;
      
      private var heartItemId:Array = ["item1","item2"];
      
      private var refillAllitem:int = Toolkit.getItemCount("item900");
      
      private var refillFiveitem:int = Toolkit.getItemCount("item899");
      
      private var useItemType:int;
      
      private var energyRefillCounting:EnergyRefillSystem = new EnergyRefillSystem();
      
      private var energyRefillRemainTime:int = 0;
      
      private var energyRemain:int;
      
      private var selectmission:String;
      
      private var wintxt:String = AppData.lang == AppData.ZH ? "-勝利條件: 敵全滅" : "-Winning condition: defeat all enemies";
      
      private var losetxt:String = AppData.lang == AppData.ZH ? "-失敗條件: 玩家被打敗" : "-Losing condition: player is defeated";
      
      private var teamMember:int = (Central.main.getPartyNpc() ? Central.main.getPartyNpc().length : 0) + (Central.main.partyMembers ? Central.main.partyMembers.length : 0);
      
      private var missionready:int;
      
      private var energyMax:int = 75;
      
      private var missionDetail:Array = [{
         "id":"msn274",
         "name":(AppData.lang == AppData.ZH ? "第一章 導師的任務 第1節" : "Stage 1"),
         "storydetail":(AppData.lang == AppData.ZH ? "故事簡介: 導師與下忍預習戰, 導師要知道下忍的實力" : "Story intro: master and genin pre-fight, master need to know those genin ability"),
         "wintxt":this.wintxt,
         "losetxt":this.losetxt,
         "gold":5000,
         "xp":82700,
         "energy":10,
         "level":80
      },{
         "id":"msn275",
         "name":(AppData.lang == AppData.ZH ? "第一章 導師的任務 第2節" : "Stage 2"),
         "storydetail":(AppData.lang == AppData.ZH ? "故事簡介: 導師帶領下忍的任務" : "Story intro: master leads genins for mission"),
         "wintxt":this.wintxt,
         "losetxt":this.losetxt,
         "gold":5300,
         "xp":88600,
         "energy":12,
         "level":81
      },{
         "id":"msn276",
         "name":(AppData.lang == AppData.ZH ? "第一章 導師的任務 第3節" : "Stage 3"),
         "storydetail":(AppData.lang == AppData.ZH ? "故事簡介: 出走尋找失踪的下忍" : "Story intro: run around and look for the missing genin"),
         "wintxt":(AppData.lang == AppData.ZH ? "勝利條件: 到達目的地" : "-Winning condition: Arrived to goal"),
         "losetxt":this.losetxt,
         "gold":5500,
         "xp":92580,
         "energy":14,
         "level":82
      },{
         "id":"msn277",
         "name":(AppData.lang == AppData.ZH ? "第一章 導師的任務 第4節" : "Stage 4"),
         "storydetail":(AppData.lang == AppData.ZH ? "故事簡介: 小猛不甘自己實力最差, 單獨修行時, 被叛忍捉拿" : "Story intro: Little Mang want to be strong, He went to train by himself, but got caught by rebels"),
         "wintxt":this.wintxt,
         "losetxt":this.losetxt,
         "gold":5600,
         "xp":95430,
         "energy":16,
         "level":83
      },{
         "id":"msn278",
         "name":(AppData.lang == AppData.ZH ? "第一章 導師的任務 第5節" : "Stage 5"),
         "storydetail":(AppData.lang == AppData.ZH ? "故事簡介: 深入叛忍的巢穴,搶奪解藥" : "Story intro: get into enemy cave and get back the Antidote"),
         "wintxt":this.wintxt,
         "losetxt":this.losetxt,
         "gold":5900,
         "xp":100000,
         "energy":25,
         "level":84
      }];
      
      private var missionSelected:int = 0;
      
      private var selectedMission:Object = Central.main.MISSION_DATA[this.missionDetail[this.missionSelected].id];
      
      private var buyItemNum:int = 1;
      
      private var buyHeartMax:int = 5;
      
      private var bossSwFArr:Array;
      
      private var showResponse:Object;
      
      private var packageType:int;
      
      private var popupMc:MovieClip;
      
      public function EightyLevelMissionMap1()
      {
         super();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "第一章 導師的任務 任務地圖" : "Mission Map",["popupTreasure","panel","detailTitletxt"],this.missionDetail[this.missionSelected].name,["popupTreasure","panel","storydetailtxt"],this.missionDetail[this.missionSelected].storydetail,["popupTreasure","panel","wintxt"],this.missionDetail[this.missionSelected].wintxt,["popupTreasure","panel","losetxt"],this.missionDetail[this.missionSelected].losetxt,["popupTreasure","panel","warningtxt"],this.isZh ? "-注意事項: 等級需求 " + this.missionDetail[this.missionSelected].level : "-Remark: Level requirement " + this.missionDetail[this.missionSelected].level,["popupTreasure","panel","detailgoldtxt"],this.missionDetail[this.missionSelected].gold,["popupTreasure","panel","detailxptxt"],this.missionDetail[this.missionSelected].xp,["popupTreasure","panel","teammembertxt"],this.teamMember + "/2",["popupTreasure","panel","rewardtxt"],this.isZh ? "獎勵" : "Reward",["goldTxt"],Central.main.getMainChar().getGold(),["tokenTxt"],Account
         .getAccountBalance(),["energyTxt"],this.energyRemain + " / " + this.energyMax,["energybuypopup","panel","detailMc0","nameTxt"],this.isZh ? "拉麵加能量" : "Refill Energy",["energybuypopup","panel","detailMc0","refillAllNumTxt"],this.isZh ? "充滿能量" : "Refill All",["energybuypopup","panel","detailMc0","refillFiveNumTxt"],this.isZh ? "充10點能量" : "Refill 10",["energybuypopup","panel","detailMc0","refillAllNum"],(this.isZh ? "數量: " : "Quantity: ") + this.refillAllitem,["energybuypopup","panel","detailMc0","refillFiveNum"],(this.isZh ? "數量: " : "Quantity: ") + this.refillFiveitem,["energybuypopup","panel","goBattleBtn","txt2"],this.isZh ? "戰鬥" : (this.isEn ? "Battle" : "batalla"),["getHeartPopup","panel","amountTxt"],this.buyItemNum + "/" + this.buyHeartMax,["getHeartPopup","panel","tokenTxt"],this.tokenToPay,["getHeartPopup","panel","titleTxt"],this.isZh ? "大拉麵" : "Big Ramen"];
         this.panelContent.arrB = [["btnMission0"],this.showPopup,this.isZh ? "1" : "1",true,["btnMission1"],this.showPopup,this.isZh ? "2" : "2",this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 0,["btnMission2"],this.showPopup,this.isZh ? "3" : "3",this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 1,["btnMission3"],this.showPopup,this.isZh ? "4" : "4",this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 2,["btnMission4"],this.showPopup,this.isZh ? "5" : "5",this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 3,["popupTreasure","panel","goBattleBtn"],this.showPopup,"-" + this.missionDetail[this.missionSelected].energy,true,["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["convertBtn"],Central.main.gotoPaymentGateway,"",true,["energyBtn"],this.showPopup,"",true,["energybuypopup","panel","useRefillAllBtn"],this.showPopup,this.isZh ? "使用" : "Use"
         ,this.refillAllitem > 0,["energybuypopup","panel","useRefilFiveBtn"],this.showPopup,this.isZh ? "使用" : "Use",this.refillFiveitem > 0,["energybuypopup","panel","buyFullBtn"],this.showPopup,this.isZh ? "30藍幣" : "30 token",true,["energybuypopup","panel","requestFivebtn"],this.onClickInvite,this.isZh ? "問朋友拿" : "request friend",true,["getHeartPopup","panel","buyBtn"],this.confirmBuyEnergy,ButtonData.BUY,Account.getAccountBalance() >= this.tokenToPay];
         this.panelContent.arrE = [["btnMission1"],this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 0,["btnMission2"],this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 1,["btnMission3"],this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 2,["btnMission4"],this.showResponse.result.chapter_status > 1 || this.showResponse.result.mission_status > 3,["getHeartPopup","panel","btnNextPage"],this.buyItemNum < this.buyHeartMax,["getHeartPopup","panel","btnPrevPage"],this.buyItemNum > 1,["zh_0"],this.isZh,["en_0"],!this.isZh];
         this.panelContent.arrC = [["btnClose"],this.hidePopupAndBack,true,["getHeartPopup","panel","btnClose"],this.hidePopup,true,["popupTreasure","panel","btnClose"],this.hidePopup,true,["energybuypopup","panel","btnClose"],this.hidePopup,true,["getHeartPopup","panel","btnNextPage"],this.changeBuyHeartNum,true,["getHeartPopup","panel","btnPrevPage"],this.changeBuyHeartNum,true];
         this.panelContent.arrG = [];
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("mission_2");
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SLevelMission.getBattleStatus",[Central.main.account.getAccountSessionKey()],this.showResponseFunction);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.showResponse = param1;
            this.energyRemain = param1.remain_energy;
            this.energyRefillRemainTime = param1.energy_refill_remain;
            trace(this.showResponse.remain_energy);
            Central.main.hideAmfLoading();
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
            Central.main.hideAmfLoading();
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleX = 0.75;
            this.mc.scaleY = 0.75;
            this.mc.x += 115;
            param1["panelMC"]["sbg"].visible = false;
         }
         this.updatePanel();
         super.loadPanelContent();
         this.energyRefillCounting.startTimer(this.mc,this.energyRefillRemainTime,this.RestartCounting,this.updateCounting,"[time]");
         this.mc["block"].visible = false;
         if(this.energyRemain == this.energyMax)
         {
            this.mc["timeTxt"].text = this.isZh ? "全滿" : "Full";
            this.energyRefillCounting.stopTimer();
         }
         this.updateEnergyBar();
      }
      
      private function changeBuyHeartNum(param1:MouseEvent = null) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnNextPage":
               ++this.buyItemNum;
               break;
            case "btnPrevPage":
               --this.buyItemNum;
         }
         this.tokenToPay = this.buyItemPrice * this.buyItemNum;
         super.loadPanelContent();
      }
      
      private function updateCounting() : void
      {
         --this.energyRefillRemainTime;
      }
      
      private function RestartCounting() : void
      {
         ++this.energyRemain;
         if(this.energyRefillRemainTime <= 0)
         {
            this.energyRefillRemainTime = Account.getAccountType() == Account.FREE ? 600 : 360;
         }
         if(this.energyRefillRemainTime > 0 && this.energyRemain < this.energyMax)
         {
            this.energyRefillCounting.startTimer(this.mc,this.energyRefillRemainTime,this.RestartCounting,this.updateCounting,"[time]");
            Central.main.showDynamicTooltip(this.mc["timeTxtTooltip"],String("<font size=\'16\'>" + (this.isZh ? "回復剩餘時間" : "Remain Time") + "</font>"));
         }
         else
         {
            this.energyRefillCounting.stopTimer();
            this.mc["timeTxt"].text = this.isZh ? "全滿" : "Full Energy";
            trace("Full Energy");
            Central.main.hideDynamicTooltip(this.mc["timeTxtTooltip"]);
         }
         this.updatePanel();
      }
      
      private function updatePanel() : void
      {
         super.loadPanelContent();
      }
      
      private function confirmBuyEnergy(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SLevelMission.buyBigRamen",[Account.getAccountSessionKey(),this.buyItemNum,Central.main.getHash(String(this.buyItemNum))],this.getBuyResponse);
      }
      
      private function useEnergy() : void
      {
         var _loc1_:int = 0;
         if(this.energyRemain == 75)
         {
            Central.main.showInfo(this.isZh ? "能量己滿" : "Full Energy");
            return;
         }
         if(this.useItemType == 0)
         {
            _loc1_ = 1;
            Central.main.showAmfLoading();
            Central.main.amfClient.service("SLevelMission.useRamen",[Account.getAccountSessionKey(),_loc1_,Central.main.getHash(String(_loc1_))],this.getUseResponse);
         }
         else
         {
            _loc1_ = 2;
            Central.main.showAmfLoading();
            Central.main.amfClient.service("SLevelMission.useRamen",[Account.getAccountSessionKey(),_loc1_,Central.main.getHash(String(_loc1_))],this.getUseResponse);
         }
         this.updateEnergyBar();
      }
      
      private function updateEnergyBar() : void
      {
         var _loc1_:Number = this.energyRemain / this.energyMax;
         this.mc["energyBar"].width = _loc1_ * 155.45;
         trace(_loc1_);
      }
      
      private function onClickInvite(param1:MouseEvent) : void
      {
         Central.sns.sendRequestNotify(this.isZh ? "請幫忙送我拉麵好嗎?" : "Can you send me a Ramen?",this.isZh ? "拉麵" : "Ramen","request_item","item_899");
      }
      
      private function getBuyResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.refillAllitem += this.buyItemNum;
            super.loadPanelContent();
            this.updateEnergyBar();
            this.hidePopup();
         }
      }
      
      private function getUseResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(this.useItemType == 0)
            {
               this.energyRemain = 75;
               --this.refillAllitem;
               if(this.refillAllitem == 0)
               {
                  this.mc["energybuypopup"]["panel"]["useRefillAllBtn"].gotoAndStop(2);
               }
               this.energyRefillCounting.stopTimer();
               this.mc["timeTxt"].text = this.isZh ? "全滿" : "Full Energy";
            }
            else
            {
               this.energyRemain += 10;
               --this.refillFiveitem;
               if(this.energyRemain >= 75)
               {
                  this.energyRemain = 75;
                  this.energyRefillCounting.stopTimer();
               }
               if(this.refillFiveitem == 0)
               {
                  this.mc["energybuypopup"]["panel"]["useRefilFiveBtn"].gotoAndStop(3);
               }
            }
            super.loadPanelContent();
         }
         this.updateEnergyBar();
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         switch(evt.currentTarget.name)
         {
            case "btnMission0":
               this.setMissionId(0);
               this.mc["popupTreasure"].gotoAndPlay(Timeline.SHOW);
               break;
            case "btnMission1":
               this.setMissionId(1);
               this.mc["popupTreasure"].gotoAndPlay(Timeline.SHOW);
               break;
            case "btnMission2":
               this.setMissionId(2);
               this.mc["popupTreasure"].gotoAndPlay(Timeline.SHOW);
               break;
            case "btnMission3":
               this.setMissionId(3);
               this.mc["popupTreasure"].gotoAndPlay(Timeline.SHOW);
               break;
            case "btnMission4":
               this.setMissionId(4);
               this.mc["popupTreasure"].gotoAndPlay(Timeline.SHOW);
               break;
            case "inviteBtn":
               break;
            case "goBattleBtn":
               if(!Toolkit.checkInventory("wpn,back,set,item",1))
               {
                  Central.main.showConfirmation(this.isZh ? "你的物品空間不足,如果你繼續戰鬥有機會拿不到獎勵,請問你要繼續嗎？" : "Attention! Your item inventory is full, You may not receive some items after battle\'s victory. Do you still want to continue?",this.goBattle,function():*
                  {
                  });
                  return;
               }
               this.goBattle();
               break;
            case "energyBtn":
               this.mc["energybuypopup"].gotoAndPlay(Timeline.SHOW);
               break;
            case "useRefillAllBtn":
               this.useItemType = 0;
               Central.main.showConfirmation(this.isZh ? "是否使用一個拉麵回復所有能量？" : "Are you sure use ramen to refill full Energy?",this.useEnergy,function():*
               {
               });
               break;
            case "useRefilFiveBtn":
               this.useItemType = 1;
               Central.main.showConfirmation(this.isZh ? "是否使用一個拉麵回復十點能量？" : "Are you sure use ramen to refill 10 Energy?",this.useEnergy,function():*
               {
               });
               break;
            case "buyFullBtn":
               this.mc["getHeartPopup"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function setMissionId(param1:int) : void
      {
         this.missionSelected = param1;
         this.selectedMission = Central.main.MISSION_DATA[this.missionDetail[param1].id];
         trace(this.selectedMission.id);
      }
      
      private function getGotoBattleRes(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.sln = param1.slf != null ? String(param1.slf) : "";
            Central.main.hideAmfLoading();
            Central.mission.clearMission();
            this.acceptMission();
            this.mc["block"].visible = true;
            this.updateEnergyBar();
         }
      }
      
      public function goBattle() : void
      {
         if(this.energyRemain < this.missionDetail[this.missionSelected].energy)
         {
            Central.main.showInfo(this.isZh ? "能量不足" : "Energy not enough");
            return;
         }
         if(Central.main.getMainChar().getLevel() < this.missionDetail[this.missionSelected].level)
         {
            Central.main.showInfo(this.isZh ? "請先達到任務所需等級" : "Level not enough");
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SLevelMission.startMission",[Account.getAccountSessionKey(),this.selectedMission.id,Central.main.getHash(String(this.selectedMission.id))],this.getGotoBattleRes);
         Central.mission.clearMission();
      }
      
      private function acceptMission() : void
      {
         Central.main.stopMusic();
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
      }
      
      private function startMission(param1:Object) : void
      {
         Central.mission.setMission(this.selectedMission.id,param1["swf/mission/" + this.selectedMission.swfName + ".swf"]);
         Central.mission.start();
      }
      
      private function acceptMissionAgain() : void
      {
         Central.main.loadSwf(["swf/mission/" + this.selectedMission.swfName + ".swf"],this.startMission);
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "popupTreasure":
            case "energybuypopup":
               break;
            case "getHeartPopup":
               this.buyItemNum = 1;
               this.tokenToPay = this.buyItemNum * this.buyItemPrice;
         }
         this.loadPanelContent();
      }
      
      private function hidePopupAndBack(param1:MouseEvent = null) : void
      {
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function hidePopup(param1:MouseEvent = null) : void
      {
         if(param1)
         {
            param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
         }
         else
         {
            this.popupMc.gotoAndPlay(Timeline.EXIT);
         }
      }
   }
}

import flash.display.MovieClip;
import flash.events.TimerEvent;
import flash.utils.Timer;

class EnergyRefillSystem
{
   
   private var energyTimer:Timer = null;
   
   private var slotHolder:MovieClip;
   
   private var energyTime:uint;
   
   private var remainingTime:int;
   
   private var cbFnComplete:Function;
   
   private var cbFnUpdate:Function;
   
   private var desText:String;
   
   public function EnergyRefillSystem()
   {
      super();
   }
   
   public function startTimer(param1:MovieClip, param2:int, param3:Function, param4:Function, param5:String) : *
   {
      var _loc6_:int = 0;
      var _loc7_:int = 0;
      var _loc8_:String = null;
      this.slotHolder = param1;
      this.remainingTime = param2;
      this.cbFnComplete = param3;
      this.cbFnUpdate = param4;
      this.desText = param5;
      if(this.remainingTime == 0)
      {
         this.cbFnComplete();
         return;
      }
      if(this.energyTimer == null)
      {
         this.slotHolder["timeTxt"].visible = true;
         _loc6_ = int(this.remainingTime);
         if(_loc6_ < 0)
         {
            _loc6_ = 0;
         }
         _loc7_ = Math.floor(_loc6_ / 60);
         _loc6_ %= 60;
         _loc7_ %= 60;
         _loc8_ = String(this.checkDigits(_loc7_) + ":" + this.checkDigits(_loc6_));
         this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc8_);
         this.energyTimer = new Timer(1000,this.remainingTime);
         this.energyTimer.addEventListener(TimerEvent.TIMER,this.onUpdateProgress);
         this.energyTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
         this.energyTimer.start();
      }
   }
   
   private function onUpdateProgress(param1:TimerEvent) : void
   {
      var _loc2_:int = 0;
      var _loc3_:int = 0;
      var _loc4_:String = null;
      if(this.remainingTime > 0)
      {
         this.cbFnUpdate();
         --this.remainingTime;
      }
      if(this.slotHolder["timeTxt"])
      {
         _loc2_ = int(this.remainingTime);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         _loc3_ = Math.floor(_loc2_ / 60);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc4_ = String(this.checkDigits(_loc3_) + ":" + this.checkDigits(_loc2_));
         this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc4_);
      }
   }
   
   private function onTimerComplete(param1:TimerEvent) : void
   {
      if(this.cbFnComplete != null)
      {
         this.stopTimer();
         this.cbFnComplete();
      }
   }
   
   public function stopTimer() : *
   {
      if(this.energyTimer != null)
      {
         this.energyTimer.reset();
         this.energyTimer.stop();
         this.energyTimer.removeEventListener(TimerEvent.TIMER,this.onUpdateProgress);
         this.energyTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
         this.energyTimer = null;
      }
   }
   
   private function checkDigits(param1:int) : String
   {
      if(param1.toString().length < 2)
      {
         return "0" + param1.toString();
      }
      return param1.toString();
   }
}
