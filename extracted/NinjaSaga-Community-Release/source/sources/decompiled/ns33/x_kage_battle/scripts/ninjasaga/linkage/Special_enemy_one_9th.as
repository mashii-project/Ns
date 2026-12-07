package ninjasaga.linkage
{
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.system.Capabilities;
   import flash.utils.Timer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class Special_enemy_one_9th extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var selectedBattle:Object = {"enemy":[Central.main.ENEMY_DATA.find("enemy571")]};
      
      private var bossSwfArr:Array = [];
      
      private var enemyReward:Array = ["item1126","item1127","item1128","item1129","item1130"];
      
      private var showResponse:Object;
      
      private var popupMc:MovieClip;
      
      private var energyRefillRemainTime:int;
      
      private const ENERGY_BAR_WIDTH:uint = 351;
      
      private var maxenergy:int = 50;
      
      private var refillInterval:int = 360;
      
      private var energy:int = 0;
      
      private var energyRemainTimer:Timer;
      
      private var energyRefillCounting:EnergyRefillSystem = new EnergyRefillSystem();
      
      public function Special_enemy_one_9th()
      {
         super();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "天狗哥布林" : "Tengu Goblin",["specialTxt"],this.isZh ? "天狗哥布林收集了大量的元素精華。\n因為元素精華蘊含強大的查克拉，它們已被視為查克拉炸彈。\n歷史上，天狗哥布林曾令忍界造成大規模的破壞。\n現在所有村長都集合在火之村,是從天狗哥布林奪取元素精華的最好時機了。\n避免再造成大規模的破壞，忍者們請加油吧！" : "According to history, \nTengu Goblin once brought widespread destruction upon the world of shinobi when he had gathered numerous amount of elemental essences which are basically concentrated powerful chakras and made it a destructive chakra bomb. \nSince All kages are now in the Village of Fire \nit would be easier for Tengu Goblin to gather powerful chakra. Defeat him and prevent any devastating incident.",["bossDetailMc","panel","detailMc0","rewardTxt"],this.isZh ? "獎勵" : "Reward",["bossDetailMc","panel","detailMc0","chanceTxt"],this.isZh ? "有機會獲得" : "Chance to get",["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")"];
         this.panelContent.arrB = [["specialEnemyBattleBtn"],this.showPopup,this.isZh ? "挑戰" : "Battle",this.energy >= 10,["bossDetailMc","panel","attackBtn"],this.confirmAttack,ButtonData.ATTACK,true,["bntRecover"],this.onClickBuyEnergy,"100",true];
         this.panelContent.arrC = [["btnClose"],this.hidePopup,true,["bossDetailMc","panel","btnClose"],this.hidePopup,true,["getMoreBtn"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrE = [["zh_0"],this.isZh,["en_0"],!this.isZh];
         this.panelContent.arrG = [];
         this.panelContent.arrF = [];
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.getBattleStatus",[Central.main.account.getAccountSessionKey()],this.showResponseFunction);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            Central.main.ivn = param1.z9f != null ? String(param1.z9f) : "";
            this.showResponse = param1;
            this.energy = param1.result.energy;
            if(param1.result.max_energy > 0)
            {
               this.maxenergy = param1.result.max_energy;
            }
            if(param1.result.refill_interval > 0)
            {
               this.refillInterval = param1.result.refill_interval;
            }
            if(this.energy < this.maxenergy)
            {
               this.energyRefillRemainTime = param1.result.refill_remain;
            }
            this.loadBossSwf();
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function newenergy() : void
      {
         this.energyRefillCounting.stopTimer();
         ++this.energy;
         if(this.energy < 50)
         {
            this.energyRefillRemainTime = this.refillInterval;
            this.energyRefillCounting.startTimer(this.mc,this.energyRefillRemainTime,this.newenergy,this.updateCounting,"[time]s");
         }
         this.updateEnemyBar();
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         var _loc4_:MovieClip = null;
         var _loc5_:Array = this.enemyReward;
         this.mc = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.8;
            this.mc.y -= 30;
         }
         this.mc["energyBar"]["txt"].text = this.energy + "/" + this.maxenergy;
         this.mc["energyBar"]["bar"].width = this.ENERGY_BAR_WIDTH * (this.energy / this.maxenergy);
         if(this.energy < 50)
         {
            this.energyRefillCounting.startTimer(this.mc,this.energyRefillRemainTime,this.newenergy,this.updateCounting,"[time]s");
         }
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc2_ = _loc5_[_loc6_].split(":");
            _loc3_ = Central.main.toolkit.getDisplayData(_loc2_[0]);
            _loc4_ = this.mc["rewardItem" + _loc6_];
            _loc4_.visible = true;
            _loc4_["holder"].addChild(_loc3_.mc);
            Central.main.showDynamicTooltip(_loc4_,String("<font size=\'16\'>" + _loc3_.tooltip + "</font>"));
            _loc6_++;
         }
         this.mc["rewardItem0"]["txt"].text = "x" + Central.main.toolkit.getItemCount("item1126");
         this.mc["rewardItem1"]["txt"].text = "x" + Central.main.toolkit.getItemCount("item1127");
         this.mc["rewardItem2"]["txt"].text = "x" + Central.main.toolkit.getItemCount("item1128");
         this.mc["rewardItem3"]["txt"].text = "x" + Central.main.toolkit.getItemCount("item1129");
         this.mc["rewardItem4"]["txt"].text = "x" + Central.main.toolkit.getItemCount("item1130");
         this.loadPanelContent();
      }
      
      private function updateCounting() : void
      {
         --this.energyRefillRemainTime;
      }
      
      private function onClickBuyEnergy(param1:MouseEvent) : void
      {
         if(this.energy == this.maxenergy)
         {
            Central.main.showInfo(this.isZh ? "能量已滿" : "Energy Full");
            return;
         }
         if(Central.main.account.getAccountBalance() < 100)
         {
            Central.main.showInfo(this.isZh ? "你的藍幣不足" : "Not enough Token(s)");
            return;
         }
         Central.main.showConfirmation(this.isZh ? "你要以100藍幣回復全部能量嗎?" : "Are you sure to refill all energy by using 100 Token(s)?",this.buyEnergy,new Function());
      }
      
      private function buyEnergy() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.buyBattleEnergy",[Account.getAccountSessionKey()],this.buyEnergyResponse);
      }
      
      private function buyEnergyResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.energy = 50;
            this.loadPanelContent();
            this.updateEnemyBar();
         }
      }
      
      private function updateEnemyBar() : void
      {
         this.mc["energyBar"]["txt"].text = this.energy + "/" + this.maxenergy;
         this.mc["energyBar"]["bar"].width = this.ENERGY_BAR_WIDTH * (this.energy / this.maxenergy);
         if(this.energy >= 50)
         {
            this.mc["energyBar"]["txt"].text = this.isZh ? "已滿" : "full";
         }
      }
      
      private function checkinvgobattle(param1:MouseEvent = null) : void
      {
         this.confirmAttack();
      }
      
      private function confirmAttack(param1:MouseEvent = null) : void
      {
         var _loc2_:String = "enemy571";
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.startBattle",[Account.getAccountSessionKey(),_loc2_,Central.main.getHash(String(_loc2_))],this.getconfirmAttackRes);
      }
      
      private function getconfirmAttackRes(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.goBattle();
         }
      }
      
      private function goBattle(param1:MouseEvent = null) : void
      {
         Central.mission.clearMission();
         Central.main.eventWallFeed = "Anni9th";
         Central.battle.bossId = this.selectedBattle.enemy[0].id;
         Central.battle.subType = BattleData.SUBTYPE_BOSS;
         Central.battle.setBattleBg(MovieClip(new background1()));
         Central.main.eventBattleMethod = "token";
         Central.main.setEnemy(this.selectedBattle.enemy);
      }
      
      public function loadBossSwf() : Boolean
      {
         var a:int = 0;
         var returnValue:Boolean = false;
         var swfArr:Array = null;
         var i:String = null;
         a = 0;
         while(a < this.selectedBattle.enemy.length)
         {
            this.bossSwfArr.push(this.selectedBattle.enemy[a].id);
            a++;
         }
         returnValue = false;
         swfArr = [];
         try
         {
            for each(i in this.bossSwfArr)
            {
               if(!Item.hasItem(Central.main.ENEMY_DATA.find(i).swfName))
               {
                  swfArr.push("swf/enemies/" + Central.main.ENEMY_DATA.find(i).swfName + ".swf");
               }
            }
            if(swfArr.length > 0)
            {
               Central.main.loadSwf(swfArr,this.loadDisplayBossFinish);
            }
            else
            {
               returnValue = true;
            }
         }
         catch(err:Error)
         {
            Out.error(this,"Can not loadSwf :: " + err.message);
         }
         return returnValue;
      }
      
      private function loadDisplayBossFinish(param1:Object) : void
      {
         var swfObj:Object = param1;
         var i:String = null;
         var item:Item = null;
         try
         {
            for each(i in this.bossSwfArr)
            {
               if(!Item.hasItem(Central.main.ENEMY_DATA.find(i).swfName))
               {
                  item = new Item(Central.main.ENEMY_DATA.find(i).swfName);
                  item.setSwf(swfObj["swf/enemies/" + Central.main.ENEMY_DATA.find(i).swfName + ".swf"]);
                  Item.setItem(item);
               }
            }
         }
         catch(err:Error)
         {
            Out.error(this,"Can not setItem :: " + err.message);
         }
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "specialEnemyBattleBtn":
               this.mc["bossDetailMc"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:MovieClip = null;
         var _loc7_:Array = null;
         var _loc8_:Object = null;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:Array = null;
         var _loc12_:Object = null;
         var _loc13_:MovieClip = null;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "bossDetailMc":
               _loc3_ = int(Central.main.getMainChar().getLevel());
               _loc4_ = 0;
               _loc5_ = 0;
               _loc4_ = int(this.selectedBattle.enemy[0].gold);
               _loc5_ = int(this.selectedBattle.enemy[0].xp);
               param1.gotoAndStop("enemy" + 1);
               _loc6_ = param1["detailMc0"];
               _loc7_ = this.selectedBattle.enemy;
               _loc6_["goldMc"]["txt"].text = _loc4_ * _loc3_;
               _loc6_["xpMc"]["txt"].text = _loc5_ * _loc3_;
               param1["requireTxt"].text = this.isZh ? "需求" : "Requirement";
               _loc2_ = 0;
               while(_loc2_ < this.selectedBattle.enemy.length)
               {
                  if(_loc2_ > 0)
                  {
                     _loc6_["nameTxt"].text += "   ";
                  }
                  _loc6_["nameTxt"].text += this.selectedBattle.enemy[_loc2_].name;
                  _loc2_++;
               }
               _loc2_ = 0;
               while(_loc2_ < 1)
               {
                  _loc6_ = param1["detailMc0"];
                  _loc8_ = this.selectedBattle.enemy[_loc2_];
                  _loc6_["lvMc"]["lvLow"]["txt"].text = _loc3_ - 5 > _loc8_.maxLevel ? _loc8_.maxLevel : _loc3_ - 5;
                  _loc6_["lvMc"]["lvHigh"]["txt"].text = _loc3_ + 5 < _loc8_.minLevel ? _loc8_.minLevel : _loc3_ + 5;
                  _loc9_ = this.enemyReward;
                  _loc10_ = 0;
                  while(_loc10_ < _loc9_.length)
                  {
                     _loc11_ = _loc9_[_loc10_].split(":");
                     _loc12_ = Central.main.toolkit.getDisplayData(_loc11_[0]);
                     _loc13_ = _loc6_["rewardItem" + _loc10_];
                     _loc13_.visible = true;
                     _loc13_["holder"].addChild(_loc12_.mc);
                     Central.main.showDynamicTooltip(_loc13_,String("<font size=\'16\'>" + _loc12_.tooltip + "</font>"));
                     _loc13_["txt"].text = "";
                     _loc10_++;
                  }
                  while(_loc6_["rewardItem" + _loc10_])
                  {
                     _loc6_["rewardItem" + _loc10_].visible = false;
                     _loc10_++;
                  }
                  _loc2_++;
               }
         }
         this.loadPanelContent();
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.main.removePanel(this);
         Central.main.gotoMap();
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
   
   public var updateSlot:Boolean = true;
   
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
         this.slotHolder["energyBar"]["timer"].visible = true;
         _loc6_ = int(this.remainingTime);
         if(_loc6_ < 0)
         {
            _loc6_ = 0;
         }
         _loc7_ = Math.floor(_loc6_ / 60);
         _loc6_ %= 60;
         _loc7_ %= 60;
         _loc8_ = String(_loc7_ * 60 + _loc6_);
         if(this.updateSlot)
         {
            this.slotHolder["energyBar"]["timer"].text = this.desText.replace("[time]",_loc8_) + "/+1";
         }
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
      if(this.slotHolder["energyBar"]["timer"])
      {
         _loc2_ = int(this.remainingTime);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         _loc3_ = Math.floor(_loc2_ / 60);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc4_ = String(_loc3_ * 60 + _loc2_);
         if(this.updateSlot)
         {
            this.slotHolder["energyBar"]["timer"].text = this.desText.replace("[time]",_loc4_) + "/+1";
         }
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
