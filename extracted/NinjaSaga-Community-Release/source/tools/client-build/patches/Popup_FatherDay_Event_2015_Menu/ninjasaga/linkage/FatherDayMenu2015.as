package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.Toolkit;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#666666", frameRate="24")]
   public class FatherDayMenu2015 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var selectedBattle:Object = {"enemy":[Central.main.ENEMY_DATA.find("enemy400"),Central.main.ENEMY_DATA.find("enemy401"),Central.main.ENEMY_DATA.find("enemy402")]};
      
      private var bossSwfArr:Array = [];
      
      private var enemyReward:Array = ["item879","item880"];
      
      private var rewardList:Array = ["wpn1162","back431"];
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var buyItemNum:int;
      
      private var tokenToPay:int;
      
      private var buyItemPrice:int = 10;
      
      private var buyHeartMax:int = 10;
      
      private var buyItemPriceB:int = 100;
      
      private var buyHeartMaxB:int = 25;
      
      private var mc:MovieClip;
      
      private var heartItemId:String = "item877";
      
      private var packageSkill:Array = Central.main.getMainChar().getGender() == 0 ? [{
         "id":"skill568",
         "token":1999,
         "gold":0
      },{
         "id":"skill569",
         "token":0,
         "gold":5000000
      },{
         "id":"set1938",
         "token":599,
         "gold":0
      }] : [{
         "id":"skill568",
         "token":1999,
         "gold":0
      },{
         "id":"skill569",
         "token":0,
         "gold":5000000
      },{
         "id":"set1939",
         "token":599,
         "gold":0
      }];
      
      private var showResponse:Object;
      
      private var packageType:int;
      
      private var popupMc:MovieClip;
      
      public function FatherDayMenu2015()
      {
         super();
      }
      
      private function initButtonAndText() : void
      {
         var i:int = 0;
         var txt:String = null;
         var func:Function = null;
         var mc:* = undefined;
         var tmpArr:Array = null;
         var txtIndex:Array = [["titleTxt"],AppData.lang == AppData.ZH ? "奧丁的試煉" : "Odin\'s Trial",["popupStoryLine","panel","titleTxt"],AppData.lang == AppData.ZH ? "故事" : (AppData.lang == AppData.EN ? "Story" : "Historia"),["popupStoryLine","panel","descTxt"],AppData.lang == AppData.ZH ? "前段時間在仙宮，弗麗嘉和奧丁在皇家花園溜達時，弗麗嘉跟奧丁提到參觀火之村，通過試驗去尋找有前途的戰士。\n\n他說：「現在已是時候證明自己在鋪天蓋地的逆境中，克服這種考驗和值得我光榮的獎勵。」\n\n（注：你應該從母親節2015和父親節2015相應的活動素材來解封終極獎勵。）" : "Some time ago in Asgard while Frigga and Odin are having a quiet saunter in the royal garden, Frigga told Odin to visit the Village of Fire to look for promising warriors when Ragnarok comes. Odin, the All-Father agreed and organized a trial to choose the best of the best.\n\nHe said \"The time has come to prove yourself in the face of overwhelming adversity. Overcome this trials and be worthy of my glorious reward.\"\n\n",["popupRewardList","panel","titleTxt"],AppData.lang == AppData.ZH ? "獎勵" : (AppData.lang == AppData
         .EN ? "Rewards List" : "Lista de recompensas"),["popupSkillMc","panel","titleTxt"],AppData.lang == AppData.ZH ? "終極獎勵" : (AppData.lang == AppData.EN ? "Ultimate Reward" : "Recompensa última"),["popupPackage","panel","titleTxt"],AppData.lang == AppData.ZH ? "活動商店" : (AppData.lang == AppData.EN ? "Event Shop" : "Tienda de evento"),["popupPackage","panel","subTitle0"],"",["popupPackage","panel","subTitle1"],"",["goldTxt"],Central.main.getMainChar().getGold(),["tokenTxt"],Account.getAccountBalance(),["getHeartPopup","panel","titleTxt"],AppData.lang == AppData.ZH ? "神殿鑰匙" : "Shrine Key",["getHeartPopup","panel","amountTxt"],this.buyItemNum + "/" + this.buyHeartMax,["getHeartPopup","panel","tokenTxt"],this.tokenToPay,["popupSkillMc","panel","getMaterialPopup","panel","titleTxt"],AppData.lang == AppData.ZH ? "神聖光源" : "Holy Light",["popupSkillMc","panel","getMaterialPopup","panel","amountTxt"],this.buyItemNum + "/" + (this.buyHeartMaxB - Toolkit.getItemCount("item878")),["popupSkillMc","panel","getMaterialPopup"
         ,"panel","tokenTxt"],this.tokenToPay,["scrollItemTxt"],Toolkit.getItemCount(this.heartItemId),["bossDetailMc","panel","detailMc0","rewardTxt"],AppData.lang == AppData.ZH ? "獎勵" : "Rewards",["bossDetailMc","panel","detailMc0","chanceTxt"],AppData.lang == AppData.ZH ? "有機會獲得" : "Chance to get",["bossDetailMc","panel","requireTxt"],AppData.lang == AppData.ZH ? "戰鬥條件" : "Requirements"];
         var arr:Array = [["Btn0"],this.showPopup,ButtonData.BATTLE,["Btn2"],this.showPopup,AppData.lang == AppData.ZH ? "獎勵" : (AppData.lang == AppData.EN ? "Rewards List" : "Lista de recompensas"),["Btn3"],this.showPopup,AppData.lang == AppData.ZH ? "終極獎勵" : (AppData.lang == AppData.EN ? "Ultimate Reward" : "Recompensa última"),["Btn4"],this.showPopup,AppData.lang == AppData.ZH ? "故事" : (AppData.lang == AppData.EN ? "Story" : "Historia"),["scrollBtn"],this.showPopup,"",["getMoreBtn"],Central.main.gotoPaymentGateway,"",["convertBtn"],Central.main.gotoPaymentGateway,"",["popupRewardList","panel","MaterialHouseBtn"],this.gotoMaterialHouse,AppData.lang == AppData.ZH ? "素材坊" : (AppData.lang == AppData.EN ? "Material Market" : "Mercado de material")];
         var arrD:Array = [["bossDetailMc","panel","attackBtn"],this.goBattle,ButtonData.ATTACK,Toolkit.getItemCount(this.heartItemId) > 0,["getHeartPopup","panel","buyBtn"],this.confirmBuyHeart,ButtonData.BUY,Account.getAccountBalance() >= this.tokenToPay,["Btn1"],this.showPopup,AppData.lang == AppData.ZH ? "活動商店" : (AppData.lang == AppData.EN ? "Event Shop" : "Tienda de evento"),this.showResponse.result.is_free != -1,["popupSkillMc","panel","getMaterialBtn"],this.showPopup,"",Toolkit.getItemCount("item878") < this.buyHeartMaxB,["popupSkillMc","panel","getMaterialPopup","panel","buyBtn"],this.confirmBuyMotherMaterial,ButtonData.BUY,Account.getAccountBalance() >= this.tokenToPay];
         var arrF:Array = [];
         var arrE:Array = [["getHeartPopup","panel","btnNextPage"],this.buyItemNum < this.buyHeartMax,["getHeartPopup","panel","btnPrevPage"],this.buyItemNum > 1,["popupSkillMc","panel","getMaterialPopup","panel","btnNextPage"],this.buyItemNum < this.buyHeartMaxB - Toolkit.getItemCount("item878"),["popupSkillMc","panel","getMaterialPopup","panel","btnPrevPage"],this.buyItemNum > 1];
         var arrB:Array = [["btnClose"],this.hidePopup,["bossDetailMc","panel","btnClose"],this.hidePopup,["popupStoryLine","panel","btnClose"],this.hidePopup,["popupRewardList","panel","btnClose"],this.hidePopup,["popupPackage","panel","btnClose"],this.hidePopup,["getHeartPopup","panel","btnClose"],this.hidePopup,["getHeartPopup","panel","btnNextPage"],this.changeBuyHeartNum,["getHeartPopup","panel","btnPrevPage"],this.changeBuyHeartNum,["popupSkillMc","panel","btnClose"],this.hidePopup,["popupSkillMc","panel","getMaterialPopup","panel","btnClose"],this.hidePopup,["popupSkillMc","panel","getMaterialPopup","panel","btnNextPage"],this.changeBuyMotherMaterialNum,["popupSkillMc","panel","getMaterialPopup","panel","btnPrevPage"],this.changeBuyMotherMaterialNum];
         var arrC:Array = [];
         var GetMc:Function = function(param1:*, param2:Array):*
         {
            var _loc3_:int = 0;
            while(_loc3_ < param2.length)
            {
               if(!param1[param2[_loc3_]])
               {
                  return null;
               }
               param1 = param1[param2[_loc3_]];
               _loc3_++;
            }
            return param1;
         };
         tmpArr = txtIndex;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               txt = tmpArr[i + 1];
               mc.text = txt;
            }
            i += 2;
         }
         tmpArr = arr;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               func = tmpArr[i + 1];
               txt = tmpArr[i + 2];
               Central.main.disableButton(mc,func,txt);
               Central.main.initButton(mc,func,txt);
            }
            i += 3;
         }
         tmpArr = arrB;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               func = tmpArr[i + 1];
               mc.removeEventListener(MouseEvent.CLICK,func);
               mc.addEventListener(MouseEvent.CLICK,func);
            }
            i += 2;
         }
         tmpArr = arrC;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               txt = tmpArr[i + 1];
               mc.stop();
               Central.main.hideDynamicTooltip(mc);
               Central.main.showDynamicTooltip(mc,txt);
            }
            i += 2;
         }
         tmpArr = arrD;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               func = tmpArr[i + 1];
               txt = tmpArr[i + 2];
               Central.main.disableButton(mc,func,txt);
               mc.filters = [this.dimFilter];
               if(tmpArr[i + 3])
               {
                  Central.main.initButton(mc,func,txt);
                  mc.filters = null;
               }
            }
            i += 4;
         }
         tmpArr = arrE;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               mc.visible = tmpArr[i + 1];
            }
            i += 2;
         }
         tmpArr = arrF;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               if(tmpArr[i + 1])
               {
                  mc.filters = null;
               }
               else
               {
                  mc.filters = [this.dimFilter];
               }
            }
            i += 2;
         }
         Central.main.updateMenu();
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("material_house");
      }
      
      // Genjutsu: the server takes the Shrine Key and opens the battle first.
      public function goBattle(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FathersDay2015.startBattle",[Central.main.account.getAccountSessionKey()],this.gjStartBattle);
      }

      private function gjStartBattle(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(!Central.main.validateAmfResponse(param1))
         {
            return;
         }
         Toolkit.removeInventoryByArray(["item877"]);
         Central.mission.clearMission();
         Central.main.eventWallFeed = "fathersDay2015";
         Central.battle.bossId = this.selectedBattle.enemy[0].id + "," + this.selectedBattle.enemy[1].id + "," + this.selectedBattle.enemy[2].id;
         Central.battle.subType = BattleData.SUBTYPE_BOSS;
         Central.battle.setBattleBg(MovieClip(new background()));
         Central.main.eventBattleMethod = "token";
         Central.main.setEnemy(this.selectedBattle.enemy);
      }
      
      private function claimPet(param1:MouseEvent = null) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FathersDay2015.claimSecretReward",[Central.main.account.getAccountSessionKey()],this.claimPetResponse);
      }
      
      private function claimPetResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(param1.full)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "背包已滿!" : "Inventory Full!");
            return;
         }
         if(Central.main.validateAmfResponse(param1))
         {
            this.onShowPopup(this.popupMc);
         }
      }
      
      private function claimPackage(param1:MouseEvent) : void
      {
         this.packageType = int(param1.currentTarget.name.replace("buyBtn_","")) + 1;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FathersDay2015.claimPackage",[Central.main.account.getAccountSessionKey(),this.packageType],this.claimPackageResponse);
      }
      
      private function claimPackageResponse(param1:Object) : void
      {
         Central.main.hideAmfLoading();
         if(param1.full)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "背包已滿!" : "Inventory Full!");
            return;
         }
         if(Central.main.validateAmfResponse(param1))
         {
            this.onShowPopup(this.popupMc);
         }
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FathersDay2015.getBattleStatus",[Central.main.account.getAccountSessionKey()],this.showResponseFunction);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.ivn = param1.z9f != null ? String(param1.z9f) : "";
            Central.main.hideAmfLoading();
            this.showResponse = param1;
            if(param1.result.is_free == 1)
            {
               this.packageSkill[2].token = 0;
               this.packageSkill[2].gold = 0;
            }
            else if(param1.result.is_free == 0)
            {
               this.packageSkill[2].token = -1;
               this.packageSkill[2].gold = -1;
            }
            this.loadBossSwf();
            this["panelMC"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panelMC"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.8;
         }
         this.initButtonAndText();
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
         this.initButtonAndText();
      }
      
      private function confirmBuyHeart(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FathersDay2015.buyShrineKey",[Account.getAccountSessionKey(),this.buyItemNum,Central.main.getHash(String(this.buyItemNum))],this.getHeartResponse);
      }
      
      private function getHeartResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.onShowPopup(this.popupMc);
            this.mc["getHeartPopup"].gotoAndPlay(Timeline.EXIT);
         }
      }
      
      private function changeBuyMotherMaterialNum(param1:MouseEvent = null) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnNextPage":
               ++this.buyItemNum;
               break;
            case "btnPrevPage":
               --this.buyItemNum;
         }
         this.tokenToPay = this.buyItemPriceB * this.buyItemNum;
         this.initButtonAndText();
      }
      
      private function confirmBuyMotherMaterial(param1:MouseEvent) : void
      {
         if(!Toolkit.checkInventory("material",this.buyItemNum))
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "背包空間不足!" : "Inventory Full!");
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FathersDay2015.buyMotherMaterial",[Account.getAccountSessionKey(),this.buyItemNum,Central.main.getHash(String(this.buyItemNum))],this.buyMotherMaterialResponse);
      }
      
      private function buyMotherMaterialResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            this.onShowPopup(this.popupMc);
            this.mc["popupSkillMc"]["panel"]["getMaterialPopup"].gotoAndPlay(Timeline.EXIT);
            this.onShowPopup(MovieClip(this.popupMc.parent.parent));
         }
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "Btn0":
               this.mc["bossDetailMc"].gotoAndPlay(Timeline.SHOW);
               break;
            case "Btn1":
               this.mc["popupPackage"].gotoAndPlay(Timeline.SHOW);
               break;
            case "Btn2":
               this.mc["popupRewardList"].gotoAndPlay(Timeline.SHOW);
               break;
            case "Btn3":
               this.mc["popupSkillMc"].gotoAndPlay(Timeline.SHOW);
               break;
            case "Btn4":
               this.mc["popupStoryLine"].gotoAndPlay(Timeline.SHOW);
               break;
            case "scrollBtn":
               this.mc["getHeartPopup"].gotoAndPlay(Timeline.SHOW);
               break;
            case "getMaterialBtn":
               this.mc["popupSkillMc"]["panel"]["getMaterialPopup"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Object = null;
         var _loc13_:Array = null;
         var _loc14_:int = 0;
         var _loc15_:Array = null;
         var _loc16_:Object = null;
         var _loc17_:MovieClip = null;
         var _loc18_:String = null;
         var _loc19_:int = 0;
         var _loc20_:Boolean = false;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "bossDetailMc":
               _loc3_ = int(Central.main.getMainChar().getLevel());
               param1.gotoAndStop("enemy" + 1);
               _loc4_ = param1["detailMc0"];
               _loc5_ = this.selectedBattle.enemy;
               this.selectedBattle.enemy.push(this.selectedBattle.enemy.shift());
               this.selectedBattle.enemy.push(this.selectedBattle.enemy.shift());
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
                  _loc4_ = param1["detailMc" + _loc2_];
                  _loc12_ = this.selectedBattle.enemy[1];
                  _loc4_["lvMc"]["lvLow"]["txt"].text = _loc3_ - 5 > _loc12_.maxLevel ? _loc12_.maxLevel : _loc3_ - 5;
                  _loc4_["lvMc"]["lvHigh"]["txt"].text = _loc3_ + 5 < _loc12_.minLevel ? _loc12_.minLevel : _loc3_ + 5;
                  _loc4_["goldMc"]["txt"].text = (_loc12_.gold + 40 * _loc3_) * this.selectedBattle.enemy.length;
                  _loc4_["xpMc"]["txt"].text = (_loc12_.xp + 50 * _loc3_) * this.selectedBattle.enemy.length;
                  _loc13_ = this.enemyReward;
                  _loc14_ = 0;
                  while(_loc14_ < _loc13_.length)
                  {
                     _loc15_ = _loc13_[_loc14_].split(":");
                     _loc16_ = Toolkit.getDisplayData(_loc15_[0]);
                     _loc17_ = _loc4_["rewardItem" + _loc14_];
                     _loc17_.visible = true;
                     _loc17_["holder"].addChild(_loc16_.mc);
                     Central.main.showDynamicTooltip(_loc17_,String("<font size=\'16\'>" + _loc16_.tooltip + "</font>"));
                     _loc17_["txt"].text = "x" + (_loc15_[1] === undefined ? "1" : _loc15_[1]);
                     _loc14_++;
                  }
                  while(_loc4_["rewardItem" + _loc14_])
                  {
                     _loc4_["rewardItem" + _loc14_].visible = false;
                     _loc14_++;
                  }
                  _loc2_++;
               }
               this.selectedBattle.enemy.push(this.selectedBattle.enemy.shift());
               break;
            case "popupPackage":
               _loc2_ = 0;
               while(_loc2_ < this.packageSkill.length)
               {
                  _loc18_ = this.packageSkill[_loc2_].id;
                  _loc19_ = this.packageSkill[_loc2_].token + this.packageSkill[_loc2_].gold;
                  _loc20_ = _loc18_.indexOf("skill") >= 0 ? Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_SKILL,_loc18_)) : Boolean(Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,_loc18_));
                  Central.main.showIconData(param1["iconMc_" + _loc2_],_loc18_);
                  param1["tick_" + _loc2_].visible = _loc20_;
                  param1["buyBtn_" + _loc2_].visible = !_loc20_;
                  param1["price_" + _loc2_].text = _loc19_ > 0 ? _loc19_ : (AppData.lang == AppData.ZH ? "免費\n(節日限定)" : "Free\n(Event Only)");
                  param1["skillName_" + _loc2_].text = Toolkit.getDisplayData(_loc18_).itemData.name;
                  if(_loc19_ < 0)
                  {
                     Central.main.disableButton(param1["buyBtn_" + _loc2_],this.claimPackage,AppData.lang == AppData.ZH ? "即將推出" : (AppData.lang == AppData.EN ? "Coming Soon" : "Proximamente"));
                  }
                  else
                  {
                     Central.main.disableButton(param1["buyBtn_" + _loc2_],this.claimPackage,"buy");
                  }
                  param1["buyBtn_" + _loc2_].filters = [this.dimFilter];
                  if(_loc19_ > 0 && Account.getAccountBalance() >= this.packageSkill[_loc2_].token && Central.main.getMainChar().getGold() >= this.packageSkill[_loc2_].gold)
                  {
                     Central.main.initButton(param1["buyBtn_" + _loc2_],this.claimPackage,"buy");
                     param1["buyBtn_" + _loc2_].filters = null;
                  }
                  else if(_loc19_ == 0)
                  {
                     Central.main.initButton(param1["buyBtn_" + _loc2_],this.claimPackage,"claim");
                     param1["buyBtn_" + _loc2_].filters = null;
                  }
                  _loc2_++;
               }
               break;
            case "popupRewardList":
               _loc2_ = 0;
               while(_loc2_ < this.rewardList.length)
               {
                  Central.main.showIconData(param1["IconMc2_" + _loc2_],this.rewardList[_loc2_]);
                  _loc2_++;
               }
               break;
            case "popupSkillMc":
               _loc6_ = "pet145";
               _loc7_ = "item878";
               _loc8_ = "item880";
               _loc9_ = Toolkit.getItemCount(_loc7_);
               _loc10_ = Toolkit.getItemCount(_loc8_);
               _loc11_ = 25;
               param1["txt1"].text = _loc9_ + "/" + _loc11_;
               param1["txt2"].text = _loc10_ + "/" + _loc11_;
               param1["txt1"].textColor = _loc9_ < _loc11_ ? 16711680 : 8519679;
               param1["txt2"].textColor = _loc10_ < _loc11_ ? 16711680 : 8519679;
               Central.main.showIconData(param1["iconMc_0"],_loc6_);
               Central.main.showIconData(param1["IconMc_1"],_loc7_);
               Central.main.showIconData(param1["IconMc_2"],_loc8_);
               Central.main.disableButton(param1["claimBtn"],this.claimPet,"claim");
               param1["claimBtn"].filters = [this.dimFilter];
               if(_loc9_ >= _loc11_ && _loc10_ >= _loc11_)
               {
                  Central.main.initButton(param1["claimBtn"],this.claimPet,"claim");
                  param1["claimBtn"].filters = null;
               }
               break;
            case "popupStoryLine":
               break;
            case "getHeartPopup":
               this.buyItemNum = 1;
               this.tokenToPay = this.buyItemNum * this.buyItemPrice;
               break;
            case "getMaterialPopup":
               this.buyItemNum = this.buyHeartMaxB - Toolkit.getItemCount("item878");
               this.tokenToPay = this.buyItemNum * this.buyItemPriceB;
         }
         this.initButtonAndText();
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
   }
}

