package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.system.Capabilities;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AppData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [SWF(width="960", height="780", backgroundColor="#000000", frameRate="24")]
   public class HuntingHouse2 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var langArr:Array = new Array();
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var HuntingList:Object = null;
      
      private var HuntingBoss:Array = [];
      
      private var HuntingBossHolder:Array = [];
      
      private var SpecialBoss:Array = [];
      
      private var TestMode:Boolean = false;
      
      private var BossMode:String = "";
      
      private var BossSwfArr:Array = [];
      
      private var selectedBossArr:Array = [];
      
      private var selectedBackgroundNum:String = "";
      
      private const BOSS_ZONE_NUM:uint = 5;
      
      private const BOSS_EVENT_NUM:uint = 4;
      
      private var rewardCount:uint = 0;
      
      private const rewardGoldFactor:uint = 40;
      
      private const rewardXpFactor:uint = 50;
      
      public var HuntingTicket:uint = 5;
      
      private var HuntingTicketPass:uint = 0;
      
      private const characterlevel:int = Central.main.getMainChar().getData(DBCharacterData.LEVEL);
      
      private var selectedItem:String = "";
      
      private var token_num:int = 0;
      
      private var token_pay:int = 0;
      
      private const ItemPrice:int = 5;
      
      private const limitedBuyNum:int = 10;
      
      private var timeleft:int;
      
      private var energyRefillCounting:EnergyRefillSystem = new EnergyRefillSystem();
      
      private var HuntingDaren:Boolean = false;
      
      private var GetHuntingPassport:Boolean = false;
      
      private var BOSS_DATA:Array = [];
      
      private const charactergender:int = Central.main.getMainChar().getData(DBCharacterData.GENDER);
      
      private var lockedBoss:Array;
      
      private var selectedItemButton:MovieClip;
      
      private var extraInfo:Object = {};
      
      private var BossStorage:HashMap = new HashMap();
      
      private var rewardArray:Array;
      
      private var show_item:Array = [];
      
      private var bosssid:String;
      
      private var slotid:String = "";
      
      private var z9n:String = "";
      
      public function HuntingHouse2()
      {
         addFrameScript(0,this.frame1,12,this.frame13,17,this.frame18,61,this.frame62,67,this.frame68);
         super();
         this.langArr = Central.main.langLib.get(1658);
      }
      
      public function show(param1:String = null) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:* = undefined;
         Out.debug(this,"show");
         if(this.TestMode)
         {
            this.HuntingList = {
               "zone0":["enemy89"],
               "zone1":["enemy89","enemy88"],
               "zone2":["enemy91"],
               "zone3":[],
               "zone4":[],
               "zone5":[]
            };
            for(_loc4_ in this.HuntingList)
            {
               if(_loc4_ != "zone0")
               {
                  if(this.HuntingList[_loc4_].length > 0)
                  {
                     this.HuntingBoss.push(this.HuntingList[_loc4_]);
                     this.HuntingBossHolder.push(String(_loc4_).replace("zone",""));
                  }
               }
               else
               {
                  this.SpecialBoss = this.HuntingList[_loc4_];
               }
            }
            _loc2_ = 0;
            while(_loc2_ < this.HuntingBossHolder.length)
            {
               _loc2_++;
            }
            _loc2_ = 0;
            while(_loc2_ < this.HuntingBoss.length)
            {
               _loc3_ = 0;
               while(_loc3_ < this.HuntingBoss[_loc2_].length)
               {
                  if(this.TestMode)
                  {
                     this.BossSwfArr.push(this.HuntingBoss[_loc2_][_loc3_]);
                  }
                  else
                  {
                     this.BossSwfArr.push(this.HuntingBoss[_loc2_][_loc3_]);
                  }
                  _loc3_++;
               }
               _loc2_++;
            }
            if(this.SpecialBoss.length > 0)
            {
               Out.debug(this,"SpecialBoss");
               _loc2_ = 0;
               while(_loc2_ < this.SpecialBoss.length)
               {
                  if(this.TestMode)
                  {
                     this.BossSwfArr.push(this.SpecialBoss[_loc2_]);
                  }
                  else
                  {
                     this.BossSwfArr.push(this.SpecialBoss[_loc2_]);
                  }
                  _loc2_++;
               }
            }
            else
            {
               Out.debug(this,"no SpecialBoss");
            }
            _loc2_ = 0;
            while(_loc2_ < this.BossSwfArr.length)
            {
               Out.debug(this,"BossSwfArr >> " + this.BossSwfArr[_loc2_]);
               _loc2_++;
            }
            if(this.loadBossSwf())
            {
               this.gotoAndPlay(Timeline.SHOW);
            }
         }
         else
         {
            Central.main.showAmfLoading();
            Central.main.amfClient.service("ItemDAO.getCharacterHuntingList",[Central.main.account.getAccountSessionKey()],this.getHuntingListResponse);
         }
      }
      
      private function getHuntingListResponse(param1:Object) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:int = 0;
         var _loc5_:* = undefined;
         Out.debug(this,"getHunt​ingListResponse");
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(param1))
         {
            this.HuntingList = param1.hunting_list;
            this.z9n = param1.z9 != null ? String(param1.z9) : "";
            Central.main.ivn = param1.z9f != null ? String(param1.z9f) : "";
            // GENJUTSU: the 3.3 Character has no battleLog (anti-bot data of a newer build)
            Central.main.huntingprice = param1.hunting_cost;
            this.HuntingTicket = Central.main.huntingprice;
            this.timeleft = param1.update_time;
            if(Central.main.Features.FEATURE_HUNTING_BOSS_EXTRA_MATERIAL)
            {
               this.HuntingDaren = param1.hunting_daren;
            }
            this.GetHuntingPassport = param1.get_hunting_passport;
            Out.debug("HuntingTicketPass R",String(param1.get_hunting_passport));
            Out.debug("HuntingTicketPass R2",String(this.GetHuntingPassport));
            if(param1.show_item)
            {
               this.show_item = param1.show_item.split(",");
            }
            else
            {
               this.show_item = [""];
            }
            for(_loc5_ in this.HuntingList)
            {
               if(_loc5_ != "zone0")
               {
                  if(this.HuntingList[_loc5_].length > 0)
                  {
                     this.HuntingBoss.push(this.HuntingList[_loc5_]);
                     this.HuntingBossHolder.push(String(_loc5_).replace("zone",""));
                  }
               }
               else if(this.HuntingList[_loc5_].length > 0)
               {
                  _loc2_ = 0;
                  while(_loc2_ < this.HuntingList[_loc5_].length)
                  {
                     this.SpecialBoss.push(this.HuntingList[_loc5_][_loc2_][0]);
                     _loc2_++;
                  }
               }
            }
            Out.debug(this,"HuntingBoss.length >> " + this.HuntingBoss.length);
            Out.debug(this,"HuntingBossHolder.length >> " + this.HuntingBossHolder.length);
            _loc2_ = 0;
            while(_loc2_ < this.HuntingBossHolder.length)
            {
               Out.debug(this,"HuntingBossHolder >> " + this.HuntingBossHolder[_loc2_]);
               _loc2_++;
            }
            _loc2_ = 0;
            while(_loc2_ < this.HuntingBoss.length)
            {
               _loc3_ = 0;
               while(_loc3_ < this.HuntingBoss[_loc2_].length)
               {
                  _loc4_ = int(this.BossSwfArr.indexOf(this.HuntingBoss[_loc2_][_loc3_]));
                  Out.debug(this,"k >> " + _loc4_);
                  if(this.TestMode)
                  {
                     if(this.BossSwfArr.indexOf(this.HuntingBoss[_loc2_][_loc3_]) < 0)
                     {
                        this.BossSwfArr.push(this.HuntingBoss[_loc2_][_loc3_]);
                     }
                     Out.debug(this,"1");
                  }
                  else if(this.BossSwfArr.indexOf(this.HuntingBoss[_loc2_][_loc3_]) < 0)
                  {
                     Out.debug(this,"2");
                     this.BossSwfArr.push(this.HuntingBoss[_loc2_][_loc3_]);
                  }
                  Out.debug(this,"HuntingBoss[i] >> " + this.HuntingBoss[_loc2_][_loc3_]);
                  _loc3_++;
               }
               _loc2_++;
            }
            if(this.SpecialBoss.length > 0)
            {
               Out.debug(this,"SpecialBoss");
               _loc2_ = 0;
               while(_loc2_ < this.SpecialBoss.length)
               {
                  _loc4_ = int(this.BossSwfArr.indexOf(this.SpecialBoss[_loc2_]));
                  Out.debug(this,"k >> " + _loc4_);
                  if(this.TestMode)
                  {
                     if(this.BossSwfArr.indexOf(this.SpecialBoss[_loc2_]) < 0)
                     {
                        this.BossSwfArr.push(this.SpecialBoss[_loc2_]);
                     }
                     Out.debug(this,"3");
                  }
                  else if(this.BossSwfArr.indexOf(this.SpecialBoss[_loc2_]) < 0)
                  {
                     Out.debug(this,"4");
                     this.BossSwfArr.push(this.SpecialBoss[_loc2_]);
                  }
                  Out.debug(this,"SpecialBoss[i] >> " + this.SpecialBoss[_loc2_]);
                  _loc2_++;
               }
            }
            else
            {
               Out.debug(this,"no SpecialBoss");
            }
            _loc2_ = 0;
            while(_loc2_ < this.BossSwfArr.length)
            {
               Out.debug(this,"BossSwfArr >> " + this.BossSwfArr[_loc2_]);
               _loc2_++;
            }
            if(this.loadBossSwf())
            {
               this.gotoAndPlay(Timeline.SHOW);
            }
         }
      }
      
      public function loadBossSwf() : Boolean
      {
         var returnValue:Boolean = false;
         var swfArr:Array = null;
         var BossSwf:String = null;
         var i:int = 0;
         Out.debug(this,"loadBossSwf");
         returnValue = false;
         swfArr = [];
         try
         {
            i = 0;
            while(i < this.BossSwfArr.length)
            {
               if(this.TestMode)
               {
                  if(!Item.hasItem(Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName))
                  {
                     swfArr.push("swf/enemies/" + Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName + ".swf");
                  }
               }
               else if(!Item.hasItem(Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName))
               {
                  swfArr.push("swf/enemies/" + Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName + ".swf");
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
         var swfObj:Object = param1;
         var item:Item = null;
         var i:int = 0;
         Out.debug(this,"loadDisplayBossFinish");
         try
         {
            i = 0;
            while(i < this.BossSwfArr.length)
            {
               if(this.TestMode)
               {
                  if(!Item.hasItem(Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName))
                  {
                     item = new Item(Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName);
                     item.setSwf(swfObj["swf/enemies/" + Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName + ".swf"]);
                     Item.setItem(item);
                  }
               }
               else if(!Item.hasItem(Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName))
               {
                  item = new Item(Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName);
                  item.setSwf(swfObj["swf/enemies/" + Central.main.ENEMY_DATA.find(this.BossSwfArr[i]).swfName + ".swf"]);
                  Item.setItem(item);
               }
               i++;
            }
         }
         catch(err:Error)
         {
            Out.error(this,"Can not setItem :: " + err.message);
         }
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hide");
         this.energyRefillCounting.stopTimer();
         Central.panel.getInstance().hide(this);
      }
      
      private function onShow(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         Out.debug(this,"onShow");
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         param1["titleTxt"].text = this.langArr[0];
         param1["subTitle"].text = this.langArr[6];
         param1["dialogueMC"]["dialogueTxt"].text = this.langArr[7];
         Central.main.initButton(param1["recruitFriendBtn"],this.showRecruitFriend,ButtonData.RECRUIT_FRIEND);
         Central.main.initButton(param1["getMoreBtn"],this.showPaymentGateway,ButtonData.GETMORE);
         Central.main.initButton(param1["goForgePanelBtn"],this.goForgePanel,this.langArr[5]);
         param1["HuntingDarenMC"]["dateTxt"].text = this.langArr[1];
         param1["HuntingDarenMC"]["speedMC"]["speedTxt"].text = this.langArr[2];
         if(Central.main.Features.FEATURE_HUNTING_BOSS_EXTRA_MATERIAL)
         {
            if(this.HuntingDaren)
            {
               param1["HuntingDarenMC"]["activeTxt"].text = this.langArr[4];
               param1["HuntingDarenMC"]["activeTxt"].visible = true;
               param1["HuntingDarenMC"]["activeBtn"].visible = false;
            }
            else
            {
               param1["HuntingDarenMC"]["activeTxt"].text = "";
               param1["HuntingDarenMC"]["activeTxt"].visible = false;
               param1["HuntingDarenMC"]["activeBtn"].visible = true;
               Central.main.initButton(param1["HuntingDarenMC"]["activeBtn"],this.goEventPanel,this.langArr[31]);
            }
         }
         else
         {
            param1["HuntingDarenMC"].visible = false;
         }
         this.updateGoldDisplay();
         this.updateRecruitList();
         this.updateBossList();
         if(this.GetHuntingPassport)
         {
            Central.main.GetHuntingPassport = this.GetHuntingPassport;
            Central.main.showGetHuntingPassport();
         }
      }
      
      private function updateRecruitList() : void
      {
         Out.debug(this,"updateRecruitList");
         var _loc1_:MovieClip = this["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this["panel"]["getMoreItemBtn"].visible = false;
            this["panel"].scaleX = 0.75;
            this["panel"].scaleY = 0.75;
            this["panel"].x += 80;
            this["panel"].y += 10;
         }
         var _loc2_:Array = Central.main.getPartyNpc();
         var _loc3_:Array = Central.main.partyMembers;
         _loc1_["lbl_recruited"].text = Central.main.langLib.titleTxt(TitleData.TEAM);
         if(Boolean(_loc2_) && Boolean(_loc3_))
         {
            _loc1_["recruitedTxt"].text = _loc2_.length + _loc3_.length + "/2";
         }
         else if(_loc2_)
         {
            _loc1_["recruitedTxt"].text = _loc2_.length + "/2";
         }
         else if(_loc3_)
         {
            _loc1_["recruitedTxt"].text = _loc3_.length + "/2";
         }
         else
         {
            _loc1_["recruitedTxt"].text = "0/2";
         }
      }
      
      private function clearBossList() : void
      {
         var _loc4_:DisplayObject = null;
         Out.debug(this,"clearBossList");
         var _loc1_:MovieClip = this["panel"]["WorldMapMc"];
         _loc1_.gotoAndStop(1);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.numChildren)
         {
            _loc4_ = _loc1_.getChildAt(_loc2_);
            if(_loc4_ is MovieClip)
            {
               MovieClip(_loc4_).stop();
            }
            _loc2_++;
         }
         var _loc3_:uint = 0;
         _loc3_ = 1;
         while(_loc3_ <= this.BOSS_ZONE_NUM)
         {
            GF.removeAllChild(_loc1_["EasyBoss" + _loc3_]["bossHolder1"]);
            _loc1_["EasyBoss" + _loc3_].visible = false;
            GF.removeAllChild(_loc1_["HardBoss" + _loc3_]["bossHolder1"]);
            GF.removeAllChild(_loc1_["HardBoss" + _loc3_]["bossHolder2"]);
            _loc1_["HardBoss" + _loc3_].visible = false;
            Central.main.disableButton(_loc1_["EasyBoss" + _loc3_],this.onSelectBoss,null);
            Central.main.disableButton(_loc1_["HardBoss" + _loc3_],this.onSelectBoss,null);
            _loc3_++;
         }
         _loc3_ = 1;
         while(_loc3_ <= this.BOSS_EVENT_NUM)
         {
            _loc1_["eventBossBg" + _loc3_].visible = false;
            GF.removeAllChild(_loc1_["eventBoss" + _loc3_]["bossHolder1"]);
            _loc1_["eventBoss" + _loc3_].visible = false;
            Central.main.disableButton(_loc1_["eventBoss" + _loc3_],this.onSelectBoss,null);
            _loc3_++;
         }
      }
      
      private function updateBossList() : void
      {
         var mc:MovieClip = null;
         var bossArr:Array = null;
         var i:* = undefined;
         var j:uint = 0;
         var item:Item = null;
         var lvLow:* = undefined;
         var lvHigh:int = 0;
         Out.debug(this,"updateBossList");
         mc = this["panel"]["WorldMapMc"];
         bossArr = [];
         this.clearBossList();
         lvHigh = this.characterlevel + 5;
         if(this.characterlevel - 5 < 5)
         {
            lvLow = 5;
         }
         else
         {
            lvLow = this.characterlevel - 5;
         }
         i = 0;
         while(i < this.HuntingBoss.length)
         {
            switch(this.HuntingBoss[i].length)
            {
               case 1:
                  bossArr = [];
                  mc["EasyBoss" + this.HuntingBossHolder[i]].visible = true;
                  try
                  {
                     j = 0;
                     while(j < this.HuntingBoss[i].length)
                     {
                        item = Item.getItem(Central.main.ENEMY_DATA.find(this.HuntingBoss[i][j]).swfName);
                        mc["EasyBoss" + this.HuntingBossHolder[i]]["bossHolder" + (j + 1)].addChild(this.gjBossArt(item,["icon","icon_for_huntingHouse"],130));
                        bossArr.push(Central.main.ENEMY_DATA.find(this.HuntingBoss[i][j]));
                        j++;
                     }
                  }
                  catch(err:Error)
                  {
                     Out.error(this,"Can not getItem :: " + err.message);
                  }
                  mc["EasyBoss" + this.HuntingBossHolder[i]]["lvMc"]["lvLow"]["txt"].text = lvLow;
                  mc["EasyBoss" + this.HuntingBossHolder[i]]["lvMc"]["lvHigh"]["txt"].text = lvHigh;
                  mc["EasyBoss" + this.HuntingBossHolder[i]].bossArr = bossArr;
                  mc["EasyBoss" + this.HuntingBossHolder[i]].mode = "easy";
                  mc["EasyBoss" + this.HuntingBossHolder[i]].bgNum = this.HuntingBossHolder[i];
                  Central.main.initButton(mc["EasyBoss" + this.HuntingBossHolder[i]],this.onSelectBoss,null);
                  break;
               case 2:
                  bossArr = [];
                  mc["HardBoss" + this.HuntingBossHolder[i]].visible = true;
                  try
                  {
                     j = 0;
                     while(j < this.HuntingBoss[i].length)
                     {
                        item = Item.getItem(Central.main.ENEMY_DATA.find(this.HuntingBoss[i][j]).swfName);
                        mc["HardBoss" + this.HuntingBossHolder[i]]["bossHolder" + (j + 1)].addChild(this.gjBossArt(item,["icon","icon_for_huntingHouse"],130));
                        bossArr.push(Central.main.ENEMY_DATA.find(this.HuntingBoss[i][j]));
                        j++;
                     }
                  }
                  catch(err:Error)
                  {
                     Out.error(this,"Can not getItem :: " + err.message);
                  }
                  mc["HardBoss" + this.HuntingBossHolder[i]]["lvMc"]["lvLow"]["txt"].text = lvLow;
                  mc["HardBoss" + this.HuntingBossHolder[i]]["lvMc"]["lvHigh"]["txt"].text = lvHigh;
                  mc["HardBoss" + this.HuntingBossHolder[i]].bossArr = bossArr;
                  mc["HardBoss" + this.HuntingBossHolder[i]].mode = "hard";
                  mc["HardBoss" + this.HuntingBossHolder[i]].bgNum = this.HuntingBossHolder[i];
                  Central.main.initButton(mc["HardBoss" + this.HuntingBossHolder[i]],this.onSelectBoss,null);
            }
            i++;
         }
         i = 0;
         while(i < this.SpecialBoss.length)
         {
            switch(this.SpecialBoss[i])
            {
               case "enemy200":
               case "enemy201":
               case "enemy202":
               case "enemy203":
               case "enemy210":
               case "enemy264":
                  bossArr = [];
                  mc["eventBoss2"].visible = true;
                  mc["eventBossBg2"].visible = true;
                  try
                  {
                     item = Item.getItem(Central.main.ENEMY_DATA.find(this.SpecialBoss[i]).swfName);
                     mc["eventBoss2"]["bossHolder1"].addChild(this.gjBossArt(item,["icon","icon_for_huntingHouse"],130));
                     bossArr.push(Central.main.ENEMY_DATA.find(this.SpecialBoss[i]));
                  }
                  catch(err:Error)
                  {
                     Out.error(this,"Can not getItem :: " + err.message);
                  }
                  mc["eventBoss2"]["lvMc"]["lvLow"]["txt"].text = lvLow;
                  mc["eventBoss2"]["lvMc"]["lvHigh"]["txt"].text = lvHigh;
                  mc["eventBoss2"].bossArr = bossArr;
                  mc["eventBoss2"].mode = "easy";
                  mc["eventBoss2"].bgNum = 7;
                  Central.main.initButton(mc["eventBoss2"],this.onSelectBoss,null);
            }
            i++;
         }
      }
      
      private function attackSpecialBoss(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         Out.debug(this,"attackSpecialBoss");
         var _loc3_:MovieClip = this["panel"];
         if(this.SpecialBoss.length == 1)
         {
            this.BossMode = "easy";
         }
         else if(this.SpecialBoss.length == 2)
         {
            this.BossMode = "hard";
         }
         this.selectedBossArr = [];
         _loc2_ = 0;
         while(_loc2_ < this.SpecialBoss.length)
         {
            this.selectedBossArr.push(Central.main.ENEMY_DATA.find(this.SpecialBoss[_loc2_]));
            _loc2_++;
         }
         this.selectedBackgroundNum = "0";
         _loc3_["bossDetailMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function onSelectBoss(param1:MouseEvent) : void
      {
         Out.debug(this,"onSelectBoss");
         var _loc2_:MovieClip = this["panel"];
         var _loc3_:MovieClip = MovieClip(param1.currentTarget);
         this.BossMode = _loc3_.mode;
         this.selectedBossArr = _loc3_.bossArr;
         this.selectedBackgroundNum = _loc3_.bgNum;
         _loc2_["bossDetailMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowBossDetail(param1:MovieClip) : void
      {
         Out.debug(this,"onShowBossDetail");
         param1 = param1["panel"];
         param1.gotoAndPlay(this.BossMode);
      }
      
      private function clearBossDetail() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:uint = 0;
         Out.debug(this,"clearBossDetail");
         var _loc3_:MovieClip = this["panel"]["bossDetailMc"]["panel"];
         if(this.BossMode == "easy")
         {
            _loc3_["detailMc0"]["nameTxt"].text = "";
            _loc3_["detailMc0"]["lvMc"]["lvLow"]["txt"].text = "";
            _loc3_["detailMc0"]["lvMc"]["lvHigh"]["txt"].text = "";
            _loc3_["detailMc0"]["decTxt"].text = "";
            _loc3_["detailMc0"]["rewardTxt"].text = "";
            _loc3_["detailMc0"]["rewardListTxt"].text = "";
            _loc3_["detailMc0"]["goldMc"]["txt"].text = "";
            _loc3_["detailMc0"]["xpMc"]["txt"].text = "";
            GF.removeAllChild(_loc3_["detailMc0"]["bossHolder"]);
            _loc1_ = 0;
            while(_loc1_ < 10)
            {
               GF.removeAllChild(_loc3_["detailMc0"]["item" + _loc1_]["holder"]);
               _loc3_["detailMc0"]["item" + _loc1_].visible = false;
               Central.main.hideDynamicTooltip(_loc3_["detailMc0"]["item" + _loc1_]);
               _loc1_++;
            }
         }
         else if(this.BossMode == "hard")
         {
            _loc2_ = 0;
            while(_loc2_ < 2)
            {
               _loc3_["detailMc" + _loc2_]["nameTxt"].text = "";
               _loc3_["detailMc" + _loc2_]["lvMc"]["lvLow"]["txt"].text = "";
               _loc3_["detailMc" + _loc2_]["lvMc"]["lvHigh"]["txt"].text = "";
               _loc3_["detailMc" + _loc2_]["decTxt"].text = "";
               _loc3_["detailMc" + _loc2_]["rewardTxt"].text = "";
               _loc3_["detailMc" + _loc2_]["rewardListTxt"].text = "";
               _loc3_["detailMc" + _loc2_]["goldMc"]["txt"].text = "";
               _loc3_["detailMc" + _loc2_]["xpMc"]["txt"].text = "";
               GF.removeAllChild(_loc3_["detailMc" + _loc2_]["bossHolder"]);
               _loc1_ = 0;
               while(_loc1_ < 10)
               {
                  GF.removeAllChild(_loc3_["detailMc" + _loc2_]["item" + _loc1_]["holder"]);
                  _loc3_["detailMc" + _loc2_]["item" + _loc1_].visible = false;
                  Central.main.hideDynamicTooltip(_loc3_["detailMc" + _loc2_]["item" + _loc1_]);
                  _loc1_++;
               }
               _loc2_++;
            }
         }
         Out.debug(this,"clearBossDetail");
      }
      
      private function hideBossDetail(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hideBossDetail");
         var _loc2_:MovieClip = this["panel"]["bossDetailMc"];
         _loc2_.gotoAndPlay(Timeline.EXIT);
      }
      
      public function callBack(param1:MovieClip) : void
      {
         Out.debug(this,"callBack");
         this.gotoAndPlay("tobattle");
      }
      
      public function ShowBossDetail(param1:MovieClip) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:Item = null;
         var _loc5_:MovieClip = null;
         var _loc6_:* = undefined;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         Out.debug(this,"ShowBossDetail");
         var _loc10_:uint = 0;
         var _loc11_:Array = [];
         this.HuntingTicket = Central.main.huntingprice;
         if(this.HuntingTicket == 5)
         {
            param1["returntxt"].visible = false;
            param1["cc"].visible = false;
            param1["numtxt"].visible = false;
         }
         else
         {
            param1["returntxt"].visible = true;
            param1["cc"].visible = true;
            param1["numtxt"].visible = true;
         }
         _loc7_ = this.characterlevel + 5;
         if(this.timeleft >= 0)
         {
            this.updateEnergySystem();
         }
         if(this.characterlevel - 5 < 5)
         {
            _loc6_ = 5;
         }
         else
         {
            _loc6_ = this.characterlevel - 5;
         }
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideBossDetail);
         this.clearBossDetail();
         Out.debug(this,"selectedBossArr.length >> " + this.selectedBossArr.length);
         _loc2_ = 0;
         while(_loc2_ < this.selectedBossArr.length)
         {
            Out.debug(this,"selectedBossArr >> " + GF.printObject(this.selectedBossArr[_loc2_]));
            param1["detailMc" + _loc2_]["bgMc"].gotoAndStop(this.selectedBackgroundNum);
            param1["detailMc" + _loc2_]["nameTxt"].text = this.selectedBossArr[_loc2_].name;
            param1["detailMc" + _loc2_]["lvMc"]["lvLow"]["txt"].text = _loc6_;
            param1["detailMc" + _loc2_]["lvMc"]["lvHigh"]["txt"].text = _loc7_;
            param1["detailMc" + _loc2_]["decTxt"].text = this.selectedBossArr[_loc2_].description;
            param1["detailMc" + _loc2_]["rewardTxt"].text = this.langArr[8];
            param1["detailMc" + _loc2_]["rewardListTxt"].text = this.langArr[9];
            param1["detailMc" + _loc2_]["goldMc"]["txt"].text = this.selectedBossArr[_loc2_].gold + this.rewardGoldFactor * this.characterlevel;
            param1["detailMc" + _loc2_]["xpMc"]["txt"].text = this.selectedBossArr[_loc2_].xp + this.rewardXpFactor * this.characterlevel;
            _loc4_ = Item.getItem(this.selectedBossArr[_loc2_].swfName);
            param1["detailMc" + _loc2_]["bossHolder"].addChild(this.gjBossArt(_loc4_,["StatichuntingHouse","Static_for_huntingHouse"],170));
            _loc11_ = [];
            _loc11_ = String(this.selectedBossArr[_loc2_].material).split(",");
            Out.debug(this,"materialArr.length >> " + _loc11_.length);
            _loc3_ = 0;
            while(_loc3_ < _loc11_.length)
            {
               if(_loc11_[_loc3_] != "")
               {
                  trace(_loc11_);
                  param1["detailMc" + _loc2_]["item" + _loc3_].visible = true;
                  _loc5_ = new MovieClip();
                  _loc5_ = Central.main.getLib("LoadingMc");
                  Item.getMaterialIcon("item" + _loc11_[_loc3_],_loc5_);
                  param1["detailMc" + _loc2_]["item" + _loc3_]["holder"].addChild(_loc5_);
                  Central.main.showDynamicTooltip(param1["detailMc" + _loc2_]["item" + _loc3_],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,"item" + _loc11_[_loc3_]) + "</font>"));
               }
               _loc3_++;
            }
            _loc2_++;
         }
         if(this.selectedBackgroundNum == "6")
         {
            param1["huntingPassMc"].visible = false;
         }
         else
         {
            param1["huntingPassMc"].visible = true;
            param1["huntingPassMc"]["requireTxt"].text = this.langArr[10];
            param1["huntingPassMc"]["HuntingTicketTxt"].text = this.HuntingTicket;
            param1["returntxt"].text = AppData.lang == AppData.ZH ? "回到" : "return to ";
         }
         if(this.HuntingDaren)
         {
            this.rewardCount = _loc10_ * 4;
         }
         else
         {
            this.rewardCount = _loc10_ * 3;
         }
         Central.main.initButton(param1["attackBtn"],this.attackBoss,this.langArr[35]);
      }
      
      private function attackBoss(param1:MouseEvent) : void
      {
         var _loc5_:String = null;
         var _loc2_:uint = 0;
         Out.debug(this,"attackBoss");
         var _loc3_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL);
         var _loc4_:Array = ["enemy195","enemy196","enemy197","enemy198","enemy200","enemy201","enemy202","enemy203","enemy210"];
         this.HuntingTicket = Central.main.huntingprice;
         this.slotid = Central.main._zra(Central.main.gk(4),this.z9n);
         _loc2_ = 0;
         while(_loc2_ < this.selectedBossArr.length)
         {
            if(_loc4_.indexOf(this.selectedBossArr[_loc2_].id) < 0)
            {
               Out.debug("HuntingTicketPass",String(this.HuntingTicketPass));
               Out.debug("HuntingTicketPass",String(this.GetHuntingPassport));
               if(this.HuntingTicketPass < this.HuntingTicket)
               {
                  if(this.GetHuntingPassport)
                  {
                     Central.main.showGetHuntingPassport();
                  }
                  else
                  {
                     this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
                  }
                  return;
               }
            }
            _loc2_++;
         }
         this.extraInfo["w_req"] = 0;
         this.extraInfo["s_req"] = 0;
         this.extraInfo["b_req"] = 0;
         this.extraInfo["p_req"] = 0;
         this.extraInfo["a_req"] = 0;
         this.extraInfo["m_req"] = this.selectedBossArr.length * 7;
         this.extraInfo["i_req"] = 0;
         this.extraInfo["e_req"] = this.selectedBossArr.length;
         if(this.selectedBossArr.length == 1)
         {
            this.bosssid = this.selectedBossArr[0].id;
         }
         else
         {
            this.bosssid = this.selectedBossArr[0].id + "," + this.selectedBossArr[1].id;
         }
         if(Account.getAccountType() == Account.PREMIUM)
         {
            if(!Central.main.toolkit.checkInventory("material",this.selectedBossArr.length * 7) || !Central.main.toolkit.checkInventory("essence",this.selectedBossArr.length))
            {
               Central.main.showInvFullConfirmation(new Function(),this.extraInfo);
               return;
            }
            Central.main.showAmfLoading();
            Central.main.battleFlowLog.battles = [];
            Central.main.battleround = -1;
            _loc5_ = Central.main._zra(Central.main.ivg,this.z9n);
            Central.main.amfClient.service("ItemDAO.startHunting",[Account.getAccountSessionKey(),this.bosssid,this.slotid,_loc5_],this.readytostart);
         }
         else
         {
            if(!Central.main.toolkit.checkInventory("material",this.selectedBossArr.length * 7) || !Central.main.toolkit.checkInventory("essence",this.selectedBossArr.length))
            {
               Central.main.showInvFullConfirmation(new Function(),this.extraInfo);
               return;
            }
            Central.main.showAmfLoading();
            Central.main.battleFlowLog.battles = [];
            Central.main.battleround = -1;
            _loc5_ = Central.main._zra(Central.main.ivg,this.z9n);
            Central.main.amfClient.service("ItemDAO.startHunting",[Account.getAccountSessionKey(),this.bosssid,this.slotid,_loc5_],this.readytostart);
         }
      }
      
      private function okconfirmAttack() : void
      {
         Central.main.showAmfLoading();
         Central.main.battleFlowLog.battles = [];
         Central.main.battleround = -1;
         Central.main.amfClient.service("ItemDAO.startHunting",[Account.getAccountSessionKey(),this.bosssid],this.readytostart);
      }
      
      private function readytostart(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.startBattleId = param1.startBattleId;
            Central.main.hideAmfLoading();
         }
         this.confirmAttack();
      }
      
      private function confirmAttack() : void
      {
         var _loc1_:* = undefined;
         Out.debug(this,"confirmAttack");
         var _loc2_:MovieClip = this["panel"]["bossDetailMc"];
         _loc1_ = 0;
         while(_loc1_ < this.HuntingTicket)
         {
            Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item509");
            _loc1_++;
         }
         _loc2_.gotoAndPlay("gobattle");
      }
      
      public function goBattle() : void
      {
         Out.debug(this,"goBattle");
         if(Central.skillProfiles != null && Central.skillProfiles["hunting"] != null)
         {
            Central.main.getMainChar().setSkillList((Central.skillProfiles["hunting"] as Array).concat());
         }
         Central.main.applyProfileToParty("hunting",this.goBattleContinue);
      }
      
      private function goBattleContinue() : void
      {
         var bossId:String = null;
         var enemyArr:Array = null;
         var i:uint = 0;
         var bg:MovieClip = null;
         Central.mission.clearMission();
         bossId = "";
         enemyArr = ["enemy195","enemy196","enemy197","enemy198"];
         i = 0;
         while(i < this.selectedBossArr.length)
         {
            if(bossId != "")
            {
               bossId += "," + String(this.selectedBossArr[i].id);
            }
            else
            {
               bossId += String(this.selectedBossArr[i].id);
            }
            if(enemyArr.indexOf(this.selectedBossArr[i].id) >= 0)
            {
               try
               {
                  Central.main.tracking.generalTrack("Easter_2012",String(this.selectedBossArr[i].id),"Special Boss");
               }
               catch(err:Error)
               {
                  Out.error(this,"TRACK_EASTER_2012 >> " + err.message);
               }
            }
            i++;
         }
         Out.debug(this,"bossId >> " + bossId);
         try
         {
            if(Central.main.getMainChar().getLevel() >= 1 || Central.main.getMainChar().getLevel() <= 80)
            {
               if(Account.getAccountType() == Account.FREE)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,String("Free" + Central.main.getMainChar().getLevel()),"Level");
               }
               else
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,String("Premium" + Central.main.getMainChar().getLevel()),"Level");
               }
            }
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_HUNTING_HOUSE_2012,bossId,"Boss");
         }
         catch(err:Error)
         {
            Out.error(this,"TRACK_HUNT_BOSS >> " + err.message);
         }
         Central.battle.bossId = bossId;
         Central.battle.subType = BattleData.SUBTYPE_BOSS;
         Central.main.setEnemy(this.selectedBossArr);
         switch(this.selectedBackgroundNum)
         {
            case "1":
               bg = new background0();
               break;
            case "2":
               bg = new background1();
               break;
            case "3":
               bg = new background2();
               break;
            case "4":
               bg = new background3();
               break;
            case "5":
               bg = new background4();
               break;
            case "6":
               bg = new background5();
               break;
            case "7":
               bg = new background6();
         }
         Out.debug(this,"background");
         Central.battle.setBattleBg(MovieClip(bg));
      }
      
      private function showRecruitFriend(param1:MouseEvent) : void
      {
         if(Central.main.Features.PANEL_RECRUIT_FRIEND_2)
         {
            Central.panel.getInstance().show("recruit_friends_2");
         }
      }
      
      public function updateGoldDisplay() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:uint = 0;
         var _loc3_:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         this["panel"]["tokenTxt"].text = String(Account.getAccountBalance());
         Out.debug(this,"onShow :: length >> " + _loc3_.length);
         _loc2_ = 0;
         _loc1_ = 0;
         while(_loc1_ < _loc3_.length)
         {
            if(_loc3_[_loc1_] == "item509")
            {
               _loc2_++;
            }
            _loc1_++;
         }
         this["panel"]["HuntingTicketTxt"].text = _loc2_;
         this.HuntingTicketPass = _loc2_;
         this.GetHuntingPassport = Central.main.GetHuntingPassport;
         if(this.GetHuntingPassport)
         {
            this["panel"]["getMoreItemBtn"].visible = false;
            Central.main.disableButton(this["panel"]["getMoreItemBtn"],this.gotoBuyItem,this.langArr[39]);
            this["panel"]["getDailyItemBtn"].visible = true;
            Central.main.initButton(this["panel"]["getDailyItemBtn"],this.gotoGetDailyItem,this.langArr[39]);
         }
         else
         {
            this["panel"]["getMoreItemBtn"].visible = true;
            Central.main.initButton(this["panel"]["getMoreItemBtn"],this.gotoBuyItem,this.langArr[39]);
            this["panel"]["getDailyItemBtn"].visible = false;
            Central.main.disableButton(this["panel"]["getDailyItemBtn"],this.gotoGetDailyItem,this.langArr[39]);
         }
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function gotoGetDailyItem(param1:MouseEvent) : void
      {
         Central.main.showGetHuntingPassport();
      }
      
      private function gotoBuyItem(param1:MouseEvent) : void
      {
         Out.debug(this,"gotoBuyItem");
         this["panel"]["popupBuyItemMc"].gotoAndPlay("show");
      }
      
      public function hideBuyItem(param1:MouseEvent = null) : void
      {
         Out.debug(this,"hideBuyItem");
         this["panel"]["popupBuyItemMc"].gotoAndPlay("exit");
      }
      
      public function onShowBuyItem(param1:MovieClip) : void
      {
         Out.debug(this,"onShowBuyItem");
         param1 = param1["panel"];
         param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hideBuyItem);
         param1["titleTxt"].text = this.langArr[15];
         param1["itemNameTxt"].text = this.langArr[33];
         param1["qualityTxt"].text = this.langArr[16];
         param1["costTxt"].text = this.langArr[17];
         Central.main.showDynamicTooltip(param1["itemMC"],String("<font size=\'16\'>" + TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item509") + "</font>"));
         this.token_num = 1;
         param1["numTxt"].text = this.token_num;
         this.token_pay = this.ItemPrice * this.token_num;
         param1["TokenCost"]["txt_token"].text = this.token_pay;
         param1["btnPrev"].addEventListener(MouseEvent.CLICK,this.decBadge);
         param1["btnNext"].addEventListener(MouseEvent.CLICK,this.incBadge);
         Central.main.initButton(param1["buyBtn"],this.gotoConfirmBuyItem,ButtonData.BUY);
      }
      
      private function decBadge(param1:MouseEvent = null) : void
      {
         Out.debug(this,"decBadge");
         if(this.token_num > 1)
         {
            --this.token_num;
         }
         this.updateBuyItemDetail();
      }
      
      private function incBadge(param1:MouseEvent = null) : void
      {
         Out.debug(this,"incBadge");
         if(this.token_num < this.limitedBuyNum)
         {
            ++this.token_num;
         }
         this.updateBuyItemDetail();
      }
      
      private function updateBuyItemDetail() : void
      {
         Out.debug(this,"updateBuyItemDetail");
         var _loc1_:MovieClip = this["panel"]["popupBuyItemMc"]["panel"];
         _loc1_["numTxt"].text = this.token_num;
         this.token_pay = this.ItemPrice * this.token_num;
         _loc1_["TokenCost"]["txt_token"].text = this.token_pay;
      }
      
      private function gotoConfirmBuyItem(param1:MouseEvent = null) : void
      {
         Out.debug(this,"gotoConfirmBuyItem");
         var _loc2_:String = new String();
         if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + this.token_num > Data.INV_SPACE_ESSENCE)
         {
            Central.main.showInfo(this.langArr[13]);
            return;
         }
         _loc2_ = String(this.langArr[28]).replace("[token]",String(this.token_pay));
         if(Account.getAccountBalance() < this.token_pay)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         if(this.token_pay != 0)
         {
            Central.main.showPayTokenConfirm(_loc2_,this.token_pay,this.confirmBuyItem);
         }
      }
      
      private function confirmBuyItem() : void
      {
         Out.debug(this,"confirmBuyItem");
         Central.main.showAmfLoading();
         this.selectedItem = "item509";
         Central.main.amfClient.service("CharacterDAO.buyItem",[Account.getAccountSessionKey(),String(this.selectedItem),this.token_num],this.buyItemResponse);
      }
      
      private function buyItemResponse(param1:Object) : void
      {
         var response:Object = param1;
         var i:int = 0;
         Out.debug(this,"buyItemResponse");
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            i = 0;
            while(i < this.token_num)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(this.selectedItem));
               i++;
            }
            Account.balance = Account.getAccountBalance() - this.token_pay;
            try
            {
               Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.characterlevel,this.selectedItem,"",this.token_pay);
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_SELL >> " + err.message);
            }
            this.hideBuyItem();
            this.updateGoldDisplay();
         }
      }
      
      private function goForgePanel(param1:MouseEvent) : void
      {
         Out.debug(this,"goForgePanel");
         this.hide();
         Central.panel.getInstance().show("material_house");
      }
      
      private function goEventPanel(param1:MouseEvent) : void
      {
         Out.debug(this,"goEventPanel");
         this.hide();
         Central.main.loadPopupPanel("popup_easter2012","ninjasaga.linkage.easter2012Event");
      }
      
      private function updateEnergySystem() : void
      {
         var _loc1_:MovieClip = this["panel"]["bossDetailMc"]["panel"];
         if(this.timeleft > 0)
         {
            this.energyRefillCounting.startTimer(_loc1_,this.timeleft,"[time]");
         }
         else
         {
            this.energyRefillCounting.stopTimer();
         }
      }
      
      private function updateCounting() : void
      {
         --this.timeleft;
         if(this.timeleft <= 0)
         {
            this.HuntingTicket = 5;
            this["panel"]["bossDetailMc"]["panel"]["returntxt"].visible = false;
            this["panel"]["bossDetailMc"]["panel"]["cc"].visible = false;
            this["panel"]["bossDetailMc"]["panel"]["numtxt"].visible = false;
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame13() : *
      {
         this.onShow(this);
      }
      
      internal function frame18() : *
      {
         this.stop();
      }
      
      internal function frame62() : *
      {
         this.goBattle();
         this.stop();
      }
      
      internal function frame68() : *
      {
         this.gotoAndStop("idle");
      }

      // GENJUTSU: a boss picture by the first of these names the boss file has; bosses made for
      // other panels (Kyunoki, Tootetsu, Kyotaro...) have none of them and show their full body,
      // fitted into param3 pixels.
      private function gjBossArt(param1:*, param2:Array, param3:Number) : MovieClip
      {
         var _loc4_:MovieClip = null;
         var _loc5_:String = null;
         var _loc6_:Rectangle = null;
         var _loc7_:Number = NaN;
         for each(_loc5_ in param2)
         {
            try
            {
               _loc4_ = param1.getAsset(_loc5_) as MovieClip;
            }
            catch(e:Error)
            {
               _loc4_ = null;
            }
            if(_loc4_ != null)
            {
               return _loc4_;
            }
         }
         try
         {
            _loc4_ = param1.getAsset("StaticFullBody") as MovieClip;
         }
         catch(e:Error)
         {
            _loc4_ = null;
         }
         if(_loc4_ == null)
         {
            return new MovieClip();
         }
         _loc6_ = _loc4_.getBounds(_loc4_);
         if(_loc6_.width > 0 && _loc6_.height > 0)
         {
            _loc7_ = Math.min(1,param3 / Math.max(_loc6_.width,_loc6_.height));
            _loc4_.scaleX = _loc7_;
            _loc4_.scaleY = _loc7_;
         }
         return _loc4_;
      }
   }
}

