package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import flash.text.TextField;
   import flash.utils.getTimer;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="800", backgroundColor="#ffffff", frameRate="24")]
   public class Gauntleluptade extends PanelBase
   {
      
      public var panelMC:MovieClip;
      
      private var langArrIndex:int = 1888;
      
      private var GAUNTLET_UPGRADE_COST:Object = {
         "item1144":{
            "id":"item1144",
            "req":220,
            "gold":100000
         },
         "item1145":{
            "id":"item1145",
            "req":220,
            "gold":200000
         },
         "item1146":{
            "id":"item1146",
            "req":220,
            "gold":300000
         },
         "item1147":{
            "id":"item1147",
            "req":220,
            "gold":400000
         },
         "item1148":{
            "id":"item1148",
            "req":220,
            "gold":500000
         },
         "item1150":{
            "id":"item1150",
            "req":220,
            "gold":700000
         }
      };
      
      private const PRICE_WPN_1596:Object = {
         "token_free":1299,
         "token_emb":1039
      };
      
      private const PRICE_SKILL_902:Object = {
         "token_free":2399,
         "token_emb":1899
      };
      
      private const SLOT_SKILLS:Object = {
         1:{
            "skill":"skill903",
            "item":"item1144",
            "req":150,
            "token_free":1799,
            "token_emb":1399
         },
         2:{
            "skill":"skill904",
            "item":"item1145",
            "req":150,
            "token_free":1999,
            "token_emb":1599
         },
         3:{
            "skill":"skill905",
            "item":"item1146",
            "req":150,
            "token_free":1599,
            "token_emb":1279
         },
         4:{
            "skill":"skill906",
            "item":"item1147",
            "req":150,
            "token_free":1499,
            "token_emb":1199
         },
         5:{
            "skill":"skill907",
            "item":"item1148",
            "req":150,
            "token_free":1599,
            "token_emb":1279
         },
         6:{
            "skill":"skill926",
            "item":"item1150",
            "req":150,
            "token_free":1599,
            "token_emb":1279
         }
      };
      
      private const PRICE_UNLOCK:Object = {
         "token_free":799,
         "token_emb":639,
         "gold":6000000,
         "stone_req":70
      };
      
      private var isEmblem:Boolean = Central.main.account.getAccountType() != Central.main.account.FREE;
      
      internal var btnNum:int;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var SLOT_BTN_HUE_SHIFT:Number = 100;
      
      private var langArr:Array;
      
      public function Gauntleluptade()
      {
         super();
         this.langArr = Central.main.langLib.get(this.langArrIndex);
      }
      
      override protected function setPanelContent() : void
      {
         var _loc1_:int = int(Central.main.stateInventory.getStateOnCount(Central.main.getMainChar().getCharacterId(),"wpn","wpn1596"));
         var _loc2_:Object = Central.main.stateInventory.getStateDictionary(Central.main.getMainChar().getCharacterId(),"wpn","wpn1596");
         this.panelContent.arrA = [["titleTxt"],AppData.lang == AppData.ZH ? "六元素手套" : "Six-Element Gauntlet",["uplvtxt0"],"",["uplvtxt1"],"",["uplvtxt2"],"",["uplvtxt3"],"",["uplvtxt4"],"",["uplvtxt5"],"",["req0"],(Central.main.toolkit.getItemCount("item1144") >= this.GAUNTLET_UPGRADE_COST["item1144"].req ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + Central.main.toolkit.getItemCount("item1144") + "</font>/" + this.GAUNTLET_UPGRADE_COST["item1144"].req,["req1"],(Central.main.toolkit.getItemCount("item1145") >= this.GAUNTLET_UPGRADE_COST["item1145"].req ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + Central.main.toolkit.getItemCount("item1145") + "</font>/" + this.GAUNTLET_UPGRADE_COST["item1145"].req,["req2"],(Central.main.toolkit.getItemCount("item1146") >= this.GAUNTLET_UPGRADE_COST["item1146"].req ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + Central.main.toolkit.getItemCount("item1146") + "</font>/" + this.GAUNTLET_UPGRADE_COST["item1146"].req,["req3"]
         ,(Central.main.toolkit.getItemCount("item1147") >= this.GAUNTLET_UPGRADE_COST["item1147"].req ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + Central.main.toolkit.getItemCount("item1147") + "</font>/" + this.GAUNTLET_UPGRADE_COST["item1147"].req,["req4"],(Central.main.toolkit.getItemCount("item1148") >= this.GAUNTLET_UPGRADE_COST["item1148"].req ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + Central.main.toolkit.getItemCount("item1148") + "</font>/" + this.GAUNTLET_UPGRADE_COST["item1148"].req,["req5"],(Central.main.toolkit.getItemCount("item1150") >= this.GAUNTLET_UPGRADE_COST["item1150"].req ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + Central.main.toolkit.getItemCount("item1150") + "</font>/" + this.GAUNTLET_UPGRADE_COST["item1150"].req,["sreq0"],this.slotSkillReqText(1),["sreq1"],this.slotSkillReqText(2),["sreq2"],this.slotSkillReqText(3),["sreq3"],this.slotSkillReqText(4),["sreq4"],this.slotSkillReqText(5),["sreq5"],this.slotSkillReqText(6)
         ,["unlock_cost_token"],"<font color=\'#FFFFFF\'>" + String(this.unlockCost()) + "</font>",["unlock_cost_gold"],"<font color=\'#FFFFFF\'>" + String(this.PRICE_UNLOCK.gold) + "</font>",["ustone0"],this.unlockStoneText(1),["ustone1"],this.unlockStoneText(2),["ustone2"],this.unlockStoneText(3),["ustone3"],this.unlockStoneText(4),["ustone4"],this.unlockStoneText(5),["ustone5"],this.unlockStoneText(6),["need0"],AppData.lang == AppData.ZH ? "+ 100000 金幣" : "+ 100000 gold",["need1"],AppData.lang == AppData.ZH ? "+ 200000 金幣" : "+ 200000 gold",["need2"],AppData.lang == AppData.ZH ? "+ 300000 金幣" : "+ 300000 gold",["need3"],AppData.lang == AppData.ZH ? "+ 400000 金幣" : "+ 400000 gold",["need4"],AppData.lang == AppData.ZH ? "+ 500000 金幣" : "+ 500000 gold",["need5"],AppData.lang == AppData.ZH ? "+ 700000 金幣" : "+ 700000 gold",["buyreq1"],Central.main.SKILL_DATA["skill902"] ? Central.main.SKILL_DATA["skill902"].name : "",["buyreq2"],Central.main.toolkit.getDisplayData("wpn1596").itemData.name,["buyreq3"]
         ,this.isZh ? "升級手套" : "Upgrade Gauntlet",["goldTxt"],Central.main.getMainChar().getGold(),["stone0"],"x" + Central.main.toolkit.getItemCount("item1144"),["stone1"],"x" + Central.main.toolkit.getItemCount("item1145"),["stone2"],"x" + Central.main.toolkit.getItemCount("item1146"),["stone3"],"x" + Central.main.toolkit.getItemCount("item1147"),["stone4"],"x" + Central.main.toolkit.getItemCount("item1148"),["stone5"],"x" + Central.main.toolkit.getItemCount("item1150"),["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")",["txtLinkGodSnap"],AppData.lang == AppData.ZH ? "解鎖力量" : "Unlock the Power",["txtGauntletLevel"],Central.main.toolkit.hasItem("wpn1596") ? (AppData.lang == AppData.ZH ? "等級 " + (_loc1_ > -1 ? _loc1_ : "") : "Level " + (_loc1_ > -1 ? _loc1_ : "")) : (AppData.lang == AppData.ZH ? "未擁有" : "Not Owned"),["BoxGauntletLevel"],Central.main.toolkit.hasItem("wpn1596") ? (AppData.lang == AppData.ZH ? "等級 " + (_loc1_ > -1 ? _loc1_ : "") : "Level " + (_loc1_ > -1 ? _loc1_ : "")) : (AppData
         .lang == AppData.ZH ? "未擁有" : "Not Owned"),["skill0","price_skill_902_free"],this.PRICE_SKILL_902.token_free,["skill0","price_skill_902_timer_free"],"24:00:00",["skill0","price_skill_902_emb"],this.PRICE_SKILL_902.token_emb,["skill0","price_skill_902_timer_emb"],this.isZh ? "立即習得" : "Instant",["skill0","free1"],this.isZh ? "免費用戶" : "Free User",["skill0","emb1"],this.isZh ? "高級用戶" : "Emblem User",["skill1","price_wpn_1596_free"],this.PRICE_WPN_1596.token_free,["skill1","price_wpn_1596_emb"],this.PRICE_WPN_1596.token_emb,["skill1","free1"],this.isZh ? "免費用戶" : "Free User",["skill1","emb1"],this.isZh ? "高級用戶" : "Emblem User",["discount","emblemTxt_0"],this.isZh ? "忍者紋章玩家:\n可享有" : "Emblem User\nwill get",["discount","emblemTxt_1"],this.isZh ? "立即學畢技能\n八折優惠" : "- Instant Learning\n- 20% Off Discount"];
         this.panelContent.arrB = [["uBtn1"],this.onClickU,AppData.lang == AppData.ZH ? "鑲嵌" : "Implant",Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj1"] != 2 && Central.main.toolkit.getItemCount("item1144") >= this.GAUNTLET_UPGRADE_COST["item1144"].req && Central.main.getMainChar().getGold() >= this.GAUNTLET_UPGRADE_COST["item1144"].gold,["uBtn2"],this.onClickU,AppData.lang == AppData.ZH ? "鑲嵌" : "Implant",Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj2"] != 2 && Central.main.toolkit.getItemCount("item1145") >= this.GAUNTLET_UPGRADE_COST["item1145"].req && Central.main.getMainChar().getGold() >= this.GAUNTLET_UPGRADE_COST["item1145"].gold,["uBtn3"],this.onClickU,AppData.lang == AppData.ZH ? "鑲嵌" : "Implant",Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj3"] != 2 && Central.main.toolkit.getItemCount("item1146") >= this.GAUNTLET_UPGRADE_COST["item1146"].req && Central.main.getMainChar().getGold() >= this.GAUNTLET_UPGRADE_COST["item1146"]
         .gold,["uBtn4"],this.onClickU,AppData.lang == AppData.ZH ? "鑲嵌" : "Implant",Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj4"] != 2 && Central.main.toolkit.getItemCount("item1147") >= this.GAUNTLET_UPGRADE_COST["item1147"].req && Central.main.getMainChar().getGold() >= this.GAUNTLET_UPGRADE_COST["item1147"].gold,["uBtn5"],this.onClickU,AppData.lang == AppData.ZH ? "鑲嵌" : "Implant",Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj5"] != 2 && Central.main.toolkit.getItemCount("item1148") >= this.GAUNTLET_UPGRADE_COST["item1148"].req && Central.main.getMainChar().getGold() >= this.GAUNTLET_UPGRADE_COST["item1148"].gold,["uBtn6"],this.onClickU,AppData.lang == AppData.ZH ? "鑲嵌" : "Implant",Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj6"] != 2 && Central.main.toolkit.getItemCount("item1150") >= this.GAUNTLET_UPGRADE_COST["item1150"].req && Central.main.getMainChar().getGold() >= this.GAUNTLET_UPGRADE_COST["item1150"].gold,["upgradeskill1"]
         ,this.onClickLearnSlotSkill,this.slotSkillLabel(1),this.slotSkillEnabled(1,_loc2_),["upgradeskill2"],this.onClickLearnSlotSkill,this.slotSkillLabel(2),this.slotSkillEnabled(2,_loc2_),["upgradeskill3"],this.onClickLearnSlotSkill,this.slotSkillLabel(3),this.slotSkillEnabled(3,_loc2_),["upgradeskill4"],this.onClickLearnSlotSkill,this.slotSkillLabel(4),this.slotSkillEnabled(4,_loc2_),["upgradeskill5"],this.onClickLearnSlotSkill,this.slotSkillLabel(5),this.slotSkillEnabled(5,_loc2_),["upgradeskill6"],this.onClickLearnSlotSkill,this.slotSkillLabel(6),this.slotSkillEnabled(6,_loc2_),["unlockPowerBtn"],this.onClickUnlockPower,"",this.canUnlockPower(_loc2_),["convertBtn"],Central.main.gotoTokenExGold,"",true,["getMoreBtn"],Central.main.gotoPaymentGateway,"",true,["skill0","buyBtn1_free"],this.onClickBuy,Central.main.getMainChar().trainingSkill ? (AppData.lang == AppData.ZH ? "(訓練中...)" : "(Training...)") : (AppData.lang == AppData.ZH ? "學習" : "Learn"),!this.isEmblem && Central.main.getMainChar()
         .trainingSkill == null && Account.getAccountBalance() >= this.PRICE_SKILL_902.token_free ? !Central.main.getMainChar().hasSkill("skill902") : false,["skill0","buyBtn1_emb"],this.onClickBuy,Central.main.getMainChar().trainingSkill ? (AppData.lang == AppData.ZH ? "(訓練中...)" : "(Training...)") : (AppData.lang == AppData.ZH ? "學習" : "Learn"),this.isEmblem && Central.main.getMainChar().trainingSkill == null && Account.getAccountBalance() >= this.PRICE_SKILL_902.token_emb ? !Central.main.getMainChar().hasSkill("skill902") : false,["skill0","getEmblemBtn"],Central.main.gotoPaymentGateway,this.isZh ? "購買高級" : "Get Emblem",true,["skill1","buyBtn2_free"],this.onClickBuy,this.isZh ? "購買" : "Buy",!this.isEmblem && Account.getAccountBalance() >= this.PRICE_WPN_1596.token_free ? !Central.main.toolkit.hasItem("wpn1596") : false,["skill1","buyBtn2_emb"],this.onClickBuy,this.isZh ? "購買" : "Buy",this.isEmblem && Account.getAccountBalance() >= this.PRICE_WPN_1596.token_emb ? !Central.main.toolkit.hasItem("wpn1596") : false
         ,["skill1","getEmblemBtn"],Central.main.gotoPaymentGateway,this.isZh ? "購買高級" : "Get Emblem",true,["btnViewSkill"],this.onShowpopup,"Hints",true,["btnDisclaimer"],this.onShowpopup,AppData.lang == AppData.ZH ? "聲明" : "Disclaimer",true,["storyLineBtn"],this.onShowStoryBtn,AppData.lang == AppData.ZH ? "故事" : "Story",true,["btnCompareTable"],this.onShowCompareBtn,AppData.lang == AppData.ZH ? "六元素手套\n效果表" : "Gauntlet\nEffect Chart",true];
         this.panelContent.arrC = [["btnClose"],this.hide,true];
         this.panelContent.arrD = [["stoken0"],this.slotSkillEnabled(1,_loc2_),["stoken1"],this.slotSkillEnabled(2,_loc2_),["stoken2"],this.slotSkillEnabled(3,_loc2_),["stoken3"],this.slotSkillEnabled(4,_loc2_),["stoken4"],this.slotSkillEnabled(5,_loc2_),["stoken5"],this.slotSkillEnabled(6,_loc2_),["ptoken"],this.canUnlockPower(_loc2_),["pgold"],this.canUnlockPower(_loc2_),["txtLinkGodSnap"],this.canUnlockPower(_loc2_)];
         this.panelContent.arrE = [["gem1"],Central.main.toolkit.hasItem("wpn1596") ? (_loc2_ ? _loc2_["stateObj1"] == 2 : false) : false,["gem2"],Central.main.toolkit.hasItem("wpn1596") ? (_loc2_ ? _loc2_["stateObj2"] == 2 : false) : false,["gem3"],Central.main.toolkit.hasItem("wpn1596") ? (_loc2_ ? _loc2_["stateObj3"] == 2 : false) : false,["gem4"],Central.main.toolkit.hasItem("wpn1596") ? (_loc2_ ? _loc2_["stateObj4"] == 2 : false) : false,["gem5"],Central.main.toolkit.hasItem("wpn1596") ? (_loc2_ ? _loc2_["stateObj5"] == 2 : false) : false,["gem6"],Central.main.toolkit.hasItem("wpn1596") ? (_loc2_ ? _loc2_["stateObj6"] == 2 : false) : false,["uBtn1"],!(Boolean(Central.main.toolkit.hasItem("wpn1596")) && Boolean(_loc2_) && _loc2_["stateObj1"] == 2),["uBtn2"],!(Boolean(Central.main.toolkit.hasItem("wpn1596")) && Boolean(_loc2_) && _loc2_["stateObj2"] == 2),["uBtn3"],!(Boolean(Central.main.toolkit.hasItem("wpn1596")) && Boolean(_loc2_) && _loc2_["stateObj3"] == 2),["uBtn4"],!(Boolean(Central.main
         .toolkit.hasItem("wpn1596")) && Boolean(_loc2_) && _loc2_["stateObj4"] == 2),["uBtn5"],!(Boolean(Central.main.toolkit.hasItem("wpn1596")) && Boolean(_loc2_) && _loc2_["stateObj5"] == 2),["uBtn6"],!(Boolean(Central.main.toolkit.hasItem("wpn1596")) && Boolean(_loc2_) && _loc2_["stateObj6"] == 2),["tick0"],Central.main.toolkit.hasItem("skill902"),["tick1"],Central.main.toolkit.hasItem("wpn1596"),["skill0","price_skill_902_free"],!Central.main.getMainChar().hasSkill("skill902"),["skill0","price_skill_902_emb"],!Central.main.getMainChar().hasSkill("skill902"),["skill1","price_wpn_1596_free"],!Central.main.toolkit.hasItem("wpn1596"),["skill1","price_wpn_1596_emb"],!Central.main.toolkit.hasItem("wpn1596"),["buyBtn1_free"],!Central.main.getMainChar().hasSkill("skill902"),["buyBtn1_emb"],!Central.main.getMainChar().hasSkill("skill902"),["upgradeTick0"],Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj1"] == 2,["upgradeTick1"],Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj2"] == 2
         ,["upgradeTick2"],Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj3"] == 2,["upgradeTick3"],Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj4"] == 2,["upgradeTick4"],Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj5"] == 2,["upgradeTick5"],Central.main.toolkit.hasItem("wpn1596") && _loc2_ && _loc2_["stateObj6"] == 2,["skillTick0"],Central.main.getMainChar().hasSkill("skill903"),["skillTick1"],Central.main.getMainChar().hasSkill("skill904"),["skillTick2"],Central.main.getMainChar().hasSkill("skill905"),["skillTick3"],Central.main.getMainChar().hasSkill("skill906"),["skillTick4"],Central.main.getMainChar().hasSkill("skill907"),["skillTick5"],Central.main.getMainChar().hasSkill("skill926"),["upgradeskill1"],!Central.main.getMainChar().hasSkill("skill903"),["upgradeskill2"],!Central.main.getMainChar().hasSkill("skill904"),["upgradeskill3"],!Central.main.getMainChar().hasSkill("skill905"),["upgradeskill4"],!Central.main.getMainChar()
         .hasSkill("skill906"),["upgradeskill5"],!Central.main.getMainChar().hasSkill("skill907"),["upgradeskill6"],!Central.main.getMainChar().hasSkill("skill926"),["skill0","getEmblemBtn"],!this.isEmblem,["skill1","getEmblemBtn"],!this.isEmblem,["skill0"],!Central.main.getMainChar().hasSkill("skill902"),["skill1"],!Central.main.toolkit.hasItem("wpn1596"),["stoken0"],!Central.main.getMainChar().hasSkill("skill903"),["stoken1"],!Central.main.getMainChar().hasSkill("skill904"),["stoken2"],!Central.main.getMainChar().hasSkill("skill905"),["stoken3"],!Central.main.getMainChar().hasSkill("skill906"),["stoken4"],!Central.main.getMainChar().hasSkill("skill907"),["stoken5"],!Central.main.getMainChar().hasSkill("skill926"),["unlockPowerBtn"],!Central.main.getMainChar().hasSkill("skill908"),["ptoken"],!Central.main.getMainChar().hasSkill("skill908"),["unlock_cost_token"],!Central.main.getMainChar().hasSkill("skill908"),["unlock_cost_gold"],!Central.main.getMainChar().hasSkill("skill908"),["pgold"],!Central
         .main.getMainChar().hasSkill("skill908"),["ustone0"],!Central.main.getMainChar().hasSkill("skill908"),["ustone1"],!Central.main.getMainChar().hasSkill("skill908"),["ustone2"],!Central.main.getMainChar().hasSkill("skill908"),["ustone3"],!Central.main.getMainChar().hasSkill("skill908"),["ustone4"],!Central.main.getMainChar().hasSkill("skill908"),["ustone5"],!Central.main.getMainChar().hasSkill("skill908"),["ulabelGem1Mc"],!Central.main.getMainChar().hasSkill("skill908"),["ulabelGem2Mc"],!Central.main.getMainChar().hasSkill("skill908"),["ulabelGem3Mc"],!Central.main.getMainChar().hasSkill("skill908"),["ulabelGem4Mc"],!Central.main.getMainChar().hasSkill("skill908"),["ulabelGem5Mc"],!Central.main.getMainChar().hasSkill("skill908"),["ulabelGem6Mc"],!Central.main.getMainChar().hasSkill("skill908"),["txtLinkGodSnap"],!Central.main.getMainChar().hasSkill("skill908")];
         this.panelContent.arrF = [["ulabelGem1Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1144").tooltip + "</font>",["ulabelGem2Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1145").tooltip + "</font>",["ulabelGem3Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1146").tooltip + "</font>",["ulabelGem4Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1147").tooltip + "</font>",["ulabelGem5Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1148").tooltip + "</font>",["ulabelGem6Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1150").tooltip + "</font>",["labelGem1Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1144").tooltip + "</font>",["labelGem2Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1145").tooltip + "</font>",["labelGem3Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1146").tooltip + "</font>",["labelGem4Mc"]
         ,"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1147").tooltip + "</font>",["labelGem5Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1148").tooltip + "</font>",["labelGem6Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1150").tooltip + "</font>",["labelGemA1Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1144").tooltip + "</font>",["labelGemA2Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1145").tooltip + "</font>",["labelGemA3Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1146").tooltip + "</font>",["labelGemA4Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1147").tooltip + "</font>",["labelGemA5Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1148").tooltip + "</font>",["labelGemA6Mc"],"<font size=\'16\'>" + Central.main.toolkit.getDisplayData("item1150").tooltip + "</font>",["gem1"],"<font size=\'16\'>" + (this.isZh ? "火之石" : "Fire Stone") + "</font>"
         ,["gem2"],"<font size=\'16\'>" + (this.isZh ? "風之石" : "Wind Stone") + "</font>",["gem3"],"<font size=\'16\'>" + (this.isZh ? "水之石" : "Water Stone") + "</font>",["gem4"],"<font size=\'16\'>" + (this.isZh ? "雷之石" : "Lightning Stone") + "</font>",["gem5"],"<font size=\'16\'>" + (this.isZh ? "土之石" : "Earth Stone") + "</font>",["gem6"],"<font size=\'16\'>" + (this.isZh ? "查克拉之石" : "Chakra Stone") + "</font>"];
         this.panelContent.arrG = [["skill_info_0","IconMC"],"skill902","1",true,["skill_info_1","IconMC"],"skill903","1",true,["skill_info_2","IconMC"],"skill904","1",true,["skill_info_3","IconMC"],"skill905","1",true,["skill_info_4","IconMC"],"skill906","1",true,["skill_info_5","IconMC"],"skill907","1",true,["skill_info_6","IconMC"],"skill926","1",true,["skill_info_7","IconMC"],"wpn1596","1",true];
         this.mc["txtGauntletLevel"].mouseEnabled = false;
         this.mc["BoxGauntletLevel"].mouseEnabled = false;
         this.mc["txtLinkGodSnap"].mouseEnabled = false;
         this.mc["unlockPowerIcon"].mouseEnabled = false;
         this.mc["unlockPowerIcon"].mouseChildren = false;
         if(this.mc["unlock_cost_token"])
         {
            this.mc["unlock_cost_token"].mouseEnabled = false;
         }
         if(this.mc["unlock_cost_gold"])
         {
            this.mc["unlock_cost_gold"].mouseEnabled = false;
         }
         if(this.mc["ptoken"])
         {
            this.mc["ptoken"].mouseEnabled = false;
            this.mc["ptoken"].mouseChildren = false;
         }
         if(this.mc["pgold"])
         {
            this.mc["pgold"].mouseEnabled = false;
            this.mc["pgold"].mouseChildren = false;
         }
         var _loc3_:int = 0;
         while(_loc3_ < 6)
         {
            if(this.mc["ustone" + _loc3_])
            {
               this.mc["ustone" + _loc3_].mouseEnabled = false;
            }
            if(this.mc["ulabelGem" + (_loc3_ + 1) + "Mc"])
            {
               this.mc["ulabelGem" + (_loc3_ + 1) + "Mc"].mouseEnabled = false;
               this.mc["ulabelGem" + (_loc3_ + 1) + "Mc"].mouseChildren = false;
            }
            _loc3_++;
         }
      }
      
      public function show() : void
      {
         this["panelMC"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            param1.scaleY = 0.7;
         }
         this.loadPanelContent();
         this.mc["bigGauntletMc"].filters = !Central.main.toolkit.hasItem("wpn1596") ? [this.dimFilter] : [];
         this.mc["progressMc"].setInterceptCallback(this.refreshPanel);
         if(Boolean(Central.main.getMainChar().trainingSkill) && (Central.main.getMainChar().getTrainingSkillRemaining <= 0 || Account.getAccountType() == Account.PREMIUM))
         {
            Central.main.getMainChar().verifyTrainingSkill(this.checkIsLearnSkill);
         }
         else
         {
            this.checkIsLearnSkill();
         }
      }
      
      private function onShowStoryBtn(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this.mc["popupStoryLine"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowStoryline(param1:MovieClip) : void
      {
         var _loc2_:SimpleButton = null;
         var _loc3_:TextField = null;
         var _loc4_:MovieClip = this.mc["popupStoryLine"]["panel"];
         _loc3_ = _loc4_["titleTxt"];
         _loc3_.htmlText = this.isZh ? "故事" : "Story";
         _loc3_ = _loc4_["descTxt"];
         _loc3_.htmlText = this.isZh ? "<b>序幕</b><br>很久以前，強大的黑暗實體蹂躪了忍者的土地。據說它屬於地獄，厭倦了在那裡肆虐，所以它侵入了生活的領域。對那些日子裡的所有人來說，這是一個艱難的時刻。每個國家的領導人團結起來，召喚每一個元素祖靈，以打敗這一威脅。幸運的是，這片土地的領導人成功地召喚了靈魂，並且能夠摧毀黑暗實體，然而，它的價格卻很高。戰鬥結束後，靈魂被徹底削弱，他們的所有精華散落在整個土地上。<br><br><b>結語</b><br>今天，所有元素祖靈的精華仍然存在，最近通過元素注入的石頭被發現。忍者學者已經開始研究神秘的石頭，並且發現它具有巨大的力量。他們推測，如果利用所有6塊石頭的力量，它將對所有元素給予最高限度的控制，然而創造這樣做的武器是最困難的部分。" : "<font size=\"16\"><b>Prologue:</b><br>Long ago, the powerful Dark Entity ravaged the lands of the ninjas. It is said that it belonged to the underworld and grew tired of wreaking havoc there so it invaded the realm of the living. It’s a difficult time for all the humans during those days. The leaders of each nation has united to summon each of the Elemental Ancestral Spirits to defeat this menace. Lucky, the leaders of the land succeeded in summoning the spirits and were able to destroy the Dark Entity, however, it comes with a steep price. The spirits are deeply weakened after the battle and all of their essence are scattered throughout the land.<br><br><b>Epilogue:</b><br>Today, all the Elemental Ancestral Spirits’ essence still remains and was discovered recently through element infused stones. Ninja scholars has started studying the mysterious stones and was able to found out that it has tremendous powers. They surmised that if the powers of all 6 stones are harnessed, it will grant supreme control over all elements however, creating the weapon to do that is the most difficult part.</font>";
         _loc2_ = _loc4_["btnClose"];
         _loc2_.addEventListener(MouseEvent.CLICK,this.storylineExit);
      }
      
      public function storylineExit(param1:MouseEvent) : void
      {
         var _loc2_:SimpleButton = null;
         var _loc3_:MovieClip = this.mc["popupStoryLine"];
         var _loc4_:MovieClip = this.mc["popupStoryLine"]["panel"];
         _loc3_.gotoAndPlay(Timeline.EXIT);
         _loc2_ = _loc4_["btnClose"];
         _loc2_.removeEventListener(MouseEvent.CLICK,this.storylineExit);
      }
      
      private function onShowCompareBtn(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = this.mc["popupCompareTable"];
         _loc2_.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowCompareTable(param1:MovieClip) : void
      {
         var _loc2_:SimpleButton = null;
         var _loc3_:TextField = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:MovieClip = this.mc["popupCompareTable"]["panel"];
         _loc4_ = 0;
         while(_loc4_ < 9)
         {
            _loc5_ = 0;
            while(_loc5_ < 10)
            {
               _loc3_ = _loc6_["txt_" + _loc4_ + "_" + _loc5_];
               _loc3_.htmlText = this.getCompareTableCell(_loc4_,_loc5_);
               _loc5_++;
            }
            _loc4_++;
         }
         _loc3_ = _loc6_["txt_footer"];
         _loc3_.htmlText = this.isZh ? "如未裝備《六元素手套》，以上效果均不適用。" : "Note: If Six-Element Gauntlet is not equipped, the above skill effects do not apply.";
         _loc2_ = _loc6_["btnClose"];
         _loc2_.addEventListener(MouseEvent.CLICK,this.compareTableExit);
      }
      
      private function getCompareTableCell(param1:int, param2:int) : String
      {
         switch(param1)
         {
            case 0:
               switch(param2)
               {
                  case 0:
                     return "";
                  case 1:
                     return this.isZh ? "火之形態" : "Aspect of Fire";
                  case 2:
                     return this.isZh ? "風之形態" : "Aspect of Wind";
                  case 3:
                     return this.isZh ? "水之形態" : "Aspect of Water";
                  case 4:
                     return this.isZh ? "雷之形態" : "Aspect of Lightning";
                  case 5:
                     return this.isZh ? "土之形態" : "Aspect of Earth";
                  case 6:
                     return this.isZh ? "查克拉之形態" : "Aspect of Chakra";
                  case 7:
                     return this.isZh ? "禁術: 無法停止的怒氣" : "Kinjutsu: Unstoppable Rage";
                  case 8:
                     return this.isZh ? "禁術: 神之彈指" : "Kinjutsu: God\'s Snap";
                  case 9:
                     return this.isZh ? "武器傷害" : "Weapon Damage";
                  default:
                     return "";
               }
               break;
            case 1:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "未擁有<br>《六元素手套》" : "Six-Element Gauntlet<br>not owned";
                  case 1:
                     return "N/A";
                  case 2:
                     return "N/A";
                  case 3:
                     return "N/A";
                  case 4:
                     return "N/A";
                  case 5:
                     return "N/A";
                  case 6:
                     return "N/A";
                  case 7:
                     return "(Acquirable)";
                  case 8:
                     return "N/A";
                  case 9:
                     return "(Acquirable)";
                  default:
                     return "";
               }
               break;
            case 2:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級0<br>(鑲嵌石:0)" : "Level 0<br>(No stone)";
                  case 1:
                     return "N/A";
                  case 2:
                     return "N/A";
                  case 3:
                     return "N/A";
                  case 4:
                     return "N/A";
                  case 5:
                     return "N/A";
                  case 6:
                     return "N/A";
                  case 7:
                     return "(Acquirable)<br>Once per day: Instead, add 800 damage for each attack for 6 turns. Skill damage becomes 1600.";
                  case 8:
                     return "N/A";
                  case 9:
                     return "<font size=\"3\">Original damage: 270<br>accuracy=17%<br>atk-dmg-up=15%<br>dmg-reduce=5%<br>weapon damage increases with character level</font>";
                  default:
                     return "";
               }
               break;
            case 3:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級1<br>(鑲嵌石:1)" : "Level 1<br>(1 stone)";
                  case 1:
                     return "burn amount +1%";
                  case 2:
                     return "-";
                  case 3:
                     return "-";
                  case 4:
                     return "-";
                  case 5:
                     return "increase-reactive amt+3%";
                  case 6:
                     return "CD-1";
                  case 7:
                     return "";
                  case 8:
                     return "N/A";
                  case 9:
                     return "<font size=\"3\">accuracy +8%<br>atk-dmg-up +5%<br>dmg-reduce -5%<br>wpn-damage +75</font>";
                  default:
                     return "";
               }
               break;
            case 4:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級2<br>(鑲嵌石:2)" : "Level 2<br>(2 stones)";
                  case 1:
                     return "burn amount +2%";
                  case 2:
                     return "-";
                  case 3:
                     return "-";
                  case 4:
                     return "-";
                  case 5:
                     return "increase-reactive amt+6%";
                  case 6:
                     return "CD-2";
                  case 7:
                     return "";
                  case 8:
                     return "N/A";
                  case 9:
                     return "<font size=\"3\">accuracy +16%<br>atk-dmg-up +10%<br>dmg-reduce -10%<br>wpn-damage +150</font>";
                  default:
                     return "";
               }
               break;
            case 5:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級3<br>(鑲嵌石:3)" : "Level 3<br>(3 stones)";
                  case 1:
                     return "burn amount +3%";
                  case 2:
                     return "damage-delay turn+1";
                  case 3:
                     return "chaos turn+1";
                  case 4:
                     return "reduce-purify turn+1";
                  case 5:
                     return "increase-reactive amt+9%";
                  case 6:
                     return "CD-3";
                  case 7:
                     return "";
                  case 8:
                     return "N/A";
                  case 9:
                     return "<font size=\"3\">accuracy +24%<br>atk-dmg-up +15%<br>dmg-reduce -15%<br>wpn-damage +225</font>";
                  default:
                     return "";
               }
               break;
            case 6:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級4<br>(鑲嵌石:4)" : "Level 4<br>(4 stones)";
                  case 1:
                     return "burn amount +4%";
                  case 2:
                     return "damage-delay turn+1";
                  case 3:
                     return "chaos turn+1";
                  case 4:
                     return "reduce-purify turn+1";
                  case 5:
                     return "increase-reactive amt+12%";
                  case 6:
                     return "CD-4";
                  case 7:
                     return "";
                  case 8:
                     return "N/A";
                  case 9:
                     return "<font size=\"3\">accuracy +32%<br>atk-dmg-up +20%<br>dmg-reduce -20%<br>wpn-damage +300</font>";
                  default:
                     return "";
               }
               break;
            case 7:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級5<br>(鑲嵌石:5)" : "Level 5<br>(5 stones)";
                  case 1:
                     return "burn amount +5%";
                  case 2:
                     return "damage-delay turn+1";
                  case 3:
                     return "chaos turn+1";
                  case 4:
                     return "reduce-purify turn+1";
                  case 5:
                     return "increase-reactive amt+15%";
                  case 6:
                     return "CD-5";
                  case 7:
                     return "";
                  case 8:
                     return "N/A";
                  case 9:
                     return "<font size=\"3\">accuracy +40%<br>atk-dmg-up +25%<br>dmg-reduce -25%<br>wpn-damage +375</font>";
                  default:
                     return "";
               }
               break;
            case 8:
               switch(param2)
               {
                  case 0:
                     return this.isZh ? "等級6<br>(鑲嵌石:6)" : "Level 6<br>(6 stones)";
                  case 1:
                     return "burn amount +6%";
                  case 2:
                     return "damage-delay turn+2";
                  case 3:
                     return "chaos turn+2";
                  case 4:
                     return "reduce-purify turn+2";
                  case 5:
                     return "increase-reactive amt+18%";
                  case 6:
                     return "CD-6";
                  case 7:
                     return "";
                  case 8:
                     return "<font size=\"3\">(Acquirable)<br>Once per day:<br>skill dmg=2700, internal-injury turn=6</font>";
                  case 9:
                     return "<font size=\"3\">accuracy +48%<br>atk-dmg-up +30%<br>dmg-reduce -30%<br>wpn-damage +450</font>";
                  default:
                     return "";
               }
               break;
            default:
               return "";
         }
      }
      
      public function compareTableExit(param1:MouseEvent) : void
      {
         var _loc2_:SimpleButton = null;
         var _loc3_:MovieClip = this.mc["popupCompareTable"];
         var _loc4_:MovieClip = this.mc["popupCompareTable"]["panel"];
         _loc3_.gotoAndPlay(Timeline.EXIT);
         _loc2_ = _loc4_["btnClose"];
         _loc2_.removeEventListener(MouseEvent.CLICK,this.compareTableExit);
      }
      
      private function onShowpopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnViewSkill":
               Central.main.showOk("Stone fragments drop here:<br><br>Missions: Earth & Chakra Stone (Grade S Mission only)<br>Hunting House: Wind Stone<br>Eudemon Garden: Water Stone<br>PvE: Fire & Lightning Stone (Extreme Mode only)");
               break;
            case "btnDisclaimer":
               Central.main.showOk(this.isZh ? "為保持遊戲平衡，以後《六元素手套》是會被微調的。<br>為保持《六元素手套》的最佳效果需要每天戴上戰鬥。" : "In the future, fine adjustment is needed for game balancing.<br>Keep bringing the gauntlet to the battle in order to maintain its power.");
         }
      }
      
      private function onClickBuy(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         trace("Gauntleuptade::onClickBuy, evt.currentTarget.name=" + param1.currentTarget.name);
         var _loc3_:Object = {};
         switch(param1.currentTarget.name)
         {
            case "buyBtn2_free":
            case "buyBtn2_emb":
               if(!Central.main.toolkit.checkInventory("wpn",1))
               {
                  Central.main.showInfo("Your weapon inventory is full");
                  return;
               }
         }
         switch(param1.currentTarget.name)
         {
            case "buyBtn2_free":
            case "buyBtn2_emb":
               this.btnNum = 1;
               _loc2_ = this.isEmblem ? int(this.PRICE_WPN_1596.token_emb) : int(this.PRICE_WPN_1596.token_free);
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + _loc2_ + "藍幣購買嗎?" : "Are you sure to use " + _loc2_ + " tokens to buy?",this.confirmBuynew,new Function());
               break;
            case "buyBtn1_free":
            case "buyBtn1_emb":
               _loc2_ = this.isEmblem ? int(this.PRICE_SKILL_902.token_emb) : int(this.PRICE_SKILL_902.token_free);
               this.btnNum = 2;
               Central.main.showConfirmation(this.isZh ? "你確定要使用" + _loc2_ + "藍幣購買嗎?" : "Are you sure to use " + _loc2_ + " tokens to buy?",this.confirmBuynew,new Function());
         }
      }
      
      private function onClickU(param1:MouseEvent) : void
      {
         Out.debug(this,"onClickU, evt.currentTarget.name=" + param1.currentTarget.name);
         switch(param1.currentTarget.name)
         {
            case "uBtn1":
               this.btnNum = 11;
               Central.main.showConfirmation(this.isZh ? "你確定要鑲嵌《火之石》嗎?" : "Are you sure to implant Fire Stone?",this.confirmU,new Function());
               break;
            case "uBtn2":
               this.btnNum = 12;
               Central.main.showConfirmation(this.isZh ? "你確定要鑲嵌《風之石》嗎?" : "Are you sure to implant Wind Stone?",this.confirmU,new Function());
               break;
            case "uBtn3":
               this.btnNum = 13;
               Central.main.showConfirmation(this.isZh ? "你確定要鑲嵌《水之石》嗎?" : "Are you sure to implant Water Stone?",this.confirmU,new Function());
               break;
            case "uBtn4":
               this.btnNum = 14;
               Central.main.showConfirmation(this.isZh ? "你確定要鑲嵌《雷之石》嗎?" : "Are you sure to implant Lightning Stone?",this.confirmU,new Function());
               break;
            case "uBtn5":
               this.btnNum = 15;
               Central.main.showConfirmation(this.isZh ? "你確定要鑲嵌《土之石》嗎?" : "Are you sure to implant Earth Stone?",this.confirmU,new Function());
               break;
            case "uBtn6":
               this.btnNum = 16;
               Central.main.showConfirmation(this.isZh ? "你確定要鑲嵌《查克拉之石》嗎?" : "Are you sure to implant Chakra Stone?",this.confirmU,new Function());
         }
      }
      
      private function confirmBuynew() : void
      {
         Central.main.showAmfLoading();
         switch(this.btnNum)
         {
            case 1:
               Central.main.amfClient.service("GodSnap.buyPackage",[Account.getAccountSessionKey(),1],this.buyItemResponse);
               break;
            case 2:
               Central.main.amfClient.service("GodSnap.buySkillPackage",[Account.getAccountSessionKey(),1],this.buyItemResponse);
         }
      }
      
      private function confirmU() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("GodSnap.upgradeWeapon",[Account.getAccountSessionKey(),this.btnNum - 10],this.upgradeWeaponUResponse);
      }
      
      private function upgradeWeaponUResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.stateInv != undefined && param1.stateInv != null)
            {
               for(_loc3_ in param1.stateInv)
               {
                  _loc2_ = param1.stateInv[_loc3_];
                  Central.main.stateInventory.setStateDictionary(Central.main.getMainChar().getCharacterId(),_loc3_.replace("_",""),_loc2_);
               }
            }
            Central.main.showInfo(this.isZh ? "升級成功~" : "Buy Successful~");
            this.loadPanelContent();
            this.mc["bigGauntletMc"].filters = !Central.main.toolkit.hasItem("wpn1596") ? [this.dimFilter] : [];
            Central.main.hideAmfLoading();
         }
      }
      
      private function buyItemResponse(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         if(param1.stateInv)
         {
            for(_loc3_ in param1.stateInv)
            {
               _loc2_ = param1.stateInv[_loc3_];
               Central.main.stateInventory.setStateDictionary(Central.main.getMainChar().getCharacterId(),_loc3_.replace("_",""),_loc2_);
            }
         }
         if(Central.main.validateAmfResponse(param1))
         {
            if(Boolean(param1.result) && Boolean(param1.result.train) && param1.result.train.remaining_time != undefined)
            {
               _loc4_ = int(param1.result.train.remaining_time);
               if(_loc4_ > 0)
               {
                  Central.main.getMainChar().trainingSkill = {
                     "id":"skill902",
                     "time":_loc4_
                  };
               }
               this.mc["progressMc"].updateProgress();
            }
            Central.main.showInfo(this.isZh ? "購買成功~" : "Purchase Successful~");
            this.loadPanelContent();
            this.mc["bigGauntletMc"].filters = !Central.main.toolkit.hasItem("wpn1596") ? [this.dimFilter] : [];
            Central.main.thanosCountDownUpdateTimer = getTimer();
            Central.main.UnstoppableRageCountDown = 0;
            Central.main.hideAmfLoading();
         }
      }
      
      private function slotSkillCost(param1:int) : int
      {
         var _loc2_:Object = this.SLOT_SKILLS[param1];
         if(!_loc2_)
         {
            return 0;
         }
         return this.isEmblem ? int(_loc2_.token_emb) : int(_loc2_.token_free);
      }
      
      private function slotSkillReqText(param1:int) : String
      {
         var _loc2_:Object = this.SLOT_SKILLS[param1];
         if(!_loc2_)
         {
            return "";
         }
         return "x" + _loc2_.req;
      }
      
      private function slotSkillEnabled(param1:int, param2:Object) : Boolean
      {
         var _loc3_:Object = this.SLOT_SKILLS[param1];
         if(!_loc3_ || !param2)
         {
            return false;
         }
         return Central.main.toolkit.hasItem("wpn1596") && param2["stateObj" + param1] == 2 && !Central.main.getMainChar().hasSkill(_loc3_.skill) && this.canAffordSlotSkill(param1);
      }
      
      private function hueFilter(param1:Number) : ColorMatrixFilter
      {
         var _loc2_:Number = 0.213;
         var _loc3_:Number = 0.715;
         var _loc4_:Number = 0.072;
         var _loc5_:Number = Math.cos(param1 * Math.PI / 180);
         var _loc6_:Number = Math.sin(param1 * Math.PI / 180);
         var _loc7_:Array = [_loc2_ + _loc5_ * (1 - _loc2_) + _loc6_ * -_loc2_,_loc3_ + _loc5_ * -_loc3_ + _loc6_ * -_loc3_,_loc4_ + _loc5_ * -_loc4_ + _loc6_ * (1 - _loc4_),0,0,_loc2_ + _loc5_ * -_loc2_ + _loc6_ * 0.143,_loc3_ + _loc5_ * (1 - _loc3_) + _loc6_ * 0.14,_loc4_ + _loc5_ * -_loc4_ + _loc6_ * -0.283,0,0,_loc2_ + _loc5_ * -_loc2_ + _loc6_ * -(1 - _loc2_),_loc3_ + _loc5_ * -_loc3_ + _loc6_ * _loc3_,_loc4_ + _loc5_ * (1 - _loc4_) + _loc6_ * _loc4_,0,0,0,0,0,1,0];
         return new ColorMatrixFilter(_loc7_);
      }
      
      private function applySlotSkillTint() : void
      {
         var _loc1_:int = 1;
         var _loc2_:MovieClip = null;
         var _loc3_:ColorMatrixFilter = this.hueFilter(this.SLOT_BTN_HUE_SHIFT);
         while(_loc1_ <= 6)
         {
            _loc2_ = this.mc["upgradeskill" + _loc1_] as MovieClip;
            if(Boolean(_loc2_) && _loc2_.filters.length == 0)
            {
               _loc2_.filters = [_loc3_];
            }
            _loc1_++;
         }
      }
      
      override public function loadPanelContent() : void
      {
         super.loadPanelContent();
         this.applySlotSkillTint();
      }
      
      private function allSlotsImplanted(param1:Object) : Boolean
      {
         var _loc2_:int = 1;
         if(!Central.main.toolkit.hasItem("wpn1596") || !param1)
         {
            return false;
         }
         while(_loc2_ <= 6)
         {
            if(param1["stateObj" + _loc2_] != 2)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      private function allSlotSkillsLearned() : Boolean
      {
         var _loc1_:int = 1;
         while(_loc1_ <= 6)
         {
            if(!Central.main.getMainChar().hasSkill(this.SLOT_SKILLS[_loc1_].skill))
            {
               return false;
            }
            _loc1_++;
         }
         return true;
      }
      
      private function unlockCost() : int
      {
         return this.isEmblem ? int(this.PRICE_UNLOCK.token_emb) : int(this.PRICE_UNLOCK.token_free);
      }
      
      private function canUnlockPower(param1:Object) : Boolean
      {
         return this.allSlotsImplanted(param1) && this.allSlotSkillsLearned() && !Central.main.getMainChar().hasSkill("skill908") && Central.main.getMainChar().trainingSkill == null && Account.getAccountBalance() >= this.unlockCost() && Central.main.getMainChar().getGold() >= int(this.PRICE_UNLOCK.gold) && this.hasUnlockStones();
      }
      
      private function onClickUnlockPower(param1:MouseEvent) : void
      {
         var _loc2_:int = this.unlockCost();
         var _loc3_:String = Central.main.SKILL_DATA["skill908"] ? Central.main.SKILL_DATA["skill908"].name : "skill908";
         this.btnNum = 30;
         Central.main.showConfirmation("Are you sure to use " + _loc2_ + " tokens, " + this.PRICE_UNLOCK.gold + " gold and " + this.PRICE_UNLOCK.stone_req + " of each stone fragment to learn " + _loc3_ + "?",this.confirmUnlockPower,new Function());
      }
      
      private function confirmUnlockPower() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("GodSnap.unlockPower",[Account.getAccountSessionKey(),1],this.unlockPowerResponse);
      }
      
      private function unlockPowerResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            if(Boolean(param1.result) && Boolean(param1.result.train) && param1.result.train.remaining_time != undefined)
            {
               _loc2_ = int(param1.result.train.remaining_time);
               if(_loc2_ > 0)
               {
                  Central.main.getMainChar().trainingSkill = {
                     "id":"skill908",
                     "time":_loc2_
                  };
               }
               this.mc["progressMc"].updateProgress();
            }
            Central.main.showInfo("Purchase Successful~");
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function hasUnlockStones() : Boolean
      {
         var _loc1_:int = 1;
         while(_loc1_ <= 6)
         {
            if(Central.main.toolkit.getItemCount(this.SLOT_SKILLS[_loc1_].item) < int(this.PRICE_UNLOCK.stone_req))
            {
               return false;
            }
            _loc1_++;
         }
         return true;
      }
      
      private function unlockStoneText(param1:int) : String
      {
         var _loc2_:Object = this.SLOT_SKILLS[param1];
         if(!_loc2_)
         {
            return "";
         }
         var _loc3_:int = int(Central.main.toolkit.getItemCount(_loc2_.item));
         return (_loc3_ >= int(this.PRICE_UNLOCK.stone_req) ? "<font color=\'#00FF00\'>" : "<font color=\'#FF0000\'>") + "x" + this.PRICE_UNLOCK.stone_req + "</font>";
      }
      
      private function slotSkillLabel(param1:int) : String
      {
         return String(this.slotSkillCost(param1));
      }
      
      private function canAffordSlotSkill(param1:int) : Boolean
      {
         var _loc2_:Object = this.SLOT_SKILLS[param1];
         if(!_loc2_)
         {
            return false;
         }
         return Central.main.getMainChar().trainingSkill == null && Account.getAccountBalance() >= this.slotSkillCost(param1) && Central.main.toolkit.getItemCount(_loc2_.item) >= int(_loc2_.req);
      }
      
      private function onClickLearnSlotSkill(param1:MouseEvent) : void
      {
         var _loc2_:int = int(String(param1.currentTarget.name).replace("upgradeskill",""));
         var _loc3_:Object = this.SLOT_SKILLS[_loc2_];
         if(!_loc3_)
         {
            return;
         }
         var _loc4_:int = this.slotSkillCost(_loc2_);
         var _loc5_:String = Central.main.SKILL_DATA[_loc3_.skill] ? Central.main.SKILL_DATA[_loc3_.skill].name : String(_loc3_.skill);
         var _loc6_:String = Central.main.toolkit.getDisplayData(_loc3_.item).itemData.name;
         this.btnNum = 20 + _loc2_;
         Central.main.showConfirmation(this.isZh ? "你確定要使用" + _loc4_ + "藍幣及" + _loc3_.req + "個" + _loc6_ + "學習《" + _loc5_ + "》嗎?" : "Are you sure to use " + _loc4_ + " tokens and " + _loc3_.req + " " + _loc6_ + " to learn " + _loc5_ + "?",this.confirmLearnSlotSkill,new Function());
      }
      
      private function confirmLearnSlotSkill() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("GodSnap.learnSlotSkill",[Account.getAccountSessionKey(),this.btnNum - 20],this.learnSlotSkillResponse);
      }
      
      private function learnSlotSkillResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = this.btnNum - 20;
         if(Central.main.validateAmfResponse(param1))
         {
            if(Boolean(param1.result) && Boolean(param1.result.train) && param1.result.train.remaining_time != undefined)
            {
               _loc2_ = int(param1.result.train.remaining_time);
               if(_loc2_ > 0 && Boolean(this.SLOT_SKILLS[_loc3_]))
               {
                  Central.main.getMainChar().trainingSkill = {
                     "id":this.SLOT_SKILLS[_loc3_].skill,
                     "time":_loc2_
                  };
               }
               this.mc["progressMc"].updateProgress();
            }
            Central.main.showInfo(this.isZh ? "購買成功~" : "Purchase Successful~");
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function getBuyPackage(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.showInfo(this.isZh ? "升級成功~" : "Buy Successful~");
            this.loadPanelContent();
            this.mc["bigGauntletMc"].filters = !Central.main.toolkit.hasItem("wpn1596") ? [this.dimFilter] : [];
            Central.main.hideAmfLoading();
         }
      }
      
      private function hide(param1:MouseEvent) : void
      {
         this.mc["progressMc"].stopTrainSkillModule();
         this["panelMC"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function onExit() : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function stopTrainingTimer() : void
      {
         this.mc["progressMc"].stopTrainSkillModule();
      }
      
      public function checkIsLearnSkill() : void
      {
         this.mc["progressMc"].updateProgress();
      }
      
      public function finalizeInstantTrain() : void
      {
         var _loc1_:MovieClip = null;
         trace("Gauntleluptade::finalizeInstantTrain, [1]");
         _loc1_ = this.mc["progressMc"]["skillTimerMC"]["barMC"];
         _loc1_["timeTxt"].text = "00:00:00";
         _loc1_["percentBar"].scaleX = 1;
         Central.main.getMainChar().setUpdateTrainingSkill(0);
         this.mc["progressMc"].updateProgress();
         this.mc["tokenTxt"].text = Account.getAccountBalance();
      }
      
      public function refreshPanel() : void
      {
         this.loadPanelContent();
      }
      
      public function updateSkillList() : void
      {
         this.loadPanelContent();
      }
   }
}

