package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.Capabilities;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#333333", frameRate="24")]
   public class nine_kage extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var popupMc:MovieClip;
      
      private var totalStamp:int;
      
      private var enemyReward:Array = ["item1126","item1127","item1128","item1129","item1130"];
      
      private var thisitem:Array = ["item1126","item1127","item1128","item1129","item1130"];
      
      private var isClaim:Boolean = false;
      
      private var isClaimRed:Boolean = false;
      
      private var emUser:int = 1000;
      
      private var teacher:int = 0;
      
      private var mission:Array;
      
      private var realmission:Array = new Array();
      
      private var freeUser:int = 1500;
      
      private var spendToken:int;
      
      private var haveitem:int;
      
      private var iconData:Object;
      
      private var cansee:Boolean = false;
      
      private var descTxt:Array = AppData.lang == AppData.ZH ? ["8週年到來了, 這次村長邀請了其他村子裡的村長及其忍者精英一起來到火之村慶祝。難得高手雲集, 村長決定舉行一個武鬥大會, 讓大家能夠和一眾高手砌磋忍術, 互相提升實力。\n另外, 為了答謝一直以來忙於執行任務的忍者們, 村長也準備了各式各樣的活動讓大家得以盡興。"] : ["It is time for the 8th Anniversary celebration, and Kage decided to have a carnival in the fire village and invited with other ninja elites. As it is a rare chance, the Kage has decided to held a ninjutsu competition, allowing the participants to sharpen their skills.\nOther than just dueling, there are lots of side events held for ninjas to have fun."];
      
      private var page:int = 1;
      
      private var setmission:int = -1;
      
      private var learnedKage:Array = [];
      
      private var kagePrefix:Array = ["","e1","l1","f1","wa1","wi1"];
      
      public function nine_kage()
      {
         super();
      }
      
      override protected function setPanelContent() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         this.panelContent.arrA = [["titleTxt"],this.isZh ? "九週年" : "9th Anniversary",["bossDetailMc","panel","titleTxt"],this.isZh ? "村長套裝" : "Kage Uniform",["storymc","panel","titleTxt"],this.isZh ? "故事" : "Story",["yellowrealplan","panel","requireTxt"],this.isZh ? "需求" : "Require",["redrealplan","panel","requireTxt"],this.isZh ? "需求" : "Require",["raikrealplan","panel","requireTxt"],this.isZh ? "需求" : "Require",["bluerealplan","panel","requireTxt"],this.isZh ? "需求" : "Require",["greenrealplan","panel","requireTxt"],this.isZh ? "需求" : "Require",["yellowrealplan","panel","waringTxt"],this.isZh ? "針對遊戲平衡，技能、武器和背部裝飾的屬性將在不久的將來進行調整。" : "The attributes of the skills, weapons, back-items would be tuned for game balancing in the near future.",["redrealplan","panel","waringTxt"],this.isZh ? "針對遊戲平衡，技能、武器和背部裝飾的屬性將在不久的將來進行調整。" : "The attributes of the skills, weapons, back-items would be tuned for game balancing in the near future.",["raikrealplan","panel","waringTxt"],this.isZh ? "針對遊戲平衡，技能、武器和背部裝飾的屬性將在不久的將來進行調整。" : "The attributes of the skills, weapons, back-items would be tuned for game balancing in the near future."
         ,["bluerealplan","panel","waringTxt"],this.isZh ? "針對遊戲平衡，技能、武器和背部裝飾的屬性將在不久的將來進行調整。" : "The attributes of the skills, weapons, back-items would be tuned for game balancing in the near future.",["greenrealplan","panel","waringTxt"],this.isZh ? "針對遊戲平衡，技能、武器和背部裝飾的屬性將在不久的將來進行調整。" : "The attributes of the skills, weapons, back-items would be tuned for game balancing in the near future."];
         this.panelContent.arrB = [["redrealplan","panel","battlebtn"],this.gotoKageBattle,this.isZh ? "戰鬥" : "Battle",true,["yellowrealplan","panel","battlebtn"],this.gotoKageBattle,this.isZh ? "戰鬥" : "Battle",true,["raikrealplan","panel","battlebtn"],this.gotoKageBattle,this.isZh ? "戰鬥" : "Battle",true,["bluerealplan","panel","battlebtn"],this.gotoKageBattle,this.isZh ? "戰鬥" : "Battle",true,["greenrealplan","panel","battlebtn"],this.gotoKageBattle,this.isZh ? "戰鬥" : "Battle",true,["ninecup_icon"],this.showPopup,this.isZh ? "每日轉轉杯" : "Daily Cup Game",true,["storyLineBtn"],this.showPopup,this.isZh ? "Coming soon" : "Coming soon",false,["storymoveBtn"],this.showPopup,this.isZh ? "故事" : "Story",true,["ninecloth_icon"],this.showPopup,this.isZh ? "週年贈禮" : "Anniversary Gift",true,["ninejan_icon"],this.showPopup,this.isZh ? "剪刀石頭布" : "Janken Mini-game",true,["nineboss_icon"],this.showPopup,this.isZh ? "天狗哥布林" : "Tengu Goblin",true,["ninebuycloth_icon"],this.showPopup,this.isZh ? "村長套裝" : "Kage Uniform"
         ,true,["List_1"],this.showPopup,this.isKageLearned(1) ? this.learnedLabel() : "",true,["List_2"],this.showPopup,this.isKageLearned(2) ? this.learnedLabel() : "",true,["List_3"],this.showPopup,this.isKageLearned(3) ? this.learnedLabel() : "",true,["List_4"],this.showPopup,this.isKageLearned(4) ? this.learnedLabel() : "",true,["List_5"],this.showPopup,this.isKageLearned(5) ? this.learnedLabel() : "",true,["redplan","panel","ticket_3Btn"],this.selectKage,this.isZh ? "拜師" : "Follow",!this.isKageLearned(3),["yellowplan","panel","ticket_1Btn"],this.selectKage,this.isZh ? "拜師" : "Follow",!this.isKageLearned(1),["raikplan","panel","ticket_2Btn"],this.selectKage,this.isZh ? "拜師" : "Follow",!this.isKageLearned(2),["blueplan","panel","ticket_4Btn"],this.selectKage,this.isZh ? "拜師" : "Follow",!this.isKageLearned(4),["greenplan","panel","ticket_5Btn"],this.selectKage,this.isZh ? "拜師" : "Follow",!this.isKageLearned(5)];
         this.panelContent.arrC = [["btnClose"],this.hidePopupAndBack,true,["yellowplan","panel","btnClose"],this.hidePopup,true,["raikplan","panel","btnClose"],this.hidePopup,true,["redplan","panel","btnClose"],this.hidePopup,true,["blueplan","panel","btnClose"],this.hidePopup,true,["greenplan","panel","btnClose"],this.hidePopup,true,["redrealplan","panel","btnClose"],this.hidePopupAndBack,true,["yellowrealplan","panel","btnClose"],this.hidePopupAndBack,true,["raikrealplan","panel","btnClose"],this.hidePopupAndBack,true,["bluerealplan","panel","btnClose"],this.hidePopupAndBack,true,["greenrealplan","panel","btnClose"],this.hidePopupAndBack,true];
         this.panelContent.arrE = [["zh"],this.isZh,["en"],!this.isZh,["warnzh"],this.isZh,["waringeng"],!this.isZh,["tittleen"],!this.isZh,["tittlezh"],this.isZh,["List_1","namezh"],this.isZh,["List_1","nameen"],!this.isZh,["List_2","namezh"],this.isZh,["List_2","nameen"],!this.isZh,["List_3","namezh"],this.isZh,["List_3","nameen"],!this.isZh,["List_4","namezh"],this.isZh,["List_4","nameen"],!this.isZh,["List_5","namezh"],this.isZh,["List_5","nameen"],!this.isZh,["yellowplan","panel","storyzh"],this.isZh,["yellowplan","panel","storyen"],!this.isZh,["yellowplan","panel","nothing","namezh"],this.isZh,["yellowplan","panel","nothing","nameen"],!this.isZh,["raikplan","panel","storyzh"],this.isZh,["raikplan","panel","storyen"],!this.isZh,["raikplan","panel","nothing","namezh"],this.isZh,["raikplan","panel","nothing","nameen"],!this.isZh,["redplan","panel","storyzh"],this.isZh,["redplan","panel","storyen"],!this.isZh,["redplan","panel","nothing","namezh"],this.isZh,["redplan","panel","nothing","nameen"]
         ,!this.isZh,["blueplan","panel","storyzh"],this.isZh,["blueplan","panel","storyen"],!this.isZh,["blueplan","panel","nothing","namezh"],this.isZh,["blueplan","panel","nothing","nameen"],!this.isZh,["greenplan","panel","storyzh"],this.isZh,["greenplan","panel","storyen"],!this.isZh,["greenplan","panel","nothing","namezh"],this.isZh,["greenplan","panel","nothing","nameen"],!this.isZh];
         this.panelContent.arrD = [["List_1"],!this.isKageLearned(1),["List_2"],!this.isKageLearned(2),["List_3"],!this.isKageLearned(3),["List_4"],!this.isKageLearned(4),["List_5"],!this.isKageLearned(5)];
         this.panelContent.arrE.push(["List_1","learnedLabel"],this.isKageLearned(1),["List_2","learnedLabel"],this.isKageLearned(2),["List_3","learnedLabel"],this.isKageLearned(3),["List_4","learnedLabel"],this.isKageLearned(4),["List_5","learnedLabel"],this.isKageLearned(5));
         this.panelContent.arrF = [];
         var _loc4_:Boolean = true;
         var _loc5_:Boolean = true;
         var _loc6_:Boolean = true;
         var _loc7_:Boolean = true;
         var _loc8_:Boolean = true;
         if(this.teacher == 3)
         {
            this.panelContent.arrB.push(["redrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "檢視" : "View",false);
            _loc1_ = 0;
            while(_loc1_ < this.mission.length)
            {
               if(_loc1_ == 0)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               }
               else if(_loc1_ == 1 || _loc1_ == 2)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[0].claim_status == 2);
               }
               else if(_loc1_ == 3)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[1].claim_status == 2 && this.realmission[2].claim_status == 2);
               }
               else if(_loc1_ == 4 || _loc1_ == 5)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[3].claim_status == 2);
               }
               else if(_loc1_ == 6)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[4].claim_status == 2 && this.realmission[5].claim_status == 2);
               }
               else if(_loc1_ == 7 || _loc1_ == 8)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[6].claim_status == 2);
               }
               else if(_loc1_ == 9)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[7].claim_status == 2 && this.realmission[8].claim_status == 2);
               }
               else if(_loc1_ == 10 || _loc1_ == 11)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[9].claim_status == 2);
               }
               else if(_loc1_ == 12)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[10].claim_status == 2 && this.realmission[11].claim_status == 2);
               }
               else if(_loc1_ == 13)
               {
                  this.panelContent.arrB.push(["redrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[12].claim_status == 2);
               }
               this.panelContent.arrE.push(["redrealplan","panel","mission_" + _loc1_],this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               if(_loc1_ < 14)
               {
                  if(this.realmission[_loc1_].claim_status == 2)
                  {
                     this.panelContent.arrE.push(["redrealplan","panel","skill_" + _loc1_,"tickMC"],true);
                  }
                  else
                  {
                     this.panelContent.arrE.push(["redrealplan","panel","skill_" + _loc1_,"tickMC"],false);
                  }
                  this.panelContent.arrE.push(["redrealplan","panel","skill_" + _loc1_,"light"],false);
               }
               if(this.setmission > -1 && this.setmission < 14)
               {
                  this.panelContent.arrE.push(["redrealplan","panel","skill_" + this.setmission,"light"],true);
               }
               _loc1_++;
            }
            if(this.setmission == -1)
            {
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem0"],false);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem1"],false);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem2"],false);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem3"],false);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem4"],false);
               _loc4_ = false;
            }
            else
            {
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem0"],this.realmission[this.setmission].target.item_1126 != null);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem1"],this.realmission[this.setmission].target.item_1127 != null);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem2"],this.realmission[this.setmission].target.item_1128 != null);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem3"],this.realmission[this.setmission].target.item_1129 != null);
               this.panelContent.arrE.push(["redrealplan","panel","rewardItem4"],this.realmission[this.setmission].target.item_1130 != null);
            }
            if(this.cansee == true)
            {
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  this.mc["redrealplan"]["panel"]["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  this.mc["redrealplan"]["panel"]["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(this.mc["redrealplan"]["panel"]["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1126 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1126");
               this.mc["redrealplan"]["panel"]["rewardItem0"]["holder"].addChild(this.iconData.mc);
               this.mc["redrealplan"]["panel"]["rewardItem0"]["txt"].text = Central.main.toolkit.getItemCount("item1126") + "/" + this.realmission[this.setmission].target.item_1126;
               Central.main.showDynamicTooltip(this.mc["redrealplan"]["panel"]["rewardItem0"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1126") >= this.realmission[this.setmission].target.item_1126)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1127 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1127");
               this.mc["redrealplan"]["panel"]["rewardItem1"]["holder"].addChild(this.iconData.mc);
               this.mc["redrealplan"]["panel"]["rewardItem1"]["txt"].text = Central.main.toolkit.getItemCount("item1127") + "/" + this.realmission[this.setmission].target.item_1127;
               Central.main.showDynamicTooltip(this.mc["redrealplan"]["panel"]["rewardItem1"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1127") >= this.realmission[this.setmission].target.item_1127)
               {
                  _loc5_ = true;
               }
               else
               {
                  _loc5_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1128 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1128");
               this.mc["redrealplan"]["panel"]["rewardItem2"]["holder"].addChild(this.iconData.mc);
               this.mc["redrealplan"]["panel"]["rewardItem2"]["txt"].text = Central.main.toolkit.getItemCount("item1128") + "/" + this.realmission[this.setmission].target.item_1128;
               Central.main.showDynamicTooltip(this.mc["redrealplan"]["panel"]["rewardItem2"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1128") >= this.realmission[this.setmission].target.item_1128)
               {
                  _loc6_ = true;
               }
               else
               {
                  _loc6_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1129 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1129");
               this.mc["redrealplan"]["panel"]["rewardItem3"]["holder"].addChild(this.iconData.mc);
               this.mc["redrealplan"]["panel"]["rewardItem3"]["txt"].text = Central.main.toolkit.getItemCount("item1129") + "/" + this.realmission[this.setmission].target.item_1129;
               Central.main.showDynamicTooltip(this.mc["redrealplan"]["panel"]["rewardItem3"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1129") >= this.realmission[this.setmission].target.item_1129)
               {
                  _loc7_ = true;
               }
               else
               {
                  _loc7_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1130 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1130");
               this.mc["redrealplan"]["panel"]["rewardItem4"]["holder"].addChild(this.iconData.mc);
               this.mc["redrealplan"]["panel"]["rewardItem4"]["txt"].text = Central.main.toolkit.getItemCount("item1130") + "/" + this.realmission[this.setmission].target.item_1130;
               Central.main.showDynamicTooltip(this.mc["redrealplan"]["panel"]["rewardItem4"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1130") >= this.realmission[this.setmission].target.item_1130)
               {
                  _loc8_ = true;
               }
               else
               {
                  _loc8_ = false;
               }
            }
            if(_loc4_ == true && _loc5_ == true && _loc6_ == true && _loc7_ == true && _loc8_ == true)
            {
               this.panelContent.arrB.push(["redrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",true);
            }
            else
            {
               this.panelContent.arrB.push(["redrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",false);
            }
         }
         if(this.teacher == 1)
         {
            this.panelContent.arrB.push(["yellowrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "檢視" : "View",false);
            _loc1_ = 0;
            while(_loc1_ < this.mission.length)
            {
               if(_loc1_ == 0)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               }
               else if(_loc1_ == 1 || _loc1_ == 2)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[0].claim_status == 2);
               }
               else if(_loc1_ == 3)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[1].claim_status == 2 && this.realmission[2].claim_status == 2);
               }
               else if(_loc1_ == 4 || _loc1_ == 5)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[3].claim_status == 2);
               }
               else if(_loc1_ == 6)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[4].claim_status == 2 && this.realmission[5].claim_status == 2);
               }
               else if(_loc1_ == 7 || _loc1_ == 8)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[6].claim_status == 2);
               }
               else if(_loc1_ == 9)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[7].claim_status == 2 && this.realmission[8].claim_status == 2);
               }
               else if(_loc1_ == 10 || _loc1_ == 11)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[9].claim_status == 2);
               }
               else if(_loc1_ == 12)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[10].claim_status == 2 && this.realmission[11].claim_status == 2);
               }
               else if(_loc1_ == 13)
               {
                  this.panelContent.arrB.push(["yellowrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[12].claim_status == 2);
               }
               this.panelContent.arrE.push(["yellowrealplan","panel","mission_" + _loc1_],this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               if(_loc1_ < 14)
               {
                  if(this.realmission[_loc1_].claim_status == 2)
                  {
                     this.panelContent.arrE.push(["yellowrealplan","panel","skill_" + _loc1_,"tickMC"],true);
                  }
                  else
                  {
                     this.panelContent.arrE.push(["yellowrealplan","panel","skill_" + _loc1_,"tickMC"],false);
                  }
                  this.panelContent.arrE.push(["yellowrealplan","panel","skill_" + _loc1_,"light"],false);
               }
               if(this.setmission > -1 && this.setmission < 14)
               {
                  this.panelContent.arrE.push(["yellowrealplan","panel","skill_" + this.setmission,"light"],true);
               }
               _loc1_++;
            }
            if(this.setmission == -1)
            {
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem0"],false);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem1"],false);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem2"],false);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem3"],false);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem4"],false);
               _loc5_ = false;
            }
            else
            {
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem0"],this.realmission[this.setmission].target.item_1126 != null);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem1"],this.realmission[this.setmission].target.item_1127 != null);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem2"],this.realmission[this.setmission].target.item_1128 != null);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem3"],this.realmission[this.setmission].target.item_1129 != null);
               this.panelContent.arrE.push(["yellowrealplan","panel","rewardItem4"],this.realmission[this.setmission].target.item_1130 != null);
            }
            if(this.cansee == true)
            {
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  this.mc["yellowrealplan"]["panel"]["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  this.mc["yellowrealplan"]["panel"]["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(this.mc["yellowrealplan"]["panel"]["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1126 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1126");
               this.mc["yellowrealplan"]["panel"]["rewardItem0"]["holder"].addChild(this.iconData.mc);
               this.mc["yellowrealplan"]["panel"]["rewardItem0"]["txt"].text = Central.main.toolkit.getItemCount("item1126") + "/" + this.realmission[this.setmission].target.item_1126;
               Central.main.showDynamicTooltip(this.mc["yellowrealplan"]["panel"]["rewardItem0"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1126") >= this.realmission[this.setmission].target.item_1126)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1127 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1127");
               this.mc["yellowrealplan"]["panel"]["rewardItem1"]["holder"].addChild(this.iconData.mc);
               this.mc["yellowrealplan"]["panel"]["rewardItem1"]["txt"].text = Central.main.toolkit.getItemCount("item1127") + "/" + this.realmission[this.setmission].target.item_1127;
               Central.main.showDynamicTooltip(this.mc["yellowrealplan"]["panel"]["rewardItem1"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1127") >= this.realmission[this.setmission].target.item_1127)
               {
                  _loc5_ = true;
               }
               else
               {
                  _loc5_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1128 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1128");
               this.mc["yellowrealplan"]["panel"]["rewardItem2"]["holder"].addChild(this.iconData.mc);
               this.mc["yellowrealplan"]["panel"]["rewardItem2"]["txt"].text = Central.main.toolkit.getItemCount("item1128") + "/" + this.realmission[this.setmission].target.item_1128;
               Central.main.showDynamicTooltip(this.mc["yellowrealplan"]["panel"]["rewardItem2"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1128") >= this.realmission[this.setmission].target.item_1128)
               {
                  _loc6_ = true;
               }
               else
               {
                  _loc6_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1129 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1129");
               this.mc["yellowrealplan"]["panel"]["rewardItem3"]["holder"].addChild(this.iconData.mc);
               this.mc["yellowrealplan"]["panel"]["rewardItem3"]["txt"].text = Central.main.toolkit.getItemCount("item1129") + "/" + this.realmission[this.setmission].target.item_1129;
               Central.main.showDynamicTooltip(this.mc["yellowrealplan"]["panel"]["rewardItem3"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1129") >= this.realmission[this.setmission].target.item_1129)
               {
                  _loc7_ = true;
               }
               else
               {
                  _loc7_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1130 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1130");
               this.mc["yellowrealplan"]["panel"]["rewardItem4"]["holder"].addChild(this.iconData.mc);
               this.mc["yellowrealplan"]["panel"]["rewardItem4"]["txt"].text = Central.main.toolkit.getItemCount("item1130") + "/" + this.realmission[this.setmission].target.item_1130;
               Central.main.showDynamicTooltip(this.mc["yellowrealplan"]["panel"]["rewardItem4"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1130") >= this.realmission[this.setmission].target.item_1130)
               {
                  _loc8_ = true;
               }
               else
               {
                  _loc8_ = false;
               }
            }
            if(_loc4_ == true && _loc5_ == true && _loc6_ == true && _loc7_ == true && _loc8_ == true)
            {
               this.panelContent.arrB.push(["yellowrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",true);
            }
            else
            {
               this.panelContent.arrB.push(["yellowrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",false);
            }
         }
         if(this.teacher == 2)
         {
            this.panelContent.arrB.push(["raikrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "檢視" : "View",false);
            _loc1_ = 0;
            while(_loc1_ < this.mission.length)
            {
               if(_loc1_ == 0)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               }
               else if(_loc1_ == 1 || _loc1_ == 2)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[0].claim_status == 2);
               }
               else if(_loc1_ == 3)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[1].claim_status == 2 && this.realmission[2].claim_status == 2);
               }
               else if(_loc1_ == 4 || _loc1_ == 5)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[3].claim_status == 2);
               }
               else if(_loc1_ == 6)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[4].claim_status == 2 && this.realmission[5].claim_status == 2);
               }
               else if(_loc1_ == 7 || _loc1_ == 8)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[6].claim_status == 2);
               }
               else if(_loc1_ == 9)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[7].claim_status == 2 && this.realmission[8].claim_status == 2);
               }
               else if(_loc1_ == 10 || _loc1_ == 11)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[9].claim_status == 2);
               }
               else if(_loc1_ == 12)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[10].claim_status == 2 && this.realmission[11].claim_status == 2);
               }
               else if(_loc1_ == 13)
               {
                  this.panelContent.arrB.push(["raikrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[12].claim_status == 2);
               }
               this.panelContent.arrE.push(["raikrealplan","panel","mission_" + _loc1_],this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               if(_loc1_ < 14)
               {
                  if(this.realmission[_loc1_].claim_status == 2)
                  {
                     this.panelContent.arrE.push(["raikrealplan","panel","skill_" + _loc1_,"tickMC"],true);
                  }
                  else
                  {
                     this.panelContent.arrE.push(["raikrealplan","panel","skill_" + _loc1_,"tickMC"],false);
                  }
                  this.panelContent.arrE.push(["raikrealplan","panel","skill_" + _loc1_,"light"],false);
               }
               if(this.setmission > -1 && this.setmission < 14)
               {
                  this.panelContent.arrE.push(["raikrealplan","panel","skill_" + this.setmission,"light"],true);
               }
               _loc1_++;
            }
            if(this.setmission == -1)
            {
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem0"],false);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem1"],false);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem2"],false);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem3"],false);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem4"],false);
               _loc6_ = false;
            }
            else
            {
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem0"],this.realmission[this.setmission].target.item_1126 != null);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem1"],this.realmission[this.setmission].target.item_1127 != null);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem2"],this.realmission[this.setmission].target.item_1128 != null);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem3"],this.realmission[this.setmission].target.item_1129 != null);
               this.panelContent.arrE.push(["raikrealplan","panel","rewardItem4"],this.realmission[this.setmission].target.item_1130 != null);
            }
            if(this.cansee == true)
            {
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  this.mc["raikrealplan"]["panel"]["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  this.mc["raikrealplan"]["panel"]["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(this.mc["raikrealplan"]["panel"]["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1126 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1126");
               this.mc["raikrealplan"]["panel"]["rewardItem0"]["holder"].addChild(this.iconData.mc);
               this.mc["raikrealplan"]["panel"]["rewardItem0"]["txt"].text = Central.main.toolkit.getItemCount("item1126") + "/" + this.realmission[this.setmission].target.item_1126;
               Central.main.showDynamicTooltip(this.mc["raikrealplan"]["panel"]["rewardItem0"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1126") >= this.realmission[this.setmission].target.item_1126)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1127 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1127");
               this.mc["raikrealplan"]["panel"]["rewardItem1"]["holder"].addChild(this.iconData.mc);
               this.mc["raikrealplan"]["panel"]["rewardItem1"]["txt"].text = Central.main.toolkit.getItemCount("item1127") + "/" + this.realmission[this.setmission].target.item_1127;
               Central.main.showDynamicTooltip(this.mc["raikrealplan"]["panel"]["rewardItem1"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1127") >= this.realmission[this.setmission].target.item_1127)
               {
                  _loc5_ = true;
               }
               else
               {
                  _loc5_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1128 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1128");
               this.mc["raikrealplan"]["panel"]["rewardItem2"]["holder"].addChild(this.iconData.mc);
               this.mc["raikrealplan"]["panel"]["rewardItem2"]["txt"].text = Central.main.toolkit.getItemCount("item1128") + "/" + this.realmission[this.setmission].target.item_1128;
               Central.main.showDynamicTooltip(this.mc["raikrealplan"]["panel"]["rewardItem2"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1128") >= this.realmission[this.setmission].target.item_1128)
               {
                  _loc6_ = true;
               }
               else
               {
                  _loc6_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1129 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1129");
               this.mc["raikrealplan"]["panel"]["rewardItem3"]["holder"].addChild(this.iconData.mc);
               this.mc["raikrealplan"]["panel"]["rewardItem3"]["txt"].text = Central.main.toolkit.getItemCount("item1129") + "/" + this.realmission[this.setmission].target.item_1129;
               Central.main.showDynamicTooltip(this.mc["raikrealplan"]["panel"]["rewardItem3"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1129") >= this.realmission[this.setmission].target.item_1129)
               {
                  _loc7_ = true;
               }
               else
               {
                  _loc7_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1130 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1130");
               this.mc["raikrealplan"]["panel"]["rewardItem4"]["holder"].addChild(this.iconData.mc);
               this.mc["raikrealplan"]["panel"]["rewardItem4"]["txt"].text = Central.main.toolkit.getItemCount("item1130") + "/" + this.realmission[this.setmission].target.item_1130;
               Central.main.showDynamicTooltip(this.mc["raikrealplan"]["panel"]["rewardItem4"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1130") >= this.realmission[this.setmission].target.item_1130)
               {
                  _loc8_ = true;
               }
               else
               {
                  _loc8_ = false;
               }
            }
            if(_loc4_ == true && _loc5_ == true && _loc6_ == true && _loc7_ == true && _loc8_ == true)
            {
               this.panelContent.arrB.push(["raikrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",true);
            }
            else
            {
               this.panelContent.arrB.push(["raikrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",false);
            }
         }
         if(this.teacher == 4)
         {
            this.panelContent.arrB.push(["bluerealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "檢視" : "View",false);
            _loc1_ = 0;
            while(_loc1_ < this.mission.length)
            {
               if(_loc1_ == 0)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               }
               else if(_loc1_ == 1 || _loc1_ == 2)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[0].claim_status == 2);
               }
               else if(_loc1_ == 3)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[1].claim_status == 2 && this.realmission[2].claim_status == 2);
               }
               else if(_loc1_ == 4 || _loc1_ == 5)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[3].claim_status == 2);
               }
               else if(_loc1_ == 6)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[4].claim_status == 2 && this.realmission[5].claim_status == 2);
               }
               else if(_loc1_ == 7 || _loc1_ == 8)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[6].claim_status == 2);
               }
               else if(_loc1_ == 9)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[7].claim_status == 2 && this.realmission[8].claim_status == 2);
               }
               else if(_loc1_ == 10 || _loc1_ == 11)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[9].claim_status == 2);
               }
               else if(_loc1_ == 12)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[10].claim_status == 2 && this.realmission[11].claim_status == 2);
               }
               else if(_loc1_ == 13)
               {
                  this.panelContent.arrB.push(["bluerealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[12].claim_status == 2);
               }
               this.panelContent.arrE.push(["bluerealplan","panel","mission_" + _loc1_],this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               if(_loc1_ < 14)
               {
                  if(this.realmission[_loc1_].claim_status == 2)
                  {
                     this.panelContent.arrE.push(["bluerealplan","panel","skill_" + _loc1_,"tickMC"],true);
                  }
                  else
                  {
                     this.panelContent.arrE.push(["bluerealplan","panel","skill_" + _loc1_,"tickMC"],false);
                  }
                  this.panelContent.arrE.push(["bluerealplan","panel","skill_" + _loc1_,"light"],false);
               }
               if(this.setmission > -1 && this.setmission < 14)
               {
                  this.panelContent.arrE.push(["bluerealplan","panel","skill_" + this.setmission,"light"],true);
               }
               _loc1_++;
            }
            if(this.setmission == -1)
            {
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem0"],false);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem1"],false);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem2"],false);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem3"],false);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem4"],false);
               _loc7_ = false;
            }
            else
            {
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem0"],this.realmission[this.setmission].target.item_1126 != null);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem1"],this.realmission[this.setmission].target.item_1127 != null);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem2"],this.realmission[this.setmission].target.item_1128 != null);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem3"],this.realmission[this.setmission].target.item_1129 != null);
               this.panelContent.arrE.push(["bluerealplan","panel","rewardItem4"],this.realmission[this.setmission].target.item_1130 != null);
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1126 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1126");
               this.mc["bluerealplan"]["panel"]["rewardItem0"]["holder"].addChild(this.iconData.mc);
               this.mc["bluerealplan"]["panel"]["rewardItem0"]["txt"].text = this.realmission[this.setmission].target.item_1126;
               Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["rewardItem0"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1126") >= this.realmission[this.setmission].target.item_1126)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = false;
               }
            }
            if(this.cansee == true)
            {
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  this.mc["bluerealplan"]["panel"]["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  this.mc["bluerealplan"]["panel"]["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1126 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1126");
               this.mc["bluerealplan"]["panel"]["rewardItem0"]["holder"].addChild(this.iconData.mc);
               this.mc["bluerealplan"]["panel"]["rewardItem0"]["txt"].text = Central.main.toolkit.getItemCount("item1126") + "/" + this.realmission[this.setmission].target.item_1126;
               Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["rewardItem0"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1126") >= this.realmission[this.setmission].target.item_1126)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1127 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1127");
               this.mc["bluerealplan"]["panel"]["rewardItem1"]["holder"].addChild(this.iconData.mc);
               this.mc["bluerealplan"]["panel"]["rewardItem1"]["txt"].text = Central.main.toolkit.getItemCount("item1127") + "/" + this.realmission[this.setmission].target.item_1127;
               Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["rewardItem1"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1127") >= this.realmission[this.setmission].target.item_1127)
               {
                  _loc5_ = true;
               }
               else
               {
                  _loc5_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1128 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1128");
               this.mc["bluerealplan"]["panel"]["rewardItem2"]["holder"].addChild(this.iconData.mc);
               this.mc["bluerealplan"]["panel"]["rewardItem2"]["txt"].text = Central.main.toolkit.getItemCount("item1128") + "/" + this.realmission[this.setmission].target.item_1128;
               Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["rewardItem2"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1128") >= this.realmission[this.setmission].target.item_1128)
               {
                  _loc6_ = true;
               }
               else
               {
                  _loc6_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1129 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1129");
               this.mc["bluerealplan"]["panel"]["rewardItem3"]["holder"].addChild(this.iconData.mc);
               this.mc["bluerealplan"]["panel"]["rewardItem3"]["txt"].text = Central.main.toolkit.getItemCount("item1129") + "/" + this.realmission[this.setmission].target.item_1129;
               Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["rewardItem3"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1129") >= this.realmission[this.setmission].target.item_1129)
               {
                  _loc7_ = true;
               }
               else
               {
                  _loc7_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1130 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1130");
               this.mc["bluerealplan"]["panel"]["rewardItem4"]["holder"].addChild(this.iconData.mc);
               this.mc["bluerealplan"]["panel"]["rewardItem4"]["txt"].text = Central.main.toolkit.getItemCount("item1130") + "/" + this.realmission[this.setmission].target.item_1130;
               Central.main.showDynamicTooltip(this.mc["bluerealplan"]["panel"]["rewardItem4"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1130") >= this.realmission[this.setmission].target.item_1130)
               {
                  _loc8_ = true;
               }
               else
               {
                  _loc8_ = false;
               }
            }
            if(_loc4_ == true && _loc5_ == true && _loc6_ == true && _loc7_ == true && _loc8_ == true)
            {
               this.panelContent.arrB.push(["bluerealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",true);
            }
            else
            {
               this.panelContent.arrB.push(["bluerealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",false);
            }
         }
         if(this.teacher == 5)
         {
            this.panelContent.arrB.push(["greenrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "檢視" : "View",false);
            _loc1_ = 0;
            while(_loc1_ < this.mission.length)
            {
               if(_loc1_ == 0)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               }
               else if(_loc1_ == 1 || _loc1_ == 2)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[0].claim_status == 2);
               }
               else if(_loc1_ == 3)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[1].claim_status == 2 && this.realmission[2].claim_status == 2);
               }
               else if(_loc1_ == 4 || _loc1_ == 5)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[3].claim_status == 2);
               }
               else if(_loc1_ == 6)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[4].claim_status == 2 && this.realmission[5].claim_status == 2);
               }
               else if(_loc1_ == 7 || _loc1_ == 8)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[6].claim_status == 2);
               }
               else if(_loc1_ == 9)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[7].claim_status == 2 && this.realmission[8].claim_status == 2);
               }
               else if(_loc1_ == 10 || _loc1_ == 11)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[9].claim_status == 2);
               }
               else if(_loc1_ == 12)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[10].claim_status == 2 && this.realmission[11].claim_status == 2);
               }
               else if(_loc1_ == 13)
               {
                  this.panelContent.arrB.push(["greenrealplan","panel","mission_" + _loc1_],this.showmission,this.isZh ? "檢視" : "View",(this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1) && this.realmission[12].claim_status == 2);
               }
               this.panelContent.arrE.push(["greenrealplan","panel","mission_" + _loc1_],this.realmission[_loc1_].claim_status == 0 || this.realmission[_loc1_].claim_status == 1);
               if(_loc1_ < 14)
               {
                  if(this.realmission[_loc1_].claim_status == 2)
                  {
                     this.panelContent.arrE.push(["greenrealplan","panel","skill_" + _loc1_,"tickMC"],true);
                  }
                  else
                  {
                     this.panelContent.arrE.push(["greenrealplan","panel","skill_" + _loc1_,"tickMC"],false);
                  }
                  this.panelContent.arrE.push(["greenrealplan","panel","skill_" + _loc1_,"light"],false);
               }
               if(this.setmission > -1 && this.setmission < 14)
               {
                  this.panelContent.arrE.push(["greenrealplan","panel","skill_" + this.setmission,"light"],true);
               }
               _loc1_++;
            }
            if(this.setmission == -1)
            {
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem0"],false);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem1"],false);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem2"],false);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem3"],false);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem4"],false);
               _loc8_ = false;
            }
            else
            {
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem0"],this.realmission[this.setmission].target.item_1126 != null);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem1"],this.realmission[this.setmission].target.item_1127 != null);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem2"],this.realmission[this.setmission].target.item_1128 != null);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem3"],this.realmission[this.setmission].target.item_1129 != null);
               this.panelContent.arrE.push(["greenrealplan","panel","rewardItem4"],this.realmission[this.setmission].target.item_1130 != null);
            }
            if(this.cansee == true)
            {
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  this.mc["greenrealplan"]["panel"]["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  this.mc["greenrealplan"]["panel"]["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(this.mc["greenrealplan"]["panel"]["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1126 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1126");
               this.mc["greenrealplan"]["panel"]["rewardItem0"]["holder"].addChild(this.iconData.mc);
               this.mc["greenrealplan"]["panel"]["rewardItem0"]["txt"].text = Central.main.toolkit.getItemCount("item1126") + "/" + this.realmission[this.setmission].target.item_1126;
               Central.main.showDynamicTooltip(this.mc["greenrealplan"]["panel"]["rewardItem0"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1126") >= this.realmission[this.setmission].target.item_1126)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1127 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1127");
               this.mc["greenrealplan"]["panel"]["rewardItem1"]["holder"].addChild(this.iconData.mc);
               this.mc["greenrealplan"]["panel"]["rewardItem1"]["txt"].text = Central.main.toolkit.getItemCount("item1127") + "/" + this.realmission[this.setmission].target.item_1127;
               Central.main.showDynamicTooltip(this.mc["greenrealplan"]["panel"]["rewardItem1"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1127") >= this.realmission[this.setmission].target.item_1127)
               {
                  _loc5_ = true;
               }
               else
               {
                  _loc5_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1128 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1128");
               this.mc["greenrealplan"]["panel"]["rewardItem2"]["holder"].addChild(this.iconData.mc);
               this.mc["greenrealplan"]["panel"]["rewardItem2"]["txt"].text = Central.main.toolkit.getItemCount("item1128") + "/" + this.realmission[this.setmission].target.item_1128;
               Central.main.showDynamicTooltip(this.mc["greenrealplan"]["panel"]["rewardItem2"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1128") >= this.realmission[this.setmission].target.item_1128)
               {
                  _loc6_ = true;
               }
               else
               {
                  _loc6_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1129 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1129");
               this.mc["greenrealplan"]["panel"]["rewardItem3"]["holder"].addChild(this.iconData.mc);
               this.mc["greenrealplan"]["panel"]["rewardItem3"]["txt"].text = Central.main.toolkit.getItemCount("item1129") + "/" + this.realmission[this.setmission].target.item_1129;
               Central.main.showDynamicTooltip(this.mc["greenrealplan"]["panel"]["rewardItem3"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1129") >= this.realmission[this.setmission].target.item_1129)
               {
                  _loc7_ = true;
               }
               else
               {
                  _loc7_ = false;
               }
            }
            if(this.setmission != -1 && this.realmission[this.setmission].target.item_1130 != null)
            {
               this.iconData = Central.main.toolkit.getDisplayData("item1130");
               this.mc["greenrealplan"]["panel"]["rewardItem4"]["holder"].addChild(this.iconData.mc);
               this.mc["greenrealplan"]["panel"]["rewardItem4"]["txt"].text = Central.main.toolkit.getItemCount("item1130") + "/" + this.realmission[this.setmission].target.item_1130;
               Central.main.showDynamicTooltip(this.mc["greenrealplan"]["panel"]["rewardItem4"],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
               if(Central.main.toolkit.getItemCount("item1130") >= this.realmission[this.setmission].target.item_1130)
               {
                  _loc8_ = true;
               }
               else
               {
                  _loc8_ = false;
               }
            }
            if(_loc4_ == true && _loc5_ == true && _loc6_ == true && _loc7_ == true && _loc8_ == true)
            {
               this.panelContent.arrB.push(["greenrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",true);
            }
            else
            {
               this.panelContent.arrB.push(["greenrealplan","panel","missionclaim"],this.missionclaim,this.isZh ? "領取" : "Claim",false);
            }
         }
      }
      
      private function gotoKageBattle(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("kage_battle");
      }
      
      private function gotoMaterialHouse(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("material_house");
      }
      
      public function onExit() : void
      {
         Central.main.removeEventPopupPanel();
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.kageMissionStatus",[Central.main.account.getAccountSessionKey()],this.showResponseFunction);
      }
      
      private function showResponseFunction(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(param1.taken_kaga != null)
            {
               this.learnedKage = param1.taken_kaga;
            }
            else if(param1.learned_kaga != null)
            {
               this.learnedKage = param1.learned_kaga;
            }
            else
            {
               this.learnedKage = [];
            }
            if(param1.kage != null && param1.completed == true)
            {
               Central.panel.getInstance().hide(this);
               Central.main.loadPopupPanel("kageskill_package","ninjasaga.linkage.kageskillpanel");
               return;
            }
            this["panel"].gotoAndPlay(Timeline.SHOW);
            if(param1.kage != null)
            {
               this.mission = param1.mission;
               if(param1.kage == "f1")
               {
                  this.teacher = 3;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = param1.mission[_loc2_].mission_id.split("f");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = param1.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "e1")
               {
                  this.teacher = 1;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("e");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "l1")
               {
                  this.teacher = 2;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("l");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "wa1")
               {
                  this.teacher = 4;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("wa");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "wi1")
               {
                  this.teacher = 5;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("wi");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
            }
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         this.mc = param1["panel"];
         if(Capabilities.playerType == "Desktop" || Capabilities.playerType == "Mobile")
         {
            this.mc.scaleY = 0.8;
         }
         if(this.teacher == 3)
         {
            this.mc["redrealplan"].gotoAndPlay(Timeline.SHOW);
         }
         else if(this.teacher == 1)
         {
            this.mc["yellowrealplan"].gotoAndPlay(Timeline.SHOW);
         }
         else if(this.teacher == 2)
         {
            this.mc["raikrealplan"].gotoAndPlay(Timeline.SHOW);
         }
         else if(this.teacher == 4)
         {
            this.mc["bluerealplan"].gotoAndPlay(Timeline.SHOW);
         }
         else if(this.teacher == 5)
         {
            this.mc["greenrealplan"].gotoAndPlay(Timeline.SHOW);
         }
         this.loadPanelContent();
      }
      
      private function learnedLabel() : String
      {
         return this.isZh ? "（已拜師）" : " (Learned)";
      }
      
      private function isKageLearned(param1:int) : Boolean
      {
         var _loc2_:int = 0;
         if(param1 < 1 || param1 >= this.kagePrefix.length)
         {
            return false;
         }
         _loc2_ = 0;
         while(_loc2_ < this.learnedKage.length)
         {
            if(String(this.learnedKage[_loc2_]) == this.kagePrefix[param1])
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      private function claimInvType() : String
      {
         var _loc1_:String = "";
         var _loc2_:String = "";
         if(this.setmission > -1 && this.realmission[this.setmission] != null && this.realmission[this.setmission].reward != null)
         {
            _loc1_ = String(this.realmission[this.setmission].reward[0]);
         }
         switch(_loc1_.split("_")[0])
         {
            case "wpn":
               return "wpn";
            case "back":
               return "back";
            case "set":
               return "set";
            case "item":
               _loc2_ = _loc1_.split("_")[0] + _loc1_.split("_")[1];
               if(Central.main.ITEM_DATA.containsKey(_loc2_))
               {
                  return "item";
               }
               if(Central.main.ESSENCE_DATA.containsKey(_loc2_))
               {
                  return "essence";
               }
               if(Central.main.MATERIAL_DATA.containsKey(_loc2_))
               {
                  return "material";
               }
               return "";
               break;
            default:
               return "";
         }
      }
      
      private function missionclaim(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         var invType:String = this.claimInvType();
         if(invType != "" && !Central.main.toolkit.checkInventory(invType,1))
         {
            Central.main.showOk(this.isZh ? "你的背包空間不足。" : "Not enough available inventory.",function():*
            {
            });
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("Anni9th.claimKageMissionReward",[Central.main.account.getAccountSessionKey(),this.realmission[this.setmission].mission_id],this.getmissionStatus);
      }
      
      private function getmissionStatus(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.mission = param1.mission;
            if(param1.learned_kaga != null)
            {
               this.learnedKage = param1.learned_kaga;
            }
            if(param1.mission[0].mission_id == "f1")
            {
               this.teacher = 3;
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc3_ = param1.mission[_loc2_].mission_id.split("f");
                  _loc4_ = _loc3_[1] - 1;
                  this.realmission[_loc4_] = param1.mission[_loc2_];
                  _loc2_++;
               }
            }
            else if(param1.mission[0].mission_id == "e1")
            {
               this.teacher = 1;
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc3_ = this.mission[_loc2_].mission_id.split("e");
                  _loc4_ = _loc3_[1] - 1;
                  this.realmission[_loc4_] = this.mission[_loc2_];
                  _loc2_++;
               }
            }
            else if(param1.mission[0].mission_id == "l1")
            {
               this.teacher = 2;
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc3_ = this.mission[_loc2_].mission_id.split("l");
                  _loc4_ = _loc3_[1] - 1;
                  this.realmission[_loc4_] = this.mission[_loc2_];
                  _loc2_++;
               }
            }
            else if(param1.mission[0].mission_id == "wa1")
            {
               this.teacher = 4;
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc3_ = this.mission[_loc2_].mission_id.split("wa");
                  _loc4_ = _loc3_[1] - 1;
                  this.realmission[_loc4_] = this.mission[_loc2_];
                  _loc2_++;
               }
            }
            else if(param1.mission[0].mission_id == "wi1")
            {
               this.teacher = 5;
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc3_ = this.mission[_loc2_].mission_id.split("wi");
                  _loc4_ = _loc3_[1] - 1;
                  this.realmission[_loc4_] = this.mission[_loc2_];
                  _loc2_++;
               }
            }
            this.setmission = -1;
            this.cansee = true;
            if(param1.completed == true)
            {
               Central.main.hideAmfLoading();
               Central.panel.getInstance().hide(this);
               Central.main.loadPopupPanel("kageskill_package","ninjasaga.linkage.kageskillpanel");
               return;
            }
         }
         this.loadPanelContent();
         Central.main.hideAmfLoading();
      }
      
      private function showPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "List_1":
               this.mc["yellowplan"].gotoAndPlay(Timeline.SHOW);
               break;
            case "List_2":
               this.mc["raikplan"].gotoAndPlay(Timeline.SHOW);
               break;
            case "List_3":
               this.mc["redplan"].gotoAndPlay(Timeline.SHOW);
               break;
            case "List_4":
               this.mc["blueplan"].gotoAndPlay(Timeline.SHOW);
               break;
            case "List_5":
               this.mc["greenplan"].gotoAndPlay(Timeline.SHOW);
         }
      }
      
      private function selectKage(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         switch(param1.currentTarget.name)
         {
            case "ticket_1Btn":
               Central.main.amfClient.service("Anni9th.selectKageMission",[Central.main.account.getAccountSessionKey(),1],this.getStatus);
               this.teacher = 1;
               break;
            case "ticket_2Btn":
               Central.main.amfClient.service("Anni9th.selectKageMission",[Central.main.account.getAccountSessionKey(),2],this.getStatus);
               this.teacher = 2;
               break;
            case "ticket_3Btn":
               Central.main.amfClient.service("Anni9th.selectKageMission",[Central.main.account.getAccountSessionKey(),3],this.getStatus);
               this.teacher = 3;
               break;
            case "ticket_4Btn":
               Central.main.amfClient.service("Anni9th.selectKageMission",[Central.main.account.getAccountSessionKey(),4],this.getStatus);
               this.teacher = 4;
               break;
            case "ticket_5Btn":
               Central.main.amfClient.service("Anni9th.selectKageMission",[Central.main.account.getAccountSessionKey(),5],this.getStatus);
               this.teacher = 5;
         }
      }
      
      private function getStatus(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(Central.main.validateAmfResponse(param1))
         {
            this.mission = param1.mission;
            if(this.teacher == 1)
            {
               this.mc["yellowplan"].gotoAndPlay(Timeline.EXIT);
               this.mc["yellowrealplan"].gotoAndPlay(Timeline.SHOW);
            }
            else if(this.teacher == 2)
            {
               this.mc["raikplan"].gotoAndPlay(Timeline.EXIT);
               this.mc["raikrealplan"].gotoAndPlay(Timeline.SHOW);
            }
            else if(this.teacher == 3)
            {
               this.mc["redplan"].gotoAndPlay(Timeline.EXIT);
               this.mc["redrealplan"].gotoAndPlay(Timeline.SHOW);
            }
            else if(this.teacher == 4)
            {
               this.mc["blueplan"].gotoAndPlay(Timeline.EXIT);
               this.mc["bluerealplan"].gotoAndPlay(Timeline.SHOW);
            }
            else if(this.teacher == 5)
            {
               this.mc["greenplan"].gotoAndPlay(Timeline.EXIT);
               this.mc["greenrealplan"].gotoAndPlay(Timeline.SHOW);
            }
            if(param1.kage != null)
            {
               this.mission = param1.mission;
               if(param1.kage == "f1")
               {
                  this.teacher = 3;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = param1.mission[_loc2_].mission_id.split("f");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = param1.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "e1")
               {
                  this.teacher = 1;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("e");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "l1")
               {
                  this.teacher = 2;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("l");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "wa1")
               {
                  this.teacher = 4;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("wa");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
               else if(param1.kage == "wi1")
               {
                  this.teacher = 5;
                  _loc2_ = 0;
                  while(_loc2_ < this.mission.length)
                  {
                     _loc3_ = this.mission[_loc2_].mission_id.split("wi");
                     _loc4_ = _loc3_[1] - 1;
                     this.realmission[_loc4_] = this.mission[_loc2_];
                     _loc2_++;
                  }
               }
            }
         }
         Central.main.hideAmfLoading();
      }
      
      public function onShowPopup(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         this.popupMc = param1;
         param1 = param1["panel"];
         switch(param1.parent.name)
         {
            case "yellowplan":
               Central.main.showIconData(param1["skillIcon_0"],"skill892","1",true);
               Central.main.showIconData(param1["skillIcon_1"],"skill893","1",true);
               Central.main.showIconData(param1["skillIcon_2"],"skill915","1",true);
               break;
            case "raikplan":
               Central.main.showIconData(param1["skillIcon_0"],"skill890","1",true);
               Central.main.showIconData(param1["skillIcon_1"],"skill891","1",true);
               Central.main.showIconData(param1["skillIcon_2"],"skill914","1",true);
               break;
            case "redplan":
               Central.main.showIconData(param1["skillIcon_0"],"skill888","1",true);
               Central.main.showIconData(param1["skillIcon_1"],"skill889","1",true);
               Central.main.showIconData(param1["skillIcon_2"],"skill913","1",true);
               break;
            case "blueplan":
               Central.main.showIconData(param1["skillIcon_0"],"skill896","1",true);
               Central.main.showIconData(param1["skillIcon_1"],"skill897","1",true);
               Central.main.showIconData(param1["skillIcon_2"],"skill916","1",true);
               break;
            case "greenplan":
               Central.main.showIconData(param1["skillIcon_0"],"skill894","1",true);
               Central.main.showIconData(param1["skillIcon_1"],"skill899","1",true);
               Central.main.showIconData(param1["skillIcon_2"],"skill917","1",true);
               break;
            case "redrealplan":
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc5_ = this.realmission[_loc2_].reward[0].split("_");
                  if(_loc2_ < 14)
                  {
                     Central.main.showIconData(param1["skill_" + _loc2_],_loc5_[0] + _loc5_[1],"1",true);
                  }
                  _loc2_++;
               }
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  param1["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  param1["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(param1["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
               break;
            case "raikrealplan":
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc5_ = this.realmission[_loc2_].reward[0].split("_");
                  if(_loc2_ < 14)
                  {
                     Central.main.showIconData(param1["skill_" + _loc2_],_loc5_[0] + _loc5_[1],"1",true);
                  }
                  _loc2_++;
               }
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  param1["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  param1["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(param1["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
               break;
            case "yellowrealplan":
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc5_ = this.realmission[_loc2_].reward[0].split("_");
                  if(_loc2_ < 14)
                  {
                     Central.main.showIconData(param1["skill_" + _loc2_],_loc5_[0] + _loc5_[1],"1",true);
                  }
                  _loc2_++;
               }
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  param1["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  param1["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(param1["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
               break;
            case "bluerealplan":
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc5_ = this.realmission[_loc2_].reward[0].split("_");
                  if(_loc2_ < 14)
                  {
                     Central.main.showIconData(param1["skill_" + _loc2_],_loc5_[0] + _loc5_[1],"1",true);
                  }
                  _loc2_++;
               }
               this.haveitem = 0;
               while(this.haveitem < 5)
               {
                  this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                  param1["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                  param1["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                  Central.main.showDynamicTooltip(param1["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                  ++this.haveitem;
               }
               break;
            case "greenrealplan":
               _loc2_ = 0;
               while(_loc2_ < this.mission.length)
               {
                  _loc5_ = this.realmission[_loc2_].reward[0].split("_");
                  if(_loc2_ < 14)
                  {
                     Central.main.showIconData(param1["skill_" + _loc2_],_loc5_[0] + _loc5_[1],"1",true);
                  }
                  _loc2_++;
               }
               this.haveitem = 0;
               while(true)
               {
                  if(this.haveitem < 5)
                  {
                     this.iconData = Central.main.toolkit.getDisplayData(this.thisitem[this.haveitem]);
                     param1["haveItem" + this.haveitem]["holder"].addChild(this.iconData.mc);
                     param1["haveItem" + this.haveitem]["txt"].text = Central.main.toolkit.getItemCount(this.thisitem[this.haveitem]);
                     Central.main.showDynamicTooltip(param1["haveItem" + this.haveitem],String("<font size=\'16\'>" + this.iconData.tooltip + "</font>"));
                     ++this.haveitem;
                     continue;
                  }
               }
         }
         this.loadPanelContent();
      }
      
      private function showmission(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "mission_0":
               this.setmission = 0;
               break;
            case "mission_1":
               this.setmission = 1;
               break;
            case "mission_2":
               this.setmission = 2;
               break;
            case "mission_3":
               this.setmission = 3;
               break;
            case "mission_4":
               this.setmission = 4;
               break;
            case "mission_5":
               this.setmission = 5;
               break;
            case "mission_6":
               this.setmission = 6;
               break;
            case "mission_7":
               this.setmission = 7;
               break;
            case "mission_8":
               this.setmission = 8;
               break;
            case "mission_9":
               this.setmission = 9;
               break;
            case "mission_10":
               this.setmission = 10;
               break;
            case "mission_11":
               this.setmission = 11;
               break;
            case "mission_12":
               this.setmission = 12;
               break;
            case "mission_13":
               this.setmission = 13;
         }
         this.loadPanelContent();
      }
      
      private function changePage(param1:MouseEvent = null) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnNextPage":
               ++this.page;
               break;
            case "btnPrevPage":
               --this.page;
         }
         this.popupMc["panel"]["pic"].gotoAndStop(this.page);
         this.loadPanelContent();
      }
      
      private function hidePopupAndBack(param1:MouseEvent) : *
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function hidePopup(param1:MouseEvent) : *
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.EXIT);
      }
   }
}

