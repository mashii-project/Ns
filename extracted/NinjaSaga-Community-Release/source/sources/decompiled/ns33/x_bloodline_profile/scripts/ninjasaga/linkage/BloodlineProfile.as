package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.MovieClipButton;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.BloodlineData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.SNSData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="120")]
   public class BloodlineProfile extends MovieClip
   {
      
      public var shareBox:MovieClip;
      
      public var lbl_getBP:TextField;
      
      public var SecretMC_2:MovieClip;
      
      public var lbl_currCP:TextField;
      
      public var lbl_currCooldown:TextField;
      
      public var currskillTxt:TextField;
      
      public var skill_icon:MovieClip;
      
      public var convertBtn:MovieClip;
      
      public var lbl_token_title:TextField;
      
      public var SecretMC_1:MovieClip;
      
      public var btnBPMission:MovieClip;
      
      public var btnTrain:MovieClip;
      
      public var btnHelp:SimpleButton;
      
      public var skillNameTxt:TextField;
      
      public var lbl_bp_cost:TextField;
      
      public var bpTxt:TextField;
      
      public var p1:MovieClip;
      
      public var lbl_lvMax:TextField;
      
      public var nextCooldownTxt:TextField;
      
      public var nextDamageTxt:TextField;
      
      public var btnClose:SimpleButton;
      
      public var noClanMc:MovieClip;
      
      public var p2:MovieClip;
      
      public var lbl_BP_title:TextField;
      
      public var nextCPTxt:TextField;
      
      public var lbl_answer:TextField;
      
      public var p3:MovieClip;
      
      public var confirmBox:MovieClip;
      
      public var p4:MovieClip;
      
      public var nextSkillLv:TextField;
      
      public var lbl_nextCooldown:TextField;
      
      public var btnExit:SimpleButton;
      
      public var currCPTxt:TextField;
      
      public var currDamageTxt:TextField;
      
      public var lbl_char_bp:TextField;
      
      public var resetHolder:MovieClip;
      
      public var btnReset:MovieClip;
      
      public var lbl_nextCP:TextField;
      
      public var lbl_youhave:TextField;
      
      public var BloodlineMC:MovieClip;
      
      public var yourBPTxt:TextField;
      
      public var currSkillLv:TextField;
      
      public var skillDescTxt:TextField;
      
      public var lbl_BP:TextField;
      
      public var lbl_bloodline:TextField;
      
      public var lbl_nextPassive:TextField;
      
      public var bpPrice:TextField;
      
      public var lbl_nextDamage:TextField;
      
      public var btnConvertBP:MovieClip;
      
      public var lvMaxTxt:TextField;
      
      public var lbl_question:TextField;
      
      public var lbl_PassiveTxt:TextField;
      
      public var currCooldownTxt:TextField;
      
      public var lbl_currDamage:TextField;
      
      public var nextskillTxt:TextField;
      
      public var yourTokenTxt:TextField;
      
      public var lbl_currPassive:TextField;
      
      private var connectingAmf:Boolean = false;
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const TOTAL_PACKAGE:uint = 4;
      
      private const packageArr:Array = ["p1","p2","p3","p4"];
      
      private const packageDisplayBPArr:Array = ["10","50 + 5","100 + 20","200 + 50"];
      
      private const packageBPArr:Array = ["10","55","120","250"];
      
      private const packageTokenArr:Array = ["20","100","200","400"];
      
      private var BPPackage:uint = 0;
      
      private var tokenPackage:uint = 0;
      
      private const tpbylvArr:Array = ["5","10","25","50","100","200","300","450","600","800"];
      
      private const TOTAL_BL_TREE:uint = 6;
      
      private const TOTAL_SE_TREE:uint = 3;
      
      internal var getMainChar:* = Central.main.getMainChar();
      
      private var char_LV:int = Central.main.getMainChar().getLevel();
      
      private var crystal:uint = 0;
      
      private var converBPpoint:uint = 0;
      
      internal var BloodlineData_Arr:Array = [];
      
      internal var BloodlineSkill_Arr:Array = [];
      
      internal var char_Arr:Array = [];
      
      internal var bl_Arr:Array = [];
      
      internal var se1_Arr:Array = [];
      
      internal var se2_Arr:Array = [];
      
      internal var swap_BL_Arr:Array = [];
      
      internal var swap_SE1_Arr:Array = [];
      
      internal var swap_SE2_Arr:Array = [];
      
      internal var selectID:uint = 0;
      
      internal var BLID_Final:uint = 0;
      
      internal var BLID:uint = 0;
      
      internal var SE1ID:uint = 0;
      
      internal var SE2ID:uint = 0;
      
      internal var selectLV:uint = 0;
      
      internal var selectLV_SE1:uint = 0;
      
      internal var selectLV_SE2:uint = 0;
      
      internal var selectLV_Final:uint = 0;
      
      internal var learn:Boolean;
      
      internal var tmp_val:Object = {};
      
      internal var tmpNewSkillObj:Object = {};
      
      private var reward:Object;
      
      private var dataString:String;
      
      private var skillID:String;
      
      private var bloodlineID:String;
      
      private var skillLv:String;
      
      public var controlMiniBloodlineList:Array = [{
         "id":10,
         "panelNum":1
      },{
         "id":11,
         "panelNum":3
      },{
         "id":12,
         "panelNum":1
      }];
      
      public function BloodlineProfile()
      {
         addFrameScript(0,this.frame1,9,this.frame10,14,this.frame15,19,this.frame20,29,this.frame30);
         super();
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function eventBtnClose(param1:MouseEvent) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function eventBtnGetBP(param1:MouseEvent) : void
      {
         this.gotoAndStop("GetBP");
      }
      
      private function eventMaxLevel(param1:MouseEvent) : void
      {
         this.gotoAndStop("max");
      }
      
      private function eventBtnBPMission(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("mission_2");
      }
      
      private function eventBtnShop(param1:MouseEvent) : void
      {
         Central.panel.getInstance().show("bloodline_shop");
      }
      
      public function showLocalConfirmation(param1:String) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
         this.stop();
         this["confirmBox"]["displayTxt"].text = param1;
         this["confirmBox"]["okBtn"].visible = false;
         this["confirmBox"]["yesBtn"].visible = true;
         this["confirmBox"]["yesBtn"].addEventListener(MouseEvent.CLICK,this.ConfirmUpgrade);
         this["confirmBox"]["noBtn"].visible = true;
         this["confirmBox"]["noBtn"].addEventListener(MouseEvent.CLICK,this.onConfrimIdle);
      }
      
      public function showLocalConvert(param1:String) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
         this.stop();
         this["confirmBox"]["displayTxt"].text = param1;
         this["confirmBox"]["okBtn"].visible = false;
         this["confirmBox"]["yesBtn"].visible = true;
         this["confirmBox"]["yesBtn"].addEventListener(MouseEvent.CLICK,this.ConfirmConvert);
         this["confirmBox"]["noBtn"].visible = true;
         this["confirmBox"]["noBtn"].addEventListener(MouseEvent.CLICK,this.onConfrimIdle);
      }
      
      public function onConfrimIdle(param1:MouseEvent) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
      }
      
      private function errorPackageSelect(param1:MouseEvent) : void
      {
         Central.main.showInfo(Central.main.langLib.get(733));
      }
      
      private function eventBtnConvert(param1:MouseEvent) : void
      {
         if(Account.getAccountBalance() < this.tokenPackage)
         {
            Central.main.showInfo(Central.main.langLib.get(19));
            return;
         }
         if(this.tokenPackage == 0 || this.BPPackage == 0)
         {
            Central.main.showInfo(Central.main.langLib.get(733));
            return;
         }
         this.showLocalConvert(String(Central.main.langLib.get(657)).replace("[valTP]",String(this.BPPackage)).replace("[valToken]",String(this.tokenPackage)));
      }
      
      private function ConfirmConvert(param1:MouseEvent) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.account.getAccountSessionKey();
         var _loc3_:String = Central.main.account.getAccountId();
         var _loc4_:String = String(Central.main.getMainChar().getData("character_id"));
         var _loc5_:String = String(this.tokenPackage);
         var _loc6_:String = Central.main.updateSequence();
         var _loc7_:String = _loc2_ + _loc3_ + _loc4_ + _loc5_;
         var _loc8_:String = Central.main.getHash(_loc7_);
         Central.main.amfClient.service("BloodlineService.convertBP",[_loc2_,_loc3_,_loc4_,_loc5_,_loc6_,_loc8_],this.convertResponse);
      }
      
      private function convertResponse(param1:Object) : void
      {
         var _loc2_:uint = 0;
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.getMainChar().updateData(DBCharacterData.BLOODLINE,int(this.BPPackage) + int(Central.main.getMainChar().getData("character_bloodline")));
            Account.balance = Account.getAccountBalance() - int(this.tokenPackage);
            Central.main.tracking.trackSale(Central.main.tracking.SALE_CONVERT_TP,this.tokenPackage,"0");
            this["yourTokenTxt"].text = Account.getAccountBalance();
            this["yourBPTxt"].text = Central.main.getMainChar().getData("character_bloodline");
            _loc2_ = 0;
            while(_loc2_ < this.TOTAL_PACKAGE)
            {
               this[this.packageArr[_loc2_]].buttonMode = true;
               MovieClipButton.highlight(this[this.packageArr[_loc2_]],false);
               if(!this[this.packageArr[_loc2_]].hasEventListener(MouseEvent.CLICK))
               {
                  this[this.packageArr[_loc2_]].addEventListener(MouseEvent.CLICK,this.eventPackageSelect);
               }
               _loc2_++;
            }
            this["convertBtn"].filters = [this.dimFilter];
            this["convertBtn"].removeEventListener(MouseEvent.CLICK,this.eventBtnConvert);
            Central.main.initButton(this["convertBtn"],this.errorPackageSelect,ButtonData.CONVERTTOKENTOBP);
            Central.main.hideAmfLoading();
         }
      }
      
      private function eventBtnUpgrade(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         if(int(Central.main.getMainChar().getData("character_bloodline")) < int(this.tpbylvArr[this.selectLV_Final]) && this.selectLV_Final != BloodlineData.MAX_SKILL_LEVEL)
         {
            Central.main.showInfo(Central.main.langLib.get(661));
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this.char_Arr.length)
         {
            if(this.selectID == this.char_Arr[_loc2_].skill_id)
            {
               if(this.char_Arr[_loc2_].level >= BloodlineData.MAX_SKILL_LEVEL)
               {
                  this.gotoAndStop("max");
                  return;
               }
            }
            _loc2_++;
         }
         this.tmp_val = this.matchSkillID(this.selectID);
         if(this.tmp_val.token > Account.getAccountBalance())
         {
            Central.main.showInfo(Central.main.langLib.get(19));
            return;
         }
         if(this.learn == false)
         {
            this.selectLV_Final = 0;
         }
         this.ConfirmUpgrade();
      }
      
      private function ConfirmUpgrade(param1:MouseEvent = null) : void
      {
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.account.getAccountSessionKey();
         var _loc3_:String = String(Central.main.getMainChar().getData("character_id"));
         var _loc4_:String = String(this.BLID_Final);
         var _loc5_:String = String(this.selectID);
         var _loc6_:String = String(this.selectLV_Final + 1);
         var _loc7_:String = Central.main.updateSequence();
         var _loc8_:String = _loc2_ + _loc3_ + _loc4_ + _loc5_ + _loc6_;
         var _loc9_:String = Central.main.getHash(_loc8_);
         this.skillID = _loc5_;
         this.bloodlineID = _loc4_;
         this.skillLv = _loc6_;
         this.dataString = _loc4_ + "|" + _loc5_ + "|" + _loc6_;
         Central.main.amfClient.service("BloodlineService.skillUpdate",[_loc2_,_loc3_,_loc4_,_loc5_,_loc6_,_loc7_,_loc9_],this.upgradeResponse);
      }
      
      private function upgradeResponse(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:uint = 0;
         var _loc4_:Boolean = false;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:* = null;
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            _loc2_ = [];
            _loc3_ = 0;
            while(_loc3_ < this.char_Arr.length)
            {
               if(this.selectID == this.char_Arr[_loc3_].skill_id)
               {
                  _loc2_.push(this.char_Arr[_loc3_]);
               }
               _loc3_++;
            }
            if(_loc2_.length > 0)
            {
            }
            this.tmpNewSkillObj = {};
            if(_loc2_.length == 0)
            {
               this.tmpNewSkillObj = this.matchSkillID(this.selectID);
            }
            this.char_Arr = [];
            _loc4_ = false;
            _loc5_ = {};
            for each(_loc6_ in Central.main.getMainChar().bloodline)
            {
               if(_loc6_.skill_id == this.selectID)
               {
                  _loc6_.level = uint(_loc6_.level) + 1;
               }
               if(_loc6_.skill_id)
               {
                  this.char_Arr.push(_loc6_);
               }
               if(!_loc6_.skill_id && _loc6_.bloodline_id != this.tmpNewSkillObj.bloodline_id)
               {
                  this.char_Arr.push(_loc6_);
               }
               if(_loc2_.length == 0 && Central.main.BLOODLINE_SKILL_DATA["bloodline_" + this.tmpNewSkillObj.skill_id].bloodline_id == _loc6_.bloodline_id && _loc4_ == false)
               {
                  _loc5_ = {};
                  _loc5_.bloodline_id = this.tmpNewSkillObj.bloodline_id;
                  _loc5_.skill_id = this.selectID;
                  _loc5_.level = 1;
                  this.char_Arr.push(_loc5_);
                  _loc4_ = true;
               }
            }
            if(_loc4_ == false)
            {
               if(_loc2_.length == 0)
               {
                  _loc5_ = {};
                  _loc5_.bloodline_id = this.tmpNewSkillObj.bloodline_id;
                  _loc5_.skill_id = this.selectID;
                  _loc5_.level = 1;
                  this.char_Arr.push(_loc5_);
                  _loc4_ = true;
               }
            }
            Central.main.getMainChar().bloodline = this.char_Arr;
            Central.main.getMainChar().Add_Dbchar_Bloodline(Central.main.getMainChar().bloodline);
            _loc7_ = int(param1.remain_bp);
            Central.main.getMainChar().updateData(DBCharacterData.BLOODLINE,_loc7_);
            this.selectLV = 0;
            this.gotoAndPlay("show");
            if(this.tmpNewSkillObj.skill_id)
            {
               if(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.tmpNewSkillObj.skill_id).replace("skill","")].bloodline_type == BloodlineData.SKILL_TYPE_ACTIVE)
               {
                  _loc11_ = "swf/skills/" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.tmpNewSkillObj.skill_id).replace("skill","")].swf_name + ".swf";
                  Central.main.loadSwf([_loc11_],this.previewLoadFinish,null,Central.main.langLib.get(100) + " ");
               }
               else if(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.tmpNewSkillObj.skill_id).replace("skill","")].bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE && String(this.tmpNewSkillObj.skill_id).replace("skill","") == "1022")
               {
                  _loc11_ = "swf/skills/" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.tmpNewSkillObj.skill_id).replace("skill","")].swf_name + ".swf";
                  Central.main.loadSwf([_loc11_],this.previewLoadFinish,null,Central.main.langLib.get(100) + " ");
               }
            }
            _loc8_ = Central.main.account.getAccountSessionKey();
            _loc9_ = _loc8_ + "7" + this.dataString;
            _loc10_ = Central.main.updateSequence();
         }
         else
         {
            Out.debug(this,"skillUpdate NOT OK!");
         }
      }
      
      private function respondFriendReward(param1:Object) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:String = null;
         if(Central.main.validateAmfResponse(param1))
         {
            this.connectingAmf = false;
            this.reward = param1;
            if(this.reward.error == "")
            {
               _loc2_ = this["shareBox"];
               _loc2_.gotoAndStop(Timeline.SHOW);
               _loc3_ = new LoadingMc();
               _loc2_["iconHolder"].addChild(_loc3_);
               _loc4_ = new MovieClip();
               _loc2_["iconHolder"].addChild(_loc4_);
               Central.main.initButton(_loc2_["skipBtn"],this.hideShareBox,ButtonData.SKIP);
               _loc5_ = Central.main.getHash(String(String(this.reward.status) + String(this.reward.reward_type) + String(this.reward.reward_amount) + String(this.reward.reward_id) + String(this.reward.wallfeed_id)));
               if(int(this.reward.status) > 0)
               {
                  if(_loc5_ == this.reward.hash_str)
                  {
                     if(this.reward.reward_id == "1220")
                     {
                        if(Central.main.BLOODLINE_DATA["bloodline" + this.bloodlineID].type == BloodlineData.SKILL_TYPE_BLOODLINE)
                        {
                           Central.main.initButton(_loc2_["shareBtn"],this.onPublishReward,ButtonData.SHARETP);
                           _loc2_["feedTitleTxt"].text = Central.main.langLib.get(792);
                           _loc2_["feedCaptionTxt"].text = String(Central.main.langLib.get(793)).replace("[value]",this.reward.reward_amount.toString()).replace("[talent]",String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.skillID].name));
                           Central.main.proc.loadIcon("wf_22",_loc4_,"wf_22",null);
                        }
                        else if(Central.main.BLOODLINE_DATA["bloodline" + this.bloodlineID].type == BloodlineData.SKILL_TYPE_SECRET)
                        {
                           Central.main.initButton(_loc2_["shareBtn"],this.onPublishReward,ButtonData.SHARETP);
                           _loc2_["feedTitleTxt"].text = Central.main.langLib.get(794);
                           _loc2_["feedCaptionTxt"].text = String(Central.main.langLib.get(795)).replace("[value]",this.reward.reward_amount.toString()).replace("[talent]",String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.skillID].name));
                           Central.main.proc.loadIcon("wf_22",_loc4_,"wf_22",null);
                        }
                     }
                  }
                  else
                  {
                     Central.main.onError("120","");
                  }
               }
            }
            else
            {
               this["shareBox"].gotoAndStop(Timeline.IDLE);
            }
         }
      }
      
      private function onPublishReward(param1:MouseEvent) : void
      {
         var _loc2_:String = Central.main.getHash(String(String(this.reward.status) + String(this.reward.reward_type) + String(this.reward.reward_amount) + String(this.reward.reward_id) + String(this.reward.wallfeed_id)));
         if(int(this.reward.status) > 0)
         {
            if(_loc2_ == this.reward.hash_str)
            {
               Central.sns.publishShareFeed(SNSData.FEED_FR_UPGRADE_BLOODLINE,this.reward.wallfeed_id,String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.skillID].name),String(this.skillLv));
            }
            else
            {
               Central.main.onError("120","");
            }
         }
         this.hideShareBox(param1);
      }
      
      private function hideShareBox(param1:MouseEvent) : void
      {
         this["shareBox"].gotoAndStop(Timeline.IDLE);
      }
      
      private function previewLoadFinish(param1:Object = null) : void
      {
         if(param1)
         {
            Central.skill.setSkill(this.tmpNewSkillObj.skill_id,param1["swf/skills/" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.tmpNewSkillObj.skill_id).replace("skill","")].swf_name + ".swf"]);
         }
         var _loc2_:Array = Central.main.getMainChar().getSkillListArr();
         Central.main.getMainChar().setSkillList(_loc2_);
      }
      
      private function upgradeSkill(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = MovieClip(param1.currentTarget);
         var _loc5_:uint = 0;
         this.BLID_Final = 0;
         this.selectLV_Final = 0;
         var _loc6_:String = String(_loc4_.data.skill_id);
         var _loc7_:String = "";
         _loc7_ = _loc6_.slice(5);
         this.selectID = int(_loc7_);
         _loc5_ = 0;
         while(_loc5_ < this.bl_Arr.length)
         {
            if(this.selectID == this.bl_Arr[_loc5_].skill_id)
            {
               this.selectLV = this.bl_Arr[_loc5_].level;
            }
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < this.se1_Arr.length)
         {
            if(this.selectID == this.se1_Arr[_loc5_].skill_id)
            {
               this.selectLV_SE1 = this.se1_Arr[_loc5_].level;
            }
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < this.se2_Arr.length)
         {
            if(this.selectID == this.se2_Arr[_loc5_].skill_id)
            {
               this.selectLV_SE2 = this.se2_Arr[_loc5_].level;
            }
            _loc5_++;
         }
         if(this.selectLV == BloodlineData.MAX_SKILL_LEVEL && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.BLID))
         {
            this.gotoAndStop("max");
            return;
         }
         if(_loc4_.data.dependency == "" && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.BLID))
         {
            this.BLID_Final = this.BLID;
            this.selectLV_Final = this.selectLV;
            this.gotoAndStop("train");
            return;
         }
         if(this.bl_Arr.length >= 2 && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.BLID))
         {
            _loc2_ = [];
            _loc3_ = 0;
            _loc5_ = 0;
            loop3:
            while(_loc5_ < this.bl_Arr.length)
            {
               _loc2_ = _loc4_.data.dependency.split(",");
               _loc3_ = 0;
               while(true)
               {
                  if(_loc3_ >= _loc2_.length)
                  {
                     _loc5_++;
                     continue loop3;
                  }
                  if(_loc2_[_loc3_] == this.bl_Arr[_loc5_].skill_id)
                  {
                     break;
                  }
                  _loc3_++;
               }
               if(this.bl_Arr[_loc5_].level >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
               {
                  this.BLID_Final = this.BLID;
                  this.selectLV_Final = this.selectLV;
                  this.gotoAndStop("train");
                  return;
               }
               Central.main.showInfo(Central.main.langLib.get(659));
               return;
            }
         }
         if(this.selectLV_SE1 == BloodlineData.MAX_SKILL_LEVEL && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.SE1ID))
         {
            this.gotoAndStop("max");
            return;
         }
         if(_loc4_.data.dependency == "" && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.SE1ID))
         {
            this.BLID_Final = this.SE1ID;
            this.selectLV_Final = this.selectLV_SE1;
            this.gotoAndStop("train");
            return;
         }
         if(this.se1_Arr.length >= 2 && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.SE1ID))
         {
            _loc5_ = 0;
            while(_loc5_ < this.se1_Arr.length)
            {
               if(_loc4_.data.dependency == this.se1_Arr[_loc5_].skill_id)
               {
                  if(this.se1_Arr[_loc5_].level >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
                  {
                     this.BLID_Final = this.SE1ID;
                     this.selectLV_Final = this.selectLV_SE1;
                     this.gotoAndStop("train");
                     return;
                  }
                  Central.main.showInfo(Central.main.langLib.get(659));
                  return;
               }
               _loc5_++;
            }
         }
         if(this.selectLV_SE2 == BloodlineData.MAX_SKILL_LEVEL && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.SE2ID))
         {
            this.gotoAndStop("max");
            return;
         }
         if(_loc4_.data.dependency == "" && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.SE2ID))
         {
            this.BLID_Final = this.SE2ID;
            this.selectLV_Final = this.selectLV_SE2;
            this.gotoAndStop("train");
            return;
         }
         if(this.se2_Arr.length >= 2 && String(Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + this.selectID].bloodline_id) == String(this.SE2ID))
         {
            _loc5_ = 0;
            while(_loc5_ < this.se2_Arr.length)
            {
               if(_loc4_.data.dependency == this.se2_Arr[_loc5_].skill_id)
               {
                  if(this.se2_Arr[_loc5_].level >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
                  {
                     this.BLID_Final = this.SE2ID;
                     this.selectLV_Final = this.selectLV_SE2;
                     this.gotoAndStop("train");
                     return;
                  }
                  Central.main.showInfo(Central.main.langLib.get(659));
                  return;
               }
               _loc5_++;
            }
         }
      }
      
      private function upgradeNewSkill(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:* = null;
         var _loc9_:MovieClip = MovieClip(param1.currentTarget);
         var _loc10_:uint = 0;
         this.BLID_Final = 0;
         this.selectID = 0;
         this.selectLV_Final = 0;
         if(_loc9_.item.skill_id != this.selectID)
         {
            this.BloodlineSkill_Arr.sortOn("skill_id",Array.CASEINSENSITIVE);
            _loc4_ = "";
            _loc10_ = 0;
            while(_loc10_ < this.BloodlineSkill_Arr.length)
            {
               _loc3_ = String(this.BloodlineSkill_Arr[_loc10_].skill_id);
               _loc4_ = _loc3_.slice(5);
               if(_loc9_.item.skill_id == _loc4_)
               {
                  _loc2_ = this.BloodlineSkill_Arr[_loc10_].dependency;
               }
               _loc10_++;
            }
            _loc10_ = 0;
            while(_loc10_ < this.char_Arr.length)
            {
               if(_loc2_ == this.char_Arr[_loc10_].skill_id && _loc2_ != "")
               {
                  if(this.char_Arr[_loc10_].level >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
                  {
                     this.BLID_Final = _loc9_.item.bloodline_id;
                     this.selectID = _loc9_.item.skill_id;
                     this.selectLV_Final = 0;
                     this.gotoAndStop("train");
                     return;
                  }
                  Central.main.showInfo(Central.main.langLib.get(659));
                  return;
               }
               if(_loc2_ == "")
               {
                  this.BLID_Final = _loc9_.item.bloodline_id;
                  this.selectID = _loc9_.item.skill_id;
                  this.selectLV_Final = 0;
                  this.gotoAndStop("train");
                  return;
               }
               _loc10_++;
            }
            _loc5_ = [];
            _loc6_ = 0;
            _loc7_ = 0;
            _loc10_ = 0;
            while(_loc10_ < this.char_Arr.length)
            {
               _loc5_ = _loc2_.split(",");
               if(_loc5_[0] == this.char_Arr[_loc10_].skill_id)
               {
                  _loc6_ = uint(this.char_Arr[_loc10_].level);
               }
               if(_loc5_[1] == this.char_Arr[_loc10_].skill_id)
               {
                  _loc7_ = uint(this.char_Arr[_loc10_].level);
               }
               _loc10_++;
            }
            if(_loc6_ >= int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc7_ >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
            {
               this.BLID_Final = _loc9_.item.bloodline_id;
               this.selectID = _loc9_.item.skill_id;
               this.selectLV_Final = 0;
               this.gotoAndStop("train");
               return;
            }
            if(_loc6_ < int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc7_ < int(BloodlineData.MAX_SKILL_LEVEL / 2))
            {
               _loc8_ = "";
               if(_loc5_[0])
               {
                  _loc8_ += Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + _loc5_[0]].name;
               }
               if(_loc5_[1])
               {
                  if(String(_loc8_).length > 0)
                  {
                     _loc8_ += " & ";
                  }
                  _loc8_ += Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + _loc5_[1]].name;
               }
               Central.main.showInfo(Central.main.langLib.get(659));
               return;
            }
            if(_loc6_ < int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc7_ >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
            {
               Central.main.showInfo(Central.main.langLib.get(659));
               return;
            }
            if(_loc6_ >= int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc7_ < int(BloodlineData.MAX_SKILL_LEVEL / 2))
            {
               Central.main.showInfo(Central.main.langLib.get(659));
               return;
            }
         }
      }
      
      private function breakArr() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:Array = [{
            "skill_id":1023,
            "bloodline_id":1,
            "mc":"1"
         },{
            "skill_id":1024,
            "bloodline_id":1,
            "mc":"2"
         },{
            "skill_id":1019,
            "bloodline_id":1,
            "mc":"3"
         },{
            "skill_id":1020,
            "bloodline_id":1,
            "mc":"4"
         },{
            "skill_id":1021,
            "bloodline_id":1,
            "mc":"5"
         },{
            "skill_id":1022,
            "bloodline_id":1,
            "mc":"6"
         },{
            "skill_id":1007,
            "bloodline_id":2,
            "mc":"1"
         },{
            "skill_id":1025,
            "bloodline_id":2,
            "mc":"2"
         },{
            "skill_id":1008,
            "bloodline_id":2,
            "mc":"3"
         },{
            "skill_id":1026,
            "bloodline_id":2,
            "mc":"4"
         },{
            "skill_id":1009,
            "bloodline_id":2,
            "mc":"5"
         },{
            "skill_id":1010,
            "bloodline_id":2,
            "mc":"6"
         },{
            "skill_id":1027,
            "bloodline_id":3,
            "mc":"1"
         },{
            "skill_id":1004,
            "bloodline_id":3,
            "mc":"2"
         },{
            "skill_id":1005,
            "bloodline_id":3,
            "mc":"3"
         },{
            "skill_id":1028,
            "bloodline_id":3,
            "mc":"4"
         },{
            "skill_id":1029,
            "bloodline_id":3,
            "mc":"5"
         },{
            "skill_id":1006,
            "bloodline_id":3,
            "mc":"6"
         },{
            "skill_id":1015,
            "bloodline_id":4,
            "mc":"1"
         },{
            "skill_id":1016,
            "bloodline_id":4,
            "mc":"2"
         },{
            "skill_id":1030,
            "bloodline_id":4,
            "mc":"3"
         },{
            "skill_id":1031,
            "bloodline_id":4,
            "mc":"4"
         },{
            "skill_id":1017,
            "bloodline_id":4,
            "mc":"5"
         },{
            "skill_id":1018,
            "bloodline_id":4,
            "mc":"6"
         },{
            "skill_id":1032,
            "bloodline_id":5,
            "mc":"1"
         },{
            "skill_id":1013,
            "bloodline_id":5,
            "mc":"2"
         },{
            "skill_id":1014,
            "bloodline_id":5,
            "mc":"3"
         },{
            "skill_id":1033,
            "bloodline_id":6,
            "mc":"1"
         },{
            "skill_id":1002,
            "bloodline_id":6,
            "mc":"2"
         },{
            "skill_id":1003,
            "bloodline_id":6,
            "mc":"3"
         },{
            "skill_id":1034,
            "bloodline_id":7,
            "mc":"1"
         },{
            "skill_id":1011,
            "bloodline_id":7,
            "mc":"2"
         },{
            "skill_id":1012,
            "bloodline_id":7,
            "mc":"3"
         },{
            "skill_id":1035,
            "bloodline_id":8,
            "mc":"1"
         },{
            "skill_id":1000,
            "bloodline_id":8,
            "mc":"2"
         },{
            "skill_id":1001,
            "bloodline_id":8,
            "mc":"3"
         },{
            "skill_id":1036,
            "bloodline_id":9,
            "mc":"1"
         },{
            "skill_id":1037,
            "bloodline_id":9,
            "mc":"2"
         },{
            "skill_id":1038,
            "bloodline_id":9,
            "mc":"3"
         },{
            "skill_id":1041,
            "bloodline_id":10,
            "mc":"1"
         },{
            "skill_id":1042,
            "bloodline_id":10,
            "mc":"2"
         },{
            "skill_id":1043,
            "bloodline_id":10,
            "mc":"3"
         },{
            "skill_id":1044,
            "bloodline_id":10,
            "mc":"4"
         },{
            "skill_id":1045,
            "bloodline_id":10,
            "mc":"5"
         },{
            "skill_id":1046,
            "bloodline_id":10,
            "mc":"6"
         },{
            "skill_id":1047,
            "bloodline_id":11,
            "mc":"1"
         },{
            "skill_id":1048,
            "bloodline_id":11,
            "mc":"2"
         },{
            "skill_id":1049,
            "bloodline_id":11,
            "mc":"3"
         },{
            "skill_id":1050,
            "bloodline_id":11,
            "mc":"4"
         },{
            "skill_id":1051,
            "bloodline_id":11,
            "mc":"5"
         },{
            "skill_id":1052,
            "bloodline_id":11,
            "mc":"6"
         }];
         this.swap_BL_Arr = [];
         this.swap_SE1_Arr = [];
         this.swap_SE2_Arr = [];
         this.bl_Arr = [];
         this.se1_Arr = [];
         this.se2_Arr = [];
         var _loc6_:uint = 1;
         var _loc7_:int = 9999;
         var _loc8_:Boolean = false;
         var _loc9_:String = "";
         _loc3_ = 0;
         while(_loc3_ < this.char_Arr.length)
         {
            _loc4_ = 0;
            while(_loc4_ < this.BloodlineData_Arr.length)
            {
               _loc1_ = String(this.BloodlineData_Arr[_loc4_].id);
               _loc2_ = "";
               _loc2_ = _loc1_.slice(9);
               if(this.char_Arr[_loc3_].bloodline_id == _loc2_)
               {
                  _loc9_ = String(this.BloodlineData_Arr[_loc4_].type);
               }
               _loc4_++;
            }
            if(_loc9_ == String(BloodlineData.SKILL_TYPE_BLOODLINE))
            {
               if(this.char_Arr[_loc3_].bloodline_id != "")
               {
                  this.bl_Arr.push(this.char_Arr[_loc3_]);
                  this.BLID = this.char_Arr[_loc3_].bloodline_id;
               }
            }
            else if(_loc9_ == String(BloodlineData.SKILL_TYPE_SECRET))
            {
               if(_loc6_ != 1)
               {
                  if(_loc7_ != this.char_Arr[_loc3_].bloodline_id)
                  {
                     _loc8_ = true;
                  }
               }
               if(_loc8_ == false)
               {
                  this.se1_Arr.push(this.char_Arr[_loc3_]);
                  this.SE1ID = this.char_Arr[_loc3_].bloodline_id;
                  _loc6_++;
               }
               else if(_loc8_ == true)
               {
                  this.se2_Arr.push(this.char_Arr[_loc3_]);
                  this.SE2ID = this.char_Arr[_loc3_].bloodline_id;
               }
               _loc7_ = int(this.char_Arr[_loc3_].bloodline_id);
            }
            _loc3_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc5_.length)
         {
            if(_loc5_[_loc4_].bloodline_id == this.BLID)
            {
               this.swap_BL_Arr.push(_loc5_[_loc4_]);
            }
            _loc4_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc5_.length)
         {
            if(_loc5_[_loc4_].bloodline_id == this.SE1ID)
            {
               this.swap_SE1_Arr.push(_loc5_[_loc4_]);
            }
            _loc4_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc5_.length)
         {
            if(_loc5_[_loc4_].bloodline_id == this.SE2ID)
            {
               this.swap_SE2_Arr.push(_loc5_[_loc4_]);
            }
            _loc4_++;
         }
      }
      
      private function matchSkillID(param1:uint) : Object
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         this.BloodlineSkill_Arr.sortOn("skill_id",Array.CASEINSENSITIVE);
         var _loc4_:Object = {};
         var _loc5_:uint = 0;
         while(_loc5_ < this.BloodlineSkill_Arr.length)
         {
            _loc2_ = String(this.BloodlineSkill_Arr[_loc5_].skill_id);
            _loc3_ = "";
            _loc3_ = _loc2_.slice(5);
            if(param1 == uint(_loc3_))
            {
               _loc4_ = this.BloodlineSkill_Arr[_loc5_];
            }
            _loc5_++;
         }
         return _loc4_;
      }
      
      private function clearSkillTree() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:uint = 0;
         var _loc3_:MovieClip = this["BloodlineMC"];
         var _loc4_:MovieClip = this["SecretMC_1"];
         var _loc5_:MovieClip = this["SecretMC_2"];
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc3_.gotoAndStop("BLSkill_" + _loc2_);
            _loc1_ = 1;
            while(_loc1_ <= this.TOTAL_BL_TREE)
            {
               _loc3_["btnUpgrade_" + _loc1_].data = "";
               _loc3_["btnUpgrade_" + _loc1_].item = "";
               _loc3_["skillLvTxt_" + _loc1_].text = "";
               GF.removeAllChild(_loc3_["skill_" + _loc1_]["holder"]);
               _loc3_["btnUpgrade_" + _loc1_]["detailBtn"].visible = false;
               _loc3_["btnUpgrade_" + _loc1_]["addBtnDim"].visible = false;
               _loc3_["btnUpgrade_" + _loc1_]["addBtn"].visible = false;
               _loc3_["btnUpgrade_" + _loc1_].filters = null;
               Central.main.hideDynamicTooltip(_loc3_["btnUpgrade_" + _loc1_]);
               _loc1_++;
            }
            _loc2_++;
         }
         _loc1_ = 1;
         while(_loc1_ <= this.TOTAL_SE_TREE)
         {
            _loc4_.gotoAndStop("SecSkill_1");
            _loc4_["btnUpgrade_" + _loc1_].data = "";
            _loc4_["btnUpgrade_" + _loc1_].item = "";
            _loc4_["skillLvTxt_" + _loc1_].text = "";
            GF.removeAllChild(_loc4_["skill_" + _loc1_]["holder"]);
            _loc4_["btnUpgrade_" + _loc1_]["detailBtn"].visible = false;
            _loc4_["btnUpgrade_" + _loc1_]["addBtnDim"].visible = false;
            _loc4_["btnUpgrade_" + _loc1_]["addBtn"].visible = false;
            _loc4_["btnUpgrade_" + _loc1_].filters = null;
            Central.main.hideDynamicTooltip(_loc4_["btnUpgrade_" + _loc1_]);
            _loc5_.gotoAndStop("SecSkill_1");
            _loc5_["btnUpgrade_" + _loc1_].data = "";
            _loc5_["btnUpgrade_" + _loc1_].item = "";
            _loc5_["skillLvTxt_" + _loc1_].text = "";
            GF.removeAllChild(_loc5_["skill_" + _loc1_]["holder"]);
            _loc5_["btnUpgrade_" + _loc1_]["detailBtn"].visible = false;
            _loc5_["btnUpgrade_" + _loc1_]["addBtnDim"].visible = false;
            _loc5_["btnUpgrade_" + _loc1_]["addBtn"].visible = false;
            _loc5_["btnUpgrade_" + _loc1_].filters = null;
            Central.main.hideDynamicTooltip(_loc5_["btnUpgrade_" + _loc1_]);
            _loc1_++;
         }
         _loc3_.gotoAndStop("default");
         _loc3_["lbl_BLSkillName"].text = Central.main.langLib.titleTxt(TitleData.BLOODLINE);
         _loc3_["defaultBloodlineTxt"].text = Central.main.langLib.get(21);
         if(uint(this.char_LV) >= BloodlineData.BLOODLINE_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
         {
            _loc3_["btnDiscover"].filters = null;
            Central.main.initButton(_loc3_["btnDiscover"],this.eventBtnShop,ButtonData.DISCOVER);
         }
         else
         {
            _loc3_["btnDiscover"].stop();
            _loc3_["btnDiscover"].filters = [this.dimFilter];
            _loc3_["btnDiscover"]["clickMask"].buttonMode = false;
            _loc3_["btnDiscover"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.DISCOVER);
         }
         _loc4_.gotoAndStop("default");
         _loc4_["SecSkillNameTxt"].text = Central.main.langLib.titleTxt(TitleData.FIRSTSECRET);
         _loc4_["defaultSecretTxt"].text = Central.main.langLib.get(730);
         if(uint(this.char_LV) >= BloodlineData.SECRET1_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
         {
            _loc4_["btnDiscover"].filters = null;
            Central.main.initButton(_loc4_["btnDiscover"],this.eventBtnShop,ButtonData.DISCOVER);
         }
         else
         {
            _loc4_["btnDiscover"].stop();
            _loc4_["btnDiscover"].filters = [this.dimFilter];
            _loc4_["btnDiscover"]["clickMask"].buttonMode = false;
            _loc4_["btnDiscover"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.DISCOVER);
         }
         _loc5_.gotoAndStop("default");
         _loc5_["SecSkillNameTxt"].text = Central.main.langLib.titleTxt(TitleData.SECONDSECRET);
         _loc5_["defaultSecretTxt"].text = Central.main.langLib.get(731);
         if(uint(this.char_LV) >= BloodlineData.SECRET2_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6)
         {
            _loc5_["btnDiscover"].filters = null;
            Central.main.initButton(_loc5_["btnDiscover"],this.eventBtnShop,ButtonData.DISCOVER);
         }
         else
         {
            _loc5_["btnDiscover"].stop();
            _loc5_["btnDiscover"].filters = [this.dimFilter];
            _loc5_["btnDiscover"]["clickMask"].buttonMode = false;
            _loc5_["btnDiscover"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.DISCOVER);
         }
      }
      
      private function checkUserSkill() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:* = undefined;
         this.clearSkillTree();
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:uint = 1;
         var _loc9_:uint = 1;
         var _loc10_:uint = 1;
         var _loc11_:MovieClip = this["BloodlineMC"];
         var _loc12_:MovieClip = this["SecretMC_1"];
         var _loc13_:MovieClip = this["SecretMC_2"];
         var _loc14_:Object = {};
         var _loc15_:String = "";
         var _loc16_:Array = [];
         var _loc17_:Object = {};
         var _loc18_:* = "";
         var _loc19_:Object = {};
         var _loc20_:String = "";
         var _loc21_:Array = [];
         var _loc22_:Array = [];
         var _loc23_:Array = [];
         var _loc24_:Array = [];
         var _loc25_:Array = [];
         var _loc26_:Array = [];
         this.bl_Arr = [];
         this.se1_Arr = [];
         this.se2_Arr = [];
         if(Central.main.getMainChar().getLevel() >= BloodlineData.BLOODLINE_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
         {
            this.breakArr();
            if(this.bl_Arr.length > 0 || this.se1_Arr.length > 0 || this.se2_Arr.length > 0)
            {
               this["btnReset"].visible = true;
               Central.main.initButton(this["btnReset"],this.resetBloodline,ButtonData.RESET_JUTSU);
            }
            else
            {
               this["btnReset"].visible = false;
               Central.main.disableButton(this["btnReset"],this.resetBloodline,ButtonData.RESET_JUTSU);
            }
            _loc7_ = 0;
            while(_loc7_ < this.bl_Arr.length)
            {
               if(this.bl_Arr[_loc7_].bloodline_id)
               {
                  _loc3_ = this.isContorlMiniBloodlinePanel(this.bl_Arr[_loc7_].bloodline_id);
                  if(_loc3_ != -1)
                  {
                     _loc11_.gotoAndStop("BLSkill_" + _loc3_);
                  }
                  else
                  {
                     _loc11_.gotoAndStop("BLSkill_" + this.bl_Arr[_loc7_].bloodline_id);
                  }
                  _loc4_ = 0;
                  while(_loc4_ < this.BloodlineData_Arr.length)
                  {
                     if(this.BloodlineData_Arr[_loc4_].id == String("bloodline" + this.bl_Arr[_loc7_].bloodline_id))
                     {
                        _loc11_["lbl_BLSkillName"].text = this.BloodlineData_Arr[_loc4_].name;
                     }
                     _loc4_++;
                  }
                  _loc4_ = 0;
                  while(_loc4_ < this.bl_Arr.length)
                  {
                     _loc18_ = "";
                     _loc19_ = {};
                     _loc14_ = this.matchSkillID(this.bl_Arr[_loc4_].skill_id);
                     if(this.bl_Arr[_loc4_].level)
                     {
                        _loc5_ = 0;
                        while(_loc5_ < BloodlineData.MAX_SKILL_LEVEL)
                        {
                           if(_loc14_.effect[_loc5_].skill_level == this.bl_Arr[_loc4_].level)
                           {
                              _loc19_ = _loc14_.effect[_loc5_];
                           }
                           _loc5_++;
                        }
                     }
                     _loc20_ = _loc14_.tooltip;
                     if(this.bl_Arr[_loc4_].level >= 1)
                     {
                        if(String(_loc19_.effect_requirement_1).length > 0)
                        {
                           _loc21_ = _loc19_.effect_requirement_1.split("|");
                        }
                        if(String(_loc19_.effect_requirement_2).length > 0)
                        {
                           _loc22_ = _loc19_.effect_requirement_2.split("|");
                        }
                        if(String(_loc19_.effect_requirement_3).length > 0)
                        {
                           _loc23_ = _loc19_.effect_requirement_3.split("|");
                        }
                        _loc20_ = String(_loc20_).replace(/\[valCHANCETOEFFECT_1\]/g,Math.abs(_loc19_.effect_chancetoeffect_1));
                        _loc20_ = String(_loc20_).replace(/\[valCHANCETOEFFECT_2\]/g,Math.abs(_loc19_.effect_chancetoeffect_2));
                        _loc20_ = String(_loc20_).replace(/\[valCHANCETOEFFECT_3\]/g,Math.abs(_loc19_.effect_chancetoeffect_3));
                        _loc20_ = String(_loc20_).replace(/\[valCHANCETOHIT_1\]/g,Math.abs(_loc19_.effect_chancetohit_1));
                        _loc20_ = String(_loc20_).replace(/\[valCHANCETOHIT_2\]/g,Math.abs(_loc19_.effect_chancetohit_2));
                        _loc20_ = String(_loc20_).replace(/\[valCHANCETOHIT_3\]/g,Math.abs(_loc19_.effect_chancetohit_3));
                        _loc20_ = String(_loc20_).replace(/\[valAMOUNT_1\]/g,Math.abs(_loc19_.effect_amount_1));
                        _loc20_ = String(_loc20_).replace(/\[valAMOUNT_2\]/g,Math.abs(_loc19_.effect_amount_2));
                        _loc20_ = String(_loc20_).replace(/\[valAMOUNT_3\]/g,Math.abs(_loc19_.effect_amount_3));
                        _loc20_ = String(_loc20_).replace(/\[val100minusAMOUNT_1\]/g,String(100 - Number(_loc19_.effect_amount_1)));
                        _loc20_ = String(_loc20_).replace(/\[val100minusAMOUNT_2\]/g,String(100 - Number(_loc19_.effect_amount_2)));
                        _loc20_ = String(_loc20_).replace(/\[val100minusAMOUNT_3\]/g,String(100 - Number(_loc19_.effect_amount_3)));
                        _loc20_ = String(_loc20_).replace(/\[val100plusAMOUNT_1\]/g,String(100 + Number(_loc19_.effect_amount_1)));
                        _loc20_ = String(_loc20_).replace(/\[val100plusAMOUNT_2\]/g,String(100 + Number(_loc19_.effect_amount_2)));
                        _loc20_ = String(_loc20_).replace(/\[val100plusAMOUNT_3\]/g,String(100 + Number(_loc19_.effect_amount_3)));
                        _loc20_ = String(_loc20_).replace(/\[valTURN_1\]/g,Math.abs(int(_loc19_.duration_1) - 1));
                        _loc20_ = String(_loc20_).replace(/\[valTURN_2\]/g,Math.abs(int(_loc19_.duration_2) - 1));
                        _loc20_ = String(_loc20_).replace(/\[valTURN_3\]/g,Math.abs(int(_loc19_.duration_3) - 1));
                        _loc20_ = String(_loc20_).replace(/\[valDAMAGE\]/g,Math.abs(_loc19_.skill_damage));
                        _loc20_ = String(_loc20_).replace(/\[valLEVEL\]/g,Math.abs(_loc19_.skill_level));
                        if(_loc21_.length > 0)
                        {
                           _loc20_ = String(_loc20_).replace(/\[valreqAMOUNT_1\]/g,Math.abs(_loc21_[3]));
                        }
                        if(_loc22_.length > 0)
                        {
                           _loc20_ = String(_loc20_).replace(/\[valreqAMOUNT_2\]/g,Math.abs(_loc22_[3]));
                        }
                        if(_loc23_.length > 0)
                        {
                           _loc20_ = String(_loc20_).replace(/\[valreqAMOUNT_3\]/g,Math.abs(_loc23_[3]));
                        }
                     }
                     else
                     {
                        _loc20_ = "";
                     }
                     _loc5_ = 0;
                     while(_loc5_ < this.swap_BL_Arr.length)
                     {
                        if(this.bl_Arr[_loc4_].skill_id == this.swap_BL_Arr[_loc5_].skill_id)
                        {
                           _loc1_ = _loc11_["skill_" + this.swap_BL_Arr[_loc5_].mc]["holder"];
                           _loc11_["skillLvTxt_" + this.swap_BL_Arr[_loc5_].mc].text = Central.main.langLib.titleTxt(TitleData.LV) + ": " + this.bl_Arr[_loc4_].level + "/10";
                           if(this.bl_Arr[_loc4_].level == BloodlineData.MAX_SKILL_LEVEL)
                           {
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["detailBtn"].visible = true;
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["addBtnDim"].visible = false;
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["addBtn"].visible = false;
                           }
                           else if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[this.bl_Arr[_loc4_].level]))
                           {
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["addBtnDim"].visible = false;
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["addBtn"].visible = true;
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["detailBtn"].visible = false;
                           }
                           else
                           {
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["addBtnDim"].visible = true;
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["addBtn"].visible = false;
                              _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc]["detailBtn"].visible = false;
                           }
                           _loc11_["skill_" + this.swap_BL_Arr[_loc5_].mc].data = _loc14_;
                           _loc11_["skill_" + this.swap_BL_Arr[_loc5_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                           _loc11_["skill_" + this.swap_BL_Arr[_loc5_].mc].addEventListener(MouseEvent.CLICK,this.upgradeSkill);
                           _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc].data = _loc14_;
                           _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                           _loc11_["btnUpgrade_" + this.swap_BL_Arr[_loc5_].mc].addEventListener(MouseEvent.CLICK,this.upgradeSkill);
                           if(_loc14_.swf_name)
                           {
                              _loc2_ = Central.main.getLib(_loc14_.swf_name);
                              _loc1_.addChild(_loc2_);
                           }
                           _loc18_ = String("<b>" + _loc14_.name + "</b>");
                           if(this.bl_Arr[_loc4_].level >= 1)
                           {
                              if(_loc14_.bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                              {
                                 _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                                 _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                                 _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": -</font>";
                                 _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                              }
                              else
                              {
                                 if(_loc19_.skill_damage == 0)
                                 {
                                    _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                                 }
                                 else
                                 {
                                    _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(int(this.char_LV * (_loc19_.skill_damage / 100))) + "</font>";
                                 }
                                 if(_loc19_.skill_cp == 0)
                                 {
                                    _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": -</font>";
                                 }
                                 else
                                 {
                                    _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": " + String(int(this.char_LV * (_loc19_.skill_cp / 100))) + "</font>";
                                 }
                                 _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc14_.cooldown) + "</font>";
                              }
                           }
                           if(_loc20_ == "")
                           {
                              Central.main.showDynamicTooltip(_loc11_["skill_" + this.swap_BL_Arr[_loc5_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                           }
                           else
                           {
                              Central.main.showDynamicTooltip(_loc11_["skill_" + this.swap_BL_Arr[_loc5_].mc],String("<font size=\'13\'>" + _loc18_ + "<br>" + _loc20_ + "</font>"));
                           }
                        }
                        _loc5_++;
                     }
                     _loc4_++;
                  }
               }
               else
               {
                  _loc11_.gotoAndStop("default");
                  _loc12_.gotoAndStop("default");
                  _loc13_.gotoAndStop("default");
               }
               _loc7_++;
            }
            if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET1_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
            {
               _loc7_ = 0;
               while(_loc7_ < this.se1_Arr.length)
               {
                  if(this.se1_Arr[_loc7_].bloodline_id)
                  {
                     _loc12_.gotoAndStop("SecSkill_1");
                     _loc4_ = 0;
                     while(_loc4_ < this.BloodlineData_Arr.length)
                     {
                        if(this.BloodlineData_Arr[_loc4_].id == String("bloodline" + this.se1_Arr[_loc7_].bloodline_id))
                        {
                           _loc12_["SecSkillNameTxt"].text = this.BloodlineData_Arr[_loc4_].name;
                        }
                        _loc4_++;
                     }
                     _loc4_ = 0;
                     while(_loc4_ < this.se1_Arr.length)
                     {
                        _loc18_ = "";
                        _loc19_ = {};
                        _loc14_ = this.matchSkillID(this.se1_Arr[_loc4_].skill_id);
                        if(this.se1_Arr[_loc4_].level)
                        {
                           _loc5_ = 0;
                           while(_loc5_ < BloodlineData.MAX_SKILL_LEVEL)
                           {
                              if(_loc14_.effect[_loc5_].skill_level == this.se1_Arr[_loc4_].level)
                              {
                                 _loc19_ = _loc14_.effect[_loc5_];
                              }
                              _loc5_++;
                           }
                        }
                        _loc20_ = _loc14_.tooltip;
                        if(this.se1_Arr[_loc4_].level >= 1)
                        {
                           if(String(_loc19_.effect_requirement_1).length > 0)
                           {
                              _loc21_ = _loc19_.effect_requirement_1.split("|");
                           }
                           if(String(_loc19_.effect_requirement_2).length > 0)
                           {
                              _loc22_ = _loc19_.effect_requirement_2.split("|");
                           }
                           if(String(_loc19_.effect_requirement_3).length > 0)
                           {
                              _loc23_ = _loc19_.effect_requirement_3.split("|");
                           }
                           _loc20_ = String(_loc20_).replace(/\[valCHANCETOEFFECT_1\]/g,Math.abs(_loc19_.effect_chancetoeffect_1));
                           _loc20_ = String(_loc20_).replace(/\[valCHANCETOEFFECT_2\]/g,Math.abs(_loc19_.effect_chancetoeffect_2));
                           _loc20_ = String(_loc20_).replace(/\[valCHANCETOEFFECT_3\]/g,Math.abs(_loc19_.effect_chancetoeffect_3));
                           _loc20_ = String(_loc20_).replace(/\[valCHANCETOHIT_1\]/g,Math.abs(_loc19_.effect_chancetohit_1));
                           _loc20_ = String(_loc20_).replace(/\[valCHANCETOHIT_2\]/g,Math.abs(_loc19_.effect_chancetohit_2));
                           _loc20_ = String(_loc20_).replace(/\[valCHANCETOHIT_3\]/g,Math.abs(_loc19_.effect_chancetohit_3));
                           _loc20_ = String(_loc20_).replace(/\[valAMOUNT_1\]/g,Math.abs(_loc19_.effect_amount_1));
                           _loc20_ = String(_loc20_).replace(/\[valAMOUNT_2\]/g,Math.abs(_loc19_.effect_amount_2));
                           _loc20_ = String(_loc20_).replace(/\[valAMOUNT_3\]/g,Math.abs(_loc19_.effect_amount_3));
                           _loc20_ = String(_loc20_).replace(/\[val100minusAMOUNT_1\]/g,String(100 - Number(_loc19_.effect_amount_1)));
                           _loc20_ = String(_loc20_).replace(/\[val100minusAMOUNT_2\]/g,String(100 - Number(_loc19_.effect_amount_2)));
                           _loc20_ = String(_loc20_).replace(/\[val100minusAMOUNT_3\]/g,String(100 - Number(_loc19_.effect_amount_3)));
                           _loc20_ = String(_loc20_).replace(/\[val100plusAMOUNT_1\]/g,String(100 + Number(_loc19_.effect_amount_1)));
                           _loc20_ = String(_loc20_).replace(/\[val100plusAMOUNT_2\]/g,String(100 + Number(_loc19_.effect_amount_2)));
                           _loc20_ = String(_loc20_).replace(/\[val100plusAMOUNT_3\]/g,String(100 + Number(_loc19_.effect_amount_3)));
                           _loc20_ = String(_loc20_).replace(/\[valTURN_1\]/g,Math.abs(int(_loc19_.duration_1) - 1));
                           _loc20_ = String(_loc20_).replace(/\[valTURN_2\]/g,Math.abs(int(_loc19_.duration_2) - 1));
                           _loc20_ = String(_loc20_).replace(/\[valTURN_3\]/g,Math.abs(int(_loc19_.duration_3) - 1));
                           _loc20_ = String(_loc20_).replace(/\[valDAMAGE\]/g,Math.abs(_loc19_.skill_damage));
                           _loc20_ = String(_loc20_).replace(/\[valLEVEL\]/g,Math.abs(_loc19_.skill_level));
                           if(_loc21_.length > 0)
                           {
                              _loc20_ = String(_loc20_).replace(/\[valreqAMOUNT_1\]/g,Math.abs(_loc21_[3]));
                           }
                           if(_loc22_.length > 0)
                           {
                              _loc20_ = String(_loc20_).replace(/\[valreqAMOUNT_2\]/g,Math.abs(_loc22_[3]));
                           }
                           if(_loc23_.length > 0)
                           {
                              _loc20_ = String(_loc20_).replace(/\[valreqAMOUNT_3\]/g,Math.abs(_loc23_[3]));
                           }
                        }
                        else
                        {
                           _loc20_ = "";
                        }
                        _loc5_ = 0;
                        while(_loc5_ < this.swap_SE1_Arr.length)
                        {
                           if(this.se1_Arr[_loc4_].skill_id == this.swap_SE1_Arr[_loc5_].skill_id)
                           {
                              _loc1_ = _loc12_["skill_" + this.swap_SE1_Arr[_loc5_].mc]["holder"];
                              _loc12_["skillLvTxt_" + this.swap_SE1_Arr[_loc5_].mc].text = Central.main.langLib.titleTxt(TitleData.LV) + ": " + this.se1_Arr[_loc4_].level + "/10";
                              if(this.se1_Arr[_loc4_].level == BloodlineData.MAX_SKILL_LEVEL)
                              {
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["detailBtn"].visible = true;
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["addBtnDim"].visible = false;
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["addBtn"].visible = false;
                              }
                              else if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[this.se1_Arr[_loc4_].level]))
                              {
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["addBtnDim"].visible = false;
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["addBtn"].visible = true;
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["detailBtn"].visible = false;
                              }
                              else
                              {
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["addBtnDim"].visible = true;
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["addBtn"].visible = false;
                                 _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc]["detailBtn"].visible = false;
                              }
                              _loc12_["skill_" + this.swap_SE1_Arr[_loc5_].mc].data = _loc14_;
                              _loc12_["skill_" + this.swap_SE1_Arr[_loc5_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                              _loc12_["skill_" + this.swap_SE1_Arr[_loc5_].mc].addEventListener(MouseEvent.CLICK,this.upgradeSkill);
                              _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc].data = _loc14_;
                              _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                              _loc12_["btnUpgrade_" + this.swap_SE1_Arr[_loc5_].mc].addEventListener(MouseEvent.CLICK,this.upgradeSkill);
                              if(_loc14_.swf_name)
                              {
                                 _loc2_ = Central.main.getLib(_loc14_.swf_name);
                                 _loc1_.addChild(_loc2_);
                              }
                              _loc18_ = "<b>" + _loc14_.name + "</b>";
                              if(this.se1_Arr[_loc4_].level >= 1)
                              {
                                 if(_loc14_.bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                                 {
                                    _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                                    _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                                    _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": -</font>";
                                    _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                                 }
                                 else
                                 {
                                    if(_loc19_.skill_damage == 0)
                                    {
                                       _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                                    }
                                    else
                                    {
                                       _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(int(this.char_LV * (_loc19_.skill_damage / 100))) + "</font>";
                                    }
                                    if(_loc19_.skill_cp == 0)
                                    {
                                       _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": -</font>";
                                    }
                                    else
                                    {
                                       _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": " + String(int(this.char_LV * (_loc19_.skill_cp / 100))) + "</font>";
                                    }
                                    _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc14_.cooldown) + "</font>";
                                 }
                              }
                              if(_loc20_ == "")
                              {
                                 Central.main.showDynamicTooltip(_loc12_["skill_" + this.swap_SE1_Arr[_loc5_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                              }
                              else
                              {
                                 Central.main.showDynamicTooltip(_loc12_["skill_" + this.swap_SE1_Arr[_loc5_].mc],String("<font size=\'13\'>" + _loc18_ + "<br>" + _loc20_ + "</font>"));
                              }
                           }
                           _loc5_++;
                        }
                        _loc4_++;
                     }
                  }
                  else
                  {
                     _loc12_.gotoAndStop("default");
                     _loc13_.gotoAndStop("default");
                  }
                  _loc7_++;
               }
               if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET2_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6)
               {
                  _loc7_ = 0;
                  while(_loc7_ < this.se2_Arr.length)
                  {
                     if(this.se2_Arr[_loc7_].bloodline_id)
                     {
                        _loc13_.gotoAndStop("SecSkill_1");
                        _loc4_ = 0;
                        while(_loc4_ < this.BloodlineData_Arr.length)
                        {
                           if(this.BloodlineData_Arr[_loc4_].id == String("bloodline" + this.se2_Arr[_loc7_].bloodline_id))
                           {
                              _loc13_["SecSkillNameTxt"].text = this.BloodlineData_Arr[_loc4_].name;
                           }
                           _loc4_++;
                        }
                        _loc14_ = {};
                        _loc4_ = 0;
                        while(_loc4_ < this.se2_Arr.length)
                        {
                           _loc18_ = "";
                           _loc19_ = {};
                           _loc14_ = this.matchSkillID(this.se2_Arr[_loc4_].skill_id);
                           if(this.se2_Arr[_loc4_].level)
                           {
                              _loc5_ = 0;
                              while(_loc5_ < BloodlineData.MAX_SKILL_LEVEL)
                              {
                                 if(_loc14_.effect[_loc5_].skill_level == this.se2_Arr[_loc4_].level)
                                 {
                                    _loc19_ = _loc14_.effect[_loc5_];
                                 }
                                 _loc5_++;
                              }
                           }
                           _loc20_ = _loc14_.tooltip;
                           if(this.se2_Arr[_loc4_].level >= 1)
                           {
                              if(String(_loc19_.effect_requirement_1).length > 0)
                              {
                                 _loc21_ = _loc19_.effect_requirement_1.split("|");
                              }
                              if(String(_loc19_.effect_requirement_2).length > 0)
                              {
                                 _loc22_ = _loc19_.effect_requirement_2.split("|");
                              }
                              if(String(_loc19_.effect_requirement_3).length > 0)
                              {
                                 _loc23_ = _loc19_.effect_requirement_3.split("|");
                              }
                              _loc20_ = String(_loc20_).replace("[valCHANCETOEFFECT_1]",Math.abs(_loc19_.effect_chancetoeffect_1));
                              _loc20_ = String(_loc20_).replace("[valCHANCETOEFFECT_2]",Math.abs(_loc19_.effect_chancetoeffect_2));
                              _loc20_ = String(_loc20_).replace("[valCHANCETOEFFECT_3]",Math.abs(_loc19_.effect_chancetoeffect_3));
                              _loc20_ = String(_loc20_).replace("[valCHANCETOHIT_1]",Math.abs(_loc19_.effect_chancetohit_1));
                              _loc20_ = String(_loc20_).replace("[valCHANCETOHIT_2]",Math.abs(_loc19_.effect_chancetohit_2));
                              _loc20_ = String(_loc20_).replace("[valCHANCETOHIT_3]",Math.abs(_loc19_.effect_chancetohit_3));
                              _loc20_ = String(_loc20_).replace("[valAMOUNT_1]",Math.abs(_loc19_.effect_amount_1));
                              _loc20_ = String(_loc20_).replace("[valAMOUNT_2]",Math.abs(_loc19_.effect_amount_2));
                              _loc20_ = String(_loc20_).replace("[valAMOUNT_3]",Math.abs(_loc19_.effect_amount_3));
                              _loc20_ = String(_loc20_).replace("[val100minusAMOUNT_1]",String(100 - Number(_loc19_.effect_amount_1)));
                              _loc20_ = String(_loc20_).replace("[val100minusAMOUNT_2]",String(100 - Number(_loc19_.effect_amount_2)));
                              _loc20_ = String(_loc20_).replace("[val100minusAMOUNT_3]",String(100 - Number(_loc19_.effect_amount_3)));
                              _loc20_ = String(_loc20_).replace("[val100plusAMOUNT_1]",String(100 + Number(_loc19_.effect_amount_1)));
                              _loc20_ = String(_loc20_).replace("[val100plusAMOUNT_2]",String(100 + Number(_loc19_.effect_amount_2)));
                              _loc20_ = String(_loc20_).replace("[val100plusAMOUNT_3]",String(100 + Number(_loc19_.effect_amount_3)));
                              _loc20_ = String(_loc20_).replace("[valTURN_1]",Math.abs(int(_loc19_.duration_1) - 1));
                              _loc20_ = String(_loc20_).replace("[valTURN_2]",Math.abs(int(_loc19_.duration_2) - 1));
                              _loc20_ = String(_loc20_).replace("[valTURN_3]",Math.abs(int(_loc19_.duration_3) - 1));
                              _loc20_ = String(_loc20_).replace("[valDAMAGE]",Math.abs(_loc19_.skill_damage));
                              _loc20_ = String(_loc20_).replace("[valLEVEL]",Math.abs(_loc19_.skill_level));
                              if(_loc21_.length > 0)
                              {
                                 _loc20_ = String(_loc20_).replace("[valreqAMOUNT_1]",Math.abs(_loc21_[3]));
                              }
                              if(_loc22_.length > 0)
                              {
                                 _loc20_ = String(_loc20_).replace("[valreqAMOUNT_2]",Math.abs(_loc22_[3]));
                              }
                              if(_loc23_.length > 0)
                              {
                                 _loc20_ = String(_loc20_).replace("[valreqAMOUNT_3]",Math.abs(_loc23_[3]));
                              }
                           }
                           else
                           {
                              _loc20_ = "";
                           }
                           _loc5_ = 0;
                           while(_loc5_ < this.swap_SE2_Arr.length)
                           {
                              if(this.se2_Arr[_loc4_].skill_id == this.swap_SE2_Arr[_loc5_].skill_id)
                              {
                                 _loc1_ = _loc13_["skill_" + this.swap_SE2_Arr[_loc5_].mc]["holder"];
                                 _loc13_["skillLvTxt_" + this.swap_SE2_Arr[_loc5_].mc].text = Central.main.langLib.titleTxt(TitleData.LV) + ": " + this.se2_Arr[_loc4_].level + "/10";
                                 if(this.se2_Arr[_loc4_].level == BloodlineData.MAX_SKILL_LEVEL)
                                 {
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["detailBtn"].visible = true;
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["addBtnDim"].visible = false;
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["addBtn"].visible = false;
                                 }
                                 else if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[this.se2_Arr[_loc4_].level]))
                                 {
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["addBtnDim"].visible = false;
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["addBtn"].visible = true;
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["detailBtn"].visible = false;
                                 }
                                 else
                                 {
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["addBtnDim"].visible = true;
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["addBtn"].visible = false;
                                    _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc]["detailBtn"].visible = false;
                                 }
                                 _loc13_["skill_" + this.swap_SE2_Arr[_loc5_].mc].data = _loc14_;
                                 _loc13_["skill_" + this.swap_SE2_Arr[_loc5_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                                 _loc13_["skill_" + this.swap_SE2_Arr[_loc5_].mc].addEventListener(MouseEvent.CLICK,this.upgradeSkill);
                                 _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc].data = _loc14_;
                                 _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                                 _loc13_["btnUpgrade_" + this.swap_SE2_Arr[_loc5_].mc].addEventListener(MouseEvent.CLICK,this.upgradeSkill);
                                 if(_loc14_.swf_name)
                                 {
                                    _loc2_ = Central.main.getLib(_loc14_.swf_name);
                                    _loc1_.addChild(_loc2_);
                                 }
                                 _loc18_ = "<b>" + _loc14_.name + "</b>";
                                 if(this.se2_Arr[_loc4_].level >= 1)
                                 {
                                    if(_loc14_.bloodline_type == BloodlineData.SKILL_TYPE_PASSIVE)
                                    {
                                       _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                                       _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                                       _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": -</font>";
                                       _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                                    }
                                    else
                                    {
                                       if(_loc19_.skill_damage == 0)
                                       {
                                          _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                                       }
                                       else
                                       {
                                          _loc18_ = _loc18_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(int(this.char_LV * (_loc19_.skill_damage / 100))) + "</font>";
                                       }
                                       if(_loc19_.skill_cp == 0)
                                       {
                                          _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": -</font>";
                                       }
                                       else
                                       {
                                          _loc18_ = _loc18_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CP) + ": " + String(int(this.char_LV * (_loc19_.skill_cp / 100))) + "</font>";
                                       }
                                       _loc18_ = _loc18_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc14_.cooldown) + "</font>";
                                    }
                                 }
                                 if(_loc20_ == "")
                                 {
                                    Central.main.showDynamicTooltip(_loc13_["skill_" + this.swap_SE2_Arr[_loc5_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                                 }
                                 else
                                 {
                                    Central.main.showDynamicTooltip(_loc13_["skill_" + this.swap_SE2_Arr[_loc5_].mc],String("<font size=\'13\'>" + _loc18_ + "<br>" + _loc20_ + "</font>"));
                                 }
                              }
                              _loc5_++;
                           }
                           _loc4_++;
                        }
                     }
                     else
                     {
                        _loc13_.gotoAndStop("default");
                     }
                     _loc7_++;
                  }
               }
            }
            this.activeNewSkill();
            return;
         }
      }
      
      private function matchMC(param1:uint) : Object
      {
         var _loc2_:uint = 0;
         var _loc3_:Object = {};
         _loc3_.skill_id = String("");
         _loc3_.level = 0;
         _loc2_ = 0;
         while(_loc2_ < this.bl_Arr.length)
         {
            if(this.bl_Arr[_loc2_].skill_id == param1)
            {
               _loc3_.skill_id = String(this.bl_Arr[_loc2_].skill_id);
               _loc3_.level = this.bl_Arr[_loc2_].level;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.se1_Arr.length)
         {
            if(this.se1_Arr[_loc2_].skill_id == param1)
            {
               _loc3_.skill_id = String(this.se1_Arr[_loc2_].skill_id);
               _loc3_.level = this.se1_Arr[_loc2_].level;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.se2_Arr.length)
         {
            if(this.se2_Arr[_loc2_].skill_id == param1)
            {
               _loc3_.skill_id = String(this.se2_Arr[_loc2_].skill_id);
               _loc3_.level = this.se2_Arr[_loc2_].level;
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      private function activeNewSkill() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:MovieClip = this["BloodlineMC"];
         var _loc7_:MovieClip = this["SecretMC_1"];
         var _loc8_:MovieClip = this["SecretMC_2"];
         var _loc9_:uint = 1;
         var _loc10_:uint = 1;
         var _loc11_:uint = 1;
         var _loc12_:Object = {};
         var _loc13_:Object = {};
         var _loc14_:Array = [];
         var _loc15_:Object = {};
         var _loc16_:Object = {};
         var _loc17_:* = "";
         var _loc18_:* = "";
         var _loc19_:Boolean = true;
         if(Central.main.getMainChar().getLevel() >= BloodlineData.BLOODLINE_LEVEL && this.bl_Arr.length > 0 && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
         {
            _loc3_ = 0;
            while(_loc3_ < this.swap_BL_Arr.length)
            {
               _loc12_ = this.matchMC(this.swap_BL_Arr[_loc3_].skill_id);
               if(_loc12_.skill_id == "")
               {
                  _loc6_["skillLvTxt_" + this.swap_BL_Arr[_loc3_].mc].text = Central.main.langLib.titleTxt(TitleData.LV) + ": 0/10";
                  _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtnDim"].visible = true;
                  _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtn"].visible = false;
                  _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["detailBtn"].visible = false;
                  _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].item = this.swap_BL_Arr[_loc3_];
                  _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeSkill);
                  _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].addEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                  _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc].item = this.swap_BL_Arr[_loc3_];
                  _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeSkill);
                  _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc].addEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                  _loc13_ = this.matchSkillID(this.swap_BL_Arr[_loc3_].skill_id);
                  if(_loc13_.dependency != "")
                  {
                     _loc18_ = "";
                     _loc18_ = "<b>" + Central.main.langLib.get(776) + "</b>";
                     _loc14_ = _loc13_.dependency.split(",");
                     _loc5_ = 0;
                     while(_loc5_ < _loc14_.length)
                     {
                        if(_loc14_.length == 1)
                        {
                           _loc15_ = this.matchMC(_loc14_[0]);
                           if(_loc15_.level >= int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc15_.skill_id != "")
                           {
                              _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].gotoAndStop("enable");
                              _loc1_ = _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc]["holder"];
                              _loc2_ = Central.main.getLib("skill_" + this.swap_BL_Arr[_loc3_].skill_id);
                              _loc1_.addChild(_loc2_);
                              _loc1_.filters = [this.dimFilter];
                              if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                              {
                                 _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                                 _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtn"].visible = true;
                                 _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["detailBtn"].visible = false;
                              }
                              _loc17_ = "";
                              _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_BL_Arr[_loc3_].skill_id)].name;
                              Central.main.showDynamicTooltip(_loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                           }
                           else
                           {
                              if(_loc14_.length == 1)
                              {
                                 _loc19_ = true;
                              }
                              if(_loc19_)
                              {
                                 _loc17_ = "";
                                 _loc17_ = "<b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_BL_Arr[_loc3_].skill_id)].name + "</b><br><br>";
                                 _loc18_ = String(_loc17_ + _loc18_);
                                 if(_loc14_.length == 2)
                                 {
                                    _loc19_ = false;
                                 }
                              }
                              _loc18_ = _loc18_ + "<br>" + String(Central.main.langLib.get(777)).replace("[valskillname]",String("<font color=\'#FF0000\'><b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(_loc14_[_loc5_])].name + "</b></font>"));
                              Central.main.showDynamicTooltip(_loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                              _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                           }
                        }
                        else if(_loc14_.length == 2)
                        {
                           _loc15_ = this.matchMC(_loc14_[0]);
                           _loc16_ = this.matchMC(_loc14_[1]);
                           if(_loc15_.level >= int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc16_.level >= int(BloodlineData.MAX_SKILL_LEVEL / 2))
                           {
                              _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].gotoAndStop("enable");
                              _loc1_ = _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc]["holder"];
                              _loc2_ = Central.main.getLib("skill_" + this.swap_BL_Arr[_loc3_].skill_id);
                              _loc1_.addChild(_loc2_);
                              _loc1_.filters = [this.dimFilter];
                              if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                              {
                                 _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                                 _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtn"].visible = true;
                                 _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["detailBtn"].visible = false;
                              }
                              _loc17_ = "";
                              _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_BL_Arr[_loc3_].skill_id)].name;
                              Central.main.showDynamicTooltip(_loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                           }
                           else
                           {
                              if(_loc14_.length == 1)
                              {
                                 _loc19_ = true;
                              }
                              if(_loc19_)
                              {
                                 _loc17_ = "";
                                 _loc17_ = "<b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_BL_Arr[_loc3_].skill_id)].name + "</b><br><br>";
                                 _loc18_ = String(_loc17_ + _loc18_);
                                 if(_loc14_.length == 2)
                                 {
                                    _loc19_ = false;
                                 }
                              }
                              _loc18_ = _loc18_ + "<br>" + String(Central.main.langLib.get(777)).replace("[valskillname]",String("<font color=\'#FF0000\'><b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(_loc14_[_loc5_])].name + "</b></font>"));
                              Central.main.showDynamicTooltip(_loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                              _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                           }
                        }
                        _loc5_++;
                     }
                  }
                  else if(_loc13_.dependency == "")
                  {
                     _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].gotoAndStop("enable");
                     _loc1_ = _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc];
                     _loc2_ = Central.main.getLib("skill_" + this.swap_BL_Arr[_loc3_].skill_id);
                     _loc1_.addChild(_loc2_);
                     _loc1_.filters = [this.dimFilter];
                     if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                     {
                        _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                        _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["addBtn"].visible = true;
                        _loc6_["btnUpgrade_" + this.swap_BL_Arr[_loc3_].mc]["detailBtn"].visible = false;
                     }
                     _loc17_ = "";
                     _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_BL_Arr[_loc3_].skill_id)].name;
                     Central.main.showDynamicTooltip(_loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                  }
                  else
                  {
                     _loc6_["skill_" + this.swap_BL_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                  }
               }
               _loc3_++;
            }
         }
         if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET1_LEVEL && this.se1_Arr.length > 0 && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
         {
            _loc3_ = 0;
            while(_loc3_ < this.swap_SE1_Arr.length)
            {
               _loc12_ = this.matchMC(this.swap_SE1_Arr[_loc3_].skill_id);
               if(_loc12_.skill_id == "")
               {
                  _loc7_["skillLvTxt_" + this.swap_SE1_Arr[_loc3_].mc].text = Central.main.langLib.titleTxt(TitleData.LV) + ": 0/10";
                  _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["addBtnDim"].visible = true;
                  _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["addBtn"].visible = false;
                  _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["detailBtn"].visible = false;
                  _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].item = this.swap_SE1_Arr[_loc3_];
                  _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeSkill);
                  _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].addEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                  _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc].item = this.swap_SE1_Arr[_loc3_];
                  _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeSkill);
                  _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc].addEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                  _loc13_ = this.matchSkillID(this.swap_SE1_Arr[_loc3_].skill_id);
                  if(_loc13_.dependency != "")
                  {
                     _loc18_ = "";
                     _loc18_ = "<b>" + Central.main.langLib.get(776) + "</b>";
                     _loc14_ = _loc13_.dependency.split(",");
                     _loc5_ = 0;
                     while(_loc5_ < _loc14_.length)
                     {
                        _loc15_ = this.matchMC(_loc14_[_loc5_]);
                        if(_loc15_.level >= int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc15_.skill_id != "")
                        {
                           _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].gotoAndStop("enable");
                           _loc1_ = _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc]["holder"];
                           _loc2_ = Central.main.getLib("skill_" + this.swap_SE1_Arr[_loc3_].skill_id);
                           _loc1_.addChild(_loc2_);
                           _loc1_.filters = [this.dimFilter];
                           if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                           {
                              _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                              _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["addBtn"].visible = true;
                              _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["detailBtn"].visible = false;
                           }
                           _loc17_ = "";
                           _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_SE1_Arr[_loc3_].skill_id)].name;
                           Central.main.showDynamicTooltip(_loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                        }
                        else
                        {
                           if(_loc14_.length == 1)
                           {
                              _loc19_ = true;
                           }
                           if(_loc19_)
                           {
                              _loc17_ = "";
                              _loc17_ = "<b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_SE1_Arr[_loc3_].skill_id)].name + "</b><br><br>";
                              _loc18_ = String(_loc17_ + _loc18_);
                              if(_loc14_.length == 2)
                              {
                                 _loc19_ = false;
                              }
                           }
                           _loc18_ = _loc18_ + "<br>" + String(Central.main.langLib.get(777)).replace("[valskillname]",String("<font color=\'#FF0000\'><b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(_loc14_[_loc5_])].name + "</b></font>"));
                           Central.main.showDynamicTooltip(_loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                           _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                        }
                        _loc5_++;
                     }
                  }
                  else if(_loc13_.dependency == "")
                  {
                     _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].gotoAndStop("enable");
                     _loc1_ = _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc];
                     _loc2_ = Central.main.getLib("skill_" + this.swap_SE1_Arr[_loc3_].skill_id);
                     _loc1_.addChild(_loc2_);
                     _loc1_.filters = [this.dimFilter];
                     if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                     {
                        _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                        _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["addBtn"].visible = true;
                        _loc7_["btnUpgrade_" + this.swap_SE1_Arr[_loc3_].mc]["detailBtn"].visible = false;
                     }
                     _loc17_ = "";
                     _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_SE1_Arr[_loc3_].skill_id)].name;
                     Central.main.showDynamicTooltip(_loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                  }
                  else
                  {
                     _loc7_["skill_" + this.swap_SE1_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                  }
               }
               _loc3_++;
            }
         }
         if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET2_LEVEL && this.se2_Arr.length > 0 && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6)
         {
            _loc3_ = 0;
            while(_loc3_ < this.swap_SE2_Arr.length)
            {
               _loc12_ = this.matchMC(this.swap_SE2_Arr[_loc3_].skill_id);
               if(_loc12_.skill_id == "")
               {
                  _loc8_["skillLvTxt_" + this.swap_SE2_Arr[_loc3_].mc].text = Central.main.langLib.titleTxt(TitleData.LV) + ": 0/10";
                  _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["addBtnDim"].visible = true;
                  _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["addBtn"].visible = false;
                  _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["detailBtn"].visible = false;
                  _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].item = this.swap_SE2_Arr[_loc3_];
                  _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeSkill);
                  _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].addEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                  _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc].item = this.swap_SE2_Arr[_loc3_];
                  _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc].removeEventListener(MouseEvent.CLICK,this.upgradeSkill);
                  _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc].addEventListener(MouseEvent.CLICK,this.upgradeNewSkill);
                  _loc13_ = this.matchSkillID(this.swap_SE2_Arr[_loc3_].skill_id);
                  if(_loc13_.dependency != "")
                  {
                     _loc14_ = _loc13_.dependency.split(",");
                     _loc5_ = 0;
                     while(_loc5_ < _loc14_.length)
                     {
                        _loc15_ = this.matchMC(_loc14_[_loc5_]);
                        if(_loc15_.level >= int(BloodlineData.MAX_SKILL_LEVEL / 2) && _loc15_.skill_id != "")
                        {
                           _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].gotoAndStop("enable");
                           _loc1_ = _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc]["holder"];
                           _loc2_ = Central.main.getLib("skill_" + this.swap_SE2_Arr[_loc3_].skill_id);
                           _loc1_.addChild(_loc2_);
                           _loc1_.filters = [this.dimFilter];
                           if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                           {
                              _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                              _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["addBtn"].visible = true;
                              _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["detailBtn"].visible = false;
                           }
                           _loc17_ = "";
                           _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_SE2_Arr[_loc3_].skill_id)].name;
                           Central.main.showDynamicTooltip(_loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                        }
                        else
                        {
                           if(_loc14_.length == 1)
                           {
                              _loc19_ = true;
                           }
                           if(_loc19_)
                           {
                              _loc17_ = "";
                              _loc17_ = "<b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_SE2_Arr[_loc3_].skill_id)].name + "</b><br><br>";
                              _loc18_ = String(_loc17_ + _loc18_);
                              if(_loc14_.length == 2)
                              {
                                 _loc19_ = false;
                              }
                           }
                           _loc18_ = _loc18_ + "<br>" + String(Central.main.langLib.get(777)).replace("[valskillname]",String("<font color=\'#FF0000\'><b>" + Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(_loc14_[_loc5_])].name + "</b></font>"));
                           Central.main.showDynamicTooltip(_loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc],String("<font size=\'13\'>" + _loc18_ + "</font>"));
                           _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                        }
                        _loc5_++;
                     }
                  }
                  else if(_loc13_.dependency == "")
                  {
                     _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].gotoAndStop("enable");
                     _loc1_ = _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc];
                     _loc2_ = Central.main.getLib("skill_" + this.swap_SE2_Arr[_loc3_].skill_id);
                     _loc1_.addChild(_loc2_);
                     _loc1_.filters = [this.dimFilter];
                     if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[0]))
                     {
                        _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["addBtnDim"].visible = false;
                        _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["addBtn"].visible = true;
                        _loc8_["btnUpgrade_" + this.swap_SE2_Arr[_loc3_].mc]["detailBtn"].visible = false;
                     }
                     _loc17_ = "";
                     _loc17_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.swap_SE2_Arr[_loc3_].skill_id)].name;
                     Central.main.showDynamicTooltip(_loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc],String("<font size=\'13\'><b>" + _loc17_ + "</b></font>"));
                  }
                  else
                  {
                     _loc8_["skill_" + this.swap_SE2_Arr[_loc3_].mc].gotoAndStop("queston_mark");
                  }
               }
               _loc3_++;
            }
         }
      }
      
      private function onShow() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         this.stop();
         this.char_Arr = [];
         this["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
         this["btnHelp"].visible = false;
         this["lbl_bloodline"].text = Central.main.langLib.titleTxt(TitleData.BLOODLINE);
         this["lbl_BP"].text = Central.main.langLib.titleTxt(TitleData.BP);
         this["yourBPTxt"].text = Central.main.getMainChar().getData("character_bloodline");
         Central.main.initButton(this["btnConvertBP"],this.eventBtnGetBP,ButtonData.GETBP);
         Central.main.initButton(this["btnBPMission"],this.eventBtnBPMission,ButtonData.BPMISSION);
         var _loc4_:MovieClip = this["BloodlineMC"];
         var _loc5_:MovieClip = this["SecretMC_1"];
         var _loc6_:MovieClip = this["SecretMC_2"];
         this.clearSkillTree();
         this["btnExit"].addEventListener(MouseEvent.CLICK,this.hide);
         for each(_loc1_ in Central.main.BLOODLINE_DATA)
         {
            this.BloodlineData_Arr.push(_loc1_);
         }
         for each(_loc2_ in Central.main.BLOODLINE_SKILL_DATA)
         {
            this.BloodlineSkill_Arr.push(_loc2_);
         }
         for each(_loc3_ in Central.main.getMainChar().bloodline)
         {
            this.char_Arr.push(_loc3_);
         }
         this.checkUserSkill();
      }
      
      private function resetBloodline(param1:MouseEvent) : void
      {
         if(!Item.hasItem("popup_reset_skill"))
         {
            Central.main.loadPopupPanel("popup_reset_skill","ninjasaga.linkage.ResetTalent_Skill",this.popupProgress);
         }
         else
         {
            this.popupProgress();
         }
      }
      
      public function popupProgress() : void
      {
         var _loc1_:Item = null;
         _loc1_ = Item.getItem("popup_reset_skill");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.ResetTalent_Skill");
         GF.removeAllChild(this["resetHolder"]);
         this["resetHolder"].addChild(_loc2_);
         _loc2_.show("BloodlineProfile");
      }
      
      public function reset_cb() : void
      {
         var _loc1_:Object = null;
         this.clearSkillTree();
         this.char_Arr = [];
         for each(_loc1_ in Central.main.getMainChar().bloodline)
         {
            this.char_Arr.push(_loc1_);
         }
         this.checkUserSkill();
      }
      
      private function onTrain() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         this.stop();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.eventBtnClose);
         this["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
         this["btnHelp"].visible = false;
         this.selectLV = 0;
         var _loc5_:uint = 0;
         GF.removeAllChild(this["skill_icon"]["holder"]);
         this["skillNameTxt"].text = "";
         this["skillDescTxt"].text = "";
         this["currSkillLv"].text = "";
         this["currskillTxt"].htmlText = "";
         this["nextSkillLv"].text = "";
         this["nextskillTxt"].htmlText = "";
         this["lbl_char_bp"].text = "";
         this["bpTxt"].text = "";
         this["lbl_bp_cost"].text = "";
         this["bpPrice"].text = "";
         _loc1_ = this["skill_icon"]["holder"];
         _loc5_ = 0;
         while(_loc5_ < this.char_Arr.length)
         {
            if(this.selectID == this.char_Arr[_loc5_].skill_id)
            {
               this.learn = true;
               break;
            }
            if(this.selectID != this.char_Arr[_loc5_].skill_id)
            {
               this.learn = false;
            }
            _loc5_++;
         }
         var _loc6_:Object = {};
         var _loc7_:Object = {};
         var _loc8_:Object = {};
         var _loc9_:String = "";
         var _loc10_:String = "";
         var _loc11_:String = "";
         var _loc12_:Array = [];
         var _loc13_:Array = [];
         var _loc14_:Array = [];
         var _loc15_:Array = [];
         var _loc16_:Array = [];
         var _loc17_:Array = [];
         _loc6_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.selectID)];
         _loc5_ = 0;
         while(_loc5_ < 10)
         {
            if(_loc6_.effect[_loc5_].skill_level == this.selectLV_Final)
            {
               _loc7_ = _loc6_.effect[_loc5_];
            }
            if(_loc6_.effect[_loc5_].skill_level == this.selectLV_Final + 1)
            {
               _loc8_ = _loc6_.effect[_loc5_];
            }
            _loc5_++;
         }
         _loc10_ = _loc6_.tooltip;
         _loc11_ = _loc6_.tooltip;
         if(this.selectLV_Final > 0)
         {
            if(String(_loc7_.effect_requirement_1).length > 0)
            {
               _loc12_ = _loc7_.effect_requirement_1.split("|");
            }
            if(String(_loc7_.effect_requirement_2).length > 0)
            {
               _loc13_ = _loc7_.effect_requirement_2.split("|");
            }
            if(String(_loc7_.effect_requirement_3).length > 0)
            {
               _loc14_ = _loc7_.effect_requirement_3.split("|");
            }
            _loc10_ = String(_loc10_).replace("[valCHANCETOEFFECT_1]",Math.abs(_loc7_.effect_chancetoeffect_1));
            _loc10_ = String(_loc10_).replace("[valCHANCETOEFFECT_2]",Math.abs(_loc7_.effect_chancetoeffect_2));
            _loc10_ = String(_loc10_).replace("[valCHANCETOEFFECT_3]",Math.abs(_loc7_.effect_chancetoeffect_3));
            _loc10_ = String(_loc10_).replace("[valCHANCETOHIT_1]",Math.abs(_loc7_.effect_chancetohit_1));
            _loc10_ = String(_loc10_).replace("[valCHANCETOHIT_2]",Math.abs(_loc7_.effect_chancetohit_2));
            _loc10_ = String(_loc10_).replace("[valCHANCETOHIT_3]",Math.abs(_loc7_.effect_chancetohit_3));
            _loc10_ = String(_loc10_).replace("[valAMOUNT_1]",Math.abs(_loc7_.effect_amount_1));
            _loc10_ = String(_loc10_).replace("[valAMOUNT_2]",Math.abs(_loc7_.effect_amount_2));
            _loc10_ = String(_loc10_).replace("[valAMOUNT_3]",Math.abs(_loc7_.effect_amount_3));
            _loc10_ = String(_loc10_).replace("[val100minusAMOUNT_1]",String(100 - Number(_loc7_.effect_amount_1)));
            _loc10_ = String(_loc10_).replace("[val100minusAMOUNT_2]",String(100 - Number(_loc7_.effect_amount_2)));
            _loc10_ = String(_loc10_).replace("[val100minusAMOUNT_3]",String(100 - Number(_loc7_.effect_amount_3)));
            _loc10_ = String(_loc10_).replace("[val100plusAMOUNT_1]",String(100 + Number(_loc7_.effect_amount_1)));
            _loc10_ = String(_loc10_).replace("[val100plusAMOUNT_2]",String(100 + Number(_loc7_.effect_amount_2)));
            _loc10_ = String(_loc10_).replace("[val100plusAMOUNT_3]",String(100 + Number(_loc7_.effect_amount_3)));
            _loc10_ = String(_loc10_).replace("[valTURN_1]",Math.abs(int(_loc7_.duration_1) - 1));
            _loc10_ = String(_loc10_).replace("[valTURN_2]",Math.abs(int(_loc7_.duration_2) - 1));
            _loc10_ = String(_loc10_).replace("[valTURN_3]",Math.abs(int(_loc7_.duration_3) - 1));
            _loc10_ = String(_loc10_).replace("[valDAMAGE]",Math.abs(_loc7_.skill_damage));
            _loc10_ = String(_loc10_).replace("[valLEVEL]",Math.abs(_loc7_.skill_level));
            if(_loc12_.length > 0)
            {
               _loc10_ = String(_loc10_).replace("[valreqAMOUNT_1]",Math.abs(_loc12_[3]));
            }
            if(_loc13_.length > 0)
            {
               _loc10_ = String(_loc10_).replace("[valreqAMOUNT_2]",Math.abs(_loc13_[3]));
            }
            if(_loc14_.length > 0)
            {
               _loc10_ = String(_loc10_).replace("[valreqAMOUNT_3]",Math.abs(_loc14_[3]));
            }
         }
         else
         {
            _loc10_ = "";
         }
         if(String(_loc8_.effect_requirement_1).length > 0)
         {
            _loc15_ = _loc8_.effect_requirement_1.split("|");
         }
         if(String(_loc8_.effect_requirement_2).length > 0)
         {
            _loc16_ = _loc8_.effect_requirement_2.split("|");
         }
         if(String(_loc8_.effect_requirement_3).length > 0)
         {
            _loc17_ = _loc8_.effect_requirement_3.split("|");
         }
         _loc11_ = String(_loc11_).replace("[valCHANCETOEFFECT_1]",Math.abs(_loc8_.effect_chancetoeffect_1));
         _loc11_ = String(_loc11_).replace("[valCHANCETOEFFECT_2]",Math.abs(_loc8_.effect_chancetoeffect_2));
         _loc11_ = String(_loc11_).replace("[valCHANCETOEFFECT_3]",Math.abs(_loc8_.effect_chancetoeffect_3));
         _loc11_ = String(_loc11_).replace("[valCHANCETOHIT_1]",Math.abs(_loc8_.effect_chancetohit_1));
         _loc11_ = String(_loc11_).replace("[valCHANCETOHIT_2]",Math.abs(_loc8_.effect_chancetohit_2));
         _loc11_ = String(_loc11_).replace("[valCHANCETOHIT_3]",Math.abs(_loc8_.effect_chancetohit_3));
         _loc11_ = String(_loc11_).replace("[valAMOUNT_1]",Math.abs(_loc8_.effect_amount_1));
         _loc11_ = String(_loc11_).replace("[valAMOUNT_2]",Math.abs(_loc8_.effect_amount_2));
         _loc11_ = String(_loc11_).replace("[valAMOUNT_3]",Math.abs(_loc8_.effect_amount_3));
         _loc11_ = String(_loc11_).replace("[val100minusAMOUNT_1]",String(100 - Number(_loc8_.effect_amount_1)));
         _loc11_ = String(_loc11_).replace("[val100minusAMOUNT_2]",String(100 - Number(_loc8_.effect_amount_2)));
         _loc11_ = String(_loc11_).replace("[val100minusAMOUNT_3]",String(100 - Number(_loc8_.effect_amount_3)));
         _loc11_ = String(_loc11_).replace("[val100plusAMOUNT_1]",String(100 + Number(_loc8_.effect_amount_1)));
         _loc11_ = String(_loc11_).replace("[val100plusAMOUNT_2]",String(100 + Number(_loc8_.effect_amount_2)));
         _loc11_ = String(_loc11_).replace("[val100plusAMOUNT_3]",String(100 + Number(_loc8_.effect_amount_3)));
         _loc11_ = String(_loc11_).replace("[valTURN_1]",Math.abs(int(_loc8_.duration_1) - 1));
         _loc11_ = String(_loc11_).replace("[valTURN_2]",Math.abs(int(_loc8_.duration_2) - 1));
         _loc11_ = String(_loc11_).replace("[valTURN_3]",Math.abs(int(_loc8_.duration_3) - 1));
         _loc11_ = String(_loc11_).replace("[valDAMAGE]",Math.abs(_loc8_.skill_damage));
         _loc11_ = String(_loc11_).replace("[valLEVEL]",Math.abs(_loc8_.skill_level));
         if(_loc15_.length > 0)
         {
            _loc11_ = String(_loc11_).replace("[valreqAMOUNT_1]",Math.abs(_loc15_[3]));
         }
         if(_loc16_.length > 0)
         {
            _loc11_ = String(_loc11_).replace("[valreqAMOUNT_2]",Math.abs(_loc16_[3]));
         }
         if(_loc17_.length > 0)
         {
            _loc11_ = String(_loc11_).replace("[valreqAMOUNT_3]",Math.abs(_loc17_[3]));
         }
         _loc5_ = 0;
         while(_loc5_ < this.BloodlineSkill_Arr.length)
         {
            _loc3_ = String(this.BloodlineSkill_Arr[_loc5_].skill_id);
            _loc4_ = "";
            _loc4_ = _loc3_.slice(5);
            if(_loc4_ == String(this.selectID))
            {
               _loc2_ = Central.main.getLib(this.BloodlineSkill_Arr[_loc5_].swf_name);
               this["skillNameTxt"].text = this.BloodlineSkill_Arr[_loc5_].name;
               this["skillDescTxt"].text = this.BloodlineSkill_Arr[_loc5_].description;
               this["currSkillLv"].text = Central.main.langLib.titleTxt(TitleData.CURRENTLEVEL) + ": " + this.selectLV_Final;
               this["currskillTxt"].htmlText = _loc10_;
               this["nextSkillLv"].text = Central.main.langLib.titleTxt(TitleData.NEXTLEVEL) + ": " + String(uint(this.selectLV_Final) + 1);
               this["nextskillTxt"].htmlText = _loc11_;
               this["lbl_currDamage"].text = Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": ";
               this["lbl_currCP"].text = Central.main.langLib.titleTxt(TitleData.CP) + ": ";
               this["lbl_currCooldown"].text = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": ";
               this["lbl_nextDamage"].text = Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": ";
               this["lbl_nextCP"].text = Central.main.langLib.titleTxt(TitleData.CP) + ": ";
               this["lbl_nextCooldown"].text = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": ";
               if(this.selectLV_Final > 0)
               {
                  if(_loc6_.bloodline_type)
                  {
                     this["lbl_PassiveTxt"].text = "";
                     this["lbl_currPassive"].text = "";
                     this["currCooldownTxt"].text = String(_loc6_.cooldown);
                     if(_loc7_.skill_damage == 0)
                     {
                        this["currDamageTxt"].text = "-";
                     }
                     else
                     {
                        this["currDamageTxt"].text = String(int(this.char_LV * (_loc7_.skill_damage / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc7_.skill_damage + "%]";
                     }
                     if(_loc7_.skill_cp == 0)
                     {
                        this["currCPTxt"].text = "-";
                     }
                     else
                     {
                        this["currCPTxt"].text = String(int(this.char_LV * (_loc7_.skill_cp / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc7_.skill_cp + "%]";
                     }
                     this["lbl_nextPassive"].text = "";
                     this["nextCooldownTxt"].text = String(_loc6_.cooldown);
                     if(_loc8_.skill_damage == 0)
                     {
                        this["nextDamageTxt"].text = "-";
                     }
                     else
                     {
                        this["nextDamageTxt"].text = String(int(this.char_LV * (_loc8_.skill_damage / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc8_.skill_damage + "%]";
                     }
                     if(_loc8_.skill_cp == 0)
                     {
                        this["nextCPTxt"].text = "-";
                     }
                     else
                     {
                        this["nextCPTxt"].text = String(int(this.char_LV * (_loc8_.skill_cp / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc8_.skill_cp + "%]";
                     }
                  }
                  else
                  {
                     this["lbl_PassiveTxt"].text = "(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")";
                     this["lbl_currPassive"].text = "-";
                     this["currCooldownTxt"].text = "";
                     this["currDamageTxt"].text = "-";
                     this["currCPTxt"].text = "-";
                     this["lbl_nextPassive"].text = "-";
                     this["nextCooldownTxt"].text = "";
                     this["nextDamageTxt"].text = "-";
                     this["nextCPTxt"].text = "-";
                  }
               }
               else if(_loc6_.bloodline_type)
               {
                  this["lbl_PassiveTxt"].text = "";
                  this["lbl_currPassive"].text = "";
                  this["currCooldownTxt"].text = "-";
                  this["currDamageTxt"].text = "-";
                  this["currCPTxt"].text = "-";
                  this["lbl_nextPassive"].text = "";
                  this["nextCooldownTxt"].text = String(_loc6_.cooldown);
                  if(_loc8_.skill_damage == 0)
                  {
                     this["nextDamageTxt"].text = "-";
                  }
                  else
                  {
                     this["nextDamageTxt"].text = String(int(this.char_LV * (_loc8_.skill_damage / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc8_.skill_damage + "%]";
                  }
                  if(_loc8_.skill_cp == 0)
                  {
                     this["nextCPTxt"].text = "-";
                  }
                  else
                  {
                     this["nextCPTxt"].text = String(int(this.char_LV * (_loc8_.skill_cp / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc8_.skill_cp + "%]";
                  }
               }
               else
               {
                  this["lbl_PassiveTxt"].text = "(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")";
                  this["lbl_currPassive"].text = "-";
                  this["currCooldownTxt"].text = "";
                  this["currDamageTxt"].text = "-";
                  this["currCPTxt"].text = "-";
                  this["lbl_nextPassive"].text = "-";
                  this["nextCooldownTxt"].text = "";
                  this["nextDamageTxt"].text = "-";
                  this["nextCPTxt"].text = "-";
               }
            }
            _loc5_++;
         }
         this["lbl_char_bp"].text = Central.main.langLib.titleTxt(TitleData.YOUHAVE);
         this["bpTxt"].text = Central.main.getMainChar().getData("character_bloodline") + " " + Central.main.langLib.titleTxt(TitleData.BP);
         this["lbl_bp_cost"].text = Central.main.langLib.titleTxt(TitleData.UPGRADECOST);
         this["bpPrice"].text = String(this.tpbylvArr[this.selectLV_Final]) + " " + Central.main.langLib.titleTxt(TitleData.BP);
         _loc1_.addChild(_loc2_);
         if(int(Central.main.getMainChar().getData("character_bloodline")) >= int(this.tpbylvArr[this.selectLV_Final]))
         {
            this["btnTrain"].filters = null;
            Central.main.initButton(this["btnTrain"],this.eventBtnUpgrade,ButtonData.UPGRADE);
         }
         else
         {
            this["btnTrain"].stop();
            this["btnTrain"].filters = [this.dimFilter];
            this["btnTrain"]["clickMask"].buttonMode = false;
            this["btnTrain"]["txt"].text = Central.main.langLib.btnTxt(ButtonData.UPGRADE);
            if(this["btnTrain"].hasEventListener(MouseEvent.CLICK))
            {
               this["btnTrain"].removeEventListener(MouseEvent.CLICK,this.eventBtnUpgrade);
            }
         }
      }
      
      private function onMax() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         this.stop();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.eventBtnClose);
         this["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
         this["btnHelp"].visible = false;
         var _loc5_:uint = 0;
         GF.removeAllChild(this["skill_icon"]["holder"]);
         this["skillNameTxt"].text = "";
         this["skillDescTxt"].text = "";
         this["lbl_lvMax"].text = "";
         this["lvMaxTxt"].htmlText = "";
         _loc1_ = this["skill_icon"]["holder"];
         var _loc6_:Object = {};
         var _loc7_:Object = {};
         var _loc8_:String = "";
         var _loc9_:Array = [];
         var _loc10_:Array = [];
         var _loc11_:Array = [];
         _loc6_ = Central.main.BLOODLINE_SKILL_DATA["bloodline_skill" + String(this.selectID)];
         _loc5_ = 0;
         while(_loc5_ < 10)
         {
            if(_loc6_.effect[_loc5_].skill_level == 10)
            {
               _loc7_ = _loc6_.effect[_loc5_];
            }
            _loc5_++;
         }
         _loc8_ = _loc6_.tooltip;
         if(String(_loc7_.effect_requirement_1).length > 0)
         {
            _loc9_ = _loc7_.effect_requirement_1.split("|");
         }
         if(String(_loc7_.effect_requirement_2).length > 0)
         {
            _loc10_ = _loc7_.effect_requirement_2.split("|");
         }
         if(String(_loc7_.effect_requirement_3).length > 0)
         {
            _loc11_ = _loc7_.effect_requirement_3.split("|");
         }
         _loc8_ = String(_loc8_).replace("[valCHANCETOEFFECT_1]",Math.abs(_loc7_.effect_chancetoeffect_1));
         _loc8_ = String(_loc8_).replace("[valCHANCETOEFFECT_2]",Math.abs(_loc7_.effect_chancetoeffect_2));
         _loc8_ = String(_loc8_).replace("[valCHANCETOEFFECT_3]",Math.abs(_loc7_.effect_chancetoeffect_3));
         _loc8_ = String(_loc8_).replace("[valCHANCETOHIT_1]",Math.abs(_loc7_.effect_chancetohit_1));
         _loc8_ = String(_loc8_).replace("[valCHANCETOHIT_2]",Math.abs(_loc7_.effect_chancetohit_2));
         _loc8_ = String(_loc8_).replace("[valCHANCETOHIT_3]",Math.abs(_loc7_.effect_chancetohit_3));
         _loc8_ = String(_loc8_).replace("[valAMOUNT_1]",Math.abs(_loc7_.effect_amount_1));
         _loc8_ = String(_loc8_).replace("[valAMOUNT_2]",Math.abs(_loc7_.effect_amount_2));
         _loc8_ = String(_loc8_).replace("[valAMOUNT_3]",Math.abs(_loc7_.effect_amount_3));
         _loc8_ = String(_loc8_).replace("[val100minusAMOUNT_1]",String(100 - Number(_loc7_.effect_amount_1)));
         _loc8_ = String(_loc8_).replace("[val100minusAMOUNT_2]",String(100 - Number(_loc7_.effect_amount_2)));
         _loc8_ = String(_loc8_).replace("[val100minusAMOUNT_3]",String(100 - Number(_loc7_.effect_amount_3)));
         _loc8_ = String(_loc8_).replace("[val100plusAMOUNT_1]",String(100 + Number(_loc7_.effect_amount_1)));
         _loc8_ = String(_loc8_).replace("[val100plusAMOUNT_2]",String(100 + Number(_loc7_.effect_amount_2)));
         _loc8_ = String(_loc8_).replace("[val100plusAMOUNT_3]",String(100 + Number(_loc7_.effect_amount_3)));
         _loc8_ = String(_loc8_).replace("[valTURN_1]",Math.abs(int(_loc7_.duration_1) - 1));
         _loc8_ = String(_loc8_).replace("[valTURN_2]",Math.abs(int(_loc7_.duration_2) - 1));
         _loc8_ = String(_loc8_).replace("[valTURN_3]",Math.abs(int(_loc7_.duration_3) - 1));
         _loc8_ = String(_loc8_).replace("[valDAMAGE]",Math.abs(_loc7_.skill_damage));
         _loc8_ = String(_loc8_).replace("[valLEVEL]",Math.abs(_loc7_.skill_level));
         if(_loc9_.length > 0)
         {
            _loc8_ = String(_loc8_).replace("[valreqAMOUNT_1]",Math.abs(_loc9_[3]));
         }
         if(_loc10_.length > 0)
         {
            _loc8_ = String(_loc8_).replace("[valreqAMOUNT_2]",Math.abs(_loc10_[3]));
         }
         if(_loc11_.length > 0)
         {
            _loc8_ = String(_loc8_).replace("[valreqAMOUNT_3]",Math.abs(_loc11_[3]));
         }
         _loc5_ = 0;
         while(_loc5_ < this.BloodlineSkill_Arr.length)
         {
            _loc3_ = String(this.BloodlineSkill_Arr[_loc5_].skill_id);
            _loc4_ = "";
            _loc4_ = _loc3_.slice(5);
            if(_loc4_ == String(this.selectID))
            {
               _loc2_ = Central.main.getLib(this.BloodlineSkill_Arr[_loc5_].swf_name);
               this["skillNameTxt"].text = this.BloodlineSkill_Arr[_loc5_].name;
               this["skillDescTxt"].text = this.BloodlineSkill_Arr[_loc5_].description;
               this["lbl_lvMax"].text = Central.main.langLib.get(732);
               this["lvMaxTxt"].htmlText = _loc8_;
               this["lbl_nextDamage"].text = Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": ";
               this["lbl_nextCP"].text = Central.main.langLib.titleTxt(TitleData.CP) + ": ";
               this["lbl_nextCooldown"].text = Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": ";
               if(_loc6_.bloodline_type)
               {
                  this["lbl_PassiveTxt"].text = "";
                  this["lbl_nextPassive"].text = "";
                  this["nextCooldownTxt"].text = String(_loc6_.cooldown);
                  if(_loc7_.skill_damage == 0)
                  {
                     this["nextDamageTxt"].text = "-";
                  }
                  else
                  {
                     this["nextDamageTxt"].text = String(int(this.char_LV * (_loc7_.skill_damage / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc7_.skill_damage + "%]";
                  }
                  if(_loc7_.skill_cp == 0)
                  {
                     this["nextCPTxt"].text = "-";
                  }
                  else
                  {
                     this["nextCPTxt"].text = String(int(this.char_LV * (_loc7_.skill_cp / 100))) + " [" + this.char_LV + " (" + Central.main.langLib.get(785) + ") X " + _loc7_.skill_cp + "%]";
                  }
               }
               else
               {
                  this["lbl_PassiveTxt"].text = "(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")";
                  this["lbl_nextPassive"].text = "-";
                  this["nextCooldownTxt"].text = "";
                  this["nextDamageTxt"].text = "-";
                  this["nextCPTxt"].text = "-";
               }
            }
            _loc5_++;
         }
         _loc1_.addChild(_loc2_);
      }
      
      private function onGetBP() : void
      {
         this.stop();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.eventBtnClose);
         this["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
         this["btnHelp"].visible = false;
         this["lbl_question"].text = Central.main.langLib.get(771);
         this["lbl_answer"].text = Central.main.langLib.get(772);
         this["lbl_getBP"].text = Central.main.langLib.titleTxt(TitleData.GETBP);
         this["lbl_youhave"].text = Central.main.langLib.titleTxt(TitleData.YOUHAVE);
         this["yourTokenTxt"].text = Account.getAccountBalance();
         this["lbl_token_title"].text = Central.main.langLib.titleTxt(TitleData.TOKEN);
         this["yourBPTxt"].text = Central.main.getMainChar().getData("character_bloodline");
         this["lbl_BP_title"].text = Central.main.langLib.titleTxt(TitleData.BP);
         var _loc1_:uint = 0;
         while(_loc1_ < this.TOTAL_PACKAGE)
         {
            this[this.packageArr[_loc1_]].buttonMode = true;
            this[this.packageArr[_loc1_]].gotoAndStop(this.packageArr[_loc1_]);
            this[this.packageArr[_loc1_]]["bpTxt"].text = String(this.packageDisplayBPArr[_loc1_]) + " " + Central.main.langLib.titleTxt(TitleData.BP);
            this[this.packageArr[_loc1_]]["tokenTxt"].text = String(this.packageTokenArr[_loc1_]) + " " + Central.main.langLib.titleTxt(TitleData.TOKEN);
            this[this.packageArr[_loc1_]].priceBP = this.packageBPArr[_loc1_];
            this[this.packageArr[_loc1_]].priceToken = this.packageTokenArr[_loc1_];
            this[this.packageArr[_loc1_]].addEventListener(MouseEvent.CLICK,this.eventPackageSelect);
            MovieClipButton.highlight(this[this.packageArr[_loc1_]],false);
            _loc1_++;
         }
         this["convertBtn"].filters = [this.dimFilter];
         Central.main.initButton(this["convertBtn"],this.errorPackageSelect,ButtonData.CONVERTTOKENTOBP);
      }
      
      private function eventPackageSelect(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = MovieClip(param1.currentTarget);
         var _loc3_:uint = 0;
         while(_loc3_ < this.TOTAL_PACKAGE)
         {
            this[this.packageArr[_loc3_]].buttonMode = true;
            MovieClipButton.highlight(this[this.packageArr[_loc3_]],false);
            this[this.packageArr[_loc3_]].addEventListener(MouseEvent.CLICK,this.eventPackageSelect);
            _loc3_++;
         }
         MovieClipButton.highlight(_loc2_);
         _loc2_.removeEventListener(MouseEvent.CLICK,this.eventPackageSelect);
         _loc2_.buttonMode = false;
         if(_loc2_.priceBP)
         {
            this.BPPackage = uint(_loc2_.priceBP);
         }
         else
         {
            this.BPPackage = 0;
         }
         if(_loc2_.priceToken)
         {
            this.tokenPackage = uint(_loc2_.priceToken);
         }
         else
         {
            this.tokenPackage = 0;
         }
         this["convertBtn"].filters = null;
         this["convertBtn"].removeEventListener(MouseEvent.CLICK,this.errorPackageSelect);
         Central.main.initButton(this["convertBtn"],this.eventBtnConvert,ButtonData.CONVERTTOKENTOBP);
      }
      
      private function gotoHelpPage(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.cc/game-info/talent-tutorial.php","_blank");
      }
      
      private function isContorlMiniBloodlinePanel(param1:int) : int
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this.controlMiniBloodlineList)
         {
            if(_loc2_.id == param1)
            {
               return _loc2_.panelNum;
            }
         }
         return -1;
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.onTrain();
      }
      
      internal function frame15() : *
      {
         this.onMax();
      }
      
      internal function frame20() : *
      {
         this.onShow();
      }
      
      internal function frame30() : *
      {
         this.onGetBP();
      }
   }
}

