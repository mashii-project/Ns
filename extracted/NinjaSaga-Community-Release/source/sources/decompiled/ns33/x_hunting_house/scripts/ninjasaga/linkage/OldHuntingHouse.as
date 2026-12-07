package ninjasaga.linkage
{
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
   import ninjasaga.Toolkit;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class OldHuntingHouse extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var enemyList:Array = [{
         "enemyId":"",
         "rewards":"",
         "rank":"",
         "status":0,
         "time":0
      }];
      
      private var currEnemyData:Array;
      
      private var itemList:Array;
      
      private var tokenFee:int = 30;
      
      private const enemyPerPage:int = 5;
      
      private const maxItem:int = 6;
      
      private const maxEnemy:int = 2;
      
      private var currPage:int;
      
      private var swfPath:Array;
      
      private var totalGold:int = 0;
      
      private var totalXp:int = 0;
      
      private var currRoom:int = -1;
      
      private var currBoss:String = "";
      
      private var currSet:int;
      
      private var isSelect:Boolean = false;
      
      private var q7n:String = "";
      
      private var q7fn:String = "";
      
      public function OldHuntingHouse()
      {
         addFrameScript(0,this.frame1,5,this.frame6,9,this.frame10);
         super();
      }
      
      override protected function setPanelContent() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:* = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         this.panelContent.arrA = [["descTxt"],this.currEnemyData.length == 0 ? "" : this.currEnemyData[0].description,["title","titleTxt"],this.isZh ? "幻獸莊園" : "Eudemon Garden",["rewardTitle"],this.isZh ? "獎勵" : "Reward",["txt_description_npc"],this.isZh ? "擊敗敵人後你有機會得到以下獎勵" : "Get the chance to get the following rewards if you win",["weaponTitle"],this.isZh ? "武器:" : "Weapon:",["clothingTitle"],this.isZh ? "服裝:" : "Clothing:",["itemTitle"],this.isZh ? "物品:" : "Item:",["xpTxt"],this.totalXp,["goldTxt"],this.totalGold,["pageChange","pageTxt"],this.currPage + "/" + Math.ceil(this.enemyList.length / this.enemyPerPage),["tokenTxt"],Central.main.account.getAccountBalance()];
         this.panelContent.arrB = [["attackBtn"],this.onClickGoBattle,ButtonData.BATTLE,this.currEnemyData.length > 0 && this.enemyList[this.currRoom].time > 0 && !this.isSelect,["materialBtn"],this.onClickMaterialHouse,this.isZh ? "素材坊" : "Material\nMarket",!this.isSelect,["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["btnConditRefresh"],this.onClickRefresh,this.isZh ? "購買次數" : "Reset Times",this.currEnemyData.length > 0 && this.enemyList[this.currRoom].time == 0 && !this.isSelect];
         this.panelContent.arrC = [["closeBtn"],this.onClickExit,true,["pageChange","btnPrevPage"],this.onClickPageChange,true,["pageChange","btnNextPage"],this.onClickPageChange,true];
         this.panelContent.arrE = [["pageChange"],this.enemyList.length > 5,["pageChange","btnPrevPage"],this.currPage > 1,["pageChange","btnNextPage"],this.currPage < Math.ceil(this.enemyList.length / this.enemyPerPage),["btnConditRefresh"],this.currEnemyData.length > 0 && this.enemyList[this.currRoom] && this.enemyList[this.currRoom].time && this.enemyList[this.currRoom].time == 0 && this.mc["lock_" + (this.currRoom - (this.currPage - 1) * this.enemyPerPage)].visible == false];
         this.panelContent.arrF = [["emblemBtn"],this.isZh ? "<font size=\'15\'>普通玩家每天可以進行一次戰鬥\n高級玩家每天可以進行三次戰鬥<\font>" : "<font size=\'15\'>Free user can battle 1 time each day\nEmblem user can battle 3 times each day<\font>"];
         _loc1_ = 0;
         while(_loc1_ < this.enemyPerPage)
         {
            this.panelContent.arrE.push(["selectBtn_" + _loc1_],_loc1_ == this.currRoom - (this.currPage - 1) * this.enemyPerPage);
            this.panelContent.arrE.push(["bossMc_" + _loc1_],true);
            if(_loc1_ < this.enemyList.length - (this.currPage - 1) * this.enemyPerPage)
            {
               _loc4_ = "";
               _loc2_ = 0;
               while(_loc2_ < this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].enemyId.length)
               {
                  _loc5_ = Central.main.ENEMY_DATA.find(this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].enemyId[_loc2_]);
                  _loc4_ += _loc5_ != null ? _loc5_.name : "";
                  if(this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].enemyId.length > 1 && _loc2_ != this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].enemyId.length - 1)
                  {
                     _loc4_ += " & ";
                  }
                  _loc2_++;
               }
               _loc3_ = Central.main.ENEMY_DATA.find(this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].enemyId[0]);
               _loc6_ = _loc3_ != null ? int(_loc3_.minLevel) : 0;
               if(this.mc["bossMc_" + _loc1_] != null && this.mc["bossMc_" + _loc1_]["rankMc"] != null)
               {
                  this.mc["bossMc_" + _loc1_]["rankMc"].gotoAndStop(this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].rank);
               }
               this.panelContent.arrA.push(["bossMc_" + _loc1_,"timeTxt","timeTxt","txt"],"x" + this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].time);
               this.panelContent.arrB.push(["bossMc_" + _loc1_],this.onClickBoss,_loc4_ + "\nLevel:" + _loc6_,true);
               if(this.enemyList[_loc1_ + (this.currPage - 1) * this.enemyPerPage].time == 0)
               {
                  this.panelContent.arrD.push(["bossMc_" + _loc1_],false);
               }
               this.panelContent.arrE.push(["lock_" + _loc1_],Central.main.getMainChar().getLevel() < _loc6_);
               this.panelContent.arrF.push(["lock_" + _loc1_],this.isZh ? "<font size=\'15\'>你將於等級" + _loc6_ + "解鎖有關的怪物<\font>" : "<font size=\'15\'>You can unlock this when you are up to " + _loc6_ + " level<\font>");
            }
            else
            {
               this.panelContent.arrE.push(["bossMc_" + _loc1_],false);
               this.panelContent.arrE.push(["lock_" + _loc1_],false);
            }
            _loc1_++;
         }
         if(this.currEnemyData.length > 0)
         {
            _loc3_ = Central.main.ENEMY_DATA.find(this.enemyList[this.currRoom].enemyId[0]);
            _loc6_ = _loc3_ != null ? int(_loc3_.minLevel) : 0;
            if(this.enemyList[this.currRoom].time == 0)
            {
               if(Central.main.getMainChar().getLevel() < _loc6_)
               {
                  this.panelContent.arrF.push(["attackBtn"],this.isZh ? "<font size=\'15\'>你的等級不足</font>" : "<font size=\'15\'>Your level is not enough</font>");
               }
               else
               {
                  this.panelContent.arrF.push(["attackBtn"],this.isZh ? "<font size=\'15\'>你今天已沒有剩餘次數</font>" : "<font size=\'15\'>You have used all chances today</font>");
               }
            }
            else
            {
               this.panelContent.arrF.push(["attackBtn"],this.isZh ? "<font size=\'15\'>今天還可以進行" + this.enemyList[this.currRoom].time + "次戰鬥</font>" : "<font size=\'15\'>You still have " + this.enemyList[this.currRoom].time + " time(s) to battle</font>");
            }
         }
         _loc1_ = 0;
         while(_loc1_ < this.itemList.length)
         {
            _loc2_ = 0;
            while(_loc2_ < this.maxItem)
            {
               if(_loc2_ < this.itemList[_loc1_].length)
               {
                  this.panelContent.arrE.push(["itemMc_" + _loc1_,"iconMc_" + _loc2_],true);
                  this.panelContent.arrG.push(["itemMc_" + _loc1_,"iconMc_" + _loc2_],this.itemList[_loc1_][_loc2_],"1",false);
               }
               else
               {
                  this.panelContent.arrE.push(["itemMc_" + _loc1_,"iconMc_" + _loc2_],false);
               }
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      private function loadEnemySwf() : void
      {
         Central.main.loadSwf(this.swfPath,this.setEnemy);
      }
      
      private function setEnemy(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         var _loc4_:MovieClip = null;
         _loc2_ = 0;
         while(_loc2_ < this.currEnemyData.length)
         {
            if(this.mc["previewMc" + _loc2_] != null)
            {
               _loc3_.push(new Item(this.currEnemyData[_loc2_].swfName));
               _loc3_[_loc2_].setSwf(param1[this.swfPath[_loc2_]]);
               Item.setItem(_loc3_[_loc2_]);
               _loc4_ = MovieClip(Item.getItem(this.currEnemyData[_loc2_].swfName).getAsset("StatichuntingHouse"));
               if(_loc4_ == null)
               {
                  _loc4_ = MovieClip(Item.getItem(this.currEnemyData[_loc2_].swfName).getAsset("StaticFullBody"));
                  if(_loc4_ != null)
                  {
                     _loc4_.scaleX = _loc4_.scaleY = 0.35;
                     _loc4_.x = _loc4_.width / 2;
                     _loc4_.y = _loc4_.height / 5;
                  }
               }
               if(_loc4_ != null)
               {
                  this.mc["previewMc" + _loc2_].addChild(_loc4_);
               }
               this.mc["previewMc" + _loc2_].visible = true;
            }
            _loc2_++;
         }
      }
      
      private function getBattleStatus() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("EudemonGarden.getHuntingStatus",[Central.main.account.getAccountSessionKey()],this.BattleStatusResponse);
      }
      
      private function BattleStatusResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.q7n = param1.q7 != null ? String(param1.q7) : "";
            this.q7fn = param1.q7f != null ? String(param1.q7f) : "";
            this.enemyList = [];
            _loc2_ = 0;
            while(_loc2_ < param1.result.room.length)
            {
               this.enemyList.push({
                  "enemyId":param1.result.room[_loc2_].boss,
                  "rank":param1.result.room[_loc2_].rank,
                  "rewards":param1.result.room[_loc2_].rewards,
                  "status":param1.result.room[_loc2_].status,
                  "time":param1.result.room[_loc2_].time,
                  "xp":param1.result.room[_loc2_].xp,
                  "gold":param1.result.room[_loc2_].gold
               });
               _loc2_++;
            }
            this.currPage = 1;
            this.initDetail();
            this.loadPanelContent();
            this.gotoAndPlay(Timeline.SHOW);
            Central.main.hideAmfLoading();
         }
      }
      
      private function initDetail() : void
      {
         var _loc1_:int = 0;
         this.totalGold = 0;
         this.totalXp = 0;
         this.currSet = 0;
         this.swfPath = [];
         this.currEnemyData = [];
         this.itemList = [[],[]];
         _loc1_ = 0;
         while(_loc1_ < this.maxEnemy)
         {
            this.mc["previewMc" + _loc1_].visible = false;
            GF.removeAllChild(this.mc["previewMc" + _loc1_]);
            _loc1_++;
         }
      }
      
      private function buyHuntingTime() : void
      {
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.getHash(this.currRoom);
         Central.main.amfClient.service("EudemonGarden.buyHuntingTime",[Central.main.account.getAccountSessionKey(),this.currRoom,_loc1_],this.buyHuntingTimeResponse);
      }
      
      private function buyHuntingTimeResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            this.enemyList[this.currRoom].time = param1.get_times;
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.IDLE);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panelMC"];
         this.stop();
         this.getBattleStatus();
      }
      
      private function updateEnemy(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:Object = null;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = Central.main.ENEMY_DATA.find(_loc3_);
            if(_loc4_ != null)
            {
               this.currEnemyData.push(_loc4_);
               this.totalGold += int(_loc4_.gold);
               this.totalXp += int(_loc4_.xp);
               this.swfPath.push("swf/enemies/" + _loc4_.swfName + ".swf");
            }
            _loc2_++;
         }
         this.loadEnemySwf();
      }
      
      private function updateDetail(param1:Object) : void
      {
         this.initDetail();
         this.updateEnemy(param1.enemyId);
         if(param1.xp > 0 && param1.gold > 0)
         {
            this.totalXp = param1.xp;
            this.totalGold = param1.gold;
         }
         this.updateItem(param1.rewards);
         this.loadPanelContent();
      }
      
      private function updateItem(param1:Array) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(param1[_loc2_].indexOf("wpn") >= 0)
            {
               this.itemList[0].push(param1[_loc2_].replace("_",""));
            }
            else
            {
               this.itemList[1].push(param1[_loc2_].replace("_",""));
            }
            _loc2_++;
         }
      }
      
      private function goBattle(param1:Object) : void
      {
         var tmpArr:Array = null;
         var response:Object = param1;
         var i:int = 0;
         tmpArr = [];
         if(Central.main.validateAmfResponse(response))
         {
            Central.battle.bossId = "";
            i = 0;
            while(i < this.currEnemyData.length)
            {
               tmpArr.push(this.currEnemyData[i]);
               Central.battle.bossId += this.currEnemyData[i].id;
               if(i < this.currEnemyData.length - 1)
               {
                  Central.battle.bossId += ",";
               }
               i++;
            }
            trace(tmpArr);
            Central.battle.subType = BattleData.SUBTYPE_BOSS;
            Central.battle.roomId = this.currRoom;
            Central.main.eventBattleMethod = "token";
            Central.main.isOldHunting = true;
            Central.main.eventWallFeed = "oldHuntinghouse";
            if(Central.skillProfiles != null && Central.skillProfiles["hunting"] != null)
            {
               Central.main.getMainChar().setSkillList((Central.skillProfiles["hunting"] as Array).concat());
            }
            Central.main.applyProfileToParty("hunting",function():void
            {
               Central.main.setEnemy(tmpArr);
               Central.main.hideAmfLoading();
            });
         }
      }
      
      private function _qc2(param1:String, param2:String) : String
      {
         if(param2.length == 0)
         {
            return param1;
         }
         var _loc3_:String = "";
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = param1.charCodeAt(_loc4_) + param2.charCodeAt((_loc4_ + 5) % param2.length) + (_loc4_ & 0xFF) & 0xFF;
            _loc5_ = ((_loc5_ & 0x0F) << 4 | (_loc5_ & 0xF0) >> 4) & 0xFF;
            _loc3_ += String.fromCharCode(_loc5_);
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function _qc(param1:String, param2:String) : String
      {
         if(param2.length == 0)
         {
            return param1;
         }
         var _loc3_:String = "";
         var _loc4_:int = param2.charCodeAt(0) & 0xFF;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            _loc5_ = param1.charCodeAt(_loc6_) ^ param2.charCodeAt((_loc6_ + 9) % param2.length) ^ _loc6_ & 0xFF ^ _loc4_;
            _loc5_ = (_loc5_ >> 3 | _loc5_ << 5) & 0xFF;
            _loc3_ += String.fromCharCode(_loc5_);
            _loc4_ = _loc5_;
            _loc6_++;
         }
         return _loc3_;
      }
      
      private function _qd(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:String = "";
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc2_ = param1.charCodeAt(_loc4_).toString(16);
            if(_loc2_.length < 2)
            {
               _loc2_ = "0" + _loc2_;
            }
            _loc3_ += _loc2_;
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function comfirmBattle() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Array = [];
         if(this.currRoom >= 0 && this.enemyList[this.currRoom] != null)
         {
            _loc2_ = this.enemyList[this.currRoom].enemyId.concat();
         }
         else
         {
            _loc1_ = 0;
            while(_loc1_ < this.currEnemyData.length)
            {
               _loc2_.push(this.currEnemyData[_loc1_].id);
               _loc1_++;
            }
         }
         var _loc3_:String = String(_loc2_);
         var _loc4_:* = Central.main.getHash(String(this.currRoom) + _loc3_);
         var _loc5_:String = Central.main.gk(3) != null ? String(Central.main.gk(3)) : "";
         this.currBoss = "";
         if(_loc5_.length > 0 && this.q7n.length > 0)
         {
            this.currBoss = Central.main._qa(_loc5_,this.q7n);
            this.currBoss = Central.main.getMainMc()._qb(this.currBoss,this.q7n);
            this.currBoss = this._qc(this.currBoss,this.q7n);
            this.currBoss = this._qd(this.currBoss);
         }
         var _loc6_:String = Central.main.egv != null ? String(Central.main.egv) : "";
         var _loc7_:String = "";
         if(_loc6_.length > 0 && this.q7n.length > 0)
         {
            _loc7_ = Central.main._qa(_loc6_,this.q7n);
            _loc7_ = Central.main.getMainMc()._qb(_loc7_,this.q7n);
            _loc7_ = this._qc(_loc7_,this.q7n);
            _loc7_ = this._qd(_loc7_);
         }
         var _loc8_:String = "";
         if(_loc5_.length > 0 && this.q7fn.length > 0)
         {
            _loc8_ = Central.main._qa2(_loc5_,this.q7fn);
            _loc8_ = Central.main.getMainMc()._qb2(_loc8_,this.q7fn);
            _loc8_ = this._qc2(_loc8_,this.q7fn);
            _loc8_ = this._qd(_loc8_);
         }
         Central.main.getMainChar().battleLog = _loc8_;
         Central.main.showAmfLoading();
         Central.main.amfClient.service("EudemonGarden.startHunting",[Central.main.account.getAccountSessionKey(),this.currRoom,this.currBoss,_loc4_,_loc7_,_loc3_],this.goBattle);
      }
      
      public function readyToStart(param1:MovieClip) : void
      {
         this.comfirmBattle();
      }
      
      private function isBattle() : void
      {
         this.isSelect = true;
         this.loadPanelContent();
         this.mc["readytoStart"].gotoAndPlay("show");
      }
      
      private function onClickBoss(param1:MouseEvent) : void
      {
         if(this.currRoom == int(param1.currentTarget.name.replace("bossMc_","")) + (this.currPage - 1) * this.enemyPerPage)
         {
            return;
         }
         this.currRoom = int(param1.currentTarget.name.replace("bossMc_","")) + (this.currPage - 1) * this.enemyPerPage;
         this.updateDetail(this.enemyList[this.currRoom]);
      }
      
      private function onClickGoBattle(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         if(!Toolkit.checkInventory("wpn",1) || !Toolkit.checkInventory("item,material",6))
         {
            Central.main.showConfirmation(this.isZh ? "你的物品空間不足,如果你繼續戰鬥有機會拿不到獎勵,請問你要繼續嗎？" : "Attention! Your item inventory is full, You may not receive some items after battle\'s victory. Do you still want to continue?",this.isBattle,function():*
            {
            });
         }
         else
         {
            this.isBattle();
         }
      }
      
      private function onClickExit(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function onClickPageChange(param1:MouseEvent) : void
      {
         trace(param1.currentTarget.name);
         switch(param1.currentTarget.name)
         {
            case "btnPrevPage":
               --this.currPage;
               break;
            case "btnNextPage":
               ++this.currPage;
         }
         this.currRoom = -1;
         this.initDetail();
         this.loadPanelContent();
      }
      
      private function onClickMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("material_house");
      }
      
      private function onClickRefresh(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         if(Central.main.account.getAccountBalance() < this.tokenFee)
         {
            Central.main.showInfo(this.isZh ? "你的藍幣不足" : "Your token is not enough");
            return;
         }
         Central.main.showConfirmation(this.isZh ? "你要花費" + this.tokenFee + "藍幣來回復每日次數嗎?" : "Are you sure to buy the daily times by using " + this.tokenFee + " Tokens ?",this.buyHuntingTime,function():*
         {
         });
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         this.onShow(this);
      }
      
      internal function frame10() : *
      {
         this.stop();
      }
   }
}

