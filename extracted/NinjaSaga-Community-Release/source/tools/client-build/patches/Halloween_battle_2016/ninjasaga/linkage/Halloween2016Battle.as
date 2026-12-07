package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#ffffff", frameRate="24")]
   public class Halloween2016Battle extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.1);
      
      private var langArr:Array;
      
      private var charLevel:int = Central.main.getMainChar().getLevel();
      
      private var energyRemain:int = 3;
      
      private var energyMax:int = 5;
      
      private const freeUserEnergyMax:int = 5;
      
      private const emblemEnergyMax:int = 8;
      
      private var energyUnit:int = 1;
      
      private var energyRefillRemainTime:int = 1;
      
      private var energyRefillTime:int = 3600;
      
      private var selectedBattle:Object = null;
      
      private var bossSwfArr:Array = [];
      
      private var energyRefillCounting:EnergyRefillSystem = new EnergyRefillSystem();
      
      private const rewardGoldFactor:uint = 40;
      
      private const rewardXpFactor:uint = 50;
      
      private var energySetPrice:uint = 30;
      
      private var energySetPriceFree:uint = 10;
      
      private var energySetPriceEmblem:uint = 15;
      
      private var isEmblem:Boolean;
      
      private var storyName:String = "HalloWeen2016Story_1";
      
      private var storyData:String;
      
      private const STORY_DATA_SPLITER:String = "*";
      
      private const EVENT_MENU_NAME:String = "Halloween_battle_2016";
      
      private const EVENT_BATTLE_NAME:String = "Halloween_battle_2016";
      
      private const battleHeart:String = "item725";
      
      private var challengeBattleObject:Array = [{
         "slot":0,
         "energy":1,
         "enemy":["enemy534"],
         "xp":300 * this.charLevel,
         "gold":300 * this.charLevel,
         "reward":["item1027_1"]
      },{
         "slot":1,
         "energy":1,
         "enemy":["enemy536"],
         "xp":300 * this.charLevel,
         "gold":300 * this.charLevel,
         "reward":["item1027_1"]
      },{
         "slot":2,
         "energy":1,
         "enemy":["enemy537"],
         "xp":300 * this.charLevel,
         "gold":300 * this.charLevel,
         "reward":["item1027_1"]
      },{
         "slot":3,
         "energy":1,
         "enemy":["enemy538"],
         "xp":300 * this.charLevel,
         "gold":300 * this.charLevel,
         "reward":["item1027_1"]
      },{
         "slot":4,
         "energy":1,
         "enemy":["enemy535"],
         "xp":300 * this.charLevel,
         "gold":300 * this.charLevel,
         "reward":["item1027_1"]
      }];
      
      private var curDetailsPanel:MovieClip;
      
      private var popupMsg:String;
      
      private var popupCb:Function = null;
      
      private var popupMc:MovieClip;
      
      public function Halloween2016Battle()
      {
         super();
         this.langArr = Central.main.langLib.get(2037);
         this.isEmblem = Account.getAccountType() == Account.PREMIUM;
         if(this.isEmblem)
         {
            this.energyMax = this.emblemEnergyMax;
         }
         else
         {
            this.energyMax = this.freeUserEnergyMax;
         }
         this.energySetPrice = this.energySetPrice;
         this.storyData = this.getStoryData(this.storyName);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         this.energyRefillCounting.stopTimer();
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("HalloweenEvent2016.getBattleStatus",[Account.getAccountSessionKey()],this.getEventResponse);
      }
      
      private function getEventResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         Out.debug(this,"getEventResponse, response=" + GF.printObject(param1));
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.ivn = param1.z9f != null ? String(param1.z9f) : "";
            this.energyRemain = param1.result.remain_heart;
            this.energyRefillRemainTime = param1.result.heart_refill_remain;
            _loc2_ = 0;
            while(_loc2_ < this.challengeBattleObject.length)
            {
               if(Boolean(param1.reward_list) && Boolean(param1.reward_list[_loc2_]))
               {
                  this.challengeBattleObject[_loc2_].reward = [param1.reward_list[_loc2_]];
               }
               _loc2_++;
            }
            this.setEnemy();
            if(this.loadBossSwf())
            {
               this["panelMC"].gotoAndPlay(Timeline.SHOW);
            }
            Central.main.hideAmfLoading();
         }
      }
      
      private function setEnemy() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:int = 0;
         var _loc3_:Item = null;
         this.bossSwfArr = [];
         _loc1_ = 0;
         while(_loc1_ < this.challengeBattleObject.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.challengeBattleObject[_loc1_].enemy.length)
            {
               this.bossSwfArr.push(this.challengeBattleObject[_loc1_].enemy[_loc2_]);
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function loadBossSwf() : Boolean
      {
         var BossSwf:String = null;
         var i:int = 0;
         var returnValue:Boolean = false;
         var swfArr:Array = [];
         try
         {
            i = 0;
            while(i < this.bossSwfArr.length)
            {
               if(!Item.hasItem(Central.main.ENEMY_DATA.find(this.bossSwfArr[i]).swfName))
               {
                  swfArr.push("swf/enemies/" + Central.main.ENEMY_DATA.find(this.bossSwfArr[i]).swfName + ".swf");
               }
               i++;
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
         var item:Item = null;
         var swfObj:Object = param1;
         var i:int = 0;
         try
         {
            i = 0;
            while(i < this.bossSwfArr.length)
            {
               if(!Item.hasItem(Central.main.ENEMY_DATA.find(this.bossSwfArr[i]).swfName))
               {
                  item = new Item(Central.main.ENEMY_DATA.find(this.bossSwfArr[i]).swfName);
                  item.setSwf(swfObj["swf/enemies/" + Central.main.ENEMY_DATA.find(this.bossSwfArr[i]).swfName + ".swf"]);
                  Item.setItem(item);
               }
               i++;
            }
         }
         catch(err:Error)
         {
            Out.error(this,"Can not setItem :: " + err.message);
         }
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var bossArr:Array = null;
         var i:* = undefined;
         var mc:MovieClip = param1;
         var j:int = 0;
         mc = mc["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.75;
         }
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         mc["titleTxt"].text = this.langArr[0];
         mc["heartTxt"].text = this.langArr[1];
         mc["insTxt"].text = this.langArr[2];
         this.selectedBattle = null;
         Central.main.initButton(mc["MaterialHouseBtn"],this.gotoMaterialHouse,this.langArr[5]);
         Central.main.initButton(mc["storyBtn"],this.gotoStoryPanel,this.langArr[3]);
         Central.main.initButton(mc["getMoreBtn"],Central.main.gotoPaymentGateway,"");
         Central.main.initButton(mc["hintsBtn"],this.gotoTutorial,this.langArr[4]);
         // GENJUTSU: this panel's art has no Story or Hints button: drawn beside Material Market
         if(mc["storyBtn"] == null && mc["MaterialHouseBtn"] != null)
         {
            Central.panel.gjPanelButtons(mc["MaterialHouseBtn"],[[this.langArr[3],this.gotoStoryPanel],[this.langArr[4],this.gotoTutorial]]);
         }
         Central.main.initButton(mc["heartBtn"],this.gotoGetHeart,"");
         if(this.isEmblem)
         {
            mc["emblemBtn"].visible = false;
            Central.main.disableButton(mc["emblemBtn"],this.showUpgradePage,"");
         }
         else
         {
            mc["emblemBtn"].visible = true;
            Central.main.initButton(mc["emblemBtn"],this.showUpgradePage,"");
         }
         bossArr = [];
         i = 0;
         while(i < this.challengeBattleObject.length)
         {
            bossArr = [];
            try
            {
               j = 0;
               while(j < this.challengeBattleObject[i].enemy.length)
               {
                  bossArr.push(Central.main.ENEMY_DATA.find(this.challengeBattleObject[i].enemy[j]));
                  j++;
               }
            }
            catch(err:Error)
            {
               Out.error(this,"Can not getItem :: " + err.message);
            }
            this.challengeBattleObject[i].enemy = bossArr;
            i++;
         }
         this.updateGoldDisplay();
         this.updatePanel();
      }
      
      private function getStoryData(param1:String) : String
      {
         return param1 + this.STORY_DATA_SPLITER + this.EVENT_MENU_NAME + this.STORY_DATA_SPLITER + this.EVENT_BATTLE_NAME;
      }
      
      private function gotoTutorial(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["tutorialMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         this.onExit();
         Central.panel.getInstance().show("material_house");
      }
      
      public function onShowTutorial(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideTutorial);
         param1["titleTxt"].text = this.langArr[4];
         param1["detailTxt"].text = this.langArr[10];
      }
      
      private function hideTutorial(param1:MouseEvent = null) : void
      {
         this["panelMC"]["panelMC"]["tutorialMc"].gotoAndPlay("exit");
      }
      
      private function getItemAmount(param1:String) : int
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(Central.main.ITEM_DATA.find(param1))
         {
            _loc2_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM);
         }
         else if(Central.main.ESSENCE_DATA.find(param1))
         {
            _loc2_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         }
         else
         {
            _loc2_ = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
         }
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            if(_loc2_[_loc4_] == param1)
            {
               _loc3_++;
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function showPopup() : void
      {
         this.popupMc.gotoAndPlay("show");
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         param1["detailTxt"].text = this.popupMsg;
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hidePopup);
      }
      
      public function hidePopup(param1:MouseEvent = null) : void
      {
         this.popupMc.gotoAndPlay("exit");
         if(this.popupCb != null)
         {
            this.popupCb();
         }
      }
      
      private function gotoGetHeart(param1:MouseEvent = null) : void
      {
         this["panelMC"]["panelMC"]["getHeartPopup"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowGetHeartPopup(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = param1["panel"];
         _loc2_["titleTxt"].text = this.langArr[13];
         Central.main.initButton(_loc2_["askBtn"],this.askForHeart,this.langArr[14]);
         if(this.energyRemain < this.energyMax)
         {
            Central.main.initButton(_loc2_["buyBtn"],this.buyHeart,this.langArr[15]);
            _loc2_["buyBtn"].filters = null;
         }
         else
         {
            Central.main.disableButton(_loc2_["buyBtn"],this.buyHeart,this.langArr[15]);
            _loc2_["buyBtn"].filters = [this.dimFilter];
         }
         _loc2_["buyBtn"]["heartSetPrice"].text = String(this.energySetPrice);
         _loc2_["btnClose"].addEventListener(MouseEvent.CLICK,this.hideGetHeartPopup);
      }
      
      public function hideGetHeartPopup(param1:MouseEvent) : void
      {
         this["panelMC"]["panelMC"]["getHeartPopup"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function askForHeart(param1:MouseEvent) : void
      {
         var _loc2_:Object = Item.getDisplayData(this.battleHeart);
         Central.sns.sendRequestNotify(this.langArr[18],_loc2_.itemData.name,"battle_heart");
      }
      
      private function buyHeart(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:int = 3;
         Central.main.amfClient.service("HalloweenEvent2016.buyBattleHeart",[Account.getAccountSessionKey(),_loc2_,Central.main.getHash(_loc2_)],this.getBuyHeartResponse);
      }
      
      private function getBuyHeartResponse(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.energyRemain = this.energyMax;
            this.updateGoldDisplay();
            this.updatePanel();
            _loc2_ = this["panelMC"]["panelMC"]["getHeartPopup"]["panel"];
            Central.main.disableButton(_loc2_["buyBtn"],this.buyHeart,this.langArr[15]);
            _loc2_["buyBtn"].filters = [this.dimFilter];
            Central.main.hideAmfLoading();
         }
      }
      
      private function updateEnergySystem() : void
      {
         var _loc1_:MovieClip = this["panelMC"]["panelMC"];
         if(this.energyRefillRemainTime > 0 && this.energyRemain < this.energyMax)
         {
            this.energyRefillCounting.startTimer(_loc1_,this.energyRefillRemainTime,this.RestartCounting,this.updateCounting,this.langArr[6]);
            Central.main.showDynamicTooltip(_loc1_["timeTxtTooltip"],String("<font size=\'16\'>" + this.langArr[7] + "</font>"));
         }
         else
         {
            this.energyRefillCounting.stopTimer();
            _loc1_["timeTxt"].text = this.langArr[8];
            Central.main.hideDynamicTooltip(_loc1_["timeTxtTooltip"]);
         }
      }
      
      private function updateCounting() : void
      {
         --this.energyRefillRemainTime;
      }
      
      private function RestartCounting() : void
      {
         ++this.energyRemain;
         this.energyRefillRemainTime = this.energyRefillTime;
         this.updateEnergySystem();
         this.updatePanel();
      }
      
      private function updatePanel() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:MovieClip = this["panelMC"]["panelMC"];
         var _loc3_:int = 0;
         this.updateEnergySystem();
         _loc1_ = 0;
         while(_loc1_ < this.emblemEnergyMax)
         {
            _loc2_["heart_" + _loc1_].visible = true;
            if(_loc1_ < this.energyRemain)
            {
               _loc2_["heart_" + _loc1_].filters = null;
               _loc2_["heart_" + _loc1_]["glow"].visible = true;
            }
            else
            {
               _loc2_["heart_" + _loc1_].filters = [this.dimFilter];
               _loc2_["heart_" + _loc1_]["glow"].visible = false;
            }
            if(!this.isEmblem && _loc1_ >= this.freeUserEnergyMax)
            {
               _loc2_["heart_" + _loc1_].visible = false;
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.challengeBattleObject.length)
         {
            _loc2_["battle_" + _loc1_]["btn"]["icon"].gotoAndStop(_loc1_ + 1);
            Central.main.initButton(_loc2_["battle_" + _loc1_],this.onSelectBattle,null);
            _loc2_["battle_" + _loc1_].battleObject = this.challengeBattleObject[_loc1_];
            _loc1_++;
         }
      }
      
      private function gotoStoryPanel(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("story_panel",this.storyData);
      }
      
      private function setRewardIcon(param1:MovieClip, param2:String) : *
      {
         var _loc3_:Object = null;
         var _loc4_:Array = [];
         GF.removeAllChild(param1["skillIcon"]["iconHolder"]);
         GF.removeAllChild(param1["rewardIcon"]["iconHolder"]);
         _loc4_ = param2.split("_");
         _loc3_ = Central.main.toolkit.getDisplayData(String(_loc4_[0] + _loc4_[1]));
         if(String(_loc4_[0]).indexOf("skill") >= 0)
         {
            param1["skillIcon"].visible = true;
            param1["rewardIcon"].visible = false;
            param1["skillIcon"]["iconHolder"].addChild(_loc3_.mc);
         }
         else
         {
            param1["rewardIcon"].visible = true;
            param1["skillIcon"].visible = false;
            param1["rewardIcon"]["iconHolder"].addChild(_loc3_.mc);
         }
         Central.main.showDynamicTooltip(param1,String("<font size=\'16\'>" + _loc3_.tooltip + "</font>"));
      }
      
      private function onSelectBattle(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this["panelMC"]["panelMC"];
         var _loc3_:MovieClip = MovieClip(param1.currentTarget);
         this.selectedBattle = _loc3_.battleObject;
         _loc2_["bossDetailMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowBossDetail(param1:MovieClip) : void
      {
         var _loc2_:MovieClip = param1["panel"];
         this.curDetailsPanel = param1;
         _loc2_.gotoAndPlay("enemy1");
      }
      
      private function clearBossDetail() : void
      {
         var _loc1_:MovieClip = null;
         _loc1_ = this["panelMC"]["panelMC"]["bossDetailMc"]["panel"];
         _loc1_["detailMc0"]["detailMc"]["nameTxt"].text = "";
         _loc1_["detailMc0"]["detailMc"]["lvMc"]["lvLow"]["txt"].text = "";
         _loc1_["detailMc0"]["detailMc"]["lvMc"]["lvHigh"]["txt"].text = "";
         _loc1_["detailMc0"]["detailMc"]["decTxt"].text = "";
         _loc1_["detailMc0"]["rewardTxt"].text = "";
         _loc1_["detailMc0"]["goldMc_0"]["txt"].text = "";
         _loc1_["detailMc0"]["xpMc_0"]["txt"].text = "";
         GF.removeAllChild(_loc1_["detailMc0"]["bossHolder"]);
         GF.removeAllChild(_loc1_["detailMc0"]["rewardItem"]["holder"]);
         _loc1_["detailMc0"]["rewardItem"].visible = false;
         Central.main.hideDynamicTooltip(_loc1_["detailMc0"]["rewardItem"]);
      }
      
      private function hideBossDetail(param1:MouseEvent = null) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = this["panelMC"]["panelMC"]["bossDetailMc"];
         this.selectedBattle = null;
         _loc2_.gotoAndPlay(Timeline.EXIT);
      }
      
      public function ShowBossDetail(param1:MovieClip) : void
      {
         var _loc2_:Item = null;
         var _loc3_:MovieClip = null;
         var _loc4_:* = undefined;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:Array = [];
         var _loc8_:Array = [];
         if(this.charLevel + 5 < 25)
         {
            _loc5_ = 25;
         }
         else
         {
            _loc5_ = this.charLevel + 5;
         }
         if(this.charLevel - 5 < 15)
         {
            _loc4_ = 15;
         }
         else
         {
            _loc4_ = this.charLevel - 5;
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideBossDetail);
         this.clearBossDetail();
         param1["detailMc0"]["detailMc"].visible = true;
         param1["detailMc0"]["detailMc"]["lvMc"]["lvLow"]["txt"].text = _loc4_;
         param1["detailMc0"]["detailMc"]["lvMc"]["lvHigh"]["txt"].text = _loc5_;
         param1["detailMc0"]["detailMc"]["nameTxt"].text = this.selectedBattle.enemy[0].name;
         param1["detailMc0"]["detailMc"]["decTxt"].text = "";
         _loc2_ = Item.getItem(this.selectedBattle.enemy[0].swfName);
         param1["detailMc0"]["bossHolder"].addChild(MovieClip(_loc2_.getAsset("StatichuntingHouse")));
         param1["detailMc0"]["rewardTxt"].text = this.langArr[11];
         param1["detailMc0"]["goldMc_0"]["txt"].text = this.selectedBattle.gold;
         param1["detailMc0"]["xpMc_0"]["txt"].text = this.selectedBattle.xp;
         _loc7_ = this.selectedBattle.reward[0].split("_");
         _loc6_ = Central.main.toolkit.getDisplayData(String(_loc7_[0]));
         param1["detailMc0"]["rewardItem"].visible = true;
         param1["detailMc0"]["rewardItem"]["holder"].addChild(_loc6_.mc);
         Central.main.showDynamicTooltip(param1["detailMc0"]["rewardItem"],String("<font size=\'16\'>" + _loc6_.tooltip + "</font>"));
         param1["detailMc0"]["rewardItem"]["txt"].text = "X" + _loc7_[1];
         param1["detailMc0"]["requireTxt"].text = this.langArr[12];
         param1["detailMc0"]["heartAmount"].text = "X" + this.selectedBattle.energy;
         Central.main.initButton(param1["attackBtn"],this.attackBoss,ButtonData.BATTLE);
      }
      
      private function attackBoss(param1:MouseEvent = null) : void
      {
         if(this.selectedBattle.energy > this.energyRemain)
         {
            this.gotoGetHeart(param1);
            return;
         }
         this.checkInventoryBeforeBattle();
      }
      
      private function checkInventoryBeforeBattle(param1:MouseEvent = null) : void
      {
         var _loc2_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
         var _loc3_:Array = this.selectedBattle.reward[0].split("_");
         var _loc4_:int = int(_loc3_[1]);
         if(Account.getAccountType() == Account.PREMIUM)
         {
            if(_loc2_.length + _loc4_ > Data.INV_SPACE_MATERIAL_PREMIUM)
            {
               Central.main.showConfirmation(this.langArr[17],this.confirmAttack,new Function());
            }
            else
            {
               this.confirmAttack(param1);
            }
         }
         else if(_loc2_.length + _loc4_ > Data.INV_SPACE_MATERIAL_FREE)
         {
            Central.main.showConfirmation(this.langArr[17],this.confirmAttack,new Function());
         }
         else
         {
            this.confirmAttack(param1);
         }
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(this.langArr[16],"Academy");
      }
      
      private function confirmAttack(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:Object = this.getChallengeBattleObjectBySlot(this.selectedBattle.slot);
         if(_loc2_ == null)
         {
            Central.main.onError("7711","Local Enemy Error");
            return;
         }
         Out.debug(this,"enemyObj=" + GF.printObject(_loc2_));
         var _loc3_:* = "";
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.enemy.length)
         {
            if(_loc3_.length > 0)
            {
               _loc3_ += ",";
            }
            _loc3_ += _loc2_.enemy[_loc4_].id;
            _loc4_++;
         }
         Out.debug(this,"enemyStr=" + _loc3_);
         Central.main.showAmfLoading();
         Central.main.eventBattleMethod = "token";
         Central.main.eventWallFeed = "halloween2016";
         Central.main.amfClient.service("HalloweenEvent2016.startBattle",[Account.getAccountSessionKey(),_loc3_,Central.main.getHash(_loc3_)],this.reduceHeartResponse);
      }
      
      private function reduceHeartResponse(param1:Object) : void
      {
         Out.debug(this,"reduceHeartResponse, response=" + GF.printObject(param1));
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.ivn = param1.z9f != null ? String(param1.z9f) : Central.main.ivn;
            Central.main.hideAmfLoading();
            this.curDetailsPanel.gotoAndPlay("gobattle");
            this.curDetailsPanel = null;
         }
      }
      
      public function goBattle() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         Central.main.hideAmfLoading();
         var _loc3_:String = "";
         Central.mission.clearMission();
         this.energyRefillCounting.stopTimer();
         _loc1_ = 0;
         while(_loc1_ < this.selectedBattle.enemy.length)
         {
            if(_loc3_ != "")
            {
               _loc3_ += "," + String(this.selectedBattle.enemy[_loc1_].id);
            }
            else
            {
               _loc3_ += String(this.selectedBattle.enemy[_loc1_].id);
            }
            _loc1_++;
         }
         Central.battle.bossId = _loc3_;
         Central.battle.subType = BattleData.SUBTYPE_BOSS;
         _loc2_ = new background();
         Central.battle.setBattleBg(MovieClip(_loc2_));
         Central.main.setEnemy(this.selectedBattle.enemy);
      }
      
      private function updateGoldDisplay() : void
      {
         this["panelMC"]["panelMC"]["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      private function getChallengeBattleObjectBySlot(param1:int) : Object
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this.challengeBattleObject)
         {
            if(_loc2_.slot == param1)
            {
               return _loc2_;
            }
         }
         return null;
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
      var _loc8_:int = 0;
      var _loc9_:String = null;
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
         _loc8_ = Math.floor(_loc6_ / 3600);
         _loc6_ %= 60;
         _loc7_ %= 60;
         _loc9_ = String(this.checkDigits(_loc8_) + ":" + this.checkDigits(_loc7_) + ":" + this.checkDigits(_loc6_));
         this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc9_);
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
      var _loc4_:int = 0;
      var _loc5_:String = null;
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
         _loc4_ = Math.floor(_loc2_ / 3600);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc5_ = String(this.checkDigits(_loc4_) + ":" + this.checkDigits(_loc3_) + ":" + this.checkDigits(_loc2_));
         this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc5_);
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
