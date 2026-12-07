package ninjasaga.linkage
{
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
   import ninjasaga.Toolkit;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class FathersDay2016_Battle extends PanelBase
   {
      
      public var Easter2015EventBtn:MovieClip;
      
      public var panelMC:MovieClip;
      
      private var selectedBattle:Object = {"enemy":[Central.main.ENEMY_DATA.find("enemy532")]};
      
      private var bossSwfArr:Array = [];
      
      private var challengeBattleObject2:Object = {"enemy532":{"reward":["item1009"]}};
      
      private var enemyReward:Array = ["item1009"];
      
      private var showResponse:Object;
      
      private var popupMc:MovieClip;
      
      private var totalPage:uint;
      
      private var curPage:uint = 1;
      
      private var storyEn:Array = ["Recently, in order to have gorgeous blossoms in the village, the Ninja Scientists conducted a series of flower experiment. However, the experiment did not live up to all their expectations. The flowers quickly grew stronger, and eventually became scary monsters!\nDue to an excess of experimental drugs, these flowers mutated into powerful monsters with sturdy muscular physique. They escaped from the lab, threatening to destroy the village. The special forces that sent out by Yudai are not strong enough to suppress that large number of monsters. The Fire Village needs your help now! Defeat them to ensure the village’s peacefulness and stability!"];
      
      private var storyZh:Array = ["為了令忍村裡的花朵都生長得又大又漂亮, 忍村裡的科技研發部最近進行了一系列實驗。但是, 實驗進行得不太順利, 花朵的生長速度超出了預想, 並長出了手腳, 變成一隻隻怪物。由於實驗的藥物使怪物們的體質異常強大, 眾多的怪物從實驗室逃出來呢! 村長所派出的特別部隊亦不足以鎮壓所有怪物, 現在火之村需要您們呢! 快來一起撃倒怪物保護村子吧!"];
      
      public function FathersDay2016_Battle()
      {
         super();
      }
      
      override protected function setPanelContent() : void
      {
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "花朵的異變" : "The Mutation of Flowers",["popupStoryLine","panel","titleTxt"],this.isZh ? "故事" : "Story",["specialTxt"],this.isZh ? "打敗太陽花魔怪, 獲取豐富經驗值並隨機獲得素材!\n普通玩家只能領取獎勵一次, 而忍者紋章玩家則有兩次機會呢!" : "Gain a huge amount of XP and randomly get up to 1 materials by defeating the Blossom Spirits.\nRemember, free users can only fight it once a day. \nEmblem users can fight it twice!",["bossDetailMc","panel","detailMc0","rewardTxt"],this.isZh ? "獎勵" : "Reward",["bossDetailMc","panel","detailMc0","chanceTxt"],this.isZh ? "有機會獲得" : "Chance to get",["popupStoryLine","panel","descTxt"],this.isZh ? "為了令忍村裡的花朵都生長得又大又漂亮, 忍村裡的科技研發部最近進行了一系列實驗。但是, 實驗進行得不太順利, 花朵的生長速度超出了預想, 並長出了手腳, 變成一隻隻怪物。由於實驗的藥物使怪物們的體質異常強大, 眾多的怪物從實驗室逃出來呢! 村長所派出的特別部隊亦不足以鎮壓所有怪物, 現在火之村需要您們呢! 快來一起撃倒怪物保護村子吧!" : "Recently, in order to have gorgeous blossoms in the village, the Ninja Scientists conducted a series of flower experiment. However, the experiment did not live up to all their expectations. The flowers quickly grew stronger, and eventually became scary monsters!\nDue to an excess of experimental drugs, these flowers mutated into powerful monsters with sturdy muscular physique. They escaped from the lab, threatening to destroy the village. The special forces that sent out by Yudai are not strong enough to suppress that large number of monsters. The Fire Village needs your help now! Defeat them to ensure the village’s peacefulness and stability!"
         ,["dateTxt"],this.isZh ? "" : ""];
         this.panelContent.arrB = [["specialEnemyBattleBtn"],this.showPopup,this.isZh ? "挑戰" : "Battle",this.showResponse.result.daily_battle_data,["bossDetailMc","panel","attackBtn"],this.goBattle,ButtonData.ATTACK,true,["storyBtn"],this.showPopup,this.isZh ? "故事" : "Story",true,["packageBtn"],this.showPopup,this.isZh ? "忍術套裝" : "Skill Package",true,["goBtn2"],this.gotoMaterialHouse,this.isZh ? "素材坊" : "Material House",true,["popupStoryLine","panel","btnNextPage"],this.changePage,"",true,["popupStoryLine","panel","btnPrevPage"],this.changePage,"",true];
         this.panelContent.arrC = [["btnClose"],this.hidePopup,true,["bossDetailMc","panel","btnClose"],this.hidePopup,true,["popupStoryLine","panel","btnClose"],this.hidePopup,true];
         this.panelContent.arrE = [["zh_0"],this.isZh,["en_0"],!this.isZh];
         this.panelContent.arrG = [];
         this.panelContent.arrF = [["Emblem"],this.isZh ? "<font size=\'15\'>高級會員每天可打兩次,普通會員一天一次</font>" : "<font size=\'15\'>Emblem user can battle twice a day.</font>"];
         trace("AppData.lang == AppData.EN && this.curPage == this.storyEn.length = " + (AppData.lang == AppData.EN));
         trace("this.curPage == this.storyEn.length = " + (this.curPage == this.storyEn.length));
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("material_house");
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ChildrensDay2018.getSpecialBattleStatus",[Central.main.account.getAccountSessionKey()],this.showResponseFunction);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.showResponse = param1;
            this.loadBossSwf();
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.7;
         }
         this.loadPanelContent();
      }
      
      // Genjutsu: the server counts today's battle and opens it first.
      private function goBattle(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("ChildrensDay2018.startBattle",[Central.main.account.getAccountSessionKey()],this.gjStartBattle);
      }
      
      private function gjStartBattle(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(!Central.main.validateAmfResponse(param1))
         {
            return;
         }
         Central.mission.clearMission();
         Central.main.eventWallFeed = "Fatherday2016";
         Central.battle.bossId = this.selectedBattle.enemy[0].id;
         Central.battle.subType = BattleData.SUBTYPE_BOSS;
         Central.battle.setBattleBg(MovieClip(new background()));
         Central.main.eventBattleMethod = "token";
         Central.main.setEnemy(this.selectedBattle.enemy);
      }
      
      public function loadBossSwf() : Boolean
      {
         var returnValue:Boolean = false;
         var swfArr:Array = null;
         var i:String = null;
         this.bossSwfArr = [this.selectedBattle.enemy[0].id];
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
      
      private function changePage(param1:MouseEvent) : void
      {
         trace("testse");
         switch(String(param1.currentTarget.name))
         {
            case "btnPrevPage":
               --this.curPage;
               if(this.curPage < 1)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               if(this.curPage == 1)
               {
                  this.popupMc["panel"]["btnPrevPage"].visible = false;
                  this.popupMc["panel"]["btnNextPage"].visible = true;
               }
               break;
            case "btnNextPage":
               ++this.curPage;
               if(this.curPage > this.storyEn.length)
               {
                  this.curPage = this.storyEn.length;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
               if(this.curPage == this.storyEn.length)
               {
                  this.popupMc["panel"]["btnPrevPage"].visible = true;
                  this.popupMc["panel"]["btnNextPage"].visible = false;
               }
         }
         this.changeStory();
      }
      
      private function changeStory() : void
      {
         this.mc["popupStoryLine"]["panel"]["descTxt"].text = this.storyEn[this.curPage - 1];
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "specialEnemyBattleBtn":
               this.mc["bossDetailMc"].gotoAndPlay(Timeline.SHOW);
               break;
            case "storyBtn":
               this.mc["popupStoryLine"].gotoAndPlay(Timeline.SHOW);
               break;
            case "packageBtn":
               Central.panel.getInstance().hide(this);
               Central.main.loadPopupPanel("childrenday_2018skill_package","ninjasaga.linkage.Childrenday_2018_package");
         }
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:Object = null;
         var _loc11_:MovieClip = null;
         this.popupMc = param1;
         trace("mc = " + param1);
         param1 = param1["panel"];
         trace("mc = " + param1);
         switch(param1.parent.name)
         {
            case "bossDetailMc":
               _loc3_ = int(Central.main.getMainChar().getLevel());
               param1.gotoAndStop("enemy" + 1);
               _loc4_ = param1["detailMc0"];
               _loc5_ = this.selectedBattle.enemy;
               _loc2_ = 0;
               while(_loc2_ < this.selectedBattle.enemy.length)
               {
                  if(_loc2_ > 0)
                  {
                     _loc4_["nameTxt"].text += "   ";
                  }
                  _loc4_["nameTxt"].text += this.selectedBattle.enemy[_loc2_].name;
                  _loc4_["bossHolder" + _loc2_].addChild(MovieClip(Item.getItem(this.selectedBattle.enemy[_loc2_].swfName).getAsset("StatichuntingHouse")));
                  _loc2_++;
               }
               _loc2_ = 0;
               while(_loc2_ < 1)
               {
                  _loc4_ = param1["detailMc0"];
                  _loc6_ = this.selectedBattle.enemy[_loc2_];
                  _loc4_["lvMc"]["lvLow"]["txt"].text = _loc3_ - 5 > _loc6_.maxLevel ? _loc6_.maxLevel : _loc3_ - 5;
                  _loc4_["lvMc"]["lvHigh"]["txt"].text = _loc3_ + 5 < _loc6_.minLevel ? _loc6_.minLevel : _loc3_ + 5;
                  _loc4_["goldMc"]["txt"].text = 100 * _loc3_;
                  _loc4_["xpMc"]["txt"].text = 2500 * _loc3_;
                  _loc7_ = this.enemyReward;
                  _loc8_ = 0;
                  while(_loc8_ < _loc7_.length)
                  {
                     _loc9_ = _loc7_[_loc8_].split(":");
                     _loc10_ = Toolkit.getDisplayData(_loc9_[0]);
                     _loc11_ = _loc4_["rewardItem" + _loc8_];
                     _loc11_.visible = true;
                     _loc11_["holder"].addChild(_loc10_.mc);
                     Central.main.showDynamicTooltip(_loc11_,String("<font size=\'16\'>" + _loc10_.tooltip + "</font>"));
                     _loc11_["txt"].text = "x" + (_loc9_[1] === undefined ? "1" : _loc9_[1]);
                     _loc8_++;
                  }
                  while(_loc4_["rewardItem" + _loc8_])
                  {
                     _loc4_["rewardItem" + _loc8_].visible = false;
                     _loc8_++;
                  }
                  _loc2_++;
               }
               break;
            case "popupStoryLine":
         }
         this.loadPanelContent();
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
   }
}