import com.utils.Out;
import flash.display.MovieClip;
import flash.events.TimerEvent;
import flash.utils.Timer;
import ninjasaga.Central;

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
   
   public function startTimer(param1:MovieClip, param2:int, param3:String) : *
   {
      var _loc4_:int = 0;
      var _loc5_:int = 0;
      var _loc6_:int = 0;
      var _loc7_:String = null;
      this.slotHolder = param1;
      this.remainingTime = param2;
      this.desText = param3;
      if(this.remainingTime == 0)
      {
         this.cbFnComplete();
         return;
      }
      if(this.energyTimer == null)
      {
         this.slotHolder["timeTxt"].visible = true;
         _loc4_ = int(this.remainingTime);
         if(_loc4_ < 0)
         {
            _loc4_ = 0;
         }
         _loc5_ = Math.floor(_loc4_ / 60);
         _loc6_ = Math.floor(_loc4_ / 3600);
         _loc4_ %= 60;
         _loc5_ %= 60;
         _loc7_ = String(this.checkDigits(_loc6_) + ":" + this.checkDigits(_loc5_) + ":" + this.checkDigits(_loc4_));
         this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc7_);
         this.energyTimer = new Timer(1000,this.remainingTime);
         this.energyTimer.addEventListener(TimerEvent.TIMER,this.onUpdateProgress);
         this.energyTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
         this.energyTimer.start();
      }
   }
   
   private function onUpdateProgress(param1:TimerEvent) : void
   {
      var _loc2_:int = 1;
      if(this.remainingTime > 0)
      {
         _loc2_++;
         --this.remainingTime;
         Out.debug(this,"hihi" + _loc2_);
      }
      if(this.slotHolder["timeTxt"])
      {
         this.slotHolder["timeTxt"].text = this.desText.replace("[time]",this.timeToText(this.remainingTime));
      }
      if(this.remainingTime <= 0)
      {
         this.slotHolder["huntingPassMc"]["HuntingTicketTxt"].text = "5";
         this.slotHolder["timeTxt"].visible = false;
         this.slotHolder["returntxt"].visible = false;
         this.slotHolder["cc"].visible = false;
         this.slotHolder["numtxt"].visible = false;
         Central.main.huntingprice = 5;
      }
   }
   
   private function onTimerComplete(param1:TimerEvent) : void
   {
      if(this.cbFnComplete != null)
      {
         this.stopTimer();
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
   
   public function timeToText(param1:int) : String
   {
      if(param1 < 0)
      {
         param1 = 0;
      }
      var _loc2_:int = Math.floor(param1 / 60);
      var _loc3_:int = Math.floor(param1 / 3600);
      param1 %= 60;
      _loc2_ %= 60;
      return String(this.checkDigits(_loc3_) + ":" + this.checkDigits(_loc2_) + ":" + this.checkDigits(param1));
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
