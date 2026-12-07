package ninjasaga.linkage
{
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class SagaShop2015 extends PanelBase
   {
      
      private static var skillTreeObj:Object = {
         "toadSkillLine":["3001","3002","3003","3004","3005","3006","3007","3008","3009","3010"],
         "maximumToadSkill":10,
         "snakeSkillLine":["3101","3102","3103","3104","3105","3106","3107","3108","3109","3110"],
         "maximumSnakeSkill":10
      };
      
      public var token_tooltip:MovieClip;
      
      public var noClanMc:MovieClip;
      
      public var confirmBox:MovieClip;
      
      public var panelMC:MovieClip;
      
      public var emblemMC:MovieClip;
      
      private var langArr:Array = Central.main.langLib.get(1864);
      
      private var isShow:Boolean = false;
      
      private var isIdle:Boolean = false;
      
      private var isToad:Boolean = false;
      
      private var isSnake:Boolean = false;
      
      private var isLearn:Boolean = false;
      
      private var senjutsuModeData:Object = {};
      
      private var senjutsuList:Array = [];
      
      private var senjutsuData:Object;
      
      private var skillID:int;
      
      private var msg:String = "";
      
      private var totalSkill:int = 10;
      
      public function SagaShop2015()
      {
         addFrameScript(0,this.frame1,59,this.frame60,63,this.frame64,68,this.frame69,73,this.frame74);
         super();
      }
      
      override protected function setPanelContent() : void
      {
         if(this.isIdle)
         {
            this.panelContent.arrA = [["txtTitle"],this.langArr[0],["lbl_table_desc"],this.isZh ? "特色" : "Description",["lbl_table_require"],this.isZh ? "要求" : "Requirement",["lbl_table_youhave"],this.isZh ? "限制" : "You can have",["lbl_table_toad"],this.isZh ? "蛤蟆仙人模式" : "Toad Sage Mode",["txtToadDesc"],this.isZh ? "從蛤蟆仙人習得的忍術, 著重於體力" : "Senjutsu skills that learn from Toad Elder,focus on physical strength",["txReqToad"],this.isZh ? "-等級80\n-完成導師考試" : "-Lv80\n-Pass Ninja Tutor Exam",["txtHaveToad"],this.isZh ? "只能學習其中1種仙模式" : "1 of the Sage Mode only",["lbl_table_snake"],this.isZh ? "大蛇仙人模式" : "Snake Sage Mode",["txtSnakeDesc"],this.isZh ? "從大蛇仙人習得的忍術, 著重於忍術" : "Senjutsu skills that learn from Snake Elder, focus on Ninjutsu",["txReqSnake"],this.isZh ? "-等級80\n-完成導師考試" : "-Lv80\n-Pass Ninja Tutor Exam",["txtHaveSnake"],this.isZh ? "只能學習其中1種仙模式" : "1 of the Sage Mode only",["lbl_table_other"],this.isZh ? "共通仙術" : "Common Senjutsu",["txtOtherDesc"],this.isZh ? "-----" : "none",["txReqOther"],this.isZh ? "-等級80\n-完成導師考試" : "-Lv80\n-Pass Ninja Tutor Exam"
            ,["txtHaveOther"],this.isZh ? "無限制" : "No Limit"];
            this.panelContent.arrB = [["btnEnter"],this.onShowTimeline,ButtonData.GO,true];
            this.panelContent.arrC = [["btnHelp"],this.onClickHelp,true,["btnClose"],this.onClickhide,true];
         }
         if(this.isShow)
         {
            this.panelContent.arrA = [["txtTitle"],this.langArr[0]];
            this.panelContent.arrB = [["btnToad"],this.onShowTimeline,this.langArr[2],true,["btnSnake"],this.onShowTimeline,this.langArr[3],true];
            this.panelContent.arrC = [["btnHelp"],this.onClickHelp,true,["btnClose"],this.onClickhide,true];
            this.panelContent.arrE = [["isToad"],Central.main.senjutsuSystem == 2,["isSnake"],Central.main.senjutsuSystem == 3];
         }
         if(this.isToad)
         {
            this.panelContent.arrA = [["txtTitle"],this.senjutsuModeData.name,["txtSs"],Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS),["goldTxt"],Central.main.getMainChar().getGold(),["txtTypeName"],this.senjutsuModeData.name,["txtTypeDesc"],this.senjutsuModeData.description,["txtRequest"],Central.main.langLib.titleTxt(TitleData.REQUIREMENT),["txtRequestDesc"],this.langArr[7].replace("[valgold]",2000000),["txtLearnedDesc"],this.langArr[6],["confirmBox","panelMC","displayTxt"],this.msg];
            this.panelContent.arrB = [["btnLearnToad"],this.onShowPopup,ButtonData.LEARN,true,["getMoreBtn2"],Central.main.gotoPaymentGateway,"",true];
            this.panelContent.arrC = [["btnHelp"],this.onClickHelp,true,["btnClose"],this.onClickhide,true,["confirmBox","panelMC","yesBtn"],this.onClickLearn,true,["confirmBox","panelMC","noBtn"],this.onClickLearn,true,["confirmBox","panelMC","okBtn"],this.onClickLearn,true];
            this.panelContent.arrE = [["btnLearnToad"],Central.main.senjutsuSystem == 1,["txtLearnedDesc"],Central.main.senjutsuSystem > 1,["btnLearnPad"],Central.main.senjutsuSystem > 1,["confirmBox","panelMC","yesBtn"],this.isLearn,["confirmBox","panelMC","noBtn"],this.isLearn,["confirmBox","panelMC","okBtn"],!this.isLearn];
            this.loadSkillImage();
         }
         if(this.isSnake)
         {
            this.panelContent.arrA = [["txtTitle"],this.senjutsuModeData.name,["txtSs"],Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS),["goldTxt"],Central.main.getMainChar().getGold(),["txtTypeName"],this.senjutsuModeData.name,["txtTypeDesc"],this.senjutsuModeData.description,["txtRequest"],Central.main.langLib.titleTxt(TitleData.REQUIREMENT),["txtRequestDesc"],this.langArr[7].replace("[valgold]",2000000),["txtLearnedDesc"],this.langArr[6],["confirmBox","panelMC","displayTxt"],this.msg];
            this.panelContent.arrB = [["btnLearnSnake"],this.onShowPopup,ButtonData.LEARN,true,["getMoreBtn2"],Central.main.gotoPaymentGateway,"",true];
            this.panelContent.arrC = [["btnHelp"],this.onClickHelp,true,["btnClose"],this.onClickhide,true,["confirmBox","panelMC","yesBtn"],this.onClickLearn,true,["confirmBox","panelMC","noBtn"],this.onClickLearn,true,["confirmBox","panelMC","okBtn"],this.onClickLearn,true];
            this.panelContent.arrE = [["btnLearnSnake"],Central.main.senjutsuSystem == 1,["txtLearnedDesc"],Central.main.senjutsuSystem > 1,["btnLearnPad"],Central.main.senjutsuSystem > 1,["confirmBox","panelMC","yesBtn"],this.isLearn,["confirmBox","panelMC","noBtn"],this.isLearn,["confirmBox","panelMC","okBtn"],!this.isLearn];
            this.loadSkillImage();
         }
         this.isShow = false;
         this.isIdle = false;
         this.isToad = false;
         this.isSnake = false;
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.IDLE);
      }
      
      public function showDesc(param1:MovieClip) : void
      {
         this.mc = param1["panelMC"];
         this.langArr = Central.main.langLib.get(1865);
         this.isIdle = true;
         this.loadPanelContent();
      }
      
      public function onShow(param1:MovieClip) : void
      {
         super.mc = param1["panelMC"];
         this.langArr = Central.main.langLib.get(1864);
         this.isShow = true;
         this.loadPanelContent();
      }
      
      public function initSenjutsuTreePage(param1:MovieClip) : void
      {
         switch(param1.currentFrameLabel)
         {
            case "toad":
               this.isToad = true;
               this.senjutsuModeData = Central.main.SENJUTSU_DATA["senjutsu2"];
               this.senjutsuList = skillTreeObj.toadSkillLine;
               break;
            case "snake":
               this.isSnake = true;
               this.senjutsuModeData = Central.main.SENJUTSU_DATA["senjutsu3"];
               this.senjutsuList = skillTreeObj.snakeSkillLine;
         }
         super.mc = param1["panelMC"];
         this.panelContent.arrF = [];
         this.loadPanelContent();
      }
      
      public function initConfirmBox(param1:MovieClip) : void
      {
         this.loadPanelContent();
      }
      
      private function loadSkillImage() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.totalSkill)
         {
            this.mc["skill_" + _loc1_].gotoAndStop("disable");
            this.panelContent.arrF.push(["skill_" + _loc1_],"<font size=\'15\'><b>" + (this.isZh ? "即將推出" : "coming soon") + "</font>");
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < skillTreeObj.maximumToadSkill)
         {
            if(_loc1_ < this.senjutsuList.length)
            {
               this.senjutsuData = null;
               if(Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + this.senjutsuList[_loc1_]])
               {
                  this.mc["skill_" + _loc1_].gotoAndStop("enable");
                  this.senjutsuData = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + this.senjutsuList[_loc1_]];
                  this.mc["skill_" + _loc1_]["holder"].addChild(Central.main.getLib(this.senjutsuData.swf_name));
                  this.panelContent.arrF.push(["skill_" + _loc1_],"<font size=\'15\'><b>" + this.senjutsuData.name + "</b><br>" + this.senjutsuData.description + "</font>");
               }
            }
            _loc1_++;
         }
      }
      
      private function resetSenjutsuProgress() : void
      {
         var _loc1_:Item = null;
         _loc1_ = Item.getItem("popup_reset_skill");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.ResetTalent_Skill");
         GF.removeAllChild(this.mc["resetHolder"]);
         this.mc["resetHolder"].addChild(_loc2_);
         _loc2_.show("SenjutsuShop");
      }
      
      private function amfClientLearnSageModeResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.senjutsuSystem = param1.senjutsu_system_id;
            Central.main.getMainChar().setGold(Central.main.getMainChar().getGold() - 2000000);
         }
         if(Central.main.senjutsuSystem == 2)
         {
            this.isToad = true;
         }
         else
         {
            this.isSnake = true;
         }
         this.loadPanelContent();
         Central.main.hideAmfLoading();
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("Panel_2015_Sage_Profile");
      }
      
      public function reset_cb() : void
      {
         Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU,[]);
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function onClickHelp(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.com/game-info/sage_mode-tutorial.php","_blank");
      }
      
      private function onClickhide(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function onShowTimeline(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         switch(param1.currentTarget.name)
         {
            case "btnEnter":
               _loc2_ = Timeline.SHOW;
               break;
            case "btnToad":
               _loc2_ = "toad";
               break;
            case "btnSnake":
               _loc2_ = "snake";
         }
         this.gotoAndPlay(_loc2_);
      }
      
      private function onShowPopup(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnLearnToad":
               this.skillID = 2;
               this.isToad = true;
               break;
            case "btnLearnSnake":
               this.skillID = 3;
               this.isSnake = true;
         }
         this.isLearn = true;
         this.msg = this.langArr[1].replace("[valgold]",2000000).replace("[valmode]",this.langArr[this.skillID]);
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) < 8)
         {
            this.msg = this.langArr[4];
            this.isLearn = false;
         }
         if(Central.main.getMainChar().getGold() < 2000000)
         {
            this.msg = AppData.lang == AppData.ZH ? "金錢不足" : "Not enough money";
            this.isLearn = false;
         }
         this.mc["confirmBox"].gotoAndStop(Timeline.SHOW);
      }
      
      private function onClickReset(param1:MouseEvent) : void
      {
         if(!Item.hasItem("popup_reset_skill"))
         {
            Central.main.loadPopupPanel("popup_reset_skill","ninjasaga.linkage.ResetTalent_Skill",this.resetSenjutsuProgress);
         }
         else
         {
            this.resetSenjutsuProgress();
         }
      }
      
      private function onClickLearn(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         if(param1.currentTarget.name == "yesBtn")
         {
            Central.main.showAmfLoading();
            _loc2_ = Central.main.account.getAccountSessionKey();
            _loc3_ = Central.main.updateSequence();
            _loc4_ = _loc2_ + this.skillID;
            _loc5_ = Central.main.getHash(_loc4_);
            Central.main.amfClient.service("SenjutsuService.discoverSenjutsu",[_loc2_,this.skillID,_loc3_,_loc5_],this.amfClientLearnSageModeResponse);
         }
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.IDLE);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame60() : *
      {
         stop();
         this.showDesc(this);
      }
      
      internal function frame64() : *
      {
         stop();
         this.onShow(this);
      }
      
      internal function frame69() : *
      {
         stop();
         this.initSenjutsuTreePage(this);
      }
      
      internal function frame74() : *
      {
         stop();
         this.initSenjutsuTreePage(this);
      }
   }
}

