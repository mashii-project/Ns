package ninjasaga.linkage
{
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.PanelBase;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class SagaProfile2015 extends PanelBase
   {
      
      public var learnedSenjutsu_6:MovieClip;
      
      public var tagBackgroundMc:MovieClip;
      
      public var learnedSenjutsu_7:MovieClip;
      
      public var learnedSenjutsu_4:MovieClip;
      
      public var btnHelp:SimpleButton;
      
      public var pageTxt:TextField;
      
      public var btnPrevPage:SimpleButton;
      
      public var learnedSenjutsu_5:MovieClip;
      
      public var txtSkillDesc:TextField;
      
      public var learnedSenjutsu_2:MovieClip;
      
      public var skill_0:MovieClip;
      
      public var btnNextPage:SimpleButton;
      
      public var learnedSenjutsu_3:MovieClip;
      
      public var skill_1:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var noClanMc:MovieClip;
      
      public var learnedSenjutsu_0:MovieClip;
      
      public var btnClearSkill_6:SimpleButton;
      
      public var skill_2:MovieClip;
      
      public var btnLearnPad:MovieClip;
      
      public var confirmBox:MovieClip;
      
      public var learnedSenjutsu_1:MovieClip;
      
      public var btnClearSkill_7:SimpleButton;
      
      public var skill_3:MovieClip;
      
      public var btnClearSkill_4:SimpleButton;
      
      public var skill_4:MovieClip;
      
      public var tagOther:MovieClip;
      
      public var btnClearSkill_5:SimpleButton;
      
      public var skill_5:MovieClip;
      
      public var txtTitle:TextField;
      
      public var skill_6:MovieClip;
      
      public var btnClearSkill_2:SimpleButton;
      
      public var holder:MovieClip;
      
      public var skill_7:MovieClip;
      
      public var btnClearSkill_3:SimpleButton;
      
      public var tagToad:MovieClip;
      
      public var btnClearSkill_0:SimpleButton;
      
      public var btnClearSkill_1:SimpleButton;
      
      public var tagSnake:MovieClip;
      
      public var txtSkillName:TextField;
      
      public var panelMC:MovieClip;
      
      private var SenjutsuData_Arr:Object = {};
      
      private var SenjutsuSkill_Arr:Object = {};
      
      private var char_arr:Object = {};
      
      private var senjutsuModeData:Object = {};
      
      private var langArr:Array;
      
      private var sagaId:String;
      
      private var senjutsuData:Object;
      
      private var currSenjutsuData:Object;
      
      private var currSkill:String = "";
      
      private var isSelect:* = false;
      
      private var currBtnNum:int;
      
      private var totalSenjutsu:int = 10;
      
      private var ssValue:Array = [10,55,120,250];
      
      private var tokenValue:Array = [20,100,200,400];
      
      private const spbylvArr:Array = ["5","10","25","50","100","200","300","450","600","800"];
      
      private var currSkillTree:Array;
      
      private var requestDescription:String;
      
      private var currSkillObj:Object = {
         "tooltip":"",
         "sp":"",
         "cd":"",
         "damage":"",
         "spcost":""
      };
      
      private var nextSkillObj:Object = {
         "tooltip":"",
         "sp":"",
         "cd":"",
         "damage":"",
         "spcost":""
      };
      
      private var skillDataVar:Array = [{
         "dataStr":"valCHANCETOEFFECT_",
         "replaceStr":"effect_chancetoeffect_",
         "value":0
      },{
         "dataStr":"valCHANCETOHIT_",
         "replaceStr":"effect_chancetohit_",
         "value":0
      },{
         "dataStr":"valAMOUNT_",
         "replaceStr":"effect_amount_",
         "value":0
      },{
         "dataStr":"val100minusAMOUNT_",
         "replaceStr":"effect_amount_",
         "value":0
      },{
         "dataStr":"val100plusAMOUNT_",
         "replaceStr":"effect_amount_",
         "value":0
      },{
         "dataStr":"valTURN_",
         "replaceStr":"duration_",
         "value":0
      }];
      
      private var skillTreeToad:Array = [{
         "id":3001,
         "requst":[""],
         "lv":0,
         "status":1,
         "skillType":2
      },{
         "id":3002,
         "requst":["3001:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3003,
         "requst":["3001:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3004,
         "requst":["3002:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3005,
         "requst":["3002:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3006,
         "requst":["3003:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3007,
         "requst":["3003:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3008,
         "requst":["3004:5","3005:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3009,
         "requst":["3006:5","3007:5"],
         "lv":0,
         "status":0,
         "skillType":2
      },{
         "id":3010,
         "requst":["3008:5","3009:5"],
         "lv":0,
         "status":0,
         "skillType":2
      }];
      
      private var skillTreeSnake:Array = [{
         "id":3101,
         "requst":[""],
         "lv":0,
         "status":1,
         "skillType":3
      },{
         "id":3102,
         "requst":[""],
         "lv":0,
         "status":1,
         "skillType":3
      },{
         "id":3103,
         "requst":["3101:5","3102:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3104,
         "requst":["3103:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3105,
         "requst":["3103:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3106,
         "requst":["3104:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3107,
         "requst":["3105:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3108,
         "requst":["3104:5","3105:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3109,
         "requst":["3108:5"],
         "lv":0,
         "status":0,
         "skillType":3
      },{
         "id":3110,
         "requst":["3109:5"],
         "lv":0,
         "status":0,
         "skillType":3
      }];
      
      public function SagaProfile2015()
      {
         addFrameScript(0,this.frame1,10,this.frame11,15,this.frame16,21,this.frame22);
         super();
      }
      
      override protected function setPanelContent() : void
      {
         var _loc1_:int = 0;
         trace("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
         trace(GF.printObject(this.currSkillObj));
         this.panelContent.arrA = [["txtTitle"],this.langArr[0],["txtSs"],Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS),["txtTreeName"],this.SenjutsuData_Arr[this.sagaId].name,["txtTreeDesc"],this.SenjutsuData_Arr[this.sagaId].description,["upgradeSenjutsuMc","panelMC","txtSenjutsuName"],this.currSkill == "" ? "" : this.currSenjutsuData.name,["upgradeSenjutsuMc","panelMC","txtCurrLv"],this.currSkill == "" ? "" : (this.isZh ? "等級" : "Level ") + this.currSkillTree[(this.sagaId == "senjutsu2" ? int(this.currSkill.replace("30","")) : int(this.currSkill.replace("31",""))) - 1].lv,["upgradeSenjutsuMc","panelMC","nextSkillLv"],this.currSkill == "" ? "" : (this.isZh ? "等級" : "Level ") + (int(this.currSkillTree[(this.sagaId == "senjutsu2" ? int(this.currSkill.replace("30","")) : int(this.currSkill.replace("31",""))) - 1].lv) + 1),["upgradeSenjutsuMc","panelMC","txtSubName"],this.currSkillObj.cd == 0 ? (this.isZh ? "(被動技能)" : "(Passive Skill)") : "",["upgradeSenjutsuMc","panelMC","txtSenjutsuDesc"]
         ,this.currSkill == "" ? "" : this.currSenjutsuData.description,["upgradeSenjutsuMc","panelMC","txtCurrDamage"],this.isZh ? "傷害" : "Damage",["upgradeSenjutsuMc","panelMC","currDamageTxt"],this.currSkillObj.damage,["upgradeSenjutsuMc","panelMC","txtCurrSP"],"SP",["upgradeSenjutsuMc","panelMC","currSPTxt"],this.currSkillObj.sp,["upgradeSenjutsuMc","panelMC","txtCurrCooldown"],this.isZh ? "冷卻" : "Cooldown",["upgradeSenjutsuMc","panelMC","currCooldownTxt"],this.currSkillObj.cd,["upgradeSenjutsuMc","panelMC","currskillTxt"],this.currSkillObj.tooltip,["upgradeSenjutsuMc","panelMC","lbl_nextDamage"],this.isZh ? "傷害" : "Damage",["upgradeSenjutsuMc","panelMC","nextDamageTxt"],this.nextSkillObj.damage,["upgradeSenjutsuMc","panelMC","lbl_nextSP"],"SP",["upgradeSenjutsuMc","panelMC","nextSPTxt"],this.nextSkillObj.sp,["upgradeSenjutsuMc","panelMC","lbl_nextCooldown"],this.isZh ? "冷卻" : "Cooldown",["upgradeSenjutsuMc","panelMC","nextCooldownTxt"],this.nextSkillObj.cd,["upgradeSenjutsuMc","panelMC","nextskillTxt"]
         ,this.nextSkillObj.tooltip,["upgradeSenjutsuMc","panelMC","lbl_ss_cost"],this.isZh ? "升級費用" : "Upgrade cost",["upgradeSenjutsuMc","panelMC","bpPrice"],this.nextSkillObj.spcost,["upgradeSenjutsuMc","panelMC","lbl_char_ss"],this.isZh ? "你有" : "You have",["upgradeSenjutsuMc","panelMC","ssTxt"],Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS) + " SS",["getSsMc","panelMC","txtTitle"],this.isZh ? "快速修行" : "Boost SS",["getSsMc","panelMC","lbl_youhave"],this.isZh ? "你有" : "You have",["getSsMc","panelMC","lbl_token_title"],this.isZh ? "藍幣" : "token",["getSsMc","panelMC","lbl_question"],this.isZh ? "SS點數是甚麼?" : "What is SS?",["getSsMc","panelMC","lbl_answer"],this.isZh ? "SS用於提升仙術等級" : "SS is needed to level up a sage mode",["getSsMc","panelMC","lbl_SS_title"],"SS",["getSsMc","panelMC","yourTokenTxt"],Account.getAccountBalance(),["getSsMc","panelMC","yourSSTxt"],Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS),["shareBox","feedTitleTxt"],this.isZh ? "送出額外SS點數" : "Share SS Bonus (For Friends ONLY)"
         ,["shareBox","feedCaptionTxt"],this.isZh ? "發現了送禮專用的 10 SS點數!\n要把獎賞送給朋友嗎?\n(每天只限分享一次)" : "You found extra 10 SS that is exclusive for your friends!\nDo you want to gift the SS to them?\n(Share once a day only) ",["shareBox","titleTxt"],this.isZh ? "分享" : "Share"];
         this.panelContent.arrB = [["btnReset"],this.onClickReset,ButtonData.RESET_JUTSU,true,["btnConvert"],this.onClickConvert,this.isZh ? "快速修行" : "Boost Ss",true,["btnTraining"],this.onClickTraining,this.isZh ? "仙人修行" : "Ss Training",true,["upgradeSenjutsuMc","panelMC","btnUpgrade"],this.onClickUpGrade,ButtonData.UPGRADE,Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS) >= int(this.nextSkillObj.spcost),["getSsMc","panelMC","convertBtn"],this.onClickBuySs,ButtonData.BUY,this.isSelect && Account.getAccountBalance() >= this.currBtnNum,["shareBox","skipBtn"],this.onClickSkip,this.isZh ? "跳過" : "skip",true,["shareBox","shareBtn"],this.onClickShare,this.isZh ? "分享" : "share",true];
         this.panelContent.arrC = [["btnClose"],this.onClickHide,true,["btnHelp"],this.onClickHelp,true,["upgradeSenjutsuMc","panelMC","btnClose"],this.hidePopup,true,["upgradeSenjutsuMc","panelMC","btnHelp"],this.onClickHelp,true,["getSsMc","panelMC","btnClose"],this.hidePopup,true,["getSsMc","panelMC","btnHelp"],this.onClickHelp,true];
         _loc1_ = 1;
         while(_loc1_ < this.ssValue.length + 1)
         {
            this.panelContent.arrA.push(["getSsMc","panelMC","p" + _loc1_,"ssTxt"],this.ssValue[_loc1_ - 1] + " Ss");
            this.panelContent.arrA.push(["getSsMc","panelMC","p" + _loc1_,"tokenTxt"],this.tokenValue[_loc1_ - 1] + " Token");
            this.panelContent.arrC.push(["getSsMc","panelMC","p" + _loc1_],this.onClickSelectTPType,true);
            _loc1_++;
         }
         this.loadSkillImage();
      }
      
      public function show() : void
      {
         if(Central.main.senjutsuSystem == 2)
         {
            this.sagaId = "senjutsu2";
            this.senjutsuModeData = Central.main.SENJUTSU_DATA["senjutsu2"];
            this.currSkillTree = this.skillTreeToad;
            this.gotoAndPlay("show_toad");
         }
         else if(Central.main.senjutsuSystem == 3)
         {
            this.sagaId = "senjutsu3";
            this.senjutsuModeData = Central.main.SENJUTSU_DATA["senjutsu3"];
            this.currSkillTree = this.skillTreeSnake;
            this.gotoAndPlay("show_snake");
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         super.mc = param1["panelMC"];
         this.langArr = Central.main.langLib.get(1865);
         for each(_loc2_ in Central.main.SENJUTSU_DATA)
         {
            this.SenjutsuData_Arr[_loc2_.id] = _loc2_;
         }
         for each(_loc3_ in Central.main.SENJUTSU_SKILL_DATA)
         {
            this.SenjutsuSkill_Arr["senjutsu_" + _loc3_.skill_id] = _loc3_;
         }
         for each(_loc4_ in Central.main.getMainChar().senjutsu)
         {
            this.char_arr[_loc4_.skill_id] = _loc4_;
         }
         this.senjutsuModeData = Central.main.SENJUTSU_DATA[this.sagaId];
         this.getSenjutsuStatus();
         this.loadPanelContent();
      }
      
      public function initEquippedSenjutsu(param1:MovieClip) : void
      {
      }
      
      public function initUpgradePopup(param1:MovieClip) : void
      {
         param1 = param1["panelMC"];
         this.currSenjutsuData = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + this.currSkill];
         this.setUpgradeDes();
         this.loadPanelContent();
         param1["skill_icon"]["holder"].addChild(Central.main.getLib(this.currSenjutsuData.swf_name));
      }
      
      public function initViewPopup(param1:MovieClip) : void
      {
         param1 = param1["panelMC"];
         this.currSenjutsuData = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + this.currSkill];
         this.setUpgradeDes();
         this.loadPanelContent();
         param1["skill_icon"]["holder"].addChild(Central.main.getLib(this.currSenjutsuData.swf_name));
      }
      
      public function initGetSs(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         param1 = param1["panelMC"];
         _loc2_ = 1;
         while(_loc2_ < this.ssValue.length + 1)
         {
            param1["p" + _loc2_].gotoAndStop("p" + _loc2_);
            _loc2_++;
         }
         this.isSelect = false;
         this.loadPanelContent();
      }
      
      public function initShareBox(param1:MovieClip) : void
      {
         this.loadPanelContent();
      }
      
      private function loadSkillImage() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Array = null;
         _loc2_ = this.currSkillTree;
         _loc1_ = 0;
         while(_loc1_ < this.totalSenjutsu)
         {
            this.panelContent.arrE.push(["skill_" + _loc1_,"btnUpgrade"],false);
            this.panelContent.arrA.push(["skill_" + _loc1_,"McSenjutsu_lv","txtSkillLevel"],"--/--");
            this.mc["skill_" + _loc1_]["skill"].gotoAndStop("disable");
            this.panelContent.arrF.push(["skill_" + _loc1_],"<font size=\'15\'><b>" + (this.isZh ? "即將推出" : "coming soon") + "</font>");
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < _loc2_.length)
         {
            this.senjutsuData = null;
            this.requstChecking(_loc1_);
            this.senjutsuData = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc2_[_loc1_].id];
            if(Boolean(Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc2_[_loc1_].id]) && _loc2_[_loc1_].status == 1)
            {
               GF.removeAllChild(this.mc["skill_" + _loc1_]["skill"]["holder"]);
               this.mc["skill_" + _loc1_]["skill"]["holder"].addChild(Central.main.getLib(this.senjutsuData.swf_name));
               this.panelContent.arrF.push(["skill_" + _loc1_],"<font size=\'15\'><b>" + this.senjutsuData.name + "</b><br>" + this.senjutsuData.description + "</font>");
               this.panelContent.arrA.push(["skill_" + _loc1_,"McSenjutsu_lv","txtSkillLevel"],_loc2_[_loc1_].lv + "/10");
               this.panelContent.arrC.push(["skill_" + _loc1_,"btnUpgrade"],this.onClickShowUpGrade,_loc2_[_loc1_].lv < 10);
               this.panelContent.arrE.push(["skill_" + _loc1_,"btnUpgrade"],_loc2_[_loc1_].lv < 10);
               this.panelContent.arrC.push(["skill_" + _loc1_,"skill"],this.onClickView,_loc2_[_loc1_].lv > 0);
            }
            else
            {
               this.mc["skill_" + _loc1_]["skill"].gotoAndStop("question_mark");
               this.panelContent.arrF.push(["skill_" + _loc1_],"<font size=\'15\'><b>" + this.senjutsuData.name + "</b></font><br><font size=\'15\'><font color=\'#FF0000\'>" + this.requestDescription + "</font>");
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
      
      private function upgradeResponse(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:Boolean = false;
         _loc4_ = Central.main.getMainChar().senjutsu;
         _loc2_ = this.sagaId == "senjutsu2" ? int(this.currSkill.replace("30","")) : int(this.currSkill.replace("31",""));
         if(Central.main.validateAmfResponse(param1))
         {
            _loc3_ = 0;
            while(_loc3_ < _loc4_.length)
            {
               if(_loc4_[_loc3_].skill_id == this.currSkill)
               {
                  _loc4_[_loc3_].level = int(this.currSkillTree[_loc2_ - 1].lv) + 1;
                  _loc5_ = true;
               }
               _loc3_++;
            }
            if(!_loc5_)
            {
               _loc4_.push({
                  "level":int(this.currSkillTree[_loc2_ - 1].lv) + 1,
                  "skill_id":this.currSkill,
                  "senjutsu_id":this.currSkillTree[_loc2_ - 1].skillType
               });
            }
            Central.main.getMainChar().senjutsu = _loc4_;
            ++this.currSkillTree[_loc2_ - 1].lv;
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      public function reset_cb() : void
      {
         Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU,[]);
         Central.panel.getInstance().hide(this);
      }
      
      private function buyConfirm() : void
      {
         Central.main.showAmfLoading();
         var _loc1_:String = Central.main.account.getAccountSessionKey();
         var _loc2_:String = Central.main.account.getAccountId();
         var _loc3_:String = String(Central.main.getMainChar().getData("character_id"));
         var _loc4_:String = String(this.currBtnNum);
         var _loc5_:String = Central.main.updateSequence();
         var _loc6_:String = _loc1_ + _loc2_ + _loc3_ + _loc4_;
         var _loc7_:String = Central.main.getHash(_loc6_);
         Central.main.amfClient.service("SenjutsuService.convertSS",[_loc1_,_loc4_,_loc5_,_loc7_],this.convertResponse);
      }
      
      private function convertResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU_SS,param1.final_sen_spirit);
            Account.balance = Account.getAccountBalance() - this.currBtnNum;
            this.loadPanelContent();
            Central.main.hideAmfLoading();
         }
      }
      
      private function getSenjutsuStatus() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.currSkillTree.length)
         {
            if(this.char_arr[this.currSkillTree[_loc1_].id])
            {
               this.currSkillTree[_loc1_].lv = this.char_arr[this.currSkillTree[_loc1_].id].level;
               this.currSkillTree[_loc1_].status = 1;
            }
            _loc1_++;
         }
      }
      
      private function requstChecking(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         this.currSkillTree[param1].status = 1;
         this.requestDescription = this.isZh ? "" : "level up ";
         _loc2_ = 0;
         while(_loc2_ < this.currSkillTree[param1].requst.length)
         {
            if(this.currSkillTree[param1].requst[_loc2_] == "")
            {
               return;
            }
            _loc4_ = this.currSkillTree[param1].requst[_loc2_].split(":");
            _loc3_ = 0;
            while(_loc3_ < this.currSkillTree.length)
            {
               if(this.currSkillTree[_loc3_].id == _loc4_[0] && this.currSkillTree[_loc3_].lv < int(_loc4_[1]))
               {
                  _loc5_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_skill" + _loc4_[0]];
                  this.requestDescription += _loc5_.name;
                  this.currSkillTree[param1].status = 0;
               }
               _loc3_++;
            }
            this.requestDescription += this.isZh ? "到達等級5" : " to lv5\n";
            _loc2_++;
         }
      }
      
      private function setUpgradeDes() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:String = "";
         var _loc7_:String = "";
         this.currSkillObj = {
            "tooltip":"",
            "sp":"--",
            "cd":"--",
            "damage":"--",
            "spcost":""
         };
         this.nextSkillObj = {
            "tooltip":"",
            "sp":"--",
            "cd":"--",
            "damage":"--",
            "spcost":""
         };
         _loc1_ = this.sagaId == "senjutsu2" ? int(this.currSkill.replace("30","")) : int(this.currSkill.replace("31",""));
         _loc6_ = this.currSenjutsuData.tooltip;
         _loc7_ = this.currSenjutsuData.tooltip;
         _loc3_ = 0;
         while(_loc3_ < this.skillDataVar.length)
         {
            this.skillDataVar[_loc3_].value = 0;
            _loc3_++;
         }
         if(this.currSkillTree[_loc1_ - 1].lv != 0)
         {
            _loc6_ = String(_loc6_).replace("[valCHANCETOEFFECT_1]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_chancetoeffect_1));
            _loc6_ = String(_loc6_).replace("[valCHANCETOEFFECT_2]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_chancetoeffect_2));
            _loc6_ = String(_loc6_).replace("[valCHANCETOEFFECT_3]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_chancetoeffect_3));
            _loc6_ = String(_loc6_).replace("[valCHANCETOHIT_1]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_chancetohit_1));
            _loc6_ = String(_loc6_).replace("[valCHANCETOHIT_2]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_chancetohit_2));
            _loc6_ = String(_loc6_).replace("[valCHANCETOHIT_3]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_chancetohit_3));
            _loc6_ = String(_loc6_).replace("[valAMOUNT_1]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_1));
            _loc6_ = String(_loc6_).replace("[valAMOUNT_2]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_2));
            _loc6_ = String(_loc6_).replace("[valAMOUNT_3]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_3));
            _loc6_ = String(_loc6_).replace("[val100minusAMOUNT_1]",String(100 - Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_1)));
            _loc6_ = String(_loc6_).replace("[val100minusAMOUNT_2]",String(100 - Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_2)));
            _loc6_ = String(_loc6_).replace("[val100minusAMOUNT_3]",String(100 - Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_3)));
            _loc6_ = String(_loc6_).replace("[val100plusAMOUNT_1]",String(100 + Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_1)));
            _loc6_ = String(_loc6_).replace("[val100plusAMOUNT_2]",String(100 + Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_2)));
            _loc6_ = String(_loc6_).replace("[val100plusAMOUNT_3]",String(100 + Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].effect_amount_3)));
            _loc6_ = String(_loc6_).replace("[valTURN_1]",Math.abs(int(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].duration_1) - 1));
            _loc6_ = String(_loc6_).replace("[valTURN_2]",Math.abs(int(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].duration_2) - 1));
            _loc6_ = String(_loc6_).replace("[valTURN_3]",Math.abs(int(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].duration_3) - 1));
            _loc6_ = String(_loc6_).replace("[valDAMAGE]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].skill_damage));
            _loc6_ = String(_loc6_).replace("[valLEVEL]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1].skill_level));
         }
         if(this.currSkillTree[_loc1_ - 1].lv != 10)
         {
            _loc7_ = String(_loc7_).replace("[valCHANCETOEFFECT_1]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_chancetoeffect_1));
            _loc7_ = String(_loc7_).replace("[valCHANCETOEFFECT_2]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_chancetoeffect_2));
            _loc7_ = String(_loc7_).replace("[valCHANCETOEFFECT_3]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_chancetoeffect_3));
            _loc7_ = String(_loc7_).replace("[valCHANCETOHIT_1]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_chancetohit_1));
            _loc7_ = String(_loc7_).replace("[valCHANCETOHIT_2]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_chancetohit_2));
            _loc7_ = String(_loc7_).replace("[valCHANCETOHIT_3]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_chancetohit_3));
            _loc7_ = String(_loc7_).replace("[valAMOUNT_1]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_1));
            _loc7_ = String(_loc7_).replace("[valAMOUNT_2]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_2));
            _loc7_ = String(_loc7_).replace("[valAMOUNT_3]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_3));
            _loc7_ = String(_loc7_).replace("[val100minusAMOUNT_1]",String(100 - Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_1)));
            _loc7_ = String(_loc7_).replace("[val100minusAMOUNT_2]",String(100 - Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_2)));
            _loc7_ = String(_loc7_).replace("[val100minusAMOUNT_3]",String(100 - Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_3)));
            _loc7_ = String(_loc7_).replace("[val100plusAMOUNT_1]",String(100 + Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_1)));
            _loc7_ = String(_loc7_).replace("[val100plusAMOUNT_2]",String(100 + Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_2)));
            _loc7_ = String(_loc7_).replace("[val100plusAMOUNT_3]",String(100 + Number(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].effect_amount_3)));
            _loc7_ = String(_loc7_).replace("[valTURN_1]",Math.abs(int(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].duration_1) - 1));
            _loc7_ = String(_loc7_).replace("[valTURN_2]",Math.abs(int(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].duration_2) - 1));
            _loc7_ = String(_loc7_).replace("[valTURN_3]",Math.abs(int(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].duration_3) - 1));
            _loc7_ = String(_loc7_).replace("[valDAMAGE]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].skill_damage));
            _loc7_ = String(_loc7_).replace("[valLEVEL]",Math.abs(this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv].skill_level));
         }
         if(this.currSkillTree[_loc1_ - 1].lv != 0)
         {
            this.currSkillObj.tooltip = _loc6_.replace("<br>","\n");
            this.currSkillObj.damage = this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1]["skill_damage"];
            this.currSkillObj.cd = this.currSenjutsuData.cooldown;
            this.currSkillObj.sp = this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv - 1]["skill_sp"];
         }
         if(this.currSkillTree[_loc1_ - 1].lv != 10)
         {
            this.nextSkillObj.tooltip = _loc7_.replace("<br>","\n");
            this.nextSkillObj.damage = this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv]["skill_damage"];
            this.nextSkillObj.cd = this.currSenjutsuData.cooldown;
            this.nextSkillObj.sp = this.currSenjutsuData.effect[this.currSkillTree[_loc1_ - 1].lv]["skill_sp"];
            this.nextSkillObj.spcost = this.spbylvArr[this.currSkillTree[_loc1_ - 1].lv];
         }
      }
      
      private function shareResponse(param1:Object) : *
      {
         var _loc2_:Object = null;
         if(Central.main.validateAmfResponse(param1))
         {
            if(Boolean(param1.message) && param1.message == 1)
            {
               Central.main.showInfo(this.isZh ? "每天只限分享一次" : "Share once a day only");
               Central.main.hideAmfLoading();
               return;
            }
            _loc2_ = param1;
            Central.sns.publishFeedById(SNSData.FEED_38,String(_loc2_.wallfeed_id),"","",true);
            Central.main.hideAmfLoading();
         }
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
      
      private function onClickConvert(param1:MouseEvent) : void
      {
         this.mc["getSsMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      private function onClickShowUpGrade(param1:MouseEvent) : void
      {
         this.currSkill = this.currSkillTree[int(param1.currentTarget.parent.name.replace("skill_",""))].id;
         this.mc["upgradeSenjutsuMc"].gotoAndStop("upgrade");
      }
      
      private function onClickView(param1:MouseEvent) : void
      {
         this.currSkill = this.currSkillTree[int(param1.currentTarget.parent.name.replace("skill_",""))].id;
         this.mc["upgradeSenjutsuMc"].gotoAndStop("maximumLevel");
      }
      
      private function onClickSelectTPType(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 1;
         while(_loc2_ < 5)
         {
            this.mc["getSsMc"]["panelMC"]["p" + _loc2_]["highlight"].gotoAndStop(Timeline.IDLE);
            _loc2_++;
         }
         param1.currentTarget["highlight"].gotoAndStop(Timeline.SHOW);
         this.isSelect = true;
         this.currBtnNum = int(param1.currentTarget.name.replace("p",""));
         this.currBtnNum = this.tokenValue[this.currBtnNum - 1];
         this.loadPanelContent();
      }
      
      private function onClickBuySs(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         Central.main.showConfirmation(this.isZh ? "確定購買?" : "Are you sure to buy?",this.buyConfirm,function():*
         {
         });
      }
      
      private function onClickTraining(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("mission_2");
      }
      
      private function onClickUpGrade(param1:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.account.getAccountSessionKey();
         var _loc3_:String = String(Central.main.getMainChar().getData("character_id"));
         var _loc4_:String = this.currSkill;
         var _loc5_:String = _loc2_ + _loc3_ + _loc4_;
         var _loc6_:String = Central.main.getHash(_loc5_);
         var _loc7_:String = Central.main.updateSequence();
         var _loc8_:int = Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS) - int(this.nextSkillObj.spcost);
         Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU_SS,_loc8_);
         Central.main.amfClient.service("SenjutsuService.skillUpdate",[_loc2_,_loc4_,_loc7_,_loc6_],this.upgradeResponse);
         this.loadPanelContent();
         this.hidePopup(param1);
      }
      
      private function hidePopup(param1:MouseEvent) : void
      {
         param1.currentTarget.parent.parent.gotoAndPlay(Timeline.IDLE);
      }
      
      private function onClickHide(param1:MouseEvent) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function onClickShare(param1:MouseEvent) : void
      {
         var _loc2_:* = String(Central.main.account.getAccountSessionKey()) + "32";
         var _loc3_:String = Central.main.updateSequence();
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FriendReward.getFriendReward",[Central.main.account.getAccountSessionKey(),"32","","","",Central.main.getHash(String(_loc2_)),_loc3_],this.shareResponse);
         param1.currentTarget.parent.gotoAndPlay(Timeline.IDLE);
      }
      
      private function onClickHelp(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.cc/game-info/sage_mode-tutorial.php","_blank");
      }
      
      private function onClickSkip(param1:MouseEvent) : void
      {
         param1.currentTarget.parent.gotoAndPlay(Timeline.IDLE);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame11() : *
      {
         this.stop();
         this.onShow(this);
      }
      
      internal function frame16() : *
      {
         this.stop();
         this.onShow(this);
      }
      
      internal function frame22() : *
      {
         stop();
         this.initEquippedSenjutsu(this);
      }
   }
}

